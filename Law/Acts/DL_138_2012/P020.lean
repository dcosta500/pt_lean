import Law.Common
import Law.Prazos.Counting

/-!
# DL 138/2012 (Regulamento da Habilitação Legal para Conduzir, anexo), articles 18-22, 27, 28, 31-33, 37, 39,
# 41, 42, 45, 47-49, 51, 53-56, 62

## Articles formalized
* 18: cumulative conditions for obtaining a driving title (n.º 1), permanent aptitude (n.º 2), dispensation of the
  exam for A2 / A (n.º 3), exception to residence for second copies (n.º 4), cancellation (n.º 5).
* 19: habitual residence (185 days per calendar year, personal/professional ties, alternation, limited missions,
  study abroad, residence from the identity document).
* 20: minimum ages by category (n.º 1), early learning six months before (n.º 3), parental authorization under 18
  (n.º 4), the 67-year ceiling for CE above 20 000 kg (n.º 5).
* 21: prerequisite categories (n.º 1) and the three B-licence extensions to 3 500-4 250 kg (n.ºs 2-4).
* 22: groups 1 / 2 and the code-997 contra-ordenação (n.º 3).
* 27 n.º 2 (report of the attending doctor at 70+), 28 n.º 3 (10-day report on a no-show), 31 (Apto / Inapto,
  six-month validity, six-month wait after Inapto, downgrade to group 1), 32 (appeal: 30 days, body, 10 working days,
  six-month wait, driving ban).
* 33: admission to the driving exam and the exemptions from propositura by a driving school.
* 37: composition of the special exam, one repetition within 90 days, school after two failures.
* 39 (registration within two days, private centre to inform five working days before, same centre), 41 (justified
  absence within three working days, interruption, nullity), 42 n.º 3 (30-minute system failure), 45 (session
  hours and size), 47 (pass marks, one-year validity), 48 (complaint deadlines), 49 (one-year retention).
* 51 (durations of the practical test), 53 (exam routes), 54-56 (content of the practical tests as checklists),
  62 (exchange of municipal licences, guia de substituição, coima 120-600 €).

## Modelling choices and readings
* `absenceRemedyOk` (art. 41 n.º 1) also refuses an act dated before the event that starts the
  period.
* Days are day numbers (`Date.toDays`); working days use `Cal.biz` of `Law.Prazos` for an arbitrary calendar;
  months use `Law.Prazos.addMonths`. Two-year holdings are compared with a `twoY` parameter (the day length of the
  two years counted from the start), since the statute does not fix a counting rule.
* Judgment facts ("motivo atendível", "justo impedimento", "relação estreita", "curso adequado", whether a
  CAM was obtained under DL 126/2009, which of the 21 / 23 ages for D applies) are `Bool` inputs or enumerations.
* 18 n.º 1 lists a)-h) cumulatively and ends "i) Ter residência habitual ...; ou j) Ter condição de estudante ...":
  read as i) OR j), all others cumulative.
* 18 n.º 3: the dispensation of c) is read as requiring (autopropositura practical test OR training course) AND
  the two-year net holding of a) / b).
* 20 n.º 1 d): A at 20 with two years of A2 (net of bans), at 21 for motor tricycles above 15 kW, otherwise 24;
  the minimum of the applicable values is taken.
* 20 n.º 1 g): the choice between 21 and 23 for D / DE with a CAM depends on DL 126/2009 (not read) and is an input.
* 22 n.º 3: the coima is that of Código da Estrada art. 123 n.º 3, not read here; only whether it is incurred is
  computed.
* 28 n.º 3: the 10-day period is counted from the missed appearance (the statute does not name the start).
* 33 n.º 3 b)-d) and 37 n.º 1 point to arts. 5, 17 of the Regulamento and arts. 128-130 of the Código da Estrada,
  not read here; the situations they define are enumerated inputs.
* 45: times are minutes since midnight.
* 47: the AM test size (20 questions) is read from art. 43 n.º 1 d) (`amTestSize`, own Source line).
* 53 n.ºs 2-3: distance in metres.
* 54-56: the manoeuvres are encoded as checklists over an enumeration; "se aplicável" items (motorway) are
  required only when the route includes a motorway.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* 33 n.º 2 e): «C e CE propostos por entidade reconhecida ... o curso de formação a que se refere a
  alínea d) do n.º 1 do artigo 20.º». Art. 20 n.º 1 d) (vigor 2021-01-08) is the minimum age for
  category A and mentions no training course; C / CE are in alínea e) («possua a carta de
  qualificação de motorista»). The reference to alínea d) does not match; read literally the
  exemption from school propositura for C / CE has no course to point to: `c_ce_exemption_void` (the
  rejected reading, which shows the mismatch). The reference in 33 n.º 2 f) is off in the same way:
  it cites «as alíneas e) e f) do n.º 1 do artigo 20.º», whereas D and DE are in alínea g); the
  first branch (public-transport company) does not depend on it.
* `motorway_routes_gap_at_20km`: art. 53 n.º 2 asks for 4 motorway routes «Quando o centro de exames
  distar menos de 20 km» and n.º 3 for 2 «Caso o centro de exames diste mais de 20 km». The two
  leave out a centre at exactly 20 km. Only this gap is claimed: the text does not say whether that
  centre needs 2 or 4. That it has no minimum is not claimed: both numbers ask for at least 2.

## Notes
* 18 n.º 3 a) requires "pelo menos dois anos" of A1 (net of bans) for the A2 dispensation through an
  autopropositura practical test, while 33 n.º 2 c) exempts from school propositura only after "mais de dois anos":
  on the boundary day the dispensation exists but the autopropositura route to it does not (`a2_boundary_day`);
  the training-course route of 18 n.º 3 remains, so this is a note.
* 62 n.º 1 c) and e) say the same thing ("A requerimento do titular ainda que se encontre dentro / em prazo de
  validade"): duplicate, harmless.
* 47: the AM pass mark (17 of 20, 85 %) is lower than every other test's (90 %): `am_pass_lower`.
* 51 n.º 2: the 35-minute floor binds only when preparation + manoeuvres take less than 10 minutes
  (`ab_floor_binds_iff`).
* 19: no two States can both meet the 185-day test in the same calendar year (`residence185_unique`).

## Left out
18 n.º 5 / 19 n.º 7 / 39 n.ºs 2-3, 10 / 42 n.ºs 1-2, 4 / 45 n.ºs 4-12 / 53 n.ºs 4-6, 8, 11, 13 (procedure and
equipment, no decidable condition beyond what is encoded); the content of anexos V, VII, VIII.
-/

namespace Law.Acts.DL_138_2012.P020

open Law Law.Prazos

/-! ## Categories -/

inductive Cat | AM | A1 | A2 | A | B1 | B | BE | C1 | C1E | C | CE | D1 | D1E | D | DE | TI | TII | TIII
  deriving DecidableEq, Repr

def allCats : List Cat :=
  [.AM, .A1, .A2, .A, .B1, .B, .BE, .C1, .C1E, .C, .CE, .D1, .D1E, .D, .DE, .TI, .TII, .TIII]

/-! ## Article 18 -/

/-- Facts of an application for a driving title. -/
structure Applicant where
  minAgeOk : Bool
  fitOk : Bool
  examPassed : Bool
  holdsEeaLicence : Bool
  surrendersEeaLicence : Bool
  servingBan : Bool
  cassationPeriodElapsed : Bool
  otherEeaSeizedOrSuspended : Bool
  eeaAnnulled : Bool
  annulmentBanElapsed : Bool
  canObtainInAnnullingState : Bool
  habitualResidencePT : Bool
  studentDaysPT : Nat
  deriving Repr

/-- Source: DL 138/2012 [anexo] art. 18 n.º 1 j) (vigor 2021-01-08). Student status in Portugal for at least 185
days. -/
def studentOk (a : Applicant) : Bool := decide (185 ≤ a.studentDaysPT)

/-- Source: DL 138/2012 [anexo] art. 18 n.º 1 (vigor 2021-01-08). Cumulative conditions a)-h), plus residence i)
or student status j). `examDispensed` is the n.º 3 dispensation of c). -/
def obtainable (a : Applicant) (examDispensed : Bool) : Bool :=
  a.minAgeOk && a.fitOk && (a.examPassed || examDispensed)
  && (!a.holdsEeaLicence || a.surrendersEeaLicence)
  && !a.servingBan && a.cassationPeriodElapsed && !a.otherEeaSeizedOrSuspended
  && (!a.eeaAnnulled || (a.annulmentBanElapsed && !a.canObtainInAnnullingState))
  && (a.habitualResidencePT || studentOk a)

/-- Source: DL 138/2012 [anexo] art. 18 n.º 2 (vigor 2021-01-08). The title lapses (caducidade) when fitness is
lost. -/
def lapsesForFitness (stillFit : Bool) : Bool := !stillFit

/-- Source: DL 138/2012 [anexo] art. 18 n.º 3 a), b) (vigor 2021-01-08). Dispensation of the exam for A2 / A:
autopropositura practical test or training course, and at least two years (net of bans) of A1 obtained by exam
(for A2) or of A2 (for A). `twoY` is the day length of the two years. -/
def examDispensation (target : Cat) (selfProposedPractical trainingCourse : Bool)
    (prevHeldDays banDays twoY : Nat) (prevByExam : Bool) : Bool :=
  (selfProposedPractical || trainingCourse) &&
  match target with
  | .A2 => prevByExam && decide (twoY ≤ prevHeldDays - banDays)
  | .A => decide (twoY ≤ prevHeldDays - banDays)
  | _ => false

/-- Source: DL 138/2012 [anexo] art. 18 n.º 4 (vigor 2021-01-08). Residence i) is not required for a second copy
when the holder lives outside the EU/EEA, obtained the title in Portugal and is Portuguese. -/
def residenceRequired (secondCopy livesOutsideEea obtainedInPT portuguese : Bool) : Bool :=
  !(secondCopy && livesOutsideEea && obtainedInPT && portuguese)

/-- Source: DL 138/2012 [anexo] art. 18 n.º 5 (vigor 2021-01-08). Cancellation of a title obtained on false
declarations, false premises or error. -/
def cancelled (falseDecl falsePremise error : Bool) : Bool := falseDecl || falsePremise || error

/-- Student status for 185 days substitutes for habitual residence (i) "ou" j)). -/
theorem student_substitutes_residence (a : Applicant) (d : Bool) (h : 185 ≤ a.studentDaysPT) :
    obtainable a d = obtainable { a with habitualResidencePT := true } d := by
  have : studentOk a = true := by simp [studentOk, h]
  simp [obtainable, this]

/-- The dispensation never applies to categories other than A2 / A. -/
theorem dispensation_only_A2_A (c : Cat) (s t e : Bool) (h b y : Nat) (hc : c ≠ .A2 ∧ c ≠ .A) :
    examDispensation c s t h b y e = false := by
  cases c <;> simp_all [examDispensation]

/-! ## Article 19 -/

/-- Source: DL 138/2012 [anexo] art. 19 n.º 1 (vigor 2016-07-30). A State is the habitual residence when the
person lives there at least 185 days in the calendar year because of personal and professional ties (or only
personal ones, when there are no professional ones) showing a close relationship. -/
def residence185 (daysThere : Nat) (personalTies professionalTiesThere hasProfessionalTies closeRelation : Bool) :
    Bool :=
  decide (185 ≤ daysThere) && personalTies && (professionalTiesThere || !hasProfessionalTies) && closeRelation

/-- Source: DL 138/2012 [anexo] art. 19 n.ºs 2, 3, 4 (vigor 2016-07-30). Split ties across States: residence is
where the personal ties are, provided the person returns there regularly; the return condition is waived for a
limited-duration mission. Studying abroad never forces a change of residence. -/
def residenceSplit (returnsRegularly limitedMission : Bool) : Bool := returnsRegularly || limitedMission

/-- Source: DL 138/2012 [anexo] art. 19 n.º 4 (vigor 2016-07-30). Study abroad does not by itself change habitual
residence: the residence after a period of study abroad is the previous one. -/
def residenceAfterStudy {S : Type} (previous : S) (_studiedIn : S) : S := previous

/-- Source: DL 138/2012 [anexo] art. 19 n.ºs 5, 6 (vigor 2016-07-30). For a holder or candidate of a Portuguese
licence (or of a cartão de cidadão), habitual residence is the one in the identity document. -/
def residenceOf {S : Type} (holderPT : Bool) (fromDocument assessed : S) : S :=
  if holderPT then fromDocument else assessed

/-- In a calendar year (≤ 366 days) at most one State can meet the 185-day test. -/
theorem residence185_unique (d1 d2 : Nat) (hy : d1 + d2 ≤ 366) (p q r s p' q' r' s' : Bool) :
    ¬ (residence185 d1 p q r s = true ∧ residence185 d2 p' q' r' s' = true) := by
  simp [residence185]; omega

/-! ## Article 20 -/

/-- Variant of D / DE age under a CAM (which one applies is set by DL 126/2009). -/
inductive DCam | none | cam21 | cam23 deriving DecidableEq, Repr

/-- Facts that select the minimum age. -/
structure AgeFacts where
  amSmallMopedWithTraining : Bool := false
  a2TwoYearsNet : Bool := false
  tricycleOver15kW : Bool := false
  cam : Bool := false
  dCam : DCam := .none
  deriving Repr

/-- Source: DL 138/2012 [anexo] art. 20 n.º 1 (vigor 2021-01-08). Minimum age by category. AM: 14 for the small
moped with training, else 16; A1, B1, T I: 16; A2, B, BE, C1, C1E, T II/III: 18; A: 20 with two years of A2, 21
for tricycles above 15 kW, else 24; C, CE: 18 with CAM, else 21; D1, D1E: 21; D, DE: 21 / 23 with CAM, else 24. -/
def minAge (f : AgeFacts) : Cat → Nat
  | .AM => if f.amSmallMopedWithTraining then 14 else 16
  | .A1 | .B1 | .TI => 16
  | .A2 | .B | .BE | .C1 | .C1E | .TII | .TIII => 18
  | .A => if f.a2TwoYearsNet then 20 else if f.tricycleOver15kW then 21 else 24
  | .C | .CE => if f.cam then 18 else 21
  | .D1 | .D1E => 21
  | .D | .DE => match f.dCam with | .cam21 => 21 | .cam23 => 23 | .none => 24

/-- Source: DL 138/2012 [anexo] art. 20 n.º 3 (vigor 2021-01-08). Learning may start in the six months before the
minimum age: from birth + (12·minAge − 6) months. -/
def learningMayStart (birth t : Date) (minAgeYears : Nat) : Bool :=
  decide (addMonths birth (12 * minAgeYears - 6) ≤ t)

/-- Source: DL 138/2012 [anexo] art. 20 n.º 4 (vigor 2021-01-08). Under 18, written authorization of the holder
of parental responsibilities is also needed. -/
def parentalAuthNeeded (ageYears : Nat) : Bool := decide (ageYears < 18)

/-- Source: DL 138/2012 [anexo] art. 20 n.º 5 (vigor 2021-01-08). CE vehicles above 20 000 kg may be driven only
by drivers who have not completed 67. -/
def mayDriveHeavyCE (ageYears massKg : Nat) : Bool := massKg ≤ 20000 || ageYears < 67

/-- The absolute floor is 14 (AM with training), and no category exceeds 24. -/
theorem minAge_bounds (f : AgeFacts) (c : Cat) : 14 ≤ minAge f c ∧ minAge f c ≤ 24 := by
  cases c <;> simp only [minAge] <;> (repeat' split) <;> decide

/-- Only AM, A1, B1 and T I can be obtained before 18, and so only they ever need parental authorization. -/
theorem under18_cats (f : AgeFacts) (c : Cat) (h : minAge f c < 18) :
    c = .AM ∨ c = .A1 ∨ c = .B1 ∨ c = .TI := by
  cases c <;> simp only [minAge] at h <;> (repeat' split at h) <;> simp_all

/-- A CAM never raises the minimum age. -/
theorem cam_never_raises (f : AgeFacts) (c : Cat) :
    minAge { f with cam := true } c ≤ minAge { f with cam := false } c ∧
    minAge { f with dCam := .cam23 } c ≤ minAge { f with dCam := .none } c := by
  cases c <;> simp only [minAge] <;> (repeat' split) <;> simp_all

/-! ## Article 21 -/

/-- Source: DL 138/2012 [anexo] art. 21 n.º 1 a), b) (vigor 2021-12-25). Category whose valid licence is a
prerequisite. -/
def prereq : Cat → Option Cat
  | .C1 | .C | .D1 | .D => some .B
  | .BE => some .B
  | .C1E => some .C1
  | .CE => some .C
  | .D1E => some .D1
  | .DE => some .D
  | _ => none

/-- Every category with a prerequisite leads back to B in at most two steps. -/
theorem prereq_reaches_B : ∀ c ∈ allCats, prereq c ≠ none →
    (prereq c = some .B ∨ (prereq c).bind prereq = some .B) := by decide

/-- Source: DL 138/2012 [anexo] art. 21 n.º 2 (vigor 2021-12-25). B holders over 21 with at least 3 years of B may
drive vehicles of 3 500-4 250 kg used only for recreation or non-commercial social purposes, carrying at most 9
persons and no goods beyond those needed for that use. -/
def bHeavyRecreational (ageYears bYears massKg persons : Nat) (recreationOrSocial onlyNeededGoods : Bool) : Bool :=
  decide (21 < ageYears) && decide (3 ≤ bYears) && decide (3500 < massKg ∧ massKg ≤ 4250) &&
  recreationOrSocial && decide (persons ≤ 9) && onlyNeededGoods

/-- Source: DL 138/2012 [anexo] art. 21 n.º 3 (vigor 2021-12-25). B holders who passed the specific practical test
may drive a B tractor with a trailer above 750 kg when the combination is above 3 500 and at most 4 250 kg. -/
def bTrailerCombination (trailerKg comboKg : Nat) (passedSpecificTest : Bool) : Bool :=
  !(750 < trailerKg && decide (3500 < comboKg ∧ comboKg ≤ 4250)) || passedSpecificTest

/-- Source: DL 138/2012 [anexo] art. 21 n.º 4 (vigor 2021-12-25). Alternative-fuel goods vehicles of 3 500-4 250 kg
without trailer may be driven by holders of B for at least two years, if the excess over 3 500 kg is due only to
the propulsion system and the load capacity is not above that of the conventional vehicle. -/
def bAltFuel (bDays twoY massKg : Nat) (goodsNoTrailer excessFromPropulsion capacityNotAbove : Bool) : Bool :=
  decide (twoY ≤ bDays) && decide (3500 < massKg ∧ massKg ≤ 4250) && goodsNoTrailer &&
  excessFromPropulsion && capacityNotAbove

/-- The two extensions demand different experience: a 20-year-old with two years of B may drive a 4 000 kg
alternative-fuel van (n.º 4) but not a 4 000 kg recreational vehicle (n.º 2). -/
theorem altFuel_vs_recreational :
    bAltFuel 730 730 4000 true true true = true ∧ bHeavyRecreational 20 2 4000 5 true true = false := by decide

/-! ## Article 22 -/

/-- Source: DL 138/2012 [anexo] art. 22 n.º 1 (vigor 2021-01-08). Group 1 or 2; B / BE drivers of ambulances,
fire engines, patient or school transport, collective transport of children or taxis are group 2. -/
def group (c : Cat) (professionalActivity : Bool) : Nat :=
  match c with
  | .C1 | .C1E | .C | .CE | .D1 | .D1E | .D | .DE => 2
  | .B | .BE => if professionalActivity then 2 else 1
  | _ => 1

/-- Source: DL 138/2012 [anexo] art. 22 n.º 3 (vigor 2021-01-08). A holder of only B and/or BE who performs one of
those activities without national code 997 commits the contra-ordenação of CE art. 123 n.º 3. -/
def code997Offence (onlyBorBE activity hasCode997 : Bool) : Bool := onlyBorBE && activity && !hasCode997

theorem group_cases (c : Cat) (p : Bool) : group c p = 1 ∨ group c p = 2 := by
  cases c <;> cases p <;> decide

/-! ## Articles 27, 28 -/

/-- Source: DL 138/2012 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Drivers aged 70 or more revalidating must bring a
report of the attending doctor, unless the attending doctor is the one assessing them. -/
def attendingReportNeeded (ageYears : Nat) (revalidation assessedByOwnDoctor : Bool) : Bool :=
  decide (70 ≤ ageYears) && revalidation && !assessedByOwnDoctor

/-- Source: DL 138/2012 [anexo] art. 28 n.º 3 (vigor 1900-01-01). On an unjustified no-show, the public-health
unit informs the IMT within 10 days (counted here from the missed date). Returns the deadline, if due. -/
def noShowReportDeadline (missedDay : Nat) (appeared justified : Bool) : Option Nat :=
  if appeared || justified then none else some (missedDay + 10)

/-! ## Article 31 -/

inductive Verdict | apto | inapto | inaptoGrupo2 deriving DecidableEq, Repr

/-- Source: DL 138/2012 [anexo] art. 31 n.º 2 (vigor 2014-03-19). A B candidate who applied for group 2 and fails
its requirements but meets group 1 is approved for group 1 with "Inapto para o grupo 2". -/
def verdictGroup2Request (meetsG2 meetsG1 : Bool) : Verdict :=
  if meetsG2 then .apto else if meetsG1 then .inaptoGrupo2 else .inapto

/-- Source: DL 138/2012 [anexo] art. 31 n.ºs 3, 4 (vigor 2014-03-19). An Apto certificate is valid six months from
issue; school enrolment or autopropositura exam booking must fall within it. -/
def certValidOn (issued t : Date) : Bool := decide (issued ≤ t ∧ t ≤ addMonths issued 6)

/-- Source: DL 138/2012 [anexo] art. 31 n.º 5 (vigor 2014-03-19). After an Inapto, a new assessment only after six
months; meanwhile no driving even with a valid licence. -/
def reassessAllowed (inaptoOn t : Date) : Bool := decide (addMonths inaptoOn 6 ≤ t)

/-! ## Article 32 -/

/-- Source: DL 138/2012 [anexo] art. 32 n.º 1 (vigor 2026-06-09). Appeal within 30 days of the issue of the
certificate. -/
def appealInTime (issueDay appealDay : Nat) : Bool := decide (issueDay ≤ appealDay ∧ appealDay ≤ issueDay + 30)

inductive AppealBody | juntaMedica | imtOrPsychologists deriving DecidableEq, Repr

/-- Source: DL 138/2012 [anexo] art. 32 n.º 2 (vigor 2026-06-09). Medical failure → junta médica; psychological
failure → IMT or the psychologists of art. 25 n.º 3. -/
def appealBody (medicalFailure : Bool) : AppealBody := if medicalFailure then .juntaMedica else .imtOrPsychologists

/-- Source: DL 138/2012 [anexo] art. 32 n.ºs 4, 6 (vigor 2026-06-09). The junta informs the IMT within 10 working
days of an unjustified no-show or of the filing for missing reports. -/
def juntaReportDeadline (C : Cal) (eventDay : Nat) : Nat := addC C.biz eventDay 10

/-- Source: DL 138/2012 [anexo] art. 32 n.ºs 8, 9 (vigor 2026-06-09). After Inapto on appeal, a new assessment
after six months or the period fixed; no driving until Apto. -/
def reassessAfterAppeal (inaptoOn t : Date) (fixedMonths : Option Nat) : Bool :=
  decide (addMonths inaptoOn (fixedMonths.getD 6) ≤ t)

/-! ## Article 33 -/

/-- Source: DL 138/2012 [anexo] art. 33 n.º 1 (vigor 2026-06-09). Admission requires 18 n.º 1 a), b), e)-j) (not
c) nor d)). -/
def admissible (a : Applicant) : Bool :=
  a.minAgeOk && a.fitOk && !a.servingBan && a.cassationPeriodElapsed && !a.otherEeaSeizedOrSuspended
  && (!a.eeaAnnulled || (a.annulmentBanElapsed && !a.canObtainInAnnullingState))
  && (a.habitualResidencePT || studentOk a)

/-- Situations of art. 33 n.º 3 (exemption from school propositura). -/
inductive Sit33 | foreignNotExchangeable | expiredOver2y | lapsedMedical | militaryNoEquivalence
  | bTrailerCombo | imtStaffTrained | none
  deriving DecidableEq, Repr

/-- Facts for art. 33 n.º 2. `courseOfArt20d` is attendance of "o curso de formação a que se refere a alínea d)
do n.º 1 do artigo 20.º": art. 20 n.º 1 d) defines no course, so read literally no candidate can
have it (`course20d_exists`). -/
structure Prop33 where
  holdsB : Bool := false
  a1HeldDays : Nat := 0
  a2HeldDays : Nat := 0
  twoY : Nat := 730
  recognisedEntity : Bool := false
  courseOfArt20d : Bool := false
  transportCompanyCourseAndContract : Bool := false
  courseOfArt20ef : Bool := false
  tCourse : Bool := false

/-- Art. 20 n.º 1 d) (category A) refers to no training course. -/
def course20d_exists : Bool := false

/-- Source: DL 138/2012 [anexo] art. 33 n.ºs 2, 3 (vigor 2026-06-09). Whether propositura by a driving school is
needed. -/
def schoolNeeded (c : Cat) (p : Prop33) (s : Sit33) : Bool :=
  if s ≠ .none then false else
  match c with
  | .AM | .BE => false
  | .A1 => !p.holdsB
  | .A2 => !decide (p.twoY < p.a1HeldDays)
  | .A => !decide (p.twoY < p.a2HeldDays)
  | .C | .CE => !(p.recognisedEntity && p.courseOfArt20d && course20d_exists)
  | .D1 | .D1E | .D | .DE =>
      !(p.transportCompanyCourseAndContract || (p.recognisedEntity && p.courseOfArt20ef))
  | .TI | .TII | .TIII => !p.tCourse
  | _ => true

/-- Read literally, the C / CE exemption of 33 n.º 2 e) never applies: the reference to art. 20 n.º
1 d) finds no course. This is the rejected reading, which shows the reference does not match. -/
theorem c_ce_exemption_void (p : Prop33) (c : Cat) (hc : c = .C ∨ c = .CE) :
    schoolNeeded c p .none = true := by
  rcases hc with rfl | rfl <;> simp [schoolNeeded, course20d_exists]

/-- Note: on the day two years of A1 are complete (net of no ban), the 18 n.º 3 a) dispensation holds but the
33 n.º 2 c) exemption from school propositura ("mais de dois anos") does not. -/
theorem a2_boundary_day (y : Nat) :
    examDispensation .A2 true false y 0 y true = true ∧
    schoolNeeded .A2 { a1HeldDays := y, twoY := y } .none = true := by
  simp [examDispensation, schoolNeeded]

/-! ## Article 37 -/

/-- Situations giving rise to the special exam (CE art. 130, not read, as labels). -/
inductive SpecialSit | ce130n2a_c | ce130n1c_d | cassadaEea | lapsed5to10 | ce130n2b deriving DecidableEq, Repr

structure SpecialExam where
  course : Bool
  theory : Bool
  practical : Bool
  onlyMissedOrFailed : Bool
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [anexo] art. 37 n.ºs 1, 2, 3 (vigor 2021-01-08). Composition of the special exam. -/
def specialExam : SpecialSit → SpecialExam
  | .ce130n2a_c => ⟨false, false, true, false⟩
  | .ce130n1c_d | .cassadaEea => ⟨true, true, true, false⟩
  | .lapsed5to10 => ⟨true, false, true, false⟩
  | .ce130n2b => ⟨false, false, false, true⟩

/-- Source: DL 138/2012 [anexo] art. 37 n.º 1 c) (vigor 2021-01-08). More than five and less than ten years since
the title should have been renewed (`fiveY`, `tenY` are the day lengths). -/
def lapsed5to10 (daysSinceRenewalDue fiveY tenY : Nat) : Bool :=
  decide (fiveY < daysSinceRenewalDue ∧ daysSinceRenewalDue < tenY)

/-- Source: DL 138/2012 [anexo] art. 37 n.ºs 7, 8 (vigor 2021-01-08). After a failure: one repetition at the same
centre if requested within 90 days; after two failures, training and school propositura. A request
made before the failure («O candidato que reprove») is not a request for the repetition. -/
inductive AfterFail | repeatSameCentre | schoolAndTraining | lost deriving DecidableEq, Repr

def afterSpecialFail (failures failDay requestDay : Nat) : AfterFail :=
  if 2 ≤ failures then .schoolAndTraining
  else if failDay ≤ requestDay ∧ requestDay ≤ failDay + 90 then .repeatSameCentre
  else .lost

/-! ## Article 39 -/

/-- Source: DL 138/2012 [anexo] art. 39 n.º 1 (vigor 2014-03-19). The school registers the candidate within the two
days following enrolment. -/
def registerDeadline (enrolDay : Nat) : Nat := enrolDay + 2

/-- A private centre informs the IMT of each booked test at least five working days before its
date: five from the day of the information, which counts, to the eve of the test («até cinco dias
úteis antes da data marcada»).

Source: DL 138/2012 [anexo] art. 39 n.º 6 (vigor 2014-03-19); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def privateCentreInformedInTime (C : Cal) (informDay examDay : Nat) : Bool :=
  decide (addC C.biz (informDay - 1) 5 < examDay)

/-- For a test on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is in time.
-/
example :
    let examDay := Date.toDays ⟨2026, 3, 20⟩
    privateCentreInformedInTime pt (Date.toDays ⟨2026, 3, 15⟩) examDay = false ∧
    privateCentreInformedInTime pt (Date.toDays ⟨2026, 3, 13⟩) examDay = true := by decide +kernel

/-- Source: DL 138/2012 [anexo] art. 39 n.º 12 (vigor 2014-03-19). Theory and practical tests at the same centre,
unless change of residence or temporary move for work or study is proven. -/
def sameCentreRequired (residenceChange workOrStudyMove : Bool) : Bool := !(residenceChange || workOrStudyMove)

/-! ## Article 41 -/

/-- Source: DL 138/2012 [anexo] art. 41 n.ºs 1, 2 (vigor 2021-01-08). With justo impedimento, a new date (no new
fee) or a refund may be requested within three working days of the absence. -/
def absenceRemedyOk (C : Cal) (justoImpedimento : Bool) (absenceDay requestDay : Nat) : Bool :=
  justoImpedimento &&
    decide (absenceDay ≤ requestDay ∧ requestDay ≤ addC C.biz absenceDay 3)

/-- Source: DL 138/2012 [anexo] art. 41 n.º 4 (vigor 2021-01-08). Exam tests are null, with loss of fees, if the
candidate holds another valid title for the category, is banned, is in the post-cassation period, gave false
statements or documents, or cheated. -/
def testsNull (otherValidTitle banned cassationPending falseDocs fraud : Bool) : Bool :=
  otherValidTitle || banned || cassationPending || falseDocs || fraud

/-! ## Article 42 -/

/-- Source: DL 138/2012 [anexo] art. 42 n.º 3 (vigor 2021-01-08). A system or network failure lasting more than 30
minutes postpones the test to a later session. -/
def theoryPostponed (failureMinutes : Nat) : Bool := decide (30 < failureMinutes)

/-! ## Article 45 -/

/-- Source: DL 138/2012 [anexo] art. 45 n.º 1 (vigor 2014-03-19). Sessions Monday to Friday (weekday 0-4), between
8:30 and 17:30 (minutes 510-1050), not between 13:00 and 14:00. -/
def sessionSlotOk (weekday minute : Nat) : Bool :=
  decide (weekday < 5 ∧ 510 ≤ minute ∧ minute ≤ 1050 ∧ ¬ (780 < minute ∧ minute < 840))

/-- Source: DL 138/2012 [anexo] art. 45 n.º 2 (vigor 2014-03-19). Sessions every hour, every half hour for A2 / A
candidates holding B1 or B. -/
def sessionInterval (target : Cat) (holdsB1orB : Bool) : Nat :=
  if (target == .A2 || target == .A) && holdsB1orB then 30 else 60

/-- Source: DL 138/2012 [anexo] art. 45 n.º 3 (vigor 2014-03-19). Between 5 and 15 candidates per session, except
AM candidates, who may be placed in a session for another category. -/
def sessionSizeOk (n : Nat) (amJoiningOther : Bool) : Bool := amJoiningOther || decide (5 ≤ n ∧ n ≤ 15)

/-! ## Article 47 -/

/-- Source: DL 138/2012 [anexo] art. 43 n.º 1 d) (vigor 2014-03-19). The AM test has 20 questions. -/
def amTestSize : Nat := 20

/-- Source: DL 138/2012 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Pass mark: 27 of 30, 36 of 40, 9 of 10, 18 of
20; AM: 17. -/
def passMark (questions : Nat) (am : Bool) : Option Nat :=
  if am then some 17 else
  match questions with | 30 => some 27 | 40 => some 36 | 10 => some 9 | 20 => some 18 | _ => none

def passes (questions correct : Nat) (am : Bool) : Bool :=
  match passMark questions am with | some k => decide (k ≤ correct) | none => false

/-- Source: DL 138/2012 [anexo] art. 47 n.º 2 (vigor 1900-01-01). The theory pass is valid one year, within which
the practical test must be passed. -/
def theoryPassValid (passedOn t : Date) : Bool := decide (t ≤ addMonths passedOn 12)

/-- Every non-AM pass mark is exactly 90 %. -/
theorem pass_ninety : ∀ q ∈ [30, 40, 10, 20], passMark q false = some (9 * q / 10) ∧ q % 10 = 0 := by decide

/-- The AM pass mark is 85 % of its 20-question test, below the 90 % of all others. -/
theorem am_pass_lower : 17 * 100 = 85 * amTestSize ∧ 17 < 9 * amTestSize / 10 := by decide

/-! ## Article 48 -/

/-- Source: DL 138/2012 [anexo] art. 48 n.ºs 1-4 (vigor 2014-03-19). Viewing errors within four hours of the end of
the theory test; complaint within two working days of the test; forwarding within two working days of its
filing; decision within 15 working days of receipt. -/
structure Complaint48 where
  viewWithinHours : Nat := 4
  fileBiz : Nat := 2
  forwardBiz : Nat := 2
  decideBiz : Nat := 15

def complaintDeadlines : Complaint48 := {}

/-- Latest decision day given the test day, if every step uses its full period. -/
def latestDecision (C : Cal) (testDay : Nat) : Nat :=
  addC C.biz (addC C.biz (addC C.biz testDay complaintDeadlines.fileBiz) complaintDeadlines.forwardBiz)
    complaintDeadlines.decideBiz

/-! ## Article 49 -/

/-- Source: DL 138/2012 [anexo] art. 49 (vigor 1900-01-01). Tests are kept at the centre for at least one year. -/
def mayDestroyTests (testOn t : Date) : Bool := decide (addMonths testOn 12 ≤ t)

/-! ## Article 51 -/

/-- Source: DL 138/2012 [anexo] art. 51 n.ºs 1-4 (vigor 2014-03-19). Duration rule of the practical test, minutes
(excluding document checks and results, n.º 5): AM 30; A1/A2/A ≥ 35 with preparation ≤ 5, manoeuvres ≤ 15,
traffic ≥ 25; B1/B/BE ≥ 40 with preparation ≤ 5; others ≥ 60 with preparation ≤ 5. -/
def durationOk (c : Cat) (prep manoeuvres traffic : Nat) : Bool :=
  let total := prep + manoeuvres + traffic
  match c with
  | .AM => total == 30
  | .A1 | .A2 | .A => decide (35 ≤ total ∧ prep ≤ 5 ∧ manoeuvres ≤ 15 ∧ 25 ≤ traffic)
  | .B1 | .B | .BE => decide (40 ≤ total ∧ prep ≤ 5)
  | _ => decide (60 ≤ total ∧ prep ≤ 5)

/-- For A1 / A2 / A, the 35-minute floor adds anything only when preparation + manoeuvres take under 10 minutes. -/
theorem ab_floor_binds_iff (p m t : Nat) (hp : p ≤ 5) (hm : m ≤ 15) (ht : 25 ≤ t) :
    (durationOk .A p m t = true) ↔ (10 ≤ p + m ∨ 35 ≤ p + m + t) := by
  simp [durationOk]; omega

/-! ## Article 53 -/

/-- Source: DL 138/2012 [anexo] art. 53 n.ºs 1-3 (vigor 2014-03-19). Minimum number of approved routes including a
motorway: 4 if the centre is less than 20 km away, 2 if more than 20 km; none stated at exactly 20 km. -/
def minMotorwayRoutes (distM : Nat) : Option Nat :=
  if distM < 20000 then some 4 else if 20000 < distM then some 2 else none

/-- Source: DL 138/2012 [anexo] art. 53 n.ºs 1-3, 9 (vigor 2014-03-19). Route set check: at least 10 routes, the
motorway minimum where one is stated. -/
def routesOk (distM routes motorwayRoutes : Nat) : Bool :=
  decide (10 ≤ routes) && match minMotorwayRoutes distM with
    | some k => decide (k ≤ motorwayRoutes) | none => true

/-- Source: DL 138/2012 [anexo] art. 53 n.º 9 (vigor 2014-03-19). AM and B1 routes may not include motorways. -/
def motorwayAllowedOnRoute (c : Cat) : Bool := !(c == .AM || c == .B1)

/-- Source: DL 138/2012 [anexo] art. 53 n.º 8 b) (vigor 2014-03-19). Draw among at least two
examiners. -/
def examinerDrawOk (available : Nat) : Bool := decide (2 ≤ available)

/-- Source: DL 138/2012 [anexo] art. 53 n.º 10 (vigor 2014-03-19). At most 15 minutes. -/
def independentDrivingOk (minutes : Nat) : Bool := decide (minutes ≤ 15)

/-- The routes are valid for two years, and the renewal is requested «nos três meses que antecedem o
fim daquele prazo».

Source: DL 138/2012 [anexo] art. 53 n.º 12 (vigor 2014-03-19);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def renewalRequestInWindow (approved req : Date) : Bool :=
  let fim := addMonths approved 24
  decide (mesesAntes fim 3 ≤ req) && decide (req ≤ fim)

/-- Routes approved on 29 February 2024 end on 28 February 2026: the window opens on 28 November. -/
example :
    renewalRequestInWindow ⟨2024, 2, 29⟩ ⟨2025, 11, 28⟩ = true ∧
    renewalRequestInWindow ⟨2024, 2, 29⟩ ⟨2025, 11, 27⟩ = false := by decide

/-- Finding: at exactly 20 km neither n.º 2 nor n.º 3 applies, and the text does not say whether the
minimum is 2 or 4. `routesOk` checks only a stated minimum, so here it accepts a centre with no
motorway route; the law asks for at least 2 on both sides of the limit. -/
theorem motorway_routes_gap_at_20km :
    minMotorwayRoutes 20000 = none ∧ routesOk 20000 10 0 = true ∧ routesOk 19999 10 0 = false ∧
    routesOk 20001 10 0 = false := by decide

/-! ## Articles 54-56 -/

/-- Items of the practical-test checklists of arts. 54-56. -/
inductive Item
  | standMove | start | uTurn | hillStart | roundabout | figure8 | slalom | turn30 | brake50 | avoid50 | park
  | reverseTurn | serviceBrake | reverseCorner | gearDown | parkBays | loadPark | coupleTrailer
  | traffic | motorway | overtake | ecoDriving
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [anexo] art. 54 n.º 3 (vigor 2021-01-08). Pool of manoeuvres for the A1/A2/A blocks. -/
def aBlockPool : List Item :=
  [.standMove, .start, .uTurn, .hillStart, .roundabout, .figure8, .slalom, .turn30, .brake50, .avoid50, .park]

/-- Source: DL 138/2012 [anexo] art. 54 n.ºs 4, 5, 6 (vigor 2021-01-08). Required items for AM: traffic
(without motorway) and the five manoeuvres of n.º 6. -/
def amItems : List Item := [.traffic, .overtake, .standMove, .start, .uTurn, .hillStart, .park]

/-- Source: DL 138/2012 [anexo] art. 54 n.ºs 2, 4 (vigor 2021-01-08). Required items for A1/A2/A beyond the
blocks: traffic, motorway if on the route, overtaking. -/
def aTrafficItems (motorwayOnRoute : Bool) : List Item :=
  [.traffic, .overtake] ++ (if motorwayOnRoute then [.motorway] else [])

/-- Source: DL 138/2012 [anexo] art. 55 n.ºs 2, 4 (vigor 2014-03-19). Required items for B1/B. -/
def bItems (motorwayOnRoute : Bool) : List Item :=
  [.start, .reverseTurn, .serviceBrake, .hillStart, .reverseCorner, .gearDown, .parkBays, .traffic, .overtake,
   .ecoDriving] ++ (if motorwayOnRoute then [.motorway] else [])

/-- Source: DL 138/2012 [anexo] art. 56 n.ºs 2, 4 (vigor 2014-03-19). Required items for BE (and, adapted, the
specific test of art. 21 n.º 3): those of 55 n.º 4 and the six of 56 n.º 2. -/
def beItems (motorwayOnRoute : Bool) : List Item :=
  [.traffic, .overtake, .ecoDriving] ++ (if motorwayOnRoute then [.motorway] else []) ++
  [.serviceBrake, .hillStart, .reverseCorner, .gearDown, .loadPark, .coupleTrailer]

/-- AM manoeuvres are drawn from the A pool (54 n.º 6 ⊆ n.º 3) and never include the motorway. -/
theorem am_items_from_pool : (amItems.filter (· ≠ .traffic) |>.filter (· ≠ .overtake)).all (aBlockPool.contains ·)
    ∧ ¬ amItems.contains .motorway := by decide

/-- The motorway item can appear only for categories whose routes may include a motorway (53 n.º 9). -/
theorem b1_no_motorway : motorwayAllowedOnRoute .B1 = false ∧ (bItems false).contains .motorway = false := by
  decide

/-! ## Article 62 -/

/-- Source: DL 138/2012 [anexo] art. 62 n.º 1 a), b) (vigor 2021-01-08). Windows for the compulsory exchange:
the six months before expiry; or, when valid until 65 or undated, the six months before the 50th,
60th and 65th birthdays. The months are counted back (DL 47344/1966 [anexo] art. 279 c), vigor
1900-01-01). -/
def exchangeWindow (birth : Date) (expiry : Option Date) (until65 : Bool) (t : Date) : Bool :=
  let win (e : Date) := decide (mesesAntes e 6 ≤ t ∧ t ≤ e)
  let bday (n : Nat) := addMonths birth (12 * n)
  match expiry, until65 with
  | some e, false => win e
  | _, _ => win (bday 50) || win (bday 60) || win (bday 65)

/-- The window for an expiry on 31 August opens on 28 February. -/
example :
    exchangeWindow ⟨1990, 1, 1⟩ (some ⟨2026, 8, 31⟩) false ⟨2026, 2, 28⟩ = true ∧
    exchangeWindow ⟨1990, 1, 1⟩ (some ⟨2026, 8, 31⟩) false ⟨2026, 2, 27⟩ = false := by decide

/-- Source: DL 138/2012 [anexo] art. 62 n.º 1 c)-f), n.º 3 (vigor 2021-01-08). Other grounds for the exchange:
on request, loss or deterioration, or revalidation / replacement of a carta held. Agricultural licences: only
a)-d). -/
def exchangeAllowed (agricultural inWindow onRequest lostOrDamaged revalidatingCarta : Bool) : Bool :=
  inWindow || onRequest || lostOrDamaged || (!agricultural && revalidatingCarta)

/-- Source: DL 138/2012 [anexo] art. 62 n.º 7 (vigor 2021-01-08). The guia de substituição is valid for 15 working
days. -/
def guiaValidUntil (C : Cal) (issueDay : Nat) : Nat := addC C.biz issueDay 15

/-- Source: DL 138/2012 [anexo] art. 62 n.º 8 (vigor 2021-01-08). Driving with a lapsed licence or guia: coima of
120 € to 600 € (cents), unless a heavier penalty applies. -/
def lapsedLicenceCoima (heavierPenalty : Bool) : Option (Cents × Cents) :=
  if heavierPenalty then none else some (12000, 60000)

theorem coima_ratio_five : lapsedLicenceCoima false = some (12000, 5 * 12000) := by decide

end Law.Acts.DL_138_2012.P020
