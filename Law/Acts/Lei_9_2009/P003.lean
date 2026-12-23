import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# Lei 9/2009 (recognition of professional qualifications): midwives, pharmacists, architects, common training,
# procedure, competent authorities, alert mechanism, single point of contact

## Articles formalized
40.º (acquired rights of midwives, n.ºs 1 to 5), 41.º (pharmacist training), 42.º (pharmacist activities and the proof
of complementary experience), 43.º (architect training), 44.º (exceptions on architect training), 46.º (acquired
rights of architects), 46.º-A (common training framework), 46.º-B (common training tests), 47.º (procedure: documents,
time limits, appeal, verification through IMI), 51.º n.ºs 5 to 8 (competent authorities: evidence, time limit), 52.º
(coordinating entity: time limits for support, biennial report), 52.º-A (alert mechanism), 52.º-B (single point of
contact), 52.º-D n.º 4 (assistance centres: report to the Commission).
Nothing is triaged: every article of the batch contains at least one decidable rule or time limit. The parts of 51.º,
52.º, 52.º-B and 52.º-D that only distribute tasks between authorities are not encoded.

## Modelling choices and readings
* The annexes (ii, iii) are not in the DB text of these articles. Membership of a title in an annex, the "data de
  referência" of annex ii point 5.2, and the "ano académico de referência" of annex iii are inputs (`Bool`, `Date`, `Nat`).
* "Pelo menos dois anos consecutivos no decurso dos cinco que precederam a emissão do certificado"
  (art. 40.º n.º 1; the same with other numbers in arts. 40.º n.º 5 and 46.º n.º 5) is
  `Practice.consecutiveWithin`, on the dates of one uninterrupted period of practice and of the
  certificate. It repeats the definition of `Lei_9_2009/P002`, because a module of `Law/Acts/` does
  not import another. Years are counted by date, not in calendar years nor in blocks before the
  certificate.
* Periods in months run by calendar date (`addMonths`, Código Civil 279.º c)), and two weeks are 14
  days in a row (`Date.addDays`). A period "ends" on its last day, so an act done on that day is on
  time; an act dated before the event that starts the period is refused, except in arts. 51.º n.º 5
  and 52.º-B n.º 3, which give a period without saying from when it runs (`proofIssuedOnTime`,
  `changeReportedOnTime` check only the end). The transfer of a term that ends on a Sunday or
  holiday is not modelled.
* Periods in days (52.º-A n.ºs 1 and 6, 52.º-B n.º 3): the act does not say how the days are
  counted. They are counted on a calendar `c` (`addC`), so both readings are there. With every day
  counted (`fun _ => true`) they are calendar days: the duties are between authorities and are not
  steps of a procedure that leads to a decision (CPA art. 1.º n.º 1). With the working days they
  follow CPA art. 87.º c), «O prazo fixado suspende-se nos sábados, domingos e feriados». The first
  reading is the stricter (`calendar_days_stricter`).
* Judgments the statute leaves to authorities ("dúvida justificada", "efeito negativo na organização dos sistemas",
  "diferenças substanciais", "graves riscos") are Boolean inputs.
* 40.º n.º 3: "tenha iniciado a formação antes de 18 de janeiro de 2016 e o requisito de admissão ... ou tenha concluído ...
  antes de iniciar uma formação ... via ii": the date requirement is read as applying to both routes.
* 40.º n.º 2: the title from the former GDR is recognised under the conditions of n.º 1 (which includes the date of
  reference), with the extra fact that training began before 3 October 1990.
* 41.º n.º 2 and 43.º n.º 3: the expression of years as ECTS credits is not modelled (the DB text gives no credits per year).
* 43.º n.º 1 b) requires "estágio profissional de dois anos, nos termos do n.º 4"; n.º 4 c) says the traineeship lasts "pelo
  menos um ano". Both readings are defined (`architectRouteB 24`, `architectRouteB 12`).
* 46.º n.º 4: the reference date depends on the Member State group; `StateGroup` has one constructor per line a) to f).
  The group "Os outros Estados membros" (line d) is the residual one.
* 47.º n.º 4: the text does not say what starts the three months. `decisionDeadline` takes the start
  as input; the call site chooses the date of the application (n.º 1) or of the complete file (n.º 3
  suggests documents may still be missing). The period is only «prorrogável», and only in the cases
  of "secções i e ii": whether the case is one of those and whether the period was in fact extended
  are separate Booleans. The extra month is counted from the end of the three, as the extensions in
  `Lei_9_2009/P001`. Four months counted at once may end a day or more later, never earlier
  (`extended_deadline_le_four_months`).
* 52.º-A: the three days run from the date the decision is adopted (n.º 1) or from its approval of
  revocation (n.º 6). For n.º 3 (false qualifications) the text gives no time limit; the same three
  days are not assumed. N.º 3 is about recognition «para o acesso e exercício de uma profissão
  regulamentada em território nacional», of any category.

## Findings
* `architect_traineeship_readings_differ`, `architect_traineeship_gap`: depends on the reading. 43.º
  n.º 1 b) asks for «um estágio profissional de dois anos, nos termos do n.º 4», and n.º 4 c) says
  that the same traineeship must «Ter a duração de pelo menos um ano».
  - «dois anos» is the length required (24 months) and n.º 4 c) sets another for the same
    traineeship: one of 12 to 23 months meets one text and not the other;
  - the two rules fit together: one year is the only floor, or the two years are the rule and the
    year of n.º 4 c) is the minimum for the part done under n.º 4. No defect.
* `common_framework_readings_differ`, `common_framework_proposals_differ`: 46.º-A n.º 4 makes the
  exceptions (no institutions, negative effect, substantial differences with grave risk) a limit on
  "o número anterior", which is n.º 3 (who may propose frameworks to the Commission). Depends on the
  reading. If the reference is a slip for n.º 2, the circumstances limit the authority's duty to
  give the same effect to titles, which is what they are about ("no território nacional"):
  `sameEffectOwedIntended`, `mayProposeCommonFramework`. If it is kept as written, they limit the
  proposals of n.º 3 and not that duty, and the reference is not wrong: `sameEffectOwedLiteral`,
  `mayProposeCommonFrameworkLiteral`. Nothing in the article corrects the reference. N.º 6 b)
  repeats the offset: «As situações abrangidas pelo número anterior, devidamente justificadas»
  points to n.º 5 (specialisations), while the situations to be justified look like the
  circumstances of n.º 4. It is not formalized.

## Notes (not findings)
* 46.º-B n.º 3 («condições previstas no número anterior», where the conditions are in n.º 1) and
  46.º-B n.º 4 a) («quadro de formação comum», in an article on tests) look like copy slips. They
  are not findings because each reference has only one possible target: n.º 2 states
  circumstances, not conditions, and the conditions are in n.º 1 («desde que o teste de formação
  comum cumpra as seguintes condições»); the only common instrument of 46.º-B is the test. They
  have no theorem; the rules are encoded as the evident reading.

## Left out
Lists of national legal acts in 40.º n.º 4 (Poland), the contents of annexes, ECTS, the substance of the knowledge
and competences lists beyond "acquired or not", the organisational duties of 51.º n.ºs 1 to 4, 52.º n.ºs 1 a) to c) and 6,
52.º-B n.ºs 4 and 6 (except the named portal), 52.º-D n.ºs 1 to 3.
-/

namespace Law.Acts.Lei_9_2009.P003

open Law
open Law.Civil.GeralObrigacoes
  (addMonths addMonths_strict addMonths_chain_le addMonths_zero valid_addMonths)
open Law.Prazos (addC addC_ge)

/-! ## Helpers -/

/-- One uninterrupted period of effective and lawful practice, with its certificate. -/
structure Practice where
  start : Date
  /-- the day after the last day of practice, so that a practice from 2010-01-01 to 2012-12-31 has
  three years; the date of issue of the certificate if the practice still goes on -/
  stop : Date
  /-- date of issue of the certificate -/
  issued : Date

/-- «pelo menos, `years` anos consecutivos no decurso dos `window`» before the certificate. The last
`years` years of the period fall inside the window iff the practice stopped at most
`window - years` years before the certificate. A longer period also counts. -/
def Practice.consecutiveWithin (p : Practice) (years window : Nat) : Bool :=
  decide (addMonths p.start (12 * years) ≤ p.stop) && decide (p.stop ≤ p.issued) &&
    decide (p.issued ≤ addMonths p.stop (12 * (window - years)))

/-- The years need not start on an anniversary of the certificate: three years in a row that ended
18 months before it are inside the last five, and so are two. Three that ended 30 months before it
are not. -/
theorem consecutive_years_by_date :
    Practice.consecutiveWithin ⟨⟨2019, 7, 1⟩, ⟨2022, 7, 1⟩, ⟨2024, 1, 1⟩⟩ 3 5 = true ∧
    Practice.consecutiveWithin ⟨⟨2020, 7, 1⟩, ⟨2022, 7, 1⟩, ⟨2024, 1, 1⟩⟩ 2 5 = true ∧
    Practice.consecutiveWithin ⟨⟨2018, 7, 1⟩, ⟨2021, 7, 1⟩, ⟨2024, 1, 1⟩⟩ 3 5 = false := by decide

/-- `done` is not before `start`, and a period of `k` months counted from `start` has not ended on
`done` (the last day still counts). -/
def withinMonths (start done : Date) (k : Nat) : Bool :=
  decide (start ≤ done) && decide (done ≤ addMonths start k)

/-- Same, for a period of two weeks (14 days in a row). -/
def withinTwoWeeks (start done : Date) : Bool :=
  decide (start ≤ done) && decide (done ≤ start.addDays 14)

/-- Same, for a period of `k` days, counting only the days of the calendar `c`: every day, or the
working days of CPA art. 87.º c). -/
def withinDays (c : Nat → Bool) (start done : Date) (k : Nat) : Bool :=
  decide (start.toDays ≤ done.toDays) && decide (done.toDays ≤ addC c start.toDays k)

/-- An act on time in calendar days is on time on any other calendar, working days included. -/
theorem calendar_days_stricter (c : Nat → Bool) (start done : Date) (k : Nat)
    (h : withinDays (fun _ => true) start done k = true) : withinDays c start done k = true := by
  simp only [withinDays, Law.Prazos.addC_all, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, Nat.le_trans h.2 (addC_ge c _ k)⟩

/-- "Pelo menos um terço" of `n` Member States: `k` of them. -/
def atLeastOneThird (k n : Nat) : Bool := decide (n ≤ 3 * k)

theorem atLeastOneThird_iff (k n : Nat) : atLeastOneThird k n = true ↔ (n + 2) / 3 ≤ k := by
  unfold atLeastOneThird; simp only [decide_eq_true_eq]; omega

/-- With 27 Member States the threshold is exactly 9: 8 are not a third. -/
example : atLeastOneThird 9 27 = true ∧ atLeastOneThird 8 27 = false := by decide

/-! ## Art. 40.º — acquired rights of midwives -/

/-- A midwife's training title in the situations of art. 40.º n.ºs 1 and 2. -/
structure MidwifeTitle where
  issuedBeforeReferenceDate : Bool          -- before the reference date of annex ii point 5.2
  meetsMinimumTraining : Bool               -- satisfies the minimum training of artigo 37.º
  situationRequiringPractice : Bool         -- one of the situations of artigo 38.º whose n.º 2 requires a certificate
  hasCertificate : Bool                     -- accompanied by the certificate of practice
  practice : Practice                       -- lawful, effective practice shown by the certificate

/-- Source: Lei 9/2009 [decreto] art. 40 n.º 1 (vigor 2017-06-01). The title is recognised if issued before the reference
date, meeting the minimum training, in a situation that requires practice, with a certificate of two consecutive years of
practice in the five years before issue. -/
def midwifeRecognisedN1 (t : MidwifeTitle) : Bool :=
  t.issuedBeforeReferenceDate && t.meetsMinimumTraining && t.situationRequiringPractice && t.hasCertificate &&
    t.practice.consecutiveWithin 2 5

/-- Source: Lei 9/2009 [decreto] art. 40 n.º 2 (vigor 2017-06-01). The rule of n.º 1 applies to a title obtained in the
territory of the former German Democratic Republic that attests training begun before 3 October 1990. -/
def midwifeRecognisedN2 (t : MidwifeTitle) (formerGDR : Bool) (trainingStart : Date) : Bool :=
  formerGDR && decide (trainingStart < (⟨1990, 10, 3⟩ : Date)) && midwifeRecognisedN1 t

/-- Route of the midwife's training (artigo 37.º n.º 1 a) is route i, b) is route ii). -/
inductive MidwifeRoute | viaI | viaII
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 40 n.º 3 (vigor 2017-06-01). Automatic recognition when training began before
2016-01-18 and, on route i, the admission requirement was ten years of general schooling or equivalent level, or, on route ii,
the applicant had completed general-care nurse training (annex ii point 2.2) before the midwifery training. -/
def midwifeAutomaticN3 (trainingStart : Date) (route : MidwifeRoute) (schoolingYears : Nat) (equivalentLevel : Bool)
    (nurseTitleBeforeStart : Bool) : Bool :=
  decide (trainingStart < (⟨2016, 1, 18⟩ : Date)) &&
    match route with
    | .viaI => decide (10 ≤ schoolingYears) || equivalentLevel
    | .viaII => nurseTitleBeforeStart

/-- Source: Lei 9/2009 [decreto] art. 40 n.º 4 (vigor 2017-06-01). Polish titles of those who completed training before
2004-05-01 and do not meet the minimum training are recognised if evidenced by a bachelor's degree from one of the two
special upgrading programmes listed. -/
def midwifePolishN4 (completion : Date) (meetsMinimumTraining : Bool) (bachelorFromSpecialProgramme : Bool) : Bool :=
  decide (completion < (⟨2004, 5, 1⟩ : Date)) && !meetsMinimumTraining && bachelorFromSpecialProgramme

/-- Source: Lei 9/2009 [decreto] art. 40 n.º 5 (vigor 2017-06-01). Romanian nurse-midwife titles
issued before 2007-01-01 that do not meet the minimum training, with a certificate of five
consecutive years of practice «na Roménia» (`inRomania`) in the seven before issue. -/
def midwifeRomanianN5 (issued : Date) (meetsMinimumTraining hasCertificate inRomania : Bool)
    (practice : Practice) : Bool :=
  decide (issued < (⟨2007, 1, 1⟩ : Date)) && !meetsMinimumTraining && hasCertificate && inRomania &&
    practice.consecutiveWithin 5 7

/-- Five consecutive years out of seven include two consecutive years in the last five: whoever
meets the practice requirement of n.º 5 also meets the one of n.º 1. -/
theorem romanian_practice_implies_general (p : Practice) (h : p.consecutiveWithin 5 7 = true) :
    p.consecutiveWithin 2 5 = true := by
  simp only [Practice.consecutiveWithin, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  have hs : (addMonths p.start 24).key < (addMonths p.start 60).key :=
    addMonths_strict p.start (by decide)
  have he : (addMonths p.stop 24).key < (addMonths p.stop 36).key :=
    addMonths_strict p.stop (by decide)
  have h1' : (addMonths p.start 60).key ≤ p.stop.key := h1
  have h3' : p.issued.key ≤ (addMonths p.stop 24).key := h3
  refine ⟨⟨?_, h2⟩, ?_⟩
  · show (addMonths p.start 24).key ≤ p.stop.key
    omega
  · show p.issued.key ≤ (addMonths p.stop 36).key
    omega

/-! ## Art. 41.º — pharmacist training -/

/-- The knowledge and skills of art. 41.º n.º 5. -/
inductive PharmacistCompetence
  | medicinesAndSubstances | pharmaceuticalTechnologyAndTesting | metabolismEffectsAndToxics
  | evaluateScientificData | legalRequirements
  deriving DecidableEq, Repr

def PharmacistCompetence.all : List PharmacistCompetence :=
  [.medicinesAndSubstances, .pharmaceuticalTechnologyAndTesting, .metabolismEffectsAndToxics,
   .evaluateScientificData, .legalRequirements]

theorem PharmacistCompetence.all_complete (c : PharmacistCompetence) : c ∈ PharmacistCompetence.all := by
  cases c <;> simp [PharmacistCompetence.all]

structure PharmacistTraining where
  accessDiploma : Bool              -- diploma giving access to university or equivalent higher-institute studies
  totalYears : Nat
  universityFullTimeYears : Nat     -- full-time theory and practice at a university, equivalent institute or under a university
  internshipDays : Nat
  internshipInPharmacyOrHospital : Bool   -- open pharmacy, or hospital under its pharmaceutical service
  includesAnnexProgramme : Bool     -- at least the programme of annex ii point 6.1
  acquired : PharmacistCompetence → Bool

/-- Source: Lei 9/2009 [decreto] art. 41 n.º 1 (vigor 2021-06-01). Admission requires a diploma or certificate giving
access to the studies at a university or equivalent higher institute. -/
def pharmacistAdmission (t : PharmacistTraining) : Bool := t.accessDiploma

/-- Source: Lei 9/2009 [decreto] art. 41 n.º 2 (vigor 2021-06-01). At least five years in all, of which at least four of
full-time teaching, and 180 days of internship in an open pharmacy or hospital. -/
def pharmacistDuration (t : PharmacistTraining) : Bool :=
  decide (5 ≤ t.totalYears) && decide (4 ≤ t.universityFullTimeYears) && decide (180 ≤ t.internshipDays) &&
    t.internshipInPharmacyOrHospital

/-- Source: Lei 9/2009 [decreto] art. 41 n.º 4 (vigor 2021-06-01). The training includes at least the programme of
annex ii point 6.1. -/
def pharmacistProgramme (t : PharmacistTraining) : Bool := t.includesAnnexProgramme

/-- Source: Lei 9/2009 [decreto] art. 41 n.º 5 (vigor 2021-06-01). The applicant acquired all five areas of knowledge and
skill, at the adequate level (the level is an input). -/
def pharmacistCompetences (t : PharmacistTraining) : Bool := PharmacistCompetence.all.all t.acquired

/-- The four paragraphs together. -/
def pharmacistConforms (t : PharmacistTraining) : Bool :=
  pharmacistAdmission t && pharmacistDuration t && pharmacistProgramme t && pharmacistCompetences t

/-- Every competence is needed: failing any one defeats conformity. -/
theorem pharmacist_needs_every_competence (t : PharmacistTraining) (c : PharmacistCompetence)
    (h : t.acquired c = false) : pharmacistConforms t = false := by
  have : pharmacistCompetences t = false := by
    unfold pharmacistCompetences
    rw [Bool.eq_false_iff]
    intro hall
    have := List.all_eq_true.mp hall c (PharmacistCompetence.all_complete c)
    rw [h] at this; exact Bool.noConfusion this
  simp [pharmacistConforms, this]

/-! ## Art. 42.º — pharmacist activities -/

inductive PharmacistActivity
  | dosageFormPreparation | manufactureAndControl | laboratoryControl | wholesale | openPharmacy | hospital
  | information | adverseReactionReports | patientSupport | publicHealthCampaigns
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 42 n.º 1 (vigor 2017-06-01). The pharmacist's activities can be carried out only
by the holder of a title of annex ii point 6.2. -/
def mayCarryOutPharmacistActivity (holdsTitle62 : Bool) : Bool := holdsTitle62

/-- Source: Lei 9/2009 [decreto] art. 42 n.º 2 (vigor 2017-06-01). The holder of a pharmacist title meeting the conditions of
the previous article is entitled to access and exercise every one of the ten activities a) to j), subject, where applicable,
to complementary professional experience (`needsExperience`, `hasExperience`: per activity). -/
def pharmacistEntitled (conforms : Bool) (holdsTitle62 : Bool) (needsExperience hasExperience : PharmacistActivity → Bool)
    (a : PharmacistActivity) : Bool :=
  conforms && holdsTitle62 && (!needsExperience a || hasExperience a)

/-- Source: Lei 9/2009 [decreto] art. 42 n.º 3 (vigor 2017-06-01). The competent authority accepts as sufficient proof of
the complementary experience the home authority's certificate that the applicant exercised the activities for an equivalent period;
n.º 4 excludes the two years of experience Luxembourg requires for the State licence of an open pharmacy. -/
def experienceProofAccepted (certificateFromHomeAuthority : Bool) (attestedMonths requiredMonths : Nat)
    (luxembourgOpenPharmacyLicence : Bool) : Bool :=
  certificateFromHomeAuthority && decide (requiredMonths ≤ attestedMonths) && !luxembourgOpenPharmacyLicence

/-- Source: Lei 9/2009 [decreto] art. 42 n.º 5 (vigor 2017-06-01). A Member State that had opened, on 16 September 1985, a
competitive examination among the professionals of n.º 2 for new pharmacies may keep it and submit to it the holders of a
title of annex ii point 6.2 or those who benefit from artigo 19.º. -/
def mayBeSubmittedToContest (stateOpenedContestOn1985_09_16 : Bool) (holdsTitle62 benefitsArt19 : Bool) : Bool :=
  stateOpenedContestOn1985_09_16 && (holdsTitle62 || benefitsArt19)

/-- The Luxembourg exception takes precedence: no certificate, however long, proves the experience for that licence. -/
theorem luxembourg_never_accepted (c : Bool) (a r : Nat) :
    experienceProofAccepted c a r true = false := by
  simp [experienceProofAccepted]

/-! ## Art. 43.º — architect training -/

/-- The knowledge, skills and competences of art. 43.º n.º 2 a) to l) (there is no k). -/
inductive ArchitectCompetence
  | design | historyAndTheory | fineArts | planning | peopleBuildingsEnvironment | professionInSociety
  | researchAndBrief | structuralAndCivil | physicsAndComfort | technicalWithinCostLimits | industryAndRegulation
  deriving DecidableEq, Repr

def ArchitectCompetence.all : List ArchitectCompetence :=
  [.design, .historyAndTheory, .fineArts, .planning, .peopleBuildingsEnvironment, .professionInSociety,
   .researchAndBrief, .structuralAndCivil, .physicsAndComfort, .technicalWithinCostLimits, .industryAndRegulation]

theorem ArchitectCompetence.all_complete (c : ArchitectCompetence) : c ∈ ArchitectCompetence.all := by
  cases c <;> simp [ArchitectCompetence.all]

/-- The professional traineeship of n.º 4. -/
structure Traineeship where
  months : Nat
  certificate : Bool
  afterFirstThreeYears : Bool          -- a)
  basedOnStudiedCompetences : Bool     -- b)
  supervisedByAuthorised : Bool        -- d) in any country, under a person or body authorised by the home authority
  assessedByHomeAuthority : Bool       -- e)

structure ArchitectTraining where
  fullTimeUniversityYears : Nat
  universityExamPassed : Bool
  architectureMainElementBalanced : Bool   -- n.º 2: architecture as main element, balance of theory and practice
  acquired : ArchitectCompetence → Bool
  traineeship : Option Traineeship

/-- Source: Lei 9/2009 [decreto] art. 43 n.º 2 (vigor 2017-06-01). The training has architecture as its main element,
balances theory and practice, and secures all eleven areas of knowledge, skill and competence. -/
def architectContent (t : ArchitectTraining) : Bool :=
  t.architectureMainElementBalanced && ArchitectCompetence.all.all t.acquired

/-- Source: Lei 9/2009 [decreto] art. 43 n.º 4 (vigor 2017-06-01). The traineeship starts after the first three years of study,
builds on the competences of n.º 2, lasts at least one year, is supervised by an authorised person or body in any country and
is assessed by the home authority. -/
def traineeshipValid (s : Traineeship) : Bool :=
  s.afterFirstThreeYears && s.basedOnStudiedCompetences && decide (12 ≤ s.months) && s.supervisedByAuthorised &&
    s.assessedByHomeAuthority

/-- Source: Lei 9/2009 [decreto] art. 43 n.º 1 a) (vigor 2017-06-01). At least five years of full-time study proved by a
university-level examination, with the content of n.º 2. -/
def architectRouteA (t : ArchitectTraining) : Bool :=
  decide (5 ≤ t.fullTimeUniversityYears) && t.universityExamPassed && architectContent t

/-- Source: Lei 9/2009 [decreto] art. 43 n.º 1 b) (vigor 2017-06-01). At least four years of full-time study proved by a
university examination, with a certificate of a professional traineeship under n.º 4. `minTraineeMonths` is 24 on the reading
that "dois anos" is the length required, and 12 on the reading that only n.º 4 c) sets the floor. -/
def architectRouteB (minTraineeMonths : Nat) (t : ArchitectTraining) : Bool :=
  decide (4 ≤ t.fullTimeUniversityYears) && t.universityExamPassed && architectContent t &&
    match t.traineeship with
    | none => false
    | some s => s.certificate && traineeshipValid s && decide (minTraineeMonths ≤ s.months)

/-- Source: Lei 9/2009 [decreto] art. 43 n.º 1 (vigor 2017-06-01). The training is architect training if route a) or route b)
holds, with the reading of b) chosen by `minTraineeMonths`. -/
def architectTrainingConforms (minTraineeMonths : Nat) (t : ArchitectTraining) : Bool :=
  architectRouteA t || architectRouteB minTraineeMonths t

/-- Auxiliary to the finding that depends on the reading (`architect_traineeship_readings_differ`):
the two readings of the traineeship length are nested; the stricter one implies the looser. -/
theorem architect_traineeship_readings_nested (t : ArchitectTraining) :
    architectRouteB 24 t = true → architectRouteB 12 t = true := by
  unfold architectRouteB
  cases h : t.traineeship with
  | none => simp
  | some s =>
    simp only [Bool.and_eq_true, decide_eq_true_eq]
    intro hh
    have : 12 ≤ s.months := by omega
    simp_all

/-- Finding that depends on the reading: exactly the traineeships of 12 to 23 months separate the
one-year and the two-year readings. Whenever route b) holds on the first but not on the second, the
traineeship lasted between 12 and 23 months. No defect if art. 43 n.ºs 1 b) and 4 c) are read
together. -/
theorem architect_traineeship_gap (t : ArchitectTraining) (s : Traineeship) (hs : t.traineeship = some s)
    (h12 : architectRouteB 12 t = true) (h24 : architectRouteB 24 t = false) :
    12 ≤ s.months ∧ s.months < 24 := by
  unfold architectRouteB at h12 h24
  simp only [hs, Bool.and_eq_true, decide_eq_true_eq] at h12 h24
  have h9 : 12 ≤ s.months := by simp_all
  refine ⟨h9, Nat.lt_of_not_le fun h => ?_⟩
  simp_all

/-- Example of the same finding. A training of four years with a valid 18-month traineeship is
architect training on the one-year reading but not on the two-year reading. -/
theorem architect_traineeship_readings_differ :
    ∃ t : ArchitectTraining, architectTrainingConforms 12 t = true ∧ architectTrainingConforms 24 t = false := by
  refine ⟨⟨4, true, true, fun _ => true, some ⟨18, true, true, true, true, true⟩⟩, ?_, ?_⟩ <;> decide

/-! ## Art. 44.º — exceptions on architect training -/

structure PartTimeArchitectCase where
  socialProgrammeOrPartTime : Bool        -- social-promotion programme or part-time university studies
  meetsContentOfArt43n2 : Bool
  passedArchitectureExam : Bool
  yearsWorkingUnderArchitect : Nat        -- in architecture, under an architect or architects' office
  examUniversityLevel : Bool
  examEquivalentToFinalExam : Bool        -- equivalent to the final examination of artigo 43.º n.º 1 b)

/-- Source: Lei 9/2009 [decreto] art. 44 n.º 1 (vigor 2017-06-01). Training in social programmes or part-time university
studies that meets the content requirements and ends with an architecture examination is recognised as conforming for a
professional who has worked in architecture for at least seven years under an architect or office. -/
def partTimeArchitectRecognised (c : PartTimeArchitectCase) : Bool :=
  c.socialProgrammeOrPartTime && c.meetsContentOfArt43n2 && c.passedArchitectureExam &&
    decide (7 ≤ c.yearsWorkingUnderArchitect) && c.examUniversityLevel && c.examEquivalentToFinalExam

/-- Source: Lei 9/2009 [decreto] art. 44 n.º 2 (vigor 2017-06-01). The examination is of university level and equivalent
to the final examination of 43.º n.º 1 b). -/
def partTimeExamValid (c : PartTimeArchitectCase) : Bool := c.examUniversityLevel && c.examEquivalentToFinalExam

/-! ## Art. 46.º — acquired rights of architects -/

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 1 (vigor 2017-06-01). Annex iii titles attesting training begun at the latest in
the reference academic year are recognised even if they do not meet artigo 43.º (years as the first calendar year of the
academic year). -/
def architectAnnexIIIRecognised (inAnnexIII : Bool) (trainingStartAcademicYear referenceAcademicYear : Nat) : Bool :=
  inAnnexIII && decide (trainingStartAcademicYear ≤ referenceAcademicYear)

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 2 (vigor 2017-06-01). Certificates from the Federal Republic of Germany attesting
that titles issued by the former GDR authorities from 1945-05-08 are equivalent to annex iii titles are equally recognised. -/
def architectGDRRecognised (certificateFromFederalRepublic : Bool) (issuedByGDR : Bool) (issued : Date) : Bool :=
  certificateFromFederalRepublic && issuedByGDR && decide ((⟨1945, 5, 8⟩ : Date) ≤ issued)

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 3 (vigor 2017-06-01). The rule of n.º 1 applies to annex ii titles when training
began before 2016-01-18. -/
def architectAnnexIIRecognised (inAnnexII : Bool) (trainingStart : Date) : Bool :=
  inAnnexII && decide (trainingStart < (⟨2016, 1, 18⟩ : Date))

/-- The Member State groups of art. 46.º n.º 4, one per line. -/
inductive StateGroup
  | austriaFinlandSweden | accession2004 | croatia | otherMemberStates | icelandNorway | liechtenstein
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 4 (vigor 2017-06-01). The date on which the Member State approved rules on access
to and exercise of the architect's activities: a) 1995-01-01 (Austria, Finland, Sweden); b) 2004-05-01 (Czech Republic, Estonia,
Cyprus, Latvia, Lithuania, Hungary, Malta, Poland, Slovenia, Slovakia); c) 2013-07-01 (Croatia); d) 1987-08-05 (the other Member
States); e) 1994-01-01 (Iceland, Norway); f) 1995-05-01 (Liechtenstein). -/
def referenceDate : StateGroup → Date
  | .austriaFinlandSweden => ⟨1995, 1, 1⟩
  | .accession2004 => ⟨2004, 5, 1⟩
  | .croatia => ⟨2013, 7, 1⟩
  | .otherMemberStates => ⟨1987, 8, 5⟩
  | .icelandNorway => ⟨1994, 1, 1⟩
  | .liechtenstein => ⟨1995, 5, 1⟩

structure ArchitectCertificate where
  group : StateGroup
  authorisedToUseTitleOn : Date
  practice : Practice          -- effective practice shown by the certificate

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 4 e 5 (vigor 2017-06-01). The certificate of a Member State of the group attests
that the holder was authorised to use the title of architect at the latest on the reference date of the group and practised
the activities for at least three consecutive years in the five years before issue. -/
def architectCertificateRecognised (c : ArchitectCertificate) : Bool :=
  decide (c.authorisedToUseTitleOn ≤ referenceDate c.group) && c.practice.consecutiveWithin 3 5

/-- Croatia, the last Member State to join, has the latest reference date; the residual group has the earliest. -/
theorem reference_date_extremes :
    (∀ g, referenceDate g ≤ referenceDate .croatia) ∧ (∀ g, referenceDate .otherMemberStates ≤ referenceDate g) := by
  constructor <;> intro g <;> cases g <;> decide

structure FachhochschuleTitle where
  threeYearTraining : Bool
  existingSince1985_08_05 : Bool
  trainingStart : Date
  meetsContentOfArt43n2 : Bool
  givesAccessToArchitectTitle : Bool       -- access in Germany to the activities of artigo 45.º under the title "arquiteto"
  yearsExperienceInGermany : Nat
  certificateFromGermanAuthority : Bool

/-- Source: Lei 9/2009 [decreto] art. 46 n.º 6 (vigor 2017-06-01). The three-year Fachhochschulen title, existing since
1985-08-05 and begun before 2014-01-17, meeting the content requirements and giving access in Germany to the architect's
activities under the title "arquiteto", has the same effect as a national title if completed by four years of experience in
Germany certified by the authority where the architect is registered. -/
def fachhochschuleSameEffect (t : FachhochschuleTitle) : Bool :=
  t.threeYearTraining && t.existingSince1985_08_05 && decide (t.trainingStart < (⟨2014, 1, 17⟩ : Date)) &&
    t.meetsContentOfArt43n2 && t.givesAccessToArchitectTitle && decide (4 ≤ t.yearsExperienceInGermany) &&
    t.certificateFromGermanAuthority

/-! ## Arts. 46.º-A and 46.º-B — common training frameworks and tests -/

/-- The conditions of art. 46.º-A n.º 2 a) to g). -/
structure CommonFrameworkConditions where
  facilitatesMobility : Bool                  -- a)
  statesRegulating : Nat                      -- b) Member States where the profession or training is regulated
  statesWithComparableKnowledge : Nat         -- c) Member States whose systems require the combined knowledge
  basedOnEQFLevels : Bool                     -- d)
  notCoveredElsewhere : Bool                  -- e) no other common framework, no automatic recognition under secção iii
  regularTransparentProcess : Bool            -- f)
  noMembershipRequired : Bool                 -- g)

/-- The circumstances of art. 46.º-A n.º 4. -/
structure CommonFrameworkExceptions where
  noTrainingInstitutions : Bool               -- a)
  negativeEffectOnSystems : Bool              -- b)
  substantialDifferencesGraveRisk : Bool      -- c)

def CommonFrameworkExceptions.any (e : CommonFrameworkExceptions) : Bool :=
  e.noTrainingInstitutions || e.negativeEffectOnSystems || e.substantialDifferencesGraveRisk

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 2 (vigor 2021-06-01). All seven conditions a) to g) hold, `n` being the number
of Member States. -/
def commonFrameworkConditionsMet (n : Nat) (c : CommonFrameworkConditions) : Bool :=
  c.facilitatesMobility && atLeastOneThird c.statesRegulating n && atLeastOneThird c.statesWithComparableKnowledge n &&
    c.basedOnEQFLevels && c.notCoveredElsewhere && c.regularTransparentProcess && c.noMembershipRequired

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 2 (vigor 2021-06-01). Read literally the authority must give titles acquired
under a common training framework the same effect as national titles whenever the conditions are met; the circumstances of
n.º 4 are not a limit (their text limits "o número anterior", that is n.º 3). -/
def sameEffectOwedLiteral (n : Nat) (c : CommonFrameworkConditions) : Bool :=
  commonFrameworkConditionsMet n c

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 4 (vigor 2021-06-01). Intended reading: the circumstances of n.º 4 limit the
duty of n.º 2, so the same effect is owed only if the conditions are met and no circumstance holds. -/
def sameEffectOwedIntended (n : Nat) (c : CommonFrameworkConditions) (e : CommonFrameworkExceptions) : Bool :=
  commonFrameworkConditionsMet n c && !e.any

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 1 (vigor 2021-06-01). A common training framework replaces the national training
programmes only if the Member State so decides under national law. -/
def frameworkReplacesNationalProgrammes (memberStateDecided : Bool) : Bool := memberStateDecided

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 3 (vigor 2021-06-01). Union-level professional organisations, or professional
organisations or competent authorities of at least a third of the Member States, may propose a framework to the Commission if the
conditions are met. -/
def mayProposeCommonFramework (n : Nat) (unionLevelOrganisation : Bool) (organisationsOrAuthoritiesOfStates : Nat)
    (c : CommonFrameworkConditions) : Bool :=
  (unionLevelOrganisation || atLeastOneThird organisationsOrAuthoritiesOfStates n) && commonFrameworkConditionsMet n c

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 3 e 4 (vigor 2021-06-01). With «o número anterior» of
n.º 4 kept as written, its circumstances limit the proposals of n.º 3. -/
def mayProposeCommonFrameworkLiteral (n : Nat) (unionLevelOrganisation : Bool) (states : Nat)
    (c : CommonFrameworkConditions) (e : CommonFrameworkExceptions) : Bool :=
  mayProposeCommonFramework n unionLevelOrganisation states c && !e.any

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 5 (vigor 2021-06-01). The article also applies to a specialisation of a
profession when the activities are regulated in Member States where the profession has automatic recognition but not the
specialisation. -/
def commonFrameworkAppliesToSpecialisation (activitiesRegulatedWhereProfessionAutomatic : Bool)
    (specialtyNotAutomatic : Bool) : Bool :=
  activitiesRegulatedWhereProfessionAutomatic && specialtyNotAutomatic

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 6 (vigor 2021-06-01). The competent authorities inform the Commission and the
other Member States within six months of the entry into force of the Commission act. -/
def frameworkInformationOnTime (entryIntoForce informed : Date) : Bool := withinMonths entryIntoForce informed 6

/-- Source: Lei 9/2009 [decreto] art. 46-A n.º 7 (vigor 2021-06-01). The authority answers a Commission request for
clarification within three months of receiving it. -/
def frameworkClarificationOnTime (received answered : Date) : Bool := withinMonths received answered 3

/-- The other side of the same finding: on who may propose, the two readings differ exactly when the
proposal meets n.º 3 and one of the circumstances of n.º 4 holds. -/
theorem common_framework_proposals_differ (n : Nat) (u : Bool) (k : Nat)
    (c : CommonFrameworkConditions) (e : CommonFrameworkExceptions) :
    (mayProposeCommonFramework n u k c = true ∧
        mayProposeCommonFrameworkLiteral n u k c e = false) ↔
      (mayProposeCommonFramework n u k c = true ∧ e.any = true) := by
  unfold mayProposeCommonFrameworkLiteral
  cases e.any <;> simp

/-- FINDING, if «número anterior» is a slip for n.º 2: the two readings differ exactly when the
conditions hold and one of the circumstances of n.º 4 also holds. -/
theorem common_framework_readings_differ (n : Nat) (c : CommonFrameworkConditions) (e : CommonFrameworkExceptions) :
    (sameEffectOwedLiteral n c = true ∧ sameEffectOwedIntended n c e = false) ↔
      (commonFrameworkConditionsMet n c = true ∧ e.any = true) := by
  unfold sameEffectOwedLiteral sameEffectOwedIntended
  cases commonFrameworkConditionsMet n c <;> cases e.any <;> simp

/-- The conditions of art. 46.º-B n.º 1 a) to d). -/
structure CommonTestConditions where
  facilitatesMobility : Bool
  statesRegulating : Nat
  regularTransparentProcess : Bool
  noMembershipRequired : Bool

/-- The circumstances of art. 46.º-B n.º 2. -/
structure CommonTestExceptions where
  professionNotRegulatedNationally : Bool     -- a)
  doesNotReduceGraveRisks : Bool              -- b)
  makesAccessLessAttractive : Bool            -- c)

/-- Source: Lei 9/2009 [decreto] art. 46-B n.º 1 a) to d) (vigor 2021-06-01). The four conditions of
the test, `n` being the number of Member States. -/
def commonTestConditionsMet (n : Nat) (c : CommonTestConditions) : Bool :=
  c.facilitatesMobility && atLeastOneThird c.statesRegulating n && c.regularTransparentProcess &&
    c.noMembershipRequired

/-- Source: Lei 9/2009 [decreto] art. 46-B n.º 1 e 2 (vigor 2021-06-01). Passing a common training test held in a Member State
gives the right to practise nationally on the same terms as national holders, if the four conditions hold and none of the
three circumstances of n.º 2 does. -/
def commonTestGivesRight (n : Nat) (c : CommonTestConditions) (e : CommonTestExceptions) : Bool :=
  commonTestConditionsMet n c &&
    !(e.professionNotRegulatedNationally || e.doesNotReduceGraveRisks || e.makesAccessLessAttractive)

/-- Source: Lei 9/2009 [decreto] art. 46-B n.º 3 (vigor 2021-06-01). Union-level professional
organisations, or national professional organisations or authorities of at least a third of the
Member States, may propose tests to the Commission, if the tests meet the conditions (those of
n.º 1). -/
def mayProposeCommonTest (n : Nat) (unionLevelOrganisation : Bool)
    (organisationsOrAuthoritiesOfStates : Nat) (c : CommonTestConditions) : Bool :=
  (unionLevelOrganisation || atLeastOneThird organisationsOrAuthoritiesOfStates n) &&
    commonTestConditionsMet n c

/-- Source: Lei 9/2009 [decreto] art. 46-B n.º 4 (vigor 2021-06-01). The information to the Commission and the other Member
States is given within six months of the entry into force of the Commission act. -/
def testInformationOnTime (entryIntoForce informed : Date) : Bool := withinMonths entryIntoForce informed 6

/-- Source: Lei 9/2009 [decreto] art. 46-B n.º 5 (vigor 2021-06-01). The authority answers a request for clarification within
three months of receiving it. -/
def testClarificationOnTime (received answered : Date) : Bool := withinMonths received answered 3

/-- Passing a common test never gives the right where the profession is not regulated nationally. -/
theorem common_test_needs_regulation (n : Nat) (c : CommonTestConditions) (e : CommonTestExceptions)
    (h : e.professionNotRegulatedNationally = true) : commonTestGivesRight n c e = false := by
  simp [commonTestGivesRight, h]

/-! ## Art. 47.º — procedure -/

/-- What the profession in question requires of the applicant. -/
structure FileRequirements where
  experienceRelevant : Bool            -- b) experience matters
  experienceRecognised : Bool          -- c) recognition of professional experience
  goodStandingRequired : Bool          -- d) practice depends on no misconduct, insolvency, serious fault or offence
  healthRequired : Bool                -- e)
  financialOrInsuranceRequired : Bool  -- f)

/-- Evidence for items d) and e): the home State's document, or, failing it, the substitute. -/
inductive Evidence | primary | substitute | missing
  deriving DecidableEq, Repr

/-- The primary document counts; the substitute (oath declaration for d), document issued by the home authority for e)) only
when the home State does not issue the primary one. -/
def Evidence.acceptable (e : Evidence) (homeStateIssuesPrimary : Bool) : Bool :=
  match e with
  | .primary => true
  | .substitute => !homeStateIssuesPrimary
  | .missing => false

structure FileSubmitted where
  nationality : Bool
  trainingTitle : Bool
  experienceDocument : Bool
  experienceCertificate : Bool
  goodStanding : Evidence
  health : Evidence
  financialOrInsurance : Bool

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 1 a) a f) (vigor 2021-06-01). The application is accompanied by proof of nationality,
the training title, and, where the profession requires them, the experience documents, proof of good standing (d), health
(e) and financial capacity or insurance (f). -/
def fileComplete (r : FileRequirements) (s : FileSubmitted) (homeIssuesGoodStanding homeIssuesHealth : Bool) : Bool :=
  s.nationality && s.trainingTitle &&
    (!r.experienceRelevant || s.experienceDocument) &&
    (!r.experienceRecognised || s.experienceCertificate) &&
    (!r.goodStandingRequired || s.goodStanding.acceptable homeIssuesGoodStanding) &&
    (!r.healthRequired || s.health.acceptable homeIssuesHealth) &&
    (!r.financialOrInsuranceRequired || s.financialOrInsurance)

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 1 g) (vigor 2021-06-01). On recognition based on the coordination of minimum
training conditions, the authority may ask, besides the title, for the home authority's certificate that the title corresponds to
secção iii. -/
def mayRequestHomeCertificate (basedOnMinimumTrainingCoordination : Bool) : Bool := basedOnMinimumTrainingCoordination

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 2 (vigor 2021-06-01). The documents of items d) to f) must have been issued at most
three months before they are presented. -/
def documentFresh (issued presented : Date) : Bool := withinMonths issued presented 3

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 3 (vigor 2021-06-01). The authority acknowledges receipt and asks for missing documents
within one month. -/
def acknowledgementOnTime (received acknowledged : Date) : Bool := withinMonths received acknowledged 1

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 4 (vigor 2021-06-01). The request is decided within
three months, «prorrogável por mais um mês» in the cases of secções i and ii (`extendable`);
`extended` says whether it was. `start` is the date from which the text means the period to run (see
the header). -/
def decisionDeadline (start : Date) (extendable extended : Bool) : Date :=
  if extendable && extended then addMonths (addMonths start 3) 1 else addMonths start 3

/-- The decision is not before the request and is on time. `start` may be later than the request
(the complete file), and a decision between the two is on time. -/
def decisionOnTime (requested start decided : Date) (extendable extended : Bool) : Bool :=
  decide (requested ≤ decided) && decide (decided ≤ decisionDeadline start extendable extended)

/-- The extension moves the deadline strictly later, whatever the start date. -/
theorem extension_strictly_later (start : Date) (h : 1 ≤ start.d) :
    decisionDeadline start true false < decisionDeadline start true true := by
  have hs := addMonths_strict (addMonths start 3) (show 0 < 1 by decide)
  rw [addMonths_zero (valid_addMonths h 3)] at hs
  simpa [decisionDeadline] using hs

/-- An extended period never ends after four months counted at once from the start. -/
theorem extended_deadline_le_four_months (start : Date) :
    decisionDeadline start true true ≤ addMonths start 4 :=
  addMonths_chain_le start 3 1

/-- The two ways of counting the extension may differ: from 30 November 2023 the period ends on 29
March 2024 month by month, and on 30 March counted at once. -/
theorem extended_deadline_counts_differ :
    decisionDeadline ⟨2023, 11, 30⟩ true true = ⟨2024, 3, 29⟩ ∧
    addMonths ⟨2023, 11, 30⟩ 4 = ⟨2024, 3, 30⟩ := by decide

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 5 (vigor 2021-06-01). The decision, or the lack of one
in the period, can be appealed in the national courts: appeal is available once a decision exists or
the period has run out. -/
def judicialAppealAvailable (decision : Option Date) (start today : Date)
    (extendable extended : Bool) : Bool :=
  decision.isSome || decide (decisionDeadline start extendable extended < today)

/-- In a case that could be extended, silence can be appealed in the fourth month unless the period
was in fact extended. -/
theorem appeal_in_fourth_month :
    judicialAppealAvailable none ⟨2024, 1, 10⟩ ⟨2024, 4, 20⟩ true false = true ∧
    judicialAppealAvailable none ⟨2024, 1, 10⟩ ⟨2024, 4, 20⟩ true true = false := by decide

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 6 (vigor 2021-06-01). Where the training was received in whole or in part in a Member
State other than the one that issued the title, the authority may, in case of doubt, check with the issuing State that the title
allows the same profession to be practised there. -/
def mayCheckIssuingState (trainingPartlyElsewhere doubt : Bool) : Bool := trainingPartlyElsewhere && doubt

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 7 a) (vigor 2021-06-01). The articles whose minimum training conditions the authority
may have confirmed through the IMI. -/
def minimumTrainingArticles : List Nat := [21, 22, 25, 28, 31, 32, 35, 37, 41, 43]

/-- Source: Lei 9/2009 [decreto] art. 47 n.º 7 (vigor 2021-06-01). In case of justified doubt the authority may use the IMI to
ask for confirmation of the authenticity of a title and of the minimum conditions (item a), or of absence of a ban, suspension or
restriction for serious professional breach or criminal conviction (item b). -/
def mayUseIMI (justifiedDoubt : Bool) : Bool := justifiedDoubt

/-! ## Art. 51.º — competent authorities -/

/-- Source: Lei 9/2009 [decreto] art. 51 n.º 5 (vigor 2021-06-01). The national authority issues, within two months, the proofs of
the requirements of artigo 47.º n.º 1 d) and e) for proceedings in another Member State (counted from the request, which the
text does not state). -/
def proofIssuedOnTime (requested issued : Date) : Bool :=
  decide (issued ≤ addMonths requested 2)

/-- Source: Lei 9/2009 [decreto] art. 51 n.º 6 (vigor 2021-06-01). Where practice in another Member State depends on the absence of
misconduct or serious professional fault and there is no competent national authority, the professional may prove it by a
declaration on oath or honour before a notary. -/
def mayProveByNotarialDeclaration (practiceDependsOnGoodStanding noNationalAuthority : Bool) : Bool :=
  practiceDependsOnGoodStanding && noNationalAuthority

/-- Source: Lei 9/2009 [decreto] art. 51 n.º 7 (vigor 2021-06-01). Where the host State exceptionally requires a document from a
competent authority proving experience and the national authority cannot verify it or does not exist, the experience may be proved
by any lawful means. -/
def mayProveExperienceByAnyLawfulMeans (hostExceptionallyRequiresAuthorityDocument : Bool)
    (authorityCannotVerifyOrAbsent : Bool) : Bool :=
  hostExceptionallyRequiresAuthorityDocument && authorityCannotVerifyOrAbsent

/-- Source: Lei 9/2009 [decreto] art. 51 n.º 8 (vigor 2021-06-01). For professions not regulated in the home State, the
assistance centres may supply the information of n.º 2. -/
def assistanceCentresMaySupplyInformation (professionRegulatedInHomeState : Bool) : Bool := !professionRegulatedInHomeState

/-! ## Art. 52.º — coordinating entity -/

/-- Source: Lei 9/2009 [decreto] art. 52 n.º 2 (vigor 2021-06-01). Authorities and assistance centres give the coordinating entity
the support and information requested within two weeks (14 days) of the request, or one month where the request is for the
biennial report of n.º 1 d). -/
def supportOnTime (isBiennialReportRequest : Bool) (requested provided : Date) : Bool :=
  if isBiennialReportRequest then withinMonths requested provided 1
  else withinTwoWeeks requested provided

/-- Source: Lei 9/2009 [decreto] art. 52 n.º 1 d) (vigor 2021-06-01). The report to the European Commission is presented every
two years; the next one is due two years after the previous one. -/
def nextBiennialReportDue (previous : Date) : Date := addMonths previous 24

/-! ## Art. 52.º-A — alert mechanism -/

/-- The categories of art. 52.º-A n.º 2 a) to l). -/
inductive AlertCategory
  | generalPractitioner | specialistDoctor | generalCareNurse | dentist | specialistDentistA | specialistDentistB
  | midwife | pharmacist | trainingBeforeReferenceDate | acquiredRightsHolder | patientSafetyProfession | childEducationProfession
  deriving DecidableEq, Repr

/-- Categories k) and l) are covered only where the profession is regulated in that Member State. -/
def AlertCategory.needsRegulated : AlertCategory → Bool
  | .patientSafetyProfession => true
  | .childEducationProfession => true
  | _ => false

/-- Source: Lei 9/2009 [decreto] art. 52-A n.º 2 (vigor 2021-06-01). The alert applies to the twelve categories listed, the last
two only if the profession is regulated in the Member State. -/
def alertCategoryCovered (c : AlertCategory) (regulatedInState : Bool) : Bool := !c.needsRegulated || regulatedInState

/-- Source: Lei 9/2009 [decreto] art. 52-A n.º 1 e 3 (vigor 2021-06-01). An alert is required when a
covered professional's activity is prohibited, restricted or suspended by a judicial or
administrative decision (n.º 1), or when such a decision establishes the use of false qualifications
in the recognition for a profession regulated in national territory (n.º 3). -/
def alertRequired (c : AlertCategory) (regulatedInState : Bool)
    (restrictedByDecision falseQualificationsEstablished : Bool) : Bool :=
  (restrictedByDecision && alertCategoryCovered c regulatedInState) ||
    (falseQualificationsEstablished && regulatedInState)

/-- Source: Lei 9/2009 [decreto] art. 52-A n.º 1 (vigor 2021-06-01). The alert is sent through the IMI within three days of the
adoption of the decision, with the four items of information a) to d); n.º 4: the professional is informed in writing at the same
time. -/
def alertSentOnTime (c : Nat → Bool) (decision sent : Date) : Bool :=
  withinDays c decision sent 3

/-- Source: Lei 9/2009 [decreto] art. 52-A n.º 6 (vigor 2021-06-01). On revocation or expiry of the prohibition, suspension or
restriction the alert is deleted within three days of the approval of the decision. -/
def alertDeletedOnTime (c : Nat → Bool) (revocationDecision deleted : Date) : Bool :=
  withinDays c revocationDecision deleted 3

/-- Source: Lei 9/2009 [decreto] art. 52-A n.º 5 (vigor 2021-06-01). On the professional's complaint or appeal the authority must
add that mention to the alert. -/
def alertMustMentionAppeal (complaintOrAppeal : Bool) : Bool := complaintOrAppeal

/-- Pharmacists and midwives are always covered, whether or not the profession is regulated (the flag is irrelevant there). -/
theorem pharmacist_midwife_alert_covered (r : Bool) :
    alertCategoryCovered .pharmacist r = true ∧ alertCategoryCovered .midwife r = true := by
  simp [alertCategoryCovered, AlertCategory.needsRegulated]

/-- For a decision on Friday 2024-03-08, the last day is Monday 11 in calendar days and Wednesday 13
in working days. -/
theorem alert_last_day_by_reading :
    alertSentOnTime (fun _ => true) ⟨2024, 3, 8⟩ ⟨2024, 3, 11⟩ = true ∧
    alertSentOnTime (fun _ => true) ⟨2024, 3, 8⟩ ⟨2024, 3, 12⟩ = false ∧
    alertSentOnTime Law.Prazos.pt.biz ⟨2024, 3, 8⟩ ⟨2024, 3, 13⟩ = true ∧
    alertSentOnTime Law.Prazos.pt.biz ⟨2024, 3, 8⟩ ⟨2024, 3, 14⟩ = false := by decide

/-! ## Art. 52.º-B — single point of contact -/

/-- The information items of art. 52.º-B n.º 2 a) to g). -/
inductive PortalItem
  | regulatedProfessionsList | europeanProfessionalCardList | art6ProfessionsList | regulatedTrainingCyclesList
  | requirementsAndProcedures | remedies | electronicPayment
  deriving DecidableEq, Repr

def PortalItem.all : List PortalItem :=
  [.regulatedProfessionsList, .europeanProfessionalCardList, .art6ProfessionsList, .regulatedTrainingCyclesList,
   .requirementsAndProcedures, .remedies, .electronicPayment]

theorem PortalItem.all_complete (i : PortalItem) : i ∈ PortalItem.all := by cases i <;> simp [PortalItem.all]

/-- Source: Lei 9/2009 [decreto] art. 52-B n.º 2 (vigor 2021-06-01). The single electronic point of contact contains all seven
items of information. -/
def portalComplete (published : PortalItem → Bool) : Bool := PortalItem.all.all published

/-- Source: Lei 9/2009 [decreto] art. 52-B n.º 6 (vigor 2021-06-01). The portal used is the "Portal ePortugal". -/
def portalName : String := "Portal ePortugal"

/-- Source: Lei 9/2009 [decreto] art. 52-B n.º 3 (vigor 2021-06-01). The authorities supply the information and report any change to
the portal's administrator within 15 days (counted from the change, which the text does not state). -/
def changeReportedOnTime (c : Nat → Bool) (changed reported : Date) : Bool :=
  decide (reported.toDays ≤ addC c changed.toDays 15)

/-- Source: Lei 9/2009 [decreto] art. 52-B n.º 5 (vigor 2021-06-01). The authorities answer users' requests for information within
two weeks (14 days) of the request. -/
def userRequestAnsweredOnTime (requested answered : Date) : Bool :=
  withinTwoWeeks requested answered

/-- The portal is incomplete as soon as one item is missing. -/
theorem portal_needs_every_item (published : PortalItem → Bool) (i : PortalItem) (h : published i = false) :
    portalComplete published = false := by
  unfold portalComplete
  rw [Bool.eq_false_iff]
  intro hall
  have := List.all_eq_true.mp hall i (PortalItem.all_complete i)
  rw [h] at this; exact Bool.noConfusion this

/-! ## Art. 52.º-D — assistance centres -/

/-- Source: Lei 9/2009 [decreto] art. 52-D n.º 4 (vigor 2017-06-01). The assistance centres inform the European Commission, on its
request, of the results of the cases they handled within two months of receiving the request. -/
def centreResultsOnTime (received informed : Date) : Bool := withinMonths received informed 2

end Law.Acts.Lei_9_2009.P003
