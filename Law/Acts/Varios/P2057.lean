import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 2057: assorted portarias 2017-2020 (credit-recovery fund guarantee, CRI hospital teams, Startup Visa
# incubators, 2018 medicine price revision, PSP command course, transport fines reports, 2019 commemorative coins,
# PDR2020 cash payments, biomass power-plant premiums)

## Articles formalized
* Portaria 343-A/2017 art. 8 (5 consecutive days to send proof of amortisations / Price instalments; immediate
  communication of changed conditions).
* Portaria 330/2017 [anexo] arts. 12 (absence coverage: ≤ 2 weeks / unscheduled > 2 weeks, 90-day cap, overtime
  authorisation cases a)-c) and n.º 5 condition), 15 (exit with 60 days' notice, opinion, reallocation possible),
  16 (extinction grounds a)-e); 90 / 30 days' notice for c)-e); integration of all staff).
* Portaria 344/2017 arts. 3 (candidature period ≥ 1 month, end of civil year, one-year certification), 6 (one-year
  validity, renewable after verification), 7 (≤ 10 business days decision, list on the next business day),
  10 (entry into force 30 days after publication on 2017-11-13).
* Portaria 359/2017 art. 3 (2018 revision cannot cut the maximum PVP by more than 10 %).
* Portaria 101/2018 arts. 3 n.º 9 (bar after two CCDP with withdrawal or grade below 9,500), 5 (medical certificate
  by the first day; dispensation eligibility), 7 (ECTS-weighted mean, rounded half-up to units and to hundredths).
* Portaria 37/2018 arts. 2 (mandatory content of the auto de notícia, ≥ 3-year archive), 4 (mandatory submission,
  justification of non-submission, voluntary-payment autos by day 10 of the following month).
* Portaria 16/2019 arts. 1 (two 2 € commemorative issues in 2019), 3 (1 040 000 € per issue, ≤ 10 000 BNC and
  ≤ 10 000 proof).
* Portaria 182/2019 art. 2 (cash payments: unit value < 250 €, total per candidature ≤ 3000 €).
* Portaria 410/2019 arts. 2 (market premium Vref − PMIBEL, Vref by installed power, forest premium (145 − Vref) × C,
  coefficient table, reference period, payment year, 145 €/MWh cap), 3 n.º 3 (ERSE LCOE by 31 October from 2020),
  5 (producer report by 31 January from 2021, independence of the author).

## Modelling choices and readings
* Money in cents, €/MWh in cents per MWh (82,50 €/MWh = 8250). Burned-area percentages in hundredths of a percent
  (3,0 % = 300). The coefficient C is in tenths (0,9 = 9).
* Portaria 330/2017 art. 12 n.º 1 «durante os períodos de férias e durante qualquer ausência ..., desde que esta
  seja igual ou inferior a duas semanas»: the two-week qualifier is read as applying to the other absences only.
  The 90-day cap of n.º 3 is counted from the start of the absence.
* Portaria 344/2017 art. 3 n.º 2 «não inferior a um mês»: same day-of-month one month later (end-of-month clamp
  not needed for the check, which compares keys). "Válida por um ano": valid on days strictly before the same
  calendar day one year later.
* Business days: Monday-Friday that are not holidays (parameter). Portaria 344/2017 art. 7 «10 dias úteis» is
  counted from the end of the candidature period (the text gives no trigger; this is the natural one).
* Portaria 101/2018: unit grades are in thousandths (the 9,500 of art. 3 n.º 9 has three decimals). Art. 7
  rounds from the exact weighted mean, never from a rounded intermediate.
* Portaria 410/2019 art. 2: prices are signed (`Int`) since PMIBEL may exceed Vref (negative premium).

## Findings
None.

## Notes (not findings)
* Portaria 410/2019 art. 2 n.º 5 (145 €/MWh cap) can never bind: PMIBEL + Pmercado = Vref and PDIF =
  (145 − Vref) × C with C ≤ 1, so the sum is ≤ 145 by construction (`cap_never_binds`). Redundant safeguard.
* Portaria 410/2019 art. 2 n.º 2: C is antitone in the burned area (`coeff_antitone`), so a larger burned area never
  raises the forest premium; the table has jumps (1 → 0,9 at 3,0 %, 0,1 → 0 at 21,0 %).
* Portaria 101/2018 art. 3 n.º 9 «valoração inferior a 9,500» does not say whether the classification is the one of
  art. 7 n.º 1 (integer) or n.º 2 (hundredths). On an exact mean in [9,495; 9,5[ the two differ: 9 (below the bar)
  vs 9,50 (not below) (`rounding_readings_differ`). A drafting ambiguity on a narrow band; n.º 2 («no âmbito da
  PSP») suggests the hundredths scale.
* Portaria 330/2017 art. 12: a *scheduled* non-holiday absence longer than two weeks falls under neither n.º 1 nor
  n.º 2 (`long_scheduled_absence_no_regime`); n.º 4 a) still allows overtime for it. Gap in an internal regulation.
* Portaria 330/2017 art. 16 n.º 2: grounds a) and b) carry no notice requirement (`notice_only_for_c_to_e`).
* Portaria 344/2017 arts. 3 n.º 4 and 6 both state the one-year validity (consistent; art. 6 adds renewal).
* Portaria 344/2017 art. 10 has the signature date appended in the DB text (artefact).

## Left out
Portaria 330/2017 art. 16 n.º 1 grounds are `Bool` inputs (judgment); the content of the documents in
Portaria 343-A/2017 art. 8 a); Portaria 37/2018 art. 2 n.os 3, 4, 6 (format freedom, optional Multibanco reference,
printing); Portaria 410/2019 art. 5 n.os 2 d), e) definitions in other acts and n.º 5 (inspection powers).
-/

namespace Law.Acts.Varios.P2057

open Law
open Law.Prazos (dentroDeDiasUteis semFeriados)

/-! ## Calendar helpers -/

/-- A business day: Monday to Friday and not a holiday (holidays are a parameter). -/
def isBusinessDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- First business day strictly after `d` (searching at most 30 days ahead). -/
def nextBusinessDay (holiday : Date → Bool) (d : Date) : Date :=
  match (List.range 30).find? (fun k => isBusinessDay holiday (d.addDays (k + 1))) with
  | some k => d.addDays (k + 1)
  | none => d.addDays 1

/-- The same calendar day `k` years later (used for one-year validity). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- The same calendar day one month later. -/
def plusOneMonth (d : Date) : Date := if d.m = 12 then ⟨d.y + 1, 1, d.d⟩ else ⟨d.y, d.m + 1, d.d⟩

/-! ## Portaria 343-A/2017 art. 8 -/

/-- Source: Portaria 343-A/2017 [corpo] art. 8 a) (vigor 1900-01-01). Proof of amortisations, interest or Price
instalments is sent to the DGTF within five consecutive days of the fact. -/
def proofSentInTime (fact sent : Date) : Bool :=
  decide (fact ≤ sent) && decide (sent ≤ fact.addDays 5)

/-- Source: Portaria 343-A/2017 [corpo] art. 8 a) e b) (vigor 1900-01-01). The fund complies: every payment proof sent
within 5 days, stating the amounts that leave the guarantee, and any change of conditions communicated immediately
(`communicatedImmediately` is an input). -/
def fundCompliant (payments : List (Date × Date)) (amountsIndicated : Bool)
    (conditionsChanged communicatedImmediately : Bool) : Bool :=
  payments.all (fun p => proofSentInTime p.1 p.2) && amountsIndicated &&
    (!conditionsChanged || communicatedImmediately)

/-! ## Portaria 330/2017 [anexo] arts. 12, 15, 16 -/

inductive AbsenceKind
  | holidays | scheduled | unscheduled
  deriving DecidableEq, Repr

inductive Coverage
  /-- n.º 1: joint responsibility of the colleagues of the same professional group. -/
  | colleaguesSameGroup
  /-- n.º 2: remaining elements, notably through overtime. -/
  | remainingWithOvertime
  /-- n.º 3: after 90 days the board must substitute the element or redefine the goals. -/
  | substituteOrRedefine
  /-- No rule of art. 12 applies. -/
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 330/2017 [anexo] art. 12 n.º 1, 2 e 3 (vigor 1900-01-01). Coverage regime of an absence of
`days` days, on day `elapsed` of it. -/
def coverage (kind : AbsenceKind) (days elapsed : Nat) : Coverage :=
  if kind = .holidays ∨ days ≤ 14 then .colleaguesSameGroup
  else if kind = .unscheduled then (if elapsed ≤ 90 then .remainingWithOvertime else .substituteOrRedefine)
  else .none

/-- Gap: a scheduled non-holiday absence longer than two weeks has no regime in art. 12 n.os 1-3. -/
theorem long_scheduled_absence_no_regime (days elapsed : Nat) (h : 14 < days) :
    coverage .scheduled days elapsed = .none := by
  simp [coverage]; omega

inductive OvertimeCase
  /-- n.º 4 a): substitution for a justified absence. -/
  | substitution (justified : Bool) (absenceDays : Nat) (effortShare : Rate)
  /-- n.º 4 b): service determined by the board, outside the action plan. -/
  | boardService (outsidePlan : Bool)
  /-- n.º 4 c): external or internal emergency service within the action plan. -/
  | emergency (withinPlan : Bool)

/-- Source: Portaria 330/2017 [anexo] art. 12 n.º 4 e 5 (vigor 1900-01-01). The board may authorise the CRI's
overtime proposal only in cases a)-c) (a): justified absence over two weeks or over 15 % of the effort of the
elements able to substitute), and only if insufficiency of the normal resources is shown. -/
def overtimeAuthorisable (c : OvertimeCase) (insufficiencyShown : Bool) : Bool :=
  insufficiencyShown &&
    match c with
    | .substitution j d e => j && (decide (14 < d) || decide (15000 < e))
    | .boardService o => o
    | .emergency w => w

theorem overtime_needs_insufficiency (c : OvertimeCase) : overtimeAuthorisable c false = false := by
  simp [overtimeAuthorisable]

/-- Source: Portaria 330/2017 [anexo] art. 15 n.º 1 e 2 (vigor 1900-01-01). A team element may leave if the request
is filed (and communicated) at least 60 days before the planned exit, the director's reasoned opinion is sent, and
the professional can be reallocated without harm to the institution. -/
def exitAllowed (request plannedExit : Date) (communicated opinionSent reallocationPossible : Bool) : Bool :=
  decide (request.addDays 60 ≤ plannedExit) && communicated && opinionSent && reallocationPossible

inductive ExtinctionGround
  | noDirector | noMinimumStaff | profileIrrelevant | repeatedBreach | principlesViolated
  deriving DecidableEq, Repr

/-- Source: Portaria 330/2017 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Minimum notice (days) to the management
board: 90 for grounds c)-e), 30 in force majeure; none stated for a) and b). -/
def extinctionNotice (g : ExtinctionGround) (forceMajeure : Bool) : Option Nat :=
  match g with
  | .noDirector | .noMinimumStaff => none
  | _ => some (if forceMajeure then 30 else 90)

/-- Source: Portaria 330/2017 [anexo] art. 16 n.º 1, 2 e 3 (vigor 1900-01-01). Extinction is lawful when decided by
the board on a verified ground, with the notice of n.º 2 (and Ministry/ACSS/ARS informed) for c)-e), and with all
elements integrated in the institution's services. -/
def extinctionLawful (g : ExtinctionGround) (groundVerified forceMajeure informed : Bool)
    (notified extinction : Date) (allIntegrated : Bool) : Bool :=
  groundVerified && allIntegrated &&
    match extinctionNotice g forceMajeure with
    | none => true
    | some n => informed && decide (notified.addDays n ≤ extinction)

theorem notice_only_for_c_to_e (fm : Bool) :
    extinctionNotice .noDirector fm = none ∧ extinctionNotice .noMinimumStaff fm = none := ⟨rfl, rfl⟩

/-! ## Portaria 344/2017 arts. 3, 6, 7, 10 -/

/-- Source: Portaria 344/2017 [corpo] art. 3 n.º 2 e 4 (vigor 1900-01-01). The candidature period lasts at least one
month and takes place at the end of the civil year (`atYearEnd` is an input). -/
def candidaturePeriodOk (opens closes : Date) (atYearEnd : Bool) : Bool :=
  decide (plusOneMonth opens ≤ closes) && atYearEnd

/-- Source: Portaria 344/2017 [corpo] art. 6 (vigor 1900-01-01). Certification valid for one year from `granted`,
renewable for equal periods after IAPMEI verification; `renewals` counts verified renewals. Also art. 3 n.º 4. -/
def certificationValid (granted d : Date) (renewals : Nat) : Bool :=
  decide (granted ≤ d) && decide (d < plusYears granted (1 + renewals))

/-- Source: Portaria 344/2017 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Evaluation and decision within at most 10
business days (from the close of candidatures). -/
def decisionInTime (holiday : Date → Bool) (closes decision : Date) : Bool :=
  decide (closes ≤ decision) &&
    dentroDeDiasUteis (semFeriados holiday) closes 10 decision

/-- From Friday, 9 January 2026, the last day is Friday the 23rd, and Saturday is late. -/
example : [23, 24].map (fun d => decisionInTime (fun _ => false)
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: Portaria 344/2017 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The selected list is published online on the
first business day after the decision. -/
def listPublicationDay (holiday : Date → Bool) (decision : Date) : Date := nextBusinessDay holiday decision

/-- Source: Portaria 344/2017 [corpo] art. 10 (vigor 1900-01-01). Entry into force 30 days after publication
(DR of 2017-11-13). -/
def entryIntoForce344 : Date := (⟨2017, 11, 13⟩ : Date).addDays 30

example : entryIntoForce344 = ⟨2017, 12, 13⟩ := by decide

/-- A decision on a Friday with no holidays: list published on the Monday. -/
example : listPublicationDay (fun _ => false) ⟨2017, 12, 15⟩ = ⟨2017, 12, 18⟩ := by decide

/-! ## Portaria 359/2017 art. 3 -/

/-- Source: Portaria 359/2017 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). In the 2018 annual revision, the new
maximum PVP may not be more than 10 % below the one in force; other years are not limited by this article. -/
def revisionAllowed (year : Nat) (oldPVP newPVP : Cents) : Bool :=
  year != 2018 || decide (10 * (oldPVP - newPVP) ≤ oldPVP)

/-- In 2018 the allowed new price is never below 90 % of the old one. -/
theorem revision_floor (o n : Int) (h : revisionAllowed 2018 o n = true) : 9 * o ≤ 10 * n := by
  have h' : (10 : Int) * (o - n) ≤ o := by simpa [revisionAllowed] using h
  omega

/-! ## Portaria 101/2018 arts. 3, 5, 7 -/

/-- Outcome of a previous CCDP attended by the candidate. -/
inductive PastCourse
  | withdrew
  /-- Final classification in thousandths (9,500 = 9500). -/
  | classified (grade : Nat)

/-- Source: Portaria 101/2018 [decreto] art. 3 n.º 9 (vigor 1900-01-01). A previous course counts against the
candidate when they withdrew or were classified below 9,500. -/
def countsAgainst : PastCourse → Bool
  | .withdrew => true
  | .classified g => decide (g < 9500)

/-- Source: Portaria 101/2018 [decreto] art. 3 n.º 9 (vigor 1900-01-01). Not admitted after two such courses. -/
def barredFromCCDP (past : List PastCourse) : Bool := decide (2 ≤ (past.filter countsAgainst).length)

/-- Source: Portaria 101/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The medical certificate of fitness is
delivered at the latest on the first day of the course. -/
def certificateInTime (delivered firstDay : Date) : Bool := decide (delivered ≤ firstDay)

/-- Source: Portaria 101/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Dispensation from (part of) the physical
activity may be granted to those equiparados a DFA or with a JSS-recognised permanent partial incapacity from a work
accident. -/
def dispensationEligible (equiparadoDFA jssWorkAccidentIPP : Bool) : Bool := equiparadoDFA || jssWorkAccidentIPP

/-- A curricular unit: grade in thousandths (0..20000) and ECTS credits. -/
structure UnitGrade where
  grade : Nat
  ects : Nat

def weightedSum (us : List UnitGrade) : Nat := (us.map (fun u => u.grade * u.ects)).sum
def totalEcts (us : List UnitGrade) : Nat := (us.map (·.ects)).sum

/-- Source: Portaria 101/2018 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Final classification 0-20: ECTS-weighted
mean of the unit grades (TIF included), rounded to units with fractions ≥ 0,5 rounded up. Works on the exact mean. -/
def finalUnits (n d : Nat) : Nat := (n + 500 * d) / (1000 * d)

/-- Source: Portaria 101/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). For PSP use (ranking), the same mean
rounded to hundredths, fractions ≥ 0,005 up. Result in hundredths. -/
def finalHundredths (n d : Nat) : Nat := (n + 5 * d) / (10 * d)

def finalUnitsOf (us : List UnitGrade) : Nat := finalUnits (weightedSum us) (totalEcts us)
def finalHundredthsOf (us : List UnitGrade) : Nat := finalHundredths (weightedSum us) (totalEcts us)

/-- An exact mean of 9,495 (one unit, 1 ECTS): 9 on the integer scale, 9,50 on the hundredths scale, so the
9,500 bar of art. 3 n.º 9 depends on which classification is meant. -/
theorem rounding_readings_differ :
    finalUnitsOf [⟨9495, 1⟩] * 1000 < 9500 ∧ ¬ (finalHundredthsOf [⟨9495, 1⟩] * 10 < 9500) := by decide

/-! ## Portaria 37/2018 arts. 2, 4 -/

/-- Source: Portaria 37/2018 [decreto] art. 2 n.º 2 (vigor 2019-10-08). Mandatory elements of the auto de notícia
(the infringer's address is optional and therefore not listed). -/
structure AutoNoticia where
  infringerIdentified : Bool
  infractionCharacterised : Bool
  legalProvisionsAndFine : Bool
  operatorAndAgentIdentified : Bool
  voluntaryPaymentProcedure : Bool
  /-- The infringer's signature, or the reasons for its absence. -/
  signatureOrReason : Bool
  sequentialNumber : Bool

/-- Source: Portaria 37/2018 [decreto] art. 2 n.º 2 e 5 (vigor 2019-10-08). The auto contains every mandatory element
and carries a sequential number per operator. -/
def autoComplete (a : AutoNoticia) : Bool :=
  a.infringerIdentified && a.infractionCharacterised && a.legalProvisionsAndFine &&
    a.operatorAndAgentIdentified && a.voluntaryPaymentProcedure && a.signatureOrReason && a.sequentialNumber

/-- Source: Portaria 37/2018 [decreto] art. 2 n.º 7 e 8 (vigor 2019-10-08). Minimum archive period (years) of the
manual original and of the electronic auto. -/
def archiveYears : Nat := 3

/-- Source: Portaria 37/2018 [decreto] art. 2 n.º 7 e 8 (vigor 2019-10-08). Destruction of the archived auto is lawful
only from the third anniversary of the auto. -/
def mayDestroyArchive (drawn d : Date) : Bool := decide (plusYears drawn archiveYears ≤ d)

/-- Source: Portaria 37/2018 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Deadline: day 10 of the month following the
receipt of the voluntary payment. -/
def voluntaryPaymentSubmissionDeadline (received : Date) : Date :=
  if received.m = 12 then ⟨received.y + 1, 1, 10⟩ else ⟨received.y, received.m + 1, 10⟩

/-- Source: Portaria 37/2018 [decreto] art. 4 n.º 2, 4 e 5 (vigor 1900-01-01). An auto is in order with the
platform when submitted (paid autos by the deadline), or its non-submission is justified to IMT. -/
def submissionInOrder (paidOn : Option Date) (submitted : Option Date) (justified : Bool) : Bool :=
  match submitted with
  | none => justified
  | some s =>
    match paidOn with
    | none => true
    | some p => decide (s ≤ voluntaryPaymentSubmissionDeadline p)

example : voluntaryPaymentSubmissionDeadline ⟨2023, 12, 20⟩ = ⟨2024, 1, 10⟩ := by decide

/-! ## Portaria 16/2019 arts. 1, 3 -/

inductive Issue2019
  | madeira600 | magalhaes500
  deriving DecidableEq, Repr

/-- Source: Portaria 16/2019 [decreto] art. 1 (vigor 1900-01-01). INCM is authorised to mint the two 2 € commemorative
issues in 2019 (within the ECB-approved volume, an input). -/
def mintingAuthorised (year : Nat) (_ : Issue2019) (withinECBVolume : Bool) : Bool :=
  year == 2019 && withinECBVolume

/-- Source: Portaria 16/2019 [decreto] art. 1 (vigor 1900-01-01). Face value of each coin, cents. -/
def faceValue : Cents := 200

/-- Source: Portaria 16/2019 [decreto] art. 3 a) e b) (vigor 1900-01-01). Issue limit of each emission, cents. -/
def issueLimit : Issue2019 → Cents
  | .madeira600 => 104000000
  | .magalhaes500 => 104000000

/-- Source: Portaria 16/2019 [decreto] art. 3 a) e b) (vigor 1900-01-01). Quantities minted for one issue respect the
limits: total face value within the limit, at most 10 000 BNC and 10 000 proof. -/
def quantitiesOk (i : Issue2019) (normal bnc proof : Nat) : Bool :=
  decide (faceValue * ((normal + bnc + proof : Nat) : Int) ≤ issueLimit i) && decide (bnc ≤ 10000) &&
    decide (proof ≤ 10000)

/-- The limit equals 520 000 coins per issue, and the full special-finish allowance always fits within it. -/
theorem limits_consistent (i : Issue2019) :
    quantitiesOk i 500000 10000 10000 = true ∧ quantitiesOk i 500001 10000 10000 = false := by
  cases i <;> decide

/-! ## Portaria 182/2019 art. 2 -/

/-- Source: Portaria 182/2019 [corpo] art. 2 (vigor 2019-07-18). Cash payments allowed when cash is the most frequent
means for that kind of expense, each unit value is below 250 € and the cash total of the candidature does not
exceed 3000 €. `previousCash` is the cash already paid in the same candidature. -/
def cashPaymentAllowed (cashUsual : Bool) (unitValue amount previousCash : Cents) : Bool :=
  cashUsual && decide (unitValue < 25000) && decide (previousCash + amount ≤ 300000)

theorem cash_250_never (u : Bool) (a p : Cents) : cashPaymentAllowed u 25000 a p = false := by
  simp [cashPaymentAllowed]

/-! ## Portaria 410/2019 arts. 2, 3, 5 -/

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 1 (vigor 2026-03-18). Reference value Vref (cents/MWh) by installed
electrical power (kW): < 2 MW 82,50; ≥ 2 and < 5 MW 75; ≥ 5 MW 67,50 €/MWh. -/
def vref (powerKW : Nat) : Int :=
  if powerKW < 2000 then 8250 else if powerKW < 5000 then 7500 else 6750

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 1 (vigor 2026-03-18). Market premium, positive or negative:
Pmercado = Vref − PMIBEL (cents/MWh). -/
def marketPremium (powerKW : Nat) (pmibel : Int) : Int := vref powerKW - pmibel

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 2 (vigor 2026-03-18). Coefficient C in tenths, by accumulated burned
area (hundredths of a percent): [0;3] 1, ]3;6] 0,9, ]6;9] 0,7, ]9;12] 0,5, ]12;15] 0,3, ]15;21] 0,1, > 21 0. -/
def coeffC (burned : Nat) : Int :=
  if burned ≤ 300 then 10 else if burned ≤ 600 then 9 else if burned ≤ 900 then 7
  else if burned ≤ 1200 then 5 else if burned ≤ 1500 then 3 else if burned ≤ 2100 then 1 else 0

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 2 (vigor 2026-03-18). Forest premium PDIF = (145 − Vref) × C,
cents/MWh (exact: every value is a whole number of cents). -/
def forestPremium (powerKW burned : Nat) : Int := (14500 - vref powerKW) * coeffC burned / 10

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 4 (vigor 2026-03-18). Reference period for production year `n`
(`prodYearIndex` = 1 for the first production year): years n, n−1, n−2, shortened in the first two years. -/
def referenceYears (n prodYearIndex : Nat) : List Nat :=
  if prodYearIndex ≤ 1 then [n] else if prodYearIndex = 2 then [n, n - 1] else [n, n - 1, n - 2]

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 3 (vigor 2026-03-18). The forest premium for year n is due in year
n + 1, paid from April. -/
def forestPremiumPayableFrom (n : Nat) : Date := ⟨n + 1, 4, 1⟩

/-- Source: Portaria 410/2019 [decreto] art. 2 n.º 5 (vigor 2026-03-18). Total (PMIBEL + Pmercado + PDIF) capped at
145 €/MWh. -/
def totalRemuneration (powerKW burned : Nat) (pmibel : Int) : Int :=
  min 14500 (pmibel + marketPremium powerKW pmibel + forestPremium powerKW burned)

/-- The C coefficient never increases with the burned area. -/
theorem coeff_antitone (a b : Nat) (h : a ≤ b) : coeffC b ≤ coeffC a := by
  unfold coeffC
  repeat' split
  all_goals omega

/-- The 145 €/MWh cap of n.º 5 never binds: the uncapped sum is Vref + (145 − Vref) × C ≤ 145. -/
theorem cap_never_binds (p b : Nat) (pmibel : Int) :
    pmibel + marketPremium p pmibel + forestPremium p b ≤ 14500 := by
  have hc : coeffC b ≤ 10 ∧ 0 ≤ coeffC b := by
    unfold coeffC
    repeat' split
    all_goals omega
  unfold marketPremium forestPremium vref
  repeat' split
  all_goals omega

/-- Source: Portaria 410/2019 [decreto] art. 3 n.º 3 (vigor 2026-03-18). ERSE sends the LCOE of biomass plants by
31 October of each year, from 2020. -/
def lcoeInTime (year : Nat) (sent : Date) : Bool :=
  decide (2020 ≤ year) && decide (sent ≤ ⟨year, 10, 31⟩)

/-- Source: Portaria 410/2019 [decreto] art. 5 n.º 1 e 3 (vigor 2026-03-18). The producer's annual report for year n
(data of n−1) is filed with DGEG by 31 January of n (from 2021), drafted by an entity with no direct or indirect
domination relationship with the producer that never rendered it any service. -/
def producerReportOk (year : Nat) (filed : Date) (dominationRelation renderedService : Bool) : Bool :=
  decide (2021 ≤ year) && decide (filed ≤ ⟨year, 1, 31⟩) && !dominationRelation && !renderedService

end Law.Acts.Varios.P2057
