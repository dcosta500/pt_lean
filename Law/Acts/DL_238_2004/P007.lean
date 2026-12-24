import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 238/2004 (ultraleves e aeronaves de voo livre), articles 2, 12, 14, 20, 22, 25-27, 33-36-A, 41, 43-48

## Articles formalized
* 2 (definições): airspace classes A-G and the controlled / uncontrolled partition (c, f), cloud ceiling (h),
  the ultralight definition (i: seats, VSO, Mmd table), day flight (j), local flight (l).
* 12 / 25 (licence requirements, free flight / ultralight): cumulative conditions incl. 18 years at issue;
  25 n.º 2 (medical alternative for flexible wing only) and n.º 3 (aeroplane-licence holders: test only after an
  accepted programme).
* 14 / 27 (instruction): learner minimum age 16 / 17 and compulsory schooling; examiner authorization valid for an
  INAC-defined period ≤ 3 years, revalidable if the examiner acted at least once in every year; 27 n.º 7 requirements.
* 20 (certificado de voo): 3-year validity, lapse on unauthorised alteration, new-owner request within 10 business
  days, issue presupposes registration preceded by technical approval.
* 22: suspension / cancellation grounds and the 5-business-day communication.
* 26: authorization before operating; 5-year retention of training records.
* 33 / 34: licence presentation within 5 years (caducidade after), presentation ≥ 15 days before that term,
  licence validity conditioned on ≥ 1 valid qualification, 3-year qualifications, revalidation alternatives,
  renewal after lapse (< 6 / > 6 months).
* 35: immediate suspension; cancellation when no lift request within 24 months.
* 36: operating conditions (certificate, insurance, VFR day, class G or authorised controlled/ATZ/restricted space,
  approved runways, 30 hours before carrying another occupant).
* 36-A: foreign ultralights: cumulative conditions, 90 days, request ≥ 10 business days before the term,
  authorization ≤ 3 years, lapse on change of owner, new owner's 10-business-day request, exceptional authorization.
* 41: who must be insured, minimum cover, policy on board, exhibition within five days.
* 43: written report within 8 business days, at most 5 witnesses per infraction.
* 44 / 45: grounds and cessation of the precautionary seizure; precautionary suspension ≤ 6 months.
* 46: classification of every listed conduct as muito grave / grave / leve.
* 47 n.º 3: distribution of coimas 30 % / 10 % / 60 %.
* 48: accessory suspension ≤ 2 years, only together with a n.º 1 (muito grave) coima.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); business days use `Cal.biz` of `Law.Prazos` for an arbitrary calendar.
  Calendar-day periods are added continuously.
* 33 n.º 1: presenting the licence is an act. The five years end on the corresponding day, or on
  the last day of the month when there is none (DL 47344/1966 [anexo] art. 279 c),
  `Law.Prazos.addMonths`), and an end on a Sunday or holiday passes to the next working day (art.
  279 e), `passaFim`). The 15 days of 34 n.º 2 count back from that end and do not pass. The other
  reading: the five years are the licence's validity and do not pass, and the 15 days count back
  from the anniversary.
* The local `addMonths` and `addYears` keep the day of the month and only serve to compare dates.
* Judgment facts ("perícia adequada", "aptidão física e mental", "razões de segurança devidamente fundamentadas",
  approval of courses/programmes, a licence "de âmbito igual ou superior") are `Bool` inputs or an abstract order.
* 2 i) iii): the amphibian clause "não excedam o limite correspondente de Mdm" is read as: an amphibian is checked
  against the land limit when it operates as a land plane and against the water limit otherwise.
* 36 n.ºs 2-3: ultralights fly in class G, or (with ACC authorization) in controlled space other than class A, an
  ATZ or a restricted zone.
* 33 n.º 1 / 34 n.º 2: the five years run from the last (re)issue of the licence.
* Amounts in cents, shares in milli-percent (`Rate`), exact (no rounding stated).

## Findings
* `exhibit_window_unsanctioned`, `exhibit_gap_every_calendar`: depends on the reading. Art. 41 n.º 3
  obliges the pilots of free-flight aircraft and paramotors to exhibit the policy «no prazo máximo
  de cinco dias»; art. 46 n.º 3 i) punishes the breach of the duty to exhibit it «no prazo de cinco
  dias úteis».
  - the days of art. 41 n.º 3 are calendar days: for an inspection on a weekday, exhibition on the
    6th or 7th day breaches art. 41 n.º 3 but is not the offence of art. 46 n.º 3 i);
  - both articles mean the same five working days: the duty and the offence coincide. No defect.
* `owner_sanctioned_without_duty`: depends on the reading. Art. 41 n.º 1 puts the insurance duty for
  these aircraft on «os pilotos das aeronaves de voo livre e dos paramotores»; art. 46 n.º 1 ab)
  punishes as muito grave «A não celebração, por parte do proprietário de aeronaves ultraleves,
  aeronaves de voo livre e paramotores, de contrato de seguro». Alínea ac) already punishes the
  pilot who flies «sem seguro válido».
  - ab) punishes the owner as such: an owner who lends a glider to an insured pilot has no duty
    under art. 41 and yet falls within ab);
  - ab) reaches only the owner who also has the duty of art. 41 (the owner who pilots), or itself
    creates the duty of the owner. No defect.

## Notes
* 36 n.º 2 restricts flight to class G although 2 f) defines uncontrolled space as classes F and G; class F (outside
  an ATZ / restricted zone) is reachable by neither n.º 2 nor n.º 3 (`classF_never`). Deliberate restriction, noted.
* 34 n.ºs 7-8: renewal of a qualification lapsed exactly six months, and of a licence lapsed less than six months,
  is regulated by neither number (`renewal_gaps`); left to regulamentação complementar, noted.
* 46 n.º 1 f) (no licence, muito grave) overlaps 2 a) (no valid licence, grave); resolved by specialty; noted.
* 46 n.º 3 c) covers the 22 n.º 3 communication only for the n.º 1 causes; failing to communicate a definitive
  export (22 n.º 2 b)) is not listed.
* 33 n.º 1 / 34 n.º 2: presenting the licence in the last 15 days avoids caducidade but is the leve offence 46 n.º 3 f)
  (`late_presentation_window`).
* DB artefact in art. 25: n.º 4 is cut ("complem") and n.º 5-6 spliced into it; read as separate numbers.

## Left out
2 a), b), g), m), n), o) (pure definitions used only as inputs); 14 n.ºs 2-5 and 27 n.ºs 2-5 (programmes and INAC
competences); 20 n.ºs 1-2, 6; 26 n.ºs 2, 6; 47 n.ºs 1-2 and 48 n.º 2 (references to DL 133/98, DL 10/2004);
the coima amounts (DL 10/2004, not read).
-/

namespace Law.Acts.DL_238_2004.P007

open Law Law.Prazos

/-- Add `k` months to a date, keeping the day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-- Add `k` years to a date. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Whether a person born on `birth` has completed `n` years of age on `on`. -/
def hasAge (birth on : Date) (n : Nat) : Bool := decide (addYears birth n ≤ on)

/-! ## Article 2 — definitions -/

inductive AirspaceClass | A | B | C | D | E | F | G
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 c) (vigor 2007-08-14). Controlled airspace: ATS classes A-E. -/
def AirspaceClass.controlled : AirspaceClass → Bool
  | .A | .B | .C | .D | .E => true
  | _ => false

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 f) (vigor 2007-08-14). Uncontrolled airspace: ATS classes F and G. -/
def AirspaceClass.uncontrolled : AirspaceClass → Bool
  | .F | .G => true
  | _ => false

theorem airspace_partition (c : AirspaceClass) : c.controlled = !c.uncontrolled := by
  cases c <;> rfl

/-- A cloud layer: height above ground (m) and sky cover (percent). -/
structure CloudLayer where
  heightM : Nat
  coverPct : Nat

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 h) (vigor 2007-08-14). Ceiling: lowest layer below 6000 m covering more than half the sky. -/
def ceiling (layers : List CloudLayer) : Option Nat :=
  (layers.filter (fun l => decide (l.heightM < 6000 ∧ 50 < l.coverPct))).foldl
    (fun acc l => match acc with
      | none => some l.heightM
      | some h => some (min h l.heightM)) none

/-- Land or water/amphibian ultralight. -/
inductive Base | land | water
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 i) iii) (vigor 2007-08-14). Maximum take-off mass (kg), excluding ballistic parachute; `none` for > 2 seats. -/
def mtomLimit : Base → Nat → Option Nat
  | .land, 1 => some 300
  | .land, 2 => some 450
  | .water, 1 => some 330
  | .water, 2 => some 495
  | _, _ => none

structure UltralightCandidate where
  motorized : Bool
  /-- fixed, flexible (inflatable/inflated), rigid or semi-rigid wing -/
  listedWing : Bool
  seats : Nat
  vsoKmh : Nat
  mtomKgExclParachute : Nat
  base : Base
  /-- an amphibian currently operating as a land plane -/
  amphibianAsLand : Bool

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 i) (vigor 2007-08-14). Ultralight: motorized, listed wing, ≤ 2 seats, VSO ≤ 65 km/h, mass within the table (amphibians against the limit of the mode they fly in). -/
def isUltralight (a : UltralightCandidate) : Bool :=
  let b := if a.base = .water ∧ a.amphibianAsLand then Base.land else a.base
  a.motorized && a.listedWing && decide (1 ≤ a.seats ∧ a.seats ≤ 2) && decide (a.vsoKmh ≤ 65) &&
    match mtomLimit b a.seats with
    | some lim => decide (a.mtomKgExclParachute ≤ lim)
    | none => false

/-- The water limits are exactly the land limits plus 10 %. -/
theorem water_is_land_plus_10pct (s : Nat) :
    (mtomLimit .water s).map (· * 10) = (mtomLimit .land s).map (· * 11) := by
  match s with
  | 0 | 1 | 2 => rfl
  | _ + 3 => rfl

/-- An amphibian of 480 kg (two seats) is an ultralight on water but not while operating as a land plane. -/
example : isUltralight ⟨true, true, 2, 60, 480, .water, false⟩ = true ∧
    isUltralight ⟨true, true, 2, 60, 480, .water, true⟩ = false := by decide

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 j) (vigor 2007-08-14). Day flight: wholly between start of morning and end of evening civil twilight (minutes). -/
def isDayFlight (twilightStart twilightEnd tStart tEnd : Nat) : Bool :=
  decide (twilightStart ≤ tStart ∧ tStart ≤ tEnd ∧ tEnd ≤ twilightEnd)

structure FlightProfile where
  sameAerodrome : Bool
  stops : Nat
  maxRadiusM : Nat
  maxHeightM : Nat
  visualContactKept : Bool

/-- Source: DL 238/2004 [decreto] art. 2 n.º 1 l) (vigor 2007-08-14). Local flight: same aerodrome, no stops, radius ≤ 15 km, height ≤ 2500 m, visual contact. -/
def isLocalFlight (f : FlightProfile) : Bool :=
  f.sameAerodrome && f.stops == 0 && decide (f.maxRadiusM ≤ 15000) && decide (f.maxHeightM ≤ 2500) &&
    f.visualContactKept

/-! ## Articles 12 and 25 — licence requirements -/

structure FreeFlightApplicant where
  birth : Date
  compulsorySchooling : Bool
  approvedCourseAndExams : Bool
  instructionHoursDone : Bool   -- hours set by regulamentação complementar
  skillTestPassed : Bool
  fitness : Bool
  insuranceArt41 : Bool

/-- Source: DL 238/2004 [decreto] art. 12 n.º 1 (vigor 2007-08-14). Free-flight licence: all of a)-g), 18 years on the issue date. -/
def freeFlightLicenceIssuable (a : FreeFlightApplicant) (issue : Date) : Bool :=
  hasAge a.birth issue 18 && a.compulsorySchooling && a.approvedCourseAndExams && a.instructionHoursDone &&
    a.skillTestPassed && a.fitness && a.insuranceArt41

structure ULApplicant where
  birth : Date
  compulsorySchooling : Bool
  approvedCourse : Bool
  instructionHoursDone : Bool
  skillTestPassed : Bool
  medicalClass2 : Bool
  /-- 12.º-A n.º 1 b) sports-medical examination (alternative for flexible wing) -/
  sportsMedical : Bool
  flexibleWingOnly : Bool
  /-- valid aeroplane licence under DL 17-A/2004 -/
  aeroplaneLicence : Bool
  acceptedConversionProgramme : Bool

/-- Source: DL 238/2004 [decreto] art. 25 n.º 1-3 (vigor 2007-08-14). Ultralight licence (PU): cumulative a)-f); medical alternative for flexible wing only (n.º 2); aeroplane-licence holders only need the skill test after an accepted programme (n.º 3). -/
def ulLicenceIssuable (a : ULApplicant) (issue : Date) : Bool :=
  let medical := a.medicalClass2 || (a.flexibleWingOnly && a.sportsMedical)
  let training :=
    if a.aeroplaneLicence then a.acceptedConversionProgramme
    else a.compulsorySchooling && a.approvedCourse && a.instructionHoursDone
  hasAge a.birth issue 18 && training && a.skillTestPassed && medical

/-- Without class-2 medical, a rigid-wing applicant is never licensed, whatever else holds. -/
theorem rigid_wing_needs_class2 (a : ULApplicant) (d : Date) (h1 : a.medicalClass2 = false)
    (h2 : a.flexibleWingOnly = false) : ulLicenceIssuable a d = false := by
  simp [ulLicenceIssuable, h1, h2]

/-! ## Articles 14 and 27 — instruction and examiners -/

/-- Source: DL 238/2004 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Free-flight learner: ≥ 16 years and compulsory schooling. -/
def freeFlightLearnerOk (birth today : Date) (schooling : Bool) : Bool := hasAge birth today 16 && schooling

/-- Source: DL 238/2004 [decreto] art. 27 n.º 1 (vigor 2007-08-14). Ultralight learner: ≥ 17 years and compulsory schooling. -/
def ulLearnerOk (birth today : Date) (schooling : Bool) : Bool := hasAge birth today 17 && schooling

/-- Source: DL 238/2004 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Examiner authorization period (months) fixed by INAC must not exceed three years. -/
def examinerPeriodOk (months : Nat) : Bool := decide (months ≤ 36)

/-- Source: DL 238/2004 [decreto] art. 27 n.º 6 (vigor 2007-08-14). Revalidation for an equal period: initial conditions met and at least one exercise in each year of validity (list = exercises per year). -/
def examinerRevalidable (initialConditions : Bool) (exercisesPerYear : List Nat) : Bool :=
  initialConditions && exercisesPerYear.all (fun n => decide (0 < n))

/-- Source: DL 238/2004 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Same revalidation rule for free-flight examiners. -/
def ffExaminerRevalidable (initialConditions : Bool) (exercisesPerYear : List Nat) : Bool :=
  examinerRevalidable initialConditions exercisesPerYear

/-- Source: DL 238/2004 [decreto] art. 27 n.º 7 (vigor 2007-08-14). Practical examiner: licence of equal or higher scope, and instructor qualification for the same qualification. -/
def practicalExaminerOk (examinerScope targetScope : Nat) (instructorForSameQual : Bool) : Bool :=
  decide (targetScope ≤ examinerScope) && instructorForSameQual

/-! ## Article 20 — certificado de voo -/

/-- Source: DL 238/2004 [decreto] art. 20 n.º 5 (vigor 2007-08-14). The flight certificate lasts three years from issue/revalidation. -/
def certExpiry (issued : Date) : Date := addYears issued 3

/-- Source: DL 238/2004 [decreto] art. 20 n.ºs 3 e 5 (vigor 2007-08-14). Certificate valid on `d`: before expiry and no unauthorised technical alteration. -/
def certValid (issued d : Date) (unauthorisedAlteration : Bool) : Bool :=
  decide (d < certExpiry issued) && !unauthorisedAlteration

/-- Source: DL 238/2004 [decreto] art. 20 n.º 4 (vigor 2007-08-14). New owner must request a new certificate within 10 business days of the change (day numbers). -/
def newOwnerCertDeadline (C : Cal) (change : Nat) : Nat := addC C.biz change 10

/-- Source: DL 238/2004 [decreto] art. 20 n.º 7 (vigor 2007-08-14). Issue presupposes registration in the RAN, preceded by approval of the technical conditions. -/
def certIssuable (approvalDay registrationDay : Option Nat) : Bool :=
  match approvalDay, registrationDay with
  | some a, some r => decide (a ≤ r)
  | _, _ => false

/-! ## Article 22 -/

inductive CertStatus | valid | suspended | cancelled
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 22 n.ºs 1-2 (vigor 1900-01-01). Cancelled on total loss/destruction or definitive export; otherwise suspended while technical requirements are unmet. -/
def certStatus (totalLoss definitiveExport requirementsMet : Bool) : CertStatus :=
  if totalLoss || definitiveExport then .cancelled
  else if !requirementsMet then .suspended else .valid

/-- Source: DL 238/2004 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The n.º 1 / n.º 2 situations must be communicated to INAC within five business days. -/
def art22CommDeadline (C : Cal) (event : Nat) : Nat := addC C.biz event 5

/-! ## Article 26 -/

/-- Source: DL 238/2004 [decreto] art. 26 n.ºs 1 e 3 (vigor 1900-01-01). A training organisation may start only once authorised and registered. -/
def mayTrain (authorised registered : Bool) : Bool := authorised && registered

/-- Source: DL 238/2004 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Individual training records are kept for five years. -/
def mustKeepRecord (trainingDate today : Date) : Bool := decide (today < addYears trainingDate 5)

/-! ## Articles 33 and 34 — validity, reissue, revalidation -/

/-- Source: DL 238/2004 [decreto] art. 33 n.ºs 1 e 5 (vigor 2007-08-14); DL 47344/1966 [anexo]
art. 279 c) e e) (vigor 1900-01-01). Term (day number) for presenting the licence: five years after
the last (re)issue, passed to the next working day. -/
def presentationTerm (lastIssue : Date) : Nat :=
  (passaFim (Law.Prazos.addMonths lastIssue 60)).toDays

/-- Source: DL 238/2004 [decreto] art. 33 n.º 5 (vigor 2007-08-14). Caducidade when not presented by the five-year term (assessed after it). -/
def licenceLapsed (lastIssue : Date) (presented : Option Nat) (today : Nat) : Bool :=
  decide (presentationTerm lastIssue < today) &&
    match presented with
    | some p => decide (presentationTerm lastIssue < p)
    | none => true

/-- Source: DL 238/2004 [decreto] art. 34 n.º 2 (vigor 2007-08-14). Presentation at least 15 days before the five-year term. -/
def presentedOnTimeForReissue (lastIssue : Date) (p : Nat) : Bool := decide (p + 15 ≤ presentationTerm lastIssue)

/-- Issued on 29 February 2024, the term is Wednesday, 28 February 2029. Issued on 31 May 2021, the
five years end on Sunday, 31 May 2026, and pass to 1 June. -/
example : presentationTerm ⟨2024, 2, 29⟩ = Date.toDays ⟨2029, 2, 28⟩ ∧
    presentationTerm ⟨2021, 5, 31⟩ = Date.toDays ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 238/2004 [decreto] art. 33 n.º 4 (vigor 2007-08-14). Class/type and instructor qualifications are valid for three years. -/
def qualificationValid (issued d : Date) : Bool := decide (d < addYears issued 3)

/-- Source: DL 238/2004 [decreto] art. 33 n.º 2 (vigor 2007-08-14). A licence is valid only if not lapsed and at least one qualification is valid. -/
def licenceValid (lapsed : Bool) (qualIssues : List Date) (d : Date) : Bool :=
  !lapsed && qualIssues.any (fun q => qualificationValid q d)

/-- Presenting the licence in the last 15 days before the term avoids caducidade (33 n.º 5) but misses 34 n.º 2. -/
theorem late_presentation_window (li : Date) (p today : Nat)
    (h1 : presentationTerm li < p + 15) (h2 : p ≤ presentationTerm li) :
    licenceLapsed li (some p) today = false ∧ presentedOnTimeForReissue li p = false := by
  simp [licenceLapsed, presentedOnTimeForReissue]; omega

structure RecentExperience where
  /-- flight minutes on the class/type in the last six months -/
  minutes6m : Nat
  landings6m : Nat
  /-- longest training flight with an instructor in the last six months (minutes) -/
  trainingFlightMin : Nat
  proficiencyCheck : Bool

/-- Source: DL 238/2004 [decreto] art. 34 n.º 4 (vigor 2007-08-14). Class/type revalidation: 3 h and 10 landings in 6 months, or a ≥ 1 h training flight, or a proficiency check. -/
def classRevalidable (e : RecentExperience) : Bool :=
  decide (180 ≤ e.minutes6m ∧ 10 ≤ e.landings6m) || decide (60 ≤ e.trainingFlightMin) || e.proficiencyCheck

/-- Source: DL 238/2004 [decreto] art. 34 n.º 5 (vigor 2007-08-14). Instructor revalidation: 25 h as instructor in the last 12 months, or a proficiency check. -/
def instructorRevalidable (instructorMinutes12m : Nat) (check : Bool) : Bool :=
  decide (25 * 60 ≤ instructorMinutes12m) || check

inductive RenewalReq | proficiencyCheck | aptitudeDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 34 n.ºs 7-8 (vigor 2007-08-14). Renewal requirement: qualifications lapsed < 6 months need a proficiency check; licences or qualifications lapsed > 6 months need an aptitude declaration; `none` = not regulated. -/
def renewalRequirement (isLicence : Bool) (lapse request : Date) : Option RenewalReq :=
  let six := addMonths lapse 6
  if request < six then (if isLicence then none else some .proficiencyCheck)
  else if six < request then some .aptitudeDeclaration
  else none

theorem renewal_gaps (lapse : Date) :
    renewalRequirement false lapse (addMonths lapse 6) = none ∧
    (∀ r, r < addMonths lapse 6 → renewalRequirement true lapse r = none) := by
  refine ⟨?_, fun r h => ?_⟩
  · have : ¬ (addMonths lapse 6 < addMonths lapse 6) := Nat.lt_irrefl _
    simp only [renewalRequirement, this, if_false]
  · simp [renewalRequirement, h]

/-! ## Article 35 -/

/-- Source: DL 238/2004 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Immediate suspension when an art. 25 condition fails after issue / at a check, or the licence is missing for a reason attributable to the holder. -/
def licenceSuspended (art25ConditionFails missingImputable : Bool) : Bool := art25ConditionFails || missingImputable

/-- Source: DL 238/2004 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Cancelled once 24 months pass from suspension without a request to lift it. -/
def licenceCancelled (suspension : Date) (liftRequest : Option Date) (today : Date) : Bool :=
  let term := addMonths suspension 24
  decide (term ≤ today) &&
    match liftRequest with
    | some r => decide (term ≤ r)
    | none => true

/-! ## Article 36 — operating conditions -/

structure ULOperation where
  validCert : Bool
  insurance : Bool
  vfrDay : Bool
  vmc : Bool
  cls : AirspaceClass
  inATZ : Bool
  inRestricted : Bool
  accAuthorisation : Bool
  approvedRunway : Bool
  pilotMinutes : Nat
  carriesOccupant : Bool

/-- Source: DL 238/2004 [decreto] art. 36 n.ºs 2-3 (vigor 2007-08-14). Airspace permitted: class G (outside ATZ/restricted zone), or with ACC authorization controlled space other than A, an ATZ or a restricted zone. -/
def ulAirspaceOk (o : ULOperation) : Bool :=
  (o.cls == .G && !o.inATZ && !o.inRestricted) ||
    (o.accAuthorisation && ((o.cls.controlled && o.cls != .A) || o.inATZ || o.inRestricted))

/-- Source: DL 238/2004 [decreto] art. 36 n.ºs 1-4, 6 (vigor 2007-08-14). An ultralight operation is lawful: certificate and insurance, VFR day in VMC, permitted airspace, approved runway, 30 h before carrying another occupant. -/
def ulOperationOk (o : ULOperation) : Bool :=
  o.validCert && o.insurance && o.vfrDay && o.vmc && ulAirspaceOk o && o.approvedRunway &&
    (!o.carriesOccupant || decide (30 * 60 ≤ o.pilotMinutes))

theorem classA_never (o : ULOperation) (h : o.cls = .A) (h1 : o.inATZ = false) (h2 : o.inRestricted = false) :
    ulAirspaceOk o = false := by
  simp [ulAirspaceOk, h, h1, h2, AirspaceClass.controlled]

theorem classF_never (o : ULOperation) (h : o.cls = .F) (h1 : o.inATZ = false) (h2 : o.inRestricted = false) :
    ulAirspaceOk o = false := by
  simp [ulAirspaceOk, h, h1, h2, AirspaceClass.controlled]

/-! ## Article 36-A — foreign ultralights -/

/-- Source: DL 238/2004 [decreto] art. 36-A n.º 1 (vigor 2007-08-14). Cumulative conditions: foreign certificate, valid licence, insurance valid in Portugal, stay ≤ 90 days. -/
def foreignCirculationOk (cert licence insurancePT : Bool) (stayDays : Nat) : Bool :=
  cert && licence && insurancePT && decide (stayDays ≤ 90)

/-- Source: DL 238/2004 [decreto] art. 36-A n.ºs 2, 5, 6, 8 (vigor 2007-08-14). Stay allowed: within 90 days, or with an INAC authorization (≤ 3 years, not lapsed by change of owner), or the exceptional case-by-case authorization. -/
def foreignStayOk (stayDays : Nat) (authMonths : Option Nat) (ownerChangedSinceAuth exceptional : Bool) : Bool :=
  decide (stayDays ≤ 90) || exceptional ||
    match authMonths with
    | some m => decide (m ≤ 36) && !ownerChangedSinceAuth
    | none => false

/-- Request on time if filed at least 10 business days before the 90-day term (the day of arrival
does not count): 10 from the day of the request, which counts, to the eve of the term («até 10 dias
úteis antes do termo do prazo»).

Source: DL 238/2004 [decreto] art. 36-A n.º 3 (vigor 2007-08-14); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def extensionRequestOnTime (C : Cal) (arrival request : Nat) : Bool :=
  decide (addC C.biz (request - 1) 10 < arrival + 90)

/-- After an arrival on 27 December 2025 the term is Friday 27 March 2026: a request on Sunday the
15th is too late and one on Friday the 13th is in time. -/
example :
    let arrival := Date.toDays ⟨2025, 12, 27⟩
    extensionRequestOnTime pt arrival (Date.toDays ⟨2026, 3, 15⟩) = false ∧
    extensionRequestOnTime pt arrival (Date.toDays ⟨2026, 3, 13⟩) = true := by decide +kernel

/-- Source: DL 238/2004 [decreto] art. 36-A n.º 7 (vigor 2007-08-14). New owner requests a new authorization within 10 business days of the transfer. -/
def newOwnerAuthDeadline (C : Cal) (transfer : Nat) : Nat := addC C.biz transfer 10

/-! ## Article 41 — insurance -/

inductive AircraftKind | ultralight | freeFlight | paramotor
  deriving DecidableEq, Repr

inductive Role | owner | pilot | ownerPilot
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 41 n.º 1 (vigor 2007-08-14). Who must hold the liability insurance: owners of ultralights, pilots of free-flight aircraft and paramotors. -/
def art41Duty : AircraftKind → Role → Bool
  | .ultralight, .owner | .ultralight, .ownerPilot => true
  | .freeFlight, .pilot | .freeFlight, .ownerPilot => true
  | .paramotor, .pilot | .paramotor, .ownerPilot => true
  | _, _ => false

/-- Source: DL 238/2004 [decreto] art. 41 n.º 1 (vigor 2007-08-14). Cover must be at least the art. 40 n.º 2 limit (a parameter set by aviation legislation). -/
def coverOk (cover minimum : Cents) : Bool := decide (minimum ≤ cover)

/-- Source: DL 238/2004 [decreto] art. 41 n.º 3 (vigor 2007-08-14). Free-flight / paramotor pilots exhibit the policy within five (calendar) days of the inspection. -/
def art41ExhibitOk (inspection exhibit : Nat) : Bool := decide (exhibit ≤ inspection + 5)

/-! ## Article 43 -/

/-- Source: DL 238/2004 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Written report to INAC within eight business days, listing at most five witnesses per infraction. -/
def reportOk (C : Cal) (facts reportDay witnesses : Nat) : Bool :=
  decide (reportDay ≤ addC C.biz facts 8) && decide (witnesses ≤ 5)

/-! ## Articles 44 and 45 -/

/-- Source: DL 238/2004 [decreto] art. 44 n.ºs 1 e 3 (vigor 1900-01-01). Precautionary seizure may be ordered (and lasts) while the aircraft is uncertified, the policy is not shown, or there are reasoned safety grounds. -/
def seizureGrounds (uncertified policyNotShown safetyGrounds : Bool) : Bool :=
  uncertified || policyNotShown || safetyGrounds

/-- Source: DL 238/2004 [decreto] art. 45 (vigor 1900-01-01). Precautionary suspension of licences/qualifications: reasoned safety grounds, at most six months. -/
def precautionarySuspensionOk (safetyGrounds : Bool) (months : Nat) : Bool := safetyGrounds && decide (months ≤ 6)

/-! ## Article 46 — classification of offences -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The conducts listed in art. 46 (named after their alínea). -/
inductive Conduct
  | unlawfulUse | substances | ffNoHomologation | structureAltered | useWhileSuspended | noLicence
  | soloNotStudent | ffSoloNotAuthorised | soloNoStudentCard | ffNoFitnessProof | unauthorisedSchool
  | instructionAgeSchooling | examsWithoutAuthorisation | ffOccupantNoQual | ffNotVfrDay | notRegistered
  | ulTechAltered | practicalInstructionUnqualified | theoryInstructionUnlawful | controlledSpaceRules
  | ulAirRules | licenceNotPresented5y | unauthorisedManufacturer | unapprovedDesign | ownerNoInsurance
  | pilotNoInsurance | ffNoQualifications | falseDeclarations | examinerNotAuthorised | foreignConditions
  | restrictedLicenceBeyond
  -- n.º 2
  | invalidLicence | ffHomologationNotProven | ffHomologationNotMet | noNewCertRequest | unapprovedRunway
  | occupantUnder30h | importNoHomologation | foreignStayOver90
  -- n.º 3
  | noLogbook | newCertLate | noAccidentNotice | certNotOnBoard | recordsNotKept | reissueLate
  | foreignRequestLate | policyNotOnBoard | ffPolicyNotExhibited | certIllegible | licenceIllegible
  deriving DecidableEq, Repr

/-- Source: DL 238/2004 [decreto] art. 46 n.ºs 1-3 (vigor 2007-08-14). Gravity of each listed contra-ordenação aeronáutica civil. -/
def gravity : Conduct → Gravity
  | .invalidLicence | .ffHomologationNotProven | .ffHomologationNotMet | .noNewCertRequest
  | .unapprovedRunway | .occupantUnder30h | .importNoHomologation | .foreignStayOver90 => .grave
  | .noLogbook | .newCertLate | .noAccidentNotice | .certNotOnBoard | .recordsNotKept | .reissueLate
  | .foreignRequestLate | .policyNotOnBoard | .ffPolicyNotExhibited | .certIllegible | .licenceIllegible => .leve
  | _ => .muitoGrave

/-- Failing to present the licence within five years is muito grave (n.º 1 x); missing the 15-day lead is leve (n.º 3 f). -/
example : gravity .licenceNotPresented5y = .muitoGrave ∧ gravity .reissueLate = .leve := by decide

/-- Source: DL 238/2004 [decreto] art. 46 n.º 1 ab) (vigor 2007-08-14). Who commits ab): the owner of an ultralight, free-flight aircraft or paramotor that has no liability insurance contract. -/
def abApplies (_k : AircraftKind) (r : Role) (contracted : Bool) : Bool :=
  (r == .owner || r == .ownerPilot) && !contracted

/-- Finding that depends on the reading: if ab) punishes the owner as such, the owner (not pilot) of
a free-flight aircraft has no art. 41 duty yet commits ab). No defect if ab) reaches only the owner
with that duty, or itself creates it. -/
theorem owner_sanctioned_without_duty :
    art41Duty .freeFlight .owner = false ∧ abApplies .freeFlight .owner false = true ∧
    gravity .ownerNoInsurance = .muitoGrave := by decide

/-- Source: DL 238/2004 [decreto] art. 46 n.º 3 i) (vigor 2007-08-14). Leve offence: free-flight policy not exhibited within five business days of the request. -/
def ffExhibitOffence (C : Cal) (request exhibit : Nat) : Bool := decide (addC C.biz request 5 < exhibit)

/-- Finding that depends on the reading: if the five days of 41 n.º 3 are calendar days, for every
calendar and every weekday request, exhibition on day 6 or 7 breaches 41 n.º 3 but not 46 n.º 3 i).
No defect if both are working days. -/
theorem exhibit_gap_every_calendar (C : Cal) (s : Nat) (hs : bizW s = true) (e : Nat)
    (h1 : s + 5 < e) (h2 : e ≤ s + 7) :
    art41ExhibitOk s e = false ∧ ffExhibitOffence C s e = false := by
  have h := addC_sub C.biz bizW (biz_sub_bizW C) s 5
  rw [bizW_five s hs] at h
  simp [art41ExhibitOk, ffExhibitOffence]; omega

/-- Concrete case, on the same reading: request on Friday 2026-12-11, exhibition on Thursday
2026-12-17. -/
theorem exhibit_window_unsanctioned :
    let s := Date.toDays ⟨2026, 12, 11⟩
    art41ExhibitOk s (s + 6) = false ∧ ffExhibitOffence pt s (s + 6) = false := by
  intro s
  exact exhibit_gap_every_calendar pt s (by decide) (s + 6) (by omega) (by omega)

/-! ## Article 47 n.º 3 — distribution of coimas -/

/-- Source: DL 238/2004 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Shares of collected coimas (INAC, participating entity, State) in milli-percent. -/
def coimaShares : Rate × Rate × Rate := (30000, 10000, 60000)

theorem coimaShares_total (x : Cents) :
    scaled x coimaShares.1 + scaled x coimaShares.2.1 + scaled x coimaShares.2.2 = scaled x 100000 := by
  simp [scaled, coimaShares]; omega

/-! ## Article 48 — accessory sanction -/

/-- Source: DL 238/2004 [decreto] art. 48 n.º 1 (vigor 2007-08-14). Suspension of licence/qualifications as accessory sanction: only with a coima for a n.º 1 (muito grave) offence, for at most two years. -/
def accessorySuspensionOk (c : Conduct) (months : Nat) : Bool :=
  gravity c == .muitoGrave && decide (months ≤ 24)

/-- The accessory suspension can last four times longer than the precautionary one (art. 45). -/
theorem accessory_vs_precautionary :
    accessorySuspensionOk .noLicence 24 = true ∧ precautionarySuspensionOk true 24 = false ∧
    accessorySuspensionOk .invalidLicence 1 = false := by decide

end Law.Acts.DL_238_2004.P007
