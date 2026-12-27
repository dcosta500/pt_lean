import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 22/2010/A (Azores): termite control, certification and repair support (batch 007)

## Articles formalized
* 2 (conceitos): agregado familiar membership, firm size classes (micro, pequena, PME, GE), grande intervenção de
  reabilitação (25 %), pessoa com deficiência (≥ 60 %), monthly household income (1/14 of annual), regional minimum
  remuneration (highest known RMMG value).
* 6: holder's duty to disinfest, 5-working-day cap for waste, ex officio intervention, 20-day executive title.
* 14: who may act as perito qualificado (60 ECTS), certification = recognition AND registration.
* 15: 5-day registration of certificates. 16: each perito audited at least once in every 5-year period.
* 20: validity of CIIT (5 years) and of absence certificates (180 days), cessation by new inspection.
* 21: building disinfestation period fixed by the câmara, capped at 180 days.
* 24: cumulative conditions for certifying disinfestation operators, 5-year validity, withdrawal.
* 27: authorised active substances; sulfuryl fluoride above phyto concentrations (≥ 10 m, ≥ 48 h).
* 29: packaging requirements and the seasonal 6-hour cap on uncovered infested wood.
* 30: 5-working-day deadline to send the waste form. 31: permitted final destinations, landfill licensing
  distances, 24-hour destruction, firefighter-notification waiver (1 Oct – 30 May).
* 33: access requirements, co-owners' pooled income, interest-subsidy ceilings by applicant type.
* 35: presumption of RMMG income and its rebuttals (at most one domestic member).
* 41, 44: 2-year inalienability; 30 % restitution on sale in the 5 years after it (usufructuary / art. 52 routes).
* 45, 48: beneficiary deadlines (6 / 12 months) and the sanction table; false declarations (+10 %).
* 49: final inspection trigger (completion notice or 12 months) and the two-member committee.
* 51: 30-day executive title for ex officio restoration costs.
* 52: exceptional 2-year access window for non-owner residents of more than 5 years.
* 54: transitional dates (arts. 22 and 31 from 2011-01-01; Portaria 32/2006 art. 1 until 2010-12-31).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Rate`). Except in arts. 45 a), b) and 52, working
  days, whole months and hours are counted by the
  caller and passed as `Nat` inputs. Matters of judgment (idoneidade of art. 34, "qualificações específicas",
  "justo impedimento", "local adequado") are `Bool` inputs.
* "Ano(s)" are added on the calendar (`addYears`); a 29 February start is not normalised.
* Art. 45 a) and b): the works start and end by the last day of the period, which passes from a
  Sunday or holiday to the next working day (DL 47344/1966 [anexo] arts. 279 c), e) and 296). The
  other reading: the last day does not move.
* Art. 52 n.º 1: «há mais de cinco anos» is read from date to date up to the application: from the
  day after the one on which the five years end.
* 2 q): monthly income = annual / 14, truncated (the statute does not round). Art. 35 presumed income is read as
  RMMG for each of the 14 monthly payments, consistent with q).
* 2 i), l): "volume de negócios anual ou balanço total anual não excede" is read as either criterion sufficing.
* 35 n.º 2: the rebuttals speak of "ausência de rendimentos"; they are applied to every presumed member. The single
  domestic rebuttal goes to the first member, in list order, who claims it.
* 52 n.º 1: the window runs from entry into force (art. 55: day after publication on 2010-06-30, i.e. 2010-07-01)
  for two years, read as applications before 2012-07-01. The window is spent at the DB snapshot
  (`art52_window_spent`), but art. 44 still refers to art. 52 applicants.

## Findings
* 2 g)/m) with 33 n.º 4: «Grande empresa» requires "mais de 250 pessoas" AND turnover > 50 M€ or balance > 43 M€,
  while PME requires "menos de 250 pessoas" AND turnover ≤ 50 M€ or balance ≤ 43 M€. A firm with exactly 250
  employees, or one with more than 250 employees and small finances, or one with fewer than 250 and large finances,
  is neither, so art. 33 n.º 4 gives it no interest-subsidy rate (`size_gap_iff`, `firm250_no_rate`).

## Notes (not findings)
* Art. 48 sanctions breaches of art. 45 a)–f) but not g) (waste handling); g) gets no sanction there
  (`obligation_g_unsanctioned`); waste offences may be dealt with by other provisions not read here.
* Art. 44 restitution reaches only usufructuary and art. 52 routes; owners who sell after the ónus owe nothing
  (`owner_never_restitutes`) — a design choice.
* The art. 29 n.º 3 window ends on 30 May and the art. 31 n.º 3 waiver on 30 May (31 May excluded in both).
* Art. 53 c) revokes Portaria 32/2006 entirely, art. 54 n.º 3 keeps its art. 1 until 2010-12-31; the end of that
  regime and the start of art. 31 are contiguous (`portaria_art31_contiguous`).
* Art. 6 n.º 6 gives 20 days, art. 51 n.º 3 gives 30 days before cost documents become executive titles
  (`art6_vs_art51`): different triggers, no conflict.

## Left out
* Triaged: 3 (organisational: Council resolution fixing infested areas and its contents).
-/

namespace Law.Acts.DLR_22_2010_A.P007

open Law

/-- Calendar year addition (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Day-of-year comparison key (month, day). -/
def md (t : Date) : Nat := t.m * 100 + t.d

/-! ## Art. 2 — definitions -/

/-- Kinship relations listed in the agregado definition. -/
inductive Relation where
  | spouseOrPartner | ascendant1 | descendant1 | stepOrAdopted | collateral2 | other
  deriving DecidableEq, Repr

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 a) (vigor 1900-01-01). A person belongs to the agregado familiar
iff related in one of the listed ways and living in comunhão de mesa e habitação. -/
def inAgregado (r : Relation) (sharesTableAndHome : Bool) : Bool :=
  r != .other && sharesTableAndHome

structure Firm where
  employees : Nat
  turnover : Cents
  balance : Cents

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 i) (vigor 1900-01-01). Microempresa: < 10 employees and turnover or
balance ≤ 2 M€. -/
def isMicro (f : Firm) : Bool :=
  f.employees < 10 && (decide (f.turnover ≤ 200000000) || decide (f.balance ≤ 200000000))

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 l) (vigor 1900-01-01). Pequena empresa: < 50 employees and turnover
or balance ≤ 10 M€. -/
def isSmall (f : Firm) : Bool :=
  f.employees < 50 && (decide (f.turnover ≤ 1000000000) || decide (f.balance ≤ 1000000000))

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 m) (vigor 1900-01-01). PME: < 250 employees and turnover ≤ 50 M€ or
balance ≤ 43 M€. -/
def isPME (f : Firm) : Bool :=
  f.employees < 250 && (decide (f.turnover ≤ 5000000000) || decide (f.balance ≤ 4300000000))

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 g) (vigor 1900-01-01). Grande empresa: > 250 employees and turnover
> 50 M€ or balance > 43 M€. -/
def isGE (f : Firm) : Bool :=
  f.employees > 250 && (decide (f.turnover > 5000000000) || decide (f.balance > 4300000000))

theorem micro_small_pme (f : Firm) :
    (isMicro f = true → isSmall f = true) ∧ (isSmall f = true → isPME f = true) := by
  constructor <;> intro h <;> simp only [isMicro, isSmall, isPME, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at * <;> obtain ⟨n, t, b⟩ := f <;> simp only [Cents] at * <;> omega

theorem pme_ge_disjoint (f : Firm) : ¬ (isPME f = true ∧ isGE f = true) := by
  obtain ⟨n, t, b⟩ := f
  simp only [isPME, isGE, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, Cents] at *
  omega

/-- Finding: exact description of the firms that are neither PME nor GE. -/
theorem size_gap_iff (f : Firm) :
    (isPME f = false ∧ isGE f = false) ↔
      (f.employees = 250 ∨
       (f.employees < 250 ∧ f.turnover > 5000000000 ∧ f.balance > 4300000000) ∨
       (f.employees > 250 ∧ f.turnover ≤ 5000000000 ∧ f.balance ≤ 4300000000)) := by
  obtain ⟨n, t, b⟩ := f
  simp only [isPME, isGE, Bool.and_eq_false_iff, Bool.or_eq_false_iff, decide_eq_false_iff_not, Cents]
  omega

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 h) (vigor 1900-01-01). Grande intervenção: cost > 25 % of the
building value (land excluded), or more than 25 % of the envelope renewed. -/
def isMajorRehab (cost buildingValue : Cents) (envelopeRenewed : Rate) : Bool :=
  decide (cost * 100000 > buildingValue * 25000) || decide (envelopeRenewed > 25000)

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 k) (vigor 1900-01-01). Pessoa com deficiência: proven permanent
incapacity ≥ 60 %. -/
def isDisabled (incapacity : Rate) (proven : Bool) : Bool := proven && decide (incapacity ≥ 60000)

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 p) q) (vigor 1900-01-01). Monthly gross household income = 1/14 of
the gross income of the previous calendar year (truncated). -/
def monthlyGross (annualPrevYear : Cents) : Cents := annualPrevYear / 14

/-- Source: DLR 22/2010/A [decreto] art. 2 n.º 1 t) (vigor 1900-01-01). Regional minimum remuneration: the highest
RMMG value for the year known at the date of the application. -/
def regionalMinimum (knownValues : List Cents) : Cents := knownValues.foldl max 0

/-! ## Art. 6 — duty to disinfest -/

/-- Source: DLR 22/2010/A [decreto] art. 6 n.º 4 (vigor 1900-01-01). Waste must be disinfested or destroyed within
at most 5 working days. -/
def wasteMaxWorkingDays : Nat := 5

/-- Source: DLR 22/2010/A [decreto] art. 6 n.º 2 n.º 5 (vigor 1900-01-01). The municipality or the environment /
forestry / agriculture services may intervene, at the holder's expense, when infested waste was not disinfested or
destroyed within the n.º 4 period. -/
def authorityMayIntervene (isWaste done : Bool) (workingDaysElapsed : Nat) : Bool :=
  isWaste && !done && decide (workingDaysElapsed > wasteMaxWorkingDays)

/-- Source: DLR 22/2010/A [decreto] art. 6 n.º 6 (vigor 1900-01-01). Expense documents become an executive title
when not paid within 20 days of notification. -/
def executiveTitle6 (paid : Bool) (daysSinceNotification : Nat) : Bool :=
  !paid && decide (daysSinceNotification > 20)

/-! ## Arts. 14–16 — peritos qualificados -/

inductive Background where
  | euQualified
  | architectOrEngineer (specificQualification : Bool)
  | degree (ects : Nat) (specificQualification : Bool)

/-- Source: DLR 22/2010/A [decreto] art. 14 n.º 1 (vigor 1900-01-01). Who may exercise the function of perito
qualificado (degree route: ≥ 60 ECTS in the listed areas plus specific qualification). -/
def mayBePerito : Background → Bool
  | .euQualified => true
  | .architectOrEngineer q => q
  | .degree ects q => decide (ects ≥ 60) && q

/-- Source: DLR 22/2010/A [decreto] art. 14 n.º 4 (vigor 1900-01-01). A perito is certified when both recognised by
the regional qualification department and registered with the SCIT managing entity. -/
def peritoCertified (b : Background) (recognised registered : Bool) : Bool :=
  mayBePerito b && recognised && registered

/-- Source: DLR 22/2010/A [decreto] art. 15 n.º 2 a) c) (vigor 1900-01-01). Certificates must be registered with
the SCIT managing entity within 5 days. -/
def registrationLate (daysSinceIssue : Nat) : Bool := decide (daysSinceIssue > 5)

/-- Source: DLR 22/2010/A [decreto] art. 16 n.º 4 (vigor 1900-01-01). Each perito's activity must be audited at least
once in each five-year period starting at `periodStart`. -/
def auditPeriodCompliant (auditYears : List Nat) (periodStart : Nat) : Bool :=
  auditYears.any fun y => decide (periodStart ≤ y ∧ y < periodStart + 5)

/-! ## Arts. 20, 21, 24 — validity and building owners' duties -/

inductive CertKind where
  | ciit | absence
  deriving DecidableEq

/-- Source: DLR 22/2010/A [decreto] art. 20 n.º 1 n.º 3 (vigor 1900-01-01). End of validity: CIIT 5 years, absence
certificate 180 days. -/
def validUntil : CertKind → Date → Date
  | .ciit, t => addYears t 5
  | .absence, t => Date.addDays t 180

/-- Source: DLR 22/2010/A [decreto] art. 20 n.º 2 (vigor 1900-01-01). A certificate is valid until its term or until
a new inspection or audit (which must issue a new certificate). -/
def certValid (k : CertKind) (issue today : Date) (newInspection : Option Date) : Bool :=
  decide (today < validUntil k issue) &&
    match newInspection with
    | none => true
    | some n => decide (today < n)

/-- Source: DLR 22/2010/A [decreto] art. 21 n.º 2 (vigor 1900-01-01). The disinfestation period fixed by the câmara
for an infested building cannot exceed 180 days after it finds the technical conditions met. -/
def buildingDeadline (conditionsMet : Date) (fixedDays : Nat) : Date :=
  Date.addDays conditionsMet (min fixedDays 180)

theorem building_deadline_capped (c : Date) (k : Nat) :
    buildingDeadline c k = Date.addDays c (min k 180) ∧ min k 180 ≤ 180 := ⟨rfl, Nat.min_le_right _ _⟩

structure OperatorConditions where
  technicalDirectorIsPerito : Bool
  approvedTechnologies : Bool
  technicalAndFinancialCapacity : Bool
  acceptsAudits : Bool

/-- Source: DLR 22/2010/A [decreto] art. 24 n.º 1 n.º 2 (vigor 1900-01-01). Only certified operators may disinfest;
certification needs all four conditions cumulatively. -/
def operatorCertifiable (c : OperatorConditions) : Bool :=
  c.technicalDirectorIsPerito && c.approvedTechnologies && c.technicalAndFinancialCapacity && c.acceptsAudits

/-- Source: DLR 22/2010/A [decreto] art. 24 n.º 4 (vigor 1900-01-01). Certification lasts 5 years (renewable by
audit) and may be withdrawn as soon as any n.º 2 condition fails. -/
def operatorCertValid (issue today : Date) (withdrawn : Bool) : Bool :=
  decide (today < addYears issue 5) && !withdrawn

/-- Source: DLR 22/2010/A [decreto] art. 24 n.º 4 (vigor 1900-01-01). The managing entity may withdraw certification
when a condition is no longer met. -/
def mayWithdraw (current : OperatorConditions) : Bool := !operatorCertifiable current

/-! ## Art. 27 — substances -/

/-- Source: DLR 22/2010/A [decreto] art. 27 n.º 1 n.º 2 (vigor 1900-01-01). An active substance is usable if listed
under DL 121/2002; sulfuryl fluoride above phyto concentrations may be authorised only with ≥ 10 m safety distance
and ≥ 48 h ventilation. -/
def substanceAuthorisable (listedDL121 isSulfurylAboveRecommended : Bool)
    (safetyDistanceM ventilationH : Nat) : Bool :=
  listedDL121 &&
    (!isSulfurylAboveRecommended || (decide (safetyDistanceM ≥ 10) && decide (ventilationH ≥ 48)))

/-! ## Arts. 29–31 — waste -/

structure Packaging where
  sortedAtSite : Bool
  notMixed : Bool
  systemBeforeWorks : Bool
  nonWoodContainers : Bool
  closedOrCovered : Bool
  shortestTime : Bool

/-- Source: DLR 22/2010/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Packaging of infested waste must meet all
requirements a) to f). -/
def packagingCompliant (p : Packaging) : Bool :=
  p.sortedAtSite && p.notMixed && p.systemBeforeWorks && p.nonWoodContainers && p.closedOrCovered && p.shortestTime

inductive Species where
  | cBrevisOrKFlavicollis | reticulitermes | other
  deriving DecidableEq

/-- Source: DLR 22/2010/A [decreto] art. 29 n.º 2 n.º 3 (vigor 1900-01-01). Seasons in which infested wood may not be
left uncovered more than 6 hours: 15 May–31 Oct (C. brevis, K. flavicollis), 1 Mar–30 May (Reticulitermes). -/
def uncoveredRestricted (s : Species) (d : Date) : Bool :=
  match s with
  | .cBrevisOrKFlavicollis => decide (515 ≤ md d ∧ md d ≤ 1031)
  | .reticulitermes => decide (301 ≤ md d ∧ md d ≤ 530)
  | .other => false

/-- Source: DLR 22/2010/A [decreto] art. 29 n.º 2 n.º 3 (vigor 1900-01-01). Violation: uncovered more than 6 hours in
the restricted season. -/
def uncoveredViolation (s : Species) (d : Date) (hours : Nat) : Bool :=
  uncoveredRestricted s d && decide (hours > 6)

/-- Source: DLR 22/2010/A [decreto] art. 30 n.º 4 (vigor 1900-01-01). The validated waste form must be sent within 5
working days. -/
def wasteFormLate (workingDays : Nat) : Bool := decide (workingDays > 5)

inductive Destination where
  | landfill (licensedForTermites : Bool)
  | operator (licensed : Bool)
  | energyRecovery (licensed : Bool)
  | burn (distanceFromProductionM : Nat) (suitableSiteInInfestedArea : Bool)

/-- Source: DLR 22/2010/A [decreto] art. 31 n.º 1 (vigor 1900-01-01). The only permitted final destinations of infested
waste; burning within 500 m of production or at a suitable site in a declared infested area. -/
def destinationAllowed : Destination → Bool
  | .landfill l => l
  | .operator l => l
  | .energyRecovery l => l
  | .burn dist inArea => decide (dist ≤ 500) || inArea

/-- Source: DLR 22/2010/A [decreto] art. 31 n.º 2 (vigor 1900-01-01). Landfill licensing: > 500 m from housing,
> 300 m from vulnerable buildings, isolated, destruction within 24 h of entry. -/
def landfillLicensable (distHousingM distVulnerableM : Nat) (isolated : Bool) (destructionHours : Nat) : Bool :=
  decide (distHousingM > 500) && decide (distVulnerableM > 300) && isolated && decide (destructionHours ≤ 24)

/-- Source: DLR 22/2010/A [decreto] art. 31 n.º 3 (vigor 1900-01-01). Burning follows art. 35 of DLR 37/2008/A, but
notifying firefighters is not compulsory from 1 October to 30 May. -/
def firefighterNoticeWaived (d : Date) : Bool := decide (md d ≥ 1001 ∨ md d ≤ 530)

/-! ## Art. 33 — access and interest subsidy -/

inductive Role where
  | owner | coOwner | usufructuary
  deriving DecidableEq

structure Candidacy where
  role : Role
  propertySeized : Bool            -- arrestado, penhorado ou nomeado à penhora
  usufructLawfulAndLifelong : Bool
  idoneidade : Bool                -- art. 34 conditions (input)
  coOwnersConsentAndOnus : Bool    -- n.º 5
  ownerDeclaration : Bool          -- n.º 6

/-- Source: DLR 22/2010/A [decreto] art. 33 n.º 1 n.º 2 n.º 5 n.º 6 (vigor 1900-01-01). Eligibility: property not
seized, idoneidade; co-owners need the others' consent and acceptance of the ónus; usufructuaries need a lawful
lifelong usufruct and the owner's declaration. -/
def eligible33 (c : Candidacy) : Bool :=
  !c.propertySeized && c.idoneidade &&
    match c.role with
    | .owner => true
    | .coOwner => c.coOwnersConsentAndOnus
    | .usufructuary => c.usufructLawfulAndLifelong && c.ownerDeclaration

/-- Source: DLR 22/2010/A [decreto] art. 33 n.º 3 (vigor 1900-01-01). With several co-owners, the income considered is
that of all of them. -/
def coOwnersIncome (incomes : List Cents) : Cents := incomes.foldl (· + ·) 0

inductive LegalPersonKind where
  | nonProfit
  | firm (f : Firm)

/-- Source: DLR 22/2010/A [decreto] art. 33 n.º 4 (vigor 1900-01-01). Interest-subsidy ceiling when a co-owner or the
applicant is a legal person: non-profit 100 %, PME up to 80 %, GE up to 40 %; `none` = no rate given. -/
def interestSubsidyCeiling : LegalPersonKind → Option Rate
  | .nonProfit => some 100000
  | .firm f => if isPME f then some 80000 else if isGE f then some 40000 else none

/-- Finding: a firm with exactly 250 employees gets no rate under art. 33 n.º 4, whatever its finances. -/
theorem firm250_no_rate (t b : Cents) : interestSubsidyCeiling (.firm ⟨250, t, b⟩) = none := by
  simp [interestSubsidyCeiling, isPME, isGE]

/-! ## Art. 35 — income presumption -/

inductive Rebuttal where
  | student (fullTime : Bool) (age : Nat)
  | domestic
  | unemployed
  | none

structure Member where
  adult : Bool
  declaredMonthlyWork : Option Cents   -- `none` = no work income declared
  incapacitatedOrRetired : Bool
  provedIncome : Bool
  annualIncome : Cents                 -- income otherwise counted
  rebuttal : Rebuttal

/-- Source: DLR 22/2010/A [decreto] art. 35 n.º 1 (vigor 1900-01-01). Presumption triggered: an adult declaring no
work income or less than the regional minimum, or an incapacitated / retired person not proving income. -/
def presumptionTriggered (rmmg : Cents) (m : Member) : Bool :=
  (m.adult && match m.declaredMonthlyWork with
    | none => true
    | some x => decide (x < rmmg)) ||
  (m.incapacitatedOrRetired && !m.provedIncome)

/-- Source: DLR 22/2010/A [decreto] art. 35 n.º 1 n.º 2 (vigor 1900-01-01). Household annual income with the
presumption (RMMG × 14) and its rebuttals: full-time student ≤ 25, unemployed, and domestic activity for at most one
member (`domesticUsed`). -/
def householdIncome (rmmg : Cents) : Bool → List Member → Cents
  | _, [] => 0
  | used, m :: ms =>
    if presumptionTriggered rmmg m then
      match m.rebuttal with
      | .student ft age =>
        (if ft && decide (age ≤ 25) then m.annualIncome else 14 * rmmg) + householdIncome rmmg used ms
      | .unemployed => m.annualIncome + householdIncome rmmg used ms
      | .domestic =>
        if used then 14 * rmmg + householdIncome rmmg used ms
        else m.annualIncome + householdIncome rmmg true ms
      | .none => 14 * rmmg + householdIncome rmmg used ms
    else m.annualIncome + householdIncome rmmg used ms

/-- Two adults with no income both claiming domestic activity: only one rebuttal is accepted. -/
example :
    let m : Member := ⟨true, none, false, false, 0, .domestic⟩
    householdIncome 100000 false [m, m] = 14 * 100000 := by decide

/-! ## Arts. 41, 44 — inalienability and restitution -/

/-- Source: DLR 22/2010/A [decreto] art. 41 n.º 1 (vigor 1900-01-01). End of the 2-year inalienability burden,
counted from completion of the works. -/
def onusEnd (completion : Date) : Date := addYears completion 2

/-- Source: DLR 22/2010/A [decreto] art. 41 n.º 1 (vigor 1900-01-01). A supported building may not be sold during
the burden. -/
def saleBarred (completion sale : Date) : Bool := decide (sale < onusEnd completion)

inductive Route where
  | owner | usufructuary | art52
  deriving DecidableEq

/-- Source: DLR 22/2010/A [decreto] art. 44 (vigor 1900-01-01). Sale within 5 years after the burden ends obliges
restitution of 30 % of the support, only where the application came from a usufructuary (art. 33 n.º 1 b)) or under
art. 52. Result in 10⁻⁵ cent (`scaled`). -/
def restitution44 (r : Route) (completion sale : Date) (support : Cents) : Int :=
  if r != .owner && decide (onusEnd completion ≤ sale) && decide (sale < addYears (onusEnd completion) 5)
  then scaled support 30000 else 0

theorem owner_never_restitutes (c s : Date) (x : Cents) : restitution44 .owner c s x = 0 := by
  simp [restitution44]

/-! ## Arts. 45, 48 — obligations and sanctions -/

/-- Source: DLR 22/2010/A [decreto] art. 45 a) b) (vigor 1900-01-01). Works must start within 6 months of the
notification of approval and finish within 12 months of starting, unless prevented for reasons not imputable. -/
def worksDeadlineBreached (approvalNotified today : Date) (started finished : Option Date)
    (notImputable : Bool) : Bool × Bool :=
  let due (from_ : Date) (months : Nat) (done : Option Date) : Bool :=
    Law.Prazos.emFalta (Law.Prazos.passaFim (Law.Prazos.addMonths from_ months)) today done
  (!notImputable && due approvalNotified 6 started,
    !notImputable && started.any (fun s => due s 12 finished))

/-- Notified on 10 March 2025: on 10 September the works may still start, the next day not. -/
example : [10, 11].map (fun d =>
    (worksDeadlineBreached ⟨2025, 3, 10⟩ ⟨2025, 9, d⟩ none none false).1) = [false, true] := by
  decide +kernel

inductive Obligation where
  | a | b | c | d | e | f | g
  deriving DecidableEq

inductive Phase where
  | instruction        -- until notification of the decision
  | decided            -- between decision and payment
  | concretized        -- after (even partial) payment
  deriving DecidableEq

inductive Sanction where
  | none
  | prescription
  | cessation (refundPaid : Bool)
  | exclusion
  | extinction
  | refundPlus10
  deriving DecidableEq

/-- Source: DLR 22/2010/A [decreto] art. 48 n.º 2 (vigor 1900-01-01). False declarations: exclusion during
instruction, extinction of the right between decision and payment, refund + 10 % after payment. -/
def falseDeclarationSanction : Phase → Sanction
  | .instruction => .exclusion
  | .decided => .extinction
  | .concretized => .refundPlus10

/-- Source: DLR 22/2010/A [decreto] art. 48 n.º 2 c) (vigor 1900-01-01). Amount to reimburse after payment: support
plus 10 % (10⁻⁵ cent). -/
def falseDeclarationRefund (support : Cents) : Int := scaled support 110000

/-- Source: DLR 22/2010/A [decreto] art. 48 n.º 1 (vigor 1900-01-01). Sanction for breach of an art. 45 obligation,
unless just impediment or force majeure is recognised. -/
def sanction48 (o : Obligation) (p : Phase) (justImpediment : Bool) : Sanction :=
  if justImpediment then .none else
  match o with
  | .a => .prescription
  | .b | .c | .e => .cessation (p == .concretized)
  | .d => if p == .instruction then .exclusion else .cessation (p == .concretized)
  | .f => falseDeclarationSanction p
  | .g => .none

theorem obligation_g_unsanctioned (p : Phase) (j : Bool) : sanction48 .g p j = .none := by
  cases j <;> rfl

/-! ## Arts. 49, 51 -/

/-- Source: DLR 22/2010/A [decreto] art. 49 n.º 5 (vigor 1900-01-01). A final inspection is due when completion is
reported or, failing that, once 12 months have passed since works started. -/
def finalInspectionDue (completionReported : Bool) (monthsSinceStart : Nat) : Bool :=
  completionReported || decide (monthsSinceStart ≥ 12)

/-- Source: DLR 22/2010/A [decreto] art. 49 n.º 7 (vigor 1900-01-01). The inspection committee has one representative
of the regional housing department and one of the câmara municipal. -/
def inspectionCommitteeSize : Nat := 2

/-- Source: DLR 22/2010/A [decreto] art. 51 n.º 3 (vigor 1900-01-01). Restoration cost documents become an executive
title when unpaid within 30 days of notification. -/
def executiveTitle51 (paid : Bool) (daysSinceNotification : Nat) : Bool :=
  !paid && decide (daysSinceNotification > 30)

theorem art6_vs_art51 : executiveTitle6 false 25 = true ∧ executiveTitle51 false 25 = false := by decide

/-! ## Art. 52 — exceptional access -/

/-- Source: DLR 22/2010/A [decreto] art. 55 (vigor 1900-01-01). Entry into force: the day after publication
(2010-06-30). -/
def entryIntoForce : Date := Date.addDays ⟨2010, 6, 30⟩ 1

/-- Source: DLR 22/2010/A [decreto] art. 52 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). For two years from entry into force,
non-owners residing permanently for more than 5 years may apply, if they meet arts. 33 ff., attach the owner's
declaration and the junta de freguesia residence certificate. -/
def art52Eligible (application : Date) (nonOwner : Bool) (residesSince : Date)
    (meetsArt33Adapted ownerDeclaration juntaCertificate : Bool) : Bool :=
  decide (application < addYears entryIntoForce 2) && nonOwner &&
    decide (Law.Prazos.addMonths residesSince 60 < application) &&
    meetsArt33Adapted && ownerDeclaration && juntaCertificate

/-- Resident since 10 January 2006: more than five years from 11 January 2011 on. -/
example : [10, 11].map (fun d =>
    art52Eligible ⟨2011, 1, d⟩ true ⟨2006, 1, 10⟩ true true true) = [false, true] := by
  decide +kernel

theorem art52_window_spent (n : Bool) (y : Date) (a b c : Bool) :
    art52Eligible snapshot n y a b c = false := by
  have h : decide (snapshot < addYears entryIntoForce 2) = false := by decide +kernel
  simp [art52Eligible, h]

/-! ## Art. 54 — transitional -/

/-- Source: DLR 22/2010/A [decreto] art. 54 n.º 2 (vigor 1900-01-01). Arts. 22 and 31 apply from 2011-01-01. -/
def art22And31Start : Date := ⟨2011, 1, 1⟩

/-- Source: DLR 22/2010/A [decreto] art. 54 n.º 3 (vigor 1900-01-01). Art. 1 of Portaria 32/2006 stays in force until
2010-12-31. -/
def portariaArt1End : Date := ⟨2010, 12, 31⟩

/-- Source: DLR 22/2010/A [decreto] art. 54 n.º 1 (vigor 1900-01-01). Contracts concluded under the revoked acts keep
the old regime (true = old regime). -/
def oldRegimeApplies (contractDate : Date) : Bool := decide (contractDate < entryIntoForce)

theorem portaria_art31_contiguous : Date.addDays portariaArt1End 1 = art22And31Start := by decide +kernel

end Law.Acts.DLR_22_2010_A.P007
