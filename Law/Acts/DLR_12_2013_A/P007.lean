import Law.Common

/-!
# DLR 12/2013/A batch 007 — Azores student statute (Estatuto do Aluno, anexo): enrolment age
limits, school-activity exemptions, absences, disciplinary measures and procedure

## Articles formalized (text read from `data/dre.sqlite3`)
* `[anexo] art. 8`: age limits for enrolment in basic (18) and secondary (21) education with the
  continuity exception, the ban on a 4th attempt at 18+, the 25-year limit for the first year of a
  professional course and its exceptional authorisation, preference for compulsory-schooling
  pupils, vacancy condition for secondary-course holders, scope from 2012/2013
  (`basicEnrolAllowed`, `secondaryEnrolAllowed`, `secondaryAttemptAllowed`,
  `professionalEnrolAllowed`, `newCourseAllowed`, `selectionPrefers`, `coveredFromYear`).
* `[anexo] art. 28`: exemptions from school activity for the four listed purposes, capped at 10
  effective lesson days per school year unless exceptionally authorised (`dispensaAllowed`).
* `[anexo] art. 30`: the 14 grounds of justified absence with their conditions, the 5-working-day
  split between guardian/adult-student and medical declaration, isolation absences not counted,
  summative-assessment absences (`absenceJustified`, `illnessDeclOk`, `absenceCounts`,
  `summativeAbsenceJustified`).
* `[anexo] art. 31`: who justifies, the deadline (before, or by the 5.º class day after), the
  5/3/2 working-day chain of refusal, appeal and decision (`justifier`, `justificationOnTime`,
  `art31ChainOnTime`).
* `[anexo] art. 32`: grounds of unjustified absence, late acceptance by the executive council,
  5-working-day communication (`absenceUnjustified`, `unjustifiedNoticeOnTime`).
* `[anexo] art. 33`: limits of unjustified absences per level, the half-limit alert, the CPCJ
  referral (`absenceLimit`, `limitExceeded`, `halfLimitAlert`, `cpcjReferral`).
* `[anexo] art. 36`: duty to report and the 3-working-day participation to the council, written
  teacher reports presumed true (`participationDue`, `participationOnTime`, `presumedTrue`).
* `[anexo] art. 40`: preventive and integration measures, competence, conditions of the exit
  order and the 16-year regime, cap of measure d) at one teaching period, parent notice,
  non-compliance with c) (`preventiveCompetent`, `exitOrderLawful`, ...).
* `[anexo] art. 41`: sanctions, bands of suspension (1–3 / 4–10 working days), competence, need of
  a disciplinary procedure, age floors and the transfer safeguard, retention on expulsion
  (`Sanction`, `sanctionCompetent`, `requiresProcedure`, `sanctionAgeEligible`, ...).
* `[anexo] art. 43`: procedure timeline (2 wd instauration, same-day instructor notice, 5 wd
  instruction, 1 wd convocation, 2 wd report, 1 wd copy, 2 wd transfer communication)
  (`ProcTimeline`, `art43OnTime`).
* `[anexo] art. 44`: recognition of facts instead of instruction (age 12+, on request, within the
  2 working days after appointment, never earlier than 24 h after the facts; validity by
  signatures) (`recognitionAudienceOk`, `recognitionValid`).
* `[anexo] art. 45`: preventive suspension (grounds, ≤ 10 wd), justification of its absences and
  deduction from suspension sanctions (`preventiveSuspensionOk`, `preventiveAbsencesJustified`,
  `remainingSuspension`).
* `[anexo] art. 46`: decision deadlines 2 wd / 5 wd (transfer), suspension of execution except for
  transfer, 2-wd notification (`decisionOnTime`, `executionSuspendable`, `decisionNoticeOnTime`).
* `[anexo] art. 48`: hierarchical appeal 5 wd, forwarding 2 wd, suspensive effect only for
  suspension/transfer/expulsion, return of the ruling 5 wd (`appealOnTime`, `suspensiveEffect`).
* `[anexo] art. 49`: class transfer of an aggressor after a suspension of more than 4 working days,
  5-wd decision, the only two lawful refusal grounds (`classTransferRequestable`, `refusalLawful`).
* `[anexo] art. 54`: crimes reported to the CPCJ (under 12) or to the Public Prosecutor/police
  (12 or over) (`crimeReportee`).

## Modelling choices and readings
* Ages are completed years at the relevant date (start of the school year for art. 8). "Atingido
  os 18 anos", "perfeito 21 anos", "igual ou superior a vinte e cinco anos" become `18 ≤ age`,
  `21 ≤ age`, `25 ≤ age`; "idade superior a vinte cinco anos" (art. 8 n.º 10) becomes `25 < age`.
  "Maior de 16 anos" (art. 40 n.º 5) and "maior de 12 anos" (art. 44 n.º 1) are read as having
  completed 16 / 12 years (the usual meaning of "maior de N anos"); "idade não inferior a 10 anos"
  and "igual ou superior a 10 anos" as `10 ≤ age`. "Maior de idade" is `18 ≤ age`.
* Working days ("dias úteis") and class days ("dia de aulas") are counted as indices on a working-day
  / class-day axis (`Nat`); the act gives no calendar, so a deadline of n days from day `s` is met by
  any act on day `≤ s + n`. "Previamente" is a strictly earlier class day.
* Judgment conditions ("comprovadamente", "atendível", "absolutamente necessário", "grave
  constrangimento", council's exceptional authorisations) are `Bool` inputs. The legal mourning
  period of art. 30 n.º 1 c) and the regulation-based limit of art. 33 n.º 1 d) are parameters.
* School years are named by their starting calendar year (`2012` = 2012/2013).
* Art. 30 n.º 1 a): for an impediment of at most 5 working days a medical declaration is also
  accepted (the stronger proof); the text names only the guardian / adult student.

## Findings
* Art. 8 n.os 5 and 10 (depends on the reading): n.º 5 bars from the first year of a professional
  course anyone «com idade igual ou superior a vinte e cinco anos», but the exceptional
  authorisation of n.º 10 covers only «formandos que tenham idade superior a vinte cinco anos». If
  age is counted in completed years, a candidate aged 25 is barred and cannot be authorised, while
  one aged 26 can (`professional_gap_at_25`). If age is continuous, whoever has passed the 25th
  birthday is already older than 25 and can be authorised, and the gap shrinks to the birthday
  itself. `professionalEnrolAllowed` encodes the first reading; no definition encodes the second.
* `expulsion_no_age_floor`: depends on the reading. Art. 41 asks for «idade não inferior a 10 anos»
  for suspension (n.º 3) and «idade igual ou superior a 10 anos» for transfer (n.º 8), but expulsion
  (n.os 9–10), the gravest measure, carries no age floor anywhere in the act (searched: "expulsão"
  appears only in arts. 41 and 48). N.º 10 defines expulsion as «proibição do acesso ao espaço
  escolar» and «retenção do aluno, desde que não abrangido pela escolaridade obrigatória».
  - The proviso of n.º 10 limits only the retention, and the floors of n.os 3 and 8 are specific to
    those measures: a pupil under 10 can be expelled but not suspended or transferred.
  - The proviso limits the expulsion itself to pupils who are no longer in compulsory schooling. If
    pupils under 10 are always in it, no age floor is needed. No defect. No theorem encodes this
    reading.

## Notes (not findings)
* Art. 8 n.º 10 opens "Sem prejuízo do previsto no n.º 5" although it derogates from n.º 5.
* Art. 8 n.º 4 binds even when the n.º 3 exception applies: at 18+ a 4th attempt is never allowed
  (`fourth_attempt_never_at_18`); n.º 5 does not limit 2nd/3rd-year enrolment (n.º 6,
  `professional_later_years_unrestricted`).
* Art. 49 requires a suspension "superior a quatro dias úteis": the lowest band-c) suspension
  (4 days) does not qualify (`four_day_suspension_no_class_transfer`).
* Art. 45 n.º 4 justifies preventive-suspension absences whenever suspension is not the final
  measure, so also when transfer or expulsion follows; n.º 5 deduction can absorb a whole
  suspension (`preventive_can_absorb`).
* Art. 40 n.º 6 + art. 32 n.º 1 d): an exit order always yields an unjustified absence
  (`exit_order_absence_unjustified`).
* Art. 33 n.º 2: for a weekly load of w lessons the alert falls exactly at w unjustified absences
  (`half_alert_at_weekly_load`); the alert always precedes excess (`excess_implies_alert`).

## Left out
The content of the internal regulation (art. 28 n.º 3, art. 40 n.º 12), the civil/criminal liability
assessment of art. 54 n.os 1 and 3, and the minutes/report contents of arts. 43 n.os 9–10 and 44 n.º 5
(kept as labels only).
-/

namespace Law.Acts.DLR_12_2013_A.P007

open Law

/-! ## Art. 8 — enrolment limits -/

/-- A candidate at the start of the school year in which enrolment is sought. -/
structure Candidate where
  /-- completed years at the start of the school year -/
  age : Nat
  /-- "tenham transitado de ano de escolaridade" -/
  passedYear : Bool
  /-- interrupted studies in the last school year -/
  interrupted : Bool
  deriving Repr

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 2 (vigor 2018-01-01). Continuity exception: passed the year without interrupting studies. -/
def continuity (c : Candidate) : Bool := c.passedYear && !c.interrupted

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 1 (vigor 2018-01-01). Basic-education enrolment barred at 18+, save the n.º 2 exception. -/
def basicEnrolAllowed (c : Candidate) : Bool := decide (c.age < 18) || continuity c

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 3 (vigor 2018-01-01). Secondary-subject enrolment barred at 21+, save the same exception. -/
def secondaryEnrolAllowed (c : Candidate) : Bool := decide (c.age < 21) || continuity c

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 4 (vigor 2018-01-01). At 18+ a 4th attempt at the same subject/year/modality is never allowed. -/
def secondaryAttemptAllowed (c : Candidate) (attempt : Nat) : Bool :=
  secondaryEnrolAllowed c && !(decide (18 ≤ c.age) && decide (4 ≤ attempt))

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 5 (vigor 2018-01-01). Professional course: under 25 at the start of the year,
only for first-year enrolment (n.º 6), unless exceptionally authorised for over-25s (n.º 10). -/
def professionalEnrolAllowed (age : Nat) (firstYear authorised : Bool) : Bool :=
  !firstYear || decide (age < 25) || (decide (25 < age) && authorised)

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 8 (vigor 2018-01-01). Holders of a secondary course enrol in a new course only if a vacancy remains. -/
def newCourseAllowed (holdsSecondary vacancyAfterDistribution : Bool) : Bool :=
  !holdsSecondary || vacancyAfterDistribution

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 7 (vigor 2018-01-01). Selection preference for pupils under compulsory schooling. -/
def selectionPrefers (aCompulsory bCompulsory : Bool) : Bool := aCompulsory && !bCompulsory

/-- Source: DLR 12/2013/A [anexo] art. 8 n.º 9 (vigor 2018-01-01). Courses begun from 2012/2013 fall under the statute. -/
def coveredFromYear (courseStartYear : Nat) : Bool := decide (2012 ≤ courseStartYear)

theorem basic_age_cliff :
    basicEnrolAllowed ⟨17, false, true⟩ = true ∧ basicEnrolAllowed ⟨18, false, true⟩ = false := by decide

theorem fourth_attempt_never_at_18 (c : Candidate) (h : 18 ≤ c.age) (n : Nat) (hn : 4 ≤ n) :
    secondaryAttemptAllowed c n = false := by
  simp [secondaryAttemptAllowed, h, hn]

/-- Finding (depends on the reading): if age is counted in completed years, at 25 the first year of
a professional course is closed and cannot be authorised under art. 8 n.º 10, whereas at 26 it can.
If age is continuous, that only happens on the 25th birthday itself. -/
theorem professional_gap_at_25 :
    (∀ auth, professionalEnrolAllowed 25 true auth = false) ∧
    professionalEnrolAllowed 26 true true = true := by decide

theorem professional_later_years_unrestricted (age : Nat) (auth : Bool) :
    professionalEnrolAllowed age false auth = true := by simp [professionalEnrolAllowed]

/-! ## Art. 28 — exemptions from school activity -/

inductive DispensaPurpose
  | culturalSportsPublicInterest | studyVisit | highCompetitionSport | relevantEvent
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 28 n.º 2 (vigor 1900-01-01). Exemption for a listed purpose (n.º 1); total per school year
at most 10 effective lesson days unless exceptionally authorised. -/
def dispensaAllowed (purpose : Option DispensaPurpose) (daysUsed daysRequested : Nat)
    (exceptionalAuth : Bool) : Bool :=
  purpose.isSome && (decide (daysUsed + daysRequested ≤ 10) || exceptionalAuth)

/-! ## Art. 30 — justified absences -/

inductive Certifier | guardian | adultStudent | minorStudent | doctor
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 30 n.º 1 a) (vigor 1900-01-01). Illness: guardian or adult student up to 5 working days,
doctor beyond; a single declaration covers a chronic/recurrent illness. -/
def illnessDeclOk (impedimentDays : Nat) (by_ : Certifier) (chronicDeclOnFile : Bool) : Bool :=
  chronicDeclOnFile ||
  (if impedimentDays ≤ 5 then by_ == .guardian || by_ == .adultStudent || by_ == .doctor
   else by_ == .doctor)

inductive AbsenceGround
  | illness (impedimentDays : Nat) (by_ : Certifier) (chronicDeclOnFile : Bool)
  | isolation (healthAuthorityDecl : Bool)
  | familyDeath (dayIndex legalPeriod : Nat)
  | siblingBirth (daysAfterBirth : Nat)
  | treatment (cannotOutsideLessons : Bool)
  | familyCare (noOtherPerson : Bool)
  | prenatal
  | religion (cannotOutsideLessons commonPractice : Bool)
  | sportsCultural
  | associative
  | legalObligation (cannotOutsideLessons : Bool)
  | otherFact (notImputable deemedAtendivel : Bool)
  | regulationFact (regulationAdmits : Bool)
  | studyVisitOtherSubject
  deriving Repr

/-- Source: DLR 12/2013/A [anexo] art. 30 n.º 1 (vigor 1900-01-01). Whether an absence on the given ground is justified. -/
def absenceJustified : AbsenceGround → Bool
  | .illness d c k => illnessDeclOk d c k
  | .isolation decl => decl
  | .familyDeath i p => decide (i < p)
  | .siblingBirth k => decide (k ≤ 1)
  | .treatment b => b
  | .familyCare b => b
  | .prenatal => true
  | .religion a b => a && b
  | .sportsCultural => true
  | .associative => true
  | .legalObligation b => b
  | .otherFact a b => a || b
  | .regulationFact b => b
  | .studyVisitOtherSubject => true

/-- Source: DLR 12/2013/A [anexo] art. 30 n.º 2 (vigor 1900-01-01). Isolation absences count only for statistics and presence records. -/
def absenceCounts : AbsenceGround → Bool
  | .isolation _ => false
  | _ => true

/-- Source: DLR 12/2013/A [anexo] art. 30 n.º 3 (vigor 1900-01-01). Absence from a scheduled summative assessment: only an official
declaration justifies it, unless the executive council accepts another form (n.º 4). -/
def summativeAbsenceJustified (officialDecl councilAcceptsOther : Bool) : Bool :=
  officialDecl || councilAcceptsOther

/-! ## Art. 31 — justification procedure -/

inductive Party | parents | student | executiveCouncil | classDirector | presidentCE
  | regionalMember | teacher | nonTeaching
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 31 n.º 1 (vigor 1900-01-01). Parents/guardian justify, the student when of age. -/
def justifier (age : Nat) : Party := if 18 ≤ age then .student else .parents

/-- Source: DLR 12/2013/A [anexo] art. 31 n.º 4 (vigor 1900-01-01). In advance if foreseeable, else by the 5th class day after. -/
def justificationOnTime (foreseeable : Bool) (absenceDay submittedDay : Nat) : Bool :=
  if foreseeable then decide (submittedDay < absenceDay) else decide (submittedDay ≤ absenceDay + 5)

/-- Source: DLR 12/2013/A [anexo] art. 31 n.º 5 (vigor 1900-01-01). Refusal communicated within 5 wd; appeal within 3 wd of
knowledge (n.º 6); council decides within 2 wd of filing (n.º 7). Working-day indices. -/
def art31ChainOnTime (refusal communicated known appealed decided : Nat) : Bool :=
  decide (communicated ≤ refusal + 5) && decide (known ≥ communicated) &&
  decide (appealed ≤ known + 3) && decide (decided ≤ appealed + 2)

theorem appeal_decided_within_5_of_knowledge (r c k a d : Nat)
    (h : art31ChainOnTime r c k a d = true) : d ≤ k + 5 := by
  simp [art31ChainOnTime] at h; omega

/-! ## Art. 32 — unjustified absences -/

/-- Source: DLR 12/2013/A [anexo] art. 32 n.º 1 (vigor 1900-01-01). Unjustified: no justification, late (unless accepted late
by the council, n.º 2), refused, disciplinary exit/suspension, or art. 27 n.º 3 measure. -/
def absenceUnjustified (submitted onTime lateAccepted accepted disciplinaryExitOrSuspension
    art27n3 : Bool) : Bool :=
  !submitted || (!onTime && !lateAccepted) || !accepted || disciplinaryExitOrSuspension || art27n3

/-- Source: DLR 12/2013/A [anexo] art. 32 n.º 5 (vigor 1900-01-01). Unjustified absences notified within 5 working days. -/
def unjustifiedNoticeOnTime (fixed notified : Nat) : Bool := decide (notified ≤ fixed + 5)

theorem late_unjustified_unless_council (fore : Bool) (a s : Nat) (acc d e : Bool)
    (h : justificationOnTime fore a s = false) :
    absenceUnjustified true (justificationOnTime fore a s) false acc d e = true := by
  simp [absenceUnjustified, h]

/-! ## Art. 33 — limits -/

inductive Offer
  | firstCycle
  | subject (weeklySlots : Nat)
  | optional (weeklySessions : Nat)
  | professional (regulationLimit : Nat)
  deriving Repr

/-- Source: DLR 12/2013/A [anexo] art. 33 n.º 1 (vigor 1900-01-01). Yearly limit: 10 days (1st cycle), twice the weekly slots per
subject, twice the weekly sessions (optional), the regulation limit (professional). -/
def absenceLimit : Offer → Nat
  | .firstCycle => 10
  | .subject w => 2 * w
  | .optional s => 2 * s
  | .professional r => r

def limitExceeded (o : Offer) (n : Nat) : Bool := decide (absenceLimit o < n)

/-- Source: DLR 12/2013/A [anexo] art. 33 n.º 2 (vigor 1900-01-01). Convocation of parents/adult student at half the limit. -/
def halfLimitAlert (o : Offer) (n : Nat) : Bool := decide (absenceLimit o ≤ 2 * n)

/-- Source: DLR 12/2013/A [anexo] art. 33 n.º 3 (vigor 1900-01-01). Referral to the CPCJ if danger persists after the diligences. -/
def cpcjReferral (diligencesDone dangerPersists : Bool) : Bool := diligencesDone && dangerPersists

theorem half_alert_at_weekly_load (w n : Nat) : halfLimitAlert (.subject w) n = decide (w ≤ n) := by
  simp [halfLimitAlert, absenceLimit]; omega

theorem excess_implies_alert (o : Offer) (n : Nat) (h : limitExceeded o n = true) :
    halfLimitAlert o n = true := by
  simp [limitExceeded, halfLimitAlert] at *; omega

/-! ## Art. 36 — participation -/

/-- Source: DLR 12/2013/A [anexo] art. 36 n.º 1 (vigor 1900-01-01). The class director participates to the council only grave or very grave conduct. -/
def participationDue (graveOrVeryGrave : Bool) : Bool := graveOrVeryGrave

/-- Source: DLR 12/2013/A [anexo] art. 36 n.º 2 (vigor 1900-01-01). Participation within 3 working days of the communication. -/
def participationOnTime (informed participated : Nat) : Bool := decide (participated ≤ informed + 3)

/-- Source: DLR 12/2013/A [anexo] art. 36 n.º 3 (vigor 1900-01-01). Written teacher reports presumed true, rebuttable. -/
def presumedTrue (writtenByTeacher inDisciplinaryCompetence contraryProof : Bool) : Bool :=
  writtenByTeacher && inDisciplinaryCompetence && !contraryProof

/-! ## Art. 40 — preventive and integration measures -/

inductive Preventive | warning | exitOrder | integrationTasks | accessRestriction | classChange
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 3 (vigor 1900-01-01). Competence: warning by the teacher in class, also non-teaching
staff outside (n.º 3); exit order teacher only (n.º 4); c), d), e) the CE president only (n.º 10). -/
def preventiveCompetent (m : Preventive) (who : Party) (inClassroom : Bool) : Bool :=
  match m with
  | .warning => who == .teacher || (!inClassroom && who == .nonTeaching)
  | .exitOrder => who == .teacher
  | _ => who == .presidentCE

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 4 (vigor 1900-01-01). Exit order: conduct clearly impedes teaching; under 16 a supervised
space and a stay equal to the remaining activity time are both required; at 16+ the pupil goes to
the council instead (n.º 5). -/
def exitOrderLawful (age : Nat) (impedesTeaching supervisedSpace : Bool) (stay remaining : Nat) : Bool :=
  impedesTeaching && (decide (16 ≤ age) || (supervisedSpace && decide (stay = remaining)))

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 5 (vigor 1900-01-01). At 16+ the pupil reports immediately to the executive council. -/
def exitDestination (age : Nat) : String := if 16 ≤ age then "conselho executivo" else "espaço supervisionado"

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 11 (vigor 1900-01-01). Access restriction lasts at most one teaching period. -/
def accessRestrictionOk (durationDays periodDays : Nat) : Bool := decide (durationDays ≤ periodDays)

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 14 (vigor 1900-01-01). Preventive measures communicated to parents of a minor. -/
def preventiveParentNotice (age : Nat) : Bool := decide (age < 18)

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 15 (vigor 1900-01-01). Failure to perform integration tasks triggers a sanction. -/
def triggersSanction (m : Preventive) (complied : Bool) : Bool := m == .integrationTasks && !complied

/-- Source: DLR 12/2013/A [anexo] art. 40 n.º 6 (vigor 1900-01-01). An exit order implies an absence being marked. -/
def exitOrderMarksAbsence (m : Preventive) : Bool := m == .exitOrder

theorem exit_order_absence_unjustified (s o l a e : Bool) :
    exitOrderMarksAbsence .exitOrder = true ∧ absenceUnjustified s o l a true e = true := by
  simp [exitOrderMarksAbsence, absenceUnjustified]

/-! ## Art. 41 — sanctions -/

inductive Sanction
  | reprimand
  | suspension (days : Nat)
  | transfer
  | expulsion
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 41 n.º 1 (vigor 1900-01-01). Suspension bands: b) up to 3 working days, c) 4 to 10. -/
def sanctionWellFormed : Sanction → Bool
  | .suspension d => decide (1 ≤ d) && decide (d ≤ 10)
  | _ => true

/-- Source: DLR 12/2013/A [anexo] art. 41 n.º 2 (vigor 1900-01-01). Competence: reprimand by the teacher during activities, else
the CE president; suspension the CE president (n.os 4–5); transfer and expulsion the regional
government member (n.os 7, 9). -/
def sanctionCompetent (s : Sanction) (duringActivities : Bool) : Party :=
  match s with
  | .reprimand => if duringActivities then .teacher else .presidentCE
  | .suspension _ => .presidentCE
  | _ => .regionalMember

/-- Source: DLR 12/2013/A [anexo] art. 41 n.º 4 (vigor 1900-01-01). Suspension up to 3 days needs no procedure (hearing only);
4–10 days (n.º 5), transfer and expulsion (n.os 7, 9) follow the art. 43 procedure. -/
def requiresProcedure : Sanction → Bool
  | .reprimand => false
  | .suspension d => decide (4 ≤ d)
  | _ => true

/-- Source: DLR 12/2013/A [anexo] art. 41 n.º 3 (vigor 1900-01-01). Age floors: suspension 10+ (n.º 3), transfer 10+ and, in
compulsory schooling, another school assured (n.º 8); none stated for reprimand or expulsion. -/
def sanctionAgeEligible (s : Sanction) (age : Nat) (compulsory altSchoolAssured : Bool) : Bool :=
  match s with
  | .suspension _ => decide (10 ≤ age)
  | .transfer => decide (10 ≤ age) && (!compulsory || altSchoolAssured)
  | _ => true

/-- Source: DLR 12/2013/A [anexo] art. 41 n.º 10 (vigor 1900-01-01). Expulsion retains the pupil in the year only if not in compulsory schooling. -/
def expulsionRetains (compulsory : Bool) : Bool := !compulsory

theorem suspension_bands_partition (d : Nat) (h : sanctionWellFormed (.suspension d) = true) :
    (d ≤ 3 ∧ requiresProcedure (.suspension d) = false) ∨
    (4 ≤ d ∧ requiresProcedure (.suspension d) = true) := by
  simp [sanctionWellFormed, requiresProcedure] at *; omega

/-- Finding that depends on the reading: if the proviso of art. 41 n.º 10 («desde que não abrangido
pela escolaridade obrigatória») limits only the retention, a pupil under 10 can be expelled but
neither suspended nor transferred. If it limits the expulsion itself, no age floor is needed. -/
theorem expulsion_no_age_floor (age : Nat) (h : age < 10) (c a : Bool) (d : Nat) :
    sanctionAgeEligible .expulsion age c a = true ∧
    sanctionAgeEligible (.suspension d) age c a = false ∧
    sanctionAgeEligible .transfer age c a = false := by
  simp [sanctionAgeEligible]; omega

/-! ## Art. 43 — procedure timeline (working-day indices) -/

structure ProcTimeline where
  knowledge : Nat
  instaured : Nat
  parentsNotified : Nat
  instructorNotified : Nat
  convocation : Nat
  hearing : Nat
  instructionEnd : Nat
  report : Nat
  copyDelivered : Nat
  extensionGranted : Bool
  deriving Repr

/-- Source: DLR 12/2013/A [anexo] art. 43 n.º 1 (vigor 1900-01-01). Instauration within 2 wd of knowledge; parents notified in the
same period (n.º 3); instructor notified the same day (n.º 5); instruction within 5 wd unless
extended (n.º 6); convocation 1 wd before the hearing (n.º 7); report within 2 wd (n.º 10); copy
within 1 wd (n.º 11). -/
def art43OnTime (t : ProcTimeline) : Bool :=
  decide (t.instaured ≤ t.knowledge + 2) && decide (t.parentsNotified ≤ t.knowledge + 2) &&
  decide (t.instructorNotified = t.instaured) &&
  (t.extensionGranted || decide (t.instructionEnd ≤ t.instructorNotified + 5)) &&
  decide (t.convocation + 1 ≤ t.hearing) && decide (t.hearing ≤ t.instructionEnd) &&
  decide (t.report ≤ t.instructionEnd + 2) && decide (t.copyDelivered ≤ t.report + 1)

/-- Source: DLR 12/2013/A [anexo] art. 43 n.º 4 (vigor 1900-01-01). Minor: parents by the most expedite means (n.º 3); adult: personal notice. -/
def notificationMode (age : Nat) : String := if 18 ≤ age then "pessoal" else "meio mais expedito"

/-- Source: DLR 12/2013/A [anexo] art. 43 n.º 12 (vigor 1900-01-01). A proposed transfer is sent to the regional member within 2 wd. -/
def transferCommunicatedOnTime (report sent : Nat) : Bool := decide (sent ≤ report + 2)

/-! ## Art. 44 — recognition of the facts -/

/-- Source: DLR 12/2013/A [anexo] art. 44 n.º 1 (vigor 1900-01-01). Recognition hearing: pupil 12+, at his request, within the
2 working days after the instructor's appointment, never before 24 h after the facts. -/
def recognitionAudienceOk (age : Nat) (requested : Bool) (appointedWD hearingWD : Nat)
    (factsHour hearingHour : Nat) : Bool :=
  decide (12 ≤ age) && requested && decide (appointedWD < hearingWD) &&
  decide (hearingWD ≤ appointedWD + 2) && decide (factsHour + 24 ≤ hearingHour)

/-- Source: DLR 12/2013/A [anexo] art. 44 n.º 6 (vigor 1900-01-01). Valid only when all present sign, the pupil first; a guardian's
absence after due convocation does not prevent the hearing (n.º 3). -/
def recognitionValid (allSigned pupilSignedFirst : Bool) : Bool := allSigned && pupilSignedFirst

/-- Source: DLR 12/2013/A [anexo] art. 44 n.º 7 (vigor 1900-01-01). Valid recognition ends the instruction (and mitigates); refusal requires instruction (n.º 8). -/
def instructionNeeded (recognised : Bool) : Bool := !recognised

/-! ## Art. 45 — preventive suspension -/

/-- Source: DLR 12/2013/A [anexo] art. 45 n.º 2 (vigor 1900-01-01). Preventive suspension on a ground of n.º 1; it lasts as long as the
instruction, until the final decision only if absolutely necessary, never more than 10 wd. -/
def preventiveSuspensionOk (groundExists : Bool) (days instructionDays toDecisionDays : Nat)
    (absolutelyNecessary : Bool) : Bool :=
  groundExists && decide (days ≤ 10) &&
  (decide (days ≤ instructionDays) || (absolutelyNecessary && decide (days ≤ toDecisionDays)))

/-- Source: DLR 12/2013/A [anexo] art. 45 n.º 4 (vigor 1900-01-01). Preventive-suspension absences justified unless suspension is applied. -/
def preventiveAbsencesJustified : Option Sanction → Bool
  | some (.suspension _) => false
  | _ => true

/-- Source: DLR 12/2013/A [anexo] art. 45 n.º 5 (vigor 1900-01-01). Preventive days are deducted from a b)/c) suspension. -/
def remainingSuspension (sanctionDays preventiveDays : Nat) : Nat := sanctionDays - preventiveDays

theorem preventive_can_absorb (d : Nat) (h : sanctionWellFormed (.suspension d) = true) :
    remainingSuspension d 10 = 0 := by
  simp [sanctionWellFormed, remainingSuspension] at *; omega

/-! ## Art. 46 — final decision -/

/-- Source: DLR 12/2013/A [anexo] art. 46 n.º 1 (vigor 1900-01-01). Decision within 2 wd of receiving the report; for transfer
5 wd from the e-mail receipt of the file (n.º 4). -/
def decisionOnTime (s : Sanction) (received decided : Nat) : Bool :=
  decide (decided ≤ received + (if s = .transfer then 5 else 2))

/-- Source: DLR 12/2013/A [anexo] art. 46 n.º 3 (vigor 1900-01-01). Execution may be suspended for every sanction except transfer. -/
def executionSuspendable (s : Sanction) : Bool := s != .transfer

/-- Source: DLR 12/2013/A [anexo] art. 46 n.º 6 (vigor 1900-01-01). Personal notice within the 2 wd after the decision. -/
def decisionNoticeOnTime (decided notified : Nat) : Bool := decide (notified ≤ decided + 2)

/-- Combined arts. 43 and 46: without extension, from knowledge to a non-transfer decision at most
11 working days (2 + 5 + 2 + 2). -/
theorem decision_within_11 (t : ProcTimeline) (hext : t.extensionGranted = false)
    (h : art43OnTime t = true) (s : Sanction) (hs : s ≠ .transfer) (dec : Nat)
    (hd : decisionOnTime s t.report dec = true) : dec ≤ t.knowledge + 11 := by
  simp [art43OnTime, decisionOnTime, hext, hs] at h hd; omega

/-! ## Art. 48 — hierarchical appeal -/

/-- Source: DLR 12/2013/A [anexo] art. 48 n.º 1 (vigor 1900-01-01). Appeal within 5 wd; forwarded by e-mail within 2 wd (n.º 2);
ruling returned within 5 wd (n.º 4). -/
def appealOnTime (decisionKnown filed forwarded ruled returned : Nat) : Bool :=
  decide (filed ≤ decisionKnown + 5) && decide (forwarded ≤ filed + 2) && decide (returned ≤ ruled + 5)

/-- Source: DLR 12/2013/A [anexo] art. 48 n.º 3 (vigor 1900-01-01). Suspensive effect only against suspension, transfer, expulsion. -/
def suspensiveEffect : Sanction → Bool
  | .reprimand => false
  | _ => true

/-! ## Art. 49 — class transfer of the aggressor -/

/-- Source: DLR 12/2013/A [anexo] art. 49 n.º 1 (vigor 1900-01-01). A victim teacher/pupil may request it after an effective
suspension of more than 4 wd for aggression, when return would cause grave constraint. -/
def classTransferRequestable (victimOfAggression : Bool) (applied : Sanction)
    (graveConstraint : Bool) : Bool :=
  victimOfAggression && graveConstraint &&
  (match applied with | .suspension d => decide (4 < d) | _ => false)

/-- Source: DLR 12/2013/A [anexo] art. 49 n.º 3 (vigor 1900-01-01). Refusal only for lack of another class or grave harm to the
aggressor's path; decision within 5 wd (n.º 2). -/
def refusalLawful (noOtherClass graveHarmToPath : Bool) (requested decided : Nat) : Bool :=
  (noOtherClass || graveHarmToPath) && decide (decided ≤ requested + 5)

theorem four_day_suspension_no_class_transfer (v g : Bool) :
    classTransferRequestable v (.suspension 4) g = false ∧
    sanctionWellFormed (.suspension 4) = true ∧ requiresProcedure (.suspension 4) = true := by
  simp [classTransferRequestable, sanctionWellFormed, requiresProcedure]

/-! ## Art. 54 — crimes -/

inductive Reportee | cpcj | prosecutorOrPolice
  deriving DecidableEq, Repr

/-- Source: DLR 12/2013/A [anexo] art. 54 n.º 2 (vigor 1900-01-01). Crimes reported to the CPCJ under 12, to the Public
Prosecutor or police at 12 or over; disciplinary measures leave civil liability intact (n.º 1). -/
def crimeReportee (age : Nat) : Reportee := if age < 12 then .cpcj else .prosecutorOrPolice

end Law.Acts.DLR_12_2013_A.P007
