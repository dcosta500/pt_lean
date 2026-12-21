import Law.Common

/-!
# DL 14/2016 (batata de consumo e batata-semente) — records, denominations, presentation, producer registration,
# marketing of seed potatoes, experiments, Autonomous Regions

## Articles formalized (`DL 14/2016 [decreto]`)
4, 5, 9, 20-A, 30, 34, 42.

## Triage
40 (competence of ASAE / DRAP / DGAV to instruct and decide contraordenações: organisational).

## Modelling choices and readings
* Art. 4 n.º 1: "mantidos pelo período de um ano" is counted from the day the harvest data are recorded; the record
  may be discarded from the same calendar date of the next year (a 29 February record from 1 March).
* Art. 5: denominations are eligibility predicates on a lot. "Completa maturação" (b) and "plena maturação" (c) are read
  as the same condition. The characteristics of c) (fit for storage without loss of organoleptic qualities) are a
  supplied judgment flag. Day counts are whole days after harvest.
* Art. 9 n.º 3 and art. 30 n.º 6: weights are in grams (5 kg = 5000 g, 2 kg = 2000 g); the conditions of Reg. (UE)
  543/2011 are a supplied flag.
* Art. 20-A: a registration is valid for its year of grant and for each later year whose renewal conditions (n.º 2 a)
  and b), supplied per year) were verified; one failed year ends the registration (no automatic revival). The
  obligations of art. 20 n.º 2 and the fees of art. 36 are supplied flags (not read here).
* Art. 20-A n.º 3 (certification after cancellation) deals only with cancellation under n.º 2 a),
  and n.º 4 (new application) only with cancellation under n.º 2 b). Each is a special rule for its
  own ground; where they are silent no bar is modelled (`mayReapply` returns `true` for ground a)).
* Art. 30: the annex IV tolerances and the conditions of arts. 12, 26, 27, 35 are supplied flags; the 25 % ceiling of
  n.º 8 is checked exactly in integer weight (4 · affected ≤ total).
* Art. 34: experiment duration in months (seven years = 84 months).

## Findings
None.

## Notes (not findings)
* `art5_gap_day16_to_30`: a fully mature lot first placed on the market between day 16 and day 30
  after harvest is not "batata nova" (b) and cannot yet use the d) route to "batata de conservação".
  This is not a finding: art. 5 c) covers what lies between b) and d) without counting days, for a
  potato «apta para ser comercializada depois de um período mais ou menos prolongado de
  armazenamento e/ou conservação». The lot of the theorem has no denomination because it does not
  meet that description.

## Left out
Art. 9 n.º 1–2 homogeneity (judgment, encoded only as flags), art. 30 n.º 4, 9, 12 (documentary requirements and annex
references), art. 42 n.º 1–2 (competence).
-/

namespace Law.Acts.DL_14_2016.P007

open Law

/-! ## Art. 4 — harvest records of batata nova -/

/-- Last day before which the record may not be discarded: same month and day one year later. -/
def recordRetentionEnd (recorded : Date) : Date :=
  if recorded.m = 2 ∧ recorded.d = 29 then ⟨recorded.y + 1, 3, 1⟩ else ⟨recorded.y + 1, recorded.m, recorded.d⟩

/-- Source: DL 14/2016 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Producers of batata nova must keep harvest data for one year: discarding on `today` is lawful only from the end of that year. -/
def mayDiscardHarvestRecord (recorded today : Date) : Bool :=
  decide ((recordRetentionEnd recorded).toDays ≤ today.toDays)

/-- Source: DL 14/2016 [decreto] art. 4 n.º 1 e n.º 2 (vigor 1900-01-01). Compliance of a batata nova producer: harvest data recorded (paper or electronic) and accompanying documents state the harvest date. -/
def art4Compliant (harvestDataRecorded docsStateHarvestDate : Bool) : Bool :=
  harvestDataRecorded && docsStateHarvestDate

theorem record_retention_cliff :
    mayDiscardHarvestRecord ⟨2025, 3, 10⟩ ⟨2026, 3, 9⟩ = false ∧
    mayDiscardHarvestRecord ⟨2025, 3, 10⟩ ⟨2026, 3, 10⟩ = true ∧
    mayDiscardHarvestRecord ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = false := by decide

/-! ## Art. 5 — commercial denominations -/

inductive Denomination where
  | primor
  | nova
  | conservacao
  deriving DecidableEq, Repr

/-- A lot of consumption potatoes, as needed to decide its denomination. -/
structure Lot where
  /-- harvested after complete (= full) physiological maturity -/
  fullyMature : Bool
  /-- marketed immediately after lifting -/
  marketedImmediately : Bool
  /-- skin comes off by simple friction -/
  skinRubsOff : Bool
  /-- intended for industrial processing -/
  forIndustry : Bool
  /-- days after harvest at which it was placed on the market at the first point of sale (none = not yet) -/
  daysToFirstSale : Option Nat
  /-- days elapsed since harvest at the moment of sale considered -/
  daysSinceHarvest : Nat
  /-- c): fit to be marketed after storage without loss of organoleptic qualities (judgment) -/
  storable : Bool

/-- Source: DL 14/2016 [decreto] art. 5 a) a d) (vigor 2020-09-30). Whether a lot may be marketed under a denomination: primor (immature, sold immediately, skin rubs off, not for industry), nova (mature, first sale within 15 days, sold within 30 days), conservação (mature and storable, or a batata nova more than 30 days after harvest). -/
def mayUse (l : Lot) : Denomination → Bool
  | .primor => !l.fullyMature && l.marketedImmediately && l.skinRubsOff && !l.forIndustry
  | .nova =>
      l.fullyMature && (match l.daysToFirstSale with | some k => decide (k ≤ 15) | none => false)
        && decide (l.daysSinceHarvest ≤ 30)
  | .conservacao => l.fullyMature && (l.storable || decide (30 < l.daysSinceHarvest))

theorem primor_nova_exclusive (l : Lot) : ¬ (mayUse l .primor = true ∧ mayUse l .nova = true) := by
  cases l with
  | mk fm _ _ _ _ _ _ => cases fm <;> simp [mayUse]

/-- d): a batata nova on day 31 may be sold as conservação but no longer as nova. -/
theorem nova_becomes_conservacao (l : Lot) (hm : l.fullyMature = true) (h : l.daysSinceHarvest = 31) :
    mayUse l .nova = false ∧ mayUse l .conservacao = true := by
  simp [mayUse, hm, h]

/-- Not a finding, because art. 5 c) counts no days: a mature lot first sold on day 16..30 has no
denomination only if it is also not storable, that is, outside the description of c). -/
theorem art5_gap_day16_to_30 (k : Nat) (h1 : 16 ≤ k) (h2 : k ≤ 30) :
    let l : Lot := ⟨true, false, false, false, some k, k, false⟩
    mayUse l .primor = false ∧ mayUse l .nova = false ∧ mayUse l .conservacao = false := by
  simp only [mayUse]
  refine ⟨rfl, ?_, ?_⟩
  · simp; omega
  · simp; omega

/-! ## Art. 9 — presentation -/

/-- Source: DL 14/2016 [decreto] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). A package or bulk lot is properly presented when homogeneous (same origin, variety, quality and, if sizing is required, size) and, in bulk, its visible part is representative. -/
def presentationOk (sameOrigin sameVariety sameQuality sizingRequired sameSize bulk visibleRepresentative : Bool) :
    Bool :=
  sameOrigin && sameVariety && sameQuality && (!sizingRequired || sameSize) && (!bulk || visibleRepresentative)

/-- Source: DL 14/2016 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Potatoes may be sold mixed with other fruit and vegetable species only in packages of net weight ≤ 5 kg and under the conditions of Reg. (UE) 543/2011. -/
def mixedPackageAllowed (netWeightGrams : Nat) (reg543Conditions : Bool) : Bool :=
  decide (netWeightGrams ≤ 5000) && reg543Conditions

theorem mixed_cliff : mixedPackageAllowed 5000 true = true ∧ mixedPackageAllowed 5001 true = false := by decide

/-! ## Art. 20-A — validity and renewal of producer registrations -/

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 2 (vigor 2020-09-30). Renewal for a year requires, prior and cumulatively, the art. 20 n.º 2 obligations with seed-potato fields entered (a) and payment of the art. 36 fees (b). -/
def renewalConditions (obligationsAndFields feesPaid : Bool) : Bool := obligationsAndFields && feesPaid

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 1 (vigor 2020-09-30). A registration granted in year `grant` is valid until 31 December of that year and is renewed for each subsequent civil year whose renewal conditions (`ok y`) are met. -/
def validInYear (grant : Nat) (ok : Nat → Bool) : Nat → Bool
  | 0 => grant == 0
  | y + 1 => if y + 1 < grant then false else if y + 1 = grant then true else ok (y + 1) && validInYear grant ok y

/-- A registration that has lapsed is not automatically revived in a later year. -/
theorem lapsed_stays_lapsed (g : Nat) (ok : Nat → Bool) (y : Nat) (hg : g ≤ y)
    (h : validInYear g ok y = false) : validInYear g ok (y + 1) = false := by
  simp only [validInYear]
  rw [if_neg (by omega), if_neg (by omega), h, Bool.and_false]

/-- Valid on a date: in the year of grant or a renewed year (expires 31 December). -/
def validOn (grant : Nat) (ok : Nat → Bool) (t : Date) : Bool := validInYear grant ok t.y

inductive CancelGround where
  /-- n.º 2 a): obligations / field entries not met -/
  | obligations
  /-- n.º 2 b): fees not paid -/
  | fees
  deriving DecidableEq, Repr

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 3 (vigor 2020-09-30). After cancellation under n.º 2 a), seed potatoes produced before the cancellation may still be certified if they meet all requirements of the decree-law. -/
def mayCertifyAfterCancel (ground : CancelGround) (producedBeforeCancel meetsRequirements : Bool) : Bool :=
  ground == .obligations && producedBeforeCancel && meetsRequirements

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 4 (vigor 2020-09-30). A producer cancelled for unpaid fees may apply again only after paying the fees in arrears; the text sets no such bar for ground a). -/
def mayReapply (ground : CancelGround) (arrearsPaid : Bool) : Bool :=
  match ground with
  | .fees => arrearsPaid
  | .obligations => true

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 5 (vigor 2020-09-30). Cessation or changes of activity or registered data must be communicated to the DRAP or DGAV within 30 days of the occurrence. -/
def changeCommunicatedInTime (occurrence communicated : Date) : Bool :=
  decide (communicated.toDays ≤ (occurrence.addDays 30).toDays)

/-- Source: DL 14/2016 [decreto] art. 20-A n.º 6 (vigor 2020-09-30). A change of activity site takes effect only with a decision of the director-general of DGAV given after the prior opinion of the DRAP. -/
def siteChangeApproved (drapOpinionGiven dgDecisionFavourable : Bool) : Bool :=
  drapOpinionGiven && dgDecisionFavourable

/-! ## Art. 30 — marketing of seed potatoes -/

/-- Kind of supply of seed potatoes to a third party. -/
inductive Supply where
  /-- sale, holding for sale, offer for sale, other transfer for commercial exploitation -/
  | commercial
  /-- n.º 2 a): to official institutions for trials and control -/
  | officialTrials
  /-- n.º 2 b): to service providers for processing and packaging -/
  | processing
  /-- n.º 3: to farmer-multipliers for industrial potatoes or seed-potato production -/
  | multiplier
  deriving DecidableEq, Repr

/-- Source: DL 14/2016 [decreto] art. 30 n.º 2 e n.º 3 (vigor 2020-09-30). Whether a supply is "comercialização": the exceptions for processing and multipliers apply only if the recipient acquires no rights (over the seed, and for multipliers also over the crop). -/
def isCommercialisation (s : Supply) (recipientAcquiresRights : Bool) : Bool :=
  match s with
  | .commercial => true
  | .officialTrials => false
  | .processing => recipientAcquiresRights
  | .multiplier => recipientAcquiresRights

/-- Source: DL 14/2016 [decreto] art. 30 n.º 1, n.º 10 e n.º 11 (vigor 2020-09-30). Marketing of seed potatoes is authorised only if the art. 12 n.º 1, art. 26, art. 27 and phytosanitary (art. 35) conditions hold; consumption potatoes and tubers rejected in re-sorting may never be marketed as seed. -/
def seedMarketingAuthorised (art12 art26 art27 phyto isConsumptionPotato rejectedInSorting : Bool) : Bool :=
  art12 && art26 && art27 && phyto && !isConsumptionPotato && !rejectedInSorting

/-- Source: DL 14/2016 [decreto] art. 30 n.º 5 (vigor 2020-09-30). Seed potatoes from the EU or third countries (art. 12 n.º 1 b) to d)) may be marketed only if they meet the annex IV n.º 3 D) size conditions and the annex V label rules. -/
def importedSeedMarketable (sizeOk labelsOk : Bool) : Bool := sizeOk && labelsOk

/-- Source: DL 14/2016 [decreto] art. 30 n.º 6 (vigor 2020-09-30). For seed imported under art. 12 n.º 1 c) or d), the six items of information (species, variety, category, country and control service, dispatch country, importer and quantity) are mandatory when more than 2 kg are marketed. -/
def importInfoRequired (importedUnder12cd : Bool) (quantityGrams : Nat) : Bool :=
  importedUnder12cd && decide (2000 < quantityGrams)

/-- Outcome for a lot of EU / third-country seed potatoes against the annex IV n.º 3 B) tolerances. -/
inductive LotOutcome where
  | withinTolerance
  /-- may be re-sorted, then must be re-inspected -/
  | resortAndReinspect
  | rejected
  deriving DecidableEq, Repr

/-- Source: DL 14/2016 [decreto] art. 30 n.º 7 e n.º 8 (vigor 2020-09-30). A lot exceeding the tolerances may be re-sorted (and must then be re-inspected) only if affected tubers are not more than 25 % by weight. -/
def toleranceOutcome (exceedsTolerance : Bool) (affectedWeight totalWeight : Nat) : LotOutcome :=
  if !exceedsTolerance then .withinTolerance
  else if 4 * affectedWeight ≤ totalWeight then .resortAndReinspect
  else .rejected

theorem resort_cliff :
    toleranceOutcome true 25 100 = .resortAndReinspect ∧ toleranceOutcome true 26 100 = .rejected := by decide

/-! ## Art. 34 — temporary experiments -/

/-- Source: DL 14/2016 [decreto] art. 34 n.º 1 (vigor 1900-01-01). An experiment in production and marketing of seed potatoes may be decided only for a duration not exceeding seven years (84 months). -/
def experimentDurationOk (months : Nat) : Bool := decide (months ≤ 84)

/-- Source: DL 14/2016 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Within an experiment DGAV may waive technical rules of the decree-law, but never phytosanitary ones. -/
def mayWaiveRule (inExperiment isPhytosanitary : Bool) : Bool := inExperiment && !isPhytosanitary

/-! ## Art. 42 — Autonomous Regions -/

inductive RevenueOwner where
  | autonomousRegion
  /-- not decided by this article -/
  | notSetHere
  deriving DecidableEq, Repr

/-- Source: DL 14/2016 [decreto] art. 42 n.º 3 e n.º 4 (vigor 2020-09-30). Coimas applied, and field-inspection and certification fees charged, in the Autonomous Regions are their own revenue. -/
def revenueOwner (inAutonomousRegion : Bool) : RevenueOwner :=
  if inAutonomousRegion then .autonomousRegion else .notSetHere

end Law.Acts.DL_14_2016.P007
