import Law.Common

/-!
# DL 296/2009 — military pay regime (remuneratory supplements, reserve pay, Christmas and holiday
# subsidies), batch 007

Articles formalized (all `[decreto]`):
* art. 10   — suplemento de condição militar (SCM): 20 % of base pay + 400 EUR, paid in full and monthly to
  all militares; counts for the holiday/Christmas subsidies (n.º 3) and for reserve/retirement pay (n.º 4).
* art. 10-A — EOD supplement: 303,02 EUR/month, conditional on the course + effective exercise in an
  organic post; not cumulable with an allowance of identical nature.
* art. 10-B — hyperbaric-chamber operator supplement: 21 % of a Capitão's base pay rounded up to the
  hundred euros; +25 % service time for reserve/retirement; semestral capability checks; payment list.
* art. 11   — representation allowances (CEMGFA, chiefs of staff, admirals/generals; anexo III posts by
  equivalence; annual update).
* art. 15   — reserve pay: 1/36 of base pay per year of counted service (cap 36), plus 1/36 of SCM and
  hazard supplements per year of exercise (cap 36); reserve in effective service = active pay.
* art. 16   — counting service for reserve pay: completed years of reserve in effective service added at
  year end (cap 36 years); unpaid leave and non-counted periods excluded; contribution base during
  reserve outside effective service.
* art. 19   — Christmas subsidy in the first year of service: twelfths per complete calendar month.
* art. 20   — Christmas subsidy in the year of a situation without pay: twelfths per month of effective
  service; timing (with last pay or within 60 days); reference pay; year of cessation → art. 19.
* art. 23   — holiday subsidy: paid in June if one year of service is completed by 1 June, otherwise the
  month after completion; amount = base pay at the reference date + integrating supplements.
* art. 25   — interruption with loss of pay: 60-day payment, vested holiday pay, proportional leave in
  the following year(s).
* art. 26   — definitive cessation: 2,5 days per complete month + proportional holiday subsidy, vested
  1 January holiday subsidy/pay; based on the last remuneration.
* art. 30   — "mês completo": a remainder of more than 15 days counts as a complete month.

Triaged: none.

Modelling choices and notes:
* Money in cents (`Cents`), rates in milli-percent. Where the statute does not round we keep exact values in
  scaled units (documented on each definition): SCM in 10⁻⁵ cent; reserve pay in 1/432 cent (36 years =
  432 months); subsidies in twelfths (1/12 cent).
* Art. 15: "a expressão em anos do número de meses" read as months/12 (fractional years allowed); the cap
  "não pode ser superior a 36" is 432 months. Art. 15 n.º 2 is modelled per supplement (amount, months of
  the activity that gave the right to it), with the SCM entered as one of them.
* Art. 10-B n.º 2: "arredondada para a centena de euros imediatamente superior" has two readings — ceiling
  (an exact multiple of 100 EUR stays) or strictly next hundred (an exact multiple goes up by 100 EUR).
  `hyperbaricCeil` is the main reading; `hyperbaric_readings_differ_iff` shows they differ exactly on
  multiples of 100 EUR. Note only (the base pay is set by a table outside the batch).
* Art. 10-B n.º 5: the experience counts ("30 sessões", "2 testes") are read as minima per semester.
* Art. 11: a chief of staff is also an admiral/general in effective service; the text does not say whether
  n.º 1 and n.º 2 stack. We apply the specific n.º 1 amount only (note). The anexo III amounts and the annual
  update percentage are parameters.
* Art. 19 vs art. 30: art. 19 counts "meses completos ... contando-se ... os meses de calendário", art. 30
  defines a "mês completo" as a remainder of more than 15 days. `xmasMonthsCalendar` (calendar months only)
  and `xmasMonthsArt30` (partial entry month of more than 15 days counts) differ by exactly one month when
  service starts between the 2nd and the 16th of a month (`first_year_readings_differ`). Both readings are
  given; we treat this as a reading question, not a finding, since art. 30 is a general definition that art.
  19 may simply incorporate.
* Art. 23: n.º 1 ("até ao dia 1 daquele mês") and n.º 2 ("entre 1 de Junho e 31 de Dezembro") both cover
  completion on exactly 1 June (June vs July payment, `holiday_overlap_on_june_first`). We give n.º 1
  priority; harmless drafting overlap, note only.
* Art. 25 n.º 3: "abranja dois anos civis" — an interruption spanning three or more calendar years is not
  addressed literally; `proportionalLeave` uses the end year as the "ano de regresso" for any multi-year
  interruption (note only; EMFAR rules on long leave are outside this batch).
* Art. 26: the day rate of the 2,5 days per month is not stated; we return half-days and leave the pay per
  day as a parameter.
* Art. 20 n.º 2: when the militar is in effective service on 1 November, the reference pay is not stated in
  this article; it is a parameter.
* Art. 10 n.º 4 refers to EA art. 47 n.º 1 a) for the reserve/retirement computation; we only use the
  fact stated in art. 10 itself (the SCM is included).

Findings: none.
-/

namespace Law.Acts.DL_296_2009.P007
open Law

/-! ## Art. 10 — suplemento de condição militar -/

/-- Source: DL 296/2009 [decreto] art. 10 n.º 2 a) (vigor 2024-10-05). Variable component rate: 20 %. -/
def scmRate : Rate := 20000

/-- Source: DL 296/2009 [decreto] art. 10 n.º 2 b) (vigor 2024-10-05). Fixed component: 400 EUR. -/
def scmFixed : Cents := 40000

/-- Source: DL 296/2009 [decreto] art. 10 n.º 1, n.º 2 (vigor 2024-10-05). Monthly SCM of a militar with base
pay `base`, paid in full to all militares, exact, in units of 10⁻⁵ cent (= 20 % · base + 400 EUR). -/
def scmScaled (base : Cents) : Int := scaled base scmRate + scmFixed * 100000

/-- The SCM is never below the 400 EUR fixed component. -/
theorem scm_ge_fixed (base : Cents) (h : 0 ≤ base) : scmFixed * 100000 ≤ scmScaled base := by
  unfold scmScaled scaled scmRate scmFixed; unfold Cents at *; omega

/-- The fixed component outweighs the variable one exactly when base pay is below 2 000 EUR. -/
theorem scm_fixed_dominates_iff (base : Cents) :
    scaled base scmRate < scmFixed * 100000 ↔ base < 200000 := by
  unfold scaled scmRate scmFixed; unfold Cents at *; omega

/-- Source: DL 296/2009 [decreto] art. 10 n.º 3 (vigor 2024-10-05). Base of the holiday/Christmas subsidies
includes the SCM: base pay + SCM + other integrating supplements, in 10⁻⁵ cent. -/
def subsidyBaseScaled (base : Cents) (otherIntegrating : Cents) : Int :=
  base * 100000 + scmScaled base + otherIntegrating * 100000

/-! ## Art. 10-A — EOD supplement -/

/-- Source: DL 296/2009 [decreto] art. 10-A n.º 3 (vigor 2025-01-01). Monthly amount: 303,02 EUR. -/
def eodAmount : Cents := 30302

/-- Source: DL 296/2009 [decreto] art. 10-A n.º 1, n.º 2, n.º 4 (vigor 2025-01-01). EOD supplement due:
specialisation course + effective exercise in a post of the organic structure, and not cumulated with an
allowance of identical nature or purpose (`receivesIdentical`). -/
def eodSupplement (hasCourse effectiveInOrganicPost receivesIdentical : Bool) : Cents :=
  if hasCourse && effectiveInOrganicPost && !receivesIdentical then eodAmount else 0

theorem eod_requires_effective_exercise (c r : Bool) : eodSupplement c false r = 0 := by
  cases c <;> cases r <;> rfl

/-! ## Art. 10-B — hyperbaric-chamber operator supplement -/

/-- Source: DL 296/2009 [decreto] art. 10-B n.º 2 (vigor 2025-01-01). 21 % of a Capitão's base pay rounded up
to the hundred euros (ceiling reading: an exact multiple of 100 EUR stays), in cents. -/
def hyperbaricCeil (capitaoBase : Cents) : Cents :=
  ((capitaoBase * 21 + 999999) / 1000000) * 10000

/-- Source: DL 296/2009 [decreto] art. 10-B n.º 2 (vigor 2025-01-01). Alternative reading of "imediatamente
superior": always the next hundred euros strictly above 21 % of the Capitão's base pay, in cents. -/
def hyperbaricStrict (capitaoBase : Cents) : Cents :=
  ((capitaoBase * 21) / 1000000 + 1) * 10000

/-- The ceiling reading never pays less than 21 %, and overpays by less than 100 EUR. -/
theorem hyperbaric_ceil_bounds (b : Cents) :
    b * 21 ≤ hyperbaricCeil b * 100 ∧ hyperbaricCeil b * 100 < b * 21 + 1000000 := by
  unfold hyperbaricCeil; unfold Cents at *; omega

/-- The two readings differ exactly when 21 % of the base is a whole multiple of 100 EUR. -/
theorem hyperbaric_readings_differ_iff (b : Cents) :
    hyperbaricCeil b ≠ hyperbaricStrict b ↔ (b * 21) % 1000000 = 0 := by
  unfold hyperbaricCeil hyperbaricStrict; unfold Cents at *; omega

/-- Source: DL 296/2009 [decreto] art. 10-B n.º 5 (vigor 2025-01-01). Semestral capability check by the CMSH
director: experience minima (30 sessions at 2,5 atm, 2 nitrogen tests at 6 atm, 2 oxygen tests at 1,8 atm)
and knowledge in the six listed areas. -/
def capabilityOk (sessions25 nitrogen6 oxygen18 : Nat)
    (fisiopatologia operacao urgencia equipamentos manutencao seguranca : Bool) : Bool :=
  decide (30 ≤ sessions25) && decide (2 ≤ nitrogen6) && decide (2 ≤ oxygen18) &&
  fisiopatologia && operacao && urgencia && equipamentos && manutencao && seguranca

/-- Source: DL 296/2009 [decreto] art. 10-B n.º 1, n.º 4, n.º 6 (vigor 2025-01-01). Monthly hyperbaric
supplement: specific training recognised by the CMSH, health functions in a hyperbaric chamber, listed by the
CMSH (approved by the diretor de Saúde, published in Ordem de Serviço) with capability verified. -/
def hyperbaricSupplement (capitaoBase : Cents) (trainingRecognisedByCMSH healthFunctions worksInChamber
    onApprovedList capabilityVerified : Bool) : Cents :=
  if trainingRecognisedByCMSH && healthFunctions && worksInChamber && onApprovedList && capabilityVerified
  then hyperbaricCeil capitaoBase else 0

/-- Source: DL 296/2009 [decreto] art. 10-B n.º 3 (vigor 2025-01-01). Service time as chamber operator counts
with a 25 % increase for reserve/retirement pay; exact, in quarter-months. -/
def hyperbaricServiceQuarterMonths (operatorMonths : Nat) : Nat := operatorMonths * 5

/-! ## Art. 11 — representation allowances -/

inductive RepPost
  | cemgfa              -- Chefe do Estado-Maior-General das Forças Armadas
  | chiefOfBranch       -- Chefes dos Estados-Maiores dos ramos
  | flagOfficerActive   -- almirantes da Armada, marechais, almirantes e generais na efectividade
  | anexoIII            -- posts of anexo III (by equivalence to dirigentes)
  | none
  deriving DecidableEq, Repr

/-- Source: DL 296/2009 [decreto] art. 11 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Base monthly representation
allowance (before annual updates): 1808,23 / 1754,16 / 501,19 EUR; anexo III posts get the amount of the
equivalent dirigente post (`anexoIIIAmount`, parameter). A chief who is also a flag officer gets n.º 1 only. -/
def repAllowance (anexoIIIAmount : Cents) : RepPost → Cents
  | .cemgfa => 180823
  | .chiefOfBranch => 175416
  | .flagOfficerActive => 50119
  | .anexoIII => anexoIIIAmount
  | .none => 0

/-- Source: DL 296/2009 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Annual update by the same percentage
(`pct`, milli-percent) as the corresponding public-administration director posts; exact in 10⁻⁵ cent. -/
def repUpdatedScaled (amount : Cents) (pct : Rate) : Int := amount * 100000 + scaled amount pct

theorem rep_ordering : repAllowance 0 .cemgfa > repAllowance 0 .chiefOfBranch ∧
    repAllowance 0 .chiefOfBranch > repAllowance 0 .flagOfficerActive := by decide

/-! ## Art. 15 — reserve pay -/

/-- 36 years in months. -/
def capMonths : Nat := 432

/-- Source: DL 296/2009 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Reserve pay: 1/36 of monthly base pay ×
years of counted service (≤ 36), exact, in units of 1/432 cent (months/12 years). -/
def reserveBaseScaled (base : Cents) (countedMonths : Nat) : Int :=
  base * (min countedMonths capMonths : Nat)

/-- Source: DL 296/2009 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Additional parcel: for each of the SCM and
the hazard supplements of the last active rank (amount, months of the activity giving the right), 1/36 per
year (≤ 36); in 1/432 cent. -/
def reserveSupplementsScaled : List (Cents × Nat) → Int
  | [] => 0
  | (a, m) :: rest => a * (min m capMonths : Nat) + reserveSupplementsScaled rest

/-- Source: DL 296/2009 [decreto] art. 15 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Monthly reserve pay in 1/432
cent; a militar in reserve in effective service earns the active pay of the same rank and position
(`activePay`). Source: DL 296/2009 [decreto] art. 10 n.º 4 (vigor 2024-10-05). The SCM enters the reserve
computation (as one of the `supps`). -/
def reservePayScaled (inEffectiveService : Bool) (activePay base : Cents) (countedMonths : Nat)
    (supps : List (Cents × Nat)) : Int :=
  if inEffectiveService then activePay * capMonths
  else reserveBaseScaled base countedMonths + reserveSupplementsScaled supps

/-- The base component never exceeds the active base pay, and reaches it at 36 years. -/
theorem reserve_base_le (base : Cents) (h : 0 ≤ base) (m : Nat) :
    reserveBaseScaled base m ≤ base * capMonths := by
  unfold reserveBaseScaled capMonths
  have : (min m 432 : Nat) ≤ 432 := Nat.min_le_right _ _
  have h2 : ((min m 432 : Nat) : Int) ≤ ((432 : Nat) : Int) := Int.ofNat_le.mpr this
  exact Int.mul_le_mul_of_nonneg_left h2 h

theorem reserve_base_full (base : Cents) (m : Nat) (h : capMonths ≤ m) :
    reserveBaseScaled base m = base * capMonths := by
  unfold reserveBaseScaled; rw [Nat.min_eq_right h]

/-- Service beyond 36 years does not improve the reserve pay. -/
theorem reserve_base_flat_after_cap (base : Cents) (m k : Nat) (h : capMonths ≤ m) :
    reserveBaseScaled base (m + k) = reserveBaseScaled base m := by
  rw [reserve_base_full _ _ h, reserve_base_full _ _ (by omega)]

/-! ## Art. 16 — counting service for reserve pay -/

/-- Source: DL 296/2009 [decreto] art. 16 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Months counted for reserve
pay: counted service at the passage to reserve, plus whole years of reserve in effective service (added at the
end of each year), minus unpaid-leave months and periods not counted by statute, capped at 36 years. -/
def reserveCountedMonths (serviceMonths reserveEffMonths unpaidLeaveMonths nonCountedMonths : Nat) : Nat :=
  min capMonths (serviceMonths + 12 * (reserveEffMonths / 12) - unpaidLeaveMonths - nonCountedMonths)

/-- A part-year of reserve in effective service adds nothing until the year is complete. -/
theorem reserve_partial_year_ignored (s m u n : Nat) (h : m < 12) :
    reserveCountedMonths s m u n = reserveCountedMonths s 0 u n := by
  unfold reserveCountedMonths; rw [Nat.div_eq_of_lt h]

theorem reserve_counted_le_cap (s m u n : Nat) : reserveCountedMonths s m u n ≤ capMonths :=
  Nat.min_le_left _ _

/-- Source: DL 296/2009 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Reserve outside effective service counts
for the retirement pension; CGA / social-security contributions are levied on the remuneration relevant for the
reserve pay (`reserveRelevantPay`). -/
def reserveOutsideContributionBase (reserveRelevantPay : Cents) : Cents × Bool :=
  (reserveRelevantPay, true)

/-! ## Art. 30 — complete month -/

/-- Source: DL 296/2009 [decreto] art. 30 (vigor 1900-01-01). Complete months of a service period of
`months` whole months and `remDays` remaining days: a remainder of more than 15 days counts as a month. -/
def completeMonths (months remDays : Nat) : Nat := months + (if 15 < remDays then 1 else 0)

theorem complete_months_cliff (m : Nat) : completeMonths m 15 = m ∧ completeMonths m 16 = m + 1 := by
  simp [completeMonths]

/-! ## Art. 19 — Christmas subsidy, first year -/

/-- Source: DL 296/2009 [decreto] art. 19 (vigor 1900-01-01). Complete calendar months from a start of service
on `start` to 31 December (calendar-month reading: the entry month counts only if service starts on day 1). -/
def xmasMonthsCalendar (start : Date) : Nat := if start.d = 1 then 13 - start.m else 12 - start.m

/-- Source: DL 296/2009 [decreto] art. 19 (vigor 1900-01-01). Same count read with art. 30: the partial entry
month counts if more than 15 days of it are served. -/
def xmasMonthsArt30 (start : Date) : Nat :=
  if start.d = 1 then 13 - start.m
  else completeMonths (12 - start.m) (Date.daysInMonth start.y start.m - start.d + 1)

/-- Source: DL 296/2009 [decreto] art. 19 (vigor 1900-01-01). First-year Christmas subsidy: as many twelfths of
the monthly amount (`monthly`, parameter) as complete months; exact, in 1/12 cent. -/
def xmasFirstYearTwelfths (monthly : Cents) (completeMonthsServed : Nat) : Int :=
  monthly * (min completeMonthsServed 12 : Nat)

/-- The two readings differ: start on 10 March 2025 gives 9 months (calendar) vs 10 (with art. 30). -/
theorem first_year_readings_differ :
    xmasMonthsCalendar ⟨2025, 3, 10⟩ = 9 ∧ xmasMonthsArt30 ⟨2025, 3, 10⟩ = 10 := by decide

/-- They differ by at most one month. -/
theorem first_year_readings_close (t : Date) :
    xmasMonthsCalendar t ≤ xmasMonthsArt30 t ∧ xmasMonthsArt30 t ≤ xmasMonthsCalendar t + 1 := by
  unfold xmasMonthsCalendar xmasMonthsArt30 completeMonths
  split <;> (try split) <;> omega

/-! ## Art. 20 — Christmas subsidy, year without pay -/

/-- Source: DL 296/2009 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Christmas subsidy in the year a militar
enters a situation without pay: twelfths per month of effective service that year; in 1/12 cent. -/
def xmasNoPayTwelfths (refPay : Cents) (monthsEffective : Nat) : Int :=
  refPay * (min monthsEffective 12 : Nat)

/-- Source: DL 296/2009 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Reference pay: the pay at the date of the
change of situation if not in effective service on 1 November; otherwise `otherRef` (not stated here). -/
def xmasNoPayRef (inServiceOnNov1 : Bool) (payAtChange otherRef : Cents) : Cents :=
  if inServiceOnNov1 then otherRef else payAtChange

/-- Source: DL 296/2009 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Payment: with the last pay due, or if
impossible within 60 days after the change of situation (latest admissible date). -/
def xmasNoPayDeadline (lastPayPossible : Bool) (lastPayDate change : Date) : Date :=
  if lastPayPossible then lastPayDate else change.addDays 60

/-- Source: DL 296/2009 [decreto] art. 20 n.º 3 (vigor 1900-01-01). In the year the situation without pay
ceases, the art. 19 first-year rule applies from the return date. -/
def xmasReturnYearMonths (returnDate : Date) : Nat := xmasMonthsCalendar returnDate

/-! ## Art. 23 — holiday subsidy -/

/-- Source: DL 296/2009 [decreto] art. 23 n.º 1, n.º 2 (vigor 1900-01-01). (year, month) of payment of the
holiday subsidy of year `y` for a militar in effective service or with pay who completes the first year of
service on `oneYear`: June if completed by 1 June (n.º 1, given priority), the month after completion if
between 1 June and 31 December (n.º 2); `none` if completed only after year `y`. -/
def holidayPayMonth (y : Nat) (oneYear : Date) : Option (Nat × Nat) :=
  if oneYear ≤ (⟨y, 6, 1⟩ : Date) then some (y, 6)
  else if oneYear ≤ (⟨y, 12, 31⟩ : Date) then
    some (if oneYear.m = 12 then (y + 1, 1) else (y, oneYear.m + 1))
  else none

/-- Source: DL 296/2009 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Literal n.º 2 alone, applied to any
completion date between 1 June and 31 December of `y`. -/
def holidayPayMonthN2 (y : Nat) (oneYear : Date) : Option (Nat × Nat) :=
  if (⟨y, 6, 1⟩ : Date) ≤ oneYear ∧ oneYear ≤ (⟨y, 12, 31⟩ : Date) then
    some (if oneYear.m = 12 then (y + 1, 1) else (y, oneYear.m + 1))
  else none

/-- Completion on exactly 1 June falls under both n.º 1 (June) and n.º 2 (July). -/
theorem holiday_overlap_on_june_first :
    holidayPayMonth 2025 ⟨2025, 6, 1⟩ = some (2025, 6) ∧
    holidayPayMonthN2 2025 ⟨2025, 6, 1⟩ = some (2025, 7) := by decide

/-- Source: DL 296/2009 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Amount: base pay on 1 June (or on day 1 of
the month of completion, n.º 2) plus the supplements the law makes integrating (e.g. the SCM, art. 10 n.º 3);
in 10⁻⁵ cent. -/
def holidaySubsidyScaled (baseAtRef otherIntegrating : Cents) : Int :=
  subsidyBaseScaled baseAtRef otherIntegrating

/-! ## Art. 25 — interruption with loss of pay -/

/-- Source: DL 296/2009 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Payments due within 60 days of the
interruption: (holiday subsidy if not yet received, pay for the leave vested on 1 January that was not and
cannot be taken for service reasons before the change), with the payment deadline. -/
def interruptionPayments (interruption : Date) (subsidyReceived vestedNotTaken serviceReason : Bool) :
    Bool × Bool × Date :=
  (!subsidyReceived, vestedNotTaken && serviceReason, interruption.addDays 60)

/-- Source: DL 296/2009 [decreto] art. 25 n.º 2, n.º 3 (vigor 1900-01-01). Proportional leave entitlements as
(year of enjoyment, months served on which it is proportional): same-year interruption → following year,
proportional to the months served in the interruption year; multi-year → return year (months served in the
interruption year) and following year (months served in the return year). -/
def proportionalLeave (startYear endYear monthsInStartYear monthsInReturnYear : Nat) : List (Nat × Nat) :=
  if endYear = startYear then [(startYear + 1, monthsInStartYear)]
  else [(endYear, monthsInStartYear), (endYear + 1, monthsInReturnYear)]

/-- Source: DL 296/2009 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Leave days proportional to months served
(`fullDays` = annual entitlement, parameter); exact, in 1/12 day. -/
def proportionalDaysTwelfths (fullDays months : Nat) : Nat := fullDays * min months 12

/-! ## Art. 26 — definitive cessation -/

/-- Source: DL 296/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Paid days on removal from the QP or
passage of RC/RV to the reserva de disponibilidade: 2,5 days per complete month of effective service that year;
in half-days. -/
def cessationHalfDays (completeMonthsServed : Nat) : Nat := 5 * completeMonthsServed

/-- A full year yields exactly 30 days (60 half-days); never more within a year. -/
theorem cessation_le_30_days (m : Nat) (h : m ≤ 12) : cessationHalfDays m ≤ 60 := by
  unfold cessationHalfDays; omega

/-- Source: DL 296/2009 [decreto] art. 26 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Total cessation payment in
1/12 cent, computed on the last remuneration: pay of 2,5 days/month (`dayPay` per day) + proportional holiday
subsidy + vested 1 January holiday subsidy if not received + pay for that leave if not taken. -/
def cessationTwelfths (dayPay holidaySubsidy : Cents) (completeMonthsServed : Nat)
    (vestedSubsidyReceived vestedLeaveTaken : Bool) (vestedLeaveDays : Nat) : Int :=
  dayPay * (cessationHalfDays completeMonthsServed : Nat) * 6
  + holidaySubsidy * (min completeMonthsServed 12 : Nat)
  + (if vestedSubsidyReceived then 0 else holidaySubsidy * 12)
  + (if vestedLeaveTaken then 0 else dayPay * (vestedLeaveDays : Nat) * 12)

end Law.Acts.DL_296_2009.P007
