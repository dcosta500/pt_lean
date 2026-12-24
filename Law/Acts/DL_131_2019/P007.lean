import Law.Common

/-!
# DL 131/2019 (Regulamento de instalação e funcionamento de recipientes sob pressão), batch 007

## Articles formalized
Decreto art. 4 (entry into force 90 days after publication on 2019-08-30).
Anexo (Regulamento): 2 (scope and exclusion thresholds), 3 (numeric definitions: «usado», hot vs superheated water
generators, fluid groups), 4 (reassessment of conformity: triggers, order of steps, 15-day decision), 7 (safety valve
and pressure gauges), 9 (RSPS: prior communication, 60-day request, 15-day decision, 6-year validity, revalidation),
10 (classification of multi-compartment ESP, licensing acts, 60-day request after inspection), 11 (installation
approval), 12 (operation approval), 13 (renewal 60 days before expiry), 15 (averbamentos: 60/30-day notices, one year
of suspension), 16 (repairs and alterations), 17 (small repairs), 18 (provisional conditions, 60 days), 19 (inspection
bodies: authorisation, report deadlines 30/5/3 days), 22 (pressure test 1,25 / 1,1 × PS, 10-40 ºC, prior-test
validity 1/2/1 years), 23 (leak test), 29 (contraordenações: grave/leve), 31 (accessory sanctions, max two years),
32 (distribution of coimas 60/20/10/10).

## Modelling choices and readings
* Units: pressure in millibar, volume in millilitres (so PS × V is in 10⁻⁶ bar.L), PS × DN in millibar, power in W,
  temperatures in whole ºC. Pressure multiples (1,25 PS, 1,1 PS) are kept exact in units of 1/100 mbar.
* Day periods are calendar days via `Date.addDays`; whether another counting rule (working days) applies is not
  modelled. «anos» = same calendar day k years later (`plusYears`); «meses» = same day k months later, clamped.
* 2 n.º 2: inside each sub-item the listed limits are cumulative («com: I) ...; II) ...»). Two questions of reading are
  modelled side by side: (i) the generic limits of a) apply literally to every Recipiente/Equipamento («uma das
  seguintes condições», `inScope`), or only to those not covered by the type-specific items b)-e) (`inScopeSpecific`);
  they differ (`scope_readings_differ`). (ii) cumulative vs alternative limits (`exclusionB_alt`).
* 3 u): «fabricado há mais de seis anos» is strict (`isUsed`).
* 7 n.º 5: «sensivelmente igual ao dobro da PS» is a `Bool` input; «nunca inferior a 1,5 vezes a PS» is the hard floor.
* 9 n.º 4 / 12 n.º 5: validity is subject to art. 5 n.ºs 6-7 and, for ESP, the periods of anexo IX, neither of which is
  in this batch; the anexo IX period is a parameter, art. 5 is not modelled.
* 10 n.º 1: the ESP takes the greatest PS, the sum of the volumes, and the highest risk class of its compartments
  (classes are opaque naturals, higher = more risk; the class table is not in this batch).
* 10 n.º 5 + 13 n.º 1: a renewal request must come within 60 days after the OI inspection and at least 60 days before
  expiry, so the inspection itself must take place at least 60 days before expiry
  (`renewal_window_nonempty_iff`).
* 16 n.º 7: «como sejam» lists examples; any other impact on characteristics/performance is a `Bool` input.
* 17 n.º 2: small repairs «não sendo aplicáveis a ESP destinados a conter gases liquefeitos» is read as: for those ESP
  the small-repair regime (and its exemption from projeto) does not apply at all.
* 22 n.ºs 6-8: «há menos de um/dois anos» is strict; validity of an earlier test is in addition subject to the OI's
  appraisal and the transport responsibility statement of n.º 9 (`Bool` inputs).
* 29: the coima amounts are in the RJCE, not here; only the classification grave/leve is encoded. k) reads «não
  realização» or a delay of more than 3 months over the anexo IX deadline (`art29k_grace`).
* 32: shares in milli-percent, summing to 100 % (`art32_total`); ASAE as autuante receives 30 % (`art32_asae_self`).

## Notes (not findings)
* 2 n.º 2 b): under the cumulative reading, the exclusion of steam/superheated-water generators with «PS ≤ 0,5 bar»
  can never apply to equipment inside n.º 1, which already requires PS > 0,5 bar (`exclusionB_dead`). Harmless
  redundancy. Under the literal reading of a), b) is moreover subsumed by a) iii) whenever the content is classed as a
  group-2 vapour (`exclusionB_subsumed_by_a`); which item governs such generators is a question of reading only.
* 2 n.º 2 e) iv): piping for group-2 liquids is excluded without any limit (`group2_liquid_piping_out`).
* 11 n.º 3 lacks the final full stop in the DB text; no effect.
* 29 n.º 1 e) cites art. 12 n.º 3 (the IPQ's issue of the certificate) for operating without a valid certificate; the
  duty is clear in context, no rule changes.
* An RSPS may lawfully operate after a favourable OI inspection before the validation is even requested (9 n.ºs 1-2).

## Findings
None.

## Left out
Annex contents (documents of anexos I, III, V, VII, XII, XIII; the approval/exempt list of anexo VI; the validity
periods of anexo IX), the hazard classes of Reg. (CE) 1272/2008 (a `Bool` input), the ITC requirements, the
qualitative definitions of art. 3 not used elsewhere, and the coima amounts of the RJCE.
-/

namespace Law.Acts.DL_131_2019.P007

open Law

/-- Same calendar day `k` years later (29 February not adjusted). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same calendar day `k` months later, clamped to the end of the month. -/
def plusMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Decreto art. 4 — entry into force -/

/-- Publication date (Diário da República n.º 166/2019, Série I de 2019-08-30). -/
def publication : Date := ⟨2019, 8, 30⟩

/-- Source: DL 131/2019 [decreto] art. 4 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_date : entryIntoForce = ⟨2019, 11, 28⟩ := by decide +kernel

/-! ## Art. 2 — scope -/

inductive Kind where
  /-- recipiente sob pressão simples (DL 37/2017) -/
  | rsps
  /-- equipamento sob pressão (DL 111-D/2017) -/
  | esp
  deriving DecidableEq, Repr

inductive EspType where
  | vessel | steamOrSuperheatedWaterGenerator | hotWaterGenerator | thermalOilBoiler | piping
  deriving DecidableEq, Repr

inductive FluidGroup where
  | g1 | g2
  deriving DecidableEq, Repr

inductive Phase where
  /-- gases, gases liquefeitos e vapores -/
  | gas
  | liquid
  deriving DecidableEq, Repr

structure Equip where
  kind : Kind
  /-- RSPS destined to contain air or nitrogen -/
  airOrNitrogen : Bool
  /-- designed and built under DL 37/2017 (RSPS) / DL 111-D/2017 (ESP) or the law in force at construction, and
  covered by that act -/
  coveredByProductAct : Bool
  type : EspType
  group : FluidGroup
  phase : Phase
  psMbar : Nat
  volMl : Nat
  tsMaxC : Int
  powerW : Nat
  dn : Nat
  deriving Repr

/-- PS × V in 10⁻⁶ bar.L. -/
def Equip.psv (e : Equip) : Nat := e.psMbar * e.volMl
/-- PS × DN in millibar. -/
def Equip.psdn (e : Equip) : Nat := e.psMbar * e.dn

/-- Source: DL 131/2019 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Positive scope: RSPS for air/nitrogen and ESP for
any fluid, with PS > 0,5 bar, built under DL 37/2017 / DL 111-D/2017 or the law in force at construction. -/
def inPositiveScope (e : Equip) : Bool :=
  e.coveredByProductAct && decide (e.psMbar > 500) &&
  (match e.kind with
   | .rsps => e.airOrNitrogen
   | .esp => true)

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 a) (vigor 1900-01-01). Generic limits by fluid group and phase
(cumulative within each sub-item). -/
def exclusionA (e : Equip) : Bool :=
  match e.group, e.phase with
  | .g1, .gas => decide (e.psMbar ≤ 2000) && decide (e.psv ≤ 1000 * 1000000)
  | .g1, .liquid => decide (e.psMbar ≤ 4000) && decide (e.psv ≤ 10000 * 1000000)
  | .g2, .gas => decide (e.psMbar ≤ 4000) && decide (e.psv ≤ 3000 * 1000000)
  | .g2, .liquid => decide (e.psMbar ≤ 10000) && decide (e.psv ≤ 20000 * 1000000) && decide (e.tsMaxC ≤ 80)

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 b) (vigor 1900-01-01). Steam and superheated-water generators with
PS ≤ 0,5 bar, PS × V ≤ 200 bar.L and TSmax ≤ 110 ºC (cumulative reading). -/
def exclusionB (e : Equip) : Bool :=
  decide (e.psMbar ≤ 500) && decide (e.psv ≤ 200 * 1000000) && decide (e.tsMaxC ≤ 110)

/-- Alternative reading of 2 n.º 2 b): any one of the three limits suffices. -/
def exclusionB_alt (e : Equip) : Bool :=
  decide (e.psMbar ≤ 500) || decide (e.psv ≤ 200 * 1000000) || decide (e.tsMaxC ≤ 110)

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 c) (vigor 1900-01-01). Hot-water generators with nominal output
≤ 400 kW and PS × V ≤ 10 000 bar.L. -/
def exclusionC (e : Equip) : Bool :=
  decide (e.powerW ≤ 400000) && decide (e.psv ≤ 10000 * 1000000)

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 d) (vigor 1900-01-01). Thermal-oil boilers with PS ≤ 2 bar,
PS × V ≤ 500 bar.L and TSmax ≤ 125 ºC. -/
def exclusionD (e : Equip) : Bool :=
  decide (e.psMbar ≤ 2000) && decide (e.psv ≤ 500 * 1000000) && decide (e.tsMaxC ≤ 125)

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 e) (vigor 1900-01-01). Piping: limits on PS, PS × DN and DN by fluid
group and phase; group-2 liquids always excluded. -/
def exclusionE (e : Equip) : Bool :=
  match e.group, e.phase with
  | .g1, .gas => decide (e.psMbar ≤ 4000) && decide (e.psdn ≤ 2000 * 1000) && decide (e.dn ≤ 32)
  | .g1, .liquid => decide (e.psMbar ≤ 4000) && decide (e.psdn ≤ 2000 * 1000) && decide (e.dn ≤ 50)
  | .g2, .gas => decide (e.psMbar ≤ 4000) && decide (e.psdn ≤ 5000 * 1000) && decide (e.dn ≤ 100)
  | .g2, .liquid => true

/-- Source: DL 131/2019 [anexo] art. 2 n.º 2 b)-e) (vigor 1900-01-01). The type-specific exclusion, for ESP. -/
def exclusionByType (e : Equip) : Bool :=
  match e.kind, e.type with
  | .esp, .steamOrSuperheatedWaterGenerator => exclusionB e
  | .esp, .hotWaterGenerator => exclusionC e
  | .esp, .thermalOilBoiler => exclusionD e
  | .esp, .piping => exclusionE e
  | _, _ => false

/-- Whether the equipment is of a type with its own item b)-e). -/
def hasSpecificItem (e : Equip) : Bool :=
  e.kind == .esp && e.type != .vessel

/-- Source: DL 131/2019 [anexo] art. 2 (vigor 1900-01-01). Scope, literal reading: n.º 1 holds and none of the
conditions of n.º 2 («uma das seguintes condições») holds; a) applies to every Recipiente/Equipamento. -/
def inScope (e : Equip) : Bool :=
  inPositiveScope e && !(exclusionA e || exclusionByType e)

/-- Source: DL 131/2019 [anexo] art. 2 (vigor 1900-01-01). Scope, alternative reading: the generic limits of n.º 2 a)
apply only to equipment without its own item b)-e). -/
def inScopeSpecific (e : Equip) : Bool :=
  inPositiveScope e && !(if hasSpecificItem e then exclusionByType e else exclusionA e)

/-- Under the cumulative reading, 2 n.º 2 b) never removes anything n.º 1 would include. -/
theorem exclusionB_dead (e : Equip) (h : inPositiveScope e = true) : exclusionB e = false := by
  simp only [inPositiveScope, exclusionB, Bool.and_eq_true, decide_eq_true_eq] at *
  cases hb : decide (e.psMbar ≤ 500) <;> simp_all <;> omega

/-- Under the literal reading, b) adds nothing to a) iii) for a generator whose content is a group-2 vapour. -/
theorem exclusionB_subsumed_by_a (e : Equip) (hg : e.group = .g2) (hp : e.phase = .gas)
    (hb : exclusionB e = true) : exclusionA e = true := by
  simp only [exclusionB, exclusionA, hg, hp, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- Piping for group-2 liquids is always out of scope. -/
theorem group2_liquid_piping_out (e : Equip) (hk : e.kind = .esp) (ht : e.type = .piping)
    (hg : e.group = .g2) (hp : e.phase = .liquid) : inScope e = false ∧ inScopeSpecific e = false := by
  simp [inScope, inScopeSpecific, exclusionByType, exclusionE, hasSpecificItem, hk, ht, hg, hp]

/-- A steam generator at 3 bar with 500 L (group-2 vapour): excluded by a) iii) literally, inside scope if only b)
applies. -/
def steamGen3bar : Equip :=
  { kind := .esp, airOrNitrogen := false, coveredByProductAct := true,
    type := .steamOrSuperheatedWaterGenerator, group := .g2, phase := .gas,
    psMbar := 3000, volMl := 500000, tsMaxC := 144, powerW := 0, dn := 0 }

theorem scope_readings_differ :
    inScope steamGen3bar = false ∧ inScopeSpecific steamGen3bar = true := by decide

/-- The cumulative and alternative readings of b) differ (e.g. 1 bar, 100 L, 120 ºC). -/
theorem exclusionB_readings_differ :
    ∃ e : Equip, exclusionB e = false ∧ exclusionB_alt e = true :=
  ⟨{ steamGen3bar with psMbar := 1000, volMl := 100000, tsMaxC := 120 }, by decide⟩

/-! ## Art. 3 — numeric definitions -/

/-- Source: DL 131/2019 [anexo] art. 3 u) (vigor 1900-01-01). «Usado»: already put into service or, not in
service, manufactured more than six years ago. -/
def isUsed (putIntoService : Bool) (manufactured today : Date) : Bool :=
  putIntoService || decide (plusYears manufactured 6 < today)

inductive WaterGenerator where
  | hotWater | superheatedWater
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 3 j) k) (vigor 1900-01-01). A water generator is a hot-water generator at
≤ 110 ºC and a superheated-water generator above 110 ºC. -/
def waterGenerator (waterTempC : Int) : WaterGenerator :=
  if waterTempC ≤ 110 then .hotWater else .superheatedWater

/-- Source: DL 131/2019 [anexo] art. 3 h) i) (vigor 1900-01-01). Group 1: classified in one of the listed physical or
health hazard classes of Reg. (CE) 1272/2008, or contained at a TSmax exceeding its flash point; group 2: the rest. -/
def fluidGroup (listedHazardClass : Bool) (flashPointC : Option Int) (tsMaxC : Int) : FluidGroup :=
  if listedHazardClass || (match flashPointC with | some f => decide (tsMaxC > f) | none => false)
  then .g1 else .g2

/-! ## Art. 4 — reassessment of conformity -/

/-- Source: DL 131/2019 [anexo] art. 4 n.ºs 1-2 (vigor 1900-01-01). Reassessment is required for used equipment
(national or imported), equipment of uncertain origin, and new equipment altered after being placed on the market. -/
def needsReassessment (used uncertainOrigin newAlteredAfterMarket : Bool) : Bool :=
  used || uncertainOrigin || newAlteredAfterMarket

/-- Source: DL 131/2019 [anexo] art. 4 n.ºs 3-5 (vigor 1900-01-01). The owner's request to IPQ is admissible after a
favourable OI inspection (art. 20), with the anexo I documents and, if dimensions/configuration/performance cannot
otherwise be proven, a technical drawing validated by the OI. -/
def reassessmentRequestAdmissible (oiInspectionDone annexIDocs dimensionsProven drawingValidatedByOI : Bool) : Bool :=
  oiInspectionDone && annexIDocs && (dimensionsProven || drawingValidatedByOI)

/-- Source: DL 131/2019 [anexo] art. 4 n.º 6 (vigor 1900-01-01). The decision is communicated within 15 days. -/
def reassessmentDecisionDue (request : Date) : Date := request.addDays 15

/-- Source: DL 131/2019 [anexo] art. 4 n.º 7 (vigor 1900-01-01). Licensing may start only once the reassessment,
where required, ended with an approval of conformity. -/
def mayStartLicensing (needsReassess conformityApproved : Bool) : Bool :=
  !needsReassess || conformityApproved

/-! ## Art. 7 — safety and control accessories -/

structure SafetyValve where
  openingMbar : Nat
  suitableForFluid : Bool
  sealed : Bool
  adequateFlow : Bool
  installedPerManufacturerOutletSafe : Bool
  deriving Repr

/-- Source: DL 131/2019 [anexo] art. 7 n.º 3 (vigor 1900-01-01). The safety valve opens at a pressure not above PS,
suits the fluid, is sealed, has an adequate flow, and is properly installed with the outlet to a safe place. -/
def valveCompliant (psMbar : Nat) (v : SafetyValve) : Bool :=
  decide (v.openingMbar ≤ psMbar) && v.suitableForFluid && v.sealed && v.adequateFlow &&
    v.installedPerManufacturerOutletSafe

/-- Source: DL 131/2019 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Manometer per EN 837-1 or EN 837-3, reference accuracy class
1,6, range roughly twice PS but never below 1,5 × PS, and PS marked in red when the device allows. -/
def manometerCompliant (psMbar rangeMbar : Nat) (en837 roughlyDoublePS deviceAllowsMark redLineMarked : Bool) :
    Bool :=
  en837 && decide (2 * rangeMbar ≥ 3 * psMbar) && roughlyDoublePS && (!deviceAllowsMark || redLineMarked)

/-- Reference accuracy class of 7 n.º 5, in tenths. -/
def manometerReferenceClassTenths : Nat := 16

/-- Source: DL 131/2019 [anexo] art. 7 n.ºs 1, 2, 4 and 7 (vigor 1900-01-01). Essential accessories (safety valve or
equivalent, pressure indicator verified by legal metrology or accredited calibration) are present, unless the IPQ
dispensed with or replaced them in view of the OI report. -/
def accessoriesOk (hasSafetyValve hasPressureIndicator indicatorVerified ipqDispensed : Bool) : Bool :=
  ipqDispensed || (hasSafetyValve && hasPressureIndicator && indicatorVerified)

/-! ## Art. 9 — RSPS: validation and revalidation -/

/-- Source: DL 131/2019 [anexo] art. 9 n.º 1 (vigor 1900-01-01). An RSPS may start operating on prior communication
once it has had a favourable OI inspection. -/
def rspsMayStart (oiInspectionFavourable : Bool) : Bool := oiInspectionFavourable

/-- Source: DL 131/2019 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Validation must be requested within
60 days after the start of operation, and not before it: «60 dias, após o início do funcionamento do
RSPS». -/
def rspsValidationRequestTimely (start request : Date) : Bool :=
  decide (start ≤ request) && decide (request ≤ start.addDays 60)

/-- In operation since 1 June 2026: a request of 31 May does not count. -/
example : rspsValidationRequestTimely ⟨2026, 6, 1⟩ ⟨2026, 5, 31⟩ = false ∧
    rspsValidationRequestTimely ⟨2026, 6, 1⟩ ⟨2026, 6, 1⟩ = true := by decide +kernel

/-- Source: DL 131/2019 [anexo] art. 9 n.ºs 3 and 5 (vigor 1900-01-01). A favourable (re)validation declaration is
issued within 15 days. -/
def rspsDeclarationDue (request : Date) : Date := request.addDays 15

/-- Source: DL 131/2019 [anexo] art. 9 n.º 4 (vigor 1900-01-01). The validation declaration is valid for six years
(art. 5 n.ºs 6-7 not modelled). -/
def rspsValidationValid (issued today : Date) : Bool := decide (today < plusYears issued 6)

/-- Source: DL 131/2019 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Revalidation is needed on expiry and whenever the
RSPS changes installation site, and requires a favourable OI inspection. -/
def rspsNeedsRevalidation (issued today : Date) (siteChanged : Bool) : Bool :=
  siteChanged || !rspsValidationValid issued today

/-! ## Art. 10 — classification of ESP and licensing acts -/

structure Compartment where
  psMbar : Nat
  volMl : Nat
  /-- risk classes of the fluids in the compartment (higher = more risk) -/
  fluidClasses : List Nat
  deriving Repr

/-- Source: DL 131/2019 [anexo] art. 10 n.º 2 (vigor 1900-01-01). A compartment with several fluids is classified by
the fluid of highest risk class. -/
def compartmentClass (c : Compartment) : Nat := c.fluidClasses.foldl max 0

/-- Source: DL 131/2019 [anexo] art. 10 n.º 1 (vigor 1900-01-01). A multi-compartment ESP is classified with the
greatest PS, the sum of the volumes, and the highest class among its compartments. -/
def espClassification (cs : List Compartment) : Nat × Nat × Nat :=
  (cs.foldl (fun a c => max a c.psMbar) 0, cs.foldl (fun a c => a + c.volMl) 0,
   cs.foldl (fun a c => max a (compartmentClass c)) 0)

inductive LicensingAct where
  | installationApproval | operationApproval | operationRenewal
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 10 n.ºs 3-4 (vigor 1900-01-01). The main licensing acts; installation approval
only when applicable (anexo VI); installation and operation requests may be filed together. -/
def requiredActs (installationApprovalApplies : Bool) : List LicensingAct :=
  (if installationApprovalApplies then [.installationApproval] else []) ++ [.operationApproval]

/-- Source: DL 131/2019 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Operation approval or renewal must be requested
within 60 days after the OI inspection (day numbers). -/
def requestAfterInspectionTimely (inspDay reqDay : Nat) : Bool :=
  decide (inspDay ≤ reqDay) && decide (reqDay ≤ inspDay + 60)

/-! ## Art. 11 — installation approval -/

/-- Source: DL 131/2019 [anexo] art. 11 n.ºs 1-2 and 5 (vigor 1900-01-01). Installation approval can be granted when
anexo VI subjects the ESP to it, the request carries the anexo V documents, the project is by a qualified engineer or
engineering technician, and the OI verification is favourable. -/
def installationApprovable (subjectPerAnnexVI annexVDocs projectByQualifiedEngineer oiFavourable : Bool) : Bool :=
  subjectPerAnnexVI && annexVDocs && projectByQualifiedEngineer && oiFavourable

/-- Source: DL 131/2019 [anexo] art. 11 n.º 3 (vigor 1900-01-01). A favourable declaration is issued within 30 days. -/
def installationDecisionDue (request : Date) : Date := request.addDays 30

/-- Source: DL 131/2019 [anexo] art. 11 n.º 4 (vigor 1900-01-01). A new installation approval is needed on a change of
site or of location within the same installation. -/
def needsNewInstallationApproval (siteChanged locationWithinInstallationChanged : Bool) : Bool :=
  siteChanged || locationWithinInstallationChanged

/-! ## Art. 12 — operation approval -/

/-- Source: DL 131/2019 [anexo] art. 12 n.ºs 1-2 (vigor 1900-01-01). Operation approval needs the anexo VII documents
and a favourable OI inspection of the installation and the ESP. -/
def operationApprovable (annexVIIDocs oiFavourable : Bool) : Bool := annexVIIDocs && oiFavourable

/-- Source: DL 131/2019 [anexo] art. 12 n.º 3 (vigor 1900-01-01). The certificate is issued within 30 days. -/
def operationDecisionDue (request : Date) : Date := request.addDays 30

/-- Source: DL 131/2019 [anexo] art. 12 n.ºs 4-5 (vigor 1900-01-01). The approval lapses on a change of site and at
the end of the anexo IX period (a parameter, in years). -/
def operationApprovalValid (issued today : Date) (annexIXYears : Nat) (siteChanged : Bool) : Bool :=
  !siteChanged && decide (today < plusYears issued annexIXYears)

/-! ## Art. 13 — renewal -/

/-- Source: DL 131/2019 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Renewal must be requested at least 60 days before
the end of the current approval (day numbers). -/
def renewalBeforeExpiryTimely (reqDay expiryDay : Nat) : Bool := decide (reqDay + 60 ≤ expiryDay)

/-- Source: DL 131/2019 [anexo] art. 13 n.ºs 1-2 (vigor 1900-01-01), with art. 10 n.º 5. A renewal request is timely
when made within 60 days after a favourable OI inspection and at least 60 days before expiry. -/
def renewalTimely (inspDay reqDay expiryDay : Nat) : Bool :=
  requestAfterInspectionTimely inspDay reqDay && renewalBeforeExpiryTimely reqDay expiryDay

/-- Source: DL 131/2019 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The renewal certificate is issued within 30 days. -/
def renewalDecisionDue (request : Date) : Date := request.addDays 30

/-- A timely renewal request exists iff the OI inspection takes place at least 60 days before expiry. -/
theorem renewal_window_nonempty_iff (insp expiry : Nat) :
    (∃ r, renewalTimely insp r expiry = true) ↔ insp + 60 ≤ expiry := by
  simp only [renewalTimely, requestAfterInspectionTimely, renewalBeforeExpiryTimely, Bool.and_eq_true,
    decide_eq_true_eq]
  constructor
  · rintro ⟨r, ⟨h1, _⟩, h3⟩; omega
  · intro h; exact ⟨insp, ⟨Nat.le_refl _, by omega⟩, by omega⟩

/-! ## Art. 15 — averbamentos -/

inductive Endorsement where
  | holderNameOrOwnership | userChange | temporarySuspension | permanentWithdrawal
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 15 n.ºs 1-2 (vigor 1900-01-01). Each situation of n.º 1 must be notified to the
IPQ within 60 days of its occurrence. -/
def endorsementNoticeTimely (_ : Endorsement) (occurrence notice : Date) : Bool :=
  decide (notice ≤ occurrence.addDays 60)

/-- Source: DL 131/2019 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Return to service after a temporary suspension must
be notified within 30 days. -/
def reentryNoticeTimely (reentry notice : Date) : Bool := decide (notice ≤ reentry.addDays 30)

/-- Source: DL 131/2019 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Return to service requires revalidation (RSPS,
art. 9) or renewal (ESP, art. 13) if more than one year has elapsed since the suspension. -/
def reentryNeedsRelicensing (suspension reentry : Date) : Bool := decide (plusYears suspension 1 < reentry)

/-- Source: DL 131/2019 [anexo] art. 15 n.º 4 (vigor 1900-01-01). After permanent withdrawal, any further use needs a
new licensing process preceded by a reassessment of conformity. -/
def useAfterWithdrawalAllowed (newLicensing reassessmentApproved : Bool) : Bool :=
  newLicensing && reassessmentApproved

/-! ## Art. 16 — repairs and alterations -/

structure Alteration where
  oldPs : Nat
  newPs : Nat
  oldVol : Nat
  newVol : Nat
  oldHeatingSurface : Nat
  newHeatingSurface : Nat
  oldFluidRisk : Nat
  newFluidRisk : Nat
  /-- any other implication on characteristics and performance -/
  otherImpact : Bool
  deriving Repr

/-- Source: DL 131/2019 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Alterations raising PS, volume, heating surface or
fluid risk (or otherwise affecting characteristics/performance) require reassessment under art. 4. -/
def alterationNeedsReassessment (a : Alteration) : Bool :=
  decide (a.newPs > a.oldPs) || decide (a.newVol > a.oldVol) ||
    decide (a.newHeatingSurface > a.oldHeatingSurface) || decide (a.newFluidRisk > a.oldFluidRisk) || a.otherImpact

/-- Source: DL 131/2019 [anexo] art. 16 n.ºs 1-3 and 5 (vigor 1900-01-01). A repair/alteration may proceed to
operation when the entity has the means and qualified staff (certified welders), the project by a mechanical engineer
was approved by the OI, and the OI approved the execution (including a final pressure test). -/
def repairCompliant (entityQualified projectByMechEngineer projectApprovedByOI executionApprovedByOI : Bool) : Bool :=
  entityQualified && projectByMechEngineer && projectApprovedByOI && executionApprovedByOI

/-- Source: DL 131/2019 [anexo] art. 16 n.º 4 (vigor 1900-01-01). The OI communicates project approval within 30 days. -/
def projectApprovalDue (submission : Date) : Date := submission.addDays 30

/-- Source: DL 131/2019 [anexo] art. 16 n.º 6 (vigor 1900-01-01). The OI delivers its conclusive report within
15 days, with a copy to the IPQ. -/
def repairReportDue (assessment : Date) : Date := assessment.addDays 15

/-- Source: DL 131/2019 [anexo] art. 16 n.º 8 (vigor 1900-01-01). A change of energy source makes the alteration
process cover both the ESP and its installation. -/
def alterationCoversInstallation (energySourceChanged installationOtherwiseAltered : Bool) : Bool :=
  energySourceChanged || installationOtherwiseAltered

/-! ## Art. 17 — small repairs -/

inductive RepairWork where
  | smallBodyCracks
  | thicknessRestoration (sameQualityFiller noHeatTreatment : Bool)
  | nozzleCracks
  | nozzleReplacement (sameMaterialDiameterThickness : Bool) (dn : Nat) (noReinforcementPlate noHeatTreatment : Bool)
  | heatTubeReplacement (replaced total : Nat)
  | expandedTubeSealing
  | other
  deriving Repr

/-- Source: DL 131/2019 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The list of small repairs with their conditions
(DN ≤ 100, up to 10 % of heat-transfer tubes). -/
def isSmallRepairWork : RepairWork → Bool
  | .smallBodyCracks => true
  | .thicknessRestoration q h => q && h
  | .nozzleCracks => true
  | .nozzleReplacement s dn p h => s && decide (dn ≤ 100) && p && h
  | .heatTubeReplacement r t => decide (10 * r ≤ t)
  | .expandedTubeSealing => true
  | .other => false

/-- Source: DL 131/2019 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The small-repair regime (exempt from projeto) does
not apply to ESP for liquefied gases. -/
def smallRepairRegimeApplies (w : RepairWork) (liquefiedGasESP : Bool) : Bool :=
  isSmallRepairWork w && !liquefiedGasESP

/-- Source: DL 131/2019 [anexo] art. 17 n.ºs 2-4 (vigor 1900-01-01), with art. 16. Small repairs need OI approval and
a qualified entity but no projeto; other works follow art. 16. -/
def repairWorkCompliant (w : RepairWork) (liquefiedGasESP entityQualified projectOk oiApproved : Bool) : Bool :=
  entityQualified && oiApproved && (smallRepairRegimeApplies w liquefiedGasESP || projectOk)

/-- Source: DL 131/2019 [anexo] art. 17 n.º 3 (vigor 1900-01-01). The OI report is delivered within 15 days. -/
def smallRepairReportDue (assessment : Date) : Date := assessment.addDays 15

theorem small_repair_tube_cliff :
    isSmallRepairWork (.heatTubeReplacement 10 100) = true ∧
    isSmallRepairWork (.heatTubeReplacement 11 100) = false := by decide

/-! ## Art. 18 — provisional conditions -/

/-- Source: DL 131/2019 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Provisional installation and operation for
maintenance, repair or emergency consumption, for at most 60 days, after a favourable extraordinary OI inspection. -/
def provisionalAllowed (purposeQualifies oiExtraordinaryFavourable : Bool) (start stop : Date) : Bool :=
  purposeQualifies && oiExtraordinaryFavourable && decide (stop ≤ start.addDays 60)

/-- Source: DL 131/2019 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The IPQ declaration is issued within 10 days. -/
def provisionalDecisionDue (request : Date) : Date := request.addDays 10

/-! ## Art. 19 — inspection bodies -/

/-- Source: DL 131/2019 [anexo] art. 19 n.ºs 1, 2, 4 and 5 (vigor 1900-01-01). An OI may act if accredited under
NP EN ISO/IEC 17020 (type A), authorised by the IPQ and not revoked/suspended; for reassessment its staff also needs
conformity-assessment knowledge. -/
def oiMayAct (accredited17020TypeA ipqAuthorised revokedOrSuspended forReassessment staffHasModuleKnowledge : Bool) :
    Bool :=
  accredited17020TypeA && ipqAuthorised && !revokedOrSuspended && (!forReassessment || staffHasModuleKnowledge)

inductive InspectionType where
  | initial | periodic | intercalar | extraordinary
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 19 n.º 6 (vigor 1900-01-01). Report to the applicant within 30 days of the
inspection, 5 days for an extraordinary inspection. -/
def reportToApplicantDays : InspectionType → Nat
  | .extraordinary => 5
  | _ => 30

/-- Source: DL 131/2019 [anexo] art. 19 n.ºs 7 and 9 (vigor 1900-01-01). Days within which the OI must send the
report to the IPQ: 3 days for an unfavourable conclusive result endangering safety (not for initial inspections),
otherwise 30 days for intercalar inspections, otherwise no duty. -/
def reportToIPQDays (t : InspectionType) (unfavourableSafety : Bool) : Option Nat :=
  if unfavourableSafety && t != .initial then some 3
  else if t == .intercalar then some 30
  else none

/-- Source: DL 131/2019 [anexo] art. 19 n.º 10 (vigor 1900-01-01). Reports are archived at least for the periodic
inspection interval. -/
def archiveSufficient (archiveYears periodicIntervalYears : Nat) : Bool := decide (periodicIntervalYears ≤ archiveYears)

/-- An initial inspection with an unfavourable result never triggers the 3-day report to the IPQ. -/
theorem initial_unfavourable_no_ipq_report : reportToIPQDays .initial true = none := by decide

/-! ## Art. 22 — pressure test -/

/-- Source: DL 131/2019 [anexo] art. 22 n.ºs 1-3 (vigor 1900-01-01). A pneumatic test is allowed only if the ESP
tolerates no trace of liquid and the gas is not of group 1 (unless the OI deems it technically viable and safe). -/
def pneumaticAllowed (noLiquidTolerated : Bool) (gas : FluidGroup) (oiDeemsSafe : Bool) : Bool :=
  noLiquidTolerated && (gas == .g2 || oiDeemsSafe)

/-- Source: DL 131/2019 [anexo] art. 22 n.ºs 1 and 3 (vigor 1900-01-01). Test pressure in 1/100 mbar: 1,25 × PS
(hydraulic) or 1,1 × PS (pneumatic). -/
def testPressureCentiMbar (psMbar : Nat) (pneumatic : Bool) : Nat :=
  if pneumatic then 110 * psMbar else 125 * psMbar

/-- Source: DL 131/2019 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Fluid temperature between 10 ºC and 40 ºC. -/
def testTemperatureOk (c : Int) : Bool := decide (10 ≤ c) && decide (c ≤ 40)

/-- Source: DL 131/2019 [anexo] art. 22 n.º 5 (vigor 1900-01-01). The OI may replace the pressure test by a justified
alternative PIE with NDT and leak test, except for steam generators and similar. -/
def alternativePIEAllowed (steamGeneratorOrSimilar justifiedByOI : Bool) : Bool :=
  !steamGeneratorOrSimilar && justifiedByOI

inductive PriorTest where
  | reassessment | manufacture | offSiteRepair
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 22 n.ºs 6-9 (vigor 1900-01-01). An earlier pressure test counts for the
installation inspection if made less than 1 year (reassessment, off-site repair) or 2 years (manufacture, absent
justified safety reasons) before, subject to OI appraisal and a transport/handling responsibility statement. -/
def priorTestCounts (k : PriorTest) (tested today : Date) (oiAccepts responsibilityStatement safetyReasons : Bool) :
    Bool :=
  oiAccepts && responsibilityStatement &&
  (match k with
   | .reassessment => decide (today < plusYears tested 1)
   | .offSiteRepair => decide (today < plusYears tested 1)
   | .manufacture => !safetyReasons && decide (today < plusYears tested 2))

/-! ## Art. 23 — leak test -/

/-- Source: DL 131/2019 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Leak test at the maximum service pressure plus
10 %, capped at PS (in 1/100 mbar). -/
def leakTestCentiMbar (maxServiceMbar psMbar : Nat) : Nat := min (110 * maxServiceMbar) (100 * psMbar)

/-- The leak test never exceeds PS, and stays strictly below both pressure-test levels when PS > 0. -/
theorem leak_below_pressure_tests (s ps : Nat) (h : 0 < ps) :
    leakTestCentiMbar s ps ≤ 100 * ps ∧
    leakTestCentiMbar s ps < testPressureCentiMbar ps true ∧
    testPressureCentiMbar ps true < testPressureCentiMbar ps false := by
  simp only [leakTestCentiMbar, testPressureCentiMbar, if_true, Bool.false_eq_true, if_false]
  omega

/-! ## Art. 29 — contraordenações -/

inductive Infraction where
  | g_a | g_b | g_c | g_d | g_e | g_f | g_g | g_h | g_i | g_j | g_k
  | l_a | l_b
  deriving DecidableEq, Repr

inductive Severity where
  | grave | leve
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 29 n.ºs 1-2 (vigor 2021-07-28). Classification under the RJCE; 1 c) and g) are
revoked (none). -/
def severity : Infraction → Option Severity
  | .g_c | .g_g => none
  | .l_a | .l_b => some .leve
  | _ => some .grave

/-- Source: DL 131/2019 [anexo] art. 29 n.º 1 k) (vigor 2021-07-28). Intercalar inspections not carried out, or
carried out more than 3 months after the anexo IX deadline. -/
def art29k (due : Date) (doneOn : Option Date) : Bool :=
  match doneOn with
  | none => true
  | some d => decide (plusMonths due 3 < d)

/-- Source: DL 131/2019 [anexo] art. 29 n.º 2 b) (vigor 2021-07-28). Late endorsement or re-entry notices, or
non-return of the plate after withdrawal (art. 15 n.ºs 2-4), are leve. -/
def art29_2b (endorsementLate reentryLate withdrawalBreach : Bool) : Option Severity :=
  if endorsementLate || reentryLate || withdrawalBreach then severity .l_b else none

/-- Source: DL 131/2019 [anexo] art. 29 n.º 5 (vigor 2021-07-28). Attempt and negligence are punishable under the
RJCE. -/
def punishableForm (intentional attempt negligent : Bool) : Bool := intentional || attempt || negligent

/-- A delay of up to 3 months on an intercalar inspection is not an infraction under k). -/
theorem art29k_grace : art29k ⟨2024, 1, 31⟩ (some ⟨2024, 4, 30⟩) = false ∧
    art29k ⟨2024, 1, 31⟩ (some ⟨2024, 5, 1⟩) = true := by decide

/-! ## Art. 31 — accessory sanctions -/

inductive AccessorySanction where
  | lossOfPublicSubsidies | closureOfPremises
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 31 (vigor 1900-01-01). Accessory sanctions go with a coima, according to
gravity and fault, and last at most two years from the final conviction. -/
def accessorySanctionOk (_ : AccessorySanction) (withCoima : Bool) (finalDecision stop : Date) : Bool :=
  withCoima && decide (stop ≤ plusYears finalDecision 2)

/-! ## Art. 32 — distribution of coimas -/

inductive Beneficiary where
  | state | asae | autuante | ipq
  deriving DecidableEq, Repr

/-- Source: DL 131/2019 [anexo] art. 32 (vigor 1900-01-01). Shares in milli-percent: 60 % State, 20 % ASAE, 10 % the
entity that raised the auto de notícia, 10 % IPQ. -/
def share : Beneficiary → Rate
  | .state => 60000
  | .asae => 20000
  | .autuante => 10000
  | .ipq => 10000

theorem art32_total : share .state + share .asae + share .autuante + share .ipq = 100000 := by decide

/-- When ASAE raised the auto de notícia it receives 30 %. -/
theorem art32_asae_self : share .asae + share .autuante = 30000 := by decide

end Law.Acts.DL_131_2019.P007
