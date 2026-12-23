import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 142/2025 — PEPAC technical assistance / RNPAC–AKIS aid: expenses, obligations, aid
# form and level, decisions, payment requests, reductions and recovery (arts. 8–10, 13–14, 16–17, 20–21)

## Formalized
* art. 8 — temporal eligibility: expenses paid 2023-01-01..2029-12-31 (n.º 2); evidence by invoice
  date (start) and bank movement of the last payment (end) (n.º 3), not for unit costs / flat rate
  (n.º 4); pre-submission expenses of art. 3 n.º 2 actions (n.º 5), in two readings.
* art. 9 — beneficiaries' obligations (n.ºs 1–3) as named `Bool` inputs, start-of-execution proof
  (n.º 2), interim report for plans > 18 months due by 31 March of the following year (n.º 3 b)),
  availability of suspension / reduction / revocation (n.º 4, discretionary: "pode determinar").
* art. 10 — flat rates 40 % / 15 % of direct staff costs (n.º 3), aid level 100 % (art. 4 n.º 1) or
  up to 85 % set by the aviso (art. 4 n.º 2) (n.ºs 5–6).
* art. 13 — delegation to the OCT (n.º 2), notification within 5 working days (n.º 3), homologation
  when GPP is beneficiary (n.º 4).
* art. 14 — 30 working days to submit the termo de aceitação, else caducidade (n.º 2).
* art. 16 — advance ≤ 20 % with a 100 % guarantee (n.º 2), regularisation (n.º 3), last request
  within 90 consecutive days of completion unless IFAP extends (n.ºs 4–5), quarterly requests
  (n.º 6), closure-year limit of six months (n.º 7), 10 % floor per request (n.ºs 8–9), budget cap
  (n.º 10).
* art. 17 — opinion within 45 working days (n.º 1); missing elements are a ground for refusal (n.º 2).
* art. 20 — 20 % reduction when execution < 50 % (n.ºs 3–4), Anexo II reductions as a rate input
  (n.º 2), total reductions capped at the aid (n.º 5).
* art. 21 — restitution within 30 days of notification, then default interest (n.º 2).

## Modelling choices
* Days are `Date.toDays` numbers; calendars are `Law.Prazos.Cal`. "dias úteis" are counted under
  CPA 87 (`cpaEnd C false`). "90 dias seguidos" (16 n.º 4) are continuous with transfer of a closed
  end day (`cpaEnd C true`). The 60 days of 8 n.º 5 and the 30 days of 21 n.º 2 do not say which;
  both readings are given (`Count`), and `refund_readings` shows they differ by ≥ 10 days.
* Money in cents, rates in milli-percent, products kept exact (units of 10⁻⁵ cent).
* 20 n.º 3 reduces "o valor total do apoio": read as the apurado amount; Anexo II percentages
  (outside this batch) are the input `anexoRate`; 20 n.º 1 ("não pagamento") is read as graduated by
  Anexo II through n.º 2 ("Para efeitos do número anterior").
* 16 n.º 3 b) "de forma proporcional": read as advance × request / approved.
* 10 n.º 6: an aviso rate above 85 % is clamped (`aidRate`), and `avisoRateOk` states the bound.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `literal_empties_later_requests`, `floor_unreachable_under_literal` (depends on the reading):
  8 n.º 5 ends with «sendo apenas elegíveis as despesas realizadas em data anterior à submissão da
  candidatura, apresentadas no primeiro pedido de pagamento».
  - If that limits all the expenses of an art. 3 n.º 2 action (`eligibleLiteral`), every expense
    incurred from the submission on is ineligible, so no request after the first can contain
    eligible expense; but 16 n.º 8 requires each later request to reach 10 % of the approved public
    expense.
  - If it limits only the pre-submission expenses, which must come in the first request within 60
    days (`eligibleIntended`), later requests can carry later expenses and the defect disappears.
    16 n.º 8 fits this reading: it excepts from the 10 % the «primeiro pedido, relativo às despesas
    realizadas em data anterior à submissão da candidatura».

## Notes (not findings)
* `invoice_vs_payment_start`: 8 n.º 2 tests the payment date, 8 n.º 3 proves the start by the
  invoice date; an expense invoiced in 2022 and paid in 2023 passes n.º 2 but not the n.º 3 proof.
* `exec_cliff`: 20 n.º 3 is a cliff: just under 50 % execution pays at most 40 % of the approved
  aid, at 50 % it pays 50 %.
* `flatA_ge_flatB_iff`: 10 n.º 3 a) yields more than b) iff other direct costs ≤ 25 % of staff costs.
* `closure_year_gap` (hypothetical closure date 2030-03-31; the real one is published by IFAP):
  16 n.º 7 applies only "No ano do encerramento", so a last request on 31 Dec of the year before
  passes although it is within six months of closure, while one on 2 Jan fails.
* `last_balance_trap`: under 16 n.º 8, a remaining balance below 10 % of the approved public
  expense cannot be claimed in a separate request.

## Left out
* 8 n.º 1 (Anexo I, the list of eligible expenses), 9 n.º 5 (approval of the reports), 10 n.os 1, 2
  and 4 (forms of support, chosen by each aviso, and unit-cost tables), 13 n.º 1, 14 n.º 1,
  16 n.º 1 and 17 n.os 3-5: competences and procedure, with nothing to compute.
* The obligations of DL 12/2023 art. 13 n.º 1 (an input) and the rate of default interest (21
  n.º 2).
-/

namespace Law.Acts.Portaria_142_2025.P007

open Law Law.Prazos

/-- Beneficiary classes of art. 4: n.º 1 (PEPAC governance bodies) and n.º 2 (RNPAC members). -/
inductive Beneficiary | art4n1 | art4n2
  deriving DecidableEq, Repr

/-- How a period without "úteis"/"seguidos" is counted: continuous, or CPA 87 business days. -/
inductive Count | continuous | cpa
  deriving DecidableEq, Repr

def countEnd : Count → Cal → Nat → Nat → Nat
  | .continuous, C, s, n => cpaEnd C true s n
  | .cpa, C, s, n => cpaEnd C false s n

/-! ## Art. 8 — eligible expenses -/

/-- Forms of support of art. 10 n.º 1 a)–d). -/
inductive Form | reimbursement | lumpSum | unitCost | flatRate
  deriving DecidableEq, Repr

def Form.simplified : Form → Bool
  | .unitCost | .flatRate => true
  | _ => false

def windowStart : Date := ⟨2023, 1, 1⟩
def windowEnd : Date := ⟨2029, 12, 31⟩

/-- Source: Portaria 142/2025 [decreto] art. 8 n.º 2 (vigor 2026-02-20). Expenses paid by the
beneficiary between 1 Jan 2023 and 31 Dec 2029 are eligible. -/
def paidInWindow (paid : Date) : Bool :=
  decide (windowStart ≤ paid) && decide (paid ≤ windowEnd)

/-- Source: Portaria 142/2025 [decreto] art. 8 n.ºs 3–4 (vigor 2026-02-20). Proof of temporal
eligibility: start by the invoice date, end by the bank movement of the last payment; not applicable
to unit costs / flat rate, whose timing is the input `simplifiedOk`. -/
def evidenceOk (f : Form) (invoice lastPayment : Date) (simplifiedOk : Bool) : Bool :=
  if f.simplified then simplifiedOk
  else decide (windowStart ≤ invoice) && decide (lastPayment ≤ windowEnd)

/-- Inputs of 8 n.º 5 for one expense of an art. 3 n.º 2 action (days are `toDays` numbers). -/
structure PreSub where
  expense : Nat          -- date the expense was incurred
  submission : Nat       -- date the application was submitted
  concluded : Bool       -- operation materially concluded or fully executed
  inFirstRequest : Bool  -- presented in the first payment request
  firstRequest : Nat     -- date of the first payment request
  signature : Nat        -- date the termo de aceitação was signed
  avisoOk : Bool         -- within the eligibility period set by the aviso

/-- Source: Portaria 142/2025 [decreto] art. 8 n.º 5 (vigor 2026-02-20). Second reading, in
which the last words limit only the pre-submission expenses: one is eligible only if the operation
is not concluded and it is presented in the first payment request within 60 days of signing the
termo; later expenses follow the aviso. -/
def eligibleIntended (r : Count) (C : Cal) (x : PreSub) : Bool :=
  x.avisoOk &&
    (if x.expense < x.submission then
      !x.concluded && x.inFirstRequest && decide (x.firstRequest ≤ countEnd r C x.signature 60)
    else true)

/-- Source: Portaria 142/2025 [decreto] art. 8 n.º 5 (vigor 2026-02-20). Literal reading of
«sendo apenas elegíveis as despesas realizadas em data anterior à submissão da candidatura». -/
def eligibleLiteral (r : Count) (C : Cal) (x : PreSub) : Bool :=
  x.avisoOk && decide (x.expense < x.submission) && !x.concluded && x.inFirstRequest &&
    decide (x.firstRequest ≤ countEnd r C x.signature 60)

theorem invoice_vs_payment_start :
    paidInWindow ⟨2023, 1, 10⟩ = true ∧
      evidenceOk .reimbursement ⟨2022, 12, 15⟩ ⟨2023, 1, 10⟩ false = false := by decide

/-- Finding (depends on the reading): if art. 8 n.º 5 limits all the expenses of the action, no
expense incurred on or after submission is eligible. If it limits only the pre-submission ones,
the later expense is eligible (subject to the aviso). -/
theorem literal_empties_later_requests (r : Count) (C : Cal) (x : PreSub)
    (h : x.submission ≤ x.expense) :
    eligibleLiteral r C x = false ∧ eligibleIntended r C x = x.avisoOk := by
  have : ¬ x.expense < x.submission := by omega
  simp [eligibleLiteral, eligibleIntended, this]

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 142/2025 [decreto] art. 9 n.º 2 (vigor 2026-02-20). Start of physical
execution proved by a (non-advance) payment request within the set deadline, extendable in
justified exceptional cases. -/
def startProofOk (request deadline : Nat) (isAdvance extended : Bool) : Bool :=
  !isAdvance && (decide (request ≤ deadline) || extended)

/-- Source: Portaria 142/2025 [decreto] art. 9 n.º 3 b) (vigor 2026-02-20). Interim reports are
required only for plans longer than 18 months. -/
def interimReportRequired (planMonths : Nat) : Bool := decide (18 < planMonths)

/-- Source: Portaria 142/2025 [decreto] art. 9 n.º 3 b) (vigor 2026-02-20). The report for year
`y` is due by 31 March of `y + 1`. -/
def interimReportOnTime (y : Nat) (report : Date) : Bool := decide (report ≤ ⟨y + 1, 3, 31⟩)

structure Obligations where
  dl12art13 : Bool              -- DL 12/2023 art. 13 n.º 1 (input)
  procurementApplicable : Bool
  procurementOk : Bool          -- n.º 1 a)
  taxSSRegular : Bool           -- n.º 1 b)
  rcbeRequired : Bool
  rcbeOk : Bool                 -- n.º 1 c)
  startProof : Bool             -- n.º 2 (see `startProofOk`)
  divulged : Bool               -- n.º 3 a)
  interimOk : Bool              -- n.º 3 b) (see `interimReportOnTime`), true if not required
  finalProducts : Bool          -- n.º 3 c): two copies + final report with the last request
  singleAccountOrJustified : Bool -- n.º 3 d)
  planExecutedOrExtended : Bool -- n.º 3 e)

/-- Source: Portaria 142/2025 [decreto] art. 9 n.ºs 1–3 (vigor 2026-02-20). Compliance: n.º 1 for
all beneficiaries, n.ºs 2–3 in addition for art. 4 n.º 2 beneficiaries. -/
def compliant (b : Beneficiary) (o : Obligations) : Bool :=
  let n1 := o.dl12art13 && (!o.procurementApplicable || o.procurementOk) && o.taxSSRegular &&
    (!o.rcbeRequired || o.rcbeOk)
  match b with
  | .art4n1 => n1
  | .art4n2 => n1 && o.startProof && o.divulged && o.interimOk && o.finalProducts &&
      o.singleAccountOrJustified && o.planExecutedOrExtended

/-- Source: Portaria 142/2025 [decreto] art. 9 n.º 4 (vigor 2026-02-20). Suspension, reduction or
revocation of payments *may* be decided (discretion) on breach or loss of an aid requirement. -/
def sanctionAvailable (b : Beneficiary) (o : Obligations) (requirementsMet : Bool) : Bool :=
  !compliant b o || !requirementsMet

/-! ## Art. 10 — form and level of aid -/

/-- Source: Portaria 142/2025 [decreto] art. 10 n.º 3 a) (vigor 2026-02-20). Flat rate of 40 % of
direct staff costs covering all other costs: total eligible (×10⁵). -/
def flatA (staff : Cents) : Int := staff * 100000 + staff * 40000

/-- Source: Portaria 142/2025 [decreto] art. 10 n.º 3 b) (vigor 2026-02-20). Flat rate of 15 % of
direct staff costs for indirect costs: total eligible (×10⁵). -/
def flatB (staff otherDirect : Cents) : Int := staff * 100000 + otherDirect * 100000 + staff * 15000

theorem flatA_ge_flatB_iff (staff otherDirect : Cents) :
    flatB staff otherDirect ≤ flatA staff ↔ 4 * otherDirect ≤ staff := by
  unfold flatA flatB Cents at *; omega

/-- Source: Portaria 142/2025 [decreto] art. 10 n.º 6 (vigor 2026-02-20). The aviso may set the
level for art. 4 n.º 2 beneficiaries up to 85 %. -/
def avisoRateOk (r : Rate) : Bool := decide (0 ≤ r) && decide (r ≤ 85000)

/-- Source: Portaria 142/2025 [decreto] art. 10 n.ºs 5–6 (vigor 2026-02-20). Aid level: 100 % for
art. 4 n.º 1, the aviso rate (≤ 85 %) for art. 4 n.º 2. -/
def aidRate (b : Beneficiary) (avisoRate : Rate) : Rate :=
  match b with
  | .art4n1 => 100000
  | .art4n2 => min avisoRate 85000

/-- Aid in units of 10⁻⁵ cent. -/
def aidScaled (b : Beneficiary) (avisoRate : Rate) (eligible : Cents) : Int :=
  scaled eligible (aidRate b avisoRate)

/-! ## Arts. 13–14 — decision and acceptance -/

/-- Source: Portaria 142/2025 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The AGN may delegate to
the OCT of the RNPAC only for art. 3 n.º 2 activities and not where the OCT is beneficiary or member
of the applying partnership. -/
def delegable (action32 octInvolved : Bool) : Bool := action32 && !octInvolved

/-- Source: Portaria 142/2025 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Notification within five
working days of the decision. -/
def notifyDeadline (C : Cal) (issued : Nat) : Nat := cpaEnd C false issued 5

/-- Source: Portaria 142/2025 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Homologation by the
Comissão Nacional dos Fundos Agrícolas 2030 when GPP is beneficiary. -/
def needsHomologation (gppBeneficiary : Bool) : Bool := gppBeneficiary

/-- Source: Portaria 142/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). 30 working days to submit
the termo de aceitação. -/
def termoDeadline (C : Cal) (notified : Nat) : Nat := cpaEnd C false notified 30

/-- Source: Portaria 142/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Caducidade of the
approval when late, unless a justified reason not attributable to the beneficiary is accepted. -/
def approvalLapses (C : Cal) (notified submitted : Nat) (justified : Bool) : Bool :=
  decide (termoDeadline C notified < submitted) && !justified

/-! ## Art. 16 — payment requests -/

/-- Source: Portaria 142/2025 [decreto] art. 16 n.º 2 (vigor 2026-02-20). Advance up to 20 % of
the approved amount. -/
def advanceOk (advance approved : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100 ≤ approved * 20)

/-- Source: Portaria 142/2025 [decreto] art. 16 n.º 2 (vigor 2026-02-20). Guarantee in favour of
IFAP of 100 % of the advance. -/
def guarantee (advance : Cents) : Cents := advance

/-- Source: Portaria 142/2025 [decreto] art. 16 n.º 3 (vigor 2026-02-20). Advance deducted from a
payment request: all of it in the last request (art. 4 n.º 1), proportionally otherwise. -/
def advanceDeduction (b : Beneficiary) (advance approved request : Cents) (isLast : Bool) : Cents :=
  match b with
  | .art4n1 => if isLast then advance else 0
  | .art4n2 => if approved = 0 then 0 else advance * request / approved

/-- Source: Portaria 142/2025 [decreto] art. 16 n.ºs 4, 5 and 7 (vigor 2026-02-20); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. Last request: within 90 consecutive days of
completion (unless IFAP extends, n.º 5), and in the PEPAC closure year at least six months before
the closure date (not extendable by n.º 5). -/
def lastRequestOk (C : Cal) (conclusion submission closure : Date) (ifapExtension : Bool) : Bool :=
  (decide (submission.toDays ≤ cpaEnd C true conclusion.toDays 90) || ifapExtension) &&
    (submission.y != closure.y || decide (submission ≤ mesesAntes closure 6))

/-- Last request on 31 March for a closure on 30 September: the last day was 30 March. -/
example :
    lastRequestOk pt ⟨2030, 1, 15⟩ ⟨2030, 3, 31⟩ ⟨2030, 9, 30⟩ true = false := by decide +kernel

/-- Quarter index of a date. -/
def quarter (t : Date) : Nat := t.y * 4 + (t.m - 1) / 3

/-- Source: Portaria 142/2025 [decreto] art. 16 n.º 6 (vigor 2026-02-20). Art. 4 n.º 1
beneficiaries submit a request every quarter from `q0` to `q1` (exclusive). -/
def quarterlyOk (requests : List Date) (q0 q1 : Nat) : Bool :=
  (List.range (q1 - q0)).all fun i => requests.any fun t => quarter t == q0 + i

/-- Source: Portaria 142/2025 [decreto] art. 16 n.ºs 8–9 (vigor 2026-02-20). For art. 3 n.º 2
actions each request is at least 10 % of the approved public expense, except the first
(pre-submission) one, and except projects approved only with unit costs. -/
def requestFloorOk (unitOnly firstPreSub : Bool) (amount approvedPublic : Cents) : Bool :=
  unitOnly || firstPreSub || decide (approvedPublic * 10 ≤ amount * 100)

/-- Source: Portaria 142/2025 [decreto] art. 16 n.º 10 (vigor 2026-02-20). Payments limited to
PEPAC budget availability. -/
def payable (claim available : Cents) : Cents := min claim available

/-- Finding (depends on the reading of art. 8 n.º 5): a later request with no eligible expense never
meets the 10 % floor. That is every later request of an art. 3 n.º 2 action if n.º 5 limits all its
expenses; if it limits only the pre-submission ones, later requests can carry eligible expense. -/
theorem floor_unreachable_under_literal (approvedPublic : Cents) (h : 0 < approvedPublic) :
    requestFloorOk false false 0 approvedPublic = false := by
  unfold requestFloorOk Cents at *; simp; omega

theorem last_balance_trap (amount approvedPublic : Cents) (h : amount * 10 < approvedPublic) :
    requestFloorOk false false amount approvedPublic = false := by
  unfold requestFloorOk Cents at *; simp; omega

/-- With a hypothetical closure on 2030-03-31, 16 n.º 7 lets a last request on 31 Dec 2029 through
but bars one on 2 Jan 2030 (n.º 4 assumed met in both). -/
theorem closure_year_gap :
    let cl : Date := ⟨2030, 3, 31⟩
    ((⟨2029, 12, 31⟩ : Date).y != cl.y || decide (⟨2029, 12, 31⟩ ≤ mesesAntes cl 6)) = true ∧
    ((⟨2030, 1, 2⟩ : Date).y != cl.y || decide (⟨2030, 1, 2⟩ ≤ mesesAntes cl 6)) = false := by
  decide

/-! ## Art. 17 — analysis of payment requests -/

/-- Source: Portaria 142/2025 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Opinion within 45
working days of submission. -/
def opinionDeadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 45

/-- Source: Portaria 142/2025 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Failure to deliver
requested complementary elements is a ground for not approving the request. -/
def refusalGround (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 20 — reductions -/

/-- Source: Portaria 142/2025 [decreto] art. 20 n.ºs 3–4 (vigor 2026-02-20). Execution degree =
apurado / approved; below 50 % the aid is reduced by 20 %. -/
def execReduction (approved apurado : Cents) : Rate :=
  if 2 * apurado < approved then 20000 else 0

/-- Source: Portaria 142/2025 [decreto] art. 20 n.ºs 2, 3 and 5 (vigor 2026-02-20). Total
reduction (×10⁵): Anexo II rate plus execution reduction, capped at the whole aid. -/
def totalReduction (approved apurado : Cents) (anexoRate : Rate) : Int :=
  min (apurado * (anexoRate + execReduction approved apurado)) (apurado * 100000)

/-- Aid paid after reductions, in units of 10⁻⁵ cent. -/
def paidScaled (approved apurado : Cents) (anexoRate : Rate) : Int :=
  apurado * 100000 - totalReduction approved apurado anexoRate

theorem paid_nonneg (approved apurado : Cents) (anexoRate : Rate) :
    0 ≤ paidScaled approved apurado anexoRate := by
  unfold paidScaled totalReduction; omega

/-- 20 n.º 3 cliff: just below 50 % execution pays at most 40 % of the approved aid; at 50 % it
pays 50 %: the step is at least 10 % of the approved aid. -/
theorem exec_cliff (approved a a' : Cents) (h : 2 * a < approved) (h' : 2 * a' = approved)
    (ha : 0 ≤ a) :
    paidScaled approved a 0 + approved * 10000 ≤ paidScaled approved a' 0 := by
  unfold paidScaled totalReduction execReduction Cents at *
  have h1 : ¬ 2 * a' < approved := by omega
  simp only [h, h1, if_true, if_false]
  have e1 : min (a * (0 + 20000)) (a * 100000) = a * 20000 := by omega
  have e2 : min (a' * (0 + 0)) (a' * 100000) = 0 := by omega
  rw [e1, e2]; omega

/-! ## Art. 21 — recovery -/

/-- Source: Portaria 142/2025 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Undue amounts are repaid
to IFAP within 30 days of notification. -/
def refundDeadline (r : Count) (C : Cal) (notified : Nat) : Nat := countEnd r C notified 30

/-- Source: Portaria 142/2025 [decreto] art. 21 n.ºs 1–2 (vigor 1900-01-01). Default interest is
due on amounts still owed after the deadline. -/
def interestDue (r : Count) (C : Cal) (notified paidOn : Nat) : Bool :=
  decide (refundDeadline r C notified < paidOn)

theorem refund_readings (C : Cal) (s : Nat) :
    s + 40 ≤ refundDeadline .cpa C s ∧
      (C.opn (s + 30) = true → refundDeadline .continuous C s = s + 30) := by
  refine ⟨?_, fun h => ?_⟩
  · have := cpa_weekend_floor C s 30 (by decide)
    simpa [refundDeadline, countEnd] using this
  · simp [refundDeadline, countEnd, cpaEnd, roll_self _ _ h]

end Law.Acts.Portaria_142_2025.P007
