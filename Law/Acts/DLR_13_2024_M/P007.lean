import Law.Common

/-!
# DLR 13/2024/M, batch 007: IMT, IP-RAM — fiscal único, careers, supplements, cooperation, succession, fusion

## Articles formalized
* art. 8 (fiscal único): five-year mandate renewable once, the appointment pool (CMVM auditors first, ROC only when
  that is not adequate), holdover after the mandate ends.
* art. 18 (carreira inspetiva): n.º 3 entry condition (six-month training course), n.º 4 the extinguishing
  inspetor-adjunto career.
* art. 19 (suplementos remuneratórios): n.º 1 entitlement (amount by portaria), n.º 2 the 20 % monthly supplement,
  12 times a year.
* art. 23 (dever de cooperação): n.º 2 who may be asked and the 30-day ceiling for the reply.
* art. 24 (sucessão): n.º 6 a) and b) the filing deadlines for reimbursement claims, n.º 8 the 10-day payment period.
* art. 25 (fusão e transição): n.º 3 the process window (entry into force to 2026-12-31), n.º 9 the report date
  (2026-10-31), n.º 10 the 45-day ceiling on retroactive effect of the despacho.
* art. 26 (transição de pessoal): n.º 4 and 5 the option for a public-employment bond, n.º 7 the repositioning floor,
  n.º 9 the 120-day transfer of processes.
* art. 29 (norma transitória): n.º 1 the 60-day period for the statutes.

## Modelling choices and readings
* Entry into force of the diploma (art. 33): 2025-01-01, defined locally (`entryIntoForce`).
* Periods in days are calendar days counted from the day after the trigger (`Date.addDays trigger n` is the last day).
* Art. 8: the mandate is counted in years; `renewals` is how many times it was renewed (at most one). Whether the
  CMVM auditors are "adequado" is the input `cmvmAdequate`.
* Art. 19 n.º 2: "e ou" is read as inclusive or (permanent availability, prevention regime, or both). Rate is in
  milli-percent (20 % = 20000); amounts in `Int` units of 10⁻⁵ cent via `scaled`, so exact.
* Art. 24 n.º 6 a): the date of entry into force of "o diploma que alterou o presente artigo" is not in the batch
  text; it is the parameter `amendmentInForce`. n.º 6 b): the transition date fixed in the despacho of art. 25 n.º 6
  is an optional parameter.
* Art. 26 n.º 7: the position obtained under art. 104 n.º 2 of Lei 12-A/2008 (not in the batch) is an input; the rule
  formalized is the floor at the 1.ª posição.

## Findings
* `deadline_can_lapse_before_despacho`: depends on the reading. Art. 24 n.º 6 b) caps the monthly
  filing deadline at the «data fixada no despacho previsto no n.º 6 do artigo 25.º para a
  transição», while art. 25 n.º 10 lets that despacho «reportar a sua eficácia a momento anterior ao
  da sua emissão», by at most 45 days. No rule says whether the two dates are the same.
  - The transition date fixed in the despacho is its retroactive effective date: the filing deadline
    for charges of the month before can expire before the despacho that fixes it exists.
  - The despacho fixes a transition date of its own, not earlier than its issue, and the retroactive
    effect only serves «salvaguardar a atualidade da informação financeira» (art. 25 n.º 10): the
    deadline does not expire before the despacho exists. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 8 n.º 2 says renewal is "nos termos estabelecidos no n.º 4", but renewal is regulated in n.º 3 (n.º 4 is the
  holdover). Cross-reference slip; the renewal rule itself is unaffected.
* Art. 8 n.º 4 sets no limit on the holdover; the total time in office is therefore not bounded by the 10 years.
* Art. 24 n.º 6 a) ("até à data") and b) ("a partir da data") both include the day of entry into force of the amending
  diploma; harmless overlap.
* Art. 26 n.º 9 and art. 29 n.º 1 are periods counted from 2025-01-01 that ended before the 2026-07-31 version.

## Left out
Art. 8 n.º 1, 5, 6; art. 18 n.º 1, 2; art. 23 n.º 1; art. 24 n.º 1 to 5 and 7; art. 25 n.º 1, 2, 4 to 8; art. 26
n.º 1 to 3, 6, 8; art. 29 n.º 2: competences, succession and references with no decidable condition.
-/

namespace Law.Acts.DLR_13_2024_M.P007

open Law

/-- Source: DLR 13/2024/M [corpo] art. 33 (vigor 1900-01-01). The diploma enters into force on 1 January 2025. -/
def entryIntoForce : Date := ⟨2025, 1, 1⟩

/-! ## Art. 8 — fiscal único -/

/-- Source: DLR 13/2024/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Length of one mandate, in years. -/
def mandateYears : Nat := 5

/-- Source: DLR 13/2024/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). A renewal is allowed only if none happened yet. -/
def mayRenew (renewals : Nat) : Bool := renewals == 0

/-- Source: DLR 13/2024/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Years in office by mandate, with at most one
renewal (holdover of n.º 4 excluded). -/
def mandateTenure (renewals : Nat) : Nat := mandateYears * (1 + min renewals 1)

/-- Candidate kinds for fiscal único. -/
inductive Candidate
  | cmvmAuditor
  | roc
  | rocFirm
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/M [corpo] art. 8 n.º 3 (vigor 1900-01-01). Eligibility: a CMVM-registered auditor; a ROC or
ROC firm on the Ordem's list only when choosing among CMVM auditors "não se mostrar adequado". -/
def eligible (c : Candidate) (cmvmAdequate : Bool) : Bool :=
  match c with
  | .cmvmAuditor => true
  | .roc | .rocFirm => !cmvmAdequate
  | .other => false

/-- Source: DLR 13/2024/M [corpo] art. 8 n.º 4 (vigor 1900-01-01). After the mandate ends, the fiscal único stays in
office until replaced or until the members of the Government declare the end of functions. -/
def inOffice (mandateRunning substituted cessationDeclared : Bool) : Bool :=
  mandateRunning || (!substituted && !cessationDeclared)

theorem tenure_at_most_ten (r : Nat) : mandateTenure r ≤ 10 := by
  unfold mandateTenure mandateYears; omega

theorem roc_only_as_fallback (c : Candidate) (h : c ≠ .cmvmAuditor) : eligible c true = false := by
  cases c <;> simp_all [eligible]

/-- The holdover is unbounded: with no substitution and no declaration, the fiscal único stays in office. -/
theorem holdover_unbounded : inOffice false false false = true := rfl

/-! ## Art. 18 — carreira inspetiva -/

/-- Source: DLR 13/2024/M [corpo] art. 18 n.º 3 (vigor 2025-08-02). Entry requires passing a specific training
course of six months (approved by joint portaria). -/
def courseMonths : Nat := 6

/-- Source: DLR 13/2024/M [corpo] art. 18 n.º 3 (vigor 2025-08-02). Entry into the inspection career. -/
def mayEnterInspection (passedCourse : Bool) (courseLengthMonths : Nat) : Bool :=
  passedCourse && courseLengthMonths == courseMonths

/-- Source: DLR 13/2024/M [corpo] art. 18 n.º 4 (vigor 2025-08-02). The inspetor-adjunto career subsists while it has
workers; posts are extinguished as they fall vacant. -/
def adjuntoCareerSubsists (workersInCareer : Nat) : Bool := workersInCareer > 0

/-! ## Art. 19 — suplementos remuneratórios -/

/-- Source: DLR 13/2024/M [corpo] art. 19 n.º 1 (vigor 2026-07-31). Workers (including middle managers) actually
processing coima files are entitled to a supplement; its amount comes from the portaria (`portariaAmount`). -/
def coimaSupplement (processingCoimas : Bool) (portariaAmount : Option Cents) : Option Cents :=
  if processingCoimas then portariaAmount else none

/-- Source: DLR 13/2024/M [corpo] art. 19 n.º 2 (vigor 2026-07-31). Supplement rate: 20 % of base pay (milli-percent). -/
def transportSupplementRate : Rate := 20000

/-- Source: DLR 13/2024/M [corpo] art. 19 n.º 2 (vigor 2026-07-31). Eligibility: assigned to operating the integrated
ticketing, SAE or the other technological systems, and required to be permanently available and/or on prevention. -/
def transportSupplementEligible (assignedToSystems permanentAvailability prevention : Bool) : Bool :=
  assignedToSystems && (permanentAvailability || prevention)

/-- Source: DLR 13/2024/M [corpo] art. 19 n.º 2 (vigor 2026-07-31). Monthly supplement in 10⁻⁵ cent. -/
def transportSupplementMonthly (base : Cents) (assigned avail prev : Bool) : Int :=
  if transportSupplementEligible assigned avail prev then scaled base transportSupplementRate else 0

/-- Source: DLR 13/2024/M [corpo] art. 19 n.º 2 (vigor 2026-07-31). Paid 12 times a year (no holiday/Christmas
months). -/
def transportSupplementAnnual (base : Cents) (assigned avail prev : Bool) : Int :=
  12 * transportSupplementMonthly base assigned avail prev

theorem annual_is_240pct (base : Cents) :
    transportSupplementAnnual base true true false = scaled base 240000 := by
  simp [transportSupplementAnnual, transportSupplementMonthly, transportSupplementEligible,
    transportSupplementRate, scaled]
  omega

theorem supplement_monotone (b₁ b₂ : Cents) (h : b₁ ≤ b₂) (a v p : Bool) :
    transportSupplementMonthly b₁ a v p ≤ transportSupplementMonthly b₂ a v p := by
  unfold transportSupplementMonthly scaled transportSupplementRate
  unfold Cents at *
  split <;> omega

/-! ## Art. 23 — dever de cooperação -/

/-- Entities the IMT, IP-RAM may ask under art. 23 n.º 2. -/
inductive Addressee
  | segurancaSocial
  | autoridadeTributaria
  | irn
  | inspectionCentre
  | otherEntity
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/M [corpo] art. 23 n.º 2 (vigor 2026-07-31). A request is covered when addressed to Social
Security, the Tax Authority, the IRN or a national vehicle-inspection centre, within the institute's attributions. -/
def requestCovered (a : Addressee) (withinAttributions : Bool) : Bool :=
  withinAttributions && a != .otherEntity

/-- Source: DLR 13/2024/M [corpo] art. 23 n.º 2 (vigor 2026-07-31). The reply may not take more than 30 days. -/
def replyDeadline (requested : Date) : Date := requested.addDays 30

/-- Source: DLR 13/2024/M [corpo] art. 23 n.º 2 (vigor 2026-07-31). Whether a reply on `replied` is on time. -/
def replyOnTime (requested replied : Date) : Bool := decide (replied ≤ replyDeadline requested)

/-! ## Art. 24 — reimbursement deadlines -/

/-- Source: DLR 13/2024/M [corpo] art. 24 n.º 6 a) (vigor 2026-07-31). Charges incurred up to the amending diploma's
entry into force: filed within 60 days of that date. -/
def pastChargesDeadline (amendmentInForce : Date) : Date := amendmentInForce.addDays 60

/-- Last day of the month after `(y, m)`. -/
def endOfNextMonth (y m : Nat) : Date :=
  if m ≥ 12 then ⟨y + 1, 1, Date.daysInMonth (y + 1) 1⟩
  else ⟨y, m + 1, Date.daysInMonth y (m + 1)⟩

/-- Source: DLR 13/2024/M [corpo] art. 24 n.º 6 b) (vigor 2026-07-31). Charges of month `(y, m)` incurred from the
amending diploma's entry into force: filed by the last day of the next month or, if earlier, by the transition date
fixed in the despacho of art. 25 n.º 6. -/
def monthlyChargesDeadline (y m : Nat) (transition : Option Date) : Date :=
  let e := endOfNextMonth y m
  match transition with
  | some t => if t < e then t else e
  | none => e

/-- Source: DLR 13/2024/M [corpo] art. 24 n.º 6 a) and b) (vigor 2026-07-31). Which regime a charge falls under:
`true` for a), `false` for b). Both include the day itself; the day is given to a). -/
def isPastCharge (incurred amendmentInForce : Date) : Bool := decide (incurred ≤ amendmentInForce)

/-- Source: DLR 13/2024/M [corpo] art. 24 n.º 8 (vigor 2026-07-31). Payment of the determined reimbursement within 10
days of publication of the joint despacho. -/
def paymentDeadline (despachoPublished : Date) : Date := despachoPublished.addDays 10

/-! ## Art. 25 — fusion and transition -/

/-- Source: DLR 13/2024/M [corpo] art. 25 n.º 3 (vigor 2026-07-31). The fusion process ends on 31 December 2026. -/
def fusionEnd : Date := ⟨2026, 12, 31⟩

/-- Source: DLR 13/2024/M [corpo] art. 25 n.º 3 and n.º 6 (vigor 2026-07-31). The fusion (and the TIIM transition) runs
from entry into force to 31 December 2026, both inclusive. -/
def withinFusionWindow (d : Date) : Bool := decide (entryIntoForce ≤ d) && decide (d ≤ fusionEnd)

/-- Source: DLR 13/2024/M [corpo] art. 25 n.º 9 (vigor 2026-07-31). The ROC report is to be delivered by 31 October 2026. -/
def reportDeadline : Date := ⟨2026, 10, 31⟩

/-- Source: DLR 13/2024/M [corpo] art. 25 n.º 10 (vigor 2026-07-31). Maximum retroactivity of the despacho, in days. -/
def maxRetroDays : Nat := 45

/-- Source: DLR 13/2024/M [corpo] art. 25 n.º 10 (vigor 2026-07-31). The despacho issued on `issued` may take effect at
`effective` if that is not before `issued` minus 45 days (later dates are not retroactive and are allowed). -/
def retroAllowed (issued effective : Date) : Bool :=
  decide (issued.toDays ≤ effective.toDays + maxRetroDays)

/-- Finding that depends on the reading: if the transition date is the retroactive effective date of
the despacho, a despacho issued 2026-12-31 that takes effect 45 days earlier, on 2026-11-16, makes
2026-11-16 the filing deadline for October 2026 charges under art. 24 n.º 6 b), already past when
the despacho is issued. If it fixes a transition date not earlier than its issue, there is no
defect. -/
theorem deadline_can_lapse_before_despacho :
    let issued : Date := ⟨2026, 12, 31⟩
    let transition : Date := ⟨2026, 11, 16⟩
    retroAllowed issued transition = true ∧
    withinFusionWindow issued = true ∧
    monthlyChargesDeadline 2026 10 (some transition) = transition ∧
    transition < issued := by
  decide +kernel

/-- The report date leaves room before the end of the window. -/
theorem report_before_fusion_end : reportDeadline < fusionEnd := by decide

/-! ## Art. 26 — staff transition -/

/-- Source: DLR 13/2024/M [corpo] art. 26 n.º 4 (vigor 2026-07-31). Last day for the option for a public-employment bond. -/
def optionDeadline : Date := ⟨2026, 12, 31⟩

/-- Source: DLR 13/2024/M [corpo] art. 26 n.º 4 and n.º 5 (vigor 2026-07-31). The bond is constituted when a
transitioned TIIM/HF worker, in a career with content identical to a general public career, opts in writing by
31 December 2026, the conselho diretivo approves and the prior opinion of the Government members was given. -/
def publicBondConstituted (transitioned identicalCareer writtenDeclaration boardApproved priorOpinion : Bool)
    (optedOn : Date) : Bool :=
  transitioned && identicalCareer && writtenDeclaration && decide (optedOn ≤ optionDeadline)
    && boardApproved && priorOpinion

/-- Source: DLR 13/2024/M [corpo] art. 26 n.º 7 (vigor 2026-07-31). If the pay resulting from art. 104 n.º 2 of
Lei 12-A/2008 is below the 1.ª posição of the new career, the worker is placed at the 1.ª posição. -/
def repositionedPay (art104Pay firstPosition : Cents) : Cents :=
  if art104Pay < firstPosition then firstPosition else art104Pay

theorem repositioned_floor (p f : Cents) : f ≤ repositionedPay p f ∧ p ≤ repositionedPay p f := by
  unfold repositionedPay; unfold Cents at *; split <;> omega

/-- Source: DLR 13/2024/M [corpo] art. 26 n.º 9 (vigor 2026-07-31). Financial, budgetary and other processes pass to the
IMT, IP-RAM within at most 120 days of entry into force. -/
def processesDeadline : Date := entryIntoForce.addDays 120

theorem processes_deadline_value : processesDeadline = ⟨2025, 5, 1⟩ := by decide +kernel

theorem option_deadline_is_fusion_end : optionDeadline = fusionEnd := rfl

/-! ## Art. 29 — norma transitória -/

/-- Source: DLR 13/2024/M [corpo] art. 29 n.º 1 (vigor 1900-01-01). The statutes are approved within 60 days of entry
into force. -/
def statutesDeadline : Date := entryIntoForce.addDays 60

theorem statutes_deadline_value : statutesDeadline = ⟨2025, 3, 2⟩ := by decide +kernel

end Law.Acts.DLR_13_2024_M.P007
