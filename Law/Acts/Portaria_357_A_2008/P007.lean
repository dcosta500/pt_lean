import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 357-A/2008 (PRODER, installation of young farmers), part 7

## Articles formalized (all from the anexo, vigor 2011-05-06)
3 c), d), h) (young-farmer age window, date of first installation, «termo» as a year), 4 (beneficiaries:
individuals and quota companies controlled by young managing partners), 5 (eligibility of beneficiaries:
schooling, aptitude or training plan, prior aid tests, business plan contents), 6 (eligibility of operations:
€ 5 000 minimum, REFI reference date by submission modality, date window of eligible expenses), 7 (obligations:
five-year maintenance / no-disposal period, report three years after full receipt, aptitude within 24 months, SIP),
11 (10 consecutive days of advance notice; sending date = presentation date), 13 (60 working-day opinion,
15 working-day communication of the decision, missing documents as ground for refusal), 15 (10 + 20 working-day
contract steps, lapse), 17 (6 / 24 months to start / finish, extension), 18 (premium after contract, means of
payment, 110 % guarantee for advances, last instalment ≥ 20 %, at most four requests, licence for last payment),
19 (30 working-day analysis), 20 (payment within 10 working days to the dedicated account), 21 (control from the
contract, 10 working days to answer), 22 n.º 2 (proportional recovery of the premium above 5 %), 23 (transitional
window from 1 July 2010 for requests up to 31 August 2011). Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 1 % = 1000). Dates are `Law.Date`; working-day
  periods use `Law.Prazos.addC` on an input calendar `C : Cal` (`C.biz`): trigger day excluded, last day included.
  The Portaria does not say which counting regime applies; this is the plain CPA-like count.
* Ages are completed years (`ageAt`). «mais de 18 e menos de 40 anos» is read literally as 19..39 completed years
  (`youngAge`); the reading "18 completed years is already more than 18" (`youngAgeR2`) differs only at 18
  (`youngAge_readings`).
* 4 b) «os sócios gerentes que sejam detentores da maioria do capital social»: reading A — the managing partners
  jointly hold the majority and all of them are young; reading B — the young managing partners jointly hold the
  majority. A implies B (`companyA_imp_B`), not conversely (`companyB_not_A`). Both are offered (`Reading4b`).
* 5 n.º 1 b) «sem prejuízo da alínea m) do n.º 1 do artigo 7.º» and 5 n.º 3: a candidate without aptitude is
  eligible if the (always required) training plan covers the missing aptitude; acquiring it within 24 months of the
  contract is then the 7 n.º 1 m) obligation.
* 6 n.º 1 d): the viability threshold of the NPV is not stated; viability is a `Bool` input, only the reference
  date of the REFI rate is computed (`refiDate`).
* 6 n.º 2: «realizadas após a apresentação» is read as strictly after the presentation day; the anexo II n.ºs 7 and
  10 expenses (flag, contents not used) are also eligible from three months before (`subMonths`, CC 279 c) style).
  Art. 23 adds, for requests presented up to 31 Aug 2011, any expense from 1 Jul 2010.
* 7 n.º 1 f)/g): five years = 60 months from the contract (`addMonths`); since the «termo da operação» is a *year*
  (3 h)), "until the termo" is read as until 31 December of that year.
* 18 n.º 6: «montante da última prestação» is read as the expense claimed in the last payment request, compared
  with the total eligible expense. 18 n.º 7: the four requests include an advance request (it is a «pedido de
  pagamento»), but not the premium request (n.º 2).
* Judgement calls (coherence, compatibility with OCM, «casos excepcionais e devidamente justificados», compliance
  with the business plan) are `Bool` inputs.

## Notes (not findings)
* `termo_branch_idle`: without an extension under 17 n.º 2, the operation ends within 24 months, so the 7 n.º 1 f)
  alternative «até ao termo da operação, se tal termo ultrapassar os cinco anos» never applies; it matters only after
  an extension.
* `contract_latest`: art. 15 lets the beneficiary return the contract up to 30 working days after the decision
  reaches IFAP (when IFAP sends on its last day and it is received at once). `decision_latest`: 13 n.ºs 3 and 5 give
  75 working days from the request when the opinion is received the day it is issued.
* `recovery_cliff`: 22 n.º 2 recovers nothing at a 5 % shortfall and about 5 % of the premium just above it — a
  designed de minimis threshold, not a defect.
* `art23_cliff`: an expense of 15 Aug 2011 is eligible for a request of 31 Aug 2011 but not for one of 1 Sep 2011.

## Findings
* 5 n.º 1 g) (depends on the reading): «Não terem recebido quaisquer ajudas à produção ou à
  actividade agrícola, excepto nos dois anos anteriores ao ano de apresentação do pedido de apoio».
  No number deals with aid received in the year of the request itself (Y).
  - If only the years Y−2 and Y−1 are excepted (`productionAidOk`), a candidate who received aid
    only in those years qualifies, but one who received it in year Y before applying, the most
    recently installed, does not; and a farmer receiving recurring aid since Y−2 is excluded as soon
    as a year-Y payment arrives before the application (`aid_current_year_excludes`).
  - If the exception is a tolerance for recent aid, from the second year before the request up to
    the request itself, year Y included (`productionAidOkR2`), the defect disappears
    (`aid_readings_differ`).

## Left out
* 3 a), b), e) to g), i) and j): definitions with no decidable condition of their own.
* 13 n.º 1 (what the opinion contains) and n.º 4 (territorial cohesion check by the technical
  secretariat), 18 n.º 1 (electronic form) and 19 n.ºs 3–5: internal procedure.
* The controls and reductions that 21 n.º 1 and 22 n.º 1 leave to Regulation (UE) 65/2011; of 21
  n.º 1 only the start date is encoded.
-/

namespace Law.Acts.Portaria_357_A_2008.P007

open Law Law.Date Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Age in completed years on date `t` of a person born on `b`. -/
def ageAt (b t : Date) : Nat :=
  if t.m * 100 + t.d < b.m * 100 + b.d then t.y - b.y - 1 else t.y - b.y

/-- Source: Portaria 357-A/2008 [anexo] art. 3 c) (vigor 2011-05-06). Young farmer: «mais de 18 e menos de 40 anos»
on the request date, literal reading in completed years. -/
def youngAge (age : Nat) : Bool := 18 < age && age < 40

/-- Alternative reading of 3 c): having completed 18 years already counts as «mais de 18». -/
def youngAgeR2 (age : Nat) : Bool := 18 ≤ age && age < 40

/-- Source: Portaria 357-A/2008 [anexo] art. 3 c) (vigor 2011-05-06). Young farmer test, age taken at the date of
presentation of the request. -/
def jovemAgricultor (birth request : Date) : Bool := youngAge (ageAt birth request)

/-- Source: Portaria 357-A/2008 [anexo] art. 3 d) (vigor 2011-05-06). The first installation is dated on the day the
support request is presented, only if the request is approved. -/
def firstInstallationDate (request : Date) (approved : Bool) : Option Date :=
  if approved then some request else none

/-- The two readings of «mais de 18» differ exactly at 18 completed years. -/
theorem youngAge_readings (a : Nat) : youngAge a ≠ youngAgeR2 a ↔ a = 18 := by
  unfold youngAge youngAgeR2
  by_cases h : a = 18
  · subst h; decide
  · have : (decide (18 < a)) = decide (18 ≤ a) := by
      by_cases h2 : 18 < a
      · simp [h2, Nat.le_of_lt h2]
      · have : ¬ 18 ≤ a := by omega
        simp [h2, this]
    simp [this, h]

/-! ## Art. 4 — beneficiaries -/

/-- A partner of a quota company: share of capital (any unit), manager flag, age on the request date. -/
structure Partner where
  share : Nat
  manager : Bool
  age : Nat

def sumShares (l : List Partner) : Nat := (l.map Partner.share).foldr (· + ·) 0

/-- Majority of the capital: strictly more than half. -/
def majority (part total : Nat) : Bool := total < 2 * part

inductive Reading4b | A | B

/-- Reading A of 4 b): the managing partners jointly hold the majority and all are young. -/
def companyA (ps : List Partner) : Bool :=
  majority (sumShares (ps.filter (·.manager))) (sumShares ps) &&
    ps.all (fun p => !p.manager || youngAge p.age)

/-- Reading B of 4 b): the young managing partners jointly hold the majority. -/
def companyB (ps : List Partner) : Bool :=
  majority (sumShares (ps.filter (fun p => p.manager && youngAge p.age))) (sumShares ps)

inductive Applicant
  | individual (age : Nat) (firstInstallation : Bool)
  | company (quotaCompany agriculturalObject : Bool) (partners : List Partner) (firstInstallation : Bool)

/-- Source: Portaria 357-A/2008 [anexo] art. 4 a), b) (vigor 2011-05-06). Beneficiaries: young farmers installing for
the first time; quota companies with farming as object whose majority-holding managing partners are aged more than
18 and less than 40 and install for the first time. -/
def beneficiary (r : Reading4b) : Applicant → Bool
  | .individual age first => youngAge age && first
  | .company q obj ps first =>
      q && obj && first && (match r with | .A => companyA ps | .B => companyB ps)

theorem companyA_imp_B (ps : List Partner) (h : companyA ps = true) : companyB ps = true := by
  unfold companyA at h; unfold companyB
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  obtain ⟨hm, hall⟩ := h
  have : ps.filter (fun p => p.manager && youngAge p.age) = ps.filter (·.manager) := by
    apply List.filter_congr
    intro p hp
    have := hall p hp
    cases hmg : p.manager <;> simp_all
  rw [this]; exact hm

/-- Reading B accepts a company (young manager with 60 %, older manager with 10 %) that reading A rejects. -/
theorem companyB_not_A :
    let ps := [⟨60, true, 30⟩, ⟨10, true, 50⟩, ⟨30, false, 60⟩]
    companyB ps = true ∧ companyA ps = false := by decide

/-! ## Art. 5 — eligibility of beneficiaries -/

/-- Business plan contents, 5 n.º 2 a)–d). -/
structure BusinessPlan where
  initialSituation : Bool
  stagesAndTargets : Bool
  actionsAndServices : Bool
  investmentDetail : Bool

def BusinessPlan.complete (b : BusinessPlan) : Bool :=
  b.initialSituation && b.stagesAndTargets && b.actionsAndServices && b.investmentDetail

structure Candidate where
  ninthGrade : Bool
  hasAptitude : Bool            -- minimum requirements of anexo I, on the request date
  trainingPlan : Bool           -- 5 n.º 3 plan presented (incl. complementary training)
  planCoversAptitude : Bool     -- the plan identifies the training for the missing aptitude
  isCompany : Bool
  legallyConstituted : Bool
  licensingRegular : Bool       -- 5 n.º 1 e)
  investmentAidBefore : Bool    -- any investment aid approved before the request date
  aidYears : List Nat           -- years in which production / farming-activity aid was received
  plan : BusinessPlan

/-- Source: Portaria 357-A/2008 [anexo] art. 5 n.º 1 g) (vigor 2011-05-06). No production or farming-activity aid
received, except in the two years before the year of the request (literal: only years Y−2 and Y−1). -/
def productionAidOk (requestYear : Nat) (aidYears : List Nat) : Bool :=
  aidYears.all (fun y => y + 1 == requestYear || y + 2 == requestYear)

/-- Alternative reading of 5 n.º 1 g) that also tolerates aid in the year of the request. -/
def productionAidOkR2 (requestYear : Nat) (aidYears : List Nat) : Bool :=
  aidYears.all (fun y => y ≤ requestYear && requestYear ≤ y + 2)

/-- Source: Portaria 357-A/2008 [anexo] art. 5 n.º 1 a)–g), n.º 2, n.º 3 (vigor 2011-05-06). Eligibility of the
candidate: 9th grade; aptitude per anexo I or, failing it, a training plan covering it (with 7 n.º 1 m));
legally constituted if a company; licensing in order; no investment aid approved before the request; production
aid test; complete business plan; training plan always presented. -/
def candidateEligible (c : Candidate) (requestYear : Nat) : Bool :=
  c.ninthGrade && (c.hasAptitude || c.planCoversAptitude) &&
    (!c.isCompany || c.legallyConstituted) && c.licensingRegular && !c.investmentAidBefore &&
    productionAidOk requestYear c.aidYears && c.plan.complete && c.trainingPlan

/-- Finding (depends on the reading): if only the two years before the year of the request are
excepted, aid received in the year of the request excludes and aid in the previous year does not.
Under `productionAidOkR2` neither does. -/
theorem aid_current_year_excludes (Y : Nat) (hY : 2 ≤ Y) :
    productionAidOk Y [Y] = false ∧ productionAidOk Y [Y - 1] = true ∧
    productionAidOk Y [Y - 2, Y - 1] = true ∧ productionAidOk Y [Y - 2, Y - 1, Y] = false := by
  simp [productionAidOk]; omega

theorem aid_readings_differ (Y : Nat) : productionAidOk Y [Y] ≠ productionAidOkR2 Y [Y] := by
  simp [productionAidOk, productionAidOkR2]

/-! ## Art. 6 and 23 — eligibility of operations and expenses -/

/-- Submission modality of art. 11 n.º 1. -/
inductive Modality | concurso | periodoDefinido | periodoContinuo
  deriving DecidableEq

/-- Source: Portaria 357-A/2008 [anexo] art. 11 n.º 2 (vigor 2011-05-06). The request is presented on the day it
is sent through the electronic form. -/
def presentationDate (sentOn : Date) : Date := sentOn

/-- Source: Portaria 357-A/2008 [anexo] art. 6 n.º 1 d) (vigor 2011-05-06). Date of the ECB REFI rate used to
discount the NPV: opening of the call (concurso), start of the period (período definido) or presentation of the
request (período contínuo). -/
def refiDate (m : Modality) (callOpening periodStart sentOn : Date) : Date :=
  match m with
  | .concurso => callOpening
  | .periodoDefinido => periodStart
  | .periodoContinuo => presentationDate sentOn

structure Operation where
  eligibleInvestment : Cents
  noOcmConflict : Bool
  compatibleWithParcelCommitments : Bool
  viable : Bool        -- NPV test of 6 n.º 1 d) at the REFI rate of `refiDate`
  coherent : Bool
  licensingOk : Bool

/-- Source: Portaria 357-A/2008 [anexo] art. 6 n.º 1 a)–f) (vigor 2011-05-06). Eligible operation: eligible
investment of at least € 5 000 and the qualitative conditions b)–f). -/
def operationEligible (o : Operation) : Bool :=
  decide (500000 ≤ o.eligibleInvestment) && o.noOcmConflict && o.compatibleWithParcelCommitments &&
    o.viable && o.coherent && o.licensingOk

/-- `k` months before `t` (end of month clipped). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

/-- Source: Portaria 357-A/2008 [anexo] art. 23 (vigor 2011-05-06). For requests presented up to 31 Aug 2011,
expenses before the presentation are eligible if made from 1 Jul 2010. -/
def transitionalWindow (request expense : Date) : Bool :=
  decide (request ≤ ⟨2011, 8, 31⟩) && decide ((⟨2010, 7, 1⟩ : Date) ≤ expense)

/-- Source: Portaria 357-A/2008 [anexo] art. 6 n.º 2 (vigor 2011-05-06). Expenses are eligible if made after the
presentation of the request; those of anexo II n.ºs 7 and 10 also from three months before; plus art. 23. -/
def expenseEligible (request expense : Date) (anexoII_7_10 : Bool) : Bool :=
  decide (request < expense) || (anexoII_7_10 && decide (subMonths request 3 ≤ expense)) ||
    transitionalWindow request expense

theorem art23_cliff :
    expenseEligible ⟨2011, 8, 31⟩ ⟨2011, 8, 15⟩ false = true ∧
    expenseEligible ⟨2011, 9, 1⟩ ⟨2011, 8, 15⟩ false = false ∧
    expenseEligible ⟨2011, 9, 1⟩ ⟨2011, 8, 15⟩ true = true := by decide

/-! ## Art. 7 and 17 — obligations and execution periods -/

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 f), g) (vigor 2011-05-06), with art. 3 h). End of the
maintenance / no-disposal period: five years from the contract, or 31 December of the «termo» year if later. -/
def maintenanceEnd (contract : Date) (termoYear : Nat) : Date :=
  let five := addMonths contract 60
  if five < (⟨termoYear, 12, 31⟩ : Date) then ⟨termoYear, 12, 31⟩ else five

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 f) (vigor 2011-05-06). Activity kept at least until the end of
the maintenance period. -/
def activityObligationMet (contract : Date) (termoYear : Nat) (keptUntil : Date) : Bool :=
  decide (maintenanceEnd contract termoYear ≤ keptUntil)

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 g) (vigor 2011-05-06). Leasing, selling or encumbering
co-financed assets is allowed only after the period or with prior authorisation of the managing authority. -/
def disposalAllowed (contract : Date) (termoYear : Nat) (on : Date) (authorised : Bool) : Bool :=
  authorised || decide (maintenanceEnd contract termoYear < on)

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 j) (vigor 2011-05-06). Evaluation report due three years after
full receipt of the support, when the contract provides for it. -/
def reportDue (fullReceipt : Date) (contractual : Bool) : Option Date :=
  if contractual then some (addMonths fullReceipt 36) else none

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 m) (vigor 2011-05-06). If aptitude was missing, it must be
acquired within 24 months of the contract. -/
def aptitudeObligationMet (contract : Date) (needed : Bool) (acquiredOn : Option Date) : Bool :=
  !needed || match acquiredOn with
    | some d => decide (d ≤ addMonths contract 24)
    | none => false

/-- Source: Portaria 357-A/2008 [anexo] art. 7 n.º 1 a)–e), h), i), l), n.º 2 (vigor 2011-05-06). Remaining
obligations as inputs, plus registration in the SIP. -/
def otherObligationsMet (execAsContracted publicity taxSS safety accounting selfFinancing dedicatedAccount
    euRules sip : Bool) : Bool :=
  execAsContracted && publicity && taxSS && safety && accounting && selfFinancing && dedicatedAccount &&
    euRules && sip

/-- Extension authorised by the manager under 17 n.º 2 (new deadlines). -/
structure Extension where
  justified : Bool
  startBy : Date
  finishBy : Date

/-- Source: Portaria 357-A/2008 [anexo] art. 17 n.ºs 1–2 (vigor 2011-05-06). Physical execution starts within 6
months and ends within 24 months of signing the contract, unless the manager extends these in justified
exceptional cases. -/
def executionOk (signed start finish : Date) (ext : Option Extension) : Bool :=
  match ext with
  | some e => if e.justified then
      decide (start ≤ e.startBy ∨ start ≤ addMonths signed 6) &&
        decide (finish ≤ e.finishBy ∨ finish ≤ addMonths signed 24)
    else decide (start ≤ addMonths signed 6) && decide (finish ≤ addMonths signed 24)
  | none => decide (start ≤ addMonths signed 6) && decide (finish ≤ addMonths signed 24)

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Note: without an extension the «termo» alternative of 7 n.º 1 f) never applies. -/
theorem termo_branch_idle (signed start finish : Date) (hm1 : 1 ≤ signed.m) (hm2 : signed.m ≤ 12)
    (h : executionOk signed start finish none = true) :
    maintenanceEnd signed finish.y = addMonths signed 60 := by
  simp only [executionOk, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨_, hf⟩ := h
  have h24 := daysInMonth_le (signed.y + (signed.m - 1 + 24) / 12) ((signed.m - 1 + 24) % 12 + 1)
  have h60 := daysInMonth_le (signed.y + (signed.m - 1 + 60) / 12) ((signed.m - 1 + 60) % 12 + 1)
  unfold maintenanceEnd
  rw [if_neg]
  show ¬ (Date.key _ < Date.key _)
  have hf' : finish.key ≤ (addMonths signed 24).key := hf
  simp only [addMonths, Date.key] at hf' ⊢
  have : (signed.m - 1 + 24) / 12 = 2 := by omega
  have : (signed.m - 1 + 60) / 12 = 5 := by omega
  have := Nat.min_le_right signed.d (daysInMonth (signed.y + (signed.m - 1 + 24) / 12)
    ((signed.m - 1 + 24) % 12 + 1))
  omega

/-! ## Art. 11, 13, 15, 19, 20, 21 — procedural periods -/

/-- Source: Portaria 357-A/2008 [anexo] art. 11 n.º 1 (vigor 2011-05-06). Submission periods are announced at least
10 consecutive days before they open. -/
def noticeOk (announced opens : Date) : Bool := decide (announced.toDays + 10 ≤ opens.toDays)

/-- Source: Portaria 357-A/2008 [anexo] art. 13 n.º 3 (vigor 2011-05-06). Last day for the DRAP opinion: 60 working
days from the presentation of the request. -/
def opinionDeadline (C : Cal) (presented : Date) : Nat := addC C.biz presented.toDays 60

/-- Source: Portaria 357-A/2008 [anexo] art. 13 n.º 5 (vigor 2011-05-06). Last day to communicate the manager's
decision: 15 working days from receipt of the opinion. -/
def decisionDeadline (C : Cal) (opinionReceived : Nat) : Nat := addC C.biz opinionReceived 15

/-- Source: Portaria 357-A/2008 [anexo] art. 13 n.º 2 (vigor 2011-05-06); art. 19 n.º 2 (vigor 2011-05-06).
Missing documents or no answer to a request for elements is a ground for not approving the request. -/
def approvable (eligible docsRequested docsDelivered : Bool) : Bool :=
  eligible && (!docsRequested || docsDelivered)

theorem decision_latest (C : Cal) (presented : Date) :
    decisionDeadline C (opinionDeadline C presented) = addC C.biz presented.toDays 75 := by
  unfold decisionDeadline opinionDeadline; rw [← addC_add]

/-- Source: Portaria 357-A/2008 [anexo] art. 15 n.º 2 (vigor 2011-05-06). IFAP sends the contract within 10 working
days of receiving the decision. -/
def contractSendDeadline (C : Cal) (decisionReceived : Nat) : Nat := addC C.biz decisionReceived 10

/-- Source: Portaria 357-A/2008 [anexo] art. 15 n.ºs 1–2 (vigor 2011-05-06). The right to sign the contract lapses
unless it is returned signed within 20 working days of its receipt. -/
def contractLapses (C : Cal) (contractReceived : Nat) (returnedOn : Option Nat) : Bool :=
  match returnedOn with
  | some d => decide (addC C.biz contractReceived 20 < d)
  | none => true

theorem contract_latest (C : Cal) (decisionReceived : Nat) :
    contractLapses C (contractSendDeadline C decisionReceived)
      (some (addC C.biz decisionReceived 30)) = false := by
  simp [contractLapses, contractSendDeadline, ← addC_add]

/-- Source: Portaria 357-A/2008 [anexo] art. 19 n.º 1 (vigor 2011-05-06). The DRAP analysis report of a payment
request is due within 30 working days of its presentation. -/
def paymentAnalysisDeadline (C : Cal) (presented : Date) : Nat := addC C.biz presented.toDays 30

/-- Source: Portaria 357-A/2008 [anexo] art. 20 (vigor 2011-05-06). IFAP pays by bank transfer to the dedicated
account of 7 n.º 1 i), within 10 working days of the expenditure authorisation. -/
def paymentOk (C : Cal) (authorised paidOn : Nat) (toDedicatedAccount : Bool) : Bool :=
  toDedicatedAccount && decide (paidOn ≤ addC C.biz authorised 10)

/-- Source: Portaria 357-A/2008 [anexo] art. 21 n.ºs 1–2 (vigor 2011-05-06). Controls (possibly unannounced) from
the contract date; the beneficiary answers the visit report within 10 working days of notification. -/
def controlAllowed (contract on : Date) : Bool := decide (contract ≤ on)

def controlAnswerDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-! ## Art. 18 — payment requests -/

/-- Means of payment of expenses accepted in payment requests, 18 n.º 4. -/
inductive Means | transfer | debit | cheque | cash
  deriving DecidableEq

/-- Source: Portaria 357-A/2008 [anexo] art. 18 n.º 4 (vigor 2011-05-06). Only transfer, debit or cheque proven by
bank statement. -/
def meansAccepted (m : Means) (bankStatement : Bool) : Bool := m != .cash && bankStatement

/-- Source: Portaria 357-A/2008 [anexo] art. 18 n.º 2 (vigor 2011-05-06). The installation premium is paid in full
once the contract is signed and the payment request presented. -/
def premiumPayable (contractSigned requested : Bool) (premium : Cents) : Cents :=
  if contractSigned && requested then premium else 0

/-- Source: Portaria 357-A/2008 [anexo] art. 18 n.º 5 (vigor 2011-05-06). An advance, where the contract provides
for it, requires a guarantee of 110 % of the advance. -/
def advanceOk (contractAllows : Bool) (advance guarantee : Cents) : Bool :=
  contractAllows && decide (110 * advance ≤ 100 * guarantee)

/-- Source: Portaria 357-A/2008 [anexo] art. 18 n.ºs 3, 6, 7, 8 (vigor 2011-05-06). Investment payment requests
(claimed expenses, in order, including any advance request): at most four; the last ≥ 20 % of the total eligible
expense; the last payment needs completed training (if planned) and the use licence (if licensing applies). -/
def scheduleOk (totalEligible : Cents) (claims : List Cents) (trainingPlanned trainingDone licensing
    licence : Bool) : Bool :=
  match claims.getLast? with
  | none => false
  | some last =>
      decide (claims.length ≤ 4) && decide (20 * totalEligible ≤ 100 * last) &&
        (!trainingPlanned || trainingDone) && (!licensing || licence)

theorem last_claim_floor (total : Cents) (claims : List Cents) (a b c d : Bool)
    (h : scheduleOk total claims a b c d = true) (hsum : claims.sum ≤ total) :
    100 * (claims.sum - claims.getLast!) ≤ 80 * total := by
  unfold scheduleOk at h
  cases hl : claims.getLast? with
  | none => simp [hl] at h
  | some last =>
    simp only [hl, Bool.and_eq_true, decide_eq_true_eq] at h
    have : claims.getLast! = last := by
      rw [List.getLast!_eq_getLast?_getD, hl]; rfl
    rw [this]; unfold Cents at *; omega

/-! ## Art. 22 — reductions and recovery -/

/-- Source: Portaria 357-A/2008 [anexo] art. 22 n.ºs 1–2 (vigor 2011-05-06). The premium may be recovered in
proportion to the degree of non-compliance with the business plan when that degree exceeds 5 % (other reductions:
Regulation (UE) 65/2011). Degree in milli-percent; result floored to the cent. -/
def premiumRecovery (decided : Bool) (premium : Cents) (degree : Rate) : Cents :=
  if decided && decide (5000 < degree) then premium * degree / 100000 else 0

theorem recovery_cliff :
    premiumRecovery true 2000000 5000 = 0 ∧ premiumRecovery true 2000000 5001 = 100020 := by decide

end Law.Acts.Portaria_357_A_2008.P007
