import Law.Common
import Law.Prazos.Counting

/-!
# DL 148/2008 (medicamentos veterinários), part 2: inspections, manufacturing and export, parallel imports,
# wholesale and retail obligations, requisitions, prescriptions, special use, records, simplified registration
(arts. 41-A, 42, 45, 46, 47, 49, 50, 52, 60, 61, 63, 66, 69, 74, 78, 81, 82, 88)

## Articles formalized
41-A n.os 1-3, 7 (inspections and the 90-day certificate), 42 (suspension/revocation, 90-day cure window, notification),
45 (export: manufacturing licence, 10-day certificate, ban on withdrawn products), 46 (technical director: batch control
exemptions, 5-year records, 30-day notice of interruption), 47 (marketing: valid authorisation, 3-year lapse, premixes),
49 (parallel import: 60-day decision with interruption, 5-year validity, renewal 180 days before the end, tacit renewal),
50 (conditions: 15 and 5 working days' notice, 15-day objection, which products may be imported, common origin),
52 n.º 5 (retention of batch data), 60 n.os 1-3 (wholesale duties), 61 (90-day decision, suspension up to 60 days,
20-day notice, refusal grounds, 30/60-day alterations with tacit approval), 63 (suspension, revocation, lapse after 12 months),
66 (retail duties: records, annual stock check, technical director), 69 (requisition: content, copies, 30-day validity),
74 (products subject to prescription), 78 (special use cascade, minimum withdrawal intervals), 81 (standardised
prescription: when required, 10-day validity, one month's treatment, 5-day notice of loss), 82 (farm medicine record,
retention, 7-day notice of loss, possession), 88 (simplified registration of herbal products: conditions, application
content, 20/10-year use).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos e contados nos termos do disposto no artigo 279.º
  do Código Civil» (art. 122 n.º 4). The day of the trigger is not counted (CC art. 279 b)), and a
  period has elapsed when today is strictly after its last day.
* The periods for an act end on `actEnd`: an end on a Sunday or a holiday moves to the first
  working day (CC art. 279 e)), and a Saturday counts as one. The 15 days of art. 50 n.º 3 are two
  weeks (d)); counted to the letter, they end one day later. The calendar is the national one.
* `lastDay` is the nominal day, for what is not a period for an act: how long a requisition or a
  prescription is valid (arts. 69 n.º 4, 81 n.º 2 c)), up to and including the last day, and the
  notices in advance (arts. 49 n.º 11, 61 n.º 4). The 12 months to start the activity
  (art. 63 n.º 2 a)) are for an act and move (`movedEnd`); those of the suspension (b)) are a
  duration and do not.
* "Dias úteis" (art. 50 n.º 1 b)): Monday to Friday that are not in a caller-supplied holiday set;
  the notice is counted back, as the number of working days in `[notification, application)`.
* Facts left to judgment ("motivos para supor", "risco para a saúde", "reputada suficiente", "sofrimento inaceitável",
  "casos excepcionais, devidamente justificados") are Bool inputs.
* Art. 41-A n.º 7: the certificate is of the kind "conformidade com a monografia" when the inspection was requested by the
  Farmacopeia Europeia, otherwise "boas práticas de fabrico".
* Art. 42 n.º 1 lets the director-general revoke directly; n.º 2 only governs the route "suspension, cure window, then
  revocation" (window of at most 90 days).
* Art. 49 n.º 9: "válida durante cinco anos ou, caso o medicamento ... deva ser objecto de renovação, até à data da
  renovação deste" is read as: if the reference AIM is due for renewal, the authorisation ends on that renewal date,
  otherwise five years after the grant. The alternative "whichever is earlier" is also defined and the two are shown to
  differ (`parallelValidity_readings_differ`).
* Art. 49 n.º 13: "até ao termo do prazo previsto no n.º 11" is read as the end of the authorisation in force (the
  renewal request is made at least 180 days before it).
* Art. 52 n.º 5: retention runs until the later of (cessation of the authorisation + 2 years) and, per batch, (expiry of
  the batch + 2 years); "ou, pelo menos" is read as a floor for each batch. The weaker reading (only the first date) is
  also defined; they differ (`retention_readings_differ`).
* Art. 61 n.º 2: each request for information suspends the 90-day period for the number of days fixed (at most 60); the
  statute does not limit how many requests may be made.
* Art. 74: the DB text has a "2 -" fragment ("Sejam medicamentos ... espécies animais produtoras de géneros
  alimentícios") placed after the list a)-j) and without a verb. It is read as one more condition of the same list
  (food-producing target species), in the way the n.º 1 corpo uses "preencham uma das seguintes condições".
* Art. 78: "se não existir" in each step is a Bool saying that nothing at the earlier step is available.
* Art. 82 n.º 2 and art. 66 n.º 1 f), h), art. 69 n.os 2-3, art. 81 n.º 6: the statute gives no start for the five-year
  retention in some places; the caller supplies the trigger date.

## Findings
None.

## Left out
Art. 41-A n.os 4, 5, 6, 8 (competence, report, requests to third-country makers, communication to the Agency: no decidable
condition beyond those encoded); art. 42 n.º 3-4 (content of the decision); art. 45 n.os 4, 6, 7 (what DGV supplies);
art. 46 n.º 2 a), d)-f), n.º 3, 4 (duties of quality without a threshold); art. 47 n.º 2; art. 49 n.os 2-3 (contents of the
application are only modelled as a completeness flag), 4, 6, 8, 12; art. 50 n.º 2 (contents of the notification), 7;
art. 52 n.os 1-4, 6; art. 60 n.os 1 b), i) (judgment); art. 63 n.º 4; art. 66 n.º 1 e) (judgment), n.º 2; art. 69 n.º 5
(revoked) and n.º 6; art. 82 n.º 9; art. 88 n.os 5-6 (labelling content beyond the mandatory mentions encoded).
-/

namespace Law.Acts.DL_148_2008.P002

open Law
open Law.Prazos (ccEnd ccOpen pt roll)

/-! ## Helpers -/

/-- The `n`-th day after `trigger`, not moved: validity of documents and notices in advance. -/
def lastDay (trigger : Date) (n : Nat) : Date := trigger.addDays n

/-- Last day of a period of `n` days for an act, counted from `trigger`: an end on a Sunday or a
holiday moves to the first working day.

Source: DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def actEnd (trigger : Date) (n : Nat) : Date := Date.ofDays (ccEnd pt trigger.toDays n)

/-- Last day of a period for an act that ends on the day `nominal`, moved off a Sunday or a holiday.

Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def movedEnd (nominal : Date) : Date := Date.ofDays (roll (ccOpen pt) nominal.toDays)

/-- A period ending on `last` has elapsed once today is strictly after `last`. -/
def elapsed (last today : Date) : Bool := decide (last < today)

/-- Date `k` years later; the day is clamped to the length of the target month. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Date `k` months later; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- A document with a validity of at most `n` days from issue is valid on `today` up to and including the last day. -/
def withinDays (issue today : Date) (n : Nat) : Bool := decide (issue ≤ today) && decide (today ≤ lastDay issue n)

/-- Working day: Monday to Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- Number of working days in `[a, b)`. -/
def workingDaysBetween (holiday : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay holiday (Date.ofDays (a.toDays + i)))).length

/-- The later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 41-A: inspections -/

/-- Who is inspected under art. 41-A n.º 1. -/
inductive InspectionTarget where
  | activeSubstanceMaker
  | aimHolderPremises
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 41-A n.º 1 (vigor 2009-10-29). DGV carries out unannounced inspections of makers of active
substances on its own initiative or at the maker's request, and of the AIM holder's premises whenever it considers there
are reasons to suppose that good manufacturing practice is not respected. -/
def dgvInspects (t : InspectionTarget) (ownInitiative requestedByMaker reasonsToSuppose : Bool) : Bool :=
  match t with
  | .activeSubstanceMaker => ownInitiative || requestedByMaker
  | .aimHolderPremises => reasonsToSuppose

/-- Source: DL 148/2008 [decreto] art. 41-A n.º 2 (vigor 2009-10-29). The inspections of n.º 1 may also be carried out at the request of
another member state, the Commission or the Agency. -/
def dgvMayInspect (t : InspectionTarget) (ownInitiative requestedByMaker reasonsToSuppose requestedByOtherAuthority : Bool) : Bool :=
  dgvInspects t ownInitiative requestedByMaker reasonsToSuppose || requestedByOtherAuthority

/-- Source: DL 148/2008 [decreto] art. 41-A n.º 3 (vigor 2009-10-29). The Pharmacopoeia body may ask the Commission or the Agency for an
inspection only when the raw material is the subject of a European Pharmacopoeia monograph. -/
def pharmacopoeiaMayRequestInspection (rawMaterialHasMonograph : Bool) : Bool := rawMaterialHasMonograph

/-- The two certificates of art. 41-A n.º 7. -/
inductive InspectionCertificate where
  | goodManufacturingPractice
  | monographConformity
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 41-A n.º 7 (vigor 2009-10-29). After an inspection verifying compliance, DGV issues a certificate:
of monograph conformity when the inspection was made at the request of the Pharmacopoeia, otherwise of good manufacturing
practice; `none` when compliance was not verified. -/
def certificateIssued (complianceVerified requestedByPharmacopoeia : Bool) : Option InspectionCertificate :=
  if complianceVerified then
    some (if requestedByPharmacopoeia then .monographConformity else .goodManufacturingPractice)
  else none

/-- Source: DL 148/2008 [decreto] art. 41-A n.º 7 (vigor 2009-10-29). The certificate must be issued within 90 days of the inspection. -/
def certificateInTime (inspection issued : Date) : Bool := decide (issued ≤ actEnd inspection 90)

/-- A certificate is issued exactly when compliance was verified, and it is of the monograph kind only on the
Pharmacopoeia's request. -/
theorem certificateIssued_iff (c r : Bool) :
    (certificateIssued c r).isSome = c := by
  cases c <;> simp [certificateIssued]

theorem certificate_monograph_only_on_request (c r : Bool)
    (h : certificateIssued c r = some .monographConformity) : r = true := by
  cases c <;> cases r <;> simp [certificateIssued] at h ⊢

/-! ## Art. 42: suspension and revocation of the manufacturing/import licence -/

/-- Source: DL 148/2008 [decreto] art. 42 n.º 1 (vigor 2009-10-29). The director-general may suspend or revoke the manufacturing or import
authorisation whenever the products do not conform to the legal rules or to the conditions of the authorisation. -/
def mayRestrictLicence (nonConforming : Bool) : Bool := nonConforming

/-- Source: DL 148/2008 [decreto] art. 42 n.º 2 (vigor 2009-10-29). After a suspension the interested party gets a window of at most 90 days
to cure the deficiencies; once it has elapsed without compliance, the authorisation may be revoked. -/
def revocationAfterSuspension (suspensionDate : Date) (cureWindowDays : Nat) (cured : Bool) (today : Date) : Bool :=
  decide (cureWindowDays ≤ 90) && elapsed (actEnd suspensionDate cureWindowDays) today && !cured

/-- A window longer than 90 days never supports revocation by this route. -/
theorem revocationAfterSuspension_window_bound (s : Date) (w : Nat) (c : Bool) (t : Date)
    (h : revocationAfterSuspension s w c t = true) : w ≤ 90 := by
  simp [revocationAfterSuspension] at h
  exact h.1.1

/-- Compliance during the window blocks revocation by this route. -/
theorem revocationAfterSuspension_blocked_if_cured (s : Date) (w : Nat) (t : Date) :
    revocationAfterSuspension s w true t = false := by
  simp [revocationAfterSuspension]

/-- Revocation by this route is never possible on or before the last day of the window. -/
theorem revocationAfterSuspension_not_before_end (s : Date) (w : Nat) (c : Bool) (t : Date)
    (h : t ≤ actEnd s w) : revocationAfterSuspension s w c t = false := by
  have : ¬ (actEnd s w < t) := Nat.not_lt.mpr h
  simp [revocationAfterSuspension, elapsed, this]

/-- Source: DL 148/2008 [decreto] art. 42 n.º 5 (vigor 2009-10-29). Suspension and revocation are notified with the grounds, the possibility
of appeal and the time limit for it. -/
def restrictionNotificationComplete (grounds appealPossibility appealDeadline : Bool) : Bool :=
  grounds && appealPossibility && appealDeadline

/-- Source: DL 148/2008 [decreto] art. 42 n.º 6 (vigor 2009-10-29). A revocation is communicated to the Commission and to the other
member states (a suspension is not). -/
def mustCommunicateToCommissionAndStates (isRevocation : Bool) : Bool := isRevocation

/-! ## Art. 45: export -/

/-- Source: DL 148/2008 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Manufacture of veterinary medicines for export depends on a manufacturing
authorisation under this decree-law. -/
def exportManufactureAllowed (hasManufacturingAuthorisation : Bool) : Bool := hasManufacturingAuthorisation

/-- Source: DL 148/2008 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Medicines intended exclusively for export are not subject to the rules on
packaging, labelling and presentation. -/
def packagingRulesApply (exclusivelyForExport : Bool) : Bool := !exclusivelyForExport

/-- Source: DL 148/2008 [decreto] art. 45 n.º 3 (vigor 1900-01-01). On request of the maker, exporter or authorities of an importing third
country, DGV issues within 10 days a certificate proving the manufacturing authorisation for that type of medicine. -/
def exportCertificateDeadline (request : Date) : Date := actEnd request 10

/-- Source: DL 148/2008 [decreto] art. 45 n.º 5 (vigor 1900-01-01). When the applicant maker does not hold an AIM, the request of n.º 3
must be accompanied by a declaration of the reasons why it has none. -/
def exportCertificateRequestComplete (applicantHoldsAIM declarationOfReasons : Bool) : Bool :=
  applicantHoldsAIM || declarationOfReasons

/-- Source: DL 148/2008 [decreto] art. 45 n.º 8 (vigor 1900-01-01). Export of a medicine withdrawn from the market for reasons of public
health, animal health or environmental protection is prohibited. -/
def exportAllowed (withdrawnForPublicHealth withdrawnForAnimalHealth withdrawnForEnvironment : Bool) : Bool :=
  !(withdrawnForPublicHealth || withdrawnForAnimalHealth || withdrawnForEnvironment)

/-- The ban of n.º 8 holds whichever of the three grounds is the reason for withdrawal. -/
theorem export_banned_if_withdrawn (a b c : Bool) (h : a = true ∨ b = true ∨ c = true) :
    exportAllowed a b c = false := by
  rcases h with h | h | h <;> simp [exportAllowed, h]

/-! ## Art. 46: technical director -/

/-- Source: DL 148/2008 [decreto] art. 46 n.º 1 (vigor 1900-01-01). A holder of a manufacturing, import, export or wholesale authorisation
must permanently employ a technical director. -/
def technicalDirectorRequirementMet (hasDirectorPermanentlyContinuously : Bool) : Bool := hasDirectorPermanentlyContinuously

/-- Source: DL 148/2008 [decreto] art. 46 n.º 2 b) (vigor 1900-01-01). The technical director must check the quality, with a qualitative and
quantitative analysis, of each imported batch, unless it was already placed on another member state's market with control
reports signed by a qualified person there, or comes from a third country that, according to the Union, guarantees GMP and
equivalent controls. -/
def importedBatchAnalysisRequired (alreadyOnMemberStateMarketWithReports fromEquivalentThirdCountry : Bool) : Bool :=
  !(alreadyOnMemberStateMarketWithReports || fromEquivalentThirdCountry)

/-- Source: DL 148/2008 [decreto] art. 46 n.º 2 c) (vigor 1900-01-01). Records of each operation and manufacturing batch and the quality
control reports must be kept at the disposal of DGV for at least five years. -/
def manufacturingRecordsRetentionEnd (recordDate : Date) : Date := addYears recordDate 5

/-- Source: DL 148/2008 [decreto] art. 46 n.º 2 g) (vigor 1900-01-01). Interruption of functions must be communicated to DGV within 30
days of knowledge or occurrence. -/
def interruptionNoticeInTime (knowledgeOrOccurrence notice : Date) : Bool :=
  decide (notice ≤ actEnd knowledgeOrOccurrence 30)

/-- Source: DL 148/2008 [decreto] art. 46 n.º 5 (vigor 1900-01-01). If the technical director fails his obligations, the director-general
may order the AIM holder to replace him and notifies the professional order. -/
def mayOrderDirectorReplacement (directorBreachedObligations : Bool) : Bool := directorBreachedObligations

/-! ## Art. 47: marketing -/

/-- Source: DL 148/2008 [decreto] art. 47 n.º 1 (vigor 1900-01-01). A veterinary medicine may be marketed nationally only with a valid authorisation
or registration in force granted under this decree-law. -/
def mayMarket (validAuthorisationOrRegistrationInForce : Bool) : Bool := validAuthorisationOrRegistrationInForce

/-- Source: DL 148/2008 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Medicated premixes may be sold only to manufacturers of compound feed
who are authorised to make medicated feed. -/
def premixSaleAllowed (buyerIsCompoundFeedMaker buyerAuthorisedMedicatedFeed : Bool) : Bool :=
  buyerIsCompoundFeedMaker && buyerAuthorisedMedicatedFeed

/-- Source: DL 148/2008 [decreto] art. 47 n.º 4 (vigor 1900-01-01). If a medicine is not marketed for three consecutive years the
authorisation or registration lapses (per presentation), unless art. 15 n.º 4 applies. `lastMarketed` is the end of the
last marketing; the caller says whether the exception of art. 15 n.º 4 applies. -/
def lapsedByNonMarketing (lastMarketed today : Date) (art15n4Exception : Bool) : Bool :=
  !art15n4Exception && elapsed (addYears lastMarketed 3) today

/-- Source: DL 148/2008 [decreto] art. 47 n.º 5 (vigor 1900-01-01). The holder must notify DGV of the start of marketing or of its
suspension, under the conditions and deadlines of art. 17 n.º 1 f) and g) (not in this batch; the caller supplies the date
limit). -/
def marketingNotificationInTime (event notice limit : Date) : Bool := decide (event ≤ notice) && decide (notice ≤ limit)

/-- The exception of art. 15 n.º 4 always prevents lapse. -/
theorem lapsedByNonMarketing_exception (l t : Date) : lapsedByNonMarketing l t true = false := by
  simp [lapsedByNonMarketing]

/-- Marketing on the last day of the third year does not yet cause lapse; the lapse is strictly after it. -/
theorem lapsedByNonMarketing_not_before (l t : Date) (e : Bool) (h : t ≤ addYears l 3) :
    lapsedByNonMarketing l t e = false := by
  have : ¬ (addYears l 3 < t) := Nat.not_lt.mpr h
  simp [lapsedByNonMarketing, elapsed, this]

/-! ## Art. 49: parallel import authorisation and renewal -/

/-- Source: DL 148/2008 [decreto] art. 49 n.º 1, 5 (vigor 1900-01-01). The director-general grants the authorisation within 60 days of a
valid application; the period is interrupted whenever the applicant is notified to cure deficiencies and restarts on receipt
of the missing elements. `lastRestart` is the date of the valid application or of the last receipt of missing elements. -/
def parallelImportDecisionDeadline (lastRestart : Date) : Date := actEnd lastRestart 60

/-- Source: DL 148/2008 [decreto] art. 49 n.º 7 (vigor 1900-01-01). The application is refused whenever a condition of this and the next
article is not met, or the protection of animal or public health so requires. -/
def parallelImportRefused (allConditionsMet healthProtectionRequiresRefusal : Bool) : Bool :=
  !allConditionsMet || healthProtectionRequiresRefusal

/-- Source: DL 148/2008 [decreto] art. 49 n.º 4 (vigor 1900-01-01). The GMP certificate of n.º 3 d) is only presented when the
manufacturers are not authorised in Portugal. -/
def gmpCertificateRequired (manufacturersAuthorisedInPortugal : Bool) : Bool := !manufacturersAuthorisedInPortugal

/-- Source: DL 148/2008 [decreto] art. 49 n.º 9 (vigor 1900-01-01). Validity of a parallel import authorisation: five years, or, if the
reference medicine must be renewed, up to the date of that renewal (reading: the renewal date replaces the five years). -/
def parallelValidity (grant : Date) (referenceRenewal : Option Date) : Date :=
  match referenceRenewal with
  | some d => d
  | none => addYears grant 5

/-- Alternative reading of n.º 9: the authorisation ends at the earlier of five years and the renewal date. -/
def parallelValidityEarlier (grant : Date) (referenceRenewal : Option Date) : Date :=
  match referenceRenewal with
  | some d => if d ≤ addYears grant 5 then d else addYears grant 5
  | none => addYears grant 5

/-- The two readings of art. 49 n.º 9 differ exactly when the reference renewal falls after the fifth year: for a grant on
2020-01-01 and a reference renewal on 2027-01-01 the first reading gives 2027-01-01 and the second 2025-01-01. -/
theorem parallelValidity_readings_differ :
    parallelValidity ⟨2020, 1, 1⟩ (some ⟨2027, 1, 1⟩) ≠ parallelValidityEarlier ⟨2020, 1, 1⟩ (some ⟨2027, 1, 1⟩) := by
  decide

/-- Without a pending reference renewal both readings agree. -/
theorem parallelValidity_readings_agree_without_renewal (g : Date) :
    parallelValidity g none = parallelValidityEarlier g none := rfl

/-- Source: DL 148/2008 [decreto] art. 49 n.º 11 (vigor 1900-01-01). A renewal request must be made at least 180 days before the end of the
authorisation in force, on pain of lapse. -/
def renewalRequestInTime (request expiry : Date) : Bool := decide (lastDay request 180 ≤ expiry)

/-- Source: DL 148/2008 [decreto] art. 49 n.º 13 (vigor 1900-01-01). The authorisation is deemed renewed if the renewal was validly requested
(in time, n.º 11) and the director-general has not pronounced himself by the end of the authorisation in force. -/
def tacitlyRenewed (validRequest : Bool) (request expiry : Date) (pronouncedBeforeExpiry : Bool) (today : Date) : Bool :=
  validRequest && renewalRequestInTime request expiry && !pronouncedBeforeExpiry && elapsed expiry today

/-- A request made less than 180 days before expiry is never tacitly renewed. -/
theorem no_tacit_renewal_if_late (v : Bool) (r e : Date) (p : Bool) (t : Date)
    (h : renewalRequestInTime r e = false) : tacitlyRenewed v r e p t = false := by
  simp [tacitlyRenewed, h]

/-- Silence cannot renew before the expiry date has passed. -/
theorem no_tacit_renewal_before_expiry (v : Bool) (r e : Date) (p : Bool) (t : Date) (h : t ≤ e) :
    tacitlyRenewed v r e p t = false := by
  have : ¬ (e < t) := Nat.not_lt.mpr h
  simp [tacitlyRenewed, elapsed, this]

/-! ## Art. 50: conditions for parallel import -/

/-- Conditions: a valid AIM in the member state of origin; prior notification by registered letter
with return receipt at least 15 working days before the application to the AIM holder in the state
of origin and 5 working days before to the AIM holder in Portugal, counted back («sobre a data da
apresentação do requerimento»); marketing in accordance with this decree-law.

Source: DL 148/2008 [decreto] art. 50 n.º 1 a), b), c) (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 b) (vigor 1900-01-01), counted back. -/
def parallelImportConditionsMet (holiday : Date → Bool) (validAIMInOrigin : Bool)
    (notifiedOrigin notifiedPortugal application : Date) (byRegisteredLetter marketedLawfully : Bool) : Bool :=
  validAIMInOrigin && byRegisteredLetter
    && decide (15 ≤ workingDaysBetween holiday notifiedOrigin application)
    && decide (5 ≤ workingDaysBetween holiday notifiedPortugal application)
    && marketedLawfully

/-- For an application on Friday 20 March 2026 (no holidays), the last days are Friday 27 February
and Friday 13 March; the Sundays after them are too late. -/
example :
    let conditions := fun origin portugal =>
      parallelImportConditionsMet (fun _ => false) true origin portugal ⟨2026, 3, 20⟩ true true
    conditions ⟨2026, 2, 27⟩ ⟨2026, 3, 13⟩ = true ∧
    conditions ⟨2026, 3, 1⟩ ⟨2026, 3, 13⟩ = false ∧
    conditions ⟨2026, 2, 27⟩ ⟨2026, 3, 15⟩ = false := by decide +kernel

/-- Source: DL 148/2008 [decreto] art. 50 n.º 3 (vigor 1900-01-01). The notified AIM holders may, within 15 days, ask the director-general to
refuse the authorisation; `notified` is the date of the notification they received. -/
def objectionInTime (notified objection : Date) : Bool := decide (objection ≤ actEnd notified 15)

/-- Source: DL 148/2008 [decreto] art. 50 n.º 5 (vigor 1900-01-01). Medicines made in another member state by a firm contractually linked to
the Portuguese AIM holder or to a firm in the same group have a common origin. -/
def commonOrigin (madeInOtherMemberState linkedToPortugueseHolderOrGroup : Bool) : Bool :=
  madeInOtherMemberState && linkedToPortugueseHolderOrGroup

/-- Source: DL 148/2008 [decreto] art. 50 n.º 6 (vigor 1900-01-01). The common-origin test of n.º 4 b) is also met where the Portuguese AIM
holder makes or markets the medicine in Portugal under an agreement with a firm contractually linked to the holder in the
state of origin. -/
def commonOriginIncludingLicensing (madeInOtherMemberState linkedToPortugueseHolderOrGroup
    holderMakesOrMarketsUnderAgreementWithLinkedFirm : Bool) : Bool :=
  commonOrigin madeInOtherMemberState linkedToPortugueseHolderOrGroup || holderMakesOrMarketsUnderAgreementWithLinkedFirm

/-- Source: DL 148/2008 [decreto] art. 50 n.º 4 (vigor 1900-01-01). Only medicines that (a) have the same quantitative and qualitative
active substances, form, indications, target species and withdrawal periods as the reference medicine, (b) have a common
origin, (c) lacking common origin, whose authorisation poses no risk to animal or public health, and (d) use different
excipients or quantities only without therapeutic effect, may be parallel imported. The statute lists a)-d) with no
connective; read here as: a) and d) always, and b) or c). -/
def mayBeParallelImported (sameSubstancesFormIndicationsSpeciesWithdrawal : Bool) (commonOriginMet : Bool)
    (noRiskWithoutCommonOrigin : Bool) (excipientDifferencesWithoutTherapeuticEffect : Bool) : Bool :=
  sameSubstancesFormIndicationsSpeciesWithdrawal && (commonOriginMet || noRiskWithoutCommonOrigin)
    && excipientDifferencesWithoutTherapeuticEffect

/-- Without common origin and without a demonstrated absence of risk, import is not allowed. -/
theorem parallel_needs_origin_or_no_risk (a e : Bool) :
    mayBeParallelImported a false false e = false := by
  simp [mayBeParallelImported]

/-! ## Art. 52: parallel importer, retention -/

/-- Source: DL 148/2008 [decreto] art. 52 n.º 5 (vigor 1900-01-01). Batch data must be kept until the end of the 2nd year after the end of the
parallel import authorisation or, at least, for two years after the expiry of each batch (reading: the later date). -/
def batchDataRetentionEnd (authorisationEnd batchExpiry : Date) : Date :=
  dmax (addYears authorisationEnd 2) (addYears batchExpiry 2)

/-- Weaker reading: only the first date counts. -/
def batchDataRetentionEndWeak (authorisationEnd : Date) : Date := addYears authorisationEnd 2

/-- The two readings of n.º 5 differ for a batch that expires after the authorisation ended. -/
theorem retention_readings_differ :
    batchDataRetentionEnd ⟨2025, 1, 1⟩ ⟨2026, 6, 1⟩ ≠ batchDataRetentionEndWeak ⟨2025, 1, 1⟩ := by
  decide

/-- The retention end under the main reading is at least each of the two dates. -/
theorem batchDataRetentionEnd_ge (a b : Date) :
    addYears a 2 ≤ batchDataRetentionEnd a b ∧ addYears b 2 ≤ batchDataRetentionEnd a b := by
  unfold batchDataRetentionEnd dmax
  split
  · rename_i h
    exact ⟨h, show (addYears b 2).key ≤ (addYears b 2).key from Nat.le_refl _⟩
  · rename_i h
    have h' : ¬ (addYears a 2).key ≤ (addYears b 2).key := h
    exact ⟨show (addYears a 2).key ≤ (addYears a 2).key from Nat.le_refl _,
      show (addYears b 2).key ≤ (addYears a 2).key from Nat.le_of_lt (Nat.not_le.mp h')⟩

/-! ## Art. 60: wholesale distribution -/

/-- Source: DL 148/2008 [decreto] art. 60 n.º 1 a), c), f), g) (vigor 2009-10-29). A wholesale distributor may buy only from holders of a wholesale or import
authorisation (or exempt entities), distribute only medicines with an authorisation, exemption or registration, supply only
entities lawfully allowed to buy or distribute them, and premixes only to other wholesalers or authorised medicated-feed makers. -/
def wholesaleTransactionAllowed (supplierAuthorisedOrExempt : Bool) (productAuthorisedExemptOrRegistered : Bool)
    (recipientLawfulBuyerOrDistributor : Bool) (isPremix recipientIsWholesalerOrMedicatedFeedMaker : Bool) : Bool :=
  supplierAuthorisedOrExempt && productAuthorisedExemptOrRegistered && recipientLawfulBuyerOrDistributor
    && (!isPremix || recipientIsWholesalerOrMedicatedFeedMaker)

/-- Source: DL 148/2008 [decreto] art. 60 n.º 1 d), e) (vigor 2009-10-29). Medicines are supplied only in intact, unviolated packs and may not be
distributed once withdrawn from the market by DGV or by the holders. -/
def wholesaleSupplyOfPackAllowed (packIntactAndUnviolated withdrawnByDGV withdrawnByHolders : Bool) : Bool :=
  packIntactAndUnviolated && !withdrawnByDGV && !withdrawnByHolders

/-- Source: DL 148/2008 [decreto] art. 60 n.º 1 h) (vigor 2009-10-29). Records (invoices or delivery notes) of all transactions are kept for at least
five years, with date, medicine name/presentation/expiry/batch, quantity, supplier or recipient, and requisition or prescription
number; the caller supplies the date from which the five years run. -/
def wholesaleRecordsRetentionEnd (transaction : Date) : Date := addYears transaction 5

/-- Source: DL 148/2008 [decreto] art. 60 n.º 1 h) (vigor 2009-10-29). The record must contain at least the five listed items i)-v). -/
def wholesaleRecordComplete (date product quantity counterparty requisitionOrPrescription : Bool) : Bool :=
  date && product && quantity && counterparty && requisitionOrPrescription

/-- Source: DL 148/2008 [decreto] art. 60 n.º 2 (vigor 2009-10-29). Wholesale establishments must have an emergency plan guaranteeing effective withdrawal
of the medicines ordered by DGV or carried out with the maker or the AIM holder. -/
def wholesaleEmergencyPlanRequired : Bool := true

/-- Source: DL 148/2008 [decreto] art. 60 n.º 3 (vigor 2009-10-29). A distributor who is not an AIM holder and imports a medicine from another
member state must notify the AIM holder and the competent authority of the importing state of its intention. -/
def importNotificationRequired (distributorIsAIMHolder importsFromOtherMemberState : Bool) : Bool :=
  !distributorIsAIMHolder && importsFromOtherMemberState

/-- Source: DL 148/2008 [decreto] art. 60 n.º 1 j) (vigor 2009-10-29). The distributor must inform DGV beforehand (or immediately, if unforeseen) of
any change to the information given or to the requirements of arts. 57 to 59. -/
def changeMustBeNotified (changesInformationOrRequirements : Bool) : Bool := changesInformationOrRequirements

/-! ## Art. 61: decision periods for wholesale authorisations -/

/-- Source: DL 148/2008 [decreto] art. 61 n.º 1, 2 (vigor 1900-01-01). The director-general decides within 90 days of receipt of a valid application; the
period is suspended while the applicant is asked for additional information or to correct deficiencies, for the number of days
fixed, which cannot exceed 60 (a request fixing more than 60 days is not a valid suspension and counts as 60 in this model). -/
def wholesaleDecisionDeadline (received : Date) (suspensionRequests : List Nat) : Date :=
  actEnd received (90 + (suspensionRequests.map (fun s => min s 60)).foldl (· + ·) 0)

/-- With no request for information the deadline is 90 days. -/
theorem wholesaleDecisionDeadline_no_suspension (r : Date) :
    wholesaleDecisionDeadline r [] = actEnd r 90 := rfl

/-- Source: DL 148/2008 [decreto] art. 61 n.º 3 (vigor 1900-01-01). The authorisation specifies the place and commercial establishment for which it
is valid: it covers an activity only at that place. -/
def authorisationCoversPlace (authorisedPlace actualPlace : String) : Bool := authorisedPlace == actualPlace

/-- Source: DL 148/2008 [decreto] art. 61 n.º 4 (vigor 1900-01-01). If DGV has not communicated its decision within the period of n.º 1, the
applicant may, giving at least 20 days' notice to DGV, declare that it meets the requirements and will start the activity. -/
def mayStartAfterSilence (received : Date) (suspensionRequests : List Nat) (decisionCommunicated : Bool)
    (noticeGiven start : Date) : Bool :=
  !decisionCommunicated && elapsed (wholesaleDecisionDeadline received suspensionRequests) noticeGiven
    && decide (lastDay noticeGiven 20 ≤ start)

/-- Source: DL 148/2008 [decreto] art. 61 n.º 5 (vigor 1900-01-01). The application is refused when there is no reply to a request under n.º 2
or the requirements of art. 59 are not met. -/
def wholesaleApplicationRefused (noReplyToRequest art59RequirementsMet : Bool) : Bool :=
  noReplyToRequest || !art59RequirementsMet

/-- Source: DL 148/2008 [decreto] art. 61 n.º 6 (vigor 1900-01-01). A request to alter a granted authorisation is decided within 30 days, which may
exceptionally be extended to 60; at the end of that period the alteration is deemed authorised if nothing contrary has been
communicated. -/
def alterationDeadline (request : Date) (extendedExceptionally : Bool) : Date :=
  actEnd request (if extendedExceptionally then 60 else 30)

def alterationDeemedAuthorised (request : Date) (extendedExceptionally : Bool) (contraryCommunicated : Bool) (today : Date) : Bool :=
  !contraryCommunicated && elapsed (alterationDeadline request extendedExceptionally) today

/-- Silence authorises an alteration only after the last day of the period in force (day 30, or day 60 when extended). -/
theorem alteration_not_deemed_before_deadline (r : Date) (x c : Bool) (t : Date) (h : t ≤ alterationDeadline r x) :
    alterationDeemedAuthorised r x c t = false := by
  have : ¬ (alterationDeadline r x < t) := Nat.not_lt.mpr h
  simp [alterationDeemedAuthorised, elapsed, this]

/-! ## Art. 63: suspension, revocation and lapse of the wholesale authorisation -/

/-- Source: DL 148/2008 [decreto] art. 63 n.º 1 (vigor 1900-01-01). The wholesale authorisation may be suspended or revoked whenever it does not
conform to the rules in force or to the conditions of the authorisation (art. 42 applying with the necessary adaptations). -/
def mayRestrictWholesaleAuthorisation (nonConforming : Bool) : Bool := mayRestrictLicence nonConforming

/-- Source: DL 148/2008 [decreto] art. 63 n.º 2 (vigor 1900-01-01). The authorisation lapses if the holder does not start the activity within 12
months of notification of the authorisation, or suspends the activity for more than 12 months. `extension` is the n.º 3
prorogation granted (by an equal period) when requested for exceptional, duly justified reasons. -/
def wholesaleStartDeadline (notified : Date) (prorogationGranted : Bool) : Date :=
  movedEnd (addMonths notified (if prorogationGranted then 24 else 12))

def wholesaleAuthorisationLapsed (notified : Date) (prorogationGranted : Bool) (activityStarted : Option Date)
    (suspendedSince : Option Date) (today : Date) : Bool :=
  (match activityStarted with
    | some s => decide (wholesaleStartDeadline notified prorogationGranted < s)
    | none => elapsed (wholesaleStartDeadline notified prorogationGranted) today)
  || (match suspendedSince with
    | some s => elapsed (addMonths s 12) today
    | none => false)

/-- Source: DL 148/2008 [decreto] art. 63 n.º 3 (vigor 1900-01-01). In exceptional, duly justified cases the holder may ask the director-general to
extend the start period of n.º 2 a) by an equal period: it is the director-general who grants, so the extension needs both the
request and the grant. -/
def prorogationGrantedValid (requestedBeforeDeadline exceptionalJustified grantedByDG : Bool) : Bool :=
  requestedBeforeDeadline && exceptionalJustified && grantedByDG

/-- A prorogation doubles the start period from 12 to 24 months. -/
theorem start_deadline_prorogation (n : Date) :
    wholesaleStartDeadline n true = movedEnd (addMonths n 24) ∧
    wholesaleStartDeadline n false = movedEnd (addMonths n 12) := by
  simp [wholesaleStartDeadline]

/-- Notified on 16 August 2025: the 12 months end on a Sunday and move to Monday 17 August 2026. -/
example :
    wholesaleAuthorisationLapsed ⟨2025, 8, 16⟩ false (some ⟨2026, 8, 17⟩) none
      ⟨2026, 9, 1⟩ = false ∧
    wholesaleAuthorisationLapsed ⟨2025, 8, 16⟩ false (some ⟨2026, 8, 18⟩) none
      ⟨2026, 9, 1⟩ = true := by
  decide +kernel

/-- Not starting within the period lapses the authorisation, at the latest the day after the deadline, if no start happened. -/
theorem lapsed_if_never_started (n : Date) (p : Bool) (t : Date)
    (h : wholesaleStartDeadline n p < t) :
    wholesaleAuthorisationLapsed n p none none t = true := by
  simp [wholesaleAuthorisationLapsed, elapsed, h]

/-! ## Art. 66: retail -/

/-- Source: DL 148/2008 [decreto] art. 66 n.º 1 a), b), c), d) (vigor 2009-10-29). A retail holder may buy only from lawfully authorised entities and dispense only
intact, unviolated packs (save art. 64 n.º 2) that have an authorisation or registration and have not been withdrawn from the
market, and only as this decree-law and other legislation allow. -/
def retailDispenseAllowed (boughtFromAuthorised : Bool) (packIntactUnviolated art64n2Exception : Bool)
    (authorisedOrRegistered withdrawn : Bool) (dispensedLawfully : Bool) : Bool :=
  boughtFromAuthorised && (packIntactUnviolated || art64n2Exception) && authorisedOrRegistered && !withdrawn
    && dispensedLawfully

/-- Source: DL 148/2008 [decreto] art. 66 n.º 1 f) (vigor 2009-10-29). Records of all transactions of medicines supplied against prescription are
kept for five years at the disposal of the authorities, including a copy of the prescription. -/
def retailTransactionRecordsRetentionEnd (transaction : Date) : Date := addYears transaction 5

/-- Source: DL 148/2008 [decreto] art. 66 n.º 1 g) (vigor 2009-10-29). The retail holder must keep a veterinarian or a pharmacist as technical director. -/
def retailTechnicalDirectorValid (isVeterinarian isPharmacist : Bool) : Bool := isVeterinarian || isPharmacist

/-- Source: DL 148/2008 [decreto] art. 66 n.º 1 h) (vigor 2009-10-29). Stock records must be kept up to date and a detailed check of entries and exits against
stock made at least once a year; discrepancies recorded; records kept for at least five years. -/
def annualStockCheckInTime (previousCheck nextCheck : Date) : Bool := decide (nextCheck ≤ addYears previousCheck 1)

/-- Source: DL 148/2008 [decreto] art. 66 n.º 1 i) (vigor 2009-10-29). The holder must inform DGV beforehand (or immediately if unforeseen) of any change to the information or
requirements of the authorisation file. -/
def retailChangeMustBeNotified (changesInformationOrRequirements : Bool) : Bool := changesInformationOrRequirements

/-! ## Art. 69: requisition -/

/-- Source: DL 148/2008 [decreto] art. 69 n.º 1 (vigor 2009-10-29). A requisition must identify the buyer, state the name(s), pharmaceutical form, dose, presentation
and quantity of the medicine(s), and be dated, signed and validated by the stamp of the veterinarian responsible for the buyer. -/
def requisitionContentValid (buyerIdentified medicinesDescribed dated signed stamped : Bool) : Bool :=
  buyerIdentified && medicinesDescribed && dated && signed && stamped

/-- Source: DL 148/2008 [decreto] art. 69 n.º 2 (vigor 2009-10-29). Requisitions are issued in duplicate and numbered in sequence; the issuer keeps the duplicate for five years. -/
def requisitionCopiesValid (inDuplicate sequentiallyNumbered : Bool) : Bool := inDuplicate && sequentiallyNumbered

def requisitionDuplicateRetentionEnd (issue : Date) : Date := addYears issue 5

/-- Source: DL 148/2008 [decreto] art. 69 n.º 3 (vigor 2009-10-29). The supplier dates, signs and stamps the original, and keeps it for five years. -/
def requisitionOriginalRetentionEnd (supply : Date) : Date := addYears supply 5

/-- Source: DL 148/2008 [decreto] art. 69 n.º 4 (vigor 2009-10-29). The requisition is valid for at most 30 days from issue. -/
def requisitionValid (issue today : Date) : Bool := withinDays issue today 30

/-- A requisition cannot be used before it is issued, nor after day 30. -/
theorem requisition_invalid_after_30 (i t : Date) (h : lastDay i 30 < t) : requisitionValid i t = false := by
  have : ¬ (t ≤ lastDay i 30) := Nat.not_le.mpr h
  simp [requisitionValid, withinDays, this]

/-! ## Art. 74: medicines subject to veterinary prescription -/

/-- Facts relevant to art. 74 (each is a judgment about the medicine, supplied by the caller). -/
structure PrescriptionFacts where
  /-- a) not satisfying the conditions of the previous article for exemption -/
  failsPreviousArticle : Bool
  /-- b) justify special precautions by the veterinarian (target species, user, consumer or environment) -/
  specialPrecautions : Bool
  /-- c) may pose direct or indirect risk to animal health if used often, in large quantities or for other purposes -/
  riskIfMisused : Bool
  /-- d) administered parenterally -/
  parenteral : Bool
  /-- e) substances that, by innovation, characteristics, activity or adverse reactions, need veterinary supervision -/
  needsVeterinarySupervision : Bool
  /-- f) active substance authorised for less than five years -/
  activeSubstanceAuthorisedYears : Nat
  /-- g) substances that may induce rapid or irreversible resistance -/
  resistanceRisk : Bool
  /-- h) magistral or officinal preparations -/
  magistralOrOfficinal : Bool
  /-- i) subject to restrictions regarding feed or other veterinary medicines -/
  restrictedWithFeedOrOtherMedicines : Bool
  /-- j) immunological veterinary medicines -/
  immunological : Bool
  /-- n.º 2: destined for food-producing species -/
  foodProducingSpecies : Bool

/-- Source: DL 148/2008 [decreto] art. 74 n.º 1 a)-j) (vigor 2009-10-29). Without prejudice to more specific rules, a veterinary medicine is subject
to veterinary prescription if it meets one of the listed conditions; the active substance condition f) holds when the substance has been
authorised for less than five years. -/
def prescriptionRequiredByList (f : PrescriptionFacts) : Bool :=
  f.failsPreviousArticle || f.specialPrecautions || f.riskIfMisused || f.parenteral || f.needsVeterinarySupervision
    || decide (f.activeSubstanceAuthorisedYears < 5) || f.resistanceRisk || f.magistralOrOfficinal
    || f.restrictedWithFeedOrOtherMedicines || f.immunological

/-- Source: DL 148/2008 [decreto] art. 74 n.º 2 (vigor 2009-10-29). Veterinary medicines destined for food-producing species are also subject to
prescription (the fragment is read as one more condition of the list, see header). -/
def prescriptionRequired (f : PrescriptionFacts) : Bool :=
  prescriptionRequiredByList f || f.foodProducingSpecies

/-- Parenteral administration always requires prescription. -/
theorem parenteral_requires_prescription (f : PrescriptionFacts) (h : f.parenteral = true) :
    prescriptionRequired f = true := by
  simp [prescriptionRequired, prescriptionRequiredByList, h]

/-- Under the "n.º 2 is a further condition" reading, every medicine for food-producing species is prescription-only,
whatever the list says. -/
theorem food_species_requires_prescription (f : PrescriptionFacts) (h : f.foodProducingSpecies = true) :
    prescriptionRequired f = true := by
  simp [prescriptionRequired, h]

/-! ## Art. 78: special use ("cascata") -/

/-- Availability at each step of the cascade for a given condition and species. -/
structure Cascade where
  /-- a medicine authorised for the condition in the species (no cascade needed) -/
  authorisedForConditionAndSpecies : Bool
  /-- step a): a medicine authorised here, for other species or another disease in the same species -/
  authorisedOtherSpeciesOrDisease : Bool
  /-- step b) i): a medicine authorised for human use -/
  humanUse : Bool
  /-- step b) ii): a veterinary medicine authorised in another member state -/
  otherMemberState : Bool

/-- The steps of the cascade. -/
inductive Step where
  | otherSpeciesOrDisease
  | humanOrForeign
  | extemporaneous
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 78 n.º 1, 2 (vigor 1900-01-01). For companion animals and non-food species, with a prescription for step c) (including equidae declared not for food
production), exceptionally and when no authorised medicine exists for the condition, the veterinarian may use, in this order: a) an
authorised veterinary medicine for other species or diseases; b) if none, a human medicine or a medicine authorised in another member
state; c) if none of these, an extemporaneous preparation under a prescription. -/
def nonFoodStepAllowed (c : Cascade) (s : Step) (hasPrescription : Bool) : Bool :=
  !c.authorisedForConditionAndSpecies &&
  match s with
  | .otherSpeciesOrDisease => c.authorisedOtherSpeciesOrDisease
  | .humanOrForeign => !c.authorisedOtherSpeciesOrDisease && (c.humanUse || c.otherMemberState)
  | .extemporaneous =>
      !c.authorisedOtherSpeciesOrDisease && !c.humanUse && !c.otherMemberState && hasPrescription

/-- Source: DL 148/2008 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Equidae are treated under n.º 1 only if declared as not intended for food production. -/
def equidaeTreatedAsNonFood (declaredNotForFood : Bool) : Bool := declaredNotForFood

/-- Source: DL 148/2008 [decreto] art. 78 n.º 3, 4 (vigor 1900-01-01). For food-producing species, when no authorised medicine exists for the disease, the veterinarian may, for the animals of a
given holding: a) use a medicine authorised here (or under Regulation 726/2004) for other species or diseases; b) if none, a human
medicine or a veterinary medicine authorised in another member state; c) if none, a magistral or officinal preparation under a
standardised prescription; n.º 4: in every case the pharmacologically active substances must be in annexes I, II or III of Regulation
2377/90 and the veterinarian must set an adequate withdrawal period. -/
def foodStepAllowed (c : Cascade) (s : Step) (hasStandardisedPrescription : Bool)
    (substancesInAnnexesIToIII adequateWithdrawalSet : Bool) : Bool :=
  nonFoodStepAllowed c s hasStandardisedPrescription && substancesInAnnexesIToIII && adequateWithdrawalSet

/-- The cascade is ordered: a lower step is never available when a higher step is. -/
theorem cascade_order (c : Cascade) (p : Bool) (h : c.authorisedOtherSpeciesOrDisease = true) :
    nonFoodStepAllowed c .humanOrForeign p = false ∧ nonFoodStepAllowed c .extemporaneous p = false := by
  simp [nonFoodStepAllowed, h]

/-- Step c) is available only if nothing at steps a) and b) exists. -/
theorem extemporaneous_last_resort (c : Cascade) (p : Bool) (h : nonFoodStepAllowed c .extemporaneous p = true) :
    c.authorisedOtherSpeciesOrDisease = false ∧ c.humanUse = false ∧ c.otherMemberState = false ∧ p = true := by
  simp [nonFoodStepAllowed] at h
  simp [h]

/-- Exactly one step is available at a time (no overlaps between the three steps). -/
theorem cascade_steps_exclusive (c : Cascade) (p : Bool) :
    ¬ (nonFoodStepAllowed c .otherSpeciesOrDisease p = true ∧ nonFoodStepAllowed c .humanOrForeign p = true) := by
  intro ⟨h1, h2⟩
  simp [nonFoodStepAllowed] at h1 h2
  simp_all

/-- Product whose withdrawal period is regulated by n.º 5. -/
inductive FoodProduct where
  | eggs | milk | meatAndOffal | fish
  deriving DecidableEq, Repr

/-- Minimum withdrawal period in days (degree-days for fish). -/
def minimumWithdrawal : FoodProduct → Nat
  | .eggs => 7
  | .milk => 7
  | .meatAndOffal => 28
  | .fish => 500

/-- Source: DL 148/2008 [decreto] art. 78 n.º 5, 6 (vigor 1900-01-01). When the medicine does not state a withdrawal period for the species, the period applied may not be less than 7 days
for eggs, 7 for milk, 28 for meat of poultry and mammals (with fat and offal) and 500 degree-days for fish; the period is zero for homeopathic
veterinary medicines whose active substances are in annex II of Regulation 2377/90. -/
def withdrawalPeriodOk (statedByProduct : Option Nat) (homeopathicAnnexII : Bool) (p : FoodProduct) (applied : Nat) : Bool :=
  if homeopathicAnnexII then true
  else match statedByProduct with
    | some _ => true
    | none => decide (minimumWithdrawal p ≤ applied)

/-- A homeopathic medicine with annex II substances needs no withdrawal period. -/
theorem homeopathic_nil_withdrawal (s : Option Nat) (p : FoodProduct) :
    withdrawalPeriodOk s true p 0 = true := by
  simp [withdrawalPeriodOk]

/-- Without a stated period, zero days is never enough (every minimum is positive). -/
theorem default_withdrawal_positive (p : FoodProduct) : 0 < minimumWithdrawal p := by
  cases p <;> decide

/-- Meat needs at least four times the egg/milk minimum. -/
theorem meat_withdrawal_gt (p : FoodProduct) (h : p = .eggs ∨ p = .milk) :
    minimumWithdrawal .meatAndOffal = 4 * minimumWithdrawal p := by
  rcases h with rfl | rfl <;> decide

/-- Source: DL 148/2008 [decreto] art. 78 n.º 7 (vigor 1900-01-01). Homeopathic veterinary medicines may be given to food-producing animals under a veterinarian's responsibility
if the active substances are in annex II of Regulation 2377/90. -/
def homeopathicAllowedForFoodAnimals (underVeterinarianResponsibility substancesInAnnexII : Bool) : Bool :=
  underVeterinarianResponsibility && substancesInAnnexII

/-- Source: DL 148/2008 [decreto] art. 78 n.º 8 (vigor 1900-01-01). When medicines are used under this article the veterinarian must ensure the record required by art. 82. -/
def specialUseRecordRequired (specialUse : Bool) : Bool := specialUse

/-! ## Art. 81: standardised prescription -/

/-- Source: DL 148/2008 [decreto] art. 81 n.º 1, 5 (vigor 2009-10-29). Prescription-only medicines destined for farm animals may be dispensed to the public only against a standardised
prescription; a medicine indicated for both farm and companion animals also requires it. -/
def standardisedPrescriptionRequired (prescriptionOnly forFarmAnimals indicatedForBothFarmAndCompanion : Bool) : Bool :=
  prescriptionOnly && (forFarmAnimals || indicatedForBothFarmAndCompanion)

/-- Source: DL 148/2008 [decreto] art. 81 n.º 2 (vigor 2009-10-29). A standardised prescription: a) is issued in triplicate (original to the supplier, duplicate to the buyer, triplicate to
the prescriber); b) is not renewable; c) is valid for at most 10 days from issue; d) has all fields completed; e) bears the veterinary stamp
on original and duplicate. -/
def standardisedPrescriptionValid (issue today : Date) (inTriplicate renewed allFieldsFilled stampOnOriginalAndDuplicate : Bool) : Bool :=
  inTriplicate && !renewed && withinDays issue today 10 && allFieldsFilled && stampOnOriginalAndDuplicate

/-- Source: DL 148/2008 [decreto] art. 81 n.º 3 (vigor 2009-10-29). A standardised prescription may only cover one individual or group treatment, or the medication needed for one
month of treatment. -/
def prescriptionQuantityOk (individualOrGroupTreatments : Nat) (monthsOfMedication : Nat) : Bool :=
  decide (individualOrGroupTreatments ≤ 1) || decide (monthsOfMedication ≤ 1)

/-- Source: DL 148/2008 [decreto] art. 81 n.º 4 (vigor 2009-10-29). The supplier dates, signs and stamps the original and duplicate and records the reasons for any non-supply, and may
never substitute the prescribed medicine. -/
def supplierMayDispenseSubstitute : Bool := false

/-- Source: DL 148/2008 [decreto] art. 81 n.º 6 (vigor 2009-10-29). Original, duplicate and triplicate are filed for five years; the caller supplies the date from which the five years run. -/
def prescriptionFilingEnd (start : Date) : Date := addYears start 5

/-- Source: DL 148/2008 [decreto] art. 81 n.º 7 (vigor 2009-10-29). On loss, destruction (total or partial) of prescriptions, the veterinarian must inform DGV within five days at most. -/
def prescriptionLossNoticeInTime (knowledge notice : Date) : Bool :=
  decide (notice ≤ actEnd knowledge 5)

/-- A prescription is invalid after its tenth day, and when renewed. -/
theorem prescription_invalid_after_10 (i t : Date) (a b c : Bool) (h : lastDay i 10 < t) :
    standardisedPrescriptionValid i t a b c true = false := by
  have : ¬ (t ≤ lastDay i 10) := Nat.not_le.mpr h
  simp [standardisedPrescriptionValid, withinDays, this]

/-- Two treatments over two months exceed the limit; one month of medication is within it. -/
theorem prescription_quantity_cliff : prescriptionQuantityOk 2 2 = false ∧ prescriptionQuantityOk 2 1 = true := by
  decide

/-! ## Art. 82: farm medicine record -/

/-- Source: DL 148/2008 [decreto] art. 82 n.º 1 (vigor 2009-10-29). The holder of farm animals must keep an up-to-date chronological record of medicines used, with at least: date of
treatment; identification of animal or group; reason or nature; name of medicine and quantity; withdrawal period; who administered it. -/
def farmRecordEntryComplete (date animals reason medicineAndQuantity withdrawal administrator : Bool) : Bool :=
  date && animals && reason && medicineAndQuantity && withdrawal && administrator

/-- Source: DL 148/2008 [decreto] art. 82 n.º 2 (vigor 2009-10-29). The record is kept in a book and kept for five years from the date of the last entry or after cessation of
activity, including where animals are slaughtered in the meantime; the caller says which of the two events is later (the statute
does not say which of the two events starts the period, so the caller supplies the starting date). -/
def farmRecordRetentionEnd (lastEntryOrCessation : Date) : Date := addYears lastEntryOrCessation 5

/-- Source: DL 148/2008 [decreto] art. 82 n.º 3, 4 (vigor 2009-10-29). The record may instead be kept in a computer or other tamper-proof medium provided the n.º 1 information can be reproduced at any time; then
printed reports at least quarterly must be kept on the holding, signed by the holder and, when required, by the veterinarian responsible. -/
def electronicRecordAcceptable (tamperProof reproducible : Bool) : Bool := tamperProof && reproducible

def quarterlyReportInTime (previousReport nextReport : Date) : Bool := decide (nextReport ≤ addMonths previousReport 3)

/-- Source: DL 148/2008 [decreto] art. 82 n.º 5 (vigor 2009-10-29). When a veterinarian administered the medicine directly, the record is the veterinarian's duty. -/
def recordDutyHolderIsVeterinarian (administeredDirectlyByVeterinarian : Bool) : Bool := administeredDirectlyByVeterinarian

/-- Source: DL 148/2008 [decreto] art. 82 n.º 6 (vigor 2009-10-29). If the holder does not present the record, or the record is kept electronically, the veterinarian must issue a declaration
with the n.º 1 data and the holder's identity, and keep a duplicate for the period of n.º 2. -/
def veterinarianDeclarationRequired (holderDoesNotPresentRecord recordKeptElectronically : Bool) : Bool :=
  holderDoesNotPresentRecord || recordKeptElectronically

/-- Source: DL 148/2008 [decreto] art. 82 n.º 7 (vigor 2009-10-29). On loss, spoiling or destruction of the record the holder must inform DGV within seven days at most. -/
def recordLossNoticeInTime (knowledge notice : Date) : Bool :=
  decide (notice ≤ actEnd knowledge 7)

/-- 22 March 2026 is a Sunday: the periods of 10, 5 and 7 days that end on it run until Monday, the
23rd. -/
example :
    exportCertificateDeadline ⟨2026, 3, 12⟩ = ⟨2026, 3, 23⟩ ∧
    prescriptionLossNoticeInTime ⟨2026, 3, 17⟩ ⟨2026, 3, 23⟩ = true ∧
    recordLossNoticeInTime ⟨2026, 3, 15⟩ ⟨2026, 3, 23⟩ = true ∧
    recordLossNoticeInTime ⟨2026, 3, 15⟩ ⟨2026, 3, 24⟩ = false := by
  decide +kernel

/-- 31 May 2026 is a Sunday too: the periods of 30, 60 and 90 days that end on it run until Monday,
1 June, and nothing can follow from their end on that day. -/
example :
    certificateInTime ⟨2026, 3, 2⟩ ⟨2026, 6, 1⟩ = true ∧
    revocationAfterSuspension ⟨2026, 3, 2⟩ 90 false ⟨2026, 6, 1⟩ = false ∧
    interruptionNoticeInTime ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ = true ∧
    parallelImportDecisionDeadline ⟨2026, 4, 1⟩ = ⟨2026, 6, 1⟩ ∧
    wholesaleDecisionDeadline ⟨2026, 3, 2⟩ [] = ⟨2026, 6, 1⟩ ∧
    mayStartAfterSilence ⟨2026, 3, 2⟩ [] false ⟨2026, 6, 1⟩ ⟨2026, 7, 1⟩ = false ∧
    alterationDeemedAuthorised ⟨2026, 5, 1⟩ false false ⟨2026, 6, 1⟩ = false ∧
    alterationDeemedAuthorised ⟨2026, 5, 1⟩ false false ⟨2026, 6, 2⟩ = true := by
  decide +kernel

/-- Notified on Monday, 2 March 2026: the two weeks to object end on Monday, the 16th. -/
example :
    objectionInTime ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ = true ∧
    objectionInTime ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-- Source: DL 148/2008 [decreto] art. 82 n.º 8 (vigor 2009-10-29). Holders of animals on a livestock holding may hold prescription-only medicines only if justified by a standardised
prescription, a requisition signed and validated by the responsible veterinarian, or the declaration of n.º 6. -/
def possessionAllowed (prescriptionOnly : Bool) (hasStandardisedPrescription hasValidatedRequisition hasDeclaration : Bool) : Bool :=
  !prescriptionOnly || hasStandardisedPrescription || hasValidatedRequisition || hasDeclaration

/-- Possession of a prescription-only medicine without any of the three justifications is not allowed. -/
theorem possession_needs_justification :
    possessionAllowed true false false false = false := by decide

/-! ## Art. 88: simplified registration of herbal veterinary medicines (MVBP) -/

/-- Facts about a herbal veterinary medicine for the conditions of art. 88 n.º 1. -/
structure SimplifiedFacts where
  /-- a) indications exclusively suitable for MVBP and designed for use without veterinary supervision for diagnosis, prescription or monitoring -/
  indicationsSuitableWithoutSupervision : Bool
  /-- b) to be given exclusively according to a specified dosage and posology -/
  specifiedDosage : Bool
  /-- c) route of administration -/
  oral : Bool
  topical : Bool
  inhalation : Bool
  /-- d) long therapeutic use, indications referenced in the specialist literature -/
  longUseReferenced : Bool
  /-- e) demonstrably harmless under the specified conditions -/
  demonstrablyHarmless : Bool
  /-- f) pharmacological effects or plausible efficacy shown from long-standing use -/
  plausibleEfficacy : Bool

/-- Source: DL 148/2008 [decreto] art. 88 n.º 1 (vigor 1900-01-01). A MVBP is subject to the simplified registration procedure if it cumulatively meets conditions a) to f). -/
def simplifiedRegistrationApplies (f : SimplifiedFacts) : Bool :=
  f.indicationsSuitableWithoutSupervision && f.specifiedDosage && (f.oral || f.topical || f.inhalation)
    && f.longUseReferenced && f.demonstrablyHarmless && f.plausibleEfficacy

/-- Source: DL 148/2008 [decreto] art. 88 n.º 2 (vigor 1900-01-01). The presence of vitamins or minerals of proven safety does not prevent n.º 1 from applying, if their action is complementary to
that of the herbal active substances for the specifically claimed indications. -/
def vitaminsMineralsAcceptable (safetyProven actionComplementary : Bool) : Bool := safetyProven && actionComplementary

/-- Source: DL 148/2008 [decreto] art. 88 n.º 1, 2 (vigor 1900-01-01). With vitamins or minerals present, the medicine qualifies only if they are acceptable under n.º 2. -/
def simplifiedRegistrationAppliesWithVitamins (f : SimplifiedFacts) (hasVitaminsOrMinerals : Bool) (acceptable : Bool) : Bool :=
  simplifiedRegistrationApplies f && (!hasVitaminsOrMinerals || acceptable)

/-- Parenteral-like routes (none of oral, topical, inhalation) never qualify. -/
theorem simplified_needs_route (f : SimplifiedFacts) (h1 : f.oral = false) (h2 : f.topical = false) (h3 : f.inhalation = false) :
    simplifiedRegistrationApplies f = false := by
  simp [simplifiedRegistrationApplies, h1, h2, h3]

/-- Source: DL 148/2008 [decreto] art. 88 n.º 3 (vigor 1900-01-01). The application is addressed to the director-general in Portuguese and states: a) the applicant's name and domicile or seat; b) the manufacturing
authorisation holder, if different; c) tax number (unless seat or domicile is in another member state); d) proposed name, form, dose, presentation, indications and target species; e) number of
copies; f) proof of payment of the fee. -/
def simplifiedApplicationComplete (inPortuguese : Bool) (applicantIdentified manufacturerIdentifiedIfDifferent : Bool)
    (hasTaxNumber seatInOtherMemberState : Bool) (productDescribed copiesStated feeProof : Bool) : Bool :=
  inPortuguese && applicantIdentified && manufacturerIdentifiedIfDifferent && (hasTaxNumber || seatInOtherMemberState)
    && productDescribed && copiesStated && feeProof

/-- Source: DL 148/2008 [decreto] art. 88 n.º 4 j) (vigor 1900-01-01). The bibliographic data or expert reports must show that this MVBP, or an equivalent veterinary medicine, had therapeutic use in the previous 20 years, of
which at least 10 years in a member state. -/
def longUseEvidenceOk (yearsOfUse yearsInMemberState : Nat) : Bool :=
  decide (20 ≤ yearsOfUse) && decide (10 ≤ yearsInMemberState) && decide (yearsInMemberState ≤ yearsOfUse)

/-- Ten years of use in a member state out of fewer than twenty total can never satisfy the rule. -/
theorem longUse_needs_twenty (y m : Nat) (h : y < 20) : longUseEvidenceOk y m = false := by
  simp [longUseEvidenceOk]
  omega

/-- Source: DL 148/2008 [decreto] art. 88 n.º 4 a)-q) (vigor 1900-01-01). The application is accompanied by a Portuguese-language form with the information listed in a)-q); completeness is the conjunction of
the required items (safety interval and prevention measures only "se for caso disso" are the only optional items). -/
def simplifiedFormComplete (inPortuguese : Bool) (requiredItems : List Bool) : Bool := inPortuguese && requiredItems.all id

/-- Source: DL 148/2008 [decreto] art. 88 n.º 5 (vigor 1900-01-01). Any change to the authorisation of the MVBP is requested from the director-general and the rest of the decree-law applies with the necessary adaptations. -/
def changeRequestAddressedToDG (addressedToDG : Bool) : Bool := addressedToDG

/-- Source: DL 148/2008 [decreto] art. 88 n.º 6 (vigor 1900-01-01). The labelling and leaflet follow art. 7 and also state: a) the mention "Medicamento veterinário à base de plantas" for use in the stated indications
and based exclusively on long-term use; b) that the user should consult a veterinarian if symptoms persist or unlisted adverse reactions appear; c) the AIM registration number. -/
def mvbpLabelComplete (art7Content mentionHerbal consultVeterinarian registrationNumber : Bool) : Bool :=
  art7Content && mentionHerbal && consultVeterinarian && registrationNumber

end Law.Acts.DL_148_2008.P002
