import Law.Common

/-!
# DL 104/2011 batch 007 — defence and security procurement: reserved contracts, real competition,
lots and estimated value, negotiated procedure without notice, minimum time limits, proposal
validity, opening of applications, framework agreements, notices, subcontracting, invalidity,
statistical reporting, regulation deadline

## Articles formalized (text read from `data/dre.sqlite3`)
* `[corpo] art. 7`: reservation to sheltered employment, majority of disabled workers, reference in
  the procedure documents (`reservationAllowed`).
* `[corpo] art. 9`: fewer than three qualified candidates, the two remedies of n.º 2, six-month
  limit for republication, who is invited after a republication, reduction of solutions
  (`art9Action`, `art9Lawful`, `invitedAfterRepublication`, `reductionLawful`).
* `[corpo] art. 11`: aggregation of lots, per-lot derogation (80 000 € services/supplies,
  1 000 000 € works) capped at 20 % of the aggregate (`lotEligibleForDerogation`,
  `derogationLawful`, `regimeAppliesToLot`).
* `[corpo] art. 12`: estimated value of leasing contracts, regular/renewable contracts, and
  services (`leaseEstimatedValue`, `regularEstimatedValue`, `serviceEstimatedValue`).
* `[corpo] art. 18`: grounds for the procedure for supplies, five-year limit
  (`art18Ground`, `art18DurationOk`).
* `[corpo] art. 19`: complementary and repeated works/services, 50 % cap, five years, value
  aggregated for the thresholds (`art19Ground`, `art19RepetitionInTime`, `art19ThresholdValue`).
* `[corpo] art. 24` with `[corpo] art. 47` n.º 4: minimum periods for applications and proposals
  and their reductions (`minApplicationDays`, `minProposalDays`, `pinReductionAllowed`).
* `[corpo] art. 25`: proposals binding for 90 days or the longer period in the documents
  (`proposalValidityDays`).
* `[corpo] art. 42`: opening on the next working day, or within five days for justified reasons;
  reclamation of an omitted candidate (`openingDayLawful`, `reclamationAdmissible`).
* `[corpo] art. 46` with `[corpo] art. 68` n.º 2: seven-year maximum for framework agreements,
  justification in the award notice and in the report (`frameworkLawful`).
* `[corpo] art. 49`: award notice within 48 days; none for call-offs under a framework
  (`awardNoticeTimely`).
* `[corpo] art. 59`: subcontracting scale (≤ 30 %), compliance within the scale, proposing above
  it, no nationality discrimination, rejection grounded on selection criteria
  (`scaleValid`, `subcontractShareCompliant`, `rejectionLawful`).
* `[corpo] art. 65`: setting aside of the annulment effect (n.º 2) and the transparency-notice
  shield of n.º 3 with the 10-day standstill (`annulmentApplies`).
* `[corpo] art. 69`: statistical report by 31 October, data by 31 March (`reportDeadline`,
  `dataDeadline`).
* `[corpo] art. 76` with `[corpo] art. 78` (entry into force 2012-01-01, read from the DB): portaria
  within 60 days (`portariaDeadline`).

## Triaged
* `[corpo] art. 75` — superseded: data collection 2011-08-21..2015-08-21, report due 2016-01-15.

## Modelling choices
* Periods are `Nat` counts of days (or months) from the trigger the text names; procedure days are
  abstract day indices (`Nat`). Money in `Law.Cents`, percentages in `Law.Rate` (milli-percent).
* The EU thresholds of art. 1 n.os 4–5 (by reference to art. 8 of Directive 2009/81/CE) are
  parameters.
* Judgment facts (exceptional circumstances, "motivo justificado", "concorrência real",
  proportionality of the scale, interests of defence) are `Bool` inputs.
* Art. 42 n.º 2 "dentro dos cinco dias subsequentes": counted from the n.º 1 day, as day indices.

## Notes (not findings)
* Art. 11 n.º 3 repeats n.º 2 ("limiares referidos no número anterior") with an 80 000 € lot ceiling
  for every kind of lot; it only adds something for supply lots (`art11_n3_only_adds_supplies`).
* Art. 24: whether the five-day reduction of n.º 3 also applies to the 36-day prior-information
  period of n.º 5 is not said; the two readings give 31 vs 35 days
  (`pin_access_readings_differ`). Both readings are kept (`minProposalDays` takes a flag).
* Art. 24 n.º 4 allows the n.º 2 and n.º 3 reductions together, but they act on different periods
  (applications vs proposals), so they never compound on one period.
* Art. 59 n.º 5 sets the 30 % only "nomeadamente por referência"; modelled as the cap of the scale.
* Art. 46 n.º 2 and art. 68 n.º 2 both require the justification of a longer framework agreement
  (award notice and report): consistent (`framework_over_seven_needs_both`).

## Theorems
* `fewer_than_three_needs_one`, `republication_window`.
* `derogated_share_le_fifth`, `art11_n3_only_adds_supplies`.
* `service_value_capped_48`, `lease_indefinite_eq_service_indefinite`.
* `art19_complementary_cap`.
* `application_floor`, `proposal_floor`, `pin_access_readings_differ`, `urgency_shortest`.
* `proposal_validity_ge_90`, `opening_window`, `framework_over_seven_needs_both`,
  `call_off_no_notice`, `scale_within_cap`, `art65_shield_needs_standstill`,
  `data_before_report`, `portaria_deadline_value`.

## Findings
none.
-/

namespace Law.Acts.DL_104_2011.P007

open Law

/-! ## Art. 7 — reserved contracts -/

/-- Source: DL 104/2011 [corpo] art. 7 (vigor 1900-01-01). Reservation to sheltered employment
centres/programmes is allowed iff the majority of the workers concerned are disabled persons
unable to work in normal conditions (n.º 1), and the documents refer to art. 7 (n.º 2). -/
def reservationAllowed (workers disabledUnableNormal : Nat) (docsReferArt7 : Bool) : Bool :=
  decide (2 * disabledUnableNormal > workers) && docsReferArt7

theorem half_is_not_majority (n : Nat) : reservationAllowed (2 * n) n true = false := by
  simp [reservationAllowed]

/-! ## Art. 9 — guarantees of real competition -/

/-- What the contracting entity does after selection. -/
inductive Art9Action
  | proceedWithQualified        -- n.º 1
  | suspendAndRepublish         -- n.º 2 a)
  | cancelAndRestart            -- n.º 2 b)
  | normal                      -- three or more qualified candidates
  deriving DecidableEq, Repr

/-- Source: DL 104/2011 [corpo] art. 9 n.os 1-3 (vigor 1900-01-01). Lawfulness of the action:
n.º 1 needs 1 ≤ qualified < 3; n.º 2 remedies need fewer than three, the entity's judgment that
competition would be insufficient, and publication within six months of notification to the
candidates (`monthsSinceNotification`). -/
def art9Lawful (qualified : Nat) (insufficientCompetition : Bool) (monthsSinceNotification : Nat) :
    Art9Action → Bool
  | .normal => decide (3 ≤ qualified)
  | .proceedWithQualified => decide (1 ≤ qualified ∧ qualified < 3)
  | .suspendAndRepublish | .cancelAndRestart =>
      decide (qualified < 3) && insufficientCompetition && decide (monthsSinceNotification ≤ 6)

/-- Source: DL 104/2011 [corpo] art. 9 n.º 4 (vigor 1900-01-01). After republication under
n.º 2 a), the candidates selected in the first and in the second publication are invited. -/
def invitedAfterRepublication (firstRound secondRound : List Nat) : List Nat :=
  firstRound ++ secondRound

/-- Source: DL 104/2011 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Reducing solutions/proposals
is lawful only applying the award criteria in the documents and keeping real competition. -/
def reductionLawful (usesAwardCriteria keepsRealCompetition : Bool) : Bool :=
  usesAwardCriteria && keepsRealCompetition

theorem fewer_than_three_needs_one (q : Nat) (h : q < 3) (hq : 1 ≤ q) (i : Bool) (m : Nat) :
    art9Lawful q i m .proceedWithQualified = true ∧ art9Lawful q i m .normal = false := by
  simp [art9Lawful]; omega

theorem republication_window (q : Nat) (m : Nat) (h : 6 < m) :
    art9Lawful q true m .suspendAndRepublish = false := by
  simp [art9Lawful]; omega

/-! ## Art. 11 — lots -/

inductive LotKind | supply | service | works
  deriving DecidableEq, Repr

/-- Source: DL 104/2011 [corpo] art. 11 n.os 2-3 (vigor 1900-01-01). Per-lot ceiling for the
derogation: 80 000 € for services (n.º 2) and for any lot (n.º 3), 1 000 000 € for works (n.º 2). -/
def lotCeiling : LotKind → Cents
  | .works => 100000000
  | _ => 8000000

/-- Source: DL 104/2011 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The n.º 2 ceiling alone. -/
def n2Ceiling : LotKind → Option Cents
  | .service => some 8000000
  | .works => some 100000000
  | .supply => none

/-- Source: DL 104/2011 [corpo] art. 11 n.os 2-3 (vigor 1900-01-01). A lot may be derogated iff
its estimated value is below the ceiling for its kind. -/
def lotEligibleForDerogation (k : LotKind) (v : Cents) : Bool := decide (v < lotCeiling k)

/-- Source: DL 104/2011 [corpo] art. 11 n.os 1-4 (vigor 1900-01-01). A set of derogated lots
(kind, value) is lawful iff each is eligible and their sum is ≤ 20 % of the total of all lots. -/
def derogationLawful (derogated : List (LotKind × Cents)) (totalAllLots : Cents) : Bool :=
  derogated.all (fun p => lotEligibleForDerogation p.1 p.2) &&
    decide (5 * (derogated.map (·.2)).sum ≤ totalAllLots)

/-- Source: DL 104/2011 [corpo] art. 11 n.os 1-2 (vigor 1900-01-01). The decree applies to the
award of a lot iff the aggregate of all lots reaches the threshold (art. 1 n.os 4-5, parameter)
and the lot is not lawfully derogated. -/
def regimeAppliesToLot (threshold totalAllLots : Cents) (lotDerogated : Bool) : Bool :=
  decide (threshold ≤ totalAllLots) && !lotDerogated

theorem derogated_share_le_fifth (d : List (LotKind × Cents)) (t : Cents)
    (h : derogationLawful d t = true) : 5 * (d.map (·.2)).sum ≤ t := by
  simp [derogationLawful] at h; exact h.2

/-- Note: n.º 3 only adds the supply case to n.º 2. -/
theorem art11_n3_only_adds_supplies :
    (∀ k, k ≠ .supply → n2Ceiling k = some (lotCeiling k)) ∧ n2Ceiling .supply = none := by
  refine ⟨?_, rfl⟩; intro k hk; cases k <;> simp_all [n2Ceiling, lotCeiling]

/-! ## Art. 12 — estimated value -/

/-- Duration of a lease or service contract. -/
inductive Duration
  | fixed (months : Nat)
  | indefinite
  deriving DecidableEq, Repr

/-- Source: DL 104/2011 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Leasing / hire / hire-purchase
of products: fixed ≤ 12 months → total for the period; fixed > 12 → total plus estimated residual;
indefinite (or undeterminable) → monthly × 48. -/
def leaseEstimatedValue (d : Duration) (totalForPeriod residual monthly : Cents) : Cents :=
  match d with
  | .fixed n => if n ≤ 12 then totalForPeriod else totalForPeriod + residual
  | .indefinite => 48 * monthly

/-- Basis chosen under art. 12 n.º 2. -/
inductive RegularBasis | previousTwelveMonths | nextTwelveMonths
  deriving DecidableEq, Repr

/-- Source: DL 104/2011 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Regular or renewable supply/
service contracts: a) actual total of similar contracts of the previous 12 months (or year),
corrected for expected changes; b) estimated total of the following 12 months (or year if longer). -/
def regularEstimatedValue : RegularBasis → (prevActual correction nextEstimated : Cents) → Cents
  | .previousTwelveMonths, p, c, _ => p + c
  | .nextTwelveMonths, _, _, n => n

/-- Kind of service contract for art. 12 n.º 3. -/
inductive ServiceKind
  | insurance (premiumAndRemuneration : Cents)
  | design (feesAndCommissions : Cents)
  | noTotalPrice (d : Duration) (totalForPeriod monthly : Cents)
  deriving Repr

/-- Source: DL 104/2011 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Insurance: premium and other
remuneration; design: fees and commissions; no total price: fixed ≤ 48 months → total for the
period, indefinite or > 48 months → monthly × 48. -/
def serviceEstimatedValue : ServiceKind → Cents
  | .insurance p => p
  | .design f => f
  | .noTotalPrice (.fixed n) total monthly => if n ≤ 48 then total else 48 * monthly
  | .noTotalPrice .indefinite _ monthly => 48 * monthly

/-- With a constant monthly price, a service contract without total price is never valued above
48 months of it. -/
theorem service_value_capped_48 (d : Duration) (m : Cents) (hm : 0 ≤ m) :
    serviceEstimatedValue (.noTotalPrice d
      (match d with | .fixed n => n * m | .indefinite => 0) m) ≤ 48 * m := by
  cases d with
  | indefinite => simp [serviceEstimatedValue]
  | fixed n =>
    simp only [serviceEstimatedValue]
    split
    · have : (n : Int) ≤ 48 := by omega
      exact Int.mul_le_mul_of_nonneg_right this hm
    · exact Int.le_refl _

theorem lease_indefinite_eq_service_indefinite (m t r : Cents) :
    leaseEstimatedValue .indefinite t r m = serviceEstimatedValue (.noTotalPrice .indefinite t m) :=
  rfl

/-! ## Arts. 18-19 — negotiated procedure without notice -/

/-- Source: DL 104/2011 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Grounds for supplies:
a) complementary deliveries by the original supplier where a change would cause incompatibility
or disproportionate technical difficulties; b) quoted and bought on a commodity market;
c) especially advantageous terms from a supplier winding up or an insolvency/creditor procedure. -/
def art18Ground (complementaryByOriginal changeCausesIncompatibility commodityMarket
    advantageousFromWindingUp : Bool) : Bool :=
  (complementaryByOriginal && changeCausesIncompatibility) || commodityMarket ||
    advantageousFromWindingUp

/-- Source: DL 104/2011 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Contracts under n.º 1 a) and
renewable contracts last at most five years, save exceptional circumstances. -/
def art18DurationOk (isCaseAOrRenewable : Bool) (years : Nat) (exceptional : Bool) : Bool :=
  !isCaseAOrRenewable || decide (years ≤ 5) || exceptional

/-- Source: DL 104/2011 [corpo] art. 19 n.º 1 (vigor 1900-01-01). a) complementary works/
services not in the initial project/contract, needed after an unforeseen circumstance, same
contractor, (i inseparable without great inconvenience ∨ ii strictly necessary) ∧ iii total
complementary value ≤ 50 % of the initial contract; b) repetition of similar works/services
under a basic project whose initial contract was awarded by restricted, negotiated-with-notice
or competitive-dialogue procedure, the possibility having been announced (n.º 2). -/
def art19Ground (notInInitial unforeseenNeed sameContractor inseparable strictlyNecessary : Bool)
    (complementaryTotal initialAmount : Cents)
    (isRepetition conformsBaseProject initialByQualifyingProcedure announcedAtOpening : Bool) :
    Bool :=
  (notInInitial && unforeseenNeed && sameContractor && (inseparable || strictlyNecessary) &&
    decide (2 * complementaryTotal ≤ initialAmount)) ||
  (isRepetition && conformsBaseProject && initialByQualifyingProcedure && announcedAtOpening)

/-- Source: DL 104/2011 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Repetition under n.º 1 b) only
within five years of the initial contract, save exceptional circumstances. -/
def art19RepetitionInTime (yearsSinceInitial : Nat) (exceptional : Bool) : Bool :=
  decide (yearsSinceInitial ≤ 5) || exceptional

/-- Source: DL 104/2011 [corpo] art. 19 n.º 2 (vigor 1900-01-01). For the thresholds of art. 1
n.os 4-5 the total expected cost of the new works/services is taken into account with the first. -/
def art19ThresholdValue (initialProject newWorksExpected : Cents) : Cents :=
  initialProject + newWorksExpected

theorem art19_complementary_cap (i : Cents) (c : Cents) (h : i < 2 * c) :
    art19Ground true true true true true c i false false false false = false := by
  simp [art19Ground]; omega

/-! ## Arts. 24 and 47 — minimum periods -/

/-- Source: DL 104/2011 [corpo] art. 47 n.º 4 (vigor 1900-01-01). The 36-day reduction of
art. 24 n.º 5 needs the prior information notice of art. 47 n.º 1 a)-c) published; art. 24 n.º 5
also needs it to include the information required for the contract notice. -/
def pinReductionAllowed (pinPublished pinHasNoticeInfo : Bool) : Bool :=
  pinPublished && pinHasNoticeInfo

/-- Source: DL 104/2011 [corpo] art. 24 n.os 1, 2, 6 (vigor 1900-01-01). Minimum days for
requests to participate, from dispatch of the notice: 40; −7 if the notice is sent
electronically; 15 for urgency (restricted / negotiated with notice). -/
def minApplicationDays (electronicNotice urgency : Bool) : Nat :=
  if urgency then 15 else if electronicNotice then 40 - 7 else 40

/-- Source: DL 104/2011 [corpo] art. 24 n.os 1, 3, 4, 5, 6 (vigor 1900-01-01). Minimum days for
proposals, from dispatch of the invitation: 40, or 36 with a qualifying prior information notice;
−5 for full electronic access to the documents (applied to the 36 only if
`accessAlsoOnPin`); 10 for urgency in restricted procedures. -/
def minProposalDays (pinOk fullElectronicAccess urgencyRestricted accessAlsoOnPin : Bool) : Nat :=
  if urgencyRestricted then 10
  else if pinOk then (if fullElectronicAccess && accessAlsoOnPin then 36 - 5 else 36)
  else if fullElectronicAccess then 40 - 5 else 40

/-- Source: DL 104/2011 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A period fixed by the entity
is lawful iff it reaches the minimum (reasonableness to complexity is a judgment input). -/
def periodLawful (fixedDays minimum : Nat) (adequateToComplexity : Bool) : Bool :=
  decide (minimum ≤ fixedDays) && adequateToComplexity

theorem application_floor (e u : Bool) : 15 ≤ minApplicationDays e u ∧ minApplicationDays e u ≤ 40 := by
  cases e <;> cases u <;> decide

theorem proposal_floor (p f a : Bool) : 31 ≤ minProposalDays p f false a := by
  cases p <;> cases f <;> cases a <;> decide

theorem pin_access_readings_differ :
    minProposalDays true true false true = 31 ∧ minProposalDays true true false false = 36 := by
  decide

theorem urgency_shortest (p f a : Bool) : minProposalDays p f true a ≤ minProposalDays p f false a := by
  cases p <;> cases f <;> cases a <;> decide

/-! ## Art. 25 — proposal validity -/

/-- Source: DL 104/2011 [corpo] art. 25 (vigor 1900-01-01). Proposals are binding for 90 days
from the submission deadline, or for the longer period stated in the documents. -/
def proposalValidityDays (docsPeriod : Option Nat) : Nat :=
  match docsPeriod with
  | some d => if d > 90 then d else 90
  | none => 90

theorem proposal_validity_ge_90 (o : Option Nat) : 90 ≤ proposalValidityDays o := by
  cases o with
  | none => decide
  | some d => simp only [proposalValidityDays]; split <;> omega

/-! ## Art. 42 — opening of applications (classified procedures) -/

/-- Source: DL 104/2011 [corpo] art. 42 n.os 1-2 (vigor 1900-01-01). Opening on the working day
after the deadline (`nextWorkingDay`), or for justified reasons within the five following days,
with immediate notification of everyone who obtained the documents. -/
def openingDayLawful (nextWorkingDay openingDay : Nat) (justified notifiedAll : Bool) : Bool :=
  decide (openingDay = nextWorkingDay) ||
    (justified && notifiedAll && decide (nextWorkingDay < openingDay ∧ openingDay ≤ nextWorkingDay + 5))

/-- Source: DL 104/2011 [corpo] art. 42 n.os 7-10 (vigor 1900-01-01). An omitted interested party
may complain showing the receipt of art. 41 n.º 1 b) or postal proof of timely receipt; if the
envelope is not found a new period is fixed. -/
def reclamationAdmissible (hasReceipt hasPostalProof : Bool) : Bool := hasReceipt || hasPostalProof

theorem opening_window (n o : Nat) (j a : Bool) (h : openingDayLawful n o j a = true) :
    n ≤ o ∧ o ≤ n + 5 := by
  simp [openingDayLawful] at h; omega

/-! ## Arts. 46, 68 — framework agreements -/

/-- Source: DL 104/2011 [corpo] art. 46 (vigor 1900-01-01); DL 104/2011 [corpo] art. 68 n.º 2
(vigor 1900-01-01). At most seven years, save exceptional circumstances (life cycle, technical
difficulty of changing supplier), justified in the award notice and in the procedure report. -/
def frameworkLawful (years : Nat) (exceptional justifiedInNotice justifiedInReport : Bool) : Bool :=
  decide (years ≤ 7) || (exceptional && justifiedInNotice && justifiedInReport)

theorem framework_over_seven_needs_both (y : Nat) (e n r : Bool) (hy : 7 < y)
    (h : frameworkLawful y e n r = true) : e = true ∧ n = true ∧ r = true := by
  have : decide (y ≤ 7) = false := by simp; omega
  simp only [frameworkLawful, this, Bool.false_or, Bool.and_eq_true] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-! ## Art. 49 — award notice -/

/-- Source: DL 104/2011 [corpo] art. 49 n.os 1-2 (vigor 1900-01-01). The award notice is sent
within 48 days after award / conclusion of the framework agreement; call-offs under a framework
need none. -/
def awardNoticeTimely (isCallOffUnderFramework : Bool) (daysAfterAward : Option Nat) : Bool :=
  isCallOffUnderFramework ||
    match daysAfterAward with
    | some d => decide (d ≤ 48)
    | none => false

theorem call_off_no_notice : awardNoticeTimely true none = true := rfl

/-! ## Art. 59 — subcontracting -/

/-- Source: DL 104/2011 [corpo] art. 59 n.º 5 (vigor 1900-01-01). The imposed subcontracting scale
[lo, hi] (milli-percent of contract value) reaches at most 30 % and must be proportionate to the
contract and to the sector. -/
def scaleValid (lo hi : Rate) (proportionateContract proportionateSector : Bool) : Bool :=
  decide (0 ≤ lo ∧ lo ≤ hi ∧ hi ≤ 30000) && proportionateContract && proportionateSector

/-- Source: DL 104/2011 [corpo] art. 59 n.os 6-7 (vigor 1900-01-01). Any share within the scale
complies; the tenderer may propose more than the upper limit; less than the lower limit does not. -/
def subcontractShareCompliant (lo _hi share : Rate) : Bool := decide (lo ≤ share)

/-- Source: DL 104/2011 [corpo] art. 59 n.os 3, 10, 11 (vigor 1900-01-01). Rejection of a
subcontractor is lawful only on the selection criteria of the main contract, with written
reasons, and never on nationality. -/
def rejectionLawful (onSelectionCriteria writtenReasons onNationality : Bool) : Bool :=
  onSelectionCriteria && writtenReasons && !onNationality

theorem scale_within_cap (lo hi : Rate) (a b : Bool) (h : scaleValid lo hi a b = true) (s : Rate)
    (hs : lo ≤ s ∧ s ≤ hi) : subcontractShareCompliant lo hi s = true ∧ s ≤ 30000 := by
  simp only [scaleValid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h0, h1, h2⟩, _⟩, _⟩ := h
  simp only [subcontractShareCompliant, decide_eq_true_eq]
  unfold Rate at *
  omega

/-! ## Art. 65 — invalidity -/

/-- Source: DL 104/2011 [corpo] art. 65 n.os 2-3 (vigor 1900-01-01). Annulment (CCP arts. 283-
285) is excluded: n.º 2 by a court decision when annulment would seriously compromise an
essential wider defence/security programme (an alternative sanction then being mandatory);
n.º 3 for the ground of CCP art. 283.º-A n.º 1 a) when the entity considered award without JOUE
notice permitted, the voluntary transparency notice was published, and signature came no earlier
than 10 days after its publication. -/
def annulmentApplies (annulmentGround groundIs283A1a : Bool) (courtSetsAside : Bool)
    (entityConsideredNoNoticeAllowed transparencyNoticePublished : Bool)
    (publicationDay signatureDay : Nat) : Bool :=
  annulmentGround && !courtSetsAside &&
    !(groundIs283A1a && entityConsideredNoNoticeAllowed && transparencyNoticePublished &&
      decide (publicationDay + 10 ≤ signatureDay))

/-- Source: DL 104/2011 [corpo] art. 65 n.º 2 (vigor 1900-01-01). A court decision setting aside
the annulment must impose one of the alternative sanctions of CCP art. 283.º-A n.º 3. -/
def setAsideDecisionValid (programmeEssential imposesAlternativeSanction : Bool) : Bool :=
  programmeEssential && imposesAlternativeSanction

theorem art65_shield_needs_standstill (p s : Nat) (h : s < p + 10) :
    annulmentApplies true true false true true p s = true := by
  simp [annulmentApplies]; omega

/-! ## Arts. 69, 76 — reporting -/

/-- Source: DL 104/2011 [corpo] art. 69 n.º 1 (vigor 1900-01-01). The ministries send the
statistical report on contracts awarded in year `y - 1` by 31 October of year `y`. -/
def reportDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: DL 104/2011 [corpo] art. 69 n.º 2 (vigor 1900-01-01). Contracting entities send the
statistical data to the ministries by 31 March of each year. -/
def dataDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

theorem data_before_report (y : Nat) : dataDeadline y < reportDeadline y := by
  show y * 10000 + 3 * 100 + 31 < y * 10000 + 10 * 100 + 31; omega

/-- Source: DL 104/2011 [corpo] art. 78 (vigor 1900-01-01). Entry into force on 1 January 2012. -/
def entryIntoForce : Date := ⟨2012, 1, 1⟩

/-- Source: DL 104/2011 [corpo] art. 76 (vigor 1900-01-01). The portaria on the statistical report
model (art. 69 n.º 2) is approved within 60 days of entry into force. -/
def portariaDeadline : Date := entryIntoForce.addDays 60

theorem portaria_deadline_value : portariaDeadline = ⟨2012, 3, 1⟩ := by decide +kernel

end Law.Acts.DL_104_2011.P007
