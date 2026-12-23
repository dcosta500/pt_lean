import Law.Common
import Law.Prazos.Counting

/-!
# Varios — batch 1932

## Articles formalized
* DL 70/2019 [corpo] arts. 27 (six-month deadline for the classification order, internal rules and guidelines; they
  take effect on the decree's entry into force), 31 (entry into force six months after publication on 2019-05-24).
* DL 4/2023 [decreto] arts. 6 (beneficiary eligibility a) to j); j) only for adverse events from 2023-01-01;
  85 % employment kept), 7 (≤ 18 months of investment from the first expense, + 12 months on authorisation; start
  within 6 months of the funding decision), 8 (eligible expense categories, TOC/ROC fees ≤ 5 000 €, expenses from the
  day of the adverse event), 10 (non-repayable grant, 100 % of net eligible expenses, capped by the damage cost, by
  300 000 € under de minimis and by the portaria cap under GBER art. 50; no cumulation; suspension), 11 (3-year
  retention of assets/investment; final claim within 90 days of the last invoice, extendable), 12 (decision in 30
  working days; approval lapses if the acceptance is not signed in 30 working days), 13 (20 % initial advance;
  advances+reimbursements ≤ 95 %; 30 working days to prove payment of an invoice advance).
* DL 21/2024 [decreto] arts. 4 (Incentiva+TP financing: 50 %–75 % of the CO2 surcharge revenue of year n-2 unless
  tariff obligations; floor = previous year × (1 + TAT); extraordinary ≤ 5 %; surplus / shortfall; publication by
  30 October), 10 (biennial review; unspent funds returned in 30 days; surplus split 50 % / 50 % pro rata effort;
  deficit borne by the AT).
* DL 44/2024 [corpo] arts. 2 (State guarantee for young buyers: 18–35, ≤ 8.º escalão, no urban property, first use,
  price ≤ 450 000 €, guarantee ≤ 15 %, full financing), 4 (regulations within 60 days of entry into force).
* Lei 3/1984 [corpo] arts. 10 (voluntary sterilisation: age over 25 unless therapeutic, written declaration),
  17 (complementary legislation within 120 days).
* Lei 142/1985 [corpo] arts. 4 (geodemographic requirements for new municipalities, four density bands), 5 (prior
  opinions in 60 days; absolute majority of members in office), 6 (no creation/extinction/modification in the 6
  months before general elections; by-elections), 7 (Government report within 90 days, extendable), 9 (mandatory
  contents; c) transfers within 2 years up to two thirds of the posts).

Triaged: DR 29/2012 arts. 4, 9; DR 30/2012 arts. 3, 10 (composition of bodies / pointer to an annexed map).

## Modelling choices and readings
* Money in `Cents`, percentages compared by cross-multiplication (no rounding: the texts set none).
* Working days are counts (holiday calendar outside the text); calendar months use a local `addMonths` (same day,
  clamped to the end of the month). Days elapsed are `Nat` counts from the stated trigger.
* Judgement facts (technical means, insurance triggered, "motivo justificado", "justificação fundamentada",
  CCDR authorisation, location in the listed concelhos) are `Bool` inputs.
* DL 4/2023 art. 6 n.º 1 f): "pelo menos 85 %" read as `100·after ≥ 85·before`, checked within six months of
  completion. Art. 6 n.º 1 d)/h): non-compliance caused directly by the adverse event is excused.
* DL 4/2023 art. 10: the de minimis (n.º 3) and the GBER portaria cap (n.º 2, a parameter) are alternative regimes;
  the damage cost (computed under the annex, not in this batch) is an input.
* DL 4/2023 art. 13 n.º 3: the 95 % is measured on the approved grant (or the grant re-computed on execution),
  taken as one input `base`.
* DL 21/2024 art. 4 n.º 4: the floor is the previous year's amount × (1 + TAT), TAT in milli-percent; exact in
  units of 10⁻⁵ cent.
* DL 21/2024 art. 10 n.º 3 b): the second half is split between the Fundo Ambiental and the municipalities in
  proportion to (FA transfers under art. 4 n.º 4) : (municipal minimum under art. 5 n.º 1); both amounts are inputs.
  Shares are exact rationals represented by numerator over the common denominator.
* DL 44/2024 art. 2 a): "entre 18 e 35 anos" inclusive at both ends. b): the IRS bracket is an input `Nat`.
* Lei 3/1984 art. 10 n.º 1: "maiores de 25 anos" read as aged 25 or more (as "maior de 18" is read for majority);
  the strict reading is `sterilisationAgeOkStrict`; they differ only at exactly 25 (`readings_differ_only_at_25`).
* Lei 142/1985 art. 4: density = electors / km² compared by cross-multiplication; "superior a" strict, "número
  mínimo" ≥. "Deverá ter em conta" is read as the list of cumulative requirements.
* Lei 142/1985 art. 6 n.º 1: forbidden window = [start of the legal election period − 6 months, start).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Theorems
* `dl70_deadline_eq_entry`: the approval deadline of art. 27 n.º 2 is the entry-into-force date of art. 31
  (2019-11-24).
* `extension_max_30_months`, `tocRoc_cap`, `grant_le_300k_deminimis`, `grant_le_damage`, `insurance_reduces_grant`.
* `advance_within_95`, `final_balance_ge_5pct` (DL 4/2023 art. 13).
* `consign_band_nonempty`, `extraordinary_le_5pct` (DL 21/2024 art. 4); `surplus_split_exact` (art. 10).
* `guarantee_max_67500` (DL 44/2024 art. 2).
* `density_bands_partition`, `electors_req_monotone`, `area_req_antitone` (Lei 142/1985 art. 4).
* `election_period_not_covered` (Lei 142/1985 art. 6, see notes).

## Findings
None.

## Notes (not findings)
* DL 4/2023 art. 10 n.º 7 says the insurers' information is «Para efeitos do disposto no n.º 2» (the portaria cap);
  the information is needed for the deduction of n.º 4. Wrong cross-reference, no rule changes.
* DL 70/2019 art. 27 n.º 2: the deadline for approval coincides with the entry into force, so instruments approved
  on time always take effect on that date (`dl70_deadline_eq_entry`).
* Lei 142/1985 art. 6 n.º 1 literally covers only the 6 months *before* the legal election period, not the period
  itself (`election_period_not_covered`); purposive reading would extend it. Not claimed as a finding.
* Lei 142/1985 art. 4: the elector requirement never decreases and the area requirement never increases with
  density; bands 2 and 3 share the 12 000 electors threshold.
* DL 21/2024 art. 4 n.º 3 a) caps the consigned amount at 75 % of the revenue while n.º 4 forbids a decrease of the
  transfers; n.º 9 resolves any shortfall by reinforcement, so no conflict.

## Left out
* DL 70/2019 art. 27 n.º 1 (working group, organisational); DL 4/2023 art. 12 n.ºs 1–3, 5–7
  (competence, form of signature); lists of obligations without decidable condition (DL 4/2023 art. 11 a)–c), e),
  f), h), i)); Lei 142/1985 art. 9 a), b), d), e) (contents of the law).
-/

namespace Law.Acts.Varios.P1932
open Law
open Law.Prazos (mesesAntes)

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 70/2019 -/

/-- Publication of DL 70/2019 (DR n.º 100/2019, Série I, 2019-05-24, as shown in the DB header). -/
def dl70Publication : Date := ⟨2019, 5, 24⟩

/-- Source: DL 70/2019 [corpo] art. 31 (vigor 1900-01-01). Entry into force six months after publication. -/
def dl70EntryIntoForce : Date := addMonths dl70Publication 6

/-- Source: DL 70/2019 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Deadline (six months after publication) to approve
the classification order (art. 3 n.º 1), internal rules and the guidelines of art. 22 n.º 1. -/
def dl70ApprovalDeadline : Date := addMonths dl70Publication 6

/-- Source: DL 70/2019 [corpo] art. 27 n.º 2 (vigor 1900-01-01). An instrument approved on `approval` is on time iff
by the deadline; on-time instruments take effect on the decree's entry into force (`none` = late). -/
def dl70InstrumentEffective (approval : Date) : Option Date :=
  if approval ≤ dl70ApprovalDeadline then some dl70EntryIntoForce else none

theorem dl70_deadline_eq_entry :
    dl70ApprovalDeadline = dl70EntryIntoForce ∧ dl70EntryIntoForce = ⟨2019, 11, 24⟩ := by decide

/-! ## DL 4/2023 -/

/-- Inputs for the beneficiary eligibility of DL 4/2023 art. 6. -/
structure Beneficiary where
  constitutedBeforeEvent : Bool       -- a)
  mayLegallyCarryOut : Bool            -- b)
  hasMeansByAcceptance : Bool          -- c)
  taxSSRegularByAcceptance : Bool      -- d)
  taxSSDebtCausedByEvent : Bool        -- d) exception
  insuranceTriggered : Bool            -- e)
  jobsBefore : Nat                     -- f) jobs one month before the event
  jobsAfter : Nat                      -- f) jobs kept
  monthsAfterCompletion : Nat          -- f) when the level is measured
  underRecoveryOrder : Bool            -- g)
  wageArrears : Bool                   -- h)
  wageArrearsCausedByEvent : Bool      -- h) exception
  inListedConcelho : Bool              -- i)
  activeInsurance : Bool               -- j)
  eventDate : Date

/-- Source: DL 4/2023 [decreto] art. 6 n.º 1 f) (vigor 2024-11-19). At least 85 % of the employment one month before
the event, reached at most six months after completion. -/
def employmentKept (b : Beneficiary) : Bool :=
  b.monthsAfterCompletion ≤ 6 && 85 * b.jobsBefore ≤ 100 * b.jobsAfter

/-- Source: DL 4/2023 [decreto] art. 6 n.º 2 (vigor 2024-11-19). Criterion j) applies only to adverse events from
2023-01-01. -/
def criterionJApplies (event : Date) : Bool := decide (Date.mk 2023 1 1 ≤ event)

/-- Source: DL 4/2023 [decreto] art. 6 n.º 1 (vigor 2024-11-19). Cumulative beneficiary eligibility a) to j). -/
def beneficiaryEligible (b : Beneficiary) : Bool :=
  b.constitutedBeforeEvent && b.mayLegallyCarryOut && b.hasMeansByAcceptance &&
  (b.taxSSRegularByAcceptance || b.taxSSDebtCausedByEvent) && b.insuranceTriggered &&
  employmentKept b && !b.underRecoveryOrder && (!b.wageArrears || b.wageArrearsCausedByEvent) &&
  b.inListedConcelho && (!criterionJApplies b.eventDate || b.activeInsurance)

/-- Before 2023 the lack of an active insurance does not exclude. -/
theorem no_insurance_ok_before_2023 (b : Beneficiary) (h : b.eventDate < ⟨2023, 1, 1⟩) :
    beneficiaryEligible b = beneficiaryEligible { b with activeInsurance := true } := by
  have : criterionJApplies b.eventDate = false := by
    unfold criterionJApplies; simp only [decide_eq_false_iff_not]
    intro h'; exact absurd h (Nat.not_lt.mpr h')
  simp [beneficiaryEligible, this, employmentKept]

/-- Source: DL 4/2023 [decreto] art. 7 n.º 1 a) (vigor 2024-11-19). Investment period of at most 18 months from the
first expense, or 18 + 12 months when the CCDR / funding entity authorises the extension (n.º 2). -/
def investmentEnd (firstExpense : Date) (extended : Bool) : Date :=
  addMonths firstExpense (if extended then 18 + 12 else 18)

/-- Source: DL 4/2023 [decreto] art. 7 n.º 1 (vigor 2024-11-19). Project eligibility: completion within the period
(n.º 1 a), n.º 2) and start within six months after the funding decision is communicated (b)). -/
def projectEligible (firstExpense completion decisionNotice start : Date) (extended : Bool) : Bool :=
  decide (completion ≤ investmentEnd firstExpense extended) &&
  decide (start ≤ addMonths decisionNotice 6)

theorem extension_max_30_months (t : Date) : investmentEnd t true = addMonths t 30 := rfl

/-- Expense categories of DL 4/2023 art. 8 n.º 1. -/
inductive Expense where
  | machinery | biological | it | rollingStock | stocks | studies | works | tocRoc
  deriving DecidableEq, Repr

/-- Source: DL 4/2023 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Eligible amount of one expense: incurred from the
day of the adverse event (n.º 2); studies and works only if contracted to unrelated third parties (f), g)); the
TOC/ROC validation fees capped at 5 000 € (h)). -/
def eligibleAmount (e : Expense) (amount : Cents) (expenseDate event : Date)
    (unrelatedThirdParty : Bool) : Cents :=
  if expenseDate < event then 0
  else match e with
    | .studies | .works => if unrelatedThirdParty then amount else 0
    | .tocRoc => min amount 500000
    | _ => amount

theorem tocRoc_cap (a : Cents) (d ev : Date) (u : Bool) :
    eligibleAmount .tocRoc a d ev u ≤ 500000 := by
  unfold eligibleAmount; simp only [Cents] at *; split <;> omega

/-- Aid regime of DL 4/2023 art. 10 n.ºs 2/3. -/
inductive Regime where
  | gber (portariaCap : Cents)   -- art. 50 Reg. 651/2014, cap set by the portaria of art. 15.º-A
  | deMinimis                    -- Reg. 2023/2831, 300 000 €

/-- Source: DL 4/2023 [decreto] art. 10 n.º 4 (vigor 2024-11-19). Eligible expenses net of insurance indemnities and
other donations/compensations for the damage (floored at 0). -/
def netEligible (eligible compensations : Cents) : Cents := max 0 (eligible - compensations)

/-- Source: DL 4/2023 [decreto] art. 10 n.º 3 (vigor 2024-11-19). Regime cap: 300 000 € under de minimis; the
portaria cap under GBER art. 50 (n.º 2). -/
def regimeCap : Regime → Cents
  | .gber c => c
  | .deMinimis => 30000000

/-- Source: DL 4/2023 [decreto] art. 10 n.º 5 (vigor 2024-11-19). Non-repayable grant (n.º 1): 100 % of the net
eligible expenses, not above the damage cost (n.º 6) nor the regime cap; zero if cumulated with aid of identical
nature (n.º 8) or suspended for irregularities (n.º 9). -/
def grant (r : Regime) (eligible compensations damageCost : Cents) (cumulated suspended : Bool) : Cents :=
  if cumulated || suspended then 0
  else min (netEligible eligible compensations) (min damageCost (regimeCap r))

theorem grant_le_300k_deminimis (e c d : Cents) (x y : Bool) :
    grant .deMinimis e c d x y ≤ 30000000 := by
  unfold grant regimeCap netEligible; simp only [Cents] at *; split <;> omega

theorem grant_le_damage (r : Regime) (e c d : Cents) (hd : 0 ≤ d) (x y : Bool) :
    grant r e c d x y ≤ d := by
  unfold grant netEligible; simp only [Cents] at *; split <;> omega

theorem insurance_reduces_grant (r : Regime) (e c c' d : Cents) (h : c ≤ c') (x y : Bool) :
    grant r e c' d x y ≤ grant r e c d x y := by
  unfold grant netEligible; simp only [Cents] at *; split <;> omega

/-- Source: DL 4/2023 [decreto] art. 11 d) (vigor 1900-01-01). Assets may not be diverted, leased, sold or
encumbered without prior authorisation within three years after completion (g): investment kept in place for three
years). `true` = the act breaches the obligation. -/
def retentionBreach (completion act : Date) (authorised : Bool) : Bool :=
  !authorised && decide (act < addMonths completion 36)

/-- Source: DL 4/2023 [decreto] art. 11 j) (vigor 1900-01-01). Final reimbursement claim within 90 days after
completion, completion being the date of the last invoice; extendable on reasoned justification. -/
def finalClaimOnTime (lastInvoice claim : Date) (extensionGranted : Bool) : Bool :=
  extensionGranted || decide (claim ≤ lastInvoice.addDays 90)

/-- Source: DL 4/2023 [decreto] art. 12 n.º 4 (vigor 2024-11-19). Decision due within 30 working days of receipt. -/
def decisionOnTime (workingDaysSinceReceipt : Nat) : Bool := workingDaysSinceReceipt ≤ 30

/-- Source: DL 4/2023 [decreto] art. 12 n.º 8 (vigor 2024-11-19). The approval lapses if the acceptance term is not
signed within 30 working days of notification, unless a justified reason not imputable to the applicant is accepted
by the CCDR. -/
def approvalLapses (workingDaysToSign : Nat) (justifiedAccepted : Bool) : Bool :=
  30 < workingDaysToSign && !justifiedAccepted

/-- Source: DL 4/2023 [decreto] art. 13 n.º 1 a) (vigor 1900-01-01). Initial advance: 20 % of the approved incentive
(in 10⁻⁵ cent). -/
def initialAdvance (approved : Cents) : Int := scaled approved 20000

/-- Source: DL 4/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Advances and reimbursements (a), b), c)) may not
exceed 95 % of the approved or execution-adjusted grant `base`. -/
def interimPaymentsOk (advances reimbursements base : Cents) : Bool :=
  100 * (advances + reimbursements) ≤ 95 * base

/-- Source: DL 4/2023 [decreto] art. 13 n.º 1 b) (vigor 1900-01-01). Payment of an invoice advance must be proved
within 30 working days of the advance. -/
def invoiceAdvanceProofOnTime (workingDays : Nat) : Bool := workingDays ≤ 30

/-- The initial advance alone respects the 95 % cap. -/
theorem advance_within_95 (a : Cents) (h : 0 ≤ a) :
    initialAdvance a ≤ scaled a 95000 := by
  unfold initialAdvance scaled; simp only [Cents] at *; omega

/-- At least 5 % of the base is always left to the final balance (d)). -/
theorem final_balance_ge_5pct (adv re base : Cents) (h : interimPaymentsOk adv re base = true) :
    5 * base ≤ 100 * (base - (adv + re)) := by
  simp [interimPaymentsOk] at h; simp only [Cents] at *; omega

/-! ## DL 21/2024 -/

/-- Source: DL 21/2024 [decreto] art. 4 n.º 3 (vigor 2026-06-04). The consigned amount is between 50 % and 75 % of the
CO2 surcharge revenue of year n-2, except when tariff obligations are imposed (b)), when it must reflect them
(`reflectsObligation`). -/
def consignedOk (revenueN2 amount : Cents) (tariffObligation reflectsObligation : Bool) : Bool :=
  if tariffObligation then reflectsObligation
  else 50 * revenueN2 ≤ 100 * amount && 100 * amount ≤ 75 * revenueN2

theorem consign_band_nonempty (rev : Cents) (h : 10 ≤ rev) :
    consignedOk rev ((rev * 60) / 100) false true = true := by
  simp [consignedOk]; simp only [Cents] at *; omega

/-- Source: DL 21/2024 [decreto] art. 4 n.º 4 (vigor 2026-06-04). Transfers to AM/CIM may not fall below the previous
year's amount updated by the TAT (milli-percent); compared in 10⁻⁵ cent. -/
def transferOk (previous current : Cents) (tat : Rate) : Bool :=
  scaled previous (100000 + tat) ≤ current * 100000

/-- Source: DL 21/2024 [decreto] art. 4 n.º 5 (vigor 2026-06-04). Extraordinary support up to 5 % of the amount
transferred in the previous year. -/
def extraordinaryOk (previousTransferred extra : Cents) : Bool := 100 * extra ≤ 5 * previousTransferred

theorem extraordinary_le_5pct (p e : Cents) (h : extraordinaryOk p e = true) : 20 * e ≤ p := by
  simp [extraordinaryOk] at h; simp only [Cents] at *; omega

/-- Source: DL 21/2024 [decreto] art. 4 n.º 7 (vigor 2026-06-04). Revenue above the amount to transfer goes to the
Fundo Ambiental balances (positive); a shortfall (negative) must be covered by FA balances or the State budget
(n.º 9). -/
def surplusOrShortfall (consigned toTransfer : Cents) : Cents := consigned - toTransfer

/-- Source: DL 21/2024 [decreto] art. 4 n.º 10 (vigor 2026-06-04). The FA publishes the amounts for year `y + 1` by
30 October of year `y`. -/
def publicationOnTime (y : Nat) (published : Date) : Bool := decide (published ≤ Date.mk y 10 30)

/-- Source: DL 21/2024 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Unspent, uncommitted funds are returned to the FA
within 30 days of the request. -/
def returnOnTime (daysSinceRequest : Nat) : Bool := daysSinceRequest ≤ 30

/-- Shares of a review surplus, all as numerators over `2 * (fa + mun)` (exact). -/
structure SurplusSplit where
  amCim : Int
  fundoAmbiental : Int
  municipalities : Int
  denom : Int
  deriving Repr

/-- Source: DL 21/2024 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Surplus of revenue over AT costs: 50 % to the
CIM/AM, 50 % to the FA and municipalities pro rata the FA transfers (art. 4 n.º 4) and the municipal minimum
(art. 5 n.º 1); a deficit (n.º 4) is borne by the AT and yields no split. -/
def surplusSplit (revenue costs fa mun : Cents) : Option SurplusSplit :=
  if revenue - costs ≤ 0 ∨ fa + mun ≤ 0 then none
  else some { amCim := (revenue - costs) * (fa + mun), fundoAmbiental := (revenue - costs) * fa,
              municipalities := (revenue - costs) * mun, denom := 2 * (fa + mun) }

theorem surplus_split_exact (r c fa mun : Cents) (x : SurplusSplit) (h : surplusSplit r c fa mun = some x) :
    x.amCim + x.fundoAmbiental + x.municipalities = (r - c) * x.denom := by
  unfold surplusSplit at h
  split at h
  · cases h
  · cases h
    show (r - c) * (fa + mun) + (r - c) * fa + (r - c) * mun = (r - c) * (2 * (fa + mun))
    rw [Int.add_assoc, ← Int.mul_add, Int.mul_comm 2, ← Int.mul_assoc]
    generalize (r - c) * (fa + mun) = t
    simp only [Cents] at *; omega

/-! ## DL 44/2024 -/

/-- Inputs for the State guarantee of DL 44/2024 art. 2. -/
structure Borrower where
  age : Nat
  taxResidentPT : Bool
  irsBracket : Nat
  ownsUrbanDwelling : Bool
  usedGuaranteeBefore : Bool

/-- Source: DL 44/2024 [corpo] art. 2 (vigor 2025-03-20). The guarantee may be granted, for the first purchase of
own permanent home, when every borrower meets a)–d), the price is ≤ 450 000 € (e)), the guarantee ≤ 15 % of the
price (f)) and it enables financing of the whole price (g)). -/
def guaranteeEligible (bs : List Borrower) (price guarantee : Cents) (financesFullPrice firstOwnHome : Bool) :
    Bool :=
  firstOwnHome && !bs.isEmpty &&
  bs.all (fun b => 18 ≤ b.age && b.age ≤ 35 && b.taxResidentPT && b.irsBracket ≤ 8 &&
                   !b.ownsUrbanDwelling && !b.usedGuaranteeBefore) &&
  price ≤ 45000000 && 100 * guarantee ≤ 15 * price && financesFullPrice

theorem guarantee_max_67500 (bs : List Borrower) (p g : Cents) (x y : Bool)
    (h : guaranteeEligible bs p g x y = true) : g ≤ 6750000 := by
  simp [guaranteeEligible] at h; simp only [Cents] at *; omega

/-- Source: DL 44/2024 [corpo] art. 4 (vigor 1900-01-01). Regulations due within 60 days of entry into force. -/
def dl44RegulationOnTime (daysSinceEntry : Nat) : Bool := daysSinceEntry ≤ 60

/-! ## Lei 3/1984 -/

/-- Source: Lei 3/1984 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Age condition: over 25 ("maiores de 25 anos", read
as 25 or more), waived for therapeutic reasons (n.º 2). -/
def sterilisationAgeOk (age : Nat) (therapeutic : Bool) : Bool := therapeutic || 25 ≤ age

/-- Strict reading of "maiores de 25 anos" (age above 25). -/
def sterilisationAgeOkStrict (age : Nat) (therapeutic : Bool) : Bool := therapeutic || 25 < age

/-- Source: Lei 3/1984 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Voluntary sterilisation is lawful only with the
age condition and a signed written declaration stating the will, that information was given, and the identity and
signature of the physician. -/
def sterilisationAllowed (age : Nat) (therapeutic signedDeclaration informed physicianIdentified : Bool) : Bool :=
  sterilisationAgeOk age therapeutic && signedDeclaration && informed && physicianIdentified

theorem readings_differ_only_at_25 (a : Nat) (t : Bool) :
    sterilisationAgeOk a t ≠ sterilisationAgeOkStrict a t ↔ (a = 25 ∧ t = false) := by
  cases t <;> simp [sterilisationAgeOk, sterilisationAgeOkStrict] <;> omega

/-- Source: Lei 3/1984 [corpo] art. 17 (vigor 1900-01-01). Regulations due within 120 days of entry into force. -/
def lei3RegulationOnTime (daysSinceEntry : Nat) : Bool := daysSinceEntry ≤ 120

/-! ## Lei 142/1985 -/

/-- Density band of Lei 142/1985 art. 4 (electors per km² of the municipalities of origin). -/
inductive Band where
  | below100 | from100to200 | from200to500 | from500
  deriving DecidableEq, Repr

/-- Source: Lei 142/1985 [corpo] art. 4 n.º 1 (vigor 1998-07-23). Band from electors and area (km²) of the
municipalities of origin: < 100, [100, 200), [200, 500), ≥ 500 electors/km² (n.ºs 1–4). -/
def band (electors area : Nat) : Band :=
  if electors < 100 * area then .below100
  else if electors < 200 * area then .from100to200
  else if electors < 500 * area then .from200to500
  else .from500

/-- Source: Lei 142/1985 [corpo] art. 4 n.º 2 (vigor 1998-07-23). Electors resident in the new municipality must be
above: 10 000 / 12 000 / 12 000 / 30 000 (a) of n.ºs 1–4). -/
def minElectors : Band → Nat
  | .below100 => 10000 | .from100to200 => 12000 | .from200to500 => 12000 | .from500 => 30000

/-- Source: Lei 142/1985 [corpo] art. 4 n.º 3 (vigor 1998-07-23). Area must be above: 500 / 150 / 30 / 24 km²
(b) of n.ºs 1–4). -/
def minArea : Band → Nat
  | .below100 => 500 | .from100to200 => 150 | .from200to500 => 30 | .from500 => 24

/-- Source: Lei 142/1985 [corpo] art. 4 n.º 4 (vigor 1998-07-23). Minimum electors of the continuous settlement:
5 000 in bands 1–3 (c)), 10 000 in band 4 (urban centre). -/
def minSettlement : Band → Nat
  | .from500 => 10000 | _ => 5000

/-- Proposed municipality. `equipmentOk` = the band's list of collective equipment (d)–o) of n.ºs 1–3, the list of
n.º 4 c)) is present. -/
structure NewMunicipality where
  originElectors : Nat
  originArea : Nat
  electors : Nat
  area : Nat
  settlementElectors : Nat
  equipmentOk : Bool
  coastalOrBorder : Bool
  bordersMoreThanOne : Bool
  contiguous : Bool

/-- Source: Lei 142/1985 [corpo] art. 4 n.º 5 (vigor 1998-07-23). Cumulative requirements of the band, plus a border
with more than one municipality unless coastal or on the national border, and geographic continuity. -/
def requirementsMet (n : NewMunicipality) : Bool :=
  let b := band n.originElectors n.originArea
  minElectors b < n.electors && minArea b < n.area && minSettlement b ≤ n.settlementElectors &&
  n.equipmentOk && (n.coastalOrBorder || n.bordersMoreThanOne) && n.contiguous

def bandRank : Band → Nat
  | .below100 => 0 | .from100to200 => 1 | .from200to500 => 2 | .from500 => 3

theorem density_bands_partition (e a : Nat) :
    (band e a = .below100 ↔ e < 100 * a) ∧ (band e a = .from500 ↔ 500 * a ≤ e) := by
  unfold band; constructor <;> (split <;> (try split) <;> (try split) <;> simp_all <;> omega)

theorem electors_req_monotone (b c : Band) (h : bandRank b ≤ bandRank c) :
    minElectors b ≤ minElectors c := by
  cases b <;> cases c <;> simp [bandRank, minElectors] at *

theorem area_req_antitone (b c : Band) (h : bandRank b ≤ bandRank c) :
    minArea c ≤ minArea b := by
  cases b <;> cases c <;> simp [bandRank, minArea] at *

/-- Source: Lei 142/1985 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Deliberations on the prior consultations need an
absolute majority of the members in office. -/
def consultationApproved (votesFor membersInOffice : Nat) : Bool := membersInOffice < 2 * votesFor

/-- Source: Lei 142/1985 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The local bodies heard pronounce within 60 days;
art. 5 n.º 1 requires a favourable opinion of every parish assembly to be integrated. -/
def consultationOk (daysToReply : Nat) (parishOpinionsFavourable : List Bool) : Bool :=
  daysToReply ≤ 60 && parishOpinionsFavourable.all id

/-- Source: Lei 142/1985 [corpo] art. 6 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Creating, extinguishing or modifying municipalities is
forbidden in the six months before the legal period for general elections; for by-elections (n.º
2) from the triggering fact until the vote, and for regional/local by-elections only for the
municipalities involved. -/
def changeForbidden (act electionPeriodStart : Date) (byElection : Option (Date × Date × Bool)) : Bool :=
  (decide (mesesAntes electionPeriodStart 6 ≤ act) && decide (act < electionPeriodStart)) ||
  match byElection with
  | some (fact, vote, involvedOrNational) => involvedOrNational && decide (fact ≤ act) && decide (act ≤ vote)
  | none => false

theorem election_period_not_covered :
    changeForbidden ⟨2025, 9, 15⟩ ⟨2025, 9, 1⟩ none = false ∧
    changeForbidden ⟨2025, 8, 15⟩ ⟨2025, 9, 1⟩ none = true := by decide

/-- Election period that starts on 31 August: the prohibition starts on 28 February. -/
example :
    changeForbidden ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ none = true ∧
    changeForbidden ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ none = false := by decide

/-- Source: Lei 142/1985 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The Government's report is due 90 days after the
opening is communicated, extendable by the Assembleia on reasoned request (n.º 4). -/
def reportOnTime (daysSinceCommunication : Nat) (extensionDays : Nat) : Bool :=
  daysSinceCommunication ≤ 90 + extensionDays

/-- Source: Lei 142/1985 [corpo] art. 9 c) (vigor 1900-01-01). Staff of other municipalities may request transfer
within two years of creation, to non-management posts, up to two thirds of the posts of the new municipality. -/
def transferAllowed (monthsSinceCreation : Nat) (managementPost : Bool) (transfersSoFar posts : Nat) : Bool :=
  monthsSinceCreation < 24 && !managementPost && 3 * (transfersSoFar + 1) ≤ 2 * posts

end Law.Acts.Varios.P1932
