import Law.Common

/-!
# Varios batch 2033 — Madeira SRPC/SEMER, Azores POTRAA, CEDO, PDM deadlines, medical overtime,
# and older national decrees (school disease notification, housing subsidies, GAS, GDFAS)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DLR 17/2009/M [anexo] art. 12` (vigor 2022-08-02): SEMER coordinator eligibility (EMIR doctor,
  ≥ 3 years in hospital emergency medicine, category ≥ assistente graduado, recognised emergency
  competence), three-year renewable terms for coordinator and assisting nurse (`coordinatorEligible`,
  `nurseEligible`, `termEnd`).
* `DLR 17/2009/M [anexo] art. 13` (vigor 2022-08-02): SEMER staff recruitment routes (n.º 1–4),
  maximum one-year full-time mobility (n.º 2), eliminatory traineeship (n.º 7–8), three-year
  self-renewing accumulation unless the SRPC gives ≥ 60 days' notice (n.º 9), unilateral
  renunciation with ≥ 60 days' notice (n.º 12).
* `DLR 17/2009/M [anexo] art. 21`: internal regulations within 180 days of entry into force.
* `DLR 13/2010/A [corpo] art. 5` (vigor 2019-07-29): São Miguel cautionary regime during the POTRAA
  suspension — exclusions (n.º 6–7), admissibility (n.º 3–4), the Conselho do Governo route (n.º 2),
  the ≤ 75-bed joint-dispatch route (n.º 8), and the residual ban (n.º 9) (`decide5`).
* `DLR 13/2010/A [corpo] art. 6`: lapse of authorisations after one year without works, and of
  municipal rights one year after the first extension.
* `DLR 5/2014/A [corpo] art. 5`, `DLR 16/2015/A [corpo] art. 6`: thirty-day regulation deadlines
  from publication (2014-03-28 and 2015-06-17, from the DB headers).
* `DLR 16/2015/A [corpo] art. 2–3`: CEDO beneficiaries; 20 € per day of displacement; one third of
  the estimated amount paid at departure.
* `DLR 7/2022/A [corpo] art. 2` (vigor 2026-01-04): PDM classification deadline 2026-12-31;
  suspension of the right to apply for regional/EU support after 2026-04-30 (imputability presumed),
  ARAAL exceptions, recovery in 2026-05-01..2026-12-31 on presentation, suspension of plan norms from
  2026-12-31, 30-day reply period.
* `DLR 21/2023/A [corpo] art. 1` (overtime caps for SRS doctors) and `art. 5` (in force from the day
  after publication, 2023-06-15, until 2026-12-31).
* `DL 89/1977 [corpo] art. 5, 7`: 48-hour (doctors) and 24-hour (schools) notification deadlines.
* `DL 72/1980 [corpo] art. 1–2`, `DL 331/1988 [corpo] art. 2` (beneficiaries from art. 1, read):
  housing subsidy caps of 50 % / 40 % / 40 % of the reference ajudas de custo, 150 km test.
* `DL 373/1984 [decreto] art. 5`: 15 October uniform order note, ±20 % variation band, otherwise
  prior ministerial authorisation.
* `DL 116/1989 [corpo] art. 3, 4, 8`: 20 % (1989) / 30 % (later) and 25 % revenue shares to the
  DGT; staff integration (≥ 3 years, 30-day request).
* `DL 314/1990 [corpo] art. 1, 3`: GDFAS (≥ 60 %), supplementary invalidity benefit (≥ 90 %),
  review once every three years, not paid while hospitalised at State expense.

## Modelling choices
* Days are calendar days (`Date.addDays`); "um ano"/"três anos" by the corresponding day
  (`addYears`, clamped to the last day of the month). Hours are naturals.
* Money in cents; rates in milli-percent. The ajudas de custo reference (DL 72/80, DL 331/88) is a
  parameter. The CEDO advance is one third of the estimated amount, rounded down to the cent (the
  text does not say how to round).
* Judgment calls ("casos devidamente fundamentados", "perfil", "extrema e imperiosa necessidade",
  imputability) are named `Bool` inputs. Entry-into-force dates not in the article are parameters.
* DLR 13/2010/A art. 5 n.º 6 b): the table of quantitative limits is "(ver documento original)";
  whether an expansion is within it is the input `withinN6bTable`.
* DLR 13/2010/A art. 5 n.º 8: ≤ 75-bed operations go by joint dispatch and need ≥ 2 alíneas of
  n.º 3 plus the n.º 5 analysis; larger ones go to the Conselho do Governo with ≥ 1 alínea.
* DLR 16/2015/A art. 2: the referral to a unit outside the island ("encaminhados ...") is read as
  applying to all three groups.
* DLR 7/2022/A art. 2: n.º 5 (recovery on presentation, if it happens by 2026-12-31) is read as
  special to n.º 2 (suspension until conclusion of the procedure).

## Theorems
* `smallRoute_stricter`: a 75-bed São Miguel project meeting one alínea of n.º 3 is refused while
  the same project with 76 beds is admissible (n.º 8 b) asks more of smaller projects).
* `cautionary_excluded_rural`, `n9_residual_ban`.
* `cedo_advance_le_total`.
* `supportRight_before_may`, `recovery_on_presentation`, `n1_n6_overlap_day`.
* `period_cap_implied`: two ≤ 12 h shifts per week over four weeks already give ≤ 96 h, so the
  96-hour cap of DLR 21/2023/A art. 1 n.º 2 never binds independently; `period_cap_reachable`.
* `overtimeRegime_in_force_today`, `overtimeRegime_expires`.
* `school_window_shorter`; `chefe_cap_lt_minister_cap`, `dg_cap_eq_chefe_cap`.
* `variation_band_symmetric`; `gdfas_supplement_implies_gdfas`.

## Notes (not findings)
* DLR 13/2010/A art. 5 n.º 8 says "aplica-se o disposto no número anterior" (n.º 7, the once-only
  rule for expansions); its derrogations (dispatch instead of resolution, ≥ 2 alíneas of n.º 3, n.º 5)
  only make sense against n.º 2–5, which is how it is encoded. The non-monotonicity at 75/76 beds
  (`smallRoute_stricter`) is the text's explicit design.
* DLR 7/2022/A art. 2 n.º 1 "Até 31 de dezembro de 2026" and n.º 6 "a partir de 31 de dezembro de
  2026" both include 2026-12-31 (`n1_n6_overlap_day`): one-day overlap, drafting slip.
* DLR 21/2023/A art. 1: the 96-hour cap is redundant given the shift limits (`period_cap_implied`).
* DL 314/1990 art. 3 n.º 3 says "com 90 % de incapacidade" where n.º 1 says "igual ou superior a
  90 %"; read as the same class. Art. 1 n.º 2 ("automaticamente") is read as settling the 60 %
  requirement, not the other conditions of n.º 1.
* DL 116/1989 art. 8 and DLR 17/2009/M anexo art. 21 are spent transitional deadlines; encoded
  with the entry-into-force date as a parameter.

## Findings
None.
-/

namespace Law.Acts.Varios.P2033

open Law

/-- Same day `k` years later, clamped to the end of the month (CC art. 279 c) style). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## DLR 17/2009/M — SRPC, IP-RAM: SEMER -/

/-- Source: DLR 17/2009/M [anexo] art. 12 n.º 1 (vigor 2022-08-02). Eligibility of the SEMER
coordinator: doctor serving in the EMIR, ≥ 3 years' hospital emergency experience, category at least
assistente graduado, emergency competence/subspecialty recognised by the Ordem dos Médicos. -/
def coordinatorEligible (servingInEMIR : Bool) (yearsEmergency : Nat)
    (categoryAtLeastAssistenteGraduado competenceRecognised : Bool) : Bool :=
  servingInEMIR && decide (3 ≤ yearsEmergency) && categoryAtLeastAssistenteGraduado &&
    competenceRecognised

/-- Source: DLR 17/2009/M [anexo] art. 12 n.º 3 (vigor 2022-08-02). The assisting nurse must be
serving in the EMIR and be proposed by the coordinator (designated by the SRPC president). -/
def nurseEligible (servingInEMIR proposedByCoordinator : Bool) : Bool :=
  servingInEMIR && proposedByCoordinator

/-- Source: DLR 17/2009/M [anexo] art. 12 n.º 1 (vigor 2022-08-02). Coordinator (and, n.º 3, the
assisting nurse) serve renewable three-year terms: end of the `n`-th term (n ≥ 1) from appointment. -/
def termEnd (appointed : Date) (n : Nat) : Date := addYears appointed (3 * n)

/-- Recruitment routes for SEMER doctors and nurses. -/
inductive Route
  | accumulation   -- n.º 1: SESARAM staff, in accumulation, after advertised selection
  | mobility       -- n.º 2: full time, cedência / mobility, SESARAM or SNS staff
  | serviceContract -- n.º 3: no link to SESARAM, service contract, EMIR only
  deriving DecidableEq, Repr

/-- Source: DLR 17/2009/M [anexo] art. 13 n.º 1-4 (vigor 2022-08-02). Admissible recruitment:
always the mandatory certified emergency course (n.º 4); n.º 1 SESARAM staff via advertised
selection; n.º 2 when convenient, SESARAM or SNS staff, for at most one year (12 months); n.º 3 only
for the EMIR and in duly justified cases. -/
def recruitmentOk (r : Route) (certifiedCourse sesaramStaff snsStaff advertisedSelection
    convenient forEMIR justified : Bool) (months : Nat) : Bool :=
  certifiedCourse &&
  match r with
  | .accumulation => sesaramStaff && advertisedSelection
  | .mobility => convenient && (sesaramStaff || snsStaff) && decide (months ≤ 12)
  | .serviceContract => forEMIR && justified

/-- Source: DLR 17/2009/M [anexo] art. 13 n.º 7-8 (vigor 2022-08-02). EMIR recruits must pass the
eliminatory traineeship; elimination ends the mobility (n.º 2) or rescinds the contract (n.º 3). -/
def keepsPost (forEMIR passedTraineeship : Bool) : Bool :=
  !forEMIR || passedTraineeship

/-- Source: DLR 17/2009/M [anexo] art. 13 n.º 9 (vigor 2022-08-02). An accumulation term (three
years) renews unless the SRPC gives notice at least 60 days before its end (`noticeDaysBefore`;
`none` = no notice; late notice does not stop that renewal). -/
def accumulationRenews (noticeDaysBefore : Option Nat) : Bool :=
  match noticeDaysBefore with
  | none => true
  | some n => decide (n < 60)

/-- Source: DLR 17/2009/M [anexo] art. 13 n.º 9 (vigor 2022-08-02). End of the `n`-th three-year
accumulation period. -/
def accumulationEnd (start : Date) (n : Nat) : Date := addYears start (3 * n)

/-- Source: DLR 17/2009/M [anexo] art. 13 n.º 12 (vigor 2022-08-02). Unilateral renunciation by
written notice to the coordinator at least 60 days in advance. -/
def renunciationValid (written : Bool) (noticeDays : Nat) : Bool :=
  written && decide (60 ≤ noticeDays)

/-- Source: DLR 17/2009/M [anexo] art. 21 (vigor 2022-08-02). Internal regulations approved within
180 days of the diploma's entry into force (parameter). -/
def regulationsDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-! ## DLR 13/2010/A — São Miguel cautionary measures -/

/-- Outcome of the art. 5 regime for a tourism urbanistic operation. -/
inductive Outcome
  | notSubject          -- outside the measures (not during suspension, or n.º 6 exclusion)
  | liminaryRejection   -- n.º 4 (or n.º 8 b) not met; n.º 9 ban)
  | councilResolution   -- n.º 2: decided by the Conselho do Governo
  | jointDispatch       -- n.º 8 a)
  deriving DecidableEq, Repr

structure Op where
  duringSuspension : Bool
  habitacaoOrRural : Bool      -- n.º 6 a)
  expansionInOperation : Bool  -- n.º 6 b): enterprise operating at the date of effects
  withinN6bTable : Bool        -- n.º 6 b): table missing from the DB
  expansionAlreadyUsed : Bool  -- n.º 7: once only
  addsBeds : Bool              -- growth of bed supply
  bedIncrease : Nat
  alineasMet : Nat             -- how many alíneas of n.º 3 are proven
  n5Analysis : Bool            -- n.º 5 analysis verified
  deriving Repr

/-- Source: DLR 13/2010/A [corpo] art. 5 n.º 1-9 (vigor 2019-07-29). Route for an operation:
n.º 6–7 exclusions; n.º 8 (growth ≤ 75 beds) joint dispatch only with ≥ 2 alíneas of n.º 3 and the
n.º 5 analysis; otherwise n.º 3–4 admissibility (≥ 1 alínea, else liminary rejection) and n.º 2
Conselho do Governo resolution. n.º 9 (ban on bed growth outside n.º 2–8) is the complement: every
operation that is neither excluded nor admissible ends as `liminaryRejection` (`n9_residual_ban`). -/
def decide5 (o : Op) : Outcome :=
  if !o.duringSuspension then .notSubject
  else if o.habitacaoOrRural then .notSubject
  else if o.expansionInOperation && o.withinN6bTable && !o.expansionAlreadyUsed then .notSubject
  else if o.addsBeds && o.bedIncrease ≤ 75 then
    (if 2 ≤ o.alineasMet && o.n5Analysis then .jointDispatch else .liminaryRejection)
  else if 1 ≤ o.alineasMet then .councilResolution
  else .liminaryRejection

/-- Can the operation be authorised at all (some route open)? -/
def admissible (o : Op) : Bool :=
  match decide5 o with
  | .councilResolution | .jointDispatch => true
  | _ => false

/-- Source: DLR 13/2010/A [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). The authorisation lapses one
year after publication of the resolution/dispatch if works have not started in that period, or
(a)) with the lapse of the municipal rights. -/
def authorisationLapsed (published today : Date) (worksStartedBy : Option Date)
    (municipalRightsLapsed : Bool) : Bool :=
  municipalRightsLapsed ||
  (decide (addYears published 1 < today) &&
    match worksStartedBy with
    | none => true
    | some w => decide (addYears published 1 < w))

/-- Source: DLR 13/2010/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). Municipal rights lapse one year
after the first extension they would be entitled to (`firstExtensionEnd`) if works have not started. -/
def municipalLapseDate (firstExtensionEnd : Date) : Date := addYears firstExtensionEnd 1

/-! ## Regulation deadlines -/

/-- Source: DLR 5/2014/A [corpo] art. 5 (vigor 1900-01-01). The Regional Government regulates the
diploma within thirty days of publication (2014-03-28). -/
def dlr5_2014_regDeadline : Date := (⟨2014, 3, 28⟩ : Date).addDays 30

/-- Source: DLR 16/2015/A [corpo] art. 6 (vigor 1900-01-01). Regulation within thirty days of
publication (2015-06-17). -/
def dlr16_2015_regDeadline : Date := (⟨2015, 6, 17⟩ : Date).addDays 30

/-! ## DLR 16/2015/A — CEDO -/

/-- Source: DLR 16/2015/A [corpo] art. 2 (vigor 2022-05-26). CEDO beneficiaries: SRS users with
active oncological disease (until remission), transplant candidates or recipients (until discharge),
or patients needing ≥ 3 trips in 12 months (until discharge); referred under the patient-travel
programme to a unit outside their island of residence. -/
def cedoBeneficiary (srsUser activeCancer transplant discharged : Bool) (tripsIn12Months : Nat)
    (referredOutsideIsland : Bool) : Bool :=
  srsUser && referredOutsideIsland &&
    (activeCancer || ((transplant || decide (3 ≤ tripsIn12Months)) && !discharged))

/-- Source: DLR 16/2015/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). Twenty euros per day of
displacement, in cents. -/
def cedoTotal (days : Nat) : Cents := 2000 * (days : Int)

/-- Source: DLR 16/2015/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). Paid at departure: one third of
the amount for the estimated displacement time (rounded down to the cent). -/
def cedoAdvance (estimatedDays : Nat) : Cents := cedoTotal estimatedDays / 3

theorem cedo_advance_le_total (d : Nat) : cedoAdvance d ≤ cedoTotal d := by
  unfold cedoAdvance cedoTotal; simp only [Cents]; omega

/-! ## DLR 7/2022/A — PDM classification deadlines -/

def pdmDeadline : Date := ⟨2026, 12, 31⟩
def proposalDeadline : Date := ⟨2026, 4, 30⟩

/-- Source: DLR 7/2022/A [corpo] art. 2 n.º 2-5 (vigor 2026-01-04). Right to apply for regional and
EU support on day `d`: lost after 2026-04-30 if the proposal was not presented and assessed by then
for a reason imputable to the municipality (presumed, n.º 3, unless it shows otherwise); recovered on
presentation if that happens by 2026-12-31 (n.º 5), otherwise on conclusion of the procedure (n.º 2). -/
def supportRight (d : Date) (presentedOn concludedOn : Option Date) (notImputableShown : Bool) : Bool :=
  let presentedBy (x : Date) := match presentedOn with | some p => decide (p ≤ x) | none => false
  if presentedBy proposalDeadline || notImputableShown || decide (d ≤ proposalDeadline) then true
  else if presentedBy d && presentedBy pdmDeadline then true
  else match concludedOn with
    | some c => decide (c ≤ d)
    | none => false

inductive AraalArea
  | saude | educacao | habitacao | apoioSocial | protecaoCivil | socorroCatastrofe | other
  deriving DecidableEq, Repr

/-- Source: DLR 7/2022/A [corpo] art. 2 n.º 2 (vigor 2026-01-04). While suspended, no ARAAL
contracts, except in health, education, housing, social support, civil protection, disaster relief. -/
def araalAllowed (suspended : Bool) (a : AraalArea) : Bool :=
  !suspended || a != .other

/-- Source: DLR 7/2022/A [corpo] art. 2 n.º 6 (vigor 2026-01-04). From 2026-12-31, an area without
the classification rules, for a reason imputable to the municipality, has its plan norms suspended
and no soil occupation/use/transformation may take place (save Lei 31/2014 art. 82 n.º 3, input). -/
def soilOpsBlocked (d : Date) (areaHasRules art82n3Exception notImputable : Bool) : Bool :=
  decide (pdmDeadline ≤ d) && !areaHasRules && !art82n3Exception && !notImputable

/-- Source: DLR 7/2022/A [corpo] art. 2 n.º 7 (vigor 2026-01-04). The municipality has 30 days from
notification to indicate classified/excepted areas or show non-imputability. -/
def replyDeadline (notified : Date) : Date := notified.addDays 30

theorem supportRight_before_may (d : Date) (p c : Option Date) (b : Bool)
    (h : d ≤ proposalDeadline) : supportRight d p c b = true := by
  unfold supportRight
  simp [show decide (d ≤ proposalDeadline) = true from decide_eq_true h]

/-- A municipality that presents on 2026-07-01 regains the right that day, before any conclusion. -/
theorem recovery_on_presentation :
    supportRight ⟨2026, 6, 30⟩ (some ⟨2026, 7, 1⟩) none false = false ∧
    supportRight ⟨2026, 7, 1⟩ (some ⟨2026, 7, 1⟩) none false = true := by decide

/-- n.º 1 ("até") and n.º 6 ("a partir de") both include 2026-12-31. -/
theorem n1_n6_overlap_day :
    (⟨2026, 12, 31⟩ : Date) ≤ pdmDeadline ∧ soilOpsBlocked ⟨2026, 12, 31⟩ false false false = true := by
  decide

/-! ## DLR 21/2023/A — medical overtime -/

inductive UrgentService
  | urgencia | ubu | sap | sau | uci | intermediosCoronarios | other
  deriving DecidableEq, Repr

def sumL : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumL xs

/-- A week of overtime shifts: at most two, each at most 12 hours (n.º 2). -/
def weekOk (w : List Nat) : Bool := decide (w.length ≤ 2) && w.all (· ≤ 12)

/-- Source: DLR 21/2023/A [corpo] art. 1 n.º 1-4 (vigor 1900-01-01). Overtime beyond the annual
legal limit is allowed only in the listed urgent/intensive services, when the doctor is available
(voluntary), out of extreme necessity with normal-hours alternatives exhausted; over a 4-week
reference period at most 96 hours, at most two shifts a week of ≤ 12 h, ≥ 11 h rest between shifts. -/
def overtimeOk (s : UrgentService) (annualLimitReached available extremeNecessity
    alternativesExhausted : Bool) (weeks : List (List Nat)) (restGaps : List Nat) : Bool :=
  s != .other && annualLimitReached && available && extremeNecessity && alternativesExhausted &&
  decide (weeks.length = 4) && weeks.all weekOk && decide (sumL (weeks.map sumL) ≤ 96) &&
  restGaps.all (11 ≤ ·)

theorem week_le_24 (w : List Nat) (h : weekOk w = true) : sumL w ≤ 24 := by
  match w, h with
  | [], _ => simp [sumL]
  | [a], h => simp [weekOk, sumL] at h ⊢; omega
  | [a, b], h => simp [weekOk, sumL] at h ⊢; omega
  | _ :: _ :: _ :: _, h => simp [weekOk] at h

theorem weeks_le (ws : List (List Nat)) (h : ws.all weekOk = true) :
    sumL (ws.map sumL) ≤ 24 * ws.length := by
  induction ws with
  | nil => simp [sumL]
  | cons w ws ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    have := week_le_24 w h.1
    have := ih h.2
    simp [sumL, List.length_cons]; omega

/-- Over four weeks the shift limits alone give ≤ 96 hours: the 96-hour cap never binds separately. -/
theorem period_cap_implied (ws : List (List Nat)) (hl : ws.length = 4) (h : ws.all weekOk = true) :
    sumL (ws.map sumL) ≤ 96 := by
  have := weeks_le ws h; omega

theorem period_cap_reachable :
    overtimeOk .urgencia true true true true [[12,12],[12,12],[12,12],[12,12]] [11] = true := by
  decide

/-- Source: DLR 21/2023/A [corpo] art. 5 (vigor 2026-01-04). In force from the day after
publication (2023-06-15) until 2026-12-31. -/
def overtimeRegimeInForce (d : Date) : Bool :=
  decide ((⟨2023, 6, 16⟩ : Date) ≤ d) && decide (d ≤ (⟨2026, 12, 31⟩ : Date))

theorem overtimeRegime_in_force_today : overtimeRegimeInForce ⟨2026, 12, 16⟩ = true := by decide
theorem overtimeRegime_expires : overtimeRegimeInForce ⟨2027, 1, 1⟩ = false := by decide

/-! ## DL 89/1977 — infectious diseases in schools -/

/-- Source: DL 89/1977 [corpo] art. 5 (vigor 1900-01-01). A doctor who suspects or confirms a listed
disease among school students/staff notifies the local health authority within 48 hours. -/
def doctorNotifiedInTime (knownAtHour notifiedAtHour : Nat) : Bool :=
  decide (knownAtHour ≤ notifiedAtHour ∧ notifiedAtHour - knownAtHour ≤ 48)

/-- Source: DL 89/1977 [corpo] art. 7 (vigor 1900-01-01). The school provisionally removes the
carrier and notifies the school doctor and local health authority within 24 hours. -/
def schoolCompliant (removedCarrier : Bool) (knownAtHour notifiedAtHour : Nat) : Bool :=
  removedCarrier && decide (knownAtHour ≤ notifiedAtHour ∧ notifiedAtHour - knownAtHour ≤ 24)

theorem school_window_shorter (k n : Nat) (h : schoolCompliant true k n = true) :
    doctorNotifiedInTime k n = true := by
  simp [schoolCompliant, doctorNotifiedInTime] at *; omega

/-! ## DL 72/1980, DL 331/1988 — housing subsidies -/

/-- Source: DL 72/1980 [corpo] art. 1 n.º 1 (vigor 2013-01-01). Government members without permanent
residence in Lisbon or within 150 km may get State housing or a housing subsidy. -/
def ministerEligible (residesInLisbon : Bool) (distanceKm : Nat) : Bool :=
  !residesInLisbon && decide (150 < distanceKm)

/-- Source: DL 72/1980 [corpo] art. 1 n.º 2 (vigor 2013-01-01). Cap: 50 % of the ajudas de custo for
base pay above level 18 (`ref`, parameter). Result in cents × 10⁻⁵ (`scaled`). -/
def ministerCap (ref : Cents) : Int := scaled ref 50000

/-- Source: DL 72/1980 [corpo] art. 2 (vigor 2013-01-01). Exceptionally, chiefs of staff in the same
conditions; cap 40 % of the same reference. -/
def chefeEligible (exceptional residesInLisbon : Bool) (distanceKm : Nat) : Bool :=
  exceptional && ministerEligible residesInLisbon distanceKm

/-- Source: DL 72/1980 [corpo] art. 2 n.º 2 (vigor 2013-01-01). Chief-of-staff cap: 40 %. -/
def chefeCap (ref : Cents) : Int := scaled ref 40000

/-- Source: DL 331/1988 [corpo] art. 1 (vigor 2006-08-18). Directors-general, secretaries-general and
equivalents without permanent residence in, or within 150 km of, the seat of their service. -/
def dgEligible (residesAtSeat : Bool) (distanceKm : Nat) : Bool :=
  !residesAtSeat && decide (150 < distanceKm)

/-- Source: DL 331/1988 [corpo] art. 2 (vigor 2013-01-01). Cap: 40 % of the ajudas de custo for base
pay above level 18. -/
def dgCap (ref : Cents) : Int := scaled ref 40000

theorem chefe_cap_lt_minister_cap (ref : Cents) (h : 0 < ref) : chefeCap ref < ministerCap ref := by
  unfold chefeCap ministerCap scaled; unfold Cents at *; omega

theorem dg_cap_eq_chefe_cap (ref : Cents) : dgCap ref = chefeCap ref := rfl

/-! ## DL 373/1984 — common uniforms -/

/-- Source: DL 373/1984 [decreto] art. 5 n.º 1 (vigor 1989-05-31). The note of quantities for year
`y` must be sent by 15 October of the previous year. -/
def noteOnTime (sent : Date) (y : Nat) : Bool := decide (sent ≤ (⟨y - 1, 10, 15⟩ : Date))

/-- Source: DL 373/1984 [decreto] art. 5 n.º 2 (vigor 1989-05-31). Units acquired may not vary more
than 20 % above or below the quantity notified. -/
def withinBand (notified acquired : Nat) : Bool :=
  decide (80 * notified ≤ 100 * acquired ∧ 100 * acquired ≤ 120 * notified)

/-- Source: DL 373/1984 [decreto] art. 5 n.º 3 (vigor 1989-05-31). Breach of n.º 1 or n.º 2 means
acquisitions need prior authorisation of the Minister of Finance. -/
def needsMinisterAuthorisation (sent : Date) (y notified acquired : Nat) (requisitionsOnTime : Bool) :
    Bool :=
  !(noteOnTime sent y && withinBand notified acquired && requisitionsOnTime)

theorem variation_band_symmetric :
    withinBand 100 80 = true ∧ withinBand 100 120 = true ∧
    withinBand 100 79 = false ∧ withinBand 100 121 = false := by decide

/-! ## DL 116/1989 — former GAS lands -/

/-- Source: DL 116/1989 [corpo] art. 3 n.º 3-4 (vigor 1900-01-01). Share of agricultural/forestry
concession and lease revenue due to the DGT: 20 % in 1989, 30 % thereafter (from 1989). -/
def gasLeaseShare (year : Nat) : Rate :=
  if year < 1989 then 0 else if year = 1989 then 20000 else 30000

/-- Source: DL 116/1989 [corpo] art. 4 n.º 3 (vigor 1900-01-01). 25 % of quarry/sand-pit revenue
goes to the DGT. -/
def quarryShare : Rate := 25000

/-- Source: DL 116/1989 [corpo] art. 8 n.º 1-2 (vigor 1989-04-19). GAS staff with ≥ 3 years in the
transferred functions may request integration within 30 days of entry into force (parameter). -/
def integrationRequestOk (yearsInFunctions : Nat) (entryIntoForce request : Date) : Bool :=
  decide (3 ≤ yearsInFunctions) && decide (request ≤ entryIntoForce.addDays 30)

/-! ## DL 314/1990 — GDFAS -/

/-- Source: DL 314/1990 [corpo] art. 1 n.º 1-2 (vigor 1998-08-16). GDFAS: disability acquired in
military service, not covered by DL 43/76, leading to extraordinary retirement or invalidity pension,
with devaluation ≥ 60 % (percent). -/
def gdfas (militaryDuty notDL43_76 retirementOrPension : Bool) (devaluation : Nat) : Bool :=
  militaryDuty && notDL43_76 && retirementOrPension && decide (60 ≤ devaluation)

/-- Source: DL 314/1990 [corpo] art. 3 n.º 1, 4 (vigor 1900-01-01). Supplementary invalidity
benefit: GDFAS with incapacity ≥ 90 %, need verified by the CGA medical board, not paid while
hospitalised at State expense. -/
def supplementPayable (isGdfas : Bool) (incapacity : Nat) (needVerified hospitalisedAtStateExpense :
    Bool) : Bool :=
  isGdfas && decide (90 ≤ incapacity) && needVerified && !hospitalisedAtStateExpense

/-- Source: DL 314/1990 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The decision may be reviewed, on
request, once every three years (36 months since the last decision/review). -/
def reviewAllowed (monthsSinceLast : Nat) (requested : Bool) : Bool :=
  requested && decide (36 ≤ monthsSinceLast)

theorem gdfas_supplement_implies_gdfas (a b c : Bool) (dev : Nat) (nv h : Bool)
    (hp : supplementPayable (gdfas a b c dev) dev nv h = true) : 60 ≤ dev ∧ 90 ≤ dev := by
  simp [supplementPayable, gdfas] at hp; omega

/-! ## Theorems on DLR 13/2010/A art. 5 -/

def opWith (beds alineas : Nat) : Op :=
  { duringSuspension := true, habitacaoOrRural := false, expansionInOperation := false,
    withinN6bTable := false, expansionAlreadyUsed := false, addsBeds := true, bedIncrease := beds,
    alineasMet := alineas, n5Analysis := true }

/-- With one alínea of n.º 3, a 75-bed project is refused while a 76-bed project is admissible. -/
theorem smallRoute_stricter :
    admissible (opWith 75 1) = false ∧ admissible (opWith 76 1) = true := by decide

theorem cautionary_excluded_rural (o : Op) (h : o.habitacaoOrRural = true) :
    decide5 o ≠ .liminaryRejection := by
  unfold decide5; cases o.duringSuspension <;> simp [h]

/-- Bed growth with no alínea of n.º 3 is never admissible, by either route. -/
theorem n9_residual_ban (o : Op) (h0 : o.alineasMet = 0) (hs : o.duringSuspension = true)
    (hr : o.habitacaoOrRural = false) (hx : o.expansionInOperation = false) :
    admissible o = false := by
  unfold admissible decide5
  simp [h0, hs, hr, hx]

end Law.Acts.Varios.P2033
