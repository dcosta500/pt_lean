import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 498/1972 (Estatuto da Aposentação), Parte I, capítulos I a V: quotas, contribuições, contagem, condições de aposentação, pensão

## Articles formalized
4 (idade máxima de inscrição, períodos de outros regimes, tempo parcial, pensão mínima), 5 (quota de 6 %, acumulação, arredondamento),
6-A (contribuição das entidades), 7 and 8 (calendário mensal da relação contributiva), 13 (regularização de quotas), 16 (prestações),
18 (desconto na pensão), 21 (restituição), 32 (pré-reforma e outros casos de contagem), 37, 37-A, 37-B (condições de aposentação),
39 (requerimento), 40 (antigo subscritor), 51 (remuneração relevante), 53 (cálculo da pensão), 56 (aposentação compulsiva), 57 (deduções e
arredondamento), 58 (efeitos de alteração da pensão), 63-A (entrega de encargos), 68 (prescrição), 72-A (estorno após óbito),
76 (penas disciplinares a aposentados).

## Modelling choices and readings
* Money is `Cents`. Articles 5, 13, 21 and 57 are written in escudos ("$50", "10$00", "5000$00"); for those, `Cents` means centavos
  of escudo (1 escudo = 100 units) and nothing is converted to euros. Art. 16 n.º 1 is written in euros (`5000` = € 50).
  Rates are milli-percent (6 % = `6000`). Exact products are kept in units of 10⁻⁵ of the money unit (`Law.scaled`) when the
  statute rounds (art. 5 n.º 3).
* Ages and service are in months (`Nat`); a statutory "N anos" is `12 * N`. Everything that the statute leaves to a medical
  exam, a disciplinary decision or another act (incapacidade, pena expulsiva, limite de idade, idade normal de acesso à pensão de
  velhice, quota para a pensão de sobrevivência, IAS-like values) is an input.
* Interest ("juros à taxa de 4 por cento ao ano", art. 13 and 21) is read as simple interest, by month/12 (art. 13) or day/365 (art. 21);
  the statute does not say.
* Art. 37 n.º 2: "por cada ano civil que exceda os 40 anos de serviço efetivo" is read as each full year of effective service
  beyond 40 (`months / 12 - 40`). The 60-year floor is applied only when the normal age is above it.
* Art. 37 n.º 2 (literal reading `art37n2Literal`): it has no minimum service. Reading B (`art37n2WithMinimum`) adds the 15 years of n.º 1.
* Art. 37-A n.º 3: the reference age is the "idade pessoal" of art. 37 n.º 2, which equals the normal age when the subscriber has not
  more than 40 years of effective service.
* Art. 16 n.º 1/2: the cumulative reading is encoded: even in the extended-instalment case every instalment must also reach the minimum
  instalment of n.º 1 and the quota of n.º 2. The minimum instalment is a parameter because n.º 6 lets the Minister change it.
* Art. 21 n.º 1: interest runs from the request or from the date the Caixa learned of the irregularity; two readings
  (`earlier`, `later`) are encoded.
* Art. 56: "por cada ano de antecipação" has two readings (whole years only, or pro rata by month).
* Art. 40 n.º 3: the pension can only start once the sentence has been served; the 2-year wait of n.º 2 is then not added.
* Art. 32 n.º 3: applied per period, by the age of the subscriber during that period.
* The fixed dates for an act (art. 7 n.º 2, art. 8 n.ºs 1 and 3, art. 63-A) pass from a Sunday or
  holiday to the next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a
  Saturday does not move them. The other reading, that the named day is the last one even then, is
  not followed. The list of art. 7 n.º 3 turns definitive on the passed day. Day 19 of art. 7 n.º 1
  ("No dia 19") ends no period and is kept. Municipal holidays are not in the calendar.
* The limitations of art. 21 n.ºs 3 and 4 and of art. 68 n.ºs 1 and 2 pass from a Sunday or
  holiday too (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296), because the right is
  claimed by an act. The other reading: a prescription is a duration, and its end does not pass.
  The periods of the other articles are not moved.

## Findings
None firm. Observation only (reading-dependent, not claimed as a defect of the law):
* `art37n1_implies_n2_literal`, `art37n2_literal_needs_no_service`: on the literal text of art. 37 n.º 2, anyone who reaches the normal age
  (with 0 months of service) satisfies "idade pessoal" and so may retire, which makes the 15 years of n.º 1 pointless. This depends
  on reading n.º 2 as free-standing; if "ainda" imports the n.º 1 service requirement the problem disappears
  (`art37n2WithMinimum`).

## Left out
Art. 6-A n.º 4 (use of saldos de gerência, referring to another act), the content of art. 15, 17, 19, 43 and 101 (not in this batch),
and organisational parts of art. 7 and 8 (código de utilizador, canal de pagamento, modalidades fixadas pelo conselho directivo).
-/

namespace Law.Acts.DL_498_1972.P001

open Law

/-- `omega` after unfolding the `Cents`/`Rate` abbreviations, which `omega` does not see through. -/
macro "omegaT" : tactic => `(tactic| ((try simp only [Law.Rate, Law.Cents] at *); all_goals omega))

/-! ## Date helpers -/

theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl
theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl


/-- Add `k` calendar months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months (truncating at year 0), clamping the day. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `n` calendar years (same day, clamped). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- Same day-of-month in the next month is not needed; this gives day `d` of the month after `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date := if m = 12 then ⟨y + 1, 1, d⟩ else ⟨y, m + 1, d⟩

/-! ## Art. 4 -/

/-- Source: DL 498/1972 [corpo] art. 4 n.º 1 (vigor 2019-06-29). A subscriber aged `age` months at enrolment can enrol iff they can complete 5 years (60 months) of service before the legal age limit of the post. -/
abbrev canEnrol (age limitAge : Nat) : Prop := age + 60 ≤ limitAge

/-- Source: DL 498/1972 [corpo] art. 4 n.º 1 (vigor 2019-06-29). Maximum enrolment age in months: the age limit of the post minus 5 years of service. -/
def maxEnrolmentAge (limitAge : Nat) : Nat := limitAge - 60

theorem canEnrol_iff_le_max (age limitAge : Nat) (h : 60 ≤ limitAge) :
    canEnrol age limitAge ↔ age ≤ maxEnrolmentAge limitAge := by
  unfold canEnrol maxEnrolmentAge; omegaT

/-- The effects listed in art. 4 n.º 2 a) to d). -/
inductive Effect
  | guaranteePeriod   -- a) prazo de garantia
  | retirementConditions -- b) condições de aposentação ou reforma
  | bonusRate         -- c) taxa de bonificação
  | minimumPension    -- d) pensão mínima
  deriving DecidableEq, Repr

/-- The kinds of other social-protection regimes listed in art. 4 n.º 3. -/
inductive OtherRegime
  | general            -- regime geral de segurança social
  | special            -- regimes especiais de segurança social
  | funds              -- caixas de reforma ou previdência ainda subsistentes
  | bankingSubstitute  -- regime substitutivo do setor bancário (IRCT)
  | foreignOrInternational -- regimes estrangeiros ou internacionais
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 4 n.º 3 (vigor 2019-06-29). A regime counts as "outro regime de proteção social" iff it is one of the listed kinds and (read as qualifying every kind) it protects both invalidez and velhice. -/
def isOtherRegime (_r : OtherRegime) (protectsInvalidity protectsOldAge : Bool) : Bool :=
  protectsInvalidity && protectsOldAge

/-- Source: DL 498/1972 [corpo] art. 4 n.º 2 (vigor 2019-06-29). Months of a period in another regime that count, for every effect a) to d): only the part not overlapping periods in the convergent regime. -/
def relevantOtherMonths (otherMonths overlapMonths : Nat) : Nat := otherMonths - overlapMonths

/-- Source: DL 498/1972 [corpo] art. 4 n.º 2 (vigor 2019-06-29). Whether a counted period is relevant for effect `e`: all four effects accept it (as long as the regime qualifies under n.º 3). -/
def relevantFor (_e : Effect) (qualifying : Bool) : Bool := qualifying

theorem overlap_never_counted_twice (o v : Nat) : relevantOtherMonths o v + min o v = o := by
  unfold relevantOtherMonths; omegaT

/-- Source: DL 498/1972 [corpo] art. 4 n.º 4 (vigor 2019-06-29). Part-time posts count as full time only for enrolment in the Caixa (`forEnrolment`), not for other purposes. -/
def countsAsFullTime (partTime forEnrolment : Bool) : Bool := !partTime || forEnrolment

/-- Source: DL 498/1972 [corpo] art. 4 n.º 5 (vigor 2019-06-29). The minimum pension raises the pension only when the retiree's pensions in total (`otherPensionsTotal`, 0 if none) are below the minimum pension due on the CGA service alone. -/
abbrev minimumPensionApplies (otherPensionsTotal minPensionFromCGA : Cents) : Prop :=
  otherPensionsTotal < minPensionFromCGA

/-- Source: DL 498/1972 [corpo] art. 4 n.º 5 (vigor 2019-06-29). Resulting pension: raised to the minimum when it applies, else unchanged. -/
def pensionAfterMinimum (otherPensionsTotal minPensionFromCGA : Cents) : Cents :=
  if minimumPensionApplies otherPensionsTotal minPensionFromCGA then minPensionFromCGA else otherPensionsTotal

theorem pensionAfterMinimum_ge (o m : Int) : m ≤ pensionAfterMinimum o m ∨ m ≤ o := by
  unfold pensionAfterMinimum minimumPensionApplies; split <;> omegaT

theorem pensionAfterMinimum_ge_other (o m : Int) : o ≤ pensionAfterMinimum o m := by
  unfold pensionAfterMinimum minimumPensionApplies; split <;> omegaT

theorem pensionAfterMinimum_exact (o m : Int) : pensionAfterMinimum o m = max o m := by
  unfold pensionAfterMinimum minimumPensionApplies; split <;> omegaT

/-! ## Art. 5 -/

/-- Round an amount given in 10⁻⁵ of a money unit to whole escudos, expressed in centavos (multiples of 100): fractions below 50 centavos down, from 50 up. -/
def roundEscudoScaled (v : Int) : Int := (v + 50 * 100000) / (100 * 100000) * 100

/-- Source: DL 498/1972 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Round a centavo amount to whole escudos: by default if the fraction is below $50, by excess if it is $50 or more. -/
def roundToEscudo (c : Cents) : Cents := roundEscudoScaled (c * 100000)

/-- Source: DL 498/1972 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Monthly quota: 6 % of the remuneration of the post for the time served in the month (the input is that remuneration), exact in 10⁻⁵ centavos. -/
def quotaExact (remuneration : Cents) : Int := scaled remuneration 6000

/-- Source: DL 498/1972 [corpo] art. 5 n.º 1 and n.º 3 (vigor 1900-01-01). Monthly quota in centavos, rounded to whole escudos. -/
def quota (remuneration : Cents) : Cents := roundEscudoScaled (quotaExact remuneration)

theorem roundEscudo_multiple (v : Int) : roundEscudoScaled v % 100 = 0 := by
  unfold roundEscudoScaled; omegaT

theorem roundEscudo_close (v : Int) :
    roundEscudoScaled v * 100000 ≤ v + 50 * 100000 ∧ v - 50 * 100000 < roundEscudoScaled v * 100000 := by
  unfold roundEscudoScaled; omegaT

/-- A post held in accumulation: its remuneration and its order of enrolment (lower = enrolled first). -/
structure Post where
  remuneration : Int
  enrolmentOrder : Nat
  deriving Repr

/-- Source: DL 498/1972 [corpo] art. 5 n.º 2 a) (vigor 1900-01-01). `a` ranks before `b`: higher remuneration, or equal remuneration and earlier enrolment. -/
def Post.before (a b : Post) : Bool :=
  decide (b.remuneration < a.remuneration) ||
    (a.remuneration == b.remuneration && decide (a.enrolmentOrder < b.enrolmentOrder))

/-- Source: DL 498/1972 [corpo] art. 5 n.º 2 a) (vigor 1900-01-01). The principal post of an accumulation. -/
def principal (p : Post) (rest : List Post) : Post :=
  rest.foldl (fun best x => if x.before best then x else best) p

/-- Source: DL 498/1972 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Posts on which the quota is due: the principal one (a), or all of them when the law allows retirement on them simultaneously or the time does not overlap (b). -/
def quotaPosts (p : Post) (rest : List Post) (allCount : Bool) : List Post :=
  if allCount then p :: rest else [principal p rest]

theorem before_asymm (a b : Post) : ¬ (a.before b = true ∧ b.before a = true) := by
  unfold Post.before; simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]; omegaT

theorem before_total (a b : Post) (h : a.enrolmentOrder ≠ b.enrolmentOrder) :
    a.before b = true ∨ b.before a = true := by
  unfold Post.before; simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]; omegaT

/-! ## Art. 6-A -/

/-- Entity kinds distinguished by art. 6-A. -/
inductive EntityKind
  | ordinary
  | pensionsTransferred   -- n.º 2 a)
  | survivorPensionOnly   -- n.º 2 b)
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 6-A n.º 1 and n.º 2 (vigor 2015-01-01). Monthly contribution rate in milli-percent: 23,75 % by default; the general-regime employer rate (parameter) for entities whose pension liabilities were transferred; 3,75 % for entities whose staff is covered only for survivors' pensions. -/
def contributionRate (generalEmployerRate : Rate) : EntityKind → Rate
  | .ordinary => 23750
  | .pensionsTransferred => generalEmployerRate
  | .survivorPensionOnly => 3750

/-- Source: DL 498/1972 [corpo] art. 6-A n.º 1 (vigor 2015-01-01). Monthly contribution, exact in 10⁻⁵ cents, on the remuneration subject to quota. -/
def contribution (g : Rate) (k : EntityKind) (remunerationSubjectToQuota : Cents) : Int :=
  scaled remunerationSubjectToQuota (contributionRate g k)

/-- Source: DL 498/1972 [corpo] art. 6-A n.º 3 (vigor 2015-01-01). The contribution is delivered with the quotas: compliant iff delivered on the same date. -/
def deliveredWithQuotas (contributionDate quotaDate : Date) : Bool := contributionDate == quotaDate

/-- Source: DL 498/1972 [corpo] art. 6-A n.º 5 (vigor 2015-01-01). Private higher-education entities whose staff is in the general regime for other contingencies: the rate they bear as employers in the general regime is deducted from the n.º 1 rate ("À taxa ... prevista no n.º 1 ... é deduzida a suportada"; no floor is stated, so the result may be negative). -/
def privateEducationGeneralRegimeRate (generalEmployerRate : Rate) : Rate := 23750 - generalEmployerRate

theorem survivorOnly_lt_ordinary (g : Int) : contributionRate g .survivorPensionOnly < contributionRate g .ordinary := by
  show (3750 : Int) < 23750; decide

theorem privateEducation_negative_when_general_rate_higher (g : Int) (h : 23750 < g) :
    privateEducationGeneralRegimeRate g < 0 := by
  unfold privateEducationGeneralRegimeRate; omegaT

/-! ## Art. 7 and 8 -/

/-- Source: DL 498/1972 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The Caixa publishes the provisional contribution list of month `(y, m)` on day 19 of that month. -/
def provisionalPublication (y m : Nat) : Date := ⟨y, m, 19⟩

/-- The day art. 7 n.º 2 names: day 6 of the following month. -/
def confirmationNamedDay (y m : Nat) : Date := dayOfNextMonth y m 6

/-- Source: DL 498/1972 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Last day for the service to amend and confirm: day 6 of the following month. -/
def confirmationDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (confirmationNamedDay y m)

/-- Source: DL 498/1972 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The list becomes definitive on the day it is confirmed (if within the deadline) or, failing intervention, on the last day available. -/
def becomesDefinitive (y m : Nat) (confirmed : Option Date) : Date :=
  match confirmed with
  | some d => if d ≤ confirmationDeadline y m then d else confirmationDeadline y m
  | none => confirmationDeadline y m

/-- The next day 7 on or after the day the list became definitive. -/
def infoNamedDay (definitive : Date) : Date :=
  if definitive.d ≤ 7 then ⟨definitive.y, definitive.m, 7⟩
  else dayOfNextMonth definitive.y definitive.m 7

/-- The day art. 8 n.º 3 names: day 15 of the month of the list (`emission`). -/
def paymentNamedDay (emission : Date) : Date := ⟨emission.y, emission.m, 15⟩

/-- Source: DL 498/1972 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The Caixa publishes the amount to deliver by day 7 of each month: the next day 7 on or after the date the list became definitive. -/
def infoDeadline (definitive : Date) : Date := Law.Prazos.passaFim (infoNamedDay definitive)

/-- Source: DL 498/1972 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Entities deliver the value of the definitive list by day 15 of the month in which it is issued (`emission`). -/
def paymentDeadline (emission : Date) : Date :=
  Law.Prazos.passaFim (paymentNamedDay emission)

/-- 6 September 2026, 7 June 2026 and 15 November 2026 are Sundays. -/
example : becomesDefinitive 2026 8 none = ⟨2026, 9, 7⟩ ∧
    infoDeadline ⟨2026, 6, 3⟩ = ⟨2026, 6, 8⟩ ∧
    paymentDeadline ⟨2026, 11, 7⟩ = ⟨2026, 11, 16⟩ := by
  decide +kernel

theorem definitive_le_deadline (y m : Nat) (c : Option Date) :
    becomesDefinitive y m c ≤ confirmationDeadline y m := by
  unfold becomesDefinitive
  cases c with
  | none => exact Nat.le_refl _
  | some d => simp only []; split <;> first | assumption | exact Nat.le_refl _

/-- The named days follow each other. The passed ones may meet: with day 6 on a Sunday, the list
turns definitive on day 7, which is also the last day to publish the amount. -/
theorem monthlyTimeline_named (y m : Nat) :
    provisionalPublication y m < confirmationNamedDay y m ∧
    confirmationNamedDay y m < infoNamedDay (confirmationNamedDay y m) ∧
    infoNamedDay (confirmationNamedDay y m) <
      paymentNamedDay (infoNamedDay (confirmationNamedDay y m)) := by
  unfold provisionalPublication confirmationNamedDay infoNamedDay paymentNamedDay dayOfNextMonth
  simp only [date_lt_iff, Date.key]
  by_cases h : m = 12 <;> simp [h] <;> omegaT

example : confirmationDeadline 2026 8 = infoDeadline (confirmationDeadline 2026 8) := by
  decide +kernel

theorem payment_named_after_emission (e : Date) (h : e.d ≤ 7) : e < paymentNamedDay e := by
  unfold paymentNamedDay; simp only [date_lt_iff, Date.key]; omegaT

/-! ## Art. 13 -/

/-- Source: DL 498/1972 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Debt for service that already carried the right to retire: the quota of the time (period's remuneration and rate) plus 4 % simple yearly interest over `months` if the lack of timely enrolment is attributable to the subscriber. Amounts in 10⁻⁵ centavos. -/
def regularisationDebt (periodRemuneration : Cents) (periodRate : Rate) (months : Nat) (subscriberAtFault : Bool) : Int :=
  let q := scaled periodRemuneration periodRate
  if subscriberAtFault then q + q * 4000 * months / (12 * 100000) else q

/-- Source: DL 498/1972 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Quotas for the legal percentage increase of that service are computed on the same basis as n.º 1. -/
def increaseDebt (periodRemuneration : Cents) (periodRate : Rate) (months : Nat) (subscriberAtFault : Bool) : Int :=
  regularisationDebt periodRemuneration periodRate months subscriberAtFault

/-- Source: DL 498/1972 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Other cases: quotas unpaid or refunded are settled without interest, on the remuneration of the post when the request is filed and the rate then in force (10⁻⁵ centavos). -/
def otherCaseDebt (remunerationAtRequest : Cents) (rateAtRequest : Rate) : Int :=
  scaled remunerationAtRequest rateAtRequest

/-- Source: DL 498/1972 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Bank worker (active) buying back compulsory military service that gives no right in the Caixa: 2 % of the remuneration at the request date (10⁻⁵ centavos); no debt otherwise. -/
def militaryServiceDebt (activeBankWorker serviceGivesRights : Bool) (remunerationAtRequest : Cents) : Int :=
  if activeBankWorker && !serviceGivesRights then scaled remunerationAtRequest 2000 else 0

/-- Source: DL 498/1972 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Fee for transferring deductions to the banking pension fund: 10 % of the amount, at most 5000$00 (500000 centavos); in 10⁻⁵ centavos. -/
def transferFee (amount : Cents) : Int := min (scaled amount 10000) (500000 * 100000)

theorem transferFee_le_cap (a : Int) : transferFee a ≤ 500000 * 100000 := by
  unfold transferFee; omegaT

theorem transferFee_cap_binds (a : Int) : transferFee a = 500000 * 100000 ↔ 5000000 ≤ a := by
  unfold transferFee scaled; omegaT

theorem interest_only_if_fault (r : Int) (rt : Int) (mo : Nat) (hr : 0 ≤ r) (ht : 0 ≤ rt) :
    regularisationDebt r rt mo false ≤ regularisationDebt r rt mo true := by
  unfold regularisationDebt
  simp only [Bool.false_eq_true, ↓reduceIte]
  have : 0 ≤ scaled r rt := by unfold scaled; exact Int.mul_nonneg hr ht
  have h2 : 0 ≤ scaled r rt * 4000 * (mo : Int) / (12 * 100000) :=
    Int.ediv_nonneg (Int.mul_nonneg (Int.mul_nonneg this (by decide)) (by omegaT)) (by decide)
  omegaT

/-! ## Art. 16 -/

/-- Source: DL 498/1972 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The extended number of instalments applies when paying in 60 instalments would take more per month than the subscriber's quota. -/
def stretchApplies (debt quota : Cents) : Bool := decide (60 * quota < debt)

/-- Source: DL 498/1972 [corpo] art. 16 n.º 1, n.º 2 and n.º 6 (vigor 1900-01-01). A payment plan is valid iff it sums to the debt and is a single payment, or every instalment reaches the minimum (`minInstalment`, € 50 unless changed by despacho) and either there are at most 60 instalments or the stretch case applies and every instalment is at least the quota. -/
def planValid (plan : List Cents) (debt quota minInstalment : Cents) : Bool :=
  decide (plan.foldl (· + ·) 0 = debt) && !plan.isEmpty &&
    (decide (plan.length = 1) ||
      (plan.all (fun x => decide (minInstalment ≤ x)) &&
        (decide (plan.length ≤ 60) ||
          (stretchApplies debt quota && plan.all (fun x => decide (quota ≤ x))))))

/-- Source: DL 498/1972 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Maximum number of equal instalments: 60 (or, in the stretch case, as many as keep each at least the quota) subject to the minimum instalment; at least 1. -/
def maxInstalments (debt quota minInstalment : Cents) : Nat :=
  if stretchApplies debt quota then
    max 1 (debt / max 1 (max quota minInstalment)).toNat
  else max 1 (min 60 (debt / max 1 minInstalment).toNat)

/-- Source: DL 498/1972 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Without a contrary declaration within 30 days of the dispatch of the liquidation notice, the interested party is deemed to have chosen instalments, in the maximum number. -/
def optedForInstalments (notice : Date) (contraryDeclaration : Option Date) : Bool :=
  match contraryDeclaration with
  | some d => !(d ≤ notice.addDays 30)
  | none => true

/-- Source: DL 498/1972 [corpo] art. 16 n.º 4 (vigor 1900-01-01). A person receiving no remuneration or suffering no quota deduction pays the Caixa directly. -/
def paysDirectly (receivesRemuneration quotaDeducted : Bool) : Bool := !receivesRemuneration || !quotaDeducted

/-- Source: DL 498/1972 [corpo] art. 16 n.º 5 (vigor 1900-01-01). If the direct payment is not made within 30 days of notification (registered letter), the counting of service beyond what the amounts paid cover lapses; read as proportional: months kept = total * paid / debt. -/
def monthsKeptAfterDefault (totalMonths : Nat) (paid debt : Cents) : Nat :=
  if debt ≤ 0 then totalMonths else min totalMonths ((totalMonths * paid.toNat) / debt.toNat)

theorem maxInstalments_pos (d q m : Int) : 1 ≤ maxInstalments d q m := by
  unfold maxInstalments; split <;> omegaT

theorem maxInstalments_le_sixty_unless_stretch (d q m : Int) :
    stretchApplies d q = false → maxInstalments d q m ≤ 60 := by
  intro h; unfold maxInstalments; rw [h]; simp; omegaT

theorem single_payment_valid (d q m : Int) (h : 0 ≤ d) : planValid [d] d q m = true := by
  simp [planValid]

theorem sixty_one_needs_stretch (plan : List Cents) (debt quota m : Int) (hl : 60 < plan.length) (hv : planValid plan debt quota m = true) :
    stretchApplies debt quota = true := by
  unfold planValid at hv
  have h1 : plan.length ≠ 1 := by omegaT
  have h2 : ¬ plan.length ≤ 60 := by omegaT
  simp [h1, h2] at hv
  exact hv.2.2.1

theorem missed_payment_keeps_nothing_if_nothing_paid (n : Nat) (d : Int) (hd : 0 < d) :
    monthsKeptAfterDefault n 0 d = 0 := by
  unfold monthsKeptAfterDefault; simp; omegaT

/-! ## Art. 18 and art. 57 n.º 1 and n.º 2 -/

/-- Source: DL 498/1972 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Maximum monthly deduction from the pension: 6,5 % of the pension (in 10⁻⁵ cents), unless the retiree asks for a larger deduction. -/
def deductionCap (pension : Cents) (requested : Option Cents) : Int :=
  match requested with
  | some r => max r 0 * 100000 |> max (scaled pension 6500)
  | none => scaled pension 6500

/-- Source: DL 498/1972 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Deduction made from one pension payment (10⁻⁵ cents): the debt still owing, limited by the cap; repeated on the following pensions until the whole debt is paid. -/
def monthlyDeduction (pension owed : Cents) (requested : Option Cents) : Int :=
  min (owed * 100000) (deductionCap pension requested)

/-- Source: DL 498/1972 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Debt remaining after a payment. -/
def remainingDebt (pension owed : Cents) (requested : Option Cents) : Int :=
  owed * 100000 - monthlyDeduction pension owed requested

/-- Source: DL 498/1972 [corpo] art. 57 n.º 2 (vigor 1979-07-01). Net pension: pension and deduction are each rounded to whole escudos (centavos amounts) before subtracting. -/
def netPension (pension deduction : Cents) : Cents := roundToEscudo pension - roundToEscudo deduction

/-- Source: DL 498/1972 [corpo] art. 57 n.º 3 (vigor 1979-07-01). Pensions granted by the Caixa Geral de Aposentações are exempt from stamp duty. -/
def pensionStampDutyExempt (grantedByCGA : Bool) : Bool := grantedByCGA

theorem deduction_within_cap (p o : Int) (r : Option Cents) :
    monthlyDeduction p o r ≤ deductionCap p r := by
  unfold monthlyDeduction; omegaT

theorem deduction_never_exceeds_debt (p o : Int) (r : Option Cents) :
    monthlyDeduction p o r ≤ o * 100000 := by
  unfold monthlyDeduction; omegaT

theorem deduction_without_request_at_most_6_5 (p o : Int) :
    monthlyDeduction p o none ≤ scaled p 6500 := by
  unfold monthlyDeduction deductionCap; omegaT

theorem remaining_nonneg (p o : Int) (r : Option Cents) : 0 ≤ remainingDebt p o r := by
  unfold remainingDebt monthlyDeduction; omegaT

theorem netPension_close (p d : Int) : (netPension p d - (p - d)) ≤ 100 ∧ (p - d) - netPension p d ≤ 100 := by
  unfold netPension roundToEscudo roundEscudoScaled; omegaT

/-! ## Art. 21 -/

/-- Two readings of the start of interest in art. 21 n.º 1. -/
inductive InterestStartReading
  | earlier   -- the earlier of the request and the Caixa's knowledge
  | later     -- the later of the two
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Date from which interest runs on a refund: the request, or the Caixa's knowledge of the irregularity, combined by reading. -/
def refundInterestStart (rd : InterestStartReading) (request knowledge : Option Date) : Option Date :=
  match request, knowledge with
  | some a, some b =>
      some (match rd with
        | .earlier => if a ≤ b then a else b
        | .later => if a ≤ b then b else a)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- Source: DL 498/1972 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Interest on a refund (10⁻⁵ of the money unit): 4 % per year, simple, by days/365, from the start date until payment. -/
def refundInterest (amount : Cents) (start payment : Date) : Int :=
  if start ≤ payment then amount * 4000 * ((payment.toDays - start.toDays : Nat) : Int) / 365 else 0

/-- Source: DL 498/1972 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Amounts below 10$00 (1000 centavos) are neither refundable nor demandable from the subscriber in the retirement process. -/
def belowThreshold (amount : Cents) : Bool := decide (amount < 1000)

/-- Source: DL 498/1972 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Named day of the three years
after the interested party learned of the right to a refund, before it is passed. -/
def refundClaimNamedDay (knew : Date) : Date := addYears knew 3

/-- Source: DL 498/1972 [corpo] art. 21 n.º 3 (vigor 1900-01-01). The right to a refund prescribes
in three years: last day to claim, passed from a Sunday or holiday. -/
def refundClaimDeadline (knew : Date) : Date := Law.Prazos.passaFim (refundClaimNamedDay knew)

/-- Source: DL 498/1972 [corpo] art. 21 n.º 4 (vigor 1900-01-01). The right to collect an
authorised refund prescribes one year after the despacho was communicated: last day to collect,
passed from a Sunday or holiday. -/
def refundCollectionDeadline (communicated : Date) : Date :=
  Law.Prazos.passaFim (addYears communicated 1)

/-- Both periods here end on Sunday, 9 March 2025: the last day is Monday, the 10th. -/
example : refundClaimDeadline ⟨2022, 3, 9⟩ = ⟨2025, 3, 10⟩ ∧
    refundCollectionDeadline ⟨2024, 3, 9⟩ = ⟨2025, 3, 10⟩ := by
  decide +kernel

/-- Source: DL 498/1972 [corpo] art. 21 n.º 5 (vigor 1900-01-01). Quotas of subscribers retiring through the overseas administration stay retained by the Caixa or the service that collected them. -/
def quotasRetained (retiresViaOverseasAdministration : Bool) : Bool := retiresViaOverseasAdministration

theorem interest_readings_differ (a b : Date) (h : a.key ≠ b.key) :
    refundInterestStart .earlier (some a) (some b) ≠ refundInterestStart .later (some a) (some b) := by
  unfold refundInterestStart
  have hne : a ≠ b := fun e => h (by rw [e])
  by_cases hab : a ≤ b
  · simp [hab, hne]
  · simp [hab, Ne.symm hne]

theorem interest_readings_agree_same (a : Date) :
    refundInterestStart .earlier (some a) (some a) = refundInterestStart .later (some a) (some a) := by
  simp [refundInterestStart]

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem addMonths_key_mono (t : Date) (j k : Nat) (hjk : j + 24 ≤ k) :
    (addMonths t j).key < (addMonths t k).key := by
  have h1 := daysInMonth_le ((t.y * 12 + (t.m - 1) + j) / 12) ((t.y * 12 + (t.m - 1) + j) % 12 + 1)
  unfold addMonths Date.key
  simp only []
  omega

theorem refund_named_day_after (d : Date) (hm : d.m ≤ 12) (hd : d.d ≤ 31) :
    d ≤ refundClaimNamedDay d := by
  show d.key ≤ (refundClaimNamedDay d).key
  unfold refundClaimNamedDay addYears addMonths Date.key
  simp only []
  omega

/-! ## Art. 32 -/

/-- Source: DL 498/1972 [corpo] art. 32 n.º 1, n.º 2 and n.º 3 (vigor 2019-06-29). A period of reduced or suspended contract under a pre-retirement agreement counts for retirement iff the subscriber has no public-functions employment contract, contributions are kept up (n.º 2), and a period before age 55 (660 months) only when the CGA is not liable for that part of the pension. -/
def preRetirementCounts (hasPublicContract contributionsKept : Bool) (ageDuringPeriod : Nat) (cgaLiable : Bool) : Bool :=
  !hasPublicContract && contributionsKept && (decide (660 ≤ ageDuringPeriod) || !cgaLiable)

/-- Source: DL 498/1972 [corpo] art. 32 n.º 4 (vigor 2019-06-29). Definitive cessation of functions, even when imposed on penal or disciplinary grounds, does not lose the right to count prior service: prior service always remains countable. -/
def priorServiceStillCounts (_cessationOnPenalGround : Bool) : Bool := true

/-- Source: DL 498/1972 [corpo] art. 32 n.º 5 (vigor 2019-06-29). After an amnesty or the annulment/revocation of an expulsive penalty on appeal or revision: months counted are the service before the penalty plus the later time for which the right to remuneration is recognised. -/
def monthsAfterPenaltyLifted (beforePenalty laterWithReparation : Nat) : Nat := beforePenalty + laterWithReparation

theorem preRetirement_after_55_needs_contract_free (c k : Bool) (a : Nat) (l : Bool) (h : 660 ≤ a) :
    preRetirementCounts c k a l = (!c && k) := by
  unfold preRetirementCounts; simp [h]

theorem preRetirement_before_55_cga_liable_excluded (c k : Bool) (a : Nat) (h : a < 660) :
    preRetirementCounts c k a true = false := by
  unfold preRetirementCounts; simp; omegaT

/-! ## Art. 37 -/

/-- Source: DL 498/1972 [corpo] art. 37 n.º 2 (vigor 2019-08-18). Whole years of effective service beyond 40 (service in months). -/
def yearsOver40 (effectiveMonths : Nat) : Nat := effectiveMonths / 12 - 40

/-- Source: DL 498/1972 [corpo] art. 37 n.º 2 (vigor 2019-08-18). Personal age (months): normal age minus 4 months per year beyond 40 years of effective service, never below 60 years (720 months). -/
def personalAge (normalAge effectiveMonths : Nat) : Nat :=
  if normalAge ≤ 720 then normalAge else max 720 (normalAge - 4 * yearsOver40 effectiveMonths)

/-- Source: DL 498/1972 [corpo] art. 37 n.º 1 (vigor 2019-08-18). Retirement with 15 years (180 months) of service and the normal age of access to the old-age pension (parameter). -/
abbrev art37n1 (age serviceMonths normalAge : Nat) : Prop := 180 ≤ serviceMonths ∧ normalAge ≤ age

/-- Source: DL 498/1972 [corpo] art. 37 n.º 2 (vigor 2019-08-18). Literal reading: reaching the personal age suffices, with no stated minimum of service. -/
abbrev art37n2Literal (age effectiveMonths normalAge : Nat) : Prop := personalAge normalAge effectiveMonths ≤ age

/-- Source: DL 498/1972 [corpo] art. 37 n.º 2 (vigor 2019-08-18). Reading B: the personal age must be reached with the 15 years of n.º 1. -/
abbrev art37n2WithMinimum (age serviceMonths effectiveMonths normalAge : Nat) : Prop :=
  180 ≤ serviceMonths ∧ personalAge normalAge effectiveMonths ≤ age

/-- Source: DL 498/1972 [corpo] art. 37 n.º 3 (vigor 2019-08-18). Retirement with at least 5 years of service (counted with the time of n.º 5, `previdenceMonths`) and: a) absolute and permanent incapacity declared by medical exam, b) legal age limit of the post reached, or c) expulsive penalty / final criminal dismissal. -/
def art37n3 (serviceMonths previdenceMonths age : Nat) (incapacitated : Bool) (ageLimit : Nat) (expelled : Bool) : Bool :=
  decide (60 ≤ serviceMonths + previdenceMonths) && (incapacitated || decide (ageLimit ≤ age) || expelled)

/-- Source: DL 498/1972 [corpo] art. 37 n.º 4 (vigor 2019-08-18). A special diploma may fix lower age and service limits `(age, service)`, which prevail over those of n.º 1 and n.º 2 when it applies. -/
def eligibleVoluntary (age serviceMonths effectiveMonths normalAge : Nat) (special : Option (Nat × Nat)) : Bool :=
  match special with
  | some (a, s) => decide (a ≤ age) && decide (s ≤ serviceMonths)
  | none => decide (art37n1 age serviceMonths normalAge) || decide (art37n2WithMinimum age serviceMonths effectiveMonths normalAge)

/-- Source: DL 498/1972 [corpo] art. 37 n.º 5 (vigor 2019-08-18). Months of enrolment in the earlier welfare institutions (before or after enrolment in the Caixa) also count towards the 5-year guarantee period of n.º 3 and n.º 4; they do not enter the n.º 1 15 years (see art. 53 n.º 4). -/
def guaranteeMonths (serviceMonths previdenceMonths : Nat) : Nat := serviceMonths + previdenceMonths

theorem art37n1_implies_n2_literal (age service eff normal : Nat) (h : art37n1 age service normal) :
    art37n2Literal age eff normal := by
  unfold art37n1 art37n2Literal personalAge at *; split <;> omegaT

theorem art37n2_literal_needs_no_service (age normal : Nat) (h : normal ≤ age) :
    art37n2Literal age 0 normal := by
  unfold art37n2Literal personalAge yearsOver40; split <;> omegaT

theorem art37n2_literal_strictly_weaker (normal : Nat) : art37n2Literal normal 0 normal ∧ ¬ art37n1 normal 0 normal := by
  refine ⟨art37n2_literal_needs_no_service normal normal (Nat.le_refl _), ?_⟩
  unfold art37n1; omegaT

theorem personalAge_le_normal (normal eff : Nat) : personalAge normal eff ≤ normal := by
  unfold personalAge; split <;> omegaT

theorem personalAge_floor (normal eff : Nat) (h : 720 ≤ normal) : 720 ≤ personalAge normal eff := by
  unfold personalAge; split <;> omegaT

theorem personalAge_mono (normal e1 e2 : Nat) (h : e1 ≤ e2) : personalAge normal e2 ≤ personalAge normal e1 := by
  unfold personalAge yearsOver40; split <;> omegaT

theorem personalAge_no_reduction_up_to_40 (normal eff : Nat) (h : eff < 41 * 12) : personalAge normal eff = normal := by
  unfold personalAge yearsOver40; split <;> omegaT

theorem special_limits_prevail (age s eff normal : Nat) (a ss : Nat) (ha : a ≤ normal)
    (ha2 : a ≤ personalAge normal eff) (hs : ss ≤ 180)
    (h : eligibleVoluntary age s eff normal none = true) : eligibleVoluntary age s eff normal (some (a, ss)) = true := by
  unfold eligibleVoluntary at *
  simp only [art37n1, art37n2WithMinimum, Bool.or_eq_true, decide_eq_true_eq] at h
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> omega

/-! ## Art. 37-A and 37-B -/

/-- Source: DL 498/1972 [corpo] art. 37-A n.º 1 (vigor 2019-08-18). Early retirement on request: at least 60 years (720 months) of age and, while having that age, at least 40 years (480 months) of effective service. -/
abbrev eligible37A (age effectiveMonths : Nat) : Prop := 720 ≤ age ∧ 480 ≤ effectiveMonths

/-- Source: DL 498/1972 [corpo] art. 37-A n.º 3 (vigor 2019-08-18). Months of anticipation relative to the reference (personal or normal) age. -/
def anticipationMonths (age normalAge effectiveMonths : Nat) : Nat := personalAge normalAge effectiveMonths - age

/-- Source: DL 498/1972 [corpo] art. 37-A n.º 3 (vigor 2019-08-18). Overall reduction rate x in milli-percent: 0,5 % (500) per month of anticipation. -/
def reductionRate (months : Nat) : Rate := 500 * (months : Int)

/-- Source: DL 498/1972 [corpo] art. 37-A n.º 2 (vigor 2019-08-18). Early-retirement pension: the pension calculated in general terms times (1 - x). -/
def earlyPension (generalPension : Cents) (months : Nat) : Cents :=
  generalPension * (100000 - reductionRate months) / 100000

/-- Source: DL 498/1972 [corpo] art. 37-A n.º 5 (vigor 2019-08-18). Pensions granted under n.º 1 are not subject to the sustainability factor. -/
def sustainabilityFactorApplies37A : Bool := false

/-- Source: DL 498/1972 [corpo] art. 37-B n.º 1 and n.º 2 (vigor 2018-09-22). Long-career retirement: age at least 60, and effective service of at least 46 years if enrolled at age 16 or less (completed years), or at least 48 years regardless. -/
abbrev eligible37B (age enrolmentAgeYears effectiveMonths : Nat) : Prop :=
  720 ≤ age ∧ ((enrolmentAgeYears ≤ 16 ∧ 46 * 12 ≤ effectiveMonths) ∨ 48 * 12 ≤ effectiveMonths)

/-- Source: DL 498/1972 [corpo] art. 37-B n.º 4 (vigor 2018-09-22). The modality is not available to subscribers under special regimes on retirement conditions or pension calculation. -/
def longCareerAvailable (underSpecialRegime : Bool) : Bool := !underSpecialRegime

/-- Source: DL 498/1972 [corpo] art. 37-B n.º 3 (vigor 2018-09-22). The long-career pension is calculated in general terms: reduction rate for anticipation is 0 and the sustainability factor does not apply. -/
def longCareerPension (generalPension : Cents) : Cents := generalPension * (100000 - 0) / 100000

theorem eligible37B_implies_37A (age enrol eff : Nat) (h : eligible37B age enrol eff) : eligible37A age eff := by
  unfold eligible37B at h; unfold eligible37A; omegaT

theorem no_reduction_if_eligible_by_37_2 (age normal eff : Nat) (h : art37n2Literal age eff normal) :
    anticipationMonths age normal eff = 0 := by
  unfold art37n2Literal at h; unfold anticipationMonths; omegaT

theorem earlyPension_no_anticipation (p : Int) : earlyPension p 0 = p := by
  unfold earlyPension reductionRate; simp

theorem earlyPension_antitone (p : Int) (hp : 0 ≤ p) (m1 m2 : Nat) (h : m1 ≤ m2) :
    earlyPension p m2 ≤ earlyPension p m1 := by
  unfold earlyPension reductionRate
  apply Int.ediv_le_ediv (by decide)
  exact Int.mul_le_mul_of_nonneg_left (by omegaT) hp

theorem reduction_at_most_total (age normal eff : Nat) (hn : normal ≤ 920) (ha : 720 ≤ age) :
    reductionRate (anticipationMonths age normal eff) ≤ 100000 := by
  unfold reductionRate anticipationMonths personalAge; split <;> omegaT

theorem longCareer_pension_unreduced (p : Int) : longCareerPension p = p := by
  unfold longCareerPension; simp

/-! ## Art. 39 -/

/-- The grounds of retirement that art. 39 distinguishes. -/
inductive Ground
  | art37n1 | art37n2 | art37n3a | art37n3b | art37n3c | art37A | art37B | art40
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 39 n.º 1 (vigor 2019-08-18). Retirement necessarily depends on the interested party's request for art. 37 n.º 1 and n.º 2, art. 37-A, 37-B and art. 40. -/
def requestRequired : Ground → Bool
  | .art37n1 | .art37n2 | .art37A | .art37B | .art40 => true
  | _ => false

/-- Source: DL 498/1972 [corpo] art. 39 n.º 2 (vigor 2019-08-18). Retirement may be requested by the subscriber when permanently incapacitated (art. 37 n.º 3 a)) in addition to the grounds where a request is required. -/
def requestAllowed (g : Ground) : Bool := requestRequired g || decide (g = .art37n3a)

/-- Source: DL 498/1972 [corpo] art. 39 n.º 3 (vigor 2019-08-18). In the n.º 1 cases the request is not processed until the quotas for the 5-year minimum of service are paid, when that time is indispensable for retirement. -/
def requestProceeds (g : Ground) (minimumServiceIndispensable quotasPaid : Bool) : Bool :=
  !requestRequired g || !minimumServiceIndispensable || quotasPaid

/-- Source: DL 498/1972 [corpo] art. 39 n.º 4 (vigor 2019-08-18). The request may be filed at most three months before the date on which all requirements are met: earliest filing date. -/
def earliestFiling (requirementsMet : Date) : Date := subMonths requirementsMet 3

/-- Source: DL 498/1972 [corpo] art. 39 n.º 4 and n.º 5 (vigor 2019-08-18). A filing is on time iff on or after the earliest filing date; an early filing (before the requirements are met) must indicate a later date (read as later than the filing date), and any indicated date must be later than the filing. -/
def filingValid (filing requirementsMet : Date) (indicatedDate : Option Date) : Bool :=
  decide (earliestFiling requirementsMet ≤ filing) &&
    (match indicatedDate with
      | some d => decide (filing < d)
      | none => !decide (filing < requirementsMet))

/-- Source: DL 498/1972 [corpo] art. 39 n.º 6 (vigor 2019-08-18). The applicant may withdraw unless a despacho recognised voluntary retirement not depending on incapacity, or the facts of art. 43 n.º 2 (input) have occurred. -/
def canWithdraw (despachoRecognisedVoluntaryNotIncapacity art43n2FactsOccurred : Bool) : Bool :=
  !despachoRecognisedVoluntaryNotIncapacity && !art43n2FactsOccurred

theorem early_filing_needs_indicated_date (f r : Date) (h : f < r) :
    filingValid f r none = false := by
  unfold filingValid; simp [h]

theorem filing_more_than_three_months_early_invalid (f r : Date) (h : f < earliestFiling r) :
    filingValid f r none = false := by
  unfold filingValid
  have : ¬ earliestFiling r ≤ f := by
    show ¬ (earliestFiling r).key ≤ f.key; have : f.key < (earliestFiling r).key := h; omegaT
  simp [this]

theorem indicated_date_may_precede_requirements (f r d : Date) (hf : earliestFiling r ≤ f) (hd : f < d) (hr : d < r) :
    filingValid f r (some d) = true := by
  unfold filingValid; simp [hf, hd]

/-! ## Art. 40 -/

/-- Source: DL 498/1972 [corpo] art. 40 n.º 1 (vigor 2023-03-04). A former subscriber may still request retirement: a) under art. 37 n.º 1, n.º 2, n.º 3 a) or b) if the definitive cessation came after 5 years of service; b) under art. 37-A, 37-B or Lei 5/2022 if cessation came after 5 years as subscriber and the person does not qualify for a pension from another compulsory regime. -/
def formerSubscriberMayRequest (g : Ground) (serviceMonthsAtCessation subscriberMonthsAtCessation : Nat) (otherRegimeEntitlement : Bool) : Bool :=
  match g with
  | .art37n1 | .art37n2 | .art37n3a | .art37n3b => decide (60 ≤ serviceMonthsAtCessation)
  | .art37A | .art37B => decide (60 ≤ subscriberMonthsAtCessation) && !otherRegimeEntitlement
  | _ => false

/-- Source: DL 498/1972 [corpo] art. 40 n.º 2 and n.º 3 (vigor 2023-03-04). After dismissal: retirement on request only with at least 5 years of service and incapacity or age limit; not before two years after the penalty, or, when the criminal sentence exceeds two years (24 months), not before it has been served. Returns the earliest date, or none if the conditions fail. -/
def earliestAfterDismissal (penaltyDate : Date) (serviceMonths : Nat) (incapacitated ageLimitReached : Bool)
    (sentenceMonths : Nat) (sentenceServedOn : Date) : Option Date :=
  if 60 ≤ serviceMonths && (incapacitated || ageLimitReached) then
    if 24 < sentenceMonths then some sentenceServedOn else some (addYears penaltyDate 2)
  else none

theorem dismissal_needs_five_years (d s : Date) (n : Nat) (i a : Bool) (h : n < 60) :
    earliestAfterDismissal d n i a 0 s = none := by
  unfold earliestAfterDismissal; simp; omegaT

theorem dismissal_needs_incapacity_or_age (d s : Date) (n m : Nat) :
    earliestAfterDismissal d n false false m s = none := by
  unfold earliestAfterDismissal; simp

/-! ## Art. 51 -/

/-- Source: DL 498/1972 [corpo] art. 51 n.º 1 (vigor 2004-01-01). Relevant remuneration for a subscriber who held dirigente posts by commission in the last three years: average of the remunerations of each post weighted by the time served in it, as `(sum remuneration * months) / (sum months)`. -/
def weightedAverage (posts : List (Cents × Nat)) : Cents :=
  let months := posts.foldl (fun a p => a + p.2) (0 : Nat)
  if months = 0 then 0 else (posts.foldl (fun a p => a + p.1 * (p.2 : Int)) 0) / (months : Int)

/-- Source: DL 498/1972 [corpo] art. 51 n.º 2 (vigor 2004-01-01). Remuneration in the last three years under several work regimes that exceeds the full-time remuneration counts in proportion to the time served in each regime: relevant remuneration = full-time remuneration + sum(excess * months in regime) / months in period. -/
def relevantWithRegimes (fullTime : Cents) (excessByRegime : List (Cents × Nat)) (periodMonths : Nat) : Cents :=
  if periodMonths = 0 then fullTime
  else fullTime + (excessByRegime.foldl (fun a p => a + p.1 * (p.2 : Int)) 0) / (periodMonths : Int)

/-- Source: DL 498/1972 [corpo] art. 51 n.º 3 (vigor 2004-01-01). Contract-of-employment subscriber: monthly average of the remuneration subject to deduction over the last 36 months, excluding holiday and Christmas subsidies (each entry is (amount, isSubsidy)). -/
def individualContractAverage (months : List (Cents × Bool)) : Cents :=
  (months.foldl (fun a p => if p.2 then a else a + p.1) 0) / 36

/-- Source: DL 498/1972 [corpo] art. 51 n.º 4 (vigor 2004-01-01). Staff of the gabinetes of sovereign bodies, freely appointed and dismissed: the relevant remuneration is that of the post of origin. -/
def cabinetRelevantRemuneration (freelyAppointedCabinetStaff : Bool) (origin current : Cents) : Cents :=
  if freelyAppointedCabinetStaff then origin else current

theorem weightedAverage_single (r : Int) (m : Nat) (h : 0 < m) : weightedAverage [(r, m)] = r := by
  unfold weightedAverage; simp
  have : (m : Int) ≠ 0 := by omegaT
  simp [this, Int.mul_ediv_cancel _ this]
  omegaT

theorem relevantWithRegimes_no_excess (f : Int) (n : Nat) : relevantWithRegimes f [] n = f := by
  unfold relevantWithRegimes; split <;> simp

/-! ## Art. 53 -/

/-- Source: DL 498/1972 [corpo] art. 53 n.º 1 (vigor 2019-08-18). Net relevant remuneration: the relevant monthly remuneration less the quota percentage (milli-percent, for retirement and survivors' pension), exact in 10⁻⁵ cents. -/
def netRemunerationScaled (relevantRemuneration : Cents) (quotaRate : Rate) : Int :=
  relevantRemuneration * (100000 - quotaRate)

/-- Source: DL 498/1972 [corpo] art. 53 n.º 1 (vigor 2019-08-18). Pension: 1/36 of the net relevant remuneration times the years of service counted (months/12), capped at 36 years: net * min(months, 432) / 432. -/
def pensionFormula (relevantRemuneration : Cents) (quotaRate : Rate) (monthsCounted : Nat) : Cents :=
  netRemunerationScaled relevantRemuneration quotaRate * ((min monthsCounted 432 : Nat) : Int) / (432 * 100000)

/-- Source: DL 498/1972 [corpo] art. 53 n.º 2 (vigor 2019-08-18). The pension never exceeds the net remuneration of n.º 1. -/
def pensionCapped (relevantRemuneration : Cents) (quotaRate : Rate) (monthsCounted : Nat) : Cents :=
  min (pensionFormula relevantRemuneration quotaRate monthsCounted) (netRemunerationScaled relevantRemuneration quotaRate / 100000)

/-- Source: DL 498/1972 [corpo] art. 53 n.º 3 (vigor 2019-08-18). Concurrent service under another welfare institution: the pension is the sum of the CGA part (on the time it counts, without dispensation from quotas) and the part of the other institution. -/
def pensionConcurrent (cgaPart otherInstitutionPart : Cents) : Cents := cgaPart + otherInstitutionPart

/-- Source: DL 498/1972 [corpo] art. 53 n.º 4 (vigor 2019-08-18). The enrolment time of art. 37 n.º 5 does not enter the pension computed by the Caixa: months counted are the Caixa's own service only. -/
def cgaMonthsCounted (cgaService _previdenceMonths : Nat) : Nat := cgaService

theorem pension_cap_never_binds (r : Int) (q : Int) (m : Nat) (hr : 0 ≤ r) (hq : 0 ≤ q) (hq2 : q ≤ 100000) :
    pensionCapped r q m = pensionFormula r q m := by
  unfold pensionCapped pensionFormula netRemunerationScaled
  have h0 : 0 ≤ r * (100000 - q) := Int.mul_nonneg hr (by omegaT)
  have hm : ((min m 432 : Nat) : Int) ≤ 432 := by omegaT
  have h1 : r * (100000 - q) * ((min m 432 : Nat) : Int) ≤ r * (100000 - q) * 432 :=
    Int.mul_le_mul_of_nonneg_left hm h0
  generalize r * (100000 - q) * ((min m 432 : Nat) : Int) = X at *
  generalize r * (100000 - q) = N at *
  have k1 : X / 43200000 ≤ N * 432 / 43200000 := Int.ediv_le_ediv (by decide) h1
  have k2 : N * 432 / 43200000 = N / 100000 := by omega
  exact Int.min_eq_left (by omega)

theorem pension_full_career_at_36_years (r : Int) (q : Int) (m : Nat) (h : 432 ≤ m) :
    pensionFormula r q m = pensionFormula r q 432 := by
  unfold pensionFormula; simp [Nat.min_eq_right h]

theorem cga_ignores_previdence (s p : Nat) : cgaMonthsCounted s p = s := rfl

/-! ## Art. 56 -/

/-- Two readings of "por cada ano de antecipação" in art. 56. -/
inductive YearReading
  | wholeYears
  | proRataMonths
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 56 (vigor 2006-01-01). Reduction rate in milli-percent for compulsory retirement: 4,5 % (4500) per year of anticipation relative to the legally required age, limited to 25 % (25000). -/
def compulsoryReductionRate (rd : YearReading) (anticipationMonths : Nat) : Rate :=
  min 25000 (match rd with
    | .wholeYears => 4500 * ((anticipationMonths / 12 : Nat) : Int)
    | .proRataMonths => 4500 * (anticipationMonths : Int) / 12)

/-- Source: DL 498/1972 [corpo] art. 56 (vigor 2006-01-01). Pension after the compulsory-retirement reduction (general pension times (1 - rate)). -/
def compulsoryPension (rd : YearReading) (generalPension : Cents) (anticipationMonths : Nat) : Cents :=
  generalPension * (100000 - compulsoryReductionRate rd anticipationMonths) / 100000

theorem compulsory_cap_binds_from_six_years (m : Nat) :
    compulsoryReductionRate .wholeYears m = 25000 ↔ 72 ≤ m := by
  unfold compulsoryReductionRate; simp only []; omegaT

theorem compulsory_cap_binds_prorata (m : Nat) :
    compulsoryReductionRate .proRataMonths m = 25000 ↔ 67 ≤ m := by
  unfold compulsoryReductionRate; simp only []; omegaT

theorem compulsory_readings_differ_at_6_months :
    compulsoryReductionRate .wholeYears 6 = 0 ∧ compulsoryReductionRate .proRataMonths 6 = 2250 := by
  decide

theorem compulsory_rate_le_25 (rd : YearReading) (m : Nat) : compulsoryReductionRate rd m ≤ 25000 := by
  unfold compulsoryReductionRate; omegaT

/-! ## Art. 58 -/

/-- The causes of art. 58 n.º 2 that make a change of the pension retroactive. -/
inductive RetroCause
  | appealOrRectificationOrRevocation   -- a)
  | revision (officiousWithin60Days requestedInTime : Bool) -- b)
  | medicalReview                       -- c)
  | other
  deriving Repr

/-- Source: DL 498/1972 [corpo] art. 58 n.º 1 and n.º 2 (vigor 1900-01-01). Date from which a change in the pension takes effect: the day 1 of the month after the decision, except in the n.º 2 cases (appeal, rectification or revocation; revision decided officiously within 60 days or requested in time; medical review report), when it reaches back to the date the previous resolution took effect. -/
def changeEffectiveFrom (decided previousEffect : Date) (c : RetroCause) : Date :=
  match c with
  | .appealOrRectificationOrRevocation | .medicalReview => previousEffect
  | .revision officious requested => if officious || requested then previousEffect else dayOfNextMonth decided.y decided.m 1
  | .other => dayOfNextMonth decided.y decided.m 1

theorem prospective_is_first_of_next_month (d p : Date) : (changeEffectiveFrom d p .other).d = 1 := by
  have e : changeEffectiveFrom d p .other = dayOfNextMonth d.y d.m 1 := rfl
  rw [e]; unfold dayOfNextMonth; split <;> rfl

theorem prospective_is_after_decision (d p : Date) (h : 1 ≤ d.m ∧ d.m ≤ 12) (hd : d.d ≤ 99) : d < changeEffectiveFrom d p .other := by
  have e : changeEffectiveFrom d p .other = dayOfNextMonth d.y d.m 1 := rfl
  rw [e]
  show d.key < _
  unfold dayOfNextMonth Date.key
  split <;> simp only [] <;> omega

/-! ## Art. 63-A -/

/-- Source: DL 498/1972 [corpo] art. 63-A (vigor 2011-03-02). Third parties' pension charges must be delivered to the CGA by day 15 of the month in which the pensions and benefits are paid. -/
def chargesDeadline (paymentMonthDate : Date) : Date :=
  Law.Prazos.passaFim ⟨paymentMonthDate.y, paymentMonthDate.m, 15⟩

/-- 15 November 2026 is a Sunday. -/
example : chargesDeadline ⟨2026, 11, 1⟩ = ⟨2026, 11, 16⟩ := by decide +kernel

/-! ## Art. 68 -/

/-- Source: DL 498/1972 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Named day of the one year after
the due date of a pension instalment, before it is passed. -/
def installmentNamedDay (due : Date) : Date := addYears due 1

/-- Source: DL 498/1972 [corpo] art. 68 n.º 2 (vigor 1900-01-01). Named day of the three
consecutive years from the due date of the first pension, before it is passed. -/
def rightNamedDay (firstDue : Date) : Date := addYears firstDue 3

/-- Source: DL 498/1972 [corpo] art. 68 n.º 1 and n.º 3 (vigor 1900-01-01). Each pension instalment
prescribes one year after its due date, the end passed from a Sunday or holiday. Monthly processing
of payments does not interrupt prescription, so no interruption input exists. -/
def installmentPrescribed (due today : Date) : Bool :=
  decide (Law.Prazos.passaFim (installmentNamedDay due) < today)

/-- Source: DL 498/1972 [corpo] art. 68 n.º 2 and n.º 3 (vigor 1900-01-01). The right to the pension
itself prescribes when no pension was received during three consecutive years from the due date of
the first one, the end passed from a Sunday or holiday. -/
def rightPrescribed (firstDue today : Date) (receivedAny : Bool) : Bool :=
  !receivedAny && decide (Law.Prazos.passaFim (rightNamedDay firstDue) < today)

/-- Both periods here end on Sunday, 9 March 2025. -/
example : [⟨2025, 3, 10⟩, ⟨2025, 3, 11⟩].map (fun today =>
      (installmentPrescribed ⟨2024, 3, 9⟩ today, rightPrescribed ⟨2022, 3, 9⟩ today false)) =
    [(false, false), (true, true)] := by
  decide +kernel

/-- With the named days, before either is passed, the year of the first instalment is over before
the three years of the right. -/
theorem installment_named_day_before_right (due today : Date) (h : rightNamedDay due < today) :
    installmentNamedDay due < today := by
  have hk := addMonths_key_mono due (12 * 1) (12 * 3) (by omega)
  show (addYears due 1).key < today.key
  have h' : (addYears due 3).key < today.key := h
  unfold addYears at *
  omega

/-! ## Art. 72-A -/

/-- Source: DL 498/1972 [corpo] art. 72-A n.º 1 and n.º 2 (vigor 2020-04-01). The CGA may reverse by debit a bank-transfer payment made after the month of the beneficiary's death, only in one of the three months after the month of death. Months are given as year*12 + month. -/
def mayRecoverAfterDeath (bankTransfer : Bool) (deathMonth paymentMonth recoveryMonth : Nat) : Bool :=
  bankTransfer && decide (deathMonth < paymentMonth) && decide (deathMonth < recoveryMonth) && decide (recoveryMonth ≤ deathMonth + 3)

theorem recovery_window_closes (d p r : Nat) (h : d + 3 < r) : mayRecoverAfterDeath true d p r = false := by
  unfold mayRecoverAfterDeath; simp; omegaT

/-! ## Art. 76 -/

/-- Disciplinary penalties relevant to art. 76. -/
inductive Penalty
  | multa | suspensao | inactividade | demissaoOuEquivalente | other
  deriving DecidableEq, Repr

/-- What happens to a retiree's pension. -/
inductive PensionEffect
  | none
  | lostForSameTime (months : Nat)
  | suspendedForMonths (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 498/1972 [corpo] art. 76 n.º 1 and n.º 2 (vigor 1979-07-01). Fine, suspension and inactivity applied to a retiree become loss of pension for the same time (`penaltyMonths`); dismissal or equivalent suspends payment for three years (36 months). -/
def pensionEffect (p : Penalty) (penaltyMonths : Nat) : PensionEffect :=
  match p with
  | .multa | .suspensao | .inactividade => .lostForSameTime penaltyMonths
  | .demissaoOuEquivalente => .suspendedForMonths 36
  | .other => .none

theorem dismissal_suspends_three_years (n : Nat) : pensionEffect .demissaoOuEquivalente n = .suspendedForMonths 36 := rfl

end Law.Acts.DL_498_1972.P001
