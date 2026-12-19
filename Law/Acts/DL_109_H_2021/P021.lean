import Law.Common
import Law.Prazos.Counting

/-!
# DL 109-H/2021 (regime das empresas de investimento), batch 021

## Articles formalized
[anexo] 101 (EBA mediation before the four-month joint-decision period ends), 106 (notification of intragroup
financial support, 5 working days for the CMVM to approve, refuse or limit, tacit approval, 2-day referral to the
EBA, reassessment of the recovery plan), 108 (MREL reporting duties: half-yearly / yearly, 150 % exemption for
item d), liquidation exemption, CMVM periodicity), 111 (prior authorisation of mergers, demergers and
transformations, 60 days), 118 (early-intervention trigger, 12 months, recovery plan within up to one year,
additional reporting gate and redundancy, who may be required to publish more often).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Working days use `Law.Prazos.addC` over a calendar predicate supplied as a
  parameter (`isWorking`); no holiday calendar is assumed.
* 101 n.º 2: the end of the four-month period is an input (`fourMonthEnd`); month arithmetic is not done here.
* 106 n.º 7 «não se pronuncie no prazo previsto no n.º 3»: a decision taken after the 5 working days counts as no
  pronouncement, so tacit approval stands from the end of the period (`tacit_after_deadline`). Approval allows the
  support from the day of the decision. A limitation allows support only within the limits, never «nas condições
  notificadas» (`refuse_or_limit_in_time_blocks`). The n.º 1 notification of all four entities is a precondition.
* 106 n.º 6 «no prazo de dois dias»: read as calendar days (n.º 3 says «dias úteis» explicitly, n.º 6 does not).
  Only refusals or limitations can be referred, and only by the CMVM as consolidated or beneficiary supervisor.
* 106 n.º 10 says «limitar ou proibir» where n.º 3 says «recusa ou limita»; «proibir» is read as the refusal of n.º 3.
* 108 n.º 4 «seja equivalente, à data da comunicação, a 150 %»: read as «at least 150 %» (`exemptD`). The literal
  reading (exactly 150 %) gives a different, almost empty exemption; the readings differ in exact cases
  (`exemption_readings_differ`). Kept as a note, not a finding: the exemption is plainly meant as a floor.
* 108 n.º 3 «periodicidade superior»: either a longer interval or a higher frequency. Both readings are encoded and
  no CMVM choice is valid under both (`periodicity_readings_disjoint`); the main definition takes neither side.
* 108 n.º 4 exempts only item d); item e) still covers «os elementos referidos nas alíneas anteriores», so a firm
  exempt from reporting the amount of d) still reports the composition, ranking and governing law of those
  liabilities yearly (`e_survives_d_exemption`). Noted, not a finding (harmless: e) is information on composition).
* 111 n.º 2 «60 dias»: unit not stated; kept as calendar days from receipt of the complete file.
* 118 n.º 3 a) «qualquer uma das condições referida nos números anteriores» is read as the n.º 1 triggers. Because
  b) is pure CMVM judgment («Considerar necessário»), the gate reduces to non-redundancy whenever the CMVM so
  considers (`gate_collapses_on_b`). Noted, not a finding.

## Findings
None.

## Left out
101 n.º 1 (participation in the joint decision), 106 n.ºs 2, 4, 5, 8, 9 (content and addressees of notifications),
the catalogue of measures of 118 n.º 2 other than the one-year plan deadline of c) (a non-exhaustive list of
powers), 118 n.º 5 b) and n.º 6 (means of publication; the parent-company annual description has no condition).
-/

namespace Law.Acts.DL_109_H_2021.P021

open Law Law.Prazos

/-! ## Art. 101 — EBA mediation -/

/-- Source: DL 109-H/2021 [anexo] art. 101 n.º 2 (vigor 1900-01-01). The CMVM may refer to EBA mediation a
disagreement preventing the joint decision on an intragroup financial support agreement, only before the
four-month period ends (`fourMonthEnd` is the day the period ends). -/
def mayRequestEbaMediation (disagreementBlocksJointDecision : Bool) (fourMonthEnd requestDay : Nat) : Bool :=
  disagreementBlocksJointDecision && decide (requestDay < fourMonthEnd)

theorem mediation_closed_after_period (b : Bool) (e r : Nat) (h : e ≤ r) :
    mayRequestEbaMediation b e r = false := by
  simp [mayRequestEbaMediation]; omega

/-! ## Art. 106 — notification and opposition -/

inductive Decision where
  | approve
  | refuse
  | limit
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 106 n.º 3 (vigor 1900-01-01). Last day for the CMVM to approve, refuse or
limit: five working days from receipt of the complete notification. -/
def decisionDeadline (isWorking : Nat → Bool) (receipt : Nat) : Nat := addC isWorking receipt 5

/-- Source: DL 109-H/2021 [anexo] art. 106 n.º 1 (vigor 1900-01-01). Before providing support the management body
notifies the CMVM, the consolidating supervisor, the beneficiary's supervisor and the EBA. -/
structure Notified where
  cmvm : Bool
  consolidating : Bool
  beneficiarySupervisor : Bool
  eba : Bool
  deriving DecidableEq, Repr

def Notified.all (n : Notified) : Bool := n.cmvm && n.consolidating && n.beneficiarySupervisor && n.eba

/-- Source: DL 109-H/2021 [anexo] art. 106 n.º 7 (vigor 1900-01-01). Support may be provided on `day` in the
notified conditions when the CMVM approved it, or did not decide within the n.º 3 period (a late decision counts
as none). Precondition: all n.º 1 notifications made. -/
def mayProvideAsNotified (isWorking : Nat → Bool) (n : Notified) (receipt : Nat)
    (decision : Option (Decision × Nat)) (day : Nat) : Bool :=
  let dl := decisionDeadline isWorking receipt
  n.all &&
  match decision with
  | some (.approve, d) => if d ≤ dl then decide (d ≤ day) else decide (dl < day)
  | some (_, d) => if d ≤ dl then false else decide (dl < day)
  | none => decide (dl < day)

theorem refuse_or_limit_in_time_blocks (c : Nat → Bool) (n : Notified) (r : Nat) (k : Decision) (d day : Nat)
    (hk : k ≠ .approve) (hd : d ≤ decisionDeadline c r) :
    mayProvideAsNotified c n r (some (k, d)) day = false := by
  cases k <;> simp_all [mayProvideAsNotified]

theorem tacit_after_deadline (c : Nat → Bool) (n : Notified) (r : Nat) (k : Decision) (d day : Nat)
    (hn : n.all = true) (hd : decisionDeadline c r < d) (hday : decisionDeadline c r < day) :
    mayProvideAsNotified c n r (some (k, d)) day = true := by
  have : ¬ d ≤ decisionDeadline c r := by omega
  cases k <;> simp_all [mayProvideAsNotified]

/-- Without a decision, support never starts within five calendar days of receipt, whatever the calendar. -/
theorem silence_needs_five_days (c : Nat → Bool) (n : Notified) (r day : Nat)
    (h : mayProvideAsNotified c n r none day = true) : r + 5 < day := by
  have := addC_ge c r 5
  simp [mayProvideAsNotified, decisionDeadline] at h
  omega

/-- Without the n.º 1 notifications nothing may be provided, even after approval. -/
theorem notification_required (c : Nat → Bool) (n : Notified) (r : Nat) (dec : Option (Decision × Nat)) (day : Nat)
    (h : n.all = false) : mayProvideAsNotified c n r dec day = false := by
  simp [mayProvideAsNotified, h]

inductive CmvmRole where
  | providerSupervisor
  | consolidating
  | beneficiarySupervisor
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 106 n.º 6 (vigor 1900-01-01). The CMVM, as consolidating or beneficiary
supervisor, disagreeing with a refusal or limitation by the provider's supervisor, may refer it to the EBA within
two days (calendar reading) of the notification of that decision. -/
def mayReferToEba (role : CmvmRole) (dec : Decision) (disagrees : Bool) (notifDay day : Nat) : Bool :=
  (role == .consolidating || role == .beneficiarySupervisor) && dec != .approve && disagrees &&
  decide (notifDay ≤ day ∧ day ≤ notifDay + 2)

theorem approval_not_referable (role : CmvmRole) (b : Bool) (nd d : Nat) :
    mayReferToEba role .approve b nd d = false := by
  simp [mayReferToEba]

inductive RecoveryAction where
  | askConsolidatingReassessment
  | askBeneficiaryRevisedPlan
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 106 n.º 10 (vigor 1900-01-01). When the provider's supervisor limits or
prohibits support that the group recovery plan relies on, the CMVM as beneficiary supervisor may ask the
consolidating supervisor to reassess the group plan, or, for an individual plan, ask the beneficiary for a revised
plan. -/
def recoveryAction (providerDecision : Decision) (planRelies : Bool) (individualPlan : Bool) :
    Option RecoveryAction :=
  if providerDecision != .approve && planRelies then
    some (if individualPlan then .askBeneficiaryRevisedPlan else .askConsolidatingReassessment)
  else none

/-! ## Art. 108 — MREL reporting -/

inductive Item where
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 108 n.º 2 (vigor 1900-01-01). Items a) to c) half-yearly (6 months), d) and
e) yearly (12 months); value is the reporting interval in months. -/
def baseInterval : Item → Nat
  | .a | .b | .c => 6
  | .d | .e => 12

/-- Source: DL 109-H/2021 [anexo] art. 108 n.º 4 (vigor 1900-01-01). Item d) is not due when own funds and eligible
liabilities reach 150 % of the requirement (amounts in cents; «equivalente» read as «at least»). -/
def exemptD (held requirement : Cents) : Bool := decide (150 * requirement ≤ 100 * held)

/-- Literal reading of n.º 4: exactly 150 %. -/
def exemptDLiteral (held requirement : Cents) : Bool := decide (150 * requirement = 100 * held)

/-- Source: DL 109-H/2021 [anexo] art. 108 n.º 1 (vigor 1900-01-01). Reporting duty per item, with the
exemptions of n.º 4 (item d) only) and n.º 5 (resolution plan provides for liquidation); `none` = not due. -/
def reportingInterval (planLiquidation : Bool) (held requirement : Cents) (i : Item) : Option Nat :=
  if planLiquidation then none
  else if i == .d && exemptD held requirement then none
  else some (baseInterval i)

theorem liquidation_no_duty (h r : Cents) (i : Item) : reportingInterval true h r i = none := rfl

theorem exemption_readings_differ :
    exemptD 200 100 = true ∧ exemptDLiteral 200 100 = false := by decide

theorem literal_within_floor (h r : Cents) (hl : exemptDLiteral h r = true) : exemptD h r = true := by
  unfold exemptDLiteral at hl
  unfold exemptD
  have h1 : (150 : Int) * r = 100 * h := of_decide_eq_true hl
  exact decide_eq_true (show (150 : Int) * r ≤ 100 * h by omega)

theorem e_survives_d_exemption (h r : Cents) :
    reportingInterval false h r .e = some 12 := by
  simp [reportingInterval, baseInterval]

/-- Source: DL 109-H/2021 [anexo] art. 108 n.º 3 (vigor 1900-01-01). «Periodicidade superior», reading 1: a longer
interval than the n.º 2 one. -/
def cmvmIntervalValidLonger (i : Item) (p : Nat) : Bool := decide (baseInterval i < p)

/-- Reading 2 of n.º 3: a higher frequency, i.e. a shorter interval. -/
def cmvmIntervalValidMoreFrequent (i : Item) (p : Nat) : Bool := decide (0 < p ∧ p < baseInterval i)

theorem periodicity_readings_disjoint (i : Item) (p : Nat) :
    ¬ (cmvmIntervalValidLonger i p = true ∧ cmvmIntervalValidMoreFrequent i p = true) := by
  intro ⟨h1, h2⟩
  have h3 : baseInterval i < p := of_decide_eq_true h1
  have h4 : 0 < p ∧ p < baseInterval i := of_decide_eq_true h2
  omega

/-! ## Art. 111 — mergers, demergers, transformations -/

inductive Operation where
  | merger | demerger | transformation
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 111 n.º 1 (vigor 1900-01-01). Every merger, demerger or transformation
involving an investment firm needs prior CMVM authorisation. -/
def needsAuthorisation (_op : Operation) (involvesInvestmentFirm : Bool) : Bool := involvesInvestmentFirm

/-- Source: DL 109-H/2021 [anexo] art. 111 n.º 2 (vigor 1900-01-01). The CMVM decides within 60 days of receipt
of the complete file. -/
def authorisationDeadline (completeFileReceipt : Nat) : Nat := completeFileReceipt + 60

/-! ## Art. 118 — supervisory powers -/

/-- Source: DL 109-H/2021 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Early measures are required on a breach, or
on a breach likely (from indicators obtained by the CMVM) within the next 12 months. -/
def earlyMeasuresRequired (breach : Bool) (predictedBreachInNat : Option Nat) (basedOnIndicators : Bool) : Bool :=
  breach ||
  match predictedBreachInNat with
  | some m => basedOnIndicators && decide (m ≤ 12)
  | none => false

theorem beyond_12_months_no_trigger (m : Nat) (b : Bool) (h : 12 < m) :
    earlyMeasuresRequired false (some m) b = false := by
  simp [earlyMeasuresRequired]; omega

/-- Source: DL 109-H/2021 [anexo] art. 118 n.º 2 c) (vigor 1900-01-01). The deadline set for presenting the
restoration plan is at most one year (12 months). -/
def planDeadlineValid (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: DL 109-H/2021 [anexo] art. 118 n.º 4 (vigor 1900-01-01). Additional information is redundant if it, or
substantially identical information, was already communicated to the CMVM or can be produced by it. -/
def redundant (alreadyCommunicated producibleByCmvm : Bool) : Bool := alreadyCommunicated || producibleByCmvm

/-- Source: DL 109-H/2021 [anexo] art. 118 n.º 3 (vigor 1900-01-01). Additional or more frequent reporting under
n.º 2 j) only if not redundant and a) an n.º 1 trigger holds, b) the CMVM considers it necessary, or c) it is needed
for the supervisory review. -/
def additionalReportingAllowed (alreadyCommunicated producibleByCmvm trigger cmvmNecessary neededForReview : Bool) :
    Bool :=
  !redundant alreadyCommunicated producibleByCmvm && (trigger || cmvmNecessary || neededForReview)

theorem redundant_never_allowed (p t b c : Bool) :
    additionalReportingAllowed true p t b c = false ∧ additionalReportingAllowed false true t b c = false := by
  simp [additionalReportingAllowed, redundant]

theorem gate_collapses_on_b (a p t c : Bool) :
    additionalReportingAllowed a p t true c = !redundant a p := by
  cases a <;> cases p <;> cases t <;> cases c <;> rfl

/-- Source: DL 109-H/2021 [anexo] art. 118 n.º 5 (vigor 1900-01-01). More frequent risk/own-funds publication may
be required of firms that are not small and non-interconnected, and of small and non-interconnected firms issuing
additional tier 1 instruments. -/
def mayRequireMoreFrequentPublication (smallNonInterconnected issuesAT1 : Bool) : Bool :=
  !smallNonInterconnected || issuesAT1

theorem small_without_at1_exempt : mayRequireMoreFrequentPublication true false = false := rfl

end Law.Acts.DL_109_H_2021.P021
