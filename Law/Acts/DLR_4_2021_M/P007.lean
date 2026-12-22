import Law.Common

/-!
# DLR 4/2021/M (Madeira tax administration AT-RAM careers), batch 007: training course, probation, permanence,
# incompatibilities, chefias tributárias (recruitment, selection formula, comissão de serviço), subsisting careers

## Articles formalized
DLR 4/2021/M arts. 6 (curso de formação específico), 7 (probation and integration), 8 (dever de permanência),
15 (incompatibilities and 12-month cooling-off), 17 (curso de chefia tributária), 24 (recruitment of chefias),
25 (selection formula and tie-breaks), 26 (comissão de serviço, renewal, six-year limit), 27 (suspension),
28 (cessation), 30 (substituição), 35 (carreiras subsistentes: concurso deadline and repositioning), 44
(regulations within 120 days).

## Modelling choices and readings
* Grades on the 0–20 scale are `Nat` in thousandths of a valor (`9,5 valores` = 9500), so "inferior a 9,5" is
  decided exactly on averages by cross-multiplication.
* Art. 6 n.º 4: the weights of the two components are not fixed by the act (left to the portaria of n.º 5):
  parameters.
* Durations stated in years/months are inputs counted in completed years/months; working-day periods
  (arts. 26 n.º 1, 28 n.º 1 d)) are inputs counted in dias úteis, since the holiday calendar is outside the text.
* Art. 15 n.º 2: the text does not say from when the 12 months run; read as the first 12 months of the mobility,
  comissão de serviço or licença sem remuneração (`monthsInSituation < 12`).
* Art. 25 n.º 4: the formula is printed as «(AC*55%)+(EP*45%)/100» and
  «(Ant*25%)+(Ad*25%)+(Fc*35%)+(AvPerm*15%)/100». It is read as the weighted sum that its own
  percentages give (`score`), which is the one `rankedBefore` uses. With ordinary operator
  precedence only the last term would be divided by 100 (`scoreLiteral`); that form is kept only to
  show the effect of the extra division (see Findings).
* Art. 35 n.º 4 b): "inferior" is read as below the remuneration of the third position; for a licenciado whose
  remuneration is below the first position both a) and b) apply, and b) is applied as the special rule
  (`art35_ab_overlap`). Positions' amounts (anexos v and vi) are parameters.
* Art. 44 n.º 1: 120 calendar days from publication (2021-03-09, from the DR header), excluding the publication day.
* Art. 28 n.º 4 "cinco anos a contar da data da cessação": reached on the fifth anniversary (same month and day).

## Notes (not findings)
* Art. 17 n.º 2 obliges an appointed chefia without the course to pass it within the first two years, but n.º 3
  only attaches cessation to a grade below 9,5; not attending at all within two years has no stated consequence
  here (`art17_noAttendance_noCessation`). Left as a note: the portaria of n.º 1 may regulate it.
* Art. 25 n.º 5: Ant and Fc are in years (capped at 10), AvPerm is 1 or 5 points, Ad on the classificação de
  serviço scale; the factors are on different scales, so the nominal percentages are not the effective weights.
* Art. 7 n.º 1 with art. 6 n.º 1: the probation lasts at least 12 months (`art7_probation_ge_12`).

## Findings
* Art. 25 n.º 4: the printed formula has one division by 100 too many. The weights are already
  percentages (55 % and 45 %; 25, 25, 35 and 15 % inside AC), and the «/100» falls only on the last
  term. It is a writing error with no effect on the ranking: n.º 4 orders the candidates by the
  weighting of the two methods, and the formula itself gives the weights.
  `art25_score_literal_order_differs` shows only what the division would do if it were applied to
  the letter.

## Left out
Art. 6 n.os 3 and 5, art. 17 n.º 1 (structure / regulation by portaria), art. 8 indemnity amount (art. 78 LTFP,
not read), art. 25 n.os 1–3 and 7 (procedure, jury, final decision), art. 35 n.os 2, 5, 6, 9 and 10 (references to
the LTFP and to the career of origin, not read), art. 44 n.º 2 (transitional survival of old regulations, encoded
only as a Bool).
-/

namespace Law.Acts.DLR_4_2021_M.P007

open Law

/-- Grade threshold of 9,5 valores, in thousandths of a valor. -/
def passMark : Nat := 9500

/-! ### Art. 6 — curso de formação específico -/

/-- Source: DLR 4/2021/M [decreto] art. 6 n.º 1 (vigor 1900-01-01). The course lasts at least 12 months. -/
def art6_courseDurationOk (months : Nat) : Bool := 12 ≤ months

/-- Weights of the two components (art. 6 n.º 4), left to the portaria (n.º 5). -/
structure Weights where
  theory : Nat
  practice : Nat

/-- Source: DLR 4/2021/M [decreto] art. 6 n.º 4 (vigor 1900-01-01). Final classification as weighted mean of the
theoretical/simulated component and the on-the-job component; returned as numerator and denominator. -/
def art6_finalNumDen (w : Weights) (theory practice : Nat) : Nat × Nat :=
  (w.theory * theory + w.practice * practice, w.theory + w.practice)

/-! ### Art. 7 — probation and integration -/

/-- Source: DLR 4/2021/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). The probation lasts as long as the course. -/
def art7_probationMonths (courseMonths : Nat) : Nat := courseMonths

theorem art7_probation_ge_12 (m : Nat) (h : art6_courseDurationOk m = true) : 12 ≤ art7_probationMonths m := by
  simpa [art6_courseDurationOk, art7_probationMonths] using h

/-- A trainee's results. -/
structure Trainee where
  tests : List Nat          -- knowledge-test grades (thousandths)
  theory : Nat              -- theoretical component grade
  practice : Nat            -- practical component grade

/-- Arithmetic mean of the tests is below 9,5 (exact). -/
def testsBelow (t : Trainee) : Bool := t.tests.foldl (· + ·) 0 < passMark * t.tests.length

/-- Final classification below 9,5 (exact). -/
def finalBelow (w : Weights) (t : Trainee) : Bool :=
  let p := art6_finalNumDen w t.theory t.practice
  p.1 < passMark * p.2

/-- Source: DLR 4/2021/M [decreto] art. 7 n.º 3 (vigor 1900-01-01). Excluded from probation if the mean of the
knowledge tests or the final classification is below 9,5 valores. -/
def art7_excluded (w : Weights) (t : Trainee) : Bool := testsBelow t || finalBelow w t

/-- Source: DLR 4/2021/M [decreto] art. 7 n.os 2 e 4 (vigor 1900-01-01). Passing the course completes the probation;
integration by AT-RAM additionally needs a free post (rank within the posts to fill) and evidence that the profile
fits the published selection criteria (judgment input). -/
def art7_integrated (w : Weights) (t : Trainee) (rank posts : Nat) (profileAdequate : Bool) : Bool :=
  !art7_excluded w t && rank ≤ posts && 1 ≤ rank && profileAdequate

/-- A final grade of 9,5 or more does not save a trainee whose test mean is below 9,5. -/
theorem art7_test_mean_independent :
    art7_excluded ⟨1, 1⟩ ⟨[9000], 15000, 15000⟩ = true ∧ finalBelow ⟨1, 1⟩ ⟨[9000], 15000, 15000⟩ = false := by
  decide

/-! ### Art. 8 — dever de permanência -/

/-- How the worker leaves AT-RAM. -/
inductive Exit
  | duringProbationUnjustified   -- abandono ou desistência injustificada
  | duringProbationOther
  | afterProbation (completedYears : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 4/2021/M [decreto] art. 8 n.os 1 e 2 (vigor 1900-01-01). Duty to indemnify AT-RAM (under art. 78
LTFP) when leaving within five years of completing the probation, or abandoning it without justification. -/
def art8_mustIndemnify : Exit → Bool
  | .duringProbationUnjustified => true
  | .duringProbationOther => false
  | .afterProbation y => y < 5

/-! ### Art. 15 — incompatibilities -/

/-- An outside activity of a worker in the special careers. -/
structure Activity where
  affectsImpartiality : Bool       -- a): judgment
  lawConsultancy : Bool            -- b): advocacia, consultadoria, procuradoria
  accountantOrAuditor : Bool       -- c): contabilista certificado / ROC
  commerceInterfering : Bool       -- d): commerce/industry interfering with AT-RAM (judgment)
  justifiedAuthorised : Bool       -- d): salvo casos justificados e autorizados
  bidsAtATRAMAuction : Bool        -- e)

/-- Source: DLR 4/2021/M [decreto] art. 15 n.º 1 (vigor 1900-01-01). Activity forbidden to workers of the two special
careers (interposed persons included). -/
def art15_forbidden (a : Activity) : Bool :=
  a.affectsImpartiality || a.lawConsultancy || a.accountantOrAuditor ||
  (a.commerceInterfering && !a.justifiedAuthorised) || a.bidsAtATRAMAuction

/-- Source: DLR 4/2021/M [decreto] art. 15 n.º 2 (vigor 1900-01-01). Cooling-off: a worker in mobility, comissão de
serviço or unpaid leave may not act for a taxpayer involved, in the last 24 months, in AT-RAM proceedings in which
the worker took part, during 12 months. -/
def art15_n2_barred (inSituation : Bool) (monthsInSituation : Nat)
    (taxpayerProceedingMonthsAgo : Nat) (workerParticipated : Bool) : Bool :=
  inSituation && monthsInSituation < 12 && taxpayerProceedingMonthsAgo < 24 && workerParticipated

/-! ### Art. 17 — curso de chefia tributária -/

/-- Source: DLR 4/2021/M [decreto] art. 17 n.os 2 e 3 (vigor 2022-12-31). The comissão de serviço ceases when the
appointed chefia, lacking the course, obtains less than 9,5 in it. `grade = none`: not yet assessed. -/
def art17_commissionCeases (hasCourse : Bool) (grade : Option Nat) : Bool :=
  !hasCourse && match grade with
    | some g => g < passMark
    | none => false

theorem art17_noAttendance_noCessation : art17_commissionCeases false none = false := rfl

/-- Source: DLR 4/2021/M [decreto] art. 17 n.º 2 (vigor 2022-12-31). The course must be passed within the first two
years in comissão de serviço. -/
def art17_courseInTime (yearsInCommissionAtPass : Nat) : Bool := yearsInCommissionAtPass < 2

/-- Source: DLR 4/2021/M [decreto] art. 17 n.º 4 (vigor 2022-12-31). Attending the course binds the worker to apply to
chefia competitions during five years after completion, else training costs are refunded. -/
def art17_mustRefund (attendedCourse appliedWithinFiveYears : Bool) : Bool :=
  attendedCourse && !appliedWithinFiveYears

/-- Source: DLR 4/2021/M [decreto] art. 17 n.º 5 (vigor 2022-12-31). Equivalence to the course: ≥ 12 years of career,
≥ 8 years in a direção superior/intermédia post in finance or tax administration, and CAGEP or FORGEP. -/
def art17_deemedHolder (careerYears directionYears : Nat) (cagepOrForgep : Bool) : Bool :=
  12 ≤ careerYears && 8 ≤ directionYears && cagepOrForgep

/-! ### Art. 24 — recruitment of chefias tributárias -/

/-- Posts of chefia tributária. -/
inductive Post
  | chefeNivelI
  | chefeNivelII
  | adjuntoNivelI
  | adjuntoNivelII
  deriving DecidableEq, Repr

/-- Career of origin. -/
inductive Origin
  | specialCareer      -- gestão e inspeção tributária / inspeção e auditoria tributária
  | art35Career        -- carreiras subsistentes of art. 35
  deriving DecidableEq, Repr

/-- Source: DLR 4/2021/M [decreto] art. 24 n.os 1 e 2 (vigor 2022-12-31). Minimum years in the career: 6 / 12 for
chefe nível I, 4 / 6 for the other posts (special careers / art. 35 careers). -/
def art24_minYears : Post → Origin → Nat
  | .chefeNivelI, .specialCareer => 6
  | .chefeNivelI, .art35Career => 12
  | _, .specialCareer => 4
  | _, .art35Career => 6

/-- Source: DLR 4/2021/M [decreto] art. 24 n.os 4 e 5 (vigor 2022-12-31). Eligibility: years in career, effective
functions at AT-RAM in the three years before the application deadline, no disciplinary sanction above repreensão
escrita in the five years before it. -/
def art24_eligible (p : Post) (o : Origin) (careerYears : Nat) (workedAtATRAMLast3y : Bool)
    (sanctionAboveReprimandLast5y : Bool) : Bool :=
  art24_minYears p o ≤ careerYears && workedAtATRAMLast3y && !sanctionAboveReprimandLast5y

/-- The art. 35 careers always need more years than the special careers. -/
theorem art24_art35_stricter (p : Post) : art24_minYears p .specialCareer < art24_minYears p .art35Career := by
  cases p <;> decide

/-! ### Art. 25 — selection formula -/

/-- A candidate. Ad and EP in thousandths of a point; seniorities in days; age in days. -/
structure Candidate where
  antYears : Nat           -- completed years in the career
  ad : Nat                 -- mean classificação de serviço, last four years
  fcYears : Nat            -- completed years as chefia in the last 10 years
  permanentApproved : Bool -- integrated with approval a permanent-evaluation procedure
  ep : Nat                 -- entrevista profissional
  hasCourse : Bool         -- tie-break a)
  careerDays : Nat         -- tie-break b)
  atramDays : Nat          -- tie-break c)
  ageDays : Nat            -- tie-break d)

/-- Source: DLR 4/2021/M [decreto] art. 25 n.º 5 (vigor 1900-01-01). Factors: Ant and Fc capped at 10 years,
AvPerm 5 points with approval else 1 (all in thousandths). -/
def factors (c : Candidate) : Nat × Nat × Nat × Nat :=
  (min c.antYears 10 * 1000, c.ad, min c.fcYears 10 * 1000, if c.permanentApproved then 5000 else 1000)

/-- Source: DLR 4/2021/M [decreto] art. 25 n.º 4 (vigor 1900-01-01). Intended reading: AC = 25 % Ant + 25 % Ad +
35 % Fc + 15 % AvPerm, score = 55 % AC + 45 % EP (scaled by 10⁶ / 1000). -/
def score (c : Candidate) : Nat :=
  let (ant, ad, fc, av) := factors c
  55 * (2500 * ant + 2500 * ad + 3500 * fc + 1500 * av) + 450000 * c.ep

/-- Source: DLR 4/2021/M [decreto] art. 25 n.º 4 (vigor 1900-01-01). Literal precedence: only AvPerm·15 % and
EP·45 % are divided by 100 (same scale as `score`). -/
def scoreLiteral (c : Candidate) : Nat :=
  let (ant, ad, fc, av) := factors c
  55 * (2500 * ant + 2500 * ad + 3500 * fc + 15 * av) + 4500 * c.ep

/-- Source: DLR 4/2021/M [decreto] art. 25 n.º 6 (vigor 1900-01-01). Successive tie-breaks: course (or equivalent),
greater career seniority, greater AT-RAM seniority, younger candidate. -/
def tieBreakBefore (a b : Candidate) : Bool :=
  if a.hasCourse != b.hasCourse then a.hasCourse
  else if a.careerDays != b.careerDays then b.careerDays < a.careerDays
  else if a.atramDays != b.atramDays then b.atramDays < a.atramDays
  else a.ageDays < b.ageDays

/-- Source: DLR 4/2021/M [decreto] art. 25 n.os 4 e 6 (vigor 1900-01-01). `a` is ranked before `b`. -/
def rankedBefore (a b : Candidate) : Bool :=
  if score a != score b then score b < score a else tieBreakBefore a b

def candA : Candidate := ⟨10, 0, 0, false, 0, false, 0, 0, 0⟩
def candB : Candidate := ⟨9, 0, 0, false, 20000, false, 0, 0, 0⟩

/-- What the extra division by 100 of art. 25 n.º 4 would do if applied to the letter: a candidate
with one more year of seniority would beat a candidate with the maximum interview grade (20). The
weights written in the formula exclude that reading; the finding is only the writing error. -/
theorem art25_score_literal_order_differs :
    score candA < score candB ∧ scoreLiteral candB < scoreLiteral candA := by decide

/-- Seniority beyond 10 years does not count. -/
theorem art25_ant_capped (c : Candidate) (h : 10 ≤ c.antYears) :
    score c = score { c with antYears := 10 } := by
  simp [score, factors, Nat.min_eq_right h]

/-! ### Art. 26 — comissão de serviço -/

/-- Source: DLR 4/2021/M [decreto] art. 26 n.º 1 (vigor 1900-01-01). The three-year comissão is renewed for three more
years unless cessation, grounded on art. 28, is communicated at least 30 working days before its end. -/
def art26_renewed (communicated : Bool) (workingDaysBeforeEnd : Nat) (art28Ground : Bool) : Bool :=
  !(communicated && 30 ≤ workingDaysBeforeEnd && art28Ground)

/-- Source: DLR 4/2021/M [decreto] art. 26 n.º 2 and art. 30 n.º 4 (vigor 1900-01-01). After six years in the same
place (titular or substitute) a new competition must be opened; the holder stays in gestão corrente. -/
def art26_mustOpenCompetition (yearsSamePlace : Nat) : Bool := 6 ≤ yearsSamePlace

/-! ### Art. 27 — suspension -/

/-- Source: DLR 4/2021/M [decreto] art. 27 n.os 1 e 2 (vigor 1900-01-01). The comissão is suspended by appointment
in substitution to a dirigente post of AT-RAM or another chefia, for at most four years. -/
def art27_suspensionAllowed (substitutionAppointment : Bool) (suspendedMonths : Nat) : Bool :=
  substitutionAppointment && suspendedMonths ≤ 48

/-! ### Art. 28 — cessation -/

/-- Source: DLR 4/2021/M [decreto] art. 28 n.º 1 d) (vigor 1900-01-01). A request to end the comissão needs at least
60 working days' notice. -/
def art28_requestTimely (workingDaysNotice : Nat) : Bool := 60 ≤ workingDaysNotice

/-- Grounds of n.º 2. -/
inductive DismissalGround
  | objectivesNotMet      -- a)
  | capacityNotShown      -- b)
  | disciplinary          -- c)
  deriving DecidableEq, Repr

/-- Source: DLR 4/2021/M [decreto] art. 28 n.º 3 (vigor 1900-01-01). Prior hearing needed for grounds a) and b). -/
def art28_hearingRequired : DismissalGround → Bool
  | .disciplinary => false
  | _ => true

/-- Source: DLR 4/2021/M [decreto] art. 28 n.º 4 (vigor 1900-01-01). After cessation under n.º 2 the worker may apply
to chefia only once five years from the cessation have elapsed. -/
def art28_mayApplyAgain (cessation application : Date) : Bool :=
  decide ((⟨cessation.y + 5, cessation.m, cessation.d⟩ : Date) ≤ application)

/-- Source: DLR 4/2021/M [decreto] art. 28 n.º 5 (vigor 1900-01-01). Pay in gestão corrente after a change of level:
the new level's pay if upgraded, the old pay kept if downgraded, i.e. the higher of the two. -/
def art28_payAfterLevelChange (oldPay newLevelPay : Nat) : Nat :=
  if oldPay ≤ newLevelPay then newLevelPay else oldPay

theorem art28_pay_never_drops (o n : Nat) : o ≤ art28_payAfterLevelChange o n := by
  unfold art28_payAfterLevelChange; split <;> omega

/-! ### Art. 30 — substituição -/

/-- Source: DLR 4/2021/M [decreto] art. 30 n.º 1 (vigor 1900-01-01). Substitution is possible on absence/impediment
expected to last more than 60 days, or on vacancy. -/
def art30_substitutionAllowed (absent : Bool) (expectedDays : Nat) (vacant : Bool) : Bool :=
  (absent && 60 < expectedDays) || vacant

/-- Source: DLR 4/2021/M [decreto] art. 30 n.º 6 (vigor 1900-01-01). The substitute receives the full pay of the
substituted function. -/
def art30_substitutePay (substitutedFunctionPay : Nat) : Nat := substitutedFunctionPay

/-! ### Art. 35 — carreiras subsistentes -/

/-- Source: DLR 4/2021/M [decreto] art. 35 n.º 3 (vigor 2025-07-03). The competition must be opened within 90 days of
the entry into force (date given as a parameter). -/
def art35_openedInTime (entryIntoForce opening : Date) : Bool :=
  decide (opening ≤ entryIntoForce.addDays 90)

/-- Placement in the new career. -/
inductive Placement
  | first
  | third
  | matching
  deriving DecidableEq, Repr

/-- Source: DLR 4/2021/M [decreto] art. 35 n.º 4 (vigor 2025-07-03). Licenciados below the third position's pay go to
the third position (b), others below the first position's pay to the first (a), all others to the position matching
their pay (c). -/
def art35_placement (licenciado : Bool) (pay pos1 pos3 : Nat) : Placement :=
  if licenciado && pay < pos3 then .third
  else if pay < pos1 then .first
  else .matching

/-- Both a) and b) are literally applicable to a licenciado paid below the first position, with different results;
b) is applied as the special rule. -/
theorem art35_ab_overlap :
    ∃ pay pos1 pos3, pay < pos1 ∧ pay < pos3 ∧ art35_placement true pay pos1 pos3 = .third := ⟨0, 1, 2, by decide⟩

/-! ### Art. 44 — regulations -/

/-- Publication date of DLR 4/2021/M (DR n.º 47/2021, Série I, 2021-03-09). -/
def publication : Date := ⟨2021, 3, 9⟩

/-- Source: DLR 4/2021/M [decreto] art. 44 n.os 1 e 2 (vigor 1900-01-01). Regulations due within 120 days of
publication; until approved, the existing regulation applies where not contrary to the act. -/
def art44_regulationDeadline : Date := publication.addDays 120

def art44_oldRegulationApplies (newRegulationApproved contraryToAct : Bool) : Bool :=
  !newRegulationApproved && !contraryToAct

example : art44_regulationDeadline = ⟨2021, 7, 7⟩ := by decide +kernel

end Law.Acts.DLR_4_2021_M.P007
