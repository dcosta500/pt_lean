import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 190-B/2015 (regulation of the FEAC / POAPMC): financial circuit, payments, deadlines, eligibility

## Articles formalized (all [anexo])
19 (FEAC treasury ceiling), 20 (6-business-day payment rule), 23 (list of operations, 12-month update),
33 (eligibility window 2013-12-01..2023-12-31, flat rates 1 % / 5 % / 5 %, ineligible items), 34 (reimbursement and
final-balance deadlines), 36 (application decision, notification, lapse), 38 (suspension of payments), 39 (reduction /
revocation), 44 (85 % / 15 % co-financing split), 47 (alteration requests, tacit approval, carry-over), 48 (final
balance, annual information), 50 and 85-B (maximum duration 45 / 24 months), 54 and 67 (alterations needing express
decision), 58 and 72 (expense window, flat rates), 59, 73 and 85-G (advances and payment caps), 62, 65, 68 (reception
poles, partnerships, ≥ 150 final recipients, storage temperatures). Nothing is triaged.

## Modelling choices and readings
* Days are `Date.toDays` numbers; "n dias úteis" after day `s` is `Law.Prazos.addC C.biz s n` (start day excluded,
  only business days of calendar `C`). Plain "dias" (art. 34 n.º 7) follow the CPA count `Law.Prazos.cpaEnd`.
  "Antes de" counts go back from the later day, which does not count. A minimum («até 90 dias úteis
  antes», 47 n.º 3) needs 90 b.d. from the day of the act, which counts, to the eve of the end. A
  period («entre os 60 dias úteis anteriores», 58 n.º 3, 72 n.º 7) starts on the 60th business day
  before `s`: day `e` is not before it iff `s ≤ addC C.biz e 60`. A closed day just before that
  60th day is outside.
* Suspensions "por uma única vez" (art. 34 n.ºs 3, 9; art. 36 n.º 3): a list of suspension lengths (in business days),
  only the first counts. Art. 48 n.º 4 has no such limit: all suspensions count.
* Art. 19 n.º 5: the overshoot ceiling (certified-not-reimbursed expenditure + one average month) is read as a cap on
  the total use, never below the ordinary availability (`max`); the exceptional case has no numeric ceiling (`none`).
  The "recursos financeiros disponíveis na Conta FEAC" and the justification are inputs.
* Art. 34 n.º 4 / 59 n.º 3 "periodicidade mínima mensal / trimestral" read as a minimum interval between requests.
* Art. 36 n.º 10 b) / 54 n.º 2 e) / 67 n.º 2 c): the reference date ("data prevista para o início ... ou à data de
  devolução do termo de aceitação") is an input.
* Art. 38 n.º 1: the bank-account trigger fires when the change is not communicated within 30 b.d. of it.
* Art. 39: revocation prevails over reduction (39 n.º 2 f) "sempre que delas não resulte a revogação").
  The grounds of DL 159/2014 art. 23 n.º 3 referred to in 39 n.º 4 / 38 n.ºs 3–4 are a single `Bool` input.
* Art. 50 n.º 2 b) / 85-B n.º 2 b): "a data ... ou a data ..." — the earlier of the two dates starts the operation.
* Art. 54 "número superior ou inferior a 25 %" read as a change of more than 25 % of the approved number.
* Art. 62 c) iii) / 68 e) iii) "temperatura de menos 18 graus" read as at most −18 °C.
* Amounts in cents; `Rate` in milli-percent (1 % = 1000), shares floored.

## Findings
* Art. 73 n.º 4 (`cap73_overrun`, against `cap59_leaves_saldo`; depends on the reading) caps at 85 %
  only «O somatório dos pagamentos intermédios de reembolso», while art. 59 n.º 4 caps «O somatório
  do adiantamento com os pagamentos intermédios de reembolso». Art. 73 does not say what happens to
  the 15 % advance of its n.º 2.
  - If the advance is not deducted from the interim payments, the payments before the balance may
    reach 100 %, and the «saldo, de 15 %» overruns the approved amount.
  - If the advance is deducted from them, the total stays within the approved amount and the defect
    disappears. No definition encodes that second reading.
* Art. 34 n.º 14 counts the 5 b.d. of the payment request from «as datas de tomada de decisão
  previstas nos n.os 3, 4 e 7», but n.º 4 contains no decision, and the final-balance decision is in
  n.º 9. Only the numbering is wrong, the period is not lost: n.º 14 itself says that it covers the
  requests «de reembolso e de saldo final», and DL 159/2014 art. 25 n.º 9 sets a general limit of 45
  b.d. for the payment. `finalBalance_unanchored` shows what the letter alone would leave out. Same
  slip in n.º 6 («prazo fixado no número anterior»: n.º 5 fixes none; the decision deadline is in
  n.º 3), modelled on the n.º 3 deadline. The republication in Portaria 42/2022 has both slips.

## Notes (not findings)
* Art. 48 n.º 2 gives 45 b.d. for the final-balance decision, art. 34 n.º 9 gives 60 b.d. (once-only suspension vs
  unlimited in 48 n.º 4); art. 48 is the special rule of Part II (`saldo_decision_48_before_34`).
* Art. 39 n.º 2 a) refers to "n.º 1 do artigo anterior" for the regularization period of deficiencies; the period for
  deficiencies is in art. 38 n.º 4 — the AG-granted period still applies, so no rule is lost.
* Art. 39: a change of requirement 27 n.º 2 d) that does not affect the justification is neither a reduction (2 g)
  lists only a), c)) nor a revocation ground (`req_d_unaffecting_keeps`).
* Art. 33 n.º 2 (global window to 2023-12-31) applies cumulatively with 58 n.º 3 / 72 n.º 7 (`after_2023_ineligible`).
* Art. 36 n.º 10 b) lapse and 54 n.º 2 e) / 67 n.º 2 c) agree (`lapse_iff_unauthorised_postponement`).
* Art. 59 n.º 3 has items a), b) without lead-in, and no n.º 7 (DB text as published).

## Left out
Purely organisational text: 19 n.ºs 1–2, 6 (OET); 20 n.ºs 1–3, 5–6; 23 n.ºs 1–3, 6–7; 33 n.ºs 1, 3, 4, 9–10; 34 n.ºs 2,
8, 12–13, 15 (non-seizability); 36 n.ºs 2, 6, 8–9, 11; 39 n.ºs 3, 5; 47 n.ºs 2, 4–5, 7; 48 n.º 8; 59 n.ºs 1, 5; 62 b),
d)–f) (inputs); 65 n.ºs 1, 3, 4, 6; 68 a), b), d), f)–k) (inputs); 73 n.ºs 1, 5–6, 8.
-/

namespace Law.Acts.Portaria_190_B_2015.P013
open Law Law.Date
open Law.Prazos (Cal addC cpaEnd addMonths)

/-- `n` business days after day `s` under calendar `C` (start day excluded). -/
def bizAfter (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-- A suspension that can happen "por uma única vez": only the first requested suspension counts. -/
def suspendedOnce (susp : List Nat) : Nat := susp.headD 0

/-! ## Art. 19 — treasury ceiling of the FEAC account -/

structure Treasury where
  /-- EU contributions received for the POAPMC (n.º 4: the "disponibilidade de tesouraria"). -/
  received : Cents
  /-- Expenditure already presented to the Commission in certification, even if not reimbursed. -/
  certifiedUnreimbursed : Cents
  /-- One average month of financial programming of the POAPMC. -/
  avgMonth : Cents

/-- Source: Portaria 190-B/2015 [anexo] art. 19 n.ºs 3–5 (vigor 1900-01-01). Ceiling of EU contributions usable:
the availability; with AG justification and Agência decision, up to certified expenditure + one average month;
`none` (no numeric ceiling) in exceptional situations. -/
def usageCeiling (t : Treasury) (justifiedByAG agencyDecides exceptional : Bool) : Option Cents :=
  if justifiedByAG && agencyDecides then
    if exceptional then none else some (max t.received (t.certifiedUnreimbursed + t.avgMonth))
  else some t.received

theorem usageCeiling_ge_received (t : Treasury) (j a e : Bool) (c : Cents)
    (h : usageCeiling t j a e = some c) : t.received ≤ c := by
  unfold usageCeiling at h
  cases j <;> cases a <;> cases e <;> simp at h <;> subst h <;> simp [Int.le_max_left]

/-! ## Art. 20 — payment to beneficiaries within 6 business days -/

structure PaymentConditions where
  treasuryAvailable : Bool   -- a)
  sufficientInfo : Bool      -- b)
  regularSituation : Bool    -- c) contributiva, tributária, no debts to the Funds
  noSuspension : Bool        -- d)
  regularExpense : Bool      -- e)

def PaymentConditions.met (c : PaymentConditions) : Bool :=
  c.treasuryAvailable && c.sufficientInfo && c.regularSituation && c.noSuspension && c.regularExpense

/-- Source: Portaria 190-B/2015 [anexo] art. 20 n.º 4 (vigor 1900-01-01). The Agência pays within 6 business days of
the AG payment request, provided conditions a)–e) hold; otherwise no deadline runs. -/
def paymentDeadline (C : Cal) (c : PaymentConditions) (requestDay : Nat) : Option Nat :=
  if c.met then some (bizAfter C requestDay 6) else none

/-! ## Art. 23 — list of supported operations -/

structure ListEntry where
  nameAndAddress : Bool
  unionAmount : Bool
  deprivationType : Bool

/-- Source: Portaria 190-B/2015 [anexo] art. 23 n.ºs 4–5 (vigor 1900-01-01). The list complies on `today` if it was
updated at most 12 months before and every entry carries name/address, Union amount and type of deprivation. -/
def operationListCompliant (lastUpdate today : Date) (entries : List ListEntry) : Bool :=
  decide (today.toDays ≤ (addMonths lastUpdate 12).toDays) &&
    entries.all (fun e => e.nameAndAddress && e.unionAmount && e.deprivationType)

/-! ## Art. 33 — eligibility of expenses (general) -/

/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.º 2 (vigor 2022-01-20). Expenses are eligible only if incurred
between 1 December 2013 and 31 December 2023 (cumulative with the other rules). -/
def inGlobalWindow (d : Date) : Bool :=
  decide ((⟨2013, 12, 1⟩ : Date).key ≤ d.key) && decide (d.key ≤ (⟨2023, 12, 31⟩ : Date).key)

/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.º 5 b) (vigor 2022-01-20); art. 58 n.º 2 (vigor 2019-07-11).
Flat rate of 1 % for transport and storage (milli-percent). -/
def rateTransportStorage : Rate := 1000
/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.º 5 c) (vigor 2022-01-20); art. 72 n.º 2 (vigor 2019-07-11).
Flat rate of 5 % for administrative, transport and storage costs of partner organisations. -/
def rateAdministrative : Rate := 5000
/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.º 5 d) (vigor 2022-01-20); art. 72 n.º 3 (vigor 2019-07-11).
Flat rate of 5 % for accompanying measures. -/
def rateAccompanying : Rate := 5000

/-- Flat-rate amount over the acquisition value of the foodstuffs/basic goods (33 n.º 6). -/
def flatAmount (base : Cents) (r : Rate) : Cents := scaled base r / 100000

/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.ºs 6–7 (vigor 2022-01-20). Base of the c)/d) flat rates: a reduction
of the acquisition expenditure caused by the purchasing body's breach of law does not reduce it. -/
def flatRateBase (acquisition reduction : Cents) (dueToPurchaserBreach : Bool) : Cents :=
  if dueToPurchaserBreach then acquisition else acquisition - reduction

inductive ExpenseItem
  | recoverableVAT | debtInterest | infrastructure | secondHand | other
  deriving DecidableEq

/-- Source: Portaria 190-B/2015 [anexo] art. 33 n.º 8 (vigor 2022-01-20). Ineligible expenses: recoverable VAT (even
if not recovered), interest on debts, infrastructure, second-hand goods. -/
def ineligibleItem : ExpenseItem → Bool
  | .other => false
  | _ => true

/-! ## Art. 34 — reimbursements and final balance -/

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.º 3 (vigor 1900-01-01). Decision on a reimbursement request within
30 business days of receipt, suspended once while documents/clarifications requested by the AG are pending. -/
def reimbursementDecisionDeadline (C : Cal) (receipt : Nat) (susp : List Nat) : Nat :=
  bizAfter C receipt (30 + suspendedOnce susp)

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.ºs 4–5 (vigor 1900-01-01). Further reimbursement requests at least
one month apart, unless a different minimum is justified. -/
def requestSpacingOk (last next : Date) (justified : Bool) : Bool :=
  justified || decide ((addMonths last 1).toDays ≤ next.toDays)

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.ºs 6–7 (vigor 1900-01-01). If the decision deadline passes for reasons
not attributable to the beneficiary, the AG may pay the requested amount as an advance; the advance must be converted
within 90 days (`some` latest conversion day), else `none` (no advance allowed). -/
def provisionalAdvanceConversion (C : Cal) (decisionDeadline advanceDay : Nat) (notAttributable : Bool) :
    Option Nat :=
  if notAttributable && decide (decisionDeadline < advanceDay) then some (cpaEnd C false advanceDay 90) else none

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.ºs 9–11 (vigor 1900-01-01). Final-balance request due 45 business
days after the conclusion date in the approved schedule, or by an accepted extended date. -/
def finalBalanceSubmissionDeadline (C : Cal) (scheduledConclusion : Nat) (extension : Option Nat) : Nat :=
  extension.getD (bizAfter C scheduledConclusion 45)

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.º 9 (vigor 1900-01-01). Decision on the final balance within 60
business days, suspended once. -/
def finalBalanceDecisionDeadline34 (C : Cal) (submission : Nat) (susp : List Nat) : Nat :=
  bizAfter C submission (60 + suspendedOnce susp)

inductive DecisionKind
  | reimbursement   -- n.º 3
  | conversion      -- n.º 7
  | finalBalance    -- n.º 9
  deriving DecidableEq

/-- Which decisions anchor the n.º 14 period: literally "n.os 3, 4 e 7" (n.º 4 has no decision, n.º 9 is absent). -/
def anchoredN14 (literal : Bool) : DecisionKind → Bool
  | .finalBalance => !literal
  | _ => true

/-- Source: Portaria 190-B/2015 [anexo] art. 34 n.º 14 (vigor 1900-01-01). The AG issues the payment request within
5 business days of the decision; `literal` selects the literal list of anchoring paragraphs. -/
def paymentRequestDeadline (literal : Bool) (C : Cal) (k : DecisionKind) (decisionDay : Nat) : Option Nat :=
  if anchoredN14 literal k then some (bizAfter C decisionDay 5) else none

/-- Finding: the list of n.º 14 misses the final-balance decision, which is in n.º 9. The error is
in the numbering only; the 5 business days apply to it (`literal = false`). -/
theorem finalBalance_unanchored (C : Cal) (d : Nat) :
    paymentRequestDeadline true C .finalBalance d = none ∧
    paymentRequestDeadline false C .finalBalance d = some (bizAfter C d 5) := by
  simp [paymentRequestDeadline, anchoredN14]

/-! ## Art. 36 — decision on applications -/

inductive CallMode | fixedDeadline | continuous

/-- Source: Portaria 190-B/2015 [anexo] art. 36 n.ºs 1, 3 (vigor 2017-02-03). Decision within 60 business days of the
call deadline, or of submission in continuous calls; suspended once for requests to the applicant. -/
def applicationDecisionDeadline (C : Cal) (mode : CallMode) (callDeadline submission : Nat) (susp : List Nat) :
    Nat :=
  let start := match mode with
    | .fixedDeadline => callDeadline
    | .continuous => submission
  bizAfter C start (60 + suspendedOnce susp)

inductive ApplicationOutcome | favourable | unfavourable | conditional | rejectedNoAnswer

/-- Source: Portaria 190-B/2015 [anexo] art. 36 n.ºs 2, 4 (vigor 2017-02-03). If information was requested and not
supplied in time the application is rejected (after hearing); otherwise the AG's merits assessment stands. -/
def applicationOutcome (requested answeredInTime : Bool) (merits : ApplicationOutcome) : ApplicationOutcome :=
  if requested && !answeredInTime then .rejectedNoAnswer else merits

/-- Source: Portaria 190-B/2015 [anexo] art. 36 n.º 5 (vigor 2017-02-03). Notification within 5 business days. -/
def notificationDeadline (C : Cal) (issued : Nat) : Nat := bizAfter C issued 5

inductive ApprovalElement | a | b | c | d | e | f | g | h | i
  deriving DecidableEq

/-- Source: Portaria 190-B/2015 [anexo] art. 36 n.º 7 (vigor 2017-02-03). Changes to elements a), b), d), g) of the
approval need a new AG decision, before or after acceptance. -/
def needsNewDecision : ApprovalElement → Bool
  | .a | .b | .d | .g => true
  | _ => false

/-- Start of activities postponed more than 60 business days past the reference date. -/
def postponedBeyond60 (C : Cal) (ref actualStart : Nat) : Bool := decide (bizAfter C ref 60 < actualStart)

/-- Source: Portaria 190-B/2015 [anexo] art. 36 n.º 10 (vigor 2017-02-03). The approval lapses (a) if the acceptance
term is not signed/submitted within 30 business days of notification, save accepted non-attributable reason, or (b) if
the start is postponed beyond 60 business days without express authorisation. `acceptance = none`: not yet accepted. -/
def approvalLapses (C : Cal) (today notification : Nat) (acceptance : Option Nat) (excused : Bool)
    (ref actualStart : Nat) (authorised : Bool) : Bool :=
  let dl := bizAfter C notification 30
  let lateA := match acceptance with
    | none => decide (dl < today)
    | some a => decide (dl < a)
  (lateA && !excused) || (postponedBeyond60 C ref actualStart && !authorised)

/-! ## Art. 38 — suspension of payments -/

/-- Source: Portaria 190-B/2015 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Suspension while the tax, social-security
or FEEI situation is irregular, or after a bank change not communicated within 30 business days, until regularised. -/
def suspended38 (C : Cal) (taxIrregular ssIrregular feeiIrregular : Bool) (bankChange : Option Nat)
    (communicated : Option Nat) (regularised : Bool) : Bool :=
  let bank := match bankChange with
    | none => false
    | some ch => match communicated with
      | none => true
      | some c => decide (bizAfter C ch 30 < c)
  (taxIrregular || ssIrregular || feeiIrregular || bank) && !regularised

/-- Source: Portaria 190-B/2015 [anexo] art. 38 n.º 2 (vigor 1900-01-01). One year after notification of the
suspension, still-suspended credits revert to the Agência and the support is reduced by the same amount. -/
def revertedAmount (notification today : Date) (stillSuspended : Bool) (credits : Cents) : Cents :=
  if stillSuspended && decide ((addMonths notification 12).toDays ≤ today.toDays) then credits else 0

/-- Source: Portaria 190-B/2015 [anexo] art. 38 n.ºs 3–4 (vigor 1900-01-01). Revocation for failure to provide a
suitable guarantee within the AG period (≤ 60 b.d., n.º 3) or the requested elements within ≤ 40 b.d. of notification
(n.º 4). `done = none`: not provided. -/
def revokedAfterSuspension (C : Cal) (start setDays cap : Nat) (done : Option Nat) (today : Nat) : Bool :=
  let dl := bizAfter C start (min setDays cap)
  match done with
  | none => decide (dl < today)
  | some x => decide (dl < x)

def guaranteeCap : Nat := 60
def organisationCap : Nat := 40

/-! ## Art. 39 — reduction or revocation -/

inductive Req27 | a | c | d
  deriving DecidableEq

structure Grounds where
  /-- 39 n.º 2 a)–f), h) (each a judgment of the AG; a) includes non-regularisation in the AG period). -/
  reductionOther : Bool
  /-- 39 n.º 2 g) first part: incorrect declarations about the beneficiary. -/
  incorrectDeclaration : Bool
  /-- Change of a requirement of art. 27 n.º 2. -/
  reqChanged : Option Req27
  /-- The change affects the justification of the support or alters decisive elements of the approval. -/
  affectsJustification : Bool
  /-- 39 n.º 4: grounds of DL 159/2014 art. 23 n.º 3 referred to; breach of art. 29; results not achieved (no other
  sanction). -/
  revocationOther : Bool
  /-- Unauthorised interruption of the operation, in business days. -/
  unauthorisedInterruption : Nat

inductive SupportOutcome | keep | reduce | revoke
  deriving DecidableEq

/-- Source: Portaria 190-B/2015 [anexo] art. 39 n.ºs 2, 4 (vigor 2017-02-03). Revocation grounds (4 a)–d), incl.
interruption > 60 b.d. and a change of 27 n.º 2 a), c), d) affecting the justification) prevail; reduction grounds
(2 a)–h), incl. a non-affecting change of 27 n.º 2 a), c)). -/
def supportOutcome (g : Grounds) : SupportOutcome :=
  let reqRevoke := g.reqChanged.isSome && g.affectsJustification
  let reqReduce := match g.reqChanged with
    | some .a | some .c => !g.affectsJustification
    | _ => false
  if g.revocationOther || reqRevoke || decide (60 < g.unauthorisedInterruption) then .revoke
  else if g.reductionOther || (g.incorrectDeclaration && !g.affectsJustification) || reqReduce then .reduce
  else .keep

/-- Note: a non-affecting change of requirement 27 n.º 2 d) is neither a reduction nor a revocation ground. -/
theorem req_d_unaffecting_keeps :
    supportOutcome ⟨false, false, some .d, false, false, 0⟩ = .keep ∧
    supportOutcome ⟨false, false, some .c, false, false, 0⟩ = .reduce := by decide

/-! ## Art. 44 — co-financing -/

/-- Source: Portaria 190-B/2015 [anexo] art. 44 n.ºs 1–2 (vigor 1900-01-01). EU share: 85 % of eligible public
expenditure (floored to the cent); the national contribution is the remaining 15 %. -/
def euShare (eligiblePublic : Cents) : Cents := scaled eligiblePublic 85000 / 100000
def nationalShare (eligiblePublic : Cents) : Cents := eligiblePublic - euShare eligiblePublic

theorem nationalShare_bounds (x : Cents) :
    15 * x ≤ 100 * nationalShare x ∧ 100 * nationalShare x < 15 * x + 100 := by
  unfold nationalShare euShare scaled; unfold Cents at *; omega

/-! ## Art. 47 — alterations -/

/-- Alterations needing express decision: a single request per civil year, submitted at least 90
business days before the end of the operation, counted back from it («até 90 dias úteis antes do
final da vigência da operação»), save accepted exceptions.

Source: Portaria 190-B/2015 [anexo] art. 47 n.º 3 (vigor 2022-01-20); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def alterationRequestAdmissible (C : Cal) (requestsThisYear : Nat) (submission operationEnd : Nat)
    (exceptional : Bool) : Bool :=
  exceptional ||
    (decide (requestsThisYear ≤ 1) && decide (bizAfter C (submission - 1) 90 < operationEnd))

/-- For an operation that ends on Thursday 25 June 2026, a request on Sunday 15 February is too
late and one on Friday the 13th is in time. -/
example :
    let operationEnd := Date.toDays ⟨2026, 6, 25⟩
    let admissible := fun day : Date =>
      alterationRequestAdmissible Law.Prazos.pt 1 day.toDays operationEnd false
    admissible ⟨2026, 2, 15⟩ = false ∧ admissible ⟨2026, 2, 13⟩ = true := by decide +kernel

/-- Source: Portaria 190-B/2015 [anexo] art. 47 n.º 6 (vigor 2022-01-20). Alterations not needing express decision
are tacitly approved 30 business days after receipt of the communication. -/
def tacitlyApproved (C : Cal) (receipt today : Nat) : Bool := decide (bizAfter C receipt 30 ≤ today)

/-- Source: Portaria 190-B/2015 [anexo] art. 47 n.º 8 (vigor 2022-01-20). Multi-year applications: the unexecuted
part of a year's approved financing passes automatically to the next civil year. -/
def nextYearFinancing (approvedNext approvedThis executedThis : Cents) : Cents :=
  approvedNext + max 0 (approvedThis - executedThis)

/-! ## Art. 48 — final balance and annual information (Part II) -/

/-- Source: Portaria 190-B/2015 [anexo] art. 48 n.ºs 1–4 (vigor 1900-01-01). Final balance request due 45 b.d. after
the scheduled conclusion; decision within 45 b.d. of it, suspended by every request for clarifications. -/
def finalBalanceDecisionDeadline48 (C : Cal) (submission : Nat) (susp : List Nat) : Nat :=
  bizAfter C submission (45 + susp.foldl (· + ·) 0)

/-- Note: without suspensions the art. 48 decision deadline is strictly earlier than the art. 34 n.º 9 one. -/
theorem saldo_decision_48_before_34 (C : Cal) (s : Nat) :
    finalBalanceDecisionDeadline48 C s [] < finalBalanceDecisionDeadline34 C s [] := by
  unfold finalBalanceDecisionDeadline48 finalBalanceDecisionDeadline34 bizAfter suspendedOnce
  exact Law.Prazos.addC_strict _ _ (by decide)

/-- Source: Portaria 190-B/2015 [anexo] art. 48 n.ºs 5–7 (vigor 1900-01-01). Payment of the balance needs the
art. 20 n.º 4 conditions; multi-year beneficiaries must give the annual information by 31 March, otherwise payments
are blocked unless a justified reason is accepted. -/
def paymentAllowed48 (c : PaymentConditions) (multiYear : Bool) (infoGiven : Option Date) (year : Nat)
    (excused : Bool) : Bool :=
  let infoOk := !multiYear || excused || match infoGiven with
    | none => false
    | some d => decide (d.key ≤ (⟨year, 3, 31⟩ : Date).key)
  c.met && infoOk

/-! ## Art. 50 / 85-B — duration -/

inductive OpKind | acquisition | distribution

/-- Start of the operation: acquisition — the procurement act; distribution — the earlier of first final-recipient
registration and first receipt/delivery registered in SI FEAC. -/
def operationStart (k : OpKind) (procurementAct firstRegistration firstReceipt : Date) : Nat :=
  match k with
  | .acquisition => procurementAct.toDays
  | .distribution => min firstRegistration.toDays firstReceipt.toDays

/-- Source: Portaria 190-B/2015 [anexo] art. 50 n.ºs 1–3 (vigor 2021-02-06). Food-aid operations last at most 45
months from their start (n.º 2), unless an exceptional longer period is approved. -/
def durationOk50 (k : OpKind) (procAct firstReg firstRec : Date) (endD : Date) (approvedLonger : Bool) : Bool :=
  approvedLonger ||
    decide (endD.toDays ≤ (addMonths (Date.ofDays (operationStart k procAct firstReg firstRec)) 45).toDays)

/-- Source: Portaria 190-B/2015 [anexo] art. 85-B n.ºs 1–3 (vigor 2022-01-20). Electronic-card operations last at
most 24 months from the adjudication act (acquisition) or the earlier of first registration / first card delivery. -/
def durationOk85B (k : OpKind) (adjudication firstReg firstCard : Date) (endD : Date) (approvedLonger : Bool) :
    Bool :=
  approvedLonger ||
    decide (endD.toDays ≤ (addMonths (Date.ofDays (operationStart k adjudication firstReg firstCard)) 24).toDays)

/-! ## Art. 54 / 67 — alterations needing express decision -/

/-- More than 25 % above or below the approved number. -/
def changeAbove25 (approved proposed : Nat) : Bool :=
  decide (25 * approved < 100 * (proposed - approved)) || decide (25 * approved < 100 * (approved - proposed))

structure Alteration where
  productTypes : Bool          -- 54 2 a) / 67 2 e)
  individualPackages : Nat × Nat  -- 54 1 b): (approved, proposed)
  collectivePackages : Nat × Nat  -- 54 2 b)
  beneficiaryChange : Bool     -- 54 2 c) / 67 2 b)
  reinforcement : Bool         -- 54 2 d) / 67 2 f)
  postponedBeyond60 : Bool     -- 54 2 e) / 67 2 c)
  accompanyingChange : Bool    -- 67 2 d)

/-- Source: Portaria 190-B/2015 [anexo] art. 54 n.ºs 2–3 (vigor 2019-07-11). Acquisition operations: express decision
needed for a)–e); every other alteration (incl. individual packages ±25 %) is only communicated. -/
def needsExpressDecision54 (x : Alteration) : Bool :=
  x.productTypes || changeAbove25 x.collectivePackages.1 x.collectivePackages.2 || x.beneficiaryChange ||
    x.reinforcement || x.postponedBeyond60

/-- Source: Portaria 190-B/2015 [anexo] art. 67 n.ºs 2–3 (vigor 2021-02-06). Distribution operations: express decision
needed for b)–f); others only communicated. -/
def needsExpressDecision67 (x : Alteration) : Bool :=
  x.beneficiaryChange || x.postponedBeyond60 || x.accompanyingChange || x.productTypes || x.reinforcement

/-- An alteration that changes only the number of individual packages never needs an express decision under 54. -/
theorem individual_packages_only_communicated (a p : Nat) :
    needsExpressDecision54 ⟨false, (a, p), (0, 0), false, false, false, false⟩ = false := by
  simp [needsExpressDecision54, changeAbove25]

/-- Art. 36 n.º 10 b) and 54 n.º 2 e) agree: lapse by postponement iff the postponement needs an express decision
and was not authorised. -/
theorem lapse_iff_unauthorised_postponement (C : Cal) (today notif a ref s : Nat) (auth : Bool)
    (ha : ¬ bizAfter C notif 30 < a) :
    approvalLapses C today notif (some a) false ref s auth =
      (needsExpressDecision54 ⟨false, (0, 0), (0, 0), false, false, postponedBeyond60 C ref s, false⟩ && !auth) := by
  simp [approvalLapses, needsExpressDecision54, changeAbove25, ha]

/-! ## Art. 58 / 72 / 85-G — expense window -/

/-- Eligible expense days: from the 60th business day before the application («entre os 60 dias
úteis anteriores à data da apresentação da candidatura»), or an authorised earlier start, to 45
b.d. after the conclusion, or the authorised new final-balance date.

Source: Portaria 190-B/2015 [anexo] art. 58 n.ºs 3–5 (vigor 2019-07-11); art. 72 n.ºs 7–9 (vigor
2019-07-11); art. 85-G n.º 2 (vigor 2022-01-20); DL 4/2015 [anexo] art. 87 b), c) (vigor
1900-01-01). -/
def inExpenseWindow (C : Cal) (application conclusion expenseDay : Nat) (earlierStart newEnd : Option Nat) : Bool :=
  let startOk := match earlierStart with
    | some s => decide (s ≤ expenseDay)
    | none => decide (application ≤ bizAfter C expenseDay 60)
  startOk && decide (expenseDay ≤ newEnd.getD (bizAfter C conclusion 45))

/-- For an application on Friday 27 March 2026 the 60th business day before it is Friday 2 January.
An expense of that day is inside; one of the day before, a holiday, is outside. -/
example :
    let application := Date.toDays ⟨2026, 3, 27⟩
    let conclusion := Date.toDays ⟨2026, 12, 31⟩
    let inside := fun day : Date =>
      inExpenseWindow Law.Prazos.pt application conclusion day.toDays none none
    inside ⟨2026, 1, 2⟩ = true ∧ inside ⟨2026, 1, 1⟩ = false := by decide +kernel

/-- Source: Portaria 190-B/2015 [anexo] art. 72 n.º 4 (vigor 2019-07-11). Accompanying-measure flat amount only with
evidence of the measures with the final recipients. -/
def accompanyingAmount (acquisition : Cents) (evidence : Bool) : Cents :=
  if evidence then flatAmount acquisition rateAccompanying else 0

/-- Combined eligibility (33 n.º 2 with 58 / 72). -/
def expenseEligible (C : Cal) (application conclusion : Nat) (d : Date) (earlierStart newEnd : Option Nat) : Bool :=
  inGlobalWindow d && inExpenseWindow C application conclusion d.toDays earlierStart newEnd

theorem after_2023_ineligible (C : Cal) (a c : Nat) (d : Date) (es ne : Option Nat)
    (h : (⟨2023, 12, 31⟩ : Date).key < d.key) : expenseEligible C a c d es ne = false := by
  simp [expenseEligible, inGlobalWindow]
  intro _; omega

/-! ## Art. 59 / 73 / 85-G — advances and payment caps -/

/-- Source: Portaria 190-B/2015 [anexo] art. 59 n.º 2 (vigor 2019-07-11); art. 73 n.º 2 (vigor 1900-01-01);
art. 85-G n.º 4 (vigor 2022-01-20). Advance of `rate` (15 %, or 25 % for 85-G) of the financing approved for the
civil year, once the acceptance is submitted, the situation is regular and the start is communicated. -/
def advance (annualApproved : Cents) (rate : Rate) (accepted regular startCommunicated : Bool) : Cents :=
  if accepted && regular && startCommunicated then scaled annualApproved rate / 100000 else 0

def advanceRate : Rate := 15000
def advanceRateCards : Rate := 25000

/-- Source: Portaria 190-B/2015 [anexo] art. 59 n.ºs 3, 8 (vigor 2019-07-11); art. 73 n.º 3 (vigor 1900-01-01).
Reimbursement requests at least three months apart (59, unless a different minimum is authorised); 73 says quarterly. -/
def quarterlySpacingOk (last next : Date) (authorised : Bool) : Bool :=
  authorised || decide ((addMonths last 3).toDays ≤ next.toDays)

/-- Source: Portaria 190-B/2015 [anexo] art. 59 n.º 4 (vigor 2019-07-11). Advance + interim payments ≤ 85 % of the
approved total; 15 % balance after the final request. -/
def cap59 (total advances interim : Cents) : Bool := decide (100 * (advances + interim) ≤ 85 * total)

/-- Source: Portaria 190-B/2015 [anexo] art. 73 n.º 4 (vigor 1900-01-01). Interim payments ≤ 85 % of the approved
total; 15 % balance after the coordinator's final request. -/
def cap73 (total interim : Cents) : Bool := decide (100 * interim ≤ 85 * total)

/-- The 15 % balance. -/
def balance (total : Cents) : Cents := scaled total advanceRate / 100000

theorem cap59_leaves_saldo (total adv interim : Cents) (h : cap59 total adv interim = true) :
    100 * (adv + interim) + 100 * balance total ≤ 100 * total + 0 := by
  simp [cap59, balance, scaled, advanceRate] at *; unfold Cents at *; omega

/-- Finding (depends on the reading): if the advance is not deducted from the interim payments,
under 73 a single-year operation of 1000 € can receive the 15 % advance and 85 % interim payments
(100 %) before the 15 % balance, 115 % in all. If it is deducted, the total is 100 %. -/
theorem cap73_overrun :
    let total : Cents := 100000
    let adv := advance total advanceRate true true true
    cap73 total 85000 = true ∧ adv + 85000 + balance total = 115000 := by decide

/-- Source: Portaria 190-B/2015 [anexo] art. 59 n.º 6 (vigor 2019-07-11); art. 73 n.º 7 (vigor 1900-01-01). A change of
domicile or bank account not communicated within 30 business days suspends payments under art. 38. -/
def bankChangeSuspends (C : Cal) (change : Nat) (communicated : Option Nat) : Bool :=
  suspended38 C false false false (some change) communicated false

/-- Source: Portaria 190-B/2015 [anexo] art. 73 n.º 5 (vigor 1900-01-01). Reimbursements are processed only with
evidence of execution indicators, credentials of delivered products and accompanying measures. -/
def reimbursementProcessed73 (indicators credentials accompanying : Bool) : Bool :=
  indicators && credentials && accompanying

/-! ## Art. 62 / 65 / 68 — reception poles and partnerships -/

/-- Source: Portaria 190-B/2015 [anexo] art. 62 a) (vigor 1900-01-01); art. 65 n.º 5 (vigor 1900-01-01);
art. 68 c) (vigor 2018-08-21). Minimum number of final recipients. -/
def minRecipients : Nat := 150

inductive ProductKind | dry | chilled | frozen

/-- Source: Portaria 190-B/2015 [anexo] art. 62 c) (vigor 1900-01-01); art. 68 e) (vigor 2018-08-21). Storage
conditions: dry products dry/cool/ventilated without direct sun; chilled 3–8 °C; frozen at −18 °C or below. -/
def storageOk : ProductKind → Int → Bool → Bool
  | .dry, _, dryCoolNoSun => dryCoolNoSun
  | .chilled, t, _ => decide (3 ≤ t) && decide (t ≤ 8)
  | .frozen, t, _ => decide (t ≤ -18)

structure Pole where
  recipients : Nat
  meets27 : Bool                    -- art. 27 n.º 2 requirements
  capacities : Bool                 -- b), d), e)
  storage : List (ProductKind × Int × Bool)
  hasManager : Bool                 -- f)

/-- Source: Portaria 190-B/2015 [anexo] art. 62 (vigor 1900-01-01). Requirements of reception-pole beneficiaries from
the application date. -/
def poleEligible (p : Pole) : Bool :=
  p.meets27 && decide (minRecipients ≤ p.recipients) && p.capacities &&
    p.storage.all (fun (k, t, b) => storageOk k t b) && p.hasManager

/-- Source: Portaria 190-B/2015 [anexo] art. 65 n.ºs 2, 5 (vigor 1900-01-01). A partnership application covers ≥ 150
final recipients and its coordinator is the reception-pole partner. -/
def partnershipValid (applicationRecipients : Nat) (coordinatorIsPole : Bool) : Bool :=
  decide (minRecipients ≤ applicationRecipients) && coordinatorIsPole

/-- Source: Portaria 190-B/2015 [anexo] art. 68 c), e) (vigor 2018-08-21). Coordinator compliance: ≥ 150 recipients in
the partnership application and storage conditions met; the other duties are inputs. -/
def coordinatorCompliant (recipients : Nat) (storage : List (ProductKind × Int × Bool)) (otherDuties : Bool) : Bool :=
  decide (minRecipients ≤ recipients) && storage.all (fun (k, t, b) => storageOk k t b) && otherDuties

end Law.Acts.Portaria_190_B_2015.P013
