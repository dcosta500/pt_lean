import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 38/2019 (PNRegadios support, BEI/CEB financing), selected articles

## Articles formalized
* 2 (definições): i) reference electricity cost (90 / 94 €/MWh, 5 % real discount, 20 years); j) completion date
  (physical and financial: the later); k) start date (physical or financial, whichever first, else the oldest
  invoice); n) «grandes barragens» (≥ 15 m, or 5–15 m and > 3 million m³).
* 4: support up to 100 % of eligible investment.
* 7: n.º 1 d) tax/contributory status checked at every payment request, e) no lease or sale for five years after the
  final payment, i) water meter by physical completion, s) document retention (5 years or a longer legal period);
  n.º 2 effective water saving ≥ 50 % of the potential saving of art. 8 n.º 4 a), verified within five years.
* 8: eligibility of operations (n.º 1 conditions, n.º 2 water-body and impact conditions, n.º 3 exemption by prior
  decrease of irrigable area, n.º 4 alternatives, n.º 5 exclusion of maintenance-only operations).
* 12: routing by cost (< 25 M€ UEP, 25–50 M€ prior BEI/CEB approval, > 50 M€ prior BEI/CEB evaluation), 90
  business-day decision period suspended by expert opinions (≤ 20 business days), non-approval for missing
  documents, homologation.
* 14: 30 business days to submit the acceptance term, caducidade unless justified motive accepted by IFAP.
* 15: 36 months to execute from the submission of the acceptance term, extendable by the UEP.
* 16: advance ≤ min(20 % of approved public expense, 5 M€) against a 100 % guarantee; advance against invoice as an
  exclusive alternative, regularised within 60 days, else repayment within 30 business days with interest from
  payment; last payment request within 90 days of completion (extendable) and, in the closing year, six months
  before closure.
* 18: management costs at a flat 0,6 % of contracted expense, determined quarterly.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Rate`, 100 % = 100000). Divisions floor (rounding not
  stated).
* Days are `Date.toDays` numbers. Business-day periods ("dias úteis", 12 n.º 3/5, 14 n.º 2, 16 n.º 7) use
  `Law.Prazos.addC` over a calendar `Law.Prazos.Cal` (start day excluded). Periods "dias" without "úteis"
  (16 n.º 6 and 8) are counted by an abstract `Counter`, so both the continuous and a business-day reading fit.
  Months/years use `Law.Prazos.addMonths`; "seis meses antes" (16 n.º 10) uses a local `subMonths`, clamped to the
  end of the month.
* 2 n): "entre 5 e 15 metros": the lower bound is read inclusive (`bigDam`); the strict reading differs only at
  exactly 5 m (`bigDam_readings_differ_only_at_5m`). The upper bound is irrelevant because ≥ 15 m is case (i).
* 8 n.º 4: "a operação é elegível desde que, alternativamente": reading A (`eligibleA`) only replaces condition 2 a)
  and still requires 2 b) (no significant negative impact); reading B (`eligibleB`) lets n.º 4 replace all of n.º 2.
  `art8_readings_differ` gives the exact cases. Reading A is the default (`eligible`).
* 8 n.º 3: an operation with no net increase of irrigable area is always exempt from n.º 2
  (`art8_no_increase_exempt`), since a decrease ≥ 0 always holds.
* 12 n.º 6–8: "entre 25 e 50 milhões" read inclusive (`route`): then every cost has exactly one route. The
  exclusive reading leaves exactly 25 M€ and 50 M€ with no route (`route_exclusive_gaps`). Note: 25–50 M€ needs prior
  BEI/CEB approval, > 50 M€ only prior evaluation; n.º 5 also only sends the n.º 7 cases for BEI/CEB approval.
* 12 n.º 3: a single suspension (opinion period capped at 20 business days) is modelled.
* 14 n.º 2: the start of the 30 business days is not stated; it is a parameter (e.g. notification of the decision).
* 16 n.º 7: the 30 business days are read as running from the end of the 60-day regularisation period.
* 16 n.º 9: the IFAP extension applies to the n.º 8 period only; the n.º 10 closing-year limit is not extendable
  by it (read literally); both n.º 8 and n.º 10 apply in the closing year (the earlier date governs).
* Judgment facts ("devidamente justificados", "motivo justificado", approvals, impact analyses) are `Bool` inputs.

## Findings
None.

## Left out / notes
* Art. 2 definitions without a decidable content (a–h, l, m, o–u) are only used as vocabulary.
* Art. 7 n.º 1 a)–c), f)–h), j)–r), t): qualitative obligations (only listed as Bool inputs where relevant).
* Art. 8 n.º 1 refers to the objectives of art. 3 (outside the batch): an input.
* Art. 15 n.º 1–2, 16 n.º 1–3: procedural and remission provisions (form of submission, means of payment are a
  `Bool` acceptance check).
* Art. 18 n.º 1 a)–k): list of eligible management costs, not computed.
-/

namespace Law.Acts.Portaria_38_2019.P007

open Law Law.Prazos

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-! ## Article 2 -/

/-- Electricity source for the BEI reference cost. -/
inductive ElecKind | solarWind | guaranteedPower
  deriving DecidableEq, Repr

/-- Source: Portaria 38/2019 [decreto] art. 2 i) (vigor 1900-01-01). BEI reference cost of electricity, euros per
MWh: 90 for solar and wind, 94 for guaranteed power. -/
def refElecCost : ElecKind → Nat
  | .solarWind => 90
  | .guaranteedPower => 94

/-- Source: Portaria 38/2019 [decreto] art. 2 i) (vigor 1900-01-01). Assumptions of the reference cost: real discount
rate 5 % (milli-percent) and useful life 20 years, base-load operation. -/
def refDiscountRate : Rate := 5000
/-- Source: Portaria 38/2019 [decreto] art. 2 i) (vigor 1900-01-01). Useful life (years) of the reference cost. -/
def refLifeYears : Nat := 20

/-- Source: Portaria 38/2019 [decreto] art. 2 j) (vigor 1900-01-01). Completion date, unless a specific rule says
otherwise: the physical and financial completion, i.e. the later of the two (day numbers). -/
def completionDay (physical financial : Nat) : Nat := max physical financial

/-- Source: Portaria 38/2019 [decreto] art. 2 k) (vigor 1900-01-01). Start date, unless a specific rule says
otherwise: the earlier of the physical or financial start; if neither can be established, the oldest invoice. -/
def startDay (physical financial : Option Nat) (oldestInvoice : Nat) : Nat :=
  match physical, financial with
  | some p, some f => min p f
  | some p, none => p
  | none, some f => f
  | none, none => oldestInvoice

/-- Source: Portaria 38/2019 [decreto] art. 2 n) (vigor 1900-01-01). «Grande barragem»: height ≥ 15 m above the
foundation, or between 5 and 15 m with storage capacity > 3 million m³ (height in cm, capacity in m³; "entre"
inclusive). -/
def bigDam (heightCm capacityM3 : Nat) : Bool :=
  decide (1500 ≤ heightCm) || (decide (500 ≤ heightCm) && decide (heightCm ≤ 1500) && decide (3000000 < capacityM3))

/-- Art. 2 n) with "entre 5 e 15" read strictly. -/
def bigDamStrict (heightCm capacityM3 : Nat) : Bool :=
  decide (1500 ≤ heightCm) || (decide (500 < heightCm) && decide (heightCm < 1500) && decide (3000000 < capacityM3))

theorem bigDam_readings_differ_only_at_5m (h c : Nat) :
    bigDam h c ≠ bigDamStrict h c ↔ (h = 500 ∧ 3000000 < c) := by
  unfold bigDam bigDamStrict
  by_cases h1 : 1500 ≤ h <;> by_cases h2 : 500 ≤ h <;> by_cases h3 : 500 < h <;> by_cases h4 : h < 1500 <;>
    by_cases h5 : 3000000 < c <;> simp [h1, h2, h3, h4, h5] <;> omega

/-- The start date never falls after the completion date when the physical/financial starts precede the
respective completions. -/
theorem start_le_completion (ps fs pc fc inv : Nat) (h1 : ps ≤ pc) (h2 : fs ≤ fc) :
    startDay (some ps) (some fs) inv ≤ completionDay pc fc := by
  simp [startDay, completionDay]; omega

/-! ## Article 4 -/

/-- Source: Portaria 38/2019 [decreto] art. 4 (vigor 1900-01-01). Support may reach 100 % of the eligible
investment: a support amount is admissible iff 0 ≤ support ≤ eligible. -/
def supportOk (support eligible : Cents) : Bool := decide (0 ≤ support) && decide (support ≤ eligible)

/-! ## Article 7 -/

/-- Source: Portaria 38/2019 [decreto] art. 7 n.º 1 e) (vigor 1900-01-01). Co-financed equipment and installations
may not be leased or sold during five years from the final payment: a disposal on `d` is allowed iff `d` is on or
after the end of that period. -/
def disposalAllowed (finalPayment d : Date) : Bool := decide (addMonths finalPayment 60 ≤ d)

/-- Source: Portaria 38/2019 [decreto] art. 7 n.º 1 s) (vigor 1900-01-01). Documents are kept for five years from
the final payment, or for the period of national or State-aid law if longer (`otherEnd`). -/
def retentionEnd (finalPayment : Date) (otherEnd : Option Date) : Date :=
  let base := addMonths finalPayment 60
  match otherEnd with
  | some e => if base < e then e else base
  | none => base

/-- Source: Portaria 38/2019 [decreto] art. 7 n.º 1 d) (vigor 1900-01-01). At each payment request the tax and
social-security status must be regular. -/
def paymentRequestCompliant (taxRegular ssRegular : Bool) : Bool := taxRegular && ssRegular

/-- Source: Portaria 38/2019 [decreto] art. 7 n.º 1 i) (vigor 1900-01-01). Water meter installed by physical
completion (day numbers), or already installed. -/
def meterOk (alreadyInstalled : Bool) (meterDay : Option Nat) (physicalCompletion : Nat) : Bool :=
  alreadyInstalled || match meterDay with
    | some d => decide (d ≤ physicalCompletion)
    | none => false

/-- Source: Portaria 38/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). For operations under art. 8 n.º 4 a), the
effective reduction of water consumption (milli-percent of the baseline), verified within five years of physical
completion, must be at least 50 % of the potential saving. -/
def savingOk (potential effective : Rate) (verifiedWithin5y : Bool) : Bool :=
  verifiedWithin5y && decide (2 * effective ≥ potential)

/-- Art. 7 n.º 2 with art. 8 n.º 4 a) (potential ≥ 5 %): the effective saving is at least 2,5 % of consumption. -/
theorem saving_floor (p e : Rate) (hp : p ≥ 5000) (h : savingOk p e true = true) : e ≥ 2500 := by
  simp [savingOk] at h; unfold Rate at *; omega

/-! ## Article 8 -/

/-- Facts relevant to art. 8 eligibility. Areas in m². -/
structure Op where
  /-- n.º 1 proémio: fits the objectives of art. 3 (outside the batch). -/
  objectives : Bool
  /-- n.º 1 a): investment plan with the required content, respecting environmental law. -/
  planContent : Bool
  /-- whether the candidacy is presented by the DGADR -/
  byDGADR : Bool
  /-- plan approved by the Autoridade Nacional do Regadio -/
  approvedByANR : Bool
  /-- plan approved by the member of Government for agriculture -/
  approvedByMinister : Bool
  /-- n.º 1 b): licensing of water use and other legal provisions -/
  licensing : Bool
  /-- n.º 1 c): PGRH notified to the Commission for the whole area -/
  pgrh : Bool
  /-- n.º 1 d): water meter in the investment (art. 7 n.º 1 i) allows installation by physical completion) -/
  meter : Bool
  /-- n.º 2 a): quantitative status of the water body: `some true` = below «Bom», `some false` = not below,
  `none` = not classified -/
  belowGood : Option Bool
  /-- n.º 2 b): no significant negative environmental impact -/
  noSigImpact : Bool
  /-- n.º 3: decrease of irrigable area in the 5 years before plan approval, verified by the competent entity -/
  areaDecrease5y : Nat
  /-- n.º 3: net increase of irrigable area resulting from the operation -/
  netIncrease : Nat
  /-- n.º 4 a): investment in an existing scheme directly related to the new irrigated area -/
  existingScheme : Bool
  /-- n.º 4 a): potential water saving (ex ante), milli-percent -/
  potentialSaving : Rate
  /-- n.º 4 b): new area supplied from an existing reservoir; its approval date -/
  reservoirApproval : Option Date
  /-- n.º 4 b) i), ii), iii) -/
  reservoirI : Bool
  reservoirII : Bool
  reservoirIII : Bool
  /-- n.º 5: exclusively maintenance of existing infrastructure -/
  maintenanceOnly : Bool

/-- Source: Portaria 38/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). General conditions a)–d); the plan is
approved by the Autoridade Nacional do Regadio or, for DGADR candidacies, by the member of Government. -/
def n1 (o : Op) : Bool :=
  o.objectives && o.planContent && (if o.byDGADR then o.approvedByMinister else o.approvedByANR) &&
    o.licensing && o.pgrh && o.meter

/-- Source: Portaria 38/2019 [decreto] art. 8 n.º 3 (vigor 1900-01-01). n.º 2 does not apply when the decrease of
irrigable area in the previous five years is ≥ the net increase from the operation. -/
def n3Exempt (o : Op) : Bool := decide (o.netIncrease ≤ o.areaDecrease5y)

/-- Source: Portaria 38/2019 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). The water body is classified and not below
«Bom» for quantitative reasons. -/
def n2a (o : Op) : Bool := o.belowGood == some false

/-- Source: Portaria 38/2019 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Alternatives when 2 a) fails or the water
body is not classified: a) existing scheme with potential saving ≥ 5 %; b) existing reservoir approved before
31 October 2013 with conditions i)–iii). -/
def n4 (o : Op) : Bool :=
  (o.existingScheme && decide (o.potentialSaving ≥ 5000)) ||
  (match o.reservoirApproval with
    | some d => decide (d < (⟨2013, 10, 31⟩ : Date))
    | none => false) && o.reservoirI && o.reservoirII && o.reservoirIII

/-- Source: Portaria 38/2019 [decreto] art. 8 n.º 1, 2, 3, 4, 5 (vigor 1900-01-01). Eligibility, reading A: n.º 4
replaces only condition 2 a); 2 b) is still required unless n.º 3 exempts; maintenance-only operations excluded. -/
def eligibleA (o : Op) : Bool :=
  n1 o && !o.maintenanceOnly && (n3Exempt o || ((n2a o || n4 o) && o.noSigImpact))

/-- Art. 8, reading B: when 2 a) fails, n.º 4 makes the operation eligible without 2 b). -/
def eligibleB (o : Op) : Bool :=
  n1 o && !o.maintenanceOnly && (n3Exempt o || (n2a o && o.noSigImpact) || (!n2a o && n4 o))

/-- Default reading. -/
def eligible := eligibleA

/-- The readings differ exactly for operations meeting n.º 1, not maintenance-only, not exempt by n.º 3, failing
2 a), satisfying an n.º 4 alternative and having a significant negative impact (B admits, A refuses). -/
theorem art8_readings_differ (o : Op) :
    eligibleA o ≠ eligibleB o ↔
      (n1 o = true ∧ o.maintenanceOnly = false ∧ n3Exempt o = false ∧ n2a o = false ∧ n4 o = true ∧
        o.noSigImpact = false) := by
  unfold eligibleA eligibleB
  generalize n1 o = a; generalize o.maintenanceOnly = b; generalize n3Exempt o = c
  generalize n2a o = d; generalize n4 o = e; generalize o.noSigImpact = f
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> simp

theorem art8_A_implies_B (o : Op) (h : eligibleA o = true) : eligibleB o = true := by
  unfold eligibleA eligibleB at *
  revert h
  generalize n1 o = a; generalize o.maintenanceOnly = b; generalize n3Exempt o = c
  generalize n2a o = d; generalize n4 o = e; generalize o.noSigImpact = f
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> simp

/-- n.º 3: an operation that adds no irrigable area is always exempt from n.º 2 (and hence from n.º 4). -/
theorem art8_no_increase_exempt (o : Op) (h : o.netIncrease = 0) :
    eligibleA o = (n1 o && !o.maintenanceOnly) := by
  simp [eligibleA, n3Exempt, h]

/-- n.º 5 overrides everything. -/
theorem art8_maintenance_never (o : Op) (h : o.maintenanceOnly = true) : eligibleA o = false ∧ eligibleB o = false := by
  simp [eligibleA, eligibleB, h]

/-! ## Article 12 -/

/-- 1 M€ in cents. -/
def million : Cents := 100000000

inductive Route | uep | bankApproval | bankEvaluation
  deriving DecidableEq, Repr

/-- Source: Portaria 38/2019 [decreto] art. 12 n.º 6, 7, 8 (vigor 1900-01-01). Routing by cost: < 25 M€ approved by
the UEP and contracted (ex post BEI/CEB evaluation); 25–50 M€ ("entre", inclusive) prior BEI/CEB approval; > 50 M€
prior BEI/CEB evaluation. -/
def route (cost : Cents) : Route :=
  if cost < 25 * million then .uep
  else if cost ≤ 50 * million then .bankApproval
  else .bankEvaluation

/-- Art. 12 n.º 6–8 with "entre 25 e 50" read strictly: `none` = no route. -/
def routeStrict (cost : Cents) : Option Route :=
  if cost < 25 * million then some .uep
  else if 25 * million < cost ∧ cost < 50 * million then some .bankApproval
  else if 50 * million < cost then some .bankEvaluation
  else none

theorem route_exclusive_gaps (c : Cents) :
    routeStrict c = none ↔ (c = 25 * million ∨ c = 50 * million) := by
  unfold routeStrict million; unfold Cents at *
  repeat' split
  all_goals simp_all <;> omega

theorem route_agrees_off_gaps (c : Cents) (h : c ≠ 25 * million ∧ c ≠ 50 * million) :
    routeStrict c = some (route c) := by
  unfold routeStrict route million at *; unfold Cents at *
  repeat' split
  all_goals simp_all <;> omega

/-- Source: Portaria 38/2019 [decreto] art. 12 n.º 3 and 5 (vigor 1900-01-01). Decision deadline: 90 business days
from the closing date for candidacies, suspended while an expert opinion is pending (at most 20 business days). -/
def decisionDeadline (C : Cal) (closingDay opinionDays : Nat) : Nat :=
  addC C.biz closingDay (90 + min opinionDays 20)

theorem decision_deadline_bounds (C : Cal) (s k : Nat) :
    addC C.biz s 90 ≤ decisionDeadline C s k ∧ decisionDeadline C s k ≤ addC C.biz s 110 := by
  unfold decisionDeadline
  exact ⟨addC_mono_k _ _ (by omega), addC_mono_k _ _ (by omega)⟩

/-- Source: Portaria 38/2019 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents, or
no reply, is a ground for non-approval. -/
def mayRefuseForDocs (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 38/2019 [decreto] art. 12 n.º 1 and 9 (vigor 1900-01-01). An approval is effective only if the
eligibility criteria are met and the decision is homologated by the member of Government. -/
def approvalEffective (eligibleOp eligibleBeneficiary uepApproves homologated : Bool) : Bool :=
  eligibleOp && eligibleBeneficiary && uepApproves && homologated

/-! ## Article 14 -/

/-- Source: Portaria 38/2019 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term
is not submitted within 30 business days (from `start`), unless a justified motive not imputable to the
beneficiary is accepted by IFAP. `submitted = none`: never submitted. -/
def approvalLapses (C : Cal) (start : Nat) (submitted : Option Nat)
    (justified notImputable acceptedByIFAP : Bool) : Bool :=
  let late := match submitted with
    | some d => decide (addC C.biz start 30 < d)
    | none => true
  late && !(justified && notImputable && acceptedByIFAP)

/-! ## Article 15 -/

/-- Source: Portaria 38/2019 [decreto] art. 15 n.º 3 and 4 (vigor 1900-01-01). Execution and completion within 36
months of submitting the acceptance term, or by the date of an extension authorised by the UEP in justified cases. -/
def executionDeadline (acceptance : Date) (extension : Option Date) : Date :=
  match extension with
  | some e => if addMonths acceptance 36 < e then e else addMonths acceptance 36
  | none => addMonths acceptance 36

/-! ## Article 16 -/

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Maximum advance: 20 % of the approved public
expense, capped at 5 M€. -/
def maxAdvance (approvedPublic : Cents) : Cents := min (approvedPublic * 20000 / full) (5 * million)

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). An advance request is admissible iff within
the maximum and covered by a guarantee in favour of IFAP of 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 < advance) && decide (advance ≤ maxAdvance approvedPublic) && decide (guarantee ≥ advance)

/-- The 5 M€ cap binds exactly from 25 M€ of approved public expense. -/
theorem advance_cap_binds (x : Cents) (h : x ≥ 0) :
    maxAdvance x = 5 * million ↔ x ≥ 25 * million := by
  unfold maxAdvance full million; unfold Cents at *; constructor
  · intro h'; rw [Int.min_def] at h'; split at h' <;> omega
  · intro h'; rw [Int.min_def]; split <;> omega

/-- Advance mode chosen by the beneficiary (art. 16 n.º 4–5). -/
inductive AdvanceMode | none | advance | againstInvoice
  deriving DecidableEq, Repr

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Advance against invoice is an alternative
to the n.º 4 advance, on the beneficiary's express option, for eligible expenses invoiced but not paid. -/
def againstInvoiceOk (mode : AdvanceMode) (invoiced paid eligibleExp : Bool) : Bool :=
  mode == .againstInvoice && invoiced && !paid && eligibleExp

/-- A day counter: `count s k` is the day on which a period of `k` days from `s` ends. -/
abbrev Counter := Nat → Nat → Nat

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 6 and 7 (vigor 1900-01-01). An advance against invoice received on
`received` must be regularised within 60 days; otherwise the amount is repaid within 30 business days (read from
the end of the 60 days). Returns the repayment deadline, `none` if regularised in time. -/
def repaymentDeadline (cnt : Counter) (C : Cal) (received : Nat) (regularised : Option Nat) : Option Nat :=
  let reg := cnt received 60
  match regularised with
  | some d => if d ≤ reg then none else some (addC C.biz reg 30)
  | none => some (addC C.biz reg 30)

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Late-payment interest runs from the date of
the payment of the advance to the repayment date: number of interest days. -/
def interestDays (paymentDay repaymentDay : Nat) : Nat := repaymentDay - paymentDay

/-- Six months before a date, clamped to the end of the month. -/
def subMonths6 (t : Date) : Date :=
  if t.m > 6 then ⟨t.y, t.m - 6, min t.d (Date.daysInMonth t.y (t.m - 6))⟩
  else ⟨t.y - 1, t.m + 6, min t.d (Date.daysInMonth (t.y - 1) (t.m + 6))⟩

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 8, 9 and 10 (vigor 1900-01-01). Last payment request deadline
(day number): 90 days from completion (or an IFAP-authorised extension, n.º 9); in the year of closure of
PNRegadios, also no later than six months before the closure date (n.º 10). Late submission: rejection. -/
def lastRequestDeadline (cnt : Counter) (completion : Nat) (extension : Option Nat) (closure : Option Date) : Nat :=
  let base := match extension with
    | some e => max e (cnt completion 90)
    | none => cnt completion 90
  match closure with
  | some c => min base (subMonths6 c).toDays
  | none => base

theorem last_request_closing_cap (cnt : Counter) (k : Nat) (e : Option Nat) (c : Date) :
    lastRequestDeadline cnt k e (some c) ≤ (subMonths6 c).toDays := by
  simp [lastRequestDeadline]; omega

/-- In the closing year an IFAP extension (n.º 9) cannot push the deadline past the n.º 10 limit. -/
theorem extension_no_effect_past_closing (cnt : Counter) (k e : Nat) (c : Date) :
    lastRequestDeadline cnt k (some e) (some c) ≤ (subMonths6 c).toDays :=
  last_request_closing_cap cnt k (some e) c

/-- Source: Portaria 38/2019 [decreto] art. 16 n.º 8 (vigor 1900-01-01). The last payment request is rejected iff
submitted after the deadline. -/
def lastRequestRejected (cnt : Counter) (completion : Nat) (extension : Option Nat) (closure : Option Date)
    (submitted : Nat) : Bool :=
  decide (lastRequestDeadline cnt completion extension closure < submitted)

/-! ## Article 18 -/

/-- Source: Portaria 38/2019 [decreto] art. 18 n.º 1 and 2 (vigor 1900-01-01). Management costs are financed at a
flat 0,6 % of the expense contracted in each quarter (floor to the cent). -/
def quarterFee (contracted : Cents) : Cents := contracted * 600 / full

/-- Quarterly determination never yields more than a single annual computation, and at most 3 cents less. -/
theorem quarterly_vs_annual (a b c d : Cents) :
    quarterFee a + quarterFee b + quarterFee c + quarterFee d ≤ quarterFee (a + b + c + d) ∧
    quarterFee (a + b + c + d) ≤ quarterFee a + quarterFee b + quarterFee c + quarterFee d + 3 := by
  unfold quarterFee full; unfold Cents at *; constructor <;> omega

end Law.Acts.Portaria_38_2019.P007
