import Law.Common

/-!
# Varios batch 1844: DR 26/2012 arts. 24, 25, 30; DRR 13/2025/M arts. 10, 11, 12, 13, 21;
# DN 6/2018 arts. 2, 4, 5, 9, 10, 16, 17; Lei 60/2005 arts. 3 to 7; Lei 63/2007 arts. 9, 19, 23, 55

## Validity
Lei 66-B/2012 art. 81 n.º 2 g) revoked art. 3 of Lei 60/2005 and its annexes I and II, from
2013-01-01 (art. 265), for the subscribers who did not yet meet the retirement conditions on
2005-12-31. It applies only to requests made after that date (n.º 5). The DB still prints them as
in force. For art. 3 and the two annexes this module formalizes the text before the revocation.
Lei 11/2008 had already revoked art. 4 (see the notes).

## Articles formalized
* DR 26/2012 (teacher performance evaluation) art. 24 (reclamação: 10 working days, decision in 15, no
  reclamação = acceptance), art. 25 (recurso: 10-day appeal, arbitration panel of three teachers, the chain of
  10/5/2/10/5-day steps, substitute of a non-teacher president), art. 30 n.ºs 1, 4, 6, 7 (best of the last three
  cycles, no class observation in 2011/2012, review in the fourth year, regulation within 180 days).
* DRR 13/2025/M art. 21 (organic decrees due 60 days after entry into force; art. 24, read in this session: entry
  into force the day after publication, 2025-09-17).
* DN 6/2018 (enrolment in schools) art. 2 n.ºs 1 b) c), 2, 3, 4 (school year, 180-day ano letivo, change of
  encarregado de educação, conditions for the area and sibling priorities), art. 4 (pre-school ages, compulsory
  schooling 6-18 and its cessation, exceptional attendance over 18/20, Moral and Religious Education declarant,
  contract-of-association admissions), art. 5 (who enrols, the birth-date windows for pre-school and the 1st cycle,
  8-working-day authorisation, students over 16), art. 9 (2/5/5-working-day renewal steps, conditional renewal,
  communication to AGSE), art. 10 (pre-school priority order, 5 % military contingent), art. 16 (15-working-day class
  constitution, administrative placement), art. 17 (five preferences, course-change and transfer deadlines).
* Lei 60/2005 (CGA convergence) art. 3 with annexes I and II (age and service schedules, retirement at 65 with the
  garantia period), art. 4 (early retirement; 6-month age reduction per full year of excess service
  until 2014; revoked by Lei 11/2008, see Notes),
  art. 5 (pension P = fs x (P1 + P2), P1 = R x T1/40 with the 12 IAS cap, P2 = RR x T2 x N, no fs for age limit or
  incapacity, post-1993 subscribers), art. 6 (survivor pension = 50 % P1 + general-regime value of P2), art. 7
  (safeguard of 2005 rights, more favourable alternative until 2014, full-pension age floor).
* Lei 63/2007 (GNR) art. 9 (Dia da Guarda, 3 May), art. 19 (ranks, at most 11 general officers, approval and
  confirmation of general-officer promotions), art. 23 n.ºs 1 and 4 (appointment of the comandante-geral,
  delegation), art. 55 (entry into force 30 days after publication on 2007-11-06; art. 53 the next day).

## Modelling choices and readings
* Working-day deadlines are counted on an abstract index of working days (`Nat`): "N dias úteis a contar de" day `k`
  ends on day `k + N`. Calendar deadlines use `Date.addDays` (the trigger day not counted).
* Ages: "completar N anos até D" is `birth + N years ≤ D` on `(y, m, d)`; a 29 February birthday is compared as is.
  "Maior de N anos" (DN 6/2018 art. 4 n.ºs 12, 13; art. 5 n.º 11) is read as N completed years.
* DN 6/2018 art. 10 n.º 1 a) «crianças que completem os 5 e os 4 anos de idade até dia 31 de dezembro» is read as
  "at least 5 (resp. 4) on 31 December of the year the school year starts", so a child of 6 whose 1st-cycle entry
  is deferred falls in tier 1 a). Under the other reading ("exactly 5") such a child would have no tier.
* Art. 10 n.º 4: the statute does not say how 5 % of the vacancies is rounded; we keep it exact (`militaryContingent`
  in thousandths of a percent of a seat). With fewer than 20 vacancies it is below one seat
  (`contingent_below_one_seat`), so the rounding rule decides whether the right has any content.
* Lei 60/2005 art. 5 n.º 1 a): «R é 80 % da remuneração mensal relevante ..., com um limite máximo correspondente a
  12 vezes o valor do IAS». Main reading: the cap applies to R (`rCapOnR`); the alternative caps the remuneration
  before taking 80 % (`rCapOnRemuneration`). They differ above 12 IAS (`cap_readings_differ`). Money is kept exact:
  `pensionNumerator` is the pension in units of 1/(480 x 10^10) cent; the statute fixes no rounding.
* Lei 60/2005 annex ages are in months. Art. 3 n.ºs 1 and 2 refer to EA art. 37 n.º 1, which in the DB (DL 498/1972,
  vigor 2019-08-18, read in this session) now ties ordinary retirement to the regime geral normal age and 15 years
  of service; the annex schedules are encoded as the historical 2006-2015 tables only.
* DR 26/2012 art. 30 n.º 1: classifications are a `Nat` score (higher = more favourable).
* Lei 63/2007 art. 19: ranks are listed in the article's order; seniority 0 = highest.

## Findings
None.

## Notes (not findings)
* `anexoII_below_36`, `anexoII_antitone`, `literal_reduction_2013_40y`: withdrawn as a finding.
  Lei 60/2005 art. 4 n.º 1 raises the service for early retirement «até atingir 40 anos em 2013, nos
  termos do anexo II», and the annex II of the DB falls from 33 to 17 years. The two were never in
  force together. Lei 11/2008 revoked art. 4 (art. 11 a): «O artigo 4.º da Lei n.º 60/2005, de 29 de
  Dezembro»), added the present annex II for art. 3 n.º 2 (art. 7), and turned the old one into
  annex III (art. 6 n.º 1: «O anexo ii da Lei n.º 60/2005, de 29 de Dezembro, passa a anexo iii.»).
  The republication in its annex has art. 4 as «(Revogado.)» and an annex III that does reach «40
  anos (40)» in 2013.
* The DB text of Lei 60/2005 lags behind that republication: it still prints art. 4 as in force, and
  art. 7 n.º 4 b) with «anexos I e II» where the republication has «anexos i e iii».
* DR 26/2012 art. 25 n.º 6 fixes no deadline for the two arbiters to agree on the third; n.º 7 counts from "o
  decurso de qualquer um dos prazos referidos nos n.os 5 e 6", so the chain is bounded only on the agreement path
  (`recurso_agreement_path_total`). n.º 5 counts from the presentation of the counter-allegations, which n.º 4 does
  not make mandatory; the trigger when none is filed is not stated.
* Lei 60/2005 art. 5 n.º 2: the EMV ratio formula follows the sentence that now defers to the general-regime
  sustainability factor; it is a remnant of the earlier wording and is not encoded (fs is a parameter).
* DN 6/2018 art. 17 n.º 3 and n.º 8 count "dias úteis" of the period, n.º 9 counts "dias de aulas": two different
  calendars, kept as separate inputs.
* DN 6/2018 art. 4 n.ºs 3/12 (basic education): at no age is a student both under compulsory schooling and in need of
  the exceptional authorisation (`compulsory_and_authorisation_disjoint`).
* DRR 13/2025/M arts. 10 to 13 (missions and management of regional services) and Lei 63/2007 art. 23 n.ºs 2 and 3
  (list of the comandante-geral's competences) are organisational; arts. 10-13 are triaged.

## Left out
* DN 6/2018 art. 2 n.º 1 a), d) to h) (definitions), art. 4 n.ºs 6 to 8, 10, 15, art. 5 n.ºs 12 to 16, art. 9 n.ºs 3,
  4, 8, art. 17 n.ºs 1, 4, 10 (references to other acts or procedure without a decidable condition).
* Lei 60/2005 art. 5 n.ºs 5 and 6 (price indexation, year of retirement = EA art. 43 event): inputs.
-/

namespace Law.Acts.Varios.P1844
open Law

/-! ## Shared helpers -/

/-- A person born on `birth` has completed `n` years on date `d`. -/
def reaches (birth : Date) (n : Nat) (d : Date) : Prop :=
  (⟨birth.y + n, birth.m, birth.d⟩ : Date) ≤ d

instance (b : Date) (n : Nat) (d : Date) : Decidable (reaches b n d) :=
  inferInstanceAs (Decidable ((⟨b.y + n, b.m, b.d⟩ : Date) ≤ d))

theorem reaches_iff (b : Date) (n : Nat) (d : Date) :
    reaches b n d ↔ (b.y + n) * 10000 + b.m * 100 + b.d ≤ d.y * 10000 + d.m * 100 + d.d := Iff.rfl

/-- Strict lexicographic order on lists of naturals (smaller = higher priority). -/
def lexLt : List Nat → List Nat → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => a < b || (a == b && lexLt as bs)

/-! ## DR 26/2012 — teacher evaluation: reclamação and recurso -/

/-- Source: DR 26/2012 [corpo] art. 24 n.º 1 (vigor 1900-01-01). The reclamação is timely if filed within 10
working days of notification of the evaluation decision. -/
def reclamacaoTimely (notifiedWD filedWD : Nat) : Bool :=
  notifiedWD ≤ filedWD && filedWD ≤ notifiedWD + 10

/-- Source: DR 26/2012 [corpo] art. 24 n.ºs 2 and 4 (vigor 1900-01-01). Last working day for deciding the
reclamação (15 working days), and acceptance of the evaluation when no reclamação is filed. -/
def reclamacaoDecisionDue (filedWD : Nat) : Nat := filedWD + 15

/-- Source: DR 26/2012 [corpo] art. 24 n.º 4 (vigor 1900-01-01). Not filing a reclamação equals accepting the
evaluation obtained. -/
def evaluationAccepted (reclamacaoFiled : Bool) : Bool := !reclamacaoFiled

/-- Source: DR 26/2012 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Appeal to the president of the conselho geral,
within 10 working days of notification of the reclamação decision. -/
def recursoTimely (notifiedWD filedWD : Nat) : Bool :=
  notifiedWD ≤ filedWD && filedWD ≤ notifiedWD + 10

/-- Source: DR 26/2012 [corpo] art. 25 n.ºs 2 and 9 (vigor 1900-01-01). The person who homologates the arbiters'
proposal: the president of the conselho geral if a teacher, otherwise a teacher elected by the conselho geral. -/
inductive Homologator | presidentConselhoGeral | electedTeacherMember
  deriving DecidableEq, Repr

def homologator (presidentIsTeacher : Bool) : Homologator :=
  if presidentIsTeacher then .presidentConselhoGeral else .electedTeacherMember

/-- Source: DR 26/2012 [corpo] art. 25 n.ºs 2, 3, 4 and 5 (vigor 1900-01-01). The arbitration panel: three arbiters,
all teachers (appellant's arbiter, evaluator side's arbiter, and a third chosen by them, who presides). -/
structure ArbitrationPanel where
  appellantArbiterIsTeacher : Bool
  respondentArbiterIsTeacher : Bool
  thirdArbiterIsTeacher : Bool

def panelValid (p : ArbitrationPanel) : Bool :=
  p.appellantArbiterIsTeacher && p.respondentArbiterIsTeacher && p.thirdArbiterIsTeacher

/-- Source: DR 26/2012 [corpo] art. 25 n.ºs 4 to 8 (vigor 1900-01-01). Working-day deadlines of the appeal:
counter-allegations 10 days after notification, notice to arbiters 5 days after counter-allegations, designation of
the third arbiter 2 days after the lack of agreement is known, proposal 10 days after the n.º 5 or n.º 6 period, and
homologation 5 days after the proposal. `disagreementKnownWD = none` is the agreement path. -/
structure RecursoDeadlines where
  counterAllegationsDue : Nat
  arbitersNotifiedDue : Nat
  thirdArbiterDesignationDue : Option Nat
  proposalDue : Nat
  homologationDue : Nat

def recursoDeadlines (respondentNotifiedWD counterFiledWD : Nat) (disagreementKnownWD : Option Nat) :
    RecursoDeadlines :=
  let notify := counterFiledWD + 5
  let designation := disagreementKnownWD.map (· + 2)
  let lastPeriodEnd := match designation with
    | none => notify
    | some d => d
  let proposal := lastPeriodEnd + 10
  { counterAllegationsDue := respondentNotifiedWD + 10
    arbitersNotifiedDue := notify
    thirdArbiterDesignationDue := designation
    proposalDue := proposal
    homologationDue := proposal + 5 }

/-- On the agreement path, homologation is due at most 20 working days after the counter-allegations; on the
disagreement path the delay is unbounded since n.º 6 gives the arbiters no deadline to agree. -/
theorem recurso_agreement_path_total (n c : Nat) :
    (recursoDeadlines n c none).homologationDue = c + 20 := by
  simp [recursoDeadlines]

theorem recurso_disagreement_unbounded (n c B : Nat) :
    ∃ k, (recursoDeadlines n c (some k)).homologationDue > B :=
  ⟨B, by simp [recursoDeadlines]; omega⟩

/-- Source: DR 26/2012 [corpo] art. 30 n.º 1 (vigor 1900-01-01). For career progression after the first cycle, the
teacher opts for the most favourable classification among the last three evaluation cycles. -/
def bestOfLastThree (c1 c2 c3 : Nat) : Nat := max c1 (max c2 c3)

/-- No teacher is prejudiced: the chosen classification is at least each of the three. -/
theorem bestOfLastThree_ge (c1 c2 c3 : Nat) :
    c1 ≤ bestOfLastThree c1 c2 c3 ∧ c2 ≤ bestOfLastThree c1 c2 c3 ∧ c3 ≤ bestOfLastThree c1 c2 c3 := by
  simp only [bestOfLastThree]; omega

/-- Source: DR 26/2012 [corpo] art. 30 n.º 4 (vigor 1900-01-01). No class observation in school year 2011/2012
(`schoolYearStart` = 2011). -/
def classObservationPossible (schoolYearStart : Nat) : Bool := schoolYearStart != 2011

/-- Entry into force of DR 26/2012: the day after publication on 2012-02-21 (art. 32, read in this session). -/
def dr26EntryIntoForce : Date := ⟨2012, 2, 22⟩

/-- Source: DR 26/2012 [corpo] art. 30 n.º 7 (vigor 1900-01-01). The regulation it provides for is published at most
180 days after entry into force. -/
def dr26RegulationDeadline : Date := dr26EntryIntoForce.addDays 180

example : dr26RegulationDeadline = ⟨2012, 8, 20⟩ := by decide +kernel

/-- Source: DR 26/2012 [corpo] art. 30 n.º 6 (vigor 1900-01-01). The regime is reviewed during its fourth year in
force: from three years after entry into force (inclusive) to four years after (exclusive). -/
def inFourthYearOfDr26 (d : Date) : Bool :=
  decide ((⟨2015, 2, 22⟩ : Date) ≤ d) && decide (d < (⟨2016, 2, 22⟩ : Date))

/-! ## DRR 13/2025/M — deadline for the organic decrees -/

/-- Entry into force of DRR 13/2025/M: day after publication on 2025-09-17 (art. 24, read in this session). -/
def drr13EntryIntoForce : Date := ⟨2025, 9, 18⟩

/-- Source: DRR 13/2025/M [decreto] art. 21 (vigor 1900-01-01). The draft organic decrees of the services of
art. 17 n.º 1 a) b) and n.º 2 a) b) are submitted to the Conselho de Governo within 60 days of entry into force. -/
def drr13OrganicsDeadline : Date := drr13EntryIntoForce.addDays 60

def drr13OrganicsTimely (submitted : Date) : Bool := decide (submitted ≤ drr13OrganicsDeadline)

example : drr13OrganicsDeadline = ⟨2025, 11, 17⟩ := by decide +kernel

/-! ## DN 6/2018 — enrolment -/

/-- Source: DN 6/2018 [corpo] art. 2 n.º 1 b) (vigor 2026-04-15). The school year that contains `d`: from 1 September
of year `Y` to 31 August of `Y + 1`; returns `Y`. -/
def schoolYearStart (d : Date) : Nat := if 9 ≤ d.m then d.y else d.y - 1

/-- The definition partitions the calendar: a (well-formed) date lies between 1 September `Y` and 31 August `Y+1`
exactly when its school year is `Y`. -/
theorem schoolYear_iff (d : Date) (Y : Nat) (hy : 1 ≤ d.y) (hm : 1 ≤ d.m ∧ d.m ≤ 12) (hd : 1 ≤ d.d ∧ d.d ≤ 31) :
    ((⟨Y, 9, 1⟩ : Date) ≤ d ∧ d ≤ (⟨Y + 1, 8, 31⟩ : Date)) ↔ schoolYearStart d = Y := by
  show (Y * 10000 + 9 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d ∧
        d.y * 10000 + d.m * 100 + d.d ≤ (Y + 1) * 10000 + 8 * 100 + 31) ↔ _
  unfold schoolYearStart
  split <;> omega

/-- Source: DN 6/2018 [corpo] art. 2 n.º 1 c) (vigor 2026-04-15). The ano letivo has at least 180 effective days. -/
def anoLetivoValid (effectiveDays : Nat) : Bool := 180 ≤ effectiveDays

/-- Source: DN 6/2018 [corpo] art. 2 n.º 2 (vigor 2026-04-15). The encarregado de educação cannot be changed during
the ano letivo, save exceptional cases duly justified and proven. -/
def eeChangeAllowed (duringAnoLetivo exceptionalJustifiedProven : Bool) : Bool :=
  !duringAnoLetivo || exceptionalJustifiedProven

/-- Source: DN 6/2018 [corpo] art. 4 n.º 2 (vigor 2026-04-15). Pre-school is optional and open from age 3 to the age
of entry into the 1st cycle (`reachedFirstCycleAge` is an input). -/
def preschoolAgeEligible (age : Nat) (reachedFirstCycleAge : Bool) : Bool := 3 ≤ age && !reachedFirstCycleAge

/-- Source: DN 6/2018 [corpo] art. 4 n.ºs 3 and 4 (vigor 2026-04-15). Compulsory attendance from 6 to 18; it ceases
with the secondary-level diploma or when the student turns 18. -/
def compulsoryAttendance (age : Nat) (hasSecondaryDiploma : Bool) : Bool :=
  6 ≤ age && age < 18 && !hasSecondaryDiploma

inductive Level | basic | secondary
  deriving DecidableEq, Repr

/-- Source: DN 6/2018 [corpo] art. 4 n.º 12 (vigor 2026-04-15). Exceptional ministerial authorisation is needed for
basic education above 18 and secondary education above 20 ("maiores de 18 e 20 anos, respetivamente"). -/
def needsExceptionalAuthorisation : Level → Nat → Bool
  | .basic, age => 18 ≤ age
  | .secondary, age => 20 ≤ age

theorem compulsory_and_authorisation_disjoint (age : Nat) (dip : Bool) :
    ¬ (compulsoryAttendance age dip = true ∧ needsExceptionalAuthorisation .basic age = true) := by
  simp [compulsoryAttendance, needsExceptionalAuthorisation]; omega

/-- Source: DN 6/2018 [corpo] art. 4 n.º 13 (vigor 2026-04-15). Who declares the wish to attend Moral and Religious
Education: the student when over 16, otherwise the encarregado de educação. -/
inductive Declarant | encarregado | student
  deriving DecidableEq, Repr

def emrDeclarant (studentAge : Nat) : Declarant := if 16 ≤ studentAge then .student else .encarregado

/-- Source: DN 6/2018 [corpo] art. 4 n.ºs 9 and 11 (vigor 2026-04-15). Contract-of-association schools: in-area
pupils are admitted; out-of-area pupils only when the funded classes still have vacancies, never at the cost of an
in-area pupil. -/
def associationSchoolAdmissible (inArea : Bool) (vacanciesLeftAfterInAreaPupils : Nat) : Bool :=
  inArea || 0 < vacanciesLeftAfterInAreaPupils

/-- Source: DN 6/2018 [corpo] art. 4 n.º 14 (vigor 2026-04-15). Enrolment of a child turning 6 between 16 September
and 31 December becomes definitive when a 1st-cycle vacancy is available; once the child has entered compulsory
schooling it cannot be annulled. -/
def earlyFirstCycleDefinitive (vacancyAvailable : Bool) : Bool := vacancyAvailable

def earlyFirstCycleAnnullable (enteredCompulsorySchooling : Bool) : Bool := !enteredCompulsorySchooling

/-- Source: DN 6/2018 [corpo] art. 5 n.º 2 (vigor 2026-04-15). The encarregado de educação enrols a minor; an adult
student enrols himself. -/
def enrolmentResponsible (isMinor : Bool) : Declarant := if isMinor then .encarregado else .student

/-- Source: DN 6/2018 [corpo] art. 5 n.ºs 3, 4 and 5 (vigor 2026-04-15). Pre-school enrolment for school year `Y`:
3 by 15 September (or older) is regular; 3 between 16 September and 31 December is conditional on vacancy after the
art. 10 priorities; 3 between 1 January and the end of the ano letivo may enrol during the year, if there is a
vacancy, attending from the third birthday. -/
inductive PreschoolAdmission | regular | conditional | duringYear | notYet
  deriving DecidableEq, Repr

def preschoolAdmission (birth : Date) (Y : Nat) (endAnoLetivo : Date) : PreschoolAdmission :=
  if reaches birth 3 ⟨Y, 9, 15⟩ then .regular
  else if reaches birth 3 ⟨Y, 12, 31⟩ then .conditional
  else if reaches birth 3 endAnoLetivo then .duringYear
  else .notYet

/-- Source: DN 6/2018 [corpo] art. 5 n.ºs 6 and 7 (vigor 2026-04-15). 1st-cycle entry for school year `Y`:
compulsory for children turning 6 by 15 September; on request of the encarregado, subject to vacancy after the
art. 11 n.º 1 priorities, for those turning 6 between 16 September and 31 December. -/
inductive FirstCycleEntry | compulsory | onRequestIfVacancy | notYet
  deriving DecidableEq, Repr

def firstCycleEntry (birth : Date) (Y : Nat) : FirstCycleEntry :=
  if reaches birth 6 ⟨Y, 9, 15⟩ then .compulsory
  else if reaches birth 6 ⟨Y, 12, 31⟩ then .onRequestIfVacancy
  else .notYet

/-- Source: DN 6/2018 [corpo] art. 5 n.ºs 8 and 10 (vigor 2026-04-15). The exceptional authorisation to anticipate or
defer 1st-cycle enrolment must be issued at least 8 working days before the lists of admitted pupils. -/
def anticipationAuthorisationTimely (authorisedWD listsPublishedWD : Nat) : Bool :=
  authorisedWD + 8 ≤ listsPublishedWD

/-- Source: DN 6/2018 [corpo] art. 5 n.º 11 (vigor 2026-04-15). A student over 16 is deemed enrolled if registered
and attending a part-time, modular or per-subject course with assiduity, with proven authorisation of the
encarregado. -/
def deemedEnrolled (age : Nat) (registered assiduous partialRegime eeAuthorisation : Bool) : Bool :=
  16 ≤ age && registered && assiduous && partialRegime && eeAuthorisation

/-- Source: DN 6/2018 [corpo] art. 9 n.ºs 2, 6 and 7 (vigor 2026-04-15). Renewal steps in working days: the former
school validates a transfer request within 2 days; the first-preference school registers a vocational/artistic
candidate in SIGO within 5 days of the request; if not placed, the file is transferred to the next preference
within 5 days after the end of that period. -/
def transferValidationDue (requestWD : Nat) : Nat := requestWD + 2

def sigoRegistrationDue (requestReceivedWD : Nat) : Nat := requestReceivedWD + 5

def nextPreferenceTransferDue (requestReceivedWD : Nat) : Nat := sigoRegistrationDue requestReceivedWD + 5

/-- Source: DN 6/2018 [corpo] art. 9 n.º 5 (vigor 2026-04-15). Renewal is conditional until the distribution of
pupils among schools is concluded. -/
def renewalDefinitive (distributionConcluded : Bool) : Bool := distributionConcluded

/-- Source: DN 6/2018 [corpo] art. 9 n.ºs 9 and 10 (vigor 2026-04-15). When a renewal with cycle transition or school
transfer is not made in time, the former school informs AGSE, which decides an administrative placement. -/
def mustCommunicateToAgse (cycleTransitionOrTransfer renewedInTime : Bool) : Bool :=
  cycleTransitionOrTransfer && !renewedInTime

/-- Source: DN 6/2018 [corpo] art. 10 n.º 1 (vigor 2026-04-15). Main pre-school priority tier for school year `Y`
(1 = highest): 5 by 31 December, then 4 by 31 December, then 3 by 15 September, then 3 between 16 September and
31 December; `5` = no tier (enrolment only after the priorities, art. 5 n.º 5). -/
def preschoolTier (birth : Date) (Y : Nat) : Nat :=
  if reaches birth 5 ⟨Y, 12, 31⟩ then 1
  else if reaches birth 4 ⟨Y, 12, 31⟩ then 2
  else if reaches birth 3 ⟨Y, 9, 15⟩ then 3
  else if reaches birth 3 ⟨Y, 12, 31⟩ then 4
  else 5

/-- Every child who is 3 by 31 December of the school year's first year gets a tier. -/
theorem preschoolTier_covers (birth : Date) (Y : Nat) (h : reaches birth 3 ⟨Y, 12, 31⟩) :
    preschoolTier birth Y < 5 := by
  unfold preschoolTier
  split
  · omega
  · split
    · omega
    · split
      · omega
      · simp_all

/-- An older child (earlier birth date) is never placed in a lower main tier. -/
theorem older_never_lower_tier (a b : Date) (Y : Nat) (hab : a ≤ b) :
    preschoolTier a Y ≤ preschoolTier b Y := by
  have hab' : a.y * 10000 + a.m * 100 + a.d ≤ b.y * 10000 + b.m * 100 + b.d := hab
  have mono : ∀ n d, reaches b n d → reaches a n d := by
    intro n d h; rw [reaches_iff] at *; omega
  unfold preschoolTier
  by_cases h1 : reaches a 5 ⟨Y, 12, 31⟩
  · simp only [h1, if_true]; split <;> (try split) <;> (try split) <;> (try split) <;> omega
  · have h1b : ¬ reaches b 5 ⟨Y, 12, 31⟩ := fun h => h1 (mono _ _ h)
    simp only [h1, h1b, if_false]
    by_cases h2 : reaches a 4 ⟨Y, 12, 31⟩
    · simp only [h2, if_true]; split <;> (try split) <;> (try split) <;> omega
    · have h2b : ¬ reaches b 4 ⟨Y, 12, 31⟩ := fun h => h2 (mono _ _ h)
      simp only [h2, h2b, if_false]
      by_cases h3 : reaches a 3 ⟨Y, 9, 15⟩
      · simp only [h3, if_true]; split <;> (try split) <;> omega
      · have h3b : ¬ reaches b 3 ⟨Y, 9, 15⟩ := fun h => h3 (mono _ _ h)
        simp only [h3, h3b, if_false]
        by_cases h4 : reaches a 3 ⟨Y, 12, 31⟩
        · simp only [h4, if_true]; split <;> omega
        · have h4b : ¬ reaches b 3 ⟨Y, 12, 31⟩ := fun h => h4 (mono _ _ h)
          simp only [h4, h4b, if_false]; omega

/-- Art. 5 n.º 4 and art. 10 n.º 1 c) agree: the conditional pre-school enrolment of art. 5 is exactly the fourth
(lowest) tier of art. 10, for any birth date. -/
theorem conditional_iff_lowest_tier (birth : Date) (Y : Nat) (e : Date) :
    preschoolAdmission birth Y e = .conditional ↔ preschoolTier birth Y = 4 := by
  have k1 := reaches_iff birth 5 ⟨Y, 12, 31⟩
  have k2 := reaches_iff birth 4 ⟨Y, 12, 31⟩
  have k3 := reaches_iff birth 3 ⟨Y, 9, 15⟩
  have k4 := reaches_iff birth 3 ⟨Y, 12, 31⟩
  simp only at k1 k2 k3 k4
  unfold preschoolAdmission preschoolTier
  by_cases h3 : reaches birth 3 ⟨Y, 9, 15⟩
  · simp only [h3, if_true]
    split <;> (try split) <;> simp
  · by_cases h4 : reaches birth 3 ⟨Y, 12, 31⟩
    · have n5 : ¬ reaches birth 5 ⟨Y, 12, 31⟩ := by intro h; apply h3; rw [k3]; rw [k1] at h; omega
      have n4 : ¬ reaches birth 4 ⟨Y, 12, 31⟩ := by intro h; apply h3; rw [k3]; rw [k2] at h; omega
      simp [h3, h4, n5, n4]
    · have n5 : ¬ reaches birth 5 ⟨Y, 12, 31⟩ := by intro h; apply h4; rw [k4]; rw [k1] at h; omega
      have n4 : ¬ reaches birth 4 ⟨Y, 12, 31⟩ := by intro h; apply h4; rw [k4]; rw [k2] at h; omega
      simp only [h3, h4, n5, n4, if_false]
      split <;> simp

/-- Source: DN 6/2018 [corpo] art. 10 n.ºs 2 and 3, art. 2 n.ºs 3 and 4 (vigor 2026-04-15). A pre-school applicant
and the facts that drive the tie-breakers. -/
structure PreschoolApplicant where
  birth : Date
  isRenewal : Bool
  attendedThisSchoolLastYear : Bool
  specificNeeds : Bool
  childOfMinorStudentParent : Bool
  siblingAttendingGroup : Bool
  siblingSameHouseholdProven : Bool
  ase : Bool
  eeResidesInArea : Bool
  eeWorksInArea : Bool
  eeByDelegation : Bool      -- art. 2 n.º 1 a) iv)
  livesWithEeProven : Bool

/-- Source: DN 6/2018 [corpo] art. 2 n.º 3 (vigor 2026-04-15). For an encarregado under subalínea iv) the area
priorities d) to g) operate only if the child actually lives with him (proven by the AT household data). -/
def areaPrioritiesOperative (a : PreschoolApplicant) : Bool := !a.eeByDelegation || a.livesWithEeProven

/-- Source: DN 6/2018 [corpo] art. 10 n.ºs 1, 2 and 3 (vigor 2026-04-15). Sort key (lexicographically smaller =
served first): renewal of a child who attended the school, main tier, then tie-breakers a) to g) (0 = has it),
then age (earlier birth first). Art. 2 n.º 4: the sibling priority needs proof of the same household. -/
def preschoolKey (a : PreschoolApplicant) (Y : Nat) : List Nat :=
  let flag (b : Bool) : Nat := if b then 0 else 1
  let area := areaPrioritiesOperative a
  [ flag (a.isRenewal && a.attendedThisSchoolLastYear),
    preschoolTier a.birth Y,
    flag a.specificNeeds,
    flag a.childOfMinorStudentParent,
    flag (a.siblingAttendingGroup && a.siblingSameHouseholdProven),
    flag (area && a.ase && a.eeResidesInArea),
    flag (area && a.ase && a.eeWorksInArea),
    flag (area && a.eeResidesInArea),
    flag (area && a.eeWorksInArea),
    a.birth.key ]

def preschoolPrecedes (a b : PreschoolApplicant) (Y : Nat) : Bool := lexLt (preschoolKey a Y) (preschoolKey b Y)

/-- A delegate encarregado (art. 2 n.º 1 a) iv)) without proof that the child lives with him gains nothing from
residing or working in the area. -/
theorem delegate_without_cohabitation_no_area_gain (a : PreschoolApplicant) (Y : Nat)
    (hd : a.eeByDelegation = true) (hl : a.livesWithEeProven = false) :
    preschoolKey a Y = preschoolKey { a with eeResidesInArea := false, eeWorksInArea := false } Y := by
  simp [preschoolKey, areaPrioritiesOperative, hd, hl]

/-- Source: DN 6/2018 [corpo] art. 10 n.º 4 (vigor 2026-04-15). Contingent of 5 % of the vacancies for children of
contract/volunteer military personnel, exact, in milli-percent of a seat (100000 = one seat). -/
def militaryContingent (vacancies : Nat) : Nat := vacancies * 5000

theorem contingent_below_one_seat (v : Nat) (h : v < 20) : militaryContingent v < 100000 := by
  unfold militaryContingent; omega

/-- Source: DN 6/2018 [corpo] art. 16 n.º 2 (vigor 2026-04-15). Classes are constituted within 15 working days of
the date of the lists. -/
def classConstitutionDue (listsWD : Nat) : Nat := listsWD + 15

/-- Source: DN 6/2018 [corpo] art. 16 n.ºs 3 and 6 (vigor 2026-04-15). With no vacancy in any preferred school after
the priorities, the request waits at the last-preference school for administrative placement by AGSE. -/
inductive PlacementOutcome | placedAt (preferenceIndex : Nat) | awaitingAdministrativePlacement
  deriving DecidableEq, Repr

def placement (vacancyByPreference : List Bool) : PlacementOutcome :=
  match vacancyByPreference.findIdx? id with
  | some i => .placedAt i
  | none => .awaitingAdministrativePlacement

/-- Source: DN 6/2018 [corpo] art. 17 n.º 2 (vigor 2026-04-15). Number of schools to indicate on a transfer: five,
or all the existing ones where there are fewer. -/
def transferPreferencesRequired (schoolsInMunicipality : Nat) : Nat := min 5 schoolsInMunicipality

/-- A position in the school calendar: period (1-3) and ordinal of the day within it. -/
structure PeriodDay where
  period : Nat
  day : Nat

def PeriodDay.le (a b : PeriodDay) : Bool := a.period < b.period || (a.period == b.period && a.day ≤ b.day)

/-- Source: DN 6/2018 [corpo] art. 17 n.ºs 3 and 4 (vigor 2026-04-15). Course change may be authorised up to the 5th
working day of the 2nd period if there is a vacancy, unless the offer has its own regulation. -/
def courseChangeAllowed (requestWorkingDay : PeriodDay) (vacancy ownRegulation : Bool) : Bool :=
  !ownRegulation && vacancy && requestWorkingDay.le ⟨2, 5⟩

/-- Source: DN 6/2018 [corpo] art. 17 n.º 5 (vigor 2026-04-15). Holders of a secondary course may attend another
course or subjects only if there is a vacancy after the distribution of pupils. -/
def secondaryHolderAdmissible (vacancyAfterDistribution : Bool) : Bool := vacancyAfterDistribution

/-- Source: DN 6/2018 [corpo] art. 17 n.º 8 (vigor 2026-04-15). 12th-grade students reformulating their path by
change of course request it up to the 5th working day of the 3rd period. -/
def twelfthGradeChangeTimely (requestWorkingDay : PeriodDay) : Bool := requestWorkingDay.le ⟨3, 5⟩

/-- Source: DN 6/2018 [corpo] art. 17 n.º 9 (vigor 2026-04-15). Transfers only up to the 5th day of classes of the
2nd period, unless there is a proven change of residence. -/
def transferAllowed (requestClassDay : PeriodDay) (provenChangeOfResidence : Bool) : Bool :=
  provenChangeOfResidence || requestClassDay.le ⟨2, 5⟩

/-! ## Lei 60/2005 — CGA convergence -/

/-- Source: Lei 60/2005 [anexo] art. Anexo I (vigor 1900-01-01). Retirement age (months) from 1 January of `y`;
`none` before 2006. -/
def anexoIAgeMonths (y : Nat) : Option Nat :=
  if y < 2006 then none
  else if y ≥ 2015 then some 780
  else some (720 + 6 * (y - 2005))

/-- Source: Lei 60/2005 [anexo2] art. Anexo II (vigor 1900-01-01). Service (years) from 1 January of `y`; `none`
before 2008. -/
def anexoIIServiceYears (y : Nat) : Option Nat :=
  if y < 2008 then none
  else match y with
    | 2008 => some 33
    | 2009 => some 30
    | 2010 => some 25
    | 2011 => some 23
    | 2012 => some 21
    | 2013 => some 19
    | _ => some 17

example : anexoIAgeMonths 2006 = some 726 ∧ anexoIAgeMonths 2014 = some 774 ∧ anexoIAgeMonths 2015 = some 780 := by
  decide

/-- Source: Lei 60/2005 [decreto] art. 3 n.ºs 1 and 2 (vigor 2008-02-21). The EA art. 37 n.º 1 age rises to 65 in
2015 per annex I; the 36-year service condition falls to 17 years in 2014 per annex II. -/
def art3Schedule (y : Nat) : Option Nat × Option Nat := (anexoIAgeMonths y, anexoIIServiceYears y)

/-- Source: Lei 60/2005 [decreto] art. 3 n.º 3 (vigor 2008-02-21). Subscribers with at least 65 years of age and the
general-regime garantia period (parameter, in years) may retire. -/
def mayRetireAt65 (ageYears serviceYears garantiaYears : Nat) : Bool :=
  65 ≤ ageYears && garantiaYears ≤ serviceYears

/-- Annex I rises by 6 months a year and reaches 65 years in 2015 (art. 3 n.º 1). -/
theorem anexoI_monotone (y z : Nat) (h1 : 2006 ≤ y) (h : y ≤ z) :
    (anexoIAgeMonths y).getD 0 ≤ (anexoIAgeMonths z).getD 0 ∧ (anexoIAgeMonths z).getD 0 ≤ 780 := by
  unfold anexoIAgeMonths
  simp only [show ¬ y < 2006 by omega, show ¬ z < 2006 by omega, if_false]
  split <;> split <;> simp <;> omega

/-- The present annex II never reaches 36 years. Not a finding: the "anexo II" of art. 4 n.º 1 was
the earlier one, now annex III (see the header notes). -/
theorem anexoII_below_36 (y s : Nat) (h : anexoIIServiceYears y = some s) : s < 36 := by
  unfold anexoIIServiceYears at h
  split at h
  · simp at h
  · split at h <;> (simp at h; omega)

theorem anexoII_antitone : ∀ y, 2008 ≤ y → y < 2014 →
    ∃ a b, anexoIIServiceYears y = some a ∧ anexoIIServiceYears (y + 1) = some b ∧ b < a := by
  intro y h1 h2
  have : y = 2008 ∨ y = 2009 ∨ y = 2010 ∨ y = 2011 ∨ y = 2012 ∨ y = 2013 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl <;> exact ⟨_, _, rfl, rfl, by decide⟩

/-- Source: Lei 60/2005 [decreto] art. 4 n.º 1 (vigor 1900-01-01; revoked by Lei 11/2008). Service
for early retirement under EA art. 37-A n.ºs 1 and 4, "nos termos do anexo II", with the present
annex II. That annex was never in force together with art. 4 (see the header notes). -/
def earlyRetirementServiceLiteral (y : Nat) : Option Nat := anexoIIServiceYears y

/-- Source: Lei 60/2005 [decreto] art. 4 n.º 2 (vigor 1900-01-01; revoked by Lei 11/2008). For early
retirement up to 2014-12-31, the penalty may be computed on the annex I age reduced by 6 months per
full year of service above annex II (here the present one, see `earlyRetirementServiceLiteral`).
Returns the reduced reference age in months. -/
def art4ReducedAgeMonths (retirementYear serviceYears : Nat) : Option Nat :=
  if retirementYear > 2014 then none
  else match anexoIAgeMonths retirementYear, earlyRetirementServiceLiteral retirementYear with
    | some age, some req => some (age - 6 * (serviceYears - req))
    | _, _ => none

/-- With the present annex II (19 years in 2013), 40 years of service would give a 126-month
reduction, from 64 to 53.5 years. Not a finding: art. 4 was revoked when that annex was added (see
the header notes). -/
theorem literal_reduction_2013_40y : art4ReducedAgeMonths 2013 40 = some 642 := by decide

/-- Source: Lei 60/2005 [decreto] art. 5 n.º 1 a) (vigor 2019-08-18). R under the main reading: 80 % of the relevant
monthly remuneration, the result capped at 12 IAS. Units: 10⁻⁵ cent. -/
def rCapOnR (remuneration ias : Cents) : Int := min (scaled remuneration 80000) (scaled (12 * ias) 100000)

/-- Alternative reading: cap the remuneration at 12 IAS, then take 80 %. -/
def rCapOnRemuneration (remuneration ias : Cents) : Int := scaled (min remuneration (12 * ias)) 80000

theorem cap_readings_ordered (rem ias : Cents) (h : 0 ≤ ias) :
    rCapOnRemuneration rem ias ≤ rCapOnR rem ias := by
  unfold rCapOnRemuneration rCapOnR scaled; unfold Cents at *; omega

theorem cap_readings_differ : rCapOnR 1500 100 ≠ rCapOnRemuneration 1500 100 := by decide

/-- Source: Lei 60/2005 [decreto] art. 5 n.º 1 a) (vigor 2019-08-18). P1 = R x T1/40, T1 = months of service up to
2005-12-31 capped at 40 years. Numerator in units of 10⁻⁵ cent / 480. -/
def p1Numerator (r : Int) (monthsTo2005 : Nat) : Int := r * (min monthsTo2005 480 : Nat)

/-- Source: Lei 60/2005 [decreto] art. 5 n.º 1 b) (vigor 2019-08-18). P2 = RR x T2 x N, N = calendar years with
at least 120 days of registered pay from 2006, up to 40 years together with the years before 2006; no minimum or
maximum. `t2` is the annual accrual rate (milli-percent). Units: 10⁻⁵ cent. -/
def p2Scaled (rr : Cents) (t2 : Rate) (yearsFrom2006 yearsBefore2006 : Nat) : Int :=
  rr * t2 * (min yearsFrom2006 (40 - yearsBefore2006) : Nat)

/-- Source: Lei 60/2005 [decreto] art. 5 n.ºs 1, 3 and 4 (vigor 2019-08-18). Pension of a subscriber enrolled up to
1993-08-31: fs x (P1 + P2); fs (milli-percent, parameter set under n.º 2) is not applied to retirement by age limit
or absolute and permanent incapacity. Subscribers enrolled from 1993-09-01 follow the general regime (`none`).
Result in units of 1/(480 x 10^10) cent. -/
def pensionNumerator (enrolledBy1993_08_31 : Bool) (fs : Rate) (byAgeLimitOrIncapacity : Bool)
    (p1Num : Int) (p2 : Int) : Option Int :=
  if !enrolledBy1993_08_31 then none
  else
    let f : Rate := if byAgeLimitOrIncapacity then 100000 else fs
    some (f * (p1Num + 480 * p2))

/-- T1 counts at most 40 years: extra service before 2006 does not raise P1. -/
theorem p1_capped (r : Int) (m : Nat) (h : 480 ≤ m) : p1Numerator r m = p1Numerator r 480 := by
  simp [p1Numerator, Nat.min_eq_right h]

/-- Source: Lei 60/2005 [decreto] art. 6 n.ºs 1 and 2 (vigor 1900-01-01). Survivor pension for deaths after
2005-12-31 of a subscriber or pensioner retired from 2006 under art. 5 n.º 1: 50 % of P1 plus the general-regime
value derived from P2 (`generalRegimeOnP2`, parameter). Subscribers enrolled from 1993-09-01: general regime. -/
def survivorPension (enrolledFrom1993_09_01 : Bool) (p1 : Cents) (generalRegimeOnP2 : Cents) : Option Int :=
  if enrolledFrom1993_09_01 then none else some (scaled p1 50000 + scaled generalRegimeOnP2 100000)

/-- Source: Lei 60/2005 [decreto] art. 7 n.ºs 1 and 2 (vigor 1900-01-01). Safeguard: with 36 years of service and
age 60 by 2005-12-31 the subscriber may retire under the 2005 regime; with 36 years of service, early retirement
under the 2005 regime (penalties on the annex I age). -/
def safeguardOrdinary (serviceAt2005 ageAt2005 : Nat) : Bool := 36 ≤ serviceAt2005 && 60 ≤ ageAt2005

def safeguardEarly (serviceAt2005 : Nat) : Bool := 36 ≤ serviceAt2005

/-- Source: Lei 60/2005 [decreto] art. 7 n.ºs 3 and 5 (vigor 1900-01-01). Up to 2014-12-31 a safeguarded early
retiree gets the art. 4 n.º 2 reduction when more favourable (the larger pension), but the full-pension age can never
fall below the one under the regime of 2005-12-31. -/
def safeguardPension (retirementYear : Nat) (pension2005Regime pensionArt4Reduction : Cents) : Cents :=
  if retirementYear ≤ 2014 then max pension2005Regime pensionArt4Reduction else pension2005Regime

def fullPensionAge (ageUnderArt7 ageUnder2005Regime : Nat) : Nat := max ageUnderArt7 ageUnder2005Regime

theorem fullPensionAge_floor (a b : Nat) : b ≤ fullPensionAge a b := by unfold fullPensionAge; omega

/-! ## Lei 63/2007 — GNR -/

/-- Source: Lei 63/2007 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The Dia da Guarda is 3 May. -/
def isDiaDaGuarda (d : Date) : Bool := d.m == 5 && d.d == 3

/-- Source: Lei 63/2007 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Ranks in hierarchical order (highest first). -/
inductive Rank
  | tenenteGeneral | majorGeneral | coronel | tenenteCoronel | major | capitao | tenente | alferes
  | sargentoMor | sargentoChefe | sargentoAjudante | primeiroSargento | segundoSargento | furriel
  | caboMor | caboChefe | cabo | guardaPrincipal | guarda
  deriving DecidableEq, Repr

inductive Category | oficiais | sargentos | guardas
  deriving DecidableEq, Repr

inductive OfficerSub | generais | superiores | capitaes | subalternos
  deriving DecidableEq, Repr

def Rank.seniority : Rank → Nat
  | .tenenteGeneral => 0 | .majorGeneral => 1 | .coronel => 2 | .tenenteCoronel => 3 | .major => 4
  | .capitao => 5 | .tenente => 6 | .alferes => 7 | .sargentoMor => 8 | .sargentoChefe => 9
  | .sargentoAjudante => 10 | .primeiroSargento => 11 | .segundoSargento => 12 | .furriel => 13
  | .caboMor => 14 | .caboChefe => 15 | .cabo => 16 | .guardaPrincipal => 17 | .guarda => 18

def Rank.category (r : Rank) : Category :=
  if r.seniority ≤ 7 then .oficiais else if r.seniority ≤ 13 then .sargentos else .guardas

def Rank.officerSub (r : Rank) : Option OfficerSub :=
  if r.seniority ≤ 1 then some .generais
  else if r.seniority ≤ 4 then some .superiores
  else if r.seniority = 5 then some .capitaes
  else if r.seniority ≤ 7 then some .subalternos
  else none

/-- Source: Lei 63/2007 [corpo] art. 19 n.º 5 (vigor 1900-01-01). At most 11 general officers. -/
def generalOfficersWithinCap (count : Nat) : Bool := count ≤ 11

/-- Source: Lei 63/2007 [corpo] art. 19 n.ºs 3 and 4 (vigor 1900-01-01). Promotion to (or among) general officers is
by choice among officers with higher education and the qualifications required for contra-almirante/major-general,
and produces effects only after approval by the MAI minister and confirmation by the President of the Republic. -/
def generalPromotionEligible (isOfficer higherEducation complementaryQualifications : Bool) : Bool :=
  isOfficer && higherEducation && complementaryQualifications

def generalPromotionEffective (approvedByMAI confirmedByPR : Bool) : Bool := approvedByMAI && confirmedByPR

/-- Source: Lei 63/2007 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The comandante-geral is a tenente-general
appointed by joint order of the Prime Minister, the supervising minister and the defence minister, after hearing
the Council of Chiefs of Staff when the appointee is an Armed Forces general officer. -/
def comandanteGeralAppointmentValid (rank : Rank) (signedPM signedMinister signedDefence : Bool)
    (fromArmedForces councilOfChiefsHeard : Bool) : Bool :=
  rank == .tenenteGeneral && signedPM && signedMinister && signedDefence &&
    (!fromArmedForces || councilOfChiefsHeard)

/-- Source: Lei 63/2007 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Own competences may be delegated only in the 2.º
comandante-geral and in the heads of organs directly subordinate to the comandante-geral. -/
def delegationValid (delegateIsSecondCommander delegateHeadsDirectlySubordinateOrgan : Bool) : Bool :=
  delegateIsSecondCommander || delegateHeadsDirectlySubordinateOrgan

/-- Publication of Lei 63/2007 (DR n.º 213/2007, 2007-11-06, header of the DB record). -/
def lei63Publication : Date := ⟨2007, 11, 6⟩

/-- Source: Lei 63/2007 [corpo] art. 55 (vigor 1900-01-01). Entry into force 30 days after publication, except
art. 53, in force the day after publication. -/
def lei63EntryIntoForce (article : Nat) : Date :=
  if article = 53 then lei63Publication.addDays 1 else lei63Publication.addDays 30

example : lei63EntryIntoForce 1 = ⟨2007, 12, 6⟩ ∧ lei63EntryIntoForce 53 = ⟨2007, 11, 7⟩ := by decide +kernel

end Law.Acts.Varios.P1844
