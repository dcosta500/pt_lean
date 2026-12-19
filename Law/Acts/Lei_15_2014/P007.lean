import Law.Common

/-!
# Lei 15/2014 (direitos e deveres do utente dos serviços de saúde), batch 007

## Articles formalized
* [corpo] 4-A: priority of attendance for persons with disability or incapacity ≥ 60 %, among users with clinical
  pictures of identical severity and complexity; not for in-person attendance by prior appointment (n.º 2).
* [corpo] 12: right to a companion in SNS services: one designated person (n.º 1 a)); pregnant women up to three, in
  alternation, never more than one at the same time (n.º 1 b)); labour (n.º 2); participation in pregnancy care
  (n.º 3); waivable companion in pregnancy care (n.º 4); family accompaniment of the listed categories (n.º 5) and of
  young people who turn 18 during the stay (n.º 6).
* [corpo] 15-C n.º 2: family doctor, or failing that priority access to care, for the pregnant woman.
* [corpo] 15-D: the mandatory components of the birth-preparation courses (multidisciplinary team, theory and
  practice, visit to the birth unit, birth plan presented to the birth team) separated from the merely preferential
  ones (primary care, after working hours, birth plan by 32 weeks of gestation).
* [corpo] 19: permanent accompaniment of a child in hospital (n.º 1), designation or waiver from age > 16 (n.º 2),
  gratuity and information at admission (n.º 3), written limitation for communicable disease (n.º 4).
* [corpo] 23: free meal for the companion (exemption from taxa moderadora, six hours per day, one of a)-e)).
* [corpo] 27 n.º 1: the information duties a)-e) and the annual report by 31 March (f)).
* [corpo] 30 n.º 1: ministerial report to the Assembleia da República by 31 May on the previous year.

## Modelling choices and readings
* 4-A: "igual ou superior a 60 %" is `pct ≥ 60` (whole percent). "Gravidade e complexidade idênticas" is a judgment
  input. The rule only orders users of the same clinical picture; it says nothing between different pictures.
* 12 n.º 1 b): "até três pessoas ... não podendo permanecer em simultâneo mais do que uma": a pregnant woman's list
  has ≤ 3 names and at most one is present at any time; everyone else has a list of one.
* 12 n.º 2 ("qualquer pessoa por si escolhida") is read as a free choice of the person, not limited to the
  designated list; the simultaneity cap of n.º 1 b) is kept (the text does not lift it).
* 19 n.º 1 "até aos 18 anos" is read either as age < 18 (A) or age ≤ 18 (B); `child_age_readings_differ` gives the
  only case where they differ (age 18). Under (A), art. 12 n.º 6 still covers the youth who turns 18 during the stay
  (`turning_18_still_accompanied`), so the gap is closed by the same act.
* 23: "se permanecer na instituição seis horas por dia" is `hours ≥ 6`; b) "até 48 horas depois da intervenção" is
  `hoursSinceSurgery ≤ 48`; e) "distância superior a 30 km" is `km > 30` (strict). Distance in whole km.
* 27 f) and 30 n.º 1: deadlines are inclusive dates in the reporting year; art. 30 reports on the year before.

## Notes (not findings)
* 19 n.º 2 says "sem prejuízo da aplicação do artigo 23.º", which is the meals article; read literally it only keeps
  the meals rule applicable to the designated companion, so it changes no rule.
* 27 n.º 1 c) and d) refer back to "alínea b)"/"alínea anterior" for the content of the information; modelled as
  the same duty triggered by referral.
* 15-C n.º 1, 3-9, 15-D n.º 1, 6, 7, 27 n.º 2-3 and 30 n.º 2 are programmatic or organisational duties with no
  decidable condition; they are cited only where a definition encodes them.

## Findings
none.
-/

namespace Law.Acts.Lei_15_2014.P007

open Law

/-! ## Art. 4-A — priority of attendance -/

/-- A user waiting for attendance. -/
structure Waiting where
  /-- Certified degree of disability or incapacity, in whole percent. -/
  disabilityPct : Nat
  deriving Repr

/-- Source: Lei 15/2014 [corpo] art. 4-A n.º 1 (vigor 2017-04-21). Disability/incapacity of at least 60 %. -/
def priorityThresholdPct : Nat := 60

/-- Source: Lei 15/2014 [corpo] art. 4-A n.º 1 (vigor 2017-04-21). `a` must be attended before `b`: same clinical
severity and complexity (judgment input), `a` ≥ 60 %, `b` below 60 %, and (n.º 2) not an in-person attendance by
prior appointment. -/
def mustPrecede (sameClinicalPicture byAppointment : Bool) (a b : Waiting) : Bool :=
  sameClinicalPicture && !byAppointment &&
    decide (a.disabilityPct ≥ priorityThresholdPct) && decide (b.disabilityPct < priorityThresholdPct)

/-- The ordering is never symmetric: two users cannot each have to precede the other. -/
theorem mustPrecede_asymm (s p : Bool) (a b : Waiting) :
    ¬ (mustPrecede s p a b = true ∧ mustPrecede s p b a = true) := by
  unfold mustPrecede priorityThresholdPct
  cases s <;> cases p <;> simp <;> omega

/-- Cliff at 60 %: 59 % gives no priority, 60 % does (same picture, no appointment). -/
theorem priority_cliff_at_60 :
    mustPrecede true false ⟨60⟩ ⟨0⟩ = true ∧ mustPrecede true false ⟨59⟩ ⟨0⟩ = false := by decide

/-- n.º 2: with a prior appointment the priority never applies. -/
theorem appointment_excludes_priority (s : Bool) (a b : Waiting) :
    mustPrecede s true a b = false := by
  simp [mustPrecede]

/-! ## Art. 12 — right to a companion -/

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 1 a)-b) (vigor 2026-05-09). Maximum number of designated companions:
three for a pregnant woman (in alternation), one for everyone else. -/
def maxDesignated (pregnant : Bool) : Nat := if pregnant then 3 else 1

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 1 b) (vigor 2026-05-09). Never more than one companion present at the
same time (for the pregnant woman expressly; for others it follows from a list of one). -/
def maxSimultaneous : Nat := 1

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 1 (vigor 2026-05-09). A designation (`listed` names, `present` of them at
the bedside now) is admissible in SNS services; the information must be given at admission (a)). -/
def companionAdmissible (pregnant informedAtAdmission : Bool) (listed present : Nat) : Bool :=
  informedAtAdmission && decide (listed ≤ maxDesignated pregnant) && decide (present ≤ listed)
    && decide (present ≤ maxSimultaneous)

/-- The simultaneity cap binds: a pregnant woman with three companions still has at most one present. -/
theorem pregnant_three_listed_one_present (i : Bool) (l p : Nat) :
    companionAdmissible true i l p = true → l ≤ 3 ∧ p ≤ 1 := by
  unfold companionAdmissible maxDesignated maxSimultaneous
  cases i <;> simp <;> omega

/-- Situations of art. 12 n.º 2-6. -/
structure CareSituation where
  pregnant : Bool
  hospitalised : Bool
  inLabour : Bool
  inPregnancyCare : Bool
  /-- The pregnant woman has waived accompaniment in pregnancy care (n.º 4: at any time, also during labour). -/
  waived : Bool
  isChild : Bool
  disabled : Bool
  dependent : Bool
  incurableAdvancedOrEndOfLife : Bool
  /-- A young patient who turned 18 during the current hospital stay (n.º 6). -/
  turned18DuringStay : Bool
  /-- Period agreed between paediatric and adult services is still running (n.º 6, judgment input). -/
  withinAgreedPeriod : Bool
  deriving Repr

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 2 (vigor 2026-05-09). Hospitalised pregnant woman: companion of her
choice in all phases of labour (unless waived, n.º 4). -/
def labourCompanion (c : CareSituation) : Bool :=
  c.pregnant && c.hospitalised && c.inLabour && !c.waived

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 4 (vigor 2026-05-09). Companion of her choice in pregnancy care,
waivable at any moment, including during labour. -/
def pregnancyCareCompanion (c : CareSituation) : Bool :=
  c.pregnant && c.inPregnancyCare && !c.waived

/-- Who may take part in pregnancy care under n.º 3. -/
inductive Participant | pregnantWoman | father | otherMother | referencePerson | other
  deriving DecidableEq, Repr

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 3 (vigor 2026-05-09). The pregnant woman, the father, the other mother
or the reference person have the right to take part in pregnancy care. -/
def mayParticipate : Participant → Bool
  | .other => false
  | _ => true

/-- Source: Lei 15/2014 [corpo] art. 12 n.º 5-6 (vigor 2026-05-09). Right to family accompaniment in hospital:
hospitalised children, persons with disability, dependent persons, persons with advanced incurable disease or at end
of life, and young people who turn 18 during the stay, for the agreed period. -/
def familyAccompaniment (c : CareSituation) : Bool :=
  (c.hospitalised && c.isChild) || c.disabled || c.dependent || c.incurableAdvancedOrEndOfLife
    || (c.hospitalised && c.turned18DuringStay && c.withinAgreedPeriod)

/-- n.º 4: a waiver removes both the labour and the pregnancy-care companion rights at once. -/
theorem waiver_removes_labour_and_care (c : CareSituation) (h : c.waived = true) :
    labourCompanion c = false ∧ pregnancyCareCompanion c = false := by
  simp [labourCompanion, pregnancyCareCompanion, h]

/-! ## Art. 15-C n.º 2 — family doctor or priority access -/

/-- What the services must assure to the pregnant woman. -/
inductive PregnancyAccess | familyDoctor | priorityAccess
  deriving DecidableEq, Repr

/-- Source: Lei 15/2014 [corpo] art. 15-C n.º 2 (vigor 1900-01-01). A family doctor; only if that is not possible,
priority access to care. -/
def pregnancyAccess (familyDoctorPossible : Bool) : PregnancyAccess :=
  if familyDoctorPossible then .familyDoctor else .priorityAccess

/-- Source: Lei 15/2014 [corpo] art. 15-C n.º 3 (vigor 1900-01-01). Translation must be assured, if possible, when
the pregnant woman does not understand or has manifest difficulty with Portuguese. -/
def translationDue (languageDifficulty possible : Bool) : Bool := languageDifficulty && possible

/-! ## Art. 15-D — birth-preparation courses -/

/-- Features of a course as delivered. -/
structure Course where
  multidisciplinaryTeam : Bool
  theoretical : Bool
  practical : Bool
  visitToBirthUnit : Bool
  birthPlanDiscussedWithBirthTeam : Bool
  inPrimaryCare : Bool
  afterWorkingHours : Bool
  /-- Gestational week at which the birth-plan support was given. -/
  birthPlanWeek : Nat
  deriving Repr

/-- Source: Lei 15/2014 [corpo] art. 15-D n.º 3 (vigor 1900-01-01). Preferably up to 32 weeks of gestation. -/
def birthPlanPreferredWeek : Nat := 32

/-- Source: Lei 15/2014 [corpo] art. 15-D n.º 2, 4, 5 (vigor 1900-01-01). Mandatory components ("devem"):
multidisciplinary team, theory and practice, visit to the expected birth unit, birth plan presented and discussed
with that unit's team. -/
def courseMandatoryMet (c : Course) : Bool :=
  c.multidisciplinaryTeam && c.theoretical && c.practical && c.visitToBirthUnit && c.birthPlanDiscussedWithBirthTeam

/-- Source: Lei 15/2014 [corpo] art. 15-D n.º 2-3 (vigor 1900-01-01). Preferential features ("preferencialmente"):
primary care, after working hours, birth plan by week 32. Failing them is not a breach. -/
def coursePreferencesMet (c : Course) : Bool :=
  c.inPrimaryCare && c.afterWorkingHours && decide (c.birthPlanWeek ≤ birthPlanPreferredWeek)

/-- A late birth plan (after week 32) never makes an otherwise complete course non-compliant. -/
theorem late_birth_plan_not_breach (c : Course) (h : courseMandatoryMet c = true) :
    courseMandatoryMet { c with birthPlanWeek := c.birthPlanWeek + 10 } = true := by
  simpa [courseMandatoryMet] using h

/-! ## Art. 19 — family accompaniment of a hospitalised child -/

/-- Readings of "criança com idade até aos 18 anos". -/
inductive ChildReading | belowEighteen | uptoEighteenInclusive
  deriving DecidableEq, Repr

/-- Source: Lei 15/2014 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Right to permanent accompaniment by father and
mother or their substitute, for a hospitalised child "até aos 18 anos" (reading-dependent). -/
def childAccompanied (r : ChildReading) (hospitalised : Bool) (age : Nat) : Bool :=
  hospitalised && match r with
    | .belowEighteen => decide (age < 18)
    | .uptoEighteenInclusive => decide (age ≤ 18)

/-- The two readings differ exactly at age 18. -/
theorem child_age_readings_differ (age : Nat) :
    childAccompanied .belowEighteen true age ≠ childAccompanied .uptoEighteenInclusive true age ↔ age = 18 := by
  simp [childAccompanied]
  omega

/-- Under the strict reading the youth who turns 18 during the stay loses art. 19 n.º 1, but art. 12 n.º 6 keeps
family accompaniment for the agreed period. -/
theorem turning_18_still_accompanied (c : CareSituation)
    (h1 : c.hospitalised = true) (h2 : c.turned18DuringStay = true) (h3 : c.withinAgreedPeriod = true) :
    childAccompanied .belowEighteen true 18 = false ∧ familyAccompaniment c = true := by
  simp [childAccompanied, familyAccompaniment, h1, h2, h3]

/-- Source: Lei 15/2014 [corpo] art. 19 n.º 2 (vigor 1900-01-01). A child older than 16 may designate the companion
or waive one. -/
def childMayDesignateOrWaive (age : Nat) : Bool := decide (age > 16)

/-- Source: Lei 15/2014 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The right may cease or be limited only for a
communicable disease whose contact is a public-health risk, on written indication of the responsible clinician. -/
def accompanimentMayBeLimited (communicable publicHealthRisk writtenClinicalIndication : Bool) : Bool :=
  communicable && publicHealthRisk && writtenClinicalIndication

/-- Source: Lei 15/2014 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Accompaniment is free: the establishment may
charge nothing. -/
def accompanimentFee : Cents := 0

/-- Under the strict reading only a 17-year-old both holds the n.º 1 right and may choose under n.º 2. -/
theorem designation_window (age : Nat) :
    (childAccompanied .belowEighteen true age && childMayDesignateOrWaive age) = true ↔ age = 17 := by
  simp [childAccompanied, childMayDesignateOrWaive]
  omega

/-- Without the written indication the right cannot be limited, whatever the disease. -/
theorem no_limit_without_writing (c r : Bool) : accompanimentMayBeLimited c r false = false := by
  simp [accompanimentMayBeLimited]

/-! ## Art. 23 — free meals for the companion -/

/-- Facts relevant to art. 23. -/
structure MealCase where
  companionExemptFromTaxaModeradora : Bool
  hoursPerDay : Nat
  lifeThreatening : Bool
  postOperative : Bool
  hoursSinceSurgery : Nat
  companionIsBreastfeedingMother : Bool
  isolatedOnMedicalGrounds : Bool
  distanceKm : Nat
  deriving Repr

/-- Source: Lei 15/2014 [corpo] art. 23 (vigor 1900-01-01). Minimum stay of six hours per day. -/
def minHoursPerDay : Nat := 6
/-- Source: Lei 15/2014 [corpo] art. 23 b) (vigor 1900-01-01). Post-operative period up to 48 hours. -/
def postOpHours : Nat := 48
/-- Source: Lei 15/2014 [corpo] art. 23 e) (vigor 1900-01-01). Residence more than 30 km away. -/
def distanceKmThreshold : Nat := 30

/-- Source: Lei 15/2014 [corpo] art. 23 a)-e) (vigor 1900-01-01). At least one of the five conditions. -/
def mealCondition (m : MealCase) : Bool :=
  m.lifeThreatening || (m.postOperative && decide (m.hoursSinceSurgery ≤ postOpHours))
    || m.companionIsBreastfeedingMother || m.isolatedOnMedicalGrounds || decide (m.distanceKm > distanceKmThreshold)

/-- Source: Lei 15/2014 [corpo] art. 23 (vigor 1900-01-01). Free meal: exempt from taxa moderadora, stays six hours
per day, and one of a)-e). -/
def freeMeal (m : MealCase) : Bool :=
  m.companionExemptFromTaxaModeradora && decide (m.hoursPerDay ≥ minHoursPerDay) && mealCondition m

/-- The exemption is a hard gate: no combination of conditions gives a free meal to a non-exempt companion. -/
theorem nonexempt_never_free (m : MealCase) (h : m.companionExemptFromTaxaModeradora = false) :
    freeMeal m = false := by
  simp [freeMeal, h]

/-- Distance cliff: exactly 30 km does not qualify, 31 km does (all else absent). -/
theorem distance_cliff :
    freeMeal ⟨true, 6, false, false, 0, false, false, 30⟩ = false ∧
    freeMeal ⟨true, 6, false, false, 0, false, false, 31⟩ = true := by decide

/-- Post-operative cliff: 48 hours after the intervention still qualifies, 49 hours does not. -/
theorem postop_cliff :
    freeMeal ⟨true, 6, false, true, 48, false, false, 0⟩ = true ∧
    freeMeal ⟨true, 6, false, true, 49, false, false, 0⟩ = false := by decide

/-! ## Art. 27 and 30 — information and reporting -/

/-- Duties of SNS and convencionado establishments under art. 27 n.º 1 a)-e). -/
structure InfoDuties where
  postedTMRG : Bool
  informedAtBooking : Bool
  /-- Referral within the SNS happened / the user was informed of the TMRG at the reference establishment. -/
  snsReferral : Bool
  informedOnSnsReferral : Bool
  /-- Referral to the private sector because SNS capacity was exhausted / the user was informed. -/
  privateReferral : Bool
  informedOnPrivateReferral : Bool
  websiteUpToDate : Bool
  deriving Repr

/-- Source: Lei 15/2014 [corpo] art. 27 n.º 1 a)-e) (vigor 2017-04-21). Posting of the guaranteed maximum response
times, information at booking, information on each SNS or private-sector referral, updated website. -/
def infoDutiesMet (d : InfoDuties) : Bool :=
  d.postedTMRG && d.informedAtBooking && (!d.snsReferral || d.informedOnSnsReferral)
    && (!d.privateReferral || d.informedOnPrivateReferral) && d.websiteUpToDate

/-- Source: Lei 15/2014 [corpo] art. 27 n.º 1 f) (vigor 2017-04-21). The establishment's annual access report is
due by 31 March of each year. -/
def establishmentReportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: Lei 15/2014 [corpo] art. 27 n.º 1 f) (vigor 2017-04-21). Report published on time. -/
def establishmentReportOnTime (year : Nat) (published : Date) : Bool :=
  decide (published ≤ establishmentReportDeadline year)

/-- Source: Lei 15/2014 [corpo] art. 30 n.º 1 (vigor 1900-01-01). The minister's report to the Assembleia da
República, on the previous year, is due by 31 May. -/
def ministerialReportDeadline (year : Nat) : Date := ⟨year, 5, 31⟩

/-- Source: Lei 15/2014 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Year covered by the report presented in `year`. -/
def ministerialReportCovers (year : Nat) : Nat := year - 1

/-- Source: Lei 15/2014 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Report presented on time. -/
def ministerialReportOnTime (year : Nat) (presented : Date) : Bool :=
  decide (presented ≤ ministerialReportDeadline year)

/-- Every establishment report due under art. 27 f) falls two months before the ministerial report of the same
year, so the latter can rely on the former. -/
theorem establishment_reports_precede_ministerial (year : Nat) :
    establishmentReportDeadline year < ministerialReportDeadline year := by
  show year * 10000 + 3 * 100 + 31 < year * 10000 + 5 * 100 + 31
  omega

/-- An establishment report on time is necessarily before the ministerial deadline. -/
theorem on_time_establishment_before_ministerial (year : Nat) (p : Date)
    (h : establishmentReportOnTime year p = true) : ministerialReportOnTime year p = true := by
  simp only [establishmentReportOnTime, ministerialReportOnTime, decide_eq_true_eq] at *
  show p.key ≤ year * 10000 + 5 * 100 + 31
  have : p.key ≤ year * 10000 + 3 * 100 + 31 := h
  omega

end Law.Acts.Lei_15_2014.P007
