import Law.Common

/-!
# DL 31/2022 (Regime Jurídico das Obrigações Cobertas) — batch 007

## Articles formalized (all sixteen; nothing is triaged)
* decreto art. 7: transitional regime — legacy bonds issued before 8 July 2022 stay under DL 59/2006 and are exempt from
  the listed articles of the new regime; tap issues ("incrementos") of ISINs assigned by 8 July 2022 within 24 months,
  subject to the four cumulative conditions of n.º 4; switch to the new regime from the CMVM authorization (n.º 5–6).
* anexo art. 3: the computable definitions — net liquidity outflow (o), aligned funding requirements (m), the internal /
  external issue distinction (j, k), overcollateralization (q).
* art. 6: no automatic acceleration; early maturity by bondholders' meeting, two-thirds majority, liquidation only.
* art. 8: eligible cover assets, conditions of n.º 2, the 70 % cap on physical collateral (n.º 4), lower-ranking claims
  (n.º 5), public-undertaking claims (≥ 10 % overcollateralization, n.º 6).
* art. 17: cover-pool monitor — report reference date, annual report deadline (31 March), independence tests, 10-day
  communication of dismissal for just cause, the internal-unit alternative.
* art. 19: liquidity buffer — maximum cumulative net outflow over the next 180 days, eligible buffer assets (credit quality
  steps), defaulted exposures excluded, exceptions of n.º 6 and n.º 8.
* art. 20: remedies on breach; defaulted credits may stay in the pool while the default is under 90 days.
* art. 21: extendable maturity — conditions, admissible triggers (cure period ≤ 10 working days), notice to the CMVM
  (≥ 10 days ahead or as soon as possible) and the CMVM's 10-day opposition window.
* art. 22: prior authorization, requirements a)–d), 90-day decision period.
* art. 23: CMVM → Banco de Portugal within 2 working days; opinion within 10 working days.
* art. 30: quarterly website disclosure, its items, intra-group extension (n.º 2).
* art. 31: periodic reporting items; each issue communicated to the CMVM within 5 days.
* art. 33: special administrator — nomination within 10 working days of the revocation; remuneration charged to the
  segregated estate.
* art. 37: assignment resolutions valid for six months.
* art. 41: substitution of credits in default ≥ 90 days or non-compliant, only if the resolution allows, up to its limit.
* art. 47 (vigor 2022-12-10): coima frames, classification of the offences, raised maximum (3 × benefit; 10 % of turnover
  for muito graves), group turnover, subsidiarity to the CVM.

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`). Dates are `Law.Date`; "dias" are calendar days (`Date.addDays`);
  "dias úteis" are a count of working days given as input (no working-day calendar in the DB).
* Months (art. 37 six months; art. 30 quarter) use `addMonths` with the day clamped to the end of the month.
* Judgment facts ("adequado", "elevada qualidade", "sem demora indevida", the CMVM's assessments) are Bool inputs.
* decreto art. 7 n.º 4 c): "volume total das emissões ... na data de vencimento" is an input (the volume outstanding at
  maturity of the tap issue). n.º 4 "no prazo de 24 meses após 8 de julho de 2022" is read as on or before 8 July 2024.
* art. 8 n.º 4: the contribution of physical assets is `min(guarantee incl. prior ranks, 70 % of value)`, kept exact.
* art. 19 n.º 2: the buffer must cover `max_{1≤k≤180} Σ_{i≤k} netOutflow_i` (negative sums count as 0).
* art. 21 n.º 2 b): the cure period fixed in the conditions must be ≤ 10 working days; a failure curable within it is
  not a ground.
* art. 47 n.º 5: "é elevado ao maior dos seguintes valores" is read as `max(base, 3×benefit, [10 % turnover])`
  (`raisedMaxElevated`); the literal reading without the base (`raisedMaxLiteral`) could *lower* the maximum below the
  minimum (`art47_literal_can_drop_below_min`). Since the text says "elevado" (raised), that reading is rejected; note
  only. n.º 13 "(Anterior corpo do artigo.)" is a DB artefact of the amendment and is not encoded.

## Findings
* Art. 17 n.º 3 b): depends on the reading of «ou». The auditor is independent if not associated
  with interest groups nor in a circumstance that may affect the analysis, «nomeadamente em
  virtude de ser titular ou atuar em nome ou por conta de titulares de participação qualificada
  igual ou superior a 5 %», «ou que não tenha exercido as funções previstas no n.º 1 […] durante
  10 anos consecutivos». If «ou» makes each criterion enough (`independentOr`), an auditor with a
  participation of 5 % or more is independent while it has not served 10 consecutive years, and
  the 10-year limit replaces the conflict tests instead of adding to them
  (`art17_or_reading_admits_5pct_holder`, `art17_readings_differ`). If both are required
  (`independentConj`), as the purpose of the number suggests, there is no defect; CSC art. 414
  n.º 5 lists the two kinds of cause, participation and time in office, each as a ground that
  removes independence.

## Notes (not findings)
* art. 21 n.º 3 b)/n.º 4: on an "as soon as possible" notice the extension can take effect before the CMVM's 10-day
  opposition window ends (`art21_asap_effect_before_opposition_window`); with the n.º 3 a) notice exactly 10 days ahead
  the window ends on the effective date (`art21_ten_day_notice_aligns`). The text accepts this for urgent cases.
* art. 19 n.º 8 disapplies only n.º 1 for aligned funding; n.º 2–5 then have nothing to apply to — harmless.
* decreto art. 7 n.º 4 b) "reeembolsados" typo; art. 17 n.º 3 b) "obrigações de cobertas" slip — harmless.

## Left out
Purely descriptive definitions of art. 3 (a–i, l, n, p, r–t), the content of the disclosures and
reports (only their deadlines and items checklist), art. 33 n.º 3 list of functions (described,
not computed), art. 47 n.º 7, 11, 12 (accessory sanctions and publication by reference to the
CVM).
-/

namespace Law.Acts.DL_31_2022.P007

open Law

/-! ## Date helpers -/

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := (t.m - 1) + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## decreto art. 7 — transitional rules -/

/-- Source: DL 31/2022 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Cut-off date of the transitional regime: 8 July 2022. -/
def cutoff : Date := ⟨2022, 7, 8⟩

/-- Source: DL 31/2022 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Last day for tap issues: 24 months after 8 July 2022. -/
def tapIssueDeadline : Date := addMonths cutoff 24

/-- Source: DL 31/2022 [decreto] art. 7 n.º 4 a) (vigor 1900-01-01). Latest maturity of a tap issue: 8 July 2027. -/
def tapMaturityLimit : Date := ⟨2027, 7, 8⟩

/-- Source: DL 31/2022 [decreto] art. 7 n.º 4 c) (vigor 1900-01-01). Cap on total covered-bond issues at maturity: 6 000 000 000 €. -/
def tapVolumeCap : Cents := 600000000000

/-- A legacy mortgage / public-sector bond (DL 59/2006). -/
structure LegacyBond where
  issueDate : Date
  /-- meets RGOIC art. 176 n.º 6 as applicable at the issue date (assessed) -/
  meetsRgoic176_6 : Bool
  deriving Repr

/-- Source: DL 31/2022 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Legacy bonds issued before 8 July 2022 meeting RGOIC art. 176 n.º 6 are exempt from RJOC arts. 6–13, 15–19, 21–22 and may be designated covered bonds until maturity. -/
def legacyExempt (b : LegacyBond) : Bool := decide (b.issueDate < cutoff) && b.meetsRgoic176_6

/-- RJOC articles from which grandfathered bonds are exempt. -/
def exemptArticles : List Nat := [6,7,8,9,10,11,12,13,15,16,17,18,19,21,22]

/-- Source: DL 31/2022 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Whether RJOC article `a` applies to a bond (exempt bonds escape the listed articles). -/
def rjocArticleApplies (b : LegacyBond) (a : Nat) : Bool := !(legacyExempt b && exemptArticles.contains a)

/-- A tap issue of an existing ISIN. -/
structure TapIssue where
  isinAssigned : Date
  issueDate : Date
  maturity : Date
  /-- total volume of taps made after 8 July 2022 (including this one) -/
  totalTapsAfterCutoff : Cents
  /-- covered bonds issued and outstanding on 8 July 2022 -/
  outstandingAtCutoff : Cents
  /-- total volume of covered-bond issues at the maturity date -/
  totalVolumeAtMaturity : Cents
  collateralInPortugal : Bool
  meetsRgoic176_6 : Bool
  deriving Repr

/-- Source: DL 31/2022 [decreto] art. 7 n.º 4 (vigor 1900-01-01). A tap issue benefits from n.º 1–3 iff ISIN assigned by 8 July 2022, issued within 24 months after, and conditions a)–d) hold. -/
def tapGrandfathered (t : TapIssue) : Bool :=
  decide (t.isinAssigned ≤ cutoff) && decide (cutoff < t.issueDate) && decide (t.issueDate ≤ tapIssueDeadline) &&
  decide (t.maturity ≤ tapMaturityLimit) &&
  decide (t.totalTapsAfterCutoff ≤ 2 * t.outstandingAtCutoff) &&
  decide (t.totalVolumeAtMaturity ≤ tapVolumeCap) &&
  t.collateralInPortugal && t.meetsRgoic176_6

/-- Source: DL 31/2022 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Regime of a legacy bond on a date: RJOC from the CMVM authorization of the adjusted programme (n.º 5), otherwise DL 59/2006. -/
def underRjoc (authorization : Option Date) (d : Date) : Bool :=
  match authorization with
  | some a => decide (a ≤ d)
  | none => false

theorem tapIssueDeadline_eq : tapIssueDeadline = ⟨2024, 7, 8⟩ := by decide

theorem art7_tap_after_deadline_excluded (t : TapIssue) (h : ⟨2024, 7, 8⟩ < t.issueDate) :
    tapGrandfathered t = false := by
  rw [← tapIssueDeadline_eq] at h
  have : ¬ t.issueDate ≤ tapIssueDeadline := by
    simp only [le_iff, lt_iff] at *; omega
  simp [tapGrandfathered, this]

/-- Taps can at most triple the volume outstanding at the cut-off. -/
theorem art7_taps_at_most_double (t : TapIssue) (h : tapGrandfathered t = true) :
    t.totalTapsAfterCutoff ≤ 2 * t.outstandingAtCutoff := by
  simp only [tapGrandfathered, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1.2

/-! ## anexo art. 3 — definitions -/

/-- Source: DL 31/2022 [anexo] art. 3 o) (vigor 1900-01-01). Net liquidity outflow of a day: all outflows (principal, interest, derivatives) minus inflows on cover-asset claims. -/
def netLiquidityOutflow (outflows inflows : Cents) : Cents := outflows - inflows

/-- Cash-flow structure relevant to aligned funding. -/
structure CashFlowPair where
  receiptDue : Date
  paymentDue : Date
  receivedAmount : Cents
  payableAmount : Cents
  receiptsKeptInPool : Bool
  deriving Repr

/-- Source: DL 31/2022 [anexo] art. 3 m) (vigor 1900-01-01). Aligned funding requirements: receipts fall due before payments, are at least equal, and stay in the pool until paid out (cumulative). -/
def alignedFunding (c : CashFlowPair) : Bool :=
  decide (c.receiptDue < c.paymentDue) && decide (c.payableAmount ≤ c.receivedAmount) && c.receiptsKeptInPool

/-- Source: DL 31/2022 [anexo] art. 3 j) (vigor 1900-01-01). Externally issued: acquired by an entity outside the issuer's group. -/
def externallyIssued (acquirerInGroup : Bool) : Bool := !acquirerInGroup

/-- Source: DL 31/2022 [anexo] art. 3 q) (vigor 1900-01-01). Overcollateralization level (milli-percent): coverage beyond the legal requirement, relative to it. -/
def overcollateralization (cover required : Cents) : Rate :=
  if required ≤ 0 then 0 else (cover - required) * 100000 / required

/-! ## art. 6 — liquidation or resolution -/

/-- Source: DL 31/2022 [anexo] art. 6 n.º 1 (vigor 1900-01-01). No automatic acceleration in liquidation or resolution. -/
def automaticAcceleration (_liquidationOrResolution : Bool) : Bool := false

/-- Source: DL 31/2022 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Bondholders may resolve early maturity by at least two-thirds of the votes, in liquidation of the issuer (without prejudice to the issue conditions). -/
def earlyMaturityResolved (liquidation : Bool) (votesFor totalVotes : Nat) : Bool :=
  liquidation && decide (3 * votesFor ≥ 2 * totalVotes) && decide (0 < totalVotes)

theorem art6_resolution_alone_insufficient (f t : Nat) : earlyMaturityResolved false f t = false := rfl

/-! ## art. 8 — eligible cover assets -/

inductive AssetKind
  | crrCoveredBondAsset    -- n.º 1 a)
  | highQualityFirstRankEEA  -- n.º 1 b)
  | publicUndertakingClaim -- n.º 1 c)
  deriving DecidableEq, Repr

/-- Conditions of n.º 2 (for b-assets) and n.º 6 (for c-assets). -/
structure CoverAsset where
  kind : AssetKind
  -- n.º 2
  futureUnconditionalUnencumbered : Bool
  minValueDeterminable : Bool
  guaranteeValidEnforceable : Bool
  physicalRegisteredAndValued : Bool
  -- n.º 6
  overcollateralizationLevel : Rate
  essentialPublicService : Bool
  stableRevenue : Bool
  priceAutonomy : Bool
  publicTransfers : Bool
  profitTransferAgreement : Bool
  deriving Repr

/-- Source: DL 31/2022 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Minimum overcollateralization for public-undertaking claims: 10 %. -/
def minOcPublicUndertaking : Rate := 10000

/-- Source: DL 31/2022 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Eligibility of a cover asset, with the conditions of n.º 2 (b-assets) and n.º 6 (c-assets). -/
def eligible (a : CoverAsset) : Bool :=
  match a.kind with
  | .crrCoveredBondAsset => true
  | .highQualityFirstRankEEA =>
      a.futureUnconditionalUnencumbered && a.minValueDeterminable && a.guaranteeValidEnforceable &&
      a.physicalRegisteredAndValued
  | .publicUndertakingClaim =>
      decide (minOcPublicUndertaking ≤ a.overcollateralizationLevel) && a.essentialPublicService &&
      a.stableRevenue && (a.priceAutonomy || a.publicTransfers || a.profitTransferAgreement)

/-- Source: DL 31/2022 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Contribution of physical assets (b-assets): the lower of the guarantees (with prior ranks) and 70 % of their value; result in units of 10⁻⁵ cent. -/
def physicalContribution (guarantees value : Cents) : Int := min (guarantees * 100000) (value * 70000)

/-- Source: DL 31/2022 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Lower-ranking claims may be assigned only if all higher-ranking claims on the same collateral are held by the issuer in the same pool. -/
def lowerRankAllowed (higherRanksHeldInSamePool : Bool) : Bool := higherRanksHeldInSamePool

theorem art8_physical_le_70pct (g v : Cents) : physicalContribution g v ≤ v * 70000 := Int.min_le_right _ _

theorem art8_oc_cliff :
    ∀ a : CoverAsset, a.kind = .publicUndertakingClaim → a.overcollateralizationLevel < 10000 → eligible a = false := by
  intro a hk ho
  have : ¬ (minOcPublicUndertaking ≤ a.overcollateralizationLevel) := by
    unfold minOcPublicUndertaking; unfold Rate at *; omega
  simp [eligible, hk, this]

/-! ## art. 17 — cover pool monitor -/

/-- Source: DL 31/2022 [anexo] art. 17 n.º 1 b) (vigor 1900-01-01). The set-up report's reference date is at most 10 working days before the programme is established (`workingDaysBefore` given). -/
def setupReportReferenceOk (workingDaysBefore : Nat) : Bool := decide (workingDaysBefore ≤ 10)

/-- Source: DL 31/2022 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Annual report (reference 31 December of year `y`) is sent to the issuer and the CMVM by 31 March of year `y+1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

def annualReportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ annualReportDeadline y)

/-- Facts about a candidate auditor. -/
structure Auditor where
  wasStatutoryAuditorLast2Years : Bool
  relatedToStatutoryAuditor : Bool
  associatedWithInterestGroup : Bool
  otherImpairingCircumstance : Bool
  /-- qualifying participation held or represented, milli-percent of share capital -/
  participation : Rate
  consecutiveYearsAsMonitor : Nat
  deriving Repr

/-- Source: DL 31/2022 [anexo] art. 17 n.º 3 b) (vigor 1900-01-01). Qualifying participation threshold: 5 % of share capital. -/
def participationThreshold : Rate := 5000

/-- Source: DL 31/2022 [anexo] art. 17 n.º 3 a) (vigor 1900-01-01). Test a): not the statutory auditor in the previous two years, nor related to it. -/
def testA (a : Auditor) : Bool := !a.wasStatutoryAuditorLast2Years && !a.relatedToStatutoryAuditor

/-- Conflict part of test b). -/
def noConflict (a : Auditor) : Bool :=
  !a.associatedWithInterestGroup && !a.otherImpairingCircumstance && decide (a.participation < participationThreshold)

/-- Source: DL 31/2022 [anexo] art. 17 n.º 3 b) (vigor 1900-01-01). Rotation part: has not performed the functions for 10 consecutive years. -/
def noRotationBreach (a : Auditor) : Bool := decide (a.consecutiveYearsAsMonitor < 10)

/-- Source: DL 31/2022 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Independence, literal reading: test b) is satisfied by no conflict *or* no 10-year tenure. -/
def independentOr (a : Auditor) : Bool := testA a && (noConflict a || noRotationBreach a)

/-- Source: DL 31/2022 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Independence, conjunctive
reading: both no conflict and no 10-year tenure. -/
def independentConj (a : Auditor) : Bool := testA a && noConflict a && noRotationBreach a

/-- If "ou" makes each criterion enough, an auditor who meets test a) and has served less than 10
years is independent whatever its participation. Not so if both are required. -/
theorem art17_or_reading_admits_5pct_holder (a : Auditor) (hA : testA a = true)
    (hy : a.consecutiveYearsAsMonitor < 10) : independentOr a = true := by
  simp [independentOr, hA, noRotationBreach, hy]

theorem art17_readings_differ :
    let a : Auditor := ⟨false, false, false, false, 10000, 0⟩
    independentOr a = true ∧ independentConj a = false := by decide

theorem art17_conj_implies_or (a : Auditor) : independentConj a = true → independentOr a = true := by
  simp only [independentConj, independentOr, Bool.and_eq_true, Bool.or_eq_true]
  intro h; exact ⟨h.1.1, Or.inl h.1.2⟩

/-- Source: DL 31/2022 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Dismissal only for just cause, communicated with its ground to the CMVM within 10 days. -/
def dismissalValid (justCause : Bool) (dismissal communicated : Date) : Bool :=
  justCause && decide (dismissal ≤ communicated) && decide (communicated ≤ dismissal.addDays 10)

/-- Source: DL 31/2022 [anexo] art. 17 n.º 7 (vigor 1900-01-01). An internal unit may perform the monitoring when it has no credit-decision role, can be ended only by the supervisory body, and reports directly to it. -/
def internalUnitAllowed (noCreditDecisionRole onlySupervisoryBodyEnds directAccess : Bool) : Bool :=
  noCreditDecisionRole && onlySupervisoryBodyEnds && directAccess

/-- Source: DL 31/2022 [anexo] art. 17 n.º 8 (vigor 1900-01-01). Reasonable assurance is required for the reports only when drawn up by an auditor (not by the internal unit). -/
def reasonableAssuranceRequired (byAuditor : Bool) : Bool := byAuditor

/-! ## art. 19 — liquidity buffer -/

/-- Source: DL 31/2022 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Horizon of the liquidity buffer: next 180 days. -/
def bufferHorizon : Nat := 180

/-- Cumulative sums of the first `k` entries. -/
def cumSum (xs : List Cents) (k : Nat) : Cents := (xs.take k).foldl (· + ·) 0

/-- Source: DL 31/2022 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Required buffer: the maximum cumulative net outflow over days 1..180 (`netOut i` = net outflow of day i+1), floored at 0. -/
def requiredBuffer (netOut : List Cents) : Cents :=
  (List.range bufferHorizon).foldl (fun m k => max m (cumSum netOut (k + 1))) 0

inductive BufferAsset
  | hqla (level1or2A2B : Bool) (issuedByIssuerGroupOrSSPE : Bool) (parentIsNonCreditPublicSector : Bool)
  | exposureToCI (cqs : Nat) (isDepositOrCredit : Bool)
  deriving Repr

/-- Source: DL 31/2022 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Assets admissible in the buffer: HQLA L1/2A/2B not issued by the group (except a non-credit public-sector parent), short-term exposures to CIs of CQS 1–2, or credits/deposits to CIs of CQS 1–3. -/
def bufferEligible : BufferAsset → Bool
  | .hqla lvl own pubParent => lvl && (!own || pubParent)
  | .exposureToCI q dep => decide (1 ≤ q) && (decide (q ≤ 2) || (dep && decide (q ≤ 3)))

/-- Source: DL 31/2022 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Value of a buffer asset: unsecured defaulted exposures contribute nothing. -/
def bufferValue (value : Cents) (unsecuredDefaulted : Bool) : Cents := if unsecuredDefaulted then 0 else value

/-- Source: DL 31/2022 [anexo] art. 19 n.º 6 (vigor 1900-01-01). The buffer is required unless overlapping EU liquidity requirements apply (n.º 6) or funding is aligned (n.º 8). -/
def bufferRequired (overlappingEuLiquidity aligned : Bool) : Bool := !overlappingEuLiquidity && !aligned

def bufferCompliant (overlappingEuLiquidity aligned : Bool) (bufferTotal : Cents) (netOut : List Cents) : Bool :=
  !bufferRequired overlappingEuLiquidity aligned || decide (requiredBuffer netOut ≤ bufferTotal)

theorem art19_required_nonneg (xs : List Cents) : 0 ≤ requiredBuffer xs := by
  unfold requiredBuffer
  generalize (List.range bufferHorizon) = l
  suffices h : ∀ m : Cents, 0 ≤ m → 0 ≤ l.foldl (fun m k => max m (cumSum xs (k + 1))) m from h 0 (Int.le_refl 0)
  induction l with
  | nil => intro m hm; exact hm
  | cons x t ih => intro m hm; exact ih _ (Int.le_trans hm (Int.le_max_left _ _))

theorem art19_cqs3_only_for_credits : bufferEligible (.exposureToCI 3 false) = false ∧
    bufferEligible (.exposureToCI 3 true) = true := by decide

/-! ## art. 20 — remedies -/

inductive Remedy | newAssets | buyBackBonds | newLiquidAssets
  deriving DecidableEq, Repr

/-- Source: DL 31/2022 [anexo] art. 20 n.º 1 (vigor 1900-01-01). On breach of homogeneity, coverage or liquidity requirements, the issuer must immediately apply at least one remedy. -/
def remedyDuty (homogeneityBreach coverageBreach liquidityBreach : Bool) (remedies : List Remedy) : Bool :=
  !(homogeneityBreach || coverageBreach || liquidityBreach) || !remedies.isEmpty

/-- Source: DL 31/2022 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A credit that defaults after assignment may remain while the default is under 90 days. -/
def mayRemainAfterDefault (daysInDefault : Nat) : Bool := decide (daysInDefault < 90)

/-! ## art. 21 — extendable maturity -/

/-- Source: DL 31/2022 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Conditions to issue extendable-maturity covered bonds (a)–d), each assessed). -/
def mayIssueExtendable (nonDiscretionaryTriggers sufficientDisclosure finalMaturityDeterminable
    noEffectOnRankingOrSequence : Bool) : Bool :=
  nonDiscretionaryTriggers && sufficientDisclosure && finalMaturityDeterminable && noEffectOnRankingOrSequence

/-- Source: DL 31/2022 [anexo] art. 21 n.º 2 b) (vigor 1900-01-01). Maximum cure period for a payment failure: 10 working days. -/
def maxCurePeriod : Nat := 10

/-- Source: DL 31/2022 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Admissible grounds: revocation of the issuer's authorization, or a (foreseeable or actual) payment failure at initial maturity not curable within the cure period of the conditions (≤ 10 working days). -/
def extensionGround (revocation paymentFailure : Bool) (curePeriodWd : Nat) (curableWithinPeriod : Bool) : Bool :=
  revocation || (paymentFailure && decide (curePeriodWd ≤ maxCurePeriod) && !curableWithinPeriod)

/-- Source: DL 31/2022 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Notice to the CMVM: at least 10 days before effect, or as soon as possible where that is not achievable. -/
def noticeOk (notice effect : Date) (tenDaysImpossible asSoonAsPossible : Bool) : Bool :=
  decide (notice.addDays 10 ≤ effect) || (tenDaysImpossible && asSoonAsPossible)

/-- Source: DL 31/2022 [anexo] art. 21 n.º 4 (vigor 1900-01-01). End of the CMVM's opposition window: 10 days from receipt of the notice. -/
def oppositionWindowEnd (received : Date) : Date := received.addDays 10

/-- Source: DL 31/2022 [anexo] art. 21 n.º 4 (vigor 1900-01-01). The CMVM opposes (if requirements of n.º 1–2 unmet), within the window. -/
def validOpposition (received opposition : Date) (requirementsMet : Bool) : Bool :=
  !requirementsMet && decide (opposition ≤ oppositionWindowEnd received)

theorem art21_ten_day_notice_aligns (n : Date) : oppositionWindowEnd n = n.addDays 10 := rfl

theorem art21_asap_effect_before_opposition_window :
    let n : Date := ⟨2025, 3, 3⟩; let e : Date := ⟨2025, 3, 5⟩
    noticeOk n e true true = true ∧ e < oppositionWindowEnd n := by decide

/-! ## art. 22, 23 — authorization -/

/-- Source: DL 31/2022 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Requirements a)–d) for authorizing a programme (each assessed). -/
def programmeRequirements (operationalProgramme investorProtection qualifiedStaff monitoringStructure : Bool) : Bool :=
  operationalProgramme && investorProtection && qualifiedStaff && monitoringStructure

/-- Source: DL 31/2022 [anexo] art. 22 n.º 3 (vigor 1900-01-01). The CMVM decides within 90 days of receipt of the application. -/
def decisionDeadline (received : Date) : Date := received.addDays 90

/-- Source: DL 31/2022 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Issuing under a programme requires prior authorization. -/
def mayIssueUnderProgramme (authorized : Option Date) (issue : Date) : Bool :=
  match authorized with
  | some a => decide (a ≤ issue)
  | none => false

/-- Source: DL 31/2022 [anexo] art. 23 n.º 1 (vigor 1900-01-01). CMVM forwards the application to Banco de Portugal within 2 working days. -/
def forwardOnTime (workingDaysAfterFiling : Nat) : Bool := decide (workingDaysAfterFiling ≤ 2)

/-- Source: DL 31/2022 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Banco de Portugal's opinion within 10 working days of receipt of the CMVM communication. -/
def opinionOnTime (workingDaysAfterReceipt : Nat) : Bool := decide (workingDaysAfterReceipt ≤ 10)

theorem art23_bdp_opinion_within_12wd (f o : Nat) (hf : forwardOnTime f = true) (ho : opinionOnTime o = true) :
    f + o ≤ 12 := by
  simp [forwardOnTime, opinionOnTime] at hf ho; omega

/-! ## art. 30, 31 — information -/

/-- Source: DL 31/2022 [anexo] art. 30 n.º 1 (vigor 1900-01-01). The website disclosure is updated quarterly: an update is due at most 3 months after the previous one. -/
def nextUpdateDue (lastUpdate : Date) : Date := addMonths lastUpdate 3

/-- The seven mandatory items a)–g). -/
structure DisclosureItems where
  poolAndBondsValue : Bool
  isinList : Bool
  geographyTypeValuation : Bool
  marketCreditLiquidityRisk : Bool
  maturityStructure : Bool
  coverageAndOcLevels : Bool
  defaultedOver90Pct : Bool
  deriving Repr

/-- Source: DL 31/2022 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Disclosure compliant: all items a)–g) present and updated within the quarter. -/
def disclosureCompliant (i : DisclosureItems) (lastUpdate today : Date) : Bool :=
  i.poolAndBondsValue && i.isinList && i.geographyTypeValuation && i.marketCreditLiquidityRisk &&
  i.maturityStructure && i.coverageAndOcLevels && i.defaultedOver90Pct && decide (today ≤ nextUpdateDue lastUpdate)

/-- Source: DL 31/2022 [anexo] art. 30 n.º 2 (vigor 1900-01-01). For external issues under intra-group structures, the disclosure also covers all internally issued bonds. -/
def disclosureCoversInternal (externalIntraGroup : Bool) : Bool := externalIntraGroup

/-- Source: DL 31/2022 [anexo] art. 31 n.º 2 (vigor 1900-01-01). Each issue is communicated to the CMVM within 5 days. -/
def issueCommunicationOnTime (issue communicated : Date) : Bool := decide (communicated ≤ issue.addDays 5)

/-- Source: DL 31/2022 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Periodic report to the CMVM covers at least items a)–f) (number of items present). -/
def periodicReportComplete (itemsPresent : List Bool) : Bool := itemsPresent.length = 6 && itemsPresent.all id

/-! ## art. 33 — special administrator -/

/-- Source: DL 31/2022 [anexo] art. 33 n.º 1 (vigor 1900-01-01). The CMVM may appoint a special administrator, on revocation and liquidation, within 10 working days of the revocation. -/
def specialAdministratorNominationOk (revokedAndLiquidation : Bool) (workingDaysAfterRevocation : Nat) : Bool :=
  revokedAndLiquidation && decide (workingDaysAfterRevocation ≤ 10)

/-- Source: DL 31/2022 [anexo] art. 33 n.º 4 (vigor 1900-01-01). The administrator's remuneration (set by the CMVM) is charged to the segregated estate: estate after payment. -/
def estateAfterRemuneration (estate remuneration : Cents) : Cents := estate - remuneration

/-! ## art. 37, 41 — assignment of credits -/

/-- Source: DL 31/2022 [anexo] art. 37 n.º 2 (vigor 1900-01-01). An assignment resolution lapses six months after adoption. -/
def resolutionExpiry (adopted : Date) : Date := addMonths adopted 6

/-- Source: DL 31/2022 [anexo] art. 37 n.º 1 (vigor 1900-01-01). An assignment requires an express resolution of the board, still valid on the assignment date. -/
def assignmentAuthorized (resolution : Option Date) (assignment : Date) : Bool :=
  match resolution with
  | some r => decide (r ≤ assignment) && decide (assignment ≤ resolutionExpiry r)
  | none => false

/-- Source: DL 31/2022 [anexo] art. 41 (vigor 1900-01-01). Substitution duty: only if the resolution provides it; for credits in default ≥ 90 days or otherwise non-compliant; within the resolution's limit. -/
def substitutionDue (resolutionAllows : Bool) (daysInDefault : Nat) (otherNonCompliance : Bool)
    (alreadySubstituted amount limit : Cents) : Bool :=
  resolutionAllows && (decide (90 ≤ daysInDefault) || otherNonCompliance) &&
    decide (alreadySubstituted + amount ≤ limit)

/-- Art. 20 n.º 2 and art. 41 meet at 90 days: a credit leaves the pool exactly when substitution can be demanded. -/
theorem art20_art41_seamless (d : Nat) :
    mayRemainAfterDefault d = !(decide (90 ≤ d)) := by
  unfold mayRemainAfterDefault; by_cases h : d < 90 <;> simp [h] <;> omega

theorem art37_expiry_example : resolutionExpiry ⟨2023, 8, 31⟩ = ⟨2024, 2, 29⟩ := by decide

/-! ## art. 47 — sanctions -/

inductive Gravity | muitoGrave | grave | menosGrave
  deriving DecidableEq, Repr

/-- Source: DL 31/2022 [anexo] art. 47 n.º 1 (vigor 2022-12-10). Coima minimum by gravity (cents): 25 000 €, 12 500 €, 5 000 €. -/
def coimaMin : Gravity → Cents
  | .muitoGrave => 2500000
  | .grave => 1250000
  | .menosGrave => 500000

/-- Source: DL 31/2022 [anexo] art. 47 n.º 1 (vigor 2022-12-10). Coima maximum by gravity (cents): 5 000 000 €, 2 500 000 €, 1 000 000 €. -/
def coimaMax : Gravity → Cents
  | .muitoGrave => 500000000
  | .grave => 250000000
  | .menosGrave => 100000000

inductive Offence
  | eligibleAssetsOrPool | intraGroupOrJointFunding | coverageOrLiquidity | extendableMaturity
  | falseAuthorization | unauthorizedIssue | authorizationConditions | misuseOfLabel
  | recordsAndDocumentation | remedyDuty | noInfoToMonitor | assignmentDuties
  | otherCoveredBondDuty
  deriving DecidableEq, Repr

/-- Source: DL 31/2022 [anexo] art. 47 n.º 2 (vigor 2022-12-10). Classification of offences: n.º 2 muito graves, n.º 3 graves, n.º 4 menos graves (residual). -/
def gravity : Offence → Gravity
  | .eligibleAssetsOrPool | .intraGroupOrJointFunding | .coverageOrLiquidity | .extendableMaturity
  | .falseAuthorization | .unauthorizedIssue | .authorizationConditions | .misuseOfLabel => .muitoGrave
  | .recordsAndDocumentation | .remedyDuty | .noInfoToMonitor | .assignmentDuties => .grave
  | .otherCoveredBondDuty => .menosGrave

/-- Source: DL 31/2022 [anexo] art. 47 n.º 5 (vigor 2022-12-10). Raised maximum ("elevado"): the greatest of the base maximum, 3× the benefit, and (muito graves only) 10 % of annual turnover. -/
def raisedMaxElevated (g : Gravity) (benefit turnover : Cents) : Cents :=
  let t := if g = .muitoGrave then turnover / 10 else 0
  max (coimaMax g) (max (3 * benefit) t)

/-- Source: DL 31/2022 [anexo] art. 47 n.º 5 (vigor 2022-12-10). Literal reading without the base: the greater of a) and b) only. -/
def raisedMaxLiteral (g : Gravity) (benefit turnover : Cents) : Cents :=
  let t := if g = .muitoGrave then turnover / 10 else 0
  max (3 * benefit) t

/-- Source: DL 31/2022 [anexo] art. 47 n.º 6 (vigor 2022-12-10). Turnover relevant to n.º 5 b): the ultimate parent's consolidated turnover for group members bound to consolidate. -/
def relevantTurnover (inConsolidatingGroup : Bool) (own ultimateParentConsolidated : Cents) : Cents :=
  if inConsolidatingGroup then ultimateParentConsolidated else own

/-- Source: DL 31/2022 [anexo] art. 47 n.º 14 (vigor 2022-12-10). The regime does not apply where the fact is a contraordenação under the CVM. -/
def regimeApplies (punishableUnderCvm : Bool) : Bool := !punishableUnderCvm

/-- Source: DL 31/2022 [anexo] art. 47 n.º 8 (vigor 2022-12-10). A duty with a deadline is breached as soon as the deadline passes. -/
def breachedOnDeadline (deadline today : Date) (done : Bool) : Bool := !done && decide (deadline < today)

/-- Admissible coima. -/
def coimaAdmissible (o : Offence) (benefit turnover amount : Cents) : Bool :=
  decide (coimaMin (gravity o) ≤ amount) && decide (amount ≤ raisedMaxElevated (gravity o) benefit turnover)

theorem art47_frames_ordered (g : Gravity) : coimaMin g < coimaMax g := by cases g <;> decide

theorem art47_elevated_ge_base (g : Gravity) (b t : Cents) : coimaMax g ≤ raisedMaxElevated g b t :=
  Int.le_max_left _ _

/-- The literal reading can push the maximum below the minimum (no benefit, not muito grave). -/
theorem art47_literal_can_drop_below_min : raisedMaxLiteral .grave 0 0 < coimaMin .grave := by decide

/-- Turnover never raises the maximum of a grave or menos grave offence. -/
theorem art47_turnover_only_muito_grave (g : Gravity) (hg : g ≠ .muitoGrave) (b t t' : Cents) :
    raisedMaxElevated g b t = raisedMaxElevated g b t' := by
  simp [raisedMaxElevated, hg]

end Law.Acts.DL_31_2022.P007
