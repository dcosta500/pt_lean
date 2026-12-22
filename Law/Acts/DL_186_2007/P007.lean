import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 186/2007 (certification and classification of civil aerodromes), batch 007

## Articles formalized
* art. 4 (viability conditions: INAC prior opinion, binding FAP opinion, the 600 m × (runway + 2 × 1600 m)
  strip for aeroplane runways and the 300 m radius for surface heliports as the areas to be considered);
* art. 5 (prior viability assessment: instruction elements, CCDR declaration except for modifications inside the
  aerodrome, grounds for liminar rejection by class, 90-day decision period counted only from complete instruction);
* art. 6 (each project phase approved by INAC; no phase period above 90 consecutive days from delivery of all elements);
* art. 9 (certificate requirements a) to g); issue within 30 days of the final inspection; only after correction
  when non-conformities are found);
* art. 11 (five-year validity, revalidation by equal or shorter periods, revalidation request at least 90 days before
  expiry, renewal, cancellation on request);
* art. 12 (transfer: request at least 90 days before take-over, proof and new manual; provisional certificate and its
  three lapse events);
* art. 15 (class II requirements: operational, administrative, facilitation; flight restrictions of n.º 5; derogation
  of the security requirements only through the n.os 7–8 procedure);
* art. 20 (internal audits: annual plan approved by INAC, signed report, five-year retention);
* art. 21 (28-day prior notice of programmed changes; immediate notification, fallback to pilots);
* art. 22 (works plan: 75 days in advance, 15-day INAC acceptance period, urgency reduction with prior authorization
  and NOTAM);
* art. 26 (special inquiry: prior hearing, admonition path, 15 days to appoint a new director);
* art. 30 (exceptional use of non-certified sites: cumulative requirements, 300 m radius, 24 h notice, exclusions);
* art. 34 (accessory sanctions: cancellation for the listed alíneas of art. 32 n.º 1; suspension up to three years on
  recidivism for art. 32 n.º 2 c), p), gg));
* art. 36 (existing aerodromes deemed certified for three years; new certification requested within two years;
  provisional authorization);
* art. 37 (pending processes: old procedures, one-year window, liminar rejection, validity as in art. 36 n.º 2).

Triaged: art. 33 (competence and referral to DL 10/2004).

## Modelling choices and readings
* Dates use `Law.Date`; periods in days are counted with `Date.toDays`. Periods in years use `addYears` of
  `Law.Civil.GeralObrigacoes` (art. 279 c) CC).
* Art. 4 a)–c) say these areas "deve ser tida em conta": they are inputs to INAC's judgment, not prohibitions. We
  encode the geometry of the areas (exact integer metres, runway axis along x from 0 to its length) and the hard
  conditions (INAC opinion, binding FAP opinion e), conformity d), f) as `Bool` inputs).
* Art. 5 n.º 3: an unfavourable or missing municipal opinion bars classes I–III; for class IV only the absence of an
  opinion counts, cured by proof that it was requested at least 90 days before.
* Art. 11 n.º 2 "no prazo mínimo de 90 dias imediatamente anteriores à data da sua caducidade": read as a request
  filed at least 90 days before expiry.
* Art. 15 n.º 5 d) is read as: every commercial air-transport flight uses aircraft under 10 t MTOW or with fewer than
  19 seats, and the yearly count is at most two per day of the year.
* Art. 36 / 37: the date of entry into force is a parameter (art. 41 says "dia seguinte ao da data da sua
  publicação"; in this DB art. 41 is marked revoked and art. 37 uses both "Decreto-Lei n.º 186/2007" and "presente
  decreto-lei", so the reference date of art. 37 is left as an input).

## Notes (not findings)
* Art. 32 n.º 1 e) (read in this session) describes the class II fire-fighting offence by citing "alínea d) do n.º 1
  do artigo 15.º"; fire-fighting is art. 15 n.º 1 b) (d) is the warning signals). The offence describes its own
  conduct, so the rule is unaffected.
* Art. 34 n.º 1 b) allows suspending the certificate for art. 32 n.º 2 c), which is operating "sem que exista um
  certificado de aeródromo válido".
* Art. 30 c) makes the 300 m radius a hard bar for non-certified sites, while art. 4 b) only asks the same radius to
  be "tida em conta" for certified heliports (`art30_stricter_than_art4`).
* Art. 37 n.º 3: the validity of a certificate granted under art. 37 ends on the art. 36 n.º 2 date whatever the
  decision date (`art37_validity_end_fixed`); n.º 4 provides the provisional authorization for the overrun.
* Art. 12 n.º 4: a provisional certificate with no date indicated lapses only on transfer or refusal.

## Findings
* Art. 22 / art. 32 n.º 3 f): the leve offence is «A violação do prazo constante do n.º 2 do artigo
  22.º», and only the wrong reference is claimed: art. 22 n.º 2 (INAC forwards the plan to the
  meteorological authority) states no period (`offence32_3f_literal_false_for_art22_n3_period`).
  That a plan handed in late is no offence is not claimed: n.º 3 («com a antecedência mínima de 75
  dias») has the only period for the operator to hand in the plan, and the 15 days of n.º 1 run «da
  data da entrega do plano».

## Left out
Art. 5 n.os 6–8 (content of the decision, referral to Portaria 701-H/2008, recurso tutelar); art. 6 n.º 2 (conformity
references); art. 9 n.º 1 d) details; art. 11 n.º 5 (fees by portaria); art. 15 n.º 3 (Reg. 2320/2002 content);
art. 20 n.os 3, 4, 7 (scope and qualification, judgmental); art. 22 n.º 5 (plan contents); art. 26 n.os 3, 6, 7.
-/

namespace Law.Acts.DL_186_2007.P007

open Law Law.Civil.GeralObrigacoes

/-- `a` is at least `k` days before `b`. -/
def atLeastBefore (a b : Date) (k : Nat) : Prop := a.toDays + k ≤ b.toDays

instance (a b : Date) (k : Nat) : Decidable (atLeastBefore a b k) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-! ## Art. 4 — viability conditions -/

/-- Source: DL 186/2007 [corpo] art. 4 a) (vigor 2010-06-01). Half-width (m) of the 600 m strip symmetric to the
runway axis. -/
def stripHalfWidth : Int := 300

/-- Source: DL 186/2007 [corpo] art. 4 a) (vigor 2010-06-01). Minimum extension (m) of the strip beyond each runway end. -/
def stripExtension : Int := 1600

/-- Source: DL 186/2007 [corpo] art. 4 a) (vigor 2010-06-01). Point `(x, y)` (m; runway from `x = 0` to `x = len`
on the axis `y = 0`) lies in the area to be considered for an aeroplane runway. -/
def inRunwayArea (len x y : Int) : Bool :=
  decide (-stripHalfWidth ≤ y ∧ y ≤ stripHalfWidth ∧ -stripExtension ≤ x ∧ x ≤ len + stripExtension)

/-- Source: DL 186/2007 [corpo] art. 4 b) (vigor 2010-06-01). Point `(x, y)` (m, from the heliport centre) lies in
the 300 m radius to be considered for a surface heliport. -/
def inHeliportArea (x y : Int) : Bool := decide (x * x + y * y ≤ 300 * 300)

/-- Hard inputs of art. 4. -/
structure Art4Input where
  inacOpinion : Bool          -- corpo: "carece de parecer prévio do INAC"
  sensitiveUsesConsidered : Bool  -- a), b), c): the areas were taken into account
  opsConformDL293_2003 : Bool -- d)
  fapFavourable : Bool        -- e) binding FAP opinion
  conformsChicagoAnnexes : Bool -- f)

/-- Source: DL 186/2007 [corpo] art. 4 (vigor 2010-06-01). The construction, extension or modification meets
the viability conditions. -/
def art4Viable (i : Art4Input) : Bool :=
  i.inacOpinion && i.sensitiveUsesConsidered && i.opsConformDL293_2003 && i.fapFavourable &&
    i.conformsChicagoAnnexes

/-- The FAP opinion is binding: an unfavourable one excludes viability whatever else holds. -/
theorem art4_fap_veto (i : Art4Input) (h : i.fapFavourable = false) : art4Viable i = false := by
  simp [art4Viable, h]

/-- A longer runway never shrinks the area to be considered. -/
theorem runwayArea_mono (l₁ l₂ x y : Int) (hl : l₁ ≤ l₂) (h : inRunwayArea l₁ x y = true) :
    inRunwayArea l₂ x y = true := by
  simp [inRunwayArea, stripHalfWidth, stripExtension] at *; omega

/-! ## Art. 5 — prior viability assessment -/

/-- Aerodrome classes (art. 13). -/
inductive Classe | I | II | III | IV
  deriving DecidableEq, Repr

/-- Municipal opinion of art. 5 n.º 2 f). -/
inductive MunicipalOpinion | none | favourable | unfavourable
  deriving DecidableEq, Repr

structure Art5Request where
  identification : Bool          -- n.º 2 a)
  titleProof : Bool              -- b)
  modificationInsideAerodrome : Bool
  ccdrDeclaration : Bool         -- c)
  descriptiveReport : Bool       -- d)
  plans : Bool                   -- e)
  municipal : MunicipalOpinion   -- f)
  municipalRequestedDaysAgo : Option Nat  -- proof of request, days before the decision
  meteoOpinion : Bool            -- g) binding technical opinion

/-- Source: DL 186/2007 [corpo] art. 5 n.º 2 (vigor 2023-08-01). The request is duly instructed; the CCDR
declaration of c) is not needed for modifications inside the aerodrome. -/
def duelyInstructed (r : Art5Request) : Bool :=
  r.identification && r.titleProof && (r.modificationInsideAerodrome || r.ccdrDeclaration) &&
    r.descriptiveReport && r.plans && r.municipal != .none && r.meteoOpinion

/-- Source: DL 186/2007 [corpo] art. 5 n.º 3 (vigor 2023-08-01). Grounds for liminar rejection: no meteorological
opinion (a); classes I–III without a favourable municipal opinion (b); class IV without an opinion unless it was
requested at least 90 days ago (c). -/
def liminarRejection (c : Classe) (r : Art5Request) : Bool :=
  !r.meteoOpinion ||
  (match c with
   | .IV => r.municipal == .none && !(match r.municipalRequestedDaysAgo with
                                     | some d => decide (90 ≤ d) | none => false)
   | _ => r.municipal != .favourable)

/-- Source: DL 186/2007 [corpo] art. 5 n.os 4–5 (vigor 2023-08-01). Deadline for INAC's decision: 90 days counted
from the date on which the request is duly instructed; no deadline runs before that. -/
def art5DecisionDeadline (instructedOn : Option Date) : Option Date :=
  instructedOn.map (·.addDays 90)

/-- Classes I–III: an unfavourable municipal opinion bars the request; class IV with the same opinion is not barred. -/
theorem art5_municipal_veto_only_below_IV (r : Art5Request) (hm : r.meteoOpinion = true)
    (hu : r.municipal = .unfavourable) :
    liminarRejection .II r = true ∧ liminarRejection .IV r = false := by
  simp [liminarRejection, hm, hu]

/-- Classes I–III have no 90-day presumption: municipal silence bars the request however long ago it was asked. -/
theorem art5_silence_never_cured_below_IV (r : Art5Request) (c : Classe) (hc : c ≠ .IV)
    (hn : r.municipal = .none) : liminarRejection c r = true := by
  cases c <;> simp_all [liminarRejection]

/-! ## Art. 6 — project phases -/

/-- Source: DL 186/2007 [corpo] art. 6 n.º 3 (vigor 2010-06-01). Ceiling (consecutive days) for any phase-approval
period, counted from delivery of all elements of the phase. -/
def phaseApprovalCeiling : Nat := 90

/-- Source: DL 186/2007 [corpo] art. 6 n.os 1, 3 (vigor 2010-06-01). A complementary regulation fixing `days` for a
phase is lawful only if it does not exceed the ceiling; the period runs from complete delivery. -/
def phasePeriodLawful (days : Nat) : Bool := decide (days ≤ phaseApprovalCeiling)

/-- Latest admissible approval date of a phase whose elements were all delivered on `d`. -/
def phaseLatestApproval (d : Date) : Date := d.addDays phaseApprovalCeiling

/-! ## Art. 9 — issue of the certificate -/

structure Art9Input where
  structures : Bool        -- n.º 1 a)
  director : Bool          -- b)
  manualApproved : Bool    -- c)
  finalInspectionOk : Bool -- d)
  opProcedures : Bool      -- e)
  securityProgramme : Bool -- f)
  insurance : Bool         -- g)

/-- Source: DL 186/2007 [corpo] art. 9 n.º 1 (vigor 2010-06-01). All requirements for issuing the certificate. -/
def art9Requirements (i : Art9Input) : Bool :=
  i.structures && i.director && i.manualApproved && i.finalInspectionOk && i.opProcedures &&
    i.securityProgramme && i.insurance

/-- Source: DL 186/2007 [corpo] art. 9 n.os 2–3 (vigor 2010-06-01). Issue deadline: 30 days after the final
inspection; when non-conformities were found, issue only after their correction (`correctedOn`), with the 30 days
read from that date. -/
def art9IssueDeadline (inspection : Date) (nonConformities : Bool) (correctedOn : Option Date) : Option Date :=
  if nonConformities then correctedOn.map (·.addDays 30) else some (inspection.addDays 30)

theorem art9_no_deadline_while_uncorrected (d : Date) : art9IssueDeadline d true none = none := rfl

/-! ## Art. 11 — validity and revalidation -/

/-- Source: DL 186/2007 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Validity in years of the certificate and of
each revalidation. -/
def validityYears : Nat := 5

/-- Source: DL 186/2007 [corpo] art. 11 n.os 1, 3 (vigor 1900-01-01). Expiry of a certificate issued (or revalidated)
on `d` for `years` (five, or fewer under n.º 3). -/
def certExpiry (d : Date) (years : Nat) : Date := addYears d years

/-- Source: DL 186/2007 [corpo] art. 11 n.º 3 (vigor 1900-01-01). A revalidation period is lawful if at most five
years; shorter only when the inspection found non-conformities. -/
def revalidationPeriodLawful (years : Nat) (nonConformities : Bool) : Bool :=
  decide (years ≤ validityYears) && (nonConformities || years == validityYears)

/-- Source: DL 186/2007 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The revalidation request is filed at least 90 days
before expiry. -/
def revalidationRequestTimely (request expiry : Date) : Prop := atLeastBefore request expiry 90

/-- Source: DL 186/2007 [corpo] art. 11 n.os 3, 6 (vigor 1900-01-01). Outcomes after an inspection or request. -/
inductive CertOutcome | revalidated (years : Nat) | limited | suspended | cancelled | notRevalidated
  deriving DecidableEq, Repr

/-- Source: DL 186/2007 [corpo] art. 11 n.os 1, 3, 6 (vigor 1900-01-01). Outcome admissible: without
non-conformities only a full revalidation (or cancellation on the holder's request); with them, any n.º 3 outcome. -/
def outcomeAdmissible (nonConformities holderRequestsCancel : Bool) : CertOutcome → Bool
  | .revalidated y => revalidationPeriodLawful y nonConformities
  | .cancelled => nonConformities || holderRequestsCancel
  | _ => nonConformities

theorem revalidation_short_needs_nonconformity (y : Nat) (hy : y < 5) :
    outcomeAdmissible false false (.revalidated y) = false := by
  simp [outcomeAdmissible, revalidationPeriodLawful, validityYears]; omega

/-! ## Art. 12 — transfer -/

structure Art12Request where
  filed : Date
  takeOver : Date
  realRightProof : Bool      -- n.º 2 b)
  conditionsMaintained : Bool
  newManual : Bool           -- c)

/-- Source: DL 186/2007 [corpo] art. 12 n.os 1–2 (vigor 2010-06-01). INAC authorizes the transfer: request at least
90 days before take-over, proof, maintained conditions and new manual. -/
def transferAuthorizable (r : Art12Request) : Prop :=
  atLeastBefore r.filed r.takeOver 90 ∧ r.realRightProof ∧ r.conditionsMaintained ∧ r.newManual

/-- Source: DL 186/2007 [corpo] art. 12 n.º 3 (vigor 2010-06-01). A provisional certificate may be issued during the
transfer when of public interest, operational safety is assured and the security programme is complied with. -/
def provisionalAllowed (pending publicInterest safety securityProg : Bool) : Bool :=
  pending && publicInterest && safety && securityProg

/-- Earlier of two optional dates. -/
def minOpt : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => some (if a.toDays ≤ b.toDays then a else b)

/-- Source: DL 186/2007 [corpo] art. 12 n.º 4 (vigor 2010-06-01). Lapse date of the provisional certificate: the
first of transfer (a), the date it indicates (b), refusal (c). -/
def provisionalLapse (transfer indicated refusal : Option Date) : Option Date :=
  minOpt (minOpt transfer indicated) refusal

theorem provisionalLapse_le_indicated (t r : Option Date) (d : Date) :
    ∃ e, provisionalLapse t (some d) r = some e ∧ e.toDays ≤ d.toDays := by
  cases t <;> cases r <;> simp [provisionalLapse, minOpt] <;> (try split) <;> (try split) <;> omega

/-! ## Art. 15 — class II -/

structure Art15Input where
  comms : Bool            -- n.º 1 a)
  fireFighting : Bool     -- b)
  emergencyPower : Bool   -- c)
  warningSignals : Bool   -- d)
  phoneFax : Bool         -- e)
  fencing : Bool          -- f)
  meteoValues : Bool      -- g)
  director : Bool         -- n.º 2 a)
  trafficRecords : Bool   -- b)
  securityReqs : Bool     -- n.º 3
  securityDerogated : Bool -- n.os 6–8: derogation granted by the INAC board after the n.º 8 procedure
  shelter : Bool          -- n.º 4 a)
  publicPhone : Bool      -- b)

/-- Source: DL 186/2007 [corpo] art. 15 n.os 1–4, 6–8 (vigor 2010-06-01). Requirements for class II; the security
requirements of n.º 3 can be replaced only by a granted derogation. -/
def classIIRequirements (i : Art15Input) : Bool :=
  i.comms && i.fireFighting && i.emergencyPower && i.warningSignals && i.phoneFax && i.fencing && i.meteoValues &&
    i.director && i.trafficRecords && (i.securityReqs || i.securityDerogated) && i.shelter && i.publicPhone

inductive FlightKind | extraCommunity | intraCommunity | schengen | domestic
  deriving DecidableEq, Repr

structure FlightAuth where
  border : Bool
  director : Bool
  inac : Bool
  borderNotified : Bool

/-- Source: DL 186/2007 [corpo] art. 15 n.º 5 a)–c) (vigor 2010-06-01). Whether a flight may use a class II
aerodrome. -/
def classIIFlightAllowed : FlightKind → FlightAuth → Bool
  | .extraCommunity, _ => false
  | .intraCommunity, a => a.border && a.director && a.inac
  | .schengen, a => a.inac && a.director && a.borderNotified
  | .domestic, _ => true

/-- Source: DL 186/2007 [corpo] art. 15 n.º 5 d) (vigor 2010-06-01). Commercial air transport: every aircraft under
10 t MTOW (in kg) or with fewer than 19 seats, and a yearly average of at most two flights a day. -/
def smallAircraft (mtowKg seats : Nat) : Bool := decide (mtowKg < 10000) || decide (seats < 19)

/-- Source: DL 186/2007 [corpo] art. 15 n.º 5 d) (vigor 2010-06-01). Yearly commercial traffic admissible. -/
def classIITrafficOk (daysInYear : Nat) (flights : List (Nat × Nat)) : Bool :=
  decide (flights.length ≤ 2 * daysInYear) && flights.all (fun f => smallAircraft f.1 f.2)

theorem extraCommunity_never (a : FlightAuth) : classIIFlightAllowed .extraCommunity a = false := rfl

/-- A heavy aircraft is admissible if it has fewer than 19 seats (the two criteria are alternatives). -/
example : smallAircraft 20000 18 = true := by decide

/-! ## Art. 20 — audits -/

/-- Source: DL 186/2007 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Minimum retention in years of audit reports. -/
def reportRetentionYears : Nat := 5

/-- Source: DL 186/2007 [corpo] art. 20 n.os 2, 5, 6 (vigor 1900-01-01). Operator compliance: annual plan approved by
INAC, signed report, copy kept at least five years after the report. -/
def auditCompliant (planApproved reportSigned : Bool) (report keptUntil : Date) : Prop :=
  planApproved = true ∧ reportSigned = true ∧
    (addYears report reportRetentionYears).toDays ≤ keptUntil.toDays

/-! ## Art. 21 — mandatory communications -/

/-- Source: DL 186/2007 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Minimum notice (days) to AIS and INAC of programmed
changes. -/
def changeNoticeDays : Nat := 28

/-- Source: DL 186/2007 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Notice of a programmed change is timely. -/
def changeNoticeTimely (notice change : Date) : Prop := atLeastBefore notice change changeNoticeDays

/-- Source: DL 186/2007 [corpo] art. 21 n.os 3–4 (vigor 1900-01-01). Recipients of an immediate notification of an
n.º 3 circumstance: AIS and ATS / flight operations; the pilots directly when ATS cannot be reached. -/
def art21Recipients (atsReachable : Bool) : List String :=
  if atsReachable then ["AIS", "ATS", "flight operations"] else ["AIS", "pilots"]

/-! ## Art. 22 — works -/

/-- Source: DL 186/2007 [corpo] art. 22 n.º 3 (vigor 2010-06-01). Minimum advance (days) of the works plan. -/
def worksPlanAdvance : Nat := 75

/-- Source: DL 186/2007 [corpo] art. 22 n.º 1 (vigor 2010-06-01). INAC period (days) for prior acceptance, counted
from delivery of the plan. -/
def worksAcceptanceDays : Nat := 15

/-- Source: DL 186/2007 [corpo] art. 22 n.os 1, 3, 4 (vigor 2010-06-01). Plan submission is lawful: not required when
the works cannot degrade safety; otherwise at least 75 days before start, or less in recognised urgency with
prior INAC authorization and NOTAM publication. -/
def worksPlanLawful (degradesSafety : Bool) (submitted start : Option Date)
    (urgency authorized notam : Bool) : Prop :=
  degradesSafety = false ∨
  (∃ s st, submitted = some s ∧ start = some st ∧
    (atLeastBefore s st worksPlanAdvance ∨ (urgency = true ∧ authorized = true ∧ notam = true)))

/-- Source: DL 186/2007 [corpo] art. 22 n.º 1 (vigor 2010-06-01). Latest date for INAC's acceptance. -/
def worksAcceptanceDeadline (delivered : Date) : Date := delivered.addDays worksAcceptanceDays

/-- Periods stated in each number of art. 22 (days), as in the DB text: n.º 1 15, n.º 3 75, none elsewhere.
Source: DL 186/2007 [corpo] art. 22 n.os 1–4 (vigor 2010-06-01). Period stated in each number. -/
def art22PeriodIn : Nat → Option Nat
  | 1 => some worksAcceptanceDays
  | 3 => some worksPlanAdvance
  | _ => none

/-- Source: DL 186/2007 [corpo] art. 32 n.º 3 f) (vigor 2010-06-01). Leve offence "A violação do prazo constante do
n.º 2 do artigo 22.º", read literally: some period stated in art. 22 n.º 2 is exceeded. -/
def offence32_3f (exceeded : Nat → Prop) : Prop := ∃ p, art22PeriodIn 2 = some p ∧ exceeded p

/-- Finding (wrong reference only): art. 32 n.º 3 f), with its reference to n.º 2 to the letter,
does not reach the plan handed in after the period of art. 22 n.º 3. That such a delay is no offence
is not claimed, because n.º 3 has the only period for handing in the plan. -/
theorem offence32_3f_literal_false_for_art22_n3_period (s st : Date)
    (_hlate : ¬ atLeastBefore s st worksPlanAdvance) :
    ¬ offence32_3f (fun p => ¬ atLeastBefore s st p) := by
  rintro ⟨p, hp, _⟩; simp [art22PeriodIn] at hp

/-! ## Art. 26 — special process -/

inductive Art26Outcome | inquiryContinues | admonitionClosed | lossOfOffice
  deriving DecidableEq, Repr

/-- Source: DL 186/2007 [corpo] art. 26 n.os 2, 4, 5 (vigor 1900-01-01). Path after an admonition: closed when
accepted and complied with in the period fixed by INAC; loss of office otherwise. No decision without hearing. -/
def art26Decision (heard admonition accepted compliedInTime : Bool) : Option Art26Outcome :=
  if !heard then none
  else if !admonition then some .inquiryContinues
  else if accepted && compliedInTime then some .admonitionClosed
  else some .lossOfOffice

/-- Source: DL 186/2007 [corpo] art. 26 n.º 8 (vigor 1900-01-01). Latest date to appoint a new director after the loss
of office was decided. -/
def newDirectorDeadline (decision : Date) : Date := decision.addDays 15

theorem art26_no_decision_without_hearing (a b c : Bool) : art26Decision false a b c = none := rfl

/-! ## Art. 30 — non-certified sites -/

structure Art30Input where
  ownerConsent : Bool         -- n.º 1 a)
  outsideUrbanPerimeter : Bool -- b)
  nearestSensitiveBuildingM : Option Nat  -- c) distance in planimetric metres, `none` if none
  parkedNightTime : Bool      -- d)
  rulesOfTheAir : Bool        -- e)
  inacPriorKnowledge : Bool
  noticeHoursBefore : Nat     -- n.º 2, to INAC and nearest police
  emergency : Bool            -- n.º 4
  stateAircraft : Bool

/-- Source: DL 186/2007 [corpo] art. 30 n.º 1 c) (vigor 1900-01-01). Radius (m) free of sensitive buildings. -/
def art30Radius : Nat := 300

/-- Source: DL 186/2007 [corpo] art. 30 n.os 1, 2, 4 (vigor 1900-01-01). Exceptional use lawful: excluded situations
(emergency, State aircraft), or all requirements met and 24 h notice. -/
def art30Lawful (i : Art30Input) : Bool :=
  i.emergency || i.stateAircraft ||
  (i.inacPriorKnowledge && i.ownerConsent && i.outsideUrbanPerimeter &&
    (match i.nearestSensitiveBuildingM with | some d => decide (art30Radius < d) | none => true) &&
    !i.parkedNightTime && i.rulesOfTheAir && decide (24 ≤ i.noticeHoursBefore))

/-- A building inside the 300 m radius always bars ordinary exceptional use, whereas art. 4 b) only asks the same
radius to be considered for a certified heliport. -/
theorem art30_stricter_than_art4 (i : Art30Input) (d : Nat) (hd : d ≤ 300)
    (h : i.nearestSensitiveBuildingM = some d) (he : i.emergency = false) (hs : i.stateAircraft = false) :
    art30Lawful i = false ∧ inHeliportArea (d : Int) 0 = true := by
  constructor
  · simp [art30Lawful, h, he, hs, art30Radius]; intros; omega
  · have h3 : (d : Int) * d ≤ 300 * 300 :=
      Int.mul_le_mul (by omega) (by omega) (by omega) (by omega)
    simp only [inHeliportArea, decide_eq_true_eq]
    omega

/-! ## Art. 34 — accessory sanctions -/

/-- Source: DL 186/2007 [corpo] art. 34 n.º 1 a) (vigor 2010-06-01). Alíneas of art. 32 n.º 1 allowing cancellation. -/
def cancellableAlineas : List String :=
  ["b","c","d","e","g","h","i","j","l","m","n","o","p","q","r","t","u","v","x","z","aa","bb","cc","dd","ee",
   "ff","hh","jj","ll","mm","nn","oo","pp","qq","rr","ss","tt","uu","vv","xx","zz","bbb","hhh","iii","jjj"]

/-- Source: DL 186/2007 [corpo] art. 34 n.º 1 b) (vigor 2010-06-01). Alíneas of art. 32 n.º 2 allowing suspension on
recidivism. -/
def suspendableAlineas : List String := ["c", "p", "gg"]

/-- Source: DL 186/2007 [corpo] art. 34 n.º 1 b) (vigor 2010-06-01). Maximum suspension in months. -/
def maxSuspensionMonths : Nat := 3 * 12

inductive Accessory | cancellation | suspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 186/2007 [corpo] art. 34 n.º 1 (vigor 2010-06-01). Accessory sanction available, given the number of
art. 32 and the alínea, and recidivism. -/
def accessoryAvailable (numero : Nat) (alinea : String) (recidivist : Bool) : Accessory → Bool
  | .cancellation => numero == 1 && cancellableAlineas.contains alinea
  | .suspension m => numero == 2 && recidivist && suspendableAlineas.contains alinea &&
                     decide (m ≤ maxSuspensionMonths)

theorem suspension_needs_recidivism (a : String) (m : Nat) :
    accessoryAvailable 2 a false (.suspension m) = false := by simp [accessoryAvailable]

/-- Operating without any certificate (art. 32 n.º 1 a)) carries no cancellation. -/
theorem n1a_not_cancellable (r : Bool) : accessoryAvailable 1 "a" r .cancellation = false := by cases r <;> decide

/-! ## Art. 36 / 37 — transitional rules -/

/-- Source: DL 186/2007 [corpo] art. 36 n.º 2 (vigor 2010-06-01). End of the deemed certification of existing
aerodromes: three years from entry into force. -/
def deemedCertEnd (entry : Date) : Date := addYears entry 3

/-- Source: DL 186/2007 [corpo] art. 36 n.º 3 (vigor 2010-06-01). Last day to request the new certification: two years
from entry into force. -/
def newCertRequestDeadline (entry : Date) : Date := addYears entry 2

/-- Source: DL 186/2007 [corpo] art. 36 n.os 4–5 (vigor 2010-06-01). Provisional authorization of use: deemed period
over, timely certification request still pending, reasons stated, safety not compromised, and a validity term fixed. -/
def provisionalUseAllowed (entry today requested : Date) (pending reasoned safe : Bool)
    (validUntil : Option Date) : Prop :=
  (deemedCertEnd entry).toDays < today.toDays ∧ requested.toDays ≤ (newCertRequestDeadline entry).toDays ∧
    pending = true ∧ reasoned = true ∧ safe = true ∧ validUntil.isSome

/-- Source: DL 186/2007 [corpo] art. 36 n.º 1 (vigor 2010-06-01). The decree applies to an aerodrome listed in AIP/MPC
and open at entry into force only for later extension or modification projects. -/
def decreeApplies (existingListed laterProject : Bool) : Bool := !existingListed || laterProject

/-- Source: DL 186/2007 [corpo] art. 37 n.º 2 (vigor 2010-06-01). A pending process lacking elements is rejected
liminarly once one year from entry into force has passed without full instruction. -/
def art37Rejected (entry today : Date) (instructed : Bool) : Bool :=
  !instructed && decide ((addYears entry 1).toDays < today.toDays)

/-- Source: DL 186/2007 [corpo] art. 37 n.º 3 (vigor 2010-06-01). End of validity of a certificate granted under
art. 37: the art. 36 n.º 2 date. -/
def art37CertEnd (entry _decision : Date) : Date := deemedCertEnd entry

theorem art37_validity_end_fixed (e d₁ d₂ : Date) : art37CertEnd e d₁ = art37CertEnd e d₂ := rfl

/-- The request window of art. 36 n.º 3 closes one year before the deemed certification ends (for a sample date). -/
example : newCertRequestDeadline ⟨2007, 5, 11⟩ = ⟨2009, 5, 11⟩ ∧ deemedCertEnd ⟨2007, 5, 11⟩ = ⟨2010, 5, 11⟩ := by
  decide

/-- The request deadline always precedes the end of the deemed certification. -/
theorem request_before_deemed_end (e : Date) :
    (newCertRequestDeadline e).y < (deemedCertEnd e).y := by
  simp [newCertRequestDeadline, deemedCertEnd, addYears, addMonths, monthIndex]; omega

end Law.Acts.DL_186_2007.P007
