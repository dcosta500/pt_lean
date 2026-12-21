import Law.Common

/-!
# Portaria 180-A/2020 — Regulamento dos concursos institucionais (ensino superior privado, 2020-2021), batch 007

## Articles formalized ([anexo])
3 (general conditions to apply), 7 n.º 4 (substitution of entrance exams by exams of non-Portuguese courses),
14 (documents of the application file), 15 (emigrants and family members: definitions, documents, legalisation),
18 (late application / alteration after a grade revision: three business days), 20 (nota de candidatura and its
rounding), 21 (secondary classification S), 28 (complaints, preliminary rejection, notification, supervening grade
changes), 35 (report to the DGES within 30 days of the last phase).

Nothing triaged (the triage file is empty).

## Modelling choices and readings
* Grades: exam grades `P` are integers 0–200; `S`, `R` and the nota de candidatura are in tenths of a point on the
  0–200 scale (0–2000). Weights `ps`, `ppᵢ`, `pr` are in per-mille. The article does not require the weights to sum
  to 100 %; with a 100 % sum and grades in range the nota stays in 0–200 (`nota_le_2000`).
* Art. 20 n.º 2 does not give the scale of `R` (pre-requisite classification); it is taken as an input on the
  0–200 scale like the other terms.
* Art. 20 rounding "às décimas, considerando como uma décima o valor não inferior a 0,05": half-up to tenths of the
  exact value (n.º 3: no intermediate rounding).
* Art. 3 a): the school year "2019-2020" is encoded by its starting calendar year (2019).
* Art. 7 n.ºs 1-3 delegate the exams, the usable exams and the art. 20.º-A DL 296-A/98 pairs to CNAES deliberations;
  only the n.º 4 eligibility test is decidable, with the CNAES facts as Bool inputs.
* Art. 15 n.º 1: residence periods are in months (two years = 24 months). "não tenha idade superior a 25 anos em
  31 de dezembro de 2020" reduces to birth year ≥ 1995 for valid birth dates (`family_age_iff`).
* Art. 18 / art. 28 n.º 5 "três dias úteis após a respetiva divulgação": counted from the day after disclosure,
  Monday–Friday minus a holiday predicate supplied as a parameter.
* Art. 28 n.º 1: the complaint deadline is fixed by the institution (art. 4 n.º 1, read in this session); an input.
* Art. 21 n.ºs 3, 5, 7, 9 point to the rules of each course / CNAES: S is then an input. N.º 1: the final
  classification is taken to tenths without rounding on 0–20 and multiplied by 10.
* Art. 21 n.º 4: for DL 139/2012 courses Physical Education counts only for licenciaturas in CNAEF area 813; for
  other courses the article says nothing (`none`).

## Notes (not findings)
* Art. 21 n.º 7 speaks of "cursos de ensino secundário a que se refere o n.º 1 do artigo 15.º", but art. 15 n.º 1
  defines persons (emigrants, family members), not courses; the courses are those of art. 15 n.º 2 c)/d). Read as a
  reference to the emigrants' foreign courses.
* Art. 14 n.º 5 asks for "a classificação a que se refere o n.º 5 do artigo 21.º" (extinct pre-1989 courses) for
  holders by equivalence; n.º 7 of art. 21 would fit better. Evidentiary only.
* Art. 28 n.º 7 says "os pedidos a que se refere o número anterior"; the requests are in n.º 5 (n.º 6 only widens
  their scope). Harmless.
* Art. 18 and art. 28 n.º 5 are complementary: the latter applies only when the change can no longer be used under
  art. 18 (`art28_excludes_art18`).

## Findings
* Art. 21 n.º 6 (missing parentheses): the formula is printed «(0,6 x Sa) + (0,4 x Sb) x 10» (DB
  text), without the parentheses around the sum. The defect is only one of writing: n.º 1 puts S on
  the «escala de 0 a 200», and only the whole sum times 10, (0,6·Sa + 0,4·Sb) × 10, gives that scale
  (`sTwoCycleIntended`, `art21_intended_max`). `art21_readings_differ_iff` and `art21_literal_max`
  only illustrate the slip: with the 10 on the Sb term alone the result would differ whenever
  Sa > 0, and Sa = Sb = 20 would give 92. S is not calculated that way.

## Left out
Publication duties, the CNAES deliberations, the institution's application form, art. 8 (COVID substitution) and the
other articles of the regulation (other batches).
-/

namespace Law.Acts.Portaria_180_A_2020.P007
open Law

/-! ## Art. 3 — general conditions -/

/-- Source: Portaria 180-A/2020 [anexo] art. 3 (vigor 1900-01-01). Applicant facts for the general conditions. -/
structure Art3Applicant where
  /-- Starting calendar year of the school year in which secondary (or equivalent) was completed. -/
  secondaryCompletedSchoolYear : Option Nat
  provesCapacity : Bool
  internationalStudentStatute : Bool
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 3 a)-c) (vigor 1900-01-01). Cumulative conditions: secondary completed
up to 2019-2020 inclusive, proof of capacity, not covered by the international student statute (DL 36/2014). -/
def mayApplyArt3 (a : Art3Applicant) : Bool :=
  (match a.secondaryCompletedSchoolYear with
   | some y => decide (y ≤ 2019)
   | none => false) && a.provesCapacity && !a.internationalStudentStatute

theorem completion_2020_21_excluded (a : Art3Applicant) (h : a.secondaryCompletedSchoolYear = some 2020) :
    mayApplyArt3 a = false := by
  simp [mayApplyArt3, h]

theorem international_student_excluded (a : Art3Applicant) (h : a.internationalStudentStatute = true) :
    mayApplyArt3 a = false := by
  simp [mayApplyArt3, h]

/-! ## Art. 7 n.º 4 — substitution by exams of non-Portuguese courses -/

/-- Source: Portaria 180-A/2020 [anexo] art. 7 n.ºs 3-4 (vigor 1900-01-01). A candidate may replace the entrance
exams by final exams of a non-Portuguese course only for a pair listed under art. 20.º-A DL 296-A/98, holding a
course legally equivalent to Portuguese secondary and named in the CNAES deliberation, within its terms. -/
def mayReplaceExamsArt7 (pairUnder20A courseLegallyEquivalent courseListedByCNAES withinCNAESTerms : Bool) : Bool :=
  pairUnder20A && courseLegallyEquivalent && courseListedByCNAES && withinCNAESTerms

/-! ## Art. 14 — documents of the application file -/

/-- Source: Portaria 180-A/2020 [anexo] art. 14 (vigor 1900-01-01). Documents of the application file. -/
inductive Doc
  | applicationForm | fichaENES2020 | fichaPrereq2020 | documentaryPrereqProof | dl36Art3n2Proof
  | dgesSubstitutionForm | identityDocument
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 14 (vigor 1900-01-01). Facts deciding which documents apply. -/
structure Art14Facts where
  pairNeedsPhysicalPrereqTest : Bool
  pairNeedsDocumentaryPrereq : Bool
  /-- Situation of art. 3 n.º 2 a)-d) of DL 36/2014 invoked. -/
  invokesDL36Art3n2 : Bool
  /-- Substitution of exams under art. 20.º-A DL 296-A/98 (art. 14 n.º 6). -/
  substitutes20A : Bool
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 14 n.º 1 a)-c), n.º 2 a)-b), n.º 6, n.º 8 (vigor 1900-01-01).
Required documents: form, ficha ENES 2020 (also when 2018/2019 exams are used, n.º 3), pre-requisite sheet when a
physical/functional/vocational test is required, documentary proofs when applicable, the DGES electronic form when
substituting under art. 20.º-A, and the identity card (or a simple photocopy). -/
def requiredDocs (f : Art14Facts) : List Doc :=
  [Doc.applicationForm, .fichaENES2020, .identityDocument]
  ++ (if f.pairNeedsPhysicalPrereqTest then [.fichaPrereq2020] else [])
  ++ (if f.pairNeedsDocumentaryPrereq then [.documentaryPrereqProof] else [])
  ++ (if f.invokesDL36Art3n2 then [.dl36Art3n2Proof] else [])
  ++ (if f.substitutes20A then [.dgesSubstitutionForm] else [])

/-- Source: Portaria 180-A/2020 [anexo] art. 14 n.º 4 (vigor 1900-01-01). For two-cycle courses (2 + 1 years) the
ficha ENES must show the classification of each cycle; otherwise one final classification. -/
def enesClassificationsRequired (twoCycleCourse : Bool) : Nat := if twoCycleCourse then 2 else 1

/-- Source: Portaria 180-A/2020 [anexo] art. 14 n.º 3 (vigor 1900-01-01). National exams of 2018 and 2019 (as well
as 2020) are usable through the ficha ENES 2020, issued by the school where they were taken. -/
def examYearUsableViaENES (year : Nat) : Bool := year == 2018 || year == 2019 || year == 2020

theorem enes_always_required (f : Art14Facts) : Doc.fichaENES2020 ∈ requiredDocs f := by
  simp [requiredDocs]

/-! ## Art. 15 — emigrants and family members -/

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 1 a) (vigor 1900-01-01). Emigrant: Portuguese citizen with at
least two years (24 months) of permanent residence abroad in a country where they had paid work. -/
def isEmigrant (portugueseCitizen : Bool) (monthsPermanentResidenceAbroad : Nat) (paidWorkThere : Bool) : Bool :=
  portugueseCitizen && decide (24 ≤ monthsPermanentResidenceAbroad) && paidWorkThere

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 1 b)-c) (vigor 1900-01-01). Family relations admitted. -/
inductive Relation
  | spouse
  | directLine (degree : Nat)
  | collateral (degree : Nat)
  | unmarriedPartnerOrCommonHousehold
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 1 b)-c) (vigor 1900-01-01). Spouse, kin or in-law in the
direct line (any degree) or collateral up to the 3rd degree, or partner in união de facto / economia comum. -/
def relationQualifies : Relation → Bool
  | .spouse => true
  | .directLine _ => true
  | .collateral d => decide (d ≤ 3)
  | .unmarriedPartnerOrCommonHousehold => true
  | .other => false

/-- Completed years of age on date `on` for someone born on `birth`. -/
def ageOn (birth on : Date) : Nat :=
  on.y - birth.y - (if on.m * 100 + on.d < birth.m * 100 + birth.d then 1 else 0)

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 1 b) (vigor 1900-01-01). Family member: qualifying relation,
at least two years (24 months) of permanent joint residence abroad, age not above 25 on 2020-12-31. -/
def isFamilyMember (r : Relation) (monthsJointResidenceAbroad : Nat) (birth : Date) : Bool :=
  relationQualifies r && decide (24 ≤ monthsJointResidenceAbroad) && decide (ageOn birth ⟨2020, 12, 31⟩ ≤ 25)

theorem family_age_iff (b : Date) (hv : b.valid = true) (hy : b.y ≤ 2020) :
    ageOn b ⟨2020, 12, 31⟩ ≤ 25 ↔ 1995 ≤ b.y := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  have hd : b.d ≤ 31 := by
    have : Date.daysInMonth b.y b.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  have : ¬ (12 * 100 + 31 < b.m * 100 + b.d) := by omega
  simp only [ageOn, this, if_false]
  omega

theorem collateral_4th_degree_excluded : relationQualifies (.collateral 4) = false := by decide

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Basis on which the emigrant applies. -/
inductive EmigrantBasis
  | portugueseSecondary | foreignDiploma | partialForeignSecondary
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Documents of an emigrant applicant. -/
inductive EmigrantDoc
  | consularCertificate | fichaENES2020 | secondaryCompletionProof | foreignDiplomaAndGrade
  | sufficiencyDeclarationOrEquivalence | partialAndPrecedingCycleProof
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.º 2 a)-d) (vigor 1900-01-01). Documents required by basis; the
consular certificate always. -/
def emigrantDocs : EmigrantBasis → List EmigrantDoc
  | .portugueseSecondary => [.consularCertificate, .fichaENES2020, .secondaryCompletionProof]
  | .foreignDiploma => [.consularCertificate, .foreignDiplomaAndGrade, .sufficiencyDeclarationOrEquivalence]
  | .partialForeignSecondary => [.consularCertificate, .partialAndPrecedingCycleProof]

/-- Source: Portaria 180-A/2020 [anexo] art. 15 n.ºs 3-4 (vigor 1900-01-01). Translations need consular recognition
or the Hague apostille unless the original language is Spanish, French or English. -/
def translationNeedsLegalisation (originalLanguage : String) : Bool :=
  !(originalLanguage == "es" || originalLanguage == "fr" || originalLanguage == "en")

/-! ## Business days (art. 18, art. 28 n.º 5) -/

/-- Monday–Friday and not a holiday (holidays supplied by the caller). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- The `k`-th business day after `t` (with a fuel bound on calendar days). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Nat → Date
  | _, 0 => t
  | 0, _ => t
  | k + 1, fuel + 1 =>
    let t' := t.addDays 1
    if isBusinessDay holiday t' then addBusinessDays holiday t' k fuel
    else addBusinessDays holiday t' (k + 1) fuel

/-- Source: Portaria 180-A/2020 [anexo] art. 18 n.º 1, art. 28 n.º 5 (vigor 1900-01-01). Last day of the
"três dias úteis após a respetiva divulgação" window. -/
def threeBusinessDayDeadline (holiday : Date → Bool) (disclosure : Date) : Date :=
  addBusinessDays holiday disclosure 3 400

/-- A Friday disclosure (2020-09-04), no holidays: the window ends on Wednesday 2020-09-09. -/
theorem friday_disclosure_deadline :
    threeBusinessDayDeadline (fun _ => false) ⟨2020, 9, 4⟩ = ⟨2020, 9, 9⟩ := by decide +kernel

/-! ## Art. 18 — application or alteration after a grade revision -/

/-- Source: Portaria 180-A/2020 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Facts of a revision / complaint result. -/
structure Art18Case where
  /-- Result of a revision or complaint (exam or other element of the nota) known only after the application
  deadline. -/
  knownAfterApplicationDeadline : Bool
  changesClassification : Bool
  alreadyApplied : Bool
  /-- Only now meets the conditions to apply. -/
  nowMeetsConditions : Bool
  disclosure : Date
  requestDate : Date
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 18 n.º 1 a)-b) (vigor 1900-01-01). What the candidate may do. -/
inductive LateRight
  | applyNow | alterApplication
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 18 n.º 1 a)-b) (vigor 1900-01-01). When the result is known after the
deadline and changes the classification, within three business days of disclosure: applicants may alter the
application, non-applicants who only now qualify may apply. -/
def art18Right (holiday : Date → Bool) (c : Art18Case) : Option LateRight :=
  if c.knownAfterApplicationDeadline && c.changesClassification
      && decide (c.requestDate ≤ threeBusinessDayDeadline holiday c.disclosure) then
    if c.alreadyApplied then some .alterApplication
    else if c.nowMeetsConditions then some .applyNow else none
  else none

theorem art18_needs_change (h : Date → Bool) (c : Art18Case) (hc : c.changesClassification = false) :
    art18Right h c = none := by
  simp [art18Right, hc]

/-! ## Art. 20 — nota de candidatura -/

/-- Source: Portaria 180-A/2020 [anexo] art. 20 n.º 1 a)-b) (vigor 1900-01-01). One or two entrance exams: grade
0–200 and weight in per-mille. -/
inductive Exams
  | one (p pp : Nat)
  | two (p1 pp1 p2 pp2 : Nat)
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 20 (vigor 1900-01-01). Inputs of the nota de candidatura. -/
structure NotaInput where
  /-- S in tenths of 0–200. -/
  s10 : Nat
  /-- Weight of S, per-mille. -/
  ps : Nat
  exams : Exams
  /-- Pre-requisite (n.º 2): weight `pr` per-mille and classification `R` in tenths of 0–200. -/
  prereq : Option (Nat × Nat)
  deriving Repr

/-- Exam part of the numerator (units of 10⁻⁴ point). -/
def examPart : Exams → Nat
  | .one p pp => 10 * p * pp
  | .two p1 pp1 p2 pp2 => 10 * p1 * pp1 + 10 * p2 * pp2

/-- Sum of the exam weights. -/
def examWeight : Exams → Nat
  | .one _ pp => pp
  | .two _ pp1 _ pp2 => pp1 + pp2

/-- Source: Portaria 180-A/2020 [anexo] art. 20 n.ºs 1-3 (vigor 1900-01-01). Exact value of
(S × ps) + Σ(P × pp) [+ (pr × R)] in units of 10⁻⁴ point, with no intermediate rounding. -/
def notaRaw (c : NotaInput) : Nat :=
  c.s10 * c.ps + examPart c.exams + (match c.prereq with | some (pr, r) => r * pr | none => 0)

/-- Source: Portaria 180-A/2020 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Nota de candidatura in tenths of 0–200,
rounded to tenths with 0,05 counting as a tenth (half-up). -/
def nota (c : NotaInput) : Nat := (notaRaw c + 500) / 1000

/-- Total weight of the formula. -/
def totalWeight (c : NotaInput) : Nat :=
  c.ps + examWeight c.exams + (match c.prereq with | some (pr, _) => pr | none => 0)

/-- Every grade in range: S, R ≤ 200,0 and P ≤ 200. -/
def gradesInRange (c : NotaInput) : Prop :=
  c.s10 ≤ 2000 ∧
  (match c.exams with
   | .one p _ => p ≤ 200
   | .two p1 _ p2 _ => p1 ≤ 200 ∧ p2 ≤ 200) ∧
  (match c.prereq with | some (_, r) => r ≤ 2000 | none => True)

theorem notaRaw_le (c : NotaInput) (h : gradesInRange c) : notaRaw c ≤ 2000 * totalWeight c := by
  obtain ⟨s, ps, ex, pq⟩ := c
  simp only [gradesInRange] at h
  obtain ⟨hs, he, hp⟩ := h
  have h1 : s * ps ≤ 2000 * ps := Nat.mul_le_mul_right ps hs
  have h2 : examPart ex ≤ 2000 * examWeight ex := by
    cases ex with
    | one p pp =>
      simp only [examPart, examWeight] at *
      exact Nat.mul_le_mul_right pp (by omega)
    | two p1 pp1 p2 pp2 =>
      simp only [examPart, examWeight] at *
      have a := Nat.mul_le_mul_right pp1 (show 10 * p1 ≤ 2000 by omega)
      have b := Nat.mul_le_mul_right pp2 (show 10 * p2 ≤ 2000 by omega)
      rw [Nat.mul_add]; omega
  have h3 : (match pq with | some (pr, r) => r * pr | none => 0) ≤
      2000 * (match pq with | some (pr, _) => pr | none => 0) := by
    cases pq with
    | none => simp
    | some x =>
      obtain ⟨pr, r⟩ := x
      simp only at *
      exact Nat.mul_le_mul_right pr hp
  simp only [notaRaw, totalWeight]
  rw [Nat.mul_add, Nat.mul_add]
  omega

/-- With weights summing to 100 % and grades in range, the nota stays in 0–200. -/
theorem nota_le_2000 (c : NotaInput) (h : gradesInRange c) (hw : totalWeight c = 1000) : nota c ≤ 2000 := by
  have := notaRaw_le c h
  rw [hw] at this
  unfold nota
  omega

/-- Monotone in the grade of a single required exam. -/
theorem nota_mono_one_exam (s ps p p' pp : Nat) (pq : Option (Nat × Nat)) (hle : p ≤ p') :
    nota ⟨s, ps, .one p pp, pq⟩ ≤ nota ⟨s, ps, .one p' pp, pq⟩ := by
  have : 10 * p * pp ≤ 10 * p' * pp := Nat.mul_le_mul_right pp (by omega)
  simp only [nota, notaRaw, examPart]
  exact Nat.div_le_div_right (by omega)

/-- Half-up rounding: 0,05 rounds to one tenth, 0,0499… does not. -/
theorem rounding_half_up : nota ⟨0, 0, .one 0 0, some (1, 500)⟩ = 1 ∧
    nota ⟨0, 0, .one 0 0, some (1, 499)⟩ = 0 := by decide

/-! ## Art. 21 — secondary classification S -/

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Single three-year cycle: final
classification on 0–20 to tenths (no rounding, `c10`) converted to 0–200; result in tenths of 0–200. -/
def sSingleCycle (c10 : Nat) : Nat := c10 * 10

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 2 (vigor 1900-01-01). For subjects with a compulsory final exam,
the better of the internal classification and the subject's final classification. -/
def subjectClassification (internal final : Nat) : Nat := max internal final

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Whether Physical Education counts in the
final classification: for DL 139/2012 courses, only for licenciaturas in CNAEF area 813 (Desporto); otherwise the
article is silent. -/
def physicalEducationCounts (dl139Course area813Licenciatura : Bool) : Option Bool :=
  if dl139Course then some area813Licenciatura else none

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 6 (vigor 1900-01-01). The formula with the
missing parentheses, (0,6 × Sa + 0,4 × Sb) × 10; Sa, Sb in tenths of 0–20; result in hundredths of a
point on 0–200. -/
def sTwoCycleIntended (sa10 sb10 : Nat) : Nat := 60 * sa10 + 40 * sb10

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 6 (vigor 1900-01-01). The formula as printed,
with the slip: «(0,6 x Sa) + (0,4 x Sb) x 10» with ordinary precedence is 0,6 × Sa + 4 × Sb;
hundredths of a point. Only an illustration: S is not calculated this way. -/
def sTwoCycleLiteral (sa10 sb10 : Nat) : Nat := 6 * sa10 + 40 * sb10

/-- Source: Portaria 180-A/2020 [anexo] art. 21 n.º 8 (vigor 1900-01-01). Emigrants (and family) applying with the
Portuguese 12.º ano but without the Portuguese 10.º/11.º anos: Sa = Sb. -/
def saForEmigrant (holds10or11PT : Bool) (sa10 sb10 : Nat) : Nat := if holds10or11PT then sa10 else sb10

theorem art21_readings_differ_iff (sa sb : Nat) :
    sTwoCycleIntended sa sb ≠ sTwoCycleLiteral sa sb ↔ 0 < sa := by
  simp only [sTwoCycleIntended, sTwoCycleLiteral]; omega

theorem art21_literal_max : sTwoCycleLiteral 200 200 = 9200 := by decide
theorem art21_intended_max : sTwoCycleIntended 200 200 = 20000 := by decide

/-- The formula as printed would never exceed 92 points, short of the 200 of the scale of n.º 1. An
illustration of the slip. -/
theorem art21_literal_bounded (sa sb : Nat) (ha : sa ≤ 200) (hb : sb ≤ 200) :
    sTwoCycleLiteral sa sb ≤ 9200 := by
  simp only [sTwoCycleLiteral]; omega

/-- The corrected formula agrees with the single-cycle rule when Sa = Sb (art. 21 n.º 8 case). -/
theorem art21_emigrant_intended (sb : Nat) :
    sTwoCycleIntended (saForEmigrant false 0 sb) sb = 10 * sSingleCycle sb := by
  simp only [sTwoCycleIntended, saForEmigrant, sSingleCycle, Bool.false_eq_true, if_false]; omega

/-! ## Art. 28 — complaints -/

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.ºs 1-3 (vigor 1900-01-01). Facts of a complaint. -/
structure Complaint where
  identified : Bool
  intelligible : Bool
  reasoned : Bool
  /-- Within the deadline fixed by the institution under art. 4. -/
  withinDeadline : Bool
  /-- Delivered at the institution where the candidate applied. -/
  deliveredAtApplicationInstitution : Bool
  sentByRegisteredMail : Bool
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Preliminary rejection: unidentified,
unintelligible, out of time, or not delivered at the right place (n.º 2: the application institution or by
registered mail). -/
def rejectedPreliminarily (c : Complaint) : Bool :=
  !c.identified || !c.intelligible || !c.withinDeadline
    || !(c.deliveredAtApplicationInstitution || c.sentByRegisteredMail)

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Notification channels for decisions on
complaints not rejected preliminarily: registered mail with acknowledgement, or e-mail with the complainant's
consent. -/
inductive Channel
  | registeredMailAR | email | ordinaryMail
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Whether a channel is valid. -/
def validNotification (emailConsent : Bool) : Channel → Bool
  | .registeredMailAR => true
  | .email => emailConsent
  | .ordinaryMail => false

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.ºs 5-6 (vigor 1900-01-01). Supervening change from a complaint
decision. -/
structure Art28n5Case where
  changesExamOrSecondaryClassification : Bool
  /-- The decision is known when it can still be used for the nota de candidatura. -/
  usableForNota : Bool
  /-- … or still usable under art. 18. -/
  usableForArt18 : Bool
  applied : Bool
  disclosure : Date
  requestDate : Date
  deriving Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.ºs 5-6 (vigor 1900-01-01). What may be requested. -/
inductive SupervenientRight
  | alterResultAndOptions | applyNow
  deriving DecidableEq, Repr

/-- Source: Portaria 180-A/2020 [anexo] art. 28 n.ºs 5-7 (vigor 1900-01-01). When the change can be used neither for
the nota nor under art. 18, within three business days of disclosure: applicants may ask to alter the result (and
their options, n.º 6), non-applicants may apply; decided as rectifications under art. 33. -/
def art28Right (holiday : Date → Bool) (c : Art28n5Case) : Option SupervenientRight :=
  if c.changesExamOrSecondaryClassification && !c.usableForNota && !c.usableForArt18
      && decide (c.requestDate ≤ threeBusinessDayDeadline holiday c.disclosure) then
    if c.applied then some .alterResultAndOptions else some .applyNow
  else none

theorem art28_excludes_art18 (h : Date → Bool) (c : Art28n5Case) (hu : c.usableForArt18 = true) :
    art28Right h c = none := by
  simp [art28Right, hu]

/-! ## Art. 35 — information to the DGES -/

/-- Source: Portaria 180-A/2020 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Each institution reports the candidates
placed to the DGES within 30 days after the last application phase. -/
def dgesReportDeadline (lastPhase : Date) : Date := lastPhase.addDays 30

/-- Source: Portaria 180-A/2020 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Whether a report date is timely. -/
def dgesReportTimely (lastPhase report : Date) : Bool := decide (report ≤ dgesReportDeadline lastPhase)

end Law.Acts.Portaria_180_A_2020.P007
