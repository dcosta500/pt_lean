import Law.Common
import Law.Coimas.Frames

/-!
# DLR 23/2007/A (Azores maritime-tourism regulation, anexo): definitions, licensing, crews, inspections,
# operator duties, coimas

## Articles formalized (all of [anexo])
3 (definitions: maritime-tourism activity, operator, "táxi" up to 12 persons), 10 (authorisation in classified
areas; fishing-tourism opinion: 8-day request, 20-day issue, binding when unfavourable), 11 (45-day decision,
start shifted by the opinion, suspension for extra elements, tacit approval), 12 (revocation grounds; 90 days to start;
"violação reiterada" = 3 coimas in one year), 16 (safety crew of auxiliary vessels: >12 persons only inscritos
marítimos, exceptions; collective crew list), 18 (support vessels: registration, 6 cm marking, numbering, who governs),
20 (minimum crew of recreational vessels; jet-ski exceptions, < 60 kW, at most one hour), 21 (one-year inspection,
dry hull inspection every two years), 25 (30-day communications, semester catch reports, statistics), 26 (operator
duties; 5 business days to send complaints), 30 to 39 (coima frames, in euros), 41 (accessory interdiction up to two
years; "violação reiterada" = 2 coimas in one year).

## Modelling choices and readings
* Day counts are `Nat` day indices or elapsed-day inputs; the regulation does not say whether days are calendar or
  business days except art. 26 g) ("dias úteis"), which is an elapsed-business-days input.
* Art. 11 n.º 2: the decision period runs "a partir da data da recepção do mesmo [parecer] ou do termo do prazo
  estabelecido para a sua emissão". Read as: from the receipt of the opinion if it arrives within its 20-day term,
  otherwise from the end of that term (`art11_start`). The 20 days of art. 10 n.º 3 are read as running from the request.
* Art. 11 n.º 3: the suspension adds the suspended days to the deadline (`suspendedDays` input).
* Art. 11 n.º 1 says the 45 days count from the receipt of the application although it opens with "concluído o
  processo"; we follow the explicit "a contar da data da recepção do requerimento".
* Art. 16: tonnage in tenths of tAB; pre-existing activity is an input. N.º 3 applies to "todas as embarcações cujo meio
  principal de propulsão seja a vela"; this overlaps n.º 1 for sail auxiliaries with more than 12 persons
  (`art16_sail_overlap`). We read n.º 3 as the special rule (sail wins). Note only.
* Art. 20 n.º 5: power in watts (< 60 000 W), rental duration in minutes (≤ 60).
* Art. 21: "um ano" / "de dois em dois anos" read as the same calendar day one / two years later (a 29 February
  inspection has an invalid anniversary date; edge ignored).
* Art. 25 b): "até ao final de cada semestre": the report for a capture is due by 30 June or 31 December of the capture's
  semester.
* Coimas: euro amounts as `Nat` euros; the regulation does not distinguish natural and legal persons nor dolo and
  negligence.
* Judgment-laden duties (art. 26 h), i), j); art. 18 n.º 4 restrictions; art. 16 n.º 2 "manifesta insuficiência") are
  `Bool` inputs.

## Notes (not findings)
* "Violação reiterada" is defined twice with different thresholds: three coimas in one year for revocation
  (art. 12 n.º 2) and two for the accessory interdiction (art. 41 b), which also counts other navigation or marine
  protection norms). Each definition is expressly scoped ("Para efeitos da alínea d)", "para este efeito"), so this is
  a drafting choice, not an inconsistency (`reiterated_thresholds_differ`).
* Art. 11 n.º 4 tacit approval does not exclude cases where the binding unfavourable opinion of art. 10 n.º 3 was
  issued but no decision was taken (`art11_tacit_despite_unfavourable`). The general administrative-law limits on tacit
  approval (not in this batch) may resolve this; note only.
* Art. 20 n.º 5 lets jet skis be rented to persons without a navigator's licence, while art. 26 c) conditions rental
  without crew on checking the users' habilitations. Read n.º 5 as a special exception (`art20_n5_vs_art26c`). Note only.
* The coima maxima of 3740 € stay within the RGCO default maximum for natural persons (3740,98 €), imported from
  `Law.Coimas` (`frames_within_rgco_natural`).
* Art. 36 cites art. 8, 16 and 20; art. 35 cites art. 8, 14, 15, 19, 21 to 24; the cited articles outside this batch were
  not read; the offences are modelled by their own descriptions.

## Findings
None.

## Left out
Art. 3 b) (competent bodies, organisational); art. 16 n.º 5 (principles of merchant vessels); art. 18 n.º 3 "em número a
definir"; art. 20 n.º 2 (who fixes the crew); art. 25 c) deadline (fixed case by case: an input).
-/

namespace Law.Acts.DLR_23_2007_A.P007

/-! ## Art. 3 — definitions -/

/-- Kinds of service listed in art. 3 a). -/
inductive ServiceKind where
  | cultural | leisure | touristFishing | commercialPromotion | taxi | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2007/A [anexo] art. 3 a) (vigor 1900-01-01). Maritime-tourism activity: one of the listed services,
using vessels, for profit. -/
def isMaritimeTourism (k : ServiceKind) (usesVessels forProfit : Bool) : Bool :=
  k != .other && usesVessels && forProfit

/-- Source: DLR 23/2007/A [anexo] art. 3 c) (vigor 1900-01-01). Operator: a natural or legal person whose object refers
to the activity and who is habilitated under the regulation. -/
def isOperator (objectRefersActivity habilitated : Bool) : Bool := objectRefersActivity && habilitated

/-- Source: DLR 23/2007/A [anexo] art. 3 d) (vigor 1900-01-01). «Táxi»: vessel registered as local or port auxiliary,
carrying up to 12 persons excluding crew, for maritime taxi services. -/
def isTaxi (registeredLocalOrPortAux : Bool) (persons : Nat) (forTaxiService : Bool) : Bool :=
  registeredLocalOrPortAux && persons ≤ 12 && forTaxiService

/-! ## Art. 10 — specific licensing -/

/-- Source: DLR 23/2007/A [anexo] art. 10 n.º 1 (vigor 1900-01-01). In a classified area the activity also needs the
authorisation of the competent regional directorate (besides the licence). -/
def art10_mayOperate (licensed inClassifiedArea areaAuthorised : Bool) : Bool :=
  licensed && (!inClassifiedArea || areaAuthorised)

/-- Source: DLR 23/2007/A [anexo] art. 10 n.º 2 (vigor 1900-01-01). Days from receipt of the application within which
the fisheries opinion must be requested (tourist-fishing modality). -/
def opinionRequestDays : Nat := 8

/-- Source: DLR 23/2007/A [anexo] art. 10 n.º 2 (vigor 1900-01-01). The request is timely if made within 8 days of
receipt (only required for tourist fishing). -/
def art10_requestTimely (k : ServiceKind) (daysAfterReceipt : Nat) : Bool :=
  k != .touristFishing || daysAfterReceipt ≤ opinionRequestDays

/-- Source: DLR 23/2007/A [anexo] art. 10 n.º 3 (vigor 1900-01-01). Maximum days to issue the opinion. -/
def opinionIssueDays : Nat := 20

inductive Opinion where
  | favourable | unfavourable
  deriving DecidableEq, Repr

/-- Source: DLR 23/2007/A [anexo] art. 10 n.º 3 (vigor 1900-01-01). The opinion is binding when unfavourable: an
express decision granting the licence is then not allowed. -/
def art10_grantAllowed (op : Option Opinion) : Bool := op != some .unfavourable

/-! ## Art. 11 — decision and tacit approval -/

/-- Source: DLR 23/2007/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). Days to decide and issue the licence. -/
def decisionDays : Nat := 45

/-- Opinion procedure: day the opinion was requested and day it was received (if any). -/
structure OpinionProc where
  requestDay : Nat
  receivedDay : Option Nat

/-- Source: DLR 23/2007/A [anexo] art. 11 n.º 2 (vigor 1900-01-01). Start of the decision period: the receipt day of the
application; with an opinion, its receipt if within the 20-day term, else the end of that term. -/
def art11_start (receiptDay : Nat) : Option OpinionProc → Nat
  | none => receiptDay
  | some p =>
    let termEnd := p.requestDay + opinionIssueDays
    match p.receivedDay with
    | some r => if r ≤ termEnd then r else termEnd
    | none => termEnd

/-- Source: DLR 23/2007/A [anexo] art. 11 n.os 1 a 3 (vigor 1900-01-01). Last day for the decision: start + 45 days,
extended by the days suspended while extra elements are awaited. -/
def art11_deadline (receiptDay : Nat) (op : Option OpinionProc) (suspendedDays : Nat) : Nat :=
  art11_start receiptDay op + decisionDays + suspendedDays

/-- Source: DLR 23/2007/A [anexo] art. 11 n.º 4 (vigor 1900-01-01). Tacit approval when no decision is taken by the
deadline (`decisionDay = none` means none yet, `today` is the current day index). -/
def art11_tacitApproval (receiptDay : Nat) (op : Option OpinionProc) (suspendedDays : Nat)
    (decisionDay : Option Nat) (today : Nat) : Bool :=
  let dl := art11_deadline receiptDay op suspendedDays
  match decisionDay with
  | some d => decide (dl < d) && decide (dl < today)
  | none => decide (dl < today)

/-- With a timely opinion request, the decision deadline is at most 8 + 20 + 45 = 73 days after receipt (plus
suspensions). -/
theorem art11_max_with_opinion (rcpt s : Nat) (p : OpinionProc)
    (h : p.requestDay ≤ rcpt + opinionRequestDays) :
    art11_deadline rcpt (some p) s ≤ rcpt + 73 + s := by
  obtain ⟨q, rec⟩ := p
  unfold opinionRequestDays at h
  simp only at h
  cases rec with
  | none => simp [art11_deadline, art11_start, opinionIssueDays, decisionDays]; omega
  | some r =>
    simp only [art11_deadline, art11_start, opinionIssueDays, decisionDays]
    split <;> omega

/-- The opinion can only delay the deadline, never shorten it below receipt + 45, if requested after receipt and
received after the request. -/
theorem art11_opinion_never_shortens (rcpt s : Nat) (p : OpinionProc) (h : rcpt ≤ p.requestDay)
    (hr : ∀ r, p.receivedDay = some r → p.requestDay ≤ r) :
    art11_deadline rcpt none s ≤ art11_deadline rcpt (some p) s := by
  obtain ⟨q, rec⟩ := p
  simp only at h hr
  cases rec with
  | none => simp [art11_deadline, art11_start, opinionIssueDays]; omega
  | some r =>
    have := hr r rfl
    simp only [art11_deadline, art11_start, opinionIssueDays]
    split <;> omega

/-- Note: a binding unfavourable opinion does not prevent tacit approval if no decision is taken. -/
theorem art11_tacit_despite_unfavourable :
    art10_grantAllowed (some .unfavourable) = false ∧
    art11_tacitApproval 0 (some ⟨5, some 10⟩) 0 none 60 = true := by decide

/-! ## Art. 12 — revocation -/

/-- Source: DLR 23/2007/A [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Days after issue within which the activity must
start. -/
def startDays : Nat := 90

/-- Source: DLR 23/2007/A [anexo] art. 12 n.º 2 (vigor 1900-01-01). Reiterated violation for revocation: at least three
contra-ordenações punishable with coima within one year. -/
def art12_reiterated (coimasInOneYear : Nat) : Bool := 3 ≤ coimasInOneYear

structure RevocationFacts where
  requestedByHolder : Bool
  started : Bool
  daysSinceIssue : Nat
  insuranceLapsed : Bool
  coimasInOneYear : Nat

/-- Source: DLR 23/2007/A [anexo] art. 12 n.º 1 (vigor 1900-01-01). The licence may be revoked on request, if the
activity did not start within 90 days of issue, if the required civil-liability insurance lapsed, or on reiterated
violation. -/
def art12_mayRevoke (f : RevocationFacts) : Bool :=
  f.requestedByHolder || (!f.started && decide (startDays < f.daysSinceIssue)) || f.insuranceLapsed ||
  art12_reiterated f.coimasInOneYear

/-! ## Art. 16 — safety crew of auxiliary vessels -/

structure CrewCase where
  auxiliary : Bool
  persons : Nat          -- excluding crew
  sailPropelled : Bool
  tonnageTenthsTAB : Nat
  preExisting : Bool     -- already in the activity under earlier legislation
  exceptionalAuth : Bool -- n.º 2 authorisation (manifest shortage of inscritos marítimos)

/-- Source: DLR 23/2007/A [anexo] art. 16 n.os 3 e 4 (vigor 1900-01-01). Cases where recreational navigators may form the
safety crew without special authorisation: up to 12 persons, sail propulsion, or pre-existing auxiliaries under 20 tAB. -/
def art16_n3n4 (c : CrewCase) : Bool :=
  c.persons ≤ 12 || c.sailPropelled || (c.auxiliary && c.tonnageTenthsTAB < 200 && c.preExisting)

/-- Source: DLR 23/2007/A [anexo] art. 16 n.os 1 a 4 (vigor 1900-01-01). May the safety crew include recreational
navigators? Auxiliaries with more than 12 persons need inscritos marítimos unless n.º 2 authorisation or n.os 3/4 apply
(n.º 3 read as special rule for sail). -/
def art16_recreationalCrewAllowed (c : CrewCase) : Bool :=
  art16_n3n4 c || (c.auxiliary && c.exceptionalAuth)

/-- Source: DLR 23/2007/A [anexo] art. 16 n.º 1 (vigor 1900-01-01). Literal n.º 1 alone: auxiliary with more than 12
persons → only inscritos marítimos. -/
def art16_n1_onlyInscritos (c : CrewCase) : Bool := c.auxiliary && 12 < c.persons

/-- Overlap of n.º 1 and n.º 3: a sail auxiliary with 13 persons falls under both. -/
theorem art16_sail_overlap :
    let c : CrewCase := ⟨true, 13, true, 500, false, false⟩
    art16_n1_onlyInscritos c = true ∧ art16_n3n4 c = true := by decide

/-- Outside the overlap, n.º 1 and n.os 3/4 are complementary: a non-sail, non-pre-existing auxiliary needs inscritos
exactly when it carries more than 12 persons (absent n.º 2 authorisation). -/
theorem art16_threshold (p t : Nat) :
    art16_recreationalCrewAllowed ⟨true, p, false, t, false, false⟩ = !(art16_n1_onlyInscritos ⟨true, p, false, t, false, false⟩) := by
  by_cases hp : p ≤ 12
  · simp [art16_recreationalCrewAllowed, art16_n3n4, art16_n1_onlyInscritos, hp]
  · simp [art16_recreationalCrewAllowed, art16_n3n4, art16_n1_onlyInscritos, hp]; omega

/-- Source: DLR 23/2007/A [anexo] art. 16 n.º 3 (vigor 1900-01-01). Under n.º 3 the vessel must be governed by a holder
of a licence adequate to the vessel type and area. -/
def art16_governOk (c : CrewCase) (governorHasAdequateCarta governorInscrito : Bool) : Bool :=
  governorInscrito || (art16_recreationalCrewAllowed c && governorHasAdequateCarta)

/-- Source: DLR 23/2007/A [anexo] art. 16 n.º 6 (vigor 1900-01-01). A collective crew list may be issued for an operator
with a regular activity using more than one vessel, all operating in or from the same capitania. -/
def art16_collectiveRol (regularActivity : Bool) (vessels : Nat) (sameCapitania : Bool) : Bool :=
  regularActivity && 1 < vessels && sameCapitania

/-! ## Art. 18 — support vessels -/

/-- Source: DLR 23/2007/A [anexo] art. 18 n.º 1 (vigor 1900-01-01). A support vessel: small craft supporting the main
vessel, recorded in its property title after inspection and approval. -/
def art18_isSupport (smallCraft supportsMain recordedInTitle inspectedApproved : Bool) : Bool :=
  smallCraft && supportsMain && recordedInTitle && inspectedApproved

/-- Source: DLR 23/2007/A [anexo] art. 18 n.º 2 (vigor 1900-01-01). Hull marking: main-vessel name followed by «apoio»,
letters at least 6 cm (60 mm), numbered when more than one, passenger capacity respected. -/
def art18_markingOk (nameAndApoio : Bool) (letterHeightMm : Nat) (supportCount : Nat) (numbered : Bool)
    (passengers capacity : Nat) : Bool :=
  nameAndApoio && 60 ≤ letterHeightMm && (supportCount ≤ 1 || numbered) && passengers ≤ capacity

/-- Source: DLR 23/2007/A [anexo] art. 18 n.º 3 (vigor 1900-01-01). Governed by inscritos marítimos or recreational
navigators; main-vessel crew may be used if the main vessel's minimum safety norms (moored or anchored) are respected. -/
def art18_governOk (inscritoOrNavigator fromMainCrew mainSafetyKept : Bool) : Bool :=
  inscritoOrNavigator && (!fromMainCrew || mainSafetyKept)

/-- Source: DLR 23/2007/A [anexo] art. 18 n.os 1 a 4 (vigor 1900-01-01). Lawful use of a support vessel (n.º 4
restrictions as an input); a violation is the offence of art. 38. -/
def art18_useOk (isSupport markingOk governOk notRestricted : Bool) : Bool :=
  isSupport && markingOk && governOk && notRestricted

/-! ## Art. 20 — crew of recreational vessels; jet skis -/

inductive Rental where
  | none | withoutCrew | withCrew
  deriving DecidableEq, Repr

/-- Source: DLR 23/2007/A [anexo] art. 20 n.os 1, 3 e 4 (vigor 1900-01-01). Is the minimum safety crew required?
Not for rental without crew (only the recreational-navigation rules apply), nor for jet skis rented with crew. -/
def art20_minCrewRequired (r : Rental) (jetSki : Bool) : Bool :=
  r != .withoutCrew && !(jetSki && r == .withCrew)

/-- Source: DLR 23/2007/A [anexo] art. 20 n.º 5 (vigor 1900-01-01). Jet skis may be rented to persons without a
navigator's licence if under 60 kW, with remote traction cut-off, in a signalled and buoyed circuit supported by a
dedicated vessel, for at most one hour. -/
def art20_rentToUnlicensed (powerW : Nat) (remoteCutoff circuitMarked dedicatedSupport : Bool)
    (minutes : Nat) : Bool :=
  powerW < 60000 && remoteCutoff && circuitMarked && dedicatedSupport && minutes ≤ 60

/-- Source: DLR 23/2007/A [anexo] art. 26 c) (vigor 1900-01-01). Rental without crew is conditioned on checking the users'
habilitations; with art. 20 n.º 5 read as special exception for jet skis. -/
def art26c_rentalOk (userLicensed : Bool) (n5Exception : Bool) : Bool := userLicensed || n5Exception

/-- Art. 20 n.º 5 lets a 59 kW jet ski be rented for one hour to an unlicensed user, which art. 26 c) alone would not. -/
theorem art20_n5_vs_art26c :
    art20_rentToUnlicensed 59000 true true true 60 = true ∧ art26c_rentalOk false false = false ∧
    art26c_rentalOk false (art20_rentToUnlicensed 59000 true true true 60) = true := by decide

/-- The n.º 5 exception is lost at exactly 60 kW or 61 minutes. -/
theorem art20_n5_cliffs (b1 b2 b3 : Bool) (m : Nat) :
    art20_rentToUnlicensed 60000 b1 b2 b3 m = false ∧ art20_rentToUnlicensed 0 b1 b2 b3 61 = false := by
  simp [art20_rentToUnlicensed]

/-! ## Art. 21 — inspections -/

/-- Same calendar day `k` years later. -/
def plusYears (d : Date) (k : Nat) : Date := { d with y := d.y + k }

/-- Source: DLR 23/2007/A [anexo] art. 21 (vigor 1900-01-01). A recreational vessel may be used in the activity only with
a valid inspection (valid one year, annual renewal) and a dry hull inspection within the last two years. -/
def art21_mayUse (lastInspection lastHullInspection today : Date) : Bool :=
  decide (today < plusYears lastInspection 1) && decide (today < plusYears lastHullInspection 2)

/-! ## Art. 25 — mandatory communications -/

/-- Source: DLR 23/2007/A [anexo] art. 25 a) (vigor 1900-01-01). Start date, changes to the licensing file and insurance
changes are communicated within 30 days. -/
def art25a_timely (daysAfterEvent : Nat) : Bool := daysAfterEvent ≤ 30

/-- Source: DLR 23/2007/A [anexo] art. 25 b) (vigor 1900-01-01). Catch reports are due by the end of the semester of the
capture. -/
def art25b_due (capture : Date) : Date :=
  if capture.m ≤ 6 then ⟨capture.y, 6, 30⟩ else ⟨capture.y, 12, 31⟩

/-- Source: DLR 23/2007/A [anexo] art. 25 (vigor 1900-01-01). All communications in time (c): the specially set deadline
is an input). -/
def art25_compliant (aDays : List Nat) (catches : List (Date × Date)) (statsOnTime : Bool) : Bool :=
  aDays.all art25a_timely && catches.all (fun (cap, sent) => decide (sent ≤ art25b_due cap)) && statsOnTime

/-! ## Art. 26 — other duties -/

structure Duties26 where
  pricesPosted : Bool          -- a)
  adsIdentified : Bool         -- b)
  rentalChecked : Bool         -- c) (with art. 20 n.º 5, see `art26c_rentalOk`)
  licenceShown : Bool          -- d)
  complaintsBook : Bool        -- e)
  complaintsSign : Bool        -- f)
  complaintsSentBusinessDays : List Nat  -- g) business days taken to send each complaint
  upkeep : Bool                -- h)
  customerCare : Bool          -- i)
  cooperation : Bool           -- j)

/-- Source: DLR 23/2007/A [anexo] art. 26 (vigor 1900-01-01). Operator duties; g) complaints originals sent within 5
business days. Breach of any is the offence of art. 33. -/
def art26_compliant (d : Duties26) : Bool :=
  d.pricesPosted && d.adsIdentified && d.rentalChecked && d.licenceShown && d.complaintsBook && d.complaintsSign &&
  d.complaintsSentBusinessDays.all (· ≤ 5) && d.upkeep && d.customerCare && d.cooperation

/-! ## Arts. 30 to 39 — coimas -/

structure Frame where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

inductive Offence where
  | noLicence          -- art. 30
  | noInsurance        -- art. 31
  | communications     -- art. 32 (art. 25)
  | otherDuties        -- art. 33 (art. 26)
  | unmarkedVessel     -- art. 34
  | unsafeVessel       -- art. 35
  | unqualifiedGovernor -- art. 36
  | noAssistanceVessel -- art. 37
  | supportVessel      -- art. 38 (art. 18)
  | recreationalModality -- art. 39
  deriving DecidableEq, Repr

/-- Source: DLR 23/2007/A [anexo] art. 30 (vigor 1900-01-01). Activity without licence: 500 € to 3740 €.
Source: DLR 23/2007/A [anexo] art. 31 (vigor 1900-01-01). No valid civil-liability insurance: 500 € to 3740 €.
Source: DLR 23/2007/A [anexo] art. 32 (vigor 1900-01-01). Communications of art. 25 missing or late: 250 € to 1500 €.
Source: DLR 23/2007/A [anexo] art. 33 (vigor 1900-01-01). Breach of an art. 26 duty: 250 € to 1500 €.
Source: DLR 23/2007/A [anexo] art. 34 (vigor 1900-01-01). Vessels not duly marked: 250 € to 1500 €.
Source: DLR 23/2007/A [anexo] art. 35 (vigor 1900-01-01). Unsafe or non-permitted vessels: 500 € to 3740 €.
Source: DLR 23/2007/A [anexo] art. 36 (vigor 1900-01-01). Governing without habilitation: 500 € to 3740 €.
Source: DLR 23/2007/A [anexo] art. 37 (vigor 1900-01-01). No assistance vessel: 250 € to 1500 €.
Source: DLR 23/2007/A [anexo] art. 38 (vigor 1900-01-01). Support vessels against art. 18: 250 € to 1500 €.
Source: DLR 23/2007/A [anexo] art. 39 (vigor 1900-01-01). Recreational vessels in a non-permitted modality: 250 € to 1500 €. -/
def frame : Offence → Frame
  | .noLicence | .noInsurance | .unsafeVessel | .unqualifiedGovernor => ⟨500, 3740⟩
  | .communications | .otherDuties | .unmarkedVessel | .noAssistanceVessel | .supportVessel
  | .recreationalModality => ⟨250, 1500⟩

/-- A concrete coima `c` (euros) is within the frame. -/
def coimaAllowed (o : Offence) (c : Nat) : Bool := (frame o).min ≤ c && c ≤ (frame o).max

def allOffences : List Offence :=
  [.noLicence, .noInsurance, .communications, .otherDuties, .unmarkedVessel, .unsafeVessel,
   .unqualifiedGovernor, .noAssistanceVessel, .supportVessel, .recreationalModality]

/-- Every frame lies within the RGCO default frame for natural persons (3,74 € to 3740,98 €; cents in `Law.Coimas`). -/
theorem frames_within_rgco_natural :
    allOffences.all (fun o => decide (Law.Coimas.rgcoMinNat ≤ (frame o).min * 100) &&
      decide ((frame o).max * 100 ≤ Law.Coimas.rgcoMaxNat)) = true := by decide

/-- Every art. 26 breach falls in the art. 33 frame: an operator not compliant is exposed to at least 250 €. -/
theorem art33_min_exposure : (frame .otherDuties).min = 250 ∧ coimaAllowed .otherDuties 249 = false := by decide

/-! ## Art. 41 — accessory sanction -/

/-- Source: DLR 23/2007/A [anexo] art. 41 b) (vigor 1900-01-01). Reiterated violation for the accessory sanction: at
least two contra-ordenações punishable with coima within one year (also counting other navigation and marine-protection
norms). -/
def art41_reiterated (coimasInOneYear : Nat) : Bool := 2 ≤ coimasInOneYear

/-- Source: DLR 23/2007/A [anexo] art. 41 (vigor 1900-01-01). Interdiction of the activity, up to two years (24 months),
may be imposed on conviction under art. 31 or on reiterated violation. -/
def art41_interdictionAllowed (convictedArt31 : Bool) (coimasInOneYear months : Nat) : Bool :=
  (convictedArt31 || art41_reiterated coimasInOneYear) && months ≤ 24

/-- The two definitions of "violação reiterada" differ exactly at two coimas in a year. -/
theorem reiterated_thresholds_differ (n : Nat) :
    art41_reiterated n ≠ art12_reiterated n ↔ n = 2 := by
  simp [art41_reiterated, art12_reiterated]
  omega

/-- Two coimas in a year allow a two-year interdiction but not revocation for reiterated violation. -/
theorem two_coimas_interdiction_not_revocation :
    art41_interdictionAllowed false 2 24 = true ∧
    art12_mayRevoke ⟨false, true, 0, false, 2⟩ = false := by decide

end Law.Acts.DLR_23_2007_A.P007
