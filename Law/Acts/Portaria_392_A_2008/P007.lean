import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 392-A/2008, Regulamento anexo: GAL recognition, management body, ELD changes and the
# "funcionamento dos GAL" support (arts. 3, 4, 7, 9, 10, 15, 17-22, 25)

## Articles formalized
3 (who may be recognised as GAL; private partners > 50 %), 4 n.º 2 (two days' prior disclosure of the
concurso), 7 (management body: odd, ≥ 5, quorum with private majority, changes), 9 (obligations of the GAL,
annual report by 31 March), 10 (windows and thresholds for ELD changes), 15 (100 % grant up to 20 % of the
ELD public expenditure; component split 60/40), 17, 18, 20, 21, 22 (business-day deadlines), 19 (payment
requests: proofs, accepted payment means, advances and guarantees, last request by 3 January), 25 (15 %
efficiency reserve and its allocation windows).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`, 1 % = 1000); shares are compared exactly by
  cross-multiplication (`x * 100000 ≤ total * r`), with no rounding (the statute gives none).
* Day deadlines in "dias úteis" are counted with `Law.Prazos.addC C.biz` (start day excluded, weekdays that are
  not holidays), parametric in the calendar `C`; days are `Date.toDays` numbers. The statute does not say
  which counting regime applies beyond "dias úteis"; this is the plain business-day reading.
* Art. 3: the legal form (n.º 1), the written partnership with an EG of that form (n.º 2) and the ratification
  of the EG by all members in the contrato de parceria (n.º 3) are encoded; representation of the sectors
  (n.º 4, "nomeadamente") is a `Bool` input. "Mais de 50 %" is strict: `2 * private > total`.
* Art. 4 n.º 2: "com a antecedência de dois dias (seguidos)" read as: disclosure at least two calendar days
  before the publicity of the aviso (`disclosure + 2 ≤ publicity`).
* Art. 7 n.º 3: "encontrando-se os representantes privados em maioria" read as a strict majority of the
  members present. Art. 7 n.º 2 "inclui ainda um representante da EG" admits two readings: the EG
  representative counts towards the odd number of n.º 1 (`organOk`), or is added to it; under the additive
  reading the total is even (`eg_additive_total_even`). Note, not a finding: both readings are workable.
* Art. 7 n.º 5: a change of composition must keep the proportionality (`Bool`) and the > 50 % private
  representation of art. 3 n.º 5, applied to the body.
* Art. 9: judgment-only duties are `Bool` inputs; al. q) (report by 31 March of each year on the previous
  calendar year) and al. r) (no lease/sale/charge of co-financed equipment before the end of PRODER without
  prior authorisation) are decided.
* Art. 10 n.º 4: the threshold is "não ultrapassar 10 %" vs "exceder 10 %" of the year's programmed public
  expenditure: exactly 10 % stays with the GAL body (`tier_boundary`), and the two tiers partition all cases.
* Art. 15 n.ºs 2-3: since the two components make up the whole measure, "componente um ≤ 60 %" and
  "componente dois ≥ 40 %" are the same condition (`comp_conditions_equiv`). Note, a redundancy.
* Art. 18 n.º 2: the 20 business days for returning the signed contracts are counted from the GAL's receipt of
  them (the text gives no trigger; this is the natural one).
* Art. 19 n.º 2: the five business days for delivering the proofs run from the presentation (sending date,
  n.º 1) of the payment request.
* Arts. 10 n.º 1 and 25 n.º 2 name the 1.º trimestre of 2011 and of 2013: these windows are spent (PRODER
  2007-2013) but are encoded as written; they coincide (`reserve_windows_eq_change_windows`).
* Art. 25 n.º 1: the reserve is 15 % of the total public expenditure "referida no artigo anterior"; that total is
  a parameter here (not read from art. 24).

## Findings
None.

## Left out
Art. 4 n.ºs 1, 3, 4 (procedure in anexo I, electronic form); art. 7 n.º 4 (competences); art. 10 n.ºs 3, 6, 7
(grounds, AG's exceptional changes and efficiency-reserve criteria: judgment of the AG, kept only as `Bool`
where they gate a decided rule); art. 20 n.ºs 3-5; art. 22 n.º 1 (control framework in EU regulations);
art. 25 n.º 3 (criteria defined by the AG).
-/

namespace Law.Acts.Portaria_392_A_2008.P007

open Law Law.Prazos

/-! ## Art. 3 — Recognition as GAL -/

/-- Legal forms named in art. 3 n.º 1. -/
inductive LegalForm
  | associacaoCC        -- pessoa colectiva associativa, arts. 167.º ss. Código Civil
  | ace                 -- agrupamento complementar de empresas
  | cooperativa         -- cooperativa (Lei 51/96)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 392-A/2008 [anexo] art. 3 n.º 1 (vigor 2010-08-28). The legal forms that may be recognised as GAL. -/
def eligibleForm : LegalForm → Bool
  | .other => false
  | _ => true

/-- A candidate GAL. -/
structure Candidate where
  /-- `some f`: the GAL is itself a legal person of form `f`; `none`: unincorporated partnership. -/
  form : Option LegalForm
  /-- partnership reduced to writing (n.º 2). -/
  written : Bool
  /-- legal form of the designated EG, if any. -/
  egForm : Option LegalForm
  /-- the choice of the EG ratified by all members in the contrato de parceria (n.º 3). -/
  egRatifiedByAll : Bool
  /-- represents the socio-economic sectors of the territory (n.º 4, judgment). -/
  representsSectors : Bool
  /-- number of private socio-economic partners and total partners. -/
  privatePartners : Nat
  totalPartners : Nat
  /-- not covered by an exclusion for breach of co-financed operations since 2000 (n.º 6 b)). -/
  notExcluded : Bool
  /-- management-body partners and representatives named (n.º 6 c)). -/
  namesBody : Bool

/-- Source: Portaria 392-A/2008 [anexo] art. 3 n.º 5 (vigor 2010-08-28). Private partners "mais de 50 %" of the composition. -/
def privateMajority (priv total : Nat) : Bool := decide (total < 2 * priv)

/-- Source: Portaria 392-A/2008 [anexo] art. 3 n.ºs 1-3 (vigor 2010-08-28). Form test: an eligible legal person, or a written partnership whose EG has an eligible form, ratified by all members. -/
def formOk (c : Candidate) : Bool :=
  match c.form with
  | some f => eligibleForm f
  | none =>
    c.written && c.egRatifiedByAll &&
      (match c.egForm with | some f => eligibleForm f | none => false)

/-- Source: Portaria 392-A/2008 [anexo] art. 3 n.ºs 1-6 (vigor 2010-08-28). All conditions for recognition as GAL (n.º 6 a) revoked). -/
def recognisable (c : Candidate) : Bool :=
  formOk c && c.representsSectors && privateMajority c.privatePartners c.totalPartners &&
    c.notExcluded && c.namesBody

/-- Exactly half private partners is not enough. -/
theorem half_private_fails (n : Nat) : privateMajority n (2 * n) = false := by
  simp [privateMajority]

/-- A partnership with no EG is never recognisable. -/
theorem partnership_needs_eg (c : Candidate) (h1 : c.form = none) (h2 : c.egForm = none) :
    recognisable c = false := by
  simp [recognisable, formOk, h1, h2]

/-! ## Art. 4 n.º 2 — Prior disclosure of the concurso -/

/-- Source: Portaria 392-A/2008 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Opening disclosed on www.proder.pt at least two consecutive days before the publicity of the aviso. -/
def disclosureOk (disclosure publicity : Nat) : Bool := decide (disclosure + 2 ≤ publicity)

/-! ## Art. 7 — Management body -/

/-- Source: Portaria 392-A/2008 [anexo] art. 7 n.ºs 1-2 (vigor 2010-08-28). Odd number ≥ 5, proportional to the partnership, and (for art. 3 n.º 2 partnerships) including an EG representative; reading: the EG representative counts in the total. -/
def organOk (members : Nat) (proportional isPartnership hasEgRep : Bool) : Bool :=
  decide (5 ≤ members) && members % 2 == 1 && proportional && (!isPartnership || hasEgRep)

/-- Source: Portaria 392-A/2008 [anexo] art. 7 n.º 3 (vigor 2010-08-28). Valid deliberation: majority of members present and private representatives a majority of those present. -/
def quorumOk (members present privatePresent : Nat) : Bool :=
  decide (members < 2 * present) && decide (present < 2 * privatePresent) && decide (privatePresent ≤ present)

/-- Source: Portaria 392-A/2008 [anexo] art. 7 n.º 5 (vigor 2010-08-28). A later change of composition: communicated to the AG for validation, keeping proportionality and the private majority of art. 3 n.º 5. -/
def compositionChangeOk (communicated validated proportional : Bool) (priv members : Nat) : Bool :=
  communicated && validated && proportional && privateMajority priv members

/-- In the smallest body (5), a deliberation needs at least 3 present, of whom at least 2 private. -/
theorem quorum_five (p q : Nat) (h : quorumOk 5 p q = true) : 3 ≤ p ∧ 2 ≤ q := by
  simp [quorumOk] at h; omega

/-- Under the additive reading of art. 7 n.º 2 (odd body plus one EG representative), the total is even,
so it no longer satisfies n.º 1 literally. -/
theorem eg_additive_total_even (m : Nat) (h : m % 2 = 1) : (m + 1) % 2 = 0 := by omega

/-! ## Art. 9 — Obligations of the GAL -/

/-- Source: Portaria 392-A/2008 [anexo] art. 9 q) (vigor 1900-01-01). Annual ELD report on calendar year `y` presented by 31 March of `y + 1`. -/
def annualReportOnTime (y : Nat) (presented : Date) : Bool := decide (presented ≤ ⟨y + 1, 3, 31⟩)

/-- Source: Portaria 392-A/2008 [anexo] art. 9 r) (vigor 1900-01-01). Leasing, selling or charging co-financed equipment before the end of PRODER needs prior AG authorisation. -/
def equipmentDisposalOk (disposal prodErEnd : Date) (priorAuthorisation : Bool) : Bool :=
  decide (prodErEnd ≤ disposal) || priorAuthorisation

/-- Judgment / external duties of art. 9 a)-p) as inputs. -/
structure Art9Duties where
  participation : Bool          -- a), b)
  information : Bool            -- c), d)
  keepsOrganRequirements : Bool -- e) (art. 7, see `organOk`, `quorumOk`)
  followsAG : Bool              -- f)
  means : Bool                  -- g)
  segregation : Bool            -- h)
  publicity : Bool              -- i)
  publicProcurement : Bool      -- j)
  taxAndSS : Bool               -- l)
  ruralNetwork : Bool           -- m)
  specificAccount : Bool        -- n)
  accounting : Bool             -- o)
  infoSystem : Bool             -- p)

/-- Source: Portaria 392-A/2008 [anexo] art. 9 (vigor 1900-01-01). All obligations of a recognised GAL under the article (besides DL 37-A/2008). -/
def art9Compliant (d : Art9Duties) (reportYear : Nat) (reportDate : Date)
    (disposalOk : Bool) : Bool :=
  d.participation && d.information && d.keepsOrganRequirements && d.followsAG && d.means &&
    d.segregation && d.publicity && d.publicProcurement && d.taxAndSS && d.ruralNetwork &&
    d.specificAccount && d.accounting && d.infoSystem &&
    annualReportOnTime reportYear reportDate && disposalOk

/-! ## Art. 10 — Changes to the ELD -/

/-- 1.º trimestre of year `y`. -/
def inQ1 (y : Nat) (t : Date) : Bool := t.y == y && decide (1 ≤ t.m) && decide (t.m ≤ 3)

/-- Source: Portaria 392-A/2008 [anexo] art. 10 n.ºs 1-2 (vigor 1900-01-01). A combined structural and financial change request is admissible in Q1 2011 or Q1 2013, or at any time in a territory with exceptional changes of context. -/
def structuralChangeAdmissible (t : Date) (exceptionalContext : Bool) : Bool :=
  inQ1 2011 t || inQ1 2013 t || exceptionalContext

/-- Who decides an annual financial reallocation (art. 10 n.º 4). -/
inductive Decider | gestaoGAL | autoridadeGestao
  deriving DecidableEq, Repr

/-- Source: Portaria 392-A/2008 [anexo] art. 10 n.º 4 a)-b) (vigor 1900-01-01). Up to 10 % of the year's programmed public expenditure: GAL management body (informs the AG); above 10 %: AG approval. -/
def reallocationDecider (amount yearProgramme : Cents) : Decider :=
  if amount * 100000 ≤ yearProgramme * 10000 then .gestaoGAL else .autoridadeGestao

/-- Source: Portaria 392-A/2008 [anexo] art. 10 n.ºs 4-5 (vigor 1900-01-01). An annual financial reallocation is admissible if it is the only one that year, does not raise the allocation and respects co-financing rules; above 10 % it also needs AG approval. -/
def reallocationOk (changesThisYear : Nat) (amount yearProgramme : Cents)
    (allocBefore allocAfter : Cents) (cofinancingRulesOk agApproved : Bool) : Bool :=
  decide (changesThisYear ≤ 1) && decide (allocAfter ≤ allocBefore) && cofinancingRulesOk &&
    (match reallocationDecider amount yearProgramme with
     | .gestaoGAL => true
     | .autoridadeGestao => agApproved)

/-- Exactly 10 % stays with the GAL management body. -/
theorem tier_boundary (p : Cents) :
    reallocationDecider (p / 10) p = .gestaoGAL := by
  unfold reallocationDecider; unfold Cents at *
  have : p / 10 * 100000 ≤ p * 10000 := by omega
  simp [this]

/-- Above 10 % (any positive excess) the AG decides. -/
theorem tier_above (a p : Cents) (h : p * 10000 < a * 100000) :
    reallocationDecider a p = .autoridadeGestao := by
  unfold reallocationDecider; unfold Cents at *
  have : ¬ (a * 100000 ≤ p * 10000) := by omega
  simp [this]

/-! ## Art. 15 — Form, level and limits of the support -/

/-- Source: Portaria 392-A/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Non-refundable grant at 100 % of the eligible expense, capped at 20 % of the total public expenditure of the ELD and GAL. -/
def grant (eligible eldPublicTotal : Cents) : Int :=
  min (max eligible 0) (eldPublicTotal * 20000 / 100000)

/-- Source: Portaria 392-A/2008 [anexo] art. 15 n.ºs 2-3 (vigor 1900-01-01). Component one at most 60 % and component two at least 40 % of the measure's total public expenditure. -/
def componentsOk (c1 c2 : Cents) : Bool :=
  decide (c1 * 100000 ≤ (c1 + c2) * 60000) && decide ((c1 + c2) * 40000 ≤ c2 * 100000)

/-- The two component conditions are the same condition (the components exhaust the measure). -/
theorem comp_conditions_equiv (c1 c2 : Cents) :
    (c1 * 100000 ≤ (c1 + c2) * 60000) ↔ ((c1 + c2) * 40000 ≤ c2 * 100000) := by
  unfold Cents at *
  constructor <;> intro h <;> omega

/-- The grant never exceeds 20 % of the ELD public expenditure, nor the eligible expense. -/
theorem grant_bounds (e t : Cents) (he : 0 ≤ e) :
    grant e t ≤ t * 20000 / 100000 ∧ grant e t ≤ e := by
  unfold grant
  constructor
  · exact Int.min_le_right _ _
  · have : max e 0 = e := by unfold Cents at *; omega
    rw [this]; exact Int.min_le_left _ _

/-! ## Arts. 17, 18, 20, 21, 22 — Business-day deadlines -/

/-- Source: Portaria 392-A/2008 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Opinion on component-two requests within 45 business days of the end of the submission period. -/
def opinionDeadline (C : Cal) (submissionEnd : Nat) : Nat := addC C.biz submissionEnd 45

/-- Source: Portaria 392-A/2008 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Complementary elements due within 10 business days of the request; no answer by then is a ground for non-approval. -/
def elementsMissingGround (C : Cal) (requested : Nat) (answered : Option Nat) : Bool :=
  match answered with
  | none => true
  | some a => decide (addC C.biz requested 10 < a)

/-- Source: Portaria 392-A/2008 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Decision communicated within 10 business days of the opinion. -/
def decisionCommDeadline (C : Cal) (opinion : Nat) : Nat := addC C.biz opinion 10

/-- If the opinion is issued on the last day, the communication is due 55 business days after the end of
the submission period. -/
theorem art17_total (C : Cal) (s : Nat) :
    decisionCommDeadline C (opinionDeadline C s) = addC C.biz s 55 := by
  unfold decisionCommDeadline opinionDeadline
  rw [← addC_add]

/-- Source: Portaria 392-A/2008 [anexo] art. 18 n.º 2 (vigor 1900-01-01). IFAP sends the contracts within 10 business days of receiving the decision. -/
def contractSendDeadline (C : Cal) (decisionReceived : Nat) : Nat := addC C.biz decisionReceived 10

/-- Source: Portaria 392-A/2008 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The GAL returns the signed contracts within 20 business days (from receipt), on pain of caducidade of the right to the contract. -/
def contractRightLapses (C : Cal) (contractsReceived : Nat) (returned : Option Nat) : Bool :=
  match returned with
  | none => true
  | some r => decide (addC C.biz contractsReceived 20 < r)

/-- Source: Portaria 392-A/2008 [anexo] art. 20 n.º 1 (vigor 2010-06-10). Analysis report on a payment request within 30 business days of its presentation. -/
def paymentAnalysisDeadline (C : Cal) (presented : Nat) : Nat := addC C.biz presented 30

/-- Source: Portaria 392-A/2008 [anexo] art. 20 n.º 2 (vigor 2010-06-10). Failure to deliver requested elements, or no answer, is a ground for non-approval of the payment request. -/
def paymentNonApprovalGround (delivered answered : Bool) : Bool := !delivered || !answered

/-- Source: Portaria 392-A/2008 [anexo] art. 21 (vigor 1900-01-01). IFAP pays by bank transfer to the dedicated account within 10 business days of the expense authorisation. -/
def paymentOk (C : Cal) (authorised paid : Nat) (byTransferToAccount : Bool) : Bool :=
  byTransferToAccount && decide (paid ≤ addC C.biz authorised 10)

/-- Source: Portaria 392-A/2008 [anexo] art. 22 n.ºs 1-2 (vigor 2010-06-10). Controls from the contract date, possibly unannounced; the beneficiary may comment on the visit report within 10 business days of notification. -/
def controlCommentDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- Source: Portaria 392-A/2008 [anexo] art. 22 n.º 1 (vigor 2010-06-10). The operation is subject to control from the date of the financing contract. -/
def subjectToControl (contractDate day : Nat) : Bool := decide (contractDate ≤ day)

/-! ## Art. 19 — Payment requests -/

/-- Means of payment of an expense. -/
inductive PayMeans | transferencia | debitoConta | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 392-A/2008 [anexo] art. 19 n.º 3 (vigor 2010-08-28). Only expenses paid by bank transfer, direct debit or cheque, shown on the bank statement (and public procurement complied with, when applicable). -/
def expenseAccepted (m : PayMeans) (bankStatement procurementOk : Bool) : Bool :=
  (m == .transferencia || m == .debitoConta || m == .cheque) && bankStatement && procurementOk

/-- Source: Portaria 392-A/2008 [anexo] art. 19 n.ºs 1-2 (vigor 2010-08-28). Proofs delivered within five business days of the presentation (= electronic sending date) of the request. -/
def proofsOnTime (C : Cal) (sent delivered : Nat) : Bool := decide (delivered ≤ addC C.biz sent 5)

/-- Source: Portaria 392-A/2008 [anexo] art. 19 n.º 4 (vigor 2010-08-28). Component-one advance: at most 5 % of the approved public expenditure for the component, against a bank guarantee of 50 % of the advance. -/
def advance1Ok (advance approved guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100000 ≤ approved * 5000) && decide (advance * 50000 ≤ guarantee * 100000)

/-- Source: Portaria 392-A/2008 [anexo] art. 19 n.º 6 (vigor 2010-08-28). Component-two advance: at most 20 % of the approved plan, against a bank guarantee of 100 % of the advance. -/
def advance2Ok (advance plan guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100000 ≤ plan * 20000) && decide (advance ≤ guarantee)

/-- Source: Portaria 392-A/2008 [anexo] art. 19 n.ºs 7-8 (vigor 2010-08-28). Last component-two request: by 3 January of the year after the end of the triennial plan, and it regularises the advance if one was granted. -/
def lastRequest2Ok (planEndYear : Nat) (submitted : Date) (advanceGranted regularises : Bool) : Bool :=
  decide (submitted ≤ ⟨planEndYear + 1, 1, 3⟩) && (!advanceGranted || regularises)

/-- A valid component-one advance is at most 1/20 of the approved component-one expense and at most twice
the guarantee. -/
theorem advance1_bounds (a p g : Cents) (h : advance1Ok a p g = true) : 20 * a ≤ p ∧ a ≤ 2 * g := by
  simp only [advance1Ok, Bool.and_eq_true, decide_eq_true_eq] at h; unfold Cents at *; omega

/-! ## Art. 25 — Efficiency reserve -/

/-- Source: Portaria 392-A/2008 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Reserve = 15 % of the total public expenditure allocation of the previous article (a parameter here), exact in 10⁻⁵ cent. -/
def efficiencyReserve (totalAllocation : Cents) : Int := scaled totalAllocation 15000

/-- Source: Portaria 392-A/2008 [anexo] art. 25 n.ºs 2-3 (vigor 1900-01-01). Allocation in Q1 2011 (after the mid-term evaluation) or Q1 2013. -/
def reserveAllocationWindow (t : Date) (afterMidTermEvaluation : Bool) : Bool :=
  (inQ1 2011 t && afterMidTermEvaluation) || inQ1 2013 t

/-- The reserve-allocation windows are exactly the windows for combined ELD change requests
(art. 10 n.º 1), once the mid-term evaluation is known. -/
theorem reserve_windows_eq_change_windows (t : Date) :
    reserveAllocationWindow t true = structuralChangeAdmissible t false := by
  simp [reserveAllocationWindow, structuralChangeAdmissible]

end Law.Acts.Portaria_392_A_2008.P007
