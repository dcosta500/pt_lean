import Law.Common
import Law.Coimas.Frames

/-!
# DL 194/2015 (consolidated annex: SCE / REH / RECS, energy performance of buildings), batch 013

The DB key `DL 194/2015 [anexo]` holds the republished regime of the energy certification system (SCE),
the residential regulation (REH) and the commerce-and-services regulation (RECS).

## Articles formalized
* [anexo] art. 2 (definitions with numbers): a) AQS above 45 ºC; b) relevant class change, deviation above 5 %;
  i) pitched roof, slope ≥ 8 %; ff)/kk) GES/PES, 1000 m² or 500 m² for listed kinds, net of complementary spaces;
  gg) grande intervenção, 25 % tests; fff) single thermal zone for PES up to 250 m².
* art. 3 (positive scope): n.º 1 new / grande intervenção; n.º 2 unconstituted fractions covered only once leased;
  n.º 3 existing CS buildings (a) area thresholds, (b) public buildings 500 m², 250 m² from 2015-07-01);
  n.º 4 sale, dação or lease after entry into force, with the exceptions of a) to c).
* art. 4 (exclusions a) to g), j)), incl. the 2 h/day and 0,025 persons/m² test and the 50 m² single-family rule.
* art. 7 (certification by reference to another building / fraction, incl. the "mais de 30 anos" ARU route).
* art. 8 n.º 1 (posting duty, 500 m² / 250 m² from 2015-07-01).
* art. 9 (ADENE recommendations: boilers above 20 kW, air conditioning above 12 kW).
* art. 15 n.os 2, 3, 4, 7, 8 (validity 10 / 10 / 8 years, one-year exceptions, PRE portaria parameter,
  substitution conditions, invalidity grounds).
* art. 20 (coima frames 250 € – 3 740 € / 2 500 € – 44 890 €, negligence halves, attempt specially attenuated).
* art. 21 (instructing body per alínea; 60 % / 40 % distribution).
* art. 26 (new residential: Nic ≤ Ni, Nvc ≤ Nv, envelope limits, minimum air change; < 50 m² exemption).
* art. 27 (new residential: solar thermal obligation with the 50 % roof-area reduction, renewable alternative,
  Ntc ≤ Nt with < 50 m² exemption).
* art. 28 (grande intervenção: Nic/Ni and Nvc/Nv ratio caps, envelope limits for any intervention, air change,
  alternative solutions route, < 50 m² autonomous single-family exemption).
* art. 29 (grande intervenção: solar thermal obligation, Ntc/Nt cap except under n.º 5, n.º 5 route).
* art. 39 (new CS: IEEpr ≤ IEEref, first evaluation by the end of the third year, GES every 8 years, public
  non-GES every 10 years, exemptions of n.º 6, 8-year record keeping).

Triaged: art. 1 (decreto, object of the amending act: reference-only).

## Modelling choices and readings
* Areas are `Area` = hundredths of m² (1 m² = 100). Money is `Cents`, percentages `Rate` (milli-percent).
* All values fixed by portaria (Ni, Nv, Nt, ratio caps, U-values, solar factors, minimum air change, IEEref,
  standard collector, PRE validity, construction cost per m²) are parameters.
* Judgments ("necessidades reduzidas", "presença humana não seja significativa" beyond the numeric test,
  similarity under art. 7 n.º 8, "justificação fundamentada", inviability) are `Bool` inputs.
* Year and month periods are computed by adding to the month/year field (`addMonths`) and comparing with
  `Date`'s lexicographic key; an overflowing day (31 Feb.) still orders correctly, so no clamping is needed.
* Art. 3 n.º 4 "posterior à entrada em vigor do presente diploma": the entry-into-force date is a parameter
  (it is not in the batch text).
* Art. 2 gg) (ii) "o custo da parte ampliada exceda em 25 % o valor do edifício existente": reading A (adopted)
  is cost > 25 % of the value; reading B is cost > 125 % of the value. B implies A, and they differ
  (`gg_ii_readings_differ`).
* Art. 27 n.º 2 b) / art. 29 n.º 2 b): the justified reduction lowers the required collector area to the
  smaller of the standard area and 50 % of the well-exposed roof area (`requiredCollectorArea`).
* Art. 28 n.º 5 and art. 29 n.º 5: the trigger is inviability (technical/functional/economic) recognised by
  the managing entity OR recognised architectural value ("e ainda"), minus the art. 23 n.º 3 b) cases
  (an input; art. 23 was not read).
* Art. 39 n.º 4 "até ao final do terceiro ano de funcionamento": the evaluation date must be before the third
  anniversary of the start of operation.
* Art. 20 n.º 3 (attempt) uses RGCO art. 18 n.º 3 special attenuation as already formalized in
  `Law.Coimas.attenAllows` (both limits halved).

## Notes (not findings)
* Art. 4 d) excludes autonomous single-family buildings with useful area "igual ou inferior a 50 m2" from the
  SCE, while arts. 26 n.º 6, 27 n.º 6 and 28 n.º 7 dispense only "inferior a 50 m2". A new autonomous house of
  exactly 50 m² needs no certificate but must meet the REH requirements (`exactly50_excluded_but_not_exempt`).
  The REH is a separate regulation, so this is a boundary difference, not a contradiction.
* Art. 3 n.º 3 a) uses the gross useful area; the GES definition (art. 2 ff)) discounts complementary spaces.
  A building can be covered under n.º 3 a) and still be a PES (`covered33a_but_PES`); it is then outside
  the periodic evaluation of art. 39 / art. 47 unless it is also public (art. 3 n.º 3 b)).
* Art. 8 n.º 1 a) uses "ou, a partir de 1 de julho de 2015", c) "e, a partir de…": same rule, same encoding.
* Art. 28 n.º 5 b) ("antes da grande intervenção") and c) ("antes da intervenção") are near duplicates.
* Art. 4 c) ends with "; ;" (DB artefact). Art. 39 n.º 8 says "n.os 1 ou 4 do mesmo artigo" where art. 47 n.º 5
  (read in this session) says "n.os 1 e 4 do mesmo número".
* Art. 20 n.º 1 c) punishes the use of an invalid document only for art. 15 n.º 8 a) to d); invalidity under
  e) (later document) or f) (quality-control errors) is not covered (`invalid_but_not_punishable`).
* The 8-year GES evaluation period (art. 39 n.º 7, art. 47 n.º 4) equals the GES certificate validity of art. 15
  n.º 3 c); the 10-year period of art. 39 n.º 8 equals the general validity of art. 15 n.º 3 b)
  (`ges_period_matches_validity`, `public_period_matches_validity`).
* Art. 20 maxima stay within the RGCO default maxima, also for negligence (`art20_within_rgco`).

## Findings
None.

## Left out
Art. 2 definitions without a decidable test; art. 7 n.º 4 (extension to horizontal-property sets); art. 8 n.º 2
(place of posting); art. 15 n.os 1, 5, 6 (models, methodology, documentation by portaria/despacho);
art. 21 n.os 2, 4 (who applies the coimas); arts. 26 n.º 5, 28 n.º 6 (passive systems "deve ser promovido");
art. 27 n.º 4 and 29 n.º 4 (accounting rules by portaria); art. 39 n.os 3, 9, 10 (proof and methodology).
-/

namespace Law.Acts.DL_194_2015.P013

open Law

/-- Area in hundredths of a square metre. -/
abbrev Area := Nat

/-- `n` square metres as an `Area`. -/
def m2 (n : Nat) : Area := n * 100

/-- Add `k` months to a date (day kept; key comparison orders overflowing days correctly). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- 1 July 2015, the date from which the 250 m² thresholds of arts. 3 n.º 3 b) and 8 n.º 1 apply. -/
def july2015 : Date := ⟨2015, 7, 1⟩

/-! ## Art. 2 — definitions with numbers -/

/-- Source: DL 194/2015 [anexo] art. 2 a) (vigor 2015-11-26). AQS: water heated to above 45 ºC
(temperature in tenths of ºC). -/
def isAQSTemperature (tenthsC : Int) : Bool := tenthsC > 450

/-- Source: DL 194/2015 [anexo] art. 2 b) (vigor 2015-11-26). Relevant change of energy class: deviation above
5 % of the ratio obtained in quality verification. -/
def relevantClassChange (issued verified : Int) : Bool :=
  100 * (issued - verified).natAbs > 5 * verified.natAbs

/-- Source: DL 194/2015 [anexo] art. 2 i) (vigor 2015-11-26). Pitched roof: slope ≥ 8 % (milli-percent). -/
def isPitchedRoof (slope : Rate) : Bool := slope ≥ 8000

/-- Kinds of commerce-and-services building relevant to the GES threshold. -/
inductive CSKind
  | shoppingCentre | hypermarket | supermarket | indoorPool | other
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 2 ff) (vigor 2015-11-26). GES threshold: 1000 m², or 500 m² for shopping
centres, hypermarkets, supermarkets and indoor pools. -/
def gesThreshold : CSKind → Area
  | .other => m2 1000
  | _ => m2 500

/-- Source: DL 194/2015 [anexo] art. 2 ff) (vigor 2015-11-26). GES: useful floor area net of complementary spaces
equal to or above the threshold; kk) PES is any CS building that is not GES. -/
def isGES (k : CSKind) (usefulArea complementary : Area) : Bool :=
  usefulArea - complementary ≥ gesThreshold k

/-- Source: DL 194/2015 [anexo] art. 2 fff) (vigor 2015-11-26). A PES with useful area up to 250 m² may be
treated as a single thermal zone. -/
def singleZoneAllowed (k : CSKind) (usefulArea complementary : Area) : Bool :=
  !isGES k usefulArea complementary && usefulArea ≤ m2 250

/-- Readings of art. 2 gg) (ii) "exceda em 25 %". -/
inductive GGReading | above25pctOf | above125pctOf
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 2 gg) (vigor 2015-11-26). Grande intervenção: (i) works on envelope or
technical systems cost more than 25 % of the building value (land excluded), and/or (ii) for an extension, its
cost exceeds the existing building's value by 25 %, the value being the portaria cost per m² times the area
(`costPerM2 * area` is the value in hundredths of a cent). -/
def isGrandeIntervencao (r : GGReading) (worksCost buildingValue : Cents) (isExtension : Bool)
    (extensionCost costPerM2 : Cents) (existingArea : Area) : Bool :=
  let value100 : Int := costPerM2 * (existingArea : Int)
  let ii := match r with
    | .above25pctOf => 100 * 100 * extensionCost > 25 * value100
    | .above125pctOf => 100 * 100 * extensionCost > 125 * value100
  decide (100 * worksCost > 25 * buildingValue) || (isExtension && ii)

theorem gg_ii_readings_differ :
    isGrandeIntervencao .above25pctOf 0 100000000 true 5000000 100000 (m2 100) = true ∧
    isGrandeIntervencao .above125pctOf 0 100000000 true 5000000 100000 (m2 100) = false := by decide

theorem gg_reading_B_implies_A (wc bv ec cpm : Cents) (ext : Bool) (a : Area) (hc : 0 ≤ cpm)
    (h : isGrandeIntervencao .above125pctOf wc bv ext ec cpm a = true) :
    isGrandeIntervencao .above25pctOf wc bv ext ec cpm a = true := by
  have hv : (0 : Int) ≤ cpm * (a : Int) := Int.mul_nonneg hc (Int.natCast_nonneg a)
  unfold isGrandeIntervencao at *
  cases ext <;> simp_all
  unfold Cents at *
  omega

/-! ## Art. 3 — positive scope -/

/-- Kind of transfer under art. 3 n.º 4. -/
inductive TransferKind | sale | dacao | lease
  deriving DecidableEq, Repr

/-- Counterparty of a sale or dação (art. 3 n.º 4 a)). -/
inductive Acquirer | coOwner | tenant | enforcement | expropriator | totalDemolition | other
  deriving DecidableEq, Repr

structure Transfer where
  kind : TransferKind
  date : Date
  acquirer : Acquirer
  /-- the leased property is the landlord's habitual residence -/
  landlordResidence : Bool
  /-- end of the lease term -/
  leaseEnd : Date
  /-- the lessee already leases the property -/
  toExistingTenant : Bool
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 3 n.º 4 (vigor 1900-01-01). A transfer triggers coverage when made after
entry into force and not within exceptions a) (sale/dação to co-owner, tenant, in enforcement, to an
expropriating entity, or for confirmed total demolition), b) lease of the landlord's habitual residence for less
than four months, c) lease to the existing lessee. -/
def transferTriggers (entry : Date) (x : Transfer) : Bool :=
  decide (entry < x.date) &&
  match x.kind with
  | .sale | .dacao => x.acquirer == .other
  | .lease => !(x.landlordResidence && decide (x.leaseEnd < addMonths x.date 4)) && !x.toExistingTenant

structure ScopeFacts where
  isNew : Bool
  grandeIntervencao : Bool
  /-- built fraction (art. 2 ee)) not constituted as autonomous fraction -/
  unconstitutedFraction : Bool
  /-- that fraction has been leased -/
  fractionLeased : Bool
  isCS : Bool
  csKind : CSKind
  usefulArea : Area
  publicOwned : Bool
  /-- area occupied by a public entity and frequently visited by the public -/
  publicVisitedArea : Area
  transfer : Option Transfer
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 3 n.º 3 (vigor 1900-01-01). Existing CS buildings covered: a) useful area
≥ 1000 m² (500 m² for listed kinds); b) publicly owned with public-occupied, visited area above 500 m², or
above 250 m² from 1 July 2015. -/
def covered33 (f : ScopeFacts) (t : Date) : Bool :=
  f.isCS && !f.isNew &&
  (decide (f.usefulArea ≥ gesThreshold f.csKind) ||
   (f.publicOwned && decide (f.publicVisitedArea > (if july2015 ≤ t then m2 250 else m2 500))))

/-- Source: DL 194/2015 [anexo] art. 3 n.os 1, 2 e 4 (vigor 1900-01-01). Coverage by the SCE at date `t`:
new or grande intervenção (n.º 1), existing CS of n.º 3, or transfer of n.º 4 already made; an unconstituted
built fraction (n.º 2) is covered only from its lease. -/
def coveredSCE (entry : Date) (f : ScopeFacts) (t : Date) : Bool :=
  if f.unconstitutedFraction then f.fractionLeased
  else f.isNew || f.grandeIntervencao || covered33 f t ||
    match f.transfer with
    | some x => decide (x.date ≤ t) && transferTriggers entry x
    | none => false

/-- A lease of the landlord's residence for exactly four months triggers coverage; a shorter one does not. -/
theorem residence_lease_four_months_boundary :
    transferTriggers ⟨2014, 1, 1⟩ ⟨.lease, ⟨2016, 3, 10⟩, .other, true, ⟨2016, 7, 10⟩, false⟩ = true ∧
    transferTriggers ⟨2014, 1, 1⟩ ⟨.lease, ⟨2016, 3, 10⟩, .other, true, ⟨2016, 7, 9⟩, false⟩ = false := by
  decide

/-- Example for the note: 1100 m² office with 200 m² complementary space is covered by n.º 3 a) but is a PES. -/
theorem covered33a_but_PES :
    covered33 ⟨false, false, false, false, true, .other, m2 1100, false, 0, none⟩ ⟨2016, 1, 1⟩ = true ∧
    isGES .other (m2 1100) (m2 200) = false := by decide

/-! ## Art. 4 — exclusions -/

structure ExclusionFacts where
  industrialLowEnergy : Bool
  sectoralAgreement : Bool
  religious : Bool
  onlyParkingWorkshopWarehouse : Bool
  /-- daily human presence, in minutes -/
  presenceMinutesPerDay : Nat
  /-- occupancy in thousandths of a person per m² -/
  occupancyMilliPerM2 : Nat
  autonomousSingleFamily : Bool
  usefulArea : Area
  csVacant : Bool
  vacantSoldOrLeasedAfterEntry : Bool
  ruins : Bool
  militaryOrSecurityConfidential : Bool
  csInsideSGCIEInstallation : Bool
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 4 (vigor 2015-11-26). Exclusions a) to g) and j); c) requires presence of at
most 2 h/day and occupancy of at most 0,025 persons/m²; d) autonomous single-family ≤ 50 m²; e) vacant CS until
sale or lease after entry into force. -/
def excludedSCE (e : ExclusionFacts) : Bool :=
  e.industrialLowEnergy || e.sectoralAgreement || e.religious ||
  (e.onlyParkingWorkshopWarehouse && e.presenceMinutesPerDay ≤ 120 && e.occupancyMilliPerM2 ≤ 25) ||
  (e.autonomousSingleFamily && e.usefulArea ≤ m2 50) ||
  (e.csVacant && !e.vacantSoldOrLeasedAfterEntry) ||
  e.ruins || e.militaryOrSecurityConfidential || e.csInsideSGCIEInstallation

/-- Source: DL 194/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Inside the SCE: covered and not excluded. -/
def inSCE (entry : Date) (f : ScopeFacts) (e : ExclusionFacts) (t : Date) : Bool :=
  coveredSCE entry f t && !excludedSCE e

/-! ## Art. 7 — certification by reference -/

inductive CertBasis
  | wholeBuilding | representativeFraction | similarSingleFamily | similarARU | similarNeighbourGroup
  deriving DecidableEq, Repr

structure BasisFacts where
  csFractionIndividualClimatization : Bool
  considersOwnTechnicalSystems : Bool
  sameBuilding : Bool
  /-- similarity in the sense of n.º 8 (PQ judgment) -/
  similarPerN8 : Bool
  pqAttests : Bool
  singleFamily : Bool
  inARU : Bool
  rehabilitated : Bool
  constructionCompleted : Date
  neighbouringSimilarGroup : Bool
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 7 (vigor 1900-01-01). When a certificate may rest on another building or
fraction: n.º 1–2 whole building (not alone for CS fractions with individual climatization), n.º 3 representative
fraction in the same building, n.º 5 single-family, n.º 6 rehabilitated building in ARU completed more than 30
years before, n.º 7 neighbouring groups; similarity per n.º 8. -/
def basisAllowed (b : CertBasis) (f : BasisFacts) (certDate : Date) : Bool :=
  match b with
  | .wholeBuilding => !f.csFractionIndividualClimatization || f.considersOwnTechnicalSystems
  | .representativeFraction => f.sameBuilding && f.similarPerN8
  | .similarSingleFamily => f.singleFamily && f.similarPerN8 && f.pqAttests
  | .similarARU => f.inARU && f.rehabilitated && f.similarPerN8 && f.pqAttests &&
      decide (addMonths f.constructionCompleted 360 < certDate)
  | .similarNeighbourGroup => f.neighbouringSimilarGroup && f.similarPerN8 && f.pqAttests

/-- "há mais de 30 anos": exactly 30 years is not enough. -/
theorem aru_exactly_30_years_insufficient :
    let f : BasisFacts := ⟨false, false, false, true, true, false, true, true, ⟨1985, 6, 1⟩, false⟩
    basisAllowed .similarARU f ⟨2015, 6, 1⟩ = false ∧ basisAllowed .similarARU f ⟨2015, 6, 2⟩ = true := by
  decide

/-! ## Art. 8 — posting the certificate -/

/-- Source: DL 194/2015 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Posting threshold: above 500 m², above 250 m²
from 1 July 2015. -/
def postingThreshold (t : Date) : Area := if july2015 ≤ t then m2 250 else m2 500

/-- Under which number of art. 3 a building is covered. -/
inductive ScopeGround | n1n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Posting duty: a) CS of art. 3 n.os 1–2 on entry
into operation above the threshold; b) every building of art. 3 n.º 3; c) CS of art. 3 n.º 4 above the
threshold. -/
def mustPost (g : ScopeGround) (isCS : Bool) (usefulArea : Area) (t : Date) : Bool :=
  match g with
  | .n1n2 => isCS && decide (usefulArea > postingThreshold t)
  | .n3 => true
  | .n4 => isCS && decide (usefulArea > postingThreshold t)

/-! ## Art. 9 — recommendations -/

/-- Source: DL 194/2015 [anexo] art. 9 (vigor 1900-01-01). ADENE recommendations go to users of a) boiler heating
above 20 kW and b) air conditioning above 12 kW nominal thermal power (in W). -/
def recommendationTarget (boilerW acW : Nat) : Bool := boilerW > 20000 || acW > 12000

/-! ## Art. 15 — type and validity of the pre-certificate and certificate -/

inductive DocKind | preCertificate | certificate
  deriving DecidableEq, Repr

structure ValidityFacts where
  kind : DocKind
  gesPeriodicEvaluation : Bool
  toscoOrPartialSystems : Bool
  csExistingNoMaintenancePlan : Bool
  csExistingPRESubmitted : Bool
  csVacant : Bool
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 15 n.os 3 e 4 (vigor 2015-11-26). Validity in months: pre-certificates and
certificates 10 years, GES under periodic evaluation 8 years; for certificates, n.º 4 a), b), d) one year and c)
the PRE portaria value (`preMonths`). -/
def validityMonths (f : ValidityFacts) (preMonths : Nat) : Nat :=
  match f.kind with
  | .preCertificate => 120
  | .certificate =>
    if f.toscoOrPartialSystems then 12
    else if f.csExistingNoMaintenancePlan then 12
    else if f.csExistingPRESubmitted then preMonths
    else if f.csVacant then 12
    else if f.gesPeriodicEvaluation then 96
    else 120

/-- Source: DL 194/2015 [anexo] art. 15 n.º 4 (vigor 2015-11-26). Extension on request to ADENE: allowed in a) and
d), forbidden in b). -/
def extensible (f : ValidityFacts) : Bool :=
  f.kind == .certificate && !f.csExistingNoMaintenancePlan &&
  (f.toscoOrPartialSystems || (f.csVacant && !f.csExistingPRESubmitted))

structure InvalidityFacts where
  watermark : Bool
  licenceLapsed : Bool
  notInPublicPortal : Bool
  laterDocumentRegistered : Bool
  qualityControlErrors : Bool
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 15 n.º 8 a) a d) (vigor 2015-11-26). Grounds a) to d): watermark, period
exceeded, lapsed licence, absent from the public portal. -/
def invalidAtoD (i : InvalidityFacts) (issue : Date) (months : Nat) (t : Date) : Bool :=
  i.watermark || decide (addMonths issue months ≤ t) || i.licenceLapsed || i.notInPublicPortal

/-- Source: DL 194/2015 [anexo] art. 15 n.º 8 (vigor 2015-11-26). Invalid on any ground a) to f). -/
def invalid (i : InvalidityFacts) (issue : Date) (months : Nat) (t : Date) : Bool :=
  invalidAtoD i issue months t || i.laterDocumentRegistered || i.qualityControlErrors

/-- Source: DL 194/2015 [anexo] art. 15 n.º 7 (vigor 2015-11-26). Substitution may be requested if, cumulatively,
a) the request is justified (unless it implements a quality-verification regularization), b) the corrected document
is registered before or with the request, c) the owner was informed, with proof, when applicable. -/
def substitutionAllowed (justified regularization registered ownerApplicable ownerInformedProof : Bool) : Bool :=
  (justified || regularization) && registered && (!ownerApplicable || ownerInformedProof)

/-- Source: DL 194/2015 [anexo] art. 15 n.º 2 (vigor 2015-11-26). On completion the pre-certificate becomes a
certificate upon the declaration of the project author and the technical director. -/
def converts (worksCompleted declarationSubmitted : Bool) : Bool := worksCompleted && declarationSubmitted

/-! ## Art. 20 — coimas -/

inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Minimum: 250,00 € / 2 500,00 € (cents). -/
def coimaMin : Person → Nat
  | .natural => 25000
  | .legal => 250000

/-- Source: DL 194/2015 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Maximum: 3 740,00 € / 44 890,00 € (cents). -/
def coimaMax : Person → Nat
  | .natural => 374000
  | .legal => 4489000

/-- Source: DL 194/2015 [anexo] art. 20 n.os 2 e 3 (vigor 1900-01-01). Admissible coima `c` (cents): negligence
halves both limits (n.º 2); attempt takes the consummated frame specially attenuated (n.º 3, RGCO art. 18 n.º 3). -/
def coimaAdmissible (p : Person) (negligent attempt : Bool) (c : Nat) : Prop :=
  let lo := if negligent then coimaMin p / 2 else coimaMin p
  let hi := if negligent then coimaMax p / 2 else coimaMax p
  if attempt then Law.Coimas.attenAllows lo hi c else lo ≤ c ∧ c ≤ hi

/-- Source: DL 194/2015 [anexo] art. 20 n.º 1 c) (vigor 1900-01-01). Using a pre-certificate or certificate is
punishable only when it is invalid on grounds a) to d) of art. 15 n.º 8. -/
def useOfInvalidPunishable (i : InvalidityFacts) (issue : Date) (months : Nat) (t : Date) : Bool :=
  invalidAtoD i issue months t

theorem invalid_but_not_punishable :
    let i : InvalidityFacts := ⟨false, false, false, true, false⟩
    invalid i ⟨2020, 1, 1⟩ 120 ⟨2021, 1, 1⟩ = true ∧
    useOfInvalidPunishable i ⟨2020, 1, 1⟩ 120 ⟨2021, 1, 1⟩ = false := by decide

theorem art20_within_rgco :
    coimaMax .natural ≤ Law.Coimas.rgcoMaxNat ∧ coimaMax .legal ≤ Law.Coimas.rgcoMaxLeg ∧
    coimaMax .natural / 2 ≤ Law.Coimas.rgcoNegMaxNat ∧ coimaMax .legal / 2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  decide

/-! ## Art. 21 — competent bodies and distribution -/

inductive Art20Alinea | a | b | c | d
  deriving DecidableEq, Repr

inductive Body | DGEG | IGAMAOT | FundoEficienciaEnergetica
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 21 n.os 1 e 3 (vigor 1900-01-01). DGEG instructs a) to c); IGAMAOT
instructs d). -/
def instructingBody : Art20Alinea → Body
  | .d => .IGAMAOT
  | _ => .DGEG

/-- Source: DL 194/2015 [anexo] art. 21 n.os 5 e 6 (vigor 1900-01-01). 60 % to the State; 40 % to the Fundo de
Eficiência Energética (a) to c)) or to IGAMAOT (d)). -/
def stateShare : Rate := 60000
/-- Source: DL 194/2015 [anexo] art. 21 n.os 5 e 6 (vigor 1900-01-01). Recipient of the 40 % share. -/
def secondShareRecipient : Art20Alinea → Body
  | .d => .IGAMAOT
  | _ => .FundoEficienciaEnergetica

/-- Source: DL 194/2015 [anexo] art. 21 n.os 5 e 6 (vigor 1900-01-01). The two shares of an amount `x`, exact
(units of 10⁻⁵ cent); they add up to the whole amount. -/
def shares (x : Cents) : Int × Int := (scaled x stateShare, scaled x 40000)

theorem shares_sum (x : Cents) : (shares x).1 + (shares x).2 = scaled x 100000 := by
  simp [shares, scaled, stateShare]; omega

/-! ## Art. 26 — new residential buildings: thermal behaviour -/

structure ThermalInputs where
  Nic : Nat
  Ni : Nat
  Nvc : Nat
  Nv : Nat
  envelopeUWithinLimits : Bool
  solarFactorWithinLimits : Bool
  /-- nominal air change rate (thousandths of renewals per hour) and the portaria minimum -/
  airChange : Nat
  airChangeMin : Nat
  singleFamily : Bool
  autonomous : Bool
  usefulArea : Area
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 26 (vigor 1900-01-01). New residential building: Nic ≤ Ni, Nvc ≤ Nv,
envelope U and solar-factor limits, air change ≥ minimum; new single-family houses under 50 m² are dispensed. -/
def newResidentialThermalOK (x : ThermalInputs) : Bool :=
  (x.singleFamily && x.usefulArea < m2 50) ||
  (x.Nic ≤ x.Ni && x.Nvc ≤ x.Nv && x.envelopeUWithinLimits && x.solarFactorWithinLimits &&
   x.airChange ≥ x.airChangeMin)

/-! ## Arts. 27 and 29 — solar thermal systems and primary energy -/

/-- Source: DL 194/2015 [anexo] art. 27 n.º 2 a) e b) (vigor 1900-01-01). Required collector area: one standard
collector per conventional occupant; with a justified reduction, no more than 50 % of the well-exposed roof area. -/
def requiredCollectorArea (stdCollector : Area) (occupants : Nat) (justifiedReduction : Bool)
    (exposedRoof : Area) : Area :=
  if justifiedReduction then min (stdCollector * occupants) (exposedRoof / 2) else stdCollector * occupants

/-- Source: DL 194/2015 [anexo] art. 27 n.os 2 e 3 (vigor 1900-01-01). Solar requirement: met when not obliged
(no adequate exposure), when the delivered energy reaches the standard system's, when the installed area reaches
the (possibly reduced) required area, or with an equivalent renewable alternative. -/
def solarOK (obliged : Bool) (energy refEnergy : Nat) (installed required : Area)
    (equivalentRenewable : Bool) : Bool :=
  !obliged || energy ≥ refEnergy || installed ≥ required || equivalentRenewable

theorem reduction_never_raises (s : Area) (n : Nat) (j : Bool) (r : Area) :
    requiredCollectorArea s n j r ≤ s * n := by
  unfold requiredCollectorArea; cases j <;> simp [Nat.min_le_left]

theorem reduced_within_half_roof (s : Area) (n : Nat) (r : Area) :
    2 * requiredCollectorArea s n true r ≤ r := by
  unfold requiredCollectorArea
  simp only [if_true]
  have := Nat.min_le_right (s * n) (r / 2)
  unfold Area at *
  omega

/-- Source: DL 194/2015 [anexo] art. 27 n.os 2, 5 e 6 (vigor 1900-01-01). New residential: solar obligation when
exposure is adequate; Ntc ≤ Nt unless a new single-family house under 50 m². -/
def newResidentialSystemsOK (adequateExposure : Bool) (energy refEnergy : Nat) (installed required : Area)
    (equivRenewable : Bool) (Ntc Nt : Nat) (singleFamily : Bool) (usefulArea : Area) : Bool :=
  solarOK adequateExposure energy refEnergy installed required equivRenewable &&
  ((singleFamily && usefulArea < m2 50) || Ntc ≤ Nt)

/-- Ratio test `num / den ≤ cap` with `cap` in milli-percent, exact. -/
def ratioWithin (num den : Nat) (cap : Nat) : Bool := num * 100000 ≤ cap * den

/-- Source: DL 194/2015 [anexo] art. 28 n.º 5 (vigor 2015-11-26). Alternative solutions: inviability recognised by
the managing entity or recognised architectural value, outside art. 23 n.º 3 b), with a) justification and b)/c)
no loss of performance compared with before the intervention. -/
def alternativeRoute28 (inviability architecturalValue art23n3b justified notWorseBeforeGI notWorseBefore : Bool) :
    Bool :=
  (inviability || architecturalValue) && !art23n3b && justified && notWorseBeforeGI && notWorseBefore

structure InterventionInputs where
  grandeIntervencao : Bool
  envelopeIntervened : Bool
  residential : Bool
  Nic : Nat
  Ni : Nat
  Nvc : Nat
  Nv : Nat
  capNic : Nat
  capNvc : Nat
  intervenedUWithinLimits : Bool
  intervenedSolarFactorWithinLimits : Bool
  airChange : Nat
  airChangeMin : Nat
  autonomousSingleFamily : Bool
  usefulArea : Area
  deriving Repr

/-- Source: DL 194/2015 [anexo] art. 28 n.os 1 a 4 e 7 (vigor 2015-11-26). Grande intervenção: Nic/Ni and Nvc/Nv
within the portaria caps; any envelope intervention within U / solar-factor limits; residential GI air change ≥
minimum; autonomous single-family under 50 m² under GI dispensed; otherwise the n.º 5 route (`alt`). -/
def interventionThermalOK (x : InterventionInputs) (alt : Bool) : Bool :=
  (x.grandeIntervencao && x.autonomousSingleFamily && x.usefulArea < m2 50) || alt ||
  ((!x.grandeIntervencao || (ratioWithin x.Nic x.Ni x.capNic && ratioWithin x.Nvc x.Nv x.capNvc)) &&
   (!x.envelopeIntervened || (x.intervenedUWithinLimits && x.intervenedSolarFactorWithinLimits)) &&
   (!(x.grandeIntervencao && x.residential) || x.airChange ≥ x.airChangeMin))

/-- Source: DL 194/2015 [anexo] art. 29 n.º 5 (vigor 2015-11-26). Partial or non-compliance route: trigger as in
art. 28 n.º 5, with a) justification, b) no loss of performance, c) mention in the (pre-)certificate. -/
def alternativeRoute29 (inviability architecturalValue art23n3b justified notWorse mentioned : Bool) : Bool :=
  (inviability || architecturalValue) && !art23n3b && justified && notWorse && mentioned

/-- Source: DL 194/2015 [anexo] art. 29 n.os 2, 3 e 6 (vigor 2015-11-26). Grande intervenção: solar obligation
when exposure is adequate and AQS production and distribution are part of the works; residential Ntc/Nt within
the portaria cap; both waived under the n.º 5 route. -/
def interventionSystemsOK (gi exposure aqsInWorks : Bool) (energy refEnergy : Nat) (installed required : Area)
    (equivRenewable residential : Bool) (Ntc Nt capNtc : Nat) (route5 : Bool) : Bool :=
  route5 ||
  (solarOK (gi && exposure && aqsInWorks) energy refEnergy installed required equivRenewable &&
   (!(gi && residential) || ratioWithin Ntc Nt capNtc))

/-- Note: a new autonomous single-family house of exactly 50 m² is excluded from the SCE (art. 4 d)) but must
still meet arts. 26 and 27 n.º 5. -/
theorem exactly50_excluded_but_not_exempt :
    excludedSCE ⟨false, false, false, false, 0, 0, true, m2 50, false, false, false, false, false⟩ = true ∧
    newResidentialThermalOK ⟨60, 50, 0, 0, true, true, 1000, 600, true, true, m2 50⟩ = false ∧
    newResidentialSystemsOK false 0 0 0 0 false 120 100 true (m2 50) = false := by decide

/-! ## Art. 39 — new CS buildings: technical systems and periodic evaluation -/

/-- Source: DL 194/2015 [anexo] art. 39 n.º 2 (vigor 2015-11-26). IEEpr may not exceed IEEref (kWh/m².year). -/
def ieeOK (ieePr ieeRef : Nat) : Bool := ieePr ≤ ieeRef

/-- Source: DL 194/2015 [anexo] art. 39 n.º 4 (vigor 2015-11-26). The first energy evaluation must take place by
the end of the third year of operation. -/
def firstEvaluationInTime (operationStart evaluation : Date) : Bool :=
  decide (evaluation < addMonths operationStart 36)

/-- Source: DL 194/2015 [anexo] art. 39 n.os 6 a 8 (vigor 2015-11-26). Period of the periodic evaluation in years:
none for PES outside art. 3 n.º 3 b) or for buildings not operating with systems deactivated; 8 for GES; 10 for
public non-GES buildings of art. 3 n.º 3 b). -/
def periodicEvaluationYears (ges public33b operating systemsActive : Bool) : Option Nat :=
  if !operating && !systemsActive then none
  else if ges then some 8
  else if public33b then some 10
  else none

/-- Source: DL 194/2015 [anexo] art. 39 n.º 7 b) (vigor 2015-11-26). Supporting records kept at least 8 years. -/
def recordsKeptLongEnough (yearsKept : Nat) : Bool := yearsKept ≥ 8

/-- Source: DL 194/2015 [anexo] art. 47 n.º 4 (vigor 2015-11-26). Existing GES: periodic evaluation every 8 years. -/
def art47GESPeriodYears : Nat := 8

theorem first_evaluation_boundary :
    firstEvaluationInTime ⟨2016, 3, 1⟩ ⟨2019, 2, 28⟩ = true ∧
    firstEvaluationInTime ⟨2016, 3, 1⟩ ⟨2019, 3, 1⟩ = false := by decide

/-- The GES evaluation period (arts. 39 n.º 7, 47 n.º 4) equals the GES certificate validity (art. 15 n.º 3 c)). -/
theorem ges_period_matches_validity (f : ValidityFacts) (pm : Nat)
    (hk : f.kind = .certificate) (h1 : f.toscoOrPartialSystems = false)
    (h2 : f.csExistingNoMaintenancePlan = false) (h3 : f.csExistingPRESubmitted = false)
    (h4 : f.csVacant = false) (h5 : f.gesPeriodicEvaluation = true) (pub op act : Bool) (hop : op = true) :
    periodicEvaluationYears true pub op act = some (validityMonths f pm / 12) ∧
    validityMonths f pm / 12 = art47GESPeriodYears := by
  subst hop
  simp [periodicEvaluationYears, validityMonths, hk, h1, h2, h3, h4, h5, art47GESPeriodYears]

/-- The public non-GES period (art. 39 n.º 8) equals the general certificate validity (art. 15 n.º 3 b)). -/
theorem public_period_matches_validity (f : ValidityFacts) (pm : Nat)
    (hk : f.kind = .certificate) (h1 : f.toscoOrPartialSystems = false)
    (h2 : f.csExistingNoMaintenancePlan = false) (h3 : f.csExistingPRESubmitted = false)
    (h4 : f.csVacant = false) (h5 : f.gesPeriodicEvaluation = false) (act : Bool) :
    periodicEvaluationYears false true true act = some (validityMonths f pm / 12) := by
  simp [periodicEvaluationYears, validityMonths, hk, h1, h2, h3, h4, h5]

end Law.Acts.DL_194_2015.P013
