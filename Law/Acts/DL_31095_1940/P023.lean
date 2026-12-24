import Law.Common
import Law.Prazos.Counting

/-!
# DL 31095/1940 (Código Administrativo), batch 023: concursos, provimento, posse, attendance, absences and leave

## Articles formalized (text from `data/dre.sqlite3`, `anexo2`)
* Concursos and provimento: arts. 463, 466, 471, 473, 474, 476, 477, 480, 483, 485, 486, 487, 488, 488-A, 489, 490.
* Posse: arts. 493, 497.
* Attendance, absences, leave: arts. 504, 507, 508, 510, 514, 515.

## Modelling choices and readings
* Dates are `Law.Date`; "N anos/meses" are added with a local `addMonths` (clamped to the last day of the month).
  Day periods are counted as day numbers (`Date.toDays`), the trigger day itself not counted.
* «anunciados no Diário do Governo com trinta dias de antecedência, pelo menos» (463 § 2, 473 §
  único) is checked as `announce + 30 ≤ event`. «serão publicados pelo Govêrno três meses antes,
  pelo menos» (474 § único, 483 § único) is counted back from the event (`Law.Prazos.mesesAntes`):
  the last day is the corresponding one, or the end of that month.
* Classifications (466, 477, 486) are integers on the 0-20 scale; "inferior a 10 valores" excludes, so 10 passes.
  The graded list is ordered by classification; ties are kept in input order (the statute gives no tie-break here;
  art. 489 § 2 gives military service as preference, an input to the comparison).
* Every judgment ("bom e efectivo serviço", "motivo justificado", "provas de moralidade, aptidão e zêlo", "urgência",
  the requirements of art. 460, "boas informações", "não prejudique o serviço") is a `Bool` input. Art. 460 itself is
  not restated.
* 488-A § 1 applies "o disposto no § 1.º do artigo 480.º" (three-year provisional provimento) to a nominee who
  already belongs to the quadro geral, although 480 § 1 by itself only covers non-officials: read as an express
  extension (note, not a finding). `art488AEnd` encodes § 2 for that three-year period.
* 490: nominations are simultaneous iff at most 10 days apart (§ 1); a later nomination more than 10 days after
  being provided is non-existent (§ 2). The two cases partition the possibilities (`nomination_cases_partition`).
* 493: the extension of § 2 is up to 30 days for a justified motive, or unbounded for illness; any extension of more
  than 90 days needs the Government (§ 3). The reinstatement case (§ 4) runs 30 days from notification/publication.
* 507: the n-th absence of a calendar month (1-based) is within the two-day allowance iff n ≤ 2; justification
  follows the chief, or on appeal (§ 2) the governor/administrator/president, whose decision is final.
* 508: kinship in the straight line any degree; in the collateral line only 2nd and 3rd degree.
* 510 § 1: "três dias, a contar do terceiro dia da doença" is read as: the third day of illness is day 0 of the count,
  so the last day is illness start + 2 + 3. "Dois meses" (§ 1) is read as 60 days. § 5: full pay for the first 30 days
  of a confirmed illness, then loss of the vencimento de exercício; the tuberculosis regime is a `Bool` input.
* 514 § 2: absences of the previous civil year are deducted, except illness absences up to 30 days (the excess is
  deducted) and those under art. 508. § 6: 2 or 3 consecutive years without leave allow up to 60 or 90 days when to
  be enjoyed outside the continent or the island district; the caput's 30-day cap applies otherwise.
* 515: total sick leave at most 2 months, extensible month by month up to 6 months; then retirement (if entitled) or
  3 months unpaid leave; after that, licença ilimitada. Months of leave are counted as whole months.

## Findings
None.

## Notes
* 466 vs 477/486: the same 0-20 scale and the same 10-value cutoff appear in three articles; consistent.
* 488-A § 2 drops "moralidade" from 480 § 2's test; different regimes, not a conflict.
* 497 is formalized as a total map from the person being installed to the competent authority.

## Left out
Who opens the concursos (463 caput, § 1: organisational), contents of the tests (474 caput, 483 caput), the
procedure of 488 §§ 2-3, 507 § 1 (who may give the notice), 510 §§ 2-4 (contents of the certificate, verification),
514 §§ 1, 3, 5 (no loss of pay, information, revocability), 493 § 5 (fiscal equivalence).
-/

namespace Law.Acts.DL_31095_1940.P023

open Law
open Law.Prazos (mesesAntes)

/-- `n` months after `d`, clamped to the last day of the resulting month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `n` years after `d`. -/
def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- `k` days after `d` (day numbers). -/
def daysAfter (d : Date) (k : Nat) : Nat := d.toDays + k

/-! ### Concursos: notice, validity, publication of regulations -/

/-- Source: DL 31095/1940 [anexo2] art. 463 § 2.º (vigor 1900-01-01). Minimum notice (days) for announcing concursos of the quadros privativos in the Diário do Governo. -/
def privateQuadroNoticeDays : Nat := 30

/-- Source: DL 31095/1940 [anexo2] art. 463 § 2.º (vigor 1900-01-01). The announcement is timely iff published at least thirty days before the concurso. -/
def privateQuadroNoticeOk (announce concurso : Date) : Bool :=
  decide (announce.toDays + privateQuadroNoticeDays ≤ concurso.toDays)

/-- Source: DL 31095/1940 [anexo2] art. 463 § 3.º (vigor 1900-01-01). A concurso of the quadros privativos is valid for three years from the publication of the results in the Diário do Governo: valid on `d` iff publication ≤ d < publication + 3 years. -/
def privateQuadroConcursoValid (resultsPublished d : Date) : Bool :=
  decide (resultsPublished.toDays ≤ d.toDays ∧ d.toDays < (addYears resultsPublished 3).toDays)

/-- Source: DL 31095/1940 [anexo2] art. 473 (vigor 1900-01-01). The habilitação concurso for the quadro geral administrativo is valid for three years (counted from the publication of the list, art. 477). -/
def habilitacaoConcursoValid (listPublished d : Date) : Bool :=
  decide (listPublished.toDays ≤ d.toDays ∧ d.toDays < (addYears listPublished 3).toDays)

/-- Source: DL 31095/1940 [anexo2] art. 473 § único (vigor 1900-01-01). Habilitação concursos are announced in the Diário do Governo at least thirty days in advance. -/
def habilitacaoNoticeOk (announce concurso : Date) : Bool :=
  decide (announce.toDays + 30 ≤ concurso.toDays)

/-- Source: DL 31095/1940 [anexo2] art. 474 § único (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The regulation and programme of the habilitação concurso
(or their amendments) must be published at least three months before the tests. -/
def habilitacaoRegulationOk (published tests : Date) : Bool :=
  decide (published.toDays ≤ (mesesAntes tests 3).toDays)

/-- Published on 30 November for tests on 28 February: the last day was 28 November. -/
example : habilitacaoRegulationOk ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 31095/1940 [anexo2] art. 483 § único (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The regulations and programmes of promotion concursos (or
their amendments) must be published at least three months before the tests. -/
def promotionRegulationOk (published tests : Date) : Bool :=
  decide (published.toDays ≤ (mesesAntes tests 3).toDays)

/-- Both "três meses antes" rules are the same test. -/
theorem regulation_rules_agree (p t : Date) :
    habilitacaoRegulationOk p t = promotionRegulationOk p t := rfl

/-! ### Classification on 0-20 -/

/-- Source: DL 31095/1940 [anexo2] art. 466 § único (vigor 1970-01-01). A candidate of a concurso for the quadros privativos is excluded iff the classification (0-20) is below 10 valores. -/
def privateQuadroExcluded (score : Int) : Bool := decide (score < 10)

/-- Source: DL 31095/1940 [anexo2] art. 477 § 1.º (vigor 1970-01-01). A candidate of the habilitação concurso is excluded iff the final classification is below 10 valores. -/
def habilitacaoExcluded (score : Int) : Bool := decide (score < 10)

/-- Source: DL 31095/1940 [anexo2] art. 486 § 1.º (vigor 1900-01-01). A candidate of a promotion concurso is excluded iff the final classification is below 10 valores. -/
def promotionExcluded (score : Int) : Bool := decide (score < 10)

/-- A candidate with name and classification. -/
structure Candidate where
  id : Nat
  score : Int
  deriving Repr, DecidableEq

/-- Insert by descending score, after candidates with equal score (stable). -/
def insertDesc (c : Candidate) : List Candidate → List Candidate
  | [] => [c]
  | x :: xs => if x.score < c.score then c :: x :: xs else x :: insertDesc c xs

/-- Source: DL 31095/1940 [anexo2] art. 477 e § 2.º (vigor 1970-01-01). Graded list of the habilitação concurso: approved candidates (≥ 10) in descending order of classification; all are apt for 4.ª classe posts of the 2.ª categoria, the better classified preferred. -/
def gradedList (cs : List Candidate) : List Candidate :=
  (cs.filter (fun c => !habilitacaoExcluded c.score)).foldl (fun acc c => insertDesc c acc) []

/-- Source: DL 31095/1940 [anexo2] art. 486 e § 2.º (vigor 1900-01-01). Graded list of a promotion concurso: approved candidates in descending order, all apt for promotion, the better classified preferred. -/
def promotionGradedList (cs : List Candidate) : List Candidate :=
  (cs.filter (fun c => !promotionExcluded c.score)).foldl (fun acc c => insertDesc c acc) []

/-- Source: DL 31095/1940 [anexo2] art. 466 (vigor 1970-01-01). Graded proposal of a quadro-privativo concurso presented for provimento: approved candidates in descending order. -/
def privateQuadroProposal (cs : List Candidate) : List Candidate :=
  (cs.filter (fun c => !privateQuadroExcluded c.score)).foldl (fun acc c => insertDesc c acc) []

theorem cutoffs_agree (s : Int) :
    privateQuadroExcluded s = habilitacaoExcluded s ∧ habilitacaoExcluded s = promotionExcluded s :=
  ⟨rfl, rfl⟩

theorem ten_passes : habilitacaoExcluded 10 = false ∧ habilitacaoExcluded 9 = true := by decide

theorem graded_example :
    (gradedList [⟨1, 12⟩, ⟨2, 9⟩, ⟨3, 15⟩, ⟨4, 10⟩]).map (·.id) = [3, 1, 4] := by decide

/-! ### Article 471: promotion to escriturário-dactilógrafo de 1.ª classe -/

/-- Applicant to a promotion concurso to escriturário-dactilógrafo de 1.ª classe. -/
structure Art471Applicant where
  isSecondClassClerkSameQuadro : Bool
  isSecondClassClerkOtherQuadro : Bool
  /-- years of bom e efectivo serviço -/
  goodServiceYears : Nat
  /-- proposto de tesoureiro or auxiliar exercising with permanence -/
  isTreasurerProposto : Bool
  providedAgeUnder35 : Bool
  meetsArt460 : Bool
  hasSecondCycleOrEquiv : Bool

/-- Source: DL 31095/1940 [anexo2] art. 471 (vigor 1970-01-01). Admission to the first concurso: 2nd-class clerks of the same quadro with at least one year of good service; in a corpo administrativo's quadro also treasurer propostos/auxiliaries with permanence, provided under 35, meeting art. 460, with more than two years of good service. -/
def art471FirstAdmissible (corpoAdministrativo : Bool) (a : Art471Applicant) : Bool :=
  (a.isSecondClassClerkSameQuadro && decide (1 ≤ a.goodServiceYears)) ||
  (corpoAdministrativo && a.isTreasurerProposto && a.providedAgeUnder35 && a.meetsArt460 &&
    decide (2 < a.goodServiceYears))

/-- Source: DL 31095/1940 [anexo2] art. 471 § único (vigor 1970-01-01). A new concurso is opened when the first is deserted, no one is approved, or the approved are fewer than the vacancies arising within its validity. -/
def art471NewConcurso (applicants approved vacanciesInValidity : Nat) : Bool :=
  decide (applicants = 0 ∨ approved = 0 ∨ approved < vacanciesInValidity)

/-- Source: DL 31095/1940 [anexo2] art. 471 § único (vigor 1970-01-01). Admission to the new concurso: those admissible to the first, those in the same conditions from other quadros privativos, and outsiders with the 2.º ciclo dos liceus or equivalent. -/
def art471SecondAdmissible (corpoAdministrativo : Bool) (a : Art471Applicant) : Bool :=
  art471FirstAdmissible corpoAdministrativo a ||
  (a.isSecondClassClerkOtherQuadro && decide (1 ≤ a.goodServiceYears)) ||
  a.hasSecondCycleOrEquiv

theorem art471_second_widens (c : Bool) (a : Art471Applicant) (h : art471FirstAdmissible c a = true) :
    art471SecondAdmissible c a = true := by
  simp [art471SecondAdmissible, h]

/-! ### Article 476: admission to the habilitação concurso -/

/-- Source: DL 31095/1940 [anexo2] art. 476 n.os 1.º e 2.º (vigor 1970-01-01). Only officials of the quadros privativos with definitive provimento and more than five years of good service in the category, or graduates of any higher course, are admissible. -/
def art476Admissible (privateQuadroDefinitive : Bool) (goodYearsInCategory : Nat) (higherCourse : Bool) : Bool :=
  (privateQuadroDefinitive && decide (5 < goodYearsInCategory)) || higherCourse

/-- Source: DL 31095/1940 [anexo2] art. 476 § único (vigor 1970-01-01). A new concurso is opened when deserted or when the approved are fewer than the vacancies existing and foreseen within a year. -/
def art476NewConcurso (applicants approved vacanciesWithinYear : Nat) : Bool :=
  decide (applicants = 0 ∨ approved < vacanciesWithinYear)

/-- Source: DL 31095/1940 [anexo2] art. 476 § único (vigor 1970-01-01). In the new concurso, every official in the conditions of n.º 1 under sixty is a compulsory competitor. -/
def art476Compulsory (privateQuadroDefinitive : Bool) (goodYearsInCategory age : Nat) : Bool :=
  privateQuadroDefinitive && decide (5 < goodYearsInCategory) && decide (age < 60)

/-! ### Article 480: provimento by nomination, provisional period -/

/-- Status of a provimento. -/
inductive Provimento where
  | provisional | definitive
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 480 § 1.º (vigor 1900-01-01). The nomination is provisional for three years when it gives entry into the quadro and the nominee is not yet an administrative official. -/
def art480Initial (givesEntry isAdminOfficial : Bool) : Provimento :=
  if givesEntry && !isAdminOfficial then .provisional else .definitive

/-- Outcome at the end of a provisional period. -/
inductive EndOfProvisional where
  | converted | dismissed | compulsorilyPlacedInOwnClass
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 480 § 2.º (vigor 1900-01-01). After three years: converted into definitive if the official showed morality, aptitude and zeal; otherwise dismissed. `none` before the three years have passed. -/
def art480End (start today : Date) (moralityAptitudeZeal : Bool) : Option EndOfProvisional :=
  if (addYears start 3).toDays ≤ today.toDays then
    some (if moralityAptitudeZeal then .converted else .dismissed)
  else none

/-! ### Article 485: admission to promotion concursos -/

/-- Target of a promotion. -/
inductive PromotionTarget where
  | cat2Class2or1     -- 2.ª ou 1.ª classe da 2.ª categoria
  | cat1Class3        -- 3.ª classe da 1.ª categoria
  | cat1Class2or1     -- 2.ª ou 1.ª classe da 1.ª categoria
  deriving DecidableEq, Repr

/-- Profile of a would-be competitor. -/
structure PromotionApplicant where
  /-- official of the quadro geral externo or of the internal quadro of the DGAPC -/
  inQuadroGeralOrInternal : Bool
  /-- belongs to the class immediately below the target -/
  inImmediatelyLowerClass : Bool
  /-- is of the 1.ª classe da 2.ª categoria -/
  isCat2Class1 : Bool
  lawGraduate : Bool
  /-- years of bom e efectivo serviço in own class -/
  goodYearsInClass : Nat
  /-- years as presidente de câmara -/
  mayorYears : Nat
  mayorDismissedOrDissolved : Bool
  age : Nat

/-- Source: DL 31095/1940 [anexo2] art. 485 n.os 1.º a 3.º (vigor 1974-05-01). Admissibility to a promotion concurso by target class; `dispensed` is the § 1 waiver of the service time. -/
def art485Admissible (t : PromotionTarget) (a : PromotionApplicant) (dispensed : Bool := false) : Bool :=
  match t with
  | .cat2Class2or1 =>
      a.inQuadroGeralOrInternal && a.inImmediatelyLowerClass && (dispensed || decide (2 ≤ a.goodYearsInClass))
  | .cat1Class3 =>
      (a.isCat2Class1 && a.lawGraduate && (dispensed || decide (3 ≤ a.goodYearsInClass))) ||
      (a.lawGraduate && decide (3 ≤ a.mayorYears) && !a.mayorDismissedOrDissolved)
  | .cat1Class2or1 => a.inImmediatelyLowerClass

/-- Source: DL 31095/1940 [anexo2] art. 485 § 1.º (vigor 1974-05-01). When competitors are fewer than the vacancies existing and foreseen within a year, every official in the legal conditions under sixty is admitted as a compulsory competitor. -/
def art485Compulsory (t : PromotionTarget) (a : PromotionApplicant) (competitors vacanciesWithinYear : Nat) : Bool :=
  decide (competitors < vacanciesWithinYear) && art485Admissible t a && decide (a.age < 60)

/-- Source: DL 31095/1940 [anexo2] art. 485 § 2.º (vigor 1974-05-01). A compulsory competitor missing the tests without justified reason incurs thirty days of multa (days of fine), applied by the Minister without process; `0` otherwise. -/
def art485FineDays (compulsory missed justified : Bool) : Nat :=
  if compulsory && missed && !justified then 30 else 0

/-- A former mayor can reach the 3.ª classe da 1.ª categoria without ever being an official. -/
theorem mayor_route_without_office :
    art485Admissible .cat1Class3
      { inQuadroGeralOrInternal := false, inImmediatelyLowerClass := false, isCat2Class1 := false,
        lawGraduate := true, goodYearsInClass := 0, mayorYears := 3, mayorDismissedOrDissolved := false,
        age := 40 } = true := by decide

/-! ### Article 487: announcement of a vacancy -/

/-- Source: DL 31095/1940 [anexo2] art. 487 (vigor 1900-01-01). The director-general must announce the provimento concurso within eight days of the communication of the vacancy: timely iff announced by day 8. -/
def art487AnnouncementTimely (communicated announced : Date) : Bool :=
  decide (communicated.toDays ≤ announced.toDays ∧ announced.toDays ≤ communicated.toDays + 8)

/-- Source: DL 31095/1940 [anexo2] art. 487 § único (vigor 1900-01-01). The concurso stays open for eight days: an application on day `d` is in time iff within eight days after the announcement. -/
def art487ApplicationInTime (announced applied : Date) : Bool :=
  decide (announced.toDays ≤ applied.toDays ∧ applied.toDays ≤ announced.toDays + 8)

/-! ### Article 488: who may compete for provimento -/

/-- Profile for a provimento concurso. -/
structure ProvimentoApplicant where
  approvedInConcurso : Bool
  sameCategoryAndClass : Bool
  yearsInPost : Nat
  inactiveInQuadro : Bool
  rehabilitatedInReview : Bool
  hasSecondCycleOrEquiv : Bool
  /-- years of bom e efectivo serviço in quadro geral or quadros privativos -/
  goodYearsInQuadros : Nat
  higherCourse : Bool

/-- Source: DL 31095/1940 [anexo2] art. 488 a) a d) (vigor 1900-01-01). Normal admissibility: approved candidates, officials of the same category and class with more than two years in post, inactive officials of the quadro, officials rehabilitated in review. -/
def art488Normal (a : ProvimentoApplicant) : Bool :=
  a.approvedInConcurso || (a.sameCategoryAndClass && decide (2 < a.yearsInPost)) ||
  a.inactiveInQuadro || a.rehabilitatedInReview

/-- Source: DL 31095/1940 [anexo2] art. 488 § 5.º (vigor 1900-01-01). Bar on chefia posts: below the 2.º ciclo dos liceus, or with it but fewer than five years of good service, unless graduate of a higher course. -/
def art488ChefiaBarred (a : ProvimentoApplicant) : Bool :=
  !a.higherCourse && (!a.hasSecondCycleOrEquiv || decide (a.goodYearsInQuadros < 5))

/-- Rank of an admitted applicant: `0` normal, `1` admitted only through the § 1 waiver (provided only failing normal candidates). -/
abbrev Rank := Nat

/-- Source: DL 31095/1940 [anexo2] art. 488 § 1.º e § 5.º (vigor 1900-01-01). Admission to a provimento concurso: `some 0` in the normal conditions; in a repeated concurso after a deserted one, `some 1` for same-category-and-class officials without the minimum time (provided only if no normal candidate); `none` if not admissible (chefia bar included). -/
def art488Admission (chefia repeatedAfterDeserted : Bool) (a : ProvimentoApplicant) : Option Rank :=
  if chefia && art488ChefiaBarred a then none
  else if art488Normal a then some 0
  else if repeatedAfterDeserted && a.sameCategoryAndClass then some 1
  else none

/-! ### Article 488-A: free provimento by the Minister -/

/-- Posts that may be filled freely. -/
inductive FreePost where
  | cat2 | cat1Class2 | cat1Class3 | secretaryInsularCivilGovernment | cat1Class1
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 488.º-A (vigor 1900-01-01). The Minister may freely provide, when there are no candidates under art. 488 and urgency demands it, law graduates with final information at least Bom meeting art. 460, in posts of the 2.ª categoria, 2.ª and 3.ª classes of the 1.ª categoria, and secretary of insular civil governments. -/
def art488AFreeProvisionAllowed (p : FreePost) (noCandidates urgency lawGraduate infoAtLeastBom meets460 : Bool) : Bool :=
  decide (p ≠ .cat1Class1) && noCandidates && urgency && lawGraduate && infoAtLeastBom && meets460

/-- Source: DL 31095/1940 [anexo2] art. 488.º-A § 1.º e § 2.º (vigor 1900-01-01). End of the three-year provisional period of a free provimento: converted into definitive with aptitude and zeal; otherwise compulsorily placed in a post of the official's class. -/
def art488AEnd (start today : Date) (aptitudeZeal : Bool) : Option EndOfProvisional :=
  if (addYears start 3).toDays ≤ today.toDays then
    some (if aptitudeZeal then .converted else .compulsorilyPlacedInOwnClass)
  else none

/-- A failed free provimento never ends in dismissal, unlike a failed provisional entry under art. 480. -/
theorem art488A_never_dismisses (s t : Date) (b : Bool) : art488AEnd s t b ≠ some .dismissed := by
  unfold art488AEnd; split
  · cases b <;> simp
  · simp

theorem cat1Class1_not_free (a b c d e : Bool) : art488AFreeProvisionAllowed .cat1Class1 a b c d e = false := by
  simp [art488AFreeProvisionAllowed]

/-! ### Article 489 -/

/-- Source: DL 31095/1940 [anexo2] art. 489 § 1.º (vigor 1900-01-01). Chefe de secretaria of urban municipalities of 1st order and of the juntas distritais of Lisbon and Porto: only 1.ª classe 2.ª categoria officials or those habilitated with that concurso, and only failing candidates habilitated for the 1.ª categoria. -/
def art489ChefeEligible (habilitatedCat1 : Bool) (isCat2Class1OrHabilitated : Bool) (anyCat1Candidate : Bool) : Bool :=
  habilitatedCat1 || (isCat2Class1OrHabilitated && !anyCat1Candidate)

/-- Source: DL 31095/1940 [anexo2] art. 489 § 2.º (vigor 1900-01-01). Order between two candidates: higher classification first; with equal classification, military service is a preference. `true` iff `a` goes before `b`. -/
def art489Before (scoreA scoreB : Int) (militaryA militaryB : Bool) : Bool :=
  decide (scoreA > scoreB) || (decide (scoreA = scoreB) && militaryA && !militaryB)

/-- Source: DL 31095/1940 [anexo2] art. 489 § 3.º (vigor 1900-01-01). A nomination by a corpo administrativo is timely iff made by the second meeting after receipt of the process (meeting index 1 or 2), and communicated within forty-eight hours. -/
def art489NominationTimely (meetingIndexAfterReceipt hoursToCommunicate : Nat) : Bool :=
  decide (1 ≤ meetingIndexAfterReceipt ∧ meetingIndexAfterReceipt ≤ 2 ∧ hoursToCommunicate ≤ 48)

/-! ### Article 490: multiple nominations, refusal -/

/-- Source: DL 31095/1940 [anexo2] art. 490 § 1.º (vigor 1900-01-01). Two nominations are simultaneous iff the interval between them is not above ten days. -/
def simultaneous (n1 n2 : Date) : Bool :=
  decide (n2.toDays - n1.toDays ≤ 10 ∧ n1.toDays - n2.toDays ≤ 10)

/-- Status of a later nomination. -/
inductive LaterNomination where
  | mustOpt | nonExistent
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 490 § 1.º e § 2.º (vigor 1900-01-01). A nomination made on `later` for someone provided on `first` (≤ later): simultaneous (option required) within ten days, non-existent beyond ten days even before posse. -/
def laterNomination (first later : Date) : LaterNomination :=
  if later.toDays - first.toDays ≤ 10 then .mustOpt else .nonExistent

/-- Source: DL 31095/1940 [anexo2] art. 490 (vigor 1900-01-01). With simultaneous nominations, the option must be communicated within five days of the official publication, or all nominations become void: `true` iff the nominations stand. -/
def nominationsStand (published : Date) (optedOn : Option Date) : Bool :=
  match optedOn with
  | some o => decide (published.toDays ≤ o.toDays ∧ o.toDays ≤ published.toDays + 5)
  | none => false

/-- Source: DL 31095/1940 [anexo2] art. 490 § 3.º (vigor 1900-01-01). A candidate who refused a post he competed for and was provided in cannot apply to a new provimento concurso for three years from the refused nomination. -/
def barredAfterRefusal (refusedNomination applicationDay : Date) : Bool :=
  decide (applicationDay.toDays < (addYears refusedNomination 3).toDays)

/-- Source: DL 31095/1940 [anexo2] art. 490 § 3.º (vigor 1900-01-01). The habilitação lapses on refusal when the refused nomination was the first in the category or class. -/
def habilitacaoLapsesOnRefusal (firstNominationInClass : Bool) : Bool := firstNominationInClass

/-- §§ 1 and 2 leave no gap: every later nomination is either simultaneous or non-existent, and the two are exclusive. -/
theorem nomination_cases_partition (f l : Date) (h : f.toDays ≤ l.toDays) :
    (laterNomination f l = .mustOpt ↔ simultaneous f l = true) := by
  unfold laterNomination simultaneous
  by_cases h10 : l.toDays - f.toDays ≤ 10
  · simp [h10]; omega
  · simp [h10]

/-! ### Article 493: posse -/

/-- Kind of event that starts the posse period. -/
inductive PosseCase where
  | ordinary
  | continentIslands     -- move between continent and ilhas adjacentes
  | reinstatement        -- § 4: counted from notification/publication of the decision
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 493, § 1.º e § 4.º (vigor 1900-01-01). Base period (days) to present oneself and take posse: 30, 60 for moves between the continent and the adjacent islands, 30 from notification on reinstatement. -/
def possePeriodDays : PosseCase → Nat
  | .ordinary => 30
  | .continentIslands => 60
  | .reinstatement => 30

/-- Who may grant an extension. -/
inductive ExtensionGrantor where
  | appointingAuthority | government
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 493 § 2.º e § 3.º (vigor 1900-01-01). Who may grant an extension of `e` days: up to 30 days for a justified motive, or any length for illness; above 90 days only the Government. `none` when not allowed. -/
def extensionGrantor (e : Nat) (justified illness : Bool) : Option ExtensionGrantor :=
  if !(illness || (justified && decide (e ≤ 30))) then none
  else if 90 < e then some .government
  else some .appointingAuthority

/-- Source: DL 31095/1940 [anexo2] art. 493 (vigor 1900-01-01). Last day (day number) to take posse, given the publication/notification day and a granted extension. -/
def posseDeadline (c : PosseCase) (start : Date) (extension : Nat) : Nat :=
  start.toDays + possePeriodDays c + extension

/-- Without illness, the appointing authority alone can never grant beyond 30 days, so the Government's 90-day reserve only matters for illness. -/
theorem government_only_for_illness (e : Nat) (j : Bool) :
    extensionGrantor e j false ≠ some .government := by
  unfold extensionGrantor
  by_cases h : e ≤ 30 <;> cases j <;> simp [h] <;> omega

/-! ### Article 497: competence to give posse -/

/-- Whom posse is given to. -/
inductive Installee where
  | civilGovernor
  | mayorOrViceLisbonPortoAdministratorOrCivilGovStaff
  | bairroStaff
  | regedorOrCamaraStaff
  | juntaDistritalStaff
  deriving DecidableEq, Repr

/-- Who gives posse. -/
inductive PosseAuthority where
  | minister | civilGovernor | bairroAdministrator | camaraPresident | juntaPresident
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 497 n.os 1.º a 5.º e § único (vigor 1900-01-01). Authority competent for posse (or its delegate); an official away on service takes posse before the civil governor of the district where he is, the record being sent within 48 hours to the competent authority. -/
def posseAuthority (i : Installee) (awayOnService : Bool) : PosseAuthority :=
  if awayOnService && i ≠ .civilGovernor then .civilGovernor else
  match i with
  | .civilGovernor => .minister
  | .mayorOrViceLisbonPortoAdministratorOrCivilGovStaff => .civilGovernor
  | .bairroStaff => .bairroAdministrator
  | .regedorOrCamaraStaff => .camaraPresident
  | .juntaDistritalStaff => .juntaPresident

/-- Source: DL 31095/1940 [anexo2] art. 497 § único (vigor 1900-01-01). Deadline (hours) to send the auto de posse taken away from the post to the competent authority. -/
def posseRecordRemittanceHours : Nat := 48

/-! ### Article 504: working hours -/

/-- Source: DL 31095/1940 [anexo2] art. 504 e § 1.º (vigor 1900-01-01). Daily hours of service that may be demanded without special remuneration: six, plus up to one hour earlier and one hour later in urgent need or accumulation of work. -/
def maxUnpaidDailyHours (urgentOrAccumulation : Bool) : Nat :=
  if urgentOrAccumulation then 6 + 1 + 1 else 6

/-! ### Article 507: monthly absences -/

/-- Source: DL 31095/1940 [anexo2] art. 507 e § 2.º (vigor 1900-01-01). The `n`-th absence (1-based) in a month is justified under art. 507 iff `n ≤ 2`, it was notified the same day with a written motive, and the chief accepted the justification or, on appeal, the governor/administrator/president did (final). -/
def art507Justified (n : Nat) (notifiedSameDay : Bool) (chiefAccepts : Bool) (appealDecision : Option Bool) : Bool :=
  decide (1 ≤ n ∧ n ≤ 2) && notifiedSameDay &&
    (chiefAccepts || appealDecision == some true)

theorem third_absence_never_art507 (a b : Bool) (c : Option Bool) : art507Justified 3 a b c = false := by
  simp [art507Justified]

/-! ### Article 508: bereavement and maternity -/

/-- Relationship to the deceased. -/
inductive Kin where
  | spouse
  | straightLine (degree : Nat)   -- consanguinity or affinity
  | collateral (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 508 (vigor 1900-01-01). Up to three consecutive days for the death of the spouse, of relatives in the straight line (any degree) or in the 2nd or 3rd degree of the collateral line; `0` otherwise. -/
def bereavementDays : Kin → Nat
  | .spouse => 3
  | .straightLine d => if 1 ≤ d then 3 else 0
  | .collateral d => if d = 2 ∨ d = 3 then 3 else 0

/-- Source: DL 31095/1940 [anexo2] art. 508 § único (vigor 1900-01-01). Female officials may be absent up to fifteen days in the maternity period. -/
def maternityDays : Nat := 15

theorem collateral_fourth_degree_none : bereavementDays (.collateral 4) = 0 := by decide

/-! ### Article 510: illness -/

/-- Source: DL 31095/1940 [anexo2] art. 510 (vigor 1900-01-01). A medical certificate is required when the illness absence exceeds the two days of art. 507. -/
def certificateRequired (illnessDays : Nat) : Bool := decide (2 < illnessDays)

/-- Source: DL 31095/1940 [anexo2] art. 510 § 1.º (vigor 1900-01-01). Last day (day number) to send the certificate: three days counted from the third day of illness (non-extendable). -/
def certificateDeadline (illnessStart : Date) : Nat := illnessStart.toDays + 2 + 3

/-- Source: DL 31095/1940 [anexo2] art. 510 § 1.º (vigor 1900-01-01). Above two months of illness the official is sent to the delegado de saúde for leave purposes; months counted as 30 days. -/
def sentToHealthDelegate (illnessDays : Nat) : Bool := decide (60 < illnessDays)

/-- Source: DL 31095/1940 [anexo2] art. 510 § 6.º (vigor 1900-01-01). Illness of more than eight days must be verified (§ 3). -/
def verificationMandatory (illnessDays : Nat) : Bool := decide (8 < illnessDays)

/-- Source: DL 31095/1940 [anexo2] art. 510 § 4.º (vigor 1900-01-01). The absences are unjustified when, on verification, the official is not found where he said, or the result is negative. -/
def illnessAbsencesUnjustified (verified found confirmed : Bool) : Bool :=
  verified && (!found || !confirmed)

/-- Source: DL 31095/1940 [anexo2] art. 510 § 5.º (vigor 1900-01-01). On day `k` (1-based) of a confirmed, continuing illness: `true` iff the vencimento de exercício is still paid (first thirty days, or the tuberculosis regime applies). -/
def exerciseSalaryPaid (k : Nat) (tuberculosisRegime : Bool) : Bool :=
  tuberculosisRegime || decide (k ≤ 30)

/-! ### Article 514: licença graciosa -/

/-- Inputs for a request of licença graciosa. -/
structure GraciousRequest where
  serviceDays : Nat
  goodInformation : Bool
  noHarmToService : Bool
  /-- penalty above repreensão within the last year -/
  recentHeavyPenalty : Bool
  /-- consecutive previous years without licença graciosa -/
  yearsWithout : Nat
  outsideContinentOrIsland : Bool
  justifiedMotive : Bool

/-- Source: DL 31095/1940 [anexo2] art. 514 e § 4.º (vigor 1900-01-01). Eligibility: more than one year (365 days) of effective service, good information, no harm to the service, and no penalty above repreensão in the last year. -/
def graciousEligible (r : GraciousRequest) : Bool :=
  decide (365 < r.serviceDays) && r.goodInformation && r.noHarmToService && !r.recentHeavyPenalty

/-- Source: DL 31095/1940 [anexo2] art. 514 e § 6.º (vigor 1900-01-01). Maximum length before deductions: 30 days a year; 60 or 90 days after two or three consecutive years without, to be enjoyed outside the continent or the island district for justified motives. -/
def graciousCap (r : GraciousRequest) : Nat :=
  if r.outsideContinentOrIsland && r.justifiedMotive then
    if 3 ≤ r.yearsWithout then 90 else if r.yearsWithout = 2 then 60 else 30
  else 30

/-- Source: DL 31095/1940 [anexo2] art. 514 § 2.º (vigor 1900-01-01). Days deducted: previous civil year absences, except illness absences up to thirty days (the excess counts) and absences under art. 508 (never counted, so they are not an argument). -/
def graciousDeduction (otherAbsences illnessAbsences : Nat) : Nat :=
  otherAbsences + (illnessAbsences - 30)

/-- Source: DL 31095/1940 [anexo2] art. 514 (vigor 1900-01-01). Days of licença graciosa that may be granted: `0` if not eligible, otherwise the cap minus the deductions. -/
def graciousDays (r : GraciousRequest) (otherAbs illnessAbs : Nat) : Nat :=
  if graciousEligible r then graciousCap r - graciousDeduction otherAbs illnessAbs else 0

theorem gracious_le_90 (r : GraciousRequest) (a b : Nat) : graciousDays r a b ≤ 90 := by
  unfold graciousDays graciousCap
  split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Thirty days of illness cost nothing; the thirty-first does. -/
theorem illness_threshold : graciousDeduction 0 30 = 0 ∧ graciousDeduction 0 31 = 1 := by decide

/-! ### Article 515: sick leave -/

/-- Situation reached after `m` whole months of sick leave. -/
inductive SickStatus where
  | sickLeave | retiredOrUnpaid | unpaidLeave | unlimitedLeave
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 515 (vigor 1900-01-01). Maximum months of sick leave: two at first, extensible month by month (on the delegate's opinion) up to six. -/
def sickLeaveMaxMonths (extended : Bool) : Nat := if extended then 6 else 2

/-- Source: DL 31095/1940 [anexo2] art. 515 § 1.º (vigor 1900-01-01). Status in month `m` (0-based) of absence for illness, counting justified illness absences just before and after (§ 2): sick leave in months 0-5; then retirement (if entitled and chosen) or three months of unpaid leave; then licença ilimitada. -/
def sickStatus (m : Nat) (choosesRetirement entitled : Bool) : SickStatus :=
  if m < 6 then .sickLeave
  else if choosesRetirement && entitled then .retiredOrUnpaid
  else if m < 9 then .unpaidLeave
  else .unlimitedLeave

theorem sick_status_month_9 (b : Bool) : sickStatus 9 false b = .unlimitedLeave := by cases b <;> decide

end Law.Acts.DL_31095_1940.P023
