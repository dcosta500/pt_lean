import Law.Common

/-!
# DRR 16/2012/M, batch 007: execution of the 2012 Madeira regional budget

## Articles formalized
* art. 4 (duodecimal regime): the five exceptions (including the 2 500-euro annual ceiling), the anticipation of
  twelfths by authorization, and who authorizes it in services with private budgets (SRPF also above 20 000 euros
  per dotação).
* art. 9 (reporting by autonomous services and funds): monthly (10 days after month end), quarterly (15 days after
  quarter end) deadlines, the 2012 accounts deadline (30 April of the following year) and its exclusion, the
  2012-08-15 debt-stock forecast and the dispensation of entities without debt.
* art. 10 (reporting by public entities in the national-accounts perimeter): day 15 of the following month,
  30 August, 15 February of the following year.
* art. 11 (sanctions): 15 % retention in the month after the breach, outside fixed permanent remuneration, plus
  suspension of processes addressed to the SRPF.
* art. 12 (year-end balances): return by 2013-03-29 (autonomous bodies) or 2012-12-27 (services with
  administrative autonomy), SRPF exemptions, dispensation up to 50 euros for institutes, services and autonomous
  funds only.
* art. 13 (petty-cash funds): SRPF authorization for every 2012 fund (including renewals), the one-twelfth ceiling
  that only a joint order in a justified special case can exceed, return of balances by 15 January.
* art. 14 (expense deadlines): entry of files by 2012-12-13, or 2012-12-31 for expenses that must be continued or
  carried out in that period; all accounting operations by 2012-12-31.
* art. 16 (revenue of simple services): delivery by day 10 of the following month; extension to petty-cash funds
  above 500 euros; exclusion of the DRAF.
* art. 17 (allowance for cash-handling errors): the eligibility test (treasury / collection area, responsibility,
  estimated annual value of at least 50 000 euros) and nullity otherwise.
* art. 22 (tax / social-security status): retention of the debt capped at 25 % of the payment, proportional split
  between creditors, the flat 25 % retention split 50 / 50 when the certificates are not provided.
* art. 23 (other retentions): non-tax debts and late information, capped at 25 %.
* art. 24 (transfers to private entities): 15 % reduction per support, reference amount (2011 support, last support
  for the purpose, previous school year for private schooling), new regulatory supports left to judgment.

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentages of amounts are kept exact in units of 10⁻⁵ cent
  (`Law.scaled`), since the text never says how to round.
* "nos N dias subsequentes ao final de cada mês / trimestre" is read as last day of the period + N calendar days
  (`Date.addDays`). "até ao dia 15 do mês seguinte" is the 15th of the month after the period.
* Art. 4 n.º 1 d) "não superior a 2500" is inclusive. n.º 3 "salvo se for excedido o montante de 20 000 por
  dotação" is read as the anticipated amount for that dotação exceeding 20 000 euros (strict).
  n.º 4 (cativações of DLR 5/2012/M art. 20) is not modelled.
* Art. 13 n.º 3: the authorization "por importâncias superiores a um duodécimo" implies that, outside it, a fund is
  at most one twelfth of the service budget (`12 · amount ≤ budget`, inclusive).
* Art. 12 n.º 4: the dispensation is for balances "que não excedam 50" (inclusive) and, by its words, only for
  institutes, services and autonomous funds; services with administrative autonomy (n.º 3) have none.
* Art. 22: the proportional split of n.º 5 is stated as an exact relation, not as a rounded division.
  Art. 23 cross-references to the LEO and DLR 5/2012/M art. 34 n.º 2 are kept as Boolean inputs, with no claim
  about their content.
* Judgment calls (justified special case, "por motivo que lhes seja imputável", nature of continued expenses,
  analysis of new regulatory supports) are inputs.

## Findings
None.

## Notes (not findings)
* Art. 22 n.º 1 b) and n.º 2 say the same thing (certificate, dispensed by consent to consultation).
* Art. 22 n.º 6 retains a flat 25 % when the certificates are missing, even if the real debt is smaller, whereas
  n.º 3 retains only the debt (`missing_certificate_can_exceed_debt_retention`). Different situations by design.
* Art. 22 and art. 23 have separate 25 % caps and art. 23 applies "sem prejuízo" of art. 22: read literally, one
  payment can lose up to 50 % to tax, social-security and other debts together (`combined_retention_up_to_half`).
* Art. 9 n.º 1 a) (10 days after month end) and art. 10 n.º 1 a) (day 15 of the next month) give different monthly
  deadlines to entities in the national-accounts perimeter, which art. 9 n.º 1 also covers (`art9_before_art10`);
  they concern different documents.
* Art. 14 n.º 3 reads "31 de dezembro e 2012" (typo for "de 2012"). Art. 11 n.º 1 a) says "no mês seguinte ao
  incumprimento"; the retention is not modelled beyond that month.
* Art. 9 n.º 4 and n.º 7 (information on request) and art. 10 n.º 2 carry no decidable condition.
-/

namespace Law.Acts.DRR_16_2012_M.P007
open Law

/-! ## Date helpers -/

/-- Last day of month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Last day of quarter `q` (1–4) of year `y`. -/
def quarterEnd (y q : Nat) : Date := lastDay y (3 * q)

/-- The month after (y, m), as (year, month). -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after (y, m). -/
def dayOfNextMonth (y m d : Nat) : Date := let p := nextMonth y m; ⟨p.1, p.2, d⟩

/-! ## Art. 4 — duodecimal regime -/

structure Dotacao where
  /-- personnel, premises, communications, leasing, insurance, public-debt charges -/
  fixedCharges : Bool
  compensatedByRevenue : Bool
  capitalChapter50 : Bool
  annualValue : Cents
  /-- amounts of reinforcements and new entries -/
  reinforcement : Bool

/-- Source: DRR 16/2012/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). A dotação is outside the duodecimal regime iff one of alíneas a)–e) applies (d: annual value ≤ 2 500 €). -/
def exemptFromDuodecimal (d : Dotacao) : Bool :=
  d.fixedCharges || d.compensatedByRevenue || d.capitalChapter50 || decide (d.annualValue ≤ 250000) ||
    d.reinforcement

/-- Source: DRR 16/2012/M [corpo] art. 4 n.º 1 (vigor 1900-01-01) and n.º 2. Amount usable after `months` months: the whole dotação if exempt; else `months` twelfths plus any twelfths anticipated by authorization (exact, in cents × 12). Returns 12 × the ceiling. -/
def usableTimes12 (d : Dotacao) (months : Nat) (anticipatedTwelfths : Nat) : Int :=
  if exemptFromDuodecimal d then 12 * d.annualValue
  else min (12 * d.annualValue) (d.annualValue * ((months + anticipatedTwelfths : Nat) : Int))

/-- Source: DRR 16/2012/M [corpo] art. 4 n.º 3 (vigor 1900-01-01). Who must authorize an anticipation of twelfths: in services with private budgets, the entity that agreed the budget, and also the SRPF when the anticipated amount for the dotação exceeds 20 000 €; otherwise the SRPF (n.º 2). Returns (agreeing entity needed, SRPF needed). -/
def anticipationAuthorizers (privateBudget : Bool) (anticipated : Cents) : Bool × Bool :=
  if privateBudget then (true, decide (anticipated > 2000000)) else (false, true)

theorem small_dotacao_cliff :
    exemptFromDuodecimal ⟨false, false, false, 250000, false⟩ = true ∧
    exemptFromDuodecimal ⟨false, false, false, 250001, false⟩ = false := by decide

/-- Without anticipation, a non-exempt dotação never exceeds its annual value and reaches it only at month 12. -/
theorem duodecimal_full_at_twelve (d : Dotacao) (h : exemptFromDuodecimal d = false) :
    usableTimes12 d 12 0 = 12 * d.annualValue := by
  unfold usableTimes12; simp [h]; omega

/-! ## Art. 9 — reporting by autonomous services and funds -/

/-- Source: DRR 16/2012/M [corpo] art. 9 n.º 1 a) (vigor 1900-01-01) and b). Monthly budget / funds information: within 10 days after the end of the month. -/
def art9MonthlyDeadline (y m : Nat) : Date := (lastDay y m).addDays 10

/-- Source: DRR 16/2012/M [corpo] art. 9 n.º 1 c) (vigor 1900-01-01), n.º 5 and n.º 6. Quarterly staff, debt and inventory information: within 15 days after the end of the quarter. -/
def art9QuarterlyDeadline (y q : Nat) : Date := (quarterEnd y q).addDays 15

/-- Source: DRR 16/2012/M [corpo] art. 9 n.º 3 (vigor 1900-01-01). The validated 2012 accounts of institutes and autonomous funds are due by 30 April of the following year; entities of the national-accounts perimeter are excluded (`none`). -/
def art9AccountsDeadline (nationalAccountsEntity : Bool) : Option Date :=
  if nationalAccountsEntity then none else some ⟨2013, 4, 30⟩

/-- Source: DRR 16/2012/M [corpo] art. 9 n.º 5 (vigor 1900-01-01). Debt data and the year-end debt-stock forecast (due 2012-08-15) are owed only by entities that have debt. -/
def art9DebtReportDue (hasDebt : Bool) : Option Date := if hasDebt then some ⟨2012, 8, 15⟩ else none

/-! ## Art. 10 — entities in the national-accounts perimeter -/

/-- Source: DRR 16/2012/M [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Monthly trial balance and cash flows: by day 15 of the following month. -/
def art10MonthlyDeadline (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Source: DRR 16/2012/M [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). Quarterly forecast balance: by day 15 of the month after the quarter. -/
def art10QuarterlyDeadline (y q : Nat) : Date := dayOfNextMonth y (3 * q) 15

/-- Source: DRR 16/2012/M [corpo] art. 10 n.º 1 c) (vigor 1900-01-01). Forecast for year `y + 1`: by 30 August of `y`. -/
def art10ForecastDeadline (y : Nat) : Date := ⟨y, 8, 30⟩

/-- Source: DRR 16/2012/M [corpo] art. 10 n.º 1 d) (vigor 1900-01-01). Balance sheet and income statement of year `y`, even provisional: by 15 February of `y + 1`. -/
def art10AnnualDeadline (y : Nat) : Date := ⟨y + 1, 2, 15⟩

theorem art9_before_art10 :
    ∀ m ∈ [1,2,3,4,5,6,7,8,9,10,11,12], art9MonthlyDeadline 2012 m < art10MonthlyDeadline 2012 m := by
  decide +kernel

/-! ## Art. 11 — sanctions -/

/-- Source: DRR 16/2012/M [corpo] art. 11 n.º 1 (vigor 1900-01-01) and n.º 2. On breach of the information duties: 15 % of the funds / transfers due in the following month is retained, excluding the amount for fixed permanent remuneration (result in 10⁻⁵ cent); processes addressed to the SRPF are suspended. -/
def art11Retention (breach : Bool) (fundsNextMonth fixedRemuneration : Cents) : Int :=
  if breach then scaled (max 0 (fundsNextMonth - fixedRemuneration)) 15000 else 0

/-- Source: DRR 16/2012/M [corpo] art. 11 n.º 1 b) (vigor 1900-01-01). Suspension of processes addressed to the SRPF by the defaulting entity. -/
def art11Suspended (breach : Bool) : Bool := breach

theorem art11_retention_bounded (b : Bool) (f r : Cents) (hr : 0 ≤ r) :
    0 ≤ art11Retention b f r ∧ art11Retention b f r ≤ scaled (max 0 f) 15000 := by
  unfold art11Retention scaled; unfold Cents at *; cases b <;> simp <;> omega

/-! ## Art. 12 — year-end balances -/

inductive BodyKind | autonomousBody | administrativeAutonomy
  deriving DecidableEq, Repr

/-- Source: DRR 16/2012/M [corpo] art. 12 n.º 1 (vigor 1900-01-01), n.º 3. Deadline for returning the 2012 balances. -/
def art12Deadline : BodyKind → Date
  | .autonomousBody => ⟨2013, 3, 29⟩
  | .administrativeAutonomy => ⟨2012, 12, 27⟩

/-- Source: DRR 16/2012/M [corpo] art. 12 n.º 2 (vigor 1900-01-01) and n.º 4. The balance must be returned unless the SRPF exempts it (Plan investment funds applied to their purpose, or other funds) or, for institutes, services and autonomous funds only, it does not exceed 50 €. -/
def art12MustReturn (k : BodyKind) (balance : Cents) (srpfExemption : Bool) : Bool :=
  !srpfExemption && !(k == .autonomousBody && decide (balance ≤ 5000)) && decide (balance > 0)

theorem art12_small_balance :
    art12MustReturn .autonomousBody 5000 false = false ∧ art12MustReturn .autonomousBody 5001 false = true ∧
    art12MustReturn .administrativeAutonomy 5000 false = true := by decide

/-! ## Art. 13 — petty-cash funds -/

/-- Source: DRR 16/2012/M [corpo] art. 13 n.º 1 (vigor 1900-01-01), n.º 2 and n.º 3. A 2012 petty-cash fund may be set up only with SRPF authorization (renewals included); above one twelfth of the service budget it also needs a justified special case and a joint order with the supervising Secretary. -/
def art13Allowed (srpfAuth : Bool) (amount serviceBudget : Cents) (specialCase jointOrder : Bool) : Bool :=
  srpfAuth && (decide (12 * amount ≤ serviceBudget) || (specialCase && jointOrder))

/-- Source: DRR 16/2012/M [corpo] art. 13 n.º 2 (vigor 1900-01-01) and n.º 3. Year-end balances of petty-cash funds of year `y` are returned by 15 January of `y + 1`. -/
def art13ReturnDeadline (y : Nat) : Date := ⟨y + 1, 1, 15⟩

theorem art13_no_fund_without_srpf (a b : Cents) (s j : Bool) : art13Allowed false a b s j = false := rfl

/-! ## Art. 14 — expense deadlines -/

/-- Source: DRR 16/2012/M [corpo] art. 14 n.º 2 (vigor 1900-01-01). Last day for expense files to enter the DROC accounting services: 2012-12-13, or 2012-12-31 for expenses that by nature must be continued or carried out in that period. -/
def art14EntryDeadline (continuedByNature : Bool) : Date :=
  if continuedByNature then ⟨2012, 12, 31⟩ else ⟨2012, 12, 13⟩

/-- Source: DRR 16/2012/M [corpo] art. 14 n.º 3 (vigor 1900-01-01) and n.º 1. All accounting operations by 2012-12-31; a charge is lawful only if its file enters in time and it can be processed, liquidated and paid by then. -/
def art14ChargeAllowed (continuedByNature : Bool) (entry payable : Date) : Bool :=
  decide (entry ≤ art14EntryDeadline continuedByNature) && decide (payable ≤ (⟨2012, 12, 31⟩ : Date))

/-! ## Art. 16 — revenue of simple services -/

/-- Source: DRR 16/2012/M [corpo] art. 16 n.º 1 (vigor 1900-01-01) and n.º 4. Revenue collected in month (y, m) is delivered to the Treasury by day 10 of the following month; the DRAF is excluded (`none`). -/
def art16Deadline (isDRAF : Bool) (y m : Nat) : Option Date :=
  if isDRAF then none else some (dayOfNextMonth y m 10)

/-- Source: DRR 16/2012/M [corpo] art. 16 n.º 3 (vigor 1900-01-01). The rule extends to petty-cash funds above 500 €. -/
def art16AppliesToFund (fundAmount : Cents) : Bool := decide (fundAmount > 50000)

/-! ## Art. 17 — allowance for cash-handling errors -/

/-- Source: DRR 16/2012/M [corpo] art. 17 n.º 1 (vigor 1900-01-01) and n.º 2. The allowance may be granted only to workers in treasury or collection areas who handle or keep values for which they are (co)responsible, of estimated annual value ≥ 50 000 €; an act granting it otherwise is null. -/
def art17Eligible (treasuryOrCollection responsible : Bool) (annualValue : Cents) : Bool :=
  treasuryOrCollection && responsible && decide (annualValue ≥ 5000000)

/-- Source: DRR 16/2012/M [corpo] art. 17 n.º 2 (vigor 1900-01-01). Nullity of a grant made without the conditions of n.º 1. -/
def art17GrantNull (treasuryOrCollection responsible : Bool) (annualValue : Cents) : Bool :=
  !art17Eligible treasuryOrCollection responsible annualValue

/-! ## Art. 22 — tax and social-security status -/

/-- Source: DRR 16/2012/M [corpo] art. 22 n.º 3 (vigor 1900-01-01) and n.º 5. Retention (10⁻⁵ cent) when the creditor's status is not regularized: the tax plus contributive debt, capped at 25 % of the payment. -/
def art22Retention (payment taxDebt ssDebt : Cents) : Int :=
  min ((taxDebt + ssDebt) * 100000) (scaled payment 25000)

/-- Source: DRR 16/2012/M [corpo] art. 22 n.º 5 (vigor 1900-01-01). The retained total is split between the tax and social-security creditors in proportion to their credits. -/
def art22ValidSplit (total taxDebt ssDebt shareTax shareSS : Int) : Prop :=
  shareTax + shareSS = total ∧ shareTax * (taxDebt + ssDebt) = total * taxDebt

/-- Source: DRR 16/2012/M [corpo] art. 22 n.º 6 (vigor 1900-01-01). Without the certificates, 25 % of the payment is retained, 50 % of it to each creditor entity: (tax share, social-security share) in 10⁻⁵ cent. -/
def art22MissingCertificate (payment : Cents) : Int × Int :=
  (scaled payment 12500, scaled payment 12500)

theorem art22_cap (p t s : Cents) : art22Retention p t s ≤ scaled p 25000 := by
  unfold art22Retention; omega

theorem missing_certificate_can_exceed_debt_retention :
    let r := art22MissingCertificate 100000
    r.1 + r.2 > art22Retention 100000 1000 1000 := by decide

/-! ## Art. 23 — other retentions -/

/-- Source: DRR 16/2012/M [corpo] art. 23 n.º 1 (vigor 1900-01-01) and n.º 2. Retention for non-tax, non-contributive debts to the regional administration, or for information not provided in time for a reason imputable to the entity: the amount due, capped at 25 % of the payment (10⁻⁵ cent). -/
def art23Retention (payment otherDebt : Cents) : Int :=
  min (otherDebt * 100000) (scaled payment 25000)

theorem combined_retention_up_to_half :
    art22Retention 100000 100000 0 + art23Retention 100000 100000 = scaled 100000 50000 := by decide

theorem combined_retention_le_half (p t s o : Cents) :
    art22Retention p t s + art23Retention p o ≤ scaled p 50000 := by
  unfold art22Retention art23Retention scaled; omega

/-! ## Art. 24 — supports to private entities -/

inductive SupportKind | ordinary | noSupportIn2011 | newRegulatory | privateSchooling
  deriving DecidableEq, Repr

/-- Source: DRR 16/2012/M [corpo] art. 24 n.º 2 b) (vigor 1900-01-01) and d). Reference amount for the reduction: the 2011 support for the purpose; the last support for the purpose if none in 2011; the previous school year for private schooling; none for new regulatory supports (c, judgment). -/
def art24Reference (k : SupportKind) (support2011 lastSupport prevSchoolYear : Cents) : Option Cents :=
  match k with
  | .ordinary => some support2011
  | .noSupportIn2011 => some lastSupport
  | .privateSchooling => some prevSchoolYear
  | .newRegulatory => none

/-- Source: DRR 16/2012/M [corpo] art. 24 n.º 1 (vigor 1900-01-01) and n.º 2 a). Each support (separately, per purpose) is reduced by 15 % of its reference, save the cases reserved by DLR 5/2012/M art. 34 n.º 2 (input); result in 10⁻⁵ cent, `none` when the amount is left to judgment. -/
def art24Ceiling (k : SupportKind) (reserved : Bool) (support2011 lastSupport prevSchoolYear : Cents) :
    Option Int :=
  (art24Reference k support2011 lastSupport prevSchoolYear).map fun r =>
    if reserved then scaled r 100000 else scaled r 85000

theorem art24_reduction_per_support (a b : Cents) :
    (art24Ceiling .ordinary false a 0 0).getD 0 + (art24Ceiling .ordinary false b 0 0).getD 0 =
      scaled (a + b) 85000 := by
  simp [art24Ceiling, art24Reference, scaled]; omega

end Law.Acts.DRR_16_2012_M.P007
