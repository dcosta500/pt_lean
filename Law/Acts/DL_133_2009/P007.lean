import Law.Common

/-!
# DL 133/2009 (crédito aos consumidores), batch 007

## Articles formalized
Decree (ctx `decreto`): 2 (excluded operations and partial regimes), 8 (pre-contractual information for overdrafts
and other special contracts), 14 (information during the contract, 14 business-day deadline for the guarantee
release document), 16 (termination of open-ended contracts), 17 (right of withdrawal), 19 (early repayment and its
commission), 20 (acceleration / resolution for consumer default), 23 (overrunning), 23-A (prohibited commissions),
28 (usury), 30 (contraordenações), 31 (competence and split of coima revenue), 32 (alternative dispute resolution).

## Triaged
None (see `results/triage/DL_133_2009_007.jsonl`, empty).

## Modelling choices and readings
* `adrCompliant` (art. 32 n.º 3) also refuses an act dated before the event that starts the period.
* Money in cents, rates in milli-percent (`Law.Common`). Products of money and rate are kept exact in units of
  10⁻⁵ cent (`scaled`); the statute gives no rounding.
* "prazo de N dias" (calendar) is `start.addDays N`, a deed is in time when its date is `≤` that date. "N mês(es)"
  uses a local `addMonths` clamping the day to the end of the target month; "um ano" is `addMonths 12`.
* "dias úteis" (art. 14 n.º 6): Monday–Friday that are not holidays; holidays are a parameter `isHoliday`.
  `addBusinessDays` uses bounded fuel per step (30 days), enough for any real holiday calendar.
* Art. 2 n.º 1: every exclusion is an input `Bool` except c) (amount bounds, decided). n.º 5 overrides only c)
  ("Não obstante o disposto na alínea c)"): above 75 000 EUR, a renovation-works credit without real-estate security
  is covered; the other exclusions still apply. Alínea i) is garbled in the DB text ("2004/39/CE</`��"); the
  condition "sempre que ... intervenha nessa transacção" is an input.
* Art. 2 n.º 2-4: which provisions apply to each partial regime, at the level (article, n.º). `Coverage.partly`
  marks art. 5 n.º 5 (only alíneas a) to c)). "artigos 24.º e seguintes" / "29.º e seguintes" are read as every
  later article. n.º 3 ("apenas") is read as the special rule for one-month overdrafts, which also meet the n.º 2
  description ("no prazo de três meses").
* Art. 8: the required items are an enumeration; n.º 4 deems the creditor compliant when the filled ficha was
  given. Art. 3 contracts (n.º 5) and "if applicable" (alínea c)) are inputs.
* Art. 16: the consumer notice period (n.º 1-2) and the creditor notice (n.º 3) in months. Failure of form makes the
  creditor's act not opposable (n.º 6).
* Art. 17: the 14 days start at the later of conclusion and receipt of the contract copy (n.º 2); the declaration
  must be dispatched (n.º 3) in time on a durable medium. Interest (n.º 4-5) is at the nominal rate from use to
  payment; the day-count basis is not given and is a parameter.
* Art. 19 n.º 4: "superior a um ano" is `term > repayment + 12 months`. The caps are 0,5 % (500) and 0,25 % (250);
  n.º 6 caps the commission by the interest up to the end of the fixed-rate period (an input in cents).
* Art. 20 n.º 1 a): "falta de pagamento de duas prestações sucessivas que exceda 10 %" is read as at least two
  successive unpaid instalments whose amount is strictly above 10 % of the total credit.
* Art. 28: n.º 1 and n.º 2 are alternative grounds: usurious if TAEG > 5/4 of the type average OR > 3/2 of the
  overall average. The cap actually published by the Banco de Portugal (n.º 3) is a parameter. n.º 6 "reduzida a
  metade do limite máximo" is read literally: the rate becomes half of the cap (integer division of milli-percent).
* Art. 30: n.º 1 routes to RGICSF art. 210 m) / 212 (credit institutions) or RGCO arts. 17/21 (other creditors);
  those frames are outside this act and only the routing is encoded. n.º 2-3 frame for art. 5 (DGC) encoded.

## Findings
* `overdraft1M_usury_rule_not_applicable`: art. 2 n.º 3 says that to one-month overdrafts «apenas é aplicável» arts.
  1-4, ..., 24, 26 and «29.º e seguintes», leaving out art. 28, while art. 28 n.º 4 defines usury precisely for
  «facilidade de descoberto, que estabeleça a obrigação de reembolso do crédito no prazo de um mês».
  Only the list is incomplete: the usury limit does apply to these overdrafts, because art. 28 n.º 4
  is written for them. The theorem is about the list, not about that effect. For overruns, the list
  of art. 2 n.º 4 has «artigos 26.º e seguintes», and that of n.º 2 «artigos 24.º e seguintes»; both
  include art. 28. Reading n.º 2 (three months) as also describing a one-month overdraft
  (`overdraft_regimes_overlap`) is a choice of this module.

## Notes (not findings)
* `guarantee_release_deadlines_differ`, `guarantee_release_example`: withdrawn as a finding. For the
  document that releases a real guarantee, art. 14 n.º 6 gives «um prazo de 14 dias úteis após o
  termo do contrato» and art. 23-A b) a «prazo máximo de quatorze (14) dias». Both are maximum
  periods for the same act, and a document sent within 14 calendar days meets the two: the periods
  differ, but the rules do not conflict.

## Left out
Art. 8 n.º 1, 3 (format), 9-10 (copy of the draft, distance contracts: encoded only as the timing rule of n.º 10);
art. 14 n.º 5 (BdP aviso); art. 16 n.º 5 exceptions beyond an input; art. 17 n.º 6 (preclusion of other withdrawal
rights); art. 19 n.º 3's "justa e objectivamente justificada" (an input); art. 20 n.º 2; art. 30 n.º 4 (criteria of
measure); art. 31 n.º 1-2 beyond the competence routing; art. 32 n.º 1, 4 (adequacy, FIN-NET) as inputs only.
-/

namespace Law.Acts.DL_133_2009.P007

open Law

/-- Local month arithmetic (clamps the day to the target month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 2 — scope -/

/-- Facts of a credit contract relevant to art. 2 n.º 1 and 5. -/
structure Contract where
  realEstateSecured : Bool          -- a)
  landOrBuildingPurpose : Bool      -- b)
  totalCredit : Cents               -- c)
  leaseWithoutPurchase : Bool       -- d)
  noInterestNoCharges : Bool        -- f)
  repayWithin3Months : Bool         -- g)
  insignificantCharges : Bool       -- g)
  creditorIsCreditInstitution : Bool -- g)
  employerSubsidiaryNotPublic : Bool -- h) (employer, subsidiary, free or below-market TAEG, not offered to public)
  investmentFirmIntervenes : Bool   -- i)
  courtOrAuthoritySettlement : Bool -- j)
  deferredDebtNoCharges : Bool      -- l)
  pawnOnly : Bool                   -- m)
  restrictedPublicLegalScheme : Bool -- n)
  renovationWorks : Bool            -- n.º 5
  deriving Repr

/-- Source: DL 133/2009 [decreto] art. 2 n.º 1 c) (vigor 2018-01-01). Amount exclusion: total credit below
200 EUR or above 75 000 EUR, except (n.º 5) renovation-works credit without real-estate security above 75 000 EUR. -/
def excludedByAmount (c : Contract) : Bool :=
  decide (c.totalCredit < 20000) ||
    (decide (7500000 < c.totalCredit) && !(c.renovationWorks && !c.realEstateSecured))

/-- Source: DL 133/2009 [decreto] art. 2 n.º 1 (vigor 2018-01-01). The decree does not apply: any of alíneas a)-n)
(e) revoked); g) does not exclude when the creditor is a credit institution. -/
def excluded (c : Contract) : Bool :=
  c.realEstateSecured || c.landOrBuildingPurpose || excludedByAmount c || c.leaseWithoutPurchase ||
  c.noInterestNoCharges ||
  (c.repayWithin3Months && c.insignificantCharges && !c.creditorIsCreditInstitution) ||
  c.employerSubsidiaryNotPublic || c.investmentFirmIntervenes || c.courtOrAuthoritySettlement ||
  c.deferredDebtNoCharges || c.pawnOnly || c.restrictedPublicLegalScheme

/-- Source: DL 133/2009 [decreto] art. 2 n.º 5 (vigor 2018-01-01). The n.º 5 carve-back only reaches alínea c): a
renovation credit above 75 000 EUR that is excluded on another ground stays excluded. -/
theorem n5_only_overrides_c (c : Contract) (h : c.landOrBuildingPurpose = true) : excluded c = true := by
  simp [excluded, h]

theorem renovation_above_cap_covered :
    excludedByAmount ⟨false, false, 10000000, false, false, false, false, false, false, false, false, false,
      false, false, true⟩ = false := by decide

/-- Partial regimes of art. 2 n.º 2-4. -/
inductive Regime
  | full
  | overdraft3M      -- n.º 2: overdraft repayable on demand or within three months
  | overdraft1M      -- n.º 3: overdraft repayable within one month
  | overrun          -- n.º 4: ultrapassagem de crédito
  deriving DecidableEq, Repr

inductive Coverage | none | partly | full
  deriving DecidableEq, Repr

/-- Source: DL 133/2009 [decreto] art. 2 n.º 2 (vigor 2018-01-01). Regime n.º 2 applies to an overdraft repayable on
demand or within three months (term in months). -/
def n2Describes (isOverdraft onDemand : Bool) (termMonths : Nat) : Bool :=
  isOverdraft && (onDemand || decide (termMonths ≤ 3))

/-- Source: DL 133/2009 [decreto] art. 2 n.º 3 (vigor 2018-01-01). Regime n.º 3 applies to an overdraft repayable
within one month. -/
def n3Describes (isOverdraft : Bool) (termMonths : Nat) : Bool :=
  isOverdraft && decide (termMonths ≤ 1)

/-- Source: DL 133/2009 [decreto] art. 2 n.º 2 (vigor 2018-01-01). Classification, with n.º 3 as the special rule
for one-month overdrafts and n.º 4 for overruns. -/
def regime (isOverdraft onDemand isOverrun : Bool) (termMonths : Nat) : Regime :=
  if isOverrun then .overrun
  else if !onDemand && n3Describes isOverdraft termMonths then .overdraft1M
  else if n2Describes isOverdraft onDemand termMonths then .overdraft3M
  else .full

/-- Source: DL 133/2009 [decreto] art. 2 n.º 2 (vigor 2018-01-01). Which provisions (article, n.º) apply under each
regime of n.º 2 (overdraft 3 months), n.º 3 (one month) and n.º 4 (overrun); `n = 0` stands for any n.º. -/
def coverage : Regime → Nat → Nat → Coverage
  | .full, _, _ => .full
  | .overdraft3M, a, n =>
      if a ≤ 4 then .full
      else if a = 5 then (if n = 1 ∨ n = 3 ∨ n = 4 then .full else if n = 5 then .partly else .none)
      else if a = 6 then (if n = 9 then .full else .none)
      else if 8 ≤ a ∧ a ≤ 11 then .full
      else if a = 12 then (if n = 1 ∨ n = 2 ∨ n = 5 then .full else .none)
      else if a = 15 ∨ a = 18 ∨ a = 21 ∨ 24 ≤ a then .full
      else .none
  | .overdraft1M, a, n =>
      if a ≤ 4 then .full
      else if a = 5 then (if n = 1 ∨ n = 3 ∨ n = 4 then .full else if n = 5 then .partly else .none)
      else if a = 8 then (if n = 8 then .full else .none)
      else if a = 10 ∨ a = 11 then .full
      else if a = 12 then (if n = 1 ∨ n = 2 then .full else .none)
      else if a = 15 ∨ a = 24 ∨ a = 26 ∨ 29 ≤ a then .full
      else .none
  | .overrun, a, _ =>
      if a ≤ 4 ∨ a = 23 ∨ 26 ≤ a then .full else .none

/-- A one-month overdraft also meets the description of n.º 2. -/
theorem overdraft_regimes_overlap : n2Describes true false 1 = true ∧ n3Describes true 1 = true := by decide

/-- Finding: the list of art. 2 n.º 3 leaves out art. 28, whose n.º 4 is written for one-month
overdrafts; the list of n.º 2 includes it. This is an omission in the list: art. 28 n.º 4 applies by
its own words. -/
theorem overdraft1M_usury_rule_not_applicable :
    coverage (regime true false false 1) 28 4 = .none ∧ coverage .overdraft3M 28 4 = .full := by decide

/-! ## Art. 8 — pre-contractual information -/

inductive InfoItem
  | a6_type | a6_creditor | a6_amount | a6_duration | a6_nominalRate | a6_dbConsult | a6_bindingPeriod
  | taegExample | extinction | repayOnDemand | lateInterest | overdraftCharges
  | paymentSchedule | earlyRepayment
  deriving DecidableEq, Repr

/-- Source: DL 133/2009 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Items required: art. 6 n.º 3 a)-d), f), r), t);
TAEG with examples; extinction; for n.º 2 art. 2 contracts, on-demand repayment (if applicable) and charges; late
interest; and (n.º 5) for art. 3 contracts, the payment schedule and early repayment. -/
def requiredItems (art2n2 onDemandApplicable art3 : Bool) : List InfoItem :=
  [.a6_type, .a6_creditor, .a6_amount, .a6_duration, .a6_nominalRate, .a6_dbConsult, .a6_bindingPeriod,
   .taegExample, .extinction, .lateInterest] ++
  (if art2n2 && onDemandApplicable then [.repayOnDemand] else []) ++
  (if art2n2 then [.overdraftCharges] else []) ++
  (if art3 then [.paymentSchedule, .earlyRepayment] else [])

/-- Source: DL 133/2009 [decreto] art. 8 n.º 7 (vigor 1900-01-01). Minimum by telephone with immediate overdraft:
art. 6 n.º 3 c) and f), art. 8 n.º 2 a) and c), plus the duration for art. 3 contracts; n.º 8 extends the first
period to one-month overdrafts. -/
def phoneMinimum (onDemandApplicable art3 : Bool) : List InfoItem :=
  [.a6_amount, .a6_nominalRate, .taegExample] ++ (if onDemandApplicable then [.repayOnDemand] else []) ++
  (if art3 then [.a6_duration] else [])

/-- Source: DL 133/2009 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Compliance: the filled European standard ficha
counts as full compliance; otherwise every required item must be provided. -/
def art8Compliant (art2n2 onDemandApplicable art3 fichaFilled : Bool) (given : List InfoItem) : Bool :=
  fichaFilled || (requiredItems art2n2 onDemandApplicable art3).all (fun i => given.contains i)

/-- Source: DL 133/2009 [decreto] art. 8 n.º 10 (vigor 1900-01-01). For a distance contract concluded at the
consumer's request by a means that does not allow the information, the duties of n.º 1, 2, 5 move to immediately
after conclusion (the date the information is due). -/
def art8InfoDue (distanceUnable : Bool) (proposal conclusion : Date) : Date :=
  if distanceUnable then conclusion else proposal

/-- The phone minimum never asks for an item outside the full list (for an n.º 2 overdraft). -/
theorem phone_minimum_within_required (od a3 : Bool) :
    (phoneMinimum od a3).all (fun i => (requiredItems true od a3).contains i) = true := by
  cases od <;> cases a3 <;> decide

/-! ## Art. 14 — information during the contract -/

/-- Source: DL 133/2009 [decreto] art. 14 n.º 1 (vigor 2025-12-10). A nominal-rate change is properly notified when
the consumer was informed on a durable medium before it takes effect, or (n.º 3) when periodic information was
stipulated, the change results from the reference rate and the new reference rate is published and accessible at the
creditor's premises. -/
def rateChangeNotified (durable : Bool) (informed effective : Date)
    (periodicStipulated fromReferenceRate refPublishedAccessible : Bool) : Bool :=
  (durable && decide (informed < effective)) ||
  (periodicStipulated && fromReferenceRate && refPublishedAccessible)

/-- Source: DL 133/2009 [decreto] art. 14 n.º 4 (vigor 2025-12-10). Any other modification needs prior information on
a durable medium with the description, term, consent need (a)) and complaint channel (b)). -/
def otherChangeNotified (durable descriptionGiven complaintInfoGiven : Bool) (informed applied : Date) : Bool :=
  durable && descriptionGiven && complaintInfoGiven && decide (informed < applied)

/-- A business day: Monday to Friday and not a holiday. -/
def isBusinessDay (isHoliday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !isHoliday d

/-- Next business day after `d` (fuel bounds the search). -/
def nextBusinessDay (isHoliday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | f + 1 => let e := d.addDays 1; if isBusinessDay isHoliday e then e else nextBusinessDay isHoliday e f

def addBusinessDays (isHoliday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addBusinessDays isHoliday (nextBusinessDay isHoliday d 30) n

/-- Source: DL 133/2009 [decreto] art. 14 n.º 6 (vigor 2025-12-10). Last day to issue and send the guarantee release
document: 14 business days after the end of the contract (early total repayment or natural term). -/
def guaranteeDocDeadline14 (isHoliday : Date → Bool) (contractEnd : Date) : Date :=
  addBusinessDays isHoliday contractEnd 14

/-- Source: DL 133/2009 [decreto] art. 14 n.º 6 (vigor 2025-12-10). Duty breached: real guarantees exist, the
consumer fully complied, and the document was not sent by the deadline or a commission was charged for it. -/
def art14n6Breach (isHoliday : Date → Bool) (realGuarantee fullyComplied : Bool) (contractEnd sent : Date)
    (feeCharged : Bool) : Bool :=
  realGuarantee && fullyComplied &&
    (decide (guaranteeDocDeadline14 isHoliday contractEnd < sent) || feeCharged)

/-- Calendar days needed for `n` business days after a day of weekday `wd`, with no holidays. -/
def spanWeekdays : Nat → Nat → Nat
  | _, 0 => 0
  | wd, n + 1 =>
      let k := if wd % 7 = 4 then 3 else if wd % 7 = 5 then 2 else 1
      k + spanWeekdays ((wd + k) % 7) n

/-! ## Art. 23-A — prohibited commissions -/

/-- Source: DL 133/2009 [decreto] art. 23-A b) (vigor 2021-01-01). Last day for the guarantee release document: 14
days (read as calendar days) after the end of the contract. -/
def guaranteeDocDeadline23A (contractEnd : Date) : Date := contractEnd.addDays 14

inductive CommissionKind
  | instalmentProcessing (byCreditorOrRelated : Bool)
  | guaranteeReleaseDoc
  | debtDeclarationForSocialSupport (ordinalInYear : Nat)
  | other
  deriving Repr

/-- Source: DL 133/2009 [decreto] art. 23-A (vigor 2021-01-01). The creditor may not charge: a) instalment processing
done by itself or a related entity; b) the guarantee release document; c) debt declarations for access to social
support and public services, up to six per year. -/
def commissionProhibited : CommissionKind → Bool
  | .instalmentProcessing own => own
  | .guaranteeReleaseDoc => true
  | .debtDeclarationForSocialSupport k => decide (k ≤ 6)
  | .other => false

/-- The 14 business days of art. 14 n.º 6 are, with no holidays and from any weekday, at least 18
calendar days, more than the 14 days of art. 23-A b). Not a conflict: both are maximum periods, and
the shorter one meets the two. -/
theorem guarantee_release_deadlines_differ : ∀ wd, wd < 7 → 18 ≤ spanWeekdays wd 14 := by decide

/-- Concrete case: contract ending Tuesday 2026-12-15; the document sent on 2026-12-31 meets art. 14 n.º 6 (no
holidays) but breaches art. 23-A b). -/
theorem guarantee_release_example :
    guaranteeDocDeadline23A ⟨2026, 12, 15⟩ < ⟨2026, 12, 31⟩ ∧
    ¬ (guaranteeDocDeadline14 (fun _ => false) ⟨2026, 12, 15⟩ < ⟨2026, 12, 31⟩) := by decide +kernel

/-! ## Art. 16 — open-ended contracts -/

/-- Source: DL 133/2009 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A stipulated consumer notice period is valid only
up to one month; without stipulation the consumer may terminate at any time, free and without reason (n.º 1). -/
def consumerNoticeValid (stipulatedMonths : Nat) : Bool := decide (stipulatedMonths ≤ 1)

/-- Source: DL 133/2009 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Earliest date the consumer's termination takes
effect: the notice date, or after the stipulated notice (if valid, otherwise capped at one month). -/
def consumerTerminationEffective (stipulatedMonths : Nat) (notice : Date) : Date :=
  addMonths notice (min stipulatedMonths 1)

/-- Source: DL 133/2009 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Creditor's termination by notice is opposable
(n.º 6) only with express contractual clause, at least two months' notice, on paper or durable medium. -/
def creditorTerminationOpposable (clause durable : Bool) (notice effective : Date) : Bool :=
  clause && durable && decide (addMonths notice 2 ≤ effective)

/-- Source: DL 133/2009 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Creditor's resolution needs express clause and
objectively justified reasons; n.º 5-6: reasons communicated on durable medium (before, or if impossible immediately
after), unless such communication is prohibited by law or contrary to public order/security. -/
def creditorResolutionOpposable (clause objectivelyJustified reasonsGivenDurable communicationForbidden : Bool) :
    Bool :=
  clause && objectivelyJustified && (reasonsGivenDurable || communicationForbidden)

/-! ## Art. 17 — withdrawal -/

/-- Source: DL 133/2009 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Start of the withdrawal period: the conclusion
date, or receipt of the contract copy and art. 12 information if later. -/
def withdrawalStart (conclusion receipt : Date) : Date := maxDate conclusion receipt

/-- Source: DL 133/2009 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Withdrawal effective: declaration dispatched on
paper or durable medium within 14 calendar days of the start (n.º 3). It may come before the receipt
of the documents, but not before the contract that it revokes. -/
def withdrawalEffective (conclusion receipt dispatched : Date) (durable : Bool) : Bool :=
  durable && decide (conclusion ≤ dispatched) &&
    decide (dispatched ≤ (withdrawalStart conclusion receipt).addDays 14)

/-- Contract of 5 March 2026, with the copy received on the 10th: a declaration of the 6th counts,
one of the 4th does not. -/
example :
    withdrawalEffective ⟨2026, 3, 5⟩ ⟨2026, 3, 10⟩ ⟨2026, 3, 6⟩ true = true ∧
    withdrawalEffective ⟨2026, 3, 5⟩ ⟨2026, 3, 10⟩ ⟨2026, 3, 4⟩ true = false := by decide +kernel

/-- Source: DL 133/2009 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Last day for the consumer to repay capital and
interest: 30 days after dispatch. -/
def withdrawalRepaymentDeadline (dispatched : Date) : Date := dispatched.addDays 30

/-- Source: DL 133/2009 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Amount due after withdrawal, scaled by
`100000 * dayBasis`: capital, interest at the nominal rate for the days from use to payment, and non-refundable
charges paid to Public Administration; nothing else. -/
def withdrawalOwedScaled (capital : Cents) (nominal : Rate) (days dayBasis : Nat) (adminCharges : Cents) : Int :=
  (capital + adminCharges) * 100000 * dayBasis + scaled capital nominal * days

/-! ## Art. 19 — early repayment -/

/-- Source: DL 133/2009 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Notice of early repayment valid: at least 30
calendar days, on paper or durable medium. -/
def earlyRepaymentNoticeValid (durable : Bool) (notice repayment : Date) : Bool :=
  durable && decide (notice.addDays 30 ≤ repayment)

/-- Source: DL 133/2009 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Maximum early repayment commission (units of
10⁻⁵ cent): 0 if paid by credit insurance, overdraft or a non-fixed-rate period (n.º 3, 5); else 0,5 % of the capital
repaid if more than a year remains to the term, otherwise 0,25 %; never above the interest up to the end of the
fixed-rate period (n.º 6). -/
def maxEarlyCommission (repaid : Cents) (repayment term : Date) (fixedRate insurancePaid overdraft : Bool)
    (interestToFixedEnd : Cents) : Int :=
  if insurancePaid || overdraft || !fixedRate then 0
  else
    min (scaled repaid (if addMonths repayment 12 < term then 500 else 250)) (interestToFixedEnd * 100000)

/-- Cliff at one year: the cap halves when the remaining period moves from just over to exactly one year. -/
theorem early_commission_cliff :
    maxEarlyCommission 1000000 ⟨2026, 1, 1⟩ ⟨2027, 1, 2⟩ true false false 1000000 = 500000000 ∧
    maxEarlyCommission 1000000 ⟨2026, 1, 1⟩ ⟨2027, 1, 1⟩ true false false 1000000 = 250000000 := by decide

theorem early_commission_le_half_pct (r : Int) (h : 0 ≤ r) (a b : Date) (f i o : Bool) (x : Int) :
    maxEarlyCommission r a b f i o x ≤ r * 500 := by
  unfold maxEarlyCommission scaled
  split
  · omega
  · rw [Int.min_def]; split <;> split <;> omega

/-! ## Art. 20 — consumer default -/

/-- Source: DL 133/2009 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The creditor may invoke loss of the term benefit
or resolve only if (a) at least two successive instalments are unpaid and exceed 10 % of the total credit, and (b) a
supplementary period of at least 15 days was granted, with express warning, and payment did not follow. -/
def mayAccelerate (successiveUnpaid : Nat) (unpaid totalCredit : Cents) (graceDays : Nat)
    (warned paidInGrace : Bool) : Bool :=
  decide (2 ≤ successiveUnpaid) && decide (totalCredit < 10 * unpaid) && decide (15 ≤ graceDays) && warned &&
    !paidInGrace

/-- A single unpaid instalment, however large (e.g. a final balloon), never allows acceleration or resolution. -/
theorem single_instalment_never_enough (u t : Cents) (g : Nat) (w p : Bool) :
    mayAccelerate 1 u t g w p = false := by simp [mayAccelerate]

/-! ## Art. 23 — overrunning -/

/-- Source: DL 133/2009 [decreto] art. 23 n.º 3 (vigor 1900-01-01). The creditor must inform immediately (overrun,
amount exceeded, nominal rate, sanctions/charges) when a significant overrun lasts more than one month. -/
def overrunNoticeDue (significant : Bool) (overrunStart today : Date) : Bool :=
  significant && decide (addMonths overrunStart 1 < today)

/-! ## Art. 28 — usury -/

/-- Source: DL 133/2009 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Usurious if the TAEG at conclusion exceeds by a
quarter the previous-quarter average TAEG for the contract type, or (n.º 2) by 50 % the overall average. -/
def usuriousByAverages (taeg typeAvg allAvg : Rate) : Bool :=
  decide (5 * typeAvg < 4 * taeg) || decide (3 * allAvg < 2 * taeg)

/-- Source: DL 133/2009 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The binding maximum is the one published by the
Banco de Portugal each quarter for the next; it is the lower of the two n.º 1/2 thresholds (in milli-percent,
exact up to integer division). -/
def usuryCap (typeAvg allAvg : Rate) : Rate := min (5 * typeAvg / 4) (3 * allAvg / 2)

/-- Source: DL 133/2009 [decreto] art. 28 n.º 4 (vigor 1900-01-01). Usury test by contract kind against the published
caps: ordinary contracts compare TAEG with their cap; one-month overdrafts (n.º 4) compare TAEG with the cap for
overdrafts over one month; overruns (n.º 5) compare the TAN with that same cap. -/
def usurious (kind : Regime) (taeg tan capOwn capOverdraftLong : Rate) : Bool :=
  match kind with
  | .overdraft1M => decide (capOverdraftLong < taeg)
  | .overrun => decide (capOverdraftLong < tan)
  | _ => decide (capOwn < taeg)

/-- Source: DL 133/2009 [decreto] art. 28 n.º 6 (vigor 1900-01-01). A rate above the cap is automatically reduced to
half of the cap; contracts already concluded or in force before the rule are unaffected (n.º 7). -/
def effectiveRate (rate cap : Rate) (preexisting : Bool) : Rate :=
  if !preexisting && cap < rate then cap / 2 else rate

/-- Cliff: one milli-percent above the cap drops the rate from the cap to half of it. -/
theorem usury_reduction_cliff (cap : Int) :
    effectiveRate cap cap false = cap ∧ effectiveRate (cap + 1) cap false = cap / 2 := by
  simp [effectiveRate]; omega

theorem usury_cap_implies_not_usurious (t a b : Int) (h : t ≤ usuryCap a b) :
    usuriousByAverages t a b = false := by
  unfold usuryCap at h; rw [Int.le_min] at h; simp [usuriousByAverages]; omega

/-! ## Art. 30 — contraordenações -/

inductive Route | rgicsf_210m_212 | rgco_17_21
  deriving DecidableEq, Repr

/-- Source: DL 133/2009 [decreto] art. 30 n.º 1 (vigor 2021-01-01). Frame applicable to the listed violations: the
RGICSF (art. 210 m), 212) for credit institutions, even via intermediary; the RGCO (arts. 17, 21) for other creditors. -/
def route (creditInstitution : Bool) : Route := if creditInstitution then .rgicsf_210m_212 else .rgco_17_21

/-- Source: DL 133/2009 [decreto] art. 30 n.º 2 (vigor 2021-01-01). Coima frame (cents) for art. 5 violations under
DGC competence: 20 000 to 44 000 EUR; n.º 3 halves both limits for attempt or negligence. -/
def art5CoimaFrame (attemptOrNegligence : Bool) : Cents × Cents :=
  if attemptOrNegligence then (1000000, 2200000) else (2000000, 4400000)

/-! ## Art. 31 — competence and revenue -/

inductive Authority | bancoDePortugal | dgc
  deriving DecidableEq, Repr

/-- Source: DL 133/2009 [decreto] art. 31 n.º 2 (vigor 1900-01-01). DGC supervises, investigates and decides art. 5
violations; everything else is Banco de Portugal (n.º 1). -/
def competentAuthority (violatedArticle : Nat) : Authority :=
  if violatedArticle = 5 then .dgc else .bancoDePortugal

/-- Source: DL 133/2009 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Split of DGC coima revenue (art. 5): 60 % State,
40 % DGC (c) revoked), in units of cents × 100. -/
def revenueSplitScaled (amount : Cents) : Int × Int := (amount * 60, amount * 40)

theorem revenue_split_complete (x : Int) : (revenueSplitScaled x).1 + (revenueSplitScaled x).2 = x * 100 := by
  simp [revenueSplitScaled]; omega

/-! ## Art. 32 — ADR -/

/-- Source: DL 133/2009 [decreto] art. 32 n.º 2 (vigor 2018-01-01). The lender complies if it adheres to at least two
ADR entities under Lei 144/2015 and (n.º 3) communicates them to the Banco de Portugal within 15 days of adhesion;
cross-border routing to a FIN-NET entity (n.º 4) is an input. -/
def adrCompliant (entities : Nat) (adhesion communicated : Date) (finNetRouting : Bool) : Bool :=
  decide (2 ≤ entities) && decide (adhesion ≤ communicated) &&
    decide (communicated ≤ adhesion.addDays 15) && finNetRouting

end Law.Acts.DL_133_2009.P007
