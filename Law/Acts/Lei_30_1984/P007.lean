import Law.Common

/-!
# Lei 30/1984 (Lei-Quadro do Sistema de Informações da República Portuguesa), selected articles

## Articles formalized
* 5: police access to intelligence data (ministerial authorization, permitted purposes) and the crime of
  unlawful communication or use (prison up to 3 years, subsidiary to a graver penalty).
* 8: Conselho de Fiscalização: three members, election majority (two thirds of those present, not below the
  absolute majority of deputies in office), nominal / plurinominal list, four-year mandate, causes of definitive
  impediment (six months abroad), dismissal ground and the same majority for the AR decision.
* 10: oath within 10 days of the publication of the election result; resignation by written declaration.
* 11: irresponsibility for votes and opinions; arrest only with AR authorization unless crime punishable with more
  than 3 years and flagrante delicto; AR deliberation on suspension unless crime punishable with more than 3 years.
* 18: Conselho Superior de Informações: the majority for the two deputies (two readings), convocation by the PM.
* 28: duty of secrecy (who is bound, survival after the end of functions), prison up to 5 years, disciplinary
  dismissal only for the n.º 2 duty.
* 30: aggravation by one third of both limits; accessory penalty of dismissal or suspension up to 5 years.
* 32-A: State-secret classification: four-yearly review, 30-year maximum, prorogation, archive transfer, and the
  three special categories (private life, energy/defence infrastructure, structure of the system).
* 33-B: security procedures, surviving three years after cessation; duty to report new functions.
* 33-C: register of interests; non-compliance ends the employment relation.
* 33-D: private-sector impediment up to three years, 30-day despacho, effect of omission, options.
* 33-E: five-year ban and pecuniary sanction capped at the last five years of remuneration.

## Modelling choices and readings
* Penalties are in months (3 years = 36). Art. 30 n.º 1 does not say how a third is rounded; `aggravate` floors,
  which is exact whenever the limit is a multiple of 3 months (`aggravate_exact`).
* Judgment facts ("reconhecida idoneidade", "violação manifesta", "manifesta incompatibilidade", "motivos
  fundamentados", "ponderadas as circunstâncias") are `Bool` inputs.
* 8 n.º 2 / 7 and 18 n.º 2 g): art. 8 says "não inferior à maioria absoluta", art. 18 "desde que superior à maioria
  absoluta". If "maioria absoluta" is the number `inOffice/2 + 1`, art. 18 demands one more vote; if it is the
  property "more than half", both coincide. `art18Majority` carries both readings and `art18_readings_differ`
  gives the exact case. Wording difference only, recorded as a note, not a finding.
* 10 n.º 1: the counting rule for the 10 days is not stated; calendar days from publication (`Date.addDays`).
* 33-B n.º 2-3 and 33-D n.º 1: "três anos" after cessation is read as the same calendar day three years later.
* 33-D n.º 2-3: whether a despacho issued after the 30 days still binds is not said; n.º 3 only says the omission
  does not prevent leaving. `impedimentBinds` takes a flag `lateDespachoBinds`.
* 32-A n.º 5 excepts private-life matter from the lapse of n.º 4 (it stays classified after 30 years); n.º 6 and
  n.º 7 allow declassification only by express PM act, so no lapse either; n.º 7 also removes the four-yearly review
  (n.º 1). `reviewDue` and `lapsed` encode this. 30 is not a multiple of 4, so the last review before the 30-year
  limit falls in year 28 (`no_review_at_30`).
* 33-E: "poderá ascender ao montante" is read as a ceiling on the sanction, a parameter-dependent amount in cents.

## Notes (not findings)
* 33-C n.º 1 "devem declarar voluntariamente" pairs a duty with "voluntarily"; n.º 4 makes the declaration
  effectively compulsory. Drafting oddity.
* 33-C n.º 6 (regulation within 30 days of publication of the law) is a spent instruction to the Secretário-Geral.
* 33-C n.º 4 (cessation) and 33-E (ban and sanction) apply cumulatively to the same failure; nothing conflicts.

## Findings
None.

## Left out
Art. 22 (directors' posts and grades) is triaged as organisational. The competences in 18 n.º 1, 4-5 and the
hearing procedure in 8 n.º 3 carry no decidable condition.
-/

namespace Law.Acts.Lei_30_1984.P007

open Law

/-! ## Article 5 -/

/-- Purposes for which police may use intelligence data. -/
inductive Purpose where
  | democraticLegality   -- tutela da legalidade democrática
  | crimePrevention      -- prevenção e repressão da criminalidade
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 30/1984 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Police access needs a despacho of the competent
member of Government, and use only for the two permitted purposes. -/
def policeUseLawful (authorized : Bool) (p : Purpose) : Bool :=
  authorized && (p == .democraticLegality || p == .crimePrevention)

/-- Source: Lei 30/1984 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Maximum prison in months for communicating or
using data in breach of n.º 1: 36, unless a graver penalty applies (then that one); disciplinary measure apart. -/
def art5MaxPrisonMonths (graverPenaltyMonths : Option Nat) : Nat :=
  match graverPenaltyMonths with
  | some g => if g > 36 then g else 36
  | none => 36

theorem art5_unauthorized_never_lawful (p : Purpose) : policeUseLawful false p = false := by
  cases p <;> rfl

/-! ## Article 8 -/

/-- Source: Lei 30/1984 [corpo] art. 8 n.º 2 (vigor 2014-09-12). Election (and, by n.º 7, dismissal) majority:
two thirds of deputies present, not below the absolute majority of deputies in office. -/
def qualifiedMajority (votes present inOffice : Nat) : Bool :=
  decide (3 * votes ≥ 2 * present) && decide (votes ≥ inOffice / 2 + 1)

/-- Source: Lei 30/1984 [corpo] art. 8 n.º 2 (vigor 2014-09-12). Three members; eligibility on idoneity and full
civil and political rights (judgment inputs). -/
def councilSize : Nat := 3

def eligible (idoneous fullRights profileGuarantees : Bool) : Bool :=
  idoneous && fullRights && profileGuarantees

inductive ListKind where
  | nominal
  | plurinominal
  deriving DecidableEq, Repr

/-- Source: Lei 30/1984 [corpo] art. 8 n.º 4 (vigor 2014-09-12). Nominal list for one vacancy, plurinominal for
more; the election is valid for four years. -/
def listKind (vacancies : Nat) : ListKind :=
  if vacancies ≤ 1 then .nominal else .plurinominal

def mandateYears : Nat := 4

/-- Source: Lei 30/1984 [corpo] art. 8 n.º 5 (vigor 2014-09-12). Definitive impediment: death, regular functions
abroad for six months or more, or functions incompatible with the office. -/
def definitiveImpediment (dead : Bool) (regularAbroadMonths : Nat) (incompatible : Bool) : Bool :=
  dead || decide (regularAbroadMonths ≥ 6) || incompatible

/-- Source: Lei 30/1984 [corpo] art. 8 n.º 6-7 (vigor 2014-09-12). Dismissal: manifest breach of independence,
impartiality or discretion, after committee opinion and hearing, voted by the art. 8 n.º 2 majority. -/
def dismissed (manifestBreach opinionAfterHearing : Bool) (votes present inOffice : Nat) : Bool :=
  manifestBreach && opinionAfterHearing && qualifiedMajority votes present inOffice

/-- With every deputy present, two thirds already exceeds the absolute majority. -/
theorem full_house_two_thirds_suffices (votes n : Nat) (h : n ≥ 1) (h3 : 3 * votes ≥ 2 * n) :
    qualifiedMajority votes n n = true := by
  simp [qualifiedMajority]; omega

/-- With a thin house the absolute-majority floor bites: 230 in office, 150 present, 100 votes is two thirds of
those present but fails. -/
theorem thin_house_floor : qualifiedMajority 100 150 230 = false := by decide

/-! ## Article 10 -/

/-- Source: Lei 30/1984 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Last day to take office: 10 days after the
publication of the election result in the 1.ª série. -/
def oathDeadline (publication : Date) : Date := publication.addDays 10

def oathTimely (publication oath : Date) : Bool := decide (oath ≤ oathDeadline publication)

/-- Source: Lei 30/1984 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Resignation by written declaration to the
President of the AR. -/
def resignationValid (written addressedToPAR : Bool) : Bool := written && addressedToPAR

/-! ## Article 11 -/

/-- Source: Lei 30/1984 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Detention or preventive arrest of a member needs
AR authorization unless the crime is punishable with more than 3 years and in flagrante delicto. -/
def arrestNeedsAuthorization (maxPenaltyMonths : Nat) (flagrante : Bool) : Bool :=
  !(decide (maxPenaltyMonths > 36) && flagrante)

/-- Source: Lei 30/1984 [corpo] art. 11 n.º 3 (vigor 1900-01-01). After indictment, the AR deliberates on
suspension unless the crime is punishable with more than 3 years (then no deliberation is required). -/
def suspensionDeliberationRequired (maxPenaltyMonths : Nat) : Bool :=
  !(decide (maxPenaltyMonths > 36))

/-- Source: Lei 30/1984 [corpo] art. 11 n.º 1 (vigor 1900-01-01). No civil, criminal or disciplinary liability for
votes or opinions in office. -/
def liableForOpinion (inOfficeFunctions : Bool) : Bool := !inOfficeFunctions

/-- Exactly 3 years is not "superior a 3 anos": arrest still needs authorization even in flagrante delicto. -/
theorem three_years_still_protected : arrestNeedsAuthorization 36 true = true := by decide

/-! ## Article 18 -/

/-- Source: Lei 30/1984 [corpo] art. 18 n.º 2 g) (vigor 2004-11-11). Majority for the two deputies: two thirds of
those present, "superior à maioria absoluta" of deputies in office. `strict = true` reads absolute majority as the
number `inOffice/2+1` and requires more; `false` reads it as "more than half". -/
def art18Majority (strict : Bool) (votes present inOffice : Nat) : Bool :=
  decide (3 * votes ≥ 2 * present) &&
    (if strict then decide (votes > inOffice / 2 + 1) else decide (votes ≥ inOffice / 2 + 1))

/-- Source: Lei 30/1984 [corpo] art. 18 n.º 2 g), n.º 4 (vigor 2004-11-11). Two deputies; the council meets on
convocation by the Prime Minister. -/
def deputiesOnCouncil : Nat := 2

def meetingRegular (convokedByPM : Bool) : Bool := convokedByPM

/-- The readings differ exactly when the votes equal `inOffice/2 + 1`; the loose reading equals art. 8. -/
theorem art18_readings_differ (votes present inOffice : Nat) :
    art18Majority false votes present inOffice = qualifiedMajority votes present inOffice ∧
    (art18Majority true votes present inOffice = true →
      art18Majority false votes present inOffice = true) ∧
    (art18Majority false votes present inOffice ≠ art18Majority true votes present inOffice →
      votes = inOffice / 2 + 1) := by
  simp only [art18Majority, qualifiedMajority]
  refine ⟨by simp, ?_, ?_⟩
  · intro h; simp at h ⊢; omega
  · intro h
    by_cases h1 : 3 * votes ≥ 2 * present <;> by_cases h2 : votes > inOffice / 2 + 1 <;>
      by_cases h3 : votes ≥ inOffice / 2 + 1 <;> simp_all <;> omega

/-- Concrete case: 230 in office, all present, 116 votes. -/
example : art18Majority false 154 230 230 = true ∧ art18Majority true 116 116 230 = false ∧
    art18Majority false 116 116 230 = true := by decide

/-! ## Article 28 -/

/-- Who is bound by secrecy. -/
structure SecrecyCase where
  learnedClassifiedInFunctions : Bool   -- n.º 1: anyone
  intelligenceStaff : Bool              -- n.º 2: (current or former) staff
  aboutActivityOrStructure : Bool       -- n.º 2: research, analysis, ..., structure and functioning
  stillInService : Bool
  deriving Repr

/-- Source: Lei 30/1984 [corpo] art. 28 n.º 1-3 (vigor 2014-09-12). Secrecy duty under n.º 1, and under n.º 2 for
staff, which survives the end of functions (n.º 3). -/
def boundN1 (c : SecrecyCase) : Bool := c.learnedClassifiedInFunctions

def boundN2 (c : SecrecyCase) : Bool := c.intelligenceStaff && c.aboutActivityOrStructure

/-- Source: Lei 30/1984 [corpo] art. 28 n.º 4-5 (vigor 2014-09-12). Prison up to 60 months unless a graver penalty
applies; disciplinary dismissal additionally only for breach of the n.º 2 duty. -/
def art28MaxPrisonMonths (graverPenaltyMonths : Option Nat) : Nat :=
  match graverPenaltyMonths with
  | some g => if g > 60 then g else 60
  | none => 60

def disciplinaryDismissalAvailable (c : SecrecyCase) (breached : Bool) : Bool :=
  breached && boundN2 c

theorem secrecy_survives_service (c : SecrecyCase) (h : boundN2 c = true) :
    boundN2 { c with stillInService := false } = true := h

/-- A breach of only the n.º 1 duty (non-staff) never carries the n.º 5 disciplinary dismissal. -/
theorem n1_only_no_dismissal (c : SecrecyCase) (h : c.intelligenceStaff = false) :
    disciplinaryDismissalAvailable c true = false := by
  simp [disciplinaryDismissalAvailable, boundN2, h]

theorem art28_harsher_than_art5 : art5MaxPrisonMonths none < art28MaxPrisonMonths none := by decide

/-! ## Article 30 -/

/-- Source: Lei 30/1984 [corpo] art. 30 n.º 1 (vigor 2014-09-12). Penal Code crimes against freedom, honour or
privacy committed in breach of duty or abuse of functions: both limits raised by one third (months, floored). -/
def aggravate (abuse : Bool) (minM maxM : Nat) : Nat × Nat :=
  if abuse then (minM + minM / 3, maxM + maxM / 3) else (minM, maxM)

/-- Source: Lei 30/1984 [corpo] art. 30 n.º 2 (vigor 2014-09-12). Accessory penalty for staff convicted of an
intentional crime: dismissal, or suspension of at most 60 months, at the court's discretion. -/
inductive Accessory where
  | dismissal
  | suspension (months : Nat)
  deriving DecidableEq, Repr

def accessoryAllowed (staff intentionalCrime courtWeighs : Bool) : Accessory → Bool
  | .dismissal => staff && intentionalCrime && courtWeighs
  | .suspension m => staff && intentionalCrime && courtWeighs && decide (m ≤ 60)

theorem aggravate_exact (a b : Nat) :
    aggravate true (3 * a) (3 * b) = (4 * a, 4 * b) := by
  simp [aggravate]; omega

/-- The aggravation preserves the order of the limits. -/
theorem aggravate_monotone (minM maxM : Nat) (h : minM ≤ maxM) :
    (aggravate true minM maxM).1 ≤ (aggravate true minM maxM).2 := by
  simp [aggravate]; omega

/-! ## Article 32-A -/

inductive SecretCategory where
  | general
  | privateLife        -- n.º 5
  | infrastructure     -- n.º 6: energy supply, security and defence infrastructure
  | structure          -- n.º 7: structure, functioning, procedures, identity of staff
  deriving DecidableEq, Repr

/-- Source: Lei 30/1984 [corpo] art. 32-A n.º 1, 7 (vigor 1900-01-01). The ope legis classification is reviewed
every four years, except the n.º 7 matters. -/
def reviewDue (c : SecretCategory) (yearsSince : Nat) : Bool :=
  c != .structure && decide (yearsSince > 0) && decide (yearsSince % 4 = 0)

/-- Source: Lei 30/1984 [corpo] art. 32-A n.º 4-7 (vigor 1900-01-01). Classification lapses after 30 years unless
prorogued by the PM on grounded reasons; never for private life (n.º 5), infrastructure (n.º 6) or structure
(n.º 7), which need an express PM act. -/
def lapsed (c : SecretCategory) (yearsSince : Nat) (prorogued : Bool) : Bool :=
  c == .general && decide (yearsSince ≥ 30) && !prorogued

/-- Source: Lei 30/1984 [corpo] art. 32-A n.º 3 (vigor 1900-01-01). Transfer to the public archive only after the
PM lifts the secret or the n.º 4 period runs out. -/
def transferableToPublicArchive (c : SecretCategory) (yearsSince : Nat) (prorogued liftedByPM : Bool) : Bool :=
  liftedByPM || lapsed c yearsSince prorogued

theorem no_review_at_30 (c : SecretCategory) : reviewDue c 30 = false := by
  cases c <;> decide

theorem only_general_lapses (c : SecretCategory) (y : Nat) (p : Bool) (h : lapsed c y p = true) :
    c = .general := by
  cases c <;> simp_all [lapsed]

/-! ## Article 33-B -/

/-- Source: Lei 30/1984 [corpo] art. 33-B n.º 1-3 (vigor 2014-09-12). Subjection to security procedures and the
duty to report new functions last until three years after cessation (same calendar day). -/
def threeYearsAfter (c : Date) : Date := { c with y := c.y + 3 }

def subjectToSecurityProcedures (inServiceOrRecruitment : Bool) (cessation : Option Date) (t : Date) : Bool :=
  inServiceOrRecruitment ||
    match cessation with
    | some c => decide (t ≤ threeYearsAfter c)
    | none => false

def mustReportNewFunctions (cessation : Date) (t : Date) : Bool :=
  decide (cessation ≤ t) && decide (t ≤ threeYearsAfter cessation)

example : subjectToSecurityProcedures false (some ⟨2020, 5, 1⟩) ⟨2023, 5, 1⟩ = true ∧
    subjectToSecurityProcedures false (some ⟨2020, 5, 1⟩) ⟨2023, 5, 2⟩ = false := by decide

/-! ## Article 33-C -/

/-- Source: Lei 30/1984 [corpo] art. 33-C n.º 1-4 (vigor 2014-09-12). Failing to declare at recruitment or to
update the register ends the employment relation. -/
def registerCompliant (declaredAtRecruitment updatedOnChange : Bool) : Bool :=
  declaredAtRecruitment && updatedOnChange

def employmentCeases (declaredAtRecruitment updatedOnChange : Bool) : Bool :=
  !registerCompliant declaredAtRecruitment updatedOnChange

/-! ## Article 33-D -/

/-- Source: Lei 30/1984 [corpo] art. 33-D n.º 1-3 (vigor 2014-09-12). A private-sector impediment binds if
declared by grounded despacho for manifest incompatibility, for at most 36 months, issued within 30 days of the
cessation request (a late despacho binds only under `lateDespachoBinds`). Omission does not bar leaving. -/
def impedimentBinds (manifestIncompatibility grounded : Bool) (months : Nat)
    (request : Date) (despacho : Option Date) (lateDespachoBinds : Bool) : Bool :=
  manifestIncompatibility && grounded && decide (months ≤ 36) &&
    match despacho with
    | some d => decide (d ≤ request.addDays 30) || lateDespachoBinds
    | none => false

def mayTakePrivateFunctions (manifestIncompatibility grounded : Bool) (months : Nat)
    (request : Date) (despacho : Option Date) (lateDespachoBinds : Bool) : Bool :=
  !impedimentBinds manifestIncompatibility grounded months request despacho lateDespachoBinds

/-- Source: Lei 30/1984 [corpo] art. 33-D n.º 4 (vigor 2014-09-12). Options once the impediment is declared. -/
inductive ImpedimentOption where
  | stayInSystem
  | returnToOrigin (hasOrigin : Bool)
  | leavePublicService   -- after the impediment, meanwhile in the SG-PCM staff map
  deriving DecidableEq, Repr

def optionAvailable : ImpedimentOption → Bool
  | .stayInSystem => true
  | .returnToOrigin h => h
  | .leavePublicService => true

theorem omission_does_not_bar (mi g : Bool) (m : Nat) (r : Date) (l : Bool) :
    mayTakePrivateFunctions mi g m r none l = true := by
  simp [mayTakePrivateFunctions, impedimentBinds]

/-! ## Article 33-E -/

/-- Source: Lei 30/1984 [corpo] art. 33-E (vigor 2014-09-12). Breach of art. 33-C or 33-D: ban from public
administration for 60 months and a pecuniary sanction up to the remuneration of the last five years. -/
def banMonths : Nat := 60

def sanctionWithinCeiling (sanction last5YearsRemuneration : Cents) : Bool :=
  decide (0 ≤ sanction) && decide (sanction ≤ last5YearsRemuneration)

def bannedAt (breachDecision t : Date) : Bool :=
  decide (breachDecision ≤ t) && decide (t < { breachDecision with y := breachDecision.y + 5 })

end Law.Acts.Lei_30_1984.P007
