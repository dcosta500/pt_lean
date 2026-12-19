import Law.Common

/-!
# Portaria 533-E/2000 (annexed regulation: aid to forest harvesting and first processing of wood):
# definitions, access conditions, aid amounts, contract, obligations, execution, payment, transitional rules

## Articles formalized
2 (pequena empresa / microempresa), 6 (beneficiary access conditions; 90-day exemption from the no-debt proof),
7 (project access conditions; minimum investment 25 000 €), 9 (30 % + up to 20 % majoration, 250 000 € ceiling per
beneficiary; alternative interest subsidy with a 500 000 € eligible-investment ceiling), 15 (contract within 30 days of
approval; licensing condition), 16 (obligations; 6/10-year lock-in of equipment/installations), 17 (6 and 24 months to
start/finish; extension of at most six months), 18 (payment rules: 25 % threshold, proportionality, last instalment at
least 20 %, adjustment to the approved global rate, 60-day payment term, licence condition for the last payment,
27-month balance claim), 19 (transitional eligibility windows).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`, 30 % = 30000). Aid is kept exact in units of
  10⁻⁵ cent (`Law.scaled`); the regulation gives no rounding rule.
* Art. 2 c): "menos de 50 trabalhadores e um volume de negócios inferior a 7 milhões de euros ou um balanço total anual
  que não exceda 5 milhões de euros e não seja participada em mais de 25 %" is read as
  workers < 50 ∧ (turnover < 7 M€ ∨ balance ≤ 5 M€) ∧ ¬(foreign participation > 25 %). The other grouping
  ((workers ∧ turnover) ∨ balance) gives a different set (`art2_readings_differ`). Whether the participating entities
  "reúnam as condições" is a `Bool` input.
* Art. 6 n.º 2: "nos 90 dias anteriores à apresentação da candidatura" is `0 ≤ application − constitution ≤ 90` days.
  Judgment conditions of art. 6 n.º 1 and art. 7 a) to c) are `Bool` inputs.
* Art. 7 d): "tenham início após a data de apresentação" is strict (start day > application day).
* Art. 9 n.º 1: the majoration (criteria of anexo II, not in this batch) is an input clamped to [0, 20 %].
  Art. 9 n.º 2 "por beneficiário" is read cumulatively: aid previously granted under the regulation reduces the room.
* Month periods (arts. 17, 18 n.º 8) use `addMonths`, which clamps the day to the end of the target month; the
  regulation gives no counting rule. Year periods (art. 16 e)) use `addYears` with the same clamp.
* Art. 18 n.º 6: "interrupção da contagem" is modelled in both readings: suspension (paused days are added) and true
  interruption (the 60 days restart from the beneficiary's answer). They differ (`art18_readings_differ`).
* Art. 18 n.º 5: "manter-se a taxa de comparticipação global atribuída" = approved aid / approved investment, applied to
  the final investment.
* Art. 19: "até 31 de Outubro do corrente ano" is read as 31 Oct 2000 (the portaria is dated 2000-08-01 in the DB).

## Notes (not findings)
* Art. 2 d): a microempresa needs only < 10 workers (no turnover or ownership test), so it is not always a pequena
  empresa (`micro_not_always_small`).
* Art. 9: at the maximum rate (50 %) the 250 000 € ceiling binds exactly from 500 000 € of eligible expense, the same
  figure as the interest-subsidy ceiling of n.º 3 (`art9_cap_binds_at_max_rate`); at 30 % only above 833 333,33 €.
* Art. 18 n.º 5 keeps the approved *global* rate. When the approved aid was cut by the 250 000 € ceiling, a lower final
  investment lowers the aid even where a fresh art. 9 computation on the final investment would still reach the ceiling
  (`art18_adjust_below_fresh`). This follows from the literal rule and its evident intent; reported as a note.
* Art. 18 n.os 3 and 2: since the last instalment must be at least 20 % of the aid, payments before the last can total at
  most 80 % (`art18_before_last_le_80`).
* Art. 18 n.º 8: with an extension of e ≤ 6 months the balance claim deadline is 24 + e + 3 months; it is never earlier than
  the ordinary 27 months (`art18_8_extension_not_earlier`).
* Art. 19 n.º 3 lets expenses since 19 Nov 1999 count even before the application, a transitional exception to
  art. 7 d). Art. 19 is spent (windows closed on 31 Oct 2000) but still encoded.

## Findings
None.

## Left out
Art. 2 a), b) (descriptive definitions); art. 9 n.º 4 (credit line by another portaria); art. 15 n.º 3 (discretionary
guarantee); art. 16 a) to d) beyond `Bool` compliance flags; art. 18 n.os 1 and 4 (documentary form, optional advances).
-/

namespace Law.Acts.Portaria_533_E_2000.P007

open Law

/-! ## Date helpers (local) -/

/-- Add `k` calendar months, clamping the day to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years, clamping 29 Feb (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 2 — definitions -/

/-- Data of an enterprise for art. 2 c), d). -/
structure Enterprise where
  workers : Nat
  turnover : Cents
  balance : Cents
  /-- share (milli-percent) held by entities that do not meet the conditions of art. 2 c) -/
  nonQualifyingStake : Rate
  firstProcessing : Bool   -- first processing of wood or pine resin (art. 2 d))

/-- Source: Portaria 533-E/2000 [anexo] art. 2 c) (vigor 2003-11-23). Pequena empresa: < 50 workers and (turnover < 7 M€ or balance ≤ 5 M€) and not > 25 % held by non-qualifying entities. -/
def pequenaEmpresa (e : Enterprise) : Bool :=
  decide (e.workers < 50) && (decide (e.turnover < 700000000) || decide (e.balance ≤ 500000000))
    && !decide (e.nonQualifyingStake > 25000)

/-- Alternative grouping of art. 2 c): (workers ∧ turnover) ∨ balance, with the ownership test. -/
def pequenaEmpresaAlt (e : Enterprise) : Bool :=
  ((decide (e.workers < 50) && decide (e.turnover < 700000000)) || decide (e.balance ≤ 500000000))
    && !decide (e.nonQualifyingStake > 25000)

/-- Source: Portaria 533-E/2000 [anexo] art. 2 d) (vigor 2003-11-23). Microempresa: first-processing enterprise with fewer than 10 workers. -/
def microempresa (e : Enterprise) : Bool := e.firstProcessing && decide (e.workers < 10)

theorem art2_readings_differ :
    ∃ e, pequenaEmpresa e ≠ pequenaEmpresaAlt e :=
  ⟨⟨500, 0, 0, 0, false⟩, by decide⟩

theorem micro_not_always_small :
    ∃ e, microempresa e = true ∧ pequenaEmpresa e = false :=
  ⟨⟨5, 1000000000, 1000000000, 0, true⟩, by decide⟩

/-- With turnover below 7 M€ the main reading implies the alternative grouping. -/
theorem main_implies_alt_when_turnover (e : Enterprise) (h : e.turnover < 700000000) :
    pequenaEmpresa e = true → pequenaEmpresaAlt e = true := by
  unfold pequenaEmpresa pequenaEmpresaAlt
  simp [h]
  intro hw hs
  exact ⟨Or.inl hw, hs⟩

/-! ## Art. 6 — beneficiary access conditions -/

structure Beneficiary where
  safetyNorms : Bool         -- a)
  environmentalNorms : Bool  -- b)
  trainedOperators : Bool    -- c)
  sparkArresters : Bool      -- d) only equipment with "escape antifaúlha"
  lowSoilImpact : Bool       -- e)
  technicalCapacity : Bool   -- f)
  accountsOK : Bool          -- g) (declared, or met by contract signature)
  noDebts : Bool             -- h) no debts to State / social security, or payment assured
  noExclusion : Bool         -- i) no exclusion from contracts of the previous five years
  constitutionDay : Nat      -- day number of the act of constitution
  applicationDay : Nat       -- day number of the application

/-- Source: Portaria 533-E/2000 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Constituted in the 90 days before the application: exempt from h). -/
def recentlyConstituted (b : Beneficiary) : Bool :=
  decide (b.constitutionDay ≤ b.applicationDay) && decide (b.applicationDay - b.constitutionDay ≤ 90)

/-- Source: Portaria 533-E/2000 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Beneficiary eligible: a) to i), with h) waived under n.º 2. -/
def beneficiaryEligible (b : Beneficiary) : Bool :=
  b.safetyNorms && b.environmentalNorms && b.trainedOperators && b.sparkArresters && b.lowSoilImpact
    && b.technicalCapacity && b.accountsOK && (b.noDebts || recentlyConstituted b) && b.noExclusion

theorem art6_new_debtor_eligible (b : Beneficiary)
    (h : b.safetyNorms && b.environmentalNorms && b.trainedOperators && b.sparkArresters && b.lowSoilImpact
      && b.technicalCapacity && b.accountsOK && b.noExclusion)
    (hc : b.constitutionDay ≤ b.applicationDay) (h90 : b.applicationDay - b.constitutionDay ≤ 90) :
    beneficiaryEligible b = true := by
  unfold beneficiaryEligible recentlyConstituted
  simp only [Bool.and_eq_true] at h
  simp [h, hc, h90]

/-! ## Art. 7 — project access conditions -/

structure Project where
  viable : Bool              -- a)
  marketAssured : Bool       -- b) (true when not applicable)
  licensingOK : Bool         -- c) (true when not required)
  startDay : Nat             -- d)
  applicationDay : Nat
  fixedAssets : Cents        -- e) eligible investment in fixed assets

/-- Source: Portaria 533-E/2000 [anexo] art. 7 e) (vigor 1900-01-01). Minimum eligible fixed-asset investment, 25 000 €. -/
def minInvestment : Cents := 2500000

/-- Source: Portaria 533-E/2000 [anexo] art. 7 (vigor 1900-01-01). Project eligible: a) to e). -/
def projectEligible (p : Project) : Bool :=
  p.viable && p.marketAssured && p.licensingOK && decide (p.applicationDay < p.startDay)
    && decide (minInvestment ≤ p.fixedAssets)

/-! ## Art. 9 — form and amount of aid -/

/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Base rate 30 %. -/
def baseRate : Rate := 30000
/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Maximum majoration 20 % (anexo II criteria). -/
def maxMajoration : Rate := 20000
/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Ceiling of 250 000 € per beneficiary. -/
def aidCeiling : Cents := 25000000
/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Eligible-investment ceiling for the interest-subsidy option, 500 000 €. -/
def interestSubsidyInvestmentCeiling : Cents := 50000000

/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Applied rate: 30 % plus a majoration clamped to [0, 20 %]. -/
def aidRate (majoration : Rate) : Rate := baseRate + max 0 (min majoration maxMajoration)

/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 1 n.º 2 (vigor 1900-01-01). Non-reimbursable grant, exact (10⁻⁵ cent), capped by the room left under the 250 000 € per-beneficiary ceiling. -/
def grant (eligible : Cents) (majoration : Rate) (priorAid : Cents) : Int :=
  max 0 (min (scaled eligible (aidRate majoration)) ((aidCeiling - priorAid) * 100000))

/-- Source: Portaria 533-E/2000 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Interest-subsidy option: eligible investment capped at 500 000 €. -/
def interestSubsidyBase (eligible : Cents) : Cents := min eligible interestSubsidyInvestmentCeiling

theorem aidRate_bounds (mj : Int) : 30000 ≤ aidRate mj ∧ aidRate mj ≤ 50000 := by
  show (30000:Int) ≤ 30000 + max 0 (min mj 20000) ∧ 30000 + max 0 (min mj 20000) ≤ (50000:Int)
  omega

theorem aidRate_max : aidRate maxMajoration = 50000 := by decide

theorem grant_le_half (e mj p : Int) (he : 0 ≤ e) :
    grant e mj p ≤ e * 50000 := by
  have hr := aidRate_bounds mj
  have hm : e * aidRate mj ≤ e * 50000 := Int.mul_le_mul_of_nonneg_left hr.2 he
  have h0 : (0:Int) ≤ e * 50000 := Int.mul_nonneg he (by decide)
  show max 0 (min (e * aidRate mj) ((25000000 - p) * 100000)) ≤ e * 50000
  omega

theorem grant_le_ceiling (e mj : Int) :
    grant e mj 0 ≤ aidCeiling * 100000 := by
  show max 0 (min (e * aidRate mj) ((25000000 - 0) * 100000)) ≤ (25000000:Int) * 100000
  omega

theorem art9_cap_binds_at_max_rate (e : Int) (h : interestSubsidyInvestmentCeiling ≤ e) :
    grant e maxMajoration 0 = aidCeiling * 100000 := by
  have h' : (50000000:Int) ≤ e := h
  show max 0 (min (e * aidRate maxMajoration) ((25000000 - 0) * 100000)) = (25000000:Int) * 100000
  rw [aidRate_max]
  omega

theorem art9_cap_not_binding_below (e mj : Int) (h0 : 0 ≤ e) (h : e < interestSubsidyInvestmentCeiling) :
    grant e mj 0 = scaled e (aidRate mj) := by
  have hr := aidRate_bounds mj
  have h' : e < (50000000:Int) := h
  have h1 : e * aidRate mj ≤ e * 50000 := Int.mul_le_mul_of_nonneg_left hr.2 h0
  have h2 : 0 ≤ e * aidRate mj := Int.mul_nonneg h0 (Int.le_trans (by decide) hr.1)
  show max 0 (min (e * aidRate mj) ((25000000 - 0) * 100000)) = e * aidRate mj
  omega

/-! ## Art. 15 — contract -/

/-- Source: Portaria 533-E/2000 [anexo] art. 15 n.º 1 n.º 2 (vigor 1900-01-01). Contract may be signed within 30 days of approval, and only if industrial licensing is approved where applicable. -/
def contractAllowed (approvalDay signDay : Nat) (licensingApplicable licensingApproved : Bool) : Bool :=
  decide (approvalDay ≤ signDay) && decide (signDay ≤ approvalDay + 30)
    && (!licensingApplicable || licensingApproved)

/-! ## Art. 16 — obligations -/

/-- Source: Portaria 533-E/2000 [anexo] art. 16 n.º 1 e) (vigor 1900-01-01). Lock-in period in years: 6 for equipment, 10 for installations. -/
def lockInYears (isInstallation : Bool) : Nat := if isInstallation then 10 else 6

/-- Source: Portaria 533-E/2000 [anexo] art. 16 n.º 1 e) (vigor 1900-01-01). Leasing, selling or encumbering a co-financed asset before the end of the lock-in (from acquisition / end of works) without prior IFADAP authorisation breaches e). -/
def lockInBreach (isInstallation : Bool) (start disposal : Date) (authorised : Bool) : Bool :=
  !authorised && decide (disposal < addYears start (lockInYears isInstallation))

/-- Source: Portaria 533-E/2000 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Obligations a) to e) met (a) to d) as flags; e) as no breach). -/
def obligationsMet (useForProject withinDeadline publicity noUnauthorisedChange : Bool) (lockInBreached : Bool) : Bool :=
  useForProject && withinDeadline && publicity && noUnauthorisedChange && !lockInBreached

/-! ## Art. 17 — execution periods -/

/-- Source: Portaria 533-E/2000 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Extension granted, at most six months, only in exceptional justified cases. -/
def extensionMonths (exceptionalJustified : Bool) (requested : Nat) : Nat :=
  if exceptionalJustified then min requested 6 else 0

/-- Source: Portaria 533-E/2000 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Latest date to start physical execution: 6 months after contract signature. -/
def startDeadline (sign : Date) : Date := addMonths sign 6

/-- Source: Portaria 533-E/2000 [anexo] art. 17 n.º 1 n.º 2 (vigor 1900-01-01). Latest date to finish: 24 months after signature plus any extension. -/
def finishDeadline (sign : Date) (ext : Nat) : Date := addMonths sign (24 + ext)

/-- Source: Portaria 533-E/2000 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Execution on time. -/
def executionOnTime (sign started finished : Date) (ext : Nat) : Bool :=
  decide (started ≤ startDeadline sign) && decide (finished ≤ finishDeadline sign ext)

theorem extension_le_six (j : Bool) (r : Nat) : extensionMonths j r ≤ 6 := by
  unfold extensionMonths; split <;> omega

/-! ## Art. 18 — payment -/

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 2 (vigor 1900-01-01). First instalment only after 25 % of the eligible investment is realised. -/
def firstInstalmentAllowed (realised approved : Cents) : Bool := decide (approved * 25 ≤ realised * 100)

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Payments proportional to the realised investment; the last instalment at least 20 % of the aid. Checks a cumulative payment before the last instalment. -/
def interimPaymentOK (aid paidSoFar realised approved : Cents) : Bool :=
  decide (paidSoFar * approved ≤ aid * realised) && decide (paidSoFar * 100 ≤ aid * 80)

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Last instalment at least 20 % of the aid. -/
def lastInstalmentOK (aid last : Cents) : Bool := decide (aid * 20 ≤ last * 100)

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Final investment below approved: aid adjusted to keep the approved global rate (exact, as numerator/denominator → aid · final / approved, floored). -/
def adjustedAid (approvedAid approvedInv finalInv : Cents) : Cents :=
  if finalInv < approvedInv then approvedAid * finalInv / approvedInv else approvedAid

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 7 (vigor 1900-01-01). Last payment needs the definitive operating licence where applicable. -/
def lastPaymentAllowed (licenceApplicable hasDefinitiveLicence : Bool) : Bool :=
  !licenceApplicable || hasDefinitiveLicence

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 6 (vigor 1900-01-01). Payment deadline (day number), suspension reading: 60 days from receipt plus days the count was stopped. -/
def paymentDeadlineSuspend (receiptDay pausedDays : Nat) : Nat := receiptDay + 60 + pausedDays

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 6 (vigor 1900-01-01). Payment deadline, interruption reading: the 60 days restart from the last answer to a request for information (if any). -/
def paymentDeadlineInterrupt (receiptDay : Nat) (lastAnswerDay : Option Nat) : Nat :=
  match lastAnswerDay with
  | none => receiptDay + 60
  | some a => max receiptDay a + 60

/-- Source: Portaria 533-E/2000 [anexo] art. 18 n.º 8 (vigor 1900-01-01). Balance claim deadline: 27 months after signature, or 3 months after the end of an authorised extension. -/
def balanceClaimDeadline (sign : Date) (ext : Nat) : Date :=
  if ext = 0 then addMonths sign 27 else addMonths sign (24 + ext + 3)

theorem art18_before_last_le_80 (aid paid r a : Int) (h : interimPaymentOK aid paid r a = true) :
    paid * 100 ≤ aid * 80 := by
  unfold interimPaymentOK at h; simp at h; exact h.2

/-- With an extension the balance claim deadline is never earlier than the ordinary 27 months (same month offset form). -/
theorem art18_8_extension_not_earlier (ext : Nat) :
    27 ≤ (if ext = 0 then 27 else 24 + ext + 3) := by split <;> omega

theorem art18_readings_differ :
    paymentDeadlineSuspend 0 5 ≠ paymentDeadlineInterrupt 0 (some 30) := by decide

/-- Art. 18 n.º 5 vs. art. 9: approved 1 000 000 € (capped at 250 000 €), realised 900 000 €: the adjusted aid
is 225 000 €, while art. 9 applied to 900 000 € would still give the 250 000 € ceiling. -/
theorem art18_adjust_below_fresh :
    adjustedAid 25000000 100000000 90000000 = 22500000 ∧
    grant 90000000 0 0 = 25000000 * 100000 := by decide

/-! ## Art. 19 — transitional rules -/

/-- Source: Portaria 533-E/2000 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Reformulation deadline "31 de Outubro do corrente ano" (2000). -/
def reformulationDeadline : Date := ⟨2000, 10, 31⟩

/-- Source: Portaria 533-E/2000 [anexo] art. 19 n.º 1 n.º 2 (vigor 1900-01-01). Earlier application (by 31 Dec 1999) reformulated by 31 Oct 2000: expense eligible if made after the original application date. -/
def transitionalOldApplicationExpenseOK (application reformulation expense : Date) : Bool :=
  decide (application ≤ (⟨1999, 12, 31⟩ : Date)) && decide (reformulation ≤ reformulationDeadline)
    && decide (application < expense)

/-- Source: Portaria 533-E/2000 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Project without prior application, applied for by 31 Oct 2000: expenses after 19 Nov 1999 may count. -/
def transitionalNewApplicationExpenseOK (application expense : Date) : Bool :=
  decide (application ≤ reformulationDeadline) && decide ((⟨1999, 11, 19⟩ : Date) < expense)

/-- Art. 19 n.º 3 admits expenses made before the application, unlike the start rule of art. 7 d). -/
theorem art19_expense_before_application :
    transitionalNewApplicationExpenseOK ⟨2000, 9, 1⟩ ⟨2000, 1, 10⟩ = true := by decide

end Law.Acts.Portaria_533_E_2000.P007
