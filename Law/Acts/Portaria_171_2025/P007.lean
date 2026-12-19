import Law.Common

/-!
# Portaria 171/2025 — multi-purpose disability certificate (AMIM) and JMAI, batch 007

Portaria n.º 171/2025/1 (DR I série n.º 71/2025, 2025-04-10). Art. 25 (read from the DB): in force "no dia
seguinte ao da sua publicação", i.e. 2025-04-11 (`entryIntoForce`).

## Articles formalized (all, [decreto])
5 (análise prévia: outcome, contact band < 60 % / ≥ 80 %, 5-year validity, definitive AMIM, reevaluation on
aggravation), 7 (priority and seniority ordering), 8 (AMIM prices 0 / 12,50 € / 5 €, exemption, CPI update),
11 (SNS emission: different doctor, 10 + 10 days, issuers, evidence < 1 year, 5-year validity, free),
12 (appeal JMAI price 25 €, exemption, CPI update), 14 (revision of pending processes: who, 6-month window,
evidence ≤ 1 year before the request), 15 (5 € per revised process in additional production),
16 (transitional submission; dispatch within 72 working hours), 17 (dematerialisation by end of 2025),
20 (INR opinion within 45 days), 21 (manual AMIM; registration within 3 working days).

## Modelling choices and readings
* Money in cents. CPI updates (art. 8 n.º 5, art. 12 n.º 4) are applied exactly, one factor per year, in
  units of 10⁻⁵ⁿ cent after `n` updates (`updatedPrice`): the text does not say how to round.
* Disability percentages are whole percent (`Nat`); art. 5 n.º 4 is read on the *predicted* total percentage.
* Judgment facts (coefficients of the annex apply, doctor's prognosis, "motivo de doença, devidamente
  justificado", "considere que existiu um agravamento", "devidamente fundamentados", "não seja previsível a sua
  evolução", impossibility of emission, situations of art. 4.º-B n.º 2 DL 202/96) are `Bool` inputs.
* "anos" / "meses" are calendar anniversaries (`addYears`, `addMonths`, day clamped to month end).
* Art. 11 n.º 3: the second 10-day period has no stated trigger; read as running from the referral to the other
  doctor (an input date).
* Art. 16 n.º 2 "72 horas úteis": the counting unit of a working hour is not defined; the elapsed working hours
  are an input.
* Art. 21 n.º 2: the 3 working days have no stated trigger; read as running from the manual emission.
  Working days = Monday–Friday minus a holiday predicate (input).
* Art. 15: outside "produção adicional" this article grants nothing (`none`).

## Notes (not findings)
* Art. 7 n.º 2: a) + b) make every request priority except an adult's reevaluation (absent an exceptional
  justification); seniority (n.º 1) thus effectively orders only within the two classes
  (`nonPriority_iff`, `minor_reevaluation_priority`).
* Evidence age is stated three ways: art. 5 n.º 2 a) "preferencialmente há menos de um ano" (a preference, not
  a condition), art. 11 n.º 5 "há menos de um ano" (strict, counted back from the evaluation) and art. 14 n.º 2 b)
  "até um ano anterior à data de entrada do pedido" (inclusive, counted back from the request). An exam exactly
  one year old passes art. 14 and fails art. 11 (`evidence_rules_differ`). Different procedures; noted only.
* Art. 8 n.º 3 (5 € for "reavaliação, em caso de constituição de JMAI") vs n.º 2 (12,50 €): renewal at the end
  of the 5-year validity is called "nova JMAI" in art. 5 n.º 6 but "JMAI, para reavaliação" in art. 11 n.º 9.
  Both readings are encoded; they differ by 7,50 € (`renewal_price_readings_differ`). Plausibly the renewal is a
  reevaluation in both cases; left as a note.
* Art. 8 n.º 4 / art. 12 n.º 3: exemption from taxa moderadora (art. 4 n.º 1 DL 113/2011, not restated here) is
  an input; with it every AMIM is free.
* Art. 14 window (to 2025-10-11) closes before the art. 17 dematerialisation deadline (2025-12-31)
  (`revision_window_before_dematerialisation`).

## Findings
None.

## Left out
Art. 5 n.º 1 / art. 12 n.º 1, 5-6 / art. 16 n.º 1-2 references to DL 202/96 (its rules are not restated), the
annex of coefficients and pathologies, art. 11 n.º 6-8 (support request, DL 138/2012 driving cases, IT system),
art. 20 n.º 1 (faculty to ask an opinion).
-/

namespace Law.Acts.Portaria_171_2025.P007

open Law

/-! ### Shared helpers -/

/-- Same day and month, `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `k` months later, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search). -/
def nextBusinessDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay hol u then u else nextBusinessDay hol u fuel

/-- `n` working days after `t`. -/
def addBusinessDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay hol (addBusinessDays hol t n) 366

def noHolidays : Date → Bool := fun _ => false

/-- Source: Portaria 171/2025 [decreto] art. 25 (vigor 1900-01-01). In force the day after publication (2025-04-10). -/
def entryIntoForce : Date := Date.addDays ⟨2025, 4, 10⟩ 1

example : entryIntoForce = ⟨2025, 4, 11⟩ := by decide

/-! ### Art. 5 — análise prévia -/

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The doctor must contact the applicant when the predicted total disability is below 60 % or at least 80 %. -/
def contactRequired (predictedPct : Nat) : Bool := predictedPct < 60 || 80 ≤ predictedPct

/-- Contact is required exactly outside the band [60 %, 80 %). -/
theorem contact_iff_outside_band (p : Nat) : contactRequired p = false ↔ 60 ≤ p ∧ p < 80 := by
  simp only [contactRequired, Bool.or_eq_false_iff, decide_eq_false_iff_not]; omega

inductive PriorOutcome
  | amimIssued      -- n.º 3: AMIM issued with dispensation of JMAI
  | sentToJmai      -- art. 6: JMAI constituted
  | withdrawn       -- n.º 5: applicant desists after contact
  deriving DecidableEq, Repr

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 2 n.º 3 n.º 5 (vigor 1900-01-01). Outcome of the prior analysis: AMIM when the annex coefficients allow it; otherwise JMAI, unless the applicant, contacted under n.º 4, chooses to desist. -/
def priorOutcome (coefficientsAllow : Bool) (predictedPct : Nat) (applicantDesists : Bool) : PriorOutcome :=
  if coefficientsAllow then .amimIssued
  else if contactRequired predictedPct && applicantDesists then .withdrawn
  else .sentToJmai

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 2 c) (vigor 1900-01-01). Physical presence or contact with the applicant is required only in the n.º 4 situations. -/
def contactWithApplicant (predictedPct : Nat) : Bool := contactRequired predictedPct

/-- A wish to desist only counts after a n.º 4 contact: inside the [60, 80) band the case goes to JMAI. -/
theorem no_withdrawal_inside_band (p : Nat) (d : Bool) (h1 : 60 ≤ p) (h2 : p < 80) :
    priorOutcome false p d = .sentToJmai := by
  have : contactRequired p = false := (contact_iff_outside_band p).2 ⟨h1, h2⟩
  simp [priorOutcome, this]

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 6 n.º 8 (vigor 1900-01-01). Expiry of an AMIM issued in the prior analysis: five years from issue, none if declared definitive. -/
def priorAmimExpiry (issued : Date) (definitive : Bool) : Option Date :=
  if definitive then none else some (addYears issued 5)

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 6 (vigor 1900-01-01). A new JMAI request is timely up to the expiry date, or later when illness, duly justified, prevented it. -/
def renewalTimely (expiry request : Date) (justifiedIllness : Bool) : Bool :=
  decide (request ≤ expiry) || justifiedIllness

/-- Source: Portaria 171/2025 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Early reevaluation before the end of validity whenever the applicant considers that their health worsened. -/
def earlyReevaluationAllowed (expiry : Option Date) (request : Date) (applicantClaimsWorsening : Bool) : Bool :=
  applicantClaimsWorsening &&
    match expiry with
    | none => true
    | some e => decide (request < e)

/-! ### Art. 7 — ordering of processes -/

structure Request where
  age : Nat
  isReevaluation : Bool
  exceptionalJustified : Bool
  filed : Date

/-- Source: Portaria 171/2025 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Priority: minors; adults not asking for reevaluation; exceptionally other duly justified requests. -/
def isPriority (r : Request) : Bool :=
  decide (r.age < 18) || (decide (18 ≤ r.age) && !r.isReevaluation) || r.exceptionalJustified

/-- Source: Portaria 171/2025 [decreto] art. 7 n.º 1 n.º 2 (vigor 1900-01-01). Processing order: priority first, seniority (filing date) otherwise. -/
def handledBefore (a b : Request) : Bool :=
  (isPriority a && !isPriority b) || (isPriority a == isPriority b && decide (a.filed < b.filed))

/-- The only non-priority requests are adults' reevaluations without exceptional justification. -/
theorem nonPriority_iff (r : Request) :
    isPriority r = false ↔ 18 ≤ r.age ∧ r.isReevaluation = true ∧ r.exceptionalJustified = false := by
  cases h1 : r.isReevaluation <;> cases h2 : r.exceptionalJustified <;>
    simp [isPriority, h1, h2] <;> omega

/-- A minor's reevaluation is priority (alínea a) has no reevaluation carve-out). -/
theorem minor_reevaluation_priority (r : Request) (h : r.age < 18) : isPriority r = true := by
  simp [isPriority, h]

/-! ### Art. 8, 11 n.º 11, 12 — prices -/

inductive Route
  | priorAnalysis   -- art. 8 n.º 1
  | jmai            -- art. 8 n.º 2
  | jmaiReevaluation -- art. 8 n.º 3
  | snsEmission     -- art. 11 n.º 11
  | appealJmai      -- art. 12 n.º 2
  deriving DecidableEq, Repr

/-- Source: Portaria 171/2025 [decreto] art. 8 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Base AMIM prices (cents): free in prior analysis, 12,50 € after JMAI, 5 € on reevaluation JMAI, free if exempt from taxa moderadora. -/
def art8BasePrice (r : Route) (exempt : Bool) : Option Cents :=
  match r with
  | .priorAnalysis => some 0
  | .jmai => some (if exempt then 0 else 1250)
  | .jmaiReevaluation => some (if exempt then 0 else 500)
  | _ => none

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 11 (vigor 1900-01-01). AMIM issued by an SNS doctor under art. 11 is free. -/
def art11Price : Cents := 0

/-- Source: Portaria 171/2025 [decreto] art. 12 n.º 2 n.º 3 (vigor 1900-01-01). AMIM issued by an appeal JMAI costs 25 €, free if exempt from taxa moderadora. -/
def appealPrice (exempt : Bool) : Cents := if exempt then 0 else 2500

/-- Base price of every route (cents, before CPI updates). -/
def basePrice (r : Route) (exempt : Bool) : Cents :=
  match r with
  | .snsEmission => art11Price
  | .appealJmai => appealPrice exempt
  | r => (art8BasePrice r exempt).getD 0

/-- Source: Portaria 171/2025 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Automatic yearly update by average CPI variation, applied exactly (units 10⁻⁵ⁿ cent after `n` updates). -/
def updatedPrice (base : Cents) (cpis : List Rate) : Int :=
  cpis.foldl (fun acc c => acc * (100000 + c)) base

/-- Source: Portaria 171/2025 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Same automatic CPI update for the appeal price. -/
def updatedAppealPrice (exempt : Bool) (cpis : List Rate) : Int := updatedPrice (appealPrice exempt) cpis

theorem exempt_always_free (r : Route) : basePrice r true = 0 := by
  cases r <;> rfl

/-- Appeal costs exactly twice a first JMAI; a reevaluation JMAI costs 40 % of it. -/
theorem price_ratios : basePrice .appealJmai false = 2 * basePrice .jmai false ∧
    5 * basePrice .jmaiReevaluation false = 2 * basePrice .jmai false := by decide

theorem updatedPrice_lt (a b : Int) (cs : List Rate) (h : a < b) (hc : ∀ c ∈ cs, -100000 < c) :
    updatedPrice a cs < updatedPrice b cs := by
  induction cs generalizing a b with
  | nil => simpa [updatedPrice] using h
  | cons c cs ih =>
    have hc0 : (-100000 : Int) < (c : Int) := hc c (by simp)
    have hrest : ∀ x ∈ cs, -100000 < x := fun x hx => hc x (by simp [hx])
    exact ih _ _ (Int.mul_lt_mul_of_pos_right h (by omega)) hrest

/-- Since both prices are updated by the same coefficient, the order appeal > JMAI > reevaluation survives
any sequence of CPI updates (each above −100 %). -/
theorem order_preserved (cs : List Rate) (hc : ∀ c ∈ cs, -100000 < c) :
    updatedPrice (basePrice .jmaiReevaluation false) cs < updatedPrice (basePrice .jmai false) cs ∧
    updatedPrice (basePrice .jmai false) cs < updatedAppealPrice false cs :=
  ⟨updatedPrice_lt _ _ cs (by decide) hc, updatedPrice_lt _ _ cs (by decide) hc⟩

/-- Renewal after 5 years: price under the "nova JMAI" reading (art. 5 n.º 6) vs the "reavaliação" reading
(art. 11 n.º 9 wording). -/
def renewalPrice (readAsReevaluation exempt : Bool) : Cents :=
  basePrice (if readAsReevaluation then .jmaiReevaluation else .jmai) exempt

theorem renewal_price_readings_differ :
    renewalPrice false false - renewalPrice true false = 750 ∧
    renewalPrice false true = renewalPrice true true := by decide

/-! ### Art. 11 — emission by an SNS doctor -/

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 1 n.º 2 (vigor 1900-01-01). An SNS doctor may issue the AMIM only if different from the diagnosing doctor and acting in an SNS establishment or an institution articulated with the SNS. -/
def snsIssuerEligible (differentFromDiagnosing atSnsOrArticulated : Bool) : Bool :=
  differentFromDiagnosing && atSnsOrArticulated

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 4 (vigor 1900-01-01). JMAI specialists issue AMIM for annex pathologies only within the prior evaluation of a JMAI process. -/
def jmaiSpecialistMayIssue (isJmaiSpecialist withinPriorEvaluation : Bool) : Bool :=
  !isJmaiSpecialist || withinPriorEvaluation

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Emission due within 10 consecutive days of the request. -/
def emissionDeadline (request : Date) : Date := request.addDays 10

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 3 (vigor 1900-01-01). If the referred doctor cannot issue in time, another doctor concludes within 10 consecutive days (read from the referral). -/
def referredDeadline (referral : Date) : Date := referral.addDays 10

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 1 n.º 3 (vigor 1900-01-01). Applicable deadline given whether the process was re-referred. -/
def applicableDeadline (request : Date) (referral : Option Date) : Date :=
  match referral with
  | none => emissionDeadline request
  | some r => referredDeadline r

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Exams must have been done less than one year before the evaluation. -/
def art11EvidenceOk (exam evaluation : Date) : Bool := decide (evaluation < addYears exam 1)

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 9 n.º 10 (vigor 1900-01-01). AMIM issued under art. 11 is valid five years from issue, unless declared definitive. -/
def snsAmimExpiry (issued : Date) (definitive : Bool) : Option Date :=
  if definitive then none else some (addYears issued 5)

/-- Source: Portaria 171/2025 [decreto] art. 11 n.º 9 (vigor 1900-01-01). JMAI for reevaluation timely up to expiry, or later on duly justified illness. -/
def snsRenewalTimely (expiry request : Date) (justifiedIllness : Bool) : Bool :=
  renewalTimely expiry request justifiedIllness

theorem validity_rules_agree (d : Date) (b : Bool) : snsAmimExpiry d b = priorAmimExpiry d b := rfl

/-! ### Art. 14, 15 — revision of pending processes -/

/-- Source: Portaria 171/2025 [decreto] art. 14 n.º 1 (vigor 1900-01-01). A process is subject to revision if not concluded at entry into force. -/
def subjectToRevision (concludedBeforeEntry : Bool) : Bool := !concludedBeforeEntry

/-- Source: Portaria 171/2025 [decreto] art. 14 n.º 2 a) (vigor 1900-01-01). Revision window: up to six months after entry into force. -/
def revisionDeadline : Date := addMonths entryIntoForce 6

example : revisionDeadline = ⟨2025, 10, 11⟩ := by decide

/-- Source: Portaria 171/2025 [decreto] art. 14 n.º 2 a) (vigor 1900-01-01). A revision is valid only if done by a JMAI specialist within the window. -/
def revisionValid (byJmaiSpecialist : Bool) (done : Date) : Bool :=
  byJmaiSpecialist && decide (done ≤ revisionDeadline)

/-- Source: Portaria 171/2025 [decreto] art. 14 n.º 2 b) (vigor 1900-01-01). Exams done up to one year before the request's entry date. -/
def art14EvidenceOk (exam requestEntry : Date) : Bool := decide (requestEntry ≤ addYears exam 1)

/-- An exam exactly one year old: accepted by art. 14 n.º 2 b), refused by art. 11 n.º 5. -/
theorem evidence_rules_differ :
    art14EvidenceOk ⟨2024, 6, 1⟩ ⟨2025, 6, 1⟩ = true ∧ art11EvidenceOk ⟨2024, 6, 1⟩ ⟨2025, 6, 1⟩ = false := by
  decide

/-- Source: Portaria 171/2025 [decreto] art. 15 (vigor 1900-01-01). 5 € paid to the doctor per revised pending process, only in additional production. -/
def revisionFee (processes : Nat) (additionalProduction : Bool) : Option Cents :=
  if additionalProduction then some (500 * processes) else none

/-! ### Art. 16, 17 — transitional submission and dematerialisation -/

/-- Source: Portaria 171/2025 [decreto] art. 17 (vigor 1900-01-01). Dematerialisation to be operational by the end of 2025. -/
def dematerialisationDeadline : Date := ⟨2025, 12, 31⟩

/-- Source: Portaria 171/2025 [decreto] art. 17 (vigor 1900-01-01). SPMS meets the deadline if operational on or before 31-12-2025. -/
def dematerialisationOnTime (operational : Date) : Bool := decide (operational ≤ dematerialisationDeadline)

/-- Source: Portaria 171/2025 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Until dematerialisation is operational, requests are submitted as in art. 4 n.º 1 d). -/
def transitionalSubmissionApplies (dematerialisationOperational : Bool) : Bool := !dematerialisationOperational

/-- Source: Portaria 171/2025 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The JMAI process is sent to the ULS board chair within at most 72 working hours. -/
def dispatchOnTime (workingHoursElapsed : Nat) : Bool := workingHoursElapsed ≤ 72

theorem revision_window_before_dematerialisation : revisionDeadline < dematerialisationDeadline := by decide

/-! ### Art. 20, 21 -/

/-- Source: Portaria 171/2025 [decreto] art. 20 n.º 2 (vigor 1900-01-01). INR must give its opinion within 45 consecutive days of the request. -/
def inrOpinionDeadline (request : Date) : Date := request.addDays 45

/-- Source: Portaria 171/2025 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Manual emission only in the situations of art. 4.º-B n.º 2 DL 202/96 (input); registration on the SPMS platform is then mandatory. -/
def manualEmissionAllowed (art4BSituation : Bool) : Bool := art4BSituation

/-- Source: Portaria 171/2025 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The issuing doctor registers a manual AMIM within 3 working days (read from emission). -/
def manualRegistrationDeadline (hol : Date → Bool) (emitted : Date) : Date :=
  addBusinessDays hol emitted 3

/-- A manual AMIM issued on a Friday must be registered by the next Wednesday (no holidays). -/
example : manualRegistrationDeadline noHolidays ⟨2025, 4, 11⟩ = ⟨2025, 4, 16⟩ := by decide +kernel

end Law.Acts.Portaria_171_2025.P007
