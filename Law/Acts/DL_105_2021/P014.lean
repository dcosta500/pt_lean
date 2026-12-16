import Law.Common

/-!
# Estatuto dos Profissionais da Área da Cultura (DL 105/2021, anexo) — arts. 63–82

Text from `data/dre.sqlite3`, act key `DL 105/2021`, ctx `anexo` (vigor shown as 1900-01-01).

## Articles formalized

* art. 63 — amount of the *subsídio por suspensão da atividade cultural*: 65 % of the reference pay
  (R/360 daily, 30 days a month), the n.º 3 limits (two readings, see findings), partial subsidy
  (n.ºs 5–7), quarterly recalculation (n.º 8), once per civil year (n.º 9), only records after the
  last subsidy count (n.º 10).
* art. 65 — period of concession (90/120/150/180 days by months of record; 360 days at ≥ 55 with
  ≥ 84 months, at most once; 30 days = 1 month).
* arts. 66–67 — suspension vs cessation (culture work with income above the subsidy for ≤ 30 / > 30
  days), other causes as inputs, resumption for the remaining period; art. 67 n.º 2 (no early pension).
* art. 69 — deduction of subsidy periods granted in the 36 months before unemployment benefits.
* arts. 70–71 — 5 / 10 working-day duties; leve if complied within 30 days after the term, grave otherwise.
* art. 72 — 30 consecutive days to apply; late application shortens the period by the delay.
* art. 73 n.º 3 — 5-year retention of original evidence.
* art. 74 — *subsídio de reconversão profissional*: eligibility, 65 % of the 60-month average, 12 IAS
  cap, lump sum or ≤ 24 monthly instalments, once only.
* art. 76 — 6 % contribution option in the public individual-account scheme regardless of age.
* arts. 79 n.º 2, 80 — accessory sanction of up to two years from the final decision; recurso
  indevido is muito grave.
* art. 82 — destination of labour coimas: 40/10/25/25 %; for safety-and-health coimas b)–d) go to FAT.

## Units and modelling choices

* Money in cents. In art. 63 monthly amounts are in the exact unit `1/1200` cent: R/12 (reference
  monthly pay) is `100·R`, 65 % of it (= 30 × 65 % × R/360) is `65·R`, and 1 IAS is `1200·ias`.
  In art. 74, unit `1/6000` cent: 65 % of T/60 is `65·T`, 12 IAS is `72000·ias`.
* IAS, RMMG and the age-dependent contribution rate of DL 26/2008 (not read) are parameters.
* art. 63 n.º 7: income from the accumulated activity is the monthly employee pay, or for an
  independent worker the lesser of the monthly e-receipts and the previous quarter's average.
* art. 69: "nos 36 meses anteriores" is modelled as `monthsBefore < 36` (0 = the month just before).
* art. 72 n.º 2: "redução ... na respetiva proporção do atraso" read as one day of concession lost
  per day of delay beyond the 30th day.
* arts. 70/71: the working-day term is checked by the caller (holidays are not modelled); the
  30 days after the term are read as consecutive days.

## Findings

1. art. 63 n.º 3 (ceiling = reference pay, "com o limite máximo de 2,5 IAS e com o limite mínimo de
   1 IAS"). If the 1 IAS floor applies to the subsidy, it collides with the reference-pay ceiling
   whenever reference pay < 1 IAS — no amount meets both (`n3_floor_ceiling_conflict`); nothing in
   the eligibility rules (art. 60: 180 days of activity) excludes such pay (`low_reference_pay_reachable`
   shows the arithmetic). If instead both IAS limits qualify the ceiling, the reference-pay ceiling and
   the floor are dead and only 2,5 IAS bites (`readingB_simplifies`), and the subsidy can be below
   1 IAS. The readings differ for every reference pay below IAS/0,65 (`readings_differ_iff`).
2. art. 63 n.º 5 (partial subsidy "quando ... rendimentos de trabalho decorrentes de outra atividade
   cujo valor seja inferior ao do subsídio"). The text does not say what happens when income from a
   non-culture activity is ≥ the subsidy: arts. 66 n.º 1 a) / 67 n.º 1 b) cover only culture activity.
   Read literally (no suspension/cessation applies) the full subsidy is paid, so earning more pays more
   (`fullReading_nonmonotone`); under the a-contrario reading (no subsidy) one extra cent of income at
   the threshold loses ≈ 0,2 subsidy of total income (`noneReading_cliff`).

## Notes (not findings)

* `culture_vs_other`: culture income ≤ the subsidy keeps the full subsidy (no suspension, no partial
  rule), while lower non-culture income reduces it — an asymmetry, plausibly intended.
* art. 74 n.ºs 3–5: the text does not say whether 65 % of the monthly average is a monthly or a total
  amount; as a single sum the 12 IAS cap binds only above ≈ 18,46 IAS average (`reconv_cap_binds_iff`).
* art. 82 n.º 3 "entidades referidas no número anterior": n.º 2 names only the FAT directly, but it
  refers to alíneas b)–d) of n.º 1, so the ordinary reading covers IGAC, ISS and Fundo too.
* art. 82 n.º 1 speaks of coimas "cobradas aos profissionais da cultura" — kept as worded.
* `extension_doubles`: whoever meets art. 65 n.º 2 (≥ 84 months) already has the 180-day band, so the
  extension is exactly a doubling.

Left out: arts. 63 n.º 4, 73 n.ºs 1–2, 74 n.ºs 2, 6–8, 79 n.ºs 1, 3, 80 n.º 3, 82 n.ºs 4–5 (evidence,
funding, procedure, references, regional revenue) — mentioned in docstrings only where encoded.
-/

namespace Law.Acts.DL_105_2021.P014

open Law

/-! ## art. 63 — amount -/

/-- Source: DL 105/2021 [anexo] art. 63 n.º 2 (vigor 1900-01-01). Monthly reference pay R/360 × 30 = R/12, in units of 1/1200 cent (R = pay registered in the 12 civil months before the month preceding the suspension). -/
def refMonthlyU (R : Cents) : Int := 100 * R

/-- Source: DL 105/2021 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Monthly subsidy before limits: 65 % of R/360 per day × 30 days, in units of 1/1200 cent. -/
def baseMonthlyU (R : Cents) : Int := 65 * R

/-- IAS (cents) in units of 1/1200 cent. -/
def iasU (ias : Cents) : Int := 1200 * ias

/-- Source: DL 105/2021 [anexo] art. 63 n.º 3 (vigor 1900-01-01). Reading A: the three limits all bind the subsidy `x` (≤ reference pay, ≤ 2,5 IAS, ≥ 1 IAS). -/
def limitsA (R ias x : Int) : Prop :=
  x ≤ refMonthlyU R ∧ 2 * x ≤ 5 * iasU ias ∧ iasU ias ≤ x

/-- Source: DL 105/2021 [anexo] art. 63 n.º 3 (vigor 1900-01-01). Reading A with the floor prevailing over the ceilings. -/
def amountA (R ias : Int) : Int :=
  max (iasU ias) (min (baseMonthlyU R) (min (refMonthlyU R) (5 * iasU ias / 2)))

/-- Source: DL 105/2021 [anexo] art. 63 n.º 3 (vigor 1900-01-01). Reading B: the ceiling is the reference pay clamped to [1 IAS, 2,5 IAS]; subsidy = min(65 %, ceiling). -/
def amountB (R ias : Int) : Int :=
  min (baseMonthlyU R) (min (max (refMonthlyU R) (iasU ias)) (5 * iasU ias / 2))

/-- Finding 1: under reading A the floor and the reference-pay ceiling are incompatible whenever reference pay < 1 IAS. -/
theorem n3_floor_ceiling_conflict (R ias : Int) (h : refMonthlyU R < iasU ias) :
    ¬ ∃ x, limitsA R ias x := by
  rintro ⟨x, h1, _, h3⟩
  omega

/-- Arithmetic witness: 180 days at 1 € a day over 12 months gives reference pay 15 €/month,
far below any positive IAS ≥ 15 €; art. 60 imposes no pay minimum. -/
theorem low_reference_pay_reachable (ias : Int) (h : 1500 < ias) :
    refMonthlyU (180 * 100) < iasU ias := by
  unfold refMonthlyU iasU; omega

/-- Under reading B the reference-pay ceiling and the 1 IAS floor are dead letter. -/
theorem readingB_simplifies (R ias : Int) (hR : 0 ≤ R) (hi : 0 ≤ ias) :
    amountB R ias = min (baseMonthlyU R) (3000 * ias) := by
  unfold amountB baseMonthlyU refMonthlyU iasU
  have : 5 * (1200 * ias) / 2 = 3000 * ias := by omega
  rw [this]; omega

/-- Reading B can pay less than 1 IAS (any R with 65 % · R/12 < IAS). -/
theorem readingB_below_ias (R ias : Int) (hR : 0 ≤ R) (hi : 0 < ias) (h : 65 * R < 1200 * ias) :
    amountB R ias < iasU ias := by
  rw [readingB_simplifies R ias hR (by omega)]; unfold baseMonthlyU iasU; omega

/-- Finding 1: readings A (floor prevails) and B differ exactly when 65 % of reference pay < 1 IAS. -/
theorem readings_differ_iff (R ias : Int) (hR : 0 ≤ R) (hi : 0 ≤ ias) :
    amountA R ias ≠ amountB R ias ↔ baseMonthlyU R < iasU ias := by
  rw [readingB_simplifies R ias hR hi]
  unfold amountA baseMonthlyU refMonthlyU iasU
  have : 5 * (1200 * ias) / 2 = 3000 * ias := by omega
  rw [this]; omega

/-- Source: DL 105/2021 [anexo] art. 63 n.º 7 (vigor 1900-01-01). Income of the accumulated activity: monthly employee pay, or for an independent worker the lesser of monthly e-receipts and the previous quarter's average relevant income. -/
def otherIncome (independent : Bool) (employeePay receipts quarterAvg : Cents) : Cents :=
  if independent then min receipts quarterAvg else employeePay

/-- Source: DL 105/2021 [anexo] art. 63 n.ºs 5–6 (vigor 1900-01-01). Partial subsidy, in tenths of a cent: subsidy − 80 % of other income, available only when that income is below the subsidy. -/
def partial10 (S X : Cents) : Option Int :=
  if X < S then some (10 * S - 8 * X) else none

/-- Finding 2, literal reading: no partial rule and no suspension → full subsidy. -/
def paidFull10 (S X : Cents) : Int := (partial10 S X).getD (10 * S)

/-- Finding 2, a-contrario reading: no partial rule → no subsidy. -/
def paidNone10 (S X : Cents) : Int := (partial10 S X).getD 0

/-- The partial subsidy always exceeds 20 % of the full subsidy. -/
theorem partial_gt_fifth (S X : Int) (v : Int) (hv : partial10 S X = some v) :
    2 * S < v := by
  unfold partial10 at hv
  by_cases hlt : X < S
  · simp [hlt] at hv; omega
  · simp [hlt] at hv

/-- Finding 2: under the literal reading, any positive other income below the subsidy pays less
than an income equal to the subsidy. -/
theorem fullReading_nonmonotone (S X : Int) (h0 : 0 < X) (h : X < S) :
    paidFull10 S X < paidFull10 S S := by
  unfold paidFull10 partial10; simp [h]; omega

/-- Finding 2: under the a-contrario reading, total income (other income + subsidy) drops by
2·S − 2 tenths of a cent (S ≥ 1) when income rises by one cent to the subsidy value. -/
theorem noneReading_cliff (S : Int) :
    (10 * (S - 1) + paidNone10 S (S - 1)) - (10 * S + paidNone10 S S) = 2 * S - 2 := by
  unfold paidNone10 partial10
  simp [show S - 1 < S by omega]; omega

/-- Source: DL 105/2021 [anexo] art. 63 n.º 8 (vigor 1900-01-01). Quarterly recalculation is due when the receipts or the average income of n.º 7 changed. -/
def recalcDue (oldIncome newIncome : Cents) : Bool := oldIncome != newIncome

/-- Source: DL 105/2021 [anexo] art. 63 n.º 9 (vigor 1900-01-01). At most one subsidy per civil year. -/
def grantableInYear (grantYears : List Nat) (year : Nat) : Bool := !(grantYears.contains year)

/-- Source: DL 105/2021 [anexo] art. 63 n.º 10 (vigor 1900-01-01). A pay record counts only if it occurred after the end of the last subsidy granted. -/
def recordCounts (lastSubsidyEnd : Option Date) (record : Date) : Bool :=
  match lastSubsidyEnd with
  | none => true
  | some e => decide (e < record)

/-! ## art. 65 — period of concession -/

/-- Source: DL 105/2021 [anexo] art. 65 n.º 4 (vigor 1900-01-01). One month per 30 days of converted pay record. -/
def monthsOfDays (days : Nat) : Nat := days / 30

/-- Source: DL 105/2021 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Base period by months of record: < 12 → 90, < 24 → 120, < 48 → 150, else 180 days. -/
def basePeriod (months : Nat) : Nat :=
  if months < 12 then 90 else if months < 24 then 120 else if months < 48 then 150 else 180

/-- Source: DL 105/2021 [anexo] art. 65 n.ºs 2–3 (vigor 1900-01-01). 360 days if, at application, age ≥ 55 and ≥ 84 months of record since the last subsidy/unemployment benefit, at most once; else the n.º 1 period. -/
def concessionPeriod (recordDays age monthsSinceLast : Nat) (extensionUsed : Bool) : Nat :=
  if 55 ≤ age ∧ 84 ≤ monthsSinceLast ∧ extensionUsed = false then 360
  else basePeriod (monthsOfDays recordDays)

theorem basePeriod_mono (a b : Nat) (h : a ≤ b) : basePeriod a ≤ basePeriod b := by
  unfold basePeriod; split <;> split <;> (try split) <;> (try split) <;> (try split) <;>
    (try split) <;> omega

/-- Whoever qualifies under n.º 2 (record since last benefit ≤ total record) already has 180 days,
so the extension exactly doubles the period. -/
theorem extension_doubles (recordDays age m : Nat) (h55 : 55 ≤ age) (h84 : 84 ≤ m)
    (hsub : m ≤ monthsOfDays recordDays) :
    concessionPeriod recordDays age m false = 2 * basePeriod (monthsOfDays recordDays) := by
  have hb : basePeriod (monthsOfDays recordDays) = 180 := by
    unfold basePeriod; simp [show ¬ monthsOfDays recordDays < 12 by omega,
      show ¬ monthsOfDays recordDays < 24 by omega, show ¬ monthsOfDays recordDays < 48 by omega]
  rw [hb]; unfold concessionPeriod; simp [h55, h84]

/-! ## arts. 66–67 — suspension and cessation -/

inductive Status | active | suspended | ceased
  deriving DecidableEq, Repr

/-- Source: DL 105/2021 [anexo] art. 66 n.º 1 a) (vigor 1900-01-01). Culture work with income above the subsidy for ≤ 30 days suspends. Also art. 67 n.º 1 b): for > 30 days it ends the right. -/
def cultureWorkEffect (income S : Cents) (days : Nat) : Status :=
  if S < income then (if days ≤ 30 then .suspended else .ceased) else .active

/-- Causes of cessation other than culture work (art. 67 n.º 1 a), c)–g)). -/
structure CessationCauses where
  noLegalResidence : Bool
  rpacCancelled : Bool
  activityClosedAtAT : Bool
  invalidityPension : Bool
  pensionAgeWithGuarantee : Bool
  periodEnded : Bool

/-- Source: DL 105/2021 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Cessation when any listed cause occurs. Also art. 66 n.º 1 b) (vigor 1900-01-01): substitute benefits (illness, parenthood, adoption, unemployment) suspend. -/
def status (c : CessationCauses) (cultureIncome S : Cents) (cultureDays : Nat)
    (substituteBenefit : Bool) : Status :=
  if c.noLegalResidence || c.rpacCancelled || c.activityClosedAtAT || c.invalidityPension ||
      c.pensionAgeWithGuarantee || c.periodEnded ||
      cultureWorkEffect cultureIncome S cultureDays == .ceased then .ceased
  else if substituteBenefit || cultureWorkEffect cultureIncome S cultureDays == .suspended then
    .suspended
  else .active

/-- Source: DL 105/2021 [anexo] art. 66 n.º 2 (vigor 1900-01-01). After the suspension ends, the subsidy resumes for the remaining period. -/
def remainingAfterSuspension (period usedBefore : Nat) : Nat := period - usedBefore

/-- Source: DL 105/2021 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Early old-age pension for long-term involuntary unemployment does not apply at the end of the subsidy. -/
def earlyPensionAfterSubsidy : Bool := false

/-- Culture income not above the subsidy never suspends or ends the subsidy. -/
theorem culture_income_le_subsidy_active (X S : Int) (d : Nat) (h : X ≤ S) :
    cultureWorkEffect X S d = .active := by
  unfold cultureWorkEffect; simp [show ¬ S < X by omega]

/-- Note: positive culture income below the subsidy keeps the full subsidy, while the same
non-culture income reduces it (art. 63 n.º 6). -/
theorem culture_vs_other (S X : Int) (h0 : 0 < X) (h : X < S) (d : Nat) :
    cultureWorkEffect X S d = .active ∧ paidFull10 S X < 10 * S := by
  refine ⟨culture_income_le_subsidy_active X S d (by omega), ?_⟩
  unfold paidFull10 partial10; simp [h]; omega

/-! ## art. 69 — deduction from unemployment benefits -/

/-- Source: DL 105/2021 [anexo] art. 69 n.º 2 (vigor 1900-01-01). Unemployment concession period minus subsidy periods granted in the 36 months before (pairs: months before the start, days granted). -/
def unemploymentPeriodAfterDeduction (period : Nat) (subsidies : List (Nat × Nat)) : Nat :=
  period - ((subsidies.filter (fun p => p.1 < 36)).map (·.2)).foldl (· + ·) 0

theorem deduction_le_period (period : Nat) (s : List (Nat × Nat)) :
    unemploymentPeriodAfterDeduction period s ≤ period := by
  unfold unemploymentPeriodAfterDeduction; omega

/-! ## arts. 70–71 — reporting duties -/

inductive Offence | none | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Compliance with a duty: within the term, late by `d` consecutive days after the term, or never. -/
inductive Compliance | withinTerm | late (d : Nat) | never

/-- Source: DL 105/2021 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Late compliance within 30 days after the term is leve, otherwise grave. Also art. 71 n.º 2 (vigor 1900-01-01) (same scale). -/
def dutyOffence : Compliance → Offence
  | .withinTerm => .none
  | .late d => if d ≤ 30 then .leve else .grave
  | .never => .grave

/-- Source: DL 105/2021 [anexo] art. 70 n.º 1 (vigor 1900-01-01). The beneficiary reports suspension/cessation facts within 5 working days. -/
def beneficiaryTermWD : Nat := 5

/-- Source: DL 105/2021 [anexo] art. 71 n.º 1 (vigor 1900-01-01). The entity delivers the cessation declaration within 10 working days of the request. -/
def entityTermWD : Nat := 10

/-- Classification from counts: working days used, and consecutive days after the term. -/
def complianceOf (termWD : Nat) (done : Option (Nat × Nat)) : Compliance :=
  match done with
  | none => .never
  | some (wd, daysAfter) => if wd ≤ termWD then .withinTerm else .late daysAfter

/-! ## art. 72 — application -/

/-- Source: DL 105/2021 [anexo] art. 72 n.º 1 (vigor 1900-01-01). The application is due within 30 consecutive days of the involuntary suspension. -/
def applicationTerm : Nat := 30

/-- Source: DL 105/2021 [anexo] art. 72 n.º 2 (vigor 1900-01-01). A late application shortens the concession period by the days of delay. -/
def periodAfterLateApplication (period daysSinceSuspension : Nat) : Nat :=
  period - (daysSinceSuspension - applicationTerm)

theorem on_time_no_reduction (p d : Nat) (h : d ≤ 30) : periodAfterLateApplication p d = p := by
  unfold periodAfterLateApplication applicationTerm; omega

theorem late_reduction_exhausts (p d : Nat) (h : 30 + p ≤ d) :
    periodAfterLateApplication p d = 0 := by
  unfold periodAfterLateApplication applicationTerm; omega

/-! ## art. 73 — evidence retention -/

/-- Source: DL 105/2021 [anexo] art. 73 n.º 3 (vigor 1900-01-01). Originals of evidence must be kept for five years. -/
def mustKeepEvidence (docDate today : Date) : Bool :=
  decide (today < ⟨docDate.y + 5, docDate.m, docDate.d⟩)

/-! ## art. 74 — subsídio de reconversão profissional -/

/-- Add whole months (day kept). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-- Source: DL 105/2021 [anexo] art. 74 n.º 1 (vigor 1900-01-01). ≥ 10 years of professional activity with record in the last 5 years; ceased more than 6 months and less than 2 years ago; income below RMMG; not yet received (n.º 9). Also art. 74 n.º 9 (vigor 1900-01-01). -/
def reconversionEligible (yearsActivity : Nat) (recordLast5 : Bool) (cessation request : Date)
    (income rmmg : Cents) (alreadyReceived : Bool) : Bool :=
  10 ≤ yearsActivity && recordLast5 && decide (addMonths cessation 6 < request) &&
    decide (request < addMonths cessation 24) && decide (income < rmmg) && !alreadyReceived

/-- Source: DL 105/2021 [anexo] art. 74 n.ºs 3–4 (vigor 1900-01-01). 65 % of the average pay of the 60 months before the request (T = total), capped at 12 IAS; unit 1/6000 cent. -/
def reconversionAmountU (T ias : Cents) : Int := min (65 * T) (72000 * ias)

/-- Source: DL 105/2021 [anexo] art. 74 n.º 5 (vigor 1900-01-01). Lump sum (0 instalments) or at most 24 monthly instalments. -/
def instalmentsValid (monthly : Nat) : Bool := monthly ≤ 24

/-- Source: DL 105/2021 [anexo] art. 74 n.º 8 (vigor 1900-01-01). Not cumulable with income-replacement or minimum-subsistence benefits. -/
def reconversionPayable (eligible receivesReplacementBenefit : Bool) : Bool :=
  eligible && !receivesReplacementBenefit

/-- The 12 IAS cap binds iff the 60-month average exceeds 1200/65 IAS (≈ 18,46 IAS). -/
theorem reconv_cap_binds_iff (T ias : Int) :
    reconversionAmountU T ias < 65 * T ↔ 65 * T > 72000 * ias := by
  unfold reconversionAmountU; omega

/-! ## art. 76 — contribution rate option -/

/-- Source: DL 105/2021 [anexo] art. 76 (vigor 1900-01-01). Members of the public individual-account scheme (DL 26/2008) may opt for 6 % whatever their age; otherwise the scheme's own rate applies (parameter). -/
def individualAccountRate (adhered opts : Bool) (schemeRate : Rate) : Rate :=
  if adhered && opts then 6000 else schemeRate

/-! ## arts. 79–80 — sanctions -/

/-- Source: DL 105/2021 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Accessory deprivation of public support up to two years from the final conviction. Also art. 80 n.º 2 (vigor 1900-01-01). -/
def accessorySanctionValid (months : Nat) : Bool := months ≤ 24

/-- End of the accessory sanction, counted from the final decision. -/
def accessorySanctionEnd (finalDecision : Date) (months : Nat) : Date :=
  addMonths finalDecision months

/-- Source: DL 105/2021 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Improper use of the subsidy is a muito grave offence. -/
def improperUseOffence : Offence := .muitoGrave

/-! ## art. 82 — destination of coimas -/

/-- Recipients of labour coima proceeds. -/
inductive Recipient | act | igac | ssBudget | fundo | fat
  deriving DecidableEq, Repr

/-- Source: DL 105/2021 [anexo] art. 82 n.ºs 1–2 (vigor 1900-01-01). Shares (milli-percent): 40 % ACT, 10 % IGAC, 25 % SS budget, 25 % Fundo; for safety-and-health coimas b)–d) revert to the FAT. -/
def coimaShare (sst : Bool) : Recipient → Rate
  | .act => 40000
  | .igac => if sst then 0 else 10000
  | .ssBudget => if sst then 0 else 25000
  | .fundo => if sst then 0 else 25000
  | .fat => if sst then 60000 else 0

theorem coimaShares_sum (sst : Bool) :
    coimaShare sst .act + coimaShare sst .igac + coimaShare sst .ssBudget +
      coimaShare sst .fundo + coimaShare sst .fat = 100000 := by
  cases sst <;> decide

end Law.Acts.DL_105_2021.P014
