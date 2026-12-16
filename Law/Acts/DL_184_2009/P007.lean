import Law.Common

/-!
# DL 184/2009 — veterinary medical care centres (CAMV), batch 007

## Articles formalized ([corpo])
17 (clinic requirements, opening hours 30 h / 20 h), 23 (declaração prévia for a consultório: contents,
5-day request for missing items, ≤ 10-day non-extendable cure period, 20-day rejection window),
24 (start of activity after the rejection window, ≥ 5 days' notice of the start date),
26 (instruction of the authorisation: single request for clarifications, vistoria within 20 days,
instruction closed within 30 days of the vistoria), 27 (decision within 15 days of the end of the
art. 26 n.º 5 period, 10-day hearing, tacit approval at 75 days, suspension for delays imputable to the
applicant), 28 (CTC composition, 15-day OMV designation with fallback to the director-geral),
29 (relevant vs other changes, 15-day notice), 30 (closure: grounds, CTC process, 10 days' notice,
compulsory closure), 31 (suspension ≤ 180 days, immediate suspension for grave risk, notice to the DGS),
33 (reopening: vistoria within 20 days of the request), 37 (accessory sanctions and the ≤ 2-year
inhibition), 43 (transitional periods: 1 year / 180 days / 1 year for structural works),
44 (entry into force 30 days after publication).

## Triaged
38 (competence of the director-geral and routing of the auto de notícia: organisational).

## Modelling choices and readings
* Periods are counted as plain day offsets (`Nat`) from the stated trigger; the statute does not say whether
  they are working or calendar days, so the counting convention is left to the caller. Only art. 43/44 are
  turned into calendar dates, and there calendar days are used (that reading is stated on the definitions).
* "Decorrido o prazo" (art. 24 n.º 1): activity may start on the day after the last day of the window.
* Art. 27: the 75-day tacit approval is counted from delivery of the request, extended by the days the
  procedure stood still for reasons imputable to the applicant (n.º 6, an input). `chain_fits_tacit` shows
  that the maximum on-time chain (20 + 30 + 15 = 65 days) fits inside the 75 days, and
  `chain_with_hearing_reaches_tacit` that a hearing notified on the last decision day and using its full
  10 days ends exactly on day 75: a decision taken after such a hearing is already overtaken by tacit
  approval. This is a timing squeeze, not an inconsistency (art. 27 n.º 1 already requires decision within
  the 15 days), so it is a note, not a finding.
* Art. 28 n.º 6 refers to "os termos e os prazos previstos nos n.os 4 e 5"; only n.º 4 contains a period.
  Harmless drafting slip (note).
* Judgment calls ("adequado", "devidamente justificadas", "grave risco", "gravidade e culpa") are Bool inputs.
* Art. 17 n.º 1 incorporates the consultório requirements of art. 16 (not in this batch): one Bool input.

## Findings
None.

## Left out
Content of the art. 34 fee portaria; the art. 16 requirement list; how publicity of reopening (art. 33 n.º 2)
is done.
-/

namespace Law.Acts.DL_184_2009.P007

open Law

/-! ## Art. 17 — clinic requirements -/

/-- Facts about a clinic relevant to art. 17. -/
structure ClinicFacts where
  /-- Art. 16 consultório requirements met, other than useful area (n.º 1). -/
  consultorioReqsExceptArea : Bool
  /-- Useful area adequate and compatible with the service (n.º 1). -/
  areaAdequate : Bool
  reception : Bool            -- n.º 2 a) (may be inside the waiting room)
  separateSurgeryRoom : Bool  -- n.º 2 b)
  sterilisationZone : Bool    -- n.º 2 c)
  recoveryZoneAdequate : Bool -- n.º 2 d)
  storage : Bool              -- n.º 2 e)
  equipmentAdequate : Bool    -- n.º 2 f)
  /-- Weekly public opening hours (n.º 2 g)). -/
  weeklyHours : Nat
  /-- Reduction duly justified before the DGV (n.º 2 g)). -/
  reductionJustified : Bool

/-- Source: DL 184/2009 [corpo] art. 17 n.º 2 g) (vigor 1900-01-01). Opening hours: ≥ 30 h/week, or ≥ 20 h/week when a reduction is duly justified before the DGV. -/
def hoursOk (c : ClinicFacts) : Bool :=
  decide (30 ≤ c.weeklyHours) || (c.reductionJustified && decide (20 ≤ c.weeklyHours))

/-- Source: DL 184/2009 [corpo] art. 17 (vigor 1900-01-01). Cumulative clinic requirements (n.º 1 consultório requirements save area, n.º 2 a)–g)). -/
def clinicMeetsRequirements (c : ClinicFacts) : Bool :=
  c.consultorioReqsExceptArea && c.areaAdequate && c.reception && c.separateSurgeryRoom &&
  c.sterilisationZone && c.recoveryZoneAdequate && c.storage && c.equipmentAdequate && hoursOk c

/-- Below 20 weekly hours no justification helps. -/
theorem hours_below_20_never (c : ClinicFacts) (h : c.weeklyHours < 20) : hoursOk c = false := by
  simp [hoursOk]; omega

/-- Between 20 and 29 hours the clinic qualifies exactly when the reduction is justified. -/
theorem hours_band_needs_justification (c : ClinicFacts) (h1 : 20 ≤ c.weeklyHours) (h2 : c.weeklyHours < 30) :
    hoursOk c = c.reductionJustified := by
  cases hj : c.reductionJustified <;> simp [hoursOk, hj] <;> omega

/-! ## Art. 23 / 24 — declaração prévia for a consultório -/

/-- Contents of the prior declaration (art. 23 n.ºs 1 and 2). -/
structure Declaration where
  applicantId : Bool
  activities : Bool
  clinicalDirector : Bool
  responsibilityStatement : Bool  -- n.º 2 a) (arts. 5 to 16)
  planAndDescription : Bool       -- n.º 2 b)
  feeProof : Bool                 -- n.º 2 c) (art. 34 fee)

/-- Source: DL 184/2009 [corpo] art. 23 n.ºs 1-2 (vigor 1900-01-01). The declaration is complete when every element of n.º 1 and document of n.º 2 is present. -/
def Declaration.complete (d : Declaration) : Bool :=
  d.applicantId && d.activities && d.clinicalDirector && d.responsibilityStatement &&
  d.planAndDescription && d.feeProof

/-- Source: DL 184/2009 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Last day for the DGV to request missing items: 5 days after receipt of the form. -/
def requestDeadline (receipt : Nat) : Nat := receipt + 5

/-- Source: DL 184/2009 [corpo] art. 23 n.º 4 (vigor 1900-01-01). The period fixed for curing must not exceed 10 days (non-extendable). -/
def curePeriodValid (fixedDays : Nat) : Bool := decide (fixedDays ≤ 10)

/-- Source: DL 184/2009 [corpo] art. 23 n.º 3 (vigor 1900-01-01). For an electronic submission the submission date is the sending date; otherwise the receipt date. -/
def presentationDay (electronic : Bool) (sentDay receivedDay : Nat) : Nat :=
  if electronic then sentDay else receivedDay

/-- Source: DL 184/2009 [corpo] art. 23 n.ºs 5-6 (vigor 1900-01-01). Last day for a reasoned rejection: 20 days after receipt of the form, or of the last missing item when items were requested (n.º 5: instruction complete on receipt of the last item). -/
def rejectionDeadline (formReceipt : Nat) (lastItemReceipt : Option Nat) : Nat :=
  match lastItemReceipt with
  | none => formReceipt + 20
  | some r => r + 20

/-- Source: DL 184/2009 [corpo] art. 24 n.ºs 1 and 3 (vigor 1900-01-01). The applicant may start on `startDay` iff the rejection window has elapsed without rejection and the start date was notified to the DGV at least 5 days in advance. -/
def mayStartConsultorio (formReceipt : Nat) (lastItemReceipt : Option Nat) (rejected : Bool)
    (noticeDay startDay : Nat) : Bool :=
  !rejected && decide (rejectionDeadline formReceipt lastItemReceipt < startDay) &&
  decide (noticeDay + 5 ≤ startDay)

/-- A complete form lets the applicant start at the earliest on day 21 after receipt. -/
theorem earliest_start_complete (r n s : Nat) :
    mayStartConsultorio r none false n s = true ↔ r + 20 < s ∧ n + 5 ≤ s := by
  simp [mayStartConsultorio, rejectionDeadline]

/-- With a timely request and the maximum cure period, the rejection window can end at most 35 days
after the original receipt (5 + 10 + 20), provided the items arrive within the fixed period. -/
theorem worst_case_rejection_window (r req fix last : Nat) (hreq : req ≤ requestDeadline r)
    (hfix : curePeriodValid fix = true) (hlast : last ≤ req + fix) :
    rejectionDeadline r (some last) ≤ r + 35 := by
  simp [rejectionDeadline, requestDeadline, curePeriodValid] at *; omega

/-- A rejected declaration never allows the start. -/
theorem rejected_never_starts (r : Nat) (l : Option Nat) (n s : Nat) :
    mayStartConsultorio r l true n s = false := by simp [mayStartConsultorio]

/-! ## Art. 26 / 27 — authorisation of clinics and hospitals -/

/-- Source: DL 184/2009 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Clarifications may be requested from the applicant only once. -/
def clarificationRequestAllowed (previousRequests : Nat) : Bool := previousRequests == 0

/-- Source: DL 184/2009 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Last day for the CTC vistoria: 20 days after receipt of the request or of the clarifications of n.º 2. -/
def vistoriaDeadline (receiptOrClarification : Nat) : Nat := receiptOrClarification + 20

/-- Source: DL 184/2009 [corpo] art. 26 n.º 5 (vigor 1900-01-01). Last day to close the instruction and send the final report: 30 non-extendable days after the vistoria. -/
def instructionDeadline (vistoriaDay : Nat) : Nat := vistoriaDay + 30

/-- Source: DL 184/2009 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Decision due 15 days after the end of the art. 26 n.º 5 period. -/
def decisionDeadline (vistoriaDay : Nat) : Nat := instructionDeadline vistoriaDay + 15

/-- Source: DL 184/2009 [corpo] art. 27 n.º 2 (vigor 1900-01-01). End of the 10-day hearing when a rejection is likely. -/
def hearingEnd (notificationDay : Nat) : Nat := notificationDay + 10

/-- Source: DL 184/2009 [corpo] art. 27 n.ºs 5-6 (vigor 1900-01-01). Day on which the request is tacitly granted if no final decision has been issued: 75 days after delivery, plus the days the procedure stood still for reasons imputable to the applicant. -/
def tacitApprovalDay (delivery applicantDelayDays : Nat) : Nat := delivery + 75 + applicantDelayDays

/-- Outcome of the authorisation procedure (art. 27 n.ºs 3-5). -/
inductive Outcome | favourable | conditional | rejected | tacitlyGranted | pending
  deriving DecidableEq, Repr

/-- Source: DL 184/2009 [corpo] art. 27 n.ºs 3-5 (vigor 1900-01-01). Outcome on a given day: an express decision issued on or before the tacit day prevails; otherwise the request is tacitly granted after day 75 (+ suspension). -/
def outcomeOn (delivery delay today : Nat) (decision : Option (Nat × Outcome)) : Outcome :=
  let tacit := tacitApprovalDay delivery delay
  let fallback : Outcome := if tacit < today then .tacitlyGranted else .pending
  match decision with
  | some (d, o) => if d ≤ tacit ∧ d ≤ today then o else fallback
  | none => fallback

/-- Source: DL 184/2009 [corpo] art. 27 n.ºs 3-4 (vigor 1900-01-01). The authorisation number is notified on a favourable decision, conditioned or not. -/
def notifiesAuthorisationNumber : Outcome → Bool
  | .favourable | .conditional => true
  | _ => false

/-- With no clarification round and an on-time vistoria, the full chain of arts. 26-27 ends by day 65,
ten days before tacit approval. -/
theorem chain_fits_tacit (delivery v : Nat) (hv : v ≤ vistoriaDeadline delivery) :
    decisionDeadline v + 10 ≤ tacitApprovalDay delivery 0 := by
  simp [decisionDeadline, instructionDeadline, vistoriaDeadline, tacitApprovalDay] at *; omega

/-- A hearing notified on the last decision day and running its full 10 days ends exactly at day 75
when the vistoria took place on its last day. -/
theorem chain_with_hearing_reaches_tacit (delivery : Nat) :
    hearingEnd (decisionDeadline (vistoriaDeadline delivery)) = tacitApprovalDay delivery 0 := by
  simp [hearingEnd, decisionDeadline, instructionDeadline, vistoriaDeadline, tacitApprovalDay]

/-- A decision after the tacit day does not undo the tacit grant. -/
theorem late_decision_overtaken (delivery delay today d : Nat) (o : Outcome)
    (hd : tacitApprovalDay delivery delay < d) (ht : tacitApprovalDay delivery delay < today) :
    outcomeOn delivery delay today (some (d, o)) = .tacitlyGranted := by
  have h1 : ¬ (d ≤ tacitApprovalDay delivery delay ∧ d ≤ today) := fun h => by omega
  simp only [outcomeOn, if_neg h1, if_pos ht]

/-! ## Art. 28 — technical classification committees -/

/-- Source: DL 184/2009 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Five CTC, each of three veterinarians: regional representative (chair), OMV representative, municipal veterinarian. -/
structure CTC where
  regionalVet : Bool
  omvVet : Bool
  municipalVet : Bool

/-- Source: DL 184/2009 [corpo] art. 28 n.º 3 (vigor 1900-01-01). A CTC is properly composed when the three seats are filled. -/
def CTC.properlyComposed (c : CTC) : Bool := c.regionalVet && c.omvVet && c.municipalVet

/-- Who designates the OMV representative. -/
inductive Designator | omv | directorGeral
  deriving DecidableEq, Repr

/-- Source: DL 184/2009 [corpo] art. 28 n.ºs 4 and 6 (vigor 1900-01-01). The OMV designates within 15 days of entry into force or of the fact requiring replacement; failing that, the director-geral de Veterinária indicates the representative. -/
def omvRepresentativeDesignator (trigger : Nat) (omvDesignationDay : Option Nat) : Designator :=
  match omvDesignationDay with
  | some d => if d ≤ trigger + 15 then .omv else .directorGeral
  | none => .directorGeral

/-! ## Art. 29 — changes to a CAMV -/

/-- Kind of change in a CAMV's operation. -/
inductive ChangeKind
  | relevant      -- equipment or physical structure (remodelling, transformation, extension)
  | other         -- e.g. transfer of ownership, assignment of operation, change of clinical director
  deriving DecidableEq, Repr

/-- What the change requires. -/
inductive ChangeDuty | classificationProcedure | communicateWithin15
  deriving DecidableEq, Repr

/-- Source: DL 184/2009 [corpo] art. 29 (vigor 1900-01-01). Relevant changes follow the procedure for the CAMV's classification; other changes are notified to the DGV within 15 days. -/
def changeDuty : ChangeKind → ChangeDuty
  | .relevant => .classificationProcedure
  | .other => .communicateWithin15

/-- Source: DL 184/2009 [corpo] art. 29 n.º 2 (vigor 1900-01-01). An "other" change is duly notified when communicated within 15 days of occurring. -/
def changeCommunicatedInTime (occurred communicated : Nat) : Bool :=
  decide (communicated ≤ occurred + 15)

/-! ## Art. 30 / 31 — closure and suspension -/

/-- Source: DL 184/2009 [corpo] art. 30 n.ºs 1-2 (vigor 1900-01-01). Closure may be ordered when technical rules are breached or a change was made without complying with art. 29, as established in a CTC-instructed process. -/
def closureGrounds (technicalBreach unlawfulChange ctcProcess : Bool) : Bool :=
  (technicalBreach || unlawfulChange) && ctcProcess

/-- Source: DL 184/2009 [corpo] art. 30 n.º 3 (vigor 1900-01-01). The closure order is communicated 10 days in advance; compulsory closure may be requested if the CAMV still operates afterwards. -/
def compulsoryClosureAvailable (communicationDay today : Nat) (stillOperating : Bool) : Bool :=
  stillOperating && decide (communicationDay + 10 < today)

/-- Measure decided by the director-geral on a non-compliant CAMV. -/
inductive Measure | none | suspension | immediateSuspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 184/2009 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The cure period fixed in a suspension order may not exceed 180 days. -/
def suspensionPeriodValid (days : Nat) : Bool := decide (days ≤ 180)

/-- Source: DL 184/2009 [corpo] arts. 30-31 (vigor 1900-01-01). Measure for a CAMV: grave risk with a reasoned CTC proposal allows immediate suspension; curable non-compliance gives suspension; incurable breach (art. 30 grounds) allows closure. -/
def measure (nonCompliant curable graveRisk ctcProposal closureGround : Bool) : Measure :=
  if graveRisk && ctcProposal then .immediateSuspension
  else if nonCompliant && curable then .suspension
  else if closureGround then .closure
  else .none

/-- Source: DL 184/2009 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Failure to make the changes within the suspension period leads to definitive closure. -/
def afterSuspension (suspensionStart periodDays today : Nat) (cured : Bool) : Measure :=
  if cured then .none
  else if suspensionStart + periodDays < today then .closure else .suspension

/-- Source: DL 184/2009 [corpo] art. 31 n.º 4 (vigor 1900-01-01). An immediate suspension grounded on grave public-health risk must be reported at once to the direcção-geral de Saúde. -/
def mustInformDGS (m : Measure) (publicHealthRisk : Bool) : Bool :=
  m == .immediateSuspension && publicHealthRisk

/-- A suspension can never last more than 180 days before the closure branch opens. -/
theorem suspension_bounded (s p t : Nat) (hp : suspensionPeriodValid p = true) (ht : s + 180 < t) :
    afterSuspension s p t false = .closure := by
  simp [suspensionPeriodValid, afterSuspension] at *; omega

/-! ## Art. 33 — reopening -/

/-- Source: DL 184/2009 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The CTC vistoria for reopening must take place within 20 days of the request. -/
def reopeningVistoriaDeadline (requestDay : Nat) : Nat := requestDay + 20

/-- Source: DL 184/2009 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The suspension may be lifted (discretionary "pode") only when its reasons ceased, the operator requested it and the CTC carried out the vistoria. -/
def reopeningPossible (reasonsCeased requested vistoriaDone : Bool) : Bool :=
  reasonsCeased && requested && vistoriaDone

/-! ## Art. 37 — accessory sanctions -/

/-- Accessory sanctions of art. 37 n.º 1. -/
inductive Accessory
  | lossOfObjects        -- a)
  | professionBan        -- b)
  | tenderBan            -- c)
  | closure              -- d)
  | licenceSuspension    -- e)
  deriving DecidableEq, Repr

/-- Source: DL 184/2009 [corpo] art. 37 n.º 2 (vigor 1900-01-01). The inhibition to hold or run a CAMV is triggered by sanctions b), d) or e). -/
def triggersInhibition : Accessory → Bool
  | .professionBan | .closure | .licenceSuspension => true
  | _ => false

/-- Source: DL 184/2009 [corpo] art. 37 n.º 2 (vigor 1900-01-01). An owner, partner or officer is inhibited, for up to two years (24 months), iff found culpable and some sanction b), d) or e) was applied. -/
def inhibitionLawful (applied : List Accessory) (culpable : Bool) (months : Nat) : Bool :=
  culpable && applied.any triggersInhibition && decide (months ≤ 24)

/-- Sanctions a) and c) alone never support the inhibition. -/
theorem a_c_no_inhibition (culpable : Bool) (m : Nat) :
    inhibitionLawful [.lossOfObjects, .tenderBan] culpable m = false := by
  simp [inhibitionLawful, triggersInhibition]

/-! ## Art. 43 / 44 — transition and entry into force -/

/-- Source: DL 184/2009 [corpo] art. 44 (vigor 1900-01-01). Publication date (DR n.º 154/2009, Série I, 2009-08-11); entry into force 30 days later (calendar days). -/
def publication : Date := ⟨2009, 8, 11⟩

/-- Source: DL 184/2009 [corpo] art. 44 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Category of an existing CAMV under art. 43. -/
inductive Existing
  | registeredOrLicensed  -- n.º 1: OMV registration/classification or DL 370/99 licence
  | otherExisting         -- n.º 4
  deriving DecidableEq, Repr

/-- Same day one year later (anniversary). -/
def addYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: DL 184/2009 [corpo] art. 43 n.ºs 1, 4 and 5 (vigor 1900-01-01). Deadline to adapt and file the declaration/authorisation: one year for registered or licensed CAMV; 180 days for other existing CAMV, one year if structural changes are needed. -/
def adaptationDeadline : Existing → Bool → Date
  | .registeredOrLicensed, _ => addYear entryIntoForce
  | .otherExisting, structural => if structural then addYear entryIntoForce else entryIntoForce.addDays 180

/-- Source: DL 184/2009 [corpo] art. 43 n.º 6 (vigor 1900-01-01). The documents of art. 25 n.º 2 b) are not required from the CAMV of n.º 4. -/
def art25n2bRequired : Existing → Bool
  | .otherExisting => false
  | .registeredOrLicensed => true

theorem entry_into_force_date : entryIntoForce = ⟨2009, 9, 10⟩ := by decide +kernel

theorem adaptation_dates :
    adaptationDeadline .registeredOrLicensed false = ⟨2010, 9, 10⟩ ∧
    adaptationDeadline .otherExisting false = ⟨2010, 3, 9⟩ ∧
    adaptationDeadline .otherExisting true = ⟨2010, 9, 10⟩ := by decide +kernel

/-- All transitional periods expired by the end of 2010. -/
theorem transition_spent (e : Existing) (s : Bool) : adaptationDeadline e s < ⟨2011, 1, 1⟩ := by
  cases e <;> cases s <;> decide +kernel

end Law.Acts.DL_184_2009.P007
