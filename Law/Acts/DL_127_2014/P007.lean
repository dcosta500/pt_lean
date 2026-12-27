import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 127/2014 — licensing of health-care establishments (ERS), batch 007

## Articles formalized (all, [corpo])
6 (prior inspection by the ERS within 30 days, ≥ 10 days' notice, report contents),
8 (single request for further information within 15 days, 30 days to answer, suspension, refusal),
9 (30-day decision period by route, refusal / conditional approval, tacit approval, title, use permit),
12 (30-day duty to report changes; re-run of the ordinary procedure), 17 (coima frames, negligence and attempt
halve the frame, 60/40 revenue split, publicity 30 days, suspension ≤ 2 years, closure, prevalence),
18 (pending files: 30-day transfer, prior regime applies), 19 (old licences stay valid unless changed, 30-day
transmission, holders' fallback duty, requirements of the issue date), 20 (non-licensed establishments: portaria
period, else one year), 21 (waiver of requirements: conditions, 30-day decision), 22 (transitional 60 / 90-day
periods in the first six months; mandatory inspection until the art. 5 regulation), 25 (120-day regulation
period; DL 279/2009 portarias kept meanwhile).

## Modelling choices and readings
* A day is its day number (`Date.toDays`). No article of the diploma says how a period is counted.
* The periods of the licensing procedure (art. 6 n.º 1, art. 8 n.os 1 and 2, art. 9 n.os 1 and 4,
  art. 21 n.º 3) are read as periods of the administrative procedure: CPA art. 87, in working days
  of the national calendar (`fimPrazo`; the suspended days of art. 8 n.º 2 are working days too).
  The other reading, calendar days with the end passed (Código Civil art. 279 e)), never gives a
  later deadline. Regional and municipal holidays are not in the calendar.
* Art. 6 n.º 2, at least 10 days' notice, is an advance notice and stays in calendar days; the other
  reading counts working days.
* Art. 12 n.º 1, 30 days to report a change, is a duty to report: calendar days, the end passed from
  a Sunday or holiday (`ccEnd`). The other reading is CPA art. 87, in working days.
* The periods from entry into force (art. 18 n.º 1, 19 n.os 2 and 3, 20 n.º 2, 25 n.º 1) stay as
  days from 1 September 2014 (art. 27: first working day of the month after publication): 30, 120
  and 365 days end on 1 October 2014, 30 December 2014 and 1 September 2015, all working days.
* Art. 8 n.º 2 suspension: the number of suspended days (request to registration of the answer) is an input `susp`
  and is added to every decision period, including the tacit-approval periods of art. 9 n.º 4, which are expressly
  "sem prejuízo do disposto no n.º 2 do artigo anterior".
* Art. 8 n.º 1 "dispondo o interessado do prazo de 30 dias para responder": counted from the ERS request.
  N.º 3 refers to the period "fixado pela ERS"; we take the ERS-fixed period as an input and keep the 30 days
  as the statutory one (see notes).
* Art. 9 n.º 4: tacit approval is reached at the end of the relevant period with no decision; a decision on the
  last day prevents it. The ERS's "prazo razoável" (n.º 3) and the existence of non-conformities are inputs.
* Art. 17: coimas in cents. N.º 2 halves minimum and maximum; to stay exact we test `2 * x` against the full frame.
* Art. 22 n.º 1 "nos primeiros seis meses de vigência": whether the application falls in that window is a Bool
  input (the entry-into-force date is not read here). We apply the extended periods by the date of the request.
* Art. 20: the portaria period, when one exists, is an `Option Nat` (days from entry into force); default 365
  days for "um ano" (a calendar year from a non-leap start).

## Notes (not findings)
* Art. 9 n.º 4 b): the 60-day tacit period runs from the request, while the decision period runs 30
  days from the inspection. When the ERS holds the inspection on time the decision deadline never
  passes the tacit date (`decision_deadline_le_tacit_if_on_time`); if the ERS is late with the
  inspection (and holds it on a working day), tacit approval arrives before the decision deadline,
  and can arrive before the inspection (`late_inspection_tacit_first`). This is the consequence of
  the ERS breaching art. 6 n.º 1, so it is noted, not reported. Both theorems assume that the
  calendar has a working day in every window of `W` days (`Adequate`), as
  `Law/Acts/Lei_7_2009/P003.lean` does.
* The transitional regime of art. 22 keeps the same arithmetic: 60 + 30 = 90, as 30 + 30 = 60
  (`periods_chain_exact`).
* Art. 6 n.º 2: if the notice cannot predate the request, the inspection cannot take place before day 10
  (`inspection_not_before_day10`).
* Art. 8 n.º 3 speaks of a period "fixado pela ERS" while n.º 1 fixes 30 days by law; read as the same period.
* Art. 17 n.º 1 a) ii) cites "n.os 2 e 3.º do artigo 5.º" (drafting slip for n.os 2 e 3). Art. 17 n.º 1 b) gives
  natural persons the same maximum (3 740,98 €) as a); only the minimum differs (`b_natural_max_same_as_a`).
* Art. 17 n.º 2: half of 44 891,81 € is not a whole number of cents (`negligent_a_legal_max_half_cent`).
* Art. 18, 19 n.º 2 and 25 n.º 1 are transitional periods counted from entry into force (2014), now spent;
  their regime-selection rules (18 n.º 2, 19 n.º 1 / 6, 25 n.º 2) still matter and are encoded.

## Findings
None.

## Left out
Report formalities beyond the list of art. 6 n.º 3, the content of the art. 5 / art. 10 regulations and of the
portarias, the procedure of art. 17 n.º 3, art. 19 n.º 4-5 (revoked).
-/

namespace Law.Acts.DL_127_2014.P007

open Law
open Law.Prazos (Adequate Cal W addC addC_add addC_mono_s addC_lt addC_hit roll roll_mono roll_self
  firstFrom_le_of cpaEnd ccEnd calendario uteisEntre)

/-- Last day of a period of `days` days of the licensing procedure that starts on day `start`.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01): working days. -/
def fimPrazo (start days : Nat) : Nat := cpaEnd calendario false start days

/-! ### Art. 6 — prior inspection -/

/-- Source: DL 127/2014 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Inspection period (working days
from the licence request), ordinary procedure without the compliance certificate. -/
def inspectionPeriod : Nat := 30

/-- Source: DL 127/2014 [corpo] art. 6 n.º 1 (vigor 1900-01-01). An establishment is subject to prior ERS inspection iff its licence follows the ordinary procedure and it did not attach the art. 5 n.º 3 d) certificate. -/
def subjectToInspection (ordinaryProcedure certificateAttached : Bool) : Bool :=
  ordinaryProcedure && !certificateAttached

/-- Source: DL 127/2014 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Inspection on time: within `period` days of the request (30, or 60 under art. 22 n.º 1). -/
def inspectionOnTime (period request inspection : Nat) : Bool :=
  request ≤ inspection && inspection ≤ fimPrazo request period

/-- Source: DL 127/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The inspection date must be notified at least 10 days in advance. -/
def noticeOk (noticeDay inspection : Nat) : Bool := noticeDay + 10 ≤ inspection

/-- Source: DL 127/2014 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The inspection report must record conformity, corrective measures and the position on complaints. -/
structure InspectionReport where
  conformity : Bool
  correctiveMeasures : List String
  complaintsUpheld : List Bool

/-- If the notice cannot predate the request, the inspection is never before day `request + 10`. -/
theorem inspection_not_before_day10 (request noticeDay inspection : Nat)
    (h1 : request ≤ noticeDay) (h2 : noticeOk noticeDay inspection = true) :
    request + 10 ≤ inspection := by
  simp [noticeOk] at h2; omega

/-! ### Art. 8 — further information -/

/-- Source: DL 127/2014 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The ERS may ask for further information only once and within 15 days of receiving the complete request. -/
def infoRequestAllowed (received requestDay : Nat) (alreadyAsked : Bool) : Bool :=
  !alreadyAsked && received ≤ requestDay && requestDay ≤ fimPrazo received 15

/-- Source: DL 127/2014 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The applicant has 30 days to answer. -/
def answerDeadline (requestDay : Nat) : Nat := fimPrazo requestDay 30

/-- Source: DL 127/2014 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Decision periods are suspended from the request until registration of the satisfying answer: number of suspended days. -/
def suspendedDays (requestDay answerRegistered : Nat) : Nat :=
  uteisEntre calendario.biz requestDay answerRegistered

/-- Source: DL 127/2014 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Refusal when the request is not completed / corrected or the information is not given within the period fixed by the ERS (`answer = none`: never answered). -/
def refusedForMissingInfo (deadline : Nat) (answer : Option Nat) : Bool :=
  match answer with
  | none => true
  | some d => deadline < d

/-! ### Art. 9 — decision, tacit approval -/

/-- Route of the application (art. 9 n.º 1 a) / b)). -/
inductive Route | certificate | inspection
  deriving DecidableEq, Repr

/-- Source: DL 127/2014 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Decision deadline: 30 days from the request (route a) or from the inspection (route b), plus suspended days (art. 8 n.º 2). -/
def decisionDeadline (r : Route) (request inspection susp : Nat) : Nat :=
  match r with
  | .certificate => fimPrazo request (30 + susp)
  | .inspection => fimPrazo inspection (30 + susp)

/-- Source: DL 127/2014 [corpo] art. 22 n.º 1 (vigor 1900-01-01). In the first six months the inspection period becomes 60 days and the art. 9 n.º 4 b) period 90 days. -/
def periods (firstSixMonths : Bool) : Nat × Nat :=
  if firstSixMonths then (60, 90) else (30, 60)

/-- Source: DL 127/2014 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Day on which tacit approval arises absent a decision: end of the decision period (a), or 60 days (90 under art. 22) from the request (b); both extended by art. 8 n.º 2 suspension. -/
def tacitDay (r : Route) (firstSixMonths : Bool) (request inspection susp : Nat) : Nat :=
  match r with
  | .certificate => decisionDeadline .certificate request inspection susp
  | .inspection => fimPrazo request ((periods firstSixMonths).2 + susp)

/-- Source: DL 127/2014 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Tacit approval on day `today` iff no decision was issued by the tacit day and that day has passed. -/
def tacitlyApproved (r : Route) (firstSixMonths : Bool) (request inspection susp today : Nat)
    (decisionDay : Option Nat) : Bool :=
  let t := tacitDay r firstSixMonths request inspection susp
  t < today &&
    match decisionDay with
    | none => true
    | some d => t < d

/-- Outcome of an express decision. -/
inductive Outcome | granted | conditional (correctionDays : Nat) | refused
  deriving DecidableEq, Repr

/-- Source: DL 127/2014 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Refusal for non-conformities; n.º 3: the ERS may instead grant conditionally on correction within a reasonable period it fixes. -/
def expressDecision (nonConformities : Bool) (ersGrantsConditionally : Bool) (reasonableDays : Nat) : Outcome :=
  if !nonConformities then .granted
  else if ersGrantsConditionally then .conditional reasonableDays
  else .refused

/-- Source: DL 127/2014 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Licence (or tacit-approval information) together with the ERS registration certificate is a sufficient title. -/
def sufficientTitle (licenceOrTacitInfo ersRegistration : Bool) : Bool :=
  licenceOrTacitInfo && ersRegistration

/-- Source: DL 127/2014 [corpo] art. 9 n.º 6 (vigor 1900-01-01). If the request was filed with a copy of the use-permit application, operation may start only once that permit is obtained. -/
def mayOperate (titleOk filedWithPermitApplication permitObtained : Bool) : Bool :=
  titleOk && (!filedWithPermitApplication || permitObtained)

/-- Latest on-time inspection plus the 30-day decision period exactly reaches the tacit day, in both
regimes. -/
theorem periods_chain_exact (six : Bool) : (periods six).1 + 30 = (periods six).2 := by
  cases six <;> decide

theorem fimPrazo_eq_addC (hA : Adequate calendario.biz) (start days : Nat) (h : 0 < days) :
    fimPrazo start days = addC calendario.biz start days := by
  obtain ⟨k, rfl⟩ : ∃ k, days = k + 1 := ⟨days - 1, by omega⟩
  have hit := addC_hit calendario.biz hA start k
  have noTol : calendario.tol = fun _ => false := rfl
  have isOpen : calendario.opn (addC calendario.biz start (k + 1)) = true := by
    simp only [Cal.opn, hit, noTol, Bool.not_false, Bool.and_self]
  simp only [fimPrazo, cpaEnd, Bool.false_eq_true, if_false]
  exact roll_self _ _ isOpen

/-- With a timely inspection, the express decision deadline never passes the tacit-approval day. -/
theorem decision_deadline_le_tacit_if_on_time (hA : Adequate calendario.biz) (six : Bool)
    (request inspection susp : Nat)
    (h : inspectionOnTime (periods six).1 request inspection = true) :
    decisionDeadline .inspection request inspection susp ≤
      tacitDay .inspection six request inspection susp := by
  have hp : 0 < (periods six).1 := by cases six <;> decide
  have hsum : (periods six).2 + susp = (periods six).1 + (30 + susp) := by
    have := periods_chain_exact six; omega
  simp only [inspectionOnTime, Bool.and_eq_true, decide_eq_true_eq] at h
  rw [fimPrazo_eq_addC hA _ _ hp] at h
  change roll calendario.opn (addC calendario.biz inspection (30 + susp)) ≤
    roll calendario.opn (addC calendario.biz request ((periods six).2 + susp))
  rw [hsum, addC_add calendario.biz request]
  exact roll_mono _ (addC_mono_s _ h.2 _)

private theorem addC_lt_of_lt (c : Nat → Bool) {a b : Nat} (h : a < b) (hb : c b = true)
    (k : Nat) : addC c a (k + 1) < addC c b (k + 1) := by
  have step : addC c a 1 ≤ b := firstFrom_le_of c W (a + 1) b h hb
  rw [Nat.add_comm k 1, addC_add, Nat.add_comm 1 k]
  exact Nat.lt_of_le_of_lt (addC_mono_s c step k) (addC_lt c b k)

/-- With a late inspection held on a working day, tacit approval falls strictly before the decision
deadline. -/
theorem late_inspection_tacit_first (hA : Adequate calendario.biz) (six : Bool)
    (request inspection susp : Nat) (h : fimPrazo request (periods six).1 < inspection)
    (util : calendario.biz inspection = true) :
    tacitDay .inspection six request inspection susp <
      decisionDeadline .inspection request inspection susp := by
  have hp : 0 < (periods six).1 := by cases six <;> decide
  have hsum : (periods six).2 + susp = (periods six).1 + (29 + susp + 1) := by
    have := periods_chain_exact six; omega
  have h30 : 30 + susp = 29 + susp + 1 := by omega
  rw [fimPrazo_eq_addC hA _ _ hp] at h
  change fimPrazo request ((periods six).2 + susp) < fimPrazo inspection (30 + susp)
  rw [hsum, h30, fimPrazo_eq_addC hA _ _ (by omega), fimPrazo_eq_addC hA _ _ (by omega),
    addC_add calendario.biz request]
  exact addC_lt_of_lt _ h util _

/-- A request of 1 April 2025: Good Friday, 25 April and 1 May do not count, so the 30 days for the
inspection end on 16 May and the 60 days of art. 9 n.º 4 b) on 1 July. -/
example : inspectionOnTime 30 (Date.toDays ⟨2025, 4, 1⟩) (Date.toDays ⟨2025, 5, 16⟩) = true ∧
    inspectionOnTime 30 (Date.toDays ⟨2025, 4, 1⟩) (Date.toDays ⟨2025, 5, 19⟩) = false ∧
    tacitDay .inspection false (Date.toDays ⟨2025, 4, 1⟩) 0 0 = Date.toDays ⟨2025, 7, 1⟩ ∧
    suspendedDays (Date.toDays ⟨2025, 4, 15⟩) (Date.toDays ⟨2025, 4, 29⟩) = 8 := by
  decide +kernel

/-- A decision on the last day prevents tacit approval. -/
theorem decision_on_last_day_blocks (r : Route) (six : Bool) (request inspection susp today : Nat) :
    tacitlyApproved r six request inspection susp today (some (tacitDay r six request inspection susp)) = false := by
  simp [tacitlyApproved]

/-! ### Art. 12 — changes -/

/-- Source: DL 127/2014 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Changes to the licence elements must be reported via the Portal within 30 days; true = duty breached (an art. 17 n.º 1 b) offence). -/
def changeReportLate (changeDay : Nat) (reportDay : Option Nat) : Bool :=
  match reportDay with
  | none => true
  | some d => ccEnd calendario changeDay 30 < d

/-- Source: DL 127/2014 [corpo] art. 12 n.º 2 (vigor 1900-01-01). For ordinary-procedure licences the ERS requires a new certificate or inspection when adequate to the change. -/
def mustRerunOrdinary (ordinaryProcedure adequate : Bool) : Bool := ordinaryProcedure && adequate

/-! ### Art. 17 — contraordenações -/

/-- Kind of offender. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Offence classes of art. 17 n.º 1. -/
inductive Offence
  | noLicence        -- a) i)
  | wrongInfo        -- a) ii)
  | requirements     -- a) iii)
  | art11OrChange    -- b) (art. 11, art. 12 n.º 1)
  deriving DecidableEq, Repr

/-- Source: DL 127/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents: a) 2 000–3 740,98 € / 4 000–44 891,81 €; b) 1 000–3 740,98 € / 2 500–35 000 €. -/
def frame : Offence → Offender → Cents × Cents
  | .art11OrChange, .natural => (100000, 374098)
  | .art11OrChange, .legal => (250000, 3500000)
  | _, .natural => (200000, 374098)
  | _, .legal => (400000, 4489181)

/-- Source: DL 127/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Admissible coima: within the frame, or (negligence / attempt) within half of it; tested exactly as `2x` in the full frame. -/
def admissible (o : Offence) (who : Offender) (reduced : Bool) (x : Cents) : Bool :=
  let (lo, hi) := frame o who
  if reduced then decide (lo ≤ 2 * x) && decide (2 * x ≤ hi)
  else decide (lo ≤ x) && decide (x ≤ hi)

/-- Source: DL 127/2014 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Revenue: 60 % to the State, 40 % to the ERS (exact, units of 10⁻⁵ cent). -/
def stateShare (x : Cents) : Int := scaled x 60000
/-- Source: DL 127/2014 [corpo] art. 17 n.º 4 (vigor 1900-01-01). ERS share, 40 %. -/
def ersShare (x : Cents) : Int := scaled x 40000

/-- Source: DL 127/2014 [corpo] art. 17 n.º 5 (vigor 1900-01-01). Publicity by posting the decision in the establishment, for 30 days. -/
def publicityDays : Nat := 30

/-- Source: DL 127/2014 [corpo] art. 17 n.º 6 (vigor 1900-01-01). Suspension of activity (≤ 2 years = 24 months) only for a) iii) and b) offences, by gravity and fault (judgment input). -/
def suspensionAllowed (o : Offence) (graveEnough : Bool) (months : Nat) : Bool :=
  (o == .requirements || o == .art11OrChange) && graveEnough && months ≤ 24

/-- Source: DL 127/2014 [corpo] art. 17 n.º 7 (vigor 1900-01-01). Closure when the infractions behind the suspension persist after it ends. -/
def mustClose (suspended suspensionEnded infractionsPersist : Bool) : Bool :=
  suspended && suspensionEnded && infractionsPersist

/-- Source: DL 127/2014 [corpo] art. 17 n.º 8 (vigor 1900-01-01). These offences prevail over any other sanctioning the same conduct: the applicable regime. -/
def prevailingRegime (coveredByArt17 : Bool) : String :=
  if coveredByArt17 then "DL 127/2014 art. 17" else "other"

theorem frames_wellformed (o : Offence) (who : Offender) : (frame o who).1 ≤ (frame o who).2 := by
  cases o <;> cases who <;> decide

/-- Natural persons: b) has the same maximum as a); only the minimum is lower. -/
theorem b_natural_max_same_as_a (o : Offence) :
    (frame .art11OrChange .natural).2 = (frame o .natural).2 ∧
    (frame .art11OrChange .natural).1 < (frame .noLicence .natural).1 := by
  cases o <;> decide

/-- Half of the a) maximum for legal persons is not a whole number of cents. -/
theorem negligent_a_legal_max_half_cent : ∀ x : Int, 2 * x ≠ (frame .noLicence .legal).2 := by
  intro x h; simp [frame] at h; omega

/-- The revenue split is exhaustive. -/
theorem shares_sum (x : Cents) : stateShare x + ersShare x = scaled x 100000 := by
  simp only [stateShare, ersShare, scaled]; unfold Cents at *; omega

/-- Late reporting of a change (art. 12 n.º 1) is in the b) class, so suspension may follow. -/
theorem late_change_suspendable (m : Nat) (h : m ≤ 24) : suspensionAllowed .art11OrChange true m = true := by
  simp [suspensionAllowed, h]

/-- Unlicensed operation (a) i)) can never lead to suspension under n.º 6. -/
theorem no_licence_not_suspendable (g : Bool) (m : Nat) : suspensionAllowed .noLicence g m = false := by
  simp [suspensionAllowed]

/-! ### Art. 18–20 — transitional rules -/

/-- Applicable licensing regime. -/
inductive Regime | prior | dl127
  deriving DecidableEq, Repr

/-- Source: DL 127/2014 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The ARS must send pending files to the ERS within 30 days of entry into force (days from entry into force). -/
def pendingTransferPeriod : Nat := 30

/-- Source: DL 127/2014 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Files pending at entry into force are decided under the prior regime, reusing acts already done. -/
def regimeForFile (pendingAtEntryIntoForce : Bool) : Regime :=
  if pendingAtEntryIntoForce then .prior else .dl127

/-- Source: DL 127/2014 [corpo] art. 19 n.º 1 (vigor 2023-08-08). A licence issued under prior law stays valid unless art. 12 changes occur. -/
def oldLicenceValid (issuedUnderPriorLaw art12Change : Bool) : Bool :=
  issuedUnderPriorLaw && !art12Change

/-- Source: DL 127/2014 [corpo] art. 19 n.º 3 (vigor 2023-08-08). After the 30-day ARS period (n.º 2), holders must themselves submit proof via the Portal if the ARS did not. -/
def holderMustSubmitProof (daysSinceEntryIntoForce : Nat) (arsSent : Bool) : Bool :=
  30 < daysSinceEntryIntoForce && !arsSent

/-- Source: DL 127/2014 [corpo] art. 19 n.º 6 (vigor 2023-08-08). Old licences must keep meeting the operating requirements in force on their issue date: the reference date. -/
def requirementsReferenceDay (licenceIssueDay : Nat) : Nat := licenceIssueDay

/-- Source: DL 127/2014 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Adaptation deadline (days from entry into force) for unlicensed establishments: the portaria's period, else (n.º 2) one year. -/
def adaptationDeadline (portariaPeriod : Option Nat) : Nat := portariaPeriod.getD 365

/-! ### Art. 21 — waiver -/

/-- Source: DL 127/2014 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Waiver available to existing establishments when strict compliance is impossible or would end the activity for structural / technical reasons, and safety is not compromised. -/
def waiverEligible (existing structuralOrTechnical impossibleOrUnviable endangersSafety : Bool) : Bool :=
  existing && structuralOrTechnical && impossibleOrUnviable && !endangersSafety

/-- Source: DL 127/2014 [corpo] art. 21 n.º 3 (vigor 1900-01-01). The ERS decides within 30 days of the application. -/
def waiverDecisionDeadline (applicationDay : Nat) : Nat := fimPrazo applicationDay 30

theorem waiver_never_if_unsafe (a b c : Bool) : waiverEligible a b c true = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-! ### Art. 22 n.º 2, art. 25 -/

/-- Source: DL 127/2014 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Until the art. 5 n.º 3 d) regulation is in force, ordinary-procedure establishments must undergo inspection (the certificate route is unavailable). -/
def routeAvailable (regulationInForce : Bool) (r : Route) : Bool :=
  r == .inspection || regulationInForce

/-- Source: DL 127/2014 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Regulations are to be approved within 120 days of entry into force. -/
def regulationPeriod : Nat := 120

/-- Source: DL 127/2014 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Until a new portaria for the tipologia is approved, the DL 279/2009 portaria applies. -/
def applicablePortaria (newPortariaApproved : Bool) : String :=
  if newPortariaApproved then "portaria under DL 127/2014" else "portaria under DL 279/2009"

end Law.Acts.DL_127_2014.P007
