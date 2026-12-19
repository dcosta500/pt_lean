import Law.Common

/-!
# DR 1-A/2011 (regulamentação do Código dos Regimes Contributivos) — batch 013: arts. 4, 8, 16, 17, 19, 20, 26, 28,
29, 37, 43, 45, 46, 47, 49, 52, 57-B, 59, 64, 67, 70, 73, 81, 83

Formalized:
* art. 4: 10-day period to answer the social security's request for clarification.
* art. 8: employer communications (cessation, suspension, change of contract type or of permanent pay) due by day 10 of
  the month after the event, through Segurança Social Direta or the interoperability platform.
* art. 16: working time declared in days, at most 30 a month; effective paid days for partial months of full-time
  contracts; one day per started block of five hours (cap 30).
* art. 17: local/coastal fishing: three days per auction-sale day, cap 30; protocol within three months.
* art. 19: home work: 30 days when pay ≥ RMMG, otherwise pay / daily RMMG.
* art. 20: proration formula (base / 30 × days) and the n.º 5/6 cases where it applies; arrears declared in the
  month paid; fees (art. 130 of the Code) declared by the beneficiary via Segurança Social Direta.
* art. 26: the correction windows (two months after the declaration month: timely; up to four months after the due
  date: late; afterwards only on request with proof and favourable decision); retroactive admission.
* art. 28: notice with a 10-day period, after which the ex officio procedure starts.
* art. 29: ex officio supply: base + other pay in the system; failing the base, RMMG for 30 days (effective-pay base).
* art. 37: 10-day period for the employer; on default, ex officio framing at the minimum base (a parameter: art. 66
  n.º 1 of the Code was not read).
* art. 43: pre-retirement agreement sent within 5 days of its entry into force; if late, effect from the next month.
* art. 45: intermittent contract copy within 5 days of the admission/conversion communication.
* art. 46: registration by equivalence for at most 6 months in each 12-month period of the contract.
* art. 47: reframing (arts. 105-107 of the Code) from the month after verification: ex officio with ≥ 40 known years,
  otherwise on the employer's documented request.
* art. 49: domestic workers' effective-pay base from the month after the documents; pay updates within 5 days.
* art. 52: religious members' cessation: non-inclusion as request (≥ 40 known years); suspension and cessation from the
  month after the request; refusal leads to ex officio correction.
* art. 57-B: deemed delivered on successful submission; monthly substitution in the same month; quarterly substitution
  up to the 15th day after the art. 151-A n.º 3 deadline; annual declaration only after a quarterly one; weekend/holiday
  roll-over.
* art. 59: exemption test (average monthly pay of the previous quarter ≥ IAS); 10-day proof period (extendable);
  contributions below the despacho minimum disregarded.
* art. 64: spouse's relevant income (last TI income if TI exempt; 1,5 IAS if no TI income in 12 months); option timing;
  spouse rate = TI rate.
* art. 67: 30-day period to decide a duly instructed request; who is notified.
* art. 70: registration of 30 days per employer for monthly activity (unless equivalence), cap 30 across several links,
  the five-hour rule for hourly work.
* art. 73: equivalent values for each alínea of art. 72 n.º 1 (alíneas named by letter only).
* art. 81: instalments: at most 150, monthly, equal (progressive only exceptionally), due by month end.
* art. 83: who may request the contribution status statement, creditor version limited to debt yes/no, 10-day issue.

Triaged: none.

Modelling choices and readings:
* Periods in "dias" are counted as calendar days (`Date.addDays`). The articles do not say how to count (calendar vs
  business days); a different counting rule only changes `addDays` here.
* Months are indexed by `monthIdx` (y·12 + m − 1); "a partir do mês seguinte" = `monthIdx + 1`.
* art. 16 n.º 5 / art. 70 n.º 8: "por cada conjunto de cinco horas ... um dia e, quando ... exceda múltiplos de cinco,
  ... mais um dia" is a ceiling: ⌈h / 5⌉, capped at 30 (`hoursToDays`). Both articles state the same rule; art. 70 n.º 8
  reuses the definition. `hoursToDays_one_hour`: even one hour counts as a full day.
* art. 19 b): "valor diário da remuneração mínima mensal garantida" read as RMMG / 30 (consistent with art. 20 n.º 5);
  days rounded down (the article gives no rounding). `art19_continuous_at_threshold` and `domicileDays_le_30`.
* art. 20 n.º 5: amounts kept exact up to integer cents by flooring `base * days / 30` (no rounding rule is given).
* art. 26 n.º 1 counts from the month of the declaration; n.º 2 from the date the elements were or should have been
  declared. Both are inputs; n.º 1 is checked first (the "ainda" of n.º 2 reads it as the window after n.º 1).
* art. 43: when the agreement is sent on time, the article fixes no effect date (n.º 2 only says the framing is
  altered); modelled as `PreRetirementEffect.onTime`.
* art. 47 n.º 1 a) applies whenever at least 40 years are directly known; b) otherwise (a reading of "toda ou parte").
* art. 64 n.º 3 and n.º 4 overlap when the TI is exempt and the last relevant income is older than 12 months: n.º 3
  keeps that income, n.º 4 imposes 1,5 IAS. Two readings encoded (`spouseIncomeN3First`, `spouseIncomeN4First`);
  `art64_readings_differ`. Not reported as a finding: whether an exempt TI can have no relevant income apurado in 12
  months depends on art. 157/162 of the Code, not read here. 1,5 IAS is floored to whole cents.
* art. 73 c): "a diferença entre a remuneração efectiva ... e o valor que seria considerado ... caso a incapacidade fosse
  absoluta" read as (absolute-incapacity value − effective pay); e): average of the last three months with registration.
* art. 81 n.º 4 "progressividade": non-decreasing instalments, only with the exceptional authorization.
* art. 57-B n.º 5 roll-over: holidays are an input predicate; roll-over is searched for at most 10 days.
* Judgments (financial capacity, risk, "prova inequívoca", "pedido fundamentado", Code conditions) are Bool inputs.

Findings: none.

Left out: art. 20 n.º 1 (the system computes values under arts. 29, 32, 40 of the Code) and n.º 2 (declare other
amounts), art. 29 n.º 1 (monthly check), art. 37 n.º 1 (registration), art. 49 n.º 1 (documents), art. 57-B n.º 6
(proof requests), art. 59 n.º 1 and n.º 4 (references to arts. 157/162 of the Code), art. 81 n.º 2/3 (judgment factors,
reduced interest). Revoked numbers (art. 8 n.º 2, art. 16 n.º 6, art. 70 n.º 3/4) are not modelled.
-/

namespace Law.Acts.DR_1_A_2011.P013

open Law

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Month index `y * 12 + (m - 1)`. -/
def monthIdx (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- Add `k` calendar months, clamping the day to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Day `d` of the month after `t`. -/
def dayOfNextMonth (t : Date) (d : Nat) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, d⟩ else ⟨t.y, t.m + 1, d⟩

/-- An act done on `act` respects a period of `k` days starting on `start`. -/
def withinDays (start act : Date) (k : Nat) : Bool := decide (act ≤ start.addDays k)

/-- A period of `k` days from `start` has run out by `asOf` without the act (or the act came after it). -/
def periodExpiredWithout (start asOf : Date) (k : Nat) (act : Option Date) : Bool :=
  decide (start.addDays k < asOf) && match act with
    | none => true
    | some d => decide (start.addDays k < d)

/-! ## Art. 4 — clarifications -/

/-- Source: DR 1-A/2011 [corpo] art. 4 (vigor 1900-01-01). Employers and workers must answer the social security's request within 10 days, where elements are missing or data obtained by interconnection or ex officio raise doubts. -/
def clarificationTimely (missingElements doubts : Bool) (requested answered : Date) : Bool :=
  !(missingElements || doubts) || withinDays requested answered 10

/-! ## Art. 8 — communication of cessation, suspension and contract changes -/

/-- Channels allowed for the art. 8 declarations. -/
inductive Channel | segurancaSocialDireta | interoperabilidade | other
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 8 n.º 1 (vigor 2026-01-01). Deadline: day 10 of the month after the cessation, suspension, change of contract type or of permanent pay. -/
def art8Deadline (occurred : Date) : Date := dayOfNextMonth occurred 10

/-- Source: DR 1-A/2011 [corpo] art. 8 n.º 1 (vigor 2026-01-01). The employer's declaration is compliant if filed by the deadline through Segurança Social Direta or the interoperability platform. -/
def art8Compliant (occurred filed : Date) (ch : Channel) : Bool :=
  decide (filed ≤ art8Deadline occurred) && decide (ch ≠ Channel.other)

/-- An event on 1 December has its deadline on 10 January (40 days later); one on 31 December only 10 days later. -/
theorem art8_deadline_spread :
    art8Deadline ⟨2026, 12, 1⟩ = ⟨2027, 1, 10⟩ ∧ art8Deadline ⟨2026, 12, 31⟩ = ⟨2027, 1, 10⟩ := by decide

/-! ## Art. 16, 17, 19 — declared working time -/

/-- Source: DR 1-A/2011 [corpo] art. 16 n.º 1 e 2 (vigor 2026-01-01). Working time is declared in days, at most 30 per month. -/
def maxDaysPerMonth : Nat := 30

/-- Source: DR 1-A/2011 [corpo] art. 16 n.º 3 e 4 (vigor 2026-01-01). Start, interruption, suspension or end of a full-time contract (and very short contracts): the effective days worked with pay are declared, within the monthly cap. -/
def effectiveDaysDeclared (paidDaysWorked : Nat) : Nat := min maxDaysPerMonth paidDaysWorked

/-- Source: DR 1-A/2011 [corpo] art. 16 n.º 5 (vigor 2026-01-01). Hourly pay: one day per set of five hours, plus one more day when the hours exceed a multiple of five, at most 30 per month (= min 30 ⌈h/5⌉). -/
def hoursToDays (h : Nat) : Nat := min maxDaysPerMonth ((h + 4) / 5)

/-- Even a single hour of work is declared as a full day. -/
theorem hoursToDays_one_hour : ∀ h, 0 < h → h ≤ 5 → hoursToDays h = 1 := by
  intro h h0 h5; unfold hoursToDays maxDaysPerMonth; omega

/-- The cap of 30 days is reached at 146 hours; any further hours add nothing. -/
theorem hoursToDays_saturates : ∀ h, 146 ≤ h → hoursToDays h = 30 := by
  intro h hh; unfold hoursToDays maxDaysPerMonth; omega

theorem hoursToDays_mono : ∀ a b, a ≤ b → hoursToDays a ≤ hoursToDays b := by
  intro a b h; unfold hoursToDays maxDaysPerMonth; omega

/-- Source: DR 1-A/2011 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Local and coastal fishing paid on the auctioned catch: three days declared per day of auction sale, at most 30 per month (declared by the boat owner at the auction entity). -/
def fishingDays (saleDays : Nat) : Nat := min 30 (3 * saleDays)

/-- Ten days of auction sales already fill the month. -/
theorem fishingDays_saturate : ∀ s, 10 ≤ s → fishingDays s = 30 := by
  intro s h; unfold fishingDays; omega

/-- Source: DR 1-A/2011 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The support protocol between social security and the auction entities is due within at most three months (start date an input). -/
def fishingProtocolDeadline (start : Date) : Date := addMonths start 3

/-- Source: DR 1-A/2011 [corpo] art. 19 (vigor 1900-01-01). Home work: 30 days when declared pay ≥ RMMG; otherwise pay divided by the daily RMMG (RMMG / 30), rounded down. Amounts in Nat cents. -/
def domicileDays (pay rmmg : Nat) : Nat :=
  if rmmg ≤ pay then 30 else pay * 30 / rmmg

theorem domicileDays_le_30 (pay rmmg : Nat) : domicileDays pay rmmg ≤ 30 := by
  unfold domicileDays
  split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    have : pay ≤ rmmg := Nat.le_of_lt (Nat.lt_of_not_le h)
    rw [Nat.mul_comm rmmg 30, Nat.mul_comm pay 30]
    exact Nat.mul_le_mul_left 30 this

/-- Alínea b) applied at pay = RMMG would also give 30: the two alíneas meet without a jump. -/
theorem art19_continuous_at_threshold (rmmg : Nat) (h : 0 < rmmg) : rmmg * 30 / rmmg = 30 := by
  rw [Nat.mul_comm]; exact Nat.mul_div_cancel 30 h

/-! ## Art. 20 — remuneration values -/

/-- Source: DR 1-A/2011 [corpo] art. 20 n.º 5 (vigor 2026-01-01). Valor Remuneração = (Remuneração Base / 30 dias) × dias a considerar (floored to the cent). -/
def proratedRemuneration (base : Cents) (days : Nat) : Cents := base * (days : Int) / 30

/-- Situations listed in art. 20 n.º 5 and n.º 6. -/
inductive ProrateCase
  | activityAndInactivitySameMonth  -- n.º 5
  | conventionalBase                -- n.º 6 a)
  | systemMonthlyPartialActivity    -- n.º 6 b)
  | employerDidNotConfirm           -- n.º 6 c)
  | other
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 20 n.º 5 e 6 (vigor 2026-01-01). Whether the proration formula is used. -/
def usesProrateFormula : ProrateCase → Bool
  | .other => false
  | _ => true

/-- Source: DR 1-A/2011 [corpo] art. 20 n.º 3 e 4 (vigor 2026-01-01). Arrears, adjustments and multi-month commissions/bonuses are declared in the month paid and attributed to their reference months; art. 130 fees are declared separately by the beneficiary through Segurança Social Direta. Returns (declaration month, reference months). -/
def arrearsDeclaration (paidMonth : Nat) (referenceMonths : List Nat) : Nat × List Nat :=
  (paidMonth, referenceMonths)

/-- A full month of 30 days gives back the base. -/
theorem prorate_full_month (base : Cents) : proratedRemuneration base 30 = base := by
  unfold proratedRemuneration; simp only [Cents] at *; omega

/-! ## Art. 26 — correction of declared elements -/

inductive CorrectionStatus | timely | late | onRequestOnly
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 26 n.º 1, 2 e 3 (vigor 2026-01-01). Status of a correction: within the two months after the month of the declaration it is timely (n.º 1); up to four months after the date the elements were or should have been declared it is allowed but late (n.º 2); afterwards only on request with proof and favourable decision, and late (n.º 3). -/
def correctionStatus (declarationMonth dueOrDeclared correction : Date) : CorrectionStatus :=
  if monthIdx correction ≤ monthIdx declarationMonth + 2 then .timely
  else if correction ≤ addMonths dueOrDeclared 4 then .late
  else .onRequestOnly

/-- Source: DR 1-A/2011 [corpo] art. 26 n.º 2 e 3 (vigor 2026-01-01). A correction is accepted in the n.º 1/2 windows; afterwards only with request, proof and a favourable decision. -/
def correctionAccepted (s : CorrectionStatus) (requestWithProof favourableDecision : Bool) : Bool :=
  match s with
  | .onRequestOnly => requestWithProof && favourableDecision
  | _ => true

/-- Source: DR 1-A/2011 [corpo] art. 26 n.º 4 (vigor 2026-01-01). A declaration for periods before the communicated start of activity is accepted only if the contribution is not time-barred and retroaction of the admission was granted (on unequivocal proof of the prior employment). -/
def preAdmissionDeclarationAccepted (contributionPrescribed retroactionGranted : Bool) : Bool :=
  !contributionPrescribed && retroactionGranted

/-- January elements declared on 10 February: timely until 30 April, late from 1 May to 10 June, request-only after. -/
theorem art26_windows :
    correctionStatus ⟨2026, 2, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 4, 30⟩ = .timely ∧
    correctionStatus ⟨2026, 2, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 5, 1⟩ = .late ∧
    correctionStatus ⟨2026, 2, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 6, 10⟩ = .late ∧
    correctionStatus ⟨2026, 2, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 6, 11⟩ = .onRequestOnly := by decide

/-! ## Art. 28, 29 — ex officio supply -/

/-- Source: DR 1-A/2011 [corpo] art. 28 (vigor 2026-01-01). After the notice, the employer has 10 days to supply or justify the missing element; then the ex officio procedure starts. -/
def oficiosoSupplyTriggered (notified asOf : Date) (suppliedOrJustified : Option Date) : Bool :=
  periodExpiredWithout notified asOf 10 suppliedOrJustified

/-- Source: DR 1-A/2011 [corpo] art. 29 n.º 2 e 3 (vigor 2026-01-01). Remuneration used for ex officio supply: base plus other remuneration in the system; with no base on record and an effective-pay base of incidence, the RMMG for 30 days. `none`: the article does not fix the value (conventional base without base on record). -/
def oficiosoRemuneration (baseInSystem : Option Cents) (otherInSystem rmmg : Cents)
    (effectivePayBase : Bool) : Option Cents :=
  match baseInSystem with
  | some b => some (b + otherInSystem)
  | none => if effectivePayBase then some rmmg else none

/-! ## Art. 37 — members of statutory bodies -/

/-- Source: DR 1-A/2011 [corpo] art. 37 n.º 2 e 3 (vigor 1900-01-01). If the employer does not provide the elements within 10 days of the notice, the worker is framed ex officio with the base fixed at the minimum of art. 66 n.º 1 of the Code (`minBase`, a parameter). `none` while no ex officio framing applies. -/
def statutoryMemberOficioso (notified asOf : Date) (provided : Option Date) (minBase : Cents) : Option Cents :=
  if periodExpiredWithout notified asOf 10 provided then some minBase else none

/-! ## Art. 43, 45, 46 — pre-retirement and intermittent contracts -/

inductive PreRetirementEffect
  | onTime                 -- n.º 2: framing altered; effect date not fixed by the article
  | fromMonth (idx : Nat)  -- n.º 3: from the month after presentation
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 43 n.º 1, 2 e 3 (vigor 2018-07-03). The agreement must be sent within 5 days of its entry into force; if sent later, the new framing takes effect from the month after presentation. -/
def preRetirementEffect (agreementInForce presented : Date) : PreRetirementEffect :=
  if withinDays agreementInForce presented 5 then .onTime else .fromMonth (monthIdx presented + 1)

/-- One day late: the effect moves to the month after presentation. -/
theorem art43_one_day_late :
    preRetirementEffect ⟨2026, 3, 2⟩ ⟨2026, 3, 7⟩ = .onTime ∧
    preRetirementEffect ⟨2026, 3, 2⟩ ⟨2026, 3, 8⟩ = .fromMonth (monthIdx ⟨2026, 4, 1⟩) := by decide

/-- Source: DR 1-A/2011 [corpo] art. 45 n.º 1 e 2 (vigor 1900-01-01). The intermittent contract copy is due within 5 days of the admission (or conversion) communication, or together with it. -/
def intermittentCopyTimely (communication delivered : Date) : Bool :=
  withinDays communication delivered 5

/-- Source: DR 1-A/2011 [corpo] art. 46 (vigor 1900-01-01). Registration by equivalence (art. 94 of the Code) for intermittent contracts: at most 6 months in each 12-month period of the contract, when the Labour Code conditions are met. -/
def intermittentEquivalenceMonths (inactiveMonthsInPeriod : Nat) (labourCodeConditions : Bool) : Nat :=
  if labourCodeConditions then min 6 inactiveMonthsInPeriod else 0

/-! ## Art. 47, 49, 52 — reframing, domestic service, religious members -/

/-- Source: DR 1-A/2011 [corpo] art. 47 n.º 1 e 2 (vigor 1900-01-01). Month from which the reframing (arts. 105-107 of the Code) takes effect: ex officio when at least 40 years of career are directly known (a), otherwise after the employer's documented request (b, documents supplied by the worker); always the month after verification. -/
def art47EffectiveMonth (knownCareerYears : Nat) (otherConditions : Bool) (knowledgeMonth : Nat)
    (documentedRequestMonth : Option Nat) : Option Nat :=
  if !otherConditions then none
  else if 40 ≤ knownCareerYears then some (knowledgeMonth + 1)
  else documentedRequestMonth.map (· + 1)

/-- Source: DR 1-A/2011 [corpo] art. 49 n.º 2 (vigor 1900-01-01). Domestic worker's effective pay becomes the base of incidence from the month after the agreement and fitness certificate are presented. -/
def domesticEffectiveBaseFrom (documentsMonth : Nat) : Nat := documentsMonth + 1

/-- Source: DR 1-A/2011 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Pay updates are communicated within 5 days. -/
def domesticUpdateTimely (updated communicated : Date) : Bool := withinDays updated communicated 5

inductive ReligiousObligation | contributing | suspended | ceased
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 52 n.º 1 (vigor 1900-01-01). With at least 40 years of career directly known (and the other conditions), leaving the member out of the declaration counts as the request to cease. -/
def omissionIsRequest (knownCareerYears : Nat) (otherConditions omittedFromDeclaration : Bool) : Bool :=
  decide (40 ≤ knownCareerYears) && otherConditions && omittedFromDeclaration

/-- Source: DR 1-A/2011 [corpo] art. 52 n.º 3, 4 e 5 (vigor 1900-01-01). Status in month `m` after a request in `requestMonth`: suspended from the next month while pending; ceased from the next month if granted; if refused, contributions are due (declarations corrected ex officio). -/
def religiousObligation (requestMonth m : Nat) (decision : Option Bool) : ReligiousObligation :=
  if m ≤ requestMonth then .contributing
  else match decision with
    | none => .suspended
    | some true => .ceased
    | some false => .contributing

/-- Suspension (n.º 3) and cessation (n.º 5) start in the same month: a grant leaves no month with contributions due. -/
theorem art52_no_gap (r m : Nat) (h : r < m) :
    religiousObligation r m none = .suspended ∧ religiousObligation r m (some true) = .ceased := by
  unfold religiousObligation
  have : ¬ m ≤ r := Nat.not_le.mpr h
  simp [this]

/-! ## Art. 57-B, 59, 64 — independent workers -/

/-- Business day: Monday to Friday and not a holiday (holidays are an input). -/
def isBusinessDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- First business day on or after `d`, searching at most `fuel` days. -/
def rollForward (holiday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | fuel + 1 => if isBusinessDay holiday d then d else rollForward holiday (d.addDays 1) fuel

/-- Source: DR 1-A/2011 [corpo] art. 57-B n.º 5 (vigor 2018-07-03). A deadline ending on Saturday, Sunday or a holiday moves to the next business day. -/
def effectiveDeadline (holiday : Date → Bool) (d : Date) : Date := rollForward holiday d 10

/-- Source: DR 1-A/2011 [corpo] art. 57-B n.º 1 (vigor 2018-07-03). Electronic declarations count as delivered on successful submission; returns the delivery date. -/
def deliveredOn (submittedSuccessfully : Option Date) : Option Date := submittedSuccessfully

/-- Source: DR 1-A/2011 [corpo] art. 57-B n.º 2 e 3 (vigor 2018-07-03). Monthly (art. 151-A n.º 1) data may be replaced during the declaration's own month (the last one counts); quarterly data up to the 15th day after the art. 151-A n.º 3 deadline. -/
def substitutionAllowed (quarterly : Bool) (declarationMonth art151AN3Deadline substitution : Date) : Bool :=
  if quarterly then decide (substitution ≤ art151AN3Deadline.addDays 15)
  else decide (monthIdx substitution = monthIdx declarationMonth)

/-- Source: DR 1-A/2011 [corpo] art. 57-B n.º 4 (vigor 2018-07-03). Only independent workers obliged to at least one quarterly declaration on the previous year's income must make the art. 151-A n.º 5 declaration. -/
def annualDeclarationRequired (quarterlyObligationsPrevYear : Nat) : Bool := decide (1 ≤ quarterlyObligationsPrevYear)

/-- 12 December 2026 is a Saturday: with no holidays, the deadline moves to Monday 14 December. -/
theorem art57B_weekend_rollover : effectiveDeadline (fun _ => false) ⟨2026, 12, 12⟩ = ⟨2026, 12, 14⟩ := by
  decide +kernel

/-- Source: DR 1-A/2011 [corpo] art. 59 n.º 2 (vigor 2018-07-03). Exemption condition of art. 157 n.º 1 a) iii): average monthly remuneration in the quarter before ≥ IAS (tested exactly as sum ≥ 3 × IAS). -/
def accumulationExemptionMet (m1 m2 m3 ias : Cents) : Bool := decide (m1 + m2 + m3 ≥ 3 * ias)

/-- Source: DR 1-A/2011 [corpo] art. 59 n.º 3 (vigor 2018-07-03). When the pay cannot be established, the worker has 10 days (plus any extension granted on a reasoned request) to prove it, failing which the exemption is not recognised. -/
def exemptionProofTimely (notified : Date) (extensionDays : Nat) (proved : Option Date) : Bool :=
  match proved with
  | none => false
  | some d => decide (d ≤ notified.addDays (10 + extensionDays))

/-- Source: DR 1-A/2011 [corpo] art. 59 n.º 5 (vigor 2018-07-03). A relevant income whose contribution would be below the despacho minimum is disregarded for the base of incidence. -/
def relevantForBase (contribution despachoMinimum : Cents) : Bool := decide (despachoMinimum ≤ contribution)

/-- Source: DR 1-A/2011 [corpo] art. 64 n.º 1 e 2 (vigor 2018-07-03). The spouse's option of art. 166 n.º 2 is exercised quarterly (at the art. 151-A n.º 3 moments), or annually under organised accounting; absent the option, the art. 166 n.º 1 base stays. -/
def spouseOptionPeriodMonths (organisedAccounting : Bool) : Nat := if organisedAccounting then 12 else 3

/-- 1,5 IAS, floored to the cent. -/
def oneAndHalfIas (ias : Cents) : Cents := 3 * ias / 2

/-- Source: DR 1-A/2011 [corpo] art. 64 n.º 3 e 4 (vigor 2018-07-03). Spouse's relevant income, reading 1 (n.º 3 first): exempt TI → last relevant income; else no TI income in 12 months → 1,5 IAS; else the TI income. -/
def spouseIncomeN3First (tiExempt : Bool) (lastTiIncome : Option Cents) (incomeInLast12 : Bool)
    (currentTiIncome ias : Cents) : Cents :=
  match tiExempt, lastTiIncome with
  | true, some x => x
  | _, _ => if incomeInLast12 then currentTiIncome else oneAndHalfIas ias

/-- Source: DR 1-A/2011 [corpo] art. 64 n.º 3 e 4 (vigor 2018-07-03). Spouse's relevant income, reading 2 (n.º 4 first): no TI income in 12 months → 1,5 IAS; else exempt TI → last relevant income; else the TI income. -/
def spouseIncomeN4First (tiExempt : Bool) (lastTiIncome : Option Cents) (incomeInLast12 : Bool)
    (currentTiIncome ias : Cents) : Cents :=
  if !incomeInLast12 then oneAndHalfIas ias
  else match tiExempt, lastTiIncome with
    | true, some x => x
    | _, _ => currentTiIncome

/-- Source: DR 1-A/2011 [corpo] art. 64 n.º 6 (vigor 2018-07-03). The spouse's contribution rate is the independent worker's rate. -/
def spouseRate (tiRate : Rate) : Rate := tiRate

/-- The readings differ exactly when the TI is exempt with a last income on record older than 12 months (and that income ≠ 1,5 IAS). -/
theorem art64_readings_differ (x ias c : Cents) (h : x ≠ oneAndHalfIas ias) :
    spouseIncomeN3First true (some x) false c ias ≠ spouseIncomeN4First true (some x) false c ias := by
  simp [spouseIncomeN3First, spouseIncomeN4First]; exact h

theorem art64_readings_agree_otherwise (e : Bool) (l : Option Cents) (c ias : Cents) :
    spouseIncomeN3First e l true c ias = spouseIncomeN4First e l true c ias := by
  cases e <;> cases l <;> simp [spouseIncomeN3First, spouseIncomeN4First]

/-! ## Art. 67 — decisions on requests -/

/-- Source: DR 1-A/2011 [corpo] art. 67 n.º 1 (vigor 1900-01-01). The institution must decide within 30 days of the duly instructed request. -/
def requestDecisionDeadline (instructedRequest : Date) : Date := instructedRequest.addDays 30

/-- Source: DR 1-A/2011 [corpo] art. 67 n.º 2 (vigor 1900-01-01). The decision goes to the applicant and, for a social volunteer, also to the benefiting institution. Returns the number of addressees. -/
def decisionAddressees (socialVolunteer : Bool) : Nat := if socialVolunteer then 2 else 1

/-! ## Art. 70 — registration of working time -/

/-- Source: DR 1-A/2011 [corpo] art. 70 n.º 1, 2, 6 e 7 (vigor 2026-01-01). Monthly activity (including conventional bases, auction-sale fishing, daily/hourly domestic service, very short contracts) is registered as 30 days per employer, unless registration by equivalence applies (`none`: not governed here). -/
def registeredDaysPerEmployer (equivalence : Bool) : Option Nat := if equivalence then none else some 30

/-- Source: DR 1-A/2011 [corpo] art. 70 n.º 5 (vigor 2026-01-01). With several links, registered days are capped at 30 per month. -/
def registeredDaysTotal (perLink : List Nat) : Nat := min 30 perLink.sum

/-- Source: DR 1-A/2011 [corpo] art. 70 n.º 8 (vigor 2026-01-01). Hourly hiring: one day per set of five hours plus one when a multiple of five is exceeded, at most 30 a month (same rule as art. 16 n.º 5). -/
def registeredHourlyDays (h : Nat) : Nat := hoursToDays h

/-- Two or more employers each registering 30 days still yield 30 days in the month. -/
theorem art70_several_employers (k : Nat) (h : 1 ≤ k) :
    registeredDaysTotal (List.replicate k 30) = 30 := by
  have hs : ∀ n, (List.replicate n 30).sum = 30 * n := by
    intro n; induction n with
    | zero => rfl
    | succ n ih => simp only [List.replicate_succ, List.sum_cons, ih]; omega
  unfold registeredDaysTotal
  rw [hs]; omega

/-! ## Art. 73 — values equivalent to remuneration -/

/-- The alíneas of art. 72 n.º 1 referred to by art. 73. -/
inductive Art72Alinea | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

structure EquivInputs where
  benefitReference : Cents       -- reference remuneration of the benefit
  indemnityReference : Cents     -- reference remuneration of the indemnity
  effectivePay : Cents           -- effective pay declared
  absoluteIncapacityValue : Cents -- value registered if incapacity were absolute
  subsidyReference : Cents
  subsidyException : Bool        -- unemployment/cessation regime provides otherwise
  last3Registered : Cents × Cents × Cents
  lastRegistered : Cents
  normalPay : Cents
  actuallyPaid : Cents           -- retributive compensation plus pay for work done

/-- Source: DR 1-A/2011 [corpo] art. 73 (vigor 2018-07-03). Equivalent value per art. 72 n.º 1 alínea (`none` where the unemployment/cessation regime governs instead). The average of three months is floored to the cent. -/
def equivalentValue (x : EquivInputs) : Art72Alinea → Option Cents
  | .a | .b | .c => some x.benefitReference
  | .d => some x.indemnityReference
  | .e => some (x.absoluteIncapacityValue - x.effectivePay)
  | .f => if x.subsidyException then none else some x.subsidyReference
  | .g => some ((x.last3Registered.1 + x.last3Registered.2.1 + x.last3Registered.2.2) / 3)
  | .h => some x.lastRegistered
  | .i => some (x.normalPay - x.actuallyPaid)

/-! ## Art. 81 — instalments -/

/-- Source: DR 1-A/2011 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Maximum number of monthly instalments. -/
def maxInstalments : Nat := 150

/-- Non-decreasing list. -/
def nonDecreasing : List Cents → Bool
  | a :: b :: t => decide (a ≤ b) && nonDecreasing (b :: t)
  | _ => true

/-- Source: DR 1-A/2011 [corpo] art. 81 n.º 1 e 4 (vigor 1900-01-01). An instalment plan (debt plus default interest) is valid with 1 to 150 monthly instalments, all equal, or progressive only when exceptionally authorised as indispensable to the debtor's recovery. -/
def instalmentPlanValid (plan : List Cents) (progressiveAuthorised : Bool) : Bool :=
  decide (1 ≤ plan.length) && decide (plan.length ≤ maxInstalments) &&
    (match plan with
     | [] => false
     | p :: _ => plan.all (· == p) || (progressiveAuthorised && nonDecreasing plan))

/-- Source: DR 1-A/2011 [corpo] art. 81 n.º 5 (vigor 1900-01-01). Each instalment is paid by the end of its month. -/
def instalmentDue (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- A 151-instalment plan is never valid, even if progressive and authorised. -/
theorem art81_cap (plan : List Cents) (b : Bool) (h : 150 < plan.length) :
    instalmentPlanValid plan b = false := by
  unfold instalmentPlanValid maxInstalments
  have : ¬ plan.length ≤ 150 := Nat.not_le.mpr h
  simp [this]

/-! ## Art. 83 — contribution status statement -/

inductive Requester | contributorOrRepresentative | creditor | ministerioPublico
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 83 n.º 1 e 2 (vigor 1900-01-01). Who may request (creditors and the Ministério Público under CIRE art. 20) and whether the statement only says whether a debt exists (creditor requests). Returns (may request, debt-flag only). -/
def statusStatement (r : Requester) (underCIREArt20 : Bool) : Bool × Bool :=
  match r with
  | .contributorOrRepresentative => (true, false)
  | .creditor => (underCIREArt20, true)
  | .ministerioPublico => (underCIREArt20, false)

/-- Source: DR 1-A/2011 [corpo] art. 83 n.º 3 (vigor 1900-01-01). The statement is issued within at most 10 days of the request or judicial notice. -/
def statementDeadline (requestOrNotice : Date) : Date := requestOrNotice.addDays 10

end Law.Acts.DR_1_A_2011.P013
