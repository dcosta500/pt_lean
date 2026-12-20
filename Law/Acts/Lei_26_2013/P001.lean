import Law.Common

/-!
# Lei n.º 26/2013 (distribuição, venda e aplicação de produtos fitofarmacêuticos), batch 001

## Articles formalized
Art. 5 (premises, manual of operating procedures, suspension), 7 (técnico responsável), 8 (operador de venda),
10 and 11 (sale and distribution records), 12 (authorisation procedure: elements, deadlines, tacit approval),
13 (validity and renewal), 16 (risk-reduction rules: beekeeper and forestry notices, annex II date), 17 (application
records), 18 (applicator habilitation), 19 (terrestrial application companies), 20 (n.º 3, records kept by the técnico
responsável), 22 (aplicador especializado), 24 (training communications and their addressee), 28 (authorisation of
public/private entities applying in urban zones), 30 (records in urban zones), 32 (urban and leisure zones: prohibited
classes, sensitive places, water buffers, slope), 37 (PAA submission), 38 (PAA approval deadlines).

## Modelling choices and readings
* Dates use `Law.Date`; "N dias" are calendar days counted from the day after the triggering event (the statute does
  not say "úteis" except in art. 38 n.º 4, where weekends are skipped and public holidays are a parameter).
* Periods in years/months are added with `shiftMonths`; a day that does not exist in the target month is clamped
  to the last day of that month.
* A "prazo" within which an authority "decide ... findo o qual, se a decisão não for proferida, há lugar a deferimento
  tácito" is modelled by `tacitLapsed`: tacit approval exists on a day strictly after the last day of the period,
  if no decision was taken within it. A late decision does not undo the tacit approval.
* "Renovável por iguais períodos": renewals are read as consecutive periods (each starts when the previous ends).
* Art. 5 n.º 4/5: the manual is due on the date six months after the entry into force (for authorisations valid at that
  date) or six months after the grant (later authorisations); from that day on, absence of an approved manual suspends
  the authorisation until approval. The entry-into-force date is a parameter (it is not in the DB text).
* Art. 7 n.º 5 and art. 8 n.º 3 ("não comprovem ter aproveitamento ... a) ... ou b)"): read as one evidence requirement
  that depends on where the holder is in the 10-year cycle: initial training before the cycle ends, update after it.
* Art. 10 n.º 1/2: the "número de identificação do aplicador especializado" is recorded "se for o caso"; from
  2015-11-26 the applicator's number is required for every sale (n.º 2).
* Art. 16 n.º 2 c): "com até 48 horas de antecedência" is read as "at least 48 hours before" (alínea d) says "com 48 horas
  de antecedência"); the literal "at most" reading is defined too (`beekeeperNoticeTimelyAtMost`) and
  `notice_readings_differ` shows where they part.
* Art. 32 n.º 6: the two conditions (a no alternatives, b phytosanitary danger) are read as cumulative (list without "ou").
  n.º 8: "com a adoção das condições descritas no rótulo, caso sejam mais restritivas" is read as attached to the 10 m
  zone only; the 5 m zone of drift-minimising equipment is not increased by the label (`waterBufferMetres`). The other
  reading, where the label applies to every zone, is `waterBufferMetresLabelEverywhere`.
  n.º 9: "declive superior a 5 %" is strict (`slope_exactly_five_percent_is_flat`).
* Art. 37 n.º 1: "antecedência mínima de 60 dias" means submission on or before the 60th day before the start.
* Facts left to judgment or outside the DB text (equivalence of credits, adequacy of equipment, availability of
  alternatives, annex contents, the entry-into-force date) are `Bool`/`Date` parameters.

## Findings
* `paa_deadlines_leave_no_room`: depends on the reading. Art. 37 n.º 1 requires the PAA «com a
  antecedência mínima de 60 dias» before the treatments start. The statutory maxima of art. 37 n.º 5
  (30 days, DRAP) and art. 38 n.ºs 1 and 2 (15 + 15 days, opinions and then decision, «Findo o prazo
  referido no número anterior») already add up to 60 days, before the two working days of art. 38
  n.º 4 to notify and before DGAV's own evaluation, which has no deadline.
  - the 60 days are meant to be enough for the procedure: if every authority uses its whole period,
    the decision is notified after the planned start;
  - the 60 days are a minimum and the periods of the authorities are maxima: they may decide
    earlier, or the party may submit earlier, and the treatments wait for the decision. No defect.

## Left out
Art. 5 n.º 6 and art. 19 n.º 7 / art. 28 n.º 3 (content of other legislation), art. 16 n.º 1 a)-e), n.º 2 a)-b) and n.º 3
(good practice, preferences, equipment: open-textured), art. 20 n.º 1-2 (duties "zelar por..."), art. 24 n.º 1-3 and 7-8
(regulation by portaria), art. 32 n.º 4 preferences.
-/

namespace Law.Acts.Lei_26_2013.P001

open Law

/-! ## Helpers -/

/-- Adds `k` months (negative allowed); the day is clamped to the length of the target month. -/
def shiftMonths (t : Date) (k : Int) : Date :=
  let n : Int := (t.y : Int) * 12 + ((t.m : Int) - 1) + k
  let y := (n / 12).toNat
  let m := (n % 12).toNat + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtracts `k` calendar days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- A day that is not a weekend and not a holiday (holidays are a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- Next working day strictly after `t` (searching at most `fuel` days). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | f + 1 => if isWorkingDay holiday (t.addDays 1) then t.addDays 1 else nextWorkingDay holiday (t.addDays 1) f

/-- `n` working days after `t`. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addWorkingDays holiday (nextWorkingDay holiday t 400) n

/-- Tacit approval: the period of `days` days from `start` has ended before `today` and no decision was taken within it. -/
def tacitLapsed (start : Date) (days : Nat) (decided : Option Date) (today : Date) : Bool :=
  let dl := start.addDays days
  decide (dl < today) && (match decided with | none => true | some d => decide (dl < d))

/-- A record made on `recorded` must still be kept on `today` when the minimum retention is `years` years. -/
def withinMinimumRetention (recorded : Date) (years : Nat) (today : Date) : Bool :=
  decide (today ≤ shiftMonths recorded (12 * years))

/-- The other authorities to be informed when one is chosen among all those involved. -/
def othersToInform (chosen : Nat) (involved : List Nat) : List Nat :=
  (involved.filter (· ≠ chosen)).eraseDups

/-! ## Art. 5 -/

/-- Premises of a distributor or point of sale. -/
structure Premises where
  exclusivelyForPlantProtectionProducts : Bool
  conditionsAuthorisedByLaw : Bool
  meetsAnnexIPartA : Bool
  meetsOtherLegislation : Bool

/-- Source: Lei 26/2013 [decreto] art. 5 n.º 1 (vigor 2019-11-30). Storage and sale only in premises used exclusively for these products and on the conditions authorised by law; n.º 2 premises designed as annex I part A; n.º 6 other legislation. -/
def premisesCompliant (p : Premises) : Bool :=
  p.exclusivelyForPlantProtectionProducts && p.conditionsAuthorisedByLaw && p.meetsAnnexIPartA && p.meetsOtherLegislation

/-- How an authorisation of exercise of activity came about. -/
inductive AuthOrigin
  | validAtEntryIntoForce
  | grantedAfter (grant : Date)

/-- Source: Lei 26/2013 [decreto] art. 5 n.º 4 (vigor 2019-11-30). The manual is mandatory six months after entry into force (authorisations valid then) or six months after the grant (later authorisations). -/
def manualDueDate (entryIntoForce : Date) : AuthOrigin → Date
  | .validAtEntryIntoForce => shiftMonths entryIntoForce 6
  | .grantedAfter g => shiftMonths g 6

/-- Source: Lei 26/2013 [decreto] art. 5 n.º 5 (vigor 2019-11-30). From the due date and until the manual is approved, the authorisations are suspended. -/
def authorisationSuspended (due : Date) (manualApprovedOn : Option Date) (today : Date) : Bool :=
  decide (due ≤ today) && (match manualApprovedOn with | none => true | some a => decide (today < a))

theorem not_suspended_before_due (due : Date) (a : Option Date) (today : Date) (h : today < due) :
    authorisationSuspended due a today = false := by
  have : ¬ (due ≤ today) := fun h2 => absurd h (Nat.not_lt.mpr h2)
  simp [authorisationSuspended, this]

theorem approval_lifts_suspension (due : Date) (approved today : Date) (h : approved ≤ today) :
    authorisationSuspended due (some approved) today = false := by
  have : ¬ (today < approved) := Nat.not_lt.mpr h
  simp [authorisationSuspended, this]

/-! ## Art. 7 -/

/-- Applicant for habilitation as técnico responsável. -/
structure TechnicianApplicant where
  higherDegreeInAgrarianSciences : Bool
  passedFinalTrainingAssessment : Bool
  creditsEquivalentToTraining : Bool
  creditsCompletedOn : Option Date

/-- Credits count if they are equivalent to the training and were completed less than 10 years before the request. -/
def creditsQualify (a : TechnicianApplicant) (request : Date) : Bool :=
  a.creditsEquivalentToTraining && (match a.creditsCompletedOn with
    | none => false
    | some d => decide (request < shiftMonths d 120))

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Both cumulative requirements: higher degree in agrarian sciences and training passed (or equivalent recent credits). -/
def technicianMayApply (a : TechnicianApplicant) (request : Date) : Bool :=
  a.higherDegreeInAgrarianSciences && (a.passedFinalTrainingAssessment || creditsQualify a request)

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Valid for 10 years, renewable for equal periods; expiry of the period that contains the habilitation after `renewals` renewals. -/
def technicianExpiry (habilitation : Date) (renewals : Nat) : Date :=
  shiftMonths habilitation (120 * (renewals + 1))

/-- The date from which the n.º 5 cancellation rule applies. -/
def cancellationCutoff : Date := ⟨2015, 11, 26⟩

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 5 (vigor 1900-01-01). From 2015-11-26 the habilitation is cancelled without proof of the training (before 10 years from the last habilitation or renewal) or of its update (after them). -/
def technicianCancelledByN5 (today lastHabilitationOrRenewal : Date) (passedTraining passedUpdate : Bool) : Bool :=
  decide (cancellationCutoff ≤ today) &&
    !(if shiftMonths lastHabilitationOrRenewal 120 ≤ today then passedUpdate else passedTraining)

theorem technician_not_cancelled_before_cutoff (today last : Date) (t u : Bool) (h : today < cancellationCutoff) :
    technicianCancelledByN5 today last t u = false := by
  have : ¬ (cancellationCutoff ≤ today) := fun h2 => absurd h (Nat.not_lt.mpr h2)
  simp [technicianCancelledByN5, this]

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 6 (vigor 1900-01-01). DGAV decides within 10 days of receipt; if it has not, the request is tacitly granted. -/
def technicianTacitlyGranted (receipt : Date) (decided : Option Date) (today : Date) : Bool :=
  tacitLapsed receipt 10 decided today

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 7 (vigor 1900-01-01). The Director-General may cancel the habilitation only on failure to fulfil the duties of the law (without prejudice to fines). -/
def technicianCancellationPermitted (dutiesBreached : Bool) : Bool := dutiesBreached

/-- Source: Lei 26/2013 [decreto] art. 7 n.º 9 (vigor 1900-01-01). A citizen of another EU/EEA State needs only a prior notification to DGAV with proof of training obtained under Directive 2009/128/CE. -/
def technicianEuNotificationComplete (hasProofOfTrainingInOriginState : Bool) : Bool := hasProofOfTrainingInOriginState

/-! ## Art. 8 -/

/-- Source: Lei 26/2013 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Eligible: holder of a certificate of passing the final assessment of the sale-operator training. -/
def saleOperatorMayApply (hasCertificate : Bool) : Bool := hasCertificate

/-- Source: Lei 26/2013 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Valid for 10 years, renewable for equal periods. -/
def saleOperatorExpiry (habilitation : Date) (renewals : Nat) : Date :=
  shiftMonths habilitation (120 * (renewals + 1))

/-- The update training must be taken in the year before expiry. -/
def inLastYearBefore (expiry d : Date) : Bool := decide (shiftMonths expiry (-12) ≤ d) && decide (d ≤ expiry)

/-- Source: Lei 26/2013 [decreto] art. 8 n.º 3 (vigor 1900-01-01). From 2015-11-26 cancelled if there is no proof of the training or, once the period ends, of an update taken in the year before its expiry. -/
def saleOperatorCancelledByN3 (today expiry : Date) (passedTraining : Bool) (updateDate : Option Date) : Bool :=
  decide (cancellationCutoff ≤ today) &&
    !(if expiry ≤ today then (match updateDate with | none => false | some u => inLastYearBefore expiry u) else passedTraining)

/-- Source: Lei 26/2013 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The DRAP of the training area decides within 10 days of receipt; silence is tacit approval. -/
def saleOperatorTacitlyGranted (receipt : Date) (decided : Option Date) (today : Date) : Bool :=
  tacitLapsed receipt 10 decided today

/-- Source: Lei 26/2013 [decreto] art. 8 n.º 6 (vigor 1900-01-01). An EU/EEA citizen presents only a prior notification to the DRAP with proof of training in the origin State. -/
def saleOperatorEuNotificationComplete (hasProofOfTrainingInOriginState : Bool) : Bool := hasProofOfTrainingInOriginState

/-! ## Art. 10 and 11 -/

/-- What the seller has recorded for a sale. -/
structure SaleRecord where
  authorisationNumber : Bool
  date : Bool
  buyerName : Bool
  commercialName : Bool
  saleAuthorisationNumber : Bool
  quantity : Bool
  lot : Bool
  specialisedApplicatorId : Bool
  applicatorId : Bool

/-- Source: Lei 26/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Content of the sale record (specialised applicator id if the buyer is one) and, from 2015-11-26, also the applicator's number (n.º 2). -/
def saleRecordComplete (saleDate : Date) (buyerIsSpecialisedApplicator : Bool) (r : SaleRecord) : Bool :=
  r.authorisationNumber && r.date && r.buyerName && r.commercialName && r.saleAuthorisationNumber && r.quantity &&
    r.lot && (!buyerIsSpecialisedApplicator || r.specialisedApplicatorId) &&
    (decide (saleDate < cancellationCutoff) || r.applicatorId)

theorem applicator_id_required_from_cutoff (d : Date) (b : Bool) (r : SaleRecord)
    (hd : cancellationCutoff ≤ d) (h : saleRecordComplete d b r = true) : r.applicatorId = true := by
  have : ¬ (d < cancellationCutoff) := Nat.not_lt.mpr hd
  simp [saleRecordComplete, this] at h
  exact h.2

/-- What a seller or distributor records about products received from a distribution service provider. -/
structure SupplyRecord where
  supplyDate : Bool
  distributorId : Bool
  commercialName : Bool
  saleAuthorisationNumber : Bool
  quantity : Bool
  lot : Bool
  originWarehouse : Bool

/-- Source: Lei 26/2013 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Sales points must also record products supplied by distribution service providers (date, distributor, name, authorisation number, quantities, lots, warehouse). -/
def supplyRecordCompleteForSale (r : SupplyRecord) : Bool :=
  r.supplyDate && r.distributorId && r.commercialName && r.saleAuthorisationNumber && r.quantity && r.lot && r.originWarehouse

/-- Source: Lei 26/2013 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Sales points keep the records for at least five years. -/
def saleRecordsMustBeKept (recorded today : Date) : Bool := withinMinimumRetention recorded 5 today

/-- What the distributor records on a distribution. -/
structure DistributionRecord where
  ownAuthorisationNumber : Bool
  date : Bool
  recipientName : Bool
  recipientAuthorisationNumber : Bool
  commercialName : Bool
  saleAuthorisationNumber : Bool
  quantity : Bool
  lot : Bool

/-- Source: Lei 26/2013 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Content of the distribution record. -/
def distributionRecordComplete (r : DistributionRecord) : Bool :=
  r.ownAuthorisationNumber && r.date && r.recipientName && r.recipientAuthorisationNumber && r.commercialName &&
    r.saleAuthorisationNumber && r.quantity && r.lot

/-- Source: Lei 26/2013 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Distributors must also record products supplied by distribution service providers (same elements as art. 10 n.º 3). -/
def supplyRecordCompleteForDistributor (r : SupplyRecord) : Bool :=
  r.supplyDate && r.distributorId && r.commercialName && r.saleAuthorisationNumber && r.quantity && r.lot && r.originWarehouse

/-- Source: Lei 26/2013 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Distributors keep the records for at least five years. -/
def distributionRecordsMustBeKept (recorded today : Date) : Bool := withinMinimumRetention recorded 5 today

/-! ## Art. 12 -/

/-- The elements of the authorisation request (art. 12 n.º 2 a) to e)). -/
structure DistributionRequestElements where
  identification : Bool
  locationOfPremisesMeetingArt5 : Bool
  technicianDeclarationAndProof : Bool
  saleOperatorsAndProof : Bool
  usePermitDeclaration : Bool

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The request must come with all five elements a) to e). -/
def distributionRequestInstructed (e : DistributionRequestElements) : Bool :=
  e.identification && e.locationOfPremisesMeetingArt5 && e.technicianDeclarationAndProof && e.saleOperatorsAndProof &&
    e.usePermitDeclaration

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 4 (vigor 1900-01-01). DRAP sends its report with an opinion to DGAV within 20 days; n.º 5: the period is suspended until all elements are delivered, so it starts on the day the request is fully instructed. -/
def drapReportDue (fullyInstructedOn : Date) : Date := fullyInstructedOn.addDays 20

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 6 (vigor 1900-01-01). DGAV decides within 10 days after receiving the report. -/
def dgavDecisionDue (reportReceived : Date) : Date := reportReceived.addDays 10

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Tacit approval after 45 days from presentation of the request instructed under n.º 2 without a decision (the n.º 5 suspension means the count starts once instructed). -/
def distributionTacitlyApproved (fullyInstructedOn : Option Date) (decided : Option Date) (today : Date) : Bool :=
  match fullyInstructedOn with
  | none => false
  | some s => tacitLapsed s 45 decided today

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 9 (vigor 1900-01-01). On tacit approval, a copy of the request with proof of submission to DRAP and of payment of the fees counts as authorisation. -/
def tacitCopyActsAsAuthorisation (tacitlyApproved proofOfSubmission proofOfFeePayment : Bool) : Bool :=
  tacitlyApproved && proofOfSubmission && proofOfFeePayment

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 8 (vigor 1900-01-01). One authorisation per sales point and per warehouse. -/
def authorisationsToIssue (salesPoints warehouses : Nat) : Nat := salesPoints + warehouses

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 10 (vigor 1900-01-01). Any change of the elements (including a new technician or premises) must be communicated to the DRAP before it takes effect. -/
def changeCommunicatedInTime (communicated changeEffective : Date) : Bool := decide (communicated < changeEffective)

/-- Source: Lei 26/2013 [decreto] art. 12 n.º 12 (vigor 1900-01-01). Authorisations granted up to entry into force cannot be transferred unless the art. 12 requirements (including annex I part A) are met. -/
def transferOfTitlePermitted (grantedUpToEntryIntoForce requirementsMet : Bool) : Bool :=
  !grantedUpToEntryIntoForce || requirementsMet

/-- If DRAP uses all its time (here: reports on day 40 after instruction), tacit approval (day 46) arises while
DGAV's own 10-day period (until day 50) is still running. -/
theorem tacit_approval_can_precede_dgav_deadline :
    let s : Date := ⟨2027, 1, 1⟩
    let report := s.addDays 40
    distributionTacitlyApproved (some s) none (s.addDays 46) = true ∧
      decide (s.addDays 46 ≤ dgavDecisionDue report) = true := by decide

/-! ## Art. 13 -/

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Valid 10 years from the grant (n.º 2 for those valid at entry into force), renewable for equal periods; expiry after `renewals` renewals. -/
def authorisationExpiry (grant : Date) (renewals : Nat) : Date := shiftMonths grant (120 * (renewals + 1))

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 3 (vigor 1900-01-01). DRAP must start the renewal ex officio, with an inspection, at least six months before expiry: latest start date. -/
def renewalLatestStart (expiry : Date) : Date := shiftMonths expiry (-6)

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 4 (vigor 1900-01-01). DRAP's favourable opinion within 20 days after the inspection. -/
def renewalOpinionDue (inspection : Date) : Date := inspection.addDays 20

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 4 (vigor 1900-01-01). DGAV decides within 10 days (of the opinion); silence is tacit approval. -/
def renewalTacitlyApproved (opinionDate : Date) (decided : Option Date) (today : Date) : Bool :=
  tacitLapsed opinionDate 10 decided today

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 6 (vigor 1900-01-01). If no inspection took place by the expiry date for a reason not attributable to the holder, the authorisation is renewed automatically. -/
def renewedAutomatically (inspectionDone notAttributableToHolder : Bool) (expiry today : Date) : Bool :=
  decide (expiry ≤ today) && !inspectionDone && notAttributableToHolder

/-- Source: Lei 26/2013 [decreto] art. 13 n.º 7 (vigor 1900-01-01). The Director-General may cancel only for breach of the duties in the law. -/
def authorisationCancellationPermitted (dutiesBreached : Bool) : Bool := dutiesBreached

theorem no_automatic_renewal_if_inspected (a : Bool) (e t : Date) :
    renewedAutomatically true a e t = false := by simp [renewedAutomatically]

/-! ## Art. 16 -/

/-- Source: Lei 26/2013 [decreto] art. 16 n.º 1 f) (vigor 2019-11-30). From 2014-01-01 the professional user must consider the integrated protection principles of annex II. -/
def annexIIPrinciplesApply (date : Date) : Bool := decide (⟨2014, 1, 1⟩ ≤ date)

/-- Source: Lei 26/2013 [decreto] art. 16 n.º 2 c) (vigor 2019-11-30). A beekeeper with an apiary under 1500 m from a treated crop may ask for prior notice (copy to DRAP); then, absent a proven phytosanitary emergency, the applicator must notify intended use of products dangerous to bees. -/
def beekeeperNoticeRequired (apiaryDistanceMetres : Nat) (requested copiedToDrap emergency productDangerousToBees : Bool) : Bool :=
  decide (apiaryDistanceMetres < 1500) && requested && copiedToDrap && !emergency && productDangerousToBees

/-- Source: Lei 26/2013 [decreto] art. 16 n.º 2 c) (vigor 2019-11-30). "Com até 48 horas de antecedência" read as: notice at least 48 hours before. -/
def beekeeperNoticeTimely (hoursBefore : Nat) : Bool := decide (48 ≤ hoursBefore)

/-- Source: Lei 26/2013 [decreto] art. 16 n.º 2 c) (vigor 2019-11-30). The literal reading "up to 48 hours before" (at most). -/
def beekeeperNoticeTimelyAtMost (hoursBefore : Nat) : Bool := decide (hoursBefore ≤ 48)

theorem notice_readings_differ : beekeeperNoticeTimely 100 = true ∧ beekeeperNoticeTimelyAtMost 100 = false ∧
    beekeeperNoticeTimely 10 = false ∧ beekeeperNoticeTimelyAtMost 10 = true := by decide

/-- Source: Lei 26/2013 [decreto] art. 16 n.º 2 d) e e) (vigor 2019-11-30). Forestry producers must notify, without being asked, the DRAP, ICNF and beekeeper federations 48 hours ahead of applying such a product, with the product and label precautions. -/
def forestryNoticeValid (productDangerousToBees : Bool) (notifiedDrap notifiedIcnf notifiedFederations : Bool)
    (hoursBefore : Nat) (hasProductAndPrecautions : Bool) : Bool :=
  !productDangerousToBees ||
    (notifiedDrap && notifiedIcnf && notifiedFederations && decide (48 ≤ hoursBefore) && hasProductAndPrecautions)

/-! ## Art. 17, 20 n.º 3 and 30 -/

/-- What an applicator records about a treatment (art. 17). -/
structure TreatmentRecord where
  commercialName : Bool
  saleAuthorisationNumber : Bool
  sellerNameAndNumber : Bool
  date : Bool
  doseOrConcentrationAndVolume : Bool
  area : Bool
  cropsAndEnemyOrPurpose : Bool

/-- Source: Lei 26/2013 [decreto] art. 17 (vigor 1900-01-01). Content of the treatment record that every applicator must make. -/
def treatmentRecordComplete (r : TreatmentRecord) : Bool :=
  r.commercialName && r.saleAuthorisationNumber && r.sellerNameAndNumber && r.date && r.doseOrConcentrationAndVolume &&
    r.area && r.cropsAndEnemyOrPurpose

/-- Source: Lei 26/2013 [decreto] art. 17 (vigor 1900-01-01). The record is kept for at least three years. -/
def treatmentRecordMustBeKept (treatment today : Date) : Bool := withinMinimumRetention treatment 3 today

/-- Source: Lei 26/2013 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The técnico responsável ensures records of all treatments (art. 17 elements), kept with the employer for at least three years. -/
def employerRecordsMustBeKept (treatment today : Date) : Bool := withinMinimumRetention treatment 3 today

/-- Source: Lei 26/2013 [decreto] art. 30 (vigor 1900-01-01). Records of treatments in urban zones, leisure zones and roads (art. 17 elements) are kept by the responsible entity for at least three years. -/
def urbanRecordsMustBeKept (treatment today : Date) : Bool := withinMinimumRetention treatment 3 today

/-! ## Art. 18 -/

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 1 (vigor 2026-06-27). From 2015-11-26 an applicator must hold a habilitation shown by the training certificate or by agricultural higher/technical training. -/
def applicatorHabilitated (date : Date) (trainingCertificate agriculturalQualification : Bool) : Bool :=
  decide (date < cancellationCutoff) || trainingCertificate || agriculturalQualification

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 5 (vigor 2026-06-27). Valid for 15 years, renewable for equal periods (n.º 6: counted from the date of habilitation for those already habilitated). -/
def applicatorExpiry (habilitation : Date) (renewals : Nat) : Date := shiftMonths habilitation (180 * (renewals + 1))

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 7 (vigor 2026-06-27). Renewal requires the update training passed during the last year before expiry. -/
def applicatorRenewalAllowed (expiry : Date) (updateDate : Option Date) : Bool :=
  match updateDate with | none => false | some u => inLastYearBefore expiry u

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 8 (vigor 2026-06-27). Alternative route: an applicator aged over 65 at entry into force may pass a knowledge test instead of the training. -/
def ageExemptionApplies (ageAtEntryIntoForce : Nat) (passedKnowledgeTest : Bool) : Bool :=
  decide (65 < ageAtEntryIntoForce) && passedKnowledgeTest

theorem age_65_is_not_exempt : ageExemptionApplies 65 true = false ∧ ageExemptionApplies 66 true = true := by decide

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 9 (vigor 2026-06-27). The age-based habilitation is valid 15 years and renewed only after a new knowledge test taken in the last year before expiry. -/
def ageBasedRenewalAllowed (expiry : Date) (testDate : Option Date) : Bool := applicatorRenewalAllowed expiry testDate

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 3 e 4 (vigor 2026-06-27). The request goes to the DRAP of the training area (route a) or of the area where the applicant mainly intends to work (route b). -/
def habilitationRequestDrap (viaTraining : Bool) (trainingArea mainActivityArea : Nat) : Nat :=
  if viaTraining then trainingArea else mainActivityArea

/-- Source: Lei 26/2013 [decreto] art. 18 n.º 10 (vigor 2026-06-27). An EU/EEA citizen presents only a prior notification to the DRAP with proof of the training in the origin State. -/
def applicatorEuNotificationComplete (hasProofOfTrainingInOriginState : Bool) : Bool := hasProofOfTrainingInOriginState

/-! ## Art. 19 -/

/-- Conditions of art. 19 n.º 1. -/
structure TerrestrialCompany where
  premisesMeetArt5N1N2 : Bool
  appropriateEquipment : Bool
  technicianHabilitatedArt7 : Bool
  habilitatedApplicators : Bool
  validInsurance : Bool
  equivalentGuarantee : Bool

/-- Source: Lei 26/2013 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Authorised if premises and equipment, a habilitated technician, habilitated applicators and valid insurance (or equivalent guarantee) are proved. -/
def terrestrialCompanyAuthorisable (c : TerrestrialCompany) : Bool :=
  c.premisesMeetArt5N1N2 && c.appropriateEquipment && c.technicianHabilitatedArt7 && c.habilitatedApplicators &&
    (c.validInsurance || c.equivalentGuarantee)

/-- Elements accompanying the request of art. 19 n.º 3. -/
structure TerrestrialRequestElements where
  identification : Bool
  premisesLocation : Bool
  technicianDeclarationAndProof : Bool
  applicatorsAndProofs : Bool
  equipmentList : Bool
  typeOfApplications : Bool
  insurancePolicyCopy : Bool
  usePermitDeclaration : Bool

/-- Source: Lei 26/2013 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The request must come with all eight elements a) to h). -/
def terrestrialRequestInstructed (e : TerrestrialRequestElements) : Bool :=
  e.identification && e.premisesLocation && e.technicianDeclarationAndProof && e.applicatorsAndProofs && e.equipmentList &&
    e.typeOfApplications && e.insurancePolicyCopy && e.usePermitDeclaration

/-- Source: Lei 26/2013 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Procedure of art. 12 n.º 4 to 9 and 11 applies: tacit approval after 45 days from the instructed request. -/
def terrestrialTacitlyApproved (fullyInstructedOn : Option Date) (decided : Option Date) (today : Date) : Bool :=
  distributionTacitlyApproved fullyInstructedOn decided today

/-- Source: Lei 26/2013 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Valid for 10 years, renewable for equal periods (art. 13 n.º 2 to 7). -/
def terrestrialExpiry (grant : Date) (renewals : Nat) : Date := authorisationExpiry grant renewals

/-! ## Art. 22 -/

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The request needs the certificates of both the specialised application training and the application training. -/
def specialisedRequestInstructed (specialisedCertificate applicationCertificate : Bool) : Bool :=
  specialisedCertificate && applicationCertificate

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). DGAV decides within 10 days of receipt; silence is tacit approval. -/
def specialisedTacitlyGranted (receipt : Date) (decided : Option Date) (today : Date) : Bool :=
  tacitLapsed receipt 10 decided today

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The habilitation only covers the product or product group the training dealt with. -/
def specialisedCovers (trainedGroups : List Nat) (productGroup : Nat) : Bool := trainedGroups.contains productGroup

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Valid for 10 years, renewable for equal periods. -/
def specialisedExpiry (habilitation : Date) (renewals : Nat) : Date := shiftMonths habilitation (120 * (renewals + 1))

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Renewal needs the update certificate for the training taken in the year before expiry. -/
def specialisedRenewalAllowed (expiry : Date) (updateDate : Option Date) : Bool :=
  match updateDate with | none => false | some u => inLastYearBefore expiry u

/-- Source: Lei 26/2013 [decreto] art. 22 n.º 6 (vigor 1900-01-01). An EU/EEA citizen presents only a prior notification to DGAV with proof of the training in the origin State. -/
def specialisedEuNotificationComplete (hasProofOfTrainingInOriginState : Bool) : Bool := hasProofOfTrainingInOriginState

/-! ## Art. 24 -/

/-- Courses whose prior communication art. 24 requires. -/
inductive Course
  | technicianDistributionCommercialisationApplication
  | specialisedApplication
  | saleOperator
  | applicator

/-- Receiving authority. -/
inductive Authority
  | dgav
  | drap
  deriving DecidableEq

/-- Source: Lei 26/2013 [decreto] art. 24 n.º 5 e 6 (vigor 1900-01-01). Technician and specialised-application courses are communicated to DGAV; sale-operator and applicator courses to the territorially competent DRAP. -/
def communicationAddressee : Course → Authority
  | .technicianDistributionCommercialisationApplication => .dgav
  | .specialisedApplication => .dgav
  | .saleOperator => .drap
  | .applicator => .drap

/-- Source: Lei 26/2013 [decreto] art. 24 n.º 5 e 6 (vigor 1900-01-01). The communication must be made before the course, to the right authority. -/
def courseCommunicationValid (c : Course) (to : Authority) (communicated courseStart : Date) : Bool :=
  decide (to = communicationAddressee c) && decide (communicated < courseStart)

/-- Source: Lei 26/2013 [decreto] art. 24 n.º 4 (vigor 1900-01-01). DGAV communicates a certification of a training entity, express or tacit, to the central vocational training service within 10 days. -/
def certificationCommunicationDue (certified : Date) : Date := certified.addDays 10

/-! ## Art. 28 -/

/-- Elements of art. 28 n.º 3. -/
structure EntityRequestElements where
  identification : Bool
  applicationServices : Bool
  storageLocation : Bool
  technicianDeclarationAndProof : Bool
  applicatorsAndProofs : Bool
  equipmentList : Bool
  typeOfApplications : Bool

/-- Source: Lei 26/2013 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The request must come with all seven elements a) to g). -/
def entityRequestInstructed (e : EntityRequestElements) : Bool :=
  e.identification && e.applicationServices && e.storageLocation && e.technicianDeclarationAndProof && e.applicatorsAndProofs &&
    e.equipmentList && e.typeOfApplications

/-- Source: Lei 26/2013 [decreto] art. 28 n.º 1 e 2 (vigor 1900-01-01). The request goes to the competent DRAP; the other DRAPs of the areas where services act or have warehouses are informed. -/
def entityDrapsToInform (competentDrap : Nat) (areasOfServicesAndWarehouses : List Nat) : List Nat :=
  othersToInform competentDrap areasOfServicesAndWarehouses

/-- Source: Lei 26/2013 [decreto] art. 28 n.º 4 (vigor 1900-01-01). Art. 12 n.º 4 to 9 and 11 apply: tacit approval after 45 days from the instructed request. -/
def entityTacitlyApproved (fullyInstructedOn : Option Date) (decided : Option Date) (today : Date) : Bool :=
  distributionTacitlyApproved fullyInstructedOn decided today

/-- Source: Lei 26/2013 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Valid for 10 years, renewable for equal periods (art. 13 n.º 2 to 7). -/
def entityExpiry (grant : Date) (renewals : Nat) : Date := authorisationExpiry grant renewals

/-! ## Art. 32 -/

/-- Classification of a product (Decreto-Lei n.º 82/2003). -/
inductive Classification
  | veryToxic
  | toxic
  | sensitising
  | corrosive
  | other

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 1 (vigor 2017-06-22). In urban and leisure zones products classified T+, T, Xi or C are prohibited. -/
def prohibitedClassification : Classification → Bool
  | .other => false
  | _ => true

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 1 e 2 (vigor 2017-06-22). Prohibition does not apply if authorised under art. 53 of Regulation 1107/2009 against an unforeseeable danger that no other means can fight. -/
def urbanApplicationAllowed (c : Classification) (art53EmergencyAuthorisation : Bool) : Bool :=
  !prohibitedClassification c || art53EmergencyAuthorisation

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 3 (vigor 2017-06-22). In urban and leisure zones these products are used only if there is no viable alternative. -/
def urbanUseJustified (viableAlternativeExists : Bool) : Bool := !viableAlternativeExists

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 4 e) (vigor 2017-06-22). Visible notices must be posted beforehand; re-entry follows the label interval, or at least until the spray dries when the label has none. -/
def reentryAllowed (noticesPostedBeforehand : Bool) (labelIntervalElapsed : Option Bool) (sprayDry : Bool) : Bool :=
  noticesPostedBeforehand && (match labelIntervalElapsed with | some e => e | none => sprayDry)

/-- Places listed in art. 32 n.º 5. -/
inductive Place
  | kindergarten
  | proximityGardenOrPark
  | campsite
  | healthCareFacility
  | elderResidence
  | school (agrarianSciencesTraining : Bool)
  | otherPlace

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 5 (vigor 2017-06-22). Places where treatments are not permitted: kindergartens, urban gardens/parks, campsites, health facilities, elder residences, schools (not those for agrarian sciences). -/
def restrictedPlace : Place → Bool
  | .school agr => !agr
  | .otherPlace => false
  | _ => true

/-- Request to treat in a restricted place (art. 32 n.º 6 and 7). -/
structure SensitiveRequest where
  place : Place
  classification : Classification
  art53Authorisation : Bool
  noAlternativeProved : Bool
  phytosanitaryDangerToAgricultureForestOrNature : Bool
  dgavAuthorised : Bool

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 5 a 7 (vigor 2017-06-22). In restricted places the treatment is allowed only with DGAV authorisation, proof of no alternative and a phytosanitary danger (read as cumulative), and without breaching n.º 1. -/
def sensitiveTreatmentAllowed (r : SensitiveRequest) : Bool :=
  !restrictedPlace r.place ||
    (r.noAlternativeProved && r.phytosanitaryDangerToAgricultureForestOrNature && r.dgavAuthorised &&
      urbanApplicationAllowed r.classification r.art53Authorisation)

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 7 e 11 (vigor 2017-06-22). DGAV decides, unless it has delegated the final decision to the DRAP that received the request. -/
def sensitiveDecisionAuthority (delegatedToDrap : Bool) : Authority := if delegatedToDrap then .drap else .dgav

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 9 (vigor 2017-06-22). Slope (milli-percent) strictly above 5 %. -/
def steepSlope (slope : Rate) : Bool := decide (5000 < slope)

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 8 e 9 (vigor 2017-06-22). Untreated zone (metres) beside watercourses; `none` means application is not allowed. Flat: 10 m (or the label's, if stricter), 5 m with drift-minimising equipment; steep: only with such equipment, 10 m. -/
def waterBufferMetres (slope : Rate) (driftMinimising : Bool) (labelMetres : Option Nat) : Option Nat :=
  if steepSlope slope then (if driftMinimising then some 10 else none)
  else if driftMinimising then some 5 else some (max 10 (labelMetres.getD 0))

/-- Source: Lei 26/2013 [decreto] art. 32 n.º 8 e 9 (vigor 2017-06-22). Other reading: the label's conditions, when stricter, apply to every zone. -/
def waterBufferMetresLabelEverywhere (slope : Rate) (driftMinimising : Bool) (labelMetres : Option Nat) : Option Nat :=
  (waterBufferMetres slope driftMinimising labelMetres).map (max (labelMetres.getD 0))

theorem slope_exactly_five_percent_is_flat : steepSlope 5000 = false ∧ steepSlope 5001 = true := by decide

theorem steep_slope_without_equipment_forbidden (s : Rate) (l : Option Nat) (h : steepSlope s = true) :
    waterBufferMetres s false l = none := by simp [waterBufferMetres, h]

theorem steep_slope_stricter_than_flat_with_equipment (l : Option Nat) :
    waterBufferMetres 6000 true l = some 10 ∧ waterBufferMetres 0 true l = some 5 := by
  constructor <;> simp [waterBufferMetres, steepSlope]

theorem buffer_readings_differ :
    waterBufferMetres 0 true (some 20) = some 5 ∧ waterBufferMetresLabelEverywhere 0 true (some 20) = some 20 := by
  decide

/-! ## Art. 37 and 38 -/

/-- Source: Lei 26/2013 [decreto] art. 37 n.º 1 (vigor 1900-01-01). The PAA is submitted to the DRAP at least 60 days before the planned start of the treatments: latest date. -/
def paaLatestSubmission (plannedStart : Date) : Date := subDays plannedStart 60

/-- Source: Lei 26/2013 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Submission on or before the latest date. -/
def paaSubmittedInTime (submitted plannedStart : Date) : Bool := decide (submitted ≤ paaLatestSubmission plannedStart)

/-- Source: Lei 26/2013 [decreto] art. 37 n.º 3 (vigor 1900-01-01). If several DRAPs are responsible, one receives the PAA and informs the others. -/
def paaDrapsToInform (receiving : Nat) (involved : List Nat) : List Nat := othersToInform receiving involved

/-- Source: Lei 26/2013 [decreto] art. 37 n.º 5 (vigor 1900-01-01). The DRAP sends the PAA with its opinion to DGAV within 30 days of receiving it. -/
def drapOpinionOnPaaDue (received : Date) : Date := received.addDays 30

/-- Source: Lei 26/2013 [decreto] art. 38 n.º 1 (vigor 1900-01-01). If DGAV agrees, it sends the PAA to APA and ICNF, who give their opinion within 15 days. -/
def apaIcnfOpinionDue (sent : Date) : Date := sent.addDays 15

/-- Source: Lei 26/2013 [decreto] art. 38 n.º 2 (vigor 1900-01-01). When the opinion period has ended, DGAV decides within 15 days. -/
def dgavPaaDecisionDue (sent : Date) : Date := (apaIcnfOpinionDue sent).addDays 15

/-- Source: Lei 26/2013 [decreto] art. 38 n.º 4 (vigor 1900-01-01). The DRAP notifies the decision within two working days. -/
def paaNotificationDue (holiday : Date → Bool) (decision : Date) : Date := addWorkingDays holiday decision 2

/-- Notification date when DRAP, APA/ICNF and DGAV each use their whole period, DGAV's evaluation takes no time, and weekends only
are non-working. -/
def paaWorstCaseNotification (submitted : Date) : Date :=
  paaNotificationDue (fun _ => false) (dgavPaaDecisionDue (drapOpinionOnPaaDue submitted))

/-- Finding that depends on the reading: for a PAA submitted at the last permitted moment, and with
every authority using its whole period, the notification falls after the planned start of the
treatments (checked for 800 consecutive start dates from 2027-03-01, not for every date). No defect
if the 60 days are only a minimum and the authorities decide earlier. -/
theorem paa_deadlines_leave_no_room :
    (List.range 800).all (fun k =>
      let start := (Date.ofDays (Date.toDays ⟨2027, 3, 1⟩ + k))
      decide (start < paaWorstCaseNotification (paaLatestSubmission start))) = true := by decide +kernel

end Law.Acts.Lei_26_2013.P001
