import Law.Common
import Law.Prazos.Counting

/-!
# DL 48405/1968: careers of the Direcção-Geral das Contribuições e Impostos (batch 007)

## Articles formalized
* 3: aspirante traineeship, admission exam after one year, one repeat, the 12-valores threshold (§ 1) and the
  outcomes of one or two exams (§ 2: escriturário de 1.ª classe or dismissal).
* 5: two-grade preparation course; approval in both grades gives the annex salary (§ 1); two failures in a grade fix
  the category, with option for terceiro-oficial and dispensation from its concurso if grade 1 was passed (§ 2);
  oficiais attending the course are outside §§ 1-2 (§ 3).
* 6: access to secretário de finanças de 3.ª classe, ranking by classification, promotion to 2.ª/1.ª with three years
  in the class; chefia bar of § 4; transitional recruitment of § 5.
* 7: admission to concursos for primeiro, segundo and terceiro-oficial; § único: who heads section services.
* 11: provision of the Serviço de Prevenção e Fiscalização Tributária (a, b, c).
* 12: transitional rules for officials in service in 1968 (a, b, d, f, § 1 dates, § 2 one-year service).
* 13: military service: dispensation and equivalence exam; § único: extraordinary concurso requested within six months.
* 20: counting of prior service for retirement; § 1 enrolment of former escrivães entering after 55; § 2 180-day period.
* 21: class of the repartições de finanças (1.ª / 2.ª / 3.ª) from five-year averages of documents and receipts.

## Modelling choices and readings
* Grades are whole valores (0-20). The pass mark of the exams and courses is not stated in these articles: parameter
  `passMark`. Escudos are in centavos (`Cents`): 15000000$00 = 1 500 000 000.
* 3: § 2 "em um ou em dois concursos sucessivos" is read together with the body (one repeat after failure or unjustified
  absence) and § 1 (option to prolong after an approval below 12): the § 2 consequences fall when no further exam is
  available (the second exam, or the first if the trainee did not prolong). A justified absence consumes no attempt.
* 5 § 2: "aprovação no 1.º ano do curso" is read as approval in the 1.º grau (two grades over two years).
* 6 § 3 applies "para efeitos do disposto no § 1.º", and § 1 is revoked: § 3 has no remaining trigger (note, not a
  finding: the effect comes from the revocation, not from a wrong reference). It is not formalized.
* 11 b): whether "quando o Ministro determinar" also governs the route of the immediately inferior class with special
  exam is unclear: `verifierReadingA` (governs both) and `verifierReadingB` (only the same-class route);
  A implies B (`verifierA_implies_B`), they agree with a determination, and `verifier_readings_differ` gives a case.
* 12 § 1 speaks of "a equiparação a que se refere a alínea c)", while the word "equiparados" appears in f); read
  literally, the 1 July 1968 date is attached to c) as written.
* 13 § único: "seis meses imediatos" counted from the return, end by the CC 279 c) month rule (`Law.Prazos.addMonths`).
* 20 § 1: the age limit and the entry into force of DL 44181 are not given here: parameters. 20 § 2: the entry into
  force of this decree-law is not in the DB text (vigor 1900-01-01 is a placeholder): parameter; days are calendar days,
  start day excluded.
* 21: "se verifique a média anual de N documentos e X de receita" is read as "at least" both figures.

## Theorems
* `art3_twelve_always_concursado`, `art3_second_exam_terminal`.
* `art5_7_grade1_route`: an aspirante concursado who passed grade 1 can reach terceiro-oficial (art. 7 concurso or
  art. 5 § 2 dispensation) only after failing a grade twice.
* `art6_promotion_takes_six_years`: from 3.ª to 1.ª classe needs at least six years in class.
* `verifier_readings_differ`.
* `art20_no_prior_needs_fifteen_years_left`: without prior countable service, enrolment needs 15 years to the age limit,
  so nobody entering after 55 qualifies on future service alone if the age limit is at most 70.
* `art21_mono`, `art21_former_first_class_inversion`: the grandfather clause of b) protects only repartições now of 2.ª
  classe; a repartição now of 1.ª classe (not a district seat) with the same movement falls to 3.ª. Not reported as a
  finding: § 1 subjects the update to art. 23 of the Organização, not read in this batch, which may regulate downgrades.

## Findings
None.

## Left out
The remission to art. 49 § 3 of the Organização (concurso procedure), the indemnity computation of art. 20 (remission to
DL 26503 and DL 41387), the annex salary map, 12 c) and e) (category conservation / integration, nothing to decide),
21 § 2 (ministerial discretion to keep officials until the sexénio).
-/

namespace Law.Acts.DL_48405_1968.P007

open Law

/-! ## Article 3 -/

/-- Result of one sitting of the admission exam. -/
inductive ExamResult
  | absentJustified
  | absentUnjustified
  | graded (g : Nat)
  deriving DecidableEq, Repr

inductive Art3Outcome
  | concursado            -- § 1: automatic category of aspirante concursado
  | chooseEscritOrProlong -- § 1: option escriturário de 1.ª classe or prolong until the next exam
  | escriturario1         -- § 2: passes to the quadro of escriturários de 1.ª classe
  | retake                -- body: may repeat once (failure or unjustified absence)
  | dismissed             -- § 2: desligado do serviço, contract rescinded
  | stillTrainee          -- justified absence: no attempt consumed (reading)
  deriving DecidableEq, Repr

/-- Source: DL 48405/1968 [decreto] art. 3 (vigor 1900-01-01). Outcome of the admission exam; `attempt` is 1 or 2
(any value ≥ 2 is the last permitted exam); `prolonged` says whether the trainee chose prolongation after a first
approval below 12 (only relevant for `escriturario1` at attempt 2). -/
def art3Outcome (passMark : Nat) (attempt : Nat) : ExamResult → Art3Outcome
  | .absentJustified => .stillTrainee
  | .absentUnjustified => if attempt ≤ 1 then .retake else .dismissed
  | .graded g =>
    if 12 ≤ g then .concursado
    else if passMark ≤ g then (if attempt ≤ 1 then .chooseEscritOrProlong else .escriturario1)
    else if attempt ≤ 1 then .retake else .dismissed

/-- Source: DL 48405/1968 [decreto] art. 3 § 1 (vigor 1900-01-01). After an approval below 12 on the first exam the
trainee who does not prolong passes to escriturário de 1.ª classe (§ 2 "em um ... concurso"). -/
def art3AfterOption (prolong : Bool) : Art3Outcome :=
  if prolong then .stillTrainee else .escriturario1

/-- Source: DL 48405/1968 [decreto] art. 3 § 2 (vigor 1900-01-01). Dismissal takes effect after the publication of
the classification list in the Diário do Governo. -/
def art3DismissalEffective (listPublished : Option Date) (d : Date) : Bool :=
  match listPublished with
  | some p => decide (p < d)
  | none => false

theorem art3_twelve_always_concursado (pm a g : Nat) (h : 12 ≤ g) :
    art3Outcome pm a (.graded g) = .concursado := by
  simp [art3Outcome, h]

/-- At the second exam nothing is left open: no retake and no option (justified absence aside). -/
theorem art3_second_exam_terminal (pm a : Nat) (r : ExamResult) (ha : 2 ≤ a)
    (hr : r ≠ .absentJustified) :
    art3Outcome pm a r ∈ [.concursado, .escriturario1, .dismissed] := by
  have h1 : ¬ a ≤ 1 := by omega
  cases r with
  | absentJustified => exact absurd rfl hr
  | absentUnjustified => simp [art3Outcome, h1]
  | graded g =>
    simp only [art3Outcome, h1, if_false]
    split <;> (try split) <;> simp

/-! ## Article 5 -/

structure CourseRecord where
  isOficial : Bool   -- § 3: an oficial attending to transit to the quadro técnico
  passed1 : Bool
  passed2 : Bool
  fails1 : Nat
  fails2 : Nat
  deriving Repr

/-- Source: DL 48405/1968 [decreto] art. 5 § 1 (vigor 1900-01-01). Approval in grades 1 and 2 gives, without
formalities, the right to the salary of the annex map; § 3: not for oficiais. -/
def art5AnnexSalaryRight (r : CourseRecord) : Bool := !r.isOficial && r.passed1 && r.passed2

/-- Source: DL 48405/1968 [decreto] art. 5 § 2 (vigor 1900-01-01). Two failures in any grade fix the category of
aspirante concursado with the current salary; § 3: not for oficiais. -/
def art5Fixed (r : CourseRecord) : Bool := !r.isOficial && (2 ≤ r.fails1 || 2 ≤ r.fails2)

/-- Source: DL 48405/1968 [decreto] art. 5 § 2 (vigor 1900-01-01). Those fixed may opt for terceiro-oficial, dispensed
from its concurso if they passed the first year (read: grade 1). -/
def art5TerceiroWithoutConcurso (r : CourseRecord) : Bool := art5Fixed r && r.passed1

/-! ## Article 6 -/

structure Sec3Candidate where
  concursado : Bool
  requested : Bool
  oficialCourse : Bool   -- oficial who attended the course under art. 5 § 3
  has2grau : Bool
  classification : Nat
  deriving Repr

/-- Source: DL 48405/1968 [decreto] art. 6 (vigor 1977-04-14). Nomination to secretário de finanças de 3.ª classe:
aspirantes concursados who request it, or oficiais under art. 5 § 3, holding the 2.º grau of the course. -/
def art6Eligible3 (c : Sec3Candidate) : Bool :=
  c.has2grau && ((c.concursado && c.requested) || c.oficialCourse)

/-- Source: DL 48405/1968 [decreto] art. 6 (vigor 1977-04-14). Order of nomination: by classification, in either case
(concursados and oficiais in one list). -/
def art6Before (a b : Sec3Candidate) : Bool :=
  art6Eligible3 a && (!art6Eligible3 b || decide (b.classification < a.classification))

/-- Source: DL 48405/1968 [decreto] art. 6 (vigor 1977-04-14). Promotion to class `target` (2 or 1) by concurso open to
secretários of the class immediately below (`target + 1`) with three years of service in the class. -/
def art6PromotionAdmitted (target current yearsInClass : Nat) : Bool :=
  (target == 1 || target == 2) && current == target + 1 && 3 ≤ yearsInClass

theorem art6_promotion_takes_six_years (y3 y2 : Nat)
    (h2 : art6PromotionAdmitted 2 3 y3 = true) (h1 : art6PromotionAdmitted 1 2 y2 = true) : 6 ≤ y3 + y2 := by
  simp [art6PromotionAdmitted] at h2 h1
  omega

/-- Source: DL 48405/1968 [decreto] art. 6 § 4 (vigor 1977-04-14). Oficiais of the former quadro who passed to the
secretários without a concurso for the class with 12 or more valores may not exercise chefia until they obtain it. -/
def art6MayHoldChefia (formerOficialTransited : Bool) (bestClassGrade : Option Nat) : Bool :=
  !formerOficialTransited || (match bestClassGrade with | some g => decide (12 ≤ g) | none => false)

inductive Sec3Recruitment | priorLegislation | art6Course
  deriving DecidableEq, Repr

/-- Source: DL 48405/1968 [decreto] art. 6 § 5 (vigor 1977-04-14). Until the first course for secretários de 3.ª
classe is completed, recruitment follows the legislation previously in force (course attendance stays mandatory). -/
def art6Regime (firstCourseCompleted : Bool) : Sec3Recruitment :=
  if firstCourseCompleted then .art6Course else .priorLegislation

/-! ## Article 7 -/

inductive Cat | escriturario | terceiroOficial | segundoOficial | primeiroOficial | aspiranteConcursado | other
  deriving DecidableEq, Repr

/-- Schooling: 0 none, 1 = 1.º ciclo liceal or equivalent, 2 = 2.º ciclo liceal or equivalent. -/
structure OfficialCandidate where
  cat : Cat
  schooling : Nat
  yearsService : Nat
  goodEffectiveYears : Nat
  optsOficial : Bool
  has1grau : Bool
  deriving Repr

inductive OficialPost | primeiro | segundo | terceiro
  deriving DecidableEq, Repr

/-- Source: DL 48405/1968 [decreto] art. 7 (vigor 1900-01-01). Admission to the concurso for each oficial post. -/
def art7Admitted : OficialPost → OfficialCandidate → Bool
  | .primeiro, c => c.cat == .segundoOficial && 2 ≤ c.schooling
  | .segundo, c => c.cat == .terceiroOficial && 2 ≤ c.schooling
  | .terceiro, c =>
    (c.cat == .escriturario && 3 ≤ c.yearsService && 2 ≤ c.schooling)
    || (c.cat == .escriturario && 8 ≤ c.goodEffectiveYears && 1 ≤ c.schooling)
    || (c.cat == .aspiranteConcursado && c.optsOficial && !c.has1grau)

/-- An aspirante concursado who passed grade 1 can become terceiro-oficial (art. 7 concurso, or art. 5 § 2 without
concurso) only if a grade was failed twice (art. 7 excludes holders of the 1.º grau). -/
theorem art5_7_grade1_route (c : OfficialCandidate) (r : CourseRecord)
    (hc : c.cat = .aspiranteConcursado) (h1 : c.has1grau = true)
    (hroute : art7Admitted .terceiro c = true ∨ art5TerceiroWithoutConcurso r = true) :
    2 ≤ r.fails1 ∨ 2 ≤ r.fails2 := by
  rcases hroute with h | h
  · simp [art7Admitted, hc, h1] at h
  · simp [art5TerceiroWithoutConcurso, art5Fixed] at h
    omega

inductive Directorate | geral | lisboa | porto | coimbra | other
  deriving DecidableEq, Repr

/-- Source: DL 48405/1968 [decreto] art. 7 § único (vigor 1900-01-01). Heading of section services (former chefe de
secção): subdirectores in the Direcção-Geral and the Lisboa, Porto and Coimbra directorates; elsewhere subdirectores or
secretários de finanças of 1.ª-3.ª classes of the male sex (as written), per the annex maps. `secClass` = 0 when not a
secretário. -/
def art7SectionHead (d : Directorate) (isSubdirector : Bool) (secClass : Nat) (male : Bool) : Bool :=
  match d with
  | .other => isSubdirector || (1 ≤ secClass && secClass ≤ 3 && male)
  | _ => isSubdirector

/-! ## Article 11 -/

inductive Profession | jurist | economist | reverificador | other
  deriving DecidableEq, Repr

/-- Source: DL 48405/1968 [decreto] art. 11 a) (vigor 1900-01-01). Non-directive functions of art. 68 of the
Organização dos Serviços de Justiça Fiscal may be performed by jurists, economists or técnicos reverificadores. -/
def art11aMayPerform (directive : Bool) (p : Profession) : Bool := !directive && p != .other

structure VerifierCandidate where
  secClass : Nat               -- class of secretário de finanças (1..3), 0 if none
  fiscalAccountingGrade : Nat  -- grade in the contabilidade fiscal test of the course or concurso
  specialExam : Bool           -- approval in the special accounting exam
  deriving Repr

/-- Source: DL 48405/1968 [decreto] art. 11 b) (vigor 1900-01-01). Técnico verificador of class `k`, reading A: the
Minister's determination governs both exceptional routes. -/
def verifierReadingA (minister : Bool) (k : Nat) (c : VerifierCandidate) : Bool :=
  1 ≤ k && k ≤ 3 &&
  ((c.secClass == k && 12 ≤ c.fiscalAccountingGrade)
   || (minister && (c.secClass == k || (c.secClass == k + 1 && c.specialExam))))

/-- Source: DL 48405/1968 [decreto] art. 11 b) (vigor 1900-01-01). Reading B: the Minister's determination governs only
the same-class route without the 12-valores requirement. -/
def verifierReadingB (minister : Bool) (k : Nat) (c : VerifierCandidate) : Bool :=
  1 ≤ k && k ≤ 3 &&
  ((c.secClass == k && 12 ≤ c.fiscalAccountingGrade) || (minister && c.secClass == k)
   || (c.secClass == k + 1 && c.specialExam))

/-- Reading A is never wider than reading B. -/
theorem verifierA_implies_B (m : Bool) (k : Nat) (c : VerifierCandidate)
    (h : verifierReadingA m k c = true) : verifierReadingB m k c = true := by
  cases m <;> simp_all [verifierReadingA, verifierReadingB, or_assoc]

/-- With a ministerial determination the readings agree. -/
theorem verifier_readings_agree_with_minister (k : Nat) (c : VerifierCandidate) :
    verifierReadingA true k c = verifierReadingB true k c := by
  simp only [verifierReadingA, verifierReadingB, Bool.true_and]
  cases (c.secClass == k && 12 ≤ c.fiscalAccountingGrade) <;> cases (c.secClass == k) <;> simp

/-- They differ for a secretário of the class below with the special exam and no ministerial determination. -/
theorem verifier_readings_differ :
    verifierReadingA false 2 ⟨3, 0, true⟩ = false ∧ verifierReadingB false 2 ⟨3, 0, true⟩ = true := by
  decide

/-- Source: DL 48405/1968 [decreto] art. 11 c) (vigor 1900-01-01). Ajudantes de verificador: aspirantes concursados
approved in the accounting exam, or, when necessary, appointed directly without it (seconded from the reserve or
moved from other services). -/
def art11cAjudante (concursado examPassed necessary : Bool) : Bool :=
  (concursado && examPassed) || necessary

/-! ## Article 12 -/

/-- Source: DL 48405/1968 [decreto] art. 12 a), b) (vigor 1900-01-01). Chefes de secção (a) and oficiais, técnicos
verificadores and informadores (b) need a positive report on technical aptitude in one of at most two preparatory
courses they apply for. -/
def art12abQualified (courseReports : List Bool) : Bool := (courseReports.take 2).any id

/-- Source: DL 48405/1968 [decreto] art. 12 d) (vigor 1900-01-01). Aspirantes with one year of service not yet approved
for secretário de 3.ª may become concursados by passing the art. 3 exam or one of the two next concursos. -/
def art12dConcursado (yearsService : Nat) (approvedSec3 passedArt3Exam : Bool) (nextConcursos : List Bool) : Bool :=
  1 ≤ yearsService && !approvedSec3 && (passedArt3Exam || (nextConcursos.take 2).any id)

/-- Source: DL 48405/1968 [decreto] art. 12 f) (vigor 1900-01-01). Aspirantes and provisional escriturários in the
extraordinary concurso are dismissed if not approved or passed over in the nomination by better-ranked candidates. -/
def art12fKept (approved passedOver : Bool) : Bool := approved && !passedOver

/-- Source: DL 48405/1968 [decreto] art. 12 § 1 (vigor 1900-01-01). Effects for c) start on 1 July 1968; for a), b),
d) only after approval (`approval` = date of approval). -/
def art12EffectsFrom (alineaC : Bool) (approval : Option Date) : Option Date :=
  if alineaC then some ⟨1968, 7, 1⟩ else approval

/-- Source: DL 48405/1968 [decreto] art. 12 § 2 (vigor 1900-01-01). Servants doing regular clerical, drawing or
telephone work with good reports may be provided in vacancies by extraordinary concurso once they have more than one
year in the functions (at the publication date or when they complete it). -/
def art12Sec2Eligible (regularWork goodReports : Bool) (start now : Date) : Bool :=
  regularWork && goodReports && decide (Law.Prazos.addMonths start 12 < now)

/-! ## Article 13 -/

/-- Source: DL 48405/1968 [decreto] art. 13 (vigor 1900-01-01). Officials who interrupt the course for military duty
are dispensed for its duration and admitted to the equivalence exam once they request it after returning; the same for
concursos held during the absence. -/
def art13EquivalenceExam (interruptedByMilitary returned requested : Bool) : Bool :=
  interruptedByMilitary && returned && requested

/-- Source: DL 48405/1968 [decreto] art. 13 § único (vigor 1900-01-01). Candidates for aspirante or escriturário back
from overseas sovereignty missions after the ordinary concursos closed may sit an extraordinary concurso if they
request it within the six following months. -/
def art13ExtraordinaryConcurso (closing ret request : Date) : Bool :=
  decide (closing < ret) && decide (ret ≤ request) && decide (request ≤ Law.Prazos.addMonths ret 6)

/-! ## Article 20 -/

/-- Source: DL 48405/1968 [decreto] art. 20 (vigor 1900-01-01). All service to the State, autonomous services or local
bodies before enrolment in the Caixa counts for retirement. -/
def art20CountableYears (beforeEnrolment afterEnrolment : Nat) : Nat := beforeEnrolment + afterEnrolment

/-- Source: DL 48405/1968 [decreto] art. 20 § 1 (vigor 1900-01-01). Former escrivães das execuções fiscais who entered
the quadros on or after the entry into force of DL 44181 (`dl44181Start`, parameter) aged over 55 may enrol in the
CGA if their countable service up to the age limit (parameter) reaches 15 years. -/
def art20Sec1MayEnrol (dl44181Start entry : Date) (ageAtEntry currentAge ageLimit countableSoFar : Nat) : Bool :=
  decide (dl44181Start ≤ entry) && 55 < ageAtEntry && 15 ≤ countableSoFar + (ageLimit - currentAge)

theorem art20_no_prior_needs_fifteen_years_left (s e : Date) (a c L : Nat)
    (h : art20Sec1MayEnrol s e a c L 0 = true) : c + 15 ≤ L := by
  simp [art20Sec1MayEnrol] at h
  omega

/-- If the age limit is at most 70, a former escrivão who entered after 55 and has no countable service yet cannot
qualify (current age at least the entry age). -/
theorem art20_age_limit_70 (s e : Date) (a c L : Nat) (hL : L ≤ 70) (hc : a ≤ c) :
    art20Sec1MayEnrol s e a c L 0 = false := by
  simp only [art20Sec1MayEnrol, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- Source: DL 48405/1968 [decreto] art. 20 § 2 (vigor 1900-01-01). 180 days from the entry into force (parameter) to
request the counting of all past service. -/
def art20Sec2InTime (entryIntoForce request : Date) : Bool :=
  decide (request ≤ entryIntoForce.addDays 180)

/-! ## Article 21 -/

inductive OfficeClass | first | second | third
  deriving DecidableEq, Repr

structure Office where
  districtSeat : Bool
  currentlySecond : Bool
  avgDocuments : Nat
  avgReceipts : Int     -- Cents; annual average over the last five years, centavos
  deriving Repr

/-- Source: DL 48405/1968 [decreto] art. 21 a), b), c) (vigor 1900-01-01). 1.ª: district seats or 100000 documents
and 15000000$00, or 80000 documents and 30000000$00; 2.ª: those now of 2.ª classe or 40000 documents and 5000000$00;
3.ª: the rest. -/
def art21Class (o : Office) : OfficeClass :=
  if o.districtSeat || (100000 ≤ o.avgDocuments && 1500000000 ≤ o.avgReceipts)
     || (80000 ≤ o.avgDocuments && 3000000000 ≤ o.avgReceipts) then .first
  else if o.currentlySecond || (40000 ≤ o.avgDocuments && 500000000 ≤ o.avgReceipts) then .second
  else .third

def OfficeClass.rank : OfficeClass → Nat
  | .first => 1 | .second => 2 | .third => 3

/-- More documents and more receipts never lower the class. -/
theorem art21_mono (o : Office) (d : Nat) (r : Int) (hd : o.avgDocuments ≤ d) (hr : o.avgReceipts ≤ r) :
    (art21Class { o with avgDocuments := d, avgReceipts := r }).rank ≤ (art21Class o).rank := by
  have A : (100000 ≤ o.avgDocuments ∧ 1500000000 ≤ o.avgReceipts) → (100000 ≤ d ∧ 1500000000 ≤ r) :=
    fun ⟨x, y⟩ => ⟨Nat.le_trans x hd, Int.le_trans y hr⟩
  have B : (80000 ≤ o.avgDocuments ∧ 3000000000 ≤ o.avgReceipts) → (80000 ≤ d ∧ 3000000000 ≤ r) :=
    fun ⟨x, y⟩ => ⟨Nat.le_trans x hd, Int.le_trans y hr⟩
  have C : (40000 ≤ o.avgDocuments ∧ 500000000 ≤ o.avgReceipts) → (40000 ≤ d ∧ 500000000 ≤ r) :=
    fun ⟨x, y⟩ => ⟨Nat.le_trans x hd, Int.le_trans y hr⟩
  unfold art21Class
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  split <;> split <;> (try split) <;> (try split) <;> simp_all [OfficeClass.rank, Decidable.imp_iff_not_or] <;> omega

/-- Two offices with identical movement, neither a district seat: the one now of 2.ª classe stays 2.ª, the one now of
1.ª classe (not covered by the grandfather clause of b)) falls to 3.ª. -/
theorem art21_former_first_class_inversion :
    art21Class ⟨false, true, 30000, 100000000⟩ = .second ∧
    art21Class ⟨false, false, 30000, 100000000⟩ = .third := by
  decide

end Law.Acts.DL_48405_1968.P007
