import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 229-B/2008, Regulamento anexo (agro-environmental supports: changes of production mode, native breeds,
# soil conservation): arts. 3, 4, 8, 12, 15, 16, 18, 18-B, 18-C, 18-F, 20, 22, 23, 24, 27, 29

## Articles formalized
3 (the definitions carrying a decidable test: x) breeding females, z) breeding males, o) biodiverse pasture),
4 (five-year commitment), 8 (eligibility for "Alteração de modos de produção agrícola"), 12 (amounts and limits),
15 (eligibility, native breeds), 16 (commitments, native breeds), 18 (amounts per CN), 18-B (eligibility, soil
conservation), 18-C (commitments, soil conservation), 18-F (breeders' associations' declarations), 20 (ranking and
decision), 22 (amendment of the application), 23 (extinction of commitments, force majeure), 24 (extension of the
commitment), 27 (cumulation of supports), 29 (transitional law for 2007 applications).

## Modelling choices and readings
* Units: areas in square metres (`Nat`, 1 ha = 10 000), livestock in thousandths of a CN (`Nat`, 2,000 CN = 2000),
  money in cents (`Nat`). A stocking of at most 2 CN/ha on a basis of `b` m² is `cn * 5 ≤ b` (exact).
  Totals per area are kept exact in cents·m²/ha (rate per ha times m²); percentages are applied by keeping the
  result scaled by 100 (`×100`), since the statute never says how to round.
* Stocking (art. 8 n.º 1 d), art. 15 n.º 1 b), art. 18-B a) — three identical texts): the basis is the agricultural
  and agro-forestry area (baldio included) when more than 50 % of it is in mountain zones or when it is at most 2 ha;
  otherwise the forage area. `stocking_small_unit_cliff` shows the 2 ha cliff.
* Art. 8 n.º 1 b)-c): "antes do início do compromisso" is strict (`<`) on dates.
* Art. 8 n.º 3 a): the self-consumption exemption needs area ≤ 10 % of the unit and ≤ 1 ha, and different crops;
  animals up to 2,000 CN not for sale. n.º 3 b) (OC technical judgment) is a `Bool` input.
* Art. 12 n.º 1: the table of anexo iii is "ver documento original"-type data not in this batch; the bracket rates are a
  parameter and the "aplicação sucessiva dos escalões" is marginal brackets (`tierTotal`, monotone for any table:
  `tierTotal_mono`). Order of operations: brackets → 20 % conversion bonus (n.º 4-5) → annual caps (n.º 12).
  `conversion_bonus_absorbed` shows that the bonus is lost whenever the base already reaches the cap.
* Art. 12 n.º 8-9: forage area paid up to 1 ha per eligible own CN (equines excluded); with at most 2,000 CN in total,
  annual forage crops may be paid by sown area (`forage_cliff`: 2,000 vs 2,001 CN).
* Art. 3 x) ii): the minimum age of a not-yet-bred female is 12 months for the groups of art. 16 n.º 3 a) and b) and
  6 months "para os suínos, no caso da alínea c)". Group c) is "o restante efectivo", which the text does not limit to
  pigs; for a non-pig of group c) no age is stated (`femaleMinAge` returns `none`). Anexo vi (the list of amounts per
  breed) is not in the DB, so it cannot be checked whether such animals are supported: note, not a finding.
* Art. 16 n.º 1 b), art. 18-C n.º 1 c): "nos termos do n.º 6 do artigo 22.º" points to a revoked paragraph; the duty to
  communicate stands on its own, so this changes no rule (note). Deadlines in "dias úteis" are counted with
  `Law.Prazos.addC` on the national calendar (`pt.biz`: weekdays that are not holidays), start day excluded.
* Art. 8 n.º 5: al. b) is "(Revogada.)" but its sub-items i)-vi) (minimum densities) remain in the DB text; the same
  table is now art. 9 n.º 7 (read from the DB), which art. 22 n.º 10 cites. The dangling sub-items are a DB/drafting
  artefact and are not encoded under art. 8; `minDensity` is sourced from art. 9 n.º 7.
* Art. 20 n.º 6: "são aprovados pedidos de apoio até que se atinja uma área ... de 60 000 ha": strict reading (a
  request is approved only if the total stays ≤ 60 000 ha) vs loose reading (approve while the total is still below);
  `soil_cap_readings_differ`.
* Art. 22 n.º 4: "não podem ultrapassar ... o dobro da área candidata até ao limite de 20 ha": reading A = increase
  ≤ 2 × candidate area and ≤ 20 ha; reading B = resulting area ≤ double (increase ≤ candidate area) and increase ≤ 20 ha;
  `increase_readings_differ`.
* Art. 22 n.º 10-13: proportional reduction/refunds use floor division (rounding unspecified). The 10 % threshold of
  n.º 13 is a cliff (`refund_cliff_10pct`): a design choice, not a finding.
* Art. 23 n.º 3: the list is open ("nomeadamente"); `otherForceMajeure` covers unlisted cases. Judgment terms
  ("parte significativa", "parte importante", "não imputável") are `Bool` inputs. n.º 4 states no consequence of late
  notification, so it is a separate predicate, not a condition of the release.
* Art. 27 n.º 2-3: cumulation with ITI supports pays 80 % of the sum (100 % for the Douro Vinhateiro ITI), but never
  less than the largest single support; `small_second_support_lost`: a second support of at most a quarter of the first
  adds nothing. n.º 5: 2.2.1 + 2.2.4 capped at 600 €/ha.
* Art. 4 with art. 24: commitments start on 1 October of the application year (art. 16 n.º 2, art. 18-C n.º 5) and last
  five years; `commitment_2008_ends_as_art24` checks this matches art. 24 n.º 2 a) (end 30 Sep 2013).
* Art. 24 and art. 29 are spent in practice (2007/2013-2014 applications) but state decidable rules; formalized.

## Findings
None claimed.

## Left out
Definitions of art. 3 without a decidable test (a)-n), p)-v)); the anexo iii / anexo vi / anexo xiii tables (not in the
DB text); obligations that turn on judgment or on other normative acts (art. 16 n.º 1 a) ii), v)-vii); art. 18-C n.º 2),
which are `Bool` inputs; revoked paragraphs.
-/

namespace Law.Acts.Portaria_229_B_2008.P007

open Law Law.Prazos

/-- Area in square metres (1 ha = 10 000 m²). -/
abbrev M2 := Nat
/-- Livestock in thousandths of a CN (cabeça normal). -/
abbrev MilliCN := Nat

def ha : Nat := 10000

/-! ## Art. 3 — definitions with a decidable test -/

/-- Livestock groups of art. 16 n.º 3: a) bovines and equines, b) sheep and goats, c) the rest. -/
inductive Group | bovEq | ovCap | rest
  deriving DecidableEq, Repr

/-- Source: Portaria 229-B/2008 [anexo] art. 16 n.º 3 (vigor 2013-02-05). Commitment period, each year, in which the
initially declared CN must be kept: (start month, start day, end month, end day). -/
def keepPeriod : Group → Nat × Nat × Nat × Nat
  | .bovEq => (2, 1, 8, 1)
  | .ovCap => (5, 1, 8, 9)
  | .rest  => (1, 1, 6, 30)

def inKeepPeriod (g : Group) (t : Date) : Bool :=
  let (m1, d1, m2, d2) := keepPeriod g
  decide (m1 * 100 + d1 ≤ t.m * 100 + t.d ∧ t.m * 100 + t.d ≤ m2 * 100 + d2)

/-- Source: Portaria 229-B/2008 [anexo] art. 16 n.º 3 (vigor 2013-02-05). The beneficiary keeps, during the period,
at least the number of CN initially declared (`minHeld` = the least CN held on any day of the period). -/
def keepsDeclaredCN (declared minHeld : MilliCN) : Prop := declared ≤ minHeld

/-- Minimum age in months, at the start of the art. 16 n.º 3 period, of a registered female that has not yet bred;
`none` = no age stated by the text. -/
def femaleMinAge (g : Group) (isPig : Bool) : Option Nat :=
  match g with
  | .bovEq | .ovCap => some 12
  | .rest => if isPig then some 6 else none

structure Female where
  group : Group
  isPig : Bool
  inAdultBookOnJune1 : Bool
  hasBred : Bool
  lastOffspringRegistered : Bool
  ageMonthsAtPeriodStart : Nat

/-- Source: Portaria 229-B/2008 [anexo] art. 3 x) (vigor 2013-02-05). «Fêmeas reprodutoras exploradas em linha pura»:
i) in the Adult Book on 1 June and last offspring registered, or ii) not yet bred, in the Adult Book and old enough
(12 months for groups a), b); 6 months for pigs in group c)). -/
def pureBredFemale (f : Female) : Bool :=
  (f.inAdultBookOnJune1 && f.hasBred && f.lastOffspringRegistered) ||
  (f.inAdultBookOnJune1 && !f.hasBred &&
    match femaleMinAge f.group f.isPig with
    | some a => decide (a ≤ f.ageMonthsAtPeriodStart)
    | none => false)

/-- Source: Portaria 229-B/2008 [anexo] art. 3 z) (vigor 2013-02-05). «Machos reprodutores»: in the Adult Book on
1 June, approved by the herd book, and more than 16 months old. -/
def breedingMale (inAdultBookOnJune1 approved : Bool) (ageMonths : Nat) : Bool :=
  inAdultBookOnJune1 && approved && decide (16 < ageMonths)

/-- A not-yet-bred female of group c) that is not a pig never qualifies under x) ii), whatever her age. -/
theorem nonPig_rest_unbred_never_qualifies (f : Female) (hg : f.group = .rest) (hp : f.isPig = false)
    (hb : f.hasBred = false) : pureBredFemale f = false := by
  simp [pureBredFemale, femaleMinAge, hg, hp, hb]

/-- Source: Portaria 229-B/2008 [anexo] art. 3 o) (vigor 2013-02-05). «Pastagem biodiversa»: permanent pasture,
homogeneously at least 30 % legumes (milli-percent) and at least six species or varieties, in spring. -/
def biodiversePasture (permanent homogeneous : Bool) (legumeShare : Rate) (species : Nat) : Bool :=
  permanent && homogeneous && decide (30000 ≤ legumeShare) && decide (6 ≤ species)

/-! ## Art. 4 with art. 24 — duration of commitments -/

/-- Source: Portaria 229-B/2008 [anexo] art. 4 (vigor 1900-01-01). Commitments last five years (plus one if extended
under art. 24); they start on 1 October of the application year (art. 16 n.º 2, art. 18-C n.º 5), so they end on
30 September of year `y + 5` (or `y + 6`). -/
def commitmentEnd (applicationYear : Nat) (extended : Bool) : Date :=
  ⟨applicationYear + 5 + (if extended then 1 else 0), 9, 30⟩

/-- Source: Portaria 229-B/2008 [anexo] art. 24 n.º 1-3 (vigor 2014-01-30). Extension by one year: 2007 applicants,
at the fifth payment request; or, in the 2014 single application, those whose commitments ended on 30 Sep 2013 and
who kept them from 1 Oct 2013, subject to the PRODER manager's decision. -/
def extensionAllowed (appliedIn2007 atFifthPaymentRequest : Bool)
    (in2014Request : Bool) (ended : Date) (keptSince : Option Date) (managerApproves : Bool) : Bool :=
  (appliedIn2007 && atFifthPaymentRequest) ||
  (in2014Request && decide (ended = ⟨2013, 9, 30⟩) &&
    (match keptSince with | some d => decide (d ≤ ⟨2013, 10, 1⟩) | none => false) && managerApproves)

theorem commitment_2008_ends_as_art24 : commitmentEnd 2008 false = ⟨2013, 9, 30⟩ := rfl

/-! ## Stocking (arts. 8, 15, 18-B) -/

structure Holding where
  agriArea : M2      -- agricultural and agro-forestry area, baldio included
  mountainArea : M2  -- part of it in mountain zones
  forageArea : M2
  grazingCN : MilliCN

/-- Source: Portaria 229-B/2008 [anexo] art. 8 n.º 1 d) (vigor 2013-02-05). Stocking of grazing animals ≤ 2,000 CN/ha:
on the agricultural and agro-forestry area if more than 50 % is in mountain zones or the unit has at most 2 ha;
otherwise on the forage area. (Same text in art. 15 n.º 1 b) and art. 18-B a).) -/
def stockingOk (u : Holding) : Bool :=
  let basis := if u.mountainArea * 2 > u.agriArea || u.agriArea ≤ 2 * ha then u.agriArea else u.forageArea
  decide (u.grazingCN * 5 ≤ basis)

/-- The 2 ha cliff: a 2 ha unit with no forage area may carry 4 CN; one square metre more and it may carry none. -/
theorem stocking_small_unit_cliff :
    stockingOk ⟨20000, 0, 0, 4000⟩ = true ∧ stockingOk ⟨20001, 0, 0, 1⟩ = false := by decide

/-! ## Art. 8 — eligibility, "Alteração de modos de produção agrícola" -/

structure Applicant8 where
  wholeUnitSubmitted : Bool        -- n.º 1 a), with the scope of n.º 2
  commitmentStart : Date
  gppNotification : Option Date    -- n.º 1 b)
  ocContract : Option Date         -- n.º 1 c)
  unit : Holding
  usesBaldio : Bool
  baldioDeclaration : Bool         -- n.º 1 e)

def before (o : Option Date) (t : Date) : Bool :=
  match o with | some d => decide (d < t) | none => false

/-- Source: Portaria 229-B/2008 [anexo] art. 8 n.º 1 (vigor 2013-02-05). Eligibility conditions a)-e). -/
def eligible8 (a : Applicant8) : Bool :=
  a.wholeUnitSubmitted && before a.gppNotification a.commitmentStart && before a.ocContract a.commitmentStart &&
  stockingOk a.unit && (!a.usesBaldio || a.baldioDeclaration)

/-- Source: Portaria 229-B/2008 [anexo] art. 8 n.º 3 a) (vigor 2013-02-05). Self-consumption area exempt from the
production mode: ≤ 10 % of the unit and ≤ 1 ha, with crops different from the rest of the unit. -/
def selfConsumptionAreaExempt (area unitArea : M2) (differentCrops : Bool) : Bool :=
  decide (area * 10 ≤ unitArea) && decide (area ≤ ha) && differentCrops

/-- Source: Portaria 229-B/2008 [anexo] art. 8 n.º 3 a) (vigor 2013-02-05). Self-consumption animals exempt: up to
2,000 CN, not for sale. -/
def selfConsumptionAnimalsExempt (cn : MilliCN) (forSale : Bool) : Bool := decide (cn ≤ 2000) && !forSale

/-- From 10 ha upward the 1 ha ceiling, not the 10 % share, is the binding limit. -/
theorem selfConsumption_1ha_binds (unitArea area : Nat) (h : 100000 ≤ unitArea) :
    selfConsumptionAreaExempt area unitArea true = decide (area ≤ ha) := by
  unfold selfConsumptionAreaExempt ha
  by_cases h1 : area ≤ 10000
  · have : area * 10 ≤ unitArea := by omega
    simp [h1, this]
  · simp [h1]

/-- Source: Portaria 229-B/2008 [anexo] art. 8 n.º 4-5 a) (vigor 2013-02-05). A candidate surface: for temporary
crops the whole area of the same crop must be applied; production destined directly or indirectly to human
consumption. -/
def candidateSurfaceOk (temporary : Bool) (applied cropArea : M2) (humanConsumption : Bool) : Bool :=
  (!temporary || decide (applied = cropArea)) && decide (applied ≤ cropArea) && humanConsumption

/-! ## Art. 12 — amounts and limits -/

/-- A bracket: cumulative upper bound in m² (`none` = unbounded) and rate in cents per ha. -/
abbrev Tier := Option Nat × Nat

/-- Successive brackets from `lo`; result in cents·m²/ha (divide by 10 000 for cents). -/
def tierTotal : List Tier → Nat → M2 → Nat
  | [], _, _ => 0
  | (none, r) :: _, lo, a => r * (a - lo)
  | (some up, r) :: t, lo, a => r * (min a up - lo) + tierTotal t up a

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 1 (vigor 2010-08-28). Amount per ha from the anexo iii table
(a parameter: the table is not in this batch), totals by successive application of the brackets. -/
def baseAmount (table : List Tier) (area : M2) : Nat := tierTotal table 0 area

theorem tierTotal_mono (ts : List Tier) (lo : Nat) {a b : Nat} (h : a ≤ b) :
    tierTotal ts lo a ≤ tierTotal ts lo b := by
  induction ts generalizing lo with
  | nil => simp [tierTotal]
  | cons t ts ih =>
    obtain ⟨up, r⟩ := t
    cases up with
    | none => simp only [tierTotal]; exact Nat.mul_le_mul_left _ (by omega)
    | some u =>
      simp only [tierTotal]
      have := ih u
      have : r * (min a u - lo) ≤ r * (min b u - lo) := Nat.mul_le_mul_left _ (by omega)
      omega

inductive Crop | permanent | temporary | permanentPasture
  deriving DecidableEq, Repr

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 12 (vigor 2010-08-28). Annual caps, cents per ha. -/
def cap12 : Crop → Nat
  | .permanent => 90000
  | .temporary => 60000
  | .permanentPasture => 45000

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 4-5 (vigor 2010-08-28). +20 % during conversion to organic
production, for at most three years, only for those never supported before for conversion. Factor in percent. -/
def conversionFactor (inConversion neverConversionAid : Bool) (conversionYear : Nat) : Nat :=
  if inConversion && neverConversionAid && 1 ≤ conversionYear && conversionYear ≤ 3 then 120 else 100

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 4, 11, 12 (vigor 2010-08-28). Payment in cents·m²/ha ×100:
nil for GMO areas; bonus, then cap per ha times area. -/
def payment12 (table : List Tier) (c : Crop) (area : M2) (gmo : Bool) (factor : Nat) : Nat :=
  if gmo then 0 else min (baseAmount table area * factor) (cap12 c * area * 100)

theorem conversion_bonus_absorbed (table : List Tier) (c : Crop) (area : M2)
    (h : cap12 c * area ≤ baseAmount table area) :
    payment12 table c area false 120 = payment12 table c area false 100 := by
  simp only [payment12, if_neg (by decide : ¬ (false = true))]
  have h1 : cap12 c * area * 100 ≤ baseAmount table area * 120 := by
    have := Nat.mul_le_mul_right 100 h; omega
  have h2 : cap12 c * area * 100 ≤ baseAmount table area * 100 := Nat.mul_le_mul_right 100 h
  rw [Nat.min_eq_right h1, Nat.min_eq_right h2]

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 8-9 (vigor 2010-08-28). Paid forage area: up to 1 ha per eligible
own CN (equines excluded); with no livestock or at most 2,000 CN in total, annual forage crops may be paid by sown
area. -/
def paidForageArea (forage : M2) (ownEligibleCN totalCN : MilliCN) (annualForageSown : Option M2) : M2 :=
  match annualForageSown with
  | some s => if totalCN ≤ 2000 then s else min forage (ownEligibleCN * 10)
  | none => min forage (ownEligibleCN * 10)

theorem forage_cliff :
    paidForageArea (50 * ha) 2000 2000 (some (50 * ha)) = 50 * ha ∧
    paidForageArea (50 * ha) 2001 2001 (some (50 * ha)) = 20010 := by decide

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 10 (vigor 2010-08-28). Unwooded agro-forestry forage areas for small
ruminants: paid up to 1 ha per CN of own small ruminants. -/
def paidSmallRuminantArea (area : M2) (smallRuminantCN : MilliCN) : M2 := min area (smallRuminantCN * 10)

/-- Source: Portaria 229-B/2008 [anexo] art. 12 n.º 6-7, 13 (vigor 2010-08-28). Paid area of temporary crops (×100):
the sown area; with the no-chemical-weeding commitment on ≥ 5 % of the parcel, plus the unsown area up to 5 % of
the sown area. -/
def paidTemporaryArea100 (sown unsown : M2) (noWeedingCommitment : Bool) : Nat :=
  if noWeedingCommitment then sown * 100 + min (unsown * 100) (sown * 5) else sown * 100

/-! ## Arts. 15, 16, 18 — native breeds -/

/-- Source: Portaria 229-B/2008 [anexo] art. 15 n.º 1 (vigor 2010-08-28). Holds pure-bred breeding females or
breeding males registered in the herd book of threatened native breeds, and meets the stocking limit. -/
def eligible15 (hasRegisteredBreeders : Bool) (u : Holding) : Bool := hasRegisteredBreeders && stockingOk u

/-- Source: Portaria 229-B/2008 [anexo] art. 16 n.º 1 b) (vigor 2013-02-05). A reduction of supported animals must
be communicated to IFAP unless they are replaced within 30 dias úteis (days as `Date.toDays`). -/
def mustCommunicateReduction (reductionDay : Nat) (replacedOn : Option Nat) : Bool :=
  match replacedOn with
  | some d => !decide (d ≤ addC pt.biz reductionDay 30)
  | none => true

/-- Source: Portaria 229-B/2008 [anexo] art. 16 n.º 2 (vigor 2013-02-05). Obligations of n.º 1 apply from 1 October
of the application year. -/
def obligationsFrom16 (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- Source: Portaria 229-B/2008 [anexo] art. 18 n.º 1-2 (vigor 1900-01-01). Annual amount per CN (anexo vi: parameter),
doubled for a bovine or equine female at the registration of her first offspring when that breeding herd of the
unit is below 10,000 CN. -/
def amountPerCN18 (base : Nat) (bovineOrEquine firstOffspringRegistered : Bool) (herdCN : MilliCN) : Nat :=
  if bovineOrEquine && firstOffspringRegistered && herdCN < 10000 then 2 * base else base

theorem doubling_cliff (b : Nat) :
    amountPerCN18 b true true 9999 = 2 * amountPerCN18 b true true 10000 := by
  simp [amountPerCN18]

/-! ## Arts. 18-B, 18-C — soil conservation -/

/-- Source: Portaria 229-B/2008 [anexo] art. 18-B (vigor 2010-08-28). Stocking limit, an area of temporary crops in
rotation, and at least 20 % of the rotation area sown every year. -/
def eligible18B (u : Holding) (rotationArea sownArea : M2) : Bool :=
  stockingOk u && decide (0 < rotationArea) && decide (rotationArea ≤ sownArea * 5)

inductive Technique
  | subsoiler          -- a) subsolador, chisel, escarificador
  | minTillageOrDisc   -- b)
  | minTillageCrops    -- c) girassol, cártamo, hortícolas, horto-industriais, algodão, beterraba
  | other              -- d)
  deriving DecidableEq, Repr

/-- Source: Portaria 229-B/2008 [anexo] art. 18-C n.º 3 (vigor 2013-02-05). When an exception technique is permitted:
a) only in the first sowing year after the start, for compaction; b) when adequate / to incorporate organic
amendments; c) on the listed crops; d) no viable alternative and favourable DRA opinion. -/
def techniquePermitted (t : Technique) (sowingYear : Nat) (compaction adequate listedCrop noAlternative draOpinion : Bool) :
    Bool :=
  match t with
  | .subsoiler => decide (sowingYear = 1) && compaction
  | .minTillageOrDisc => adequate
  | .minTillageCrops => listedCrop
  | .other => noAlternative && draOpinion

/-- Outcome of a year for the soil-conservation commitment. -/
inductive YearOutcome | paid | keptUnpaid | breach
  deriving DecidableEq, Repr

/-- Source: Portaria 229-B/2008 [anexo] art. 18-C n.º 1 b), 3 (vigor 2013-02-05). Direct sowing / row tillage
throughout: paid; a permitted exception technique: commitment kept but no payment that year; any other tillage:
breach. -/
def yearOutcome (used : Option (Technique × Bool)) : YearOutcome :=
  match used with
  | none => .paid
  | some (_, true) => .keptUnpaid
  | some (_, false) => .breach

/-- Source: Portaria 229-B/2008 [anexo] art. 18-C n.º 4 (vigor 2013-02-05). Exception techniques must be communicated
to IFAP within 10 dias úteis after use. -/
def techniqueNoticeInTime (usedOn noticeOn : Nat) : Bool := decide (noticeOn ≤ addC pt.biz usedOn 10)

/-- Source: Portaria 229-B/2008 [anexo] art. 18-C n.º 5 (vigor 2013-02-05). Obligations of n.º 1 apply from 1 October
of the application year. -/
def obligationsFrom18C (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-! ## Art. 18-F — breeders' declarations -/

/-- Source: Portaria 229-B/2008 [anexo] art. 18-F n.º 1-2, 4 (vigor 2013-02-05). The herd-book bodies send the
declaration (animals in the Adult Book on 1 June) to DGAV by 15 July; DGAV sends the validated data to IFAP by
15 September (same year). -/
def declarationsOnTime (year : Nat) (toDGAV toIFAP : Date) : Bool :=
  decide (toDGAV ≤ ⟨year, 7, 15⟩) && decide (toIFAP ≤ ⟨year, 9, 15⟩)

/-! ## Art. 20 — ranking and decision -/

inductive BreedStatus | rareCritical | veryThreatened | threatened | atRisk
  deriving DecidableEq, Repr

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 1 a) (vigor 2010-08-28). Priority, native-breed action. -/
def prioBreeds : BreedStatus → Nat
  | .rareCritical => 1 | .veryThreatened => 2 | .threatened => 3 | .atRisk => 4

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 1 b) (vigor 2010-08-28). Priority, change of production mode:
> 50 % of candidate area in ITI/Natura 2000; > 50 % in vulnerable zone; new request after area increase
(art. 22 n.º 9); others. -/
def prioModes (candidate itiNatura vulnerable : M2) (newAfterIncrease : Bool) : Nat :=
  if itiNatura * 2 > candidate then 1
  else if vulnerable * 2 > candidate then 2
  else if newAfterIncrease then 3 else 4

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 1 c) (vigor 2010-08-28). Priority, soil conservation: additional
contract to the change-of-production-mode action first. -/
def prioSoil (alsoModes : Bool) : Nat := if alsoModes then 1 else 2

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 2 (vigor 2010-08-28). Within the action, priority first, then
decreasing area (ha) or animals (CN). -/
def ranksBefore (p q : Nat × Nat) : Bool := p.1 < q.1 || (p.1 == q.1 && p.2 > q.2)

theorem priority_dominates_size (p1 s1 p2 s2 : Nat) (h : p1 < p2) : ranksBefore (p1, s1) (p2, s2) = true := by
  simp [ranksBefore, h]

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 4, 7 (vigor 2010-08-28). Decision communicated by 15 September of
the application year; approval conditional on the copy of the OC contract at the acceptance. -/
def decisionOk (applicationYear : Nat) (communicated : Date) (ocContractCopy : Bool) : Bool :=
  decide (communicated ≤ ⟨applicationYear, 9, 15⟩) && ocContractCopy

/-- Source: Portaria 229-B/2008 [anexo] art. 20 n.º 6 (vigor 2010-08-28). Soil conservation: requests approved until
the rotation area under commitment reaches 60 000 ha (strict reading: the total stays within the cap). -/
def soilApprovableStrict (approvedSoFar request : M2) : Bool := decide (approvedSoFar + request ≤ 60000 * ha)
def soilApprovableLoose (approvedSoFar _request : M2) : Bool := decide (approvedSoFar < 60000 * ha)

theorem soil_cap_readings_differ :
    soilApprovableLoose (59999 * ha) (10 * ha) = true ∧ soilApprovableStrict (59999 * ha) (10 * ha) = false := by
  decide

/-! ## Art. 22 — amendment of the application -/

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 3 a) (vigor 2013-04-02). Transition from integrated to organic
production without refund: art. 8 n.º 1 b)-c) met on a date before 31 March of the commitment year concerned. -/
def transitionToOrganicOk (year : Nat) (conditionsMetOn : Option Date) : Bool := before conditionsMetOn ⟨year, 3, 31⟩

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 4 (vigor 2013-04-02). Area increase by amendment, reading A:
increase ≤ twice the candidate area and ≤ 20 ha (per action, per production mode for action 2.2.1). -/
def increaseAllowedA (candidate increase : M2) : Bool := decide (increase ≤ 2 * candidate) && decide (increase ≤ 20 * ha)
/-- Reading B: the resulting area at most double (increase ≤ candidate area) and the increase ≤ 20 ha. -/
def increaseAllowedB (candidate increase : M2) : Bool := decide (increase ≤ candidate) && decide (increase ≤ 20 * ha)

theorem increase_readings_differ :
    increaseAllowedA (10 * ha) (15 * ha) = true ∧ increaseAllowedB (10 * ha) (15 * ha) = false := by decide

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 9 (vigor 2013-04-02). Beyond the n.º 4 limit, a new application
for the whole unit: if admitted, a new five-year period starts and the old commitments are extinguished. -/
def increaseRoute (candidate increase : M2) : String :=
  if increaseAllowedA candidate increase then "amendment, same period" else "new application, new 5-year period"

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 5 (vigor 2013-04-02). Exceptional amendment without refund
(land consolidation/expropriation, catastrophe, destruction of buildings, epizootic, theft or natural causes) up to
10 dias úteis after the event. -/
def exceptionalAmendmentOk (eventCase : Bool) (eventDay requestDay : Nat) : Bool :=
  eventCase && decide (requestDay ≤ addC pt.biz eventDay 10)

/-- Source: Portaria 229-B/2008 [anexo] art. 9 n.º 7 (vigor 2013-02-05). Minimum densities per parcel of permanent crops
(plants per ha), cited by art. 22 n.º 10. -/
inductive PermCrop | pomeCitrusStone | smallFruits | kiwi | otherFresh | nutsOlive | vine | vineReduced
  deriving DecidableEq, Repr

def minDensity : PermCrop → Nat
  | .pomeCitrusStone => 200 | .smallFruits => 1000 | .kiwi => 400 | .otherFresh => 80
  | .nutsOlive => 60 | .vine => 2000 | .vineReduced => 1000

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 10 (vigor 2013-04-02). Below the minimum density, the support on
the parcel is reduced by the ratio observed / minimum density. -/
def densityReduced (amount observed : Nat) (c : PermCrop) : Nat :=
  if minDensity c ≤ observed then amount else amount * observed / minDensity c

theorem densityReduced_le (amount observed : Nat) (c : PermCrop) : densityReduced amount observed c ≤ amount := by
  unfold densityReduced
  split
  · exact Nat.le_refl _
  · rename_i h
    have hpos : 0 < minDensity c := by cases c <;> decide
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm (minDensity c)]; exact Nat.mul_le_mul_left amount (by omega : observed ≤ minDensity c)

structure Reduction where
  received : Nat        -- supports received, cents
  committed : Nat       -- committed area (m²) or livestock (milli-CN)
  reduced : Nat         -- reduction, same unit
  seareiro : Bool
  seareiroKeeps1ha : Bool
  transfer44n1 : Bool   -- cedência under art. 44 n.º 1 Reg. 1974/2006
  takenOver : Bool      -- commitment taken over by the transferee
  case44n2b : Bool      -- art. 44 n.º 2 b) Reg. 1974/2006

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 8, 11-13 (vigor 2013-04-02). Refund on a reduction declared at
the annual payment request: proportional; full on a transfer under art. 44 n.º 1; none for a reduction ≤ 10 %, a
take-over, the art. 44 n.º 2 b) case, or a seareiro keeping at least 1 ha. -/
def refund (r : Reduction) : Nat :=
  if r.transfer44n1 then r.received
  else if r.reduced * 10 ≤ r.committed || r.takenOver || r.case44n2b || (r.seareiro && r.seareiroKeeps1ha) then 0
  else r.received * r.reduced / r.committed

theorem refund_cliff_10pct :
    refund ⟨100000, 1000, 100, false, false, false, false, false⟩ = 0 ∧
    refund ⟨100000, 1000, 101, false, false, false, false, false⟩ = 10100 := by decide

/-- Source: Portaria 229-B/2008 [anexo] art. 22 n.º 2 (vigor 2013-04-02). Change from biodiverse to ordinary
permanent pasture: refund of the difference of the two supports for the years paid as biodiverse. -/
def biodiverseRefund (biodiverseAmount ordinaryAmount yearsPaidBiodiverse : Nat) : Nat :=
  (biodiverseAmount - ordinaryAmount) * yearsPaidBiodiverse

/-! ## Art. 23 — extinction of commitments, force majeure -/

structure ForceMajeure where
  death : Bool
  incapacityMonths : Nat
  familyMemberDeathOrIncapacityMonths : Option Nat  -- `some 0` = death; `some m` = incapacity of m months
  familyConditions : Bool    -- cohabiting, significant work, family farm
  expropriationImportantUnforeseen : Bool
  catastropheSignificant : Bool
  buildingsDestroyedNotImputable : Bool
  epizooticNotNegligent : Bool
  theftOrNaturalNoReplacement : Bool
  otherForceMajeure : Bool

/-- Source: Portaria 229-B/2008 [anexo] art. 23 n.º 3 (vigor 2009-04-24). Force majeure releasing the beneficiary
without refund (open list). -/
def forceMajeure (f : ForceMajeure) : Bool :=
  f.death || decide (3 < f.incapacityMonths) ||
  (f.familyConditions && match f.familyMemberDeathOrIncapacityMonths with
    | some 0 => true | some m => decide (3 < m) | none => false) ||
  f.expropriationImportantUnforeseen || f.catastropheSignificant || f.buildingsDestroyedNotImputable ||
  f.epizooticNotNegligent || f.theftOrNaturalNoReplacement || f.otherForceMajeure

/-- Source: Portaria 229-B/2008 [anexo] art. 23 n.º 1-2 (vigor 2009-04-24). Extinction without refund: consolidation of
the whole unit when amendment under art. 22 n.º 5 a) is impossible; refusal of the adaptation to new mandatory
rules (no refund for the period complied with); force majeure. -/
def extinguishedWithoutRefund (consolidation amendmentPossible refusesAdaptation : Bool) (f : ForceMajeure) : Bool :=
  (consolidation && !amendmentPossible) || refusesAdaptation || forceMajeure f

/-- Source: Portaria 229-B/2008 [anexo] art. 23 n.º 4 (vigor 2009-04-24). Written notice to IFAP within 10 dias úteis
of the event, unless the delay is justified and accepted by IFAP. -/
def forceMajeureNoticeOk (eventDay noticeDay : Nat) (justifiedAccepted : Bool) : Bool :=
  decide (noticeDay ≤ addC pt.biz eventDay 10) || justifiedAccepted

/-- Source: Portaria 229-B/2008 [anexo] art. 23 n.º 5 (vigor 2009-04-24). Full payment of the year of the event if
a payment request was filed. -/
def paymentInForceMajeureYear (full : Nat) (paymentRequested : Bool) : Nat := if paymentRequested then full else 0

theorem incapacity_three_months_not_enough (f : ForceMajeure)
    (h : f = { death := false, incapacityMonths := 3, familyMemberDeathOrIncapacityMonths := none,
               familyConditions := false, expropriationImportantUnforeseen := false, catastropheSignificant := false,
               buildingsDestroyedNotImputable := false, epizooticNotNegligent := false,
               theftOrNaturalNoReplacement := false, otherForceMajeure := false }) :
    forceMajeure f = false := by subst h; decide

/-! ## Art. 27 — cumulation -/

/-- Source: Portaria 229-B/2008 [anexo] art. 27 n.º 4 (vigor 2009-04-24). Annual caps on cumulations, cents per ha. -/
def cap27 : Crop → Nat
  | .permanent => 90000
  | .temporary => 60000
  | .permanentPasture => 45000

/-- Source: Portaria 229-B/2008 [anexo] art. 27 n.º 2-3 (vigor 2009-04-24). Cumulation with ITI supports (per ha,
cents ×100): 80 % of the sum (100 % for the Douro Vinhateiro ITI), but at least the largest single support. -/
def cumulated100 (amounts : List Nat) (douro : Bool) : Nat :=
  let s := amounts.foldl (· + ·) 0
  max (if douro then s * 100 else s * 80) (amounts.foldl max 0 * 100)

/-- Source: Portaria 229-B/2008 [anexo] art. 27 n.º 1, 4 (vigor 2009-04-24). Payable cumulation per ha (×100), capped;
action 2.2.4 is not cumulable with an ITI support for the same techniques. -/
def cumulationPayable100 (amounts : List Nat) (douro : Bool) (c : Crop) (soilWithSameItiTechnique : Bool) :
    Option Nat :=
  if soilWithSameItiTechnique then none else some (min (cumulated100 amounts douro) (cap27 c * 100))

theorem small_second_support_lost (a b : Nat) (h : 4 * b ≤ a) : cumulated100 [a, b] false = cumulated100 [a] false := by
  simp only [cumulated100, List.foldl, Bool.false_eq_true, if_false]
  have : (0 + a + b) * 80 ≤ max (max 0 a) b * 100 := by
    have : max (max 0 a) b = a := by omega
    rw [this]; omega
  have h2 : (0 + a) * 80 ≤ max 0 a * 100 := by omega
  rw [Nat.max_eq_right this, Nat.max_eq_right h2]
  congr 1; omega

theorem cap27_eq_cap12 : cap27 = cap12 := by funext c; cases c <;> rfl

/-- Source: Portaria 229-B/2008 [anexo] art. 27 n.º 5 (vigor 2009-04-24). Change of production mode + soil
conservation: cumulable up to 600 €/ha. -/
def modesPlusSoil (modes soil : Nat) : Nat := min (modes + soil) 60000

/-! ## Art. 29 — transitional law (2007 applications) -/

/-- Source: Portaria 229-B/2008 [anexo] art. 29 n.º 1 a) (vigor 1900-01-01). For 2007 applications the OC contract may
have been signed until 30 November 2007. -/
def ocContractOk2007 (signed : Date) : Bool := decide (signed ≤ ⟨2007, 11, 30⟩)

/-- Source: Portaria 229-B/2008 [anexo] art. 29 n.º 1 b) (vigor 1900-01-01). Old field-book models usable until 30
days after publication of the new model (days as `Date.toDays`). -/
def oldFieldBookOk (newModelPublished useDay : Nat) : Bool := decide (useDay ≤ newModelPublished + 30)

/-- Source: Portaria 229-B/2008 [anexo] art. 29 n.º 2 (vigor 1900-01-01). 2007 applicants may withdraw within 10 dias
úteis of the publication of the Regulation (DR of 2008-03-06). -/
def withdrawal2007Ok (withdrawDay : Nat) : Bool :=
  decide (withdrawDay ≤ addC pt.biz (Date.toDays ⟨2008, 3, 6⟩) 10)

end Law.Acts.Portaria_229_B_2008.P007
