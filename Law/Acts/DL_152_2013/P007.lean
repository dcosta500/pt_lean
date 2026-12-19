import Law.Common

/-!
# DL 152/2013 — Estatuto do Ensino Particular e Cooperativo, batch 007

## Articles formalized
* [decreto] art. 6 (transitional rule: socio-educational supports, survival of old regulation and of the
  sanction regime of DL 553/80 arts. 99.º–99.º-M).
* [anexo] art. 13 and 15 (obligations under family-support contracts: proof of sums as a renewal condition,
  10 working days to report a withdrawal).
* [anexo] art. 28 (denomination; change authorised within 20 days, else tacitly granted).
* [anexo] art. 30 (operating authorisation: request by 28 February, 60 days then tacit grant, sole ground of refusal).
* [anexo] art. 32 (provisional / definitive authorisation; one year, renewable three times; closure proposal).
* [anexo] art. 35 (transfer of the authorisation inter vivos and by death; heir's 90-day request).
* [anexo] art. 40 (pedagogical direction: collegial when there are sections; incompatibility; qualifications).
* [anexo] art. 47 (teacher list between 15 September and 31 October; 15 days for later hires).
* [anexo] art. 49 (cumulated teaching load ≤ 33 hours a week).
* [anexo] art. 68, 69, 70 (closure / change requests by 28 February with 60-day presumption; suspension;
  delivery of the fundamental documentation within 30 days).

## Modelling choices and readings
* Dates use `Law.Date`. Calendar-day periods are compared on `Date.toDays`; "até 28 de fevereiro … com vista ao
  ano escolar seguinte" is read as: filed on or before 28 February of the calendar year in which the target school
  year starts (`schoolYear` = that starting year). Earlier filings are accepted.
* The articles do not say how the 20 / 60 / 90 / 30 / 15-day periods are counted; they are encoded as calendar days
  from the stated trigger (filing, death, closure, contract). Where the text says "dias úteis" (arts. 13 and 15)
  working days are Monday–Friday minus a holiday predicate given as input.
* Judgment calls ("casos devidamente fundamentados", "inadequação das condições", "habilitações adequadas",
  whether the old regulation is "contrariado" by the Statute, the State's budget) are Bool inputs.
* Art. 32 n.º 6 "após o prazo referido no número anterior": read as the end of the maximum provisional span
  (initial year plus three renewals, 4 years); the alternative (end of the current one-year period) is encoded too
  and `closure_readings_differ` gives a case where they part.

## Notes (not findings)
* Art. 6 n.º 3: the 180-day term for new regulation carries no consequence; the old regulation stays in force
  "até à aprovação" whatever the elapsed time (`old_regulation_survives_deadline`).
* Art. 13 n.º 2 c) makes proof of the sums "condição necessária para a renovação"; art. 15 n.º 3 c) only says
  "com vista à renovação". Encoded as written: a necessary condition only for simple contracts.
* Art. 47: a teacher hired on 31 October must be in the list due that same day, one hired on 1 November has 15 days
  (`hire_oct31_vs_nov1`); an intended cliff of the drafting, noted only.
* Art. 69 sets no decision period and no tacit effect for suspension, unlike arts. 28, 30 and 68.
* Arts. 30 n.º 1, 68 n.º 3 and 69 n.º 2 share the 28 February deadline; a timely art. 30 / 68 request is always
  decided or tacitly granted by 1 May (`timely_request_settled_by_may`), well before the school year.

## Findings
None.

## Left out
Art. 6 n.º 1 (preservation of previously recognised rights, no criteria), art. 13 n.º 1 / 15 n.º 1 and the
duties of 13 n.º 2 a), b), e)–g) and 15 n.º 3 a), b), e), f) (content fixed by contract or other legislation),
art. 28 n.º 1–2 (naming duty), art. 32 n.º 1–2 and 8 (content of the authorisation, cross-reference to
DL 396/2007), art. 40 n.º 4 and 7 (definitions / equivalence to teaching), art. 70 n.º 2 (list of documents).
-/

namespace Law.Acts.DL_152_2013.P007

open Law

/-! ### Shared helpers -/

/-- 28 February of calendar year `y`. -/
def feb28 (y : Nat) : Date := ⟨y, 2, 28⟩

/-- Filed on or before 28 February of the year in which the target school year starts. -/
def filedBy28Feb (filed : Date) (schoolYear : Nat) : Bool :=
  filed.toDays ≤ (feb28 schoolYear).toDays

/-- `act` happens no later than `n` calendar days after `start` (and not before it). -/
def withinDays (start act : Date) (n : Nat) : Bool :=
  start.toDays ≤ act.toDays && act.toDays ≤ start.toDays + n

/-- Tacit effect: no decision communicated within `n` days of filing. `comm` is the communication date, if any;
`today` is the date of evaluation. -/
def tacitAfter (n : Nat) (filed : Date) (comm : Option Date) (today : Date) : Bool :=
  match comm with
  | some c => filed.toDays + n < c.toDays
  | none => filed.toDays + n < today.toDays

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search). -/
def nextBusinessDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay hol u then u else nextBusinessDay hol u fuel

/-- The `n`-th working day after `t`. -/
def addBusinessDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay hol (addBusinessDays hol t n) 60

/-! ### [decreto] art. 6 — transitional rule -/

/-- Source: DL 152/2013 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The supports of art. 64 of the Statute apply to
pupils of schools with a contrato de associação; for other private schools only as progressively extended
according to the State's budget (`extendedByBudget`). -/
def socioeducationalSupportApplies (associationContract extendedByBudget : Bool) : Bool :=
  associationContract || extendedByBudget

/-- Source: DL 152/2013 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Old regulation stays in force until the new one
is approved, in all that the Statute does not contradict. -/
def oldRegulationApplies (newRegulationApproved contradictedByStatute : Bool) : Bool :=
  !newRegulationApproved && !contradictedByStatute

/-- Source: DL 152/2013 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The 180-day term for the new regulation. -/
def newRegulationOverdue (daysSinceEntry : Nat) (newRegulationApproved : Bool) : Bool :=
  !newRegulationApproved && 180 < daysSinceEntry

/-- Source: DL 152/2013 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Arts. 99.º–99.º-M of DL 553/80 (wording of
Lei 33/2012) apply until a new sanction regime is approved. -/
def oldSanctionRegimeApplies (newSanctionRegimeApproved : Bool) : Bool :=
  !newSanctionRegimeApproved

/-- The 180-day term has no effect on the survival of the old regulation. -/
theorem old_regulation_survives_deadline (d : Nat) (c : Bool) :
    newRegulationOverdue d false = true → oldRegulationApplies false c = !c := by
  intro _; cases c <;> rfl

/-! ### [anexo] arts. 13 and 15 — family-support contracts -/

/-- Source: DL 152/2013 [anexo] art. 13 n.º 2 d) (vigor 1900-01-01). Withdrawal of a supported pupil reported to the
Ministry within 10 working days. -/
def simpleContractWithdrawalReportOnTime (hol : Date → Bool) (withdrawal report : Date) : Bool :=
  withdrawal.toDays ≤ report.toDays &&
    report.toDays ≤ (addBusinessDays hol withdrawal 10).toDays

/-- Source: DL 152/2013 [anexo] art. 13 n.º 2 c) (vigor 1900-01-01). Proof of the sums granted, by a document signed
by the beneficiary's guardian, is a necessary condition for renewing a contrato simples (other conditions are
inputs). -/
def simpleContractRenewable (proofSignedByGuardian otherConditions : Bool) : Bool :=
  proofSignedByGuardian && otherConditions

/-- Source: DL 152/2013 [anexo] art. 15 n.º 3 d) (vigor 1900-01-01). Withdrawal of a supported child reported within
10 working days (contrato de desenvolvimento). -/
def developmentContractWithdrawalReportOnTime (hol : Date → Bool) (withdrawal report : Date) : Bool :=
  simpleContractWithdrawalReportOnTime hol withdrawal report

/-- Source: DL 152/2013 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Sums received from the Ministry must be handed to
the guardians "de imediato … logo após a sua receção": compliant only if handed over on the day of receipt. -/
def developmentContractTransferImmediate (received handed : Date) : Bool :=
  handed.toDays == received.toDays

/-- With no holidays, a withdrawal on Friday 2026-12-04 must be reported by Friday 2026-12-18. -/
theorem withdrawal_deadline_example :
    addBusinessDays (fun _ => false) ⟨2026, 12, 4⟩ 10 = ⟨2026, 12, 18⟩ := by decide +kernel

/-! ### [anexo] art. 28 — denomination -/

/-- Source: DL 152/2013 [anexo] art. 28 n.º 3 (vigor 1900-01-01). A change of name needs a ministerial despacho
within 20 days of the regular filing; otherwise it is tacitly granted. -/
def nameChangeTacitlyGranted (filed : Date) (despacho : Option Date) (today : Date) : Bool :=
  tacitAfter 20 filed despacho today

/-! ### [anexo] art. 30 — operating authorisation -/

/-- Source: DL 152/2013 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Request for the next school year filed by 28 February. -/
def operatingRequestTimely (filed : Date) (schoolYear : Nat) : Bool := filedBy28Feb filed schoolYear

/-- Source: DL 152/2013 [anexo] art. 30 n.º 2 (vigor 1900-01-01). No decision communicated within 60 days: tacit
grant (the applicant must then notify the start of operation). -/
def operatingTacitlyGranted (filed : Date) (comm : Option Date) (today : Date) : Bool :=
  tacitAfter 60 filed comm today

/-- Source: DL 152/2013 [anexo] art. 30 n.º 3 (vigor 1900-01-01). Refusal is lawful only on the ground of inadequate
material or pedagogical conditions (including the requirements of art. 27). -/
def operatingRefusalLawful (inadequateConditions : Bool) : Bool := inadequateConditions

/-! ### [anexo] art. 32 — kinds of authorisation -/

inductive AuthKind | provisional | definitive
  deriving DecidableEq, Repr

/-- Source: DL 152/2013 [anexo] art. 32 n.º 3, 4 e 7 (vigor 2021-07-01). Definitive when all requirements are met;
provisional when technical / pedagogical deficiencies must be corrected; otherwise no authorisation. -/
def authKind (requirementsMet deficienciesCorrectable : Bool) : Option AuthKind :=
  if requirementsMet then some .definitive
  else if deficienciesCorrectable then some .provisional
  else none

/-- Source: DL 152/2013 [anexo] art. 32 n.º 5 (vigor 2021-07-01). A provisional authorisation lasts one year and may
be renewed three times: renewal number `k` (1-based) is allowed iff `k ≤ 3`. -/
def provisionalRenewalAllowed (k : Nat) : Bool := k ≤ 3

/-- Source: DL 152/2013 [anexo] art. 32 n.º 5 (vigor 2021-07-01). Years covered after `renewals` renewals. -/
def provisionalYears (renewals : Nat) : Nat := 1 + renewals

/-- Source: DL 152/2013 [anexo] art. 32 n.º 6 (vigor 2021-07-01). Main reading: after the maximum provisional span
(4 years) with deficiencies not cured, the service proposes closure. -/
def closureProposed (yearsProvisional : Nat) (deficienciesCured : Bool) : Bool :=
  !deficienciesCured && provisionalYears 3 ≤ yearsProvisional

/-- Source: DL 152/2013 [anexo] art. 32 n.º 6 (vigor 2021-07-01). Alternative reading: closure may be proposed at the
end of any one-year provisional period with deficiencies not cured. -/
def closureProposedAlt (yearsProvisional : Nat) (deficienciesCured : Bool) : Bool :=
  !deficienciesCured && 1 ≤ yearsProvisional

/-- A provisional authorisation can never cover more than 4 years. -/
theorem provisional_at_most_four_years (r : Nat) :
    provisionalRenewalAllowed r = true → provisionalYears r ≤ 4 := by
  simp [provisionalRenewalAllowed, provisionalYears]; omega

/-- The two readings of n.º 6 part after the first year. -/
theorem closure_readings_differ :
    closureProposed 1 false = false ∧ closureProposedAlt 1 false = true := by decide

/-! ### [anexo] art. 35 — transfer of the authorisation -/

/-- Source: DL 152/2013 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Transfer inter vivos: the material, pedagogical and
human requirements are shown and the transferee meets the legal requirements (art. 27). -/
def transferInterVivosAllowed (requirementsShown transfereeQualifies : Bool) : Bool :=
  requirementsShown && transfereeQualifies

/-- Source: DL 152/2013 [anexo] art. 35 n.º 2 e 3 (vigor 1900-01-01). Transfer by death: the heir or legatee meets
the requirements or offers someone who does, and requests the authorisation in its name within 90 days of death. -/
def transferByDeathAllowed (heirQualifies offersQualifiedPerson : Bool) (death request : Date) : Bool :=
  (heirQualifies || offersQualifiedPerson) && withinDays death request 90

/-! ### [anexo] art. 40 — pedagogical direction -/

inductive DirectionForm | singular | collegial
  deriving DecidableEq, Repr

/-- Source: DL 152/2013 [anexo] art. 40 n.º 1–3 (vigor 1900-01-01). A pedagogical direction must exist; it may be
singular or collegial, and must be collegial when the school also runs sections, polos or delegations. -/
def directionFormLawful (hasSections : Bool) : Option DirectionForm → Bool
  | none => false
  | some .collegial => true
  | some .singular => !hasSections

/-- Source: DL 152/2013 [anexo] art. 40 n.º 5 (vigor 1900-01-01). The post may not be held in another school too. -/
def directorPostCompatible (sameRoleInOtherSchool : Bool) : Bool := !sameRoleInOtherSchool

/-- Source: DL 152/2013 [anexo] art. 40 n.º 6 (vigor 1900-01-01). Higher-education academic qualification and either
adequate professional qualification or at least three years of teaching experience. -/
def directorQualified (higherEducation adequateProfessional : Bool) (yearsTeaching : Nat) : Bool :=
  higherEducation && (adequateProfessional || 3 ≤ yearsTeaching)

/-- A school with sections can never lawfully have a singular direction. -/
theorem sections_force_collegial :
    directionFormLawful true (some .singular) = false := rfl

/-! ### [anexo] art. 47 — teacher list -/

/-- Source: DL 152/2013 [anexo] art. 47 n.º 1 (vigor 1900-01-01). The annual teacher list is submitted between
15 September and 31 October. -/
def annualListOnTime (submitted : Date) : Bool :=
  (Date.mk submitted.y 9 15).toDays ≤ submitted.toDays &&
    submitted.toDays ≤ (Date.mk submitted.y 10 31).toDays

/-- Source: DL 152/2013 [anexo] art. 47 n.º 1 e 2 (vigor 1900-01-01). Last day to report a teacher: hired after
31 October, 15 days after the contract; otherwise in that year's list, due 31 October. -/
def teacherReportDeadline (hired : Date) : Date :=
  if (Date.mk hired.y 10 31).toDays < hired.toDays then hired.addDays 15
  else ⟨hired.y, 10, 31⟩

/-- Hiring on 31 October leaves 0 days, on 1 November 15 days. -/
theorem hire_oct31_vs_nov1 :
    teacherReportDeadline ⟨2026, 10, 31⟩ = ⟨2026, 10, 31⟩ ∧
    teacherReportDeadline ⟨2026, 11, 1⟩ = ⟨2026, 11, 16⟩ := by decide

/-! ### [anexo] art. 49 — cumulated teaching load -/

/-- Source: DL 152/2013 [anexo] art. 49 (vigor 1900-01-01). Cumulated weekly teaching hours across private and
cooperative schools may not exceed 33. -/
def accumulationAllowed (hoursPerSchool : List Nat) : Bool := hoursPerSchool.foldr (· + ·) 0 ≤ 33

/-- Adding a school never makes a disallowed accumulation allowed. -/
theorem accumulation_monotone (h : Nat) (hs : List Nat) :
    accumulationAllowed (h :: hs) = true → accumulationAllowed hs = true := by
  simp [accumulationAllowed]; omega

/-! ### [anexo] arts. 68–70 — cessation, suspension, closure -/

/-- Source: DL 152/2013 [anexo] art. 68 n.º 3 e 4 (vigor 1900-01-01). Closure / change request filed by 28 February
for the next school year and stating measures protecting enrolled pupils. -/
def cessationRequestAdmissible (filed : Date) (schoolYear : Nat) (protectiveMeasuresStated : Bool) : Bool :=
  filedBy28Feb filed schoolYear && protectiveMeasuresStated

/-- Source: DL 152/2013 [anexo] art. 68 n.º 5 (vigor 1900-01-01). No decision within 60 days: the applicant may
presume the request granted. -/
def cessationPresumedGranted (filed : Date) (comm : Option Date) (today : Date) : Bool :=
  tacitAfter 60 filed comm today

/-- Source: DL 152/2013 [anexo] art. 69 (vigor 1900-01-01). Suspension only in duly justified cases, communicated by
28 February and approved by the service (which fixes start and end). -/
def suspensionLawful (justified approved : Bool) (communicated : Date) (schoolYear : Nat) : Bool :=
  justified && approved && filedBy28Feb communicated schoolYear

/-- Source: DL 152/2013 [anexo] art. 70 n.º 1 (vigor 1900-01-01). On closure, for whatever reason, the fundamental
documentation is delivered within 30 days to the school indicated by the Ministry. -/
def documentationDeliveredOnTime (closure delivery : Date) : Bool := withinDays closure delivery 30

/-- A request filed by 28 February (arts. 30 / 68) with no decision communicated by 1 May is tacitly granted. -/
theorem timely_request_settled_by_may (filed : Date) (y : Nat) (hy : 1 ≤ y) :
    filedBy28Feb filed y = true →
    operatingTacitlyGranted filed none ⟨y, 5, 1⟩ = true ∧
    cessationPresumedGranted filed none ⟨y, 5, 1⟩ = true := by
  simp [filedBy28Feb, operatingTacitlyGranted, cessationPresumedGranted, tacitAfter, feb28, Date.toDays]
  omega

end Law.Acts.DL_152_2013.P007
