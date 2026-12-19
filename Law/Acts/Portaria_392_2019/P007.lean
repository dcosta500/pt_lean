import Law.Common

/-!
# Portaria 392/2019 (clinical pathology / clinical analysis laboratories), arts. 4–20 (batch 007)

Formalized:
* art. 4 n.º 4 — the Good Practice Manual must be revised at most every 5 years, or earlier when the leges artis
  justify it (n.os 1–3 are a pointer to the Manual and its approval by despacho, kept as context).
* art. 9 — minimum 5-year retention of the documents of n.º 1 a)–p), unless the law sets a longer period;
  counted from the last recorded act, or from cessation for contracts (n.º 2); equipment documents kept while the
  equipment operates (n.º 4); contracts on discontinued equipment at least 5 years (n.º 5); minimum documents at
  each collection post (n.º 6, a checklist).
* art. 12 — instruction of a licence application (n.º 1 a)–f)), with the 60-day deadline from the licence date for
  the staff list when only a commitment was filed (n.º 1 e)); the averbamento request (n.º 2) and the collection
  post request (n.º 3) as checklists, n.º 2 d) only "caso aplicável".
* art. 13 — conditions of operation (n.º 1), impediments for the entity (n.º 2) and for professionals (n.º 3),
  their end on rehabilitation or expiry of the interdiction (n.º 4), and the 10-working-day deadline from
  notification of the licence decision, under pain of caducity (n.º 5).
* art. 14 — INSA opinion within 10 days on the four matters of n.º 1, suspended while additional elements are
  awaited (n.º 2).
* art. 15 — technical director: qualification (n.º 1), one laboratory only (n.º 2), replacement within 30 days
  after impediment or permanent cessation, with communication (n.º 4).
* art. 19 — collaboration agreements: EEA labs (n.º 1, quality system only "preferencialmente"), non-EEA labs
  only exceptionally and only with an equivalent quality system (n.º 2), 10 working days for the competent
  entity; a licensed lab cannot serve as another's collection post save as the Manual allows (n.º 3).
* art. 20 — the decidable technical rules: minimum ceiling height 2,40 m and, where stretchers circulate, door
  width 1,40 m (n.º 7); emergency shower/eye-wash where toxic, irritant or corrosive products are handled (n.º 8);
  disinfection/sterilisation means unless one of the three alternatives of n.º 10 holds.

Readings / modelling choices:
* Lengths in millimetres; durations in days are abstract counts (the counting method for "dias" is not in this
  Portaria); working days ("dias úteis") are a working-day index supplied by the caller.
* "5 anos" from a date `t` is the same day-month 5 years later (`addYears`); 29 February is not normalised.
* art. 9 n.º 1 "salvo se prazo mais longo resultar da lei": the legal period is an optional input; retention ends
  at the later of the two (`retentionEnd_ge_base`).
* art. 13 n.º 4: an impediment counts only while active, i.e. no rehabilitation and the interdiction period has
  not elapsed; n.º 2 c) / n.º 3 b) are bounded by "o período determinado", modelled likewise.
* Judgement-laden items (art. 4 "leges artis", art. 13 n.º 1 c) quality, art. 19 "sistema da qualidade
  equivalente", art. 15 n.º 1 qualification) are Bool inputs.

Notes (not findings):
* art. 14 n.º 2 refers to "os prazos previstos nos números anteriores" although only n.º 1 sets a period; read as
  the 10-day period of n.º 1.
* art. 14 n.º 1 asks the INSA for an "obrigatório" opinion on the licence only after the licence has been issued;
  the opinion is non-binding, so nothing turns on the order.
* art. 20 n.º 14 names the ITN, and n.os 1–6, 9, 11–13, 15, 16 are qualitative or point to other legislation;
  left out.
* art. 9 n.º 5 (≥ 5 years for discontinued-equipment contracts) mirrors n.º 1 g)/n.º 2 for those contracts.

Findings: none.
-/

namespace Law.Acts.Portaria_392_2019.P007

open Law

/-- Same day and month `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## art. 4 — revision of the Manual -/

/-- Source: Portaria 392/2019 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Maximum revision interval of the Good
Practice Manual, in years. -/
def manualMaxRevisionYears : Nat := 5

/-- Source: Portaria 392/2019 [decreto] art. 4 n.º 4 (vigor 1900-01-01). A revision is due at `today` when 5
years have passed since the last approval/revision, or when changes in the leges artis justify it. -/
def manualRevisionDue (lastRevision today : Date) (legesArtisChange : Bool) : Bool :=
  decide (addYears lastRevision manualMaxRevisionYears ≤ today) || legesArtisChange

/-! ## art. 9 — retention of records -/

/-- Kind of record, for the start of the retention period (art. 9 n.º 2) and the special rules of n.os 4–5. -/
inductive RecordKind
  | ordinary            -- n.º 1 documents other than contracts
  | contract            -- n.º 1 documents that are contracts / agreements
  | equipmentDoc        -- n.º 4: documentation of equipment and its maintenance
  | discontinuedEquipContract -- n.º 5: contracts on acquisition/maintenance of discontinued equipment
  deriving DecidableEq, Repr

/-- Source: Portaria 392/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Minimum retention period, in years. -/
def minRetentionYears : Nat := 5

/-- Later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Portaria 392/2019 [decreto] art. 9 n.º 1, n.º 2, n.º 5 (vigor 1900-01-01). Earliest date at which a
record may be discarded: 5 years after the last recorded act (or, for contracts, after their cessation), or the
end of a longer legal period if any. `none` for equipment documents of n.º 4 while the equipment is still
operating (kept "durante todo o tempo"). -/
def retentionEnd (k : RecordKind) (lastAct : Date) (cessation : Option Date)
    (legalEnd : Option Date) (equipmentOperating : Bool) : Option Date :=
  let start : Option Date :=
    match k with
    | .ordinary => some lastAct
    | .contract | .discontinuedEquipContract => some (cessation.getD lastAct)
    | .equipmentDoc => if equipmentOperating then none else some lastAct
  start.map fun s =>
    let base := addYears s minRetentionYears
    match legalEnd with
    | some l => maxDate base l
    | none => base

/-- Source: Portaria 392/2019 [decreto] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). A record may be discarded on `d`
only once its retention end exists and has been reached. -/
def mayDiscard (k : RecordKind) (lastAct : Date) (cessation legalEnd : Option Date)
    (equipmentOperating : Bool) (d : Date) : Bool :=
  match retentionEnd k lastAct cessation legalEnd equipmentOperating with
  | some e => decide (e ≤ d)
  | none => false

theorem maxDate_ge_left (a b : Date) : a ≤ maxDate a b := by
  unfold maxDate
  by_cases h : a ≤ b
  · simp only [h, if_true]
  · simp only [h, if_false]; exact Nat.le_refl _

theorem maxDate_ge_right (a b : Date) : b ≤ maxDate a b := by
  unfold maxDate
  by_cases h : a ≤ b
  · simp only [h, if_true]; exact Nat.le_refl _
  · simp only [h, if_false]
    show b.key ≤ a.key
    have : ¬ a.key ≤ b.key := h
    omega

/-- A longer legal period never shortens retention: the end is at least 5 years after the start. -/
theorem retentionEnd_ge_base (lastAct l : Date) :
    ∃ e, retentionEnd .ordinary lastAct none (some l) false = some e ∧
      addYears lastAct minRetentionYears ≤ e ∧ l ≤ e := by
  refine ⟨_, rfl, maxDate_ge_left _ _, maxDate_ge_right _ _⟩

/-- n.º 4: equipment documentation can never be discarded while the equipment operates. -/
theorem equipmentDoc_kept_while_operating (lastAct d : Date) (c l : Option Date) :
    mayDiscard .equipmentDoc lastAct c l true d = false := by
  simp [mayDiscard, retentionEnd]

/-- Source: Portaria 392/2019 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Minimum documentation available at each
collection post: a) insurance, b) internal regulation, c) third-party contracts (art. 18), d) hygiene and safety
procedures, e) collection procedures, f) nominal staff list. -/
structure PostDocs where
  insurance : Bool
  internalRegulation : Bool
  thirdPartyContracts : Bool
  hygieneSafety : Bool
  collectionProcedures : Bool
  staffList : Bool

/-- Source: Portaria 392/2019 [decreto] art. 9 n.º 6 (vigor 1900-01-01). All six items are mandatory. -/
def PostDocs.complete (p : PostDocs) : Bool :=
  p.insurance && p.internalRegulation && p.thirdPartyContracts && p.hygieneSafety &&
  p.collectionProcedures && p.staffList

/-! ## art. 12 — documentation of licence applications -/

/-- How the staff list of art. 12 n.º 1 e) was provided. -/
inductive StaffListMode
  | filed             -- the nominal list itself
  | commitment        -- a declaration of commitment to deliver it
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 1 (vigor 2022-03-30). Elements a)–f) of a licence
application (without prejudice to DL 127/2014 art. 5 n.º 3, not modelled). -/
structure LicenceApplication where
  identification : Bool   -- a)
  services : Bool         -- b) valências
  projects : Bool         -- c)
  fireSafety : Bool       -- d)
  staff : StaffListMode   -- e)
  commercialRegistry : Bool -- f)

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 1 (vigor 2022-03-30). The application is duly instructed
when a)–f) are present, e) either as the list or as a commitment to deliver it. -/
def LicenceApplication.complete (a : LicenceApplication) : Bool :=
  a.identification && a.services && a.projects && a.fireSafety && a.staff != .none &&
  a.commercialRegistry

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 1 e) (vigor 2022-03-30). Days, counted from the date of the
operating licence, to deliver the staff list when only a commitment was filed. -/
def staffListDays : Nat := 60

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 1 e) (vigor 2022-03-30). The staff-list obligation is met
when the list was filed with the application, or (on a commitment) delivered at most 60 days after the licence. -/
def staffListOnTime (mode : StaffListMode) (licence : Date) (delivered : Option Date) : Bool :=
  match mode with
  | .filed => true
  | .commitment =>
    match delivered with
    | some d => decide (d ≤ licence.addDays staffListDays)
    | none => false
  | .none => false

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 2 (vigor 2022-03-30). Averbamento of further valências:
a)–c) and e) always, d) the equipment only where applicable. -/
def averbamentoComplete (labId serviceType staffQualification equipment projects : Bool)
    (equipmentApplicable : Bool) : Bool :=
  labId && serviceType && staffQualification && (!equipmentApplicable || equipment) && projects

/-- Source: Portaria 392/2019 [decreto] art. 12 n.º 3 (vigor 2022-03-30). Collection-post licence request:
all four elements a)–d). -/
def postRequestComplete (request memory staffList transport : Bool) : Bool :=
  request && memory && staffList && transport

/-! ## art. 13 — conditions of operation -/

/-- An impediment (conviction with interdiction, or professional inhibition) and whether it has lapsed. -/
structure Impediment where
  present : Bool
  rehabilitated : Bool
  periodElapsed : Bool

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 4 (vigor 1900-01-01). An impediment of n.os 2–3 stops
producing effects after rehabilitation or once the interdiction period has run. -/
def Impediment.active (i : Impediment) : Bool :=
  i.present && !i.rehabilitated && !i.periodElapsed

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The applicant (or, for a legal person,
its effective directors) is idóneo absent a) a legal ban on trading, b) a final conviction with interdiction of
the profession, c) inhibition by the professional Order for the period set. -/
def entityIdoneous (tradeBan : Bool) (conviction inhibition : Impediment) : Bool :=
  !tradeBan && !conviction.active && !inhibition.active

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A professional is idóneo absent a) a
final conviction with interdiction of the profession and b) inhibition by the Order for the period set. -/
def professionalIdoneous (conviction inhibition : Impediment) : Bool :=
  !conviction.active && !inhibition.active

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Conditions of operation: a) entity
idoneity, b) idoneity of the technical direction and all clinical/technical staff, c) quality requirements of
the Manual (judgement, input). -/
def operatingConditions (entityOk : Bool) (staff : List Bool) (qualityOk : Bool) : Bool :=
  entityOk && staff.all id && qualityOk

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Working days from notification of the
licence decision to submit proof of the conditions of n.º 1. -/
def proofWorkingDays : Nat := 10

/-- Source: Portaria 392/2019 [decreto] art. 13 n.º 5 (vigor 1900-01-01). The licence lapses (caducidade) unless
proof is submitted by working day 10 after notification (`submittedWD` = working days elapsed). -/
def licenceLapses (submittedWD : Option Nat) : Bool :=
  match submittedWD with
  | some w => decide (proofWorkingDays < w)
  | none => true

/-- The entity test is strictly stricter than the professional test: a trade ban alone bars the entity. -/
theorem entity_implies_professional (b : Bool) (c i : Impediment) :
    entityIdoneous b c i = true → professionalIdoneous c i = true := by
  cases b <;> simp [entityIdoneous, professionalIdoneous]

theorem tradeBan_only_bars_entity :
    let none_ : Impediment := ⟨false, false, false⟩
    entityIdoneous true none_ none_ = false ∧ professionalIdoneous none_ none_ = true := by decide

/-- n.º 4: rehabilitation restores idoneity regardless of the convictions or inhibitions. -/
theorem rehabilitation_restores (p q : Bool) (e1 e2 : Bool) :
    professionalIdoneous ⟨p, true, e1⟩ ⟨q, true, e2⟩ = true := by
  simp [professionalIdoneous, Impediment.active]

/-! ## art. 14 — INSA opinion -/

/-- Matters on which the INSA opinion is mandatory (art. 14 n.º 1 a)–d)). -/
inductive InsaMatter
  | labLicence | newPost | extraService | thirdCountryAgreement
  deriving DecidableEq, Repr

/-- Source: Portaria 392/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Days for the INSA opinion
(mandatory, non-binding). -/
def insaDays : Nat := 10

/-- Source: Portaria 392/2019 [decreto] art. 14 n.º 1, n.º 2 (vigor 1900-01-01). The INSA opinion is on time if
issued within 10 days of the request, not counting days during which additional elements or changes requested
from the applicant were awaited. -/
def insaOnTime (elapsedDays suspendedDays : Nat) : Bool :=
  decide (elapsedDays - suspendedDays ≤ insaDays)

/-- Suspension can only help: more suspended days never turn a timely opinion into a late one. -/
theorem insaOnTime_mono_suspension (e s s' : Nat) (h : s ≤ s') :
    insaOnTime e s = true → insaOnTime e s' = true := by
  simp [insaOnTime]; omega

/-! ## art. 15 — technical director -/

/-- Source: Portaria 392/2019 [decreto] art. 15 n.º 1, n.º 2 (vigor 1900-01-01). A person may be technical
director of a laboratory if specialised in Clinical Pathology / Clinical Analysis (input) and not already
responsible for another laboratory. -/
def mayBeDirector (specialised : Bool) (otherLabsDirected : Nat) : Bool :=
  specialised && otherLabsDirected == 0

/-- Source: Portaria 392/2019 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Maximum days to provide a replacement
after impediment or permanent cessation of the technical director. -/
def directorReplacementDays : Nat := 30

/-- Source: Portaria 392/2019 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Compliance: replacement provided at
most 30 days after the event, and communicated to the competent entity. -/
def replacementCompliant (event : Date) (replaced : Option Date) (communicated : Bool) : Bool :=
  match replaced with
  | some r => decide (r ≤ event.addDays directorReplacementDays) && communicated
  | none => false

/-- Each laboratory has its director; no director counts more than one laboratory (n.º 2). -/
theorem director_single_lab (s : Bool) (n : Nat) (h : 0 < n) : mayBeDirector s n = false := by
  cases s <;> simp [mayBeDirector] <;> omega

/-! ## art. 19 — collaboration agreements -/

/-- Partner of a collaboration agreement. -/
inductive Partner
  | national | eea | nonEea
  deriving DecidableEq, Repr

/-- Source: Portaria 392/2019 [decreto] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). An agreement may be concluded
with a national lab, or a lab licensed and authorised in another EEA state (quality system only preferred); with
a non-EEA lab only exceptionally and only if its quality system is at least equivalent. -/
def agreementAllowed (p : Partner) (licensedInState equivalentQuality exceptional : Bool) : Bool :=
  match p with
  | .national => true
  | .eea => licensedInState
  | .nonEea => exceptional && equivalentQuality

/-- Source: Portaria 392/2019 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Working days, from the communication,
for the competent entity to notify irregularities in a non-EEA agreement (after hearing the INSA). -/
def nonEeaReviewWorkingDays : Nat := 10

/-- Source: Portaria 392/2019 [decreto] art. 19 n.º 3 (vigor 1900-01-01). A licensed lab or post may serve as
another lab's collection post only in the cases allowed by the Manual. -/
def mayActAsOthersPost (manualAllows : Bool) : Bool := manualAllows

/-- The quality-system condition decides only for non-EEA partners: for EEA partners it is a preference. -/
theorem quality_matters_only_outside_eea (l e : Bool) :
    agreementAllowed .eea l true e = agreementAllowed .eea l false e ∧
    agreementAllowed .nonEea l false true = false := by
  simp [agreementAllowed]

/-! ## art. 20 — construction and safety -/

/-- Source: Portaria 392/2019 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Minimum clear ceiling height of
corridors and horizontal circulations, in mm. -/
def minCeilingMm : Nat := 2400

/-- Source: Portaria 392/2019 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Minimum clear door width of rooms where
stretchers circulate, in mm. -/
def minDoorMmWithStretchers : Nat := 1400

/-- Source: Portaria 392/2019 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Corridors comply when the ceiling is
≥ 2,40 m and, if stretchers circulate, every room door is ≥ 1,40 m wide. -/
def circulationCompliant (ceilingMm : Nat) (stretchers : Bool) (doorWidthsMm : List Nat) : Bool :=
  decide (minCeilingMm ≤ ceilingMm) &&
  (!stretchers || doorWidthsMm.all (fun w => decide (minDoorMmWithStretchers ≤ w)))

/-- Source: Portaria 392/2019 [decreto] art. 20 n.º 8 (vigor 1900-01-01). Emergency shower and eye-wash near the
work area are required where toxic, irritant or corrosive products are handled. -/
def emergencyWashRequired (toxic irritant corrosive : Bool) : Bool := toxic || irritant || corrosive

/-- Source: Portaria 392/2019 [decreto] art. 20 n.º 10 (vigor 1900-01-01). Disinfection and sterilisation means
are required unless the lab uses only disposables, has centralised sterilisation, or sources sterile products
externally. -/
def sterilisationMeansRequired (onlyDisposable centralised external : Bool) : Bool :=
  !onlyDisposable && !centralised && !external

/-- Without stretchers, door width is irrelevant. -/
theorem doors_irrelevant_without_stretchers (h : Nat) (ws ws' : List Nat) :
    circulationCompliant h false ws = circulationCompliant h false ws' := by
  simp [circulationCompliant]

end Law.Acts.Portaria_392_2019.P007
