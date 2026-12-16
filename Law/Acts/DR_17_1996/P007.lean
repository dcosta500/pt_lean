import Law.Common
import Law.Prazos.Counting

/-!
# DR 17/1996 (recruitment and training of PSP guards), articles 5, 10, 11, 13, 14, 15, 20, 21, 22, 23, 28, 29, 32

## Articles formalized
* 5 (funcionamento do júri): the jury works only with all members present; deliberations by majority, nominal vote.
  The jury size (president + 2 or 4 vogais) is taken from art. 4 n.º 2, defined locally with its own `Source:`.
* 10 (prazo de candidatura): 20 working days from the publication of the notice.
* 11 (requisitos de admissão): the cumulative requirements a)-m) with the exceptions of n.ºs 5 and 6, and the
  exclusion of n.º 4 for refusing the diligences of n.º 2.
* 13 (lista de candidatos): list within 20 working days, extendable once by an equal period; appeal in 10 working
  days from posting, suspensive; decision in 10 working days; amended list sent within 5 days of the decision.
* 14 (início dos métodos): never before 20 working days have elapsed since the list (or its amendment) was published.
* 15 (métodos de selecção): the three methods, all eliminatory; appeal in 5 working days, decision in 10.
* 20 (classificação final): arithmetic mean of psychological test, interview and the education value (table n.º 2),
  rounded to hundredths (n.º 4); tie-breakers a)-d) in order.
* 21 (lista de classificação final): 20 working days (+ at most 20), 10 working days of hearing (dispensable, n.º 4),
  meeting within 10 working days, homologation within 8 working days.
* 22 (divulgação): list sent for publication within 5 days of homologation.
* 23 (recurso): hierarchical appeal, suspensive, 10 working days from the DR publication; decision in 10.
* 28 (duração do curso): one school year, or six months by ministerial despacho; prior military service dispenses
  the first three weeks.
* 29 (interrupção do curso): on request, or for sick-leave absences of one tenth of the course's working days when the
  school council finds them impeditive; readmission conditions of n.º 2.
* 32 (classificação no final do curso): weighted mean 3/2/1, the two failure rules (n.ºs 4, 5) and tie-breakers.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). "dias úteis" use `Cal.biz` / `addC` of `Law.Prazos` for an arbitrary calendar
  (start day excluded). The plain "cinco dias" of 13 n.º 6 and 22 n.º 1 are added continuously (the statute names no
  counting regime).
* 5 n.º 1 "por maioria": reading `passesAbs` (more than half of the members) vs `passesRel` (more for than against);
  they coincide without abstentions (`majority_readings_agree_no_abst`) and differ only with abstentions
  (`majority_readings_differ`). With 3 or 5 members and no abstention a tie is impossible (`no_tie_odd_jury`).
* 11 b): age in completed years at the closing date of the application period (`ageAt`); 29 February birthdays are
  treated as falling on 1 March of non-leap years only implicitly (the comparison is on (month, day)).
* 11 d), f), g), m) and the aptitude judgments are `Bool` inputs. 11 n.º 5 disapplies the whole of j); n.º 6 lets a
  health certificate rebut the presumed inaptitude of the final part of j).
* 13 n.º 4 suspensive effect: an exclusion under appeal produces no effect (`exclusionEffective`).
* 14: the methods may start on day `d` only when the 20th working day after publication is strictly before `d`.
* 20: test and interview are the values of art. 19 n.º 3 (not part of this batch; taken as `Nat` inputs). Scores are
  computed in hundredths: nearest rounding of `100·s/3` is `(200·s + 3)/6`.
* 21 n.º 5 "Findo o prazo referido no número anterior": n.º 4 states no period; it is read as the 10-day hearing
  period of n.º 3, and as running from the acta when the hearing is dispensed.
* 32: inputs are the category averages (Testes `T`, Temas `M`, Físicas `F`) and the merit note, in hundredths. Final
  classification is `(3T + 2M + F)/6`, kept exact. n.º 5 "conjunto das provas de avaliação escrita" is read as the
  weighted mean `(3T + 2M)/5` of Testes and Temas. n.º 4 "no conjunto da nota de mérito ou das provas físicas" is
  read as two separate thresholds (A, default); the joint-mean reading (B) differs (`fail4_readings_differ`).

## Findings
None.

## Notes
* 20 n.º 4 rounding: means of three integer values are never exactly half-way between hundredths, so half-up and
  half-down rounding agree (`round20_mode_irrelevant`); only truncation would differ (`round20_vs_trunc`).
* 20: every candidate not excluded by art. 19 n.º 3 scores between 12,67 and 20 (`final20_range`).
* 20 n.º 3 b) (higher education) can still separate equal finals, as the education value is only one of three terms.
* 32 n.º 1 names "provas escritas, orais, práticas e físicas" but gives coefficients only for Testes, Temas and
  Físicas: oral and practical tests have no stated weight. Not modelled separately.
* 32 n.º 4 "sem arredondamento" vs 20 n.º 4 (rounding of "todas as médias aritméticas referidas no presente diploma"):
  read as lex specialis; the 10-valor threshold is compared exactly.
* 32 n.º 6 b) is never decisive: with equal finals, equal written parts force equal physical parts
  (`tiebreak32_b_dead`); harmless redundancy.
* 32: a guard can be approved with a final classification below 10 (`approved_below_10`); the statute sets no minimum
  final classification.
* Chains: every 13 n.º 3 appeal filed in time is decided before the 14 waiting period ends
  (`appeal13_decided_before_methods`); the 21 timeline ends at most 68 working days after the methods end
  (`homologation21_bound`, attained).

## Left out
5 n.ºs 2-4 (actas, access, secretary: organisational), 11 n.ºs 2-3 (questionnaires, external tests), 13 n.º 2 and
22 n.º 2 (posting places), 15 n.º 1 content of each method (arts. 16-19), 21 n.º 3 references to the CPA hearing
articles (not read).
-/

namespace Law.Acts.DR_17_1996.P007

open Law Law.Prazos

/-! ## Article 5 — jury -/

/-- Source: DR 17/1996 [corpo] art. 4 n.º 2 (vigor 1900-01-01). "um presidente e por dois ou quatro vogais efectivos":
admissible numbers of vogais. -/
def vogaisOK (v : Nat) : Bool := v == 2 || v == 4

/-- Source: DR 17/1996 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Jury size: president + vogais. -/
def juryMembers (v : Nat) : Nat := 1 + v

/-- Source: DR 17/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The jury may sit only with all members present. -/
def canSit (members present : Nat) : Bool := present == members

/-- Source: DR 17/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Majority read as more than half of the members
(reading A); every present member votes by name (yes / no / abstention). -/
def passesAbs (members yes no abst : Nat) : Bool :=
  canSit members (yes + no + abst) && decide (2 * yes > members)

/-- Source: DR 17/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Majority read as more for than against (reading B). -/
def passesRel (members yes no abst : Nat) : Bool :=
  canSit members (yes + no + abst) && decide (yes > no)

theorem majority_readings_agree_no_abst (members yes no : Nat) :
    passesAbs members yes no 0 = passesRel members yes no 0 := by
  unfold passesAbs passesRel canSit
  simp only [Nat.add_zero]
  by_cases h : yes + no = members
  · subst h; simp only [beq_self_eq_true, Bool.true_and, decide_eq_decide]; omega
  · have hb : (yes + no == members) = false := by simpa using h
    simp [hb]

theorem majority_readings_differ : passesRel 5 2 1 2 = true ∧ passesAbs 5 2 1 2 = false := by decide

/-- With the jury sizes allowed by art. 4 n.º 2 (3 or 5) and no abstention, a tie cannot occur. -/
theorem no_tie_odd_jury (v yes no : Nat) (hv : vogaisOK v = true)
    (hs : canSit (juryMembers v) (yes + no) = true) : yes ≠ no := by
  simp [vogaisOK, canSit, juryMembers] at hv hs; omega

/-! ## Article 10 — application period -/

/-- Source: DR 17/1996 [corpo] art. 10 (vigor 1900-01-01). Last day to apply: 20 working days after the publication
of the notice in the DR, 2.ª série. -/
def applicationDeadline (C : Cal) (noticePub : Nat) : Nat := addC C.biz noticePub 20

/-! ## Article 11 — admission requirements -/

/-- Age in completed years on day `t` of someone born on `b`. -/
def ageAt (b t : Date) : Nat :=
  if t.m < b.m ∨ (t.m = b.m ∧ t.d < b.d) then t.y - b.y - 1 else t.y - b.y

inductive Sex | f | m
  deriving DecidableEq, Repr

structure Cand11 where
  portuguese : Bool
  birth : Date
  sex : Sex
  heightCm : Nat
  physicallyFitNoContagious : Bool   -- d), judgment
  schoolYears : Nat                  -- e), years of schooling (or equivalent)
  convictedIntentionalCrime : Bool   -- f)
  goodMoralCivilConduct : Bool       -- g), judgment
  failedGuardCourses : Nat           -- h)
  conscientiousObjector : Bool       -- i)
  militaryServingOrServed : Bool     -- j) first part
  compliedLSMO : Bool                -- j) military service law complied with, service not done
  inspected : Bool                   -- j) submitted to the junta de inspecção
  foundApt : Bool                    -- j) considered apt by the junta
  notInspectedNotImputableProved : Bool  -- n.º 5
  healthCertificate : Bool           -- n.º 6: certificate of current aptitude by the delegado de saúde
  behaviourClass : Nat               -- l) 1.ª, 2.ª, ... classe de comportamento
  barredFromPublicFunctions : Bool   -- m)
  refusedDiligences : Bool           -- n.º 4
  deriving Repr

/-- Source: DR 17/1996 [corpo] art. 11 n.º 1 b) (vigor 1900-01-01). Not under 21 and not yet 25 at the closing date
of the application period. -/
def ageOK (b close : Date) : Bool := decide (21 ≤ ageAt b close) && decide (ageAt b close < 25)

/-- Source: DR 17/1996 [corpo] art. 11 n.º 1 c) (vigor 1900-01-01). Minimum height 1,60 m (female) / 1,65 m (male). -/
def minHeight : Sex → Nat
  | .f => 160
  | .m => 165

/-- Source: DR 17/1996 [corpo] art. 11 n.º 1 j), n.ºs 5-6 (vigor 1900-01-01). Military requirement for male
candidates: serving or served; or the military service law complied with and found apt by the junta, the
presumption of inaptitude being rebuttable by certificate (n.º 6); disapplied altogether by n.º 5. -/
def militaryOK (c : Cand11) : Bool :=
  match c.sex with
  | .f => true
  | .m => c.notInspectedNotImputableProved || c.militaryServingOrServed ||
          (c.compliedLSMO && c.inspected && (c.foundApt || c.healthCertificate))

/-- Source: DR 17/1996 [corpo] art. 11 n.º 1 a)-m), n.º 4 (vigor 1900-01-01). Admission: all requirements
cumulatively, and no refusal of the n.º 2 diligences. -/
def admissible (c : Cand11) (close : Date) : Bool :=
  c.portuguese && ageOK c.birth close && decide (minHeight c.sex ≤ c.heightCm) &&
  c.physicallyFitNoContagious && decide (9 ≤ c.schoolYears) && !c.convictedIntentionalCrime &&
  c.goodMoralCivilConduct && decide (c.failedGuardCourses ≤ 2) && !c.conscientiousObjector &&
  militaryOK c &&
  (!c.militaryServingOrServed || decide (c.behaviourClass = 1 ∨ c.behaviourClass = 2)) &&
  !c.barredFromPublicFunctions && !c.refusedDiligences

/-- The upper age limit falls exactly on the 25th birthday. -/
example : ageOK ⟨2001, 12, 15⟩ ⟨2026, 12, 14⟩ = true ∧ ageOK ⟨2001, 12, 15⟩ ⟨2026, 12, 15⟩ = false := by decide

/-! ## Article 13 — list of candidates -/

/-- Source: DR 17/1996 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Extension "por igual período" needs grounds and a
despacho of the comandante-geral. -/
def extension13 (dulyGrounded despacho : Bool) : Bool := dulyGrounded && despacho

/-- Source: DR 17/1996 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Deadline for the list: 20 working days after the end
of the application period, 40 if extended. -/
def listDeadline (C : Cal) (closeDay : Nat) (dulyGrounded despacho : Bool) : Nat :=
  addC C.biz closeDay (if extension13 dulyGrounded despacho then 40 else 20)

/-- Source: DR 17/1996 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Appeal by an excluded candidate within 10 working
days of the posting of the list. -/
def appealDeadline13 (C : Cal) (posting : Nat) : Nat := addC C.biz posting 10

/-- Source: DR 17/1996 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Suspensive effect: an exclusion under appeal
produces no effect. -/
def exclusionEffective (excluded appealPending : Bool) : Bool := excluded && !appealPending

/-- Source: DR 17/1996 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Decision on the appeal within 10 working days. -/
def decisionDeadline13 (C : Cal) (filed : Nat) : Nat := addC C.biz filed 10

/-- Source: DR 17/1996 [corpo] art. 13 n.º 6 (vigor 1900-01-01). When the appeal is granted, the amended list is sent
for publication and posted within five days of the decision. -/
def amendmentDeadline13 (decision : Nat) : Nat := decision + 5

/-! ## Article 14 — start of selection methods -/

/-- Source: DR 17/1996 [corpo] art. 14 (vigor 1900-01-01). Methods may start on day `d` only after 20 working days
have elapsed since the publication of the list or of its amendment (13 n.º 6). -/
def methodsMayStart (C : Cal) (lastListPub d : Nat) : Bool := decide (addC C.biz lastListPub 20 < d)

/-- Any appeal under 13 n.º 3 filed in time (posting = publication, 13 n.º 2) is decided, at the latest, on the
last day of the 14 waiting period, so the methods can never start while such a decision is still due. -/
theorem appeal13_decided_before_methods (C : Cal) (pub filed d : Nat) (hf : filed ≤ appealDeadline13 C pub)
    (hs : methodsMayStart C pub d = true) : decisionDeadline13 C filed < d := by
  have h1 : decisionDeadline13 C filed ≤ addC C.biz (addC C.biz pub 10) 10 :=
    addC_mono_s C.biz hf 10
  rw [← addC_add] at h1
  simp [methodsMayStart] at hs
  exact Nat.lt_of_le_of_lt h1 hs

/-! ## Article 15 — selection methods -/

/-- Source: DR 17/1996 [corpo] art. 15 n.ºs 1-2 (vigor 1900-01-01). All three methods are eliminatory: the candidate
continues only if apt at the medical inspection, apt in the physical tests and not excluded at the psychological
exam. -/
def passesMethods (medicalApt physicalApt psychNotExcluded : Bool) : Bool :=
  medicalApt && physicalApt && psychNotExcluded

/-- Source: DR 17/1996 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Appeal within five working days of notification. -/
def appealDeadline15 (C : Cal) (notified : Nat) : Nat := addC C.biz notified 5

/-- Source: DR 17/1996 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Decision within 10 working days. -/
def decisionDeadline15 (C : Cal) (filed : Nat) : Nat := addC C.biz filed 10

/-! ## Article 20 — final classification of the competition -/

inductive Hab | ano9 | ano10 | ano11 | ano12 | superior
  deriving DecidableEq, Repr

/-- Source: DR 17/1996 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Values of the education levels. -/
def habValue : Hab → Nat
  | .ano9 => 14
  | .ano10 => 15
  | .ano11 => 17
  | .ano12 => 18
  | .superior => 20

/-- Source: DR 17/1996 [corpo] art. 20 n.ºs 1, 4 (vigor 1900-01-01). Final classification in hundredths: mean of
test, interview and education value, rounded to the nearest hundredth. -/
def final20 (test interview : Nat) (h : Hab) : Nat := (200 * (test + interview + habValue h) + 3) / 6

/-- Half-down nearest rounding of the same mean. -/
def final20HalfDown (test interview : Nat) (h : Hab) : Nat := (200 * (test + interview + habValue h) + 2) / 6
/-- Truncation of the same mean. -/
def final20Trunc (test interview : Nat) (h : Hab) : Nat := (100 * (test + interview + habValue h)) / 3

theorem round20_mode_irrelevant (t i : Nat) (h : Hab) : final20 t i h = final20HalfDown t i h := by
  unfold final20 final20HalfDown; omega

theorem round20_vs_trunc (t i : Nat) (h : Hab) :
    final20 t i h ≠ final20Trunc t i h ↔ (t + i + habValue h) % 3 = 2 := by
  unfold final20 final20Trunc
  generalize t + i + habValue h = s
  rcases (by omega : s % 3 = 0 ∨ s % 3 = 1 ∨ s % 3 = 2) with r | r | r <;> omega

/-- Non-excluding results of art. 19 n.º 3 (12, 16, 20 for both tests and interview). -/
def passingVal (v : Nat) : Bool := v == 12 || v == 16 || v == 20

theorem final20_range (t i : Nat) (h : Hab) (ht : passingVal t = true) (hi : passingVal i = true) :
    1267 ≤ final20 t i h ∧ final20 t i h ≤ 2000 := by
  simp [passingVal] at ht hi
  cases h <;> rcases ht with (rfl | rfl) | rfl <;> rcases hi with (rfl | rfl) | rfl <;> decide

def habRank : Hab → Nat
  | .ano9 => 0 | .ano10 => 1 | .ano11 => 2 | .ano12 => 3 | .superior => 4

structure Cand20 where
  score : Nat                 -- final20, hundredths
  volunteer12m : Bool         -- n.º 3 a)
  hab : Hab                   -- n.º 3 b)
  qualifications : Nat        -- n.º 3 c), relevant to the PSP (judgment on relevance is an input)
  birth : Date                -- n.º 3 d)
  deriving Repr

/-- Source: DR 17/1996 [corpo] art. 20 n.º 3 (vigor 1900-01-01). `a` ranks strictly ahead of `b`: higher score, then
in order a) 12 months' voluntary military service, b) higher education, c) more qualifications, d) younger. -/
def ahead20 (a b : Cand20) : Bool :=
  if a.score ≠ b.score then decide (a.score > b.score)
  else if a.volunteer12m ≠ b.volunteer12m then a.volunteer12m
  else if habRank a.hab ≠ habRank b.hab then decide (habRank a.hab > habRank b.hab)
  else if a.qualifications ≠ b.qualifications then decide (a.qualifications > b.qualifications)
  else decide (b.birth < a.birth)

/-! ## Article 21 — final list -/

/-- Source: DR 17/1996 [corpo] art. 21 n.ºs 1-2 (vigor 1997-01-31). Provisional classification within 20 working
days of the end of the methods, extendable by despacho up to 20 more. -/
def provisionalDeadline (C : Cal) (methodsEnd extra : Nat) : Nat := addC C.biz methodsEnd (20 + min extra 20)

/-- Source: DR 17/1996 [corpo] art. 21 n.ºs 3-6 (vigor 1997-01-31). Latest homologation: hearing of 10 working days
from the posting of the acta (dispensed under n.º 4 when the high number of candidates makes it reasonably
foreseeable that it would compromise the timetable), meeting within 10 working days after it, homologation within 8.
-/
def homologationDeadline (C : Cal) (acta : Nat) (dispensed : Bool) : Nat :=
  let hearingEnd := if dispensed then acta else addC C.biz acta 10
  addC C.biz (addC C.biz hearingEnd 10) 8

/-- Source: DR 17/1996 [corpo] art. 21 n.º 4 (vigor 1997-01-31). Conditions for dispensing the hearing. -/
def hearingDispensable (manyCandidates foreseeableCompromise : Bool) : Bool :=
  manyCandidates && foreseeableCompromise

theorem homologation21_bound (C : Cal) (methodsEnd extra : Nat) (d : Bool) :
    homologationDeadline C (provisionalDeadline C methodsEnd extra) d ≤ addC C.biz methodsEnd 68 ∧
    homologationDeadline C (provisionalDeadline C methodsEnd 20) false = addC C.biz methodsEnd 68 := by
  unfold homologationDeadline provisionalDeadline
  constructor
  · cases d
    · simp only [Bool.false_eq_true, if_false]
      rw [← addC_add, ← addC_add, ← addC_add]
      exact addC_mono_k _ _ (by omega)
    · simp only [if_true]
      rw [← addC_add, ← addC_add]
      exact addC_mono_k _ _ (by omega)
  · simp only [Bool.false_eq_true, if_false]
    rw [← addC_add, ← addC_add, ← addC_add]
    rfl

/-! ## Article 22 — publication -/

/-- Source: DR 17/1996 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The final list is sent for publication in the DR
within five days of homologation. -/
def publicationDeadline22 (homologation : Nat) : Nat := homologation + 5

/-! ## Article 23 — appeal -/

/-- Source: DR 17/1996 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Hierarchical appeal to the Minister, with suspensive
effect, within 10 working days of the publication of the final list in the DR. -/
def appealDeadline23 (C : Cal) (drPub : Nat) : Nat := addC C.biz drPub 10

/-- Source: DR 17/1996 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Suspensive effect: homologation not effective while
an appeal is pending. -/
def homologationEffective (appealPending : Bool) : Bool := !appealPending

/-- Source: DR 17/1996 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Decision within 10 working days. -/
def decisionDeadline23 (C : Cal) (filed : Nat) : Nat := addC C.biz filed 10

/-! ## Article 28 — course length -/

inductive CourseLength | anoLectivo | seisMeses
  deriving DecidableEq, Repr

/-- Source: DR 17/1996 [corpo] art. 28 n.º 1 (vigor 1900-01-01). One school year; six months only by despacho of the
Minister (on operational needs). -/
def lengthAllowed (l : CourseLength) (ministerDespacho : Bool) : Bool :=
  match l with
  | .anoLectivo => true
  | .seisMeses => ministerDespacho

/-- Source: DR 17/1996 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Days of initial instruction dispensed: the first
three weeks for those who completed military service. -/
def dispensedDays (servedMilitary : Bool) : Nat := if servedMilitary then 21 else 0

/-! ## Article 29 — interruption -/

/-- Source: DR 17/1996 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Interruption on request, or for justified sick
absences reaching one tenth of the course's working days (consecutive or not) found impeditive by the council. -/
def interruptible (request : Bool) (sickDays courseWorkingDays : Nat) (councilImpeditive : Bool) : Bool :=
  request || (decide (courseWorkingDays ≤ 10 * sickDays) && councilImpeditive)

/-- Source: DR 17/1996 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Admission to the next course with dispensation of
tests and exams (medical inspection excepted): interrupted under n.º 1, admission conditions met, favourable opinion
of the council. -/
def readmission (interrupted meetsAdmission favourable : Bool) : Bool :=
  interrupted && meetsAdmission && favourable

/-! ## Article 32 — end-of-course classification (values in hundredths) -/

/-- Source: DR 17/1996 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Numerator of the final classification over 6:
Testes ×3, Temas ×2, Físicas ×1. -/
def final32x6 (T M F : Nat) : Nat := 3 * T + 2 * M + F

/-- Source: DR 17/1996 [corpo] art. 32 n.ºs 3-4 (vigor 1900-01-01). Fails when the merit note or the physical average
is below 10 valores, without rounding (reading A: separate thresholds). -/
def fail4 (merit F : Nat) : Bool := decide (merit < 1000) || decide (F < 1000)

/-- Reading B of 32 n.º 4: the joint mean of merit and physical tests is below 10. -/
def fail4Joint (merit F : Nat) : Bool := decide (merit + F < 2000)

/-- Source: DR 17/1996 [corpo] art. 32 n.º 5 (vigor 1900-01-01). Fails when the written average (Testes and Temas,
weighted 3/2) is below 9,5. -/
def fail5 (T M : Nat) : Bool := decide (3 * T + 2 * M < 4750)

/-- Source: DR 17/1996 [corpo] art. 32 n.ºs 4-5 (vigor 1900-01-01). Approval. -/
def approved32 (T M F merit : Nat) : Bool := !fail4 merit F && !fail5 T M

theorem fail4_readings_differ : fail4 900 1200 = true ∧ fail4Joint 900 1200 = false := by decide

/-- Reading A is stricter than reading B. -/
theorem fail4_joint_imp (merit F : Nat) (h : fail4Joint merit F = true) : fail4 merit F = true := by
  simp [fail4, fail4Joint] at *; omega

theorem approved_below_10 : approved32 950 950 1000 1000 = true ∧ final32x6 950 950 1000 < 6 * 1000 := by decide

/-- Source: DR 17/1996 [corpo] art. 32 n.º 6 (vigor 1900-01-01). With equal final classification, `a` ranks ahead of
`b` by, in order: written tests (3T+2M), physical tests, merit. -/
def ahead32 (Ta Ma Fa ma Tb Mb Fb mb : Nat) : Bool :=
  if final32x6 Ta Ma Fa ≠ final32x6 Tb Mb Fb then decide (final32x6 Ta Ma Fa > final32x6 Tb Mb Fb)
  else if 3 * Ta + 2 * Ma ≠ 3 * Tb + 2 * Mb then decide (3 * Ta + 2 * Ma > 3 * Tb + 2 * Mb)
  else if Fa ≠ Fb then decide (Fa > Fb)
  else decide (ma > mb)

/-- With equal final classification, tie-breakers a) and b) are equivalent: equal finals and equal written parts
force equal physical parts, so b) is never decisive after a). -/
theorem tiebreak32_b_dead (Ta Ma Fa Tb Mb Fb : Nat) (hf : final32x6 Ta Ma Fa = final32x6 Tb Mb Fb)
    (hw : 3 * Ta + 2 * Ma = 3 * Tb + 2 * Mb) : Fa = Fb := by
  unfold final32x6 at hf; omega

end Law.Acts.DR_17_1996.P007
