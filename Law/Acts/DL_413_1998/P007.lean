import Law.Common

/-!
# DL 413/1998 (RCPITA, Regime Complementar do Procedimento de Inspeção Tributária e Aduaneira) — batch 007:
anexo arts. 12, 20, 29, 36, 42, 49, 56, 58-A, 59, 60, 62, 63-A, 64

## Articles formalized
* art. 12 n.º 3/4: who can get an advance qualification of operations with fiscal contingency (large taxpayers,
  uncertainty, alíneas a) to c)) and the 90-day minimum lead time before the filing deadline.
* art. 20: the specific incompatibilities a) to f) of inspection staff and the 3-working-day duty to report them.
* art. 29 n.º 3/4: prospective requests (proportionality, registered letter with AR, deadline of at least 10 days).
* art. 36: start window (n.º 1), the 6-month duration, at most two 3-month extensions on grounds a), b), d), e),
  the timing of the extension (n.º 4), the suspensions of n.º 5 and the end of the suspension of n.º 5 e), and the
  effect of the lapse (n.º 7: ends external acts, keeps the right to assess).
* art. 42: notification at the moment for acts under arts. 28 to 30; otherwise a 2-to-30-day period.
* art. 49 n.º 1: prior notice of an external inspection at least 5 days before it starts.
* art. 56 n.º 2, 4-6: removal of books for copying (only if copying on site is impractical, at most 3 working days,
  receipt), and who signs the inventory record (taxpayer, else two witnesses, else a note of the fact).
* art. 58-A: the regularisation timetable (10-day proposal, 10-day choice, meeting within 10 days, 15-day
  compliance), withdrawal by non-attendance, and the preclusion of n.º 8.
* art. 59 n.º 1: the 5-day communication of an opposition based on LGT art. 63 n.º 4.
* art. 60 n.º 1/2: when a prior hearing is due and the admissible hearing period (15-25 days, 30 days for the GAAR).
* art. 62 n.º 2: report notified within 10 days of the nota de diligência; conclusion on the notification date.
* art. 63-A: the 90-day report deadline for the contingency-information procedure, the ban on corrections based on it,
  and when the taxpayer's liability is limited.
* art. 64: request for sanction of the report (30 days), tacit approval after 6 months, three-year binding effect
  and its exceptions.

## Modelling choices and readings
* Periods in "dias" are counted on a day index (a `Nat`, e.g. `Date.toDays`): `d + k` is `k` calendar days after `d`.
  "Dias úteis" are a count of working days supplied as an input. "Meses" use `addMonths` (calendar months, day
  clamped). A period "no prazo de k dias após X" is met by an act on day `x + k` or earlier.
* Judgments ("especial complexidade", "ocultação dolosa", "necessidade e proporcionalidade", "inconveniência ou
  impossibilidade", "contingência fiscal decorrente de incerteza", fraud found later) are Bool inputs.
* art. 36 n.º 3 e) / n.º 5 e): the DB consolidated text carries the regularisation clause twice: as n.º 3 e), with
  the wording that DL 49/2025 art. 11 gave to n.º 5 e) (read in the DB: "5 - ... e) Seja requerida a regularização
  ... n.º 3 do artigo 58.º-A ... n.º 6 do artigo 58.º-A"), and as n.º 5 e) with the older wording (reunião / n.º 4
  of art. 58-A, which after the same amendment holds no period). This is a consolidation artefact, so not a finding:
  `suspensionEndRegularisation` follows the amended wording; n.º 3 e) is also kept as an extension ground, as the
  DB lists it, via a separate Bool. Read literally, the stale n.º 5 e) reference to "n.º 4" names no period.
* art. 36 extensions: each extension adds 3 months; `maxDurationMonths_le_12`: without suspensions the procedure
  lasts at most 12 months from the notification of its start.
* art. 42 n.º 3 + art. 29 n.º 4: "sem prejuízo ... de outros prazos estabelecidos na lei" can mean the 2-30 window
  still caps the art. 29 period (window 10-30) or that art. 29 n.º 4 replaces it (at least 10, no ceiling);
  `art29_period_readings_differ`. A note: the law does not settle it, but neither reading removes a rule.
* art. 20 n.º 1 a): "em linha recta ou colateral até ao 3.º grau" is read with the degree cap applying to the
  collateral line only (`coveredPerson`); the other reading caps both (`coveredPersonCapBoth`).
  `art20a_readings_differ` shows where they differ.
* art. 20 n.º 1 d): "nos cinco anos anteriores ao do início" is read as the five calendar years before the year of
  the start (years Y-5 .. Y-1). See finding below.
* art. 12 n.º 4 + art. 63-A n.º 2: `contingency_report_before_filing_deadline`: a timely request (90 days before the
  filing deadline) and a timely report (90 days from the request) mean the report arrives by the filing deadline.
* art. 58-A: `regularisation_max_span`: from the request, the compliance deadline is at most 35 days later on the
  acceptance path and 45 days on the meeting path, if the administration and the entity use their full periods.
* art. 62 n.º 2 vs art. 36 n.º 2: the report may follow the nota by 10 days, but the 6-month limit still binds; the
  consequence of exceeding it is only n.º 7 (end of external acts). A note, not a conflict.
* art. 64 n.º 4: "nos três anos seguintes ao da data da notificação" is read as the three calendar years after the
  year of notification. For a tacit approval (n.º 3) there is no notification of a decision; the notification of the
  report is used as the start (input `notifiedOn`). A note: the text leaves the start for tacit approval implicit.
* art. 60 n.º 2: the GAAR period (30) lies outside the ordinary 15-25 window (`art60_gaar_outside_window`).

## Findings
* Art. 20 n.º 1 d) (`art20d_same_year_not_counted_by_calendar_years`): depends on the reading of
  «nos cinco anos anteriores ao do início da acção de inspecção». If «ao do início» is the year of
  the start, services rendered in that same year, before the inspection begins, do not trigger the
  specific incompatibility. If the five years are counted back from the start of the inspection,
  they do, and there is no gap. The general rules cover much of the case, but do not repeat that
  incompatibility: DL 132/2019 art. 18 n.º 1 b) and c) bars the AT staff from «consultadoria» in
  the matters of the AT and from the «atividade de Contabilista Certificado», and CPA art. 73
  n.º 1 (DL 4/2015) has the agent ask to be excused when «se possa com razoabilidade duvidar
  seriamente da imparcialidade da sua conduta».

## Left out
Art. 12 n.º 1/2 (classification of procedures, permanent monitoring by general criteria); art. 29
n.º 1/2 (lists of powers and documents: no decidable condition beyond membership); art. 49 n.º 2-5
(content of the letter, territorial competence, CPPT reference not read); art. 56 n.º 1, 3, 7;
art. 58-A n.º 5, 9 (content of documents); art. 59 n.º 2; art. 60 n.º 3; art. 62 n.º 1, 3-6
(content of the report); art. 63-A n.º 1.
-/

namespace Law.Acts.DL_413_1998.P007

open Law

/-- Add `k` calendar months, clamping the day to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- An act on day `act` meets a period of `k` days that runs from day `start`. -/
def withinDays (start act : Nat) (k : Nat) : Bool := decide (start ≤ act ∧ act ≤ start + k)

/-! ## Art. 12 n.º 3/4 — advance qualification of operations with fiscal contingency -/

/-- The kind of operation listed in art. 12 n.º 3. -/
structure ContingentOperation where
  antiAbuseRuleMayApply : Bool   -- a)
  involvesNonResident : Bool     -- b)
  needsFactAssessment : Bool     -- c)
  uncertainQualification : Bool  -- "contingência fiscal, decorrente de incerteza quanto ao seu enquadramento"

/-- Source: DL 413/1998 [anexo] art. 12 n.º 3 (vigor 1900-01-01). An operation qualifies for advance qualification if the taxpayer is a large taxpayer, the operation carries a contingency from uncertain classification, and it falls under a), b) or c). -/
def qualifiesForAdvanceQualification (largeTaxpayer : Bool) (op : ContingentOperation) : Bool :=
  largeTaxpayer && op.uncertainQualification &&
    (op.antiAbuseRuleMayApply || op.involvesNonResident || op.needsFactAssessment)

/-- Source: DL 413/1998 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Minimum lead time (days) of the request before the end of the period for the filing obligations. -/
def advanceRequestLeadDays : Nat := 90

/-- Source: DL 413/1998 [anexo] art. 12 n.º 4 (vigor 1900-01-01). The request is on time if filed at least 90 days before the end of the filing period. -/
def advanceRequestTimely (request filingDeadline : Nat) : Bool :=
  decide (request + advanceRequestLeadDays ≤ filingDeadline)

/-! ## Art. 63-A — report on operations with fiscal contingency -/

/-- Source: DL 413/1998 [anexo] art. 63-A n.º 2 (vigor 2021-02-27). The report must be notified within 90 days from the entry of the request. -/
def contingencyReportTimely (requestEntry reportNotified : Nat) : Bool := withinDays requestEntry reportNotified 90

/-- Source: DL 413/1998 [anexo] art. 63-A n.º 3 (vigor 2021-02-27). No correction of taxable matter, assessment or penalty may be based on the report. -/
def correctionMayRestOnContingencyReport : Bool := false

/-- Source: DL 413/1998 [anexo] art. 63-A n.º 4 (vigor 2021-02-27). Liability is limited as for binding information if the 90-day deadline was missed for reasons not attributable to the taxpayer, or if the taxpayer acted in conformity with the notified qualification. -/
def liabilityLimitedAsBindingInfo (deadlineMissed missAttributableToTaxpayer actedInConformity : Bool) : Bool :=
  (deadlineMissed && !missAttributableToTaxpayer) || actedInConformity

/-- A timely request (art. 12 n.º 4) and a timely report (art. 63-A n.º 2) put the report on or before the filing deadline. -/
theorem contingency_report_before_filing_deadline (req report deadline : Nat)
    (h1 : advanceRequestTimely req deadline = true) (h2 : contingencyReportTimely req report = true) :
    report ≤ deadline := by
  simp only [advanceRequestTimely, contingencyReportTimely, withinDays, advanceRequestLeadDays,
    decide_eq_true_eq] at h1 h2
  omega

/-- The two 90-day periods leave no margin: a report on the last day of art. 63-A can fall on the filing deadline. -/
theorem contingency_report_can_fall_on_deadline :
    advanceRequestTimely 0 90 = true ∧ contingencyReportTimely 0 90 = true := by decide

/-! ## Art. 20 — specific incompatibilities -/

/-- Kinship of the official with a person (art. 20 n.º 1 a)). -/
inductive Kin where
  | spouse
  | lineal (degree : Nat)       -- consanguinity or affinity in the direct line
  | collateral (degree : Nat)   -- consanguinity or affinity in the collateral line
  | commonHousehold             -- lives or lived "em economia comum"
  | none

/-- Source: DL 413/1998 [anexo] art. 20 n.º 1 a) (vigor 2014-10-01). Covered person, reading the 3rd-degree cap as applying to the collateral line only. -/
def coveredPerson (k : Kin) : Bool :=
  match k with
  | .spouse => true
  | .lineal d => decide (1 ≤ d)
  | .collateral d => decide (1 ≤ d ∧ d ≤ 3)
  | .commonHousehold => true
  | .none => false

/-- Source: DL 413/1998 [anexo] art. 20 n.º 1 a) (vigor 2014-10-01). Alternative reading: the 3rd-degree cap applies to both lines. -/
def coveredPersonCapBoth (k : Kin) : Bool :=
  match k with
  | .lineal d => decide (1 ≤ d ∧ d ≤ 3)
  | k => coveredPerson k

/-- The two readings differ exactly for direct-line relatives beyond the 3rd degree. -/
theorem art20a_readings_differ :
    coveredPerson (.lineal 4) = true ∧ coveredPersonCapBoth (.lineal 4) = false ∧
    ∀ d, d ≤ 3 → coveredPerson (.lineal d) = coveredPersonCapBoth (.lineal d) := by
  refine ⟨by decide, by decide, ?_⟩
  intro d hd
  simp only [coveredPerson, coveredPersonCapBoth]
  by_cases h : 1 ≤ d <;> simp [h] <;> omega

/-- Facts about the official and the inspected entity relevant to art. 20 n.º 1. -/
structure ConflictFacts where
  /-- a): the inspected person is linked to the official as `Kin`. -/
  inspectedKin : Kin
  /-- b): the inspected entity has a holding owned by, or a TOC/accountant/ROC/manager/director/administrator
  role held by, a person covered by a). -/
  entityLinkedToCoveredPerson : Bool
  /-- c): the inspected entity is a company in whose capital the official holds a stake. -/
  officialHoldsStake : Bool
  /-- d): calendar years in which the official rendered services to the entity. -/
  serviceYears : List Nat
  /-- Calendar year in which the inspection action starts. -/
  startYear : Nat
  /-- e): the entity brought a court action against the official before the start of the inspection. -/
  entitySuedOfficialBeforeStart : Bool
  /-- f): an information action on facts in a complaint/challenge/appeal against an act in which the official
  took part. -/
  infoOnContestedActWithOwnIntervention : Bool

/-- Source: DL 413/1998 [anexo] art. 20 n.º 1 d) (vigor 2014-10-01). Services rendered in one of the five calendar years before the year in which the inspection starts. -/
def servicesInPriorFiveYears (serviceYears : List Nat) (startYear : Nat) : Bool :=
  serviceYears.any fun y => decide (startYear ≤ y + 5 ∧ y < startYear)

/-- Source: DL 413/1998 [anexo] art. 20 n.º 1 (vigor 2014-10-01). The official is barred from performing or taking part in the procedure if any of a) to f) holds. -/
def specificIncompatibility (f : ConflictFacts) : Bool :=
  coveredPerson f.inspectedKin || f.entityLinkedToCoveredPerson || f.officialHoldsStake ||
    servicesInPriorFiveYears f.serviceYears f.startYear || f.entitySuedOfficialBeforeStart ||
    f.infoOnContestedActWithOwnIntervention

/-- Source: DL 413/1998 [anexo] art. 20 n.º 2 (vigor 2014-10-01). The impediment must be reported to the superior within three working days after appointment to the procedure. -/
def impedimentReportedInTime (workingDaysAfterAppointment : Nat) : Bool := decide (workingDaysAfterAppointment ≤ 3)

/-- With the five years counted as calendar years before that of the start, services rendered in
the year of the start fall outside alínea d), while those of the year before count. If they are
counted back from the start of the inspection, both count. -/
theorem art20d_same_year_not_counted_by_calendar_years (Y : Nat) :
    servicesInPriorFiveYears [Y] Y = false ∧ servicesInPriorFiveYears [Y - 1] Y = (decide (1 ≤ Y)) := by
  simp only [servicesInPriorFiveYears, List.any_cons, List.any_nil, Bool.or_false]
  constructor
  · simp
  · by_cases h : 1 ≤ Y <;> simp [h] <;> omega

/-! ## Art. 29 n.º 3/4 and art. 42 — requests and notification periods -/

/-- Source: DL 413/1998 [anexo] art. 29 n.º 3 (vigor 2026-06-08). Questionnaires and requests for documents may be sent when needed and proportionate. -/
def prospectiveRequestAllowed (necessary proportionate : Bool) : Bool := necessary && proportionate

/-- Source: DL 413/1998 [anexo] art. 29 n.º 4 (vigor 2026-06-08). The request is made by registered letter with acknowledgement of receipt and fixes a period of at least 10 days. -/
def prospectiveRequestValid (registeredWithAR : Bool) (periodDays : Nat) : Bool :=
  registeredWithAR && decide (10 ≤ periodDays)

/-- Source: DL 413/1998 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Acts under arts. 28, 29 and 30 may be notified when performed. -/
def mayNotifyAtMoment (underArts28to30 : Bool) : Bool := underArts28to30

/-- Source: DL 413/1998 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Outside n.º 2, or when the act cannot be performed when notified, a period of 2 to 30 days must be fixed for delivery or regularisation. -/
def generalPeriodValid (periodDays : Nat) : Bool := decide (2 ≤ periodDays ∧ periodDays ≤ 30)

/-- Source: DL 413/1998 [anexo] art. 42 n.º 3 (vigor 1900-01-01). A period must be fixed unless the act is under arts. 28-30 and performed at the moment of notification. -/
def periodRequired (underArts28to30 performedAtNotification : Bool) : Bool :=
  !(mayNotifyAtMoment underArts28to30 && performedAtNotification)

/-- Cumulative reading of art. 29 n.º 4 with art. 42 n.º 3: the period must be 10 to 30 days. -/
def art29PeriodCumulative (p : Nat) : Bool := prospectiveRequestValid true p && generalPeriodValid p

/-- With "sem prejuízo de outros prazos", art. 29 n.º 4 alone (at least 10 days) or both rules: they differ above 30. -/
theorem art29_period_readings_differ :
    prospectiveRequestValid true 31 = true ∧ art29PeriodCumulative 31 = false ∧
    ∀ p, 10 ≤ p → p ≤ 30 → art29PeriodCumulative p = prospectiveRequestValid true p := by
  refine ⟨by decide, by decide, ?_⟩
  intro p h1 h2
  simp [art29PeriodCumulative, prospectiveRequestValid, generalPeriodValid]
  omega

/-! ## Art. 36 — start, duration, extension and suspension -/

/-- Grounds for extension, art. 36 n.º 3 (c) is revoked). -/
structure ExtensionGrounds where
  specialComplexity : Bool          -- a)
  wilfulConcealment : Bool          -- b)
  newFactsAtHearing : Bool          -- d)
  regularisationRequested : Bool    -- e) as listed in n.º 3 by the DB text (see header)

/-- Source: DL 413/1998 [anexo] art. 36 n.º 3 (vigor 2025-07-01). Some ground for extension exists. -/
def extensionGroundExists (g : ExtensionGrounds) : Bool :=
  g.specialComplexity || g.wilfulConcealment || g.newFactsAtHearing || g.regularisationRequested

/-- Source: DL 413/1998 [anexo] art. 36 n.º 1 (vigor 2025-07-01). The procedure may start until the end of the limitation period for assessment (or for the sanction procedure). -/
def mayStart (start limitationEnd : Date) : Bool := decide (start ≤ limitationEnd)

/-- An extension, as decided. -/
structure Extension where
  /-- The day it was decided. -/
  decidedOn : Date
  /-- It was decided before the nota de diligência was issued. -/
  beforeNota : Bool
  /-- It was notified with the expected end date. -/
  notifiedWithEndDate : Bool

/-- Source: DL 413/1998 [anexo] art. 36 n.º 2/3 (vigor 2025-07-01). Duration in months: six, plus three per extension. -/
def durationMonths (extensions : Nat) : Nat := 6 + 3 * extensions

/-- Source: DL 413/1998 [anexo] art. 36 n.º 3/4 (vigor 2025-07-01). An extension is valid if a ground exists, it is at most the second, and it was decided before the current term and before the nota de diligência, and notified with the expected end date. -/
def extensionValid (g : ExtensionGrounds) (startNotified : Date) (prior : Nat) (e : Extension) : Bool :=
  extensionGroundExists g && decide (prior < 2) &&
    decide (e.decidedOn ≤ addMonths startNotified (durationMonths prior)) && e.beforeNota && e.notifiedWithEndDate

/-- Source: DL 413/1998 [anexo] art. 36 n.º 2/3/5 (vigor 2025-07-01). End of the period: months from the notification of the start (at most two extensions counted), then the suspended days added. -/
def procedureDeadline (startNotified : Date) (extensions suspendedDays : Nat) : Date :=
  (addMonths startNotified (durationMonths (min extensions 2))).addDays suspendedDays

/-- Without suspensions the procedure lasts at most twelve months. -/
theorem maxDurationMonths_le_12 (n : Nat) : durationMonths (min n 2) ≤ 12 := by
  simp [durationMonths]; omega

/-- Grounds for suspension, art. 36 n.º 5. -/
inductive SuspensionGround where
  | bankSecrecyAppeal       -- a): until the court decision becomes final
  | judicialAuthorisation   -- b): until the court decision becomes final
  | criminalInquiry         -- c): until filing or final judgment
  | mutualAssistance        -- d): 12 months
  | regularisation          -- e): see `suspensionEndRegularisation`

/-- Source: DL 413/1998 [anexo] art. 36 n.º 5 d) (vigor 2025-07-01). Suspension for international mutual assistance lasts 12 months. -/
def mutualAssistanceSuspensionEnd (from_ : Date) : Date := addMonths from_ 12

/-- Source: DL 413/1998 [anexo] art. 36 n.º 5 e) (vigor 2025-07-01). End of the suspension for a regularisation request, in the wording given by DL 49/2025 art. 11 (held in the DB at n.º 3 e)): until the end of the meeting window of art. 58-A n.º 3 or the meeting if earlier; when a regularisation document is signed or accepted, until the end of the 15-day compliance period of art. 58-A n.º 6. -/
def suspensionEndRegularisation (meetingRequested : Option Nat) (meetingDay : Option Nat)
    (documentSignedOrAcceptedOn : Option Nat) : Option Nat :=
  match documentSignedOrAcceptedOn with
  | some d => some (d + complianceDays)
  | none =>
    match meetingRequested, meetingDay with
    | some r, some m => some (min (r + meetingWindowDays) m)
    | some r, none => some (r + meetingWindowDays)
    | none, _ => none
where
  complianceDays : Nat := 15
  meetingWindowDays : Nat := 10

/-- Source: DL 413/1998 [anexo] art. 36 n.º 7 (vigor 2025-07-01). After the period lapses, external inspection acts end but the right to assess remains. -/
def externalActsAllowed (deadline asOf : Date) : Bool := decide (asOf ≤ deadline)

/-- Source: DL 413/1998 [anexo] art. 36 n.º 7 (vigor 2025-07-01). The lapse of the inspection period does not affect the right to assess. -/
def rightToAssessAffectedByLapse : Bool := false

/-! ## Art. 49 — prior notice -/

/-- Source: DL 413/1998 [anexo] art. 49 n.º 1 (vigor 2019-01-01). An external inspection must be notified at least five days before it starts. -/
def priorNoticeTimely (notified start : Nat) : Bool := decide (notified + 5 ≤ start)

/-! ## Art. 56 — copies and records -/

/-- Source: DL 413/1998 [anexo] art. 56 n.º 1/2 (vigor 2014-10-01). Books may be removed for copying only if copying on site is impractical or impossible, for at most three working days, with a receipt. -/
def removalLawful (onSiteImpractical : Bool) (workingDaysKept : Nat) (receiptGiven : Bool) : Bool :=
  onSiteImpractical && decide (workingDaysKept ≤ 3) && receiptGiven

/-- Who signs a record of inventory or count (art. 56 n.º 4-6). -/
inductive RecordSignature where
  | taxpayer
  | twoWitnesses
  | noteOfImpossibility   -- the fact is recorded and a copy is delivered to the taxpayer
  deriving DecidableEq, Repr

/-- Source: DL 413/1998 [anexo] art. 56 n.º 4-6 (vigor 2014-10-01). The taxpayer or representative signs; if they refuse, two witnesses; if witnesses cannot be obtained, the fact is recorded and a copy delivered. -/
def recordSignature (taxpayerRefuses witnessesAvailable : Bool) : RecordSignature :=
  if !taxpayerRefuses then .taxpayer
  else if witnessesAvailable then .twoWitnesses
  else .noteOfImpossibility

/-! ## Art. 58-A — regularisation -/

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 1 (vigor 2025-07-01). The administration makes the proposal available within 10 days of the request. -/
def proposalTimely (request proposal : Nat) : Bool := withinDays request proposal 10

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 2 (vigor 2025-07-01). The entity has 10 days from the proposal to accept it or ask for a meeting. -/
def choiceTimely (proposal choice : Nat) : Bool := withinDays proposal choice 10

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 3 (vigor 2025-07-01). The meeting must take place within 10 days of the meeting request, and the entity's two proposed dates must lie in that window. -/
def meetingTimely (meetingRequest meeting : Nat) : Bool := withinDays meetingRequest meeting 10

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 4 (vigor 2025-07-01). Non-attendance by the entity or its legal representative counts as withdrawal of the meeting request. -/
def meetingRequestWithdrawn (entityAttended : Bool) : Bool := !entityAttended

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 6 (vigor 2025-07-01). Compliance deadline: 15 days after acceptance on the Portal or after the meeting. -/
def complianceDeadline (acceptanceOrMeeting : Nat) : Nat := acceptanceOrMeeting + 15

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 7 (vigor 2025-07-01). Non-compliance or partial compliance within the deadline is mentioned in the final report. -/
def mentionInReport (fullyCompliedOn : Option Nat) (acceptanceOrMeeting : Nat) : Bool :=
  match fullyCompliedOn with
  | some c => decide (complianceDeadline acceptanceOrMeeting < c)
  | none => true

/-- Source: DL 413/1998 [anexo] art. 58-A n.º 8 (vigor 2025-07-01). Signing or accepting the document precludes challenging the corrections it covers, provided the entity regularises within the n.º 6 deadline. -/
def challengePrecluded (signedOrAccepted : Bool) (acceptanceOrMeeting : Nat) (fullyCompliedOn : Option Nat) : Bool :=
  signedOrAccepted && !mentionInReport fullyCompliedOn acceptanceOrMeeting

/-- Late or partial compliance keeps the right to challenge. -/
theorem late_compliance_keeps_challenge (a c : Nat) (h : a + 15 < c) :
    challengePrecluded true a (some c) = false := by
  simp [challengePrecluded, mentionInReport, complianceDeadline, h]

/-- If both sides use their full periods, the compliance deadline is at most 35 days after the request on the
acceptance path, and 45 days on the meeting path. -/
theorem regularisation_max_span (r p ch m : Nat)
    (hp : proposalTimely r p = true) (hc : choiceTimely p ch = true) (hm : meetingTimely ch m = true) :
    complianceDeadline ch ≤ r + 35 ∧ complianceDeadline m ≤ r + 45 := by
  simp only [proposalTimely, choiceTimely, meetingTimely, withinDays, decide_eq_true_eq] at hp hc hm
  simp only [complianceDeadline]
  omega

/-! ## Art. 59 — opposition -/

/-- Source: DL 413/1998 [anexo] art. 59 n.º 1 (vigor 1900-01-01). On opposition based on LGT art. 63 n.º 4, the official reports it within five days to the head of service, proposing a request for a court order. -/
def oppositionReportedInTime (opposition report : Nat) : Bool := withinDays opposition report 5

/-! ## Art. 60 — prior hearing -/

/-- Source: DL 413/1998 [anexo] art. 60 n.º 1 (vigor 2021-02-27). A prior hearing on the draft conclusions is due when the inspection may lead to unfavourable acts. -/
def priorHearingDue (mayLeadToUnfavourableActs : Bool) : Bool := mayLeadToUnfavourableActs

/-- Source: DL 413/1998 [anexo] art. 60 n.º 2 (vigor 2021-02-27). The hearing period is 15 to 25 days, or 30 days when the general anti-abuse clause of LGT art. 38 n.º 2 is applied. -/
def hearingPeriodValid (appliesGAAR : Bool) (periodDays : Nat) : Bool :=
  if appliesGAAR then decide (periodDays = 30) else decide (15 ≤ periodDays ∧ periodDays ≤ 25)

/-- The GAAR period is outside, and above, the ordinary window: no period is valid in both cases. -/
theorem art60_gaar_outside_window (p : Nat) :
    ¬ (hearingPeriodValid true p = true ∧ hearingPeriodValid false p = true) := by
  simp [hearingPeriodValid]; omega

/-! ## Art. 62 — conclusion -/

/-- Source: DL 413/1998 [anexo] art. 62 n.º 2 (vigor 2025-07-01). The final report is notified within 10 days of the notification of the nota de diligência. -/
def reportTimely (notaNotified reportNotified : Nat) : Bool := withinDays notaNotified reportNotified 10

/-- Source: DL 413/1998 [anexo] art. 62 n.º 2 (vigor 2025-07-01). The procedure is concluded on the date the report is notified. -/
def conclusionDay (reportNotified : Nat) : Nat := reportNotified

/-! ## Art. 64 — binding effect of the report -/

/-- Which report is to be sanctioned (art. 64 n.º 1). -/
inductive SanctionObject where
  | inspectionConclusions     -- a)
  | contingencyQualification  -- b)
  deriving DecidableEq, Repr

/-- Source: DL 413/1998 [anexo] art. 64 n.º 2 (vigor 1900-01-01). The request is valid if filed within 30 days of the report's notification and, for a), identifies the matters to be sanctioned. -/
def sanctionRequestValid (obj : SanctionObject) (reportNotified request : Nat) (identifiesMatters : Bool) : Bool :=
  withinDays reportNotified request 30 && (obj != .inspectionConclusions || identifiesMatters)

/-- Source: DL 413/1998 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Tacit approval if no decision is notified within six months of the entry of the request. -/
def tacitlyApproved (entry asOf : Date) (decisionNotifiedOn : Option Date) : Bool :=
  let limit := addMonths entry 6
  decide (limit < asOf) && match decisionNotifiedOn with
    | none => true
    | some d => decide (limit < d)

/-- Source: DL 413/1998 [anexo] art. 64 n.º 4 (vigor 1900-01-01). Once approved, the administration may not depart from the report for the inspected entity in the three years following that of the notification, unless simulation, falsification, breach, concealment or destruction of relevant elements is found later. -/
def administrationBound (approved : Bool) (notifiedOn asOf : Date) (laterFraudFound : Bool) : Bool :=
  approved && decide (notifiedOn ≤ asOf) && decide (asOf.y ≤ notifiedOn.y + 3) && !laterFraudFound

/-- The binding effect does not extend into the fourth year after the year of notification. -/
theorem binding_ends_after_three_years (n a : Date) (h : n.y + 3 < a.y) (ap fr : Bool) :
    administrationBound ap n a fr = false := by
  simp [administrationBound]; intros; omega

end Law.Acts.DL_413_1998.P007
