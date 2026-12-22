import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1268/2009 — PRODER regulation on the conservation and improvement of plant genetic resources (anexo)

## Articles formalized
Anexo: arts. 7, 9, 10, 12, 14, 15, 16, 17, 18, 19, 20.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The aid of art. 10 is `rate × eligible` rounded down to
  the cent (the text does not say how to round), then capped at 250 000 €.
* Working-day periods ("dias úteis", arts. 14, 15, 17, 18, 19, 20) are counted with `Law.Prazos.addC` over the
  business days of a holiday calendar `C : Law.Prazos.Cal` (a parameter); days are `Date.toDays` numbers and the
  trigger day is excluded. The 10 "dias seguidos" of art. 12 n.º 1 are calendar days.
* Month periods (art. 16 n.º 1, the five years of art. 9 n.º 1 g)–h), the one year of art. 9 n.º 2 d)) use
  `Law.Prazos.addMonths` (corresponding day, clamped to the end of the month).
* Judgment calls are `Bool` inputs: coherence of the action plan, adequacy of the descriptions (art. 7 n.º 2),
  "casos excepcionais e devidamente justificados" (art. 16 n.º 2), the managing authority's prior authorisation
  (art. 9 n.º 1 h)), the aviso's extension of expense eligibility "dentro dos limites da elegibilidade temporal do
  programa" (art. 7 n.º 5).
* Art. 9 n.º 1 g) keeps the activity for five years "ou até ao termo da operação, se tal termo ultrapassar os cinco
  anos": the later of the two dates. Art. 9 n.º 1 h) omits the qualifier but is read the same way (`holdingEnd`).
* Art. 15 n.º 2: the beneficiary's 20 working days are counted from the receipt of the contract sent by IFAP.
* Art. 16 n.º 2 sets no limit to the extension: modelled as an optional new deadline granted by the gestor.

## Findings
* `last_instalment_impossible_if_measured_by_aid` (art. 17 n.º 5 with art. 10; depends on the
  reading): «devendo o montante da última prestação representar, pelo menos, 20 % da despesa total
  elegível da operação». Reading A: the amount is the aid paid in the last instalment. Then, for
  every operation whose total eligible expense exceeds 1 250 000 €, the condition cannot be met:
  the whole aid is capped at 250 000 € (art. 10 n.º 2), which is less than 20 % of that expense.
  Reading B: the amount is the expense covered by the last payment claim (`lastClaimOkB`). Then the
  condition can always be met (`last_claim_B_satisfiable`) and the defect disappears. Art. 17 n.º 2
  supports reading B: «O pedido de pagamento reporta-se às despesas efectivamente realizadas e
  pagas». No provision was found that chooses between the two.

## Notes (not findings)
* Art. 14 n.º 2 asks for the opinion of the «DGAR»; every other article (7, 18) names the DGADR. Drafting slip.
* Art. 20 n.ºs 2 and 3 are identical (save «da visita» / «de visita»): a duplicated paragraph, harmless.
* `start_and_plan_fit_five_years`: without an art. 16 n.º 2 extension, an operation started within six months of
  the contract and planned for at most 54 months (art. 7 n.º 2 a)) ends within 60 months, so the "termo da operação"
  alternative of art. 9 n.º 1 g)–h) only bites after an extension or amendment of the contract.
* Art. 7 n.º 4 does not say what happens to pre-application expenses when there was no earlier call; modelled with
  the closing date of the last call as a parameter.

## Left out
Art. 9 n.º 1 a)–f), i)–q) and n.º 2 a)–c) (qualitative obligations, kept as a checklist of `Bool`s
only where they condition something computed: q) is the account of art. 19), art. 14 n.ºs 1, 5
(competence and appraisal method), art. 18 n.ºs 3–6 (content of the report, visits under Reg. (UE)
65/2011, competence), art. 20 n.º 1 (controls under EU regulations).
-/

namespace Law.Acts.Portaria_1268_2009.P007

open Law Law.Prazos

/-! ## Art. 7 — eligibility of operations -/

/-- Operation typology of art. 7 n.º 1. -/
inductive Typology where
  /-- a) prospection, collection, characterisation, conservation of local varieties not yet inventoried by DGADR -/
  | localVarieties
  /-- b) improvement of already characterised varieties -/
  | improvement
  deriving DecidableEq, Repr

/-- An application for an operation. -/
structure Operation where
  typology : Option Typology
  /-- fits the objectives of art. 2 -/
  fitsObjectives : Bool
  /-- action plan with technical and financial coherence and an annualised budget per activity (n.º 2 a)) -/
  planCoherent : Bool
  /-- duration of the action plan, in months -/
  planMonths : Nat
  /-- detailed description of human resources, physical capacity, starting point and objectives (n.º 2 b)) -/
  resourcesDescribed : Bool
  /-- description of technical activities, deadlines and economic-valorisation actions (n.º 2 c)) -/
  activitiesDescribed : Bool
  /-- the plant species concerned are ornamental or forest species (n.º 3) -/
  ornamentalOrForest : Bool

/-- Source: Portaria 1268/2009 [anexo] art. 7 n.º 2 a) (vigor 2011-06-10). Action plan duration: 36 to 54 months. -/
def planDurationOk (months : Nat) : Bool := decide (36 ≤ months) && decide (months ≤ 54)

/-- Source: Portaria 1268/2009 [anexo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2011-06-10). An operation is eligible iff
it falls in typology a) or b) within the objectives of art. 2, presents the plan (36–54 months) and descriptions
of n.º 2, and does not concern ornamental or forest species. -/
def operationEligible (o : Operation) : Bool :=
  o.typology.isSome && o.fitsObjectives && o.planCoherent && planDurationOk o.planMonths &&
  o.resourcesDescribed && o.activitiesDescribed && !o.ornamentalOrForest

/-- Source: Portaria 1268/2009 [anexo] art. 7 n.º 4, n.º 5 (vigor 2011-06-10). An expense is temporally eligible if
made on or after the application, or before it but after the closing date of the last call / submission period;
exceptionally the aviso may extend eligibility back to `avisoFrom`, within the programme's limits. -/
def expenseTimeEligible (expense application lastClose : Date) (avisoFrom : Option Date)
    (withinProgramLimits : Bool) : Bool :=
  decide (application ≤ expense) || decide (lastClose < expense) ||
  (match avisoFrom with
   | some d => withinProgramLimits && decide (d ≤ expense)
   | none => false)

/-- Ornamental or forest species are excluded whatever else holds. -/
theorem ornamental_excluded (o : Operation) (h : o.ornamentalOrForest = true) :
    operationEligible o = false := by
  simp [operationEligible, h]

/-! ## Art. 9 — beneficiaries' obligations with a computable period -/

/-- Source: Portaria 1268/2009 [anexo] art. 9 n.º 1 g), h) (vigor 2010-08-28). The activity must be kept, and the
co-financed equipment not allocated, sold or encumbered without authorisation, for five years from the contract
or until the end of the operation if later. -/
def holdingEnd (contract opEnd : Date) : Date :=
  let five := addMonths contract 60
  if five < opEnd then opEnd else five

/-- Source: Portaria 1268/2009 [anexo] art. 9 n.º 1 h) (vigor 2010-08-28). A disposal of co-financed equipment on
`day` is lawful iff it is after the holding period or the managing authority authorised it beforehand. -/
def disposalLawful (contract opEnd day : Date) (priorAuthorisation : Bool) : Bool :=
  priorAuthorisation || decide (holdingEnd contract opEnd < day)

/-- Source: Portaria 1268/2009 [anexo] art. 9 n.º 2 d) (vigor 2010-08-28). The partnership manager presents the
evaluation report one year after the full receipt of the aid. -/
def evaluationReportDue (fullyReceived : Date) : Date := addMonths fullyReceived 12

/-- Article 16 n.º 1 and art. 7 n.º 2 a) in month units: start ≤ 6 months after signature, plan ≤ 54 months, so
(without extension) the operation ends at most 60 months — five years — after the contract. -/
theorem start_and_plan_fit_five_years (startOffset planMonths : Nat) (hs : startOffset ≤ 6)
    (hp : planDurationOk planMonths = true) : startOffset + planMonths ≤ 60 := by
  simp [planDurationOk] at hp; omega

/-! ## Art. 10 — form, level and limit of the aid -/

inductive Beneficiary where
  | publicEntity
  | publicPrivatePartnership
  deriving DecidableEq, Repr

/-- Source: Portaria 1268/2009 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Non-refundable incentive: 100 % of the
eligible expense for public entities, 80 % for public-private partnerships. -/
def aidRate : Beneficiary → Rate
  | .publicEntity => 100000
  | .publicPrivatePartnership => 80000

/-- Source: Portaria 1268/2009 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Limit per operation: 250 000 €. -/
def aidCap : Cents := 25000000

/-- Source: Portaria 1268/2009 [anexo] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Aid = rate × total eligible
expense (rounded down to the cent), capped at 250 000 €. -/
def aid (b : Beneficiary) (eligible : Cents) : Cents :=
  min (eligible * aidRate b / 100000) aidCap

theorem aid_le_cap (b : Beneficiary) (e : Cents) : aid b e ≤ aidCap := Int.min_le_right _ _

theorem aid_mono (b : Beneficiary) {e e' : Cents} (h : e ≤ e') : aid b e ≤ aid b e' := by
  unfold aid
  have : e * aidRate b / 100000 ≤ e' * aidRate b / 100000 := by
    apply Int.ediv_le_ediv (by decide)
    cases b <;> simp [aidRate] <;> unfold Cents at * <;> omega
  unfold Cents at *; omega

/-- The cap binds from 250 000 € of eligible expense for public entities and from 312 500 € for partnerships. -/
theorem cap_binds (b : Beneficiary) (e : Cents)
    (h : (b = .publicEntity ∧ 25000000 ≤ e) ∨ (b = .publicPrivatePartnership ∧ 31250000 ≤ e)) :
    aid b e = aidCap := by
  rcases h with ⟨rfl, h⟩ | ⟨rfl, h⟩ <;> simp only [aid, aidRate, aidCap] <;> unfold Cents at * <;> omega

/-! ## Art. 12 — submission of applications -/

/-- Source: Portaria 1268/2009 [anexo] art. 12 n.º 1 (vigor 2010-08-28). Opening periods must be announced at least
10 consecutive days before the start of the submission period. -/
def announcementOk (announced start : Date) : Bool := decide (announced.toDays + 10 ≤ start.toDays)

/-- Source: Portaria 1268/2009 [anexo] art. 12 n.º 2 (vigor 2010-08-28). The electronic form, once confirmed, is
presented on the date it was sent. -/
def applicationDate (sent : Date) (confirmed : Bool) : Option Date := if confirmed then some sent else none

/-! ## Art. 14 — appraisal and decision (working days) -/

/-- Source: Portaria 1268/2009 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The opinion on the technical and
financial coherence of the plans is due within 40 working days of the request. -/
def coherenceOpinionDue (C : Cal) (requested : Nat) : Nat := addC C.biz requested 40

/-- Source: Portaria 1268/2009 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Failure to deliver the requested documents,
or no answer, is a ground for non-approval. -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 1268/2009 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The secretariat's opinion is due within 60
working days of the end of the submission period. -/
def appraisalOpinionDue (C : Cal) (submissionEnd : Nat) : Nat := addC C.biz submissionEnd 60

/-- Source: Portaria 1268/2009 [anexo] art. 14 n.º 6 (vigor 1900-01-01). The gestor's decision (after hearing the
management committee) is communicated within 15 working days of the receipt of the opinion. -/
def decisionCommunicatedBy (C : Cal) (opinionReceived : Nat) : Nat := addC C.biz opinionReceived 15

/-! ## Art. 15 — financing contract -/

/-- Source: Portaria 1268/2009 [anexo] art. 15 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 working
days of receiving the gestor's decision. -/
def contractSentBy (C : Cal) (decisionReceived : Nat) : Nat := addC C.biz decisionReceived 10

/-- Source: Portaria 1268/2009 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The right to conclude the contract lapses
unless the signed contract is returned within 20 working days (counted from its receipt). -/
def contractRightLapsed (C : Cal) (contractReceived : Nat) (returned : Option Nat) : Bool :=
  match returned with
  | some r => decide (addC C.biz contractReceived 20 < r)
  | none => true

/-! ## Art. 16 — start of execution -/

/-- Source: Portaria 1268/2009 [anexo] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). Physical execution must start within
six months of the signature of the contract, unless the gestor, in exceptional and justified cases, extended the
deadline (`extendedTo`). -/
def startOnTime (signed start : Date) (extendedTo : Option Date) : Bool :=
  decide (start ≤ addMonths signed 6) ||
  (match extendedTo with
   | some d => decide (start ≤ d)
   | none => false)

/-! ## Art. 17 — payment requests -/

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Supporting documents are due at the
technical secretariat within five working days of the payment request. -/
def receiptsDue (C : Cal) (requested : Nat) : Nat := addC C.biz requested 5

inductive PaymentMethod where
  | bankTransfer
  | directDebit
  | chequeWithStatement
  | chequeWithoutStatement
  | cash
  deriving DecidableEq, Repr

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Only expenses paid by bank transfer, direct
debit or cheque proven by the bank statement are accepted. -/
def methodAccepted : PaymentMethod → Bool
  | .bankTransfer | .directDebit | .chequeWithStatement => true
  | .chequeWithoutStatement | .cash => false

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 4 (vigor 1900-01-01). An advance may be requested only if the
contract provides for it, against a guarantee of 110 % of the advance. -/
def advanceOk (providedInContract : Bool) (advance guarantee : Cents) : Bool :=
  providedInContract && decide (advance * 110 ≤ guarantee * 100)

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Reading A: the aid paid in the last
instalment is at least 20 % of the total eligible expense. -/
def lastInstalmentOkA (lastPaid totalEligible : Cents) : Bool := decide (totalEligible * 20 ≤ lastPaid * 100)

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Reading B: the expense covered by the last
payment claim is at least 20 % of the total eligible expense. -/
def lastClaimOkB (lastClaimExpense totalEligible : Cents) : Bool :=
  decide (totalEligible * 20 ≤ lastClaimExpense * 100)

/-- Source: Portaria 1268/2009 [anexo] art. 17 n.º 6 (vigor 1900-01-01). At most four payment requests per year, per
operation and beneficiary. -/
def requestsPerYearOk (n : Nat) : Bool := decide (n ≤ 4)

/-- Finding (reading A): above 1 250 000 € of eligible expense, no last instalment within the total aid can reach
20 % of the eligible expense. -/
theorem last_instalment_impossible_if_measured_by_aid (b : Beneficiary) (e last : Cents)
    (he : 125000000 < e) (hl : last ≤ aid b e) : lastInstalmentOkA last e = false := by
  have := aid_le_cap b e
  simp only [lastInstalmentOkA, aidCap, decide_eq_false_iff_not] at *
  unfold Cents at *; omega

/-- Reading B is always satisfiable: a last claim covering the remaining 20 % meets it. -/
theorem last_claim_B_satisfiable (e : Cents) : lastClaimOkB (e / 5 + 1) e = true := by
  simp only [lastClaimOkB, decide_eq_true_eq]; unfold Cents at *; omega

/-! ## Arts. 18–20 — analysis, payment, control -/

/-- Source: Portaria 1268/2009 [anexo] art. 18 n.º 1, n.º 2 (vigor 2011-06-10). The analysis report on a payment
request is due within 30 working days of its presentation (missing complementary elements are a ground for
non-approval, as in `nonApprovalGround`). -/
def paymentAnalysisDue (C : Cal) (presented : Nat) : Nat := addC C.biz presented 30

/-- Source: Portaria 1268/2009 [anexo] art. 19 (vigor 1900-01-01). IFAP pays by bank transfer to the operation's
specific account (art. 9 n.º 1 q)) within 10 working days of the expense authorisation. -/
def paymentLawful (C : Cal) (authorised paid : Nat) (toSpecificAccount : Bool) : Bool :=
  toSpecificAccount && decide (paid ≤ addC C.biz authorised 10)

/-- Source: Portaria 1268/2009 [anexo] art. 20 n.º 2, n.º 3 (vigor 2011-06-10). Controls may be unannounced; the
beneficiary may comment on the visit report within 10 working days of notification. -/
def controlReplyDue (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

end Law.Acts.Portaria_1268_2009.P007
