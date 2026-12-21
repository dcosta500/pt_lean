import Law.Common

/-!
# Portaria 207/2025 — Regulamento do Concurso Nacional de Acesso ao Ensino Superior 2025, batch 013

## Articles formalized ([anexo])
4 (general admission conditions), 7 (conditions per institution/programme pair), 9 (additional vacancies for
holders of a final classification), 10 (contingents: percentages, rounding, general contingent),
11 (Açores/Madeira contingents, priority of n.º 1 over n.º 2, list-order constraint for congénere courses),
13 (emigrants, family members, lusodescendants), 14 (military contingent), 15 (disability contingent),
17, 18 (regional preference for the Universities of the Açores / Madeira), 19 (polytechnic regional preference),
20 (polytechnic habilitational preference), 34 (alteration / annulment of the application),
35 (nota de candidatura), 36 (secondary classification S), 37 (ranking and tie-breaks), 40 (final result),
42 (complaints, enrolment period, supervening grade changes), 44 (vacancies for the 2.ª fase),
49 (vacancies for the 3.ª fase).

Triaged: 5, 8, 27, 31 (see `results/triage/Portaria_207_2025_013.jsonl`).

## Modelling choices and readings
* Grades: exam grades `P` are integers 0–200; `S` and the nota de candidatura are kept in tenths of a point on the
  0–200 scale (0–2000). Weights (`ps`, `ppᵢ`, `pr`) are in per-mille so that weights like 32,5 % are exact.
* Art. 4 a): the school year "2024-2025" is encoded by its starting calendar year (2024).
* Art. 10 n.º 4 a) "parte decimal maior ou igual a 5" is read as "≥ 0,5" (the digit 5 after the decimal point);
  otherwise the value is truncated. N.º 4 b) gives 1 when the value is below 0,5, which also yields 1 seat when
  the vagas are 0 (`quota_always_positive`). For e) and f) the rounding is applied first, then the floor of two seats.
  The Açores (Madeira) quota is 0 for courses of the Universidade dos Açores (da Madeira).
* Art. 10 note (not a finding): for any pair with fewer than 8 vagas, the six 1.ª-fase priority quotas add up to more
  than the vagas (`phase1_quotas_exceed_small_vagas`), and n.º 7 would give a negative general contingent if they were
  all occupied. The placement sequence of art. 38 (read in this session: contingents placed one after the other) and
  art. 39 n.º 4 a) (preferences with no vagas left are eliminated) handle this in practice, so it is recorded here.
* Art. 11 n.ºs 5 and 7 "quando não reúnam ... as condições a que se referem as alíneas b) e d)": main reading =
  failing either condition; the alternative (failing both) is encoded and `congenere_readings_differ` shows the gap.
* Art. 11 n.º 2 d) bars any prior enrolment in public higher education, n.º 1 c) only enrolment in a degree course;
  `n2_stricter_on_prior_enrolment` records the asymmetry (deliberate wording; a note).
* Art. 13: "três anos após o regresso" and the two-year periods are compared on `Date.key` (calendar anniversaries)
  or months; the age limit "não ... superior a 25 anos em 31 de dezembro de 2025" reduces to birth year ≥ 2000
  (`family_age_iff`).
* Art. 14: years of service counted in months; the post-cessation window is min(service, 72 months).
* Art. 17/18: "50 % do número de vagas" has no rounding rule (art. 10 n.º 4 covers only art. 10 n.º 3); floor and
  ceiling are both given and `regional_half_rounding_matters` shows they differ for odd vagas. Note, not a finding.
* Art. 19/20 caps are maxima ("até um máximo"), so floor is used; their sum never exceeds the vagas.
* Art. 34 n.º 2 / art. 42 n.º 8: "três dias seguidos" = 3 calendar days after publication. Art. 42 n.º 7 "sete
  dias" does not say how days are counted; modelled as calendar days.
* Art. 35: the article does not require the weights to sum to 100 %; with a 100 % sum the nota stays in 0–200
  (`nota_two_exams_le_200`). The weights themselves are fixed by the institutions (outside this batch).
* Art. 36 n.ºs 2, 3, 4, 6, 8 point to the rules of each course / CNAES; S is then an input.
* Art. 37 c) "Se aplicável, S ou Sa": for single-cycle courses b) and c) both use S, so c) never decides
  (`tie_c_redundant_single_cycle`). Full ties go to art. 39 n.º 5 (additional vacancies; other batch).
* Art. 44 n.º 1 can be negative when VS1 = 0 (`phase2_expr_can_be_negative`): read as 0 vagas; a note. N.º 2 tests
  an expression without VL and then fixes the number at one, so VL is discarded in that case
  (`phase2_override_discards_VL`); this is consistent with VL being known only after the 2.ª fase (n.º 6). Note.
* Art. 49: the 3.ª-fase pool has no floor of one (unlike art. 44 n.º 2); the offered number is a choice ≤ pool.
* Judgment / documentary facts (proof of capacity, committee decisions, DG decisions, certificates) are Bool inputs.

## Findings
* Art. 36 n.º 5 (missing parentheses): the formula is printed «(0,6 × Sa) + (0,4 × Sb) × 10» (DB
  text checked; the official PDF was not available here), without the parentheses around the sum.
  The defect is only one of writing: n.º 1 puts S on the «escala de 0 a 200», and only the whole sum
  times 10, (0,6·Sa + 0,4·Sb) × 10, gives that scale (`sTwoCyclesIntended`, `art36_intended_max`).
  `art36_readings_differ_iff` and `art36_literal_max` only illustrate the slip: with the 10 on the
  Sb term alone the result would differ for every Sa > 0, and Sa = Sb = 20 would give 92. S is not
  calculated that way.

## Left out
Publication duties on the DGES site, deadlines fixed by despacho (inputs), the CNAES deliberations, annex I
(expert committee rules), and the placement algorithm (art. 38–39, other batch).
-/

namespace Law.Acts.Portaria_207_2025.P013
open Law

/-! ## Art. 4 — general conditions -/

/-- Source: Portaria 207/2025 [anexo] art. 4 (vigor 1900-01-01). Applicant facts for the general admission test. -/
structure Art4Applicant where
  /-- Starting calendar year of the school year in which secondary was completed (`none` = not completed). -/
  secondaryCompletedSchoolYear : Option Nat
  provesCapacity : Bool
  internationalStudentStatute : Bool
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 4 a)-c) (vigor 1900-01-01). Cumulative conditions: secondary completed
up to 2024-2025 inclusive, proof of capacity, not under the international student statute (DL 36/2014). -/
def mayEnterContest (a : Art4Applicant) : Bool :=
  (match a.secondaryCompletedSchoolYear with
   | some y => decide (y ≤ 2024)
   | none => false) && a.provesCapacity && !a.internationalStudentStatute

theorem completion_2025_26_excluded (a : Art4Applicant) (h : a.secondaryCompletedSchoolYear = some 2025) :
    mayEnterContest a = false := by
  simp [mayEnterContest, h]

/-! ## Art. 7 — conditions for each institution/programme pair -/

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Requirements fixed for a pair. -/
structure PairRequirements where
  /-- Minimum grade (0–200) for each required entrance exam, in order. -/
  examMinima : List Nat
  prerequisitesFixed : Bool
  /-- Minimum nota de candidatura, tenths of 0–200. -/
  minNota : Nat
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 1 (vigor 1900-01-01). A candidate's exam result (grade 0–200). -/
structure ExamResult where
  taken : Bool
  grade : Nat
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 1 a) b) (vigor 1900-01-01). Every required exam taken with at
least its minimum. -/
def examsMeetMinima : List Nat → List ExamResult → Bool
  | [], _ => true
  | m :: ms, e :: es => e.taken && decide (m ≤ e.grade) && examsMeetMinima ms es
  | _ :: _, [] => false

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 1 a)-d) (vigor 1900-01-01). Cumulative conditions: exams taken,
exam minima, prerequisites when fixed, minimum nota de candidatura. -/
def mayApplyToPair (r : PairRequirements) (exams : List ExamResult) (prereqOk : Bool) (nota : Nat) : Bool :=
  examsMeetMinima r.examMinima exams && (!r.prerequisitesFixed || prereqOk) && decide (r.minNota ≤ nota)

theorem pair_monotone_in_nota (r : PairRequirements) (ex : List ExamResult) (p : Bool) (n n' : Nat)
    (hle : n ≤ n') (h : mayApplyToPair r ex p n = true) : mayApplyToPair r ex p n' = true := by
  simp only [mayApplyToPair, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, by omega⟩

/-! ## Art. 9 — additional vacancies -/

/-- Source: Portaria 207/2025 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Once all vagas are filled, one additional
vaga (reserved for holders of a secondary final classification) per placed holder without final classification. -/
def additionalVagasArt9 (vagas placed placedWithoutFinalClass : Nat) : Nat :=
  if vagas ≤ placed then placedWithoutFinalClass else 0

/-! ## Art. 10 — contingents -/

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 4 (vigor 1900-01-01). `pm`‰ of `vagas`: rounded up when the
decimal part is ≥ 0,5 (otherwise truncated), and 1 when the value is below 0,5. -/
def roundQuota (vagas pm : Nat) : Nat :=
  let q := vagas * pm
  if q < 500 then 1 else if 500 ≤ q % 1000 then q / 1000 + 1 else q / 1000

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The priority contingents. -/
inductive Contingent
  | azores | madeira | emigrants | military | disability | socialAction
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 1, n.º 3 a)-f), n.º 4 (vigor 1900-01-01). 1.ª-fase quota of a
priority contingent: 3,5 / 3,5 / 7 / 2,5 %, disability max(4 %, 2), social action max(2 %, 2); no Açores (Madeira)
quota for courses of the Universidade dos Açores (da Madeira). -/
def phase1Quota (vagas : Nat) (uAcoresCourse uMadeiraCourse : Bool) : Contingent → Nat
  | .azores => if uAcoresCourse then 0 else roundQuota vagas 35
  | .madeira => if uMadeiraCourse then 0 else roundQuota vagas 35
  | .emigrants => roundQuota vagas 70
  | .military => roundQuota vagas 25
  | .disability => max (roundQuota vagas 40) 2
  | .socialAction => max (roundQuota vagas 20) 2

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 2, n.º 3 c) e), n.º 4 (vigor 1900-01-01). 2.ª-fase quotas: only
emigrants (3,5 %) and disability (2 %, no two-seat floor). -/
def phase2Quota (vagasEdital : Nat) : Contingent → Nat
  | .emigrants => roundQuota vagasEdital 35
  | .disability => roundQuota vagasEdital 20
  | _ => 0

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Total 1.ª-fase priority quotas. -/
def phase1QuotaTotal (vagas : Nat) (uAc uMa : Bool) : Nat :=
  [Contingent.azores, .madeira, .emigrants, .military, .disability, .socialAction].foldl
    (fun s c => s + phase1Quota vagas uAc uMa c) 0

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 7 (vigor 1900-01-01). General contingent = vagas of the phase
minus the vagas occupied in the priority contingents (may be negative if quotas overflow; see header). -/
def generalContingent (vagasPhase occupiedPriority : Nat) : Int :=
  (vagasPhase : Int) - occupiedPriority

/-- Source: Portaria 207/2025 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Candidates not admitted to a priority
contingent compete in the general contingent (everyone is in the general pool). -/
def inGeneralPool (_admittedToPriority : Bool) : Bool := true

theorem quota_always_positive (v pm : Nat) : 1 ≤ roundQuota v pm := by
  unfold roundQuota
  simp only
  split
  · omega
  · split <;> omega

theorem phase1_quotas_exceed_small_vagas :
    ∀ v, v < 8 → phase1QuotaTotal v false false > v := by decide

theorem phase1_quotas_eight_seats : phase1QuotaTotal 8 false false = 8 := by decide

theorem disability_phase1_at_least_two (v : Nat) (a b : Bool) : 2 ≤ phase1Quota v a b .disability := by
  simp only [phase1Quota]; omega

/-! ## Art. 11 — Açores and Madeira contingents -/

/-- Source: Portaria 207/2025 [anexo] art. 11 n.ºs 1-2 (vigor 1900-01-01). Facts for the regional contingents. -/
structure RegionalApplicant where
  yearsResidentAtApplication : Nat
  completedSecondaryInRegionDuringPeriod : Bool
  everEnrolledPublicHEDegree : Bool
  /-- Any enrolment in public higher education (implied by the previous field in consistent data). -/
  everEnrolledPublicHE : Bool
  childOrWardOfPublicServant : Bool
  /-- Months since the residence moved out of the region because of the parent's posting (`none`: no move). -/
  monthsSinceMoveOut : Option Nat
  yearsResidentBeforeMove : Nat
  enrolledSecondaryInRegionBeforeMove : Bool
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 11 n.º 1 a)-c) (vigor 1900-01-01). ≥ 3 years' residence, secondary
completed in the region in that period, never enrolled in a public degree course. -/
def regionalEligibleN1 (a : RegionalApplicant) : Bool :=
  decide (3 ≤ a.yearsResidentAtApplication) && a.completedSecondaryInRegionDuringPeriod &&
    !a.everEnrolledPublicHEDegree

/-- Source: Portaria 207/2025 [anexo] art. 11 n.º 2 a)-d) (vigor 1900-01-01). Child/ward of a public servant,
moved out less than 2 years ago because of the posting, ≥ 3 years' prior residence with secondary enrolment there,
never enrolled in public higher education. -/
def regionalEligibleN2 (a : RegionalApplicant) : Bool :=
  a.childOrWardOfPublicServant &&
    (match a.monthsSinceMoveOut with
     | some m => decide (m < 24)
     | none => false) &&
    decide (3 ≤ a.yearsResidentBeforeMove) && a.enrolledSecondaryInRegionBeforeMove && !a.everEnrolledPublicHE

/-- Source: Portaria 207/2025 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Priority rank within the regional
contingent: 0 = n.º 1 (first), 1 = n.º 2; `none` = not eligible. -/
def regionalPriorityRank (a : RegionalApplicant) : Option Nat :=
  if regionalEligibleN1 a then some 0 else if regionalEligibleN2 a then some 1 else none

theorem n2_stricter_on_prior_enrolment (a : RegionalApplicant) (h : a.everEnrolledPublicHE = true) :
    regionalEligibleN2 a = false := by
  simp [regionalEligibleN2, h]

/-- Source: Portaria 207/2025 [anexo] art. 11 n.ºs 4-7 (vigor 1900-01-01). A regional-contingent option for a
congénere course elsewhere is allowed if the own-region university's congénere course is listed before it, or the
candidate fails art. 7 n.º 1 b) or d) for that course (main reading: failing either). -/
def congenereOptionAllowed (ownUniversityListedBefore meets7b meets7d : Bool) : Bool :=
  ownUniversityListedBefore || !(meets7b && meets7d)

/-- Source: Portaria 207/2025 [anexo] art. 11 n.ºs 5, 7 (vigor 1900-01-01). Alternative reading: the exception
needs failing both b) and d). -/
def congenereOptionAllowedBoth (ownUniversityListedBefore meets7b meets7d : Bool) : Bool :=
  ownUniversityListedBefore || (!meets7b && !meets7d)

theorem congenere_readings_differ :
    congenereOptionAllowed false true false = true ∧ congenereOptionAllowedBoth false true false = false := by
  decide

/-! ## Art. 13 — emigrants, family members, lusodescendants -/

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 b) d) (vigor 1900-01-01). Relationship to the emigrant. -/
inductive Relation
  | spouse
  | directLine (degree : Nat)
  | collateral (degree : Nat)
  | unmarriedPartnerOrCommonHousehold
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 b) d) (vigor 1900-01-01). Spouse, any degree of the direct line,
up to the 3rd collateral degree, or união de facto / economia comum. -/
def relationQualifies : Relation → Bool
  | .spouse => true
  | .directLine _ => true
  | .collateral d => decide (d ≤ 3)
  | .unmarriedPartnerOrCommonHousehold => true

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 a) (vigor 1900-01-01). Portuguese citizen, ≥ 2 years' permanent
residence abroad with paid activity. -/
def isEmigrant (citizen : Bool) (monthsAbroad : Nat) (paidActivity : Bool) : Bool :=
  citizen && decide (24 ≤ monthsAbroad) && paidActivity

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 b) (vigor 1900-01-01). Age at 31-12-2025 not above 25 (age on
31 December = 2025 − birth year). -/
def familyAgeOk (birth : Date) : Bool := decide (2025 - birth.y ≤ 25)

theorem family_age_iff (birth : Date) (h : birth.y ≤ 2025) : familyAgeOk birth = true ↔ 2000 ≤ birth.y := by
  simp [familyAgeOk]; omega

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 b) d) (vigor 1900-01-01). Family member of an emigrant: qualifying
relation, living with them abroad ≥ 2 years, age limit. -/
def isFamilyMember (r : Relation) (monthsLivingWithAbroad : Nat) (birth : Date) : Bool :=
  relationQualifies r && decide (24 ≤ monthsLivingWithAbroad) && familyAgeOk birth

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 1 c) (vigor 1900-01-01). Lusodescendant: ≥ 2 years abroad with an
ascendant (≤ 2nd degree, original Portuguese nationality not lost) also abroad, Portuguese under Lei 37/81 art. 1 n.º 1. -/
def isLusodescendant (monthsAbroad : Nat) (qualifyingAscendantAbroadSamePeriod nationalityArt1n1 : Bool) : Bool :=
  decide (24 ≤ monthsAbroad) && qualifyingAscendantAbroadSamePeriod && nationalityArt1n1

/-- Source: Portaria 207/2025 [anexo] art. 13 n.º 2 b) (vigor 1900-01-01). Application at most three years after the
return (calendar anniversary on `Date.key`); `none` = not yet returned. -/
def withinThreeYearsOfReturn (ret : Option Date) (application : Date) : Bool :=
  match ret with
  | none => true
  | some r => decide (application.key ≤ r.key + 30000)

/-- Source: Portaria 207/2025 [anexo] art. 13 n.ºs 2-4 (vigor 1900-01-01). Facts for the emigrant contingent. -/
structure EmigrantApplicant where
  status : Bool            -- emigrant / family member / lusodescendant (n.º 2 a)), or former such (n.º 3)
  returnDate : Option Date
  applicationDate : Date
  secondaryObtainedAbroad : Bool        -- n.º 2 c) i) or ii)
  monthsAbroadAtSecondaryCompletion : Nat  -- n.º 2 d)
  holdsHigherDegree : Bool              -- n.º 2 e)
  partOfSecondaryAbroad : Bool          -- n.º 3 a)
  wholePrecedingCycleAbroad : Bool      -- n.º 3 b)
  neighbouringCountrySubstitution : Bool -- n.º 4: conditions met in a bordering country, consular proof, DG approval
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 13 n.ºs 2, 3, 4 (vigor 1900-01-01). Eligibility under n.º 2 (secondary
abroad, ≥ 2 years abroad at completion) or n.º 3 (part of secondary + whole preceding cycle abroad); both need the
3-year return limit and no higher degree; n.º 4 lets the schooling conditions be met in a bordering country. -/
def emigrantEligible (a : EmigrantApplicant) : Bool :=
  let common := a.status && withinThreeYearsOfReturn a.returnDate a.applicationDate && !a.holdsHigherDegree
  let viaN2 := a.secondaryObtainedAbroad && decide (24 ≤ a.monthsAbroadAtSecondaryCompletion)
  let viaN3 := a.partOfSecondaryAbroad && a.wholePrecedingCycleAbroad
  common && (viaN2 || viaN3 || a.neighbouringCountrySubstitution)

theorem return_over_three_years_excluded (a : EmigrantApplicant) (r : Date) (hr : a.returnDate = some r)
    (h : r.key + 30000 < a.applicationDate.key) : emigrantEligible a = false := by
  have : withinThreeYearsOfReturn a.returnDate a.applicationDate = false := by
    simp [withinThreeYearsOfReturn, hr]; omega
  simp [emigrantEligible, this]

/-! ## Art. 14 — military contingent -/

/-- Source: Portaria 207/2025 [anexo] art. 14 a)-c) (vigor 1900-01-01). Service regimes. -/
inductive ServiceRegime | voluntary | contract | specialContract
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2025 [anexo] art. 14 a)-c) (vigor 1900-01-01). Minimum effective service: 1, 2, 4 years. -/
def minServiceMonths : ServiceRegime → Nat
  | .voluntary => 12
  | .contract => 24
  | .specialContract => 48

/-- Source: Portaria 207/2025 [anexo] art. 14 (vigor 1900-01-01). Service in one regime; `monthsSinceCessation =
none` means still serving. -/
structure ServiceRecord where
  regime : ServiceRegime
  monthsServed : Nat
  monthsSinceCessation : Option Nat
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 14 a)-c) i)-ii) (vigor 1900-01-01). Minimum service, and either still
serving or ceased no longer ago than the time served, capped at six years. -/
def serviceQualifies (r : ServiceRecord) : Bool :=
  decide (minServiceMonths r.regime ≤ r.monthsServed) &&
    (match r.monthsSinceCessation with
     | none => true
     | some m => decide (m ≤ min r.monthsServed 72))

/-- Source: Portaria 207/2025 [anexo] art. 14 (vigor 1900-01-01). Never enrolled in public higher education and one
qualifying service record. -/
def militaryEligible (everEnrolledPublicHE : Bool) (records : List ServiceRecord) : Bool :=
  !everEnrolledPublicHE && records.any serviceQualifies

theorem military_six_year_cap (r : ServiceRecord) (m : Nat) (h : r.monthsSinceCessation = some m) (hm : 72 < m) :
    serviceQualifies r = false := by
  simp [serviceQualifies, h]; omega

/-! ## Art. 15 — disability contingent -/

/-- Source: Portaria 207/2025 [anexo] art. 15 n.º 1 a) b) (vigor 1900-01-01). Multi-use certificate ≥ 60 % or a
favourable decision of the expert committee. -/
def disabilityEligible (certificatePct : Option Nat) (committeeFavourable : Bool) : Bool :=
  (match certificatePct with
   | some p => decide (60 ≤ p)
   | none => false) || committeeFavourable

/-- Source: Portaria 207/2025 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Committee review needed unless the
certificate shows ≥ 60 % (then automatic admission). -/
def needsCommitteeReview (certificatePct : Option Nat) : Bool :=
  match certificatePct with
  | some p => !decide (60 ≤ p)
  | none => true

theorem certificate_60_automatic (p : Nat) (h : 60 ≤ p) (c : Bool) :
    disabilityEligible (some p) c = true ∧ needsCommitteeReview (some p) = false := by
  simp [disabilityEligible, needsCommitteeReview, h]

/-! ## Art. 17-20 — regional and habilitational preferences -/

/-- Source: Portaria 207/2025 [anexo] art. 17 (vigor 1900-01-01). The option at index `i` is in the leading block
of `opts` (true = an option of the preferred kind), i.e. every earlier option is of that kind. -/
def inLeadingBlock (opts : List Bool) (i : Nat) : Bool :=
  i < opts.length && (opts.take (i + 1)).all id

/-- Source: Portaria 207/2025 [anexo] art. 17 (vigor 1900-01-01). Açores preference in the 1.ª fase: eligible for the
Açores contingent and the Universidade dos Açores course listed before any other option. -/
def azoresPreference (phase : Nat) (eligibleForContingent : Bool) (opts : List Bool) (i : Nat) : Bool :=
  phase == 1 && eligibleForContingent && inLeadingBlock opts i

/-- Source: Portaria 207/2025 [anexo] art. 18 (vigor 1900-01-01). Madeira preference, same rule for the Universidade
da Madeira. -/
def madeiraPreference (phase : Nat) (eligibleForContingent : Bool) (opts : List Bool) (i : Nat) : Bool :=
  phase == 1 && eligibleForContingent && inLeadingBlock opts i

/-- Source: Portaria 207/2025 [anexo] art. 17 (vigor 1900-01-01). 50 % of the vagas, rounded down (no rule given). -/
def regionalUniversitySeatsFloor (vagas : Nat) : Nat := vagas / 2

/-- Source: Portaria 207/2025 [anexo] art. 18 (vigor 1900-01-01). 50 % of the vagas, rounded up (alternative). -/
def regionalUniversitySeatsCeil (vagas : Nat) : Nat := (vagas + 1) / 2

theorem regional_half_rounding_matters (v : Nat) :
    regionalUniversitySeatsFloor v ≠ regionalUniversitySeatsCeil v ↔ v % 2 = 1 := by
  simp [regionalUniversitySeatsFloor, regionalUniversitySeatsCeil]; omega

/-- Source: Portaria 207/2025 [anexo] art. 19 n.ºs 1, 4 (vigor 1900-01-01). Maximum vagas under the polytechnic
regional preference: 50 %; the institution fixes a percentage not above it. -/
def maxRegionalPreferenceSeats (vagas : Nat) : Nat := vagas * 50 / 100

/-- Source: Portaria 207/2025 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Institution-fixed percentage within cap. -/
def regionalPctValid (pct : Nat) : Bool := decide (pct ≤ 50)

/-- Source: Portaria 207/2025 [anexo] art. 19 n.ºs 5-9 (vigor 1900-01-01). Facts for the polytechnic regional
preference. -/
structure PolyRegionalApplicant where
  declaredInForm : Bool                       -- n.º 5 a)
  opts : List Bool                            -- n.º 5 b): true = pair where preference is wanted
  completed11and12InArea : Bool               -- n.º 5 c)
  childOrWardOfPublicServant : Bool           -- n.º 6 a)
  monthsSinceMoveOut : Option Nat             -- n.º 6 b)
  resided2YearsBeforeMoveWithSecondary : Bool -- n.º 6 c)
  borderLocalityCertifiedReasons : Bool       -- n.º 7: closer school and easier transport, certified
  requestUploadedInTime : Bool                -- n.º 9
  dgApproved : Bool                           -- n.º 8
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 19 n.ºs 1, 5-9 (vigor 1900-01-01). 1.ª fase; declared; preference pairs
listed first and without interruption; 11.º-12.º in the area, or (n.º 6 or n.º 7) on a timely request granted by the
DG. -/
def polyRegionalPreference (phase : Nat) (a : PolyRegionalApplicant) (i : Nat) : Bool :=
  let n6 := a.childOrWardOfPublicServant &&
    (match a.monthsSinceMoveOut with
     | some m => decide (m < 24)
     | none => false) && a.resided2YearsBeforeMoveWithSecondary
  phase == 1 && a.declaredInForm && inLeadingBlock a.opts i &&
    (a.completed11and12InArea || ((n6 || a.borderLocalityCertifiedReasons) && a.requestUploadedInTime && a.dgApproved))

/-- Source: Portaria 207/2025 [anexo] art. 20 n.º 1 a)-j) (vigor 1900-01-01). Secondary-course families that may give
habilitational preference. -/
inductive VocationalCourse
  | artisticProfessionalVocational | technologicalDL74_2004 | professionalSchools | apprenticeshipDL102_84
  | apprenticeshipDL205_96 | technologicalArtisticDL286_89 | technicalProfessional | professionalizing12th
  | ownPlans | otherDL396_2007
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2025 [anexo] art. 20 n.ºs 1, 2 (vigor 1900-01-01). Maximum vagas under the habilitational
preference: 30 %. -/
def maxHabilitationalSeats (vagas : Nat) : Nat := vagas * 30 / 100

/-- Source: Portaria 207/2025 [anexo] art. 20 n.ºs 1-3 (vigor 1900-01-01). Preference in the 1.ª fase when the
course on the ficha ENES 2025 (the one used if several qualify) is accepted by the institution for the pair. -/
def habilitationalPreference (phase : Nat) (accepted : VocationalCourse → Bool)
    (enesCourse : Option VocationalCourse) : Bool :=
  phase == 1 && (match enesCourse with
                 | some c => accepted c
                 | none => false)

theorem preference_caps_fit (v : Nat) : maxRegionalPreferenceSeats v + maxHabilitationalSeats v ≤ v := by
  simp [maxRegionalPreferenceSeats, maxHabilitationalSeats]; omega

/-! ## Art. 34 — alteration and annulment -/

/-- Source: Portaria 207/2025 [anexo] art. 34 n.ºs 1, 4, 6 (vigor 1900-01-01). Free alteration and annulment until the
end of the application period. -/
def mayAlterOrAnnulInPeriod (deadline today : Date) : Bool := decide (today.key ≤ deadline.key)

/-- Source: Portaria 207/2025 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Only the last submitted application counts. -/
def effectiveApplication {α : Type} (submissions : List α) : Option α := submissions.getLast?

/-- Source: Portaria 207/2025 [anexo] art. 34 n.ºs 2, 6 (vigor 1900-01-01). After a review/complaint result known only
after the deadline, with a grade change: application or alteration up to three consecutive days after publication. -/
def mayApplyOrAlterAfterReview (deadline publication today : Date) (gradeChanged : Bool) : Bool :=
  decide (deadline.key < publication.key) && gradeChanged && decide (publication.key ≤ today.key) &&
    decide (today.toDays ≤ publication.toDays + 3)

/-- Source: Portaria 207/2025 [anexo] art. 34 n.ºs 4, 6 (vigor 1900-01-01). Annulment only within the period: the
n.º 2 window covers application and alteration, not annulment. -/
def mayAnnul (deadline today : Date) : Bool := mayAlterOrAnnulInPeriod deadline today

theorem no_annulment_after_deadline (deadline today : Date) (h : deadline.key < today.key) :
    mayAnnul deadline today = false := by
  simp [mayAnnul, mayAlterOrAnnulInPeriod]; omega

/-! ## Art. 35 — nota de candidatura -/

/-- Source: Portaria 207/2025 [anexo] art. 35 n.ºs 1, 3 (vigor 1900-01-01). Round half up to tenths an exact value
given in tenths × 1000 (no intermediate rounding). -/
def roundTenths (raw : Nat) : Nat := (raw + 500) / 1000

/-- Source: Portaria 207/2025 [anexo] art. 35 n.º 1 a) (vigor 1900-01-01). Two exams: S×ps + P1×pp1 + P2×pp2; S in
tenths (0–2000), P in 0–200, weights in ‰; result in tenths. -/
def notaTwoExams (S ps P1 pp1 P2 pp2 : Nat) : Nat :=
  roundTenths (S * ps + 10 * P1 * pp1 + 10 * P2 * pp2)

/-- Source: Portaria 207/2025 [anexo] art. 35 n.º 1 b) (vigor 1900-01-01). Three exams. -/
def notaThreeExams (S ps P1 pp1 P2 pp2 P3 pp3 : Nat) : Nat :=
  roundTenths (S * ps + 10 * P1 * pp1 + 10 * P2 * pp2 + 10 * P3 * pp3)

/-- Source: Portaria 207/2025 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Two exams plus a prerequisite grade R
(tenths of 0–200) with weight pr. -/
def notaWithPrerequisite (S ps P1 pp1 P2 pp2 R pr : Nat) : Nat :=
  roundTenths (S * ps + 10 * P1 * pp1 + 10 * P2 * pp2 + R * pr)

theorem nota_two_exams_le_200 (S ps P1 pp1 P2 pp2 : Nat) (hS : S ≤ 2000) (h1 : P1 ≤ 200) (h2 : P2 ≤ 200)
    (hw : ps + pp1 + pp2 = 1000) : notaTwoExams S ps P1 pp1 P2 pp2 ≤ 2000 := by
  unfold notaTwoExams roundTenths
  have a : S * ps ≤ 2000 * ps := Nat.mul_le_mul_right _ hS
  have b : 10 * P1 * pp1 ≤ 2000 * pp1 := Nat.mul_le_mul_right _ (by omega)
  have c : 10 * P2 * pp2 ≤ 2000 * pp2 := Nat.mul_le_mul_right _ (by omega)
  have : S * ps + 10 * P1 * pp1 + 10 * P2 * pp2 ≤ 2000 * 1000 := by
    rw [← hw, Nat.mul_add, Nat.mul_add]; omega
  omega

theorem nota_rounding_half_up : notaTwoExams 1000 500 100 250 101 250 = 1003 := by decide

/-! ## Art. 36 — secondary classification S -/

/-- Source: Portaria 207/2025 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Single three-year cycle: final grade
(hundredths of 0–20) truncated to tenths and converted to 0–200; result in tenths of 0–200. -/
def sSingleCycle (finalHundredths : Nat) : Nat := finalHundredths / 10 * 10

/-- Source: Portaria 207/2025 [anexo] art. 36 n.º 5 (vigor 1900-01-01). Two cycles, with the missing
parentheses: (0,6·Sa + 0,4·Sb) × 10; Sa, Sb in tenths of 0–20; result in hundredths of 0–200. -/
def sTwoCyclesIntended (Sa Sb : Nat) : Nat := 60 * Sa + 40 * Sb

/-- Source: Portaria 207/2025 [anexo] art. 36 n.º 5 (vigor 1900-01-01). The formula as printed, with
the slip: «(0,6 × Sa) + (0,4 × Sb) × 10» = 0,6·Sa + 4·Sb; same units. Only an illustration: S is not
calculated this way. -/
def sTwoCyclesLiteral (Sa Sb : Nat) : Nat := 6 * Sa + 40 * Sb

/-- Source: Portaria 207/2025 [anexo] art. 36 n.º 7 (vigor 1900-01-01). Emigrant-contingent candidates with the
Portuguese 12.º ano but without the 10.º/11.º: Sa = Sb. -/
def sEmigrant12thOnly (Sb : Nat) : Nat := sTwoCyclesIntended Sb Sb

theorem art36_readings_differ_iff (Sa Sb : Nat) :
    sTwoCyclesLiteral Sa Sb = sTwoCyclesIntended Sa Sb ↔ Sa = 0 := by
  simp [sTwoCyclesLiteral, sTwoCyclesIntended]; omega

theorem art36_intended_max : sTwoCyclesIntended 200 200 = 20000 := by decide

theorem art36_literal_max : sTwoCyclesLiteral 200 200 = 9200 := by decide

theorem s_emigrant_is_sb_times_ten (Sb : Nat) : sEmigrant12thOnly Sb = 100 * Sb := by
  simp [sEmigrant12thOnly, sTwoCyclesIntended]; omega

/-! ## Art. 37 — ranking -/

/-- Source: Portaria 207/2025 [anexo] art. 37 n.ºs 1-2 (vigor 1900-01-01). Ranking key: nota, then Σ Pᵢ×ppᵢ, then
S or Sb, then (if applicable) S or Sa. -/
structure RankKey where
  nota : Nat
  examPart : Nat
  tieB : Nat
  tieC : Nat
  deriving Repr, DecidableEq

/-- Source: Portaria 207/2025 [anexo] art. 37 n.ºs 1-2 (vigor 1900-01-01). `a` ranks strictly above `b`
(decreasing order, successive tie-breaks). -/
def ranksAbove (a b : RankKey) : Bool :=
  a.nota > b.nota || (a.nota == b.nota &&
    (a.examPart > b.examPart || (a.examPart == b.examPart &&
      (a.tieB > b.tieB || (a.tieB == b.tieB && a.tieC > b.tieC)))))

theorem tie_c_redundant_single_cycle (a b : RankKey) (ha : a.tieC = a.tieB) (hb : b.tieC = b.tieB) :
    ranksAbove a b = ranksAbove { a with tieC := 0 } { b with tieC := 0 } := by
  simp only [ranksAbove, ha, hb]
  by_cases h : a.tieB > b.tieB <;> simp [h]

/-! ## Art. 40 — final result -/

/-- Source: Portaria 207/2025 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Possible final results. -/
inductive FinalResult
  | placed (pair : Nat)
  | notPlaced
  | excluded
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Not placed and excluded must be reasoned. -/
def requiresReasons : FinalResult → Bool
  | .placed _ => false
  | .notPlaced => true
  | .excluded => true

/-- Source: Portaria 207/2025 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Result kept on the DGES site until this date. -/
def resultPublishedUntil : Date := ⟨2025, 12, 31⟩

/-! ## Art. 42 — complaints -/

/-- Source: Portaria 207/2025 [anexo] art. 42 n.º 5 (vigor 1900-01-01). Liminary rejection: unidentified,
unintelligible, or received (e-mail date) after the deadline. -/
def complaintLiminarilyRejected (identified intelligible : Bool) (received deadline : Date) : Bool :=
  !identified || !intelligible || decide (deadline.key < received.key)

/-- Source: Portaria 207/2025 [anexo] art. 42 n.º 7 (vigor 1900-01-01). Last day to enrol after notification of the
complaint decision: seven days counted from receipt (calendar days). -/
def complaintEnrolmentDeadline (notificationReceived : Date) : Date := notificationReceived.addDays 7

/-- Source: Portaria 207/2025 [anexo] art. 42 n.º 8 (vigor 1900-01-01). Supervening grade change known too late:
alteration (or first application) within three consecutive days after publication. -/
def superveningWindowOpen (publication today : Date) (gradeChanged knownTooLate : Bool) : Bool :=
  gradeChanged && knownTooLate && decide (publication.key ≤ today.key) &&
    decide (today.toDays ≤ publication.toDays + 3)

/-! ## Art. 44 — vacancies for the 2.ª fase -/

/-- Source: Portaria 207/2025 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Inputs of the 2.ª-fase formula. -/
structure Phase2Inputs where
  VS1 : Nat
  VSM : Nat
  VL : Nat
  VL2 : Nat
  VE : Nat
  VR : Nat
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 44 n.º 1 (vigor 1900-01-01). VS1 + VSM + VL + VL2 − VE − VR. -/
def phase2Expr (i : Phase2Inputs) : Int :=
  (i.VS1 : Int) + i.VSM + i.VL + i.VL2 - i.VE - i.VR

/-- Source: Portaria 207/2025 [anexo] art. 44 n.ºs 1-2 (vigor 1900-01-01). If VS1 > 0 and VS1 + VSM + VL2 − VE − VR
≤ 0, one vaga; otherwise the n.º 1 expression. -/
def phase2Vagas (i : Phase2Inputs) : Int :=
  if 0 < i.VS1 ∧ (i.VS1 : Int) + i.VSM + i.VL2 - i.VE - i.VR ≤ 0 then 1 else phase2Expr i

theorem phase2_at_least_one_when_leftovers (i : Phase2Inputs) (h : 0 < i.VS1) : 1 ≤ phase2Vagas i := by
  unfold phase2Vagas phase2Expr
  split <;> omega

theorem phase2_expr_can_be_negative :
    phase2Vagas ⟨0, 0, 0, 0, 1, 0⟩ = -1 := by decide

theorem phase2_override_discards_VL :
    phase2Expr ⟨1, 0, 5, 0, 1, 0⟩ = 5 ∧ phase2Vagas ⟨1, 0, 5, 0, 1, 0⟩ = 1 := by decide

/-! ## Art. 49 — vacancies for the 3.ª fase -/

/-- Source: Portaria 207/2025 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Discretionary pool: 2.ª-fase leftovers plus
unrealised enrolments (excluding art. 9 n.º 2 extra vagas), minus art. 39 n.º 5 extra vagas created in the 2.ª fase. -/
def phase3Pool (leftover2 unrealised2 extra39n5 : Nat) : Int :=
  (leftover2 : Int) + unrealised2 - extra39n5

/-- Source: Portaria 207/2025 [anexo] art. 49 n.ºs 1-2 (vigor 1900-01-01). Offered vagas: a chosen part of the pool
("no todo ou em parte") plus, mandatorily, the vagas freed by 3.ª-fase relocation. -/
def phase3Vagas (leftover2 unrealised2 extra39n5 chosen freedByRelocation : Nat) : Option Nat :=
  if (chosen : Int) ≤ max 0 (phase3Pool leftover2 unrealised2 extra39n5) then some (chosen + freedByRelocation)
  else none

theorem phase3_no_floor_of_one : phase3Vagas 1 0 1 1 0 = none ∧ phase3Vagas 1 0 1 0 0 = some 0 := by decide

end Law.Acts.Portaria_207_2025.P013
