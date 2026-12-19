import Law.Common

/-!
# SESARAM, E. P. E. (DLR 13/2019/M): decree art. 3 and statutes (anexo), batch 007

## Articles formalized
* decreto art. 3: emergency/permanent-care medical overtime: no overtime ceiling when needed for those services, but
  at most 48 h/week including overtime over a six-month reference period; payment by joint despacho; imperative.
* anexo art. 5: tutela thresholds (investments outside the budget above 2 % of statutory capital; loans, individual or
  accumulated, of at least 10 % of statutory capital).
* anexo art. 9: board of five; three-year mandate renewable at most three times; holdover until successors.
* anexo art. 10: competences of the board and which of them may be delegated (n.º 3).
* anexo art. 15: dismissal on imputable grounds (no indemnity) and at any time (indemnity capped at one year,
  less the salary of origin).
* anexo arts. 17, 18: clinical director and nurse-director: three-year commission, cessation with the board
  president, overtime of the clinical director (art. 17 n.º 9).
* anexo art. 19: supervisory board (3 + 1 alternate) and statutory auditor, three-year mandates renewable once.
* anexo art. 25: legal reserve of at least 20 % of each year's results.
* anexo art. 36: review after three years; regime of CT workers if the EPE status ceases.
* anexo art. 38: keeping the public-employment bond; 15-day option; more-favourable rule.
* anexo art. 38-A: consolidation of public-interest secondments (cumulative requirements, four years; 1 point per
  unevaluated year).

## Triaged
* anexo art. 24 (list of forecasting instruments; organisational).

## Modelling choices and readings
* Money in cents (`Cents`); percentages compared by cross-multiplication, exact.
* Decreto art. 3 n.º 1: "mais de 48 horas por semana ... num período de referência de seis meses" is read as an
  average over the reference period (weekly hours summed ≤ 48 × weeks). The per-week reading is also given;
  `art3_readings_differ` shows the two differ (a 60 h week offset by a 36 h week). Not a finding: averaging over a
  reference period is the ordinary sense of the phrase.
* Decreto art. 3 produces effects from 2019-07-01 (decreto art. 6 n.º 2, read in this session).
* Art. 15 n.º 4: indemnity = base salary for the months left in the mandate, at most 12; the salary of origin the
  manager may reoccupy is deducted month by month (positive part).
* Art. 36 n.º 1: "ao fim de três anos" counted from the entry into force of the decree, 2019-08-23 (decreto art. 6
  n.º 1, day after publication on 2019-08-22) -> 2022-08-23.
* Art. 38 n.º 2: "15 dias a contar da data da entrada em vigor do presente diploma" counted as nominal days; the start
  is a parameter. Read literally ("presente diploma" = DLR 13/2019/M) the deadline is 2019-09-07
  (`art38_literal_deadline`), before 2020-07-14, the date from which the current wording (DLR 23/2023/M art. 9)
  produces effects (DB note). The earlier wording is not in the DB, so this is a note only.
* Judgment calls (performance evaluation, gravity, "manifesta necessidade", favourable opinion, budget availability)
  are `Bool` inputs.

## Comparison with the Estatuto do Gestor Público da RAM (DLR 12/2010/M, read from the DB in this session)
* Art. 10 n.º 2 of DLR 12/2010/M caps consecutive renewals at three; art. 9 n.º 4 uses exactly that ceiling
  (`art9_within_egp_ceiling`).
* DLR 12/2010/M art. 21 n.º 2 grants the convenience-dismissal indemnity only after 12 consecutive months in office;
  art. 15 n.º 4 states no such minimum (`art15_vs_egp_minimum_service`). Art. 15 n.º 3 dismisses "nos termos da lei",
  which may import the EGP condition; note, not a finding.

## Notes
* Art. 10 n.º 1 lists 23 competences; n.º 3 makes 12 of them non-delegable (a-j, u, v), including e) (authorising
  overtime). `art10_delegable_count`.
* Art. 18 has no counterpart of art. 17 n.º 9 (overtime by the director continuing career duties); the nurse-director
  rule is silent, not contradictory.
* Art. 5 n.º 3: the investment threshold is strict ("superior a 2 %"), the loan threshold inclusive ("igual ou
  superior a 10 %"); `art5_boundaries`.

## Findings
None.
-/

namespace Law.Acts.DLR_13_2019_M.P007

open Law

/-! ## Decreto art. 3 — emergency medical work -/

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). Weekly ceiling of hours, overtime included. -/
def weeklyHoursCeiling : Nat := 48

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). Reference period in months. -/
def referencePeriodMonths : Nat := 6

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). The general overtime ceilings apply unless
the overtime is needed for the emergency / permanent-care services of SESARAM. -/
def overtimeCeilingApplies (neededForEmergencyServices : Bool) : Bool := !neededForEmergencyServices

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). Average reading: over the weeks of the six-month
reference period the total hours (overtime included) do not exceed 48 per week. -/
def compliesAverage (weeks : List Nat) : Bool :=
  weeks.foldl (· + ·) 0 ≤ weeklyHoursCeiling * weeks.length

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). Per-week reading (every week ≤ 48 h). -/
def compliesEveryWeek (weeks : List Nat) : Bool := weeks.all (· ≤ weeklyHoursCeiling)

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 4 (vigor 1900-01-01). The regime is imperative: whatever ceiling a
collective agreement or contract sets, the effective weekly ceiling is the statutory one. -/
def effectiveWeeklyCeiling (_agreementCeiling : Option Nat) : Nat := weeklyHoursCeiling

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Payment and conditions of emergency medical work
are set by the joint despacho (finance, public administration, health), issued after consulting the social partners
(n.º 3); here: payment terms are valid only if they come from such a despacho preceded by consultation. -/
def paymentTermsValid (byJointDespacho socialPartnersConsulted : Bool) : Bool :=
  byJointDespacho && socialPartnersConsulted

/-- Source: DLR 13/2019/M [decreto] art. 6 n.º 2 (vigor 1900-01-01). Art. 3 produces effects from 2019-07-01. -/
def art3EffectsFrom : Date := ⟨2019, 7, 1⟩

/-- Source: DLR 13/2019/M [decreto] art. 3 n.º 1 (vigor 1900-01-01). Whether a period of work starting on `d` is
covered by the regime. -/
def art3Covers (d : Date) : Bool := decide (art3EffectsFrom ≤ d)

/-- The per-week reading implies the average one. -/
theorem everyWeek_implies_average (weeks : List Nat) :
    compliesEveryWeek weeks = true → compliesAverage weeks = true := by
  unfold compliesEveryWeek compliesAverage
  induction weeks with
  | nil => simp
  | cons h t ih =>
    intro hall
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hall
    have iht := ih (by simpa using hall.2)
    simp only [decide_eq_true_eq] at iht ⊢
    simp only [List.foldl_cons, List.length_cons, Nat.zero_add]
    have key : ∀ (l : List Nat) (a : Nat), l.foldl (· + ·) a = a + l.foldl (· + ·) 0 := by
      intro l; induction l with
      | nil => intro a; simp
      | cons x xs ihx => intro a; simp only [List.foldl_cons, Nat.zero_add]; rw [ihx (a + x), ihx x]; omega
    rw [key]
    have := hall.1
    simp [weeklyHoursCeiling] at *
    rw [Nat.mul_add]; omega

/-- The two readings differ: one 60 h week offset by a 36 h week. -/
theorem art3_readings_differ :
    compliesAverage [60, 36] = true ∧ compliesEveryWeek [60, 36] = false := by decide

/-- Collective agreements cannot raise (or lower) the ceiling. -/
theorem art3_imperative (a b : Option Nat) : effectiveWeeklyCeiling a = effectiveWeeklyCeiling b := rfl

/-! ## Anexo art. 5 — tutela thresholds -/

/-- Source: DLR 13/2019/M [anexo] art. 5 n.º 3 f) (vigor 1900-01-01). Investments need tutelary authorisation when
their global amounts are not in the approved budgets and exceed 2 % of the statutory capital. -/
def investmentNeedsAuthorisation (capital amount : Cents) (inApprovedBudget : Bool) : Bool :=
  !inApprovedBudget && decide (amount * 100 > capital * 2)

/-- Source: DLR 13/2019/M [anexo] art. 5 n.º 3 g) (vigor 1900-01-01). Loans of a value, individual or accumulated,
equal to or above 10 % of the statutory capital need tutelary authorisation. -/
def loanNeedsAuthorisation (capital individual accumulated : Cents) : Bool :=
  decide (individual * 100 ≥ capital * 10) || decide (accumulated * 100 ≥ capital * 10)

/-- Strict 2 % for investments, inclusive 10 % for loans. -/
theorem art5_boundaries :
    investmentNeedsAuthorisation 100000 2000 false = false ∧
    investmentNeedsAuthorisation 100000 2001 false = true ∧
    loanNeedsAuthorisation 100000 10000 0 = true ∧
    loanNeedsAuthorisation 100000 9999 9999 = false := by decide

/-- Budgeted investments never need the art. 5 n.º 3 f) authorisation, whatever their size. -/
theorem art5_budgeted_free (c a : Cents) : investmentNeedsAuthorisation c a true = false := by
  simp [investmentNeedsAuthorisation]

/-! ## Anexo art. 9 — board -/

/-- Source: DLR 13/2019/M [anexo] art. 9 n.º 1 (vigor 2020-07-14). President, vice-president and three members. -/
def boardSize : Nat := 1 + 1 + 3

/-- Source: DLR 13/2019/M [anexo] art. 9 n.º 4 (vigor 2020-07-14). Mandate length in years. -/
def boardMandateYears : Nat := 3

/-- Source: DLR 13/2019/M [anexo] art. 9 n.º 4 (vigor 2020-07-14). Maximum number of renewals. -/
def boardMaxRenewals : Nat := 3

/-- Source: DLR 13/2019/M [anexo] art. 9 n.º 4 (vigor 2020-07-14). A further mandate may be granted after `served`
mandates only while renewals remain. -/
def boardMayRenew (served : Nat) : Bool := decide (1 ≤ served ∧ served ≤ boardMaxRenewals)

/-- Source: DLR 13/2019/M [anexo] art. 9 n.º 4 (vigor 2020-07-14). A member stays in office after the end of the
mandate until the new holders are designated, unless they resign. -/
def boardMemberInOffice (mandateRunning successorsDesignated resigned : Bool) : Bool :=
  !resigned && (mandateRunning || !successorsDesignated)

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 2 (vigor 2014-02-01). Ceiling of consecutive renewals in the same
public company, under the Madeira public-manager statute. -/
def egpMaxRenewals : Nat := 3

/-- The board may serve at most four consecutive mandates, 12 years, and this uses exactly the EGP ceiling. -/
theorem art9_within_egp_ceiling :
    boardMaxRenewals ≤ egpMaxRenewals ∧ (boardMaxRenewals + 1) * boardMandateYears = 12 ∧ boardSize = 5 := by
  decide

theorem art9_no_fifth_mandate : boardMayRenew 4 = false ∧ boardMayRenew 3 = true := by decide

/-! ## Anexo art. 10 — competences and delegation -/

/-- The alíneas of art. 10 n.º 1. -/
inductive BoardPower
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w
  deriving DecidableEq, Repr

def BoardPower.all : List BoardPower :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q, .r, .s, .t, .u, .v, .w]

/-- Source: DLR 13/2019/M [anexo] art. 10 n.º 3 (vigor 2020-07-14). The board may delegate its competences in its
members or other management staff, except those in alíneas a) to j), u) and v) of n.º 1. -/
def delegable : BoardPower → Bool
  | .a | .b | .c | .d | .e | .f | .g | .h | .i | .j | .u | .v => false
  | _ => true

/-- Source: DLR 13/2019/M [anexo] art. 10 n.º 3 (vigor 2020-07-14). A delegated act is valid only if the power is
delegable and the limits and conditions were set in the minutes. -/
def delegationValid (pw : BoardPower) (limitsInMinutes : Bool) : Bool := delegable pw && limitsInMinutes

/-- 23 competences, 11 delegable, 12 reserved; overtime authorisation (e) is reserved. -/
theorem art10_delegable_count :
    BoardPower.all.length = 23 ∧ (BoardPower.all.filter delegable).length = 11 ∧ delegable .e = false := by
  decide

/-! ## Anexo art. 15 — dismissal -/

/-- Grounds of dismissal. -/
inductive DismissalGround
  /-- n.º 1: one of the imputable situations a)-d). -/
  | imputable
  /-- n.º 3: at any time, regardless of grounds. -/
  | anyTime
  deriving DecidableEq, Repr

/-- Source: DLR 13/2019/M [anexo] art. 15 n.º 1 (vigor 1900-01-01). Dismissal under n.º 1 needs one of a)-d) to be
individually imputable to the member. -/
def imputableGroundExists (negativeEvaluation seriousViolation incompatibilityBreach secrecyBreach
    individuallyImputable : Bool) : Bool :=
  individuallyImputable &&
    (negativeEvaluation || seriousViolation || incompatibilityBreach || secrecyBreach)

/-- Source: DLR 13/2019/M [anexo] art. 15 n.º 2 (vigor 1900-01-01). Dismissal on n.º 1 grounds requires prior hearing
and reasoning. -/
def imputableDismissalValid (groundExists priorHearing reasoned : Bool) : Bool :=
  groundExists && priorHearing && reasoned

/-- Source: DLR 13/2019/M [anexo] art. 15 n.os 2, 4 (vigor 1900-01-01). Indemnity: none on n.º 1 grounds; at any time,
the base salary for the months left in the mandate, at most 12, less (per month) the salary of the post of origin the
manager is entitled to reoccupy. -/
def dismissalIndemnity (g : DismissalGround) (monthlyBase : Cents) (monthsLeft : Nat)
    (originSalary : Option Cents) : Cents :=
  match g with
  | .imputable => 0
  | .anyTime =>
    let perMonth := match originSalary with
      | none => monthlyBase
      | some o => max 0 (monthlyBase - o)
    perMonth * (min monthsLeft 12 : Nat)

/-- Source: DLR 12/2010/M [corpo] art. 21 n.º 2 (vigor 2014-02-01). Under the EGP the convenience-dismissal
indemnity requires at least 12 consecutive months in office. -/
def egpMinMonthsServed : Nat := 12

/-- Source: DLR 12/2010/M [corpo] art. 21 n.º 2 (vigor 2014-02-01). EGP indemnity (without the n.º 3 reductions):
base salary for the months left, capped at 12, if at least 12 months were served. -/
def egpIndemnity (monthlyBase : Cents) (monthsLeft monthsServed : Nat) : Cents :=
  if egpMinMonthsServed ≤ monthsServed then monthlyBase * (min monthsLeft 12 : Nat) else 0

/-- The indemnity never exceeds one year of base salary (salaries nonnegative). -/
theorem art15_cap (b : Cents) (hb : 0 ≤ b) (m : Nat) (o : Option Cents)
    (ho : ∀ x, o = some x → 0 ≤ x) :
    dismissalIndemnity .anyTime b m o ≤ b * 12 := by
  have hm : ((min m 12 : Nat) : Int) ≤ 12 := by have := Nat.min_le_right m 12; omega
  have h0 : (0 : Int) ≤ ((min m 12 : Nat) : Int) := by omega
  have hp : ∀ q : Int, q ≤ b → q * ((min m 12 : Nat) : Int) ≤ b * 12 :=
    fun q hq => Int.mul_le_mul hq hm h0 hb
  cases o with
  | none => exact hp b (Int.le_refl b)
  | some x =>
    have hx : (0 : Int) ≤ x := ho x rfl
    have hb' : (0 : Int) ≤ b := hb
    apply hp
    simp only [Int.max_def]; split <;> omega

/-- Two members dismissed at any time with 6 months served and 24 months left: the statute pays 12 months, the
EGP reading pays nothing (12-month minimum service). -/
theorem art15_vs_egp_minimum_service :
    dismissalIndemnity .anyTime 500000 24 none = 6000000 ∧ egpIndemnity 500000 24 6 = 0 := by decide

theorem art15_imputable_no_indemnity (b : Cents) (m : Nat) (o : Option Cents) :
    dismissalIndemnity .imputable b m o = 0 := rfl

/-! ## Anexo arts. 17, 18 — clinical director and nurse-director -/

/-- Source: DLR 13/2019/M [anexo] art. 17 n.º 1 (vigor 2020-07-14). Commission of service of the clinical director,
in years; art. 18 n.º 1 sets the same for the nurse-director. -/
def technicalDirectorCommissionYears : Nat := 3

/-- Source: DLR 13/2019/M [anexo] art. 17 n.º 1 (vigor 2020-07-14). The clinical director must be a doctor working
at SESARAM, of recognised merit and suitable profile, proposed by the board president. -/
def clinicalDirectorEligible (isDoctor worksAtSesaram meritAndProfile proposedByPresident : Bool) : Bool :=
  isDoctor && worksAtSesaram && meritAndProfile && proposedByPresident

/-- Source: DLR 13/2019/M [anexo] art. 18 n.º 1 (vigor 2020-07-14). Same, for the nurse-director (a nurse working at
SESARAM). -/
def nurseDirectorEligible (isNurse worksAtSesaram meritAndProfile proposedByPresident : Bool) : Bool :=
  isNurse && worksAtSesaram && meritAndProfile && proposedByPresident

/-- Source: DLR 13/2019/M [anexo] art. 17 n.os 1, 5 (vigor 2020-07-14); art. 18 n.os 1, 4 (vigor 2020-07-14).
A technical director is in office while the commission runs (`yearsElapsed` whole years since designation) and the
board president has not ceased functions. -/
def technicalDirectorInOffice (yearsElapsed : Nat) (presidentCeased : Bool) : Bool :=
  decide (yearsElapsed < technicalDirectorCommissionYears) && !presidentCeased

/-- Source: DLR 13/2019/M [anexo] art. 17 n.os 8, 9 (vigor 2020-07-14). The clinical director may do overtime,
on-call and call-out work only if he keeps his medical-career duties and there is manifest need of the service. -/
def clinicalDirectorMayDoOvertime (keepsCareerDuties manifestNeed : Bool) : Bool :=
  keepsCareerDuties && manifestNeed

/-- Source: DLR 13/2019/M [anexo] art. 17 n.º 9 (vigor 2020-07-14). That work is paid at the rate of the original
career category (`categoryRate`, cents per hour), plus any career allowances. -/
def clinicalDirectorOvertimePay (keepsCareerDuties manifestNeed : Bool) (hours : Nat)
    (categoryRate allowances : Cents) : Cents :=
  if clinicalDirectorMayDoOvertime keepsCareerDuties manifestNeed then categoryRate * hours + allowances else 0

/-- The president's departure ends both technical directors' functions, whatever is left of the commission. -/
theorem directors_fall_with_president (y : Nat) : technicalDirectorInOffice y true = false := by
  simp [technicalDirectorInOffice]

/-! ## Anexo art. 19 — supervisory board and auditor -/

/-- Source: DLR 13/2019/M [anexo] art. 19 n.º 2 (vigor 1900-01-01). Three effective members and one alternate. -/
def supervisoryEffective : Nat := 3
/-- Source: DLR 13/2019/M [anexo] art. 19 n.º 2 (vigor 1900-01-01). One alternate member. -/
def supervisoryAlternates : Nat := 1

/-- Source: DLR 13/2019/M [anexo] art. 19 n.os 3, 4 (vigor 1900-01-01). Mandate of the supervisory board and of the
auditing firm, in years, renewable once. -/
def supervisoryMandateYears : Nat := 3
/-- Source: DLR 13/2019/M [anexo] art. 19 n.os 3, 4 (vigor 1900-01-01). Renewable a single time. -/
def supervisoryMaxRenewals : Nat := 1

/-- Source: DLR 13/2019/M [anexo] art. 19 n.º 1 (vigor 1900-01-01). The auditing firm must be registered with the
CMVM and none of its ROCs may sit on the supervisory board. -/
def auditorEligible (registeredCMVM memberOfSupervisoryBoard : Bool) : Bool :=
  registeredCMVM && !memberOfSupervisoryBoard

/-- Source: DLR 13/2019/M [anexo] art. 19 n.º 6 (vigor 1900-01-01). Holdover after the end of the mandate until new
holders are designated or the Government declares the cessation. -/
def supervisoryInOffice (mandateRunning successorsDesignated cessationDeclared : Bool) : Bool :=
  mandateRunning || (!successorsDesignated && !cessationDeclared)

/-- Supervisory tenure is capped at 6 years against 12 for the board it supervises. -/
theorem art19_tenure_vs_board :
    (supervisoryMaxRenewals + 1) * supervisoryMandateYears = 6 ∧
    (supervisoryMaxRenewals + 1) * supervisoryMandateYears < (boardMaxRenewals + 1) * boardMandateYears := by
  decide

/-! ## Anexo art. 25 — reserves -/

/-- Source: DLR 13/2019/M [anexo] art. 25 n.º 2 (vigor 1900-01-01). Minimum percentage of each year's results to the
legal reserve. -/
def legalReservePercent : Int := 20

/-- Source: DLR 13/2019/M [anexo] art. 25 n.º 2 (vigor 1900-01-01). The allocation complies when it is at least 20 %
of the year's results (no allocation is required for a loss). -/
def legalReserveComplies (results allocation : Cents) : Bool :=
  decide (0 ≤ allocation) && decide (allocation * 100 ≥ max 0 results * legalReservePercent)

/-- Source: DLR 13/2019/M [anexo] art. 25 n.º 3 (vigor 1900-01-01). The legal reserve may be used to cover losses:
the amount used is limited by the reserve balance. -/
def legalReserveUseForLoss (balance loss : Cents) : Cents := max 0 (min balance loss)

/-- In a loss year a zero allocation complies; in a profit year it does not. -/
theorem art25_loss_year (r : Int) : legalReserveComplies r 0 = decide (r ≤ 0) := by
  unfold legalReserveComplies legalReservePercent
  by_cases h : r ≤ 0
  · have hm : max 0 r = 0 := Int.max_eq_left h
    simp [hm, h]
  · have hm : max 0 r = r := Int.max_eq_right (by omega)
    simp [hm, h]; omega

/-! ## Anexo art. 36 — experimental regime -/

/-- Source: DLR 13/2019/M [decreto] art. 6 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication
(DR of 2019-08-22). -/
def decreeInForce : Date := Date.addDays ⟨2019, 8, 22⟩ 1

/-- Source: DLR 13/2019/M [anexo] art. 36 n.º 1 (vigor 1900-01-01). The statutes are reviewed after three years. -/
def reviewDue : Date := ⟨decreeInForce.y + 3, decreeInForce.m, decreeInForce.d⟩

/-- Regime applicable to a CT worker if the EPE status ceases. -/
inductive PostCessationRegime | publicFunctions | labourCode
  deriving DecidableEq, Repr

/-- Source: DLR 13/2019/M [anexo] art. 36 n.º 2 (vigor 1900-01-01). Workers in the situation of art. 37 n.º 2 get the
public-functions regime unless they opt for the Labour Code; all others keep the Labour Code. -/
def postCessationRegime (inArt37n2 optsForLabourCode : Bool) : PostCessationRegime :=
  if inArt37n2 && !optsForLabourCode then .publicFunctions else .labourCode

theorem art36_review_date : reviewDue = ⟨2022, 8, 23⟩ := by decide +kernel

/-! ## Anexo art. 38 — public-employment bond -/

/-- Source: DLR 13/2019/M [anexo] art. 38 n.º 2 (vigor 2023-06-29). Days to declare the option for the former public
bond, counted from the entry into force of the diploma. -/
def optionDays : Nat := 15

/-- Source: DLR 13/2019/M [anexo] art. 38 n.º 2 (vigor 2023-06-29). The option is valid if made by express
declaration within 15 days from `start` (the entry into force). -/
def optionTimely (start declared : Date) (express : Bool) : Bool :=
  express && decide (start ≤ declared) && decide (declared ≤ Date.addDays start optionDays)

/-- Source: DLR 13/2019/M [anexo] art. 38 n.º 1 (vigor 2023-06-29). Workers of n.º 1 keep the public bond unless they
opt, at any time, for the individual labour contract. -/
def keepsPublicBond (optedForCIT : Bool) : Bool := !optedForCIT

/-- Source: DLR 13/2019/M [anexo] art. 38 n.º 5 (vigor 2023-06-29). On a career change with no public-law equivalent,
the former regime is kept if more favourable to the worker. Values are a favourability score of each regime. -/
def regimeAfterCareerChange (hasPublicEquivalent : Bool) (formerValue publicValue : Int) : Int :=
  if !hasPublicEquivalent && formerValue > publicValue then formerValue else publicValue

/-- Literal reading ("presente diploma" = DLR 13/2019/M): the 15 days ended on 2019-09-07, before 2020-07-14, the
date from which the current wording produces effects. -/
theorem art38_literal_deadline :
    Date.addDays decreeInForce optionDays = ⟨2019, 9, 7⟩ ∧
    Date.addDays decreeInForce optionDays < (⟨2020, 7, 14⟩ : Date) := by decide +kernel

/-! ## Anexo art. 38-A — consolidation of secondments -/

/-- Source: DLR 13/2019/M [anexo] art. 38-A n.º 1 d) (vigor 2023-06-29). Minimum uninterrupted duration of the
public-interest secondment, in years. -/
def secondmentMinYears : Nat := 4

/-- Source: DLR 13/2019/M [anexo] art. 38-A n.º 1 (vigor 2023-06-29). Cumulative requirements for consolidating the
secondment: agreement of all parties, budget, favourable opinion of the finance member, and at least four
uninterrupted years (the fourth anniversary of `start` reached by `today`). -/
def mayConsolidate (allPartiesAgree budget favourableOpinion : Bool) (start today : Date) (interrupted : Bool) :
    Bool :=
  allPartiesAgree && budget && favourableOpinion && !interrupted &&
    decide ((⟨start.y + secondmentMinYears, start.m, start.d⟩ : Date) ≤ today)

/-- Source: DLR 13/2019/M [anexo] art. 38-A n.º 4 (vigor 2023-06-29). One point per year not evaluated, definitively
and without substitution. -/
def pointsForUnevaluatedYears (unevaluatedYears : Nat) : Nat := unevaluatedYears

/-- Source: DLR 13/2019/M [anexo] art. 38-A n.º 3 (vigor 2023-06-29). A post added to the staff map ceases to exist when
it becomes vacant. -/
def addedPostExists (vacant : Bool) : Bool := !vacant

/-- One day short of four years blocks consolidation even if all other requirements hold. -/
theorem art38A_four_years :
    mayConsolidate true true true ⟨2019, 7, 1⟩ ⟨2023, 6, 30⟩ false = false ∧
    mayConsolidate true true true ⟨2019, 7, 1⟩ ⟨2023, 7, 1⟩ false = true := by decide +kernel

end Law.Acts.DLR_13_2019_M.P007
