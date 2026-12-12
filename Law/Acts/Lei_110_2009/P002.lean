import Law.Common

/-!
# Código dos Regimes Contributivos (`Lei 110/2009 [anexo]`), arts. 105–182 — special groups of employees,
# self-employed workers, voluntary social insurance

## Articles formalized
105, 108, 117, 119, 120, 124, 128, 135, 138, 139, 140-A, 145, 149, 151-A, 153, 155, 166, 169, 174, 177, 179,
180 (n.º 2 in full, n.º 1 with its table as a parameter), 181, 182. None triaged.

## Modelling choices and readings
* `Month` is an absolute month index (12 × year + month − 1). An effect "no 1.º dia do mês" is the index of that
  month; `dayOf k d` gives the date. Periods in years end on the corresponding day (`addYears`); no shift to the
  next working day (DR 1-A/2011 art. 57-B n.º 5 shifts the art. 151-A deadlines).
* IAS, the age of "o mapa do anexo i" (`mapAge`) and the escalões of art. 180 are parameters: the DB text has only
  "(ver documento original)" for both tables. Escalões are numbered 1, 2, 3, … upwards.
* Money is exact, without rounding: arts. 119–120 in 1/1560 cent, art. 166 in 1/120 cent.
* Art. 119 n.º 4, "trabalhadores não contratados ao mês em regime de tempo completo": two parses (`N4Scope`).
* Art. 117 n.º 1 b): the limit "até ao 2.º grau" is applied to equiparados and afins as well.
* Art. 145 n.º 4: the text does not say whether the month of cessation counts among the 12 (`countCessationMonth`;
  `suspension_readings`, `suspension_same_month`), nor what happens on a restart after more than 12 months
  (`LateRestart`).
* Art. 166 n.º 1: literal and monthly readings (`spouseBaseLiteral`, `spouseBaseMonthly`); n.º 2, "inferior até
  20 % daquele": a cut of up to 20 %, or down to 20 % (`SpouseCut`, `spouse_cut_readings`).
* Art. 182 n.º 2: the gap adds nothing to the 12 months; whether the months on either side of it still count as
  "consecutivos" is a parameter (`counted182`, `reenrol_needs_bridge`).
* Judgments and facts proved elsewhere (economic purpose of a farm, aptitude, technical skills, ...) are inputs.

## Findings
* `request_month_owed_not_enrolled`: art. 175 ends enrolment in voluntary insurance "a partir do mês em que foi
  apresentado o respectivo requerimento", but art. 179 n.º 1 ends the contribution obligation only "no mês seguinte
  àquele em que o beneficiário o tenha requerido": the month of the request is owed without enrolment. It depends on
  reading "a partir do mês" as covering that whole month.
* `reenrol_age_conflict`: for a beneficiary above the 5.º escalão who re-enrols at or over the anexo I age, art. 182
  n.º 1 keeps the old escalão ("mantém-se igual") while art. 180 n.º 2 caps the base at the 5.º, saving only art. 183.
  It depends on "sejam enquadrados" covering a new enrolment; art. 183 n.º 2, which lifts the age limit for some
  beneficiaries "ao retomarem o enquadramento", suggests that it does.
* `spouse_literal_exceeds_worker`: art. 166 n.º 1 makes the spouse's (monthly) base "70 % do rendimento relevante do
  trabalhador independente", but since the 2018 reform that income is quarterly (art. 162 n.º 1), or annual (n.º 3),
  and only art. 163 divides it by 3 or 12, for the worker. Literally the spouse's base is 2.1 (or 8.4) times the
  worker's. The evident intention is 70 % of the monthly amount (`spouse_monthly_ratio`); the words do not say it.
* `contracting_status_open_at_Q1`: art. 153 obliges "entidades contratantes" to declare each quarter "do ano civil em
  curso", under a grave contra-ordenação, but the status (art. 140 n.os 1–2) depends on shares and totals of the whole
  civil year: whatever happened in the first quarter, it can still go either way. It depends on "entidades
  contratantes" having in art. 153 the meaning defined in art. 140.

Not claimed as findings, because a sensible reading removes them: `foreign_regime_exit_reentry` (art. 174 n.º 3 does
not repeat the qualification of art. 169 n.º 1) and `late_restart_inverts` (art. 145 n.os 3 and 4).

## Left out
Art. 139 n.º 2 in fine is applied through art. 138 "com as devidas adequações" only as to duration. Art. 171 (pensioners
excluded from voluntary insurance), art. 183 (exceptions to the age limit, an input here), the amounts of the coimas
(art. 233) and the default interest of art. 178 belong to other articles. Contents of the "outros rendimentos" of
art. 151-A n.º 2 are set by regulation.
-/

namespace Law.Acts.Lei_110_2009.P002
open Law

/-! ## Calendar helpers -/

/-- Absolute month index: 12 × year + (month − 1). -/
local notation "Month" => Nat

def monthOf (t : Date) : Month := t.y * 12 + (t.m - 1)

/-- Day `d` of month `k`. -/
def dayOf (k : Month) (d : Nat) : Date := ⟨k / 12, k % 12 + 1, d⟩

def lastDayOf (k : Month) : Date := dayOf k (Date.daysInMonth (k / 12) (k % 12 + 1))

/-- Same day `n` years later (29 February becomes 28 February in a common year). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- First month of the civil quarter after the one containing `k`. -/
def nextQuarterMonth (k : Month) : Month := k / 3 * 3 + 3

/-- Outcome of a duty whose late performance is a lighter contra-ordenação. -/
inductive Contra
  | none | leve | grave
  deriving DecidableEq, Repr

/-- Duty due by `deadline` and performed on `done` (`none` = never performed): no offence in time, leve within `grace`
days after the deadline, grave otherwise. -/
def lateClass (grace : Nat) (deadline : Date) : Option Date → Contra
  | none => .grave
  | some t =>
    if t.toDays ≤ deadline.toDays then .none
    else if t.toDays ≤ deadline.toDays + grace then .leve
    else .grave

/-! ## Arts. 105, 108: older workers and workers with disabilities -/

/-- Source: Lei 110/2009 [anexo] art. 105 (vigor 1900-01-01). Who falls under the section on workers in old-age
conditions: active, and either 65 or older with a contributory career of at least 40 years, or able to take the
old-age pension without reduction under the flexible-age regime. -/
def oldAgeSection (active : Bool) (age careerYears : Nat) (unreducedFlexiblePension : Bool) : Prop :=
  active = true ∧ ((65 ≤ age ∧ 40 ≤ careerYears) ∨ unreducedFlexiblePension = true)

/-- Source: Lei 110/2009 [anexo] art. 108 n.º 2 (vigor 1900-01-01). Worker with a disability: work capacity below 80 %
(`80000`) of the normal capacity required of a non-disabled worker in the same post. -/
def isDisabledWorker (capacity : Rate) : Prop := capacity < 80000

/-- Source: Lei 110/2009 [anexo] art. 108 n.os 1 and 3 (vigor 1900-01-01). The section covers disabled workers only if
the employment contract has no term. -/
def disabilitySection (capacity : Rate) (contractWithoutTerm : Bool) : Prop :=
  isDisabledWorker capacity ∧ contractWithoutTerm = true

/-! ## Art. 117: relatives excluded from the domestic-service rules -/

/-- How a kinship line is established. -/
inductive Tie
  | blood | equivalent | affinity
  deriving DecidableEq, Repr

/-- Link between the worker and the employer. `cohabiting since spouseLike`: living together since that date, in
conditions analogous to those of spouses or not. -/
inductive Link
  | spouse
  | descendant (degree : Nat) (tie : Tie)
  | ascendant (degree : Nat) (tie : Tie)
  | sibling (byAffinity : Bool)
  | cohabiting (since : Date) (spouseLike : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 117 n.os 1–2 (vigor 1900-01-01). Persons excluded from the domestic-service
subsection: spouse; descendants up to the 2nd degree, equiparados and afins; ascendants of any degree, equiparados and
afins; siblings and their afins; and, on `today`, partners who have lived as spouses for more than two years. -/
def domesticExcluded (today : Date) : Link → Prop
  | .spouse => True
  | .descendant degree _ => degree ≤ 2
  | .ascendant _ _ => True
  | .sibling _ => True
  | .cohabiting since spouseLike => spouseLike = true ∧ addYears since 2 < today
  | .other => False

/-- The exclusion is not symmetric: for every degree above the 2nd, working for one's descendant is excluded, working
for one's ascendant is not. -/
theorem domestic_exclusion_asymmetric (today : Date) (n : Nat) (tie : Tie) (h : 2 < n) :
    domesticExcluded today (.ascendant n tie) ∧ ¬ domesticExcluded today (.descendant n tie) := by
  exact ⟨trivial, Nat.not_le.mpr h⟩

/-! ## Arts. 119–120: base of domestic-service contributions

Unit: 1/1560 cent, so that IAS/30 and (IAS × 12)/(52 × 40) are both integers. -/

/-- One IAS (cents) in 1/1560 cent. -/
def iasU (ias : Cents) : Int := 1560 * ias

/-- Source: Lei 110/2009 [anexo] art. 119 n.os 2–3 (vigor 1900-01-01). Daily pay "Rd = IAS/30", in 1/1560 cent. -/
def dailyU (ias : Cents) : Int := iasU ias / 30

/-- Source: Lei 110/2009 [anexo] art. 119 n.os 2–3 (vigor 1900-01-01). Hourly pay "Rh = (IASx12)/(52x40)", in 1/1560
cent. -/
def hourlyU (ias : Cents) : Int := iasU ias * 12 / (52 * 40)

/-- The divisions are exact in this unit. -/
theorem rates_exact (ias : Int) : dailyU ias = 52 * ias ∧ hourlyU ias = 9 * ias := by
  simp only [dailyU, hourlyU, iasU]; omega

/-- Work of one domestic worker for one employer in a month. -/
structure DomesticWork where
  hours : Nat
  days : Nat
  /-- The work is arranged (and declared) by the hour rather than by the day. -/
  byHour : Bool
  contractedByMonth : Bool
  fullTime : Bool

/-- Two parses of art. 119 n.º 4, "trabalhadores não contratados ao mês em regime de tempo completo". -/
inductive N4Scope
  /-- everyone who is not a monthly full-time worker (the complement of art. 120) -/
  | allButMonthlyFullTime
  /-- full-time workers not engaged by the month -/
  | fullTimeNotByMonth
  deriving DecidableEq, Repr

def n4Applies (s : N4Scope) (w : DomesticWork) : Bool :=
  match s with
  | .allButMonthlyFullTime => !(w.contractedByMonth && w.fullTime)
  | .fullTimeNotByMonth => !w.contractedByMonth && w.fullTime

/-- Source: Lei 110/2009 [anexo] art. 119 n.º 5 (vigor 1900-01-01). Monthly hours to declare: never below 30 for each
worker and employer. -/
def declaredHours (hours : Nat) : Nat := max hours 30

/-- Source: Lei 110/2009 [anexo] art. 119 n.os 1, 4 and 5 (vigor 1900-01-01). Monthly base (1/1560 cent) of hourly or
daily work: conventional pay × declared hours (at least 30) or × days; the hourly value is compulsory for the workers of
n.º 4. Does not apply to monthly full-time workers (art. 120). -/
def hourlyDailyBase (s : N4Scope) (ias : Cents) (w : DomesticWork) : Int :=
  if w.byHour || n4Applies s w then hourlyU ias * declaredHours w.hours else dailyU ias * w.days

/-- A day of `h` hours weighs more when declared by the hour than as one day exactly from 6 hours on; for an 8-hour day
the hourly base is 72/52 of the daily one. -/
theorem hour_beats_day_iff (ias : Int) (h : Nat) (hi : 0 < ias) :
    dailyU ias < hourlyU ias * h ↔ 6 ≤ h := by
  rw [(rates_exact ias).1, (rates_exact ias).2]
  have e : 9 * ias * (h : Int) = ias * (9 * h) := by
    rw [Int.mul_comm 9 ias, Int.mul_assoc]
  rw [e, Int.mul_comm 52 ias]
  constructor
  · intro hlt
    have := Int.lt_of_mul_lt_mul_left hlt (Int.le_of_lt hi)
    omega
  · intro hh
    exact Int.mul_lt_mul_of_pos_left (by omega) hi

/-- Choice of art. 120 n.º 2: the pay actually earned in the month as base. -/
structure ActualPayOption where
  writtenAgreement : Bool
  age : Nat
  /-- capacity to work certified by the worker's doctor -/
  capacityCertified : Bool

/-- Source: Lei 110/2009 [anexo] art. 120 n.os 2 and 5 (vigor 1900-01-01). The actual-pay base needs a written agreement
between worker and employer, an age below that of the anexo I table and a medical certificate of capacity. -/
def actualPayValid (mapAge : Nat) (o : ActualPayOption) : Prop :=
  o.writtenAgreement = true ∧ o.age < mapAge ∧ o.capacityCertified = true

instance (mapAge : Nat) (o : ActualPayOption) : Decidable (actualPayValid mapAge o) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Source: Lei 110/2009 [anexo] art. 120 n.os 1–4 (vigor 1900-01-01). Base (1/1560 cent) of a worker engaged by the
month full time. `partialDays = none`: whole month, base 1 × IAS, or the actual pay if validly chosen. `some d`: only
`d` days actually worked (admission, termination, sickness or any other cause), base `d` × IAS/30, or the actual pay
for those days. `actualPay` is the pay (cents, arts. 44 ff.) for the month or for the days worked. -/
def monthlyBase (ias : Cents) (mapAge : Nat) (option : Option ActualPayOption) (actualPay : Cents)
    (partialDays : Option Nat) : Int :=
  let conventional := match partialDays with
    | none => iasU ias
    | some d => dailyU ias * d
  match option with
  | none => conventional
  | some o => if actualPayValid mapAge o then 1560 * actualPay else conventional

/-- A month of hourly work passes the monthly full-time base (1 × IAS) from 174 hours on: 40 hours a week × 52/12 is
173.33 hours. -/
theorem hours_beat_monthly_iff (ias : Int) (mapAge : Nat) (h : Nat) (hi : 0 < ias) :
    monthlyBase ias mapAge none 0 none < hourlyU ias * declaredHours h ↔ 174 ≤ h := by
  have e : hourlyU ias * (declaredHours h : Int) = ias * (9 * declaredHours h) := by
    rw [(rates_exact ias).2, Int.mul_comm 9 ias, Int.mul_assoc]
  simp only [monthlyBase, iasU]
  rw [e, Int.mul_comm 1560 ias]
  have hd : declaredHours h = max h 30 := rfl
  constructor
  · intro hlt
    have := Int.lt_of_mul_lt_mul_left hlt (Int.le_of_lt hi)
    omega
  · intro hh
    exact Int.mul_lt_mul_of_pos_left (by omega) hi

/-- The partial-month rule meets the whole-month base at exactly 30 days. If "dias de trabalho efectivamente prestado"
means working days, missing one of 22 gives 21/30 of the IAS: a 30 % lower base for one day of absence. -/
theorem partial_month (ias : Int) (mapAge : Nat) :
    monthlyBase ias mapAge none 0 (some 30) = monthlyBase ias mapAge none 0 none ∧
    10 * monthlyBase ias mapAge none 0 (some 21) = 7 * monthlyBase ias mapAge none 0 none := by
  simp only [monthlyBase, (rates_exact ias).1, iasU]; omega

/-! ## Arts. 124, 128: religious -/

/-- Source: Lei 110/2009 [anexo] art. 124 n.º 2 (vigor 1900-01-01). The religious activity is secondary when it takes on
average less than 30 hours a week (`hours` over `weeks`). -/
def secondaryReligious (hours weeks : Nat) : Prop := hours < 30 * weeks

/-- Source: Lei 110/2009 [anexo] art. 124 n.º 1 (vigor 1900-01-01). Enrolment under the section is optional when the
religious activity is secondary and the main, non-religious activity entails compulsory social-security registration. -/
def religiousOptional (hours weeks : Nat) (mainActivityCompulsorilyInsured : Bool) : Prop :=
  secondaryReligious hours weeks ∧ mainActivityCompulsorilyInsured = true

/-- Source: Lei 110/2009 [anexo] art. 128 (vigor 1900-01-01). The contributing religious body may request the end of the
duty to contribute for a beneficiary who has completed 65 years and has a career of 40 years or more. -/
def religiousMayEndContributions (requestedByEntity : Bool) (age careerYears : Nat) : Prop :=
  requestedByEntity = true ∧ 65 ≤ age ∧ 40 ≤ careerYears

/-! ## Art. 135: cooperatives -/

/-- A production or services cooperative and its choice on the regime of its working members. -/
structure Cooperative where
  productionOrServices : Bool
  /-- date of the statutory choice of the self-employed regime, if any -/
  optedInStatutes : Option Date
  /-- members taxed as self-employed -/
  membersTaxedAsSelfEmployed : Bool

/-- Source: Lei 110/2009 [anexo] art. 135 n.º 1 (vigor 1900-01-01). Working members are enrolled as self-employed if the
cooperative is of production or services, chose so in its statutes, and they are taxed as self-employed; sitting on a
management body (`_onManagementBody`) makes no difference. -/
def membersSelfEmployed (c : Cooperative) (_onManagementBody : Bool) : Prop :=
  c.productionOrServices = true ∧ c.optedInStatutes.isSome = true ∧ c.membersTaxedAsSelfEmployed = true

/-- Source: Lei 110/2009 [anexo] art. 135 n.º 2 (vigor 1900-01-01). Once made, on `opted`, the choice cannot be changed
before five years have passed. -/
def optionMayChange (opted today : Date) : Prop := addYears opted 5 ≤ today

/-! ## Art. 138: self-employed workers abroad -/

/-- Work abroad by a self-employed worker. -/
structure WorkAbroad where
  start : Date
  forDeterminatePeriod : Bool
  /-- last day allowed by an international instrument binding Portugal, when it rules the matter -/
  instrumentLimit : Option Date
  /-- end date of the extension authorised by the competent body at the worker's request -/
  authorisedUntil : Option Date
  /-- technical knowledge or special aptitudes that justify a longer authorisation -/
  specialSkills : Bool

/-- Source: Lei 110/2009 [anexo] art. 138 n.os 1–3 (vigor 1900-01-01). The worker may keep the Portuguese enrolment on day
`t` abroad: up to the limit of the international instrument if there is one; otherwise for one year, and beyond it while
authorised at the worker's request, for one more year at most unless special skills justify a longer authorisation. -/
def keepsEnrolmentAbroad (w : WorkAbroad) (t : Date) : Prop :=
  w.forDeterminatePeriod = true ∧ w.start ≤ t ∧
  match w.instrumentLimit with
  | some l => t ≤ l
  | none => t ≤ addYears w.start 1 ∨
      ∃ u, w.authorisedUntil = some u ∧ t ≤ u ∧ (w.specialSkills = true ∨ t ≤ addYears w.start 2)

/-! ## Art. 139: persons excluded from the self-employed regime -/

/-- Foreign compulsory protection of a person working temporarily in Portugal. -/
structure ForeignCover where
  proven : Bool
  invalidity : Bool
  oldAge : Bool
  death : Bool
  /-- the temporary work in Portugal, measured as in art. 138 -/
  stay : WorkAbroad

/-- Source: Lei 110/2009 [anexo] art. 139 n.º 2 (vigor 2018-01-10). Foreign compulsory regimes count only if they cover at
least invalidity, old age and death, and within the durations of art. 138 n.os 2 and 3. -/
def foreignCoverCounts (f : ForeignCover) (today : Date) : Prop :=
  f.proven = true ∧ f.invalidity = true ∧ f.oldAge = true ∧ f.death = true ∧ keepsEnrolmentAbroad f.stay today

/-- Facts relevant to art. 139 n.º 1. Amounts are annual, in cents. -/
structure SelfEmployed where
  /-- a) lawyer or solicitador compulsorily in the Caixa de Previdência because of the professional activity, alone or
  as a partner of a professional company -/
  compulsorilyInCaixa : Bool
  /-- b) holder of rights over an agricultural or equivalent holding -/
  holdsFarm : Bool
  /-- b) area, type and organisation show that the produce is predominantly for the household's own consumption -/
  farmForOwnConsumption : Bool
  activityIncome : Cents
  /-- c) -/
  temporaryInPortugal : Option ForeignCover
  /-- d) owner of a local or coastal fishing boat, on its crew list and actually working on it -/
  fishingBoatOwnerOnCrew : Bool
  /-- e) gatherer of marine species or fisher on foot -/
  gathererOrFootFisher : Bool
  /-- f) holds category B income -/
  hasCategoryB : Bool
  /-- f) all of it comes from i) own-use or small-unit renewable electricity or ii) leases and urban leases for local
  lodging in a house or flat -/
  categoryBOnlyEnergyOrLodging : Bool
  /-- g) farmer receiving PAC subsidies -/
  receivesPac : Bool
  pacSubsidies : Cents
  /-- g) any other income that could bring the person into the regime -/
  otherQualifyingIncome : Bool

/-- The alíneas of art. 139 n.º 1. -/
inductive Exclusion
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 139 n.º 1 a) to g) (vigor 2018-01-10). When each ground of exclusion from the
self-employed regime is met. The farm of b) may earn up to and including 4 × IAS a year; the PAC subsidies of g) must be
below 4 × IAS. -/
def excludedBy (ias : Cents) (today : Date) (p : SelfEmployed) : Exclusion → Prop
  | .a => p.compulsorilyInCaixa = true
  | .b => p.holdsFarm = true ∧ p.farmForOwnConsumption = true ∧ p.activityIncome ≤ 4 * ias
  | .c => ∃ f, p.temporaryInPortugal = some f ∧ foreignCoverCounts f today
  | .d => p.fishingBoatOwnerOnCrew = true
  | .e => p.gathererOrFootFisher = true
  | .f => p.hasCategoryB = true ∧ p.categoryBOnlyEnergyOrLodging = true
  | .g => p.receivesPac = true ∧ p.pacSubsidies < 4 * ias ∧ p.otherQualifyingIncome = false

/-- Source: Lei 110/2009 [anexo] art. 139 n.º 1 (vigor 2018-01-10). Excluded if any ground is met. -/
def excluded (ias : Cents) (today : Date) (p : SelfEmployed) : Prop := ∃ x, excludedBy ias today p x

/-- Source: Lei 110/2009 [anexo] art. 139 n.º 3 (vigor 2018-01-10). Those excluded by d) and e) fall under arts. 97 to 99
(fishing) instead. -/
def underFishingRegime (ias : Cents) (today : Date) (p : SelfEmployed) : Prop :=
  excludedBy ias today p .d ∨ excludedBy ias today p .e

/-! ## Arts. 140 and 140-A: contracting entities -/

/-- One beneficiary of services and one provider over a civil year (cents). Services to companies of the same group are
added together (art. 140 n.º 3). -/
structure YearOfServices where
  /-- value of the provider's activity that benefited the entity and its group -/
  toEntity : Int
  /-- total value of the provider's activity -/
  total : Int
  /-- the provider's annual income from services -/
  servicesIncome : Int

/-- Source: Lei 110/2009 [anexo] art. 140 n.os 1–2 (vigor 2018-01-10). Contracting entity: a legal person, or an
individual with a business, that in the civil year takes more than 50 % of the value of the activity of a self-employed
worker who is subject to the duty to contribute and earns at least 6 × IAS a year from services. -/
def contractingEntity (ias : Int) (entityQualifies providerObliged : Bool) (y : YearOfServices) : Prop :=
  entityQualifies = true ∧ providerObliged = true ∧ y.total < 2 * y.toEntity ∧ 6 * ias ≤ y.servicesIncome

/-- Nature of the provider for art. 140-A. -/
inductive Provider
  | individualEntrepreneur | eirlHolder | otherSelfEmployed
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 140-A n.º 1 (vigor 1900-01-01). The status is "igualmente" assessed, on the terms of
art. 140, when the provider is an individual entrepreneur or the holder of an EIRL and the entity takes more than 50 %
of the total value of that activity in the same civil year. -/
def contractingEntityExt (ias : Int) (entityQualifies providerObliged : Bool) (p : Provider)
    (y : YearOfServices) : Prop :=
  (p = .individualEntrepreneur ∨ p = .eirlHolder) ∧ contractingEntity ias entityQualifies providerObliged y

/-- Contingency a contribution is earmarked for. -/
inductive Contingency
  | unemployment
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 140-A n.º 2 (vigor 1900-01-01). A contribution owed under the extension is destined
for protection in unemployment. -/
def extEarmark (ias : Int) (entityQualifies providerObliged : Bool) (p : Provider) (y : YearOfServices)
    (_ : contractingEntityExt ias entityQualifies providerObliged p y) : Contingency := .unemployment

/-- A provider has at most one contracting entity (counting a group as one) in each civil year. -/
theorem contracting_unique (ias total s a b : Int) (qa qb o : Bool) (hsum : a + b ≤ total)
    (ha : contractingEntity ias qa o ⟨a, total, s⟩) : ¬ contractingEntity ias qb o ⟨b, total, s⟩ := by
  simp only [contractingEntity] at *; omega

/-! ## Art. 145: when self-employed enrolment takes effect -/

/-- What a restart does when it comes more than 12 months after a cessation inside the first 12 months. -/
inductive LateRestart
  /-- n.º 3 applies: effect in the month of the restart -/
  | asRestart
  /-- it is still a "primeiro enquadramento": n.º 1 applies afresh -/
  | asFirstEnrolment
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 145 n.º 1 (vigor 2018-01-10). First enrolment takes effect on the 1st day of the
12th month after the month in which activity started. -/
def firstEffect (start : Month) : Month := start + 12

/-- Months of the 12 already counted when activity stops in month `cease`. -/
def countedMonths (countCessationMonth : Bool) (start cease : Month) : Nat :=
  cease - start + if countCessationMonth then 1 else 0

/-- Source: Lei 110/2009 [anexo] art. 145 n.º 4 (vigor 2018-01-10). After a cessation in the first 12 months and a restart
within the 12 months after it, the count resumes from the 1st day of the month of restart. -/
def suspendedEffect (countCessationMonth : Bool) (start cease restart : Month) : Month :=
  restart + (12 - countedMonths countCessationMonth start cease)

/-- Source: Lei 110/2009 [anexo] art. 145 n.os 1, 3 and 4 (vigor 2018-01-10). Month from whose 1st day enrolment has
effect, for activity started on `start` and possibly ceased and restarted once: n.º 1 without interruption; n.º 4 when
the cessation came before the enrolment took effect and the restart within 12 months; n.º 3 (month of the restart) when
the worker had already been enrolled; `late` settles the case the text leaves open. -/
def enrolmentEffect (countCessationMonth : Bool) (late : LateRestart) (start : Date) :
    Option (Date × Date) → Month
  | none => firstEffect (monthOf start)
  | some (cease, restart) =>
    if monthOf cease < firstEffect (monthOf start) then
      if restart ≤ addYears cease 1 then
        suspendedEffect countCessationMonth (monthOf start) (monthOf cease) (monthOf restart)
      else match late with
        | .asRestart => monthOf restart
        | .asFirstEnrolment => firstEffect (monthOf restart)
    else monthOf restart

/-- Source: Lei 110/2009 [anexo] art. 145 n.os 6–7 (vigor 2018-01-10). Spouse of a self-employed worker: enrolment has
effect from the month after the request, but never before the worker's own enrolment has effect. -/
def spouseEffect (request workerEffect : Month) : Month := max (request + 1) workerEffect

/-- The two ways of counting the month of cessation always differ by exactly one month. -/
theorem suspension_readings (s c r : Month) (h1 : s ≤ c) (h2 : c < s + 12) :
    suspendedEffect false s c r = suspendedEffect true s c r + 1 := by
  simp only [suspendedEffect, countedMonths]; simp; omega

/-- A stop and restart inside the same month leaves the n.º 1 date unchanged if that month is not counted; counting it
would make the interrupted worker's enrolment start a month earlier than without interruption. -/
theorem suspension_same_month (s c : Month) (h1 : s ≤ c) (h2 : c < s + 12) :
    suspendedEffect false s c c = firstEffect s ∧ suspendedEffect true s c c + 1 = firstEffect s := by
  simp only [suspendedEffect, countedMonths, firstEffect]; simp; omega

/-- If n.º 3 governs the late restart, a longer absence is worse: restarting within 12 months leaves at least one month
before enrolment has effect, restarting later leaves none. -/
theorem late_restart_inverts (start cease early lateR : Date)
    (h1 : monthOf start ≤ monthOf cease) (h2 : monthOf cease < firstEffect (monthOf start))
    (he : early ≤ addYears cease 1) (hl : ¬ lateR ≤ addYears cease 1) :
    monthOf early + 1 ≤ enrolmentEffect false .asRestart start (some (cease, early)) ∧
    enrolmentEffect false .asRestart start (some (cease, lateR)) = monthOf lateR := by
  simp only [enrolmentEffect, h2, he, hl, if_true, if_false, and_true, suspendedEffect, countedMonths]
  simp only [firstEffect] at h2
  simp; omega

/-! ## Art. 149: proof of elements -/

/-- Source: Lei 110/2009 [anexo] art. 149 n.º 1 (vigor 1900-01-01). The institution must ask the worker for proof whenever
data exchanged with the tax administration raise doubts. -/
def mustRequestProof (taxDataRaiseDoubts : Bool) : Prop := taxDataRaiseDoubts = true

/-- Source: Lei 110/2009 [anexo] art. 149 n.º 2 (vigor 1900-01-01). Worker's failure to answer the request by `deadline`:
leve if answered in the following 10 days, grave otherwise. -/
def proofOffence (deadline : Date) (answered : Option Date) : Contra := lateClass 10 deadline answered

/-! ## Art. 151-A: the worker's declarations -/

/-- Situation of a self-employed worker for art. 151-A. -/
structure Declarant where
  /-- subject to the duty to contribute -/
  obliged : Bool
  /-- relevant income assessed on taxable profit (n.º 7) -/
  onTaxableProfit : Bool
  /-- pensioner exempt under art. 157 n.º 1 b) -/
  exemptPensioner : Bool
  /-- holder of an occupational-risk pension exempt under art. 157 n.º 1 c) -/
  exemptOccupationalRisk : Bool

/-- Source: Lei 110/2009 [anexo] art. 151-A n.os 1 and 7 (vigor 2018-01-10). Who must declare every quarter: workers
subject to the duty to contribute, unless their relevant income is assessed on taxable profit. -/
def owesQuarterly (d : Declarant) : Prop := d.obliged = true ∧ d.onTaxableProfit = false

/-- Source: Lei 110/2009 [anexo] art. 151-A n.os 5, 6 and 7 (vigor 2018-01-10). Who must, in January, confirm or declare
the income of the previous civil year: every self-employed worker, obliged to contribute or not, except those exempt
under art. 157 n.º 1 b) or c) and those assessed on taxable profit. -/
def owesJanuary (d : Declarant) : Prop :=
  d.exemptPensioner = false ∧ d.exemptOccupationalRisk = false ∧ d.onTaxableProfit = false

/-- Source: Lei 110/2009 [anexo] art. 151-A n.º 3 (vigor 2018-01-10). `k` is a declaration month: January, April, July or
October. -/
def isDeclarationMonth (k : Month) : Prop := k % 3 = 0

/-- Income figures in one declaration (cents): sales of goods, services, and the other income of n.º 2. -/
structure Incomes where
  goods : Cents
  services : Cents
  otherRelevant : Cents

def Incomes.add (x y : Incomes) : Incomes :=
  ⟨x.goods + y.goods, x.services + y.services, x.otherRelevant + y.otherRelevant⟩

/-- Source: Lei 110/2009 [anexo] art. 151-A n.os 1 to 3 (vigor 2018-01-10). Content of the declaration of month `k`: the
totals of the three months immediately before it, given the income `inc` of each month. -/
def quarterlyContent (inc : Month → Incomes) (k : Month) : Incomes :=
  ((inc (k - 3)).add (inc (k - 2))).add (inc (k - 1))

/-- Source: Lei 110/2009 [anexo] art. 151-A n.º 3 (vigor 2018-01-10). The quarterly declaration of month `k` is due by the
last day of that month. -/
def declarationDeadline (k : Month) : Date := lastDayOf k

/-- Source: Lei 110/2009 [anexo] art. 151-A n.º 5 (vigor 2018-01-10). Content of the declaration made in January of
`year` (until the 31st, `⟨year, 1, 31⟩`): the same totals for the twelve months of the previous civil year. -/
def januaryContent (inc : Month → Incomes) (year : Nat) : Incomes :=
  (List.range 12).foldl (fun acc i => acc.add (inc ((year - 1) * 12 + i))) ⟨0, 0, 0⟩

/-- Source: Lei 110/2009 [anexo] art. 151-A n.º 4 (vigor 2018-01-10). After suspension or cessation in month `c`, the
quarterly declaration is still due at the next declaration month after `c`. -/
def finalDeclarationMonth (c : Month) : Month := nextQuarterMonth c

/-- Source: Lei 110/2009 [anexo] art. 151-A n.º 8 (vigor 2018-01-10). Any breach of the article is a leve
contra-ordenação, however late the worker complies. -/
def declarationOffence (deadline : Date) (declared : Option Date) : Contra :=
  match declared with
  | some t => if t ≤ deadline then .none else .leve
  | none => .leve

/-- Every month of income falls in the three months before exactly one declaration month, and that is the one n.º 4
points to for a cessation in that month. -/
theorem declaration_covers_once (c k : Month) (hk : isDeclarationMonth k) :
    (c < k ∧ k ≤ c + 3) ↔ k = finalDeclarationMonth c := by
  simp only [isDeclarationMonth, finalDeclarationMonth, nextQuarterMonth] at *; omega

/-! ## Art. 153: the contracting entity's declaration -/

/-- Source: Lei 110/2009 [anexo] art. 153 n.º 2 (vigor 1900-01-01). Services rendered in month `k` are declared, with the
rest of their civil quarter, by the 10th of the month after the quarter ends. -/
def servicesDeclarationDeadline (k : Month) : Date := dayOf (nextQuarterMonth k) 10

/-- Source: Lei 110/2009 [anexo] art. 153 n.º 1 (vigor 1900-01-01). What a contracting entity declares for the quarter
starting in month `q`: for each self-employed worker from whom it acquires services, the value of the services. -/
def servicesDeclared (workers : List Nat) (value : Nat → Month → Cents) (q : Month) : List (Nat × Cents) :=
  workers.map fun w => (w, value w q + value w (q + 1) + value w (q + 2))

/-- Source: Lei 110/2009 [anexo] art. 153 n.º 3 (vigor 1900-01-01). Contracting entity that misses the deadline: leve if it
complies in the following 30 days, grave otherwise. -/
def servicesDeclarationOffence (deadline : Date) (declared : Option Date) : Contra :=
  lateClass 30 deadline declared

/-- Finding. Whatever a worker billed in the first quarter (`a` to the entity, `b` to others, all services), the rest of
the year can make the entity a contracting entity or keep it from being one, so on 10 April nobody can know whether the
art. 153 duty binds it. -/
theorem contracting_status_open_at_Q1 (ias a b : Int) (hi : 0 ≤ ias) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (∃ a' b', 0 ≤ a' ∧ 0 ≤ b' ∧
      contractingEntity ias true true ⟨a + a', a + a' + (b + b'), a + a' + (b + b')⟩) ∧
    (∃ a' b', 0 ≤ a' ∧ 0 ≤ b' ∧
      ¬ contractingEntity ias true true ⟨a + a', a + a' + (b + b'), a + a' + (b + b')⟩) := by
  refine ⟨⟨b + 6 * ias + 1, 0, by omega, by omega, ?_⟩, ⟨0, a, by omega, ha, ?_⟩⟩
  · refine ⟨rfl, rfl, ?_, ?_⟩ <;> simp only [] <;> omega
  · simp only [contractingEntity]; omega

/-! ## Art. 155: payment by workers and contracting entities -/

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 1 (vigor 2018-01-10). The worker's contribution is due for month `k` from the
month enrolment has effect and, if there was an exemption, from the month it ended (`exemptUntil` = first month without
it). -/
def contributionDue (enrolmentFrom : Month) (exemptUntil : Option Month) (k : Month) : Prop :=
  enrolmentFrom ≤ k ∧ ∀ e, exemptUntil = some e → e ≤ k

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 2 (vigor 2018-01-10). The contribution of month `k` is paid between the 10th
and the 20th of the following month (first and last day). -/
def paymentWindow (k : Month) : Date × Date := (dayOf (k + 1) 10, dayOf (k + 1) 20)

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 3 (vigor 2018-01-10). Contracting entities: the civil year a contribution
refers to, given the year in which it is collected. -/
def entityReferenceYear (collectionYear : Nat) : Nat := collectionYear - 1

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 3 (vigor 2018-01-10). Contracting entities pay by the 20th of the month after
the one in which the collection document was issued. -/
def entityPaymentDeadline (issued : Date) : Date := dayOf (monthOf issued + 1) 20

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 4 (vigor 2018-01-10). Late payment, by the worker or the contracting entity:
leve if paid in the 30 days after the deadline, grave otherwise. -/
def paymentOffence (deadline : Date) (paid : Option Date) : Contra := lateClass 30 deadline paid

/-! ## Art. 166: base of the worker's spouse (unit: 1/120 cent) -/

/-- How the worker's relevant income is assessed: on the last three months (art. 162 n.º 1), or on the taxable profit of
the previous civil year (organised accounts, art. 162 n.º 3). -/
inductive Assessment
  | quarterly | annualProfit
  deriving DecidableEq, Repr

/-- Minimum bases of art. 163: for quarterly assessment the base `minBase` (1/120 cent) that yields the minimum
contribution of n.º 2; for organised accounts 1.5 × IAS (n.º 3). -/
def minimumBase (ias : Cents) (minBase : Int) : Assessment → Int
  | .quarterly => minBase
  | .annualProfit => 180 * ias

/-- The worker's monthly base before limits: one third of the quarterly relevant income or one twelfth of the annual
profit. Source: Lei 110/2009 [anexo] art. 163 n.os 1 and 3 (vigor 2019-01-01) -/
def workerMonthly (r : Cents) : Assessment → Int
  | .quarterly => 40 * r
  | .annualProfit => 10 * r

/-- Source: Lei 110/2009 [anexo] art. 166 n.º 1 (vigor 2018-01-10). Literal reading: base of a worker enrolled only as
spouse = 70 % of the self-employed worker's relevant income `r` as assessed, not below the minimum of art. 163. -/
def spouseBaseLiteral (ias : Cents) (minBase : Int) (m : Assessment) (r : Cents) : Int :=
  max (minimumBase ias minBase m) (84 * r)

/-- Source: Lei 110/2009 [anexo] art. 166 n.º 1 (vigor 2018-01-10). Monthly reading: 70 % of the worker's relevant income
brought to one month (÷ 3 or ÷ 12, as art. 163 does for the worker), not below the minimum of art. 163. -/
def spouseBaseMonthly (ias : Cents) (minBase : Int) (m : Assessment) (r : Cents) : Int :=
  max (minimumBase ias minBase m) (7 * workerMonthly r m / 10)

/-- In the monthly reading the spouse has exactly 70 % of the worker's base, before minimum and maximum limits. -/
theorem spouse_monthly_ratio (r : Int) (m : Assessment) :
    10 * (7 * workerMonthly r m / 10) = 7 * workerMonthly r m := by
  cases m <;> simp only [workerMonthly] <;> omega

/-- Finding. Literally, the base of the spouse is 2.1 times (quarterly) or 8.4 times (annual profit) the worker's own
base before limits; it exceeds it for every positive income, although n.º 1 sets it at "70 %" and n.º 2 lets the spouse
rise only "até ao limite do rendimento relevante dos trabalhadores independentes". -/
theorem spouse_literal_exceeds_worker (ias : Int) (minBase : Int) (m : Assessment) (r : Int) (h : 0 < r) :
    workerMonthly r m < spouseBaseLiteral ias minBase m r ∧
    10 * (84 * r) = (match m with | .quarterly => 21 | .annualProfit => 84) * workerMonthly r m := by
  cases m <;> simp only [workerMonthly, spouseBaseLiteral, minimumBase] <;> omega

/-- Two readings of "inferior até 20 % daquele que lhes foi aplicado". -/
inductive SpouseCut
  /-- a reduction of at most 20 %: not below 80 % of the income applied -/
  | byAtMost20
  /-- down to 20 % of the income applied -/
  | downTo20
  deriving DecidableEq, Repr

/-- Lowest share (%) of the income applied to the spouse that may be chosen. -/
def SpouseCut.floorPct : SpouseCut → Int
  | .byAtMost20 => 80
  | .downTo20 => 20

/-- Source: Lei 110/2009 [anexo] art. 166 n.º 2 (vigor 2018-01-10). Relevant income `x` the spouse may ask for, when the
worker has relevant income `r` and n.º 1 applied 70 % of it: lower, within the cut allowed, or higher up to `r`. The
minimum base of art. 163 still applies to the result. -/
def spouseMayChoose (c : SpouseCut) (r x : Int) : Prop :=
  c.floorPct * (70 * r) ≤ 10000 * x ∧ x ≤ r

/-- The lowest choice is 56 % of the worker's relevant income in one reading and 14 % in the other. -/
theorem spouse_cut_readings (r x : Int) :
    (spouseMayChoose .byAtMost20 r x ↔ 56 * r ≤ 100 * x ∧ x ≤ r) ∧
    (spouseMayChoose .downTo20 r x ↔ 14 * r ≤ 100 * x ∧ x ≤ r) := by
  simp only [spouseMayChoose, SpouseCut.floorPct]; omega

/-! ## Art. 169: who may join voluntary social insurance -/

/-- Compulsory social protection a person is under. -/
inductive Cover
  /-- none -/
  | uncovered
  /-- a compulsory regime that counts in the Portuguese social-security system -/
  | relevant
  /-- a compulsory regime that does not count in the Portuguese social-security system -/
  | notRelevant
  deriving DecidableEq, Repr

/-- A person applying for voluntary social insurance. -/
structure Applicant where
  portuguese : Bool
  adult : Bool
  fitForWork : Bool
  cover : Cover
  /-- works in foreign territory -/
  worksAbroad : Bool
  /-- covered by an international instrument binding Portugal -/
  coveredByInstrument : Bool
  /-- start of the current residence in Portugal, if resident -/
  residentSince : Option Date

/-- Source: Lei 110/2009 [anexo] art. 169 n.º 1 (vigor 1900-01-01). Conditions other than nationality: adult, fit for work,
and not under a compulsory regime, or only under one that does not count in the Portuguese system. -/
def generalConditions (p : Applicant) : Prop :=
  p.adult = true ∧ p.fitForWork = true ∧ p.cover ≠ .relevant

/-- Source: Lei 110/2009 [anexo] art. 169 n.os 1–3 (vigor 1900-01-01). Who may enrol on `today`: nationals meeting the
general conditions; nationals working abroad and not covered by an international instrument; foreigners and stateless
persons resident in Portugal for more than one year who meet the general conditions. -/
def mayJoinVoluntary (today : Date) (p : Applicant) : Prop :=
  (p.portuguese = true ∧ generalConditions p) ∨
  (p.portuguese = true ∧ p.worksAbroad = true ∧ p.coveredByInstrument = false) ∨
  (p.portuguese = false ∧ (∃ s, p.residentSince = some s ∧ addYears s 1 < today) ∧ generalConditions p)

/-! ## Art. 174: end of voluntary enrolment -/

/-- Source: Lei 110/2009 [anexo] art. 174 n.º 2 (vigor 1900-01-01). Failure to pay in time since `unpaidSince` is presumed
to show the wish to leave, unless payment is resumed before one year has passed. Assessed on `today`, once the year is
over. -/
def presumedToLeave (unpaidSince : Date) (resumed : Option Date) (today : Date) : Prop :=
  addYears unpaidSince 1 ≤ today ∧ ∀ r, resumed = some r → ¬ r < addYears unpaidSince 1

/-- Source: Lei 110/2009 [anexo] art. 174 n.º 3 (vigor 1900-01-01). Enrolment ends if the beneficiary comes under a
compulsory regime; the text does not say, as art. 169 n.º 1 does, that it must count in the Portuguese system. -/
def leavesByCompulsoryCover (newCover : Cover) : Prop := newCover ≠ .uncovered

/-- Source: Lei 110/2009 [anexo] art. 174 n.os 1–3 (vigor 1900-01-01). Enrolment in voluntary insurance ends: on request,
at any time; by unpaid contributions (n.º 2); or by coming under a compulsory regime (n.º 3). -/
def voluntaryEnrolmentEnds (requested : Bool) (unpaidSince resumed : Option Date) (newCover : Cover)
    (today : Date) : Prop :=
  requested = true ∨ (∃ u, unpaidSince = some u ∧ presumedToLeave u resumed today) ∨
    leavesByCompulsoryCover newCover

/-- Source: Lei 110/2009 [anexo] art. 174 n.º 4 (vigor 1900-01-01). Each month the entities benefiting from social
volunteers report those who stopped volunteering: here, those in `exits` (volunteer, month of exit) who left in `k`. -/
def volunteersToReport (exits : List (Nat × Month)) (k : Month) : List Nat :=
  (exits.filter fun e => e.2 = k).map (·.1)

/-- Read without the qualification of art. 169 n.º 1, art. 174 n.º 3 puts out a national who comes under a compulsory
regime that does not count in Portugal, although the same person may join again at once. -/
theorem foreign_regime_exit_reentry (today : Date) (p : Applicant) (hn : p.portuguese = true)
    (ha : p.adult = true) (hf : p.fitForWork = true) (hc : p.cover = .notRelevant) :
    leavesByCompulsoryCover p.cover ∧ mayJoinVoluntary today p := by
  simp [leavesByCompulsoryCover, mayJoinVoluntary, generalConditions, hn, ha, hf, hc]

/-! ## Arts. 177, 179: paying and ceasing to pay in voluntary insurance -/

/-- Who pays a contribution. -/
inductive Payer
  | beneficiary
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 177 n.os 1–2 (vigor 1900-01-01). The beneficiary answers for the contribution of month
`k` and pays it in the window of the self-employed workers (art. 155 n.º 2), by the 20th of the following month. -/
def voluntaryPayment (k : Month) : Payer × Date × Date := (.beneficiary, paymentWindow k)

/-- Source: Lei 110/2009 [anexo] art. 179 n.º 1 (vigor 1900-01-01). The duty to contribute ends in the month after the one
of the request: first month not owed. -/
def obligationEndOnRequest (request : Month) : Month := request + 1

/-- Source: Lei 110/2009 [anexo] art. 179 n.º 2 (vigor 1900-01-01). Non-payment for one year or more ends the duty from the
month after the last payment: first month not owed, if `lastPaid` is the last month paid and the months up to `now` are
unpaid. -/
def obligationEndOnDefault (lastPaid now : Month) : Option Month :=
  if 12 ≤ now - lastPaid then some (lastPaid + 1) else none

/-- Source: Lei 110/2009 [anexo] art. 179 n.º 2 (vigor 1900-01-01). Unpaid months still owed after the end date set by
n.º 2, for a beneficiary who makes no request. -/
def monthsOwed (lastPaid now : Month) : Nat :=
  match obligationEndOnDefault lastPaid now with
  | some e => e - 1 - lastPaid
  | none => now - lastPaid

/-- Debt by length of default: it grows by one contribution a month up to the 11th and is zero from the 12th on, because
the duty ends retroactively. (Resuming before then costs all the months plus interest, art. 178.) -/
theorem arrears_vanish (p n : Nat) : monthsOwed p (p + n) = if n < 12 then n else 0 := by
  simp only [monthsOwed, obligationEndOnDefault]
  by_cases h : n < 12
  · rw [if_neg (by omega), if_pos h]; simp only []; omega
  · rw [if_pos (by omega), if_neg h]; simp only []; omega

/-- End of enrolment: first month without it, from the month of the request or, failing one, from the month after the last
contribution paid. Source: Lei 110/2009 [anexo] art. 175 (vigor 1900-01-01) -/
def enrolmentEnd (request : Option Month) (lastPaid : Month) : Month :=
  match request with
  | some r => r
  | none => lastPaid + 1

/-- Finding. For every request month `r` (and no other month) enrolment has already ended while the contribution is still
owed. In the default case the two dates coincide. -/
theorem request_month_owed_not_enrolled (r lastPaid k : Month) :
    (enrolmentEnd (some r) lastPaid ≤ k ∧ k < obligationEndOnRequest r) ↔ k = r := by
  simp only [enrolmentEnd, obligationEndOnRequest]; omega

/-! ## Arts. 180–182: choosing and changing the escalão -/

/-- The table of escalões of art. 180 n.º 1 (missing from the DB text): how many there are, and each one's share of the
IAS in milli-percent. -/
structure Scale where
  count : Nat
  share : Nat → Rate

/-- Source: Lei 110/2009 [anexo] art. 180 n.º 1 (vigor 1900-01-01). Conventional base of escalão `e`, indexed to the IAS,
in 10⁻⁵ cent. The table itself is not in the DB text ("ver documento original") and is a parameter. -/
def voluntaryBase (s : Scale) (ias : Cents) (e : Nat) : Int := scaled ias (s.share e)

/-- Source: Lei 110/2009 [anexo] art. 180 n.os 1–2 (vigor 1900-01-01). The beneficiary chooses any escalão; one enrolled at
or above the age of the anexo I table may not go above the 5.º, unless art. 183 allows it (`art183`). -/
def mayChooseEscalao (s : Scale) (mapAge ageAtEnrolment : Nat) (art183 : Bool) (e : Nat) : Prop :=
  1 ≤ e ∧ e ≤ s.count ∧ (ageAtEnrolment < mapAge ∨ e ≤ 5 ∨ art183 = true)

/-- Source: Lei 110/2009 [anexo] art. 181 n.os 1–3 (vigor 1900-01-01). Change from escalão `cur` to `new`: downwards always;
upwards only to the next one, after contributions on the same escalão for at least 12 consecutive months and below the age
of the anexo I table. -/
def mayChangeEscalao (s : Scale) (mapAge age consecutiveMonths cur new : Nat) : Prop :=
  1 ≤ new ∧ new ≤ s.count ∧
    (new < cur ∨ (new = cur + 1 ∧ 12 ≤ consecutiveMonths ∧ age < mapAge))

/-- Source: Lei 110/2009 [anexo] art. 182 n.º 2 (vigor 1900-01-01). Months counted towards the 12 of art. 181 n.º 3 a), with
`before` months paid on the escalão up to the cessation, `_gap` months without enrolment and `after` since the new
enrolment. The gap is never counted; `bridges` says whether the months before it still join those after it. -/
def counted182 (bridges : Bool) (before _gap after : Nat) : Nat :=
  (if bridges then before else 0) + after

/-- Source: Lei 110/2009 [anexo] art. 182 n.º 1 (vigor 1900-01-01). Escalão `new` on a new enrolment after a cessation: the
one in force before it, or another one if the requirements of art. 181 for a change are met (`months` counted by n.º 2). -/
def reenrolEscalao (s : Scale) (mapAge age months prev new : Nat) : Prop :=
  new = prev ∨ mayChangeEscalao s mapAge age months prev new

/-- From the anexo I age on, no change and no cessation followed by a new enrolment ever raises the escalão (outside
art. 183). -/
theorem no_rise_after_mapAge (s : Scale) (mapAge age months prev new : Nat) (h : mapAge ≤ age)
    (hr : reenrolEscalao s mapAge age months prev new) : new ≤ prev := by
  simp only [reenrolEscalao, mayChangeEscalao] at hr; omega

/-- At the moment of re-enrolment, the option for a higher escalão exists only if the months paid before the gap are kept;
otherwise the count starts at zero and the reference in n.º 1 to the requirements for a change could only go downwards. -/
theorem reenrol_needs_bridge (s : Scale) (mapAge age before gap prev new : Nat) :
    (reenrolEscalao s mapAge age (counted182 false before gap 0) prev new → new ≤ prev) ∧
    (12 ≤ before → age < mapAge → prev + 1 ≤ s.count →
      reenrolEscalao s mapAge age (counted182 true before gap 0) prev (prev + 1)) := by
  simp [reenrolEscalao, mayChangeEscalao, counted182]; omega

/-- Finding. A beneficiary who held an escalão above the 5.º and re-enrols at or over the anexo I age, outside art. 183:
art. 182 n.º 1 keeps the escalão, art. 180 n.º 2 forbids it. -/
theorem reenrol_age_conflict (s : Scale) (mapAge age months prev : Nat) (h5 : 5 < prev) (hage : mapAge ≤ age) :
    reenrolEscalao s mapAge age months prev prev ∧ ¬ mayChooseEscalao s mapAge age false prev := by
  simp [reenrolEscalao, mayChooseEscalao]; omega

end Law.Acts.Lei_110_2009.P002
