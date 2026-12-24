import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto Legislativo Regional n.º 29/2011/A (resíduos, Açores) — batch 026

## Articles formalized
(context `decreto`): 23, 24, 27, 29, 33, 38, 45, 47, 50, 52, 53, 54, 55.
Triaged: art. 4 (definitions only, no number or condition to compute).

## Modelling choices and readings
* Deadlines in "dias" are calendar days; the day of the triggering event is day 0 (`withinDays`), the last day counts.
  "Dias úteis" are counted with `withinBusinessDays`: the period ends on its last business day.
  Which days are business days (holidays of the Region) is an input `isBusinessDay`.
* A year / month "contado da data" is the same day of the month later, clamped to the last day of the month.
* Art. 23 n.º 1 and 3 (content of plans, approval procedure of the municipal regulation) are left out; n.º 2 and 4 are deadlines.
* Art. 24: "pelo menos de seis em seis anos" = the next evaluation must happen no later than six years after the last
  one; "se necessário" revised (Bool input `needed`).
* Art. 27 n.º 3: duration in days, 20 ≤ d ≤ 40 inclusive. N.º 1 makes the whole procedure apply only to plans not subject to
  environmental assessment. N.º 4 (specific legislation prevails) is a Bool that replaces the 20/40 frame when set
  (the specific law's own frame is not in this text). N.º 5 applies only to plans of the regional administration.
* Art. 29 n.º 1 c): content item required only "nas situações em que existam impactes transfronteiriços".
* Art. 33 f): the identification of producer, transporter and filling date is only "recomendando-se": not a requirement.
  "Quando apropriado" (separators) is a Bool input.
* Art. 38 n.º 2: 30 business days; n.º 3: 30 (calendar) days, as the text says "dias" without "úteis".
* Art. 45 n.º 3: 90 days counted from the start of activity or from the change. N.º 7: "temperatura mínima de 1100ºC" read as ≥ 1100.
* Art. 47 n.º 2 b) / n.º 3: storage up to 3 days of production needs nothing special; over 3 and up to 7 days needs
  refrigeration; over 7 days is not permitted. When the authority approved a different period (n.º 3, Bool input
  plus the two approved limits), the approved limits replace 3 and 7. Colour of group IV: red, except sharp items,
  for which the statute fixes a puncture-proof container and no colour. N.º 4: "mais de 1 t" is strict; n.º 5 lets the
  authority require the plan at any quantity (Bool input).
* Art. 50 n.º 3: at least 5 % in volume, compared with the total raw material volume; applies only to public-contract
  works and only when technically feasible (Bool input). N.º 2 (homologated specifications) is not encoded.
* Art. 52: all items a) to e) are duties of the contractor; d) hazardous waste at most three months on site.
* Art. 53 n.º 4: a bond becomes municipal revenue when unclaimed "até 30 dias após a conclusão da obra", read as: not
  claimed by the end of day 30 after completion.
* Art. 54 n.º 4: copy sent "até cinco dias antes do início": last allowed day is start − 5 days.
* Art. 55: 15 business days from receipt for the opinion; request by the authority within 5 business days of the notification.

## Findings
None.

## Left out
Art. 23 n.º 1, 3; art. 27 n.º 2; art. 29 n.º 1 a), b) content detail beyond the item list; art. 38 n.º 5; art. 45 n.º 1 (adequacy
of the plan), n.º 2; art. 47 n.º 1 d) (handling quality of containers); art. 50 n.º 1, 2; art. 53 n.º 6, 8; art. 54 n.º 1, 3 (forms,
reference to Reg. 1013/2006), n.º 5; art. 55 content of the transfer rules of the Regulation.
-/

namespace Law.Acts.DLR_29_2011_A.P026

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Calendar helpers -/

/-- Months later, same day clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- `event` is on time: at most `n` calendar days after `start`. -/
def withinDays (start event : Date) (n : Nat) : Bool := event.toDays ≤ start.toDays + n

/-- Not later than the last of the `n` business days after `start`. -/
def withinBusinessDays (isBusinessDay : Date → Bool) (start event : Date) (n : Nat) : Bool :=
  dentroDeDiasUteis (porData isBusinessDay) start n event

/-! ## Art. 23 -/

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). Multimunicipal / intermunicipal plan drawn up within one year of the grant or of the management contract (last day = same day one year later). -/
def multiPlanOnTime (grantOrContract planDate : Date) : Bool :=
  planDate ≤ addYears grantOrContract 1

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 4 (vigor 1900-01-01). The opinion of the environmental authority on a municipal action plan is issued within 20 days of entering the authority. -/
def opinionOnTime (entry issued : Date) : Bool := withinDays entry issued 20

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 3 (vigor 1900-01-01). A municipal action plan may be approved only following the municipal regulation procedure preceded by the authority's opinion. -/
def municipalPlanApprovalValid (regulationProcedureFollowed opinionObtained : Bool) : Bool :=
  regulationProcedureFollowed && opinionObtained

/-! ## Art. 24 -/

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). The next evaluation of the plan must take place at the latest six years after the previous one. -/
def nextEvaluationDeadline (lastEvaluation : Date) : Date := addYears lastEvaluation 6

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). Evaluation is overdue on `today` if no evaluation took place and the six-year limit has passed. -/
def evaluationOverdue (lastEvaluation today : Date) : Bool := nextEvaluationDeadline lastEvaluation < today

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). Revision is required when the evaluation finds it necessary in view of the targets set. -/
def revisionRequired (needed : Bool) : Bool := needed

/-! ## Art. 27 -/

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 1, 3 and 4 (vigor 1900-01-01). Admissible public consultation duration in days: 20 to 40 inclusive, unless specific legislation sets another frame (then that frame, given as `specific`). -/
def consultationDurationOk (specificLawApplies : Bool) (specific : Nat → Bool) (days : Nat) : Bool :=
  if specificLawApplies then specific days else 20 ≤ days && days ≤ 40

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 1 (vigor 1900-01-01). The procedure of n.º 2 to 5 applies only when the plan is not subject to environmental assessment. -/
def consultationProcedureApplies (subjectToEnvironmentalAssessment : Bool) : Bool := !subjectToEnvironmentalAssessment

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 2, 3 (vigor 1900-01-01). Publicity of the consultation: electronic means (site of the responsible entity) and announcements in at least two successive editions of a regional newspaper. -/
def consultationPublicityOk (onEntitySite : Bool) (successiveRegionalNewspaperEditions : Nat) : Bool :=
  onEntitySite && 2 ≤ successiveRegionalNewspaperEditions

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 5 (vigor 1900-01-01). Plans of direct or indirect regional-administration responsibility must be on the Government Portal during the consultation. -/
def portalPublicationRequired (regionalAdministrationResponsible : Bool) : Bool := regionalAdministrationResponsible

/-! ## Art. 29 -/

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). The consultation report is drawn up within 10 days after the consultation. -/
def reportOnTime (consultationEnd reportDate : Date) : Bool := withinDays consultationEnd reportDate 10

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 a), b), c) (vigor 1900-01-01). Report content: a) and b) always; c) (results of art. 28 consultations) only where there are transboundary impacts. -/
def reportContentComplete (transboundaryImpacts hasMeansDescription hasObservationsAndWeighing hasTransboundaryResults : Bool) :
    Bool :=
  hasMeansDescription && hasObservationsAndWeighing && (!transboundaryImpacts || hasTransboundaryResults)

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 2 (vigor 1900-01-01). Written answer to written requests for clarification within five days after the report is concluded. -/
def answerOnTime (reportConcluded answerDate : Date) : Bool := withinDays reportConcluded answerDate 5

/-! ## Art. 33 -/

/-- Kind of waste for storage and sorting rules. `hazardous` excludes inert. -/
inductive WasteKind where
  | inert
  | nonHazardousNonInert
  | hazardous
  deriving DecidableEq, Repr

/-- Physical features of a storage / sorting area. -/
structure Area where
  covered : Bool
  paved : Bool
  fenced : Bool
  restrictedAccess : Bool
  impermeable : Bool
  drainageAndTreatment : Bool
  separatorsPresent : Bool
  weatherProtected : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 33 a) (vigor 1900-01-01). Non-hazardous waste: covered and paved area, not required for inert waste. -/
def nonHazardousAreaOk (k : WasteKind) (a : Area) : Bool :=
  match k with
  | .inert => true
  | .nonHazardousNonInert => a.covered && a.paved
  | .hazardous => true

/-- Source: DLR 29/2011/A [decreto] art. 33 c) (vigor 1900-01-01). Hazardous storage: covered, fenced, restricted access, impermeable, drainage and treatment, and separators/decanters when appropriate. -/
def hazardousStorageOk (separatorsAppropriate : Bool) (a : Area) : Bool :=
  a.covered && a.fenced && a.restrictedAccess && a.impermeable && a.drainageAndTreatment &&
    (!separatorsAppropriate || a.separatorsPresent)

/-- Source: DLR 29/2011/A [decreto] art. 33 b) (vigor 1900-01-01). Hazardous waste stored separately from non-hazardous. -/
def separationOk (k : WasteKind) (storedSeparately : Bool) : Bool :=
  k != .hazardous || storedSeparately

/-- Source: DLR 29/2011/A [decreto] art. 33 d) (vigor 1900-01-01). Liquid hazardous waste: sealed double-walled containers or containers with a retention basin, plus spill-containment equipment on site. -/
def liquidHazardousOk (doubleWall retentionBasin spillEquipment : Bool) : Bool :=
  (doubleWall || retentionBasin) && spillEquipment

/-- Source: DLR 29/2011/A [decreto] art. 33 e) (vigor 1900-01-01). Hazardous sorting area: covered, weather protected, waterproofed floor, drainage and treatment, separators when appropriate. -/
def hazardousSortingOk (separatorsAppropriate : Bool) (a : Area) : Bool :=
  a.covered && a.weatherProtected && a.impermeable && a.drainageAndTreatment &&
    (!separatorsAppropriate || a.separatorsPresent)

/-- Source: DLR 29/2011/A [decreto] art. 33 f) (vigor 1900-01-01). Every container is labelled with common name and LER code; producer, transporter and filling date are only recommended. -/
def containerLabelOk (commonName lerCode : Bool) : Bool := commonName && lerCode

/-- Source: DLR 29/2011/A [decreto] art. 33 (vigor 1900-01-01). Whole storage compliance for a kind of waste at a site where waste is stored (a, b, c, d, f); sorting areas are checked by `hazardousSortingOk`. -/
def storageCompliant (k : WasteKind) (separatorsAppropriate : Bool) (a : Area) (storedSeparately liquid doubleWall
    retentionBasin spillEquipment commonName lerCode : Bool) : Bool :=
  nonHazardousAreaOk k a && separationOk k storedSeparately &&
  (k != .hazardous || (hazardousStorageOk separatorsAppropriate a && (!liquid || liquidHazardousOk doubleWall retentionBasin spillEquipment))) &&
  containerLabelOk commonName lerCode

/-! ## Art. 38 -/

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 1 (vigor 1900-01-01). Duty to draw up and implement an internal plan for producers obliged to register in the regional waste information system. -/
def internalPlanRequired (obligedToRegister : Bool) : Bool := obligedToRegister

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Installations producing hazardous waste send the plan for approval; the authority pronounces within 30 business days. -/
def authorityOpinionOnTime (isBusinessDay : Date → Bool) (sent pronounced : Date) : Bool :=
  withinBusinessDays isBusinessDay sent pronounced 30

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). Installations producing hazardous hospital waste send the plan beforehand to the competent health department, which pronounces within 30 days. -/
def healthDepartmentOnTime (sent pronounced : Date) : Bool := withinDays sent pronounced 30

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2, 3 (vigor 1900-01-01). Which approvals are needed before the plan applies: authority if hazardous waste; also health department if hazardous hospital waste. -/
def planApprovalsNeeded (hazardous hazardousHospital : Bool) : Bool × Bool := (hazardous, hazardousHospital)

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 4 (vigor 1900-01-01). Plan available at the installation and known to all staff. -/
def planAvailabilityOk (availableOnSite knownToAllStaff : Bool) : Bool := availableOnSite && knownToAllStaff

/-! ## Art. 45 -/

/-- Hospital waste hazard groups of annex V. -/
inductive HospitalGroup where
  | I | II | III | IV
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 4, 5 (vigor 1900-01-01). Groups I and II are urban or equivalent waste; groups III and IV are hazardous. -/
def isUrbanOrEquivalent : HospitalGroup → Bool
  | .I | .II => true
  | .III | .IV => false

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 5 (vigor 1900-01-01). Groups III and IV are hazardous waste. -/
def isHazardousHospital : HospitalGroup → Bool
  | .I | .II => false
  | .III | .IV => true

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 3 (vigor 1900-01-01). The plan is submitted for approval within 90 days after the start of activity or after any change in the facilities or operation. -/
def hospitalPlanSubmittedOnTime (startOrChange submitted : Date) : Bool := withinDays startOrChange submitted 90

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 6 (vigor 1900-01-01). On-site incineration is allowed only if acceptable for waste management, foreseen in the internal plan, and authorized by the environmental authority. -/
def onSiteIncinerationAllowed (acceptable inPlan authorized : Bool) : Bool := acceptable && inPlan && authorized

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 7 (vigor 1900-01-01). Approved incineration of cytostatics (or waste containing them) only at a temperature of at least 1100 ºC. -/
def cytostaticIncinerationTempOk (celsius : Nat) : Bool := 1100 ≤ celsius

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 2 (vigor 1900-01-01). The plan names the technical person responsible. -/
def planNamesResponsible (named : Bool) : Bool := named

/-! ## Art. 47 -/

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 1 a), b), c) (vigor 1900-01-01). Container colour per group (`none` for sharp items of group IV, which need a puncture-proof container instead). -/
inductive Colour where
  | black | white | red
  deriving DecidableEq, Repr

/-- Required container: colour (if any), biohazard mark, puncture-proof. -/
structure Container where
  colour : Option Colour
  biohazardMark : Bool
  punctureProof : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 1 a), b), c) (vigor 1900-01-01). Required container for a group: I, II black; III white with visible biological-risk mark; IV red, except sharp items in puncture-proof containers. -/
def requiredContainer (g : HospitalGroup) (sharp : Bool) : Container :=
  match g with
  | .I | .II => ⟨some .black, false, false⟩
  | .III => ⟨some .white, true, false⟩
  | .IV => if sharp then ⟨none, false, true⟩ else ⟨some .red, false, false⟩

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 a) (vigor 1900-01-01). Groups I and II have their own storage place, separate from groups III and IV. -/
def separateStorageOk (g12Place g34Place : Nat) : Bool := g12Place != g34Place

/-- Storage period limits in days (minimum capacity, absolute maximum). -/
structure StorageLimits where
  capacityDays : Nat
  maxDays : Nat

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 b), n.º 3 (vigor 1900-01-01). Limits are 3 and 7 days, or the authority-approved ones (justified by producer, approved by authority after hearing the health department). -/
def storageLimits (approved : Option StorageLimits) : StorageLimits := approved.getD ⟨3, 7⟩

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 b), n.º 3 (vigor 1900-01-01). Storage of `days` of production is allowed if the place holds at least the capacity days; beyond the capacity period and up to the maximum, refrigeration is required; beyond the maximum it is not allowed. -/
def storageOk (lim : StorageLimits) (daysStored : Nat) (capacityDaysOfPlace : Nat) (refrigerated : Bool) : Bool :=
  lim.capacityDays ≤ capacityDaysOfPlace && daysStored ≤ lim.maxDays && (daysStored ≤ lim.capacityDays || refrigerated)

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 4, 5 (vigor 1900-01-01). A specific emergency plan is required if the installation handles more than 1 t per month (kilograms), or the authority requires it. -/
def emergencyPlanRequired (kgPerMonth : Nat) (authorityRequires : Bool) : Bool := 1000 < kgPerMonth || authorityRequires

/-! ## Art. 50 -/

/-- Source: DLR 29/2011/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). In public-contract construction and maintenance works, when technically feasible, at least 5 % in volume of the raw materials must be recycled or recycled-incorporating (volumes in the same unit). -/
def recycledShareOk (publicContractWork technicallyFeasible : Bool) (recycledVolume totalRawVolume : Nat) : Bool :=
  !(publicContractWork && technicallyFeasible) || 5 * totalRawVolume ≤ 100 * recycledVolume

/-! ## Art. 52 -/

/-- Contractor's duties on site. -/
structure SiteDuties where
  promotesReuse : Bool
  hasSegregationSystem : Bool
  sortsOnSite : Bool
  recordsKept : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 52 a), b), c), e) (vigor 1900-01-01). The contractor ensures reuse promotion, selective packaging system, on-site sorting and the waste register. -/
def siteDutiesOk (d : SiteDuties) : Bool := d.promotesReuse && d.hasSegregationSystem && d.sortsOnSite && d.recordsKept

/-- Source: DLR 29/2011/A [decreto] art. 52 d) (vigor 1900-01-01). Hazardous construction waste stays on site at most three months (from production; last day = same day three months later). -/
def hazardousSiteStayOk (produced removed : Date) : Bool := removed ≤ addMonths produced 3

/-! ## Art. 53 -/

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 1 (vigor 1900-01-01). The execution project must be accompanied by a waste prevention and management plan for public works contracts and concessions, and for works subject to licence or prior communication. -/
def cdPlanRequired (publicWorkOrConcession licensedOrCommunicated : Bool) : Bool := publicWorkOrConcession || licensedOrCommunicated

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 2 (vigor 1900-01-01). Private works subject to licence or prior communication: the municipality charges a bond or fee before issuing the permit. -/
def bondOrFeeCharged (privateWork licensedOrCommunicated : Bool) : Bool := privateWork && licensedOrCommunicated

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 3 (vigor 1900-01-01). The bond is returned on presentation of the delivery receipts to a licensed operator at the end of the work. -/
def bondReturned (deliveryReceiptsPresented : Bool) : Bool := deliveryReceiptsPresented

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 4 (vigor 1900-01-01). Fees go to the municipality; a bond not claimed by 30 days after completion also becomes municipal revenue. -/
def bondBecomesMunicipalRevenue (completion today : Date) (claimed : Bool) : Bool :=
  !claimed && completion.toDays + 30 < today.toDays

/-- Plan content items. `contractorIdentified` is required only after the work is awarded. -/
structure PlanContent where
  ownerIdentified : Bool
  workDescribed : Bool
  contractorIdentified : Bool
  recycledOrigin : Bool
  preventionMethod : Bool
  reuseOrigin : Bool
  wasteOriginAndDestination : Bool
  sortingMethod : Bool
  costEstimate : Bool
  cleanUpCommitment : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 5 (vigor 1900-01-01). Mandatory plan content: a), b), c) once awarded, d) i) to v), e), f). -/
def planContentComplete (awarded : Bool) (c : PlanContent) : Bool :=
  c.ownerIdentified && c.workDescribed && (!awarded || c.contractorIdentified) && c.recycledOrigin &&
  c.preventionMethod && c.reuseOrigin && c.wasteOriginAndDestination && c.sortingMethod && c.costEstimate &&
  c.cleanUpCommitment

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 6 (vigor 1900-01-01). The plan may be changed during execution by the owner on the producer's proposal (or by the design-build awardee with the owner's authorization), if duly justified. -/
def planChangeAllowed (ownerDecides designBuild ownerAuthorizes justified : Bool) : Bool :=
  justified && (if designBuild then ownerAuthorizes else ownerDecides)

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 7 (vigor 1900-01-01). Plan on site, known to all involved in the work, and complemented by copies of the road transport guides used. -/
def planOnSiteOk (onSite knownToAll guideCopiesAdded : Bool) : Bool := onSite && knownToAll && guideCopiesAdded

/-! ## Art. 54 -/

/-- Source: DLR 29/2011/A [decreto] art. 54 n.º 2 (vigor 1900-01-01). The notifier states its registration number in the regional waste information system. -/
def notifierRegistrationStated (stated : Bool) : Bool := stated

/-- Source: DLR 29/2011/A [decreto] art. 54 n.º 4 (vigor 1900-01-01). For transfers under art. 3 n.º 2 of Reg. (CE) 1013/2006, a copy of the form and of the contract is sent to the authority at the latest five days before the start. -/
def transferCopySentOnTime (transferStart sent : Date) (formCopy contractCopy : Bool) : Bool :=
  formCopy && contractCopy && sent.toDays + 5 ≤ transferStart.toDays

/-! ## Art. 55 -/

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 1 (vigor 1900-01-01). Hospital waste entering the region from medical activities and subject to prior notification and written consent needs an opinion of the health department. -/
def healthOpinionRequired (hospitalWasteIntoRegion fromMedicalActivities subjectToNotification : Bool) : Bool :=
  hospitalWasteIntoRegion && fromMedicalActivities && subjectToNotification

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 1 (vigor 1900-01-01). The opinion is issued within 15 business days of receipt of the request. -/
def healthOpinionOnTime (isBusinessDay : Date → Bool) (received issued : Date) : Bool :=
  withinBusinessDays isBusinessDay received issued 15

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 2 (vigor 1900-01-01). The authority requests the opinion within five business days after the notification is submitted. -/
def opinionRequestOnTime (isBusinessDay : Date → Bool) (notified requested : Date) : Bool :=
  withinBusinessDays isBusinessDay notified requested 5

/-- From Friday, 9 January 2026, the periods end on a Friday, and Saturday is late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (authorityOpinionOnTime util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 1, 30⟩, ⟨2026, 1, 31⟩].map (healthOpinionOnTime util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (opinionRequestOnTime util ⟨2026, 1, 9⟩) =
      [true, false] := by
  decide +kernel

/-! ## Theorems -/

/-- Business days never outnumber calendar days, so an act within `n` calendar days is within the
same number of business days. -/
theorem withinBusinessDays_of_calendar (isBD : Date → Bool) (s e : Date) (n : Nat) (hn : 0 < n)
    (h : e.toDays ≤ s.toDays + n) : withinBusinessDays isBD s e n = true := by
  have hc := List.countP_le_length (p := fun i => porData isBD (s.toDays + 1 + i))
    (l := List.range (e.toDays - 1 - s.toDays))
  rw [List.length_range] at hc
  simp only [withinBusinessDays, dentroDeDiasUteis, Law.Prazos.dentroDeUteis,
    Law.Prazos.uteisEntre, decide_eq_true_eq]
  omega

/-- Art. 38 n.º 2 versus n.º 3: the same "30" is more generous for the environmental authority (business days) than for the
health department (calendar days). -/
theorem health_calendar_implies_business (isBD : Date → Bool) (s e : Date) (h : healthDepartmentOnTime s e = true) :
    authorityOpinionOnTime isBD s e = true := by
  unfold healthDepartmentOnTime withinDays at h
  simp only [decide_eq_true_eq] at h
  exact withinBusinessDays_of_calendar isBD s e 30 (by omega) (by omega)

/-- Art. 27 n.º 3: with no specific legislation, 19 and 41 days are refused and 20 and 40 accepted. -/
theorem consultation_bounds (f : Nat → Bool) :
    consultationDurationOk false f 19 = false ∧ consultationDurationOk false f 20 = true ∧
    consultationDurationOk false f 40 = true ∧ consultationDurationOk false f 41 = false := by
  simp [consultationDurationOk]

/-- Art. 45 n.º 5: every hospital group is exactly one of "urban or equivalent" and "hazardous". -/
theorem hospital_groups_partition (g : HospitalGroup) : isUrbanOrEquivalent g = !isHazardousHospital g := by
  cases g <;> rfl

/-- Art. 47 n.º 2 b): with the default limits nothing above seven days is allowed, refrigerated or not. -/
theorem storage_over_seven_refused (cap : Nat) (r : Bool) (d : Nat) (h : 7 < d) :
    storageOk (storageLimits none) d cap r = false := by
  simp [storageOk, storageLimits, Option.getD]
  omega

/-- Art. 47 n.º 2 b): with default limits, 4 to 7 days need refrigeration (and a place sized for three days). -/
theorem storage_four_to_seven_needs_refrigeration (d : Nat) (h1 : 4 ≤ d) (h2 : d ≤ 7) (cap : Nat) :
    storageOk (storageLimits none) d cap false = false := by
  simp [storageOk, storageLimits, Option.getD]
  omega

/-- Art. 47 n.º 4: exactly 1 t per month does not require the plan by itself; 1001 kg does. -/
theorem emergency_plan_threshold :
    emergencyPlanRequired 1000 false = false ∧ emergencyPlanRequired 1001 false = true := by decide

/-- Art. 33 a): inert waste never needs the covered and paved area; other non-hazardous waste always does. -/
theorem inert_exempt_from_cover (a : Area) : nonHazardousAreaOk .inert a = true := rfl

theorem non_inert_needs_cover (a : Area) (h : nonHazardousAreaOk .nonHazardousNonInert a = true) : a.covered = true := by
  simp [nonHazardousAreaOk] at h
  exact h.1

/-- Art. 33 c): hazardous storage in the open is never compliant. -/
theorem hazardous_storage_needs_cover (sep : Bool) (a : Area) (h : hazardousStorageOk sep a = true) :
    a.covered = true := by
  simp [hazardousStorageOk] at h
  exact h.1.1.1.1.1

/-- Art. 50 n.º 3: exactly 5 % passes, just under fails. -/
theorem recycled_share_boundary :
    recycledShareOk true true 5 100 = true ∧ recycledShareOk true true 4 100 = false := by decide

/-- Art. 45 n.º 7: 1100 ºC is enough; 1099 is not. -/
theorem cytostatic_temperature_boundary :
    cytostaticIncinerationTempOk 1100 = true ∧ cytostaticIncinerationTempOk 1099 = false := by decide

/-- Art. 53 n.º 4: a bond unclaimed becomes revenue only after day 30. -/
theorem bond_revenue_boundary :
    bondBecomesMunicipalRevenue ⟨2026, 1, 1⟩ ⟨2026, 1, 31⟩ false = false ∧
    bondBecomesMunicipalRevenue ⟨2026, 1, 1⟩ ⟨2026, 2, 1⟩ false = true := by decide

/-- Art. 24: from 29 February the six-year limit falls on 28 February (clamped). -/
example : nextEvaluationDeadline ⟨2020, 2, 29⟩ = ⟨2026, 2, 28⟩ := by decide

end Law.Acts.DLR_29_2011_A.P026
