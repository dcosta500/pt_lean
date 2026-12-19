import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 820/2008 — PRODER irrigation-infrastructure support regulation (anexo), arts. 7–21

All text from `data/dre.sqlite3`, Portaria 820/2008 [anexo].

## Articles formalized
* art. 7: eligibility — investment plan ending no later than 31 Dec 2013 (n.º 1 a)); VAB above
  550 €/ha/year for the area to benefit, with crop plans meeting the environmental (AIA) conditions
  (n.º 1 b)); time-eligibility of expenses before the application (n.º 2), with the aviso's
  exceptional extension (n.º 3).
* art. 8: eligible expense categories a)–n) ("designadamente": open list, so `other` is a judgment
  input); expropriations and compensation capped at 10 % of the approved eligible value (c)).
* art. 9: obligations a)–n) as compliance inputs; the lock period of j) (five years from the contract,
  or until the end of the operation if later, unless previously authorised); document retention of l)
  (until three years after the closing of PRODER).
* art. 10: non-repayable grant, at most 100 % of the eligible investment.
* art. 11: four selection criteria scored 0–5, total at most 20; requests scoring below 10 are not
  approved.
* art. 12: sending date = submission date (n.º 1); periods announced at least 10 consecutive days
  before they open (n.º 2).
* art. 13: opinion within 90 working days of receipt (n.º 4); missing documents / no answer a ground
  for non-approval (n.º 2).
* art. 14: the Minister's decision is notified by the gestor within 5 working days of its receipt.
* art. 15: IFAP sends the contract within 10 working days of the notification; the beneficiary has
  20 working days to return it signed, under penalty of caducity (n.º 2).
* art. 16: physical execution starts within 6 months of signature; ends on the plan's date, never
  after 31 Dec 2013 (n.º 2); extension only if authorised in exceptional, justified cases (n.º 3).
* art. 18: proofs within 5 working days (n.º 2); accepted payment means (n.º 3); advance against a
  guarantee of 110 % (n.º 4); last instalment at least 5 % of the total eligible expense (n.º 5).
* art. 19: analysis report within 30 working days of the payment request (n.º 1); missing elements a
  ground for non-approval (n.º 2).
* art. 20: payment within 10 working days of the expense authorisation, to the account of art. 9 m)
  (n.º 1); proportional reduction when the final eligible investment is below the approved one (n.º 2).
* art. 21: controls from the contract date, possibly unannounced; 10 working days to comment on the
  visit report (n.º 2).

## Modelling choices
* Periods in *dias úteis* are counted on a working-day index (day 0 = the trigger); `calEnd` maps one
  to a calendar day with `Law.Prazos.cpaEnd` for any holiday calendar (the portaria gives no counting
  rule of its own). Consecutive days (art. 12) are plain calendar-day numbers (`Date.toDays`).
* Months/years use `Law.Prazos.addMonths`; dates are compared by `Date.key`.
* Money amounts are non-negative, so `Nat` cents are used where division is involved (art. 8 c),
  art. 20 n.º 2); the statute gives no rounding, integer division rounds down.
* Art. 7 n.º 1 b): VAB per hectare is the total yearly VAB of the area to benefit divided by its area;
  area in m², compared by cross-multiplication (no rounding).
* Art. 7 n.º 2: "após a data de encerramento" read strictly (the closing day itself is excluded).
* Judgment calls (environmental conditions, "quando se justifique", "casos excepcionais e devidamente
  justificados", the managing authority's authorisations) are `Bool` inputs.

## Theorems
* `approval_needs_two_criteria`: with each criterion capped at 5, the 10-point floor of art. 11 n.º 3
  can be met only if at least two criteria score; `score_le_20` (the 20-point total of n.º 2 is exactly
  4 × 5).
* `earlier_instalments_le_95`: in a plan paying out the total eligible expense, the instalments before
  the last total at most 95 %.
* `adjusted_le_final`: with the 100 % ceiling of art. 10, the art. 20 n.º 2 reduction keeps the grant
  at or below the investment actually made; `adjusted_le_approved`.
* `lock_ge_five_years`, `lock_ge_operation_end`.
* `contract_bound`: contract back at most 30 working days after the notification (art. 15 n.º 2).
* `late_contract_start_window_past_cap`: for a contract signed on 1 Jul 2013 the six-month start
  window of art. 16 n.º 2 ends after the 31 Dec 2013 final date, so without an n.º 3 extension the
  start deadline no longer binds; the final date does.

## Notes (not findings)
* No deadline is set for the Minister's decision (art. 13 n.º 5, art. 14): the opinion (90 working
  days) and the notification (5 working days after receipt of the decision) are bounded, the decision
  in between is not, so the submission-to-contract chain has no overall bound.
* Art. 13 n.º 4 counts from the "recepção" of the request, art. 12 n.º 1 fixes its "apresentação" at
  the sending date; for the electronic form these coincide in practice.
* Art. 15 n.º 2 does not say from when the 20 working days run; read as from receipt of the contract.
* Art. 16 n.º 3 allows extending "os prazos estabelecidos no número anterior", which literally includes
  the 31 Dec 2013 limit also stated in art. 7 n.º 1 a) for the plan; the extension is an authorised,
  exceptional exception, so this is modelled (flag `extended`) rather than reported.
* Art. 8 c): the 10 % cap is computed on the "valor elegível aprovado da operação", which itself
  includes the capped expropriations; the input is the approved value as fixed in the decision.
* The DL 37-A/2008 provisions cited (arts. 9, 12, 15), the EU Regulations cited (arts. 19, 21), the
  objectives of art. 2 (art. 7 n.º 1) and the Autoridade Nacional do Regadio cost table (art. 11 b))
  are not formalized here. The scoring of each art. 11 factor (how a value maps to 0–5) is not in the
  text: the points are inputs.

## Left out
art. 12 n.º 2 choice of modality (gestor's decision); art. 13 n.ºs 1, 3, 5 (content of the opinion,
outside opinions, proposal to the Minister); art. 15 n.º 1 (parties); art. 16 n.º 1 (applicable
legislation); art. 19 n.ºs 3–5 (content, EU visit criteria, communication to IFAP).
-/

namespace Law.Acts.Portaria_820_2008.P007

open Law Law.Prazos

/-- Working-day period `n` starting at calendar day `s` (`Date.toDays`), CPA counting, calendar `C`. -/
def calEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- `d1` is on or before `d2`. -/
def onOrBefore (d1 d2 : Date) : Bool := d1.key ≤ d2.key

/-! ## Art. 7 — eligibility of operations -/

/-- Source: Portaria 820/2008 [anexo] art. 7 n.º 1 a) (vigor 2011-06-10). End of the PRODER period,
31 December 2013: the investment plan may not go beyond it. -/
def proderEnd : Date := ⟨2013, 12, 31⟩

/-- Source: Portaria 820/2008 [anexo] art. 7 n.º 1 b) (vigor 2011-06-10). VAB floor, 550 €/ha/year
(cents). -/
def vabFloorPerHa : Nat := 55000

/-- Source: Portaria 820/2008 [anexo] art. 7 n.º 1 a)–b) (vigor 2011-06-10). An investment project is
eligible if it fits the objectives of art. 2, its plan ends by 31 Dec 2013, and the yearly VAB of the
area to benefit (cents) is above 550 € per hectare (area in m²), obtained by crop plans meeting the
environmental (AIA) conditions. -/
def operationEligible (fitsObjectives : Bool) (planEnd : Date) (vabYear areaM2 : Nat)
    (environmentalConditionsMet : Bool) : Bool :=
  fitsObjectives && onOrBefore planEnd proderEnd &&
  decide (vabFloorPerHa * areaM2 < vabYear * 10000) && environmentalConditionsMet

/-- Source: Portaria 820/2008 [anexo] art. 7 n.ºs 2–3 (vigor 2011-06-10). An expense made on `d` is
time-eligible if made on or after the application date, or before it but strictly after the closing of
the last call / application period it relates to; the aviso may exceptionally move the start of
eligibility earlier (`avisoStart`), within the programme's time limits. -/
def expenseTimeEligible (d application lastClosing : Date) (avisoStart : Option Date) : Bool :=
  onOrBefore application d || lastClosing.key < d.key ||
  (match avisoStart with
   | some a => onOrBefore a d
   | none => false)

/-! ## Art. 8 — eligible expenses -/

/-- Expense categories of art. 8 (the list is non-exhaustive: "designadamente"). -/
inductive Expense
  | studies                 -- a)
  | works                   -- b) i)–viii)
  | expropriation           -- c)
  | supervision             -- d)
  | testing                 -- e)
  | technicalImprovement    -- f)
  | gis                     -- g)
  | waterMonitoring         -- h)
  | impactMitigation        -- i)
  | landscaping             -- j)
  | damSafety               -- l)
  | irrigationPromotion     -- m)
  | priceRevision           -- n)
  | other                   -- not listed
  deriving DecidableEq, Repr

/-- Source: Portaria 820/2008 [anexo] art. 8 (vigor 2013-08-08). Listed categories are eligible; an
unlisted one only if judged of the same kind (`otherAccepted`), as the list is "designadamente". -/
def expenseEligible (e : Expense) (otherAccepted : Bool) : Bool :=
  match e with
  | .other => otherAccepted
  | _ => true

/-- Source: Portaria 820/2008 [anexo] art. 8 c) (vigor 2013-08-08). Expropriations and compensation
needed for the works are eligible up to 10 % of the approved eligible value of the operation (cents). -/
def eligibleExpropriation (claimed approvedEligible : Nat) : Nat :=
  min claimed (approvedEligible / 10)

theorem eligibleExpropriation_le (c a : Nat) : 10 * eligibleExpropriation c a ≤ a := by
  unfold eligibleExpropriation; have := Nat.min_le_right c (a / 10); omega

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 820/2008 [anexo] art. 9 j) (vigor 2010-08-28). End of the lock period: five years
from the contract date, or the end of the operation if that comes later. -/
def lockEnd (contract operationEnd : Date) : Date :=
  let five := addMonths contract 60
  if five.key < operationEnd.key then operationEnd else five

/-- Source: Portaria 820/2008 [anexo] art. 9 j) (vigor 2010-08-28). Leasing, selling or encumbering
co-financed equipment / installations on `d` is allowed only after the lock period or with prior
authorisation of the managing authority. -/
def disposalAllowed (contract operationEnd d : Date) (priorAuthorisation : Bool) : Bool :=
  priorAuthorisation || (lockEnd contract operationEnd).key < d.key

theorem lock_ge_five_years (c e : Date) : (addMonths c 60).key ≤ (lockEnd c e).key := by
  simp only [lockEnd]; split <;> omega

theorem lock_ge_operation_end (c e : Date) : e.key ≤ (lockEnd c e).key := by
  simp only [lockEnd]; split <;> omega

/-- Source: Portaria 820/2008 [anexo] art. 9 l) (vigor 2010-08-28). Original documents must be kept
until three years after the closing date of PRODER (a parameter). -/
def retentionEnd (proderClosing : Date) : Date := addMonths proderClosing 36

def retentionBreached (proderClosing discarded : Date) : Bool :=
  onOrBefore discarded (retentionEnd proderClosing)

/-- Compliance inputs for art. 9 a)–n). -/
structure Obligations where
  executesPerContract : Bool      -- a)
  publicProcurement : Bool        -- b) (true when not applicable)
  publicisesAid : Bool            -- c)
  taxAndSocialSecurity : Bool     -- d)
  workSafety : Bool               -- e)
  accounting : Bool               -- f)
  keepsActivity : Bool            -- g) until the end of the operation
  reportsChanges : Bool           -- h)
  separateAccounting : Bool       -- i)
  noUnauthorisedDisposal : Bool   -- j) (see `disposalAllowed`)
  keepsDocuments : Bool           -- l) (see `retentionBreached`)
  allPaymentsViaAccount : Bool    -- m)
  ensuresManagement : Bool        -- n)
  dl37A2008Obligations : Bool     -- proémio

/-- Source: Portaria 820/2008 [anexo] art. 9 (vigor 2010-08-28). The beneficiary complies only if every
obligation a)–n), and those of DL 37-A/2008, is met. -/
def compliant (o : Obligations) : Bool :=
  o.executesPerContract && o.publicProcurement && o.publicisesAid && o.taxAndSocialSecurity &&
  o.workSafety && o.accounting && o.keepsActivity && o.reportsChanges && o.separateAccounting &&
  o.noUnauthorisedDisposal && o.keepsDocuments && o.allPaymentsViaAccount && o.ensuresManagement &&
  o.dl37A2008Obligations

/-! ## Art. 10 — form and level of the aid -/

/-- Source: Portaria 820/2008 [anexo] art. 10 (vigor 1900-01-01). Non-repayable grant of at most 100 %
of the eligible investment (cents). -/
def grantOk (grant eligibleInvestment : Nat) : Bool := grant ≤ eligibleInvestment

/-! ## Art. 11 — selection -/

/-- Points of the four factors a)–d) of art. 11 n.º 1. -/
structure Scores where
  agriValue : Nat       -- a)
  costs : Nat           -- b)
  targets : Nat         -- c)
  complementarity : Nat -- d)

/-- Source: Portaria 820/2008 [anexo] art. 11 n.º 2 (vigor 2010-08-28). Each criterion on a 0–5 scale. -/
def maxPoints : Nat := 5
def Scores.valid (s : Scores) : Bool :=
  s.agriValue ≤ maxPoints && s.costs ≤ maxPoints && s.targets ≤ maxPoints && s.complementarity ≤ maxPoints
def Scores.total (s : Scores) : Nat := s.agriValue + s.costs + s.targets + s.complementarity

/-- Source: Portaria 820/2008 [anexo] art. 11 n.ºs 1, 3 (vigor 2010-08-28). An eligible request with a
total below 10 is not approved. -/
def minScore : Nat := 10
def mayBeApproved (eligible : Bool) (s : Scores) : Bool := eligible && s.valid && decide (minScore ≤ s.total)

theorem score_le_20 (s : Scores) (h : s.valid = true) : s.total ≤ 20 := by
  simp [Scores.valid, Scores.total, maxPoints] at *; omega

/-- Approval needs at least two non-zero criteria: no single criterion (max 5) reaches the floor. -/
theorem approval_needs_two_criteria (e : Bool) (s : Scores) (h : mayBeApproved e s = true) :
    ¬ (s.costs = 0 ∧ s.targets = 0 ∧ s.complementarity = 0) ∧
    ¬ (s.agriValue = 0 ∧ s.targets = 0 ∧ s.complementarity = 0) ∧
    ¬ (s.agriValue = 0 ∧ s.costs = 0 ∧ s.complementarity = 0) ∧
    ¬ (s.agriValue = 0 ∧ s.costs = 0 ∧ s.targets = 0) := by
  simp [mayBeApproved, Scores.valid, Scores.total, maxPoints, minScore] at h; omega

/-! ## Art. 12 — submission -/

/-- Source: Portaria 820/2008 [anexo] art. 12 n.º 1 (vigor 2010-08-28). The request counts as submitted
on the sending date of the electronic form, subject to electronic confirmation. -/
def submissionDate (sentOn : Date) (confirmed : Bool) : Option Date :=
  if confirmed then some sentOn else none

/-- Source: Portaria 820/2008 [anexo] art. 12 n.º 2 (vigor 2010-08-28). Submission periods are announced
at least 10 consecutive days before they open (calendar day numbers). -/
def announcementOk (announceDay startDay : Nat) : Bool := announceDay + 10 ≤ startDay

/-! ## Art. 13 — analysis -/

/-- Source: Portaria 820/2008 [anexo] art. 13 n.º 4 (vigor 2010-08-28). Opinion within 90 working days
of receipt of the request (working-day index from receipt). -/
def opinionDays : Nat := 90
def opinionOnTime (opinionDay : Nat) : Bool := opinionDay ≤ opinionDays

/-- Source: Portaria 820/2008 [anexo] art. 13 n.º 2 (vigor 2010-08-28), also art. 19 n.º 2 (vigor
2011-06-10). Not delivering requested documents / elements, or not answering, is a ground on which the
request may be refused. -/
def mayRefuse (requested delivered answered : Bool) : Bool :=
  requested && (!delivered || !answered)

/-! ## Art. 14 — decision -/

/-- Source: Portaria 820/2008 [anexo] art. 14 (vigor 1900-01-01). The Minister's decision is notified
to the applicants by the gestor within 5 working days of its receipt (index from receipt). -/
def notificationDays : Nat := 5
def notificationOnTime (notifiedDay : Nat) : Bool := notifiedDay ≤ notificationDays

/-! ## Art. 15 — financing contract -/

/-- Source: Portaria 820/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). IFAP sends the contract within
10 working days of the gestor's notification of the decision. -/
def ifapSendDays : Nat := 10

/-- Source: Portaria 820/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The beneficiary has 20 working
days (index from receipt of the contract) to return it signed; otherwise the right to sign lapses. -/
def returnDays : Nat := 20
def rightLapsed (returnedOn : Option Nat) : Bool :=
  match returnedOn with
  | some d => returnDays < d
  | none => true

theorem contract_bound (sent returned : Nat) (h1 : sent ≤ ifapSendDays)
    (h2 : rightLapsed (some returned) = false) : sent + returned ≤ 30 := by
  simp [rightLapsed, returnDays, ifapSendDays] at *; omega

/-! ## Art. 16 — execution -/

/-- Source: Portaria 820/2008 [anexo] art. 16 n.ºs 2–3 (vigor 1900-01-01). Physical execution must
start within 6 months of signature and end by the date of the investment plan, never after 31 Dec 2013;
the managing authority may, in exceptional and justified cases, extend these periods (`extended`, with
the new dates). -/
def startDeadline (signed : Date) : Date := addMonths signed 6

def finalDeadline : Date := ⟨2013, 12, 31⟩

def executionOk (signed started finished planEnd : Date)
    (extended : Option (Date × Date)) : Bool :=
  match extended with
  | some (newStart, newEnd) => onOrBefore started newStart && onOrBefore finished newEnd
  | none =>
    onOrBefore started (startDeadline signed) && onOrBefore finished planEnd &&
    onOrBefore finished finalDeadline

/-- A contract signed on 1 Jul 2013 has a start window ending after the final date of 31 Dec 2013. -/
theorem late_contract_start_window_past_cap :
    finalDeadline.key < (startDeadline ⟨2013, 7, 1⟩).key := by decide

/-! ## Art. 18 — payment requests -/

/-- Source: Portaria 820/2008 [anexo] art. 18 n.º 1 (vigor 2010-08-28). The payment request counts as
presented on the sending date of the electronic form, subject to electronic confirmation. -/
def paymentRequestDate (sentOn : Date) (confirmed : Bool) : Option Date :=
  if confirmed then some sentOn else none

/-- Source: Portaria 820/2008 [anexo] art. 18 n.º 2 (vigor 2010-08-28). Proof of expenses (and the
procurement file of art. 9 b), when applicable) delivered within 5 working days. -/
def proofDays : Nat := 5
def proofsOnTime (deliveredDay : Nat) : Bool := deliveredDay ≤ proofDays

/-- Means of payment of an expense. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 820/2008 [anexo] art. 18 n.º 3 (vigor 2010-08-28). Only expenses paid by bank
transfer, debit or cheque, proved by the bank statement, are accepted. -/
def expenseAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  bankStatement && (m == .transfer || m == .debit || m == .cheque)

/-- Source: Portaria 820/2008 [anexo] art. 18 n.º 4 (vigor 2010-08-28). An advance, where the contract
provides for it, requires a guarantee of 110 % of its amount. -/
def guaranteeRate : Rate := 110000
def advanceOk (inContract : Bool) (advance guarantee : Cents) : Bool :=
  inContract && decide (scaled advance guaranteeRate ≤ guarantee * 100000)

/-- Source: Portaria 820/2008 [anexo] art. 18 n.º 5 (vigor 2010-08-28). The last instalment is at least
5 % of the total eligible expense of the operation. -/
def lastShare : Rate := 5000
def lastInstalmentOk (totalEligible last : Cents) : Bool :=
  decide (scaled totalEligible lastShare ≤ last * 100000)

/-- In a plan paying out the total eligible expense, the instalments before the last add up to at most
95 % of it. -/
theorem earlier_instalments_le_95 (total earlier last : Cents)
    (h : lastInstalmentOk total last = true) (hs : earlier + last = total) :
    earlier * 100000 ≤ total * 95000 := by
  simp only [lastInstalmentOk, scaled, lastShare, decide_eq_true_eq] at h
  subst hs
  unfold Cents at *
  rw [Int.add_mul] at h ⊢
  omega

/-! ## Art. 19 — analysis of payment requests -/

/-- Source: Portaria 820/2008 [anexo] art. 19 n.º 1 (vigor 2011-06-10). Analysis report within 30
working days of the presentation of the payment request. -/
def analysisDays : Nat := 30
def analysisOnTime (reportDay : Nat) : Bool := reportDay ≤ analysisDays

/-! ## Art. 20 — payment -/

/-- Source: Portaria 820/2008 [anexo] art. 20 n.º 1 (vigor 1900-01-01). IFAP pays by bank transfer to
the account of art. 9 m), within 10 working days of the expense authorisation. -/
def paymentDays : Nat := 10
def paymentOk (byTransfer toSpecificAccount : Bool) (paidDay : Nat) : Bool :=
  byTransfer && toSpecificAccount && paidDay ≤ paymentDays

/-- Source: Portaria 820/2008 [anexo] art. 20 n.º 2 (vigor 1900-01-01). If the final eligible
investment is below the approved one, the grant is reduced in proportion (cents, rounded down). -/
def adjustedGrant (grant approvedInv finalInv : Nat) : Nat :=
  if finalInv < approvedInv then grant * finalInv / approvedInv else grant

theorem adjusted_le_approved (g a f : Nat) : adjustedGrant g a f ≤ g := by
  unfold adjustedGrant
  split
  · rename_i h
    apply Nat.div_le_of_le_mul; rw [Nat.mul_comm a g]; exact Nat.mul_le_mul_left g (Nat.le_of_lt h)
  · exact Nat.le_refl _

/-- Art. 10 × art. 20 n.º 2: a grant within the 100 % ceiling stays within the investment actually
made after the reduction. -/
theorem adjusted_le_final (g a f : Nat) (h10 : grantOk g a = true) (hf : f < a) :
    adjustedGrant g a f ≤ f := by
  simp only [grantOk, decide_eq_true_eq] at h10
  simp only [adjustedGrant, hf, if_true]
  apply Nat.div_le_of_le_mul
  exact Nat.mul_le_mul_right f h10

/-! ## Art. 21 — control -/

/-- Source: Portaria 820/2008 [anexo] art. 21 n.º 1 (vigor 2011-06-10). The operation is subject to
control actions from the date the financing contract is signed. -/
def subjectToControl (contract d : Date) : Bool := onOrBefore contract d

/-- Source: Portaria 820/2008 [anexo] art. 21 n.º 2 (vigor 2011-06-10). Controls may be unannounced;
the beneficiary has 10 working days from notification to comment on the visit report. -/
def commentDays : Nat := 10
def commentOnTime (commentDay : Nat) : Bool := commentDay ≤ commentDays

end Law.Acts.Portaria_820_2008.P007
