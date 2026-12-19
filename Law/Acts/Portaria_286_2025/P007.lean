import Law.Common

/-!
# Portaria 286/2025 (Regulamento do «Instrumento Financeiro para a Inovação e Competitividade», IFIC) — batch P007

Articles formalized (text and `vigor` read from `data/dre.sqlite3`): annex arts. 4 (contents of the Acordo de
Execução and the decision rule of a)), 5 (beneficiary eligibility), 8 (obligations of final beneficiaries:
retention periods, proportional recovery, 30-day repayment, 3-month start), 18 (ineligible expenses), 19 (form
of support, non-cumulation, 100 % reimbursable top-up), 21 and 34 (analysis and decision deadlines), 23
(termo de aceitação, 20 working days, caducidade).

## Modelling choices and readings
* Working-day periods ("dias úteis") are counted as `Nat` numbers of working days; which days are working days
  (weekends, holidays) is outside the text. `isWorkingDay`/`addWorkingDays` give a calendar helper with the
  holiday calendar as a parameter.
* Facts the text leaves to judgment ("economicamente viáveis", "situação económico-financeira equilibrada",
  "motivo justificado", "motivos ... aceites pelo BPF") are `Bool` inputs.
* Art. 4 a): "aprovada por maioria de votos de membros independentes do Governo" has two readings: (A) the
  yes-votes of independent members exceed half of the votes cast by independent members; (B) they exceed half
  of all votes cast. `art4_strict_implies_lenient` / `art4_readings_differ` show B is strictly stronger.
* Art. 5 m): the holding of "si ou ... cônjuge ... ascendentes e descendentes até ao 1.º grau ... aquele que
  consigo viva em condições análogas" is read as aggregated (`art5mAggregate`); the per-person reading
  (`art5mIndividual`) is also given; `art5m_readings_differ` shows the aggregated reading excludes more.
  "Superior a 50 %" is strict: exactly 50 % does not exclude.
* Art. 8 l)/m): the base period is 5 years, 3 years for PME investments, raised to any longer period in EU law or
  State-aid rules (`longerPeriod`). M) says the period runs from project completion "em ambos os casos"; l)
  attaches "a contar da data de conclusão do projeto" grammatically only to the PME period. We read l) like m)
  (both from completion). Note, not a finding: l) on its face gives no start for the 5-year period.
* Art. 8 n) refers to the periods "previstos na alínea l)"; the durations of l) and m) are the same, so the
  reference changes nothing (note).
* Art. 8 o): proportional recovery = paid amount × (period months not complied) / (period months), floor
  division in cents; the breach month is counted from project completion.
* Art. 8 f): "no prazo máximo de 30 dias após notificação": counted as a number of days; the counting
  convention (calendar or working days) is left to the caller.
* Art. 8 p): "três meses" is added as calendar months, the day clamped to the end of the target month.
* Art. 18 c): cash payments are eligible only when cash is the most frequent means for that kind of expense
  and the unit amount is below 250 euros (strict: 250,00 € is ineligible), `art18_cash_cliff`.
* Art. 19 n.º 2: the maximum State-aid intensity is a parameter (`maxIntensity`, milli-percent).
* Arts. 21 and 34 have the same time limits (40 + 10 + 2 working days, one suspension); in art. 21 the opinion
  is issued by the EMRP, in art. 34 the technical opinion by the BPF itself. Art. 21 n.º 7 (no audiência
  prévia for fully favourable proposals) has no counterpart in art. 34.

## Findings
None.

## Left out
Art. 4 b)–f) are encoded only as a checklist of required contents; art. 8 a)–e), g)–k) as Boolean duties;
art. 19 n.º 1, 5, 6 (preference for grants, credit lines, re-use of resources after 2026) and art. 21 n.º 4
(external experts) have no decidable condition; art. 5 n.º 2 (extra AAC criteria) is a Boolean input.
-/

namespace Law.Acts.Portaria_286_2025.P007

open Law

/-! ## Working-day helper -/

/-- A working day: Monday to Friday and not a holiday (holiday calendar is a parameter). -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- The date `k` working days after `start` (the start day itself not counted). -/
def addWorkingDays (holiday : Date → Bool) : Date → Nat → Date
  | start, 0 => start
  | start, k + 1 =>
    -- at most 7 consecutive non-working days are skipped per step when no holidays; fuel of 30 days
    let rec next (d : Date) : Nat → Date
      | 0 => d
      | fuel + 1 => let d' := d.addDays 1; if isWorkingDay holiday d' then d' else next d' fuel
    addWorkingDays holiday (next start 30) k

-- 2025-08-14 is a Thursday; two working days later (no holidays) is Monday 2025-08-18.
example : addWorkingDays (fun _ => false) ⟨2025, 8, 14⟩ 2 = ⟨2025, 8, 18⟩ := by decide +kernel

/-! ## Art. 4 — Acordo de Execução -/

/-- Source: Portaria 286/2025 [anexo] art. 4 (vigor 1900-01-01). Required contents a)–f) of the Acordo de Execução. -/
structure ExecutionAgreement where
  decisionProcessByInvestmentCommittee : Bool  -- a)
  investmentPolicyDescribesIncentives : Bool   -- b) i)
  investmentPolicyRequiresViability : Bool     -- b) ii)
  investmentPolicyRequiresDNSH : Bool          -- b) iii)
  noOtherUnionInstrumentSameCost : Bool        -- c)
  allocationAndRates : Bool                    -- d)
  reuseUnusedRevenueBeyond2026 : Bool          -- d)
  monitoringControlAudit : Bool                -- e)
  climateDigitalRequirements : Bool            -- f)

/-- Source: Portaria 286/2025 [anexo] art. 4 (vigor 1900-01-01). The agreement includes every mandatory item. -/
def ExecutionAgreement.complete (a : ExecutionAgreement) : Bool :=
  a.decisionProcessByInvestmentCommittee && a.investmentPolicyDescribesIncentives &&
  a.investmentPolicyRequiresViability && a.investmentPolicyRequiresDNSH && a.noOtherUnionInstrumentSameCost &&
  a.allocationAndRates && a.reuseUnusedRevenueBeyond2026 && a.monitoringControlAudit &&
  a.climateDigitalRequirements

/-- Votes in the investment committee on one award. -/
structure CommitteeVote where
  independentYes : Nat
  independentNo : Nat   -- votes cast against or abstaining, by independent members
  otherYes : Nat
  otherNo : Nat

/-- Source: Portaria 286/2025 [anexo] art. 4 a) (vigor 1900-01-01). Reading A: majority of the votes cast by members independent of the Government. -/
def art4ApprovedLenient (v : CommitteeVote) : Bool :=
  2 * v.independentYes > v.independentYes + v.independentNo

/-- Source: Portaria 286/2025 [anexo] art. 4 a) (vigor 1900-01-01). Reading B: independent members' yes-votes are a majority of all votes cast. -/
def art4ApprovedStrict (v : CommitteeVote) : Bool :=
  2 * v.independentYes > v.independentYes + v.independentNo + v.otherYes + v.otherNo

theorem art4_strict_implies_lenient (v : CommitteeVote) :
    art4ApprovedStrict v = true → art4ApprovedLenient v = true := by
  simp [art4ApprovedStrict, art4ApprovedLenient]; omega

/-- The two readings differ: 2 independent yes, 1 independent no, 3 others yes. -/
theorem art4_readings_differ :
    art4ApprovedLenient ⟨2, 1, 3, 0⟩ = true ∧ art4ApprovedStrict ⟨2, 1, 3, 0⟩ = false := by decide

/-! ## Art. 5 — Beneficiary eligibility -/

/-- Source: Portaria 286/2025 [anexo] art. 5 n.º 1 a)–l) and n.º 2 (vigor 2026-04-09). Beneficiary facts. -/
structure Beneficiary where
  legallyConstitutedAndRCBE : Bool        -- a)
  organisedAccounts : Bool                -- b)
  smeCertificationRequired : Bool         -- c) "quando aplicável"
  smeCertificationObtained : Bool
  taxSocialSecurityRegular : Bool         -- d) at signature of acceptance term and at each payment
  euFundsRepaymentsRegular : Bool         -- e) idem
  mayLegallyOperate : Bool                -- f) including environmental law
  hasOrCanSecureMeans : Bool              -- g) by approval
  financingCapacityBalanced : Bool        -- h) terms set in the AAC
  establishmentInNUTSII : Bool            -- i)
  firmInDifficultyTestApplies : Bool      -- j) "quando aplicável"
  firmInDifficulty : Bool
  declaresNoPendingRecoveryOrder : Bool   -- k)
  stateAidRulesMet : Bool                 -- l)
  aacAdditionalCriteria : Bool            -- n.º 2

/-- One holder linked to the beneficiary's promoter (self, spouse, 1st-degree relative, partner) and their stake (milli-percent) in a company that failed to repay EU support. -/
structure Holding where
  stake : Rate

/-- Source: Portaria 286/2025 [anexo] art. 5 n.º 1 m) (vigor 2026-04-09). Aggregated reading: the summed stake exceeds 50 %. -/
def art5mAggregate (hs : List Holding) : Bool :=
  decide ((hs.map Holding.stake).foldl (· + ·) 0 > 50000)

/-- Source: Portaria 286/2025 [anexo] art. 5 n.º 1 m) (vigor 2026-04-09). Per-person reading: some single holder exceeds 50 %. -/
def art5mIndividual (hs : List Holding) : Bool :=
  hs.any (fun h => decide (h.stake > 50000))

theorem art5m_readings_differ :
    art5mAggregate [⟨30000⟩, ⟨30000⟩] = true ∧ art5mIndividual [⟨30000⟩, ⟨30000⟩] = false := by decide

theorem art5m_fifty_exact_not_excluded : art5mAggregate [⟨50000⟩] = false := by decide

/-- Source: Portaria 286/2025 [anexo] art. 5 n.º 1 and n.º 2 (vigor 2026-04-09). Eligibility (aggregated reading of m)); `exclusionHoldings` are the stakes of m), each list is one defaulting company. -/
def art5Eligible (b : Beneficiary) (exclusionHoldings : List (List Holding)) : Bool :=
  b.legallyConstitutedAndRCBE && b.organisedAccounts &&
  (!b.smeCertificationRequired || b.smeCertificationObtained) &&
  b.taxSocialSecurityRegular && b.euFundsRepaymentsRegular && b.mayLegallyOperate &&
  b.hasOrCanSecureMeans && b.financingCapacityBalanced && b.establishmentInNUTSII &&
  (!b.firmInDifficultyTestApplies || !b.firmInDifficulty) &&
  b.declaresNoPendingRecoveryOrder && b.stateAidRulesMet &&
  !(exclusionHoldings.any art5mAggregate) && b.aacAdditionalCriteria

/-! ## Art. 8 — Obligations of final beneficiaries -/

/-- Source: Portaria 286/2025 [anexo] art. 8 l) and m) (vigor 1900-01-01). Retention period in years: 5, or 3 for PME, raised to any longer period in EU law / State-aid rules; counted from project completion. -/
def retentionYears (isSME : Bool) (longerPeriod : Option Nat) : Nat :=
  let base := if isSME then 3 else 5
  match longerPeriod with
  | some p => max base p
  | none => base

theorem retention_at_least_three (s : Bool) (p : Option Nat) : 3 ≤ retentionYears s p := by
  cases s <;> cases p <;> simp [retentionYears] <;> omega

theorem retention_sme_shorter (p : Option Nat) : retentionYears true p ≤ retentionYears false p := by
  cases p <;> simp [retentionYears] <;> omega

/-- Source: Portaria 286/2025 [anexo] art. 8 l), m) and n) (vigor 1900-01-01). An act (disposal, encumbrance, change of use, cessation, relocation, undue change of ownership, substantial change) at month `month` after completion breaches the duty iff within the period and without prior BPF authorisation. -/
def art8Breach (isSME : Bool) (longerPeriod : Option Nat) (month : Nat) (priorBPFAuthorisation : Bool) : Bool :=
  decide (month < 12 * retentionYears isSME longerPeriod) && !priorBPFAuthorisation

/-- Source: Portaria 286/2025 [anexo] art. 8 o) (vigor 1900-01-01). Amount recovered: paid × non-complied months / period months (floor). -/
def art8Recovery (paid : Cents) (isSME : Bool) (longerPeriod : Option Nat) (breachMonth : Nat) : Cents :=
  let period := 12 * retentionYears isSME longerPeriod
  paid * ((period - breachMonth : Nat) : Int) / (period : Int)

theorem art8_recovery_full_at_start (paid : Cents) (s : Bool) (p : Option Nat) :
    art8Recovery paid s p 0 = paid := by
  have h : 0 < 12 * retentionYears s p := by have := retention_at_least_three s p; omega
  simp only [art8Recovery, Nat.sub_zero]
  exact Int.mul_ediv_cancel paid (by omega)

theorem art8_recovery_zero_after_period (paid : Cents) (s : Bool) (p : Option Nat) (m : Nat)
    (h : 12 * retentionYears s p ≤ m) : art8Recovery paid s p m = 0 := by
  simp [art8Recovery, Nat.sub_eq_zero_of_le h]

/-- Recovery decreases as the breach comes later (non-negative payment). -/
theorem art8_recovery_antitone (paid : Cents) (hp : 0 ≤ paid) (s : Bool) (p : Option Nat) (m₁ m₂ : Nat)
    (h : m₁ ≤ m₂) : art8Recovery paid s p m₂ ≤ art8Recovery paid s p m₁ := by
  unfold art8Recovery
  apply Int.ediv_le_ediv (by have := retention_at_least_three s p; omega)
  apply Int.mul_le_mul_of_nonneg_left _ hp
  omega

/-- Source: Portaria 286/2025 [anexo] art. 8 f) (vigor 1900-01-01). Repayment / sanction compliance: within 30 days of the BPF notification. -/
def art8RepaymentOnTime (daysAfterNotification : Nat) : Bool := decide (daysAfterNotification ≤ 30)

/-- Add calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 286/2025 [anexo] art. 8 p) (vigor 1900-01-01). Project started in time: by 3 months after notification of the decision, unless reasons not imputable to the beneficiary and accepted by the BPF. -/
def art8StartOnTime (notification start : Date) (excusedNotImputable acceptedByBPF : Bool) : Bool :=
  decide (start ≤ addMonths notification 3) || (excusedNotImputable && acceptedByBPF)

example : addMonths ⟨2025, 11, 30⟩ 3 = ⟨2026, 2, 28⟩ := by decide

/-- Source: Portaria 286/2025 [anexo] art. 8 a)–k) (vigor 1900-01-01). The remaining duties, as facts. -/
structure OtherDuties where
  executesAsApproved : Bool      -- a)
  allowsAccess : Bool            -- b)
  keepsDigitalRecords : Bool     -- c)
  publicisesSupport : Bool       -- d)
  keepsLegalConditions : Bool    -- e)
  taxSocialRegular : Bool        -- g)
  euRepaymentsRegular : Bool     -- h)
  avoidsConflictOfInterest : Bool -- i)
  providesInformation : Bool     -- j)
  reportsChanges : Bool          -- k)

/-- Source: Portaria 286/2025 [anexo] art. 8 (vigor 1900-01-01). All duties a)–k) met. -/
def OtherDuties.met (d : OtherDuties) : Bool :=
  d.executesAsApproved && d.allowsAccess && d.keepsDigitalRecords && d.publicisesSupport &&
  d.keepsLegalConditions && d.taxSocialRegular && d.euRepaymentsRegular && d.avoidsConflictOfInterest &&
  d.providesInformation && d.reportsChanges

/-! ## Art. 18 — Ineligible expenses -/

/-- Source: Portaria 286/2025 [anexo] art. 18 (vigor 2026-04-09). Expense facts relevant to a)–l). -/
structure Expense where
  normalOperatingNotContracted : Bool  -- a) (incl. maintenance, replacement, periodic activities)
  fromConcessionOrLegalDuty : Bool     -- b)
  paidInCash : Bool                    -- c)
  cashMostFrequentMeans : Bool         -- c)
  unitAmount : Cents                   -- c)
  intermediaryPercentageFee : Bool     -- d)
  usedGoods : Bool                     -- e)
  isVAT : Bool                         -- f)
  transportEquipment : Bool            -- g)
  agriculturalUseInModernizacaoAgricultura : Bool -- g) exception
  interestOrFinancialCharges : Bool    -- h)
  realEstateOrLand : Bool              -- i)
  goodwillOrSpaceRights : Bool         -- j)
  currentAdvertising : Bool            -- k)
  workingCapital : Bool                -- l)

/-- Source: Portaria 286/2025 [anexo] art. 18 c) (vigor 2026-04-09). Cash is acceptable only if the most frequent means and unit amount below 250 €. -/
def art18CashAccepted (e : Expense) : Bool :=
  e.cashMostFrequentMeans && decide (e.unitAmount < 25000)

/-- Source: Portaria 286/2025 [anexo] art. 18 (vigor 2026-04-09). The expense is not eligible. -/
def art18Ineligible (e : Expense) : Bool :=
  e.normalOperatingNotContracted || e.fromConcessionOrLegalDuty ||
  (e.paidInCash && !art18CashAccepted e) || e.intermediaryPercentageFee || e.usedGoods || e.isVAT ||
  (e.transportEquipment && !e.agriculturalUseInModernizacaoAgricultura) ||
  e.interestOrFinancialCharges || e.realEstateOrLand || e.goodwillOrSpaceRights ||
  e.currentAdvertising || e.workingCapital

/-- Cliff in c): a cash payment of 249,99 € can be accepted, 250,00 € never. -/
theorem art18_cash_cliff (e : Expense) (h : e.cashMostFrequentMeans = true) :
    art18CashAccepted { e with unitAmount := 24999 } = true ∧
    art18CashAccepted { e with unitAmount := 25000 } = false := by
  simp [art18CashAccepted, h]

/-! ## Art. 19 — Form of support -/

/-- Source: Portaria 286/2025 [anexo] art. 19 n.º 2 and n.º 3 (vigor 1900-01-01). A grant on eligible expenses respects the maximum State-aid intensity and is not cumulated with other investment aid on the same expenses. -/
def art19GrantAdmissible (eligible grant : Cents) (maxIntensity : Rate) (otherInvestmentAidSameExpenses : Bool) : Bool :=
  decide (grant * 100000 ≤ eligible * maxIntensity) && !otherInvestmentAidSameExpenses

/-- Source: Portaria 286/2025 [anexo] art. 19 n.º 4 (vigor 1900-01-01). The complementary reimbursable financing covers at most 100 % of the expenses not eligible to IFIC. -/
def art19ReimbursableAdmissible (nonEligible loan : Cents) : Bool :=
  decide (0 ≤ loan ∧ loan ≤ nonEligible)

/-! ## Arts. 21 and 34 — Analysis and decision deadlines -/

/-- One application procedure, in working days. `opinionDays` excludes days of suspension. -/
structure Procedure where
  opinionDays : Nat           -- from the AAC submission deadline to the opinion, net of suspension
  clarificationRequests : Nat
  decisionDays : Nat          -- from receipt of the opinion to the final decision
  notificationDays : Nat      -- from the decision to notification

/-- Source: Portaria 286/2025 [anexo] art. 21 n.º 2, 3, 5 and 6 (vigor 1900-01-01). EMRP opinion in 40 working days (suspended by at most one request), BPF decision in 10, notification in 2. -/
def art21Compliant (p : Procedure) : Bool :=
  decide (p.opinionDays ≤ 40 ∧ p.clarificationRequests ≤ 1 ∧ p.decisionDays ≤ 10 ∧ p.notificationDays ≤ 2)

/-- Source: Portaria 286/2025 [anexo] art. 34 n.º 2–5 (vigor 1900-01-01). BPF technical opinion in 40 working days (one suspension), decision in 10, notification in 2. -/
def art34Compliant (p : Procedure) : Bool :=
  decide (p.opinionDays ≤ 40 ∧ p.clarificationRequests ≤ 1 ∧ p.decisionDays ≤ 10 ∧ p.notificationDays ≤ 2)

/-- Source: Portaria 286/2025 [anexo] art. 21 n.º 7 (vigor 1900-01-01). No prior hearing when the proposed decision is wholly favourable. -/
def art21HearingDispensed (whollyFavourable : Bool) : Bool := whollyFavourable

/-- Net of suspension, notification comes at most 52 working days after the AAC deadline. -/
theorem art21_max_52 (p : Procedure) (h : art21Compliant p = true) :
    p.opinionDays + p.decisionDays + p.notificationDays ≤ 52 := by
  simp [art21Compliant] at h; omega

theorem art21_second_request_noncompliant (p : Procedure) (h : 2 ≤ p.clarificationRequests) :
    art21Compliant p = false := by
  simp [art21Compliant]; omega

/-- Arts. 21 and 34 impose identical time limits. -/
theorem art21_art34_same_limits (p : Procedure) : art21Compliant p = art34Compliant p := rfl

/-! ## Art. 23 — Termo de aceitação -/

/-- Source: Portaria 286/2025 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The approval lapses if the acceptance term is not signed within 20 working days of notification, unless a justified reason, not imputable to the beneficiary and approved by the BPF. -/
def art23ApprovalLapses (signedWithinWorkingDays : Option Nat) (justified notImputable approvedByBPF : Bool) : Bool :=
  let late := match signedWithinWorkingDays with
    | some n => decide (n > 20)
    | none => true
  late && !(justified && notImputable && approvedByBPF)

/-- Source: Portaria 286/2025 [anexo] art. 23 n.º 1 and 2 (vigor 1900-01-01). Required contents of the termo de aceitação. -/
structure AcceptanceTerm where
  investments : Bool
  financing : Bool
  schedules : Bool
  objectives : Bool
  obligations : Bool
  penalties : Bool
  reductionOrRevocation : Bool

theorem art23_day20_ok (j n a : Bool) : art23ApprovalLapses (some 20) j n a = false := by
  simp [art23ApprovalLapses]

end Law.Acts.Portaria_286_2025.P007
