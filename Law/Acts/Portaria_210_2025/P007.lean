import Law.Common

/-!
# Portaria 210/2025 — Regulamento dos concursos institucionais (ensino superior privado, 2025-2026), batch 007

## Articles formalized ([anexo])
3 (general conditions to apply), 7 (entrance exams; n.º 4 substitution by foreign exams), 13 (documents of the
application), 14 (emigrants, family members, lusodescendants: definitions and documents), 17 (late application /
alteration after a grade review), 19 (nota de candidatura), 20 (secondary classification S), 27 (complaints and
supervening grade changes), 34 (report to the DGES).

Triaged: none (empty triage file).

## Modelling choices and readings
* Grades: exam grades `P` are integers 0–200. `S`, `R` are in hundredths of a point on the 0–200 scale (0–20000),
  so the two-cycle formula of art. 20 n.º 5 stays exact (art. 19 n.º 3: no intermediate rounding). Weights are in
  per-mille. The nota de candidatura is returned in tenths (0–2000), rounded half up as art. 19 n.º 1 says
  («considerando como uma décima o valor não inferior a 0,05»).
* Art. 19 does not itself require the weights to add up to 100 %; with a 100 % sum the nota stays in 0–200
  (`nota_two_exams_le_200`), otherwise it can leave the scale (`nota_unbounded_without_weight_sum`). The weights are
  fixed by each institution; a note, not a finding.
* Art. 3 a): the school year "2024-2025" is encoded by its starting calendar year (2024).
* Art. 7 n.ºs 1–3 and the conditions of n.º 4 are fixed by CNAES deliberations: inputs (`Bool`).
* Art. 13 / 14 document lists are encoded as the set of documents required given the candidate's situation;
  "quando aplicável" and "se necessários" become `Bool` inputs. Art. 13 n.º 3 is read as: ENES 2025 is the proof
  also for exams taken in 2022, 2023 or 2024 (`enesCoversExamYear`).
* Art. 14 n.º 1 b): "não tenha idade superior a 25 anos em 31 de dezembro de 2025" reduces to birth year ≥ 2000
  (`family_age_iff`). Two-year periods are counted in whole months (≥ 24).
* Art. 17 / 27 n.º 5: "três dias úteis" are counted with weekends and a holiday predicate (input) excluded; the
  window runs from the day of divulgation to the third business day after it. Art. 27 n.º 5 b) lets a non-applicant
  apply without the condition of art. 17 n.º 1 a) («que só então reúnam condições»); a difference of wording, note.
* Art. 27 n.º 7 refers to «os pedidos a que se refere o número anterior» while the requests are those of n.ºs 5–6;
  read as the requests of n.º 5 (as extended by n.º 6). Note, no rule changes.
* Art. 27 n.º 1: the complaint deadline is fixed under art. 4 (read in this session: deadlines fixed by the
  institution's competent body) — an input.
* Art. 34: "Até 30 dias" does not say how days are counted; modelled as calendar days.
* Art. 20 n.ºs 2, 6, 8 point to the course rules / CNAES; S is then an input. N.º 3: for DL 139/2012 courses, the
  classification including Educação Física is used for licenciaturas in CNAEF area 813; otherwise the classification
  under the general rules (input).

## Findings
* Art. 20 n.º 5 (missing parentheses): the formula is printed «(0,6 × Sa) + (0,4 × Sb) × 10» (DB
  text checked; the official PDF was not consulted), without the parentheses around the sum. The
  defect is only one of writing: art. 19 n.º 1 has the nota and art. 20 n.º 1 has S on the «escala
  de 0 a 200», and only the whole sum times 10, (0,6·Sa + 0,4·Sb) × 10, gives that scale
  (`sTwoCyclesIntended`, `art20_intended_max`; the one used downstream). `art20_readings_differ_iff`
  and `art20_literal_max` only illustrate the slip: with the 10 on the Sb term alone the result
  would differ for every Sa > 0, and Sa = Sb = 20 would give 92. S is not calculated that way.

## Left out
Publication duties on the DGES site, the CNAES deliberations, the annex models I–III, the internal handling of the
data sent to the DGES (art. 34 n.º 2, technical norms).
-/

namespace Law.Acts.Portaria_210_2025.P007
open Law

/-! ## Business days (for art. 17 and 27) -/

/-- Source: Portaria 210/2025 [anexo] art. 17 n.º 1 (vigor 1900-01-01). A business day: Monday–Friday and not a
holiday (holidays are an input predicate). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- Next business day strictly after `t` (searches at most `fuel` days ahead). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | f + 1 =>
    let u := t.addDays 1
    if isBusinessDay holiday u then u else nextBusinessDay holiday u f

/-- Source: Portaria 210/2025 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The `k`-th business day after `t`. -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBusinessDay holiday (addBusinessDays holiday t k) 366

/-! ## Art. 3 — general conditions -/

/-- Source: Portaria 210/2025 [anexo] art. 3 (vigor 1900-01-01). Applicant facts for the general admission test. -/
structure Art3Applicant where
  /-- Starting calendar year of the school year in which secondary was completed (`none` = not completed). -/
  secondaryCompletedSchoolYear : Option Nat
  provesCapacity : Bool
  internationalStudentStatute : Bool
  deriving Repr

/-- Source: Portaria 210/2025 [anexo] art. 3 a)-c) (vigor 1900-01-01). Cumulative conditions: secondary (or legal
equivalent) completed up to 2024-2025 inclusive, proof of capacity, not under the international student statute
(DL 36/2014). -/
def mayApplyToContests (a : Art3Applicant) : Bool :=
  (match a.secondaryCompletedSchoolYear with
   | some y => decide (y ≤ 2024)
   | none => false) && a.provesCapacity && !a.internationalStudentStatute

theorem completion_2025_26_excluded (a : Art3Applicant) (h : a.secondaryCompletedSchoolYear = some 2025) :
    mayApplyToContests a = false := by
  simp [mayApplyToContests, h]

theorem international_students_always_excluded (a : Art3Applicant) (h : a.internationalStudentStatute = true) :
    mayApplyToContests a = false := by
  simp [mayApplyToContests, h]

/-! ## Art. 7 — entrance exams -/

/-- Source: Portaria 210/2025 [anexo] art. 7 n.ºs 3, 4 (vigor 1900-01-01). A candidate may replace the entrance
exams by final exams of a non-Portuguese course when the pair is one the CNAES deliberation subjects to art. 20.º-A
of DL 296-A/98, the course is a legally equivalent non-Portuguese secondary course indicated in that deliberation,
and the deliberation's terms are met. -/
def maySubstituteEntranceExams (pairCoveredByArt20A holdsEquivalentForeignCourse courseIndicatedByCNAES
    deliberationTermsMet : Bool) : Bool :=
  pairCoveredByArt20A && holdsEquivalentForeignCourse && courseIndicatedByCNAES && deliberationTermsMet

/-! ## Art. 13 — documents of the application -/

/-- Source: Portaria 210/2025 [anexo] art. 13 (vigor 2025-05-13). Documents that may be required. -/
inductive Doc
  | applicationForm | fichaENES2025 | fichaPrerequisites2025 | documentaryPrerequisiteProof
  | dl36_2014_art3n2Proof | substitutionRequestArt15
  | emigrantStatusCertificate | portugueseSecondaryCertificate | foreignSecondaryProof | equivalenceCertificate
  | partialCourseProof
  deriving DecidableEq, Repr

/-- Source: Portaria 210/2025 [anexo] art. 13 n.ºs 1, 2, 6 (vigor 2025-05-13). Documents required: form and ficha
ENES always; ficha pré-requisitos when the pairs need physical/functional/vocational tests; documentary proof of
purely documentary prerequisites and of DL 36/2014 art. 3 n.º 2 a)-d) when applicable; the art. 15 request when the
candidate wants to replace entrance exams by foreign exams. -/
def art13RequiredDocs (needsAptitudeTests hasDocumentaryPrereqs dl36Applicable wantsSubstitution : Bool) :
    List Doc :=
  [Doc.applicationForm, Doc.fichaENES2025]
  ++ (if needsAptitudeTests then [Doc.fichaPrerequisites2025] else [])
  ++ (if hasDocumentaryPrereqs then [Doc.documentaryPrerequisiteProof] else [])
  ++ (if dl36Applicable then [Doc.dl36_2014_art3n2Proof] else [])
  ++ (if wantsSubstitution then [Doc.substitutionRequestArt15] else [])

/-- Source: Portaria 210/2025 [anexo] art. 13 n.ºs 1 b), 3 (vigor 2025-05-13). The ficha ENES 2025 is the proof of
national exams taken in 2022, 2023, 2024 (and 2025). -/
def enesCoversExamYear (y : Nat) : Bool := decide (2022 ≤ y ∧ y ≤ 2025)

/-- Source: Portaria 210/2025 [anexo] art. 13 n.º 4 (vigor 2025-05-13). For two-cycle secondary courses the ficha
ENES must carry the classification of each cycle (10.º + 11.º, and 12.º). -/
def enesContentOk (twoCycleCourse hasCycleAClass hasCycleBClass : Bool) : Bool :=
  !twoCycleCourse || (hasCycleAClass && hasCycleBClass)

/-- Source: Portaria 210/2025 [anexo] art. 13 n.º 7 (vigor 2025-05-13). Identity check: citizen card or identity
card shown, or a plain photocopy of one of them delivered instead. -/
def identityChecked (showsCC showsBI deliversCopy : Bool) : Bool := showsCC || showsBI || deliversCopy

theorem form_and_enes_always_required (a b c d : Bool) :
    Doc.applicationForm ∈ art13RequiredDocs a b c d ∧ Doc.fichaENES2025 ∈ art13RequiredDocs a b c d := by
  simp [art13RequiredDocs]

/-! ## Art. 14 — emigrants, family members, lusodescendants -/

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 a) (vigor 1900-01-01). Emigrant: Portuguese national who resided
permanently abroad for at least two years exercising paid activity (employed or self-employed). -/
def isEmigrant (portugueseNational : Bool) (monthsPermanentAbroad : Nat) (paidActivityAbroad : Bool) : Bool :=
  portugueseNational && decide (24 ≤ monthsPermanentAbroad) && paidActivityAbroad

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 b) c) (vigor 1900-01-01). Relation to the emigrant. -/
inductive Relation
  | spouse
  | lineal (degree : Nat)          -- kin or affine in the direct line, any degree
  | collateral (degree : Nat)      -- kin or affine in the collateral line
  | deFactoUnionOrCommonEconomy
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 b) c) (vigor 1900-01-01). Qualifying relations: spouse, kin or
affine of any degree in the direct line or up to the 3rd degree in the collateral line, de facto union / common
economy. -/
def qualifyingRelation : Relation → Bool
  | .spouse => true
  | .lineal _ => true
  | .collateral d => decide (d ≤ 3)
  | .deFactoUnionOrCommonEconomy => true
  | .other => false

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 b) (vigor 1900-01-01). Age on 31 December 2025 of someone born
in `birthYear` (every birthday of 2025 has passed by then). -/
def ageAtEnd2025 (birthYear : Nat) : Nat := 2025 - birthYear

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 b) c) (vigor 1900-01-01). Family member of an emigrant:
qualifying relation, living permanently with the emigrant abroad for at least two years, not older than 25 on
31-12-2025. -/
def isEmigrantFamily (r : Relation) (monthsLivingWithAbroad birthYear : Nat) : Bool :=
  qualifyingRelation r && decide (24 ≤ monthsLivingWithAbroad) && decide (ageAtEnd2025 birthYear ≤ 25)

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 1 d) (vigor 1900-01-01). Lusodescendant: resided permanently
abroad for at least two years with an ascendant (up to the 2nd degree, direct line) of original Portuguese
nationality not lost, also abroad for that period, and holds Portuguese nationality under Lei 37/81 art. 1 n.º 1. -/
def isLusodescendant (monthsAbroadWithAscendant ascendantDegree : Nat) (ascendantOriginalPortugueseNotLost
    ascendantAbroadSamePeriod nationalityUnderLei37_81_art1n1 : Bool) : Bool :=
  decide (24 ≤ monthsAbroadWithAscendant) && decide (1 ≤ ascendantDegree ∧ ascendantDegree ≤ 2) &&
    ascendantOriginalPortugueseNotLost && ascendantAbroadSamePeriod && nationalityUnderLei37_81_art1n1

theorem family_age_iff (y : Nat) (hy : y ≤ 2025) : ageAtEnd2025 y ≤ 25 ↔ 2000 ≤ y := by
  simp [ageAtEnd2025]; omega

theorem fourth_degree_collateral_excluded (m y : Nat) :
    isEmigrantFamily (.collateral 4) m y = false := by
  simp [isEmigrantFamily, qualifyingRelation]

/-- Source: Portaria 210/2025 [anexo] art. 14 n.º 2 b)-d) (vigor 1900-01-01). The secondary qualification the
candidate applies with. -/
inductive Art14Route
  | portugueseSecondary | foreignDiploma | partialForeignCourse
  deriving DecidableEq, Repr

/-- Source: Portaria 210/2025 [anexo] art. 14 n.ºs 2, 5 (vigor 1900-01-01). Documents: status certificate from the
Portuguese diplomatic/consular authority always; ENES + Portuguese certificate, or foreign proof + equivalence
certificate, or proof of the partial course and preceding cycle; plus the art. 15 request when replacing exams. -/
def art14RequiredDocs (route : Art14Route) (wantsSubstitution : Bool) : List Doc :=
  [Doc.emigrantStatusCertificate]
  ++ (match route with
      | .portugueseSecondary => [Doc.fichaENES2025, Doc.portugueseSecondaryCertificate]
      | .foreignDiploma => [Doc.foreignSecondaryProof, Doc.equivalenceCertificate]
      | .partialForeignCourse => [Doc.partialCourseProof])
  ++ (if wantsSubstitution then [Doc.substitutionRequestArt15] else [])

/-- Source: Portaria 210/2025 [anexo] art. 14 n.ºs 3, 4 (vigor 1900-01-01). Foreign documents (n.º 2 c) i), d)) must
be authenticated by the foreign education services and recognised by the Portuguese consular authority or carry the
Hague apostille; the equivalence certificate (n.º 2 c) ii)) needs recognition or apostille; translations need the
same unless the original language is Spanish, French or English. -/
def art14DocValid (isForeignEducationDoc authenticatedByForeignServices recognisedOrApostille
    isTranslation originalInEsFrEn : Bool) : Bool :=
  (if isTranslation then originalInEsFrEn || recognisedOrApostille
   else if isForeignEducationDoc then authenticatedByForeignServices && recognisedOrApostille
   else recognisedOrApostille)

/-! ## Art. 17 — late application / alteration -/

/-- Source: Portaria 210/2025 [anexo] art. 17 n.º 1 a) b) (vigor 1900-01-01). Right opened by a review result
known after the application deadline. -/
inductive LateRight
  | lateApplication | alteration | none
  deriving DecidableEq, Repr

/-- Source: Portaria 210/2025 [anexo] art. 17 n.º 1 (vigor 1900-01-01). A review/complaint result on an exam (or
another element of the nota) known only after the application deadline and changing the grade opens, until three
business days after its divulgation: a) application, for students who only now meet the conditions; b) alteration,
for those who already applied. -/
def art17Right (knownAfterDeadline gradeChanged alreadyApplied nowMeetsConditions : Bool)
    (holiday : Date → Bool) (divulgation today : Date) : LateRight :=
  if knownAfterDeadline && gradeChanged && decide (divulgation.toDays ≤ today.toDays) &&
      decide (today.toDays ≤ (addBusinessDays holiday divulgation 3).toDays) then
    if alreadyApplied then .alteration
    else if nowMeetsConditions then .lateApplication else .none
  else .none

/-- Divulgation on Friday 2025-07-25 with no holidays: the window closes on Wednesday 2025-07-30. -/
theorem art17_window_spans_weekend :
    addBusinessDays (fun _ => false) ⟨2025, 7, 25⟩ 3 = ⟨2025, 7, 30⟩ := by decide +kernel

/-! ## Art. 19 — nota de candidatura -/

/-- Source: Portaria 210/2025 [anexo] art. 19 n.ºs 1, 3 (vigor 1900-01-01). Round half up to tenths an exact value
in units of 10⁻⁵ point (hundredths × per-mille); no intermediate rounding. Result in tenths. -/
def roundTenths (raw : Nat) : Nat := (raw + 5000) / 10000

/-- Source: Portaria 210/2025 [anexo] art. 19 n.º 1 a) (vigor 1900-01-01). Two exams: S×ps + P1×pp1 + P2×pp2; S in
hundredths of 0–200, P in 0–200, weights in ‰; result in tenths of 0–200. -/
def notaTwoExams (S ps P1 pp1 P2 pp2 : Nat) : Nat :=
  roundTenths (S * ps + 100 * P1 * pp1 + 100 * P2 * pp2)

/-- Source: Portaria 210/2025 [anexo] art. 19 n.º 1 b) (vigor 1900-01-01). Three exams. -/
def notaThreeExams (S ps P1 pp1 P2 pp2 P3 pp3 : Nat) : Nat :=
  roundTenths (S * ps + 100 * P1 * pp1 + 100 * P2 * pp2 + 100 * P3 * pp3)

/-- Source: Portaria 210/2025 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Two exams plus a prerequisite grade R
(hundredths of 0–200) with weight pr. -/
def notaWithPrerequisite (S ps P1 pp1 P2 pp2 R pr : Nat) : Nat :=
  roundTenths (S * ps + 100 * P1 * pp1 + 100 * P2 * pp2 + R * pr)

theorem nota_two_exams_le_200 (S ps P1 pp1 P2 pp2 : Nat) (hS : S ≤ 20000) (h1 : P1 ≤ 200) (h2 : P2 ≤ 200)
    (hw : ps + pp1 + pp2 = 1000) : notaTwoExams S ps P1 pp1 P2 pp2 ≤ 2000 := by
  unfold notaTwoExams roundTenths
  have a : S * ps ≤ 20000 * ps := Nat.mul_le_mul_right _ hS
  have b : 100 * P1 * pp1 ≤ 20000 * pp1 := Nat.mul_le_mul_right _ (by omega)
  have c : 100 * P2 * pp2 ≤ 20000 * pp2 := Nat.mul_le_mul_right _ (by omega)
  have : S * ps + 100 * P1 * pp1 + 100 * P2 * pp2 ≤ 20000 * 1000 := by
    rw [← hw, Nat.mul_add, Nat.mul_add]; omega
  omega

/-- Art. 19 alone does not bound the weights: with weights adding to 120 % a perfect candidate gets 240. -/
theorem nota_unbounded_without_weight_sum : notaTwoExams 20000 400 200 400 200 400 = 2400 := by decide

/-- 0,05 counts as a tenth: an exact 100,25 is rounded to 100,3. -/
theorem nota_rounding_half_up : notaTwoExams 10000 500 100 250 101 250 = 1003 := by decide

/-! ## Art. 20 — secondary classification S -/

/-- Source: Portaria 210/2025 [anexo] art. 20 n.º 1 (vigor 2025-05-13). Single three-year cycle: final grade
(hundredths of 0–20) truncated to tenths and converted to 0–200; result in hundredths of 0–200. -/
def sSingleCycle (finalHundredths : Nat) : Nat := finalHundredths / 10 * 100

/-- Source: Portaria 210/2025 [anexo] art. 20 n.º 3 (vigor 2025-05-13). DL 139/2012 courses: the final classification
including Educação Física is used for licenciaturas in CNAEF area 813 (Desporto); otherwise the general one. -/
def finalForAccess (dl139Course area813Licenciatura : Bool) (finalWithPE finalGeneral : Nat) : Nat :=
  if dl139Course && area813Licenciatura then finalWithPE else finalGeneral

/-- Source: Portaria 210/2025 [anexo] art. 20 n.º 5 (vigor 2025-05-13). Two cycles, with the missing
parentheses: (0,6·Sa + 0,4·Sb) × 10; Sa, Sb in tenths of 0–20; result in hundredths of 0–200. -/
def sTwoCyclesIntended (Sa Sb : Nat) : Nat := 60 * Sa + 40 * Sb

/-- Source: Portaria 210/2025 [anexo] art. 20 n.º 5 (vigor 2025-05-13). The formula as printed, with
the slip: «(0,6 × Sa) + (0,4 × Sb) × 10» = 0,6·Sa + 4·Sb; same units. Only an illustration: S is not
calculated this way. -/
def sTwoCyclesLiteral (Sa Sb : Nat) : Nat := 6 * Sa + 40 * Sb

/-- Source: Portaria 210/2025 [anexo] art. 20 n.º 7 (vigor 2025-05-13). Emigrants / family / lusodescendants with the
Portuguese 12.º ano but without the Portuguese 10.º or 11.º: Sa = Sb. -/
def sEmigrant12thOnly (Sb : Nat) : Nat := sTwoCyclesIntended Sb Sb

theorem art20_readings_differ_iff (Sa Sb : Nat) :
    sTwoCyclesLiteral Sa Sb = sTwoCyclesIntended Sa Sb ↔ Sa = 0 := by
  simp [sTwoCyclesLiteral, sTwoCyclesIntended]; omega

theorem art20_intended_max : sTwoCyclesIntended 200 200 = 20000 := by decide

theorem art20_literal_max : sTwoCyclesLiteral 200 200 = 9200 := by decide

/-- With Sa = Sb (n.º 7) the two-cycle S is the 12.º-year grade converted to 0–200, as for one cycle. -/
theorem s_emigrant_is_sb_times_ten (Sb : Nat) : sEmigrant12thOnly Sb = 100 * Sb := by
  simp [sEmigrant12thOnly, sTwoCyclesIntended]; omega

/-! ## Art. 27 — complaints and supervening grade changes -/

/-- Source: Portaria 210/2025 [anexo] art. 27 n.ºs 2, 3 (vigor 1900-01-01). Liminary rejection: unidentified,
unintelligible, out of time, or not delivered at the establishment where the candidate applied nor sent by
registered mail. -/
def complaintLiminarilyRejected (identified intelligible deliveredAtApplicationSchool sentByRegisteredMail : Bool)
    (submitted deadline : Date) : Bool :=
  !identified || !intelligible || decide (deadline.key < submitted.key) ||
    !(deliveredAtApplicationSchool || sentByRegisteredMail)

/-- Source: Portaria 210/2025 [anexo] art. 27 n.º 4 (vigor 1900-01-01). Decisions on admitted complaints are
notified by registered letter with acknowledgment of receipt, or by e-mail if the complainant consented. -/
def complaintNotificationValid (registeredWithAR byEmail consentEmail : Bool) : Bool :=
  registeredWithAR || (byEmail && consentEmail)

/-- Source: Portaria 210/2025 [anexo] art. 27 n.ºs 5, 6 (vigor 1900-01-01). A complaint decision changing an exam
grade or S, known when it can no longer count for the nota nor for art. 17, opens for three business days after
divulgation: a) applicants may ask to alter the result (options included, n.º 6); b) non-applicants may apply. -/
def art27Right (gradeChanged tooLateForNotaAndArt17 alreadyApplied : Bool)
    (holiday : Date → Bool) (divulgation today : Date) : LateRight :=
  if gradeChanged && tooLateForNotaAndArt17 && decide (divulgation.toDays ≤ today.toDays) &&
      decide (today.toDays ≤ (addBusinessDays holiday divulgation 3).toDays) then
    if alreadyApplied then .alteration else .lateApplication
  else .none

/-- Art. 27 n.º 5 b) opens an application for every non-applicant, whereas art. 17 n.º 1 a) requires that the student
only then meets the conditions. -/
theorem art27_no_only_now_condition (h : Date → Bool) (d t : Date)
    (hw : art27Right true true false h d t ≠ .none) : art27Right true true false h d t = .lateApplication := by
  unfold art27Right at *
  split <;> simp_all

/-! ## Art. 34 — report to the DGES -/

/-- Source: Portaria 210/2025 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Deadline for each establishment to report
its placed candidates to the DGES: 30 (calendar) days after the last application phase. -/
def reportDeadline (lastPhase : Date) : Date := lastPhase.addDays 30

/-- Source: Portaria 210/2025 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Report on time. -/
def reportOnTime (lastPhase sent : Date) : Bool := decide (sent.toDays ≤ (reportDeadline lastPhase).toDays)

end Law.Acts.Portaria_210_2025.P007
