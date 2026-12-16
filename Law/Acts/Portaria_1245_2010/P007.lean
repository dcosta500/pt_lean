import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1245/2010 — PRODER support regulation (anexo), arts. 11–22: obligations, aid limits, procedure

All text from `data/dre.sqlite3`, Portaria 1245/2010 [anexo].

## Articles formalized
* art. 11 (beneficiaries' obligations): the checklist a)–m) as `Bool` inputs; the holding period of
  i) and j) (five years from the contract, or until the end of the operation if later); the lease /
  sale / encumbrance ban of j) unless previously authorised; payments through the specific account (l).
* art. 12: non-repayable grant at 100 %; cap 200 000 € per operation and 100 000 € per territory of
  anexo i.
* art. 13: calls announced at least 10 consecutive days before the submission period starts (n.º 1);
  the sending date is the submission date (n.º 2).
* art. 15: opinion within 90 working days of the end of the submission period (n.º 3); decision
  communicated within 15 working days of the opinion (n.º 4); missing documents / no answer are a
  ground for non-approval (n.º 2).
* art. 17: IFAP sends the contract within 10 working days of receiving the decision; the beneficiary
  returns it signed within 20 working days, under penalty of caducity (n.º 2).
* art. 18: start within 6 and conclude within 36 months of signature; extension only if authorised by
  the gestor in exceptional, justified cases.
* art. 19: proofs within 5 working days (n.º 2); accepted payment means (n.º 3); advance against a
  guarantee of 110 % (n.º 4); last instalment at least 20 % of the total eligible expense (n.º 5); at
  most four payment requests (n.º 6).
* art. 20: analysis report within 30 working days (n.º 1); missing elements a ground for non-approval
  (n.º 2).
* art. 21: payment within 10 working days of the expense authorisation, to the account of art. 11 l).
* art. 22: controls from the contract date, possibly unannounced; 10 working days to comment on the
  visit report (n.º 2).

## Modelling choices
* Periods in *dias úteis* are counted on an abstract working-day index; `calEnd` maps one to a calendar
  day with the CPA counting of `Law.Prazos.cpaEnd` (the portaria gives no counting rule of its own),
  for any holiday calendar. Consecutive days (art. 13) are plain calendar-day numbers.
* Periods in months/years use `Law.Prazos.addMonths`; dates are compared by `Date.key`.
* Judgment calls ("casos excepcionais e devidamente justificados", "quando se justifique", the gestor's
  authorisations) are `Bool` inputs.
* Art. 12: aid per territory = min(eligible cost, 100 000 €); total = min(sum, 200 000 €).
* Art. 19 n.º 6: an advance under n.º 4 is itself a "pedido de pagamento", so it counts towards the four.
* Art. 15 n.º 2 / art. 20 n.º 2 make missing documents a *ground* ("fundamento") for refusal, not an
  automatic refusal: `mayRefuse`.

## Theorems
* `territory_cap_binds_first`: with one or two territories the 200 000 € operation cap can never bind;
  it matters only for operations spanning three or more territories.
* `aid_le_cost`, `aid_le_cap`.
* `holding_end_is_five_years`: if the operation ends within the 36-month execution period of art. 18,
  the art. 11 i)/j) period is exactly the five years; the "termo da operação" branch is reachable only
  after an art. 18 n.º 2 extension.
* `decision_bound`: decision communicated at most 105 working days after the submission period closes.
* `contract_bound`: contract returned at most 30 working days after receipt of the gestor's decision.
* `earlier_instalments_le_80`: in a plan that pays out the total eligible expense, the instalments
  before the last total at most 80 %.

## Notes (not findings)
* art. 20 n.º 1 says "no prazo máximo de 30 úteis" (word "dias" missing); read as 30 working days.
* art. 15 n.º 4 counts from "o termo da data de emissão do parecer previsto no n.º 3"; the opinion is
  provided for in n.º 1 and its deadline in n.º 3. Harmless.
* art. 11 a)–h), m) and the referred obligations of DL 37-A/2008 are kept as compliance inputs; the
  DL 37-A/2008 provisions cited in arts. 13 and 17 are not formalized here.

## Left out
art. 13 n.º 1 choice of modality (gestor's decision); art. 15 n.º 1 content of the opinion and
ranking; art. 17 n.º 1; art. 20 n.ºs 3–5 (content, EU control criteria, communication to IFAP);
art. 22 n.º 1 reference to EU Regulations 65/2011 and 1698/2005.
-/

namespace Law.Acts.Portaria_1245_2010.P007

open Law Law.Prazos

/-- Working-day period `n` starting at calendar day `s` (`Date.toDays`), CPA counting, calendar `C`. -/
def calEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- `d1` is on or before `d2`. -/
def onOrBefore (d1 d2 : Date) : Bool := d1.key ≤ d2.key

/-! ## Art. 11 — obligations -/

/-- Source: Portaria 1245/2010 [anexo] art. 11 i) (vigor 1900-01-01). End of the holding period:
five years from the contract date, or the end of the operation if that comes later. -/
def holdingEnd (contract operationEnd : Date) : Date :=
  let five := addMonths contract 60
  if five.key < operationEnd.key then operationEnd else five

/-- Source: Portaria 1245/2010 [anexo] art. 11 j) (vigor 1900-01-01). A lease, sale or encumbrance
of co-financed equipment / installations on date `d` is allowed only after the holding period or with
prior authorisation of the PRODER managing authority. -/
def disposalAllowed (contract operationEnd d : Date) (priorAuthorisation : Bool) : Bool :=
  priorAuthorisation || (holdingEnd contract operationEnd).key < d.key

/-- Source: Portaria 1245/2010 [anexo] art. 11 i) (vigor 1900-01-01). Activity and legal conditions
must be kept on every date up to the end of the holding period. -/
def activityObligationBreached (contract operationEnd stopped : Date) : Bool :=
  onOrBefore stopped (holdingEnd contract operationEnd)

/-- Compliance inputs for the obligations of art. 11 (judgment / fact inputs). -/
structure Obligations where
  executesPerContract : Bool      -- a)
  followsGuidance : Bool          -- b)
  publicProcurement : Bool        -- c) (true when not applicable)
  publicisesAid : Bool            -- d)
  taxAndSocialSecurity : Bool     -- e)
  workSafety : Bool               -- f)
  accounting : Bool               -- g)
  separateAccounting : Bool       -- h)
  keepsActivity : Bool            -- i) (see `activityObligationBreached`)
  noUnauthorisedDisposal : Bool   -- j) (see `disposalAllowed`)
  allPaymentsViaAccount : Bool    -- l)
  mapsProvided : Bool             -- m)
  dl37A2008Obligations : Bool     -- proémio: obligations of DL 37-A/2008

/-- Source: Portaria 1245/2010 [anexo] art. 11 (vigor 1900-01-01). The beneficiary complies only if
every obligation a)–m), and those of DL 37-A/2008, is met. -/
def compliant (o : Obligations) : Bool :=
  o.executesPerContract && o.followsGuidance && o.publicProcurement && o.publicisesAid &&
  o.taxAndSocialSecurity && o.workSafety && o.accounting && o.separateAccounting &&
  o.keepsActivity && o.noUnauthorisedDisposal && o.allPaymentsViaAccount && o.mapsProvided &&
  o.dl37A2008Obligations

/-! ## Art. 12 — form and limits of the aid -/

/-- Source: Portaria 1245/2010 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Non-repayable grant at 100 %
(milli-percent). -/
def grantRate : Rate := 100000

/-- Source: Portaria 1245/2010 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Cap per operation, 200 000 €. -/
def operationCap : Cents := 20000000

/-- Source: Portaria 1245/2010 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Cap per territory of
anexo i, 100 000 €. -/
def territoryCap : Cents := 10000000

/-- Source: Portaria 1245/2010 [anexo] art. 12 n.ºs 1–2 (vigor 1900-01-01). Aid for the part of an
operation in one anexo-i territory: 100 % of the eligible cost, capped at 100 000 €. -/
def territoryAid (c : Cents) : Cents := min (max c 0 * grantRate / 100000) territoryCap

theorem territoryAid_le_cap (c : Cents) : territoryAid c ≤ territoryCap := by
  unfold territoryAid; exact Int.min_le_right _ _

theorem territoryAid_le_cost (c : Cents) (h : 0 ≤ c) : territoryAid c ≤ c := by
  unfold territoryAid grantRate
  rw [Int.max_eq_left h]
  refine Int.le_trans (Int.min_le_left _ _) ?_
  omega

/-- Source: Portaria 1245/2010 [anexo] art. 12 n.ºs 1–2 (vigor 1900-01-01). Aid for an operation
given the eligible cost in each anexo-i territory it covers: per-territory aid, capped at 200 000 €
per operation. -/
def aid (costs : List Cents) : Cents := min (costs.map territoryAid).sum operationCap

theorem aid_le_cap (costs : List Cents) : aid costs ≤ operationCap := by
  unfold aid; exact Int.min_le_right _ _

theorem sum_territoryAid_le (costs : List Cents) :
    (costs.map territoryAid).sum ≤ costs.length * territoryCap := by
  induction costs with
  | nil => simp
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    have := territoryAid_le_cap c
    unfold Cents at *
    push_cast; rw [Int.add_mul, Int.one_mul]; omega

/-- With at most two territories the per-territory caps already keep the aid at or below 200 000 €,
so the operation cap never bites; it only matters from three territories up. -/
theorem territory_cap_binds_first (costs : List Cents) (h : costs.length ≤ 2) :
    aid costs = (costs.map territoryAid).sum := by
  unfold aid
  have := sum_territoryAid_le costs
  have h2 : (costs.length : Int) * territoryCap ≤ operationCap := by
    unfold territoryCap operationCap Cents at *; omega
  exact Int.min_eq_left (Int.le_trans this h2)

/-- ... and with three territories it does bite. -/
theorem operation_cap_bites :
    aid [10000000, 10000000, 10000000] = operationCap := by decide

theorem aid_le_cost (costs : List Cents) (h : ∀ c ∈ costs, 0 ≤ c) : aid costs ≤ costs.sum := by
  unfold aid
  refine Int.le_trans (Int.min_le_left _ _) ?_
  induction costs with
  | nil => simp
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons]
    have hc := h c (List.mem_cons_self ..)
    have := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have := territoryAid_le_cost c hc
    unfold Cents at *
    omega

/-! ## Art. 13 — submission -/

/-- Source: Portaria 1245/2010 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The opening of the
submission period is announced at least 10 consecutive days before it starts (calendar day numbers). -/
def announcementOk (announceDay startDay : Nat) : Bool := announceDay + 10 ≤ startDay

/-- Source: Portaria 1245/2010 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The application counts as
submitted on the sending date of the electronic form, subject to electronic confirmation. -/
def submissionDate (sentOn : Date) (confirmed : Bool) : Option Date :=
  if confirmed then some sentOn else none

/-! ## Art. 15 — analysis and decision -/

/-- Source: Portaria 1245/2010 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Opinion within 90 working
days of the end of the submission period. -/
def opinionDays : Nat := 90

/-- Source: Portaria 1245/2010 [anexo] art. 15 n.º 4 (vigor 1900-01-01). The gestor's decision (after
hearing the management committee) is communicated within 15 working days of the opinion. -/
def communicationDays : Nat := 15

/-- Source: Portaria 1245/2010 [anexo] art. 15 n.ºs 3–4 (vigor 1900-01-01). Lawful timeline on the
working-day index (day 0 = end of the submission period). -/
def decisionTimelyOk (opinionDay communicatedDay : Nat) (committeeHeard : Bool) : Bool :=
  committeeHeard && opinionDay ≤ opinionDays && communicatedDay ≤ opinionDay + communicationDays

/-- Source: Portaria 1245/2010 [anexo] art. 15 n.º 2 (vigor 1900-01-01), also art. 20 n.º 2 (vigor
2011-06-10). Failing to deliver requested documents / elements, or not answering, is a ground on
which the request may be refused. -/
def mayRefuse (requested delivered answered : Bool) : Bool :=
  requested && (!delivered || !answered)

theorem decision_bound (o c : Nat) (h : decisionTimelyOk o c true = true) : c ≤ 105 := by
  simp [decisionTimelyOk, opinionDays, communicationDays] at h; omega

/-! ## Art. 17 — financing contract -/

/-- Source: Portaria 1245/2010 [anexo] art. 17 n.º 2 (vigor 1900-01-01). IFAP sends the contract
within 10 working days of receiving the gestor's decision. -/
def ifapSendDays : Nat := 10

/-- Source: Portaria 1245/2010 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The beneficiary has 20
working days to return it signed. -/
def returnDays : Nat := 20

/-- Source: Portaria 1245/2010 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The right to sign the
contract lapses if it is not returned signed within 20 working days of its receipt (index: working
days from receipt of the contract). -/
def rightLapsed (returnedOn : Option Nat) : Bool :=
  match returnedOn with
  | some d => returnDays < d
  | none => true

theorem contract_bound (sent returned : Nat) (h1 : sent ≤ ifapSendDays)
    (h2 : rightLapsed (some returned) = false) : sent + returned ≤ 30 := by
  simp [rightLapsed, returnDays, ifapSendDays] at *; omega

/-! ## Art. 18 — execution -/

/-- Source: Portaria 1245/2010 [anexo] art. 18 n.ºs 1–2 (vigor 1900-01-01). The operation must start
within 6 and finish within 36 months of signature, plus any extension (months) the gestor authorised
in an exceptional, justified case. -/
def startDeadline (signed : Date) (ext : Nat) (authorised : Bool) : Date :=
  addMonths signed (6 + if authorised then ext else 0)

def finishDeadline (signed : Date) (ext : Nat) (authorised : Bool) : Date :=
  addMonths signed (36 + if authorised then ext else 0)

/-- Source: Portaria 1245/2010 [anexo] art. 18 n.ºs 1–2 (vigor 1900-01-01). Execution on time. -/
def executionOk (signed started finished : Date) (extStart extFinish : Nat) (authorised : Bool) : Bool :=
  onOrBefore started (startDeadline signed extStart authorised) &&
  onOrBefore finished (finishDeadline signed extFinish authorised)

theorem min_day_le (t : Date) (y m : Nat) : min t.d (Date.daysInMonth y m) ≤ 31 := by
  have : Date.daysInMonth y m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  omega

/-- Interaction art. 11 i)/j) × art. 18: an operation finished within the unextended 36 months never
pushes the holding period beyond five years from the contract. -/
theorem holding_end_is_five_years (signed finished : Date)
    (h : onOrBefore finished (finishDeadline signed 0 false) = true) :
    holdingEnd signed finished = addMonths signed 60 := by
  simp only [onOrBefore, finishDeadline, decide_eq_true_eq] at h
  unfold holdingEnd
  have hk : (addMonths signed 36).key < (addMonths signed 60).key := by
    simp only [addMonths, Date.key]
    have e1 : (signed.m - 1 + 60) / 12 = (signed.m - 1 + 36) / 12 + 2 := by omega
    have e2 : (signed.m - 1 + 60) % 12 = (signed.m - 1 + 36) % 12 := by omega
    rw [e1, e2]
    have := min_day_le signed (signed.y + (signed.m - 1 + 36) / 12) ((signed.m - 1 + 36) % 12 + 1)
    have := min_day_le signed (signed.y + ((signed.m - 1 + 36) / 12 + 2)) ((signed.m - 1 + 36) % 12 + 1)
    omega
  simp only [Nat.add_zero, Bool.false_eq_true, if_false] at h
  have : ¬ (addMonths signed 60).key < finished.key := by omega
  simp [this]

/-! ## Art. 19 — payment requests -/

/-- Source: Portaria 1245/2010 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Proof of expenses delivered
within 5 working days of submitting the payment request. -/
def proofDays : Nat := 5
def proofsOnTime (deliveredDay : Nat) : Bool := deliveredDay ≤ proofDays

/-- Means of payment of an expense. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1245/2010 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Only expenses paid by bank
transfer, debit or cheque and proved by the bank statement are accepted. -/
def expenseAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  bankStatement && (m == .transfer || m == .debit || m == .cheque)

/-- Source: Portaria 1245/2010 [anexo] art. 19 n.º 4 (vigor 1900-01-01). An advance, if the contract
provides for it, requires a guarantee of 110 % of its amount. -/
def guaranteeRate : Rate := 110000
def advanceOk (inContract : Bool) (advance guarantee : Cents) : Bool :=
  inContract && decide (scaled advance guaranteeRate ≤ guarantee * 100000)

/-- Source: Portaria 1245/2010 [anexo] art. 19 n.ºs 5–6 (vigor 1900-01-01). A plan of payment
requests (in order) is valid if there are one to four of them and the last is at least 20 % of the
total eligible expense. -/
def lastShare : Rate := 20000
def maxRequests : Nat := 4
def planOk (totalEligible : Cents) (reqs : List Cents) : Bool :=
  match reqs.getLast? with
  | none => false
  | some last => decide (reqs.length ≤ maxRequests) && decide (scaled totalEligible lastShare ≤ last * 100000)

/-- In a valid plan that pays out exactly the total eligible expense, the instalments before the last
add up to at most 80 % of it. -/
theorem earlier_instalments_le_80 (total : Cents) (earlier : List Cents) (last : Cents)
    (h : planOk total (earlier ++ [last]) = true) (hs : earlier.sum + last = total) :
    earlier.sum * 100000 ≤ total * 80000 := by
  have hl : (earlier ++ [last]).getLast? = some last := by simp
  simp only [planOk, hl, scaled, lastShare, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  subst hs
  rw [Int.add_mul] at h2 ⊢
  unfold Cents at *
  omega

/-! ## Art. 20 — analysis of payment requests -/

/-- Source: Portaria 1245/2010 [anexo] art. 20 n.º 1 (vigor 2011-06-10). Analysis report within 30
working days of the payment request ("30 úteis" in the text). -/
def analysisDays : Nat := 30
def analysisOnTime (reportDay : Nat) : Bool := reportDay ≤ analysisDays

/-! ## Art. 21 — payments -/

/-- Source: Portaria 1245/2010 [anexo] art. 21 (vigor 1900-01-01). IFAP pays by bank transfer to the
specific account of art. 11 l), within 10 working days of the expense authorisation. -/
def paymentDays : Nat := 10
def paymentOk (byTransfer toSpecificAccount : Bool) (paidDay : Nat) : Bool :=
  byTransfer && toSpecificAccount && paidDay ≤ paymentDays

/-! ## Art. 22 — control -/

/-- Source: Portaria 1245/2010 [anexo] art. 22 n.º 1 (vigor 2011-06-10). The operation is subject to
control actions from the date the financing contract is signed. -/
def subjectToControl (contract d : Date) : Bool := onOrBefore contract d

/-- Source: Portaria 1245/2010 [anexo] art. 22 n.º 2 (vigor 2011-06-10). Controls may be unannounced;
the beneficiary has 10 working days from notification to comment on the visit report. -/
def commentDays : Nat := 10
def commentOnTime (commentDay : Nat) : Bool := commentDay ≤ commentDays

end Law.Acts.Portaria_1245_2010.P007
