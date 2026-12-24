import Law.Common

/-!
# DL 82/2017 (fruit propagating material and vegetable plants) — batch 007

## Articles formalized
art. 9 (RNVF registration, renewal, exclusion), 12 (official register of suppliers),
16 (registration of mother-plant parcels, nurseries and crops), 18 (validity/renewal/annulment of
those registrations), 20 (supplier controls), 22 (authorised technicians, audit proportions), 23
(inspections), 28 (labelling), 38 (accessory sanctions), 39 (competence by alínea of art. 37 n.º 1),
41 (transitional marketing and retail dispensations), 44 (transitional rule: fee and expired label
window).

## Modelling choices and readings
* Judgment facts (DGAV "considere", "ensaios adequados", "instalações adequadas", the RT
  periodicities) are `Bool`/`Nat` inputs.
* Art. 9 n.º 6 "limita-se ao período" is read as a cap: GM validity = min(30 years, authorised
  period). Art. 9 n.º 2 (registration stays effective until the renewal decision) is read as
  yielding to the specific GM rule of n.º 6; `gm_pending_readings_differ` shows the two literal
  readings differ for a GM variety whose authorisation lapsed while renewal is pending. Lex
  specialis resolves it: note.
* Art. 12 n.º 3 incorporates n.º 2 for certified fruit material; n.º 2 f) gives 3 years retention to
  "fornecedores de materiais CAC de fruteiras" — we apply 3 years to certified fruit producers too.
* Art. 16 n.º 2 a) "até um mês antes" is the same day of the previous month (clamped to month end);
  n.º 2 c) "uma semana antes" is read as at the latest 7 days before planting.
* Art. 22 n.º 6 / art. 23 n.º 4 percentages are minimum proportions, checked exactly (audited·100 ≥
  n·p).

## Notes (not findings)
* Art. 12 n.º 2 e)–f) give UE-quality vegetable suppliers 1 year retention for records that include
  phytosanitary occurrences and measures; art. 20 n.º 3 requires at least 3 years for records of all
  harmful-organism cases and measures. Both are minimums, so 3 years governs the overlap and the
  1-year figure is dead for that data (`veg_phyto_records_effective_min`).
* Art. 28 n.º 3 names who controls label apposition for pré-base and base, but not for certificado.
* Art. 22 n.º 6 refers to "inspeções previstas no n.º 1 do artigo anterior" (art. 21 n.º 1, official
  inspections) while concerning inspections by authorised technicians; harmless cross-reference.
* Art. 41 n.º 2 a) dispenses retail-only producers from art. 21 n.º 1 inspection but not expressly
  from art. 23 n.º 2 random annual inspections; left as is.
* Art. 44 n.º 1 applies Portaria 984/2008 only until the portaria of art. 35; art. 35 now cites
  Portaria 298/2017, so n.º 1 (and the derogation in n.º 2) are spent in practice. Art. 44 n.º 3
  window closed on 2021-06-30 (`art44_label_window_closed`).

## Findings
none.

## Left out
* art. 12 n.os 5 to 8 (how the registration is requested, proposed and decided).
* art. 16 n.º 1 (which parcels, nurseries and crops must be registered), n.º 3 (filing with the
  DRAP), n.º 4 a) (data to identify) and n.º 5 (communication of changes).
* art. 18 n.º 2, first part (validity set by the RT test periodicity), n.os 3 and 4 (which tests,
  who pays) and, of n.º 5, the general ground of annulment («quando deixar de cumprir o definido no
  presente decreto-lei») for certified material and for CAC mother-plant parcels: only the missing
  tests of n.º 2 are encoded.
* art. 20 n.º 1 (duty to control during the growing cycle), n.º 2 a) (critical points) and c)
  (access for inspections).
* art. 22 n.os 1 and 2 (who may be an inspector or authorised technician), n.º 4 b) (inspecting as
  the decree-law says) and n.º 7 (withdrawal of the authorisation).
* art. 23 n.º 1 a) (periodicity set by the RT), n.º 2 (random annual inspection of CAC and
  «qualidade UE» crops) and n.º 3 (form of the inspection report).
* art. 28 n.os 2, 6 and 8 (label contents of annex III, where the label goes, accompanying
  document), the reference of n.º 4 to annex III and, of n.º 3, who affixes the labels («é realizada
  pelo respetivo fornecedor»): only who controls it is encoded.
* art. 44 n.º 1 (interim application of Portaria 984/2008; see the notes).
-/

namespace Law.Acts.DL_82_2017.P007
open Law

/-! ## Date helpers -/

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Same day of the previous month, clamped to the end of that month. -/
def monthBefore (t : Date) : Date :=
  let (y, m) := if t.m ≤ 1 then (t.y - 1, 12) else (t.y, t.m - 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 9 — RNVF registration -/

/-- Source: DL 82/2017 [decreto] art. 9 n.º 1 a) (vigor 1900-01-01). Registration valid for 30
years. -/
def registrationYears : Nat := 30

/-- Source: DL 82/2017 [decreto] art. 9 n.º 1 b) (vigor 1900-01-01). Renewal periods at most 30
years. -/
def maxRenewalYears : Nat := 30

/-- Source: DL 82/2017 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Initial validity in years; GM
varieties capped by the cultivation-authorisation period. -/
def initialValidityYears (isGM : Bool) (gmoAuthYears : Nat) : Nat :=
  if isGM then min registrationYears gmoAuthYears else registrationYears

structure RenewalCase where
  writtenRequest : Bool       -- by the interested party or entity accredited by it
  materialAvailable : Bool
  -- n.º 1 c): preservation of genetic diversity, sustainability, general interest
  dgavGeneralInterest : Bool
  dhsMaintained : Bool        -- n.º 3: distinctness, uniformity, stability maintained
  isGM : Bool
  gmoStillAuthorised : Bool   -- n.º 7
  deriving Repr

/-- Source: DL 82/2017 [decreto] art. 9 n.º 1 b) c), n.º 3, n.º 7 (vigor 1900-01-01). Whether
renewal is granted. -/
def renewalGranted (r : RenewalCase) : Bool :=
  ((r.writtenRequest && r.materialAvailable) || r.dgavGeneralInterest)
    && r.dhsMaintained && (!r.isGM || r.gmoStillAuthorised)

/-- Source: DL 82/2017 [decreto] art. 9 n.º 1 b), n.º 7 (vigor 1900-01-01). Renewal period:
requested length capped at 30 years and, for GM varieties, at the remaining authorisation period. -/
def renewalYears (requested : Nat) (isGM : Bool) (gmoAuthYearsLeft : Nat) : Nat :=
  let cap := if isGM then min maxRenewalYears gmoAuthYearsLeft else maxRenewalYears
  min requested cap

structure ExclusionGrounds where
  applicantRequest : Bool     -- a) written request to the director-general
  lostDUS : Bool              -- b) no longer distinct, uniform, stable
  noSample : Bool             -- c)
  falseInfo : Bool            -- d) false information at admission
  feesUnpaid : Bool           -- e) fees of art. 35
  deriving Repr

/-- Source: DL 82/2017 [decreto] art. 9 n.º 4 (vigor 1900-01-01). A variety is excluded when any
ground holds. -/
def excluded (g : ExclusionGrounds) : Bool :=
  g.applicantRequest || g.lostDUS || g.noSample || g.falseInfo || g.feesUnpaid

/-- Source: DL 82/2017 [decreto] art. 9 n.º 2, n.º 4, n.º 6 (vigor 1900-01-01). Registration in
force at `t`: not excluded, and either before expiry or (non-GM) renewal decision pending; a GM
variety is never in force after its cultivation authorisation ends. -/
def inForce (t expiry : Date) (renewalPending isGM gmoAuthorisedAt_t : Bool)
    (g : ExclusionGrounds) : Bool :=
  !excluded g && (decide (t ≤ expiry) || renewalPending) && (!isGM || gmoAuthorisedAt_t)

/-- n.º 2 read alone (no GM cap). -/
def inForceLiteralN2 (t expiry : Date) (renewalPending : Bool) (g : ExclusionGrounds) : Bool :=
  !excluded g && (decide (t ≤ expiry) || renewalPending)

/-- Source: DL 82/2017 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Exclusion immediately prohibits
production. -/
def productionAllowed (g : ExclusionGrounds) : Bool := !excluded g

theorem renewal_le_30 (req : Nat) (gm : Bool) (left : Nat) : renewalYears req gm left ≤ 30 := by
  unfold renewalYears maxRenewalYears; cases gm <;> simp <;> omega

theorem gm_renewal_le_auth (req left : Nat) : renewalYears req true left ≤ left := by
  unfold renewalYears; simp; omega

theorem gm_pending_readings_differ :
    let g : ExclusionGrounds := ⟨false, false, false, false, false⟩
    inForceLiteralN2 ⟨2050,1,1⟩ ⟨2047,7,18⟩ true g = true ∧
    inForce ⟨2050,1,1⟩ ⟨2047,7,18⟩ true true false g = false := by decide

/-! ## Art. 12 — official register of suppliers -/

/-- Registrable purposes (n.º 1 a)–d); a) split into CAC and certified fruit material). -/
inductive Purpose | prodFruitCAC | prodFruitCertified | marketFruit | prodVegUE | marketVeg
  deriving DecidableEq, Repr

/-- Activities a supplier may wish to carry on. -/
inductive Activity | prodFruitCAC | prodFruitCertified | prodVegUE | marketFruit | marketVeg
  | importFruit | importVeg
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 12 n.º 1, n.º 10, n.º 11 (vigor 2020-09-30). Activity
authorised by a set of registrations: production registration also covers marketing and import of
the same materials; marketing registration also covers import. -/
def authorised (regs : List Purpose) : Activity → Bool
  | .prodFruitCAC => regs.contains .prodFruitCAC
  | .prodFruitCertified => regs.contains .prodFruitCertified
  | .prodVegUE => regs.contains .prodVegUE
  | .marketFruit | .importFruit =>
      regs.contains .marketFruit || regs.contains .prodFruitCAC || regs.contains .prodFruitCertified
  | .marketVeg | .importVeg => regs.contains .marketVeg || regs.contains .prodVegUE

structure Applicant where
  landOk : Bool              -- n.º 2 a)
  facilities : Bool          -- n.º 2 b)
  recognisedLab : Bool       -- n.º 2 c)
  art20Controls : Bool       -- n.º 2 d)
  keepsRecords : Bool        -- n.º 2 e)
  retentionYears : Nat       -- n.º 2 f)
  experiencedStaff : Bool    -- n.º 3
  areaRequirements : Bool    -- n.º 3
  marketFacilities : Bool    -- n.º 4 a)
  keepsSeparated : Bool      -- n.º 4 b)
  provesOrigin : Bool        -- n.º 4 c)
  movementRecordYears : Nat  -- n.º 4 c)
  organic : Bool             -- n.º 9
  notifiedDGADR : Bool       -- n.º 9
  deriving Repr

/-- Source: DL 82/2017 [decreto] art. 12 n.º 2 f) (vigor 2020-09-30). Minimum record retention: 3
years for fruit material producers, 1 year for UE-quality vegetable producers. -/
def minRetentionYears : Purpose → Nat
  | .prodVegUE => 1
  | _ => 3

/-- Source: DL 82/2017 [decreto] art. 12 n.º 2 (vigor 2020-09-30). Production requirements common to
CAC and UE quality. -/
def productionReqs (a : Applicant) (p : Purpose) : Bool :=
  a.landOk && a.facilities && a.recognisedLab && a.art20Controls && a.keepsRecords
    && decide (minRetentionYears p ≤ a.retentionYears)

/-- Source: DL 82/2017 [decreto] art. 12 n.º 2, 3, 4, 9 (vigor 2020-09-30). Eligibility for
registration for a purpose. -/
def eligible (a : Applicant) (p : Purpose) : Bool :=
  let organicOk := !a.organic || a.notifiedDGADR || p == .marketFruit || p == .marketVeg
  organicOk && match p with
  | .prodFruitCAC | .prodVegUE => productionReqs a p
  | .prodFruitCertified => productionReqs a p && a.experiencedStaff && a.areaRequirements
  | .marketFruit | .marketVeg =>
      a.marketFacilities && a.keepsSeparated && a.provesOrigin && decide (1 ≤ a.movementRecordYears)

theorem certified_implies_cac (a : Applicant) :
    eligible a .prodFruitCertified = true → eligible a .prodFruitCAC = true := by
  unfold eligible productionReqs minRetentionYears
  cases a.organic <;> cases a.notifiedDGADR <;> simp_all

/-! ## Art. 16 — registration of parcels, nurseries and crops -/

inductive Parcel | motherCertified | motherCAC | nurseryCertOrCAC
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 16 n.º 2 a) b) c) (vigor 1900-01-01). Last day for
registering. -/
def registrationDeadline (p : Parcel) (planting : Date) (registrationYear : Nat) : Date :=
  match p with
  | .motherCertified => monthBefore planting
  | .motherCAC => ⟨registrationYear, 6, 30⟩
  | .nurseryCertOrCAC => subDays planting 7

/-- Source: DL 82/2017 [decreto] art. 16 n.º 2 d) (vigor 1900-01-01). Deadline for the yearly
declaration of UE-quality vegetable plants produced in year `y`. -/
def vegDeclarationDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: DL 82/2017 [decreto] art. 16 n.º 2, n.º 6 (vigor 1900-01-01). A registration filed on
`filed` is timely; otherwise (non-conformity) it is cancelled. -/
def registrationTimely (p : Parcel) (planting : Date) (year : Nat) (filed : Date) : Bool :=
  decide (filed ≤ registrationDeadline p planting year)

/-- Source: DL 82/2017 [decreto] art. 16 n.º 4 b) (vigor 1900-01-01). Years to keep lot labels or
documents. -/
def lotLabelRetentionYears : Nat := 3

/-- Source: DL 82/2017 [decreto] art. 16 n.º 4 c) (vigor 1900-01-01). Months after the last sale to
keep seed labels. -/
def seedLabelRetentionMonths : Nat := 3

example : registrationDeadline .motherCertified ⟨2025, 3, 31⟩ 2025 = ⟨2025, 2, 28⟩ := by decide
example : registrationDeadline .nurseryCertOrCAC ⟨2025, 3, 3⟩ 2025 = ⟨2025, 2, 24⟩ := by decide

/-! ## Art. 18 — validity, renewal and annulment -/

/-- Source: DL 82/2017 [decreto] art. 18 n.º 2, n.º 5 (vigor 1900-01-01). Mother-plant parcel
registration is renewed (for the same RT period) iff new test results are filed by 30 June of the
renewal year; else annulled. -/
def motherParcelRenewed (renewalYear : Nat) (testsFiled : Option Date) : Bool :=
  match testsFiled with
  | some d => decide (d ≤ ⟨renewalYear, 6, 30⟩)
  | none => false

/-- Source: DL 82/2017 [decreto] art. 18 n.º 1, n.º 6 (vigor 1900-01-01). CAC field/nursery and
UE-quality greenhouse registrations are valid while the crop runs (and, for n.º 1, while rules are
met). -/
def cropRegistrationValid (cropRunning compliant : Bool) : Bool := cropRunning && compliant

/-! ## Art. 20 — supplier controls -/

/-- Source: DL 82/2017 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Minimum years to keep control and
harmful-organism records. -/
def controlRecordYears : Nat := 3

/-- Source: DL 82/2017 [decreto] art. 20 n.º 2 b) (vigor 1900-01-01). On detecting a listed harmful
organism the supplier must take measures, inform the DRAP immediately and follow its
prescriptions. -/
def harmfulOrganismDuties (detected tookMeasures informedDRAP followedDRAP : Bool) : Bool :=
  !detected || (tookMeasures && informedDRAP && followedDRAP)

theorem veg_phyto_records_effective_min :
    max (minRetentionYears .prodVegUE) controlRecordYears = 3 := by decide

/-! ## Art. 22 — authorised technicians -/

inductive InspCategory | base | certified
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 22 n.º 6 (vigor 1900-01-01). Minimum audit proportion
(milli-percent). -/
def auditRate : InspCategory → Rate
  | .base => 10000
  | .certified => 5000

/-- Source: DL 82/2017 [decreto] art. 22 n.º 6 (vigor 1900-01-01). Official supervision audited
enough of `n` inspections. -/
def auditSufficient (c : InspCategory) (n audited : Nat) : Bool :=
  decide ((audited : Int) * 100000 ≥ (n : Int) * auditRate c)

/-- Source: DL 82/2017 [decreto] art. 22 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). A technician may
inspect a supplier in a campaign: signed declaration, under supervision, no result-linked benefit,
and did not perform that supplier's art. 20 n.º 2 controls in the same campaign. -/
def technicianMayInspect
    (declaration supervised resultBenefit didControlsSameSupplierCampaign : Bool) : Bool :=
  declaration && supervised && !resultBenefit && !didControlsSameSupplierCampaign

/-- Source: DL 82/2017 [decreto] art. 22 n.º 8 (vigor 1900-01-01). Certification of material
inspected by an infringing technician may be annulled unless it is shown to still meet all
requirements. -/
def certificationAnnullable (technicianInfringed shownCompliant : Bool) : Bool :=
  technicianInfringed && !shownCompliant

theorem base_audit_stricter (n a : Nat) :
    auditSufficient .base n a = true → auditSufficient .certified n a = true := by
  unfold auditSufficient auditRate; simp; omega

/-! ## Art. 23 — inspections -/

/-- Source: DL 82/2017 [decreto] art. 23 n.º 1 b) (vigor 1900-01-01). Fields/nurseries for pré-base,
base and certified: at least one inspection per vegetative period unless the RT provides
otherwise. -/
def fieldInspectionsOk (rtMinimum : Option Nat) (inspections : Nat) : Bool :=
  decide (rtMinimum.getD 1 ≤ inspections)

/-- Source: DL 82/2017 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Woody material to certify: yearly
random inspection of at least 5 % of lots. -/
def lotSamplingOk (lots inspected : Nat) : Bool := decide (inspected * 100 ≥ lots * 5)

/-! ## Art. 28 — labelling -/

inductive Category | preBase | base | certified | cac | vegUE
  deriving DecidableEq, Repr

inductive Controller | official | authorisedTech
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Who controls label apposition
(certified: not stated). -/
def appositionControllers : Category → List Controller
  | .preBase => [.official]
  | .base => [.official, .authorisedTech]
  | _ => []

/-- Source: DL 82/2017 [decreto] art. 28 n.º 1, n.º 4 (vigor 1900-01-01). Label issuer: certified
categories by DGAV or an entity it authorises; CAC and UE quality by the supplier. -/
def supplierIssuesLabel (c : Category) (dgavAuthorised : Bool) : Bool :=
  match c with
  | .cac | .vegUE => true
  | _ => dgavAuthorised

/-- Source: DL 82/2017 [decreto] art. 28 n.º 5, n.º 7 (vigor 1900-01-01). Label compliant: GM
varieties must show GM status and event identifier; individual in-field labelling only for fruit
trees aged ≥ 1 year. -/
def labelOk (isGM showsGM : Bool) (individualInField : Bool) (ageYears : Nat) : Bool :=
  (!isGM || showsGM) && (!individualInField || decide (1 ≤ ageYears))

/-! ## Art. 38 — accessory sanctions -/

inductive Sanction | lossObjects | professionBan | subsidyLoss | fairBan | closure | authSuspension
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Maximum duration in months from
the final decision (b–f: 2 years; a: no duration). -/
def maxDurationMonths : Sanction → Option Nat
  | .lossObjects => none
  | _ => some 24

/-- Source: DL 82/2017 [decreto] art. 38 n.º 1, n.º 2 (vigor 1900-01-01). A sanction of `months` is
lawful. -/
def sanctionLawful (s : Sanction) (months : Nat) : Bool :=
  match maxDurationMonths s with
  | some mx => decide (months ≤ mx)
  | none => true

/-! ## Art. 39 — competence -/

inductive Authority | drap | asae | dgavDirector | asaeInspectorGeneral
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 39 n.º 1–4 (vigor 1900-01-01). (instructing body, deciding
body) for an infraction under art. 37 n.º 1 alínea `k` (a = 0 … g = 6); none for an invalid
alínea. -/
def competence (k : Nat) : Option (Authority × Authority) :=
  if k ≤ 3 then some (.drap, .dgavDirector)
  else if k ≤ 6 then some (.asae, .asaeInspectorGeneral)
  else none

theorem competence_total (k : Nat) (h : k ≤ 6) : (competence k).isSome = true := by
  unfold competence; split <;> (try split) <;> simp_all <;> omega

/-! ## Art. 41 — transitional marketing and retail dispensations -/

/-- Source: DL 82/2017 [decreto] art. 41 n.º 1 (vigor 2023-11-18). Material from mother plants
approved before 2017-01-01 may be marketed until 2029-12-31 if certified/qualified CAC and labelled
with the art. 32 reference. -/
def legacyMarketable (approved t : Date) (certifiedOrCAC labelRefersArt32 : Bool) : Bool :=
  decide (approved < ⟨2017, 1, 1⟩) && certifiedOrCAC && labelRefersArt32 &&
  decide (t ≤ ⟨2029, 12, 31⟩)

structure Dispensations where
  art21Inspection : Bool
  annexIIIBInfoExceptDEF : Bool
  art27LotComposition : Bool
  art12n4cRecords : Bool
  deriving DecidableEq, Repr

/-- Source: DL 82/2017 [decreto] art. 41 n.º 2, n.º 3 (vigor 2023-11-18). Dispensations for CAC /
UE-quality suppliers limited to retail to non-professional final consumers. -/
def retailDispensations (retailProductionOnly retailMarketingOnly : Bool) : Dispensations :=
  { art21Inspection := retailProductionOnly
    annexIIIBInfoExceptDEF := retailProductionOnly || retailMarketingOnly
    art27LotComposition := retailProductionOnly
    art12n4cRecords := retailMarketingOnly }

/-! ## Art. 44 — transitional rule -/

/-- Source: DL 82/2017 [decreto] art. 44 n.º 2 (vigor 2020-09-30). Fee for assessing a request to
list traditional/regional fruit varieties: 18,00 €. -/
def traditionalVarietyFee : Cents := 1800

/-- Source: DL 82/2017 [decreto] art. 44 n.º 2 (vigor 2020-09-30). Top-up owed: none for requests
made by 2016-12-31; otherwise the shortfall against 18,00 €. -/
def feeTopUp (requested : Date) (paid : Cents) : Cents :=
  if requested ≤ ⟨2016, 12, 31⟩ then 0 else max 0 (traditionalVarietyFee - paid)

/-- Source: DL 82/2017 [decreto] art. 44 n.º 3 (vigor 2020-09-30). CAC material with non-yellow
supplier labels in use before 2020-04-01 marketable until 2021-06-30. -/
def nonYellowLabelMarketable (labelInUseSince t : Date) (yellow : Bool) : Bool :=
  decide (labelInUseSince < ⟨2020, 4, 1⟩) && !yellow && decide (t ≤ ⟨2021, 6, 30⟩)

theorem art44_label_window_closed (since : Date) (y : Bool) :
    nonYellowLabelMarketable since snapshot y = false := by
  have h : ¬ (snapshot ≤ (⟨2021, 6, 30⟩ : Date)) := by decide
  unfold nonYellowLabelMarketable; simp [h]

end Law.Acts.DL_82_2017.P007
