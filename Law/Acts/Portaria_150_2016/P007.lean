import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 150/2016 (PDR 2020 forestry aid): eligibility, obligations, aid form, procedure, payments, reductions

## Articles formalized
6 and 12 (beneficiary eligibility, chapters II and III), 7 and 13 (operation eligibility), 16 (obligations),
17 (form, level and limits of aid), 20 (analysis and decision deadlines), 22 (acceptance term),
23 (execution deadlines), 24 (payment requests), 28 (reductions and exclusions). Nothing is triaged.

## Modelling choices and readings
* Money in `Cents`, percentages in milli-percent (`Rate`); "autonomia financeira" (AF) is equity / total assets,
  compared exactly: `AF ≥ 20 %` ⇔ `equity * 100000 ≥ 20000 * assets` (assets > 0).
* Conditions that turn on judgment or on other acts ("legalmente constituídos", the criteria of art. 13 of
  DL 159/2014, the objectives of art. 2, "coerência técnica", positive VAL, ...) are `Bool` inputs. The REFI rate
  used for the VAL is not computed.
* Art. 6/12 n.ºs 2–5: a deferred condition is met if it holds at the application or, where the article allows, at
  the later moment it names (first payment request for c); acceptance of the aid for f) when there was no activity);
  g) may be proved with prior-year data, with more recent ROC-certified data dated before the application (n.º 4),
  or is replaced, for candidates without activity, by equity ≥ 25 % of the eligible cost (n.º 5).
* Art. 7/13 n.º 1 a): "custo total elegível ... superior a 25 000 euros e inferior a 4 000 000 de euros de
  investimento total" is read literally: the floor applies to the eligible cost and the ceiling (strict) to the
  total investment; both bounds are strict. n.º 2 lifts the ceiling for OPF and OCPF.
* Art. 17 n.º 1: the 2 M€ non-refundable ceiling is "por beneficiário"; the eligible investment already approved
  for the same beneficiary (group, n.º 2) is an input `prior`, and the split applies to the current operation.
* Art. 20/22: "dias úteis" are counted with `Law.Prazos.addC` over any calendar `C` (`C.biz`), start day
  excluded. Art. 22 does not say from when the 30 working days run; the start is an input.
  Art. 24 n.º 7 ("90 dias") does not say working days: plain day numbers.
* Art. 23 counts months with `Law.Prazos.addMonths` (CC 279 c) style); art. 17 n.ºs 5–6 count in years
  (`Nat` year offsets from each payment).
* "Suscetível de determinar" (art. 28 n.ºs 3 and 7) is discretionary: a `Bool` decision input; art. 28 n.º 4
  ("determina") and n.º 5 are mandatory.

## Notes (not findings)
* Art. 6 n.ºs 4 and 5 refer to "alínea g) do número anterior", but n.º 3 has no alíneas; the meaning is plainly
  n.º 1 g), as art. 12 n.ºs 4 and 5 (same text, chapter III) say "alínea g) do n.º 1". Modelled as n.º 1 g).
* Art. 16 f) only requires keeping "contabilidade organizada ou simplificada", whereas art. 6/12 f) require
  organised accounting at application (`simplified_accounting_after_approval`).
* The art. 6/12 n.º 5 exemption is only pre-project: a new entity must still reach AF ≥ 20 % post-project
  (art. 16 l)) (`new_entity_exempt_pre_not_post`).
* Art. 13 omits the OCM única condition of art. 7 n.º 1 c); different chapters, not an inconsistency.
* Art. 20: the decision deadline is always exactly 15 working days after the opinion deadline (`decision_after_opinion`).

## Findings
None.

## Left out
Art. 17 n.º 3 levels (annex IV) and art. 28 n.º 2 (annex V): annex tables are not part of this batch.
Art. 28 n.ºs 1 and 6 only refer to EU regulations and other acts. Art. 24 n.ºs 1–3 (electronic form, IFAP
procedures, accepted means of payment) are kept only as a `Bool` on the means of payment. Art. 20 n.ºs 2, 4, 5
(documents, selection, prior hearing) are procedural.
-/

namespace Law.Acts.Portaria_150_2016.P007
open Law Law.Prazos

/-! ## Common: financial autonomy -/

/-- AF = equity / assets is at least `r` milli-percent (exact). -/
def afAtLeast (r : Rate) (equity assets : Cents) : Bool :=
  decide (0 < assets) && decide (r * assets ≤ equity * 100000)

/-- 20 % in milli-percent: the AF threshold of art. 6/12 g) and art. 16 l). -/
def afMin : Rate := 20000

/-! ## Art. 6 and 12: beneficiary eligibility -/

/-- Financial data used for art. 6/12 g): equity and assets. -/
structure Balance where
  equity : Cents
  assets : Cents

/-- Inputs of art. 6/12 n.º 1 (conditions at the date of the application unless deferred). -/
structure Candidate where
  dl159Art13 : Bool            -- criteria of art. 13 DL 159/2014 (not formalized here)
  legallyConstituted : Bool    -- a)
  legalConditions : Bool       -- b)
  taxSSAtApplication : Bool    -- c) at the application
  taxSSAtFirstPayment : Bool   -- c) at the first payment request (n.º 2)
  feaderRegularOrGuarantee : Bool -- d)
  noCriminalConviction : Bool  -- e)
  orgAccountsAtApplication : Bool -- f) at the application
  orgAccountsAtAcceptance : Bool  -- f) at acceptance of the aid (n.º 3)
  noPriorActivity : Bool       -- "não tenha desenvolvido qualquer atividade"
  priorYear : Option Balance   -- g) indicator of the year before the application
  recent : Option Balance      -- g) more recent data (n.º 4)
  recentBeforeApplication : Bool  -- n.º 4: reports to a date before the application
  recentRocCertified : Bool       -- n.º 4: certified by a ROC
  ownFunds : Cents             -- n.º 5: own funds supporting the investment
  eligibleCost : Cents         -- n.º 5: total eligible investment cost
  shareholderLoansCommitment : Bool -- h)

/-- Source: Portaria 150/2016 [decreto] art. 6 n.º 1 g) (vigor 2019-05-11). Pre-project AF ≥ 20 % on the prior-year
indicator or, per n.º 4, on more recent ROC-certified data dated before the application.
Source: Portaria 150/2016 [decreto] art. 12 n.º 1 g) (vigor 2019-05-11). Same rule, chapter III (n.º 4). -/
def afPreOk (c : Candidate) : Bool :=
  (match c.priorYear with
   | some b => afAtLeast afMin b.equity b.assets
   | none => false) ||
  (match c.recent with
   | some b => c.recentBeforeApplication && c.recentRocCertified && afAtLeast afMin b.equity b.assets
   | none => false)

/-- Source: Portaria 150/2016 [decreto] art. 6 n.º 5 (vigor 2019-05-11). Exemption from g) for candidates
without activity whose own funds cover ≥ 25 % of the eligible cost.
Source: Portaria 150/2016 [decreto] art. 12 n.º 5 (vigor 2019-05-11). Same exemption, chapter III. -/
def newEntityExempt (c : Candidate) : Bool :=
  c.noPriorActivity && decide (25 * c.eligibleCost ≤ 100 * c.ownFunds)

/-- Source: Portaria 150/2016 [decreto] art. 6 n.º 1, 2, 3 (vigor 2019-05-11). All conditions a)–h), with c) deferrable
to the first payment request and f) to acceptance for candidates without activity.
Source: Portaria 150/2016 [decreto] art. 12 n.º 1, 2, 3 (vigor 2019-05-11). Identical regime in chapter III. -/
def beneficiaryEligible (c : Candidate) : Bool :=
  c.dl159Art13 && c.legallyConstituted && c.legalConditions &&
  (c.taxSSAtApplication || c.taxSSAtFirstPayment) &&
  c.feaderRegularOrGuarantee && c.noCriminalConviction &&
  (c.orgAccountsAtApplication || (c.noPriorActivity && c.orgAccountsAtAcceptance)) &&
  (afPreOk c || newEntityExempt c) &&
  c.shareholderLoansCommitment

/-- An entity with prior activity cannot use the n.º 5 exemption: it must meet AF ≥ 20 %. -/
theorem active_needs_af (c : Candidate) (h : c.noPriorActivity = false)
    (he : beneficiaryEligible c = true) : afPreOk c = true := by
  simp [beneficiaryEligible, newEntityExempt, h] at he
  exact he.1.2

/-- A balance with non-positive equity never meets the AF threshold. -/
theorem af_needs_positive_equity (e a : Int) (h : e ≤ 0) : afAtLeast afMin e a = false := by
  unfold afAtLeast afMin
  by_cases ha : 0 < a
  · have : ¬ (20000 * a ≤ e * 100000) := by omega
    simp [ha, this]
  · simp [ha]

/-! ## Art. 7 and 13: operation eligibility -/

structure Operation where
  objectivesArt2 : Bool     -- fits the objectives of art. 2
  eligibleCost : Cents      -- a) custo total elegível apurado em sede de análise
  totalInvestment : Cents   -- a) investimento total
  opfOrOcpf : Bool          -- n.º 2
  addsValue : Bool          -- b)
  notOcmType : Bool         -- art. 7 c)
  startsAfterApplication : Bool -- art. 7 d) / art. 13 c)
  externalFinancing : Bool  -- art. 7 e) / 13 d)
  valPositive : Bool        -- art. 7 f) / 13 e) viability by VAL at the REFI rate
  coherent : Bool           -- art. 7 g) / 13 f)
  licensing : Bool          -- art. 7 h) / 13 g)

/-- 25 000 € floor (exclusive). -/
def costFloor : Cents := 2500000
/-- 4 000 000 € ceiling (exclusive). -/
def costCeiling : Cents := 400000000

/-- Source: Portaria 150/2016 [decreto] art. 7 n.º 1 a), n.º 2 (vigor 2019-05-11). Eligible cost > 25 000 € and total
investment < 4 000 000 €, ceiling lifted for OPF and OCPF.
Source: Portaria 150/2016 [decreto] art. 13 n.º 1 a), n.º 2 (vigor 2019-05-11). Same size window, chapter III. -/
def sizeOk (o : Operation) : Bool :=
  decide (costFloor < o.eligibleCost) && (o.opfOrOcpf || decide (o.totalInvestment < costCeiling))

/-- Source: Portaria 150/2016 [decreto] art. 7 n.º 1 (vigor 2019-05-11). Chapter II operation eligibility a)–h). -/
def operationEligibleII (o : Operation) : Bool :=
  o.objectivesArt2 && sizeOk o && o.addsValue && o.notOcmType && o.startsAfterApplication &&
  o.externalFinancing && o.valPositive && o.coherent && o.licensing

/-- Source: Portaria 150/2016 [decreto] art. 13 n.º 1 (vigor 2019-05-11). Chapter III operation eligibility a)–g)
(no OCM única condition). -/
def operationEligibleIII (o : Operation) : Bool :=
  o.objectivesArt2 && sizeOk o && o.addsValue && o.startsAfterApplication &&
  o.externalFinancing && o.valPositive && o.coherent && o.licensing

/-- Source: Portaria 150/2016 [decreto] art. 7 n.º 3 (vigor 2019-05-11). In the VAL computation at most 30 % of the
costs of the environmental and energy-efficiency components is quantified.
Source: Portaria 150/2016 [decreto] art. 13 n.º 3 (vigor 2019-05-11). Same cap, chapter III. -/
def valCountedOk (componentCost counted : Cents) : Bool :=
  decide (0 ≤ counted) && decide (100 * counted ≤ 30 * componentCost)

/-- Both bounds are strict: exactly 25 000 € is too small, and (non-OPF) exactly 4 000 000 € too big. -/
theorem size_bounds_strict (o : Operation) :
    (o.eligibleCost = 2500000 → sizeOk o = false) ∧
    (o.opfOrOcpf = false → o.totalInvestment = 400000000 → sizeOk o = false) := by
  constructor
  · intro h; simp [sizeOk, costFloor, h]
  · intro h1 h2; simp [sizeOk, costCeiling, h1, h2]

/-- Chapter II is stricter than chapter III (the extra OCM única condition). -/
theorem chapterII_implies_III (o : Operation) (h : operationEligibleII o = true) :
    operationEligibleIII o = true := by
  simp [operationEligibleII, operationEligibleIII] at *
  simp_all

/-! ## Art. 16: obligations -/

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 g), j) (vigor 2018-11-27). End (day number) of the period in
which activity must be kept and co-financed assets may not be leased or sold without authorisation: five years
after acceptance, or the conclusion of the operation if later. `fiveYearsLater` is acceptance + 5 years. -/
def holdingPeriodEnd (fiveYearsLater conclusion : Nat) : Nat := max fiveYearsLater conclusion

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 j) (vigor 2018-11-27). Leasing or selling co-financed assets on
day `d` breaches j) if inside the holding period and without prior authorisation of the managing authority. -/
def disposalBreach (acceptance fiveYearsLater conclusion d : Nat) (authorised : Bool) : Bool :=
  decide (acceptance ≤ d) && decide (d ≤ holdingPeriodEnd fiveYearsLater conclusion) && !authorised

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 l) (vigor 2018-11-27). Post-project AF ≥ 20 % at the last
payment. -/
def afPostOk (equity assets : Cents) : Bool := afAtLeast afMin equity assets

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 f) (vigor 2018-11-27). Accounting kept: organised or simplified. -/
inductive Accounting | organised | simplified | none
  deriving DecidableEq, Repr

def accountingKeptOk : Accounting → Bool
  | .organised => true
  | .simplified => true
  | .none => false

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 o), n.º 2 (vigor 2018-11-27). Start of physical execution is
proved by a non-advance payment request (`request`, day) within the deadline set for that purpose, possibly
extended by the manager (`extension`, 0 if none). -/
def startProved (deadline extension : Nat) (request : Option Nat) : Bool :=
  match request with
  | some d => decide (d ≤ deadline + extension)
  | none => false

/-- Source: Portaria 150/2016 [decreto] art. 16 n.º 1 (vigor 2018-11-27). The obligations a)–o) other than f), g), j),
l), o) are `Bool` inputs; the beneficiary complies iff all hold. -/
def obligationsOk (others : List Bool) (acc : Accounting) (activityKept noUnauthorisedDisposal : Bool)
    (equity assets : Cents) (startOk : Bool) : Bool :=
  others.all id && accountingKeptOk acc && activityKept && noUnauthorisedDisposal &&
  afPostOk equity assets && startOk

/-- Note: simplified accounting satisfies art. 16 f) though art. 6/12 f) require organised accounting at entry. -/
theorem simplified_accounting_after_approval : accountingKeptOk .simplified = true := rfl

/-- Note: a candidate without activity with no balance data at all is eligible on the AF criterion (n.º 5), while
the same AF ≥ 20 % is still required post-project. -/
theorem new_entity_exempt_pre_not_post (c : Candidate) (h1 : c.noPriorActivity = true)
    (h2 : 25 * c.eligibleCost ≤ 100 * c.ownFunds) (h3 : c.priorYear = none) (h4 : c.recent = none) :
    afPreOk c = false ∧ newEntityExempt c = true ∧ afPostOk 0 100 = false := by
  refine ⟨by simp [afPreOk, h3, h4], by simp [newEntityExempt, h1, h2], by decide⟩

/-- The holding period never ends before five years nor before the conclusion. -/
theorem holding_period_ge (f c : Nat) : f ≤ holdingPeriodEnd f c ∧ c ≤ holdingPeriodEnd f c := by
  unfold holdingPeriodEnd; omega

/-! ## Art. 17: form, level and limits -/

/-- 2 000 000 € non-refundable ceiling per beneficiary. -/
def grantCeiling : Cents := 200000000

/-- Source: Portaria 150/2016 [decreto] art. 17 n.º 1 (vigor 2023-07-29). Part of the current eligible investment
`cur` funded by non-refundable grant, given the eligible investment `prior` already counted for the same
beneficiary: up to 2 M€ in total. -/
def nonRefundableBase (prior cur : Cents) : Cents :=
  max 0 (min cur (grantCeiling - prior))

/-- Source: Portaria 150/2016 [decreto] art. 17 n.º 1 (vigor 2023-07-29). Part funded by refundable grant: the rest. -/
def refundableBase (prior cur : Cents) : Cents := cur - nonRefundableBase prior cur

/-- Source: Portaria 150/2016 [decreto] art. 17 n.º 2 (vigor 2023-07-29). Two candidates count as one beneficiary if
one holds ≥ 50 % of the other (directly or indirectly), or the same entity holds ≥ 50 % of both. Holdings in
milli-percent; `common` lists, per third entity, its holdings in A and in B. -/
def sameBeneficiary (aInB bInA : Rate) (common : List (Rate × Rate)) : Bool :=
  decide (50000 ≤ aInB) || decide (50000 ≤ bInA) ||
  common.any (fun p => decide (50000 ≤ p.1) && decide (50000 ≤ p.2))

/-- Source: Portaria 150/2016 [decreto] art. 17 n.º 4 (vigor 2023-07-29). At most three applications per beneficiary
during PDR 2020: a new one is admissible if fewer than three were supported. -/
def applicationAllowed (supportedSoFar : Nat) : Bool := decide (supportedSoFar < 3)

/-- Source: Portaria 150/2016 [decreto] art. 17 n.º 5, 6 (vigor 2023-07-29). Refundable grant: two years' grace and
amortisation within five years of each payment, extendable by two years on request. Returns (end of grace,
latest end of amortisation) in years after the payment. -/
def amortisation (extended : Bool) : Nat × Nat := (2, if extended then 7 else 5)

theorem split_sums (prior cur : Cents) :
    nonRefundableBase prior cur + refundableBase prior cur = cur := by
  unfold refundableBase; simp only [Cents] at *; omega

/-- Over all applications of a beneficiary, the non-refundable base never exceeds 2 M€. -/
theorem grant_cap (prior cur : Cents) (hp : 0 ≤ prior) :
    prior + nonRefundableBase prior cur ≤ max prior grantCeiling := by
  unfold nonRefundableBase grantCeiling; simp only [Cents] at *; omega

/-- A first operation of exactly 2 M€ or less is wholly non-refundable; every euro above is refundable. -/
theorem first_operation_split (cur : Cents) (h : 0 ≤ cur) :
    nonRefundableBase 0 cur = min cur 200000000 ∧
    refundableBase 0 cur = max 0 (cur - 200000000) := by
  unfold refundableBase nonRefundableBase grantCeiling; simp only [Cents] at *; omega

/-- The amortisation window after the grace period is 3 years (5 if extended). -/
theorem repayment_window (e : Bool) :
    (amortisation e).2 - (amortisation e).1 = if e then 5 else 3 := by
  cases e <;> rfl

/-! ## Art. 20: analysis and decision deadlines -/

/-- Source: Portaria 150/2016 [decreto] art. 20 n.º 3 (vigor 2018-03-01). Opinion within 45 working days of the
application deadline `dl`. -/
def opinionDeadline (C : Cal) (dl : Nat) : Nat := addC C.biz dl 45

/-- Source: Portaria 150/2016 [decreto] art. 20 n.º 6 (vigor 2018-03-01). Decision within 60 working days of `dl`. -/
def decisionDeadline (C : Cal) (dl : Nat) : Nat := addC C.biz dl 60

/-- Source: Portaria 150/2016 [decreto] art. 20 n.º 6 (vigor 2018-03-01). Communication within 5 working days of the
decision `d`. -/
def communicationDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 5

/-- Source: Portaria 150/2016 [decreto] art. 20 n.º 3, 6 (vigor 2018-03-01). The procedure is on time if the opinion,
decision and communication (day numbers) meet their deadlines. -/
def procedureOnTime (C : Cal) (dl opinion decision comm : Nat) : Bool :=
  decide (opinion ≤ opinionDeadline C dl) && decide (decision ≤ decisionDeadline C dl) &&
  decide (decision ≤ comm) && decide (comm ≤ communicationDeadline C decision)

/-- For every calendar, the decision deadline is exactly 15 working days after the opinion deadline. -/
theorem decision_after_opinion (C : Cal) (dl : Nat) :
    decisionDeadline C dl = addC C.biz (opinionDeadline C dl) 15 := by
  unfold decisionDeadline opinionDeadline
  exact addC_add C.biz dl 45 15

/-- For every calendar, a timely decision is communicated at the latest 65 working days after `dl`. -/
theorem communication_bound (C : Cal) (dl opinion decision comm : Nat)
    (h : procedureOnTime C dl opinion decision comm = true) : comm ≤ addC C.biz dl 65 := by
  simp [procedureOnTime] at h
  obtain ⟨⟨⟨_, hd⟩, _⟩, hc⟩ := h
  have h1 : communicationDeadline C decision ≤ communicationDeadline C (decisionDeadline C dl) :=
    addC_mono_s C.biz hd 5
  have h2 : communicationDeadline C (decisionDeadline C dl) = addC C.biz dl 65 := by
    unfold communicationDeadline decisionDeadline
    exact (addC_add C.biz dl 60 5).symm
  omega

/-! ## Art. 22: acceptance term -/

/-- Source: Portaria 150/2016 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term
is not submitted within 30 working days of `start`, unless there is a justified reason not attributable to the
beneficiary and accepted by the managing authority. `submitted` is the submission day, if any; `today` the day
of assessment. -/
def approvalLapsed (C : Cal) (start today : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  let dl := addC C.biz start 30
  !justifiedAccepted && decide (dl < today) &&
  (match submitted with
   | some s => decide (dl < s) || decide (today < s)
   | none => true)

theorem timely_acceptance_never_lapses (C : Cal) (start today s : Nat) (j : Bool)
    (h : s ≤ addC C.biz start 30) (hs : s ≤ today) : approvalLapsed C start today (some s) j = false := by
  have h1 : ¬ (addC C.biz start 30 < s) := by omega
  have h2 : ¬ (today < s) := by omega
  simp [approvalLapsed, h1, h2]

/-! ## Art. 23: execution deadlines -/

/-- Source: Portaria 150/2016 [decreto] art. 23 n.º 1, 2 (vigor 1900-01-01). Physical and financial execution must
start within 6 months and end within 24 months of the authenticated submission of the acceptance term `t`;
`extStart`/`extEnd` are the extensions (months) authorised by the manager in exceptional cases. -/
def executionOnTime (t start finish : Date) (extStart extEnd : Nat) : Bool :=
  decide (start ≤ addMonths t (6 + extStart)) && decide (finish ≤ addMonths t (24 + extEnd))

/-! ## Art. 24: payment requests -/

/-- Source: Portaria 150/2016 [decreto] art. 24 n.º 4 (vigor 2025-05-27). An advance is admissible up to 50 % of the
approved public expenditure, against a guarantee to IFAP of 100 % of the advance. -/
def advanceOk (publicExp advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ publicExp) && decide (advance ≤ guarantee)

/-- Source: Portaria 150/2016 [decreto] art. 24 n.º 3, 5, 6, 7, 8 (vigor 2025-05-27). Non-advance payment requests
(amounts, in order) are admissible if paid by accepted means, at most six, the last being ≥ 20 % of the total
eligible expenditure, and the last submitted within 90 days (+ IFAP extension) of the conclusion. -/
def paymentRequestsOk (requests : List Cents) (totalEligible : Cents) (acceptedMeans : Bool)
    (conclusion lastSubmitted extension : Nat) : Bool :=
  acceptedMeans && decide (requests.length ≤ 6) &&
  (match requests.getLast? with
   | some l => decide (5 * l ≥ totalEligible)
   | none => false) &&
  decide (lastSubmitted ≤ conclusion + 90 + extension)

/-- With the 20 % floor on the last instalment, the other (at most five) requests carry at most 80 % of a
request schedule that adds up to the total eligible expenditure. -/
theorem others_le_80 (others : List Cents) (l total : Cents) (hsum : others.sum + l = total)
    (h : 5 * l ≥ total) : 5 * others.sum ≤ 4 * total := by simp only [Cents] at *; omega

/-! ## Art. 28: reductions and exclusions -/

/-- Source: Portaria 150/2016 [decreto] art. 28 n.º 5 (vigor 2018-11-27). Failure, at the last payment request, of
a mandatory selection criterion reduces the payments made or to make by 25 % (exact, in 1/100 cents·100).
Returns the payments after reduction times 100. -/
def afterSelectionFailure (payments : Cents) (failed : Bool) : Int :=
  if failed then 75 * payments else 100 * payments

/-- Outcome of art. 28 n.ºs 3, 4, 7. -/
inductive Sanction | none | fullReturn | exclusionOrAnnulment | revocation
  deriving DecidableEq, Repr

/-- Source: Portaria 150/2016 [decreto] art. 28 n.º 3, 4, 7 (vigor 2018-11-27). Omission or false information for
the selection criteria determines exclusion/annulment with full return (mandatory, n.º 4); failure of the
eligibility criteria may lead to full return (n.º 3) and failure to prove the start of execution in time
(art. 16 o) or its extension) may lead to revocation (n.º 7), both at the authority's discretion. -/
def sanction (falseInfo eligFail authorityReturns startNotProved authorityRevokes : Bool) : Sanction :=
  if falseInfo then .exclusionOrAnnulment
  else if eligFail && authorityReturns then .fullReturn
  else if startNotProved && authorityRevokes then .revocation
  else .none

theorem false_info_always_excludes (a b c d : Bool) : sanction true a b c d = .exclusionOrAnnulment := rfl

/-- The 25 % reduction leaves exactly three quarters of the payments. -/
theorem reduction_quarter (p : Cents) : 4 * afterSelectionFailure p true = 3 * afterSelectionFailure p false := by
  unfold afterSelectionFailure; simp; omega

end Law.Acts.Portaria_150_2016.P007
