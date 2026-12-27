import Law.Common
import Law.Prazos.Counting

/-!
# Lei 37/2006 (free movement and residence of Union citizens and their family members):
# arts. 2, 6, 7, 10-17, 20, 22-25, 27-30

## Articles formalized
* art. 2: who is a "familiar" (spouse, partner, descendants under 21 or dependent, dependent ascendants) and
  "recursos suficientes" as a comparison with a threshold given as a parameter.
* art. 6: residence up to three months (valid identity card or passport; passport for family members).
* art. 7: residence over three months (alíneas a)-d) of n.º 1, third-country family members in n.º 2, retention of
  worker status in n.º 3).
* art. 10: permanent residence after five consecutive years, the continuity rule (absences), its interruption by an
  executed removal, and the loss after more than two years of absence.
* art. 11: the derogations for workers who ceased activity (pension age, early retirement, permanent incapacity,
  frontier workers), with the waivers of n.ºs 4-6.
* art. 12: permanent residence of the worker's family (n.º 1) and on the worker's death (n.º 2).
* art. 13: permanent residence of third-country family members who kept the right under art. 8 n.º 3.
* arts. 14-17: registration certificate, residence card, permanent residence certificate and card (deadlines,
  validity, required documents, absences, the 30-month rule).
* art. 20: equal treatment and its derogations (solidarity benefits, study grants).
* arts. 22-25, 27, 28: the restriction regime (admissible grounds, the protection ladder against removal, public
  health, notification and the one-month leave period, lifting of an entry ban, removal as accessory penalty).
* art. 29: fees (allocation of the registration fee, the cap at the identity-card fee).
* art. 30: the coima frames, negligence halving and the allocation of the proceeds.

## Modelling choices and readings
* Dates are `Law.Date`; months and years are added with `Law.Prazos.addMonths` (CC art. 279 c)). "Exceed N months"
  for an absence from `start` to `stop` is `addMonths start N < stop`; "N years" is `12 * N` months.
* Periods in days (art. 14 n.º 1, art. 15 n.º 2, art. 16 n.º 2) are taken as continuous calendar days (`addDays`); the
  law does not say which counting rule applies.
* Judgments left to the authority or to other law ("motivos justificados/importantes", "a cargo", pension age, "razões
  graves/imperativas", "ameaça real, actual e suficientemente grave", "prazo razoável", "motivo de urgência",
  "supremo interesse da criança", the level of "recursos suficientes") are Boolean or numeric inputs.
* Art. 11 n.º 1 a), b) "durante mais de três anos" and "mais de dois anos" of continuous residence
  are counted from the day it began to the day the activity ceased, from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the years end.
* Art. 10 n.º 4 "ausências temporárias que não excedam 6 meses consecutivos por ano" is read per absence (each
  absence of at most six months is harmless); the reading that sums the absences of each year is not modelled.
  "Uma ausência de 12 meses" is read as allowing only one such longer absence in the period.
* Art. 10 n.º 5 "só perde ... devido a ausência ... por um período que exceda dois anos consecutivos": reading L1
  (main, operative): an absence of more than two years causes the loss; reading L2: only a necessary condition.
* Art. 23: three levels of grounds (`Gravity`): ordinary public order/security (art. 22), "razões graves" (n.º 2,
  permanent residents), "razões imperativas de segurança pública" (n.º 3, Union citizens with 10 years or minors).
  Art. 23 n.º 4 is read literally: it switches off the whole of n.º 3 when the removal concerns a minor and is decided
  in the child's best interest, also for a minor who has 10 years of residence.
* Art. 24 n.º 2 "três meses depois da data de entrada": a disease whose onset is after `addMonths entry 3` cannot
  ground removal; an onset on that day still can.
* Art. 29 / art. 30 n.º 6 allocations: the first share is rounded down, the remainder goes to the other beneficiary.

## Findings
* `art10_art17_conflict`: depends on the reading. By art. 10 n.º 5, «O cidadão da União ou o seu
  familiar» loses permanent residence only by an absence «por um período que exceda dois anos
  consecutivos»; by art. 17 n.º 4, «As interrupções de residência que não excedam 30 meses
  consecutivos não afectam o direito de residência permanente». The case is a third-country family
  member absent for more than 24 and at most 30 months.
  - art. 10 n.º 5 ends the right after two years (L1) and also applies to that family member: the
    two rules give opposite answers;
  - art. 17, which deals with the card of the «familiares de cidadão da União nacionais de Estado
    terceiro» (n.º 1), is the special rule: the 30 months prevail for them. No defect. No theorem
    encodes this reading;
  - art. 10 n.º 5 only states a necessary condition (L2): it does not end the right by itself and
    the two rules do not clash. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 15 n.º 7 repeats art. 10 n.º 4 with "motivos importantes" for "motivos justificados"; both are the same
  judgment input here (`absenceHarmless`).
* Art. 14 n.º 6 b) asks for proof of the family link only if it is not evident from the identity documents; art. 15
  n.º 4 b) always asks for it.
* Art. 20 n.º 5 exempts workers only from n.º 4 (study grants); the three-month bar on solidarity benefits of n.º 3
  applies to workers too (`art20_worker_first_months`).
* Art. 23 n.º 3 protects only "cidadãos da União"; their third-country family members get at most n.º 2.
* Art. 11 n.º 2 counts activity in another member state as stay in Portugal; it is taken into the residence and
  activity inputs (as are the periods assimilated to employment by n.º 3).

## Left out
* Arts. 14 n.º 2-3, 15 n.º 1/n.º 3, 16 n.º 1, 17 n.º 1 (competent body, model by portaria) are recorded only through
  the documents and deadlines they condition. Art. 22 n.ºs 5-6 and art. 23 n.º 1 (factors to weigh) are judgment.
-/

namespace Law.Acts.Lei_37_2006.P007

open Law Law.Date Law.Prazos

/-! ## Art. 2 — definitions -/

/-- A person's relation to a Union citizen. `inLine` says the descendant/ascendant is of the citizen, of the spouse
or of a partner within subalínea ii). -/
inductive Relation
  | spouse
  | partner (legalUnion certifiedRelationship : Bool)
  | descendant (inLine : Bool) (age : Nat) (dependent : Bool)
  | ascendant (inLine : Bool) (dependent : Bool)
  | other

/-- Source: Lei 37/2006 [corpo] art. 2 e) (vigor 1900-01-01). "Familiar": spouse; partner in a legal união de facto
or certified permanent relationship; direct descendant under 21 or dependent; direct dependent ascendant. -/
def isFamiliar : Relation → Bool
  | .spouse => true
  | .partner u c => u || c
  | .descendant l age dep => l && (age < 21 || dep)
  | .ascendant l dep => l && dep
  | .other => false

/-- Source: Lei 37/2006 [corpo] art. 2 a), b), d), f) (vigor 1900-01-01). "Recursos suficientes": resources not below
the income level below which the State may grant social support to nationals (threshold given, already adjusted to
the personal and family situation). Portugal is not a "Estado membro" (b); a Union citizen has the nationality of one. -/
def sufficientResources (resources threshold : Cents) : Bool := decide (threshold ≤ resources)

/-- The age cliff of art. 2 e) iii): a non-dependent descendant is a family member at 20, not at 21. -/
theorem descendant_age_cliff :
    isFamiliar (.descendant true 20 false) = true ∧ isFamiliar (.descendant true 21 false) = false ∧
    isFamiliar (.descendant true 40 true) = true := by decide

/-! ## Art. 6 — residence up to three months -/

/-- Source: Lei 37/2006 [corpo] art. 6 n.ºs 1-2 (vigor 1900-01-01). Up to three months a Union citizen needs only a
valid identity card or passport; a family member needs a valid passport and must accompany or join the citizen. -/
def art6Right (unionCitizen validIdCard validPassport accompaniesCitizen : Bool) : Bool :=
  if unionCitizen then validIdCard || validPassport else validPassport && accompaniesCitizen

/-! ## Art. 7 — residence over three months -/

/-- Why a Union citizen stopped working (art. 7 n.º 3). -/
inductive Cessation
  | temporaryIncapacity
  | unemployed (involuntaryRegistered iefpCandidate : Bool)
  | training (relatedToPreviousActivity involuntaryUnemployed : Bool)

/-- Source: Lei 37/2006 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Worker status is kept on temporary incapacity, on
registered involuntary unemployment with IEFP candidacy, and in vocational training related to the previous activity
(link not needed if involuntarily unemployed). -/
def retainsWorkerStatus : Cessation → Bool
  | .temporaryIncapacity => true
  | .unemployed reg cand => reg && cand
  | .training rel inv => rel || inv

structure Art7Case where
  working : Bool
  /-- `retainsWorkerStatus` of the cessation, if the person stopped working. -/
  retainsStatus : Bool
  sufficientResources : Bool
  healthInsurance : Bool
  /-- Health insurance is required of Portuguese citizens in the member state of nationality (reciprocity). -/
  insuranceRequiredReciprocally : Bool
  enrolledRecognisedSchool : Bool
  provesResources : Bool
  /-- Accompanies or joins a Union citizen covered by n.º 1 a)-c). -/
  familyOfQualifyingCitizen : Bool

def Art7Case.insuranceOk (c : Art7Case) : Bool := !c.insuranceRequiredReciprocally || c.healthInsurance

/-- Source: Lei 37/2006 [corpo] art. 7 n.º 1 a)-c) (vigor 1900-01-01). The three own-title conditions. -/
def art7OwnTitle (c : Art7Case) : Bool :=
  (c.working || c.retainsStatus) ||
  (c.sufficientResources && c.insuranceOk) ||
  (c.enrolledRecognisedSchool && c.provesResources && c.insuranceOk)

/-- Source: Lei 37/2006 [corpo] art. 7 n.º 1 a)-d) (vigor 1900-01-01). Right of a Union citizen to reside over three
months: one of a)-c), or d) being a family member of a citizen covered by a)-c). -/
def art7UnionCitizen (c : Art7Case) : Bool := art7OwnTitle c || c.familyOfQualifyingCitizen

/-- Source: Lei 37/2006 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Third-country family members reside over three
months if they accompany or join a Union citizen meeting n.º 1 a), b) or c). -/
def art7ThirdCountryFamily (accompanies : Bool) (citizen : Art7Case) : Bool := accompanies && art7OwnTitle citizen

/-! ## Art. 10 — permanent residence; continuity -/

/-- An absence from Portugal. `importantReason` is "motivos justificados" (art. 10 n.º 4) / "motivos importantes"
(art. 15 n.º 7): pregnancy, childbirth, serious illness, studies, training, posting. -/
structure Absence where
  start : Date
  stop : Date
  military : Bool
  importantReason : Bool

def Absence.exceeds (a : Absence) (months : Nat) : Bool := decide (addMonths a.start months < a.stop)

/-- Source: Lei 37/2006 [corpo] art. 10 n.º 4 (vigor 1900-01-01); also art. 15 n.º 7 (vigor 2023-10-29). An absence
does not break continuity if it does not exceed 6 months, is for military service, or is of at most 12 months for an
important reason. -/
def absenceHarmless (a : Absence) : Bool :=
  !a.exceeds 6 || a.military || (a.importantReason && !a.exceeds 12)

/-- Absences that use the single 12-month allowance. -/
def usesLongAllowance (a : Absence) : Bool := a.exceeds 6 && !a.military

/-- Source: Lei 37/2006 [corpo] art. 10 n.ºs 4, 7 (vigor 1900-01-01). Continuity of residence: every absence
harmless, at most one 12-month absence, and no executed removal decision. -/
def continuous (absences : List Absence) (removalExecuted : Bool) : Bool :=
  absences.all absenceHarmless && (absences.filter usesLongAllowance).length ≤ 1 && !removalExecuted

/-- Source: Lei 37/2006 [corpo] art. 10 n.ºs 1-3 (vigor 1900-01-01). Permanent residence after five consecutive years
of legal residence (for third-country family members: with the Union citizen), with no chapter IV conditions. -/
def art10Permanent (legalResidenceFrom t : Date) (absences : List Absence) (removalExecuted : Bool)
    (thirdCountryFamily residedWithCitizen : Bool) : Bool :=
  decide (addMonths legalResidenceFrom 60 ≤ t) && continuous absences removalExecuted &&
  (!thirdCountryFamily || residedWithCitizen)

/-- Source: Lei 37/2006 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Reading L1: an absence of more than two
consecutive years ends the acquired permanent residence (citizen or family member). -/
def art10Lost (a : Absence) : Bool := a.exceeds 24

/-- Source: Lei 37/2006 [corpo] art. 17 n.º 4 (vigor 2023-10-29). Interruptions of at most 30 consecutive months do
not affect the permanent residence (third-country family members holding the card). -/
def art17Unaffected (a : Absence) : Bool := !a.exceeds 30

/-- Finding that depends on the reading: an absence of 27 months is a loss under art. 10 n.º 5 (L1)
and harmless under art. 17 n.º 4. No defect if art. 17 n.º 4 is the special rule for third-country
family members, or under L2. -/
theorem art10_art17_conflict :
    let a : Absence := ⟨⟨2020, 1, 1⟩, ⟨2022, 4, 1⟩, false, false⟩
    art10Lost a = true ∧ art17Unaffected a = true := by decide

/-- Below 24 months both rules agree that the right is kept (example). -/
theorem art10_art17_agree_short :
    let a : Absence := ⟨⟨2020, 1, 1⟩, ⟨2021, 12, 31⟩, false, false⟩
    art10Lost a = false ∧ art17Unaffected a = true := by decide

/-! ## Art. 11 — workers who ceased activity -/

structure Art11Case where
  subordinate : Bool
  /-- Reached the legal pension age at cessation (other law). -/
  reachedPensionAge : Bool
  /-- Self-employed activity without a recognised old-age pension right (n.º 5). -/
  selfEmployedNoPensionRight : Bool
  ageAtCessation : Nat
  earlyRetirement : Bool
  /-- Worked in Portugal at least the last 12 months (with n.ºs 2-3 assimilations). -/
  workedLast12Months : Bool
  /-- Continuous residence in Portugal since this day (with the n.º 2 assimilation). -/
  residenceSince : Date
  /-- The day the activity ceased. -/
  cessation : Date
  permanentIncapacity : Bool
  /-- Incapacity from a work accident/occupational disease with a benefit borne by a national institution (n.º 6). -/
  workAccidentNationalBenefit : Bool
  /-- Spouse or art. 2 e) ii) partner is Portuguese or lost Portuguese nationality by the marriage (n.º 4). -/
  spousePortuguese : Bool
  /-- Months of consecutive activity and residence in Portugal before working in another member state (c). -/
  priorActivityResidenceMonths : Nat
  worksInOtherMemberState : Bool
  returnsAtLeastWeekly : Bool

/-- Source: Lei 37/2006 [corpo] art. 11 n.º 1 a), n.ºs 4-5 (vigor 1900-01-01). Pension age (60 for self-employed
without pension right) or early retirement of an employee; 12 months of work and more than three years of residence,
both waived if the spouse/partner is Portuguese. -/
def art11a (c : Art11Case) : Bool :=
  let ageOk := if c.selfEmployedNoPensionRight then decide (60 ≤ c.ageAtCessation) else c.reachedPensionAge
  (ageOk || (c.subordinate && c.earlyRetirement)) &&
  (c.spousePortuguese ||
    (c.workedLast12Months && decide (addMonths c.residenceSince 36 < c.cessation)))

/-- Source: Lei 37/2006 [corpo] art. 11 n.º 1 b), n.ºs 4, 6 (vigor 1900-01-01). Permanent incapacity after more than
two years of continuous residence; residence waived for a Portuguese spouse or a nationally covered work accident. -/
def art11b (c : Art11Case) : Bool :=
  c.permanentIncapacity &&
  (decide (addMonths c.residenceSince 24 < c.cessation) || c.spousePortuguese ||
    c.workAccidentNationalBenefit)

/-- Resident since 10 January 2023: more than three years for a cessation of 11 January 2026. -/
example : [10, 11].map (fun d => art11a ⟨true, true, false, 66, false, true, ⟨2023, 1, 10⟩,
    ⟨2026, 1, d⟩, false, false, false, 0, false, false⟩) = [false, true] := by decide

/-- Source: Lei 37/2006 [corpo] art. 11 n.º 1 c) (vigor 1900-01-01). Frontier worker after three consecutive years of
activity and residence, keeping residence in Portugal and returning at least weekly. -/
def art11c (c : Art11Case) : Bool :=
  decide (36 ≤ c.priorActivityResidenceMonths) && c.worksInOtherMemberState && c.returnsAtLeastWeekly

def art11Permanent (c : Art11Case) : Bool := art11a c || art11b c || art11c c

/-- With a Portuguese spouse, reaching pension age alone gives permanent residence under art. 11 a). -/
theorem art11a_spouse_waiver (c : Art11Case) (hs : c.spousePortuguese = true)
    (ha : c.selfEmployedNoPensionRight = false) (hp : c.reachedPensionAge = true) : art11a c = true := by
  simp [art11a, hs, ha, hp]

/-- Early retirement counts only for employees: a self-employed person under pension age does not qualify under a). -/
theorem art11a_early_retirement_employees_only (c : Art11Case) (hsub : c.subordinate = false)
    (ha : c.selfEmployedNoPensionRight = false) (hp : c.reachedPensionAge = false) : art11a c = false := by
  simp [art11a, hsub, ha, hp]

/-! ## Art. 12 — family of the worker -/

/-- Source: Lei 37/2006 [corpo] art. 12 n.ºs 1-2 (vigor 1900-01-01). Family residing with the worker get permanent
residence if the worker acquired it under art. 11; if the worker died during working life before that: two
consecutive years of residence of the worker, death from a work accident or occupational disease, or surviving spouse
who lost Portuguese nationality by the marriage. -/
def art12Family (residesWithWorker workerAcquiredArt11 workerDiedWorking : Bool) (workerResidenceMonths : Nat)
    (deathFromWorkAccident spouseLostNationality : Bool) : Bool :=
  residesWithWorker &&
  (workerAcquiredArt11 ||
   (workerDiedWorking && (decide (24 ≤ workerResidenceMonths) || deathFromWorkAccident || spouseLostNationality)))

/-! ## Art. 13 -/

/-- Source: Lei 37/2006 [corpo] art. 13 (vigor 1900-01-01). Family members who kept residence under art. 8 n.º 3
(own activity, resources and insurance, or family of such a person with the family formed in Portugal) acquire
permanent residence after five consecutive years of legal residence. -/
def art13Permanent (keptUnderArt8n3 : Bool) (legalResidenceFrom t : Date) (absences : List Absence)
    (removalExecuted : Bool) : Bool :=
  keptUnderArt8n3 && decide (addMonths legalResidenceFrom 60 ≤ t) && continuous absences removalExecuted

/-! ## Arts. 14-17 — documents -/

/-- Source: Lei 37/2006 [corpo] art. 14 n.º 1 (vigor 2023-10-29); art. 15 n.º 2 (vigor 2023-10-29). Last day to
register (Union citizen) or apply for the residence card (third-country family): 30 days after three months from
entry. -/
def registrationDeadline (entry : Date) : Date := addDays (addMonths entry 3) 30

/-- Source: Lei 37/2006 [corpo] art. 14 n.º 1 (vigor 2023-10-29). The registration duty applies only if the stay
exceeds three months; it is breached if not made by the deadline. -/
def art14Breach (entry : Date) (stayExceeds3Months : Bool) (registeredOn : Option Date) (t : Date) : Bool :=
  stayExceeds3Months &&
  match registeredOn with
  | some r => decide (registrationDeadline entry < r)
  | none => decide (registrationDeadline entry < t)

/-- Source: Lei 37/2006 [corpo] art. 14 n.º 4 (vigor 2023-10-29); art. 15 n.º 6 (vigor 2023-10-29). Validity: five
years from issue, or the planned residence period if shorter. -/
def validUntil (issue : Date) (plannedEnd : Option Date) : Date :=
  match plannedEnd with
  | some p => if p < addMonths issue 60 then p else addMonths issue 60
  | none => addMonths issue 60

/-- Source: Lei 37/2006 [corpo] art. 14 n.º 5 (vigor 2023-10-29). Union citizen: valid identity card or passport and a
sworn declaration of meeting art. 7 n.º 1 a), b) or c). -/
def art14CitizenDocs (idOrPassport sworn : Bool) : Bool := idOrPassport && sworn

structure FamilyDocs where
  idOrPassport : Bool
  passport : Bool
  relationEvidentFromId : Bool
  proofOfRelation : Bool
  sponsorRegistrationCertificate : Bool
  /-- Falls under art. 2 e) iii) or iv) (dependence). -/
  dependentCategory : Bool
  proofOfDependence : Bool
  /-- Falls under art. 3 n.º 2. -/
  art3n2Case : Bool
  originAuthorityDocument : Bool

/-- Source: Lei 37/2006 [corpo] art. 14 n.º 6 (vigor 2023-10-29). Registration certificate of a Union citizen residing
as family member: identity document, proof of the link if not evident, sponsor's certificate, proof of dependence,
origin document in art. 3 n.º 2 cases. -/
def art14FamilyDocs (d : FamilyDocs) : Bool :=
  d.idOrPassport && (d.relationEvidentFromId || d.proofOfRelation) && d.sponsorRegistrationCertificate &&
  (!d.dependentCategory || d.proofOfDependence) && (!d.art3n2Case || d.originAuthorityDocument)

/-- Source: Lei 37/2006 [corpo] art. 15 n.º 4 (vigor 2023-10-29). Residence card: passport, proof of the link
(always), sponsor's certificate, proof of dependence, origin document in art. 3 n.º 2 cases. -/
def art15Docs (d : FamilyDocs) : Bool :=
  d.passport && d.proofOfRelation && d.sponsorRegistrationCertificate &&
  (!d.dependentCategory || d.proofOfDependence) && (!d.art3n2Case || d.originAuthorityDocument)

/-- Source: Lei 37/2006 [corpo] art. 15 n.º 5 (vigor 2023-10-29); art. 17 n.º 2 (vigor 2023-10-29). The residence
card and the permanent residence card are issued at most three months after the application. -/
def cardIssueDeadline (application : Date) : Date := addMonths application 3

/-- Source: Lei 37/2006 [corpo] art. 16 n.º 2 (vigor 2023-10-29). The permanent residence certificate is issued within
15 days, depending only on the verification of the residence period. -/
def art16Deadline (application : Date) : Date := addDays application 15

/-- Source: Lei 37/2006 [corpo] art. 17 n.ºs 3, 5 (vigor 2023-10-29). The permanent card application must be made
before the art. 15 card expires; the residence card is enough to obtain it. -/
def art17ApplicationTimely (application cardExpiry : Date) : Bool := decide (application < cardExpiry)

/-! ## Art. 20 — equal treatment -/

/-- Source: Lei 37/2006 [corpo] art. 20 n.ºs 1-3 (vigor 1900-01-01). Solidarity-subsystem benefits: none in the first
three months of residence, nor while a citizen who entered to seek work (art. 9 n.º 4 b)) is still in that situation. -/
def art20Solidarity (residenceFrom t : Date) (enteredToSeekWork stillSeeking : Bool) : Bool :=
  decide (addMonths residenceFrom 3 ≤ t) && !(enteredToSeekWork && stillSeeking)

/-- Source: Lei 37/2006 [corpo] art. 20 n.ºs 4-5 (vigor 1900-01-01). Study grants: only with permanent residence,
unless worker, retained worker status, or family member of one. -/
def art20StudyGrant (permanent workerOrRetained familyOfWorker : Bool) : Bool :=
  permanent || workerOrRetained || familyOfWorker

theorem art20_worker_first_months :
    art20Solidarity ⟨2025, 1, 10⟩ ⟨2025, 3, 1⟩ false false = false ∧
    art20StudyGrant false true false = true := by decide

/-! ## Arts. 22-25, 27, 28 — restrictions -/

inductive Ground | publicOrder | publicSecurity | publicHealth | other
  deriving DecidableEq

structure Measure where
  ground : Ground
  economicPurpose : Bool
  proportional : Bool
  basedOnPersonalConduct : Bool
  genuinePresentSeriousThreat : Bool
  generalPrevention : Bool
  onlyPriorConvictions : Bool
  /-- Art. 24 conditions hold (for health grounds). -/
  healthConditionsMet : Bool

/-- Source: Lei 37/2006 [corpo] art. 22 n.ºs 1-4 (vigor 1900-01-01). Restriction only on public order, security or
health grounds, never for economic ends; order/security measures proportional, based only on personal conduct of a
genuine, present and sufficiently serious threat, not on general prevention nor on prior convictions alone. -/
def art22Lawful (m : Measure) : Bool :=
  m.ground != .other && !m.economicPurpose &&
  (if m.ground == .publicOrder || m.ground == .publicSecurity then
     m.proportional && m.basedOnPersonalConduct && m.genuinePresentSeriousThreat &&
     !m.generalPrevention && !m.onlyPriorConvictions
   else if m.ground == .publicHealth then m.healthConditionsMet else true)

/-- Source: Lei 37/2006 [corpo] art. 22 n.º 7 (vigor 1900-01-01). Portuguese authorities answer requests for criminal
records within one month. -/
def art22ReplyDeadline (request : Date) : Date := addMonths request 1

/-- Source: Lei 37/2006 [corpo] art. 22 n.º 8 (vigor 1900-01-01). Nationals removed by another member state on these
grounds are admitted without formalities on a national identity card or passport, even expired or contested. -/
def art22Readmission (holdsNationalIdOrPassport : Bool) (_expiredOrContested : Bool) : Bool :=
  holdsNationalIdOrPassport

inductive Gravity | ordinary | serious | imperative
  deriving DecidableEq

def Gravity.rank : Gravity → Nat
  | .ordinary => 0 | .serious => 1 | .imperative => 2

/-- Source: Lei 37/2006 [corpo] art. 23 n.ºs 2-4 (vigor 1900-01-01). Grounds required for removal: imperative public
security for a Union citizen with 10 years of residence or a minor (unless the removal of a minor is in the child's
best interest); serious grounds for permanent residents (any nationality); ordinary grounds otherwise. -/
def art23Required (unionCitizen permanent resided10Years minor childBestInterest : Bool) : Gravity :=
  if unionCitizen && (resided10Years || minor) && !(minor && childBestInterest) then .imperative
  else if permanent then .serious else .ordinary

/-- Source: Lei 37/2006 [corpo] art. 23 n.ºs 2-3 (vigor 1900-01-01). A removal is allowed if the grounds reach the
required level; the imperative level must be public security. -/
def art23Allowed (required : Gravity) (ground : Ground) (level : Gravity) : Bool :=
  (ground == .publicOrder || ground == .publicSecurity) && decide (required.rank ≤ level.rank) &&
  (required != .imperative || ground == .publicSecurity)

/-- Permanent residence never lowers the required level. -/
theorem art23_permanent_mono (u r m b : Bool) :
    (art23Required u false r m b).rank ≤ (art23Required u true r m b).rank := by
  cases u <;> cases r <;> cases m <;> cases b <;> decide

/-- Literal art. 23 n.º 4: a minor with 10 years of residence, removed in the child's best interest, loses the
imperative-grounds protection entirely and falls back to n.º 2 (or to ordinary grounds if not a permanent resident). -/
theorem art23_n4_drops_10y :
    art23Required true true true true true = .serious ∧ art23Required true false true true true = .ordinary ∧
    art23Required true true true false false = .imperative := by decide

/-- Source: Lei 37/2006 [corpo] art. 24 n.ºs 1-2 (vigor 1900-01-01). A disease justifies removal only if it is of
epidemic potential (WHO) or a contagious/infectious/parasitic disease subject to protection rules for nationals, and
its onset is not after three months from entry. -/
def art24RemovalGround (qualifyingDisease : Bool) (entry onset : Date) : Bool :=
  qualifyingDisease && decide (onset ≤ addMonths entry 3)

/-- Source: Lei 37/2006 [corpo] art. 24 n.ºs 3-4 (vigor 1900-01-01). A free medical examination may be required only
on serious indications, within three months of entry, and never as routine. -/
def art24ExamAllowed (seriousIndications routine : Bool) (entry request : Date) : Bool :=
  seriousIndications && !routine && decide (request ≤ addMonths entry 3)

/-- Source: Lei 37/2006 [corpo] art. 25 n.ºs 1-3 (vigor 1900-01-01). Notification: in writing and understandable,
with the grounds (unless contrary to State security), the court/authority for appeal, the appeal period and, if any,
the period to leave. -/
def art25NotificationOk (written groundsGiven stateSecurityException appealBodyAndPeriod : Bool)
    (leaveOrdered leavePeriodStated : Bool) : Bool :=
  written && (groundsGiven || stateSecurityException) && appealBodyAndPeriod && (!leaveOrdered || leavePeriodStated)

/-- Source: Lei 37/2006 [corpo] art. 25 n.º 4 (vigor 1900-01-01). The period to leave is at least one month from
notification, save duly justified urgency. -/
def art25LeavePeriodOk (notification leaveBy : Date) (justifiedUrgency : Bool) : Bool :=
  justifiedUrgency || decide (addMonths notification 1 ≤ leaveBy)

/-- Source: Lei 37/2006 [corpo] art. 27 n.ºs 1-2 (vigor 1900-01-01). Lifting of an entry ban may be requested after a
reasonable period and in any case three years after execution of the final ban, invoking a material change of
circumstances. -/
def art27RequestAdmissible (execution t : Date) (reasonablePeriodElapsed materialChangeInvoked : Bool) : Bool :=
  (reasonablePeriodElapsed || decide (addMonths execution 36 ≤ t)) && materialChangeInvoked

/-- Source: Lei 37/2006 [corpo] art. 27 n.ºs 3-4 (vigor 1900-01-01). Decision within six months of the request; no
right of entry while it is pending. -/
def art27DecisionDeadline (request : Date) : Date := addMonths request 6
def art27EntryWhilePending : Bool := false

/-- Source: Lei 37/2006 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Removal as accessory penalty only of a custodial
sentence and under the conditions of arts. 22-24. -/
def art28Accessory (custodialSentence arts22to24Met : Bool) : Bool := custodialSentence && arts22to24Met

/-- Source: Lei 37/2006 [corpo] art. 28 n.º 2 (vigor 1900-01-01). More than two years after the decision, execution
requires a fresh check that the threat is current and real and of any material change. -/
def art28Executable (decision t : Date) (reassessed : Bool) : Bool :=
  !decide (addMonths decision 24 < t) || reassessed

/-! ## Art. 29 — fees -/

/-- Source: Lei 37/2006 [corpo] art. 29 n.ºs 2-3 (vigor 2023-10-29). Registration-certificate fee collected at the
municipality: 50 % municipality, 50 % AIMA (municipality share rounded down); otherwise all to AIMA.
Returns (municipality, AIMA). -/
def art29Allocation (fee : Nat) (atMunicipality : Bool) : Nat × Nat :=
  if atMunicipality then (fee / 2, fee - fee / 2) else (0, fee)

/-- Source: Lei 37/2006 [corpo] art. 29 n.ºs 1, 4 (vigor 2023-10-29). Fees are set by portaria and may not exceed what
nationals pay for an identity card. -/
def art29FeeOk (fee identityCardFee : Cents) : Bool := decide (fee ≤ identityCardFee)

theorem art29_allocation_total (fee : Nat) (b : Bool) :
    (art29Allocation fee b).1 + (art29Allocation fee b).2 = fee := by
  cases b <;> simp [art29Allocation] <;> omega

/-! ## Art. 30 — contra-ordenações -/

inductive Art30Offence
  /-- Breach of art. 14 n.º 1, art. 15 n.º 1 or art. 17 n.º 3. -/
  | documentDuty
  /-- Registration made or kept without the conditions of arts. 7-8. -/
  | registrationWithoutConditions

/-- Source: Lei 37/2006 [corpo] art. 30 n.ºs 1-4 (vigor 2023-10-29). Coima frame in euros (min, max): 400-1 500 and
500-2 500; negligence punishable, with both limits halved. -/
def art30Frame (o : Art30Offence) (negligent : Bool) : Nat × Nat :=
  let (lo, hi) := match o with
    | .documentDuty => (400, 1500)
    | .registrationWithoutConditions => (500, 2500)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: Lei 37/2006 [corpo] art. 30 n.º 6 (vigor 2023-10-29). Proceeds: 60 % State, 40 % AIMA (State share
rounded down). Returns (State, AIMA) in cents. -/
def art30Proceeds (coima : Nat) : Nat × Nat := (coima * 60 / 100, coima - coima * 60 / 100)

/-- The halving is exact (no rounding) and every frame, intentional or negligent, is non-empty. -/
theorem art30_frames :
    art30Frame .documentDuty true = (200, 750) ∧ art30Frame .registrationWithoutConditions true = (250, 1250) ∧
    (∀ o n, (art30Frame o n).1 < (art30Frame o n).2) := by
  refine ⟨rfl, rfl, ?_⟩
  intro o n; cases o <;> cases n <;> decide

end Law.Acts.Lei_37_2006.P007
