import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 108/2018 (proteção contra radiações ionizantes), batch 001

## Articles formalized
Art. 2 (scope), art. 4 (the definitions that carry a threshold or a decidable condition: accelerator, ionising
radiation, space vehicle, high-activity sealed source, exemption/clearance levels, orphan and disused sources,
monitored zone, exposed and external worker, veterinary exclusion), art. 10 and 11 (cooperation and the 10/30-day
deadline for information requests), art. 14 n.os 2 and 4 (technical-support entities: five-year term, audit
follow-up), art. 22 (practices subject to registo or licence), art. 23 (exemption from comunicação prévia).

## Modelling choices and readings
* General rule, art. 189 (vigor 1900-01-01): «Os prazos previstos no presente decreto-lei contam-se
  nos termos previstos no Código do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87, the
  day of the event is not counted (b)), the period is suspended on Saturdays, Sundays and holidays
  (c)) unless it has more than six months (d)), and an end on a day on which the service is closed
  moves to the next working day (f)).
* So the 10 and 30 days of arts. 10 and 11 are counted by `cpaEnd C false` from the day of the
  request. "De imediato" (art. 11 n.º 1, emergencies) is not a period in days: the answer comes on
  the day of the request, even if the service is closed.
* The five years of art. 14 n.º 2 are the length of a term, not a period for an act before a
  service: the end is not transferred and may be a Sunday or a holiday.
* Art. 11 n.º 2: an extension must be decided by the authority, on a ground (complexity or the
  titular's request), must go beyond 10 days and not beyond 30. Art. 10 n.º 1 repeats the 10 days
  without the emergency rule or the extension; `art10_art11_differ` (emergency) and
  `art10_art11_differ_extension` (valid extension) show that the two numbers give different
  answers, and `plain_term` that without either the last day is the same. Art. 11 is read as the
  specific rule, art. 10 n.º 1 as the general statement; this is a drafting redundancy, not a
  finding.
* Art. 4 n.º 1 cy (zona vigiada) and ct (trabalhador exposto): the statute speaks of "limites de dose" in the plural;
  each relevant dose quantity is a pair (probable annual dose, limit) in the same unit. Zona vigiada: some dose is
  above 1/10 of its limit and none is above 3/10. Trabalhador exposto: some probable dose is above the limit for
  members of the public ("superior").
* Art. 4 n.º 1 b): the 1 MeV is strict ("superior a"), in keV. bw): wavelength at most 100 nm and frequency at
  least 3x10^15 Hz and capable of producing ions; both numbers are stated by the text so both are checked.
* Art. 4 n.º 1 as: the activity threshold is in anexo I of the decreto-lei, which is not part of this batch, so it
  is a parameter. bj/bk: the exemption level is "para o qual, ou abaixo do qual" (at most); the clearance level is a
  value the material "não podem exceder" (at most).
* Art. 22 n.º 2 and n.º 4: the practices are described by a record of facts. "Exceto os previstos no n.º 2" is
  attached only to alíneas a) and b) of n.º 4; alíneas c) to h) carry no exception (see finding).
* Art. 23 n.º 1: "não exceda" is at most; dose rates in nSv/h (1 µSv/h = 1000 nSv/h); voltage in volts.
  The exemption levels of anexo II are parameters (`Table`), per nuclide. "No total" is read per nuclide entry.
* Art. 23 n.º 5 uses "inferiores" (strictly below) where n.º 1 uses "não exceda" (at most): a quantity exactly at the
  level is exempt by n.º 1 a) but is not deemed low-risk by n.º 5 (`n1_vs_n5_at_level`).
* Art. 23 n.º 5 is read as deeming criterion a) of n.º 4 satisfied outright; n.º 6 ("depende") is read as the test
  when the practice is not deemed. The alternative reading (n.º 6 always required) is `criterionA_strict`, and
  `criterionA_readings_differ` gives the exact case where they differ.
* Art. 23 n.º 6 b): "da ordem dos 10 µSv" is read as at most 10 µSv per year (the text gives no tolerance); "sempre que
  exequível" makes the requirement conditional on a feasibility fact. Art. 23 n.º 8 deems "pequenas quantidades" safe;
  what counts as small and comparable is a Bool input.
* Judgment facts (risk "suficientemente baixo", practice "justificada") are Bool inputs.

## Findings
* `import_sealed_source_overlap` (art. 22): n.º 2 h) requires registo for "Importação, exportação e introdução em
  território nacional de fontes radioativas", and n.º 4 c) requires licence for "Qualquer prática que envolva fontes
  radioativas seladas" with no "exceto os previstos no n.º 2" (that carve-out is only in n.º 4 a) and b)). Importing a
  sealed source falls in both. Depends on reading n.º 4 c) literally ("qualquer prática") and not as yielding to the
  more specific n.º 2 h); n.º 1 ("registo ou licenciamento") gives no priority rule.

## Left out
Art. 4 n.º 1 definitions that are descriptive or open-textured (all others); art. 13 (triage); art. 14 n.os 1, 3, 5, 6;
art. 10 n.º 3 terms "a fixar" by the authority; art. 23 n.os 2 and 3 (revoked); art. 22 n.º 2 c), n.º 4 i), j) (revoked).
-/

namespace Law.Acts.DL_108_2018.P001

open Law.Prazos (Cal cpaEnd cpa_ge_cont)

/-! ## Art. 2: scope -/

inductive ExposureKind | occupational | publicExposure | medical
  deriving DecidableEq, Repr

inductive ExposureSituation | planned | existing | emergency
  deriving DecidableEq, Repr

structure ScopeFacts where
  /-- a practice involving use of ionising radiation (n.º 1) -/
  isPractice : Bool := false
  exposureKind : Option ExposureKind := none
  /-- the exposure can be ignored from the point of view of radiation protection (n.º 2) -/
  ignorable : Bool := false
  situation : Option ExposureSituation := none
  /-- n.º 3 a): handling etc. of radioactive material -/
  handlesRadioactiveMaterial : Bool := false
  /-- n.º 3 b): electrical equipment that emits ionising radiation, with components above 5 kV -/
  emitsIonising : Bool := false
  maxPotentialDifferenceVolts : Nat := 0
  /-- n.º 3 c): human activity with natural sources that significantly raises exposure -/
  naturalSourceSignificantIncrease : Bool := false
  /-- n.º 3 d): radon indoors, building materials, continued exposure after emergency or past activity -/
  radonBuildingOrContinuedExposure : Bool := false
  /-- n.º 3 e): emergency preparedness, planning and management -/
  emergencyPreparedness : Bool := false

/-- Source: DL 108/2018 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Scope: every practice involving ionising radiation. -/
def scopeN1 (f : ScopeFacts) : Bool := f.isPractice

/-- Source: DL 108/2018 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Occupational, public or medical exposure that is not ignorable and is a planned, existing or emergency situation. -/
def scopeN2 (f : ScopeFacts) : Bool :=
  f.exposureKind.isSome && !f.ignorable && f.situation.isSome

/-- Source: DL 108/2018 [decreto] art. 2 n.º 3 b) (vigor 1900-01-01). Electrical equipment emitting ionising radiation with a component above 5 kV (5000 V, strict). -/
def scopeN3b (f : ScopeFacts) : Bool := f.emitsIonising && decide (5000 < f.maxPotentialDifferenceVolts)

/-- Source: DL 108/2018 [decreto] art. 2 n.º 3 a), c), d), e) (vigor 1900-01-01). The other particular cases listed in n.º 3. -/
def scopeN3other (f : ScopeFacts) : Bool :=
  f.handlesRadioactiveMaterial || f.naturalSourceSignificantIncrease || f.radonBuildingOrContinuedExposure
    || f.emergencyPreparedness

/-- Source: DL 108/2018 [decreto] art. 2 n.os 1 to 3 (vigor 1900-01-01). The decreto-lei applies when any of n.º 1, n.º 2 or the cases of n.º 3 holds. -/
def inScope (f : ScopeFacts) : Bool := scopeN1 f || scopeN2 f || scopeN3b f || scopeN3other f

/-- A 5 kV device that emits ionising radiation is in scope even if it is not a "practice" and no exposure was recorded. -/
theorem scope_equipment_alone :
    inScope { emitsIonising := true, maxPotentialDifferenceVolts := 5001 } = true := by decide

/-- Exactly 5 kV is not "superior a 5 kV": the equipment alone is out of scope. -/
theorem scope_equipment_5kV :
    inScope { emitsIonising := true, maxPotentialDifferenceVolts := 5000 } = false := by decide

/-- An ignorable exposure alone is out of scope. -/
theorem scope_ignorable_exposure :
    inScope { exposureKind := some .publicExposure, ignorable := true, situation := some .planned } = false := by decide

/-! ## Art. 4: definitions with decidable content -/

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 b) (vigor 2024-01-01). Accelerator: equipment emitting ionising radiation of energy above 1 MeV (1000 keV, strict). -/
def isAccelerator (acceleratesParticles : Bool) (emittedEnergyKeV : Nat) : Bool :=
  acceleratesParticles && decide (1000 < emittedEnergyKeV)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 bw) (vigor 2024-01-01). Ionising radiation: wavelength at most 100 nm (in pm), frequency at least 3x10^15 Hz, able to produce ions directly or indirectly. -/
def isIonisingRadiation (wavelengthPm frequencyHz : Nat) (canIonise : Bool) : Bool :=
  decide (wavelengthPm ≤ 100000) && decide (3000000000000000 ≤ frequencyHz) && canIonise

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 cw) (vigor 2024-01-01). Space vehicle: crewed and designed to operate above 100 km (strict) above sea level. -/
def isSpaceVehicle (crewed : Bool) (designedAltitudeMetres : Nat) : Bool :=
  crewed && decide (100000 < designedAltitudeMetres)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 as) (vigor 2024-01-01). High-activity sealed source: sealed source whose activity is at least the anexo I value for the radionuclide (parameter). -/
def isHighActivitySealedSource (sealed : Bool) (activityBq anexoIValueBq : Nat) : Bool :=
  sealed && decide (anexoIValueBq ≤ activityBq)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 bj) (vigor 2024-01-01). A source is outside licence/registo when its activity (or concentration) is at or below the exemption level. -/
def belowExemptionLevel (value level : Nat) : Bool := decide (value ≤ level)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 bk) (vigor 2024-01-01). Material from regulated practices may be released from regulatory control only if its activity concentration does not exceed the clearance level. -/
def mayBeReleased (concentration clearanceLevel : Nat) : Bool := decide (concentration ≤ clearanceLevel)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 bc) (vigor 2024-01-01). A dose limit may not be exceeded by any individual in the period. -/
def respectsDoseLimit (dose limit : Nat) : Bool := decide (dose ≤ limit)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 aq) (vigor 2024-01-01). Orphan source: a radioactive source that is not exempt and is not under regulatory control. -/
def isOrphanSource (isRadioactiveSource exempt underRegulatoryControl : Bool) : Bool :=
  isRadioactiveSource && !exempt && !underRegulatoryControl

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 ap) (vigor 2024-01-01). Disused source: a sealed source no longer used nor meant to be used for its licensed or registered practice, but still needing safe management. -/
def isDisusedSource (sealed stillUsedOrIntended stillNeedsSafeManagement : Bool) : Bool :=
  sealed && !stillUsedOrIntended && stillNeedsSafeManagement

/-- Pairs (probable annual dose, dose limit) in one common unit, one per dose quantity. -/
abbrev DosePairs := List (Nat × Nat)

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 cy) (vigor 2024-01-01). Monitored zone: some probable annual dose above one tenth of its limit, none above three tenths. -/
def isZonaVigiada (ps : DosePairs) : Bool :=
  ps.any (fun p => decide (p.2 < 10 * p.1)) && ps.all (fun p => decide (10 * p.1 ≤ 3 * p.2))

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 ct) (vigor 2024-01-01). Exposed worker: probable dose above some dose limit fixed for members of the public (pairs are dose, public limit). -/
def isExposedWorker (underWork : Bool) (ps : DosePairs) : Bool :=
  underWork && ps.any (fun p => decide (p.2 < p.1))

/-- Source: DL 108/2018 [decreto] art. 4 n.º 1 cu) (vigor 2024-01-01). External worker: an exposed worker not hired by the entity responsible for the monitored and controlled zones but working in them (apprentices and students included). -/
def isExternalWorker (exposed hiredByResponsibleEntity worksInZones : Bool) : Bool :=
  exposed && !hiredByResponsibleEntity && worksInZones

/-- Source: DL 108/2018 [decreto] art. 4 n.º 2 (vigor 2024-01-01). Veterinary practice is neither medical exposure nor non-medical imaging exposure, whatever the facts otherwise say. -/
def countsAsMedicalExposure (veterinary : Bool) (medicalExposureFacts : Bool) : Bool :=
  !veterinary && medicalExposureFacts

/-- A zona vigiada never has a dose above 3/10 of its limit, so it is disjoint from any zone defined by exceeding that. -/
theorem zonaVigiada_no_dose_above_three_tenths (ps : DosePairs) (h : isZonaVigiada ps = true)
    (p : Nat × Nat) (hp : p ∈ ps) : 10 * p.1 ≤ 3 * p.2 := by
  unfold isZonaVigiada at h
  simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  exact h.2 p hp

/-- One quantity at exactly 1/10 of its limit does not make a zona vigiada (strict "ultrapassar"); one unit above does. -/
theorem zonaVigiada_lower_cliff :
    isZonaVigiada [(10, 100)] = false ∧ isZonaVigiada [(11, 100)] = true := by decide

/-- A single quantity at exactly 3/10 is still a zona vigiada; above it is not. -/
theorem zonaVigiada_upper_cliff :
    isZonaVigiada [(30, 100)] = true ∧ isZonaVigiada [(31, 100)] = false := by decide

/-- A worker in a zona vigiada by a single quantity (between 1/10 and 3/10 of the worker limit) is not by that fact an
exposed worker if the public limit is at least 3/10 of that limit: the two definitions only line up through the numbers
of the limits (not given in this batch). Example with public limit 1 mSv, worker limit 20 mSv, dose 5 mSv. -/
theorem zonaVigiada_worker_not_nec_exposed_example :
    isZonaVigiada [(5, 20)] = true ∧ isExposedWorker true [(5, 1)] = true := by decide

theorem veterinary_never_medical (m : Bool) : countsAsMedicalExposure true m = false := by
  simp [countsAsMedicalExposure]

/-! ## Art. 10 and 11: information requests -/

structure InfoRequest where
  emergency : Bool
  /-- the authority decided to extend the term (art. 11 n.º 2) -/
  authorityExtends : Bool
  complexInformation : Bool
  titularRequestedExtension : Bool
  extensionDays : Nat

/-- Source: DL 108/2018 [decreto] art. 11 n.º 2 (vigor 1900-01-01). An extension is valid if the authority decides it for complexity or at the titular's request, beyond 10 and up to 30 days. -/
def extensionValid (r : InfoRequest) : Bool :=
  r.authorityExtends && (r.complexInformation || r.titularRequestedExtension)
    && decide (10 < r.extensionDays) && decide (r.extensionDays ≤ 30)

/-- Source: DL 108/2018 [decreto] art. 11 n.º 1 and art. 189 (vigor 1900-01-01). Days of the CPA
that the titular has: immediately (0) in an emergency, otherwise 10, or the valid extended term. -/
def allowedDays (r : InfoRequest) : Nat :=
  if r.emergency then 0 else if extensionValid r then r.extensionDays else 10

/-- Source: DL 108/2018 [decreto] art. 11 n.º 1 and art. 189 (vigor 1900-01-01). Last day to answer
a request made on day `requested`: that same day in an emergency, otherwise the end of the period.
-/
def answerDeadline (C : Cal) (r : InfoRequest) (requested : Nat) : Nat :=
  if r.emergency then requested else cpaEnd C false requested (allowedDays r)

/-- Source: DL 108/2018 [decreto] art. 11 n.º 1 and art. 189 (vigor 1900-01-01). The titular
complies if it answers by the last day, and not before the request. -/
def respondsInTime (C : Cal) (r : InfoRequest) (requested answered : Nat) : Bool :=
  decide (requested ≤ answered) && decide (answered ≤ answerDeadline C r requested)

/-- Source: DL 108/2018 [decreto] art. 10 n.º 1 and art. 189 (vigor 1900-01-01). Stated rule: the
titular provides all relevant information within 10 days of the request. -/
def art10Compliant (C : Cal) (requested answered : Nat) : Bool :=
  decide (requested ≤ answered) && decide (answered ≤ cpaEnd C false requested 10)

/-- Source: DL 108/2018 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The titular must give the authority access at any time, announced or not. -/
def accessDutyMet (granted : Bool → Nat → Bool) : Prop := ∀ announced time, granted announced time = true

/-- Source: DL 108/2018 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Any change relevant for radiation protection must be communicated by the titular. -/
def mustCommunicateChange (relevantForProtection : Bool) : Bool := relevantForProtection

/-- The allowed term never exceeds 30 days. -/
theorem allowedDays_le_30 (r : InfoRequest) : allowedDays r ≤ 30 := by
  unfold allowedDays
  split
  · omega
  · split
    · unfold extensionValid at *
      rename_i _ h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      exact h.2
    · omega

/-- Art. 10 n.º 1 and art. 11 give different answers in an emergency: an answer on the day after the
request is on time under art. 10 but late under art. 11. -/
theorem art10_art11_differ (C : Cal) (r : InfoRequest) (s : Nat) (h : r.emergency = true) :
    respondsInTime C r s (s + 1) = false ∧ art10Compliant C s (s + 1) = true := by
  have := cpa_ge_cont C s 10
  constructor
  · simp [respondsInTime, answerDeadline, h]
  · simp only [art10Compliant, Bool.and_eq_true, decide_eq_true_eq]
    omega

/-- They also differ with a valid extension that ends after the 10 days: the last day of the
extended period is on time under art. 11 but late under art. 10. -/
theorem art10_art11_differ_extension (C : Cal) (r : InfoRequest) (s : Nat)
    (h : r.emergency = false) (hv : extensionValid r = true)
    (hd : cpaEnd C false s 10 < cpaEnd C false s r.extensionDays) :
    respondsInTime C r s (cpaEnd C false s r.extensionDays) = true ∧
      art10Compliant C s (cpaEnd C false s r.extensionDays) = false := by
  have := cpa_ge_cont C s r.extensionDays
  constructor
  · simp [respondsInTime, answerDeadline, allowedDays, h, hv]
    omega
  · simp only [art10Compliant, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    omega

/-- Without emergency or valid extension art. 11 gives the same last day as art. 10 n.º 1. -/
theorem plain_term (C : Cal) (r : InfoRequest) (s : Nat) (h1 : r.emergency = false)
    (h2 : extensionValid r = false) : answerDeadline C r s = cpaEnd C false s 10 := by
  simp [answerDeadline, allowedDays, h1, h2]

/-- An extension of exactly 10 days (not beyond) is not valid. -/
theorem extension_must_exceed_10 (r : InfoRequest) (h : r.extensionDays = 10) : extensionValid r = false := by
  simp [extensionValid, h]

/-! ## Art. 14: technical-support entities -/

open Law in
/-- Last day of the term: `n` years after `t`, clamped to the last day of the month if the day does not exist. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.d > Date.daysInMonth y t.m then ⟨y, t.m, Date.daysInMonth y t.m⟩ else ⟨y, t.m, t.d⟩

open Law in
/-- Source: DL 108/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Entities are selected for five-year periods, renewable: the end of the term after `renewals` renewals. -/
def supportEntityTermEnd (selection : Date) (renewals : Nat) : Date := addYears selection (5 * (renewals + 1))

/-- Source: DL 108/2018 [decreto] art. 14 n.º 4 (vigor 1900-01-01). The authority must inform the responsible members of Government if proposed audit corrections are not implemented by the deadline it sets. -/
def mustInformGovernment (correctionsProposed implementedByDeadline : Bool) : Bool :=
  correctionsProposed && !implementedByDeadline

open Law in
/-- A selection on 29 February ends on 28 February five years later, when that year is not leap. -/
theorem termEnd_leap_clamp :
    supportEntityTermEnd ⟨2024, 2, 29⟩ 0 = ⟨2029, 2, 28⟩ := by decide

/-! ## Art. 22: registo or licence -/

structure Practice where
  dentalRadiodiagnosis : Bool := false
  boneDensitometry : Bool := false
  veterinaryGenerator : Bool := false
  fixedBaggageInspection : Bool := false
  xrf : Bool := false
  industrialProcessRadiography : Bool := false
  importExportIntroSources : Bool := false
  /-- the radiation source of the equipment is a radiation generator -/
  sourceIsGenerator : Bool := false
  maxVoltageKV : Nat := 0
  operatesGeneratorAcceleratorOrSource : Bool := false
  medicalOrNonMedicalImaging : Bool := false
  electronMicroscope : Bool := false
  involvesSealedSources : Bool := false
  releasesEffluents : Bool := false
  /-- effective dose to the public from the releases, µSv per year -/
  effluentPublicDoseMicroSv : Nat := 0
  addsRadioactiveToProducts : Bool := false
  administersRadioactive : Bool := false
  managesSpentFuelOrWaste : Bool := false
  nuclearInstallationOrUraniumMine : Bool := false

/-- Source: DL 108/2018 [decreto] art. 22 n.º 2 (vigor 2024-01-01). Practices for which registo is mandatory (alíneas a), b), d) to h); c) is revoked). -/
def registoMandatory (p : Practice) : Bool :=
  p.dentalRadiodiagnosis || p.boneDensitometry || p.veterinaryGenerator
    || (p.fixedBaggageInspection && p.sourceIsGenerator && decide (p.maxVoltageKV ≤ 160))
    || (p.xrf && p.sourceIsGenerator)
    || (p.industrialProcessRadiography && p.sourceIsGenerator && decide (p.maxVoltageKV ≤ 150))
    || p.importExportIntroSources

inductive LegalEvent | transmission | encumbrance | modification | termination
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 22 n.º 3 (vigor 2024-01-01). Legal acts or facts that transfer, encumber, modify or extinguish a practice are also subject to registo. -/
def eventRequiresRegisto (e : Option LegalEvent) : Bool := e.isSome

/-- Source: DL 108/2018 [decreto] art. 22 n.º 4 a) (vigor 2024-01-01). Licence: generators, accelerators or sources for medical exposure or non-medical imaging, except those in n.º 2. -/
def licenceA (p : Practice) : Bool :=
  p.operatesGeneratorAcceleratorOrSource && p.medicalOrNonMedicalImaging && !registoMandatory p

/-- Source: DL 108/2018 [decreto] art. 22 n.º 4 b) (vigor 2024-01-01). Licence: generators, accelerators or sources for other purposes, except those in n.º 2 and electron microscopes. -/
def licenceB (p : Practice) : Bool :=
  p.operatesGeneratorAcceleratorOrSource && !p.medicalOrNonMedicalImaging && !registoMandatory p
    && !p.electronMicroscope

/-- Source: DL 108/2018 [decreto] art. 22 n.º 4 c) to h) (vigor 2024-01-01). Licence for sealed sources, effluents giving the public more than 0,3 mSv/year (strict), radioactive additions to products, administration to people or animals, spent fuel and waste, nuclear installations and uranium mines. No exception for n.º 2. -/
def licenceCtoH (p : Practice) : Bool :=
  p.involvesSealedSources
    || (p.releasesEffluents && decide (300 < p.effluentPublicDoseMicroSv))
    || p.addsRadioactiveToProducts || p.administersRadioactive || p.managesSpentFuelOrWaste
    || p.nuclearInstallationOrUraniumMine

/-- Source: DL 108/2018 [decreto] art. 22 n.º 4 (vigor 2024-01-01). Licence is mandatory if any of alíneas a) to h) applies. -/
def licenceRequired (p : Practice) : Bool := licenceA p || licenceB p || licenceCtoH p

/-- FINDING. Importing a sealed radioactive source needs registo (n.º 2 h)) and a licence (n.º 4 c), which has no
exception for n.º 2). Depends on reading n.º 4 c) "qualquer prática que envolva fontes radioativas seladas" literally. -/
theorem import_sealed_source_overlap :
    ∃ p : Practice, registoMandatory p = true ∧ licenceRequired p = true :=
  ⟨{ importExportIntroSources := true, involvesSealedSources := true }, by decide⟩

/-- Alíneas a) and b) of n.º 4 never overlap with n.º 2 (their exception works). -/
theorem licenceAB_excludes_registo (p : Practice) (h : licenceA p || licenceB p = true) :
    registoMandatory p = false := by
  unfold licenceA licenceB at h
  cases hr : registoMandatory p <;> simp_all

/-- A fixed baggage-inspection generator at 160 kV needs registo; at 161 kV it needs a licence (n.º 4 b)) and no registo. -/
theorem baggage_cliff :
    let mk (kv : Nat) : Practice :=
      { fixedBaggageInspection := true, sourceIsGenerator := true, maxVoltageKV := kv,
        operatesGeneratorAcceleratorOrSource := true }
    (registoMandatory (mk 160) = true ∧ licenceRequired (mk 160) = false) ∧
    (registoMandatory (mk 161) = false ∧ licenceRequired (mk 161) = true) := by decide

/-- Effluent doses: exactly 0,3 mSv/year is not licensed under n.º 4 d), 301 µSv is. -/
theorem effluent_cliff :
    licenceRequired { releasesEffluents := true, effluentPublicDoseMicroSv := 300 } = false ∧
    licenceRequired { releasesEffluents := true, effluentPublicDoseMicroSv := 301 } = true := by decide

/-- A practice that needs neither registo nor licence exists (e.g. an electron microscope), so the two lists do not exhaust the practices. -/
theorem electron_microscope_neither :
    registoMandatory { operatesGeneratorAcceleratorOrSource := true, electronMicroscope := true } = false ∧
    licenceRequired { operatesGeneratorAcceleratorOrSource := true, electronMicroscope := true } = false := by decide

/-! ## Art. 23: exemption from comunicação prévia -/

/-- Exemption levels per nuclide (anexo II): total activity and activity concentration; parameters. -/
structure Table where
  activity : Nat → Nat
  concentration : Nat → Nat

structure Material where
  nuclide : Nat
  totalActivity : Nat
  concentration : Nat

/-- Source: DL 108/2018 [decreto] art. 23 n.º 1 a) (vigor 2024-01-01). Justified practice with radioactive materials whose total activity does not exceed the anexo II level. -/
def exemptByActivity (justified : Bool) (anexoII : Table) (ms : List Material) : Bool :=
  justified && ms.all (fun m => decide (m.totalActivity ≤ anexoII.activity m.nuclide))

/-- Source: DL 108/2018 [decreto] art. 23 n.º 1 b) (vigor 2024-01-01). Justified practice with radioactive materials whose activity concentrations do not exceed the anexo II levels. -/
def exemptByConcentration (justified : Bool) (anexoII : Table) (ms : List Material) : Bool :=
  justified && ms.all (fun m => decide (m.concentration ≤ anexoII.concentration m.nuclide))

/-- Source: DL 108/2018 [decreto] art. 23 n.º 1 c) (vigor 2024-01-01). Justified: apparatus with a sealed source whose dose rate at 0,1 m from any accessible surface does not exceed 1 µSv/h (1000 nSv/h). -/
def exemptSealedApparatus (justified hasSealedSource : Bool) (doseRateNSvPerH : Nat) : Bool :=
  justified && hasSealedSource && decide (doseRateNSvPerH ≤ 1000)

/-- Source: DL 108/2018 [decreto] art. 23 n.º 1 d) (vigor 2024-01-01). Justified: electrical apparatus that is a cathode-ray display tube or runs at no more than 30 kV, and whose dose rate at 0,1 m does not exceed 1 µSv/h. -/
def exemptElectrical (justified crt : Bool) (voltageVolts doseRateNSvPerH : Nat) : Bool :=
  justified && (crt || decide (voltageVolts ≤ 30000)) && decide (doseRateNSvPerH ≤ 1000)

/-- Facts for the n.º 4 to n.º 8 route. -/
structure Route4 where
  /-- risk low enough that regulation is not warranted (n.º 4 a)), outside the deemed cases -/
  riskLowByJudgment : Bool
  /-- the type of practice has been considered justified (n.º 4 b)) -/
  justifiedType : Bool
  /-- intrinsically safe other than through n.º 8 (n.º 4 c)) -/
  intrinsicallySafeOtherwise : Bool
  /-- n.º 8: small quantities or low concentrations comparable to the Quadro A or B values -/
  smallComparableToTables : Bool
  /-- n.º 6 a): the workers need not be classified as exposed -/
  workersNotExposed : Bool
  /-- n.º 6 b): the criteria are feasible to meet -/
  feasible : Bool
  artificialDoseMicroSv : Nat
  naturalIncrementMicroSv : Nat
  /-- n.º 7: the assessment counts solid-waste disposal/recycling pathways as well as effluents -/
  assessmentIncludesAllPathways : Bool
  /-- the practice is the recycling of construction-waste materials or a specific exposure pathway (drinking water) -/
  recyclingConstructionWasteOrSpecificPathway : Bool

/-- Source: DL 108/2018 [decreto] art. 23 n.º 5 a) (vigor 2024-01-01). Deemed low-risk: every quantity or concentration below (strictly) the values of Quadro A Parte 1 or Quadro B. -/
def deemedLowRiskA (quadroAPart1 quadroB : Table) (ms : List Material) : Bool :=
  ms.all (fun m =>
    decide (m.totalActivity < quadroAPart1.activity m.nuclide)
    || decide (m.concentration < quadroAPart1.concentration m.nuclide)
    || decide (m.totalActivity < quadroB.activity m.nuclide)
    || decide (m.concentration < quadroB.concentration m.nuclide))

/-- Source: DL 108/2018 [decreto] art. 23 n.º 5 b) (vigor 2024-01-01). Deemed low-risk: below Quadro A Parte 2, except recycling of construction-waste materials and specific pathways. -/
def deemedLowRiskB (quadroAPart2 : Table) (r : Route4) (ms : List Material) : Bool :=
  !r.recyclingConstructionWasteOrSpecificPathway
  && ms.all (fun m =>
    decide (m.totalActivity < quadroAPart2.activity m.nuclide)
    || decide (m.concentration < quadroAPart2.concentration m.nuclide))

/-- Source: DL 108/2018 [decreto] art. 23 n.º 6 (vigor 2024-01-01). Criterion a) of n.º 4 depends on workers not being exposed workers and, where feasible, on doses to the public of at most 10 µSv/year (artificial) and an increment of at most 1 mSv/year (natural, assessed on all pathways per n.º 7). -/
def n6Conditions (r : Route4) : Bool :=
  r.workersNotExposed
  && (!r.feasible || (decide (r.artificialDoseMicroSv ≤ 10)
        && decide (r.naturalIncrementMicroSv ≤ 1000) && r.assessmentIncludesAllPathways))

/-- Source: DL 108/2018 [decreto] art. 23 n.º 4 a), n.º 5 and n.º 6 (vigor 2024-01-01). Criterion a): deemed by n.º 5, otherwise the judgment of low risk plus the n.º 6 conditions. -/
def criterionA (deemed : Bool) (r : Route4) : Bool := deemed || (r.riskLowByJudgment && n6Conditions r)

/-- Alternative reading: n.º 6 is always required, n.º 5 only deems the risk part. -/
def criterionA_strict (deemed : Bool) (r : Route4) : Bool := (deemed || r.riskLowByJudgment) && n6Conditions r

/-- Source: DL 108/2018 [decreto] art. 23 n.º 4 and n.º 8 (vigor 2024-01-01). Exempt from comunicação prévia: criteria a), b), c) cumulatively; c) holds if intrinsically safe or deemed so by n.º 8. -/
def exemptByN4 (deemed : Bool) (r : Route4) : Bool :=
  criterionA deemed r && r.justifiedType && (r.intrinsicallySafeOtherwise || r.smallComparableToTables)

/-- The two readings of n.º 5 versus n.º 6 differ exactly when the practice is deemed low-risk but the n.º 6 conditions fail. -/
theorem criterionA_readings_differ (r : Route4) (h : n6Conditions r = false) :
    criterionA true r = true ∧ criterionA_strict true r = false := by
  simp [criterionA, criterionA_strict, h]

/-- When n.º 6 holds, the two readings agree. -/
theorem criterionA_readings_agree (d : Bool) (r : Route4) (h : n6Conditions r = true) :
    criterionA d r = criterionA_strict d r := by
  cases d <;> simp [criterionA, criterionA_strict, h]

/-- At exactly the exemption level, n.º 1 a) exempts ("não exceda") but n.º 5 a) does not deem low-risk ("inferiores"). -/
theorem n1_vs_n5_at_level (lvl : Nat) (nuc : Nat) :
    let t : Table := ⟨fun _ => lvl, fun _ => lvl⟩
    let m : Material := ⟨nuc, lvl, lvl⟩
    exemptByActivity true t [m] = true ∧ deemedLowRiskA t t [m] = false := by
  simp [exemptByActivity, deemedLowRiskA]

/-- n.º 6: with feasibility, an artificial-nuclide dose of 11 µSv/year fails and 10 passes. -/
theorem n6_artificial_cliff (r : Route4) (hw : r.workersNotExposed = true) (hf : r.feasible = true)
    (hn : r.naturalIncrementMicroSv = 0) (hp : r.assessmentIncludesAllPathways = true) :
    (r.artificialDoseMicroSv = 10 → n6Conditions r = true) ∧
    (r.artificialDoseMicroSv = 11 → n6Conditions r = false) := by
  constructor <;> intro h <;> simp [n6Conditions, hw, hf, hn, hp, h]

/-- If the criteria are not feasible, doses are not tested, only the worker condition. -/
theorem n6_infeasible_skips_doses (r : Route4) (hw : r.workersNotExposed = true) (hf : r.feasible = false) :
    n6Conditions r = true := by
  simp [n6Conditions, hw, hf]

end Law.Acts.DL_108_2018.P001
