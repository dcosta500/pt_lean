import Law.Common

/-!
# DL 231/2007 (rail transport and infrastructure): transitional rules (decreto arts. 5, 6, 8) and the
  republished regime in the anexo: definitions (art. 3), licensing (arts. 9, 10, 12, 13, 14, 17, 18),
  network statement and timetable calendar (arts. 32, 38, 39, 40, 42, 43), capacity management
  (arts. 45, 46, 47, 48), framework agreements (art. 49) and the investment-recovery tariff (art. 58)

## Articles formalized
* decreto 5 (first licensing: 30 days to apply, 60 days to decide), 6 (presumption for incumbent infrastructure
  managers, 12 months to adapt), 8 (portaria within 30 days).
* anexo 3 b), h), p), v), x), z) (the definitions with a decidable condition), 9 (idoneity: disqualifying cases
  and their look-back windows), 10 (financial capacity), 12 (insurance floor 10 000 000 €), 13 (90 working days,
  tacit refusal, 5-year maximum), 14 (accounts required, 30 working days to supplement), 17 (revocation grounds,
  suspension, temporary licence ≤ 6 months), 18 (5 working days to report), 32 (network statement 12 months
  ahead, 5 working days for extra information, price cap), 38, 39, 40, 42, 43 (timetable calendar), 45
  (retrocession), 46, 47 (capacity analysis and reinforcement plan, suspension of the scarcity component), 48
  (ad hoc requests, 5 working days), 49 (framework-agreement durations), 58 (investment-recovery tariff).

## Modelling choices and readings
* Every article carries `vigor 1900-01-01` in the DB (a DB placeholder date, except art. 49: 2010-03-29). The
  entry into force of the decree-law is not in the batch text and is a parameter (`entryIntoForce`).
* "N dias" without "úteis" are calendar days (`Date.addDays`); "dias úteis" skip Saturdays, Sundays and a
  caller-supplied holiday list (`addWorkingDays`). Months/years are calendar months with the day clamped to
  the end of the month; "N meses antes" subtracts calendar months the same way. A deadline is met when the act
  is done on or before the end date.
* Art. 9: a), d) have no time limit; the windows "nos N anos anteriores à apresentação do pedido" are read as
  the event date lying in `[application − N years, application]`. In b) the 2-year window is read as attaching
  to the averting measure (concordata etc.). f) "muito grave, ou ... reincidente de contra-ordenação grave" is a
  single qualifying `Bool` per conviction supplied by the caller.
* Facts left to judgment (realistic forecasts, gravity sufficient for revocation, feasibility of a request,
  "casos específicos", exceptional circumstances) are `Bool` inputs.
* The 30-day deadlines for portarias in anexo arts. 12 n.º 2 and 13 n.º 7 run, literally, from the entry into
  force of "o presente diploma" (the republished regime); they are encoded with the same parameter.

## Findings
None.

## Notes (not findings)
* Art. 49 n.º 7-10 (framework agreements): in this text an ordinary agreement may exceed five years
  with only the justification of n.º 8 and no upper limit, while the ones on specialised
  infrastructure are capped at 15 years, save «em circunstâncias excepcionais»
  (`ordinary_agreement_beyond_specialised_cap`). It was listed as a finding and is withdrawn,
  because the article is no longer in force: the anexo republishes DL 270/2003 (decreto art. 11),
  and DL 217/2015 art. 65 a) revoked «os artigos 5.º a 63.º, 67.º a 73.º e 76.º» of that act. The DB
  gives art. 49 of DL 270/2003 as revoked from 2015-10-08. The same rule revoked the other articles
  of the anexo in this batch, except part of art. 3.
* Art. 18 n.º 3 allows, "só em casos devidamente justificados", communication "dentro de um prazo mais curto ou
  apenas após a verificação do facto". Since n.º 2 already counts the 5 working days after the fact, a shorter
  term is never a relaxation (theorem `shorter_term_never_relaxes`) and the exception grants nothing; the
  drafting is defective but changes no rule.
* Art. 9 b)/c): a manager is cleared two years after an averted bankruptcy, the company only after five
  (`manager_cleared_before_company`); a deliberate asymmetry, not an inconsistency.
* The timetable calendar of arts. 32, 39, 38, 40, 42, 43 is coherent: checked for every timetable date in
  2027-2028 (`calendar_consistent_2027_2028`): directory ≤ international paths ≤ requests ≤ draft, and the
  30-day consultation after the draft ends before the approval deadline.

## Left out
Art. 3 definitions without a decidable condition; art. 14 n.º 1-2 list of documents (encoded only through the
accounts rule); art. 17 n.º 3, 5, 7-10 (procedure, communications); art. 18 n.º 4-6; art. 38 n.º 3-9; art. 39
n.º 2-10; art. 40 n.º 2-5; art. 42 n.º 2-3; art. 46 n.º 2-4; art. 47 n.º 2; art. 49 n.º 1-6, 11 a), 12;
art. 58 n.º 2. Art. 19 is triaged (amount only by portaria).
-/

open Law

namespace Law.Acts.DL_231_2007.P013

/-! ## Calendar helpers -/

/-- Add `n` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `n` calendar months, clamping the day to the last day of the target month. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)
def subYears (t : Date) (n : Nat) : Date := subMonths t (12 * n)

/-- Working day: Monday to Friday and not a holiday. -/
def isWorkingDay (hol : List Date) (t : Date) : Bool := t.weekday < 5 && !hol.contains t

/-- First working day strictly after `t` (fuel: a week plus the number of holidays suffices). -/
def nextWorkingDay (hol : List Date) (t : Date) : Date :=
  go (hol.length + 8) (t.addDays 1)
where
  go : Nat → Date → Date
  | 0, d => d
  | k + 1, d => if isWorkingDay hol d then d else go k (d.addDays 1)

/-- The date on which a period of `n` working days that starts on `t` ends. -/
def addWorkingDays (hol : List Date) : Date → Nat → Date
  | t, 0 => t
  | t, n + 1 => addWorkingDays hol (nextWorkingDay hol t) n

/-- `e` lies in the `n` years ending on `ref` (inclusive). -/
def withinYearsBefore (ref : Date) (n : Nat) (e : Date) : Bool :=
  decide (subYears ref n ≤ e) && decide (e ≤ ref)

/-! ## Decreto, art. 5, 6, 8: transitional rules -/

/-- Source: DL 231/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). First-licensing applications are due within 30 days of the decree-law's entry into force. -/
def firstLicensingApplicationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 231/2007 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The IMTT decides a first-licensing application within 60 days of receiving all necessary information. -/
def firstLicensingDecisionDeadline (allInfoReceived : Date) : Date := allInfoReceived.addDays 60

/-- Source: DL 231/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). A first-licensing application is timely when filed on or before the deadline. -/
def firstLicensingApplicationTimely (entryIntoForce filed : Date) : Bool :=
  decide (filed ≤ firstLicensingApplicationDeadline entryIntoForce)

/-- Source: DL 231/2007 [decreto] art. 6 n.º 1 (vigor 1900-01-01). An undertaking already managing rail infrastructure at entry into force is presumed to meet the art. 66.º-G requirements and obtains the safety authorisation (or part) on request. -/
def safetyAuthorisationOnRequest (managedInfraAtEntryIntoForce requested : Bool) : Bool :=
  managedInfraAtEntryIntoForce && requested

/-- Source: DL 231/2007 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Those undertakings have 12 months from the issue of the art. 66.º-I regulation to adapt. -/
def incumbentAdaptationDeadline (regulationIssued : Date) : Date := addMonths regulationIssued 12

/-- Source: DL 231/2007 [decreto] art. 8 (vigor 1900-01-01). The portaria of art. 66.º-J n.º 2 is due within 30 days of entry into force. -/
def portaria66JDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-! ## Anexo, art. 3: definitions with a decidable condition -/

/-- Source: DL 231/2007 [anexo] art. 3 b) (vigor 1900-01-01). International grouping: at least two railway undertakings established in different EU Member States, aiming at international services between Member States (states given as ids, one per member). -/
def isInternationalGrouping (memberStates : List Nat) (aimsInternationalServices : Bool) : Bool :=
  aimsInternationalServices &&
    memberStates.any (fun a => memberStates.any (fun b => a != b))

/-- Source: DL 231/2007 [anexo] art. 3 h) (vigor 1900-01-01). Railway undertaking: holds a licence, main activity is rail carriage of goods and/or passengers, and necessarily provides traction. -/
def isRailwayUndertaking (holdsLicence mainActivityRailCarriage providesTraction : Bool) : Bool :=
  holdsLicence && mainActivityRailCarriage && providesTraction

/-- Source: DL 231/2007 [anexo] art. 3 p) (vigor 1900-01-01). Rail transport operator: a railway undertaking holding a safety certificate. -/
def isRailOperator (railwayUndertaking holdsSafetyCertificate : Bool) : Bool :=
  railwayUndertaking && holdsSafetyCertificate

/-- Source: DL 231/2007 [anexo] art. 3 v) (vigor 1900-01-01). International rail freight: every wagon crosses at least one Member State border (the train may be split or joined). -/
def isInternationalFreight (wagonsCrossBorder : List Bool) : Bool :=
  !wagonsCrossBorder.isEmpty && wagonsCrossBorder.all id

/-- Source: DL 231/2007 [anexo] art. 3 x) (vigor 1900-01-01). International rail transport: the whole train crosses borders and runs partly in Portugal. -/
def isInternationalTransport (wholeTrainCrossesBorder partlyInPortugal : Bool) : Bool :=
  wholeTrainCrossesBorder && partlyInPortugal

/-- Loading unit of combined transport (art. 3 z)). -/
inductive LoadingUnit
  | truck | trailer | semiTrailer | swapBody
  | container (lengthFeet : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 231/2007 [anexo] art. 3 z) (vigor 1900-01-01). Combined transport: the unit (containers of at least 20 feet) uses two or more modes in succession, one of them rail. -/
def isCombinedTransport (u : LoadingUnit) (modes : Nat) (oneModeIsRail : Bool) : Bool :=
  let unitOk := match u with
    | .container l => decide (20 ≤ l)
    | _ => true
  unitOk && decide (2 ≤ modes) && oneModeIsRail

/-! ## Anexo, art. 9: idoneity -/

/-- Record of a manager (administrador, director, gerente) for art. 9 n.º 2. Dates are the relevant events. -/
structure PersonRecord where
  /-- a) declared bankrupt or responsible for bankruptcy, final judgment. -/
  bankruptOrResponsible : Bool
  /-- b) dates of measures averting the bankruptcy of companies where the person held such office. -/
  officeInAvertedBankruptcy : List Date
  /-- d) final conviction for one of the listed crimes. -/
  convictedListedCrime : Bool
  /-- e) dates of final convictions for serious rail administrative offences. -/
  seriousRailOffences : List Date
  /-- f) dates of final convictions for very serious (or repeated serious) labour offences. -/
  labourOffences : List Date
  /-- g) dates of final convictions for customs offences. -/
  customsOffences : List Date
  deriving Repr

/-- Record of the applicant company for art. 9 n.º 2. -/
structure CompanyRecord where
  /-- c) dates of measures averting the company's bankruptcy. -/
  avertedBankruptcy : List Date
  seriousRailOffences : List Date
  labourOffences : List Date
  customsOffences : List Date
  deriving Repr

/-- Source: DL 231/2007 [anexo] art. 9 n.º 2 a), b), d), e), f), g) (vigor 1900-01-01). A person is not idoneous if any disqualifying case holds at the application date; g) only when cross-border goods transport subject to customs law is intended. -/
def personDisqualified (app : Date) (crossBorderCustomsGoods : Bool) (p : PersonRecord) : Bool :=
  p.bankruptOrResponsible
  || p.officeInAvertedBankruptcy.any (withinYearsBefore app 2)
  || p.convictedListedCrime
  || p.seriousRailOffences.any (withinYearsBefore app 1)
  || p.labourOffences.any (withinYearsBefore app 2)
  || (crossBorderCustomsGoods && p.customsOffences.any (withinYearsBefore app 5))

/-- Source: DL 231/2007 [anexo] art. 9 n.º 2 c), e), f), g) (vigor 1900-01-01). A company is not idoneous if any disqualifying case holds at the application date. -/
def companyDisqualified (app : Date) (crossBorderCustomsGoods : Bool) (c : CompanyRecord) : Bool :=
  c.avertedBankruptcy.any (withinYearsBefore app 5)
  || c.seriousRailOffences.any (withinYearsBefore app 1)
  || c.labourOffences.any (withinYearsBefore app 2)
  || (crossBorderCustomsGoods && c.customsOffences.any (withinYearsBefore app 5))

/-- Source: DL 231/2007 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Idoneity must be met by the company and by every person responsible for its management. -/
def idoneous (app : Date) (crossBorderCustomsGoods : Bool) (c : CompanyRecord)
    (managers : List PersonRecord) : Bool :=
  !companyDisqualified app crossBorderCustomsGoods c &&
    managers.all (fun p => !personDisqualified app crossBorderCustomsGoods p)

theorem idoneity_fails_if_one_manager_fails (app : Date) (b : Bool) (c : CompanyRecord)
    (ms : List PersonRecord) (p : PersonRecord) (hp : p ∈ ms)
    (hd : personDisqualified app b p = true) : idoneous app b c ms = false := by
  unfold idoneous
  have : ms.all (fun p => !personDisqualified app b p) = false := by
    rw [List.all_eq_false]; exact ⟨p, hp, by simp [hd]⟩
  simp [this]

private def cleanPerson (avert : Date) : PersonRecord :=
  ⟨false, [avert], false, [], [], []⟩
private def avertedCompany (avert : Date) : CompanyRecord := ⟨[avert], [], [], []⟩

/-- An averting measure three years before the application disqualifies the company (5-year window, c))
but not a manager of it (2-year window, b)). -/
theorem manager_cleared_before_company :
    companyDisqualified ⟨2027, 6, 1⟩ false (avertedCompany ⟨2024, 6, 1⟩) = true ∧
    personDisqualified ⟨2027, 6, 1⟩ false (cleanPerson ⟨2024, 6, 1⟩) = false := by
  decide

/-! ## Anexo, art. 10: financial capacity -/

/-- Source: DL 231/2007 [anexo] art. 10 n.º 1, 2 (vigor 1900-01-01). Financial capacity: liquidity and solvency judged sufficient on realistic forecasts over at least one year (12 months), and never met while taxes or social charges are in arrears. -/
def financialCapacity (liquiditySolvencySufficient : Bool) (forecastHorizonMonths : Nat)
    (taxOrSocialArrears : Bool) : Bool :=
  !taxOrSocialArrears && liquiditySolvencySufficient && decide (12 ≤ forecastHorizonMonths)

theorem arrears_defeat_financial_capacity (s : Bool) (h : Nat) :
    financialCapacity s h true = false := by simp [financialCapacity]

/-! ## Anexo, art. 12: civil liability insurance -/

/-- Source: DL 231/2007 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Minimum insured capital: 10 000 000 € (in cents). -/
def minInsuredCapital : Cents := 1000000000

/-- Source: DL 231/2007 [anexo] art. 12 n.º 1-3 (vigor 1900-01-01). The policy draft is acceptable when it covers the activity's risks (passengers, infrastructure, luggage, cargo, mail, third parties), insures at least the minimum, and its geographic scope matches the activity. -/
def insuranceAcceptable (coversAllRisks : Bool) (capital : Cents) (geographicScopeAdequate : Bool) : Bool :=
  coversAllRisks && decide (minInsuredCapital ≤ capital) && geographicScopeAdequate

/-- Source: DL 231/2007 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The joint portaria on the other insurance conditions is due within 30 days of entry into force. -/
def insurancePortariaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-! ## Anexo, art. 13: licence application -/

/-- Source: DL 231/2007 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The IMTT decides within 90 working days from the application or, where applicable, from receipt of all necessary information or of the complementary documents requested. -/
def licenceDecisionDeadline (hol : List Date) (filed : Date) (completedOn : Option Date) : Date :=
  addWorkingDays hol (completedOn.getD filed) 90

/-- Outcome of a licence application at a given date. -/
inductive ApplicationStatus
  | pending | decided | tacitlyRefused
  deriving DecidableEq, Repr

/-- Source: DL 231/2007 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Absence of a decision within the period means tacit refusal. -/
def applicationStatus (hol : List Date) (filed : Date) (completedOn : Option Date)
    (decidedOn : Option Date) (today : Date) : ApplicationStatus :=
  let dl := licenceDecisionDeadline hol filed completedOn
  match decidedOn with
  | some d => if d ≤ dl then .decided else if today ≤ dl then .pending else .tacitlyRefused
  | none => if today ≤ dl then .pending else .tacitlyRefused

/-- Source: DL 231/2007 [anexo] art. 13 n.º 4, 6 (vigor 1900-01-01). A licence is issued for at most five years, renewable when the issuing requirements are still met. -/
def licenceTermLawful (issued expires : Date) : Bool := decide (expires ≤ addYears issued 5)

/-- Source: DL 231/2007 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Renewal depends on the same requirements as issue. -/
def renewalAllowed (requirementsStillMet : Bool) : Bool := requirementsStillMet

/-- Source: DL 231/2007 [anexo] art. 13 n.º 7 (vigor 1900-01-01). The portaria approving the licence model is due within 30 days of entry into force. -/
def licenceModelPortariaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

theorem no_decision_after_deadline_is_refusal (hol : List Date) (f : Date) (c : Option Date) (t : Date)
    (h : ¬ t ≤ licenceDecisionDeadline hol f c) :
    applicationStatus hol f c none t = .tacitlyRefused := by
  simp [applicationStatus, h]

/-! ## Anexo, art. 14: instruction of the application -/

/-- Source: DL 231/2007 [anexo] art. 14 n.º 2 a), 3 (vigor 1900-01-01). Number of approved annual reports and accounts required: the last three, or those approved when the company has been active for less time. -/
def requiredApprovedAccounts (completedFinancialYears : Nat) : Nat := min 3 completedFinancialYears

/-- Source: DL 231/2007 [anexo] art. 14 n.º 3, 4 (vigor 1900-01-01). Forecast accounts are required (and annual accounts must follow when available) when fewer than three years of approved accounts exist. -/
def forecastAccountsRequired (completedFinancialYears : Nat) : Bool := completedFinancialYears < 3

/-- Source: DL 231/2007 [anexo] art. 14 n.º 7 (vigor 1900-01-01). The period granted to remedy an incomplete application may not exceed 30 working days. -/
def remedyPeriodLawful (workingDaysGranted : Nat) : Bool := decide (workingDaysGranted ≤ 30)

/-- Source: DL 231/2007 [anexo] art. 14 n.º 5, 6 (vigor 1900-01-01). The cost of an independent report requested by the IMTT is borne by the applicant (amount charged to the applicant). -/
def independentReportCostToApplicant (requested : Bool) (cost : Cents) : Cents :=
  if requested then cost else 0

/-! ## Anexo, art. 17: revocation and suspension -/

/-- Grounds of art. 17 n.º 1 (as facts; `i` is derived from dates). -/
structure RevocationGrounds where
  falseDeclarations : Bool              -- a)
  requirementsLost : Bool               -- b) art. 8 n.º 1
  lostRequirementIsFinancial : Bool     -- for n.º 6
  insuranceModifiedUnauthorised : Bool  -- c)
  art8n2Breach : Bool                   -- d)
  technicalAdmissionBreach : Bool       -- e)
  maintenanceFailures : Bool            -- f) serious or repeated
  informationBreach : Bool              -- g)
  obstructedInspection : Bool           -- h)
  startDeadlineMissed : Bool            -- j)
  internationalRulesBreach : Bool       -- l)
  accountsNotSubmitted : Bool           -- m) art. 14 n.º 4
  art18Changes : Bool                   -- n)
  deriving Repr

/-- Source: DL 231/2007 [anexo] art. 17 n.º 1 i) (vigor 1900-01-01). Cessation of activity for more than six months. -/
def ceasedOverSixMonths (lastActivity today : Date) : Bool := decide (addMonths lastActivity 6 < today)

/-- Source: DL 231/2007 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Some ground for revocation exists. -/
def anyGround (g : RevocationGrounds) (ceased : Bool) : Bool :=
  g.falseDeclarations || g.requirementsLost || g.insuranceModifiedUnauthorised || g.art8n2Breach ||
  g.technicalAdmissionBreach || g.maintenanceFailures || g.informationBreach || g.obstructedInspection ||
  ceased || g.startDeadlineMissed || g.internationalRulesBreach || g.accountsNotSubmitted || g.art18Changes

inductive LicenceMeasure
  | none | suspend | revoke
  deriving DecidableEq, Repr

/-- Source: DL 231/2007 [anexo] art. 17 n.º 1, 2 (vigor 1900-01-01). With a ground, the licence may be revoked; when the IMTT judges the ground not grave enough for revocation, it may suspend instead. Without a ground, no measure. -/
def maxMeasure (g : RevocationGrounds) (ceased graveEnough : Bool) : LicenceMeasure :=
  if anyGround g ceased then (if graveEnough then .revoke else .suspend) else .none

/-- Source: DL 231/2007 [anexo] art. 17 n.º 6 (vigor 1900-01-01). After suspension or revocation for supervening lack of financial capacity, a temporary licence of at most six months may be issued if safety is guaranteed. -/
def temporaryLicenceAllowed (g : RevocationGrounds) (measure : LicenceMeasure)
    (safetyGuaranteed : Bool) (issued expires : Date) : Bool :=
  measure != .none && g.requirementsLost && g.lostRequirementIsFinancial && safetyGuaranteed &&
    decide (expires ≤ addMonths issued 6)

theorem no_ground_no_measure (g : RevocationGrounds) (c b : Bool) (h : anyGround g c = false) :
    maxMeasure g c b = .none := by simp [maxMeasure, h]

theorem temporary_licence_needs_financial_ground (g : RevocationGrounds) (m : LicenceMeasure) (s : Bool)
    (i e : Date) (h : g.lostRequirementIsFinancial = false) :
    temporaryLicenceAllowed g m s i e = false := by
  simp [temporaryLicenceAllowed, h]

/-! ## Anexo, art. 18: duty to inform -/

/-- Source: DL 231/2007 [anexo] art. 18 n.º 1, 2 (vigor 1900-01-01). A change that may affect idoneity, financial or technical capacity (insolvency or recovery proceedings, merger, acquisition, transfer) must be reported within five working days of the fact. -/
def changeReportDeadline (hol : List Date) (fact : Date) : Date := addWorkingDays hol fact 5

/-- Art. 18 n.º 2 compliance, with a term of `k` working days (n.º 3 contemplates "um prazo mais curto"). -/
def reportedOnTime (hol : List Date) (fact reported : Date) (k : Nat) : Bool :=
  decide (fact ≤ reported) && decide (reported ≤ addWorkingDays hol fact k)

/-- Art. 18 n.º 3 under the reading of n.º 2 as "at most 5 working days after the fact": any report that
meets a shorter term also meets the 5-day term, so "um prazo mais curto" relaxes nothing (checked on a
sample week). -/
theorem shorter_term_never_relaxes :
    ∀ k < 5, ∀ r : Fin 20,
      reportedOnTime [] ⟨2027, 3, 1⟩ (Date.addDays ⟨2027, 3, 1⟩ r.val) k = true →
      reportedOnTime [] ⟨2027, 3, 1⟩ (Date.addDays ⟨2027, 3, 1⟩ r.val) 5 = true := by
  decide +kernel

/-! ## Anexo, arts. 32, 38-43: network statement and timetable calendar -/

/-- Source: DL 231/2007 [anexo] art. 32 n.º 1, 2 (vigor 1900-01-01). The network statement is issued, and its notice published in the DR 2.ª série, at least 12 months before the timetable enters into force. -/
def networkStatementDeadline (timetable : Date) : Date := subMonths timetable 12

/-- Source: DL 231/2007 [anexo] art. 32 n.º 4 (vigor 1900-01-01). The price charged to interested parties for the network statement may not exceed its publication cost. -/
def networkStatementPriceLawful (price publicationCost : Cents) : Bool := decide (price ≤ publicationCost)

/-- Source: DL 231/2007 [anexo] art. 32 n.º 5, 6 (vigor 1900-01-01). For a reasoned and feasible request for extra information, the manager must supply it within five working days (no deadline if not feasible). -/
def extraInformationDeadline (hol : List Date) (feasible : Bool) (requested : Date) : Option Date :=
  if feasible then some (addWorkingDays hol requested 5) else none

/-- Source: DL 231/2007 [anexo] art. 38 n.º 1, 2 (vigor 1900-01-01). Train-path requests are due at least eight months before the working timetable; a party to a framework agreement files under that agreement (no statutory deadline). -/
def pathRequestDeadline (timetable : Date) (frameworkAgreementParty : Bool) : Option Date :=
  if frameworkAgreementParty then none else some (subMonths timetable 8)

/-- Source: DL 231/2007 [anexo] art. 39 n.º 1 (vigor 1900-01-01). International train paths are established at the latest 11 months before the working timetable (and before the art. 42 consultation). -/
def internationalPathsDeadline (timetable : Date) : Date := subMonths timetable 11

/-- Source: DL 231/2007 [anexo] art. 40 n.º 1 (vigor 1900-01-01). The draft working timetable is prepared at least five months before it enters into force. -/
def draftTimetableDeadline (timetable : Date) : Date := subMonths timetable 5

/-- Source: DL 231/2007 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Interested parties comment in writing within 30 calendar days of the draft's disclosure. -/
def consultationEnd (draftDisclosed : Date) : Date := draftDisclosed.addDays 30

/-- Source: DL 231/2007 [anexo] art. 43 n.º 1 (vigor 1900-01-01). The working timetable is approved and communicated at least three months before it enters into force. -/
def approvalDeadline (timetable : Date) : Date := subMonths timetable 3

/-- Source: DL 231/2007 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Any refusal, even partial, of a path request must be reasoned. -/
def refusalLawful (refusedInWholeOrPart reasoned : Bool) : Bool := !refusedInWholeOrPart || reasoned

/-- The calendar is coherent for timetable date `t`. -/
def calendarConsistent (t : Date) : Bool :=
  decide (networkStatementDeadline t ≤ internationalPathsDeadline t) &&
  decide (internationalPathsDeadline t ≤ subMonths t 8) &&
  decide (subMonths t 8 ≤ draftTimetableDeadline t) &&
  decide (consultationEnd (draftTimetableDeadline t) ≤ approvalDeadline t)

theorem calendar_consistent_2027_2028 :
    ∀ i : Fin 731, calendarConsistent (Date.addDays ⟨2027, 1, 1⟩ i.val) = true := by
  decide +kernel

/-! ## Anexo, arts. 45-48: capacity management -/

/-- Source: DL 231/2007 [anexo] art. 45 (vigor 1900-01-01). The manager may claw back a path used below the threshold quota (milli-percent) of the network statement over at least one month, unless caused by non-economic reasons beyond the operator's control. -/
def retrocessionAllowed (periodStart periodEnd : Date) (usage threshold : Rate)
    (nonEconomicBeyondControl : Bool) : Bool :=
  decide (addMonths periodStart 1 ≤ periodEnd) && decide (usage < threshold) && !nonEconomicBeyondControl

/-- Source: DL 231/2007 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Capacity analysis due within six months of the congestion declaration, unless a capacity-enhancement plan is already being applied. -/
def capacityAnalysisDeadline (declaredCongested : Date) (planAlreadyApplied : Bool) : Option Date :=
  if planAlreadyApplied then none else some (addMonths declaredCongested 6)

/-- Source: DL 231/2007 [anexo] art. 47 n.º 1 (vigor 1900-01-01). The capacity-enhancement plan is submitted within six months of the conclusion of the analysis. -/
def enhancementPlanDeadline (analysisConcluded : Date) : Date := addMonths analysisConcluded 6

/-- Source: DL 231/2007 [anexo] art. 47 n.º 3, 4 (vigor 1900-01-01). The tariff component of art. 54 n.º 2 a) is suspended when no plan is presented or it is not executed, unless the IMTT approves continued charging because the plan is impossible for reasons beyond the manager's control or the options are not economically or financially viable. -/
def congestionComponentApplies (planPresented planExecuted imttApproved beyondControl notViable : Bool) : Bool :=
  (planPresented && planExecuted) || (imttApproved && (beyondControl || notViable))

theorem congestion_component_needs_plan_or_approval (p e b n : Bool) (h : (p && e) = false) :
    congestionComponentApplies p e false b n = false := by
  simp [congestionComponentApplies, h]

/-- Source: DL 231/2007 [anexo] art. 48 n.º 1, 2 (vigor 1900-01-01). Ad hoc path requests (outside the art. 38 deadline) are decided within five working days. -/
def adHocDecisionDeadline (hol : List Date) (requested : Date) : Date := addWorkingDays hol requested 5

/-! ## Anexo, art. 49: framework agreements -/

/-- Facts on a framework agreement relevant to its duration. -/
structure FrameworkFacts where
  /-- n.º 7: manager accepts a different term in a specific case. -/
  specificCaseAccepted : Bool
  /-- n.º 8: commercial contracts, investments or specific risks. -/
  longerJustified : Bool
  /-- n.º 9: specialised infrastructure with substantial long-term investment, duly reasoned. -/
  specialisedInfraLongInvestment : Bool
  /-- n.º 10: exceptional circumstances. -/
  exceptional : Bool
  deriving Repr

/-- Source: DL 231/2007 [anexo] art. 49 n.º 1 (vigor 2010-03-29). A framework agreement requires the IMTT's prior approval (after hearing the competition authority). -/
def frameworkAgreementApproved (imttPriorApproval competitionAuthorityHeard : Bool) : Bool :=
  imttPriorApproval && competitionAuthorityHeard

/-- Source: DL 231/2007 [anexo] art. 49 n.º 7-10 (vigor 2010-03-29). Lawful duration in years: five in principle; another term in specific cases; beyond five only with justification; for specialised infrastructure up to 15 years, beyond 15 only in exceptional circumstances. -/
def frameworkDurationLawful (years : Nat) (f : FrameworkFacts) : Bool :=
  if f.specialisedInfraLongInvestment then
    decide (years ≤ 15) || f.exceptional
  else
    years == 5 || (f.specificCaseAccepted && (decide (years ≤ 5) || f.longerJustified))

/-- Not a finding, because DL 217/2015 art. 65 a) revoked this article. In this text, a 20-year
agreement on ordinary infrastructure is lawful with only the n.º 8 justification, while the same
term on specialised infrastructure needs exceptional circumstances. -/
theorem ordinary_agreement_beyond_specialised_cap :
    frameworkDurationLawful 20 ⟨true, true, false, false⟩ = true ∧
    frameworkDurationLawful 20 ⟨true, true, true, false⟩ = false := by
  decide

/-- In the text of art. 49, now revoked (see the notes in the header), ordinary agreements have no
upper bound at all. -/
theorem ordinary_agreement_unbounded (y : Nat) :
    frameworkDurationLawful y ⟨true, true, false, false⟩ = true := by
  simp [frameworkDurationLawful]

/-- Source: DL 231/2007 [anexo] art. 49 n.º 11 b) (vigor 2010-03-29). In long agreements (n.º 9-10) the manager may reduce reserved capacity used below the art. 45 threshold over at least one month. -/
def frameworkCapacityReductionAllowed (longAgreement : Bool) (periodStart periodEnd : Date)
    (usage threshold : Rate) : Bool :=
  longAgreement && decide (addMonths periodStart 1 ≤ periodEnd) && decide (usage < threshold)

/-! ## Anexo, art. 58: investment-recovery tariff -/

/-- Source: DL 231/2007 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Tariffs on a section may reflect investment costs (financial costs excluded) of projects borne by the manager, executed up to 15 years before the entry into force of Directive 2001/14/CE (a parameter) or under specific investment plans, if they increase efficiency or cost-effectiveness and could not otherwise have been carried out (cumulative). -/
def investmentRecoveryAllowed (directiveInForce executed : Date) (underSpecificPlan : Bool)
    (raisesEfficiency couldNotOtherwise : Bool) : Bool :=
  (withinYearsBefore directiveInForce 15 executed || underSpecificPlan) &&
    raisesEfficiency && couldNotOtherwise

end Law.Acts.DL_231_2007.P013
