import Law.Common

/-!
# Portaria 207/2011: recruitment procedures of the medical career (arts. 3, 5, 7, 8, 9, 12, 14-18, 22, 24, 25, 26-A, 28)

## Articles formalized
* 3: the two modalities (comum / reserva de recrutamento) and the 18-month cessation of a reserve procedure counted
  from the homologation of the final list.
* 5: the four mandatory publicity channels and their timing (BEP on the 1st working day after DR, website from the
  DR date, newspaper within 3 working days); n.º 3 contents of the full notice (alíneas a)-t)) and n.º 4 extract.
* 7: jury of 1 president + 2 effective + 2 substitute members; member eligibility (category, area, allied areas only
  when impossible, external jury when service directors are candidates); re-composition keeps all operations done.
* 8: jury deadlines (document access/certificates in 3 working days; evaluation elements fixed before publicity;
  schedule within 10 working days of the application deadline).
* 9: deliberation with all members present, by majority, nominal vote; when the minutes need individual scores.
* 12: application period 10-15 working days; 5 working days for urgent "assistente" procedures.
* 14: documents per category, consequences of missing documents (n.º 9), supplementary period (n.º 10-11),
  3 working days for services to issue documents, internal-candidate dispensation (n.º 6-7).
* 15-18: verification (10 working days), admission cut-off at the application deadline, convocation (5 / 3 working
  days), notification of excluded candidates (3 working days), start of the hearing period by notification form,
  jury reply in 10 or 20 working days (more than 100 interested), curricular evaluation 15 / 20 working days.
* 22: list deadline and final score 70 % curricular + 30 % practical exam on 0-20.
* 24: homologation deadline (3 working days) and competence (dirigente máximo, or the health minister).
* 25: recruitment threshold of 10 valores without rounding, order of the list, the n.º 4 bars and removal.
* 26-A: national/regional procedures: developing body (ACSS / ARS), jury, and the curricular score a)-j).
* 28: destruction/restitution of candidates' documents.

## Modelling choices and readings
* Working-day periods are counted on an abstract working-day index (`WD := Nat`); the calendar of working days is
  out of scope. Art. 17 n.º 1 b) "dilação de três dias" is added on the same index (the text does not say whether
  those are working days).
* Months/years (arts. 3 and 28) use `Law.Date`; `addMonths` lands on the same day of the target month, clamped to
  the month end (modelling choice).
* Scores are in hundredths of a valor (`Nat`, 20 valores = 2000). Art. 22's weighted mean is kept exact in
  ten-thousandths (`70*ac + 30*pp`), as art. 25 n.º 2 forbids rounding.
* 26-A n.º 6 a): "aproximada às décimas" read as round-half-up to tenths of the exact `(nota - 10) x 2/5`; a grade
  below 10 gives 0 (the text maps 10 to 0 and defines nothing below).
* 26-A n.º 6 i) "0,5 ou 1 valor, respetivamente": a holder of both degrees gets 1 (max reading). Under the
  additive reading the maximum total is 20,5, above the 0-20 scale of n.º 5 (`additive_degree_reading_exceeds_scale`),
  which supports the max reading. Under the max reading the parameter caps add up to exactly 20
  (`score26A_le_20`, `score26A_max_attained`).
* 14 n.º 11 makes the n.º 10 supplementary period mandatory for special-mobility workers whose application was filed
  by the managing entity; read as mandatory whether or not the delay is imputable to the candidate.
* 18 n.º 3 "no prazo máximo de 15 dias úteis, após a data de afixação ..., devendo a mesma estar concluída no prazo
  máximo de 20 dias úteis": the 20 days counted from the posting (default) or from the start; the two readings differ
  whenever the start is after posting day 0 and the end is beyond posting + 20 (`art18_readings_differ`).
* 7 n.º 2 "sempre que possível, ao serviço" and n.º 3 (doctors from other services) are judgment and are not gates.

## Notes (not findings)
* Art. 22 n.º 1 appears twice in the DB text, with 5 working days ("elaborar") and 10 working days ("preparar").
  This is a consolidation artefact; both are kept (`art22ListDeadline`) and the version is an input.
* Art. 24 n.º 3 refers to "o caso previsto no n.º 5 do artigo 7.º" (external jury when directors are candidates):
  consistent with art. 7 n.º 5.

## Findings
* Art. 25 n.º 2 in the procedures of 26-A (`no_years_no_orientation_never_recruitable`,
  `internship20_five_years_fails`; depends on the reading): «Apenas podem ser recrutados os
  candidatos que obtenham classificação final igual ou superior a 10 valores, sem arredondamentos».
  Art. 26-A n.º 1 applies the portaria to national/regional procedures «com as especificidades
  previstas nos números seguintes». The 26-A score is a grade on the «escala classificativa de 0 a
  20 valores» (n.º 5), the sum of the items of n.º 6.
  - If the minimum of art. 25 n.º 2 applies to that score, a candidate with no complete year in the
    specialty (b) and no orientation of interns (c) can reach at most 9 valores even with an
    internship grade of 20 and every other item maxed, so can never be recruited; a candidate with
    internship 20 and 5 years still fails without other items. This also reads internship time as
    not being «Tempo de exercício de funções na respetiva especialidade».
  - If the scoring of 26-A is one of those «especificidades» and displaces the minimum, those
    candidates can be recruited and the defect disappears. No definition encodes that second
    reading.

## Left out
Art. 8 n.º 1 a)-e), art. 9 n.º 2-3, 5, art. 16 n.º 2 forms and the CPA hearing itself, art. 26-A n.º 4 assessor
(procedural duties with no decidable condition beyond what is modelled).
-/

namespace Law.Acts.Portaria_207_2011.P007

open Law

/-- Working-day index. -/
abbrev WD := Nat

/-! ## Art. 3 -/

/-- Source: Portaria 207/2011 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The two modalities of the procedure. -/
inductive Modalidade | comum | reserva
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Comum if aimed at immediately filling vacant
posts in the staff map; reserva if aimed at future needs. -/
def modalidadeOf (immediateVacantPosts : Bool) : Modalidade :=
  if immediateVacantPosts then .comum else .reserva

/-- Calendar months added, same day clamped to the month end (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 207/2011 [corpo] art. 3 n.º 2 (vigor 1900-01-01). A reserve procedure ceases 18 months after
the homologation of the final list; `none` for the comum modality (no such term). -/
def cessation (mod : Modalidade) (homologation : Date) : Option Date :=
  match mod with
  | .comum => none
  | .reserva => some (addMonths homologation 18)

/-- Source: Portaria 207/2011 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Whether the procedure is still alive. -/
def procedureAlive (mod : Modalidade) (homologation today : Date) : Bool :=
  match cessation mod homologation with
  | none => true
  | some c => decide (today < c)

example : cessation .reserva ⟨2024, 8, 31⟩ = some ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 5 -/

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 1 (vigor 2015-08-04). Days (working-day index) on which each
mandatory channel became available; `none` = not used. -/
structure Publicity where
  dr : WD
  bep : Option WD
  website : Option WD
  newspaper : Option WD

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 1 a)-d) (vigor 2015-08-04). All four channels used in time: BEP by
the 1st working day after DR, website from the DR date, national newspaper within 3 working days. -/
def art5Timely (p : Publicity) : Bool :=
  match p.bep, p.website, p.newspaper with
  | some b, some w, some j => b ≤ p.dr + 1 && w ≤ p.dr && j ≤ p.dr + 3
  | _, _, _ => false

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 3 (vigor 2015-08-04). Mandatory elements of the full notice
(alíneas a)-t); the list is "designadamente", i.e. a minimum). -/
inductive NoticeItem
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t
  deriving DecidableEq, Repr

def allNoticeItems : List NoticeItem := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q, .r, .s, .t]

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 3 (vigor 2015-08-04). The full notice contains every element. -/
def fullNoticeOk (present : List NoticeItem) : Bool := allNoticeItems.all (present.contains ·)

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 4 (vigor 2015-08-04). Mandatory contents of the extract. -/
structure Extract where
  entity : Bool
  numberAndPosts : Bool
  careerCategoryArea : Bool
  applicationPeriod : Bool
  drReference : Bool

/-- Source: Portaria 207/2011 [corpo] art. 5 n.º 4 (vigor 2015-08-04). The extract mentions all required items. -/
def extractOk (e : Extract) : Bool :=
  e.entity && e.numberAndPosts && e.careerCategoryArea && e.applicationPeriod && e.drReference

/-! ## Art. 7 -/

/-- Source: Portaria 207/2011 [corpo] art. 7 n.º 1 (vigor 2015-08-04). Jury composition counts. -/
structure Jury where
  president : Nat
  effective : Nat
  substitutes : Nat

/-- Source: Portaria 207/2011 [corpo] art. 7 n.º 1 (vigor 2015-08-04). One president, two effective and two
substitute members. -/
def juryShapeOk (j : Jury) : Bool := j.president == 1 && j.effective == 2 && j.substitutes == 2

/-- A prospective jury member. -/
structure Member where
  categoryRank : Nat
  sameArea : Bool
  alliedArea : Bool
  fromOutsideService : Bool

/-- Source: Portaria 207/2011 [corpo] art. 7 n.º 2, 4, 5 (vigor 2015-08-04). Category equal or higher; same
professional area, or an allied area only when a same-area jury is impossible; from outside the service when
directors of that service are candidates. -/
def memberEligible (procRank : Nat) (sameAreaJuryImpossible directorsAreCandidates : Bool) (m : Member) : Bool :=
  procRank ≤ m.categoryRank
  && (m.sameArea || (sameAreaJuryImpossible && m.alliedArea))
  && (!directorsAreCandidates || m.fromOutsideService)

/-- Source: Portaria 207/2011 [corpo] art. 7 n.º 6-8 (vigor 2015-08-04). A re-composed jury takes over all
operations already done: the operations done before the change are preserved. -/
def operationsAfterRecomposition (doneBefore : List String) : List String := doneBefore

theorem allied_only_when_impossible (r : Nat) (d : Bool) (m : Member) (h : m.sameArea = false) :
    memberEligible r false d m = false := by
  simp [memberEligible, h]

/-! ## Art. 8 -/

/-- Source: Portaria 207/2011 [corpo] art. 8 n.º 1 f) (vigor 1900-01-01). Access to minutes/certificates within 3
working days of the written request. -/
def documentAccessTimely (request delivered : WD) : Bool := delivered ≤ request + 3

/-- Source: Portaria 207/2011 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Parameters, weights, grid and final valuation
system fixed before publicity. -/
def evaluationElementsTimely (fixedOn publicity : WD) : Bool := fixedOn < publicity

/-- Source: Portaria 207/2011 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Jury schedule fixed within the 10 working days
after the application deadline. -/
def scheduleTimely (appDeadline fixedOn : WD) : Bool := fixedOn ≤ appDeadline + 10

/-! ## Art. 9 -/

/-- Source: Portaria 207/2011 [corpo] art. 9 n.º 1 (vigor 1900-01-01). A deliberation passes with all (3) members
effectively present and a majority of nominal votes in favour. -/
def deliberationPasses (present yes : Nat) : Bool := present == 3 && 3 < 2 * yes

/-- Source: Portaria 207/2011 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Minutes need each member's individual scores
and reasons when the jury is not unanimous. -/
def minutesNeedIndividualScores (unanimous : Bool) : Bool := !unanimous

/-- With three members voting yes/no, exactly one side always has a majority: no ties. -/
theorem no_tie (yes : Nat) (h : yes ≤ 3) :
    deliberationPasses 3 yes = true ∨ deliberationPasses 3 (3 - yes) = true := by
  simp [deliberationPasses]; omega

/-- A deliberation with one member absent never passes, whatever the vote. -/
theorem absent_member_blocks (yes : Nat) : deliberationPasses 2 yes = false := by
  simp [deliberationPasses]

/-! ## Art. 12 -/

/-- Source: Portaria 207/2011 [corpo] art. 12 n.º 1-2 (vigor 2015-08-04). Admissible application period (working
days from DR publication): 5 for a reasoned urgent procedure for "assistente", otherwise 10 to 15. -/
def applicationPeriodOk (urgentReasoned assistente : Bool) (days : Nat) : Bool :=
  if urgentReasoned && assistente then days == 5 else 10 ≤ days && days ≤ 15

/-- Urgency without the assistente category does not shorten the period. -/
theorem urgency_only_for_assistente (d : Nat) :
    applicationPeriodOk true false d = applicationPeriodOk false false d := by
  simp [applicationPeriodOk]

/-! ## Art. 14 -/

/-- Categories relevant to the documents rule. -/
inductive Category | assistente | assistenteGraduado | assistenteGraduadoSenior
  deriving DecidableEq, Repr

inductive Doc | specialistOrConsultantDegree | publicServiceLink | ordemMedicos | cv5 | managementPlan5
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 14 n.º 1-2 (vigor 2013-12-11). Documents required: degree, public-service
link (or its requirements), Ordem dos Médicos registration, five CVs; plus five copies of a management plan for
assistente graduado sénior. -/
def requiredDocs (c : Category) : List Doc :=
  [.specialistOrConsultantDegree, .publicServiceLink, .ordemMedicos, .cv5] ++
    (if c = .assistenteGraduadoSenior then [.managementPlan5] else [])

/-- Source: Portaria 207/2011 [corpo] art. 14 n.º 5 (vigor 2013-12-11). Services issue requested documents within 3
working days of the request. -/
def issueTimely (request issued : WD) : Bool := issued ≤ request + 3

/-- Source: Portaria 207/2011 [corpo] art. 14 n.º 6-7 (vigor 2013-12-11). An internal candidate need not prove CV
facts that are stated to be in the personal file. -/
def mustProveCvFact (internal statedInFile : Bool) : Bool := !(internal && statedInFile)

inductive MissingDocEffect | exclusion | noEmploymentRelation
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 14 n.º 9 (vigor 2013-12-11). Missing documents: exclusion if the notice
makes them necessary for admission or evaluation; otherwise the employment relation cannot be constituted. -/
def missingDocEffect (preventsAdmissionOrEvaluation : Bool) : MissingDocEffect :=
  if preventsAdmissionOrEvaluation then .exclusion else .noEmploymentRelation

inductive ExtraPeriod | mandatory | discretionary | unavailable
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 14 n.º 10-11 (vigor 2013-12-11). Supplementary period: mandatory for a
special-mobility worker whose application was filed only by the managing entity; otherwise available (at the jury's
or employer's discretion) when the delay is not due to the candidate's intent or negligence. -/
def extraPeriod (specialMobilityFiledByManager notImputable : Bool) : ExtraPeriod :=
  if specialMobilityFiledByManager then .mandatory
  else if notImputable then .discretionary else .unavailable

/-! ## Arts. 15-18 -/

/-- Source: Portaria 207/2011 [corpo] art. 15 n.º 1 (vigor 2015-08-04). Verification within 10 working days after
the application deadline. -/
def verificationTimely (appDeadline done : WD) : Bool := done ≤ appDeadline + 10

/-- Source: Portaria 207/2011 [corpo] art. 15 n.º 3 (vigor 2015-08-04). Admissible only if the legal requirements
are met by the application deadline. -/
def admissible (requirementsMetOn : Option WD) (appDeadline : WD) : Bool :=
  match requirementsMetOn with
  | some d => d ≤ appDeadline
  | none => false

/-- Source: Portaria 207/2011 [corpo] art. 15 n.º 4 (vigor 2015-08-04). With no exclusions, convocation within 5
working days after the end of verification. -/
def convocationNoExclusionsTimely (verificationEnd conv : WD) : Bool := conv ≤ verificationEnd + 5

/-- Source: Portaria 207/2011 [corpo] art. 16 n.º 1 (vigor 2015-08-04). Excluded candidates notified for the hearing
within 3 working days after the end of verification. -/
def exclusionNoticeTimely (verificationEnd notice : WD) : Bool := notice ≤ verificationEnd + 3

/-- Source: Portaria 207/2011 [corpo] art. 16 n.º 2 (vigor 2015-08-04). The four admissible notification forms. -/
inductive NoticeForm | email (receipt : WD) | registeredLetter (registered : WD) | personal (on : WD)
  | drNotice (published : WD)

/-- Source: Portaria 207/2011 [corpo] art. 17 n.º 1 (vigor 2015-08-04). Day from which the hearing period counts:
email receipt, registration plus 3 days of postal delay, personal notification, or DR publication. -/
def hearingStart : NoticeForm → WD
  | .email r => r
  | .registeredLetter r => r + 3
  | .personal d => d
  | .drNotice p => p

/-- Source: Portaria 207/2011 [corpo] art. 17 n.º 2-3 (vigor 2015-08-04). Working days for the jury to decide the
hearing: 10, or 20 when more than 100 interested parties were heard. -/
def hearingReplyDays (heard : Nat) : Nat := if 100 < heard then 20 else 10

theorem hearing_cliff : hearingReplyDays 100 = 10 ∧ hearingReplyDays 101 = 20 := by decide

/-- Source: Portaria 207/2011 [corpo] art. 18 n.º 1-2 (vigor 2015-08-04). Admitted candidates convoked (and
non-presence methods started) within 3 working days. -/
def admittedConvocationTimely (from_ conv : WD) : Bool := conv ≤ from_ + 3

/-- Source: Portaria 207/2011 [corpo] art. 18 n.º 3 (vigor 2015-08-04). Curricular evaluation: start within 15
working days after posting the list; conclusion within 20 working days, counted from posting (`fromStart = false`,
default) or from the start. -/
def curricularTimely (fromStart : Bool) (posting start finish : WD) : Bool :=
  start ≤ posting + 15 && start ≤ finish &&
    (if fromStart then finish ≤ start + 20 else finish ≤ posting + 20)

theorem art18_readings_differ :
    curricularTimely true 0 10 25 = true ∧ curricularTimely false 0 10 25 = false := by decide

/-! ## Art. 22 -/

/-- Source: Portaria 207/2011 [corpo] art. 22 n.º 1 (vigor 2015-08-04). Deadline for the classification list:
the DB text carries two versions of n.º 1, 5 working days ("elaborar") and 10 working days ("preparar"). -/
def art22ListDeadline (fiveDayVersion : Bool) : Nat := if fiveDayVersion then 5 else 10

/-- Source: Portaria 207/2011 [corpo] art. 22 n.º 2 (vigor 2015-08-04). Final score, exact, in ten-thousandths of a
valor: 70 % curricular evaluation and discussion + 30 % practical exam (inputs in hundredths, 0-2000). -/
def finalScore22 (curricular practical : Nat) : Nat := 70 * curricular + 30 * practical

theorem finalScore22_le_20 (a p : Nat) (ha : a ≤ 2000) (hp : p ≤ 2000) : finalScore22 a p ≤ 200000 := by
  unfold finalScore22; omega

/-! ## Art. 25 -/

/-- Source: Portaria 207/2011 [corpo] art. 25 n.º 2 (vigor 2015-08-04). Final score (ten-thousandths of a valor)
at least 10 valores, without rounding. -/
def passesThreshold (scoreTenThousandths : Nat) : Bool := 100000 ≤ scoreTenThousandths

/-- Source: Portaria 207/2011 [corpo] art. 25 n.º 4 (vigor 2015-08-04). Situations barring recruitment of an approved
candidate. -/
structure Bars where
  refusesRecruitment : Bool
  refusesNegotiatedPay : Bool
  invalidDocuments : Bool
  lateDocuments : Bool
  noShowImputable : Bool

def Bars.any (b : Bars) : Bool :=
  b.refusesRecruitment || b.refusesNegotiatedPay || b.invalidDocuments || b.lateDocuments || b.noShowImputable

/-- Source: Portaria 207/2011 [corpo] art. 25 n.º 2, 4, 5 (vigor 2015-08-04). Recruitable: passes the threshold and
is in none of the n.º 4 situations (which also remove the candidate from the list). -/
def recruitable (score : Nat) (b : Bars) : Bool := passesThreshold score && !b.any

/-- Source: Portaria 207/2011 [corpo] art. 25 n.º 3 (vigor 2015-08-04). Posts are filled following the homologated
order: the first `posts` recruitable candidates of the list (list of (score, bars) in list order). -/
def recruited (posts : Nat) (list : List (Nat × Bars)) : List (Nat × Bars) :=
  (list.filter (fun c => recruitable c.1 c.2)).take posts

/-- Under art. 22, curricular evaluation alone passes exactly from 14,29 valores. -/
theorem curricular_alone_threshold (a : Nat) :
    passesThreshold (finalScore22 a 0) = true ↔ 1429 ≤ a := by
  simp [passesThreshold, finalScore22]; omega

/-- Under art. 22, the practical exam alone can never reach 10. -/
theorem practical_alone_fails (p : Nat) (hp : p ≤ 2000) : passesThreshold (finalScore22 0 p) = false := by
  simp [passesThreshold, finalScore22]; omega

/-! ## Art. 24 -/

/-- Source: Portaria 207/2011 [corpo] art. 24 n.º 2 (vigor 2015-08-04). List submitted to homologation within 3
working days after the hearing. -/
def homologationSubmissionTimely (hearingEnd submitted : WD) : Bool := submitted ≤ hearingEnd + 3

inductive Homologator | dirigenteMaximo | healthMinister
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 24 n.º 2-3 (vigor 2015-08-04). Homologation by the dirigente máximo,
or by the health minister when directors are candidates (art. 7 n.º 5) or the dirigente máximo sits in the jury. -/
def homologator (directorsAreCandidates dirigenteInJury : Bool) : Homologator :=
  if directorsAreCandidates || dirigenteInJury then .healthMinister else .dirigenteMaximo

/-! ## Art. 26-A -/

inductive Developer | acss | ars
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2011 [corpo] art. 26-A n.º 2 (vigor 1900-01-01). National procedures are run by ACSS; hospital
specialties may be regional (run by the competent ARS) if a reasoned ministerial despacho recognises specific
technical-professional conditions. -/
def developer (hospitalSpecialty despachoRegional : Bool) : Developer :=
  if hospitalSpecialty && despachoRegional then .ars else .acss

/-- Source: Portaria 207/2011 [corpo] art. 26-A n.º 3 (vigor 1900-01-01). Same jury shape as art. 7 n.º 1. -/
def jury26AShapeOk (j : Jury) : Bool := juryShapeOk j

inductive Degree | none | mestrado | doutoramento
  deriving DecidableEq, Repr

/-- Inputs of the 26-A curricular evaluation. -/
structure Curriculum where
  internshipGrade : Nat       -- 0-2000
  completeYears : Nat
  internsOriented : Nat        -- last 10 years
  nationalWorkingGroup : Bool
  multidisciplinaryTeam : Bool
  trainingGiven : Nat          -- actions >= 4 h, last 5 years
  trainingAttended : Nat       -- actions >= 7 h, last 5 years
  postgraduate : Bool
  degree : Degree
  articles : Nat
  interventions : Nat

/-- Source: Portaria 207/2011 [corpo] art. 26-A n.º 6 a) (vigor 1900-01-01). (nota - 10) x 2/5 rounded half-up to
tenths, in hundredths; 0 at or below 10. -/
def itemA (g : Nat) : Nat := ((g - 1000) * 4 + 50) / 100 * 10

example : itemA 2000 = 400 ∧ itemA 1730 = 290 ∧ itemA 1000 = 0 := by decide

/-- Source: Portaria 207/2011 [corpo] art. 26-A n.º 6 i) (vigor 1900-01-01). 0,5 for a master's, 1 for a doctorate. -/
def itemI : Degree → Nat
  | .none => 0
  | .mestrado => 50
  | .doutoramento => 100

/-- Source: Portaria 207/2011 [corpo] art. 26-A n.º 5-6 (vigor 1900-01-01). Curricular score of national/regional
procedures, in hundredths: a) internship, b) 1/year up to 8, c) 0,5/intern up to 3, d) 0,5, e) 0,5, f) 0,2/action up
to 1, g) 0,1/action up to 0,7, h) 0,3, i) degree, j) 0,25/article + 0,1/intervention up to 1. -/
def score26A (c : Curriculum) : Nat :=
  itemA c.internshipGrade
  + min c.completeYears 8 * 100
  + min (c.internsOriented * 50) 300
  + (if c.nationalWorkingGroup then 50 else 0)
  + (if c.multidisciplinaryTeam then 50 else 0)
  + min (c.trainingGiven * 20) 100
  + min (c.trainingAttended * 10) 70
  + (if c.postgraduate then 30 else 0)
  + itemI c.degree
  + min (c.articles * 25 + c.interventions * 10) 100

theorem itemA_le (g : Nat) (h : g ≤ 2000) : itemA g ≤ 400 := by unfold itemA; omega

theorem itemI_le (d : Degree) : itemI d ≤ 100 := by cases d <;> decide

/-- Under the max reading of i), the caps sum to at most 20 valores. -/
theorem score26A_le_20 (c : Curriculum) (h : c.internshipGrade ≤ 2000) : score26A c ≤ 2000 := by
  have := itemA_le _ h
  have := itemI_le c.degree
  unfold score26A
  split <;> split <;> split <;> omega

/-- ... and 20 is attained. -/
theorem score26A_max_attained :
    score26A ⟨2000, 8, 6, true, true, 5, 7, true, .doutoramento, 4, 0⟩ = 2000 := by decide

/-- Additive reading of i) (both degrees counted): the maximum becomes 20,5, beyond the 0-20 scale of n.º 5. -/
theorem additive_degree_reading_exceeds_scale :
    score26A ⟨2000, 8, 6, true, true, 5, 7, true, .doutoramento, 4, 0⟩ + 50 = 2050 := by decide

/-- Finding (depends on the reading): without a complete year in the specialty and without
orientation of interns, the 26-A score is at most 9 valores, so the candidate can never be recruited
if the minimum of 10 of art. 25 n.º 2 applies to it. If the «especificidades» of 26-A displace that
minimum, the candidate can be recruited. -/
theorem no_years_no_orientation_never_recruitable (c : Curriculum) (b : Bars)
    (hg : c.internshipGrade ≤ 2000) (hy : c.completeYears = 0) (hi : c.internsOriented = 0) :
    score26A c ≤ 900 ∧ recruitable (score26A c * 100) b = false := by
  have := itemA_le _ hg
  have := itemI_le c.degree
  have h9 : score26A c ≤ 900 := by
    unfold score26A; rw [hy, hi]; split <;> split <;> split <;> omega
  refine ⟨h9, ?_⟩
  simp [recruitable, passesThreshold]; omega

/-- Internship grade 20 and five complete years, nothing else: 9 valores, not recruitable if the
minimum of art. 25 n.º 2 applies to the 26-A score. -/
theorem internship20_five_years_fails (b : Bars) :
    recruitable (score26A ⟨2000, 5, 0, false, false, 0, 0, false, .none, 0, 0⟩ * 100) b = false := by
  simp [recruitable, passesThreshold, score26A, itemA, itemI]

/-! ## Art. 28 -/

/-- Source: Portaria 207/2011 [corpo] art. 28 n.º 1-2 (vigor 1900-01-01). Documents may be destroyed once a year has
passed after the procedure ceased without a restitution request, and, if the procedure was judicially challenged,
only after the judicial decision has been executed. -/
def mayDestroy (cessation today : Date) (restitutionRequested challenged decisionExecuted : Bool) : Bool :=
  !restitutionRequested && decide (addMonths cessation 12 ≤ today) && (!challenged || decisionExecuted)

/-- Source: Portaria 207/2011 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Restitution of documents of a judicially
challenged procedure only after execution of the decision. -/
def mayRestitute (challenged decisionExecuted : Bool) : Bool := !challenged || decisionExecuted

theorem challenge_blocks_destruction (c t : Date) (r : Bool) : mayDestroy c t r true false = false := by
  simp [mayDestroy]

end Law.Acts.Portaria_207_2011.P007
