import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 83-C/2013 (Orçamento do Estado para 2014), Capítulo III: staff measures (arts. 39 to 69)

## Articles formalized (Lei 83-C/2013 [decreto])
* art. 39: n.º 5 and 6 (prize quota), 7 and 8 (promotions, effects), 9 and 10 (exceptions), 11 (prior dispatch),
  15 and 16 (service time), 21 and 22 (consequences).
* art. 40: graduation of military personnel three months after the start of the complementary instruction.
* art. 45: overtime supplements in 2014.
* art. 46: special part-time regime in 2014.
* art. 48: control of recruitment (prohibition, exception, six-month limit, consequences).
* art. 52: extension of mobility until 31 December 2014.
* art. 53: extension of the leave of notaries.
* art. 55: ban on renewing fixed-term contracts in 2014 and its exceptions.
* art. 57: contracting of PhDs financed by the FCT.
* art. 60: 3 % staff reduction in the public business sector.
* art. 61: operating costs of public companies.
* art. 62 and 63: staff reduction in local authorities (2 %, exemption, 3 % for indebted municipalities).
* art. 64 and 65: recruitment control in local authorities (general, and municipalities in saneamento or rutura).
* art. 69: quarterly reporting on military staff.

## Modelling choices and readings
* Facts the statute leaves to judgment ("relevante interesse público", "imprescindível", "situações excecionais") are
  `Bool` fields. The date of entry into force of the law, which is not in these articles, is a parameter.
* "n meses" is the same day of the month n months later, cut to the last day of a shorter month
  (`Law.Prazos.addMonths`).
* "Durante o ano de 2014" is read as: the act or period falls in the calendar year 2014 (`in2014`).
  Windows in years, such as this one and the requests of art. 53, have no passing of the end.
* Counting: the law gives no rule. A date for a report (arts. 64 n.º 7 and 69 n.º 2) that falls on a
  Sunday or holiday passes to the next working day (DL 47344/1966 [anexo] arts. 279 e) and 296;
  `Law.Prazos.passaFim`), also when a despacho of art. 69 n.º 3 sets it; the other reading keeps
  the day set. Regional and municipal holidays and tolerância de ponto are not in the calendar.
* Art. 39 n.º 7: "devessem obrigatoriamente ter ocorrido em data anterior a esta última" ("esta última" = 31 December
  2010) is read as strictly before 2010-12-31.
* Art. 39 n.os 4 b) and 8: "não podem produzir efeitos em data anterior" is read as: not before the
  day the ban ends (1 January 2015 for n.º 4 b)). The other reading forbids any effect before the
  alteration itself.
* Art. 39 n.os 11 and 12 cite the wrong numbers. N.º 11 speaks of the changes "ao abrigo do disposto
  nos n.os 8 e 9", but they are in n.os 9 and 10 (n.º 8 is about the effects of promotions), and
  n.º 12 says "n.os 8 a 10" where 9 to 11 is meant. To the letter the changes of n.º 10 need no
  prior dispatch, if n.º 10 is read on its own; if it is read as part of n.º 9, which it says it
  covers ("O disposto no número anterior abrange"), nothing changes. An observation and not a
  finding, as the result differs in one reading only; `dispatchIssuer` follows the second.
* Art. 45: "remuneração" in the percentages is the hourly remuneration; hours are whole hours already rounded up
  ("horas ou frações"). Results are `Law.scaled` values (10⁻⁵ cent). Both n.º 1 and n.º 2 are limited to employees whose
  normal working time does not exceed 7 h a day and 35 h a week, and to work done in 2014.
* Art. 46: the reduction is either a fixed number of hours per working day (at least 2) or a block of consecutive hours
  in the week (at least 8); pay is reduced in the proportion of the weekly hours, rounded down to the cent.
* Arts. 48 n.º 3 and 64 n.º 3: the six months are counted in months, and as the homologation is an
  act of an administrative procedure their end passes also from a Saturday (CPA of 1991, DL
  442/1991 [anexo] art. 72 n.º 1 c); the CPA of 2015, art. 87 f), says the same). They are elapsed
  on the day after that end. The other reading takes art. 72 n.º 1 b) of the CPA of 1991: the
  period is suspended on Saturdays, Sundays and holidays, which n.º 2 counts only in periods of
  more than six months, so it would end later.
* Art. 64 n.º 3: the "respetiva renovação" is read as a new authorisation, which opens six months
  from its day; it counts only for a homologation not earlier than it. The text does not give the
  length of the renewed period.
* Art. 55 n.º 11 (teaching and research staff) only sets reduction objectives and is not an exemption.
* Art. 61 n.º 1 a): "EBITDA) nulo" is read to the letter, so a budget with a positive EBITDA does
  not meet `deficitCompanyOk`. The other reading asks for an EBITDA of at least zero.
* Art. 61 n.º 1 b): the statute does not say with respect to which year the weight of operating costs must fall;
  the comparison base is a parameter. Art. 61 n.º 5: the cap is read as 4 % on a positive net financing; with a non
  positive base no growth is allowed.
* Art. 62 n.º 7 b): "1,5 vezes a média da receita corrente líquida dos três exercícios" is compared with the sum of the
  three revenues, so `2 * debt ≤ sum`. Art. 63: `4 * debt > 3 * sum` (2,25 times the average), for
  municipalities only. For a parish, art. 62 n.º 7 b) is applied to its own debt.
* Art. 62 n.º 3: an exempt authority has no reduction to make, so its cut is zero even when it
  raises its staff (n.º 8) or fails to inform.
* Art. 69 n.º 4: the processes stop once the due date has passed and are processed again from the
  day of delivery. The other reading keeps the default once and for all.

## Findings
None.

## Left out
Art. 39 n.º 1 to 4 (the general ban and its list of acts, which turn on classifying the act), n.º 12 to 14 (procedural
extensions and the contents of the dispatch), n.º 17 to 20 and 23 (ressalvas, inspection, imperative nature);
art. 45 n.º 3, art. 46 n.º 5, art. 48 n.º 4, 7, 8, art. 55 n.º 3, 11, 13, art. 57 n.º 2 (type of contract),
art. 60 n.º 2, art. 61 n.º 1 b) as a fact about the future, art. 62 n.º 2, 4 (reporting only), art. 64 n.º 5, 6, 8, 9,
art. 65 n.º 4, 5, 8, art. 69 n.º 1, 5 (the content of the information and the duty of the DGPRM).
-/

namespace Law.Acts.Lei_83_C_2013.P002

open Law
open Law.Prazos (addMonths calendario passaFim roll)

/-! ## Helpers -/

/-- The date falls in the calendar year 2014. -/
def in2014 (d : Date) : Bool := d.y == 2014

/-- No date is before itself. -/
theorem date_lt_irrefl (d : Date) : ¬ d < d := Nat.lt_irrefl d.key

/-- At most `p` percent: `n ≤ p % of base`, exact. -/
def atMostPct (n base p : Nat) : Prop := 100 * n ≤ p * base

/-- At least `p` percent of `base` was cut: `now ≤ (100 - p) % of base`. -/
def reducedByAtLeast (p base now : Nat) : Prop := 100 * now ≤ (100 - p) * base

/-! ## Article 39 -/

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 5 e 6 (vigor 1900-01-01). Highest percentage of the service's workers
who may receive an exceptional prize: 2 %, raised up to 5 % by portaria (`portaria` is the percentage it sets). -/
def prizeLimitPct (portaria : Option Nat) : Nat :=
  match portaria with
  | none => 2
  | some p => min 5 (max 2 p)

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 5 e 6 (vigor 1900-01-01). Exceptional performance prizes: at most the
limit percentage of the workers of the service (reference: last performance evaluation) and no global increase of
personnel expenditure of the entity. -/
def prizesAllowed (portaria : Option Nat) (workers prizes : Nat) (globalSpendIncreases : Bool) : Prop :=
  atMostPct prizes workers (prizeLimitPct portaria) ∧ globalSpendIncreases = false

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 7 (vigor 1900-01-01). A promotion is barred, even if the conditions are
already met, unless under the general rules in force until 31 December 2010 it had to occur before that date
(`dueDate`: the date on which it had to occur under those rules). -/
def promotionAllowed (dueDate : Option Date) : Prop :=
  match dueDate with
  | none => False
  | some d => d < ⟨2010, 12, 31⟩

/-- An alteration, progression or promotion made after the article ceases may not take effect
before it ceased. `cessacao` is the first day on which the article is no longer in force; an
alteration made before it is not reached here.

Source: Lei 83-C/2013 [decreto] art. 39 n.º 8 (vigor 1900-01-01). -/
def effectDateLawful (cessacao dataAlteracao dataEfeitos : Date) : Bool :=
  decide (dataAlteracao < cessacao) || decide (cessacao ≤ dataEfeitos)

/-- The same rule for the pay-position alterations after 31 December 2014.

Source: Lei 83-C/2013 [decreto] art. 39 n.º 4 b) (vigor 1900-01-01). -/
def effectDateLawfulAfter2014 (dataAlteracao dataEfeitos : Date) : Bool :=
  effectDateLawful ⟨2015, 1, 1⟩ dataAlteracao dataEfeitos

/-- An alteration of 2 March 2015 may take effect from 1 January 2015, and not from 31 December
2014. -/
example : effectDateLawfulAfter2014 ⟨2015, 3, 2⟩ ⟨2015, 1, 1⟩ = true ∧
    effectDateLawfulAfter2014 ⟨2015, 3, 2⟩ ⟨2014, 12, 31⟩ = false := by
  decide

/-- The four cumulative requirements of art. 39 n.º 9. -/
structure Art39n9 where
  /-- a) the office or functions are provided for in a legal or statutory provision -/
  officeProvidedByLaw : Bool
  /-- b) a legal or statutory provision makes the change of category or rank a direct consequence or condition -/
  changeIsConditionOfAppointment : Bool
  /-- c) all other general and special requirements for the appointment and the change are met -/
  otherRequirementsMet : Bool
  /-- d) the designation is indispensable (no other way to perform the functions, previous holder cannot continue) -/
  indispensable : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 9 (vigor 1900-01-01). The ban does not prevent a change of category or
rank needed to hold an office or perform functions when all four requirements (a to d) hold. -/
def categoryChangeExcepted (r : Art39n9) : Bool :=
  r.officeProvidedByLaw && r.changeIsConditionOfAppointment && r.otherRequirementsMet && r.indispensable

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 10 a) (vigor 1900-01-01). In 2014 the pay effects of the change of
category or rank start on the day after publication of the diploma in the Diário da República or, when the services are
exempt from publication, on the date of the despacho of nomination (`published = none`). -/
def earliestEffectOfChange (published : Option Date) (dispatch : Date) : Date :=
  match published with
  | some p => Date.addDays p 1
  | none => dispatch

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 10 (vigor 1900-01-01). Change of category or rank of the security and
military personnel, only during 2014, with the need justified: effects not before `earliestEffectOfChange` and no
increase of personnel expenditure of the entity. -/
def change2014Allowed (needJustified : Bool) (dispatchYear : Nat) (published : Option Date) (dispatch effects : Date)
    (spendIncreases : Bool) : Prop :=
  needJustified = true ∧ dispatchYear = 2014 ∧ earliestEffectOfChange published dispatch ≤ effects ∧
    spendIncreases = false

/-- Who decides: the members of the Government or the body's own organs. In art. 39 n.º 11 the
dispatch is for the changes it calls those of "n.os 8 e 9", which are in n.os 9 and 10 (see the
header).

Source: Lei 83-C/2013 [decreto] art. 39 n.º 11 (vigor 1900-01-01). -/
inductive DispatchIssuer
  | government
  | ownBody
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 11 (vigor 1900-01-01). Who must give the prior dispatch. -/
def dispatchIssuer (regionalOrLocal : Bool) : DispatchIssuer :=
  if regionalOrLocal then .ownBody else .government

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 15 e 16 (vigor 1900-01-01). A day of service during the article's
vigência (`vigStart` to `vigEnd`, parameters) does not count for promotion, progression or change of pay position or
category, except, for the personnel of n.º 10, for a change of category or rank. -/
def serviceDayCounts (vigStart vigEnd day : Date) (forCategoryChangeOfN10Staff : Bool) : Bool :=
  decide (day < vigStart) || decide (vigEnd < day) || forCategoryChangeOfN10Staff

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 21 e 22 (vigor 1900-01-01). Acts in violation are null and make their
authors liable (civil, financial, disciplinary); expenditure made in violation counts as undue payment. -/
structure ViolationEffects where
  null : Bool
  civilLiability : Bool
  financialLiability : Bool
  disciplinaryLiability : Bool
  undueExpenditure : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 39 n.º 21 e 22 (vigor 1900-01-01). Consequences of an act that violates the
article. -/
def art39Violation (violates : Bool) : ViolationEffects :=
  ⟨violates, violates, violates, violates, violates⟩

/-- The 2 % quota cannot be exceeded, and the portaria's value never goes below 2 nor above 5. -/
theorem prizeLimit_between (p : Option Nat) : 2 ≤ prizeLimitPct p ∧ prizeLimitPct p ≤ 5 := by
  cases p <;> simp [prizeLimitPct] <;> omega

/-- A prize quota above 5 % is never allowed, whatever the portaria says. -/
theorem prizes_never_above_5pct (p : Option Nat) (w n : Nat) (s : Bool) (h : prizesAllowed p w n s) :
    100 * n ≤ 5 * w := by
  have := prizeLimit_between p
  unfold prizesAllowed atMostPct at h
  have h1 := h.1
  have : prizeLimitPct p * w ≤ 5 * w := Nat.mul_le_mul_right _ this.2
  omega

/-- The exception of n.º 7 is only for promotions that were due strictly before 31 December 2010: a promotion due on
that very day is barred (boundary of the reading in the header). -/
theorem promotion_due_on_cutoff_barred : ¬ promotionAllowed (some ⟨2010, 12, 31⟩) := by
  unfold promotionAllowed
  exact date_lt_irrefl _

/-- The 2014 exception for security personnel does not reach a change that takes effect before the day after
publication. -/
theorem change2014_not_before_publication (n : Bool) (y : Nat) (pub : Date) (disp eff : Date) (s : Bool)
    (h : change2014Allowed n y (some pub) disp eff s) : Date.addDays pub 1 ≤ eff := by
  have := h.2.2.1
  simpa [earliestEffectOfChange] using this

/-! ## Article 40 -/

/-- Outcome of the complementary instruction for a military person in contract or volunteer regime. -/
inductive Graduation
  | graduatedOn (d : Date)
  | promotedOnCompletion (d : Date)
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 40 n.º 1 e 2 (vigor 1900-01-01). Graduation (arts. 294 n.º 2, 305 n.º 3, 311 n.º 2
of the EMFAR) occurs three months after the start of the complementary instruction; if the instruction lasts less than
three months the military person is promoted, as is due, when it ends. -/
def graduation (start finish : Date) : Graduation :=
  if finish < addMonths start 3 then .promotedOnCompletion finish else .graduatedOn (addMonths start 3)

/-- A three-month instruction ends on the very day of graduation, so it is a graduation and not a promotion on
completion (the instruction is not "inferior a três meses"). -/
theorem graduation_exactly_three_months (start : Date) :
    graduation start (addMonths start 3) = .graduatedOn (addMonths start 3) := by
  unfold graduation
  simp [date_lt_irrefl]

/-! ## Article 45 -/

/-- Source: Lei 83-C/2013 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The special 2014 regime covers employees whose
normal working time does not exceed 7 hours a day nor 35 hours a week. -/
def art45Scope (dailyHours weeklyHours : Nat) : Bool := dailyHours ≤ 7 && weeklyHours ≤ 35

/-- Source: Lei 83-C/2013 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Sum of the percentages (milli-percent) of the
hourly remuneration owed for `hours` overtime hours on a normal working day: 12,5 % for the first hour and 18,75 % for
each following hour or fraction. -/
def normalDayRate (hours : Nat) : Rate :=
  if hours = 0 then 0 else 12500 + 18750 * ((hours - 1 : Nat) : Int)

/-- Source: Lei 83-C/2013 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Supplement for overtime on a normal working day
in 2014 (`none` outside the special regime), as `scaled hourly rate`. -/
def overtimeNormalDay (workDate : Date) (dailyHours weeklyHours hours : Nat) (hourly : Cents) : Option Int :=
  if in2014 workDate && art45Scope dailyHours weeklyHours then some (scaled hourly (normalDayRate hours)) else none

/-- Source: Lei 83-C/2013 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Supplement for overtime on a rest day (weekly,
mandatory or complementary) or a holiday in 2014: 25 % of the hourly remuneration per hour worked. -/
def overtimeRestDay (workDate : Date) (dailyHours weeklyHours hours : Nat) (hourly : Cents) : Option Int :=
  if in2014 workDate && art45Scope dailyHours weeklyHours then some (scaled hourly (25000 * (hours : Int))) else none

/-- On a normal day the supplement is not proportional to the hours: from the second hour each hour adds 18,75 %. -/
theorem normalDay_second_hour_adds_18_75 : normalDayRate 2 - normalDayRate 1 = 18750 := by decide

/-- For the same hours worked, work on a rest day or holiday never earns less than on a normal day. -/
theorem restDay_ge_normalDay (hours : Nat) (hourly : Cents) (hp : 0 ≤ hourly) :
    scaled hourly (normalDayRate hours) ≤ scaled hourly (25000 * (hours : Int)) := by
  unfold scaled
  apply Int.mul_le_mul_of_nonneg_left _ hp
  unfold normalDayRate
  split <;> omega

/-! ## Article 46 -/

/-- Shape of the working time reduction agreed under art. 46. -/
inductive Reduction
  | perDay (hoursPerDay : Nat)
  | weeklyBlock (consecutiveHours : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The reduction must be at least two hours a day or
eight consecutive hours a week. -/
def reductionLargeEnough : Reduction → Bool
  | .perDay h => 2 ≤ h
  | .weeklyBlock h => 8 ≤ h

/-- Weekly hours removed by the reduction (`workingDays` days a week for a per-day reduction). -/
def weeklyHoursRemoved (r : Reduction) (workingDays : Nat) : Nat :=
  match r with
  | .perDay h => h * workingDays
  | .weeklyBlock h => h

/-- Source: Lei 83-C/2013 [decreto] art. 46 n.º 1 e 4 (vigor 1900-01-01). The special part-time regime in 2014: by
agreement between employee and employer, reduction large enough, the employee not already on any other reduction of the
weekly normal working time (including part-time), and the reduction leaving some working time. -/
def partTimeAllowed (agreementDate : Date) (agreed : Bool) (alreadyReduced : Bool) (r : Reduction) (workingDays weekly : Nat) :
    Bool :=
  in2014 agreementDate && agreed && !alreadyReduced && reductionLargeEnough r &&
    decide (weeklyHoursRemoved r workingDays < weekly)

/-- Source: Lei 83-C/2013 [decreto] art. 46 n.º 2 e 3 (vigor 1900-01-01). Base pay (without the art. 33 reduction) or any
supplement for the exercise of functions of a part-time employee: reduced in direct proportion to the reduction of the
weekly normal working time, rounded down to the cent. -/
def partTimePay (amount : Cents) (weekly removed : Nat) : Cents :=
  amount * ((weekly - removed : Nat) : Int) / (weekly : Int)

/-- The proportional pay never exceeds the full amount. -/
theorem partTimePay_le (amount : Cents) (weekly removed : Nat) (ha : 0 ≤ amount) (hw : 0 < weekly) :
    partTimePay amount weekly removed ≤ amount := by
  unfold partTimePay
  apply Int.ediv_le_of_le_mul (by omega)
  have : ((weekly - removed : Nat) : Int) ≤ weekly := by omega
  have := Int.mul_le_mul_of_nonneg_left this ha
  exact this

/-- With no reduction the full amount is paid. -/
theorem partTimePay_no_reduction (amount : Cents) (weekly : Nat) (hw : 0 < weekly) :
    partTimePay amount weekly 0 = amount := by
  unfold partTimePay
  simp
  exact Int.mul_ediv_cancel _ (by omega)

/-! ## Common requirements and consequences for recruitment (arts. 48, 64, 65) and renewals (art. 55) -/

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The six cumulative requirements for the
exceptional authorisation to open recruitment procedures (a to f). -/
structure Art48Reqs where
  /-- a) relevant public interest -/
  relevantPublicInterest : Bool
  /-- b) the posts cannot be filled by staff with an existing public employment relationship, special mobility, etc. -/
  noInternalAlternative : Bool
  /-- c) declaration of budget coverage by the requesting body -/
  budgetCoverage : Bool
  /-- d) timely and full compliance with the information duties of Lei 57/2011 -/
  informationDutiesMet : Bool
  /-- e) demonstration of the minimum reduction measures set under the PAEF -/
  reductionMeasuresShown : Bool
  /-- f) prior favourable opinion of the member of the Government on whom the body depends -/
  ministerOpinion : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The Government members for finance and public
administration may authorise the opening of procedures (case by case, with a maximum number of workers) only if all
requirements a to f hold. -/
def art48Authorisable (r : Art48Reqs) : Bool :=
  r.relevantPublicInterest && r.noInternalAlternative && r.budgetCoverage && r.informationDutiesMet &&
    r.reductionMeasuresShown && r.ministerOpinion

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 1 (vigor 1900-01-01). A procedure for permanent, fixed-term or
determinable relationships aimed at candidates without a prior permanent public employment relationship may not be
opened unless authorised under n.º 2 (which also bounds the number of workers to recruit). -/
def art48ProcedureLawful (aimedAtOutsiders : Bool) (authorised : Bool) (reqs : Art48Reqs) (maxWorkers recruited : Nat) : Prop :=
  aimedAtOutsiders = false ∨ (authorised = true ∧ art48Authorisable reqs = true ∧ recruited ≤ maxWorkers)

/-- The last day of the six months to homologate the final classification list, counted from the
authorisation and passed from a Saturday, Sunday or holiday.

Source: Lei 83-C/2013 [decreto] art. 48 n.º 3, art. 64 n.º 3 (vigor 1900-01-01); DL 442/1991
[anexo] art. 72 n.º 1 c) (vigor 2015-04-07). -/
def homologationDeadline (autorizacao : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths autorizacao 6).toDays)

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 3 (vigor 1900-01-01). When six months have passed since the
authorisation without the final classification list being approved, the service, after the selection methods phase, must
ask the Government members for authorisation to proceed. -/
def mustRequestContinuation (authorisedOn today : Date) (selectionPhaseDone homologated : Bool) : Bool :=
  selectionPhaseDone && !homologated && decide (homologationDeadline authorisedOn < today)

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 5 e 6 (vigor 1900-01-01). Contracts and appointments that follow a
procedure held in violation are null but keep full effect while they were in execution; their authors are liable
(civil, financial, disciplinary) and payments made to those workers because of the violation are undue. -/
structure RecruitmentViolation where
  null : Bool
  effectsWhileExecutedKept : Bool
  authorsLiable : Bool
  paymentsUndue : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 48 n.º 5 e 6 (vigor 1900-01-01). Consequences of a violation of art. 48. -/
def art48Violation (violated : Bool) : RecruitmentViolation :=
  ⟨violated, violated, violated, violated⟩

/-- The authorisation of n.º 2 fails as soon as one requirement is missing. -/
theorem art48_missing_requirement (r : Art48Reqs) (h : r.budgetCoverage = false) : art48Authorisable r = false := by
  simp [art48Authorisable, h]

/-- After an authorisation, the continuation request of n.º 3 is not required on the last day of the six months. -/
theorem continuation_not_due_on_last_day (a : Date) (s h : Bool) :
    mustRequestContinuation a (homologationDeadline a) s h = false := by
  simp [mustRequestContinuation, date_lt_irrefl]

/-- Authorised on 3 February 2014, the six months end on Sunday, 3 August: nothing is asked on
Monday the 4th, only from the 5th. -/
example : homologationDeadline ⟨2014, 2, 3⟩ = ⟨2014, 8, 4⟩ ∧
    [4, 5].map (fun d => mustRequestContinuation ⟨2014, 2, 3⟩ ⟨2014, 8, d⟩ true false) =
      [false, true] := by
  decide +kernel

/-! ## Article 52 -/

/-- A mobility situation. -/
structure Mobility where
  /-- last day permitted by the maximum duration -/
  maxEnd : Date
  /-- it exists at the entry into force of the law, 1 January 2014 -/
  existsAtEntry : Bool
  /-- agreement of the parties to extend -/
  partiesAgree : Bool
  /-- it is an "acordo de cedência de interesse público" (art. 58 n.º 13 Lei 12-A/2008) -/
  publicInterestSecondment : Bool
  /-- favourable opinion of the Government members for finance and public administration -/
  governmentOpinion : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 52 n.º 1, 2 e 3 (vigor 1900-01-01). Exceptional extension,
by agreement, up to 31 December 2014, of a mobility that exists at the entry into force and whose
maximum duration ends during 2014 (n.º 1), or that ended on 31 December 2013 (n.º 2). For a
public-interest secondment the opinion of the Government members is also needed. -/
def mobilityExtensionAllowed (m : Mobility) : Bool :=
  ((m.existsAtEntry && in2014 m.maxEnd) || m.maxEnd == ⟨2013, 12, 31⟩) && m.partiesAgree &&
    (!m.publicInterestSecondment || m.governmentOpinion)

/-- A mobility that ended on 31 December 2013 no longer exists on 1 January 2014 and may still be
extended. One whose limit is in 2014 has to exist on that day. -/
example : mobilityExtensionAllowed ⟨⟨2013, 12, 31⟩, false, true, false, false⟩ = true ∧
    mobilityExtensionAllowed ⟨⟨2014, 6, 30⟩, false, true, false, false⟩ = false := by decide

/-- Source: Lei 83-C/2013 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Latest end of an extended mobility. -/
def mobilityExtensionLimit : Date := ⟨2014, 12, 31⟩

/-- Source: Lei 83-C/2013 [decreto] art. 52 n.º 3 e 4 (vigor 1900-01-01). Who gives the opinion required for a
public-interest secondment: the Government members, or, in local authorities, the executive body. -/
def opinionGiver (localAuthority : Bool) : DispatchIssuer := if localAuthority then .ownBody else .government

/-- A mobility that already ended in 2013 before 31 December cannot be extended. -/
theorem mobility_ended_early_2013_not_extended (m : Mobility) (h : m.maxEnd = ⟨2013, 11, 30⟩) :
    mobilityExtensionAllowed m = false := by
  simp [mobilityExtensionAllowed, in2014, h]

/-! ## Article 53 -/

/-- Source: Lei 83-C/2013 [decreto] art. 53 (vigor 1900-01-01). A notary or notary's officer who asks in 2014 or in 2015
for it has the right to a single extension, by two more years, of the maximum duration of the leave (art. 107 n.º 4 and
108 n.º 2 of the Estatuto do Notariado, art. 161 Lei 3-B/2010); `none` when not allowed. -/
def notaryLeaveExtension (requestDate : Date) (notaryOrOfficer alreadyExtended : Bool) (maxEnd : Date) : Option Date :=
  if (requestDate.y == 2014 || requestDate.y == 2015) && notaryOrOfficer && !alreadyExtended
  then some (addMonths maxEnd 24) else none

/-- The extension can be granted only once. -/
theorem notary_extension_only_once (r : Date) (n : Bool) (m : Date) : notaryLeaveExtension r n true m = none := by
  simp [notaryLeaveExtension]

/-! ## Article 55 -/

/-- Kind of staff in a renewal of fixed-term contract or transitional appointment. -/
inductive StaffKind
  | ordinary
  | militaryVolunteerOrContract
  | gnrPspTrainee
  | registryAdjunct
  | teachingResearch
  deriving DecidableEq, Repr

/-- Level of administration. -/
inductive Admin
  | state
  | regional
  | local
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 55 n.º 9, 10 e 12 (vigor 1900-01-01). Military in volunteer or contract regime,
GNR and PSP trainees and the registry and notary adjuntos are outside the ban. The teaching and research staff (n.º 11)
are not. -/
def art55Exempt : StaffKind → Bool
  | .militaryVolunteerOrContract => true
  | .gnrPspTrainee => true
  | .registryAdjunct => true
  | _ => false

/-- The cumulative requirements of art. 55 n.º 2 for an exceptional renewal. -/
structure Art55Reqs where
  relevantPublicInterest : Bool
  /-- b) needs cannot be met by special mobility or other mobility instruments -/
  noMobilityAlternative : Bool
  /-- c) the charges are in the budget -/
  budgeted : Bool
  /-- d) staff at the end of the previous year and now, to show the 2 % reduction -/
  staffEndPrevYear : Nat
  staffNow : Nat
  /-- e) prior favourable opinion of the member of the Government on whom the body depends -/
  ministerOpinion : Bool
  /-- f) information duties of Lei 57/2011 met -/
  informationDutiesMet : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 55 n.º 2 (vigor 1900-01-01). All requirements a to f, with d) read as a staff
reduction of at least 2 % compared with the end of the previous year. -/
def art55Authorisable (r : Art55Reqs) : Prop :=
  r.relevantPublicInterest = true ∧ r.noMobilityAlternative = true ∧ r.budgeted = true ∧
    reducedByAtLeast 2 r.staffEndPrevYear r.staffNow ∧ r.ministerOpinion = true ∧ r.informationDutiesMet = true

/-- Source: Lei 83-C/2013 [decreto] art. 55 n.º 1, 2 e 9 a 12 (vigor 1900-01-01). During 2014 a renewal of a fixed-term
contract or transitional appointment is lawful only for exempt staff or with an authorisation that meets the
requirements of n.º 2. -/
def renewalLawful (renewalDate : Date) (kind : StaffKind) (authorised : Bool) (reqs : Art55Reqs) : Prop :=
  in2014 renewalDate = false ∨ art55Exempt kind = true ∨ (authorised = true ∧ art55Authorisable reqs)

/-- Source: Lei 83-C/2013 [decreto] art. 55 n.º 8 (vigor 1900-01-01). Authorisation in the regional and local
administrations belongs to the executive bodies, otherwise to the Government members for finance and public
administration. -/
def renewalAuthoriser (level : Admin) : DispatchIssuer :=
  match level with
  | .state => .government
  | _ => .ownBody

/-- Source: Lei 83-C/2013 [decreto] art. 55 n.º 6 e 7 (vigor 1900-01-01). In local and regional administrations a renewal
in violation cuts the State transfers by the amount spent on those renewals (`spent`); the State level has no such cut.
The nullity (n.º 4) and the disciplinary liability of the head of service (n.º 5) are not modelled. -/
def renewalViolationTransferCut (level : Admin) (violated : Bool) (spent : Cents) : Cents :=
  if violated then (match level with | .state => 0 | _ => spent) else 0

/-- A 1 % staff reduction is never enough for the d) requirement. -/
theorem one_percent_not_enough : ¬ reducedByAtLeast 2 1000 990 := by
  simp [reducedByAtLeast]

/-- Teaching and research staff get no exemption from the ban. -/
theorem teaching_not_exempt : art55Exempt .teachingResearch = false := rfl

/-! ## Article 57 -/

/-- Source: Lei 83-C/2013 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Maximum total public expenditure of the new PhD
contracts financed by the FCT in 2014: (euro) 13 429 890, in cents. -/
def phdSpendCap : Cents := 13429890 * 100

/-- Source: Lei 83-C/2013 [decreto] art. 57 n.º 3 (vigor 1900-01-01). Cumulative maximum of contracts by the end of
quarter `q` (1 to 4): 100, 200, 300 and 400. -/
def phdCumulativeCap (q : Nat) : Nat := if 1 ≤ q ∧ q ≤ 4 then 100 * q else 0

/-- Source: Lei 83-C/2013 [decreto] art. 57 n.º 1 e 3 (vigor 1900-01-01). The FCT may finance, in 2014, up to 400 new
contracts and up to the spending cap; by the end of each quarter the cumulative number cannot exceed that quarter's
cap. `contractsByQuarter` lists the cumulative contracts by the end of quarters 1 to 4. -/
def phdFundingAllowed (cumulative : List Nat) (spend : Cents) : Prop :=
  cumulative.length ≤ 4 ∧ (∀ i, (h : i < cumulative.length) → cumulative[i] ≤ phdCumulativeCap (i + 1)) ∧
    spend ≤ phdSpendCap ∧ spend ≥ 0

/-- The cap of the fourth quarter is the annual total of 400. -/
theorem phd_last_quarter_is_400 : phdCumulativeCap 4 = 400 := by decide

/-- The cumulative cap is strictly increasing over the four quarters. -/
theorem phd_caps_increase : phdCumulativeCap 1 < phdCumulativeCap 2 ∧ phdCumulativeCap 2 < phdCumulativeCap 3 ∧
    phdCumulativeCap 3 < phdCumulativeCap 4 := by decide

/-- Allowed contracts never exceed 400 at any time. -/
theorem phd_never_above_400 (c : List Nat) (s : Cents) (h : phdFundingAllowed c s) (i : Nat) (hi : i < c.length) :
    c[i] ≤ 400 := by
  have := h.2.1 i hi
  have h4 : i + 1 ≤ 4 := by have := h.1; omega
  unfold phdCumulativeCap at this
  split at this <;> omega

/-! ## Article 60 -/

/-- A public company or public business entity, with its staff at 31 December 2012 and now. -/
structure PublicEntity where
  hospitalEPE : Bool
  staff2012 : Nat
  staffNow : Nat

/-- Total staff over the entities that are not hospital EPEs. -/
def counted (es : List PublicEntity) (f : PublicEntity → Nat) : Nat :=
  ((es.filter (fun e => !e.hospitalEPE)).map f).foldl (· + ·) 0

/-- Source: Lei 83-C/2013 [decreto] art. 60 n.º 1 (vigor 1900-01-01). During 2014 the public companies and public business
entities, except hospital EPEs, reduce together by at least 3 % their staff compared with 31 December 2012. The
reduction is aggregate, not per entity. -/
def sectorReduction (es : List PublicEntity) : Prop :=
  reducedByAtLeast 3 (counted es (·.staff2012)) (counted es (·.staffNow))

/-- Adding a hospital EPE never changes whether the sector target is met. -/
theorem hospital_irrelevant (es : List PublicEntity) (a b : Nat) :
    sectorReduction (⟨true, a, b⟩ :: es) ↔ sectorReduction es := by
  simp [sectorReduction, counted, List.filter]

/-- The target is aggregate: one entity may grow if another shrinks more. -/
theorem aggregate_not_per_entity :
    sectorReduction [⟨false, 1000, 1100⟩, ⟨false, 1000, 800⟩] ∧ (1100 : Nat) > 1000 := by
  refine ⟨?_, by decide⟩
  simp [sectorReduction, counted, reducedByAtLeast, List.filter]

/-! ## Article 61 -/

/-- Operating data of a public company (not a hospital EPE) for the art. 61 measures. -/
structure Company where
  /-- operating costs: goods sold and materials consumed, external supplies and services, personnel (without
  termination indemnities, n.º 2), now and in 2010 -/
  costs2014 : Nat
  costs2010 : Nat
  /-- EBITDA budget for 2014 -/
  ebitdaBudget : Int
  /-- weight of operating costs: costs and turnover in the comparison base year and now -/
  opexBase : Nat
  turnoverBase : Nat
  opexNow : Nat
  turnoverNow : Nat
  /-- communications, travel, allowances and lodging costs now and at 31 December 2013 -/
  travelNow : Nat
  travel2013 : Nat
  /-- the increase of those costs comes from internationalisation or higher activity, justified and accepted -/
  travelIncreaseAccepted : Bool
  fleetCostNow : Nat
  fleetCost2013 : Nat
  /-- remunerated financing corrected by paid-in capital, at 31 December 2013 and now -/
  netFinancing2013 : Int
  netFinancingNow : Int

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 1 a) e n.º 2 (vigor 1900-01-01). A loss-making company must have a
balanced economic budget (EBITDA zero) by cutting its operating costs by 15 % in 2014 against 2010; termination
indemnities are not counted as personnel costs. -/
def deficitCompanyOk (c : Company) : Prop :=
  c.ebitdaBudget = 0 ∧ reducedByAtLeast 15 c.costs2010 c.costs2014

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 1 b) (vigor 1900-01-01). A company with positive EBITDA must reduce the
weight of operating costs in turnover (cross-multiplied, base year a parameter). -/
def positiveCompanyOk (c : Company) : Prop :=
  c.opexNow * c.turnoverBase < c.opexBase * c.turnoverNow

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 1 (vigor 1900-01-01). The applicable measure: a company with EBITDA
below zero (loss-making) follows a), one with positive EBITDA follows b); `ebitdaNow` is its operating result. -/
def art61Measure (ebitdaNow : Int) (c : Company) : Prop :=
  if ebitdaNow < 0 then deficitCompanyOk c else if 0 < ebitdaNow then positiveCompanyOk c else True

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Communications, travel, allowances and lodging stay
at the level of 31 December 2013, unless the increase comes from internationalisation or higher activity, justified and
accepted by the supervising bodies. -/
def travelOk (c : Company) : Prop := c.travelNow ≤ c.travel2013 ∨ c.travelIncreaseAccepted = true

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 4 (vigor 1900-01-01). Fleet costs in 2014 must be lower than at 31
December 2013. -/
def fleetOk (c : Company) : Prop := c.fleetCostNow < c.fleetCost2013

/-- Source: Lei 83-C/2013 [decreto] art. 61 n.º 5 (vigor 1900-01-01). Growth of indebtedness (remunerated financing
corrected by paid-in capital) limited to 4 %; for a non positive base no growth. -/
def debtGrowthOk (c : Company) : Prop :=
  if 0 < c.netFinancing2013 then 100 * c.netFinancingNow ≤ 104 * c.netFinancing2013
  else c.netFinancingNow ≤ c.netFinancing2013

/-- The indebtedness cap never allows more than a 4 % rise, even with positive base. -/
theorem debt_growth_at_most_4pct (c : Company) (h : debtGrowthOk c) (hp : 0 < c.netFinancing2013) :
    100 * c.netFinancingNow ≤ 104 * c.netFinancing2013 := by
  unfold debtGrowthOk at h
  rw [if_pos hp] at h
  exact h

/-- A deficit company has to cut costs, so equal costs do not comply. -/
theorem equal_costs_not_deficit_ok (c : Company) (hc : c.costs2014 = c.costs2010) (hpos : 0 < c.costs2010) :
    ¬ deficitCompanyOk c := by
  intro h
  have := h.2
  unfold reducedByAtLeast at this
  omega

/-! ## Articles 62 and 63 -/

/-- Staff of a local authority, counted as art. 62 n.º 5 and 6 require: own staff plus workers of local companies under
dominant influence and staff on mobility in metropolitan areas or intermunicipal communities, minus the staff needed for
the education and assisted digital service competences. -/
structure Headcount where
  own : Nat
  localCompanies : Nat
  mobilityToAreas : Nat
  transferredCompetences : Nat

/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 5 e 6 (vigor 1900-01-01). Counted workers. -/
def Headcount.counted (h : Headcount) : Nat := h.own + h.localCompanies + h.mobilityToAreas - h.transferredCompetences

/-- Data of a local authority for arts. 62 and 63. -/
structure LocalAuthority where
  /-- a município, the only kind of authority that art. 63 reaches -/
  isMunicipality : Bool
  staff2010 : Nat
  staff2011 : Nat
  staff2012 : Nat
  staff2013 : Nat
  staffNow : Nat
  /-- total debt at 31 December 2013 (art. 52 Lei 73/2013) -/
  debt : Int
  /-- sum of the net current revenue collected in the three previous years -/
  revenueSum3 : Int
  /-- late payments in the sense of DL 62/2013 -/
  hasArrears : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 7 a) (vigor 1900-01-01). A reduction of at least 10 % (to 2013 from 2010),
or 7,5 % (from 2011), or 5 % (from 2012). -/
def priorReductionOk (a : LocalAuthority) : Prop :=
  100 * a.staff2013 ≤ 90 * a.staff2010 ∨ 1000 * a.staff2013 ≤ 925 * a.staff2011 ∨ 100 * a.staff2013 ≤ 95 * a.staff2012

/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 7 b) (vigor 1900-01-01). Total debt at 31 December 2013 not above 1,5
times the average net current revenue of the three previous years (`2 * debt ≤ sum`). -/
def debtLowEnough (a : LocalAuthority) : Prop := 2 * a.debt ≤ a.revenueSum3

/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 7 (vigor 1900-01-01). Exemption from the reduction: the three
conditions (a, b and c, no arrears) hold together. -/
def exempt (a : LocalAuthority) : Prop := priorReductionOk a ∧ debtLowEnough a ∧ a.hasArrears = false

/-- Source: Lei 83-C/2013 [decreto] art. 63 (vigor 1900-01-01). A municipality whose total debt at 31 December 2013 is more
than 2,25 times the average net current revenue of the three previous years (`4 * debt > 3 * sum`). -/
def veryIndebted (a : LocalAuthority) : Prop :=
  a.isMunicipality = true ∧ 3 * a.revenueSum3 < 4 * a.debt

open Classical in
/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 1 e art. 63 (vigor 1900-01-01). Minimum percentage of staff reduction
in 2014 compared with 31 December 2013: 0 when exempt (art. 62 n.º 7), 3 for very indebted municipalities (art. 63),
otherwise 2. -/
noncomputable def requiredReductionPct (a : LocalAuthority) : Nat :=
  if veryIndebted a then 3 else if exempt a then 0 else 2

open Classical in
/-- Source: Lei 83-C/2013 [decreto] art. 62 n.º 1, 7 e 8 e art. 63 (vigor 1900-01-01). Staff rule for 2014: a reduction by
the required percentage; an exempt authority must not raise staff above its 31 December 2013 level. -/
noncomputable def staffRuleMet (a : LocalAuthority) : Prop :=
  if exempt a ∧ ¬ veryIndebted a then a.staffNow ≤ a.staff2013 else reducedByAtLeast (requiredReductionPct a) a.staff2013 a.staffNow

open Classical in
/-- When the reduction of n.º 1 is not met, or the quarterly information was not given by the end of
the 3rd quarter, the State transfer is cut by the saving the required reduction would have
produced. An exempt authority has no reduction to make and loses nothing.

Source: Lei 83-C/2013 [decreto] art. 62 n.º 3, 4 e 7 (vigor 1900-01-01). -/
noncomputable def transferCut (a : LocalAuthority) (infoGivenByQ3 : Bool) (savings : Cents) :
    Cents :=
  if exempt a ∧ ¬ veryIndebted a then 0
  else if ¬ staffRuleMet a ∨ infoGivenByQ3 = false then savings else 0

/-- An exempt authority that goes from 100 to 101 workers breaks n.º 8 and loses nothing under
n.º 3. -/
example (s : Cents) :
    let a : LocalAuthority := ⟨true, 200, 100, 100, 100, 101, 0, 0, false⟩
    ¬ staffRuleMet a ∧ transferCut a true s = 0 := by
  intro a
  have he : exempt a ∧ ¬ veryIndebted a := by
    simp [a, exempt, priorReductionOk, debtLowEnough, veryIndebted]
  constructor
  · unfold staffRuleMet
    rw [if_pos he]
    simp [a]
  · unfold transferCut
    rw [if_pos he]

/-- A municipality above 2,25 times the average revenue can never be exempt (because 2,25 > 1,5): art. 63 never
conflicts with the exemption of art. 62 n.º 7 as long as revenue is not negative. -/
theorem very_indebted_not_exempt (a : LocalAuthority) (hr : 0 ≤ a.revenueSum3) (h : veryIndebted a) : ¬ exempt a := by
  intro he
  have := he.2.1
  have := h.2
  unfold debtLowEnough at *
  omega

/-- Debts between 1,5 and 2,25 times the average revenue get the ordinary 2 % rule with no exemption. -/
theorem middle_debt_two_percent (a : LocalAuthority) (h1 : a.revenueSum3 < 2 * a.debt)
    (h2 : 4 * a.debt ≤ 3 * a.revenueSum3) : requiredReductionPct a = 2 := by
  have h3 : ¬ veryIndebted a := by
    intro hv
    have := hv.2
    omega
  have h4 : ¬ exempt a := by
    intro he
    have := he.2.1
    unfold debtLowEnough at this
    omega
  simp [requiredReductionPct, h3, h4]

/-- The required reduction is at least 2 % unless the authority is exempt. -/
theorem required_ge_two_unless_exempt (a : LocalAuthority) (h : ¬ exempt a) : 2 ≤ requiredReductionPct a := by
  unfold requiredReductionPct
  split <;> simp_all

/-! ## Articles 64 and 65 -/

/-- Source: Lei 83-C/2013 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Requirements for an exceptional authorisation of
recruitment in a local authority: those of art. 48 n.º 2 b), d) e e) plus the recruitment is indispensable to meet the
legal public-service obligations (a) and the charges are budgeted (b). -/
structure LocalRecruitReqs where
  art48b : Bool
  art48d : Bool
  art48e : Bool
  indispensable : Bool
  budgeted : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 64 n.º 2 e art. 65 n.º 3 (vigor 1900-01-01). All five requirements hold. -/
def localRecruitReqsMet (r : LocalRecruitReqs) : Bool :=
  r.art48b && r.art48d && r.art48e && r.indispensable && r.budgeted

/-- Source: Lei 83-C/2013 [decreto] art. 64 n.º 1 e 2 (vigor 1900-01-01). A local authority cannot open recruitment
procedures aimed at candidates without a prior permanent public employment relationship, unless the deliberative body,
on proposal of the executive, authorises it with the requirements met and a maximum number of workers. -/
def localProcedureLawful (aimedAtOutsiders authorisedByDeliberative : Bool) (r : LocalRecruitReqs)
    (maxWorkers recruited : Nat) : Prop :=
  aimedAtOutsiders = false ∨ (authorisedByDeliberative = true ∧ localRecruitReqsMet r = true ∧ recruited ≤ maxWorkers)

/-- The final list is homologated within six months of the authorising deliberation, or of its
grounded renewal (`renovacao` is the day of the renewal).

Source: Lei 83-C/2013 [decreto] art. 64 n.º 3 (vigor 1900-01-01). -/
def localHomologationOnTime (deliberacao homologacao : Date) (renovacao : Option Date) : Bool :=
  decide (homologacao ≤ homologationDeadline deliberacao) ||
    renovacao.any (fun r =>
      decide (r ≤ homologacao) && decide (homologacao ≤ homologationDeadline r))

/-- A deliberation of 3 February 2014 gives until 4 August. A renewal of 1 August gives until
Monday, 2 February 2015, and no longer. -/
example :
    [4, 5].map (fun d => localHomologationOnTime ⟨2014, 2, 3⟩ ⟨2014, 8, d⟩ none) =
      [true, false] ∧
    [2, 3].map (fun d =>
      localHomologationOnTime ⟨2014, 2, 3⟩ ⟨2015, 2, d⟩ (some ⟨2014, 8, 1⟩)) = [true, false] := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 64 n.º 4 (vigor 1900-01-01). Contracts and appointments made in violation are
null (art. 48 n.º 4 to 6 applies) and the State transfer to the authority is cut by the amount spent on them. -/
def localViolationTransferCut (violated : Bool) (spent : Cents) : Cents := if violated then spent else 0

/-- Source: Lei 83-C/2013 [decreto] art. 64 n.º 7 (vigor 1900-01-01). Until the end of the month after each quarter, the
local authority informs the DGAL of the workers recruited. The last day is the last day of the month following the
quarter's end, or the next working day: `year`, quarter `q` (1 to 4). -/
def dgalReportDeadline (year q : Nat) : Date :=
  let m := 3 * q + 1
  passaFim (if 12 < m then ⟨year + 1, 1, 31⟩ else ⟨year, m, Date.daysInMonth year m⟩)

/-- Source: Lei 83-C/2013 [decreto] art. 65 n.º 1 e 2 (vigor 1900-01-01). The ban of art. 64 n.º 1 applies to
municipalities in saneamento or rutura (art. 57 Lei 73/2013) and to local authorities above the debt limit of art. 52 of
the same law; the exception is authorised by the Government members for finance and for local administration. -/
def art65Applies (saneamentoOrRutura aboveDebtLimit : Bool) : Bool := saneamentoOrRutura || aboveDebtLimit

/-- Source: Lei 83-C/2013 [decreto] art. 65 n.º 1 a 3 (vigor 1900-01-01). Lawfulness of opening a procedure aimed at
outsiders by an authority under art. 65: needs the authorisation of the Government members and the requirements of n.º 3;
the education-competences recruitment (n.º 7) does not need requirement b) of art. 48 n.º 2. -/
def art65ProcedureLawful (applies aimedAtOutsiders authorisedByGovernment educationTransfer : Bool) (r : LocalRecruitReqs)
    (maxWorkers recruited : Nat) : Prop :=
  applies = false ∨ aimedAtOutsiders = false ∨
    (authorisedByGovernment = true ∧ recruited ≤ maxWorkers ∧
      (r.art48d && r.art48e && r.indispensable && r.budgeted && (r.art48b || educationTransfer)) = true)

/-- Source: Lei 83-C/2013 [decreto] art. 65 n.º 6 e 7 (vigor 1900-01-01). Contracts made in violation are null (art. 48 n.º
4 to 6), except that education-transfer recruitment is not subject to this nullity. -/
def art65Null (violated educationTransfer : Bool) : Bool := violated && !educationTransfer

/-- Education-transfer recruitment can pass without requirement b) while ordinary recruitment cannot. -/
theorem art65_education_relaxes_b :
    art65ProcedureLawful true true true true ⟨false, true, true, true, true⟩ 5 3 ∧
    ¬ art65ProcedureLawful true true true false ⟨false, true, true, true, true⟩ 5 3 := by
  constructor <;> simp [art65ProcedureLawful]

/-- The 4th quarter is reported in January: Saturday, 31 January 2015, stays; Sunday, 31 January
2016, passes to 1 February. -/
example : dgalReportDeadline 2014 4 = ⟨2015, 1, 31⟩ ∧
    dgalReportDeadline 2015 4 = ⟨2016, 2, 1⟩ := by
  decide +kernel

/-! ## Article 69 -/

/-- Source: Lei 83-C/2013 [decreto] art. 69 n.º 2 (vigor 1900-01-01). The quarterly military staff information is due
by the 15th day of the month after the end of the quarter `q` (1 to 4) of `year`, or the next
working day. -/
def militaryReportDue (year q : Nat) : Date :=
  passaFim (if q = 4 then ⟨year + 1, 1, 15⟩ else ⟨year, 3 * q + 1, 15⟩)

/-- Source: Lei 83-C/2013 [decreto] art. 69 n.º 2 e 3 (vigor 1900-01-01). Due date, possibly changed by a despacho of the
Government members for finance and defence (`changed`). -/
def militaryReportDeadline (year q : Nat) (changed : Option Date) : Date :=
  match changed with
  | some d => passaFim d
  | none => militaryReportDue year q

/-- Whether, on the day `hoje`, the processes on military personnel sent by the branch of the Armed
Forces (or the GNR) that need the finance and defence opinion are processed: they are not once the
due date has passed and until the data are delivered (`entrega`).

Source: Lei 83-C/2013 [decreto] art. 69 n.º 2, 4 e 6 (vigor 1900-01-01). -/
def personnelFilesProcessed (due : Date) (entrega : Option Date) (hoje : Date) : Bool :=
  decide (hoje ≤ due) || entrega.any (fun d => decide (d ≤ hoje))

/-- A report delivered on the due date never blocks processing. -/
theorem on_time_not_blocked (due today : Date) :
    personnelFilesProcessed due (some due) today = true := by
  have h : today ≤ due ∨ due ≤ today := Nat.le_total today.key due.key
  simp [personnelFilesProcessed, h]

/-- A report not delivered, once the due date has passed, blocks processing. -/
theorem missing_report_blocks (due today : Date) (h : due < today) :
    personnelFilesProcessed due none today = false := by
  have : ¬ today ≤ due := Nat.not_le.mpr h
  simp [personnelFilesProcessed, this]

/-- Data for the 1st quarter of 2014, due on 15 April: undelivered, the files stop from the 16th;
delivered on the 16th, a day late, they are processed again from that day. -/
example : personnelFilesProcessed (militaryReportDue 2014 1) none ⟨2014, 4, 15⟩ = true ∧
    personnelFilesProcessed (militaryReportDue 2014 1) none ⟨2014, 4, 20⟩ = false ∧
    personnelFilesProcessed (militaryReportDue 2014 1) (some ⟨2014, 4, 16⟩) ⟨2014, 4, 20⟩ =
      true := by
  decide +kernel

/-- Sunday, 15 January 2017, passes to Monday. -/
example : militaryReportDue 2016 4 = ⟨2017, 1, 16⟩ := by decide +kernel

end Law.Acts.Lei_83_C_2013.P002
