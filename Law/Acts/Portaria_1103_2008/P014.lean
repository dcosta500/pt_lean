import Law.Common

/-!
# Portaria 1103/2008 — INOV-ART final classification and INOV Mundus regulation, batch 014

## Articles formalized
* [anexo5] art. 15 (INOV-ART, shown in the DB under "Anexo IV"): final internship classification weighted
  40 % / 30 % / 30 % (services' opinions, trainee's report, coordinator's report); 15-day complaint period from
  receipt of the certificate.
* [anexo6] art. 4 (INOV Mundus, shown under "Anexo V"): cumulative eligibility conditions a)–f); age limit
  35 inclusive at the start date, waived for persons with disability (n.º 4); unemployment proven by job-centre
  registration or own declaration (n.º 3); prior cooperation experience is a preference factor only (n.º 2).
* [anexo6] art. 7: decision on the application within at most 30 working days after it is submitted
  (n.º 2 d)); the phases a)–f) as an ordered sequence.
* [anexo6] art. 8: three sequential, compulsory phases; training seminar at most 2 days, practical action at
  most 12 months including 1 month of holidays; curricular internships ineligible.
* [anexo6] art. 10: eligible expenses. Portugal: grant = 2 × IAS, meal subsidy (input), lodging subsidy for
  11 months up to 30 % IAS only when the internship is more than 150 km from residence, accident insurance up to
  25 €/month. Abroad: grant up to 1 500 €/month, lodging subsidy (input, includes meals), round trip (input),
  health insurance up to 60 €/month only where there is no reciprocal health-care agreement, internet up to
  50 €/month. Host entity share of the abroad grant at most 15 % of the global value (n.º 4).

## Triaged
* [anexo6] art. 6: the host-entity requirements are only "preferencialmente" required, with no consequence
  attached; open-textured.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent; IAS and the public-administration meal subsidy are parameters.
* Art. 15: the classification scale is not given; component marks are `Nat` on any common scale and the
  final mark is kept exact as `40·a + 30·b + 30·c` in hundredths of the scale (no rounding rule stated).
* Art. 15 n.º 3: "15 dias" is counted in calendar days with `Date.addDays`; the
  article does not state the counting rule, so a reader applying a business-day rule would get a later end.
  Age "até 35 anos, inclusive" is read as age in completed years ≤ 35 on the start date (age is an input).
* Art. 7 n.º 2 d): the working-day count since submission is an input (holidays not modelled).
* Art. 8 n.º 1 b): "duração máxima de 12 meses, incluindo 1 mês de férias" read as total months ≤ 12, of
  which 1 is holidays, so at most 11 months of actual work; durations are in whole months / days.
* Art. 10 n.º 1 c): "distar mais de 150 km" is strict (> 150); distance in whole km is an input.
* Art. 10 n.º 4: "15 % do valor global" read as 15 % of the total abroad grant paid for the internship.

## Findings
none.

## Notes (not findings)
* The Portugal grant is a fixed 2 × IAS, the abroad grant a fixed cap of 1 500 €/month that does not move with
  IAS: the abroad cap is below the Portugal grant exactly when IAS exceeds 750 € (`abroad_cap_below_portugal_iff`).
  No IAS value is assumed here.
* The lodging subsidy in Portugal is paid for 11 months, consistent with a 12-month phase containing 1 month of
  holidays (`lodging_months_match_work_months`).
* Art. 10 n.º 2 b) folds the meal subsidy of n.º 1 b) into the abroad lodging subsidy, so meals are never paid
  separately abroad (`abroad_no_separate_meal`).
* The DB labels the contexts anexo5 / anexo6 while the headings read "Anexo IV" / "Anexo V"; the DB ctx is
  used in citations.
-/

namespace Law.Acts.Portaria_1103_2008.P014

open Law

/-! ## INOV-ART: final classification ([anexo5] art. 15) -/

/-- Source: Portaria 1103/2008 [anexo5] art. 15 n.º 1 (vigor 2011-03-17). Weights in percent: opinions of the executing services 40, trainee's report 30, coordinator's report 30. -/
def wOpinions : Nat := 40
def wTraineeReport : Nat := 30
def wCoordinatorReport : Nat := 30

/-- Source: Portaria 1103/2008 [anexo5] art. 15 n.º 1 (vigor 2011-03-17). Final classification, exact, in hundredths of the common mark scale. -/
def finalClassification (opinions traineeReport coordinatorReport : Nat) : Nat :=
  wOpinions * opinions + wTraineeReport * traineeReport + wCoordinatorReport * coordinatorReport

theorem weights_sum_100 : wOpinions + wTraineeReport + wCoordinatorReport = 100 := by decide

/-- The final mark lies between the lowest and highest component (a true weighted average). -/
theorem final_between_min_max (a b c : Nat) :
    100 * min a (min b c) ≤ finalClassification a b c ∧
    finalClassification a b c ≤ 100 * max a (max b c) := by
  unfold finalClassification wOpinions wTraineeReport wCoordinatorReport
  constructor <;> omega

/-- The services' opinions outweigh either report alone but not both reports together. -/
theorem opinions_dominate_one_report_not_two (x : Nat) (hx : 0 < x) :
    finalClassification x 0 0 > finalClassification 0 x 0 ∧
    finalClassification x 0 0 < finalClassification 0 x x := by
  unfold finalClassification wOpinions wTraineeReport wCoordinatorReport
  omega

/-- Source: Portaria 1103/2008 [anexo5] art. 15 n.º 3 (vigor 2011-03-17). Complaint period: 15 days from receipt of the certificate. -/
def complaintDays : Nat := 15

/-- Source: Portaria 1103/2008 [anexo5] art. 15 n.º 3 (vigor 2011-03-17). Last day to lodge the complaint with DGArtes (calendar-day count). -/
def complaintDeadline (certificateReceived : Date) : Date :=
  certificateReceived.addDays complaintDays

/-- Source: Portaria 1103/2008 [anexo5] art. 15 n.º 3 (vigor 2011-03-17). Complaint is timely if lodged with DGArtes, by request, within the period and not before receipt of the certificate. -/
def complaintTimely (certificateReceived filed : Date) (lodgedWithDGArtes byRequest : Bool) : Bool :=
  lodgedWithDGArtes && byRequest &&
  decide (certificateReceived.toDays ≤ filed.toDays) &&
  decide (filed.toDays ≤ (complaintDeadline certificateReceived).toDays)

/-! ## INOV Mundus: recipients ([anexo6] art. 4) -/

structure Candidate where
  legallyResident : Bool          -- n.º 1 a)
  ageAtStart : Nat                -- n.º 1 b), completed years at the internship start date
  hasDisability : Bool            -- n.º 4
  notEmployed : Bool              -- n.º 3
  availableToWork : Bool          -- n.º 3
  activelySeeking : Bool          -- n.º 3
  jobCentreRegistered : Bool      -- n.º 3 proof
  ownDeclaration : Bool           -- n.º 3 proof
  higherDegree : Bool             -- n.º 1 d) licenciatura, bacharelato or equivalent
  relevantArea : Bool             -- n.º 1 d) area considered relevant (judgment)
  fluentPortuguese : Bool         -- n.º 1 e)
  fluentEnglish : Bool            -- n.º 1 e)
  availableAbroad : Bool          -- n.º 1 f)
  autonomousCapacity : Bool       -- n.º 1 f) (judgment)
  cooperationExperience : Bool    -- n.º 2 preference factor only

/-- Source: Portaria 1103/2008 [anexo6] art. 4 n.º 1 b) (vigor 1900-01-01). Age limit, inclusive, at the start date. -/
def maxAge : Nat := 35

/-- Source: Portaria 1103/2008 [anexo6] art. 4 n.º 1 b) (vigor 1900-01-01). Age condition, waived for persons with disability (n.º 4). -/
def ageOk (c : Candidate) : Bool := c.hasDisability || decide (c.ageAtStart ≤ maxAge)

/-- Source: Portaria 1103/2008 [anexo6] art. 4 n.º 3 (vigor 1900-01-01). Unemployed: not employed, available, actively seeking, proven by job-centre registration or own declaration. -/
def unemployed (c : Candidate) : Bool :=
  c.notEmployed && c.availableToWork && c.activelySeeking && (c.jobCentreRegistered || c.ownDeclaration)

/-- Source: Portaria 1103/2008 [anexo6] art. 4 n.º 1 (vigor 1900-01-01). Cumulative eligibility conditions a)–f). -/
def eligible (c : Candidate) : Bool :=
  c.legallyResident && ageOk c && unemployed c && c.higherDegree && c.relevantArea &&
  c.fluentPortuguese && c.fluentEnglish && c.availableAbroad && c.autonomousCapacity

/-- The preference factor of n.º 2 never affects eligibility. -/
theorem experience_irrelevant_to_eligibility (c : Candidate) :
    eligible { c with cooperationExperience := true } = eligible { c with cooperationExperience := false } := by
  rfl

/-- Cliff at 35: a non-disabled candidate is age-eligible at 35 and not at 36. -/
theorem age_cliff (c : Candidate) (h : c.hasDisability = false) :
    ageOk { c with ageAtStart := 35 } = true ∧ ageOk { c with ageAtStart := 36 } = false := by
  simp [ageOk, h, maxAge]

/-- A disabled candidate passes the age condition at any age. -/
theorem disability_no_age_limit (c : Candidate) (h : c.hasDisability = true) : ageOk c = true := by
  simp [ageOk, h]

/-! ## INOV Mundus: application process ([anexo6] art. 7) -/

/-- Source: Portaria 1103/2008 [anexo6] art. 7 n.º 2 (vigor 1900-01-01). The phases of the application process, in order a)–f). -/
inductive Phase | request | preselection | entitySelection | decision | recruitment | matching
  deriving DecidableEq, Repr

def Phase.idx : Phase → Nat
  | .request => 0 | .preselection => 1 | .entitySelection => 2
  | .decision => 3 | .recruitment => 4 | .matching => 5

/-- Source: Portaria 1103/2008 [anexo6] art. 7 n.º 2 d) (vigor 1900-01-01). Maximum working days to decide after the application is submitted. -/
def decisionMaxWorkingDays : Nat := 30

/-- Source: Portaria 1103/2008 [anexo6] art. 7 n.º 2 d) (vigor 1900-01-01). Decision within the deadline (working days counted from submission, input). -/
def decisionTimely (workingDaysSinceSubmission : Nat) : Bool :=
  decide (workingDaysSinceSubmission ≤ decisionMaxWorkingDays)

/-! ## INOV Mundus: structure and duration ([anexo6] art. 8) -/

structure Internship where
  seminarDays : Nat          -- 1.ª fase
  practicalMonths : Nat      -- 2.ª fase, total including holidays
  holidayMonths : Nat        -- 2.ª fase
  attendedSeminar : Bool
  attendedPractical : Bool
  attendedClosing : Bool     -- 3.ª fase
  curricular : Bool          -- n.º 2

/-- Source: Portaria 1103/2008 [anexo6] art. 8 n.º 1 a) (vigor 1900-01-01). Training seminar: at most 2 days, in Portugal. -/
def maxSeminarDays : Nat := 2
/-- Source: Portaria 1103/2008 [anexo6] art. 8 n.º 1 b) (vigor 1900-01-01). Practical action: at most 12 months, including 1 month of holidays. -/
def maxPracticalMonths : Nat := 12
def holidayMonthsIncluded : Nat := 1

/-- Source: Portaria 1103/2008 [anexo6] art. 8 n.º 1 e 2 (vigor 1900-01-01). Internship conforms: durations within limits, holidays as stated, all three phases attended, not curricular. -/
def internshipConforms (i : Internship) : Bool :=
  decide (i.seminarDays ≤ maxSeminarDays) && decide (i.practicalMonths ≤ maxPracticalMonths) &&
  decide (i.holidayMonths = holidayMonthsIncluded) && decide (i.holidayMonths ≤ i.practicalMonths) &&
  i.attendedSeminar && i.attendedPractical && i.attendedClosing && !i.curricular

/-- At most 11 months of actual work in the practical phase. -/
theorem work_months_le_11 (i : Internship) (h : internshipConforms i = true) :
    i.practicalMonths - i.holidayMonths ≤ 11 := by
  simp [internshipConforms, maxPracticalMonths, holidayMonthsIncluded] at h
  omega

/-! ## INOV Mundus: eligible expenses ([anexo6] art. 10) -/

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 1 a) (vigor 1900-01-01). Monthly grant in Portugal: twice the IAS. -/
def grantPortugal (ias : Cents) : Cents := 2 * ias

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 1 c) (vigor 1900-01-01). Lodging subsidy in Portugal: 11 months, up to 30 % of IAS, only beyond 150 km. -/
def lodgingMonthsPortugal : Nat := 11
def lodgingRate : Rate := 30000
def lodgingMinDistanceKm : Nat := 150

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 1 c) (vigor 1900-01-01). Monthly lodging ceiling, in units of 10⁻⁵ cent (exact). -/
def lodgingCapPortugal (ias : Cents) (distanceKm : Nat) : Int :=
  if distanceKm > lodgingMinDistanceKm then scaled ias lodgingRate else 0

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 1 d) (vigor 1900-01-01). Accident insurance ceiling: 25 € per month. -/
def accidentInsuranceCap : Cents := 2500

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 2 a) (vigor 1900-01-01). Abroad grant ceiling: 1 500 € per month, from departure to return. -/
def grantAbroadCap : Cents := 150000
/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 2 d) (vigor 1900-01-01). Health insurance ceiling: 60 € per month, only without a reciprocal health-care agreement. -/
def healthInsuranceCap (reciprocalAgreement : Bool) : Cents := if reciprocalAgreement then 0 else 6000
/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 2 e) (vigor 1900-01-01). Internet ceiling: 50 € per month. -/
def internetCap : Cents := 5000

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 1 (vigor 1900-01-01). Monthly ceiling of supported expenses in Portugal (lodging part in 10⁻⁵ cent units, the rest scaled to match). -/
def monthlyCapPortugal (ias mealSubsidy : Cents) (distanceKm : Nat) (lodgingMonth : Bool) : Int :=
  (grantPortugal ias + mealSubsidy + accidentInsuranceCap) * 100000 +
  (if lodgingMonth then lodgingCapPortugal ias distanceKm else 0)

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 2 (vigor 1900-01-01). Monthly ceiling abroad; lodging (which includes meals) is an input, no separate meal subsidy; travel is paid once outside this sum. -/
def monthlyCapAbroad (lodgingAbroad : Cents) (reciprocalAgreement : Bool) : Cents :=
  grantAbroadCap + lodgingAbroad + healthInsuranceCap reciprocalAgreement + internetCap

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 4 (vigor 1900-01-01). Host entity share of the abroad grant: at most 15 % of its global value, and only where IPAD so defines. -/
def hostShareRate : Rate := 15000

/-- Source: Portaria 1103/2008 [anexo6] art. 10 n.º 4 (vigor 1900-01-01). Host share is lawful: zero unless IPAD expressly defined the case, and then at most 15 % of the global grant (exact comparison). -/
def hostShareOk (ipadDefined : Bool) (globalGrant hostShare : Cents) : Bool :=
  decide (0 ≤ hostShare) &&
  (if ipadDefined then decide (hostShare * 100000 ≤ scaled globalGrant hostShareRate) else decide (hostShare = 0))

/-- The fixed abroad cap is below the IAS-linked Portugal grant exactly when IAS exceeds 750 €. -/
theorem abroad_cap_below_portugal_iff (ias : Cents) :
    grantAbroadCap < grantPortugal ias ↔ ias > 75000 := by
  unfold grantAbroadCap grantPortugal Cents at *; omega

/-- Lodging is paid for exactly the months of actual work in a full-length practical phase. -/
theorem lodging_months_match_work_months :
    lodgingMonthsPortugal = maxPracticalMonths - holidayMonthsIncluded := by decide

/-- Abroad, the meal subsidy never enters the monthly ceiling separately. -/
theorem abroad_no_separate_meal (l : Cents) (r : Bool) :
    monthlyCapAbroad l r = grantAbroadCap + l + healthInsuranceCap r + internetCap := rfl

/-- Cliff at 150 km: no lodging subsidy at exactly 150 km, full ceiling at 151 km. -/
theorem lodging_cliff (ias : Cents) :
    lodgingCapPortugal ias 150 = 0 ∧ lodgingCapPortugal ias 151 = ias * 30000 := by
  simp [lodgingCapPortugal, lodgingMinDistanceKm, scaled, lodgingRate]

end Law.Acts.Portaria_1103_2008.P014
