import Law.Common

/-!
# Portaria 273/2013 (regulamentação da segurança privada), batch 013

## Articles formalized
* 8 (alvará C, centrais de receção e monitorização de alarmes): minimum physical/electronic requirements
  (`centralCOk`), the key-guard exception to art. 7 n.º 4 (`art7n4Displaced`).
* 9 (alvará D): perimeter fence, requirements of the centro de tratamento de valores, casa-forte, corridor and
  alarm grade (`facilityDOk`); the omission alarm (`omissionAlarmMustFire`).
* 11 (meios humanos): minimum qualified staff per service, multi-specialty workers counted for each specialty
  (`staffOk`).
* 14 (autoproteção): 3 qualified workers, 1 for micro/small entities, one approved vehicle for transport of values
  (`art14Ok`).
* 19 (types of vehicles): the unarmoured vehicle (< 15 000 €, 6 h–22 h, IBNS on foot, separate cargo compartment)
  (`unarmouredTripOk`); vehicles for values whose integrity the listed vehicles cannot ensure (`needsAdequateVehicle`).
* 20 (vehicle security): full regime for armoured vehicles (`armouredOk`), reduced regime of n.º 5
  (`reducedOk`), minimum crew (`minCrew`).
* 27 and 46 (aperfeiçoamento): 5 business days to cure, otherwise rejection (`aperfeicoamento`).
* 29 (inspections): 5 business days; report of deficiencies or certificate (`inspectionOutcome`).
* 30 (emission): 10 / 5 business days; up to 90 days' extension for the vehicle requirement (`vehicleReqInTime`).
* 35 (uniform models): 20 business days for the opinions, tacit favourable opinion (`effectiveOpinion`).
* 37 (PPE): ballistic vest standard, advertising ban, exterior-vest identification (`ppeOk`).
* 54 (central de contacto permanente): who may use the CRMA/control centre for it, the night dispensa (22 h–7 h),
  validity 6 months renewable (`dispensaEligible`, `dispensaValidMonths`).
* 58 (avarias): intervention within 24 hours (`repairTimely`).
* 60 (alarm verification): at least one operator permanently, 5-year retention of records (`mustRetainRecord`).
* 67 (false alarms): kind of report, 10 business days, inspecting entity, suspension after 3 false alarms in 60
  days from the same connection (`suspensionTriggered`), 20 business days, qualification under Lei 34/2013 art. 59.
* 71: incidents in transport of values reported within 24 hours by alvará/licença D holders.
* 72: binding PSP opinion; re-inspection after an accident stopping circulation more than 90 days.
* 73 and 80: activity plan / self-assessment by 31 March, otherwise mandatory audit (`auditRequired`).
* 76: dossier concluded within 10 days, kept 5 years; at most 7 h a day, blocks of at most 2 h separated by at
  least 10 min (`trainingDayOk`).
* 78: training at a non-registered place: request at least 10 business days ahead, art. 29 procedure.
* 79 (ficha técnica): 5 business days ahead, changes until 2 days before, results within 5 business days.
* 81 (dogs): 8 h a day, 48 h a week, leash at most 2,5 m, muzzle, forbidden places, healthy dogs (`dogUseOk`).

## Modelling choices and readings
* Technical classes of the EN norms (resistance class, FB/BR level, EN 50131 grade, EN 1143-1 level) are
  natural numbers on the named scale; "ou equivalente" is absorbed by reading the number on that scale.
  Durations are in minutes, distances in centimetres, money in cents.
* Business-day periods (dias úteis) are inputs counting the business days elapsed since the trigger; the
  calendar itself is not modelled. Plain "dias" (76 n.º 3, 79 n.º 2, 30 n.º 3) are calendar days.
* 9 n.º 3 applies only to installations with a centro de tratamento de valores; 9 n.º 4–6 apply whenever there is a
  casa-forte. 9 n.º 5 states a *maximum* corridor width of 0,60 m; encoded as written.
* 11 d): "pelo menos 10 … ou o número mínimo que assegure 5 tripulações" is read as alternatives (either suffices);
  the crew size comes from art. 20 n.º 4 (3 without IBNS, 2 with IBNS).
* 20 n.º 3 applies to the armoured vehicles of n.º 1 (n.º 5 extracts only some of its alíneas for the other
  vehicles, which presupposes that n.º 3 as a whole governs the armoured ones).
* 35 n.º 2: an opinion given after the 20 business days does not displace the presumed favourable opinion.
* 54 n.º 3: "apenas detenham os alvarás A ou B" = a non-empty set of alvarás, all A or B.
* 58 n.º 1: the 24 hours run from the first of the two triggers (fault detected, client request).
* 67 n.º 2: the 10 business days run from the later of the alarm and the force's communication ("após a ocorrência
  do alarme e a comunicação"). 67 n.º 7: "no período de 60 dias" = three qualifying alarms within any window of 60
  consecutive days.
* 76 n.º 4: read as continuous blocks of at most 120 min, with breaks of at least 10 min between blocks.

## Notes (not findings)
* 11 d): the second limb never lowers the requirement: 5 crews need 10 or 15 workers, so the alternative is idle
  (`d_alternative_idle`); with 3-person crews it is stricter than 10 and never chosen.
* 11 n.º 2 lets the same 5 workers holding both coordenador and assistente specialties satisfy h)
  (`h_five_workers_suffice`).
* 20 n.º 1 d) and n.º 3 d) both require air conditioning (1 d) also closed circuit): a harmless duplication.
* 8 n.º 1 c) requires detection of at least grade 3 while n.º 5 requires alarm systems of at least grade 4.
* 58 n.º 1 refers to "entidades que, nos termos do n.º 2 do artigo 67.º, assegurem a manutenção"; art. 67 n.º 2 is
  about sending the report, the maintenance entity is in art. 67 n.º 4. The descriptive words "que assegurem a
  manutenção e assistência técnica" identify the entities on their own, so the rule is unchanged.
* 67 n.º 9 qualifies breaches of n.os 1 and 3 as the contraordenação of Lei 34/2013 art. 59 n.º 3 c) (leve), which
  in the DB text concerns omissions in the elements of art. 38 of that law; other breaches of the Portaria fall in
  the residual leve class of art. 59 n.º 3 d), so the frame is the same (`n9_same_frame_as_residual`).
* 79 n.º 2 allows changes (including of trainees) until two days before the action, shorter than the 5-business-day
  notice of n.º 1 given for checking incompatibilities.

## Findings
* 20 n.º 1 e) vs n.º 3 e) (depends on the reading): for armoured vehicles on GPL or petrol, n.º 1 e)
  offers, «em alternativa», an insulating lining of the tank instead of bullet-resistant protection,
  but n.º 3 e) («As viaturas devem ainda dispor») requires that the tank «deve estar protegido por
  material resistente à perfuração de balas disparadas por armas convencionais», with no
  alternative.
  - If n.º 3 e) adds its requirement to n.º 1 e), a vehicle using the alternative meets n.º 1 e) and
    still fails the regime (`armouredOk`, `tank_lining_ok_by_n1e_not_by_n3e`).
  - If n.º 3 e) only repeats n.º 1 e), which is the more complete rule for these vehicles, the
    alternative stays and the defect disappears. No definition encodes that second reading.

## Left out
Lists of contents without a decidable condition (54 n.º 1 functions, 73 n.os 1–2, 76 n.º 1, 79 n.º 1 a)–d), 80
n.os 1–2, 35 n.º 1 instruction elements), approval of report/book models (67 n.os 5–6), data protection (76 n.º 5),
vaccination and registration law (81 n.º 1), the contents of Anexo I/II and of art. 7.
-/

namespace Law.Acts.Portaria_273_2013.P013
open Law

/-! ## Art. 8 — alvará C -/

/-- Installation of an alvará C holder housing a central de receção e monitorização de alarmes (CRMA). -/
structure CentralC where
  videoCoversPerimeterAndAccess : Bool
  videoMeetsAnnexI : Bool
  doorEN1627Class : Nat
  doorMagneticContacts : Bool
  detectionGrade : Nat
  detectionInAnnexesAndGenerator : Bool
  generatorAutonomyMin : Nat
  videoControlledFromCentral : Bool
  wallsFB : Nat
  hasGlass : Bool
  glassBR : Nat
  doorsFB : Nat
  doorsInterlock : Bool
  doorsRestrictedOperatorOpening : Bool
  commRedundancy : Bool
  alarmMeetsArt7n2 : Bool
  alarmGrade : Nat
  deriving Repr

/-- Source: Portaria 273/2013 [decreto] art. 8 n.º 1 (vigor 2021-02-16). Minimum CRMA installation (video, class-3
door, grade-3 detection, 6-hour generator, video control) on top of n.º 2, 4 and 5. -/
def centralCOk (c : CentralC) : Bool :=
  -- n.º 1 a)–e)
  c.videoCoversPerimeterAndAccess && c.videoMeetsAnnexI &&
  decide (3 ≤ c.doorEN1627Class) && c.doorMagneticContacts &&
  decide (3 ≤ c.detectionGrade) && c.detectionInAnnexesAndGenerator &&
  decide (360 ≤ c.generatorAutonomyMin) && c.videoControlledFromCentral &&
  -- n.º 2 a)–c)
  decide (2 ≤ c.wallsFB) && (!c.hasGlass || decide (4 ≤ c.glassBR)) &&
  decide (2 ≤ c.doorsFB) && c.doorsInterlock && c.doorsRestrictedOperatorOpening &&
  -- n.º 4, n.º 5
  c.commRedundancy && c.alarmMeetsArt7n2 && decide (4 ≤ c.alarmGrade)

/-- Source: Portaria 273/2013 [decreto] art. 8 n.º 3 (vigor 2021-02-16). Art. 7 n.º 4 is displaced when a key-guard
service exists and sits in the CRMA. -/
def art7n4Displaced (keyGuardService inCentral : Bool) : Bool := keyGuardService && inCentral

/-! ## Art. 9 — alvará D -/

structure FacilityD where
  perimeterFence : Bool
  hasCTV : Bool
  videoCoverage : Bool
  videoMeetsAnnexI : Bool
  loadingDoorsInterlockInsideOpening : Bool
  controlCentreGlassBR : Nat
  steelGrade : Nat
  rebarMm : Nat
  concreteClass : Nat
  countingZoneDoorsInterlockRestricted : Bool
  generatorAutonomyMin : Nat
  /-- minutes of operator inattention after which the omission alarm fires -/
  omissionAlarmAfterMin : Nat
  hasVault : Bool
  vaultArmouredSingleDoor : Bool
  vaultEN1143Level : Nat
  vaultDelayMin : Nat
  vaultManualControlFromCentre : Bool
  vaultSeismicDetection : Bool
  vaultVolumetric : Bool
  commRedundancy : Bool
  vaultAdjoinsExternalWall : Bool
  corridorWidthCm : Nat
  outerWallEN1143Level : Nat
  alarmMeetsArt7n2 : Bool
  alarmGrade : Nat
  deriving Repr

/-- Source: Portaria 273/2013 [decreto] art. 9 n.º 3 g) (vigor 2021-02-16). The omission alarm must fire whenever
the operator is inattentive for more than 10 minutes. -/
def omissionAlarmMustFire (inattentiveMin : Nat) : Bool := decide (10 < inattentiveMin)

/-- Source: Portaria 273/2013 [decreto] art. 9 n.º 3 (vigor 2021-02-16). Requirements of an installation with a
centro de tratamento de valores (video, interlocks, BR4, A400/12 mm/B30, 6-hour generator, omission alarm). -/
def ctvOk (f : FacilityD) : Bool :=
  f.videoCoverage && f.videoMeetsAnnexI && f.loadingDoorsInterlockInsideOpening &&
  decide (4 ≤ f.controlCentreGlassBR) &&
  decide (400 ≤ f.steelGrade) && decide (12 ≤ f.rebarMm) && decide (30 ≤ f.concreteClass) &&
  f.countingZoneDoorsInterlockRestricted && decide (360 ≤ f.generatorAutonomyMin) &&
  decide (f.omissionAlarmAfterMin ≤ 10)

/-- Source: Portaria 273/2013 [decreto] art. 9 n.º 4 (vigor 2021-02-16). Casa-forte: single armoured door, level 7,
10-minute delay (or manual control from the centre), seismic and volumetric detection, redundancy; with n.º 5
(corridor of at most 0,60 m and level-2 outer wall when it adjoins external walls). -/
def vaultOk (f : FacilityD) : Bool :=
  f.vaultArmouredSingleDoor && decide (7 ≤ f.vaultEN1143Level) &&
  (decide (10 ≤ f.vaultDelayMin) || f.vaultManualControlFromCentre) &&
  f.vaultSeismicDetection && f.vaultVolumetric && f.commRedundancy &&
  (!f.vaultAdjoinsExternalWall || (decide (f.corridorWidthCm ≤ 60) && decide (2 ≤ f.outerWallEN1143Level)))

/-- Source: Portaria 273/2013 [decreto] art. 9 n.º 1 (vigor 2021-02-16). Alvará D installation: perimeter fence,
n.º 3 when there is a CTV, n.º 4–5 when there is a casa-forte, n.º 7 alarm grade 4. -/
def facilityDOk (f : FacilityD) : Bool :=
  f.perimeterFence && (!f.hasCTV || ctvOk f) && (!f.hasVault || vaultOk f) &&
  f.alarmMeetsArt7n2 && decide (4 ≤ f.alarmGrade)

theorem omission_alarm_threshold_suffices (f : FacilityD) (h : ctvOk f = true) (m : Nat)
    (hm : omissionAlarmMustFire m = true) : f.omissionAlarmAfterMin < m := by
  simp [ctvOk, omissionAlarmMustFire] at h hm
  omega

/-! ## Art. 11 — meios humanos; Art. 20 n.º 4 — crew -/

inductive Specialty
  | vigilante | protecaoPessoal | operadorCentral | transporteValores | portosAeroportos
  | fiscalTransportes | segurancaPorteiro | recintoDesportivo | recintoEspetaculos | coordenador
  deriving DecidableEq, Repr

inductive Service
  | a_vigilancia | b_protecaoPessoal | c_alarmes | d_transporteValores | e_portosAeroportos
  | n2_transportesPublicos | danca | recintosDesportivos | espetaculos
  deriving DecidableEq, Repr

/-- A worker is the list of specialties held. -/
abbrev Worker := List Specialty

/-- Source: Portaria 273/2013 [decreto] art. 11 n.º 2 (vigor 2021-02-16). A worker is counted for every
specialty held. -/
def count (ws : List Worker) (p : Specialty → Bool) : Nat :=
  ws.countP (fun w => w.any p)

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 4 (vigor 2021-02-16). Minimum crew of an armoured vehicle: 3
vigilantes de transporte de valores without IBNS, 2 with IBNS. -/
def crewArmoured (ibns : Bool) : Nat := if ibns then 2 else 3

/-- Source: Portaria 273/2013 [decreto] art. 11 n.º 1 (vigor 2021-02-16). Minimum staff per service; c) also needs
one operator permanently present; d) 10 vigilantes de transporte de valores or the number for 5 crews. -/
def staffOk (ws : List Worker) (ibns operatorAlwaysPresent : Bool) : Service → Bool
  | .a_vigilancia => decide (10 ≤ count ws (· == .vigilante))
  | .b_protecaoPessoal => decide (5 ≤ count ws (· == .protecaoPessoal))
  | .c_alarmes =>
      decide (10 ≤ count ws (fun s => s == .operadorCentral || s == .vigilante)) && operatorAlwaysPresent
  | .d_transporteValores =>
      decide (10 ≤ count ws (· == .transporteValores)) ||
      decide (5 * crewArmoured ibns ≤ count ws (· == .transporteValores))
  | .e_portosAeroportos => decide (5 ≤ count ws (· == .portosAeroportos))
  | .n2_transportesPublicos => decide (5 ≤ count ws (· == .fiscalTransportes))
  | .danca => decide (3 ≤ count ws (· == .segurancaPorteiro))
  | .recintosDesportivos =>
      decide (1 ≤ count ws (· == .coordenador)) && decide (5 ≤ count ws (· == .recintoDesportivo))
  | .espetaculos =>
      decide (1 ≤ count ws (· == .coordenador)) && decide (5 ≤ count ws (· == .recintoEspetaculos))

/-- Note: the "5 tripulações" limb of 11 d) never relaxes the 10-worker floor. -/
theorem d_alternative_idle (ws : List Worker) (ibns op : Bool) :
    staffOk ws ibns op .d_transporteValores = decide (10 ≤ count ws (· == .transporteValores)) := by
  cases ibns <;> simp [staffOk, crewArmoured] <;> omega

/-- Note: by 11 n.º 2, five dual-qualified workers satisfy h) (one coordinator + five assistants). -/
theorem h_five_workers_suffice :
    staffOk (List.replicate 5 [.coordenador, .recintoDesportivo]) false false .recintosDesportivos = true := by
  decide

/-! ## Art. 14 — autoproteção -/

/-- Source: Portaria 273/2013 [decreto] art. 14 n.º 1 (vigor 2021-02-16). Internal self-protection services: at
least 3 qualified workers (n.º 2: 1 for micro or small enterprises); n.º 3: one approved vehicle for transport of
values. -/
def art14Ok (microOrSmall transportValues : Bool) (qualified approvedVehicles : Nat) : Bool :=
  decide ((if microOrSmall then 1 else 3) ≤ qualified) && (!transportValues || decide (1 ≤ approvedVehicles))

/-! ## Art. 19 and 20 — vehicles -/

inductive VehicleType | armoured | coinsOnly | unarmoured | adequate
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 19 n.º 1 c) (vigor 2021-02-16). Ceiling (exclusive) of the value carried by an
unarmoured vehicle: 15 000 €. -/
def unarmouredCeiling : Cents := 1500000

/-- Source: Portaria 273/2013 [decreto] art. 19 n.º 2 (vigor 2021-02-16). An unarmoured trip: value below 15 000 €,
leaving and returning to the installations between 6 h and 22 h (minutes from midnight), IBNS on the pedestrian
route, separate cargo compartment. -/
def unarmouredTripOk (value : Cents) (departMin returnMin : Nat) (ibnsOnFoot separateCargo : Bool) : Bool :=
  decide (value < unarmouredCeiling) && decide (360 ≤ departMin) && decide (departMin ≤ returnMin) &&
  decide (returnMin ≤ 1320) && ibnsOnFoot && separateCargo

/-- Source: Portaria 273/2013 [decreto] art. 19 n.º 3 (vigor 2021-02-16). Values whose integrity the vehicles of n.º 1
cannot ensure require an adequate vehicle meeting at least art. 20 n.º 5. -/
def needsAdequateVehicle (integrityEnsuredByListedVehicles : Bool) : Bool := !integrityEnsuredByListedVehicles

structure Vehicle where
  separateCompartments : Bool
  crewSideFB : Nat
  crewGlassBR : Nat
  otherFB : Nat
  otherBR : Nat
  airCon : Bool
  airConClosedCircuit : Bool
  gplOrPetrol : Bool
  tankBulletResistant : Bool
  tankInsulatingLining : Bool
  gpsRouteLog : Bool
  gpsLocation : Bool
  commsWithControl : Bool
  cargoDoorsOpenOnlySafe : Bool
  airIntakeProtected : Bool
  batteryInside : Bool
  alarmFromInside : Bool
  /-- smallest extinguisher capacity among crew compartments, in kg -/
  extinguisherKg : Nat
  deriving Repr

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 1 e) (vigor 2021-02-16). Fuel tank of GPL/petrol armoured
vehicles: bullet-resistant protection or, in alternative, insulating lining. -/
def para1e (v : Vehicle) : Bool := !v.gplOrPetrol || v.tankBulletResistant || v.tankInsulatingLining

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 3 e) (vigor 2021-02-16). Fuel tank of GPL/petrol vehicles:
bullet-resistant protection, no alternative. -/
def para3e (v : Vehicle) : Bool := !v.gplOrPetrol || v.tankBulletResistant

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 2 (vigor 2021-02-16). GPS linked to the control centre: route
recording and immediate location. -/
def para2 (v : Vehicle) : Bool := v.gpsRouteLog && v.gpsLocation

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 1 (vigor 2021-02-16). Armoured vehicles: n.º 1 a)–e) (FB4/BR4
crew sides, FB3/BR3 elsewhere), n.º 2 and n.º 3 a)–h) (5 kg extinguisher per crew compartment). -/
def armouredOk (v : Vehicle) : Bool :=
  v.separateCompartments && decide (4 ≤ v.crewSideFB) && decide (4 ≤ v.crewGlassBR) &&
  decide (3 ≤ v.otherFB) && decide (3 ≤ v.otherBR) && v.airCon && v.airConClosedCircuit && para1e v &&
  para2 v &&
  v.commsWithControl && v.cargoDoorsOpenOnlySafe && v.airIntakeProtected && v.airCon && para3e v &&
  v.batteryInside && v.alarmFromInside && decide (5 ≤ v.extinguisherKg)

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 5 (vigor 2021-02-16). Coin vehicles, unarmoured vehicles and
adequate vehicles: n.º 2 and n.º 3 a), d), g), h). -/
def reducedOk (v : Vehicle) : Bool :=
  para2 v && v.commsWithControl && v.airCon && v.alarmFromInside && decide (5 ≤ v.extinguisherKg)

/-- Source: Portaria 273/2013 [decreto] art. 20 n.º 5 (vigor 2021-02-16). Minimum crew: n.º 4 for armoured vehicles,
2 for the others. -/
def minCrew (t : VehicleType) (ibns : Bool) : Nat :=
  match t with
  | .armoured => crewArmoured ibns
  | _ => 2

def vehicleOk (t : VehicleType) (v : Vehicle) : Bool :=
  match t with
  | .armoured => armouredOk v
  | _ => reducedOk v

theorem armoured_implies_reduced (v : Vehicle) (h : armouredOk v = true) : reducedOk v = true := by
  simp only [armouredOk, Bool.and_eq_true] at h
  simp [reducedOk, h]

/-- Finding (depends on the reading): if n.º 3 e) adds its requirement to n.º 1 e), the insulating
lining offered «em alternativa» by 20 n.º 1 e) never makes a GPL/petrol armoured vehicle compliant.
If n.º 3 e) only repeats n.º 1 e), the alternative stays and the defect disappears. -/
theorem tank_lining_ok_by_n1e_not_by_n3e (v : Vehicle) (hf : v.gplOrPetrol = true)
    (hb : v.tankBulletResistant = false)
    (hl : v.tankInsulatingLining = true) : para1e v = true ∧ armouredOk v = false := by
  simp [para1e, armouredOk, para3e, hf, hb, hl]

/-! ## Art. 27 / 46 — aperfeiçoamento; Art. 29 — inspections -/

inductive Outcome | proceeds | rejected
  deriving DecidableEq, Repr

def cureOutcome (complete cured : Bool) (businessDaysToCure : Nat) : Outcome :=
  if complete then .proceeds
  else if cured && decide (businessDaysToCure ≤ 5) then .proceeds else .rejected

/-- Source: Portaria 273/2013 [decreto] art. 27 (vigor 1900-01-01). Licensing request (art. 22 n.º 1): deficiencies
cured within 5 business days of the invitation, otherwise rejection. -/
def aperfeicoamento := cureOutcome

/-- Source: Portaria 273/2013 [decreto] art. 46 (vigor 1900-01-01). Same rule for the request of art. 44 n.º 1. -/
def aperfeicoamento46 := cureOutcome

theorem late_cure_rejected (d : Nat) (h : 5 < d) (c : Bool) : aperfeicoamento false c d = .rejected := by
  cases c <;> simp [aperfeicoamento, cureOutcome] <;> omega

inductive InspectionResult | certificate | deficiencyReport
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 29 (vigor 1900-01-01). Inspection done within 5 business days of the
request (n.º 2); certificate when the requirements are met, otherwise a report of deficiencies and a new inspection
after their correction is communicated (n.º 3–4). -/
def inspectionOutcome (requirementsMet : Bool) : InspectionResult :=
  if requirementsMet then .certificate else .deficiencyReport

/-- Source: Portaria 273/2013 [decreto] art. 29 n.º 2 (vigor 1900-01-01). PSP inspection deadline. -/
def inspectionTimely (businessDaysSinceRequest : Nat) : Bool := decide (businessDaysSinceRequest ≤ 5)

/-! ## Art. 30 — emission -/

/-- Source: Portaria 273/2013 [decreto] art. 30 n.º 1 (vigor 2021-02-16). Notice to pay the emission fee within 10
business days after proof of the requirements; n.º 2 emission within 5 business days of payment. -/
def emissionTimely (bdToNotice bdToEmit : Nat) : Bool := decide (bdToNotice ≤ 10) && decide (bdToEmit ≤ 5)

/-- Source: Portaria 273/2013 [decreto] art. 30 n.º 3 (vigor 2021-02-16). Vehicle-number requirement for transport
of values (art. 3 n.º 1 d) Lei 34/2013): met by emission, or within 90 days of it if an extension was granted. -/
def vehicleReqInTime (extensionGranted : Bool) (emission met : Date) : Bool :=
  if extensionGranted then decide (met.toDays ≤ emission.toDays + 90) else decide (met.toDays ≤ emission.toDays)

/-! ## Art. 35 — uniform models -/

inductive Opinion | favourable | unfavourable | pending
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Opinion of a consulted entity: the one it
gave within 20 business days; silence beyond that is a favourable opinion. `response` = (favourable?, business
day of the response). -/
def effectiveOpinion (response : Option (Bool × Nat)) (businessDaysElapsed : Nat) : Opinion :=
  match response with
  | some (fav, day) =>
      if day ≤ 20 then (if fav then .favourable else .unfavourable)
      else if 20 < businessDaysElapsed then .favourable else .pending
  | none => if 20 < businessDaysElapsed then .favourable else .pending

/-- Source: Portaria 273/2013 [decreto] art. 35 n.º 3 (vigor 1900-01-01). An unfavourable opinion must be
reasoned. -/
def opinionValid (o : Opinion) (reasoned : Bool) : Bool := o != .unfavourable || reasoned

theorem silence_is_favourable (n : Nat) (h : 20 < n) : effectiveOpinion none n = .favourable := by
  simp [effectiveOpinion, h]

/-! ## Art. 37 — PPE -/

/-- Source: Portaria 273/2013 [decreto] art. 37 (vigor 1900-01-01). PPE: legal specifications when mandatory (n.º 1),
no advertising on helmets/vests beyond the entity's approved marks (n.º 2), ballistic vests at least VPAM 5 / NIJ
IIIA (n.º 3), exterior vests identify the entity visibly (n.º 4). -/
def ppeOk (mandatory meetsRegime : Bool) (otherAdvertising : Bool) (ballisticVest vestStandardOk : Bool)
    (exteriorVest identifiesEntity : Bool) : Bool :=
  (!mandatory || meetsRegime) && !otherAdvertising && (!ballisticVest || vestStandardOk) &&
  (!exteriorVest || identifiesEntity)

/-! ## Art. 54 — central de contacto permanente -/

inductive Alvara | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 54 n.º 2 (vigor 2021-02-16). Companies providing services c) or d)
may run the permanent contact centre from the CRMA / control centre of art. 8 and 9. -/
def contactCentreViaCRMA (providesC providesD : Bool) : Bool := providesC || providesD

/-- Source: Portaria 273/2013 [decreto] art. 54 n.º 3 (vigor 2021-02-16). Night window 22 h–7 h (minute of day). -/
def nightWindow (minute : Nat) : Bool := decide (1320 ≤ minute) || decide (minute < 420)

/-- Source: Portaria 273/2013 [decreto] art. 54 n.º 3 (vigor 2021-02-16). Dispensa of permanent presence at night:
only holders of alvarás A or B only, no contract with a service in the night window, reasoned request (n.º 4). -/
def dispensaEligible (alvaras : List Alvara) (contractServiceMinutes : List Nat) (reasoned : Bool) : Bool :=
  !alvaras.isEmpty && alvaras.all (fun a => a == .A || a == .B) &&
  !contractServiceMinutes.any nightWindow && reasoned

/-- Source: Portaria 273/2013 [decreto] art. 54 n.º 4 (vigor 2021-02-16). The dispensa is valid 6 months, renewable
for equal periods: months covered after `renewals` renewals. -/
def dispensaValidMonths (renewals : Nat) : Nat := 6 * (renewals + 1)

theorem alvara_c_never_dispensed (as : List Alvara) (ms : List Nat) (r : Bool) (h : Alvara.C ∈ as) :
    dispensaEligible as ms r = false := by
  have : as.all (fun a => a == .A || a == .B) = false := by
    rw [List.all_eq_false]; exact ⟨.C, h, by decide⟩
  simp [dispensaEligible, this]

/-! ## Art. 58 — avarias; Art. 60 — verification -/

/-- Source: Portaria 273/2013 [decreto] art. 58 n.º 1 (vigor 2021-02-16). Alvará C holders and maintenance entities
intervene within 24 hours of the first of: fault detected, client request (hours). -/
def repairTimely (faultHour requestHour interventionHour : Nat) : Bool :=
  decide (interventionHour ≤ min faultHour requestHour + 24)

/-- Source: Portaria 273/2013 [decreto] art. 60 n.º 2 (vigor 2021-02-16). Operators sufficient (proportional to the
connections, a judgment input) and never fewer than one present. -/
def operatorsOk (present : Nat) (proportional : Bool) : Bool := decide (1 ≤ present) && proportional

/-- Source: Portaria 273/2013 [decreto] art. 60 n.º 4 (vigor 2021-02-16). Alarm records are kept for 5 years. -/
def mustRetainRecord (recorded today : Date) : Bool :=
  decide (today < ⟨recorded.y + 5, recorded.m, recorded.d⟩)

/-! ## Art. 67 — false alarms -/

inductive ReportKind | technicalInspection | userErrorReport
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 1 (vigor 2021-02-16). Kind of report after a confirmed alarm that
proves false. -/
def reportKind (userError : Bool) : ReportKind := if userError then .userErrorReport else .technicalInspection

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 2 (vigor 2021-02-16). Report to the force within 10 business days
after both the alarm and the force's communication; `bdAfterStart` counts from the later of the two. -/
def reportStart (alarmDay forceCommDay : Nat) : Nat := max alarmDay forceCommDay
def reportTimely (bdAfterStart : Nat) : Bool := decide (bdAfterStart ≤ 10)

inductive Inspector | registoPrevioHolder | centralOperator
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 4 (vigor 2021-02-16). The inspection belongs to the registo
prévio holder when it ensures installation, maintenance or assistance. -/
def inspector (holderEnsuresMaintenance : Bool) : Inspector :=
  if holderEnsuresMaintenance then .registoPrevioHolder else .centralOperator

structure FalseAlarm where
  day : Nat
  connection : Nat
  userError : Bool
  deriving Repr

def qualifying (conn t : Nat) (a : FalseAlarm) : Bool :=
  a.connection == conn && !a.userError && decide (a.day ≤ t) && decide (t < a.day + 60)

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 7 (vigor 2021-02-16). Suspension and technical intervention when,
within 60 days, three confirmed false alarms from the same connection occur, not due to user error. -/
def suspensionTriggered (alarms : List FalseAlarm) (conn t : Nat) : Bool :=
  decide (3 ≤ alarms.countP (qualifying conn t))

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 8 (vigor 2021-02-16). Result communicated within 20 business
days of the n.º 7 trigger. -/
def suspensionReportTimely (bdAfterTrigger : Nat) : Bool := decide (bdAfterTrigger ≤ 20)

theorem user_errors_never_suspend (alarms : List FalseAlarm) (conn t : Nat)
    (h : ∀ a ∈ alarms, a.userError = true) : suspensionTriggered alarms conn t = false := by
  have : alarms.countP (qualifying conn t) = 0 := by
    rw [List.countP_eq_zero]
    intro a ha
    simp [qualifying, h a ha]
  simp [suspensionTriggered, this]

theorem two_alarms_never_suspend (a b : FalseAlarm) (conn t : Nat) :
    suspensionTriggered [a, b] conn t = false := by
  simp only [suspensionTriggered, List.countP_cons, List.countP_nil]
  split <;> split <;> simp

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 4 a) (vigor 2019-09-06). Coima for a leve contraordenação by a legal
person: 1 500 € to 7 500 € (cents). -/
def leveFrameColetiva : Cents × Cents := (150000, 750000)

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 5 a) (vigor 2019-09-06). Coima for a leve contraordenação by a natural
person: 150 € to 750 € (cents). -/
def leveFrameSingular : Cents × Cents := (15000, 75000)

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 67 n.º 9 (vigor 2021-02-16). Breach of n.º 1 or 3 is the leve
contraordenação of Lei 34/2013 art. 59 n.º 3 c); other breaches of the regulation fall, absent another class, in the
residual leve class of art. 59 n.º 3 d). -/
def falseAlarmBreachGravity (_breachN1orN3 : Bool) : Gravity := .leve

def frame (singular : Bool) : Gravity → Option (Cents × Cents)
  | .leve => some (if singular then leveFrameSingular else leveFrameColetiva)
  | _ => none

theorem n9_same_frame_as_residual (b s : Bool) :
    frame s (falseAlarmBreachGravity b) = frame s .leve := rfl

/-! ## Art. 71 and 72 — transport of values -/

/-- Source: Portaria 273/2013 [decreto] art. 71 (vigor 2021-02-16). Alvará/licença D holders report incidents to the
PSP in SIGESP as soon as possible and never beyond 24 hours. -/
def incidentReportTimely (hoursAfterIncident : Nat) : Bool := decide (hoursAfterIncident ≤ 24)

/-- Source: Portaria 273/2013 [decreto] art. 72 (vigor 1900-01-01). Licensing needs the binding PSP opinion (n.º 1);
an accident that stopped circulation for more than 90 days requires a new inspection (n.º 2). -/
def reinspectionRequired (daysOutOfCirculation : Nat) : Bool := decide (90 < daysOutOfCirculation)

def vehicleLicensable (favourablePspOpinion registered : Bool) : Bool := favourablePspOpinion && registered

/-! ## Art. 73, 76, 78, 79, 80 — training entities -/

/-- 31 March of the year the document refers to. -/
def march31 (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: Portaria 273/2013 [decreto] art. 73 n.º 3 (vigor 2021-02-16). Failing to submit the activity plan by 31
March of its year makes an audit mandatory. -/
def auditRequired (year : Nat) (submitted : Option Date) : Bool :=
  match submitted with
  | some d => decide (march31 year < d)
  | none => true

/-- Source: Portaria 273/2013 [decreto] art. 80 n.º 4 (vigor 2021-02-16). Same consequence for the annual
self-assessment report due by 31 March (n.º 3). -/
def auditRequiredSelfAssessment := auditRequired

/-- Source: Portaria 273/2013 [decreto] art. 76 n.º 3 (vigor 2021-02-16). Dossier concluded within 10 days of the end
of the training, kept at the seat for five years. -/
def dossierTimely (trainingEnd concluded : Date) : Bool := decide (concluded.toDays ≤ trainingEnd.toDays + 10)

/-- A training day: continuous blocks (minutes) and the breaks between consecutive blocks (minutes). -/
structure TrainingDay where
  blocks : List Nat
  breaks : List Nat
  deriving Repr

/-- Source: Portaria 273/2013 [decreto] art. 76 n.º 4 (vigor 2021-02-16). At most 7 hours a day, no block beyond 2
consecutive hours, breaks of at least 10 minutes between blocks. -/
def trainingDayOk (t : TrainingDay) : Bool :=
  decide (t.blocks.sum ≤ 420) && t.blocks.all (· ≤ 120) && t.breaks.all (10 ≤ ·) &&
  decide (t.breaks.length + 1 = t.blocks.length ∨ t.blocks = [])

theorem sum_le_120_mul (l : List Nat) (h : l.all (· ≤ 120) = true) : l.sum ≤ 120 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp at h
    have := ih (by simpa using h.2)
    simp [List.sum_cons]
    omega

/-- A full 7-hour day needs at least 4 blocks, hence at least 3 breaks (30 minutes). -/
theorem full_day_needs_four_blocks (t : TrainingDay) (h : trainingDayOk t = true) (hs : t.blocks.sum = 420) :
    4 ≤ t.blocks.length ∧ 30 ≤ t.breaks.sum := by
  simp only [trainingDayOk, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨_, hb⟩, hbr⟩, hlen⟩ := h
  have h1 := sum_le_120_mul _ hb
  have h4 : 4 ≤ t.blocks.length := by omega
  refine ⟨h4, ?_⟩
  have hl : t.breaks.length + 1 = t.blocks.length := by
    rcases hlen with h | h
    · exact h
    · simp [h] at hs
  have key : ∀ l : List Nat, l.all (10 ≤ ·) = true → 10 * l.length ≤ l.sum := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
      simp at hl
      have := ih (by simpa using hl.2)
      simp [List.sum_cons]
      omega
  have := key _ hbr
  omega

/-- Source: Portaria 273/2013 [decreto] art. 78 (vigor 1900-01-01). Training at a place not registered: request at
least 10 business days ahead (n.º 2), then the art. 29 inspection procedure (n.º 3). -/
def unregisteredPlaceOk (bdAhead : Nat) (inspection : InspectionResult) : Bool :=
  decide (10 ≤ bdAhead) && inspection == .certificate

/-- Source: Portaria 273/2013 [decreto] art. 79 (vigor 2021-02-16). Ficha técnica at least 5 business days before the
action (n.º 1), changes at least two days before (n.º 2), results within 5 business days after the end (n.º 3). -/
def fichaTecnicaOk (bdAhead : Nat) (change : Option Date) (start : Date) (bdResultsAfterEnd : Nat) : Bool :=
  decide (5 ≤ bdAhead) &&
  (match change with
   | some c => decide (c.toDays + 2 ≤ start.toDays)
   | none => true) &&
  decide (bdResultsAfterEnd ≤ 5)

/-! ## Art. 81 — dogs -/

inductive Place | other | closedPublicSpace | sportsVenue | showVenue | crowdControl
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 81 (vigor 2021-02-16). Use of a dog: healthy and cared for, at most 8 h a
day and 48 h a week (n.º 2), not in the forbidden places (n.º 3), leash of at most 2,5 m and functional muzzle
(n.º 4). Hours in minutes, leash in centimetres. -/
def dogUseOk (healthy : Bool) (dailyMin : List Nat) (place : Place) (leashCm : Nat) (muzzle : Bool) : Bool :=
  healthy && dailyMin.all (· ≤ 480) && decide (dailyMin.sum ≤ 2880) && place == .other &&
  decide (leashCm ≤ 250) && muzzle

/-- Seven days at the daily maximum break the weekly cap: the 48 h cap binds before 8 h × 7. -/
theorem weekly_cap_binds : dogUseOk true (List.replicate 7 480) .other 250 true = false ∧
    dogUseOk true (List.replicate 6 480 ++ [0]) .other 250 true = true := by
  decide

end Law.Acts.Portaria_273_2013.P013
