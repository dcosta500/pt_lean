import Law.Common

/-!
# DL 15/2022 (SEN) — production licence revocation, ZAER sector programme, environmental incidences, municipal
# transfers, RAN, certification, over-equipment, self-consumption (UPAC, ACC), metering

## Articles formalized (`DL 15/2022 [decreto]`)
39, 40-C, 40-D, 42-A, 45, 46, 48, 49, 50, 57, 64, 69, 81-A, 82, 84, 85, 86, 87, 89, 91, 94 (the whole batch).

## Modelling choices and readings
* Periods in "dias" are day numbers (`Day := Nat`) and are added as plain calendar days; the statute gives no counting
  rule here. Periods in months or years use `Law.Date` with `addMonths`, which clamps the day to the end of the month.
* Power is in watts (W) or volt-amperes (VA); 1 MW = 1 000 000 W. Only art. 49 uses kVA, so that the compensation of
  € 1 500 per MVA is an exact integer number of cents (150 cents per kVA).
* Matters left to judgment (the complexity that allows an extension, the justified need for an exemption, whether a
  beneficiary opposes on a listed ground) are `Bool` inputs.
* A deemed approval or deemed issue ("equivale a parecer favorável", "deferimento tácito", "considera-se atribuído")
  takes effect on the day after the last day of the period.
* 39 n.º 1 e): "abandonar … ou interromper … por um período … igual ou superior a seis meses" is read as: the six
  months in the year are required for abandonment as well as for interruption, and the lack of technical or capacity
  justification is required in both cases.
* 48 n.º 3: the three limbs a) b) c) are alternatives; n.º 4 restricts only limb a).
* 82 n.º 2 b): "não exceda os limiares da alínea b) do número anterior" is read (`reinspection`) as: every power change
  that is not a substantial alteration requires a new inspection. The narrower reading, only the 20 % band of UPAC above
  1 MW, is `reinspectionNarrow`; `reinspection_readings_differ` gives a case where they differ.
* 87 n.º 1: the default sharing is pro rata to measured consumption; numerators are kept over the common denominator
  (total consumption), so nothing is rounded.
* 49 n.º 7: the share of each municipality is proportional to its area, kept as a numerator over the total area.

## Findings
None.

## Left out
* 39 n.º 3 (weight given to a cure is a matter of the decision), 40-C n.º 1, n.º 3–5, n.º 9–11 (competence, environmental
  assessment, composition of the commission, publication, review), 40-D n.º 1–2 and n.º 4–5 (content of the opinion,
  no remuneration), 42-A n.º 1–3 (what the applicant files), 45 n.º 7 (ICNF consulted), 46 n.º 3 (dispensing an opinion
  under DL 140/99), 48 n.º 2 and n.º 5, 49 n.º 2, n.º 4 (uses of the cash compensation) and n.º 9, 50 n.º 1 beyond the
  filing duty, 57 n.º 1–3, n.º 6–7, n.º 9 and n.º 11, 64 (only the permission and the unchanged connection power),
  69 n.º 3–8 and n.º 11, 84 n.º 3–6 (duties of the installer), 85 n.º 1, n.º 3, n.º 8–9, 86 n.º 2–6 (EGAC, ERSE
  regulation, liability), 87 n.º 2–11 and n.º 13 (modes of sharing, ERSE regulation, operator duties), 89 n.º 1–2
  (CIVA self-billing procedure), 91 n.º 1 and n.º 3.
-/

namespace Law.Acts.DL_15_2022.P002

open Law

/-- A day, as a day number. -/
abbrev Day := Nat

/-- Add `k` months to a date; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years to a date; 29 February in a year without it becomes 28 February. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 39 — revocation of the production licence -/

/-- Facts about the licence holder relevant to revocation. -/
structure Holder where
  /-- fails the duties of the activity, under the law and the licence -/
  breachesDuties : Bool
  /-- does not comply with determinations of the technical inspection -/
  ignoresInspection : Bool
  /-- liability insurance not taken out or not kept up to date -/
  insuranceLapsed : Bool
  /-- number of consecutive failures to send the art. 31 n.º 2 information to DGEG and ERSE -/
  consecutiveReportFailures : Nat
  /-- abandoned the installations -/
  abandoned : Bool
  /-- interrupted the licensed activity -/
  interrupted : Bool
  /-- months, continuous or not, of abandonment or interruption within one year -/
  monthsOutInYear : Nat
  /-- the stoppage is explained by technical reasons or by a capacity mechanism or system service -/
  stoppageJustified : Bool
  /-- made substantial changes without licensing under this decree-law -/
  unlicensedSubstantialChange : Bool

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 a) (vigor 1900-01-01). Breach of the duties of the activity. -/
def groundA (h : Holder) : Bool := h.breachesDuties

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 b) (vigor 1900-01-01). Non-compliance with inspection determinations. -/
def groundB (h : Holder) : Bool := h.ignoresInspection

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 c) (vigor 1900-01-01). Civil liability insurance not constituted or kept up to date. -/
def groundC (h : Holder) : Bool := h.insuranceLapsed

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 d) (vigor 1900-01-01). Failure to send the information twice in a row. -/
def groundD (h : Holder) : Bool := decide (2 ≤ h.consecutiveReportFailures)

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 e) (vigor 1900-01-01). Abandonment or interruption for six months or more
in a year, not justified by technical reasons or a capacity mechanism or system service. -/
def groundE (h : Holder) : Bool :=
  (h.abandoned || h.interrupted) && decide (6 ≤ h.monthsOutInYear) && !h.stoppageJustified

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 f) (vigor 1900-01-01). Substantial changes without licensing. -/
def groundF (h : Holder) : Bool := h.unlicensedSubstantialChange

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The licensing entity may revoke the licence when
at least one of the grounds a) to f) holds. -/
def mayRevoke (h : Holder) : Bool :=
  groundA h || groundB h || groundC h || groundD h || groundE h || groundF h

/-- Source: DL 15/2022 [decreto] art. 39 n.º 2 (vigor 1900-01-01). A revocation decision is lawful only on a ground and
after the prior hearing of the holder. -/
def revocationLawful (h : Holder) (heardHolder : Bool) : Bool := mayRevoke h && heardHolder

/-- Source: DL 15/2022 [decreto] art. 39 n.º 4 (vigor 1900-01-01). DGEG has a right of first refusal on a sale of the
installations only when the revocation was for abandonment under n.º 1 e). -/
def dgegPreemption (h : Holder) (revokedForGroundE : Bool) (sale : Bool) : Bool :=
  revokedForGroundE && groundE h && h.abandoned && sale

/-- Who must be told of a revocation. -/
inductive Recipient
  | networkOperators | globalSystemManager | cur
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 39 n.º 5 (vigor 1900-01-01). The revocation is communicated to the network
operators and the global SEN manager, and also to the CUR or last-resort aggregator when the plant is under guaranteed
remuneration or another supported regime. -/
def revocationRecipients (supported : Bool) : List Recipient :=
  [.networkOperators, .globalSystemManager] ++ (if supported then [.cur] else [])

/-- Five months out in a year is not a ground under e). -/
theorem five_months_not_ground (h : Holder) (hm : h.monthsOutInYear = 5) : groundE h = false := by
  simp [groundE, hm]

/-- A single missed report is not a ground under d); two consecutive ones are. -/
theorem one_failure_not_ground (h : Holder) (hf : h.consecutiveReportFailures = 1) : groundD h = false := by
  simp [groundD, hf]

/-- Without a hearing no revocation is lawful, whatever the grounds. -/
theorem no_hearing_unlawful (h : Holder) : revocationLawful h false = false := by
  simp [revocationLawful]

/-! ## Art. 40-C — drawing up the ZAER sector programme -/

/-- Entity drawing up the sector programme. -/
inductive Author | emer2030 | dgeg
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 1 (vigor 1900-01-01). EMER 2030 draws up the programme; DGEG succeeds
it when EMER 2030 is extinguished. -/
def programmeAuthor (emerExtinct : Bool) : Author := if emerExtinct then .dgeg else .emer2030

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 2 (vigor 1900-01-01). The RNT and RND operators must be heard when the
ZAER include network or storage infrastructure needed to integrate renewables. -/
def mustHearOperators (coversNetworkOrStorage : Bool) : Bool := coversNetworkOrStorage

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 6 (vigor 1900-01-01). Public consultation lasts at least 30 days. -/
def consultationLengthOk (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 7 (vigor 1900-01-01). The municipalities concerned are notified with the
submission to public consultation and have 30 days to pronounce themselves. -/
def municipalDeadline (submission : Day) : Day := submission + 30

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 8 (vigor 1900-01-01). If some municipality is unfavourable, the author must
seek to reconcile the final version with its grounds. -/
def mustReconcile (anyMunicipalityUnfavourable : Bool) : Bool := anyMunicipalityUnfavourable

/-- A municipality notified on the day of the submission answers no later than the earliest end of the public
consultation, so its pronouncement can still be taken into account in the consultation report. -/
theorem municipal_window_within_consultation (submission len : Nat) (h : consultationLengthOk len = true) :
    municipalDeadline submission ≤ submission + len := by
  simp [consultationLengthOk, municipalDeadline] at *
  omega

/-! ## Art. 40-D — advisory commission -/

/-- Source: DL 15/2022 [decreto] art. 40-D n.º 3 (vigor 1900-01-01). The opinion is due in 30 days, and the period may be
extended by an equal period given the complexity of the matter. -/
def opinionDeadline (start : Day) (extendedForComplexity : Bool) : Day :=
  start + (if extendedForComplexity then 30 + 30 else 30)

/-- The opinion is never due later than 60 days after the start. -/
theorem opinion_deadline_le_60 (start : Day) (e : Bool) : opinionDeadline start e ≤ start + 60 := by
  cases e <;> simp [opinionDeadline]

/-! ## Art. 42-A — environmental conformity of projects in ZAER -/

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 4–5 (vigor 2026-08-28). The result of the environmental appraisal is notified
within 45 days of the day all sufficient information was filed, or 30 days for repowering of renewable plants and their
connection or storage infrastructure. -/
def appraisalDeadline (complete : Day) (repowering : Bool) : Day :=
  complete + (if repowering then 30 else 45)

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 6 (vigor 2026-08-28). The AIA authority consulted by DGEG answers within 25
days of receiving the request. -/
def aiaOpinionDeadline (receipt : Day) : Day := receipt + 25

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 7 (vigor 2026-08-28). The project must undergo an environmental impact
assessment when DGEG concludes, with reasons, that it is likely to cause significant adverse impacts not identified in the
programme assessment and which the programme measures cannot minimise. -/
def mustUndergoEIA (dgegConcludesWithReasons likelySignificantUnidentified notMinimisable : Bool) : Bool :=
  dgegConcludesWithReasons && likelySignificantUnidentified && notMinimisable

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 8 b) (vigor 2026-08-28). The assessment is carried out within six months of the
decision of n.º 7; the period may be extended, for extraordinary circumstances only, by at most six months. -/
def eiaMonthsAllowed (extraordinary : Bool) (extensionMonths : Nat) : Option Nat :=
  if extensionMonths = 0 then some 6
  else if extraordinary && decide (extensionMonths ≤ 6) then some (6 + extensionMonths)
  else none

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 9 (vigor 2026-08-28). The member of the Government for energy may exempt wind and
solar PV projects (with hybridisation, repowering, over-equipment, storage and grid connections) from the n.º 1 duty, when the
need to accelerate renewables is duly justified. -/
def exemptionPossible (windOrSolarPV : Bool) (justifiedNeed : Bool) : Bool := windOrSolarPV && justifiedNeed

/-- How an exempted project compensates its adverse effects. -/
inductive Compensation
  | proportionalMitigation | alternativeCompensation | monetary
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 10 (vigor 2026-08-28). An exempted project adopts proportionate mitigation or
compensation measures; monetary compensation is allowed only if no alternative compensation measure can be adopted. -/
def compensationAllowed (c : Compensation) (alternativePossible : Bool) : Bool :=
  match c with
  | .monetary => !alternativePossible
  | _ => true

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 11 (vigor 2026-08-28). If the adverse effects include the loss of protection of
species and ecosystems, the applicant must pay monetary compensation to protection programmes throughout the plant's
operating life. -/
def mustPayMonetaryForSpecies (effectsIncludeLossOfProtection : Bool) : Bool := effectsIncludeLossOfProtection

/-- Repowering is never given more than 30 days for the appraisal, and the AIA authority consulted on the day the file is
complete (25 days) answers inside that period. -/
theorem aia_fits_repowering (complete : Day) :
    aiaOpinionDeadline complete ≤ appraisalDeadline complete true := by
  simp [aiaOpinionDeadline, appraisalDeadline]

/-- The AIA authority has 25 days from the request, so a request later than day 5 after completeness (repowering) or day 20
(other projects) can run past the appraisal deadline: the statute does not say by when DGEG must consult. -/
theorem aia_may_overrun (complete : Day) :
    appraisalDeadline complete true < aiaOpinionDeadline (complete + 6) ∧
    appraisalDeadline complete false < aiaOpinionDeadline (complete + 21) := by
  simp [aiaOpinionDeadline, appraisalDeadline]; try omega

/-- With an extension for extraordinary circumstances the assessment takes at most twelve months. -/
theorem eia_at_most_twelve (e : Bool) (x n : Nat) (h : eiaMonthsAllowed e x = some n) : n ≤ 12 := by
  unfold eiaMonthsAllowed at h
  split at h
  · simp at h; omega
  · split at h
    · rename_i hc
      simp at h hc; omega
    · simp at h

/-- No extension is granted without extraordinary circumstances. -/
theorem eia_no_extension_without_reason (x : Nat) (hx : x ≠ 0) : eiaMonthsAllowed false x = none := by
  simp [eiaMonthsAllowed, hx]

/-! ## Art. 45 — procedure for analysing environmental incidences -/

/-- Source: DL 15/2022 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The CCDR has 10 days from receipt to check conformity. -/
def conformityCheckDeadline (receipt : Day) : Day := receipt + 10

/-- Source: DL 15/2022 [decreto] art. 45 n.º 2 (vigor 1900-01-01). On non-conformity the CCDR asks once for additional
documents and fixes a period of at most 50 days; the later periods of the procedure are suspended meanwhile. -/
def additionalPeriodOk (requestsSoFar : Nat) (fixedDays : Nat) : Bool :=
  decide (requestsSoFar = 0) && decide (fixedDays ≤ 50)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The procedure is closed when the additional documents
are not supplied or are insufficient. -/
def procedureClosed (requested : Bool) (supplied sufficient : Bool) : Bool :=
  requested && !(supplied && sufficient)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Within five days of receiving the documents (n.º 2) or
the additional ones, the CCDR informs the licensing entity and opens a public consultation of 20 days. -/
def consultationOpenDeadline (documentsReceived : Day) : Day := documentsReceived + 5

/-- Source: DL 15/2022 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The public consultation runs for 20 days from its opening. -/
def consultationEnd (opened : Day) : Day := opened + 20

/-- Source: DL 15/2022 [decreto] art. 45 n.º 5 (vigor 1900-01-01). The CCDR writes the consultation report within 10 days. -/
def reportDeadline (consultationEnded : Day) : Day := consultationEnded + 10

/-- Source: DL 15/2022 [decreto] art. 45 n.º 6 (vigor 1900-01-01). The consulted entities have 20 days to pronounce
themselves, unless specific legislation sets another period. -/
def entityDeadline (consulted : Day) (specific : Option Nat) : Day := consulted + specific.getD 20

/-- Source: DL 15/2022 [decreto] art. 45 n.º 8 (vigor 1900-01-01). Silence of an entity within the n.º 6 period, counted
from the day the consultation was promoted, is a favourable opinion; the deemed opinion exists from the day after. -/
def deemedFavourable (consulted : Day) (specific : Option Nat) (opinionIssued : Bool) (today : Day) : Bool :=
  !opinionIssued && decide (entityDeadline consulted specific < today)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 9 (vigor 1900-01-01). The consultations are dispensed when the applicant
files opinions no more than one year old. -/
def consultationDispensed (opinionDate filed : Date) : Bool := decide (filed ≤ addYears opinionDate 1)

/-- The 5 days of n.º 4 (counted from the receipt of the documents) are shorter than the 10 days of n.º 1 to check conformity,
so the consultation of n.º 4 must be opened before the n.º 1 check period ends. -/
theorem check_vs_opening (receipt : Day) :
    consultationOpenDeadline receipt < conformityCheckDeadline receipt := by
  simp [consultationOpenDeadline, conformityCheckDeadline]

/-- Without an extra request already made, a single request up to 50 days is allowed; a second request never is. -/
theorem second_request_never_ok (n d : Nat) (h : n ≠ 0) : additionalPeriodOk n d = false := by
  simp [additionalPeriodOk, h]

/-! ## Art. 46 — decision on the incidences procedure -/

/-- Source: DL 15/2022 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The CCDR decides within 20 days of the consultation report
or of the entities' pronouncement, whichever is later. -/
def decisionDeadline (report entities : Day) : Day := max report entities + 20

/-- Source: DL 15/2022 [decreto] art. 46 n.º 2 (vigor 1900-01-01). With no decision in time, the application is tacitly granted. -/
def tacitGrant (report entities : Day) (decidedInTime : Bool) (today : Day) : Bool :=
  !decidedInTime && decide (decisionDeadline report entities < today)

/-- Source: DL 15/2022 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The opinion under DL 140/99 art. 9 n.º 2 is dispensed
when the incidences decision, or where applicable the AIA, is favourable or conditionally favourable. -/
def opinionDispensed (incidencesFavourableOrConditional aiaFavourableOrConditional : Bool) : Bool :=
  incidencesFavourableOrConditional || aiaFavourableOrConditional

/-- Counted from the start of the consultation, the longest the procedure can take until the decision deadline, with
all the other periods at their maximum and no suspension, is 5 + 20 + 10 + 20 days after the documents are complete
(the entity period of 20 days runs in parallel with the consultation). -/
theorem decision_chain (docs : Day) :
    decisionDeadline (reportDeadline (consultationEnd (consultationOpenDeadline docs)))
        (entityDeadline (consultationOpenDeadline docs) none) = docs + 5 + 20 + 10 + 20 := by
  simp [decisionDeadline, reportDeadline, consultationEnd, consultationOpenDeadline, entityDeadline]
  try omega

/-! ## Art. 48 — urbanisation and building regime -/

/-- Kinds of installation of n.º 1. -/
inductive Install | plant | storage | upac
  deriving DecidableEq, Repr

/-- Result of art. 48 on prior control under the RJUE. -/
inductive Control | notSubject | priorCommunication | rjueArt6AG
  deriving DecidableEq, Repr

/-- Facts of a project for art. 48. -/
structure Project48 where
  kind : Install
  /-- installed power, in W -/
  powerW : Nat
  inZAER : Bool
  /-- PV panels on pre-existing built structures that are not buildings, or placed on the ground in delimited areas -/
  pvOnStructureOrDelimitedGround : Bool
  /-- the property is classified or in the process, or inside a classified set or site, or in a protection zone -/
  classifiedHeritage : Bool
  /-- the installation falls under art. 6.º-A n.º 1 g) of the RJUE -/
  rjue6AG : Bool

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 a) and n.º 4 (vigor 2026-08-28). PV panels on pre-existing structures or ground
in delimited areas are exempt, except on classified heritage. -/
def exemptA (p : Project48) : Bool := p.pvOnStructureOrDelimitedGround && !p.classifiedHeritage

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 b) (vigor 2026-08-28). Projects of n.º 1 with installed power of 1 MW or less. -/
def exemptB (p : Project48) : Bool := decide (p.powerW ≤ 1000000)

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 c) (vigor 2026-08-28). Renewable projects located in a ZAER. -/
def exemptC (p : Project48) : Bool := p.inZAER

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 (vigor 2026-08-28). Not subject to prior control under the RJUE. -/
def exemptFromRJUE (p : Project48) : Bool := exemptA p || exemptB p || exemptC p

/-- Source: DL 15/2022 [decreto] art. 48 n.º 1 (vigor 2026-08-28). Plants, storage and UPAC are subject to prior communication
under the RJUE, unless exempt under n.º 3 or governed by art. 6.º-A n.º 1 g) of the RJUE. -/
def control (p : Project48) : Control :=
  if exemptFromRJUE p then .notSubject
  else if p.rjue6AG then .rjueArt6AG
  else .priorCommunication

/-- Source: DL 15/2022 [decreto] art. 48 n.º 6 (vigor 2026-08-28). A project exempt under n.º 3 that is subject to registration
or prior communication under this decree-law is preceded by notification of the municipality, with proof on the DGEG platform. -/
def needsMunicipalNotification (p : Project48) (subjectToRegistoOrComunicacao : Bool) : Bool :=
  exemptFromRJUE p && subjectToRegistoOrComunicacao

/-- Source: DL 15/2022 [decreto] art. 48 n.º 7 (vigor 2026-08-28). The notification states location, height and footprint, and
the declaration of responsibility. -/
def notificationComplete (location heightAndFootprint termoResponsabilidade : Bool) : Bool :=
  location && heightAndFootprint && termoResponsabilidade

/-- Every project of 1 MW or less is exempt, classified heritage included (n.º 4 limits only limb a). -/
theorem small_always_exempt (p : Project48) (h : p.powerW ≤ 1000000) : control p = .notSubject := by
  simp [control, exemptFromRJUE, exemptB, h]

/-- A project above 1 MW outside a ZAER with no PV exemption needs prior communication (or 6.º-A g) RJUE). -/
theorem large_outside_zaer (p : Project48) (h : 1000000 < p.powerW) (hz : p.inZAER = false)
    (ha : exemptA p = false) : control p ≠ .notSubject := by
  have : ¬ p.powerW ≤ 1000000 := by omega
  simp [control, exemptFromRJUE, exemptB, exemptC, this, hz, ha]
  split <;> simp

/-! ## Art. 49 — transfers to municipalities -/

/-- Source: DL 15/2022 [decreto] art. 49 n.º 1 and n.º 8 (vigor 2024-12-18). The obligation applies to a renewable plant or
storage installation with attributed connection power above 1 MVA; it does not apply to changes of the prior-control title
for repowering or over-equipment, nor to the issue of a title for hybridisation. -/
def transferApplies (connKVA : Nat) (repoweringOrOverEquipmentChange hybridisationTitle : Bool) : Bool :=
  decide (1000 < connKVA) && !repoweringOrOverEquipmentChange && !hybridisationTitle

/-- Source: DL 15/2022 [decreto] art. 49 n.º 1 (vigor 2024-12-18). The UPAC to be handed over has installed power equal to 1 %
of the connection power (both in the same unit, kW against kVA as the text does). -/
def upacMeetsTransfer (connKVA upacKW : Nat) : Bool := decide (100 * upacKW = connKVA)

/-- Source: DL 15/2022 [decreto] art. 49 n.º 3 (vigor 2024-12-18). The cash compensation the municipality may choose instead:
€ 1 500 per MVA of attributed connection power, that is 150 cents per kVA, in cents. -/
def cashCompensationCents (connKVA : Nat) : Nat := 150 * connKVA

/-- Source: DL 15/2022 [decreto] art. 49 n.º 7 (vigor 2024-12-18). With several municipalities, the transfer or compensation is
proportional to the area of each; this is the numerator of the share over the total area. -/
def municipalityShareNumerator (totalCents areaOfMunicipality : Nat) : Nat := totalCents * areaOfMunicipality

/-- Source: DL 15/2022 [decreto] art. 49 n.º 5 (vigor 2024-12-18). The signed protocol, concluded between the production licence
and the operating licence, is a requirement for issuing the operating licence (when the transfer applies). -/
def operatingLicenceMayIssue (transferApplies protocolSigned : Bool) : Bool := !transferApplies || protocolSigned

/-- The shares of the municipalities add up to the whole compensation, when their areas add up to the total area. -/
theorem shares_sum (total : Nat) (areas : List Nat) :
    ((areas.map (municipalityShareNumerator total)).foldr (· + ·) 0) = total * areas.foldr (· + ·) 0 := by
  induction areas with
  | nil => simp
  | cons a t ih =>
    simp only [List.map, List.foldr, municipalityShareNumerator] at *
    rw [ih, Nat.mul_add]

/-- At exactly 1 MVA nothing is due, one kVA above it the compensation is 150 000 + 150 cents. -/
theorem threshold_1MVA :
    transferApplies 1000 false false = false ∧ transferApplies 1001 false false = true ∧
    cashCompensationCents 1000 = 150000 := by decide

/-- The protocol requirement does not bind when the transfer does not apply. -/
theorem no_protocol_needed_if_not_applicable (p : Bool) : operatingLicenceMayIssue false p = true := by
  simp [operatingLicenceMayIssue]

/-! ## Art. 50 — national agricultural reserve (RAN) -/

/-- Source: DL 15/2022 [decreto] art. 50 n.º 1 (vigor 2026-08-28). A request to the regional RAN entities for a project covering
RAN land under DL 73/2009 art. 22 n.º 1 d) must be accompanied by an agricultural development project. -/
def ranRequestComplete (coversRAN : Bool) (agriculturalProjectAttached : Bool) : Bool :=
  !coversRAN || agriculturalProjectAttached

/-- Source: DL 15/2022 [decreto] art. 50 n.º 2 (vigor 2026-08-28). RAN areas in the perimeter are deemed usable for renewable
production when they are under 10 % of the total contracted area and under 1 hectare (10 000 m²). Areas in m². -/
def ranAreaDeemedUsable (ranM2 totalContractedM2 : Nat) : Bool :=
  decide (10 * ranM2 < totalContractedM2) && decide (ranM2 < 10000)

/-- Source: DL 15/2022 [decreto] art. 50 n.º 3 (vigor 2026-08-28). Compliance with DL 73/2009 art. 22 is presumed when use of RAN
for supports and for the passage of internal and connection lines imposes no easement restriction harming the dominant crop. -/
def ranRequirementsPresumed (easementHarmsDominantCrop : Bool) : Bool := !easementHarmsDominantCrop

/-- Source: DL 15/2022 [decreto] art. 50 n.º 4 (vigor 2026-08-28). Agrivoltaic systems on RAN count as part of the agricultural
activity if they respect the rules of the regulations (arts. 244 and 245) and the land keeps its agricultural aptitude. -/
def agrivoltaicIsAgricultural (respectsRegulations keepsAptitude : Bool) : Bool := respectsRegulations && keepsAptitude

/-- A RAN area of 1 hectare or more is never deemed usable, however large the contracted area. -/
theorem one_hectare_never (ran total : Nat) (h : 10000 ≤ ran) : ranAreaDeemedUsable ran total = false := by
  simp [ranAreaDeemedUsable]; omega

/-- Both conditions are strict: exactly 10 % of the area is not enough. -/
theorem ten_percent_strict : ranAreaDeemedUsable 5000 50000 = false ∧ ranAreaDeemedUsable 4999 50000 = true := by decide

/-! ## Art. 57 — certification and connection -/

/-- Source: DL 15/2022 [decreto] art. 57 n.º 4 (vigor 2024-12-18). Filing and paying the inspection request determine the issue
of a provisional operating certificate. -/
def provisionalCertificate (filed paid : Bool) : Bool := filed && paid

/-- Source: DL 15/2022 [decreto] art. 57 n.º 5 (vigor 2024-12-18). If the issue of the certificate is not refused within 10 days
of submission of the inspection report attesting conformity, the certificate is deemed granted and the definitive connection
authorised. -/
def certificateDeemedGranted (reportDay : Day) (reportAttestsConformity refused : Bool) (today : Day) : Bool :=
  reportAttestsConformity && !refused && decide (reportDay + 10 < today)

/-- Source: DL 15/2022 [decreto] art. 57 n.º 8 (vigor 2024-12-18). The registration holder must have periodic inspections every
eight years. -/
def nextPeriodicInspection (last : Date) : Date := addYears last 8

/-- Source: DL 15/2022 [decreto] art. 57 n.º 10 (vigor 2024-12-18). Failing the periodic inspection for a cause attributable to the
holder leads to revocation of the registration by DGEG under art. 58 n.º 4 (after prior hearing, where the holder has not
followed DGEG's recommendations). -/
def periodicInspectionLeadsToRevocation (today : Date) (last : Date) (inspectedSince attributable : Bool) : Bool :=
  !inspectedSince && attributable && decide (nextPeriodicInspection last < today)

/-- A report filed on day d with no refusal is deemed granted from day d + 11 and not before. -/
theorem deemed_grant_from_day_11 (d : Day) :
    certificateDeemedGranted d true false (d + 10) = false ∧ certificateDeemedGranted d true false (d + 11) = true := by
  simp [certificateDeemedGranted]

/-! ## Art. 64 — energy of over-equipment -/

/-- Source: DL 15/2022 [decreto] art. 64 n.º 1 (vigor 1900-01-01). All renewable plants may be over-equipped, except hydroelectric
developments with connection power above 10 MVA. -/
def mayOverEquip (renewable hydro : Bool) (connVA : Nat) : Bool :=
  renewable && !(hydro && decide (10000000 < connVA))

/-- Source: DL 15/2022 [decreto] art. 64 n.º 2 (vigor 1900-01-01). The connection power attributed to the plant is unchanged by the
over-equipment and the injection of its energy. -/
def connectionPowerAfterOverEquip (before : Nat) : Nat := before

/-- A hydro plant of exactly 10 MVA may be over-equipped; one VA more may not. -/
theorem hydro_10MVA_boundary :
    mayOverEquip true true 10000000 = true ∧ mayOverEquip true true 10000001 = false := by decide

/-! ## Art. 69 — legal separation of over-equipment -/

/-- Source: DL 15/2022 [decreto] art. 69 n.º 1 and n.º 2 (vigor 1900-01-01). Over-equipment may be separated into a distinct legal
person controlled by the holder of the plant, with a contract between them presented to the licensing entity. -/
def separationValid (distinctPerson controlledByHolder contractPresented : Bool) : Bool :=
  distinctPerson && controlledByHolder && contractPresented

/-- Source: DL 15/2022 [decreto] art. 69 n.º 9 (vigor 1900-01-01). When the contract ends and neither integration nor
transformation (n.º 7) occurs within the following 30 days, the effects of the title cease for the over-equipment. -/
def effectsCease (contractEnd : Day) (integratedOn : Option Day) (today : Day) : Bool :=
  decide (contractEnd + 30 < today) &&
  (match integratedOn with
   | none => true
   | some d => decide (contractEnd + 30 < d))

/-- Source: DL 15/2022 [decreto] art. 69 n.º 10 (vigor 1900-01-01). When the over-equipment becomes an independent plant, its injection
capacity is secured and the remaining capacity is freed for new allocation. -/
def remainingCapacity (totalCapacity overEquipmentCapacity : Nat) : Nat := totalCapacity - overEquipmentCapacity

/-- Integration on the thirtieth day saves the over-equipment, on the thirty-first it does not. -/
theorem integration_day_30 (e : Day) :
    effectsCease e (some (e + 30)) (e + 31) = false ∧ effectsCease e (some (e + 31)) (e + 32) = true := by
  simp [effectsCease]

/-! ## Art. 81-A — operating certificate for UPAC -/

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 1 (vigor 1900-01-01). UPAC certification follows art. 57 but without the n.º 4
period, and the certificate is issued automatically under art. 57 n.º 5. -/
def upacCertificateAutomatic (reportAttestsConformity refused : Bool) : Bool := reportAttestsConformity && !refused

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 2 (vigor 1900-01-01). DGEG may audit the procedures up to two years after they end. -/
def auditable (concluded today : Date) : Bool := decide (today ≤ addYears concluded 2)

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 3 and n.º 4 (vigor 1900-01-01). On an irregularity DGEG notifies the holder to regularise
within 30 days at most; the period may be extended once, at the holder's request, by `ext` days (the text fixes no length);
failing which the certificate is revoked. -/
def regularisationDeadline (notified : Day) (extensionsGranted ext : Nat) : Option Day :=
  if extensionsGranted ≤ 1 then some (notified + 30 + (if extensionsGranted = 1 then ext else 0)) else none

/-- A second extension is not available. -/
theorem no_second_extension (n e : Nat) : regularisationDeadline n 2 e = none := by
  simp [regularisationDeadline]

/-! ## Art. 82 — changes to the self-consumption prior-control procedure -/

/-- A change to a UPAC. -/
structure UpacChange where
  relocated : Bool
  /-- the conditions of connection to the RESP are kept after relocation -/
  connectionKept : Bool
  powerChanged : Bool
  /-- the power change alters the form of prior control -/
  changesForm : Bool
  /-- installed power, in W, before the change -/
  powerBeforeW : Nat
  /-- absolute power change, in W -/
  deltaW : Nat
  /-- the maximum RESP injection capacity of the title is respected -/
  injectionCapRespected : Bool

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 a) (vigor 1900-01-01). Relocating the UPAC when the connection conditions are not kept. -/
def substantialA (c : UpacChange) : Bool := c.relocated && !c.connectionKept

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 b) (vigor 1900-01-01). A power change that alters the form of prior control, except for
a UPAC above 1 MW whose change does not exceed 20 % of installed power and respects the title's maximum injection capacity. -/
def substantialB (c : UpacChange) : Bool :=
  c.powerChanged && c.changesForm &&
  !(decide (1000000 < c.powerBeforeW) && decide (5 * c.deltaW ≤ c.powerBeforeW) && c.injectionCapRespected)

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 (vigor 1900-01-01). A substantial alteration to the prior-control procedure. -/
def substantial (c : UpacChange) : Bool := substantialA c || substantialB c

/-- Source: DL 15/2022 [decreto] art. 82 n.º 2 (vigor 1900-01-01), broad reading. A non-substantial relocation or power change needs a new inspection. -/
def reinspection (c : UpacChange) : Bool := !substantial c && (c.relocated || c.powerChanged)

/-- Source: DL 15/2022 [decreto] art. 82 n.º 2 (vigor 1900-01-01), narrow reading. Relocation, and only those power changes inside the
20 % band of a UPAC above 1 MW, need a new inspection. -/
def reinspectionNarrow (c : UpacChange) : Bool :=
  !substantial c && (c.relocated ||
    (c.powerChanged && decide (1000000 < c.powerBeforeW) && decide (5 * c.deltaW ≤ c.powerBeforeW) && c.injectionCapRespected))

/-- Source: DL 15/2022 [decreto] art. 82 n.º 3 (vigor 1900-01-01). The inspection is inserted in the platform, failing which the alteration
is rejected. -/
def alterationRejected (c : UpacChange) (inspectionInserted : Bool) : Bool := reinspection c && !inspectionInserted

/-- The two readings of n.º 2 b) differ: a small UPAC whose power rises with no change of form needs a new inspection on the broad
reading only. -/
theorem reinspection_readings_differ :
    ∃ c : UpacChange, reinspection c = true ∧ reinspectionNarrow c = false :=
  ⟨⟨false, true, true, false, 5000, 1000, true⟩, by decide⟩

/-- Whatever the reading, a substantial alteration never needs the n.º 2 inspection (it is a new procedure instead). -/
theorem substantial_no_reinspection (c : UpacChange) (h : substantial c = true) :
    reinspection c = false ∧ reinspectionNarrow c = false := by
  simp [reinspection, reinspectionNarrow, h]

/-- The narrow reading implies the broad one. -/
theorem narrow_implies_broad (c : UpacChange) (h : reinspectionNarrow c = true) : reinspection c = true := by
  simp only [reinspection, reinspectionNarrow] at *
  revert h
  cases substantial c <;> simp
  intro h
  rcases h with h | ⟨⟨⟨h1, _⟩, _⟩, _⟩
  · simp [h]
  · simp [h1]

/-! ## Art. 84 — installers of self-consumption units -/

/-- Source: DL 15/2022 [decreto] art. 84 n.º 1 and n.º 2 (vigor 2026-08-28). A UPAC above 800 W must be installed by a qualified installer or
responsible technician, except a UPAC of certified equipment that needs no installation and has installed capacity below 1,5 kW. -/
def installerRequired (powerW : Nat) (needsInstallation certified : Bool) : Bool :=
  decide (800 < powerW) && !(!needsInstallation && certified && decide (powerW < 1500))

/-- Source: DL 15/2022 [decreto] art. 84 n.º 4 (vigor 2026-08-28). The installer must ensure that the UPAC is exempt from prior control or
duly registered or licensed. -/
def installerMustCheckTitle (upacExemptOrTitled : Bool) : Bool := upacExemptOrTitled

/-- Source: DL 15/2022 [decreto] art. 84 n.º 6 (vigor 2026-08-28). The installer declares on the platform the installed power, the technology,
and the parish and municipality of each UPAC installed. -/
def declarationComplete (power technology parish municipality : Bool) : Bool := power && technology && parish && municipality

/-- At or below 800 W no installer is required; from 1,5 kW up one always is. -/
theorem installer_bounds (n c : Bool) :
    installerRequired 800 n c = false ∧ (∀ p, 1500 ≤ p → installerRequired p n c = true) := by
  refine ⟨by simp [installerRequired], fun p hp => ?_⟩
  have h1 : 800 < p := by omega
  have h2 : ¬ p < 1500 := by omega
  simp [installerRequired, h1, h2]

/-! ## Art. 85 — UPAC in the common parts of a building -/

/-- Source: DL 15/2022 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Prior communication to the condominium administration (and the owner) is
given at least 60 days before the intended installation date. -/
def noticeInTime (notice installation : Day) : Bool := decide (notice + 60 ≤ installation)

/-- Grounds of opposition (n.º 4 a to d). -/
structure OppositionGrounds where
  harmsArchitecturalLine : Bool
  disproportionatelyRestrictsOthers : Bool
  blocksAccessToEquipment : Bool
  endangersPeopleOrProperty : Bool

/-- Source: DL 15/2022 [decreto] art. 85 n.º 4 (vigor 1900-01-01). The administration or the owner may oppose within 20 days of receiving the
communication, and only on one of the four listed grounds. -/
def oppositionValid (g : OppositionGrounds) (received opposed : Day) : Bool :=
  (g.harmsArchitecturalLine || g.disproportionatelyRestrictsOthers || g.blocksAccessToEquipment || g.endangersPeopleOrProperty)
    && decide (opposed ≤ received + 20)

/-- Source: DL 15/2022 [decreto] art. 85 n.º 5 (vigor 1900-01-01). An appeal to the assembly is convened as soon as possible and at most 30 days
after it was requested. -/
def assemblyLatest (requested : Day) : Day := requested + 30

/-- Source: DL 15/2022 [decreto] art. 85 n.º 6 (vigor 1900-01-01). Without a reply, the prior communication is sufficient title to occupy the
common part. A valid opposition prevents it; the title arises on the day after the 20 days. -/
def communicationIsTitle (received : Day) (replied : Bool) (today : Day) : Bool :=
  !replied && decide (received + 20 < today)

/-- Source: DL 15/2022 [decreto] art. 85 n.º 7 (vigor 1900-01-01). Dismantling is preceded by communication at least 60 days ahead. -/
def dismantlingNoticeInTime (notice dismantling : Day) : Bool := decide (notice + 60 ≤ dismantling)

/-- Worst case, an opposition on day 20 and an assembly 30 days after the request made the same day end by day 50, inside the 60 days of
notice: the notice period is long enough to settle an appeal if the appeal is requested at once. -/
theorem appeal_fits_notice (received : Day) :
    assemblyLatest (received + 20) ≤ received + 60 := by
  simp [assemblyLatest]

/-! ## Art. 86 — collective self-consumption (ACC) -/

/-- Source: DL 15/2022 [decreto] art. 86 n.º 1 (vigor 2026-08-28). The internal regulation is uploaded to the platform within three months of
the UPAC entering operation. -/
def regulationDeadline (operationStart : Date) : Date := addMonths operationStart 3

/-- Source: DL 15/2022 [decreto] art. 86 n.º 7 (vigor 2026-08-28). The EGAC or a third party may hold or manage storage or renewable
production of up to 6 MW assigned to the ACC without being a self-consumer, unless it is one of the participants in the sharing. -/
def notSelfConsumer (capacityW : Nat) (isParticipantInSharing : Bool) : Bool :=
  decide (capacityW ≤ 6000000) && !isParticipantInSharing

/-- Housing served. -/
inductive Housing | singleFamily | apartmentBlock
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 86 n.º 8 (vigor 2026-08-28). The EGAC is subject, with adaptations, to art. 136 when the energy is shared
between households with installed capacity above 30 kW for single-family homes, or above 100 kW for apartment blocks. -/
def egacSubjectToArt136 (h : Housing) (capacityW : Nat) : Bool :=
  match h with
  | .singleFamily => decide (30000 < capacityW)
  | .apartmentBlock => decide (100000 < capacityW)

/-- Three months from 30 November end on 28 or 29 February (clamped), never on a later day than the end of the month. -/
theorem regulation_clamped : regulationDeadline ⟨2023, 11, 30⟩ = ⟨2024, 2, 29⟩ ∧
    regulationDeadline ⟨2024, 11, 30⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 87 — energy sharing -/

/-- Source: DL 15/2022 [decreto] art. 87 n.º 1 (vigor 2026-08-28). Without the EGAC's communication of a sharing mode, the network operator
splits the UPAC's production pro rata to each installation's measured consumption. This is the numerator (production times own
consumption) over the denominator (total consumption). -/
def defaultShareNumerator (production ownConsumption : Nat) : Nat := production * ownConsumption

/-- Source: DL 15/2022 [decreto] art. 87 n.º 12 (vigor 2026-08-28). When a participating final customer is larger than an SME, the installed
capacity of the production installation associated with the sharing is at most 6 MW. -/
def sharingCapacityOk (anyLargerThanSME : Bool) (capacityW : Nat) : Bool :=
  !anyLargerThanSME || decide (capacityW ≤ 6000000)

/-- The default shares add up to the whole production: the numerators sum to production times total consumption. -/
theorem default_shares_sum (production : Nat) (consumptions : List Nat) :
    ((consumptions.map (defaultShareNumerator production)).foldr (· + ·) 0) =
      production * consumptions.foldr (· + ·) 0 := by
  induction consumptions with
  | nil => simp
  | cons a t ih =>
    simp only [List.map, List.foldr, defaultShareNumerator] at *
    rw [ih, Nat.mul_add]

/-- Art. 86 n.º 7 allows the EGAC 6 MW without being a self-consumer; art. 87 n.º 12 caps the sharing installation at 6 MW only when a
non-SME takes part: for SMEs only, no cap is stated in art. 87. -/
theorem no_cap_for_sme_only (cap : Nat) : sharingCapacityOk false cap = true := by
  simp [sharingCapacityOk]

/-! ## Art. 89 — self-billing -/

/-- Source: DL 15/2022 [decreto] art. 89 n.º 3 (vigor 1900-01-01). The self-billing option of n.º 1 and the reporting of n.º 2 apply to the
transaction of electricity from a plant or UPAC of up to 1 MW installed power. -/
def selfBillingApplies (powerW : Nat) : Bool := decide (powerW ≤ 1000000)

/-! ## Art. 91 — measurement equipment -/

/-- Source: DL 15/2022 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Plants and stand-alone storage above 1 MW installed power, and UPAC injecting more
than 1 MVA of surplus, must have the communication systems and channels defined by the global SEN manager (real-time measures and
remote control commands). -/
def mustHaveRealTimeChannels (isUpac : Bool) (installedW surplusInjectionVA : Nat) : Bool :=
  if isUpac then decide (1000000 < surplusInjectionVA) else decide (1000000 < installedW)

/-! ## Art. 94 — metering in storage -/

/-- Source: DL 15/2022 [decreto] art. 94 (vigor 1900-01-01). For issuing guarantees of origin, storage directly connected to the RESP, charging from it,
above 4 kW and associated with a production installation, must have remote metering that separates the energy of the production
from that of the storage equipment. -/
def storageNeedsSegregatedMetering (directRESP chargesFromRESP : Bool) (powerW : Nat) (associatedToProduction : Bool) : Bool :=
  directRESP && chargesFromRESP && decide (4000 < powerW) && associatedToProduction

end Law.Acts.DL_15_2022.P002
