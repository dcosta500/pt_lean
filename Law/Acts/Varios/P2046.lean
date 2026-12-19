import Law.Common

/-!
# Varios batch 2046: technical requirements of health units — medical clinics (Portaria 92/2024), ambulatory
# surgery (Portaria 97/2024), radiology (Portaria 100/2024), nuclear medicine (Portaria 93/2024) — and the
# transitional MCDT rule of Portarias 322-B/2024 and 322-C/2024

## Articles formalized
* Portaria 92/2024 art. 2 (definition of clinic; small-surgery criteria ≤ 30 min, incision ≤ 3 cm, local
  anaesthesia without anaesthetist, no post-surgical care; units with internment excluded), 7 (retention ≥ 5 years
  unless the law sets longer), 10 (doctor as clinical director, presence, one directorship per professional except
  sole-professional consultórios, 30-day replacement), 13 (ceiling 2,40 m, lift 2,40 × 1,30 × 2,10 m, medicine
  storage), 17 (exemption of strictly individual consultórios: < 1000 consultations a year and home-feasible acts),
  20 (five-year adaptation from entry into force).
* Portaria 97/2024 art. 2 (ambulatory surgery: programmed, operating theatre, admission and discharge < 24 h), 7
  (retention), 8 (instruction documents; staff list within 30 days of the licence), 10 (surgical or anaesthesiology
  director, presence, 30-day replacement), 14 (ceiling 2,40 m, doors 1,40 m, corridors 2,20 / 1,80 / 1,40 m, lift),
  19 (five-year adaptation).
* Portaria 100/2024 art. 9 (retention), 13 (radiologist director, 30-day replacement), 17 (corridor and door minima
  only with internment, changing room dispensable if privacy is assured, lift), 23 (five-year adaptation).
* Portaria 93/2024 art. 7 (retention), 9 (instruction documents; staff list within 30 days of the licence or
  declaration), 11 (nuclear-medicine director, specialist present during procedures, 30-day replacement), 15
  (ceiling, corridors, doors, lift).
* Portaria 322-B/2024 art. 7 and Portaria 322-C/2024 art. 7 (non-contracted entities with a prescription site may
  perform the prescribed MCDT until 2025-03-31 at convention conditions and prices; spent at the DB snapshot).

## Modelling choices and readings
* Lengths in centimetres; durations in minutes or hours; day counts on day numbers (trigger day excluded).
* Entry into force "no dia seguinte ao da sua publicação" with the publication dates in the DB headers
  (92/2024 and 93/2024: 2024-03-11; 97/2024: 2024-03-12; 100/2024: 2024-03-13; 322-B/C: 2024-12-10). Five years are
  added on the calendar label (`plusYears`).
* Portaria 92/2024 art. 2 n.º 2 lists the small-surgery criteria after «nomeadamente»; they are read cumulatively
  (a, b-i or b-ii, c, d) as the operative test. Leges-artis judgments are Boolean inputs.
* Portaria 92/2024 art. 10 n.º 5: directorships in consultórios where the director is the only professional are not
  counted toward the one-directorship limit.
* Cross-references to paragraphs are modelled as a lookup (`Para`) so that the literal and the intended readings can
  both be evaluated.

## Findings
1. Portaria 92/2024 art. 10 n.º 4 and n.º 6 attach the presence duty and the 30-day replacement duty of the diretor
   de serviço to «no caso previsto no número anterior» / «no caso previsto no n.º 3», but n.º 3 is «(Revogado.)»; the
   integrated-establishment case is n.º 2. Portaria 100/2024 art. 13 n.º 4 does the same for the replacement duty
   («no caso previsto no número anterior», n.º 3 «[Revogado.]»). Read literally, the diretor de serviço of a clinic or
   radiology unit inside a multi-activity establishment has neither duty (`p92_literal_no_service_director_duty`,
   `p100_literal_no_service_director_duty`, `readings_differ`), while the twin rules of Portaria 97/2024 art. 10 n.º 3
   / n.º 5 and Portaria 93/2024 art. 11 n.º 5 point correctly to their n.º 2 (`twins_point_correctly`). Depends on
   reading the references literally rather than as n.º 2.

## Notes (not findings)
* Portaria 92/2024 art. 7 n.º 2 lacks its verb («As clínicas ... durante um mínimo de cinco anos ... os seguintes
  documentos»); read as "devem conservar", as in the twin articles.
* Portaria 97/2024 art. 8 c) counts the 30 days only «a contar da data da licença de funcionamento» although the
  process may end in a declaração de conformidade; Portaria 93/2024 art. 9 c) covers both. Modelled as written.
* Portaria 97/2024 art. 7 n.º 3 h) is garbled in the DB («demonstrativo do cumpcópia da declaração ...»): DB artefact.
* Portaria 93/2024 art. 15 n.º 13 requires «auditorias regulares» of life-support equipment where the twins say
  «ensaios regulares»; no number involved.
* Portaria 92/2024 art. 20 n.º 2 is revoked, so (unlike 97/2024 art. 19 n.º 2 and 100/2024 art. 23 n.º 2) there is
  no no-inspection route for units already licensed by the ERS.

## Left out
Lists of archived documents, the director's competences, accessibility, signage and hygiene standards without a
number are encoded only as Boolean inputs where they condition a rule.
-/

namespace Law.Acts.Varios.P2046

open Law

/-- Calendar-label year addition (29 February edge not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Scope and definitions -/

/-- Inputs for the small-surgery test; judgments under the leges artis are Booleans. -/
structure Procedure where
  expectedMinutes : Nat          -- maximum foreseeable duration under the leges artis
  minimallyInvasive : Bool       -- laser, cryotherapy, intra-articular infiltration, hair transplant, …
  incisionMm : Nat               -- maximum foreseeable incision
  lowBleedingRisk : Bool
  opensCavity : Bool
  localAnaesthesia : Bool
  needsAnaesthetist : Bool       -- per ASA classification
  postSurgicalCare : Bool

/-- Source: Portaria 92/2024 [decreto] art. 2 n.º 2 (vigor 2025-10-07). Small surgery: foreseeable duration ≤ 30 min;
minimally invasive, or incision ≤ 3 cm with low bleeding risk and no opening of cavities; local anaesthesia not
requiring an anaesthetist; no post-surgical care. -/
def isSmallSurgery (p : Procedure) : Bool :=
  p.expectedMinutes ≤ 30 &&
  (p.minimallyInvasive || (p.incisionMm ≤ 30 && p.lowBleedingRisk && !p.opensCavity)) &&
  p.localAnaesthesia && !p.needsAnaesthetist && !p.postSurgicalCare

/-- Source: Portaria 92/2024 [decreto] art. 2 n.º 1, n.º 3, n.º 4 (vigor 2025-10-07). The portaria applies to clinics
and consultórios and to units of other types where small surgeries are performed, but never to establishments with
an internment unit. -/
def p92Applies (isClinic smallSurgeries hasInternment : Bool) : Bool :=
  !hasInternment && (isClinic || smallSurgeries)

theorem internment_excluded (c s : Bool) : p92Applies c s true = false := by simp [p92Applies]

theorem incision_cliff :
    isSmallSurgery ⟨30, false, 30, true, false, true, false, false⟩ = true ∧
    isSmallSurgery ⟨30, false, 31, true, false, true, false, false⟩ = false := by decide

inductive Anaesthesia | general | locoRegional | local | sedation | none
  deriving DecidableEq, Repr

/-- Source: Portaria 97/2024 [decreto] art. 2 n.º 1 (vigor 2025-04-10). Ambulatory surgery: programmed surgery in an
operating theatre (own or integrated) under general, loco-regional, local anaesthesia or sedation, with admission and
discharge within less than 24 hours. -/
def isAmbulatorySurgery (programmed inTheatre : Bool) (a : Anaesthesia) (stayHours : Nat) : Bool :=
  programmed && inTheatre && a != .none && stayHours < 24

theorem stay_24h_not_ambulatory (p t : Bool) (a : Anaesthesia) : isAmbulatorySurgery p t a 24 = false := by
  simp [isAmbulatorySurgery]

/-- Source: Portaria 97/2024 [decreto] art. 2 n.º 2–3 (vigor 2025-04-10). Its technical requirements also apply to
clinics, consultórios and nursing centres that have ambulatory surgery units. -/
def p97Applies (isAmbulatoryUnit clinicWithAmbulatoryUnit : Bool) : Bool :=
  isAmbulatoryUnit || clinicWithAmbulatoryUnit

/-- Source: Portaria 92/2024 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Strictly individual consultórios (e.g. at
home or in community spaces) are exempt from the portaria if they give fewer than 1000 consultations a year and only
perform acts that can be done in a home setting; registration requires a compromisso de honra (n.º 2). -/
def p92Exempt (strictlyIndividual : Bool) (consultsPerYear : Nat) (homeFeasibleOnly : Bool) : Bool :=
  strictlyIndividual && consultsPerYear < 1000 && homeFeasibleOnly

theorem exemption_cliff : p92Exempt true 999 true = true ∧ p92Exempt true 1000 true = false := by decide

/-! ## Retention -/

/-- Source: Portaria 92/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Quality, waste, regulation, inspection and
art. 17 records: at least five years, or the longer legal period (`legal`, 0 if none); n.º 1 documents keep only the
legal period. -/
def p92Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

/-- Source: Portaria 97/2024 [decreto] art. 7 n.º 2 (vigor 2025-04-10). Same five-year floor for the n.º 2 list; n.º 1
and n.º 3 documents keep the legal period. -/
def p97Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

/-- Source: Portaria 100/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Same five-year floor for radiology. -/
def p100Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

/-- Source: Portaria 93/2024 [decreto] art. 7 n.º 2 (vigor 2025-04-11). Same five-year floor for nuclear medicine. -/
def p93Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

theorem retention_floor (l : Nat) :
    5 ≤ p92Retention true l ∧ 5 ≤ p97Retention true l ∧ 5 ≤ p100Retention true l ∧ 5 ≤ p93Retention true l := by
  simp [p92Retention, p97Retention, p100Retention, p93Retention]; omega

theorem longer_law_prevails (l : Nat) (h : 5 ≤ l) : p92Retention true l = l := by
  simp [p92Retention]; omega

/-! ## Instruction of the licensing request -/

inductive Entity | privateUnit | ipss | other
  deriving DecidableEq, Repr

/-- Documents submitted with the request (beyond DL 127/2014 art. 5 n.º 3). -/
structure Docs where
  registryOrId : Bool       -- commercial registry certificate / access code, or citizen card
  ipssDeclaration : Bool
  staffListOrCommitment : Bool
  projects : Bool           -- descriptive memory and final drawings
  functionalProgram : Bool  -- (97/2024 only)
  mapOpinion : Bool         -- ANEPC self-protection measures, or proof of request
  fireInspection : Bool
  useAuthorisation : Bool
  radiationLicence : Bool   -- (93/2024 only)

/-- Source: Portaria 97/2024 [decreto] art. 8 a)–h) (vigor 1900-01-01). Completeness of an ambulatory-surgery request. -/
def p97DocsComplete (e : Entity) (d : Docs) : Bool :=
  (e != .privateUnit || d.registryOrId) && (e != .ipss || d.ipssDeclaration) &&
  d.staffListOrCommitment && d.projects && d.functionalProgram && d.mapOpinion && d.fireInspection &&
  d.useAuthorisation

/-- Source: Portaria 97/2024 [decreto] art. 8 c) (vigor 1900-01-01). A committed staff list is due within 30 days of
the date of the operating licence (day numbers). -/
def p97StaffListTimely (licence delivered : Nat) : Bool := delivered ≤ licence + 30

/-- Source: Portaria 93/2024 [decreto] art. 9 a)–h) (vigor 1900-01-01). Completeness of a nuclear-medicine request
(no functional-programme memory; radiation-protection licence required). -/
def p93DocsComplete (e : Entity) (d : Docs) : Bool :=
  (e != .privateUnit || d.registryOrId) && (e != .ipss || d.ipssDeclaration) &&
  d.staffListOrCommitment && d.projects && d.mapOpinion && d.fireInspection && d.useAuthorisation &&
  d.radiationLicence

/-- Source: Portaria 93/2024 [decreto] art. 9 c) (vigor 1900-01-01). Staff list within 30 days of the licence or of
the declaração de conformidade. -/
def p93StaffListTimely (licenceOrDeclaration delivered : Nat) : Bool := delivered ≤ licenceOrDeclaration + 30

/-! ## Clinical direction -/

inductive Qual | doctor | surgical | anaesthesiology | radiology | nuclearMedicine | nonDoctor
  deriving DecidableEq, Repr

def isDoctor (q : Qual) : Bool := q != .nonDoctor

/-- Source: Portaria 92/2024 [decreto] art. 10 n.º 1–2 (vigor 2025-04-10). The clinic's diretor clínico (or, if
integrated, the diretor de serviço) must be a doctor. -/
def p92DirectorOk (q : Qual) : Bool := isDoctor q

/-- Source: Portaria 97/2024 [decreto] art. 10 n.º 1–2 (vigor 1900-01-01). Director (or diretor de serviço) of an
ambulatory-surgery unit: a doctor of a surgical specialty or of anaesthesiology. -/
def p97DirectorOk (q : Qual) : Bool := q == .surgical || q == .anaesthesiology

/-- Source: Portaria 100/2024 [decreto] art. 13 n.º 1–2 (vigor 2025-10-07). Radiology unit: radiologist. -/
def p100DirectorOk (q : Qual) : Bool := q == .radiology

/-- Source: Portaria 93/2024 [decreto] art. 11 n.º 1–2 (vigor 2025-10-07). Nuclear-medicine unit: nuclear-medicine
specialist. -/
def p93DirectorOk (q : Qual) : Bool := q == .nuclearMedicine

/-- Source: Portaria 93/2024 [decreto] art. 11 n.º 3 (vigor 2025-10-07). A nuclear-medicine specialist is physically
present during diagnostic procedures and treatments (the director, or an equivalently qualified substitute). -/
def p93ProcedureOk (procedureRunning : Bool) (presentQual : Option Qual) : Bool :=
  !procedureRunning || presentQual == some .nuclearMedicine

/-- A directorship held by a professional: whether he is the only professional working there. -/
structure Directorship where
  soleProfessional : Bool

/-- Source: Portaria 92/2024 [decreto] art. 10 n.º 5 (vigor 2025-04-10). At most one directorship as diretor
clínico/serviço, consultórios where only he works not counted. -/
def p92DirectorshipsOk (ds : List Directorship) : Bool :=
  (ds.filter (fun d => !d.soleProfessional)).length ≤ 1

theorem sole_consultorios_unlimited (n : Nat) :
    p92DirectorshipsOk ((List.replicate n ⟨true⟩) ++ [⟨false⟩]) = true := by
  simp [p92DirectorshipsOk, List.filter_append]

theorem two_clinics_forbidden : p92DirectorshipsOk [⟨false⟩, ⟨false⟩] = false := by decide

/-- Source: Portaria 92/2024 [decreto] art. 10 n.º 6 (vigor 2025-04-10); Portaria 97/2024 [decreto] art. 10 n.º 5
(vigor 1900-01-01); Portaria 100/2024 [decreto] art. 13 n.º 4 (vigor 2025-10-07); Portaria 93/2024 [decreto] art. 11
n.º 5 (vigor 2025-10-07). Replacement within 30 days of permanent impediment or cessation, communicated to the
competent entity. -/
def replacementTimely (event replaced : Nat) (communicated : Bool) : Bool :=
  replaced ≤ event + 30 && communicated

/-- What the paragraph a cross-reference points to currently provides. -/
inductive Para | integratedCase | revoked | other
  deriving DecidableEq, Repr

/-- Portaria 92/2024 art. 10 and Portaria 100/2024 art. 13: n.º 2 integrated case, n.º 3 revoked. -/
def p92Para : Nat → Para
  | 2 => .integratedCase
  | 3 => .revoked
  | _ => .other

def p100Para : Nat → Para := p92Para

/-- Portaria 97/2024 art. 10 and Portaria 93/2024 art. 11: n.º 2 integrated case, n.º 3 in force. -/
def p97Para : Nat → Para
  | 2 => .integratedCase
  | _ => .other

def p93Para : Nat → Para := p97Para

/-- Source: Portaria 92/2024 [decreto] art. 10 n.º 4, n.º 6 (vigor 2025-04-10). Presence and replacement duties fall
on the diretor de serviço «no caso previsto no número anterior» / «no n.º 3» (`ref`): only if the unit is integrated
and the referenced paragraph is the integrated case. `ref = 3` literal, `ref = 2` intended. -/
def p92ServiceDirectorDuty (integrated : Bool) (ref : Nat) : Bool :=
  integrated && p92Para ref == .integratedCase

/-- Source: Portaria 100/2024 [decreto] art. 13 n.º 4 (vigor 2025-10-07). Replacement duty of the diretor de serviço
«no caso previsto no número anterior» (`ref = 3` literal, `ref = 2` intended). -/
def p100ServiceDirectorDuty (integrated : Bool) (ref : Nat) : Bool :=
  integrated && p100Para ref == .integratedCase

/-- Source: Portaria 97/2024 [decreto] art. 10 n.º 3–5 (vigor 1900-01-01). Presence (n.º 3, «número anterior» = n.º 2)
and replacement duties of the diretor de serviço of an integrated unit; impediments are abnormal and unforeseeable
circumstances (n.º 4). -/
def p97ServiceDirectorDuty (integrated : Bool) : Bool := integrated && p97Para 2 == .integratedCase

/-- Source: Portaria 93/2024 [decreto] art. 11 n.º 5 (vigor 2025-10-07). Replacement duty of the diretor de serviço
«no caso previsto no n.º 2». -/
def p93ServiceDirectorDuty (integrated : Bool) : Bool := integrated && p93Para 2 == .integratedCase

/-- Finding: literally, the diretor de serviço of an integrated clinic has no presence / replacement duty. -/
theorem p92_literal_no_service_director_duty (i : Bool) : p92ServiceDirectorDuty i 3 = false := by
  cases i <;> decide

/-- Finding: literally, the diretor de serviço of an integrated radiology unit has no replacement duty. -/
theorem p100_literal_no_service_director_duty (i : Bool) : p100ServiceDirectorDuty i 3 = false := by
  cases i <;> decide

theorem readings_differ :
    p92ServiceDirectorDuty true 3 ≠ p92ServiceDirectorDuty true 2 ∧
    p100ServiceDirectorDuty true 3 ≠ p100ServiceDirectorDuty true 2 := by decide

theorem twins_point_correctly : p97ServiceDirectorDuty true = true ∧ p93ServiceDirectorDuty true = true := by
  decide

/-! ## Construction -/

inductive Space | circulation | storage | other
  deriving DecidableEq, Repr

/-- Source: Portaria 92/2024 [decreto] art. 13 n.º 7 (vigor 1900-01-01); Portaria 97/2024 [decreto] art. 14 n.º 9
(vigor 2025-04-10); Portaria 100/2024 [decreto] art. 17 n.º 8 (vigor 1900-01-01); Portaria 93/2024 [decreto] art. 15
n.º 8 (vigor 2025-04-11). Minimum useful ceiling height (cm): 240 in horizontal circulation and storage / dirty /
cleaning rooms, the general legal minimum `legal` elsewhere. -/
def minHeight (s : Space) (legal : Nat) : Nat :=
  match s with | .circulation => 240 | .storage => 240 | .other => legal

/-- Source: Portaria 92/2024 [decreto] art. 13 n.º 8 (vigor 1900-01-01); Portaria 97/2024 [decreto] art. 14 n.º 11
(vigor 2025-04-10); Portaria 100/2024 [decreto] art. 17 n.º 16 (vigor 1900-01-01); Portaria 93/2024 [decreto] art. 15
n.º 11 (vigor 2025-04-11). A lift is required when (no level access or more than one floor) and stretchers or beds are
planned. -/
def liftRequired (levelAccess : Bool) (floors : Nat) (stretchers : Bool) : Bool :=
  (!levelAccess || floors > 1) && stretchers

/-- Inner lift dimensions ≥ 240 × 130 × 210 cm (same paragraphs). -/
def liftOk (len wid hei : Nat) : Bool := len ≥ 240 && wid ≥ 130 && hei ≥ 210

def liftCompliant (levelAccess : Bool) (floors : Nat) (stretchers : Bool) (lift : Option (Nat × Nat × Nat)) : Bool :=
  !liftRequired levelAccess floors stretchers ||
    match lift with
    | some (l, w, h) => liftOk l w h
    | none => false

theorem no_lift_without_stretchers (a : Bool) (f : Nat) (l : Option (Nat × Nat × Nat)) :
    liftCompliant a f false l = true := by
  simp [liftCompliant, liftRequired]

/-- Source: Portaria 92/2024 [decreto] art. 13 n.º 9 (vigor 1900-01-01). Medicine storage, when it exists: restricted
access, identified, temperature and humidity monitored (same rule in 97/2024 art. 14 n.º 13, 100/2024 art. 17 n.º 15,
93/2024 art. 15 n.º 14). -/
def medStorageOk (exists_ restricted identified monitored : Bool) : Bool :=
  !exists_ || (restricted && identified && monitored)

/-- Source: Portaria 97/2024 [decreto] art. 14 n.º 12 (vigor 2025-04-10). Minimum useful corridor width (cm) for beds
and stretchers: 220; 180 if pockets allow beds to cross; 140 for stretcher-only corridors. -/
def corridorMin (stretcherOnly pockets : Bool) : Nat :=
  if stretcherOnly then 140 else if pockets then 180 else 220

/-- Source: Portaria 97/2024 [decreto] art. 14 n.º 10 (vigor 2025-04-10). Doors used by stretchers and beds ≥ 140 cm. -/
def doorMin : Nat := 140

/-- Source: Portaria 97/2024 [decreto] art. 14 n.º 2–3 (vigor 2025-04-10). Preferably a dedicated building; part of a
building only exceptionally, if the other activities do not advise against it, special technical installations are
operationally independent and the technical provisions are met. -/
def p97LocationOk (ownBuilding othersCompatible independent provisionsMet : Bool) : Bool :=
  ownBuilding || (othersCompatible && independent && provisionsMet)

/-- Source: Portaria 92/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). A clinic may operate in an autonomous
building or in part of a building used for other purposes (no further condition). -/
def p92LocationOk (_ownBuilding : Bool) : Bool := true

/-- Corridor and door checks for one unit: does the rule apply, width of a bed/stretcher corridor, door width. -/
structure Widths where
  corridor : Nat
  stretcherOnly : Bool
  pockets : Bool
  door : Nat

def widthsOk (w : Widths) : Bool := w.corridor ≥ corridorMin w.stretcherOnly w.pockets && w.door ≥ doorMin

/-- Source: Portaria 97/2024 [decreto] art. 14 n.º 10, n.º 12 (vigor 2025-04-10). Ambulatory surgery: always. -/
def p97WidthsOk (w : Widths) : Bool := widthsOk w

/-- Source: Portaria 100/2024 [decreto] art. 17 n.º 9–10 (vigor 1900-01-01). Radiology: the same corridor and door
minima, but only in units with internment. -/
def p100WidthsOk (internment : Bool) (w : Widths) : Bool := !internment || widthsOk w

/-- Source: Portaria 93/2024 [decreto] art. 15 n.º 9–10 (vigor 2025-04-11). Nuclear medicine: always (doors of rooms
used by stretchers and beds). -/
def p93WidthsOk (w : Widths) : Bool := widthsOk w

/-- Source: Portaria 100/2024 [decreto] art. 17 n.º 11–12 (vigor 1900-01-01). Every radiodiagnosis room has a
patients' changing room with disposable clothing and shoes, dispensable when privacy and dignity are guaranteed. -/
def p100ChangingRoomOk (changingRoom privacyAssured : Bool) : Bool := changingRoom || privacyAssured

/-- Source: Portaria 93/2024 [decreto] art. 15 n.º 5 (vigor 2025-04-11). Washbasins with non-manual taps have soap,
towel and non-manual waste dispensers; care rooms have SABA dispensers (same rule in 97/2024 art. 14 n.º 7). -/
def hygieneOk (basin dispensers care saba : Bool) : Bool := (!basin || dispensers) && (!care || saba)

/-- A 1,90 m bed corridor passes with crossing pockets and fails without them. -/
theorem pockets_matter :
    widthsOk ⟨190, false, true, 140⟩ = true ∧ widthsOk ⟨190, false, false, 140⟩ = false := by decide

/-- A radiology unit without internment has no corridor minimum, unlike ambulatory surgery and nuclear medicine. -/
theorem radiology_no_internment_free (w : Widths) : p100WidthsOk false w = true := by simp [p100WidthsOk]

/-! ## Adaptation periods -/

/-- Source: Portaria 92/2024 [decreto] art. 22 (vigor 1900-01-01). In force the day after publication (2024-03-11). -/
def p92InForce : Date := Date.addDays ⟨2024, 3, 11⟩ 1

/-- Source: Portaria 97/2024 [decreto] art. 21 (vigor 1900-01-01). In force the day after publication (2024-03-12). -/
def p97InForce : Date := Date.addDays ⟨2024, 3, 12⟩ 1

/-- Source: Portaria 100/2024 [decreto] art. 25 (vigor 1900-01-01). In force the day after publication
(2024-03-13). -/
def p100InForce : Date := Date.addDays ⟨2024, 3, 13⟩ 1

inductive Holder | licensed | ipssMilitaryPublic | pendingProcess
  deriving DecidableEq, Repr

/-- Deadline to adapt (five years from entry into force) and whether a licence must be requested in the same period;
holders of pending processes may opt in to the new requirements (n.º 4–5) and have no deadline. -/
def adaptation (inForce : Date) : Holder → Option (Date × Bool)
  | .licensed => some (plusYears inForce 5, true)
  | .ipssMilitaryPublic => some (plusYears inForce 5, false)
  | .pendingProcess => none

/-- Source: Portaria 92/2024 [decreto] art. 20 n.º 1, 3, 4 (vigor 2025-10-07). Five-year adaptation for clinics. -/
def p92Adaptation : Holder → Option (Date × Bool) := adaptation p92InForce

/-- Source: Portaria 97/2024 [decreto] art. 19 n.º 1, 3, 4 (vigor 1900-01-01). Five-year adaptation for ambulatory
surgery units. -/
def p97Adaptation : Holder → Option (Date × Bool) := adaptation p97InForce

/-- Source: Portaria 100/2024 [decreto] art. 23 n.º 1, 3, 4 (vigor 1900-01-01). Five-year adaptation for radiology. -/
def p100Adaptation : Holder → Option (Date × Bool) := adaptation p100InForce

/-- Source: Portaria 97/2024 [decreto] art. 19 n.º 2 (vigor 1900-01-01); Portaria 100/2024 [decreto] art. 23 n.º 2
(vigor 1900-01-01). Licensed units holding an ERS licence under DL 127/2014 that would follow the ordinary procedure
request a new licence without prior inspection by reasoned request, within the same period. -/
def noInspectionRoute (h : Holder) (ersLicensedOrdinary : Bool) : Bool :=
  h == .licensed && ersLicensedOrdinary

theorem adaptation_deadlines :
    p92Adaptation .licensed = some (⟨2029, 3, 12⟩, true) ∧
    p97Adaptation .licensed = some (⟨2029, 3, 13⟩, true) ∧
    p100Adaptation .licensed = some (⟨2029, 3, 14⟩, true) := by decide

/-! ## Transitional MCDT rule (Portarias 322-B/2024 and 322-C/2024) -/

/-- Source: Portaria 322-B/2024 [decreto] art. 9 (vigor 1900-01-01). In force the day after publication (2024-12-10);
Portaria 322-C/2024 [decreto] art. 8 (vigor 1900-01-01) is identical. -/
def p322InForce : Date := Date.addDays ⟨2024, 12, 10⟩ 1

/-- Source: Portaria 322-B/2024 [decreto] art. 7 n.º 1–3 (vigor 1900-01-01); Portaria 322-C/2024 [decreto] art. 7
n.º 1–3 (vigor 1900-01-01). Besides SNS-contracted entities, an entity given a prescription site under the portaria
may perform the prescribed MCDT, exceptionally, until 31 March 2025, if it has capacity and licensing; it is bound
by the conventioned conditions and prices and by DL 139/2013 art. 12. -/
def mayPerformMCDT (d : Date) (contracted prescriptionSite capacity licensed : Bool) : Bool :=
  contracted || (prescriptionSite && capacity && licensed && d ≤ ⟨2025, 3, 31⟩)

/-- Price applied to such an entity: the conventioned price (parameter). -/
def mcdtPrice (conventionPrice : Nat) : Nat := conventionPrice

/-- The transitional window ran less than four months and is spent at the DB snapshot. -/
theorem window_spent (c s l : Bool) : mayPerformMCDT snapshot false c s l = false := by
  cases c <;> cases s <;> cases l <;> decide

theorem window_open_at_start : mayPerformMCDT p322InForce false true true true = true := by decide

end Law.Acts.Varios.P2046
