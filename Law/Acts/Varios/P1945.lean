import Law.Common

/-!
# Varios batch 1945: SINAVE notification deadlines and retention, SGSPAG verifiers, asbestos construction waste,
# agricultural support for small farms, theatre school admissions, natural gas tariff stability, 2018 collector coins

## Articles formalized
* Portaria 248/2013 anexo arts. 5 (retention: local data while public-health measures are pending; regional/DGS
  data up to 10 years in morbidity situations; samples at least 15 days), 8 (notification: immediate for
  public-health emergencies, otherwise within 24 h of the earlier of the clinical and laboratory diagnosis).
* Portaria 186/2014 anexo arts. 2 (access: degree, 40 h general and 25 h specific training, experience, 4 audits of
  at least 2 days in the 3 preceding years), 3 (duties; activity report by 15 August), 4 (impediments; 5-year
  cooling-off), 6 (certificate for a mark of at least 10 out of 20), 7 (biennial validation; 15 h in 4 years;
  activity in the 2 previous years; 2-year bar on non-validation), 8 (annulment grounds; 2-year bar).
* Portaria 40/2014 arts. 4 (inventory of asbestos materials; laboratory analyses by accredited labs mandatory three
  years after entry into force), 9 (ACT notification at least 30 days before reception of RCDA; landfill for
  hazardous waste), 14 (Comissão Técnica Amianto: six entities, APA presides, unpaid, annual report by 31 March).
* Portaria 24/2015 arts. 8 (one-year commitment, 1 January to 31 December of the application year), 10 (fallow
  capped at 3x temporary crops, stocking >= 0,2 CN/ha or 0,1 in drought, force majeure g)-i), proportional
  rateio, retention periods), 14 (extinction without refund, force majeure, 15 working days to communicate).
* Portaria 187/2015 anexo arts. 4 (CFS = 0,65 Pdr + 0,05 At + 0,30 E, rounded half-up to units), 7 (entrance exam
  >= 95 in one of six listed exams), 15 (Nc = 0,9 CFS + 0,1 Ha rounded to hundredths; exclusion below 10 or with
  missing tests; Ha = 0,65 ES + 0,35 EN rounded half-up to tenths), 22 (2 working days to convoke, 2 working days
  to enrol).
* Portaria 108-A/2015 arts. 2-A (fallback chain for the parameter gamma: Government by day 15, ERSE by day 30,
  zero, or Curg - Te' if the formula would be negative; 2-month period), 3 (no new tariffs if no variation; the
  10 000 m3 split), 4 (periods p = 1 and p = 2 and their values).
* Portaria 68/2018 arts. 2 (face values), 3 (technical specifications), 4 (issue limits and proof caps).

## Modelling choices and readings
* Periods in years/months end on the same calendar day (`addMonthsD`, clamped to the month's end).
* Hours (Portaria 248/2013 art. 8) are a Nat timestamp in hours; working days are the caller's count.
* Portaria 186/2014 art. 4 n.º 2: "durante os cinco anos que antecedem a atividade de verificação" read as: the
  relation (or service) ended less than 5 years before the start of the verification, i.e. `start <= end + 5 years`.
  The exceptions "previstas na presente portaria" are a Bool input.
* Portaria 186/2014 art. 2 e): audits are counted when they started within the 3 years before the application.
* Portaria 24/2015: CN and hectares in thousandths; 0,2 CN/ha is `5 * cn >= ha`, 0,1 is `10 * cn >= ha`.
  The rateio is floor(amount * budget / total). Annex I (successive area brackets) and annex II (CN conversion)
  are not in the batch: their results are inputs.
* Portaria 187/2015: Pdr, At, E, ES, EN in tenths of the 0–20 scale; CFS in units; Ha in tenths (n.º 5) or in
  hundredths (n.º 6–7); Nc in hundredths. n.º 3 does not say how ties at the thousandth are rounded: half-up.
* Portaria 108-A/2015: the formula of art. 2 n.º 1 is an image in the DB ("ver documento original"); it is an input
  `formula : Int -> Int` (its result as a function of gamma). Values in hundredths of euro per MWh.
* Portaria 68/2018: masses in centigrams, fineness and tolerances in hundredths of a percent, diameters in mm.

## Findings
None.

## Notes (not findings)
* Portaria 108-A/2015 art. 2-A n.º 2 sets ERSE's deadline at "dia 30 do último mês"; a period ending in February has
  no day 30 (`feb_has_no_day_30`). Read as the last day of the month (`erseDeadlineDay`).
* Portaria 108-A/2015 art. 4 n.º 2 and n.º 4: the symbol the values belong to is an image; the values themselves
  are transcribed (`transitionalValue`). The periods are contiguous (`periods_contiguous`); p = 2 lasts 3 months,
  unlike the 2-month default of art. 2-A n.º 5, which applies only on Government default.
* Portaria 187/2015 art. 15: n.º 5 Ha comes in tenths and CFS in units, so for the general regime the rounding of
  n.º 3 never bites (`nc_exact_for_tenths`). The scales of ES and EN (art. 7 uses 95 on the 0–200 scale for exams)
  are not stated; Ha is read on the 0–20 scale, as Nc < 10 requires. The DB labels art. 15 and 22 as
  "Artigo 14.º" / "Artigo 21.º" (DB artefact).
* Portaria 186/2014: art. 4 n.º 1 b) and art. 8 n.º 1 b) are the same condition, so a verifier who becomes
  impeded after qualification is annullable (`impediment_b_annullable`). Art. 7 n.º 3 b) asks 15 h in 4 years
  although validation is biennial: windows overlap, harmless.
* Portaria 68/2018: every issue limit is a whole number of coins at the face value and the proof caps fit within
  it (`limits_whole_coins`, `proof_within_limit`). Art. 2 n.º 4 says "a moeda" for two coins; art. 3 n.º 3 b)
  gives the tolerance in grams (0,15 g), the others in percent. The gold FIFA coin is the only one whose
  diameter differs from its face-value class (`diameter_by_face_except_fifa_gold`).
* Portaria 40/2014 entered into force 2014-02-18 (art. 15: day after publication on 2014-02-17), so accredited
  laboratories are mandatory from 2017-02-18 (`accreditation_mandatory_date`).

## Left out
Portaria 248/2013 art. 8 n.º 3 (inquiry form: "tão cedo quanto possível", judgment); Portaria 186/2014 art. 3
n.º 2 and art. 6 n.º 1, 2, 4, 5 (organisational); Portaria 40/2014 art. 4 n.º 5, 6 (cross-reference, indicative
list), art. 9 n.º 2, 4, art. 14 n.º 2–4 (organisational); Portaria 187/2015 art. 4 n.º 1, art. 7 n.º 2–3
(cross-references to other regimes); Portaria 68/2018 art. 2 n.º 1, 5, 6 (visual descriptions, packaging).
-/

namespace Law.Acts.Varios.P1945

open Law

/-! ## Date helpers (local) -/

/-- Add `k` months, same day, clamped to the last day of the target month. -/
def addMonthsD (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years. -/
def addYearsD (t : Date) (k : Nat) : Date := addMonthsD t (12 * k)

/-! ## Portaria 248/2013 — SINAVE -/

/-- Source: Portaria 248/2013 [anexo] art. 5 n.º 1 (vigor 2016-02-15). Local patient data may be kept while
public-health measures by the local health authority are at stake. -/
def localDataMayBeKept (measuresPending : Bool) : Bool := measuresPending

/-- Source: Portaria 248/2013 [anexo] art. 5 n.º 2 (vigor 2016-02-15). Regional/DGS data may be kept up to
10 years from the notification, if a morbidity situation is at stake. -/
def regionalDataMayBeKept (notified t : Date) (morbidity : Bool) : Bool :=
  morbidity && decide (t ≤ addYearsD notified 10)

/-- Source: Portaria 248/2013 [anexo] art. 5 n.º 3 (vigor 2016-02-15). Samples and strains must be kept at
least 15 days: destroying them on day `t` is lawful only from the 15th day after collection. -/
def sampleDestructionLawful (collected t : Date) : Bool := decide (collected.addDays 15 ≤ t)

/-- Source: Portaria 248/2013 [anexo] art. 8 n.º 1, 2 (vigor 2016-02-15). Latest notification hour:
immediate for emergencies (the earliest diagnosis hour), otherwise 24 h after the earlier of the clinical
and laboratory diagnosis. -/
def notificationDeadline (emergency : Bool) (clinical lab : Option Nat) : Option Nat :=
  let first : Option Nat :=
    match clinical, lab with
    | some c, some l => some (min c l)
    | some c, none => some c
    | none, some l => some l
    | none, none => none
  first.map (fun h => if emergency then h else h + 24)

/-- Notification on time. -/
def notifiedOnTime (emergency : Bool) (clinical lab : Option Nat) (at_ : Nat) : Bool :=
  match notificationDeadline emergency clinical lab with
  | some d => decide (at_ ≤ d)
  | none => true

/-- A laboratory diagnosis before the clinical one moves the deadline earlier: the 24 h run from it. -/
theorem lab_first_anchors (c l : Nat) (h : l ≤ c) :
    notificationDeadline false (some c) (some l) = some (l + 24) := by
  simp [notificationDeadline, Nat.min_eq_right h]

/-! ## Portaria 186/2014 — SGSPAG verifiers -/

/-- An audit in which the candidate took part. -/
structure Audit where
  start : Date
  days : Nat
  complete : Bool
  asEffectiveAuditor : Bool

/-- A candidate to the SGSPAG verifier qualification. -/
structure Candidate where
  higherTechDegree : Bool
  generalHours : Nat
  generalAreasCovered : Bool      -- i) to iii) of b)
  specificHours : Nat
  specificAreasCovered : Bool     -- i) to iii) of c)
  experienceAreas : Bool          -- i) to iii) of d)
  audits : List Audit

/-- Audits that count under art. 2 e). -/
def countingAudits (application : Date) (as : List Audit) : List Audit :=
  as.filter (fun a => a.complete && a.asEffectiveAuditor && decide (2 ≤ a.days) &&
    decide (addYearsD a.start 3 ≥ application) && decide (a.start ≤ application))

/-- Source: Portaria 186/2014 [anexo] art. 2 (vigor 1900-01-01). Access conditions: technological degree,
general training >= 40 h, specific training >= 25 h, experience, at least 4 complete audits of >= 2 days as
effective auditor in the 3 years before the application. -/
def accessConditions (c : Candidate) (application : Date) : Bool :=
  c.higherTechDegree && decide (40 ≤ c.generalHours) && c.generalAreasCovered &&
  decide (25 ≤ c.specificHours) && c.specificAreasCovered && c.experienceAreas &&
  decide (4 ≤ (countingAudits application c.audits).length)

/-- Source: Portaria 186/2014 [anexo] art. 3 n.º 3 b) (vigor 1900-01-01). The yearly activity report is due by
15 August. -/
def activityReportDeadline (y : Nat) : Date := ⟨y, 8, 15⟩

/-- Source: Portaria 186/2014 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Duties: know and apply the reference
documents, follow APA procedures, produce the audit and activity reports (the latter on time). -/
def dutiesMet (appliesReferences followsProcedures auditReports : Bool) (y : Nat) (activityReport : Option Date) :
    Bool :=
  appliesReferences && followsProcedures && auditReports &&
  match activityReport with
  | some d => decide (d ≤ activityReportDeadline y)
  | none => false

/-- Source: Portaria 186/2014 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Impediments to access: insolvency or
pending proceedings; unrehabilitated conviction or serious disciplinary punishment. -/
def accessImpeded (insolvencyOrPending convictionOrDiscipline rehabilitated : Bool) : Bool :=
  insolvencyOrPending || (convictionOrDiscipline && !rehabilitated)

/-- Source: Portaria 186/2014 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The verifier may not act in an
establishment of an operator with whom he had a labour/service relation (outside the portaria's exceptions)
ending less than 5 years before, nor where his legal person provided SGS services in the 5 preceding years. -/
def mayVerify (start : Date) (ownRelationEnd : Option Date) (excepted : Bool) (firmServiceEnd : Option Date) :
    Bool :=
  let recent : Option Date → Bool := fun e =>
    match e with
    | some e => decide (start ≤ addYearsD e 5)
    | none => false
  !(recent ownRelationEnd && !excepted) && !(recent firmServiceEnd)

/-- Source: Portaria 186/2014 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Certificate awarded for an exam mark of at
least 10 on the 0–20 scale. -/
def certificateAwarded (mark : Nat) : Bool := decide (10 ≤ mark)

/-- Source: Portaria 186/2014 [anexo] art. 7 n.º 1, 3 (vigor 1900-01-01). Validation (in Encounter years):
APA's assessment (n.º 2), duties of art. 3, >= 15 h of update training in the 4-year period, activity in the two
previous years, attendance at the Encounter, and any mandatory training of n.º 4. -/
def validated (encounterYear apaAssessment dutiesOk : Bool) (trainingHours4y : Nat)
    (activityPrev2y attendedEncounter mandatoryTrainingDone : Bool) : Bool :=
  encounterYear && apaAssessment && dutiesOk && decide (15 ≤ trainingHours4y) && activityPrev2y &&
  attendedEncounter && mandatoryTrainingDone

/-- Source: Portaria 186/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Annulment grounds: false declarations,
unrehabilitated conviction/discipline, acting against art. 4 n.º 2, use of the qualification elsewhere. -/
def annullable (falseDecl convictionOrDiscipline rehabilitated violatedArt4n2 usedElsewhere : Bool) : Bool :=
  falseDecl || (convictionOrDiscipline && !rehabilitated) || violatedArt4n2 || usedElsewhere

/-- Source: Portaria 186/2014 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Also art. 8 n.º 2: after non-validation
or annulment on `d`, the verifier may not act for 2 years and then needs a new qualification. -/
def mayActAfterLoss (d t : Date) (newQualification : Option Date) : Bool :=
  match newQualification with
  | some q => decide (addYearsD d 2 ≤ t) && decide (q ≤ t)
  | none => false

/-- Same condition in art. 4 n.º 1 b) and art. 8 n.º 1 b): an impediment of b) arising later is an annulment
ground. -/
theorem impediment_b_annullable (cd r f v u : Bool) (h : accessImpeded false cd r = true) :
    annullable f cd r v u = true := by
  cases cd <;> cases r <;> cases f <;> cases v <;> cases u <;> simp_all [accessImpeded, annullable]

/-- Before 2 years have passed the verifier cannot act, whatever new qualification he holds. -/
theorem bar_two_years (d t : Date) (q : Option Date) (h : t < addYearsD d 2) :
    mayActAfterLoss d t q = false := by
  cases q with
  | none => rfl
  | some q =>
    have hn : ¬ (addYearsD d 2 ≤ t) := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
    simp [mayActAfterLoss, hn]

/-! ## Portaria 40/2014 — asbestos construction waste -/

/-- Source: Portaria 40/2014 [decreto] art. 15 (vigor 1900-01-01). Entry into force: day after publication
(2014-02-17). -/
def entryIntoForce40 : Date := (⟨2014, 2, 17⟩ : Date).addDays 1

/-- Source: Portaria 40/2014 [decreto] art. 4 n.º 2, 7 (vigor 1900-01-01). Laboratory analyses (in case of doubt)
by accredited labs: "preferencialmente" until three years after entry into force, mandatory from then on. -/
def labAnalysisCompliant (analysis : Date) (accredited : Bool) : Bool :=
  accredited || decide (analysis < addYearsD entryIntoForce40 3)

/-- Source: Portaria 40/2014 [decreto] art. 4 n.º 1–4 (vigor 1900-01-01). Before works: identification and
characterisation (friable / non-friable) and waste estimate; in doubt, vacate and sample; inventory in the
health-and-safety plan with items a) to e); the written agreement with the landfill attached to the ACT request. -/
def preWorksCompliant (identified characterised estimated doubt vacatedAndSampled : Bool)
    (invA invB invC invD invE agreementInActRequest : Bool) : Bool :=
  identified && characterised && estimated && (!doubt || vacatedAndSampled) &&
  invA && invB && invC && invD && invE && agreementInActRequest

theorem accreditation_mandatory_date : addYearsD entryIntoForce40 3 = ⟨2017, 2, 18⟩ := by decide +kernel

/-- Source: Portaria 40/2014 [decreto] art. 9 n.º 1, 3 (vigor 1900-01-01). ACT notification at least 30 days
before reception of RCDA, updated on significant increases of exposure; deposit in a hazardous-waste landfill. -/
def storageCompliant (notified reception : Date) (significantIncrease updated hazardousLandfill : Bool) : Bool :=
  decide (notified.addDays 30 ≤ reception) && (!significantIncrease || updated) && hazardousLandfill

/-- Members of the Comissão Técnica Amianto. -/
inductive CtaMember | apa | act | dgs | imt | igamaot | anmp
  deriving DecidableEq, Repr

/-- Source: Portaria 40/2014 [decreto] art. 14 n.º 1 (vigor 1900-01-01). APA presides. -/
def ctaPresident : CtaMember := .apa

/-- Source: Portaria 40/2014 [decreto] art. 14 n.º 5, 6 (vigor 1900-01-01). Members receive no remuneration;
the annual report is due by 31 March of a year `y` once the first year in functions is completed. -/
def ctaRemuneration : Cents := 0

def ctaReportDue (functionsStart : Date) (y : Nat) : Option Date :=
  let d : Date := ⟨y, 3, 31⟩
  if addYearsD functionsStart 1 ≤ d then some d else none

/-! ## Portaria 24/2015 — small farms support -/

/-- Source: Portaria 24/2015 [decreto] art. 8 n.º 1, 2 (vigor 1900-01-01). The commitment (keep farming) runs
from 1 January to 31 December of the application year. -/
def commitmentPeriod (applicationYear : Nat) : Date × Date := (⟨applicationYear, 1, 1⟩, ⟨applicationYear, 12, 31⟩)

def inCommitment (applicationYear : Nat) (t : Date) : Bool :=
  decide ((commitmentPeriod applicationYear).1 ≤ t) && decide (t ≤ (commitmentPeriod applicationYear).2)

/-- Source: Portaria 24/2015 [decreto] art. 10 n.º 3 (vigor 2018-05-22). Fallow counted up to 3x the area sown with
temporary crops. -/
def countedFallow (fallow temporary : Nat) : Nat := min fallow (3 * temporary)

/-- Animal categories for the retention period. -/
inductive Herd | bovineOvineCaprine | other
  deriving DecidableEq, Repr

/-- Source: Portaria 24/2015 [decreto] art. 10 n.º 8 (vigor 2018-05-22). Retention periods: 1 Jan–30 Apr for
bovines, ovines, caprines; 1 Jan–31 Dec for the rest. -/
def retentionPeriod (y : Nat) : Herd → Date × Date
  | .bovineOvineCaprine => (⟨y, 1, 1⟩, ⟨y, 4, 30⟩)
  | .other => (⟨y, 1, 1⟩, ⟨y, 12, 31⟩)

/-- Force-majeure cases of art. 14 n.º 2. -/
inductive ForceMajeure | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: Portaria 24/2015 [decreto] art. 10 n.º 4, 5, 9 (vigor 2018-05-22). Forage area counts if the
stocking in the retention period is >= 0,2 CN/ha (0,1 under recognised severe/extreme drought), or if the
shortfall is due to force majeure g), h) or i) of art. 14 n.º 2. CN and ha in thousandths. -/
def forageCounts (cn ha : Nat) (drought : Bool) (fm : Option ForceMajeure) : Bool :=
  (if drought then decide (ha ≤ 10 * cn) else decide (ha ≤ 5 * cn)) ||
  (fm == some .g || fm == some .h || fm == some .i)

/-- Source: Portaria 24/2015 [decreto] art. 10 n.º 6 (vigor 2018-05-22). Proportional rateio when applications
exceed the budget. -/
def rateio (budget total amount : Nat) : Nat :=
  if total ≤ budget then amount else amount * budget / total

theorem fallow_cap (f t : Nat) : countedFallow f t ≤ 3 * t ∧ countedFallow f t ≤ f := by
  unfold countedFallow; omega

theorem drought_relaxes (cn ha : Nat) (fm : Option ForceMajeure) (h : forageCounts cn ha false fm = true) :
    forageCounts cn ha true fm = true := by
  unfold forageCounts at *
  simp only [Bool.false_eq_true, if_false, ite_true, Bool.or_eq_true, decide_eq_true_eq] at *
  rcases h with h | h
  · left; omega
  · right; exact h

theorem div_add_div_le' (x y z : Nat) : x / z + y / z ≤ (x + y) / z := by
  rcases Nat.eq_zero_or_pos z with rfl | hz
  · simp
  · apply (Nat.le_div_iff_mul_le hz).2
    rw [Nat.add_mul]
    exact Nat.add_le_add (Nat.div_mul_le_self x z) (Nat.div_mul_le_self y z)

theorem sum_div_le (b T : Nat) (l : List Nat) : (l.map (fun a => a * b / T)).sum ≤ l.sum * b / T := by
  induction l with
  | nil => simp
  | cons a l ih =>
    simp only [List.map_cons, List.sum_cons]
    calc a * b / T + (l.map (fun a => a * b / T)).sum ≤ a * b / T + l.sum * b / T := Nat.add_le_add_left ih _
      _ ≤ (a * b + l.sum * b) / T := div_add_div_le' _ _ _
      _ = (a + l.sum) * b / T := by rw [Nat.add_mul]

/-- The rateio never pays out more than the budget. -/
theorem rateio_within_budget (budget : Nat) (l : List Nat) (h : budget < l.sum) :
    (l.map (rateio budget l.sum)).sum ≤ budget := by
  have : l.map (rateio budget l.sum) = l.map (fun a => a * budget / l.sum) := by
    apply List.map_congr_left; intro a _; simp [rateio, Nat.not_le.2 h]
  rw [this]
  have hp : 0 < l.sum := by omega
  calc _ ≤ l.sum * budget / l.sum := sum_div_le _ _ _
    _ = budget := by rw [Nat.mul_comm]; exact Nat.mul_div_cancel _ hp

/-- Source: Portaria 24/2015 [decreto] art. 14 n.º 1, 2 (vigor 1900-01-01). Commitments end without refund on
land consolidation or on force majeure; for b) and c) the incapacity must exceed three months (Bool input). -/
def extinguishedWithoutRefund (consolidation : Bool) (fm : Option ForceMajeure) (incapacityOver3Months : Bool) :
    Bool :=
  consolidation ||
  match fm with
  | some .b | some .c => incapacityOver3Months
  | some _ => true
  | none => false

/-- Source: Portaria 24/2015 [decreto] art. 14 n.º 3, 4 (vigor 1900-01-01). Force majeure must be communicated in
writing within 15 working days (later if justified and accepted by IFAP); full payment is kept if the payment
request was filed. -/
def forceMajeureRecognised (writtenWorkingDays : Nat) (justifiedAndAccepted : Bool) : Bool :=
  decide (writtenWorkingDays ≤ 15) || justifiedAndAccepted

def fullPaymentKept (extinguished recognised paymentRequested : Bool) : Bool :=
  extinguished && recognised && paymentRequested

/-! ## Portaria 187/2015 — theatre school admissions -/

/-- Round half-up `n / d`. -/
def roundHalfUp (n d : Nat) : Nat := (2 * n + d) / (2 * d)

/-- Source: Portaria 187/2015 [anexo] art. 4 n.º 2 (vigor 2023-04-18). CFS = Pdr x 0,65 + At x 0,05 + E x 0,30,
rounded half-up to units; inputs in tenths of the 0–20 scale. -/
def cfs (pdr at_ e : Nat) : Nat := roundHalfUp (65 * pdr + 5 * at_ + 30 * e) 1000

theorem cfs_le_20 (p a e : Nat) (hp : p ≤ 200) (ha : a ≤ 200) (he : e ≤ 200) : cfs p a e ≤ 20 := by
  unfold cfs roundHalfUp; omega

theorem cfs_monotone (p p' a e : Nat) (h : p ≤ p') : cfs p a e ≤ cfs p' a e := by
  unfold cfs roundHalfUp; exact Nat.div_le_div_right (by omega)

/-- Entrance exams listed in art. 7 n.º 1 b). -/
inductive Exam | portugues | ingles | histCulturaArtes | geometriaDescritiva | matematica | literatura | other
  deriving DecidableEq, Repr

/-- Source: Portaria 187/2015 [anexo] art. 7 n.º 1 (vigor 2023-04-18). Secondary diploma and one listed entrance
exam with at least 95 (0–200 scale); the art. 20.º-A substitution of n.º 2 is an input. -/
def mayApply (secondary : Bool) (exams : List (Exam × Nat)) (substitution : Bool) : Bool :=
  secondary && (substitution || exams.any (fun x => x.1 != .other && decide (95 ≤ x.2)))

/-- Source: Portaria 187/2015 [anexo] art. 15 n.º 5 (vigor 2023-04-18). Ha = ES x 0,65 + EN x 0,35, half-up to
tenths; inputs and output in tenths. -/
def haGeneral (es en : Nat) : Nat := roundHalfUp (65 * es + 35 * en) 100

/-- Source: Portaria 187/2015 [anexo] art. 15 n.º 2, 3 (vigor 2023-04-18). Nc = CFS x 0,9 + Ha x 0,1, rounded
to hundredths (half-up assumed); CFS in units, Ha in hundredths, Nc in hundredths. -/
def nc (cfsUnits haHundredths : Nat) : Nat := roundHalfUp (900 * cfsUnits + haHundredths) 10

/-- Source: Portaria 187/2015 [anexo] art. 15 n.º 4 (vigor 2023-04-18). Excluded below 10 or with tests
missing. -/
def excluded (ncHundredths : Nat) (allTestsDone : Bool) : Bool := decide (ncHundredths < 1000) || !allTestsDone

/-- With Ha in tenths (n.º 5) the rounding of n.º 3 is exact. -/
theorem nc_exact_for_tenths (c haTenths : Nat) : nc c (10 * haTenths) = 90 * c + haTenths := by
  unfold nc roundHalfUp; omega

theorem nc_monotone (c c' h : Nat) (hc : c ≤ c') : nc c h ≤ nc c' h := by
  unfold nc roundHalfUp; exact Nat.div_le_div_right (by omega)

/-- Source: Portaria 187/2015 [anexo] art. 22 n.º 3, 4 (vigor 2023-04-18). Unplaced candidates are convoked within
2 working days after the enrolment period; they have 2 non-extendable working days from receipt. -/
def convocationInTime (workingDaysAfterPeriod : Nat) : Bool := decide (workingDaysAfterPeriod ≤ 2)

def lateEnrolmentInTime (workingDaysAfterReceipt : Nat) : Bool := decide (workingDaysAfterReceipt ≤ 2)

/-- Source: Portaria 187/2015 [anexo] art. 22 n.º 2 (vigor 2023-04-18). The right to enrol lapses if not exercised
in the period, and only for the academic year of the placement. -/
def mayEnrol (placementYear year : Nat) (withinPeriod : Bool) : Bool := decide (placementYear = year) && withinPeriod

/-! ## Portaria 108-A/2015 — natural gas tariff stability -/

/-- Last day of the month (reading of "dia 30" for February). -/
def erseDeadlineDay (y m : Nat) : Nat := min 30 (Date.daysInMonth y m)

/-- Who fixed gamma. -/
inductive GammaSource | government | erse | zero | correction
  deriving DecidableEq, Repr

/-- Source: Portaria 108-A/2015 [corpo] art. 2-A n.º 1–4 (vigor 1900-01-01). Fallback chain for gamma: the
Government despacho by day 15 of the last month; else ERSE by day 30 (its value must keep the formula non-negative);
else zero; if then the formula is negative, gamma = Curg_p - Te'_{i,p-1}. `formula g` is the art. 2 n.º 1 result. -/
def gamma (y m : Nat) (gov : Option (Nat × Int)) (erse : Option (Nat × Int)) (curgMinusTe : Int)
    (formula : Int → Int) : Option (GammaSource × Int) :=
  match gov with
  | some (day, v) =>
    if day ≤ 15 then some (.government, v) else fallback
  | none => fallback
where
  fallback : Option (GammaSource × Int) :=
    match erse with
    | some (day, v) =>
      if day ≤ erseDeadlineDay y m then
        (if 0 ≤ formula v then some (.erse, v) else none)   -- n.º 2: an ERSE value with a negative result is unlawful
      else dflt
    | none => dflt
  dflt : Option (GammaSource × Int) :=
    if 0 ≤ formula 0 then some (.zero, 0) else some (.correction, curgMinusTe)

/-- Source: Portaria 108-A/2015 [corpo] art. 2-A n.º 5 (vigor 1900-01-01). When the Government fails, the period
lasts 2 months (unless adjusted to the yearly tariff changes). -/
def periodMonths (govFailed : Bool) (adjusted : Option Nat) (normal : Nat) : Nat :=
  if govFailed then adjusted.getD 2 else normal

theorem feb_has_no_day_30 (y : Nat) : Date.valid ⟨y, 2, 30⟩ = false := by
  simp [Date.valid, Date.daysInMonth]; split <;> omega

/-- A timely Government despacho excludes every fallback. -/
theorem government_first (y m d : Nat) (v : Int) (e : Option (Nat × Int)) (c : Int) (f : Int → Int)
    (h : d ≤ 15) : gamma y m (some (d, v)) e c f = some (.government, v) := by
  simp [gamma, h]

/-- Customer class of art. 3. -/
inductive GasClass | upTo10000 | above10000
  deriving DecidableEq, Repr

/-- Source: Portaria 108-A/2015 [corpo] art. 3 n.º 1, 2 (vigor 1900-01-01). The 10 000 m3 split and the rule:
no new transitional tariffs for regulated customers of the class if the formula yields no variation. -/
def gasClass (annualM3 : Nat) : GasClass := if annualM3 ≤ 10000 then .upTo10000 else .above10000

def newTariffsPublished (variation inRegulatedSupply : Bool) : Bool := !inRegulatedSupply || variation

/-- Source: Portaria 108-A/2015 [corpo] art. 4 n.º 1, 3 (vigor 1900-01-01). Periods p = 1 (May–June 2015) and
p = 2 (July–September 2015). -/
def transitionalPeriod : Nat → Option (Date × Date)
  | 1 => some (⟨2015, 5, 1⟩, ⟨2015, 6, 30⟩)
  | 2 => some (⟨2015, 7, 1⟩, ⟨2015, 9, 30⟩)
  | _ => none

/-- Source: Portaria 108-A/2015 [corpo] art. 4 n.º 2, 4 (vigor 1900-01-01). Values (cent/MWh) of alíneas a)–c) of
the parameter shown as an image in the DB, for p = 1 and p = 2. -/
def transitionalValue : Nat → Nat → Option Int
  | 1, 1 => some (-493) | 1, 2 => some (-476) | 1, 3 => some (-338)
  | 2, 1 => some (-108) | 2, 2 => some (-131) | 2, 3 => some (-99)
  | _, _ => none

theorem periods_contiguous :
    (transitionalPeriod 1).map (fun p => p.2.addDays 1) = (transitionalPeriod 2).map (·.1) := by decide

/-! ## Portaria 68/2018 — 2018 collector coins -/

/-- The coins of art. 1 a)–h). -/
inductive Coin | barroco | espigueiros | rosaMota | aguia | trevo | soutoMoura | fifa | armisticio
  deriving DecidableEq, Repr

def Coin.all : List Coin := [.barroco, .espigueiros, .rosaMota, .aguia, .trevo, .soutoMoura, .fifa, .armisticio]

/-- Source: Portaria 68/2018 [corpo] art. 2 n.º 2–4 (vigor 2018-10-17). Face values: 5 € (a, d, e, h),
2,50 € (b, g), 7,50 € (c, f). -/
def faceValue : Coin → Cents
  | .barroco | .aguia | .trevo | .armisticio => 500
  | .espigueiros | .fifa => 250
  | .rosaMota | .soutoMoura => 750

/-- Source: Portaria 68/2018 [corpo] art. 4 (vigor 1900-01-01). Issue limit and maximum proof coins
(silver, gold). -/
def issueLimit : Coin → Cents
  | .barroco => 35000000 | .espigueiros => 16250000 | .rosaMota => 78750000 | .aguia => 31250000
  | .trevo => 31250000 | .soutoMoura => 46875000 | .fifa => 30000000 | .armisticio => 31250000

def proofCap : Coin → Nat × Nat
  | .barroco => (7500, 2500) | .espigueiros => (2500, 2500) | .rosaMota => (2500, 2500)
  | .aguia => (2500, 0) | .trevo => (2500, 0) | .soutoMoura => (2500, 0)
  | .fifa => (15000, 5000) | .armisticio => (2500, 0)

/-- A minting plan respects art. 4: face value of all coins within the limit, proofs within the caps. -/
def mintingLawful (c : Coin) (normal silverProof goldProof : Nat) : Bool :=
  decide ((normal + silverProof + goldProof) * faceValue c ≤ issueLimit c) &&
  decide (silverProof ≤ (proofCap c).1) && decide (goldProof ≤ (proofCap c).2)

theorem limits_whole_coins : Coin.all.all (fun c => issueLimit c % faceValue c == 0) = true := by decide

theorem proof_within_limit :
    Coin.all.all (fun c => decide (((proofCap c).1 + (proofCap c).2) * faceValue c ≤ issueLimit c)) = true := by
  decide

inductive Finish | normal | silverProof | goldProof
  deriving DecidableEq, Repr

/-- Technical specification: fineness (hundredths of %, minimum or nominal), fineness tolerance, mass (cg),
mass tolerance (hundredths of % or, for `toleranceCg`, centigrams), diameter (mm). -/
structure Spec where
  fineness : Nat
  finenessTol : Nat
  massCg : Nat
  massTolPct : Nat
  massTolCg : Nat
  diameter : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 68/2018 [corpo] art. 3 (vigor 1900-01-01). Specifications by face value and finish
(cupronickel fineness is the nickel content); the gold FIFA coin has its own row (n.º 2 d)). -/
def spec (c : Coin) : Finish → Spec
  | f =>
    match faceValue c, f with
    | 500, .normal => ⟨2500, 150, 1400, 300, 0, 30⟩
    | 500, .silverProof => ⟨9250, 100, 1400, 150, 0, 30⟩
    | 500, .goldProof => ⟨9990, 0, 1555, 200, 0, 30⟩
    | 250, .normal => ⟨2500, 150, 1000, 300, 0, 28⟩
    | 250, .silverProof => ⟨9250, 100, 1200, 150, 0, 28⟩
    | 250, .goldProof => if c = .fifa then ⟨9166, 50, 848, 100, 0, 22⟩ else ⟨9990, 0, 1555, 100, 0, 28⟩
    | _, .normal => ⟨5000, 100, 1350, 300, 0, 33⟩
    | _, .silverProof => ⟨9250, 0, 1350, 0, 15, 33⟩
    | _, .goldProof => ⟨9990, 0, 2333, 100, 0, 33⟩

/-- Mass within tolerance (mass in cg). -/
def massOk (s : Spec) (m : Nat) : Bool :=
  let tol10k := s.massCg * s.massTolPct + 10000 * s.massTolCg
  decide (s.massCg * 10000 ≤ m * 10000 + tol10k) && decide (m * 10000 ≤ s.massCg * 10000 + tol10k)

theorem diameter_by_face_except_fifa_gold :
    Coin.all.all (fun c => Coin.all.all (fun c' =>
      [Finish.normal, .silverProof, .goldProof].all (fun f =>
        !(faceValue c == faceValue c') || (c == .fifa && f == .goldProof) || (c' == .fifa && f == .goldProof) ||
        (spec c f).diameter == (spec c' f).diameter))) = true := by decide

theorem fifa_gold_differs : (spec .fifa .goldProof).diameter ≠ (spec .espigueiros .goldProof).diameter := by decide

end Law.Acts.Varios.P1945
