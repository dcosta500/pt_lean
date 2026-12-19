import Law.Common

/-!
# DLR 14/2006/M (Madeira): núcleos infantis (home childminding units)

## Articles formalized
1 (age band of the service), 2 (definitions: 11-hour daily ceiling, age band with the 4-year exception), 6 (personal
requirements of a candidate: 21 years), 8 (trial period: 4 to 5 weeks, three components, dispensation of a) and b)),
9 (five-year renewable licence; no licence above 65 save exceptional cases), 10 (suspension, cancellation, compulsory
closure; 60-day notice; hearing on pain of nullity), 12 (global number of children: 6/7, 4, 3), 14 (monthly fee due for
11 months), 15 (interruption periods: one month between June and September), 16 (obligations; five days a week),
18 (admission conditions and documents), 25 (independent-worker social security; regulation within 30 days),
26 (60-day regularisation deadline).

## Modelling choices and readings
* Ages of children are in completed months. "Entre os 3 meses e os 3 anos" is read inclusively: `3 ≤ m ≤ 36`; the
  exception "excepcionalmente os 4 anos" extends the upper bound to `48`. The exception is a `Bool` input (judgment).
* Ages of candidates are in completed years.
* Art. 12: b) and c) are read as replacing a) (the siblings bump to 7 does not apply when a child with a disability is
  present). The count includes the titular's own children or family children in the age band (`counted`).
* Art. 15 b) "durante um mês": a period starting on day `s` lasts `daysInMonth s.m` days (same-day-next-month reading)
  and must lie between 1 June and 30 September of the same year.
* Judgment-laden conditions ("justificadamente", "situações ponderosas", "robustez física e mental", "situações
  excepcionais devidamente fundamentadas", "grave degradação") are `Bool` inputs.
* Deadlines of art. 25 n.º 2 and art. 26 run from the publication date 2006-04-24 (DR n.º 80/2006, DB header), counted
  from the day after publication.

## Notes (not findings)
* Art. 1 n.º 2 states the band 3 months to 3 years without the exception that art. 2 b), 12 and 18 n.º 1 a) add
  ("excepcionalmente os 4 anos"); art. 1 states an objective, so this is not a conflict (`art1_band_within_admission`).
* Art. 12 is silent on three or more children with a disability (`art12_silent_three_disabled`); the SRE authorises the
  dotação case by case, so this is a gap to be filled by the authorisation, noted only.
* Art. 10 n.º 1 a) (suspension) allows a shorter notice in "situações ponderosas"; n.º 2 a) (definitive closure) has no
  such exception (`art10_closure_no_urgency_exception`). Note only.
* Art. 14 (fee due for 11 months) matches the one-month summer interruption of art. 15 b) (`art14_art15_consistent`).
* Art. 6 + art. 9 n.º 2: the ordinary licensing age window is 21 to 65 (`licence_age_window`). Art. 9 n.º 2 does not say
  whether it applies at renewal; we apply it at grant only.
* Art. 6 refers to the evaluation "referida no artigo anterior"; art. 5 (as amended, vigor 2022-03-23, read this
  session) now speaks of the evaluation of the conditions of the núcleo. Taken as a `Bool` input.
* Art. 25 n.º 2 and art. 26 are spent transitional deadlines (2006); formalized as dates.

## Findings
None.

## Left out
Art. 1 n.º 1 (scope); art. 2 c) (definition of instituição elo); art. 10 n.os 4, 5, 7 (competence); art. 16 a) to c),
e) to j) (kept as `Bool` inputs only); art. 18 n.º 2 (list of documents, kept as `Bool`s).
-/

namespace Law.Acts.DLR_14_2006_M.P007

open Law

/-! ### Age bands (art. 1, 2 b), 18 n.º 1 a)) -/

/-- Source: DLR 14/2006/M [corpo] art. 1 n.º 2 (vigor 1900-01-01). Objective band: children aged 3 months to 3 years (months). -/
def art1Band (months : Nat) : Bool := 3 ≤ months && months ≤ 36

/-- Source: DLR 14/2006/M [corpo] art. 2 b) (vigor 1900-01-01). Age band of a núcleo infantil: 3 months to 3 years, exceptionally 4 years. -/
def nucleoAgeBand (exceptional : Bool) (months : Nat) : Bool :=
  3 ≤ months && months ≤ (if exceptional then 48 else 36)

/-- Source: DLR 14/2006/M [corpo] art. 2 a) (vigor 1900-01-01). A titular: licensed, children not relatives in the direct line, daily period not above 11 hours. -/
def isTitularActivity (licensed relativeDirectLine : Bool) (dailyHours : Nat) : Bool :=
  licensed && !relativeDirectLine && dailyHours ≤ 11

/-! ### Candidate (art. 6, 8, 9) -/

/-- Source: DLR 14/2006/M [corpo] art. 6 (vigor 1900-01-01). Candidate admissible: favourable evaluation, age ≥ 21, minimum qualifications, fitness. -/
def candidateOk (favourableEval : Bool) (age : Nat) (qualifications fitness : Bool) : Bool :=
  favourableEval && 21 ≤ age && qualifications && fitness

/-- Source: DLR 14/2006/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). The trial period lasts four to five weeks (in days). -/
def trialDurationOk (days : Nat) : Bool := 28 ≤ days && days ≤ 35

/-- Components of the trial period, art. 8 n.º 2 a) to c). -/
inductive Component | interaction | theory | framework
  deriving DecidableEq, Repr

/-- Source: DLR 14/2006/M [corpo] art. 8 n.º 3 (vigor 1900-01-01). Required components; dispensation (proof of training or experience, CAC proposal, SRE authorisation) removes a) and b) only. -/
def requiredComponent (dispensed : Bool) : Component → Bool
  | .interaction => !dispensed
  | .theory => !dispensed
  | .framework => true

/-- Source: DLR 14/2006/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). Licence term: five years, renewable for equal periods. -/
def licenceYears : Nat := 5

/-- Source: DLR 14/2006/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). Licence granted: favourable trial, tax and social-security registration, and (n.º 2) age ≤ 65 save exceptional cases. -/
def licenceGranted (trialFavourable registered : Bool) (age : Nat) (exceptional : Bool) : Bool :=
  trialFavourable && registered && (age ≤ 65 || exceptional)

/-- Expiry year of a licence granted in year `y` after `k` renewals (art. 9 n.º 1). -/
def licenceExpiryYear (y k : Nat) : Nat := y + licenceYears * (k + 1)

/-- Ordinary licensing window (art. 6 a) + art. 9 n.º 2): 21 to 65 years. -/
theorem licence_age_window (age : Nat) :
    (candidateOk true age true true && licenceGranted true true age false) = true ↔ 21 ≤ age ∧ age ≤ 65 := by
  simp [candidateOk, licenceGranted]

/-- Dispensation never removes the framework component c). -/
theorem art8_framework_always_required (d : Bool) : requiredComponent d .framework = true := rfl

/-! ### Suspension, cancellation, closure (art. 10) -/

/-- Source: DLR 14/2006/M [corpo] art. 10 n.º 1 (vigor 2022-03-23). Temporary suspension: titular's justified transitory decision with ≥ 60 days' notice (unless ponderous situations), or SRE decision for the children's welfare. -/
def suspensionGround (titularJustified : Bool) (noticeDays : Nat) (ponderous sreWelfare : Bool) : Bool :=
  (titularJustified && (60 ≤ noticeDays || ponderous)) || sreWelfare

/-- Source: DLR 14/2006/M [corpo] art. 10 n.º 2 (vigor 2022-03-23). Cancellation: definitive closure notified ≥ 60 days ahead, SRE finding of lack of conditions with danger, or breach of the diploma. -/
def cancellationGround (titularCloses : Bool) (noticeDays : Nat) (lackWithDanger breach : Bool) : Bool :=
  (titularCloses && 60 ≤ noticeDays) || lackWithDanger || breach

/-- Source: DLR 14/2006/M [corpo] art. 10 n.º 3 (vigor 2022-03-23). Compulsory closure: no licence or authorisation, or gravely degraded conditions with danger. -/
def closureGround (hasLicence hasAuthorisation gravelyDegraded : Bool) : Bool :=
  !(hasLicence && hasAuthorisation) || gravelyDegraded

/-- Source: DLR 14/2006/M [corpo] art. 10 n.º 6 (vigor 2022-03-23). A suspension/cancellation/closure decision is valid only if a ground exists and the titular was heard; otherwise null. -/
def decisionValid (ground heard reasoned : Bool) : Bool := ground && heard && reasoned

theorem art10_no_hearing_null (g r : Bool) : decisionValid g false r = false := by
  cases g <;> rfl

/-- Short notice is excused for a suspension in ponderous situations, never for definitive closure. -/
theorem art10_closure_no_urgency_exception :
    suspensionGround true 0 true false = true ∧ cancellationGround true 0 false false = false := by decide

/-! ### Capacity (art. 12) -/

/-- Source: DLR 14/2006/M [corpo] art. 12 (vigor 1900-01-01). Global number of children: 6 (7 with siblings); 4 with one child with a disability; 3 with two; silent beyond. -/
def dotacao (siblings : Bool) (disabled : Nat) : Option Nat :=
  match disabled with
  | 0 => some (if siblings then 7 else 6)
  | 1 => some 4
  | 2 => some 3
  | _ => none

/-- Source: DLR 14/2006/M [corpo] art. 12 (vigor 1900-01-01). Children counted: admitted children plus the titular's own or family children in the age band. -/
def counted (admitted ownInBand : Nat) : Nat := admitted + ownInBand

/-- Within the authorised dotação (art. 12). -/
def withinCapacity (siblings : Bool) (disabled admitted ownInBand : Nat) : Bool :=
  match dotacao siblings disabled with
  | some cap => counted admitted ownInBand ≤ cap
  | none => false

/-- More children with a disability never raise the cap (within the cases the article covers). -/
theorem art12_monotone :
    ∀ s : Bool, ∀ a b : Fin 3, a ≤ b → (dotacao s b.val).getD 0 ≤ (dotacao s a.val).getD 0 := by
  decide

theorem art12_silent_three_disabled (s : Bool) (n : Nat) : dotacao s (n + 3) = none := rfl

/-! ### Fee and interruptions (art. 14, 15) -/

/-- Source: DLR 14/2006/M [corpo] art. 14 (vigor 1900-01-01). Monthly fee per child fixed by the titular, paid by parents during 11 months. -/
def feeMonths : Nat := 11

/-- Annual amount payable per child (art. 14). -/
def annualFee (monthly : Cents) : Cents := monthly * feeMonths

/-- Source: DLR 14/2006/M [corpo] art. 15 b) (vigor 1900-01-01). Summer interruption: one month, within June to September. -/
def summerBreakOk (s e : Date) : Bool :=
  s.valid && decide (⟨s.y, 6, 1⟩ ≤ s) && decide (e ≤ (⟨s.y, 9, 30⟩ : Date)) &&
    e == Date.addDays s (Date.daysInMonth s.y s.m - 1)

/-- Source: DLR 14/2006/M [corpo] art. 15 b) (vigor 1900-01-01). Months of summer interruption. -/
def summerBreakMonths : Nat := 1

theorem art14_art15_consistent : feeMonths + summerBreakMonths = 12 := rfl

example : summerBreakOk ⟨2024, 9, 1⟩ ⟨2024, 9, 30⟩ = true := by decide
example : summerBreakOk ⟨2024, 8, 31⟩ ⟨2024, 9, 30⟩ = true := by decide
example : summerBreakOk ⟨2024, 9, 2⟩ ⟨2024, 10, 1⟩ = false := by decide
example : summerBreakOk ⟨2024, 5, 20⟩ ⟨2024, 6, 19⟩ = false := by decide

/-! ### Obligations (art. 16) -/

/-- Source: DLR 14/2006/M [corpo] art. 16 (vigor 1900-01-01). Obligations: quality, care, safety (a–c), available five days a week (d), elo activities, support, reporting, insurance, access, contributions (e–j). -/
def obligationsMet (quality care safety : Bool) (daysPerWeek : Nat)
    (eloActivities acceptSupport report insurance access contributions : Bool) : Bool :=
  quality && care && safety && 5 ≤ daysPerWeek && eloActivities && acceptSupport && report && insurance &&
    access && contributions

/-! ### Admission (art. 18) -/

/-- Source: DLR 14/2006/M [corpo] art. 18 n.º 1 (vigor 1900-01-01). Admission: age band (exception to 4 years), no infectious disease, parents absent or unable. -/
def admissible (exceptional : Bool) (months : Nat) (infectious parentsUnable : Bool) : Bool :=
  nucleoAgeBand exceptional months && !infectious && parentsUnable

/-- Source: DLR 14/2006/M [corpo] art. 18 n.º 2 (vigor 1900-01-01). Documents: birth record, up-to-date vaccination record, medical declaration. -/
def documentsComplete (birth vaccines medical : Bool) : Bool := birth && vaccines && medical

theorem art1_band_within_admission (m : Nat) : art1Band m = true → nucleoAgeBand false m = true := by
  simp [art1Band, nucleoAgeBand]

/-- A child of 40 months is admissible only under the exception. -/
theorem art18_exception_needed : admissible false 40 false true = false ∧ admissible true 40 false true = true := by
  decide

/-! ### Final and transitional deadlines (art. 25, 26) -/

/-- Source: DLR 14/2006/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Publication date of the diploma (DR n.º 80/2006). -/
def publication : Date := ⟨2006, 4, 24⟩

/-- Source: DLR 14/2006/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). Titulars are compulsorily covered by the independent-workers' social-security scheme. -/
def independentWorkerScheme (isTitular : Bool) : Bool := isTitular

/-- Source: DLR 14/2006/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Regulation by portaria within 30 days of publication. -/
def regulationDeadline : Date := Date.addDays publication 30

/-- Source: DLR 14/2006/M [corpo] art. 26 (vigor 1900-01-01). Persons already minding children must start regularising within 60 days of publication. -/
def regularisationDeadline : Date := Date.addDays publication 60

/-- Regularisation started in time (art. 26). -/
def regularisationTimely (start : Date) : Bool := decide (start ≤ regularisationDeadline)

example : regulationDeadline = ⟨2006, 5, 24⟩ := by decide +kernel
example : regularisationDeadline = ⟨2006, 6, 23⟩ := by decide +kernel

end Law.Acts.DLR_14_2006_M.P007
