import Law.Common
import Law.Prazos.Counting

/-!
# Varios — batch 1926

## Articles formalized
* Portaria 8/2014 [anexo] arts. 11, 14, 18 (obstetrics and neonatology units: licensing documents and the
  60-day staff-list deadline; staffing per shift; construction dimensions). Art. 2 (unit types) is read
  from the DB for the unit typology that art. 14 n.º 7 cites.
* Portaria 268/2015 [decreto] arts. 5, 10, 14, 16, 18, 19, 22 (PDR 2020 animal genetic programmes:
  duration, obligations and deadlines, application decision deadlines, acceptance, reports, payment
  requests and advances, control window).
* Portaria 267/2018 [corpo] art. 20 (entry into force 10 days after publication on 2018-09-20).
* Portaria 126/2018 [corpo] arts. 3, 9, 18, 19, 20, 25, 26 (MCDT prescriptions: small provider and
  system-failure definitions, 12-month validity, invoicing and conformity deadlines, lost prescriptions,
  regulation deadlines, transitional adaptation).
* Portaria 138/2020 [corpo] arts. 1–4 (2020 collector coins: list, face values, technical specifications,
  issue limits).

## Left out
Nothing triaged.

## Modelling choices and readings
* Lengths in centimetres, masses in milligrams, diameters in tenths of a millimetre, money in cents,
  fineness/tolerances in milli-percent (`Rate`).
* Calendar-day periods use `Date.addDays`; month/year periods use `addMonths` (same day k months later,
  clamped to the month's last day). Working-day periods ("dias úteis", Portaria 268/2015 arts. 14, 16)
  are given as counts of working days elapsed (the calendar is left to the caller).
* Judgment facts ("casos excecionais e devidamente justificados", "motivo justificado", "se aplicável")
  are `Bool` inputs.
* Portaria 8/2014 art. 14 n.ºs 3/4 a) ii) "dois enfermeiros especialistas ... por cada 1000 partos por ano"
  is read as 2 per started thousand births (ceiling). The floor reading would require zero such nurses in
  a unit with fewer than 1000 births a year; `smoNursesRequired_readings_differ` shows the readings differ there. "dois enfermeiros ... numa proporção não inferior a um enfermeiro por cada quatro [dois]
  recém-nascidos" is max 2 ⌈n/4⌉ (⌈n/2⌉). "Obstetras" are specialists; "internos" are counted apart.
  N.º 5 ("4 médicos da especialidade ..., sendo pelo menos dois especialistas") counts specialists plus
  interns of the specialty.
* Portaria 8/2014 art. 14 n.º 4 c) "pelo menos 70 % dos enfermeiros com 2 ou mais anos de experiência"
  is `10·experienced ≥ 7·nurses` (exact).
* Portaria 126/2018 art. 9: a line is valid from the issue date through the same day 12 months later.
* Portaria 126/2018 art. 25 gives no trigger for its periods; the start date is a parameter.
* Portaria 268/2015 art. 19 n.º 2 "cinco pedidos de pagamento anuais": whether the advance of n.º 3
  counts among the five is not said; the advance is counted (parameterised by the caller's count).
* Portaria 268/2015 art. 19 n.º 6 "até seis meses antes da ... data de encerramento" is
  counted back from the closure (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or
  the end of that month.
* Portaria 138/2020 art. 4: a mintage is lawful when the total face value of all coins minted does not
  exceed the limit and each proof count is within its cap.

## Theorems
* `nuclear_alternatives_overlap`, `exceptional_extended_meets_nuclear`,
  `exceptional_extended_below_regular` (Portaria 8/2014 art. 14 n.ºs 3–5).
* `icu_small_team_all_experienced` (art. 14 n.º 4 c): with at most 3 nurses on shift, all must have
  2+ years' experience), `icu_ratio_dominates_intermediate`, `smoNursesRequired_readings_differ`.
* `communication_within_65` (Portaria 268/2015 art. 14).
* `art4_variants_have_specs`, `limits_multiple_of_face`, `proofs_within_limit`,
  `ceuta_sardinha_limit_exhausted_by_proofs` (Portaria 138/2020 arts. 2–4).

## Findings
None.

## Notes (not findings)
* Portaria 8/2014 art. 14 n.º 4 b) ii) "um ideles" is a typo for "um deles".
* Portaria 8/2014 art. 18 n.º 16 (room doors 1,10 m) and n.º 11 (doors of "salas" used for stretchers and
  beds, 1,40 m) are separate predicates; a ward door actually used for bed passage would plausibly have
  to meet both, but the text does not say so.
* Portaria 268/2015: the extension of the art. 10 n.º 1 n) deadline is granted by the "gestor" (n.º 2),
  that of the art. 19 n.º 4 deadline by the IFAP (n.º 5); both are modelled as given.
* Portaria 138/2020 art. 2 n.º 7 says coins are minted in normal and proof finish, but art. 3 gives only
  proof specifications for the € 1,50 and € 10 coins (f, g), and their art. 4 limits equal exactly the
  face value of the authorised proof coins (`ceuta_sardinha_limit_exhausted_by_proofs`): those two are
  proof-only. Art. 4 f), g) omit "dentro deste limite" but the numbers fit.
* Portaria 138/2020 art. 3 n.º 4 speaks of "a moeda" of € 7,50 in the singular although art. 2 n.º 2
  gives that value to two coins (a, c); harmless.
* Portaria 126/2018 art. 26 n.º 1 only keeps the Despacho 8018/2017 requisition models in force
  transitionally (reference); n.º 2 is formalized.
-/

namespace Law.Acts.Varios.P1926

open Law
open Law.Prazos (mesesAntes)

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The given day of the month following that of `t`. -/
def dayOfNextMonth (t : Date) (d : Nat) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, d⟩ else ⟨t.y, t.m + 1, d⟩

/-- Ceiling division. -/
def ceilDiv (n k : Nat) : Nat := (n + k - 1) / k

/-! ## Portaria 8/2014 — obstetrics and neonatology units -/

/-- Source: Portaria 8/2014 [anexo] art. 2 (vigor 1900-01-01). Unit types: a) no open emergency (low risk, > 34 weeks); b) open emergency with core team (> 32 weeks); c) open emergency with extended team (any gestational age). -/
inductive UnitType
  | noEmergency
  | coreTeam
  | extendedTeam
  deriving DecidableEq, Repr

/-- Source: Portaria 8/2014 [anexo] art. 2 (vigor 1900-01-01). Minimum gestational age (weeks, exclusive) admitted by each unit type; `none` = any age. -/
def minGestationWeeksExclusive : UnitType → Option Nat
  | .noEmergency => some 34
  | .coreTeam => some 32
  | .extendedTeam => none

/-- Source: Portaria 8/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Documents instructing a licensing application, a)–f). -/
structure LicensingDocs where
  identification : Bool        -- a) NIPC card, or ID card and taxpayer card
  staffListCommitment : Bool   -- b) commitment to deliver the staff list within 60 days of the licence
  descriptiveReport : Bool     -- c) memória descritiva + final project drawings, signed
  useAuthorisation : Bool      -- d) municipal use authorisation
  fireSafetyCertificate : Bool -- e) ANPC fire-safety certificate or equivalent
  commercialRegistry : Bool    -- f) updated commercial registry certificate

/-- Source: Portaria 8/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The application is fully instructed only with all six documents. -/
def LicensingDocs.complete (d : LicensingDocs) : Bool :=
  d.identification && d.staffListCommitment && d.descriptiveReport && d.useAuthorisation &&
  d.fireSafetyCertificate && d.commercialRegistry

/-- Source: Portaria 8/2014 [anexo] art. 11 n.º 1 b) (vigor 1900-01-01). Last day to deliver the nominal staff list: 60 days from the date of the operating licence. -/
def staffListDeadline (licence : Date) : Date := licence.addDays 60

/-- Source: Portaria 8/2014 [anexo] art. 11 n.ºs 2-3 (vigor 1900-01-01). Documents the unit must keep on file; n.º 3 items only if applicable; n.º 3 a) is dispensed with an updated use authorisation. -/
structure ArchiveDocs where
  wasteContract : Bool             -- n.º 2 a)
  antistaticFloorReport : Bool     -- n.º 2 b)
  electricalLicenceApplicable : Bool
  electricalLicence : Bool         -- n.º 3 a)
  updatedUseAuthorisation : Bool
  electricalResponsibilityApplicable : Bool
  electricalResponsibility : Bool  -- n.º 3 b)
  gasApplicable : Bool
  gasCertificate : Bool            -- n.º 3 c)
  waterApplicable : Bool
  waterControl : Bool              -- n.º 3 d)
  medicalGasApplicable : Bool
  medicalGasCertificate : Bool     -- n.º 3 e)
  hvacApplicable : Bool
  energyCertificate : Bool         -- n.º 3 f)

/-- Source: Portaria 8/2014 [anexo] art. 11 n.ºs 2-3 (vigor 1900-01-01). Archive compliance. -/
def ArchiveDocs.compliant (a : ArchiveDocs) : Bool :=
  a.wasteContract && a.antistaticFloorReport &&
  (!a.electricalLicenceApplicable || a.electricalLicence || a.updatedUseAuthorisation) &&
  (!a.electricalResponsibilityApplicable || a.electricalResponsibility) &&
  (!a.gasApplicable || a.gasCertificate) &&
  (!a.waterApplicable || a.waterControl) &&
  (!a.medicalGasApplicable || a.medicalGasCertificate) &&
  (!a.hvacApplicable || a.energyCertificate)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Staff of a unit without open emergency during labour. -/
structure NoEmergencyStaff where
  obstetricianPresent : Nat
  neonatalPaediatricianPresent : Nat
  obstetricianOnCall : Nat      -- second obstetrician, "em regime de prevenção"
  anaesthetistOnCall : Nat
  smoNurse : Nat                -- specialist in maternal and obstetric health
  sipNurse : Nat                -- specialist in child and paediatric health

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Mandatory requirements for units without open emergency. -/
def NoEmergencyStaff.ok (s : NoEmergencyStaff) : Bool :=
  1 ≤ s.obstetricianPresent && 1 ≤ s.neonatalPaediatricianPresent &&
  1 ≤ s.obstetricianOnCall && 1 ≤ s.anaesthetistOnCall && 1 ≤ s.smoNurse && 1 ≤ s.sipNurse

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 3 a) i) (vigor 1900-01-01). Core team emergency obstetricians: three obstetricians, or two obstetricians and one obstetrics intern. -/
def coreObstetricsOk (obstetricians interns : Nat) : Bool :=
  3 ≤ obstetricians || (2 ≤ obstetricians && 1 ≤ interns)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 4 a) i) (vigor 1900-01-01). Extended team emergency obstetricians: five obstetricians, or three obstetricians and two interns. -/
def extendedObstetricsRegularOk (obstetricians interns : Nat) : Bool :=
  5 ≤ obstetricians || (3 ≤ obstetricians && 2 ≤ interns)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Exceptional, transitional and justified case: 4 doctors of obstetrics and gynaecology, at least two of them specialists. -/
def extendedObstetricsExceptionalOk (justified : Bool) (obstetricians interns : Nat) : Bool :=
  justified && 4 ≤ obstetricians + interns && 2 ≤ obstetricians

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 3 a) ii), 4 a) ii) (vigor 1900-01-01). SMO specialist nurses in the emergency service: two per (started) 1000 births a year. -/
def smoNursesRequired (birthsPerYear : Nat) : Nat := 2 * ceilDiv birthsPerYear 1000

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 3 a) ii), 4 a) ii) (vigor 1900-01-01). Alternative (floor) reading: two per completed 1000 births. -/
def smoNursesRequiredFloor (birthsPerYear : Nat) : Nat := 2 * (birthsPerYear / 1000)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 3 b) ii), 4 b) ii) (vigor 1900-01-01). Intermediate neonatal care nurses: at least two, and at least one per four newborns. -/
def intermediateNursesRequired (newborns : Nat) : Nat := max 2 (ceilDiv newborns 4)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 4 c) ii) (vigor 1900-01-01). Neonatal intensive care nurses: at least two, and at least one per two newborns. -/
def icuNursesRequired (newborns : Nat) : Nat := max 2 (ceilDiv newborns 2)

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 4 c) ii) (vigor 1900-01-01). At least 70 % of the ICU nurses on each shift have 2 or more years of neonatal experience. -/
def icuExperienceOk (nurses experienced : Nat) : Bool := 7 * nurses ≤ 10 * experienced

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 3-4 (vigor 1900-01-01). Staff physically present on one shift of a unit with open emergency. -/
structure EmergencyShift where
  obstetricians : Nat
  interns : Nat
  neonatalPaediatricianER : Nat
  anaesthetistER : Nat
  smoNursesER : Nat
  -- intermediate neonatal care
  paediatricianIMC : Nat
  newbornsIMC : Nat
  nursesIMC : Nat
  sipNursesIMC : Nat
  -- intensive neonatal care (extended team only)
  paediatricianICU : Nat
  newbornsICU : Nat
  nursesICU : Nat
  sipNursesICU : Nat
  experiencedNursesICU : Nat

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 3 b), 4 b) (vigor 1900-01-01). Intermediate neonatal care staffing. -/
def EmergencyShift.imcOk (s : EmergencyShift) : Bool :=
  1 ≤ s.paediatricianIMC && intermediateNursesRequired s.newbornsIMC ≤ s.nursesIMC && 1 ≤ s.sipNursesIMC

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Per-shift requirements of a core-team unit. -/
def EmergencyShift.coreOk (s : EmergencyShift) (birthsPerYear : Nat) : Bool :=
  coreObstetricsOk s.obstetricians s.interns && 1 ≤ s.neonatalPaediatricianER && 1 ≤ s.anaesthetistER &&
  smoNursesRequired birthsPerYear ≤ s.smoNursesER && s.imcOk

/-- Source: Portaria 8/2014 [anexo] art. 14 n.ºs 4-5 (vigor 1900-01-01). Per-shift requirements of an extended-team unit (n.º 5 exception for the obstetric team). -/
def EmergencyShift.extendedOk (s : EmergencyShift) (birthsPerYear : Nat) (exceptionJustified : Bool) : Bool :=
  (extendedObstetricsRegularOk s.obstetricians s.interns ||
    extendedObstetricsExceptionalOk exceptionJustified s.obstetricians s.interns) &&
  1 ≤ s.neonatalPaediatricianER && 1 ≤ s.anaesthetistER &&
  smoNursesRequired birthsPerYear ≤ s.smoNursesER && s.imcOk &&
  1 ≤ s.paediatricianICU && icuNursesRequired s.newbornsICU ≤ s.nursesICU && 1 ≤ s.sipNursesICU &&
  icuExperienceOk s.nursesICU s.experiencedNursesICU

/-- Source: Portaria 8/2014 [anexo] art. 14 n.º 7 (vigor 1900-01-01). Annual activity of the neonatal ICU of an art. 2 c) unit: at least 100 admissions and at least 25 newborns under 1500 g. -/
def icuActivityOk (u : UnitType) (admissions under1500g : Nat) : Bool :=
  match u with
  | .extendedTeam => 100 ≤ admissions && 25 ≤ under1500g
  | _ => true

theorem nuclear_alternatives_overlap : coreObstetricsOk 3 0 = true ∧ coreObstetricsOk 2 1 = true ∧
    coreObstetricsOk 2 0 = false := by decide

/-- The n.º 5 exceptional extended team always meets the core-team (n.º 3) obstetric minimum. -/
theorem exceptional_extended_meets_nuclear (j : Bool) (o i : Nat)
    (h : extendedObstetricsExceptionalOk j o i = true) : coreObstetricsOk o i = true := by
  simp [extendedObstetricsExceptionalOk, coreObstetricsOk] at *
  omega

/-- The n.º 5 exception admits teams (2 specialists + 2 interns) below the regular n.º 4 minimum. -/
theorem exceptional_extended_below_regular :
    extendedObstetricsExceptionalOk true 2 2 = true ∧ extendedObstetricsRegularOk 2 2 = false := by decide

/-- With at most three ICU nurses on shift, the 70 % rule requires every one to be experienced. -/
theorem icu_small_team_all_experienced (n e : Nat) (hn : n ≤ 3) (h : icuExperienceOk n e = true) :
    n ≤ e := by
  simp [icuExperienceOk] at h
  omega

theorem icu_ratio_dominates_intermediate (n : Nat) :
    intermediateNursesRequired n ≤ icuNursesRequired n := by
  unfold intermediateNursesRequired icuNursesRequired ceilDiv
  have : (n + 4 - 1) / 4 ≤ (n + 2 - 1) / 2 := by omega
  omega

/-- The ceiling and floor readings of "dois ... por cada 1000 partos" differ exactly below 1000 births
(and at every non-multiple of 1000); below 1000 the floor reading requires none. -/
theorem smoNursesRequired_readings_differ (b : Nat) (h1 : 0 < b) (h2 : b < 1000) :
    smoNursesRequiredFloor b = 0 ∧ smoNursesRequired b = 2 := by
  unfold smoNursesRequiredFloor smoNursesRequired ceilDiv
  constructor <;> omega

/-- Source: Portaria 8/2014 [anexo] art. 18 n.ºs 8-17 (vigor 1900-01-01). Measured dimensions of a unit (centimetres). -/
structure Building where
  stretcherStairsWidth : Option Nat  -- n.º 8: stairs where stretchers must circulate in emergencies
  corridorClearHeight : Nat          -- n.º 9
  bedCorridorWidth : Nat             -- n.º 10
  passingBays : Bool                 -- n.º 10: bays allowing beds to cross
  stretcherDoorWidth : Nat           -- n.º 11: narrowest door of rooms used for stretchers/beds
  levelAccess : Bool                 -- n.º 12
  floors : Nat                       -- n.º 12
  bedLift : Option (Nat × Nat × Nat) -- n.º 12: length, width, height
  wardDoorWidth : Nat                -- n.º 16
  multiBedRooms : Bool               -- n.º 17
  bedGap : Nat                       -- n.º 17
  bedWallGap : Nat                   -- n.º 17
  freeCircleDiameter : Nat           -- n.º 17

/-- Source: Portaria 8/2014 [anexo] art. 18 n.º 12 (vigor 1900-01-01). A bed lift is required without level access to the exterior or with more than one floor. -/
def Building.liftRequired (b : Building) : Bool := !b.levelAccess || 1 < b.floors

/-- Source: Portaria 8/2014 [anexo] art. 18 n.ºs 8-12, 16-17 (vigor 1900-01-01). Dimensional compliance: stairs ≥ 1,40 m; corridor height ≥ 2,40 m; bed corridors ≥ 2,20 m (or ≥ 1,80 m with passing bays); stretcher doors ≥ 1,40 m; lift ≥ 2,40 × 1,40 × 2,10 m when required; ward doors ≥ 1,10 m; bed gaps 0,90 m / 0,60 m and a 1,50 m free circle. -/
def Building.dimensionsOk (b : Building) : Bool :=
  (match b.stretcherStairsWidth with | some w => 140 ≤ w | none => true) &&
  240 ≤ b.corridorClearHeight &&
  (220 ≤ b.bedCorridorWidth || (180 ≤ b.bedCorridorWidth && b.passingBays)) &&
  140 ≤ b.stretcherDoorWidth &&
  (!b.liftRequired ||
    match b.bedLift with
    | some (l, w, h) => 240 ≤ l && 140 ≤ w && 210 ≤ h
    | none => false) &&
  110 ≤ b.wardDoorWidth &&
  (!b.multiBedRooms || (90 ≤ b.bedGap && 60 ≤ b.bedWallGap && 150 ≤ b.freeCircleDiameter))

/-! ## Portaria 268/2015 — animal genetic conservation and improvement programmes -/

/-- Source: Portaria 268/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). A programme lasts at most four years; a second programme may be presented only after the first is concluded. -/
def programmeOk (start finish : Date) (previousConclusion : Option Date) : Bool :=
  decide (start ≤ finish) && decide (finish ≤ addMonths start 48) &&
  (match previousConclusion with | some c => decide (c ≤ start) | none => true)

/-- Source: Portaria 268/2015 [decreto] art. 5 n.ºs 5-6 (vigor 1900-01-01). NUTS I territory of an action. -/
inductive Territory | continente | acores
  deriving DecidableEq, Repr

/-- Source: Portaria 268/2015 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Actions are financed, by separate applications, by the rural development programme of the territory where they take place, whatever the seat of the managing entity. -/
def fundingProgramme (actionTerritory : Territory) (_seat : Territory) : String :=
  match actionTerritory with
  | .continente => "PDR continente"
  | .acores => "PDR Açores"

/-- Source: Portaria 268/2015 [decreto] art. 10 n.º 1 f) (vigor 2018-11-27). Revision of the programme by 28 February of each year when eligibility criteria change. -/
def revisionTimely (year : Nat) (eligibilityChanged : Bool) (revised : Option Date) : Bool :=
  !eligibilityChanged ||
    match revised with | some d => decide (d ≤ ⟨year, 2, 28⟩) | none => false

/-- Source: Portaria 268/2015 [decreto] art. 10 n.º 1 h) (vigor 2018-11-27). Documents kept for three years from closure (or EC acceptance), or the longer period of national or State-aid law. -/
def retentionEnd (closure : Date) (otherEnd : Option Date) : Date :=
  let base := addMonths closure 36
  match otherEnd with
  | some o => if base < o then o else base
  | none => base

/-- Source: Portaria 268/2015 [decreto] art. 10 n.º 1 n), n.º 2 (vigor 2018-11-27). Start of physical execution proved by a payment request within the set deadline, unless the operation is wholly under simplified costs; the manager may extend the deadline in justified cases. -/
def executionStartOk (fullySimplifiedCosts : Bool) (deadline : Date) (extension : Option Date)
    (firstRequest : Option Date) : Bool :=
  fullySimplifiedCosts ||
    match firstRequest with
    | some r => decide (r ≤ deadline) || (match extension with | some e => decide (r ≤ e) | none => false)
    | none => false

/-- Source: Portaria 268/2015 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Opinion on applications within 45 working days of the application deadline. -/
def opinionTimely (workingDaysAfterDeadline : Nat) : Bool := workingDaysAfterDeadline ≤ 45

/-- Source: Portaria 268/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the application deadline, communicated within 5 working days of its issue. -/
def decisionTimely (decisionWD communicationWD : Nat) : Bool :=
  decisionWD ≤ 60 && decisionWD ≤ communicationWD && communicationWD ≤ decisionWD + 5

/-- Source: Portaria 268/2015 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents, or no answer, is a ground for not approving the application. -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

theorem communication_within_65 (d c : Nat) (h : decisionTimely d c = true) : c ≤ 65 := by
  simp [decisionTimely] at h
  omega

/-- Source: Portaria 268/2015 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Approval lapses unless the acceptance term is submitted within 30 working days, save justified reason not imputable to the beneficiary and accepted by the managing authority. -/
def approvalLapses (submittedWD : Option Nat) (justifiedNotImputable : Bool) : Bool :=
  !justifiedNotImputable &&
    match submittedWD with | some w => 30 < w | none => true

/-- Source: Portaria 268/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Execution report for year `y` delivered to DGAV by 28 February of `y+1`; DGAV validates and forwards it by 31 March of `y+1`. -/
def reportTimely (y : Nat) (delivered forwarded : Date) : Bool :=
  decide (delivered ≤ ⟨y + 1, 2, 28⟩) && decide (forwarded ≤ ⟨y + 1, 3, 31⟩)

/-- Source: Portaria 268/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Evaluation by DGAV by 31 March of the year after the operation ends. -/
def evaluationDeadline (operationEnd : Date) : Date := ⟨operationEnd.y + 1, 3, 31⟩

/-- Source: Portaria 268/2015 [decreto] art. 19 n.º 2 (vigor 2018-11-27). At most five payment requests a year. -/
def requestsPerYearOk (n : Nat) : Bool := n ≤ 5

/-- Source: Portaria 268/2015 [decreto] art. 19 n.º 3 (vigor 2018-11-27). Advance of at most 20 % of the approved public expense, against a guarantee of 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  0 ≤ advance && 100 * advance ≤ 20 * approvedPublic && advance ≤ guarantee

/-- Source: Portaria 268/2015 [decreto] art. 19 n.ºs 4-6 (vigor 2018-11-27); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Last payment request within 90 days of completion
(else rejected), unless IFAP extends; in the PDR closing year, at least six months before the
closure date. -/
def lastRequestAdmissible (completion submission : Date) (extension : Option Date)
    (closure : Option Date) : Bool :=
  (decide (submission ≤ completion.addDays 90) ||
    match extension with | some e => decide (submission ≤ e) | none => false) &&
  (match closure with | some c => decide (submission ≤ mesesAntes c 6) | none => true)

/-- Last request on 31 March for a closure on 30 September: the last day was 30 March. -/
example :
    lastRequestAdmissible ⟨2025, 1, 15⟩ ⟨2025, 3, 31⟩ none (some ⟨2025, 9, 30⟩) = false := by decide

/-- Source: Portaria 268/2015 [decreto] art. 22 (vigor 1900-01-01). The operation is subject to control from the authenticated submission of the acceptance term until one year after delivery of the last execution report. -/
def underControl (acceptance lastReport d : Date) : Bool :=
  decide (acceptance ≤ d) && decide (d ≤ addMonths lastReport 12)

/-! ## Portaria 267/2018 -/

/-- Source: Portaria 267/2018 [corpo] art. 20 (vigor 1900-01-01). Entry into force 10 days after publication (DR n.º 182/2018 of 2018-09-20). -/
def p267_2018_entryIntoForce : Date := Date.addDays ⟨2018, 9, 20⟩ 10

example : p267_2018_entryIntoForce = ⟨2018, 9, 30⟩ := by decide

/-! ## Portaria 126/2018 — MCDT requisitions -/

/-- Source: Portaria 126/2018 [corpo] art. 3 m) (vigor 1900-01-01). Small provider: annual SNS billing below € 220 000 in the calendar year before the access request. -/
def smallProvider (billingPreviousYear : Cents) : Bool := billingPreviousYear < 22000000

/-- Source: Portaria 126/2018 [corpo] art. 3 n) (vigor 1900-01-01). System failure: an IT failure making electronic requisitions impossible, excluding a professional's lack of authentication credentials. -/
def systemFailure (electronicImpossible missingCredentials : Bool) : Bool :=
  electronicImpossible && !missingCredentials

/-- Source: Portaria 126/2018 [corpo] art. 9 (vigor 2023-04-01). Each prescription line is valid for 12 months from the issue date, whatever its medium. -/
def lineValid (issue d : Date) : Bool := decide (issue ≤ d) && decide (d ≤ addMonths issue 12)

/-- Source: Portaria 126/2018 [corpo] art. 18 (vigor 1900-01-01). The provider sends prescriptions, provision data, monthly invoice and debit/credit notes to the CCF by the 10th of the month after the service. -/
def invoicingDeadline (service : Date) : Date := dayOfNextMonth service 10

/-- Source: Portaria 126/2018 [corpo] art. 19 n.º 3 (vigor 1900-01-01). 60 days from the CCF notice of suspension to correct and resubmit the invoice. -/
def correctionDeadline (notice : Date) : Date := notice.addDays 60

/-- Source: Portaria 126/2018 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The CCF sends the nonconformity documents by the 10th of the month after receiving the invoice. -/
def nonconformityNoticeDeadline (invoiceReceived : Date) : Date := dayOfNextMonth invoiceReceived 10

/-- Source: Portaria 126/2018 [corpo] art. 19 n.ºs 6-7 (vigor 1900-01-01). Complaint within 40 days of the notice; without a timely complaint the rectification is deemed accepted. -/
def rectificationAccepted (notice : Date) (complaint : Option Date) : Bool :=
  match complaint with
  | some c => !decide (c ≤ notice.addDays 40)
  | none => true

/-- Source: Portaria 126/2018 [corpo] art. 19 n.º 8 (vigor 1900-01-01). Rectification summary within 90 days of the complaint. -/
def rectificationSummaryDeadline (complaint : Date) : Date := complaint.addDays 90

/-- Source: Portaria 126/2018 [corpo] art. 19 n.º 9 (vigor 1900-01-01). Nonconformities in returned requisitions corrected within 90 days of return. -/
def requisitionCorrectionDeadline (returned : Date) : Date := returned.addDays 90

/-- Source: Portaria 126/2018 [corpo] art. 19 n.º 4 d) (vigor 1900-01-01). Requisitions with nonconformities partly paid by the SNS are not sent back. -/
def returnedToProvider (nonconforming partlyPaid : Bool) : Bool := nonconforming && !partlyPaid

/-- Source: Portaria 126/2018 [corpo] art. 20 n.ºs 1-2 (vigor 1900-01-01). Lost paper prescriptions (in the carrier's premises or in transport) are paid after 90 days from the loss notice, on presentation of the archived quadruplicates and invoices. -/
def lostPaymentGuaranteed (lossNotice d : Date) (quadruplicatesPresented : Bool) : Bool :=
  quadruplicatesPresented && decide (lossNotice.addDays 90 ≤ d)

/-- Source: Portaria 126/2018 [corpo] art. 20 n.º 4 a)-b) (vigor 1900-01-01). Where the electronic failure occurs. -/
inductive FailureSide | ministry | provider
  deriving DecidableEq, Repr

/-- Source: Portaria 126/2018 [corpo] art. 20 n.º 4 a)-b) (vigor 1900-01-01). Which record prevails: Ministry failure → the provider's electronic invoice; provider failure → the BDNR records. -/
def prevailingRecord : FailureSide → String
  | .ministry => "provider electronic invoice"
  | .provider => "BDNR records"

/-- Source: Portaria 126/2018 [corpo] art. 25 (vigor 1900-01-01). Instruments to be approved and their periods (days). -/
inductive Instrument
  | despachoArt4 | normaTecnicaArt15 | circularArt16 | controloArt21 | normasTecnicasArt22 | medidasArt23
  deriving DecidableEq, Repr

/-- Source: Portaria 126/2018 [corpo] art. 25 a)-f) (vigor 1900-01-01). Approval periods: 15, 60, 45, 120, 60, 60 days. -/
def instrumentPeriod : Instrument → Nat
  | .despachoArt4 => 15
  | .normaTecnicaArt15 => 60
  | .circularArt16 => 45
  | .controloArt21 => 120
  | .normasTecnicasArt22 => 60
  | .medidasArt23 => 60

/-- Source: Portaria 126/2018 [corpo] art. 25 (vigor 1900-01-01). Approval deadline from the (unstated) start date. -/
def instrumentDeadline (start : Date) (i : Instrument) : Date := start.addDays (instrumentPeriod i)

/-- Source: Portaria 126/2018 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Systems adapted within 30 days of publication of the art. 22 technical norms. -/
def adaptationDeadline (normsPublished : Date) : Date := normsPublished.addDays 30

/-! ## Portaria 138/2020 — 2020 collector coins -/

/-- Source: Portaria 138/2020 [corpo] art. 1 (vigor 1900-01-01). The nine collector coins INCM is authorised to mint and sell under the 2020 plan. -/
inductive Coin
  | linhaDouro | uefa2020 | goncaloByrne | golfinho | correio500 | meioEscudoCeuta | sardinhaAssada
  | diaLinguaPortuguesa | gotico
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2020 [corpo] art. 1 (vigor 1900-01-01). All authorised coins. -/
def allCoins : List Coin :=
  [.linhaDouro, .uefa2020, .goncaloByrne, .golfinho, .correio500, .meioEscudoCeuta, .sardinhaAssada,
   .diaLinguaPortuguesa, .gotico]

/-- Source: Portaria 138/2020 [corpo] art. 2 n.ºs 2-6 (vigor 2020-12-11). Face values (cents): a), c) € 7,50; b) € 2,50; d), e), h), i) € 5; f) € 1,50; g) € 10. -/
def faceValue : Coin → Cents
  | .linhaDouro | .goncaloByrne => 750
  | .uefa2020 => 250
  | .golfinho | .correio500 | .diaLinguaPortuguesa | .gotico => 500
  | .meioEscudoCeuta => 150
  | .sardinhaAssada => 1000

/-- Source: Portaria 138/2020 [corpo] art. 3 (vigor 1900-01-01). Variant: normal finish, silver proof, gold proof. -/
inductive Variant | normal | silverProof | goldProof
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2020 [corpo] art. 3 (vigor 1900-01-01). Mass tolerance: relative (milli-percent) or absolute (mg). -/
inductive Tolerance | rel (r : Rate) | abs (mg : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2020 [corpo] art. 3 (vigor 1900-01-01). Technical specification of a coin variant. -/
structure Spec where
  metal : String
  fineness : Rate          -- minimum or nominal content, milli-percent
  finenessTol : Rate       -- ± milli-percent (0 = minimum content)
  massMg : Nat
  massTol : Tolerance
  diameterTenthMm : Nat
  edge : String
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2020 [corpo] art. 3 n.ºs 1-5 (vigor 1900-01-01). Specifications by face value and variant (n.º 3 c) for the Gothic silver proof). -/
def spec (c : Coin) (v : Variant) : Option Spec :=
  match faceValue c, v with
  | 150, .goldProof => some ⟨"gold", 99900, 0, 10370, .rel 2000, 265, "plain irregular"⟩
  | 250, .normal => some ⟨"cupronickel (Ni)", 25000, 1500, 10000, .rel 3000, 280, "milled"⟩
  | 250, .silverProof => some ⟨"silver", 92500, 1000, 12000, .rel 1500, 280, "milled"⟩
  | 250, .goldProof => some ⟨"gold", 91660, 0, 8480, .rel 1000, 220, "milled"⟩
  | 500, .normal => some ⟨"cupronickel (Ni)", 25000, 1500, 14000, .rel 3000, 300, "milled"⟩
  | 500, .silverProof =>
      if c = .gotico then some ⟨"silver + polymer", 92500, 1000, 12200, .rel 5000, 300, "milled"⟩
      else some ⟨"silver", 92500, 1000, 14000, .rel 1500, 300, "milled"⟩
  | 500, .goldProof => some ⟨"gold", 99900, 0, 15550, .rel 2000, 300, "milled"⟩
  | 750, .normal => some ⟨"silver", 50000, 1000, 13500, .rel 3000, 330, "milled"⟩
  | 750, .silverProof => some ⟨"silver", 92500, 1000, 13500, .abs 150, 330, "milled"⟩
  | 1000, .silverProof => some ⟨"silver", 92500, 1000, 27000, .rel 1500, 400, "milled"⟩
  | _, _ => none

/-- Source: Portaria 138/2020 [corpo] art. 3 (vigor 1900-01-01). A coin of mass `m` mg is within the mass tolerance of its specification. -/
def massWithinTolerance (s : Spec) (m : Nat) : Bool :=
  let diff := if m ≤ s.massMg then s.massMg - m else m - s.massMg
  match s.massTol with
  | .rel r => decide ((diff : Int) * 100000 ≤ (s.massMg : Int) * r)
  | .abs t => diff ≤ t

/-- Source: Portaria 138/2020 [corpo] art. 4 a)-i) (vigor 1900-01-01). Issue limit (cents) and caps on silver and gold proof coins. -/
def issueLimit : Coin → Cents × Nat × Nat
  | .linhaDouro => (18375000, 4500, 0)
  | .uefa2020 => (7125000, 5000, 3500)
  | .goncaloByrne => (16500000, 2000, 0)
  | .golfinho => (11000000, 2000, 0)
  | .correio500 => (21000000, 2000, 0)
  | .meioEscudoCeuta => (375000, 0, 2500)
  | .sardinhaAssada => (4000000, 4000, 0)
  | .diaLinguaPortuguesa => (11000000, 2000, 0)
  | .gotico => (12000000, 2500, 1500)

/-- Source: Portaria 138/2020 [corpo] art. 4 (vigor 1900-01-01). A mintage is within the limit: total face value ≤ limit, proof counts ≤ caps, and only variants with an art. 3 specification. -/
def mintageOk (c : Coin) (normal silver gold : Nat) : Bool :=
  let (lim, capS, capG) := issueLimit c
  decide (((normal + silver + gold : Nat) : Int) * faceValue c ≤ lim) && silver ≤ capS && gold ≤ capG &&
  (normal == 0 || (spec c .normal).isSome)

/-- Every proof variant authorised in art. 4 has a specification in art. 3. -/
theorem art4_variants_have_specs : allCoins.all (fun c =>
    let (_, s, g) := issueLimit c
    (s == 0 || (spec c .silverProof).isSome) && (g == 0 || (spec c .goldProof).isSome)) = true := by
  decide

theorem limits_multiple_of_face :
    allCoins.all (fun c => (issueLimit c).1 % faceValue c == 0) = true := by decide

/-- Minting the maximum proof coins is always within the monetary limit. -/
theorem proofs_within_limit :
    allCoins.all (fun c => let (_, s, g) := issueLimit c; mintageOk c 0 s g) = true := by decide

/-- For the € 1,50 and € 10 coins the limit is exactly the face value of the authorised proofs, and
art. 3 has no normal-finish specification for them: they are proof-only. -/
theorem ceuta_sardinha_limit_exhausted_by_proofs :
    (∀ c ∈ [Coin.meioEscudoCeuta, Coin.sardinhaAssada],
      let (l, s, g) := issueLimit c
      ((s + g : Nat) : Int) * faceValue c = l ∧ spec c .normal = none) := by decide

end Law.Acts.Varios.P1926
