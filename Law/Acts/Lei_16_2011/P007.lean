import Law.Common

/-!
# Lei 16/2011 (train drivers' licences and certificates), batch 007

## Articles formalized
[decreto] 6 (requirements for the carta: minimum age 20, or 18 for drivers working exclusively on the national
network, schooling, medical/psychological aptitude, exam), 7 (10-year validity, suspension grounds of n.os 2 to 4,
removal from duty on a restrictive medical result, loss of national validity at 65, EU-wide recognition),
7-B (TAS ≥ 0,2 g/l, TAE→TAS conversion 1 mg/l = 2,3 g/l, counter-test prevails), 7-C (48-hour impediment after a
positive screening or refusal of confirmation, early return after a negative screening at least 2 hours after the
initial exam, return conditions of n.º 7, 48-hour spacing of new screenings), 8 (application showing art. 6 n.º 1
a) to c), at least 30 days before the exam, issue within 10 days of approval, single copy), 9 (renewal subject to
verified validity requirements, employer's request up to 60 days before expiry), 15 (n.º 6: inform IMTT within 2
days of an incapacity longer than 90 days; n.º 5 self-reporting), 16 (carta survives cessation while art. 7 is met,
certificate lapses on cessation, 5-day communication on change of company), 18 (update periodicity ≤ 90 days),
25 (n.º 3 e) records kept at least five years; recognition required to train), 28 (recognition for five years,
renewable on proof of requirements; trainers cannot be examiners), 30 (records five years, technical manager,
examiners may not examine their own trainees), 31 (measures: non-recognition, suspension up to one year,
revocation), 34 (coima 1 000 € to 5 000 €, liable party by alínea), 36 (60 % State, 40 % IMTT),
38 (30-day report window during which IMTT may prohibit operation; immediate prohibition for a serious
irregularity), 41 (independent evaluation at most every five years, except activities under the SGS),
44 (transitional periods counted from the creation of the registers: 7 years, 2 years; 6 months from entry into
force for medical exams and registration), 45 (entry into force six months after publication of 2011-05-03).

Triaged: none.

## Modelling choices and readings
* Ages are whole years; periods "de N anos/meses" are computed with a local `addMonths` that clamps the day to the
  end of the month (the act does not say how a period ending on a non-existent day is counted).
* Alcohol: TAS in mg/l and TAE in µg/l, so 0,2 g/l = 200 mg/l and 1 µg/l TAE = 2,3 mg/l TAS; the comparison is
  done exactly as `23 · TAE ≥ 2000`. The medical-report route of 7-B n.º 1 is a `Bool` input.
* 7-C: time is whole hours since the initial screening. The impediment of n.º 6 lasts 48 hours unless lifted by a
  negative screening taken in [2 h, 48 h); after 48 hours n.º 7 still requires a negative new screening or a
  negative confirmation, so the impediment may outlast 48 hours (`impediment_outlasts_48h`).
* 7-C n.º 8 refers to "novos exames de rastreio previstos nos n.os 4 e 5"; the new screenings are those of n.os 6
  and 7 (n.º 4 is competence, n.º 5 confirmation). Two readings of the 48-hour spacing are modelled: counting from the
  initial screening would leave no admissible early retest in the [2 h, 48 h) window of n.º 6
  (`readingA_no_early_retest`); counting only between new screenings (adopted, it keeps n.º 6 meaningful) allows
  exactly one retest inside the window (`readingB_single_retest_in_window`).
* Art. 7 n.º 6 + art. 6: national validity ends at min(issue + 10 years, 65th birthday). Art. 6 sets no maximum
  age, so a carta issued at 65 or later has no national validity (`carta_at_65_no_national_validity`), and any carta
  issued after 55 is cut short (`national_validity_cut_after_55`). It stays valid elsewhere in the EU (n.º 7).
* Art. 15 n.º 6: the 2-day period runs from a given trigger date (when the incapacity is known to exceed 90 days);
  the act does not fix the start.
* Art. 38 n.º 2: the 30-day window runs from the IMTT communication of n.º 1 (the act says only "no prazo de 30 dias").
* Art. 44: the date the registers of arts. 17 and 18 were created is not in the DB text; it is a parameter.
* Art. 36: shares kept exact as `Cents × Rate` (milli-percent); the act does not round.

## Notes (not findings)
* Art. 7 n.º 1 "sem prejuízo do disposto no n.º 1 do artigo 16.º": art. 16 n.º 1 is a duty to inform IMTT; the rule on
  validity after cessation is art. 16 n.º 2. Harmless cross-reference slip.
* Art. 7-C n.º 8 cross-reference (above): it changes nothing under the adopted reading.
* Art. 6 n.º 2 lowers the age to 18 for drivers working exclusively on the national network, yet art. 7 n.º 7 makes
  every carta valid throughout the Community.
* Art. 9 n.º 2 has the employer file the renewal; a holder who ceased functions keeps a valid carta (art. 16 n.º 2)
  but the act names no one to file for them.
* Art. 34 n.º 1 d) and e) cite art. 7-A n.os 1 and 3 (read in this session: prohibition and duty to submit to tests):
  consistent. Art. 34 n.º 1 c) is imputed by its own text to the entities bound by the information duties.
-/

namespace Law.Acts.Lei_16_2011.P007

open Law

/-! ### Calendar helpers -/

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `a` is no later than `b` in days. -/
def onOrBefore (a b : Date) : Bool := a.toDays ≤ b.toDays

/-! ### Art. 6 — requirements -/

/-- Source: Lei 16/2011 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Minimum age 20; n.º 2 lowers it to 18 for
drivers working exclusively on the national rail network. -/
def minAge (nationalOnly : Bool) : Nat := if nationalOnly then 18 else 20

/-- Source: Lei 16/2011 [decreto] art. 6 n.º 1 (vigor 1900-01-01). All four requirements: age, schooling or
professional qualification, medical and psychological aptitude (annex I), exam on annex III. -/
structure Candidate where
  age : Nat
  nationalOnly : Bool
  schooling : Bool        -- b) escolaridade obrigatória ou qualificação adequada
  aptitude : Bool         -- c) exame médico e avaliação psicológica
  examPassed : Bool       -- d) aprovação em exame (anexo III)

/-- Source: Lei 16/2011 [decreto] art. 6 n.º 1 a) to c) (vigor 1900-01-01). Requirements a) to c). -/
def meetsABC (c : Candidate) : Bool :=
  decide (minAge c.nationalOnly ≤ c.age) && c.schooling && c.aptitude

/-- Source: Lei 16/2011 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Eligible for the carta. -/
def eligible (c : Candidate) : Bool := meetsABC c && c.examPassed

theorem age_18_19_only_national (c : Candidate) (h : 18 ≤ c.age ∧ c.age < 20) :
    eligible c = true → c.nationalOnly = true := by
  cases hn : c.nationalOnly <;> simp [eligible, meetsABC, minAge, hn] <;> omega

/-! ### Art. 7 — validity -/

/-- Source: Lei 16/2011 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Cartas are valid for 10 years. -/
def validityYears : Nat := 10

/-- Source: Lei 16/2011 [decreto] art. 7 n.º 6 (vigor 1900-01-01). For activity in national territory the carta
lapses when the holder reaches 65. -/
def nationalAgeLimit : Nat := 65

/-- Source: Lei 16/2011 [decreto] art. 7 n.os 1 e 6 (vigor 1900-01-01). Whole years of national validity left for a
carta issued at `ageAtIssue`. -/
def nationalValidityYears (ageAtIssue : Nat) : Nat :=
  min validityYears (nationalAgeLimit - ageAtIssue)

/-- Source: Lei 16/2011 [decreto] art. 7 n.os 1 e 6 (vigor 1900-01-01). National expiry date: the earlier of issue
+ 10 years and the 65th birthday. -/
def nationalExpiry (issue birth : Date) : Date :=
  let a := addYears issue validityYears
  let b := addYears birth nationalAgeLimit
  if onOrBefore a b then a else b

theorem carta_at_65_no_national_validity (a : Nat) (h : 65 ≤ a) : nationalValidityYears a = 0 := by
  simp [nationalValidityYears, validityYears, nationalAgeLimit]; omega

theorem national_validity_cut_after_55 (a : Nat) (h : 55 < a) : nationalValidityYears a < 10 := by
  simp [nationalValidityYears, validityYears, nationalAgeLimit]; omega

theorem full_validity_up_to_55 (a : Nat) (h : a ≤ 55) : nationalValidityYears a = 10 := by
  simp [nationalValidityYears, validityYears, nationalAgeLimit]; omega

/-- Source: Lei 16/2011 [decreto] art. 7 n.os 3 e 4 (vigor 1900-01-01). Validity requirements are not met when the
company failed to promote periodic exams (annex I A.2.1) or continuous training, or failed to report them to IMTT. -/
def requirementsBreached (periodicExams training reported : Bool) : Bool :=
  !periodicExams || !training || !reported

/-- Source: Lei 16/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). IMTT may suspend at any time on breached
validity requirements or a serious, immediate and relevant danger (judgment input). -/
def maySuspend (periodicExams training reported seriousDanger : Bool) : Bool :=
  requirementsBreached periodicExams training reported || seriousDanger

/-- Source: Lei 16/2011 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A medical or psychological result imposing a
temporary or definitive restriction obliges the company to remove the driver at once and inform IMTT. -/
def mustRemoveAndInform (restrictiveResult : Bool) : Bool := restrictiveResult

/-- Source: Lei 16/2011 [decreto] art. 7 n.os 1, 6 e 7 (vigor 1900-01-01). Valid on `today` for national activity
(not suspended, before the national expiry); n.º 7: valid throughout the Community, the age cut applying only to
national territory. -/
def validOn (issue birth today : Date) (suspended national : Bool) : Bool :=
  !suspended &&
    (if national then today.toDays < (nationalExpiry issue birth).toDays
     else today.toDays < (addYears issue validityYears).toDays)

/-! ### Art. 7-B — alcohol -/

/-- Source: Lei 16/2011 [decreto] art. 7-B n.º 1 (vigor 2026-02-06). TAS threshold 0,2 g/l = 200 mg/l. -/
def tasThresholdMgL : Nat := 200

/-- Source: Lei 16/2011 [decreto] art. 7-B n.º 2 (vigor 2026-02-06). 1 mg/l TAE = 2,3 g/l TAS, i.e. TAS in
tenths of mg/l = 23 × TAE in µg/l. -/
def tasTenthsOfTae (taeUgL : Nat) : Nat := 23 * taeUgL

/-- A measurement: either a blood TAS (mg/l) or a breath TAE (µg/l). -/
inductive Reading
  | tas (mgL : Nat)
  | tae (ugL : Nat)

/-- Source: Lei 16/2011 [decreto] art. 7-B n.os 1 e 2 (vigor 2026-02-06). The reading is at or above 0,2 g/l TAS. -/
def readingPositive : Reading → Bool
  | .tas v => decide (tasThresholdMgL ≤ v)
  | .tae v => decide (10 * tasThresholdMgL ≤ tasTenthsOfTae v)

/-- Source: Lei 16/2011 [decreto] art. 7-B n.os 1, 4 e 5 (vigor 2026-02-06). Under influence: the counter-test
(if requested) prevails over the initial exam; or a medical report so finds. -/
def underAlcohol (initial : Reading) (counter : Option Reading) (medicalReport : Bool) : Bool :=
  readingPositive (counter.getD initial) || medicalReport

theorem tae_threshold (v : Nat) : readingPositive (.tae v) = true ↔ 87 ≤ v := by
  simp [readingPositive, tasThresholdMgL, tasTenthsOfTae]; omega

theorem counter_negative_clears (i c : Reading) (hc : readingPositive c = false) :
    underAlcohol i (some c) false = false := by
  simp [underAlcohol, hc]

/-! ### Art. 7-C — drugs: impediment and screening -/

/-- Source: Lei 16/2011 [decreto] art. 7-C n.º 6 (vigor 2026-02-06). Impediment period, 48 hours. -/
def impedimentHours : Nat := 48

/-- Source: Lei 16/2011 [decreto] art. 7-C n.º 6 (vigor 2026-02-06). Minimum delay after the initial exam for a
subsequent screening that lifts the impediment early, 2 hours. -/
def earlyRetestMinHours : Nat := 2

/-- Source: Lei 16/2011 [decreto] art. 7-C n.os 5 e 6 (vigor 2026-02-06). The impediment is triggered by a positive
screening or a refusal to undergo the confirmation exam. -/
def triggered (screenPositive refusedConfirmation : Bool) : Bool :=
  screenPositive || refusedConfirmation

/-- Source: Lei 16/2011 [decreto] art. 7-C n.os 6 e 7 (vigor 2026-02-06). Impeded at hour `t` after the initial
exam: triggered, and neither an early negative screening taken in [2 h, 48 h) by `t`, nor (after 48 h) a negative new
screening or negative confirmation (`laterNegative`). -/
def impeded (screenPositive refusedConfirmation : Bool) (earlyNegativeAt : Option Nat) (laterNegative : Bool)
    (t : Nat) : Bool :=
  triggered screenPositive refusedConfirmation &&
    !((match earlyNegativeAt with
        | some s => decide (earlyRetestMinHours ≤ s ∧ s < impedimentHours ∧ s ≤ t)
        | none => false) ||
      (decide (impedimentHours ≤ t) && laterNegative))

theorem impediment_outlasts_48h (t : Nat) :
    impeded true false none false t = true := by
  simp [impeded, triggered]

theorem early_negative_before_2h_useless (t : Nat) (s : Nat) (hs : s < 2) :
    impeded true false (some s) false t = true := by
  simp [impeded, triggered, earlyRetestMinHours]; omega

theorem early_negative_lifts (s t : Nat) (h1 : 2 ≤ s) (h2 : s < 48) (h3 : s ≤ t) :
    impeded true false (some s) false t = false := by
  simp [impeded, triggered, earlyRetestMinHours, impedimentHours]; omega

/-- Source: Lei 16/2011 [decreto] art. 7-C n.º 8 (vigor 2026-02-06). New screenings may only be repeated every
48 hours. Reading A: the spacing also counts from the initial screening (hour 0). -/
def retestAllowedA (lastScreening s : Nat) : Bool := decide (lastScreening + 48 ≤ s)

/-- Source: Lei 16/2011 [decreto] art. 7-C n.os 6 e 8 (vigor 2026-02-06). Reading B (adopted): the first new
screening only needs the 2-hour delay of n.º 6; later new screenings are spaced 48 hours from the previous new one. -/
def retestAllowedB (prevNew : Option Nat) (s : Nat) : Bool :=
  match prevNew with
  | none => decide (earlyRetestMinHours ≤ s)
  | some p => decide (p + 48 ≤ s)

theorem readingA_no_early_retest (s : Nat) (h : s < 48) : retestAllowedA 0 s = false := by
  simp [retestAllowedA]; omega

theorem readingB_single_retest_in_window (s1 s2 : Nat) (h1 : retestAllowedB none s1 = true)
    (h2 : retestAllowedB (some s1) s2 = true) : 48 < s2 := by
  simp [retestAllowedB, earlyRetestMinHours] at h1 h2; omega

/-! ### Art. 8 — procedure -/

/-- Source: Lei 16/2011 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The application must show art. 6 n.º 1 a) to c)
and request enrolment in the exam of d). -/
def mayApply (c : Candidate) : Bool := meetsABC c

/-- Source: Lei 16/2011 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Application at least 30 days before the intended
exam date. -/
def applicationTimely (application exam : Date) : Bool := application.toDays + 30 ≤ exam.toDays

/-- Source: Lei 16/2011 [decreto] art. 8 n.º 5 (vigor 1900-01-01). IMTT issues the carta within 10 days of passing
the exam; duplicates forbidden except second copies. -/
def issueTimely (approval issued : Date) : Bool :=
  approval.toDays ≤ issued.toDays && issued.toDays ≤ approval.toDays + 10

/-- Source: Lei 16/2011 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A further copy is allowed only as a second copy. -/
def copyAllowed (alreadyIssued secondCopyRequest : Bool) : Bool := !alreadyIssued || secondCopyRequest

theorem eligible_implies_mayApply (c : Candidate) (h : eligible c = true) : mayApply c = true := by
  simp [eligible, mayApply] at *; exact h.1

/-! ### Art. 9 — renewal -/

/-- Source: Lei 16/2011 [decreto] art. 9 n.os 1 e 2 (vigor 1900-01-01). Renewal: the employer's request filed up to
60 days before expiry, and IMTT verifies in the register that validity requirements are met. -/
def renewalTimely (request expiry : Date) : Bool := request.toDays + 60 ≤ expiry.toDays

def renewalGranted (requirementsVerified : Bool) : Bool := requirementsVerified

/-! ### Art. 15 — duties of railway companies -/

/-- Source: Lei 16/2011 [decreto] art. 15 n.º 6 (vigor 1900-01-01). IMTT must be informed when a driver is
incapacitated for more than 90 days. -/
def mustInformIncapacity (incapacityDays : Nat) : Bool := decide (90 < incapacityDays)

/-- Source: Lei 16/2011 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Within at most 2 days of the trigger date. -/
def incapacityInformTimely (trigger informed : Date) : Bool := informed.toDays ≤ trigger.toDays + 2

theorem incapacity_90_no_duty : mustInformIncapacity 90 = false ∧ mustInformIncapacity 91 = true := by decide

/-- Source: Lei 16/2011 [decreto] art. 15 n.os 3 e 5 (vigor 1900-01-01). A driver who considers his health
compromises his aptitude must inform the employer at once; a reasoned medical declaration obliges the company to act
(annex I A.2.1 exam, possibly withdrawal of the certificate). -/
def companyMustAct (medicalDeclaration driverSelfReport monitoringDoubt : Bool) : Bool :=
  medicalDeclaration || driverSelfReport || monitoringDoubt

/-! ### Art. 16 — cessation -/

/-- Source: Lei 16/2011 [decreto] art. 16 n.os 2 e 3 (vigor 1900-01-01). On cessation the carta keeps its validity
while art. 7 is met; the certificate lapses. -/
def cartaValidAfterCessation (art7Met : Bool) : Bool := art7Met

def certificateValid (ceased : Bool) : Bool := !ceased

/-- Source: Lei 16/2011 [decreto] art. 16 n.º 5 (vigor 1900-01-01). On change of company for the same functions,
communication to IMTT within at most five days, with the original carta. -/
def changeCommunicationTimely (change communicated : Date) (originalShown : Bool) : Bool :=
  communicated.toDays ≤ change.toDays + 5 && originalShown

/-! ### Art. 18 — register of certificates -/

/-- Source: Lei 16/2011 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The update periodicity chosen by the company may
not exceed 90 days. -/
def updatePeriodicityOk (days : Nat) : Bool := decide (days ≤ 90)

/-! ### Arts. 25, 28, 30, 31 — training and exam entities -/

/-- Source: Lei 16/2011 [decreto] art. 25 n.º 3 e) (vigor 1900-01-01). Training and assessment records and trainee
files are kept for at least five years: they may be discarded only five years after the record. -/
def trainingRecordMayBeDiscarded (record today : Date) : Bool := onOrBefore (addYears record 5) today

/-- Source: Lei 16/2011 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Training for the carta only by entities
recognised by IMTT. -/
def mayTrain (recognised : Bool) : Bool := recognised

/-- Source: Lei 16/2011 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Recognition for exams lasts five years,
renewable on proof that requirements are still met. -/
def examRecognitionEnd (granted : Date) : Date := addYears granted 5

def examRecognitionRenewable (requirementsMet : Bool) : Bool := requirementsMet

/-- Source: Lei 16/2011 [decreto] art. 28 n.º 2 (vigor 1900-01-01). An entity recognised to train cannot be
recognised to examine. -/
def mayBeRecognisedExaminer (recognisedTrainer requirementsMet : Bool) : Bool :=
  !recognisedTrainer && requirementsMet

/-- Source: Lei 16/2011 [decreto] art. 30 n.º 1 b) (vigor 1900-01-01). Exam records, enrolment forms and copies kept
for at least five years. -/
def examRecordMayBeDiscarded (record today : Date) : Bool := onOrBefore (addYears record 5) today

/-- Source: Lei 16/2011 [decreto] art. 30 n.os 1 a) e 2 (vigor 1900-01-01). An examiner or supervisor may examine a
candidate only if the entity has a technical manager and he was not the candidate's trainer. -/
def mayExamine (hasTechnicalManager wasTrainer : Bool) : Bool := hasTechnicalManager && !wasTrainer

/-- Measures of art. 31. -/
inductive Measure
  | nonRecognitionOfAssessment
  | suspension (months : Nat)
  | revocation

/-- Source: Lei 16/2011 [decreto] art. 31 (vigor 1900-01-01). On supervening lack of requirements or breach of
duties IMTT may adopt one of the measures; suspension up to one year. -/
def measureAllowed (lackOfRequirements breach : Bool) : Measure → Bool
  | .suspension k => (lackOfRequirements || breach) && decide (k ≤ 12)
  | _ => lackOfRequirements || breach

/-! ### Arts. 34, 36 — coimas -/

/-- Source: Lei 16/2011 [decreto] art. 34 n.º 1 (vigor 2026-02-06). Coima frame 1 000 € to 5 000 €. -/
def coimaMin : Cents := 100000
def coimaMax : Cents := 500000

inductive Infraction | a | b | c | d | e
  deriving DecidableEq

inductive Liable | company | informationEntity | driver
  deriving DecidableEq

/-- Source: Lei 16/2011 [decreto] art. 34 n.os 1, 2 e 3 (vigor 2026-02-06). a) and b) are imputed to the companies
of art. 2 n.º 1; c) to the entities bound by the information duties; d) and e) to the driver. -/
def liable : Infraction → Liable
  | .a | .b => .company
  | .c => .informationEntity
  | .d | .e => .driver

/-- Source: Lei 16/2011 [decreto] art. 34 n.º 1 (vigor 2026-02-06). An amount within the frame. -/
def coimaInFrame (x : Cents) : Bool := decide (coimaMin ≤ x ∧ x ≤ coimaMax)

/-- Source: Lei 16/2011 [decreto] art. 36 (vigor 1900-01-01). 60 % to the State, 40 % to IMTT (exact, 10⁻⁵ cent). -/
def shareState (x : Cents) : Int := scaled x 60000
def shareIMTT (x : Cents) : Int := scaled x 40000

theorem shares_exhaust (x : Cents) : shareState x + shareIMTT x = scaled x 100000 := by
  simp [shareState, shareIMTT, scaled]; omega

/-! ### Art. 38 — administrative sanctions on the certificate -/

/-- Source: Lei 16/2011 [decreto] art. 38 n.os 2 e 3 (vigor 1900-01-01). The issuing entity reports within 30 days;
during that window IMTT may prohibit operation in national territory; for a serious irregularity it may prohibit at
any time (and ask for the train to be stopped). -/
def mayProhibit (communicated today : Date) (seriousIrregularity : Bool) : Bool :=
  seriousIrregularity ||
    (communicated.toDays ≤ today.toDays && today.toDays ≤ communicated.toDays + 30)

def reportTimely (communicated report : Date) : Bool := report.toDays ≤ communicated.toDays + 30

theorem non_serious_window_closes (c t : Date) (h : c.toDays + 30 < t.toDays) :
    mayProhibit c t false = false := by
  simp [mayProhibit]; omega

/-! ### Art. 41 — independent evaluation -/

/-- Source: Lei 16/2011 [decreto] art. 41 n.os 1 e 3 (vigor 1900-01-01). Independent evaluation at intervals of at
most five years, by qualified entities not doing the activities themselves; not required for activities already
covered by the safety management systems. -/
def evaluationCompliant (coveredBySGS : Bool) (lastEvaluation today : Date) (evaluatorIndependent : Bool) : Bool :=
  coveredBySGS || (onOrBefore today (addYears lastEvaluation 5) && evaluatorIndependent)

/-! ### Arts. 44, 45 — transitional rules and entry into force -/

/-- Source: Lei 16/2011 [decreto] art. 45 (vigor 1900-01-01). Entry into force six months after publication
(DR of 2011-05-03). -/
def publication : Date := ⟨2011, 5, 3⟩
def entryIntoForce : Date := addMonths publication 6

theorem entryIntoForce_eq : entryIntoForce = ⟨2011, 11, 3⟩ := by decide

/-- Source: Lei 16/2011 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Six months from entry into force for the
annex I medical and psychological exams and registration in the registers of arts. 17 and 18 (cumulatively). -/
def initialComplianceDeadline : Date := addMonths entryIntoForce 6

theorem initialComplianceDeadline_eq : initialComplianceDeadline = ⟨2012, 5, 3⟩ := by decide

/-- Source: Lei 16/2011 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Both tasks done by the deadline. -/
def initialCompliance (examsDone registered : Option Date) : Bool :=
  match examsDone, registered with
  | some e, some r => onOrBefore e initialComplianceDeadline && onOrBefore r initialComplianceDeadline
  | _, _ => false

/-- Kinds of driver for art. 44. -/
inductive DriverKind | existing | newEntrant | crossBorder
  deriving DecidableEq

/-- Source: Lei 16/2011 [decreto] art. 44 n.os 1 a 3 (vigor 1900-01-01). Date from which the new rules apply,
counted from the creation of the registers: 2 years for new entrants and cross-border drivers (n.º 3), 7 years for
everyone (n.º 1). -/
def newRulesFrom (registers : Date) : DriverKind → Date
  | .existing => addYears registers 7
  | .newEntrant | .crossBorder => addYears registers 2

/-- Source: Lei 16/2011 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Old driving titles may be used for at most seven
years from the creation of the registers. -/
def oldTitleUsable (registers today : Date) : Bool := today.toDays < (addYears registers 7).toDays

/-- Source: Lei 16/2011 [decreto] art. 44 n.os 1 a 3 (vigor 1900-01-01). On `today`, the driver must hold a
conforming carta and certificate. -/
def mustHoldNewTitles (registers today : Date) (k : DriverKind) : Bool :=
  onOrBefore (newRulesFrom registers k) today

theorem existing_driver_old_title_until_deadline (r t : Date) :
    mustHoldNewTitles r t .existing = !oldTitleUsable r t := by
  unfold mustHoldNewTitles oldTitleUsable newRulesFrom onOrBefore
  by_cases h : (addYears r 7).toDays ≤ t.toDays <;> simp [h] <;> omega

end Law.Acts.Lei_16_2011.P007
