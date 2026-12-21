import Law.Common

/-!
# Miscellaneous acts, batch 1894

Articles from Portaria 103/2014 (sports merit prizes), Portaria 324/2015 (RNPAC initiatives exchange),
Portaria 340/2015 (palliative-care network), Portaria 290/2018 (temporary cessation of purse-seine fishing),
Portaria 58/2020 (ESEC special admission regulation), Portaria 255-A/2021 (state co-payment of professional
rapid antigen tests), Portaria 111-A/2022 (ISP unit rates) and Portaria 352/2024 (IFICI registration).

## Articles formalized
* Portaria 103/2014 art. 6 (club prizes: 60 % of the athlete's art. 3 prize; 35 % of the art. 3 n.º 4 base;
  loss when the club is not registered and active), art. 7 (referee prize formula and base values),
  art. 9 n.º 4 (application deadline: 31 December of the year after the result, on pain of caducity) and
  n.os 5-6 (athlete / coach preconditions as inputs).
* Portaria 324/2015 art. 5 (15-working-day appraisal, 10-day reformulation, registration condition, registration
  date) and art. 6 (publication from registration for one year).
* Portaria 340/2015 art. 2 n.º 3 and art. 13-A n.º 1 (30-day expected stay and one 30-day extension),
  art. 15 n.º 2 (at least 20 % single rooms), art. 16 (entry into force 60 days after publication).
* Portaria 290/2018 art. 3 (60 consecutive days of interdiction inside 2018-11-01..2019-05-15, mandatory even
  without an application, 48-hour notice).
* Portaria 58/2020 (annex) art. 5 (admission conditions), art. 9 n.º 2 (certificate 5 days before the results),
  art. 12 n.º 1 (edital 30 days before the test), art. 13 n.º 1 (selection thresholds).
* Portaria 255-A/2021 art. 4 (100 % of the maximum price, at most two tests per calendar month and user) and
  art. 9 (in force 2021-11-19 to 2022-04-30).
* Portaria 111-A/2022 art. 2 (clamp of the formula rate to the CIEC minimum / maximum), art. 3 (the two fixed
  rates and reductions), art. 6 (effect from 2022-03-14 to 2022-03-20).
* Portaria 352/2024 art. 2 (15 January deadline, competent entity by activity, new request on change),
  art. 4 n.os 2-3, art. 5, art. 6 (annual calendar) and art. 7 n.º 2 (qualification levels).

## Modelling choices and readings
* Money in euros as `Nat` where the statute rounds "à unidade inferior" (Portaria 103/2014, floor division);
  ISP rates in cents per 1000 litres.
* Portaria 103/2014 art. 6 n.º 1 takes 60 % of "o valor do prémio calculado para o praticante", i.e. one
  athlete's `Ppraticante` (art. 3 n.º 3, defined locally), not the sum over a team. Art. 6 n.º 2 does not say
  which art. 3 n.º 4 entry applies to a youth result: the base is an input. The text gives no rounding for the
  60 % / 35 % shares: they are kept exact in cents.
* Portaria 324/2015: working days (art. 5 n.º 2) are an input count; the 10 days of n.º 3 are an input count
  in the unit the reader adopts. Criteria a) and b) of n.º 2 apply by their own words only to Grupos
  Operacionais and PRR initiatives respectively, so they are read as vacuous for the other types.
  "Um ano" (art. 6 n.º 3) is the same calendar day one year later, exclusive.
* Portaria 340/2015 art. 13-A n.º 1 grants "novo período de 30 dias" once the art. 2 n.º 3 period is spent:
  read as one extension (maximum 60 days). Art. 16: entry into force on publication date + 60 days.
* Portaria 290/2018: "60 dias seguidos" = start day plus 59 more days, all inside the window.
* Portaria 58/2020: grades in points on the 0-200 scale (9,5 valores = 95 points). Art. 5 n.º 3 is read as
  replacing only the habilitação of n.º 1 a) (exams and aptitude still required).
* Portaria 255-A/2021 art. 9 says "19 de novembro" without year; the portaria was published 2021-11-18, so 2021.
* Portaria 352/2024 art. 7 n.º 2: "no mínimo" makes the levels minima, so level 7 counts towards b) (with 3
  years) but not a).

## Notes (not findings)
* Portaria 103/2014 art. 7: per-referee prize (Narb ≥ 1) is between a quarter of the base and the base
  (`referee_prize_le_base`, `referee_prize_ge_quarter`).
* Portaria 103/2014 art. 6 n.º 1: for an individual athlete the clubs get 60 % of the athlete's prize, for a
  team result 60 % of one member's prize (`club_prize_individual`).
* Portaria 290/2018: latest admissible start is 2019-03-17 (`latest_start_ok`, `after_latest_start_fails`).
* Portaria 111-A/2022 art. 3: the implied previous rates are 526,64 € and 343,15 € per 1000 l
  (`implied_previous_rates`); the regime lasted 7 days (`p111_effect_days`).
* Portaria 352/2024: the annual calendar is ordered (registration 15 Jan < entity communications 15 Feb <
  AT elements end Feb < company confirmation 15 Mar < AT information 31 Mar) (`p352_calendar_ordered`).
* Portaria 58/2020 art. 5 n.º 1 b) (9,5 valores) and art. 13 n.º 1 a) (95 points) coincide (`exam_thresholds_agree`).

## Findings
* Portaria 103/2014 art. 7: n.º 1 grants a prize to referees participating «em Jogos Europeus», but
  the formula of n.º 2 takes its base value only from n.º 3 («definido nos termos do número
  seguinte», n.º 2 b)), and n.º 3 has no value for Jogos Europeus, so the formula cannot be applied
  (`european_games_eligible_without_base`). N.º 3 lists values only for Olympic/Paralympic games and
  World/European championship finals. The Jogos Europeus are not a European championship: art. 3
  n.º 4 gives each its own value (b) for the Jogos Europeus, a) iii) for the championships), and
  those are for athletes; art. 7 does not refer to them.

## Left out
Procedure and competence: Portaria 103/2014 art. 6 n.º 3, art. 9 n.os 1-3; Portaria 324/2015 art. 5 n.os 1, 4, 7,
art. 6 n.º 2; Portaria 340/2015 art. 2 n.os 1, 2, 4, 5, art. 13-A n.º 2, art. 15 n.os 1, 3; Portaria 58/2020
art. 9 n.os 1, 3, art. 12 n.º 2, art. 13 n.os 2-3; Portaria 255-A/2021 art. 4 n.os 3-4; Portaria 111-A/2022 art. 2
n.º 1 (the annex formulas); Portaria 352/2024 art. 4 n.os 1, 4, art. 6 n.º 2, art. 7 n.os 1, 3-5 (annex lists).
-/

namespace Law.Acts.Varios.P1894

open Law

/-- Same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## Portaria 103/2014 -/

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 3 (vigor 2018-12-28). Prize per eligible athlete, `(3·Pbase + Pbase·N)/(4·N)` rounded down (euros); read here only as the reference for art. 6 n.º 1. -/
def athletePrize (pbase n : Nat) : Nat := (3 * pbase + pbase * n) / (4 * n)

/-- Source: Portaria 103/2014 [corpo] art. 6 n.º 1 (vigor 2018-12-28). Global club prize for an art. 3 result: 60 % of the athlete's prize (in cents, exact); lost (n.º 4) if no club was registered and active at the time of the result. -/
def clubPrizeAbsolute (pbase nPrat : Nat) (clubRegisteredActive : Bool) : Nat :=
  if clubRegisteredActive then athletePrize pbase nPrat * 100 * 60 / 100 else 0

/-- Source: Portaria 103/2014 [corpo] art. 6 n.º 2 (vigor 2018-12-28). Global club prize for an art. 4 (youth) result: 35 % of the art. 3 n.º 4 absolute base value (input), in cents; lost under n.º 4 if not registered and active. -/
def clubPrizeYouth (absoluteBase : Nat) (clubRegisteredActive : Bool) : Nat :=
  if clubRegisteredActive then absoluteBase * 100 * 35 / 100 else 0

theorem club_prize_individual (pbase : Nat) :
    clubPrizeAbsolute pbase 1 true = pbase * 60 := by
  unfold clubPrizeAbsolute athletePrize
  simp only [if_true]
  have : (3 * pbase + pbase * 1) / (4 * 1) = pbase := by omega
  rw [this]; omega

/-- Events of art. 7 n.º 1 at which referees may earn a prize. -/
inductive RefEvent
  | olympicIntermediate | olympicFinal | worldChampFinal | europeChampFinal | europeanGames
  deriving DecidableEq, Repr

/-- Source: Portaria 103/2014 [corpo] art. 7 n.º 1 (vigor 2018-12-28). Events whose referees, judges, jurors or coordinators are entitled to a prize. -/
def refEligible : RefEvent → Bool
  | _ => true

/-- Source: Portaria 103/2014 [corpo] art. 7 n.º 3 (vigor 2018-12-28). Base value (euros); `none` where n.º 3 gives none. -/
def refBase : RefEvent → Option Nat
  | .olympicIntermediate => some 2500
  | .olympicFinal => some 5000
  | .worldChampFinal => some 4000
  | .europeChampFinal => some 2500
  | .europeanGames => none

/-- Source: Portaria 103/2014 [corpo] art. 7 n.º 2 (vigor 2018-12-28). Per-referee prize `(3·Pbase + Pbase·Narb)/(4·Narb)` rounded down to the euro. -/
def refereePrize (pbase narb : Nat) : Nat := (3 * pbase + pbase * narb) / (4 * narb)

theorem referee_prize_le_base (pbase narb : Nat) (h : 1 ≤ narb) :
    refereePrize pbase narb ≤ pbase := by
  unfold refereePrize
  apply Nat.div_le_of_le_mul
  have : pbase * narb ≥ pbase := Nat.le_mul_of_pos_right pbase h
  rw [Nat.mul_comm 4 narb, Nat.mul_assoc]
  calc 3 * pbase + pbase * narb ≤ 3 * (pbase * narb) + pbase * narb := by omega
    _ = narb * (4 * pbase) := by rw [Nat.mul_comm narb, Nat.mul_assoc]; omega

theorem referee_prize_ge_quarter (pbase narb : Nat) (h : 1 ≤ narb) :
    pbase / 4 ≤ refereePrize pbase narb := by
  unfold refereePrize
  apply (Nat.le_div_iff_mul_le (by omega)).2
  calc pbase / 4 * (4 * narb) = (pbase / 4 * 4) * narb := by
          rw [Nat.mul_comm 4 narb, ← Nat.mul_assoc, Nat.mul_right_comm]
    _ ≤ pbase * narb := Nat.mul_le_mul_right _ (Nat.div_mul_le_self pbase 4)
    _ ≤ 3 * pbase + pbase * narb := by omega

/-- Finding: an event eligible under n.º 1 has no base value under n.º 3, the only place where n.º 2
b) looks for it. -/
theorem european_games_eligible_without_base :
    refEligible .europeanGames = true ∧ refBase .europeanGames = none := ⟨rfl, rfl⟩

/-- Source: Portaria 103/2014 [corpo] art. 9 n.º 4 (vigor 2018-12-28). Application deadline: 31 December of the year after the result, on pain of caducity. -/
def applicationDeadline (resultDate : Date) : Date := ⟨resultDate.y + 1, 12, 31⟩

/-- Source: Portaria 103/2014 [corpo] art. 9 n.os 4-6 (vigor 2018-12-28). Request admissible: filed by the deadline; athletes comply with DL 272/2009 art. 4 and coaches also hold a valid professional title (inputs). -/
def requestAdmissible (resultDate filed : Date) (isCoach athleteDutiesOk coachTitleOk : Bool) : Bool :=
  decide (filed ≤ applicationDeadline resultDate) && athleteDutiesOk && (!isCoach || coachTitleOk)

/-! ## Portaria 324/2015 -/

inductive InitiativeKind | grupoOperacional | prr | other
  deriving DecidableEq, Repr

/-- Inputs of the appraisal criteria of art. 5 n.º 2. -/
structure Appraisal where
  kind : InitiativeKind
  fitsAnnexI : Bool          -- a) (Grupos Operacionais)
  fitsTerraFutura : Bool     -- b) (PRR initiatives)
  answersNeeds : Bool        -- c)
  clearCoherent : Bool       -- d)
  overlaps : Bool            -- e)

/-- Source: Portaria 324/2015 [decreto] art. 5 n.º 2 (vigor 2025-04-22). Appraisal done within 15 working days of the closing of the exchange (working-day count is an input). -/
def appraisalOnTime (workingDaysAfterClose : Nat) : Bool := workingDaysAfterClose ≤ 15

/-- Source: Portaria 324/2015 [decreto] art. 5 n.º 3 (vigor 2025-04-22). Overlapping proponents reformulate within 10 days after notification. -/
def reformulationOnTime (overlaps : Bool) (daysAfterNotification : Nat) : Bool :=
  !overlaps || daysAfterNotification ≤ 10

/-- Source: Portaria 324/2015 [decreto] art. 5 n.º 5 (vigor 2025-04-22). Communicated and registered iff criteria a) to d) hold (a) and b) only for their own kind) and there is no overlap. -/
def registered (a : Appraisal) : Bool :=
  (a.kind != .grupoOperacional || a.fitsAnnexI) && (a.kind != .prr || a.fitsTerraFutura) &&
    a.answersNeeds && a.clearCoherent && !a.overlaps

/-- Source: Portaria 324/2015 [decreto] art. 6 n.os 1, 3 (vigor 2025-04-22). Published from the registration date (art. 5 n.º 6: the communication date) for one year. -/
def publishedOn (registration d : Date) : Bool :=
  decide (registration ≤ d) && decide (d < addYears registration 1)

/-! ## Portaria 340/2015 -/

/-- Source: Portaria 340/2015 [decreto] art. 2 n.º 3 (vigor 2018-03-07). Expected stay in a UCP-RNCCI, in days. -/
def ucpExpectedStay : Nat := 30

/-- Source: Portaria 340/2015 [decreto] art. 13-A n.º 1 (vigor 2017-04-23). Stay allowed: 30 days, plus one 30-day extension if the period is spent, objectives unmet and clinically justified. -/
def ucpStayAllowed (objectivesMet clinicallyJustified : Bool) : Nat :=
  if !objectivesMet && clinicallyJustified then ucpExpectedStay + 30 else ucpExpectedStay

/-- Source: Portaria 340/2015 [decreto] art. 15 n.º 2 (vigor 2016-06-15). At least 20 % of the rooms are single rooms. -/
def singleRoomsOk (single total : Nat) : Bool := total * 20 ≤ single * 100

theorem small_unit_needs_single_room (total : Nat) (h : 1 ≤ total) :
    singleRoomsOk 0 total = false := by
  unfold singleRoomsOk; simp; omega

/-- Source: Portaria 340/2015 [decreto] art. 16 (vigor 1900-01-01). Entry into force 60 days after publication (2015-10-08). -/
def p340_entryIntoForce : Date := Date.addDays ⟨2015, 10, 8⟩ 60

example : p340_entryIntoForce = ⟨2015, 12, 7⟩ := by decide

/-! ## Portaria 290/2018 -/

/-- Source: Portaria 290/2018 [decreto] art. 3 n.os 1-2 (vigor 1900-01-01). A start day for the 60 consecutive days of interdiction is valid iff the whole period lies in 2018-11-01..2019-05-15; applies to every eligible vessel whether or not it applied for support. -/
def cessationStartOk (start : Date) : Bool :=
  decide ((⟨2018, 11, 1⟩ : Date).toDays ≤ start.toDays) &&
    decide (start.toDays + 59 ≤ (⟨2019, 5, 15⟩ : Date).toDays)

/-- Source: Portaria 290/2018 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Shipowner informs DGRM within 48 hours of the start of the stop. -/
def stopNoticeOnTime (hoursAfterStart : Nat) : Bool := hoursAfterStart ≤ 48

theorem latest_start_ok : cessationStartOk ⟨2019, 3, 17⟩ = true := by decide
theorem after_latest_start_fails : cessationStartOk ⟨2019, 3, 18⟩ = false := by decide

/-! ## Portaria 58/2020 (annex) -/

/-- Exam codes named in art. 5 n.º 1 b). -/
inductive Exam | hca12 | hist11 | ingl13 | mat16 | filo06 | gd10 | litp15 | port18
  deriving DecidableEq, Repr

/-- Source: Portaria 58/2020 [anexo] art. 5 n.º 1 b) (vigor 2025-03-26). The admissible pairs of entrance exams. -/
def admissiblePair : Exam → Exam → Bool
  | .hca12, .port18 | .hist11, .port18 | .ingl13, .port18 | .mat16, .port18 | .filo06, .port18
  | .gd10, .litp15 => true
  | _, _ => false

/-- Candidate inputs; grades in points on the 0-200 scale. -/
structure Candidate where
  secondary : Bool
  pair : Exam × Exam
  grade1 : Nat
  grade2 : Nat
  aptitudeApt : Bool
  specialRegimeHolder : Bool   -- n.º 2 categories
  priorHigherEdEnrolment : Bool -- n.º 3

/-- Source: Portaria 58/2020 [anexo] art. 5 (vigor 2025-03-26). Admission conditions: habilitação (or n.º 3 prior enrolment), an admissible exam pair with each grade ≥ 9,5 valores, aptitude Apto; n.º 2 holders excluded. -/
def mayApply (c : Candidate) : Bool :=
  !c.specialRegimeHolder && (c.secondary || c.priorHigherEdEnrolment) &&
    admissiblePair c.pair.1 c.pair.2 && 95 ≤ c.grade1 && 95 ≤ c.grade2 && c.aptitudeApt

/-- Source: Portaria 58/2020 [anexo] art. 9 n.º 2 (vigor 2022-02-15). The certificate replaced by a declaration must arrive at least five days before the publication of the final results, else liminar rejection. -/
def certificateOnTime (delivered resultsPublication : Date) : Bool :=
  delivered.toDays + 5 ≤ resultsPublication.toDays

/-- Source: Portaria 58/2020 [anexo] art. 12 n.º 1 (vigor 2022-02-15). Edital published at least 30 days before the aptitude test. -/
def editalOnTime (edital test : Date) : Bool := edital.toDays + 30 ≤ test.toDays

/-- Source: Portaria 58/2020 [anexo] art. 13 n.º 1 (vigor 2025-03-26). Selected iff exams ≥ 95 points, aptitude Apto and aptitude final grade ≥ 100 points (the secondary grade d) only ranks). -/
def selected (examGrade1 examGrade2 aptitudeGrade : Nat) (apt : Bool) : Bool :=
  95 ≤ examGrade1 && 95 ≤ examGrade2 && apt && 100 ≤ aptitudeGrade

theorem exam_thresholds_agree (c : Candidate) (h : mayApply c = true) (g : Nat) (hg : 100 ≤ g) :
    selected c.grade1 c.grade2 g c.aptitudeApt = true := by
  unfold mayApply at h; unfold selected
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨⟨⟨⟨_, _⟩, _⟩, h1⟩, h2⟩, h3⟩ := h
  exact ⟨⟨⟨h1, h2⟩, h3⟩, hg⟩

/-! ## Portaria 255-A/2021 -/

/-- Source: Portaria 255-A/2021 [corpo] art. 9 (vigor 2022-03-29). In force from 19 November (2021) to 30 April 2022, save extension. -/
def p255InForce (d : Date) : Bool := decide ((⟨2021, 11, 19⟩ : Date) ≤ d) && decide (d ≤ ⟨2022, 4, 30⟩)

/-- Source: Portaria 255-A/2021 [corpo] art. 4 n.os 1-2 (vigor 2022-03-01). State co-payment for a professional TRAg: 100 % of the maximum price, only for the first two tests of the user in the calendar month and while the portaria is in force. -/
def tragCoPayment (d : Date) (maxPrice : Cents) (priorTestsThisMonth : Nat) : Cents :=
  if p255InForce d && priorTestsThisMonth < 2 then maxPrice else 0

/-! ## Portaria 111-A/2022 -/

/-- Source: Portaria 111-A/2022 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The formula rate is clamped to the CIEC art. 92 n.º 1 minimum and maximum (parameters). -/
def ispClamp (formula minRate maxRate : Cents) : Cents := max minRate (min formula maxRate)

/-- Source: Portaria 111-A/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Unleaded petrol: reduced by 36,72 € to 489,92 € per 1000 l (cents). -/
def petrolRate : Cents := 48992
/-- Source: Portaria 111-A/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Reduction for unleaded petrol, cents per 1000 l. -/
def petrolReduction : Cents := 3672
/-- Source: Portaria 111-A/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Diesel: reduced by 34,32 € to 308,83 € per 1000 l (cents). -/
def dieselRate : Cents := 30883
/-- Source: Portaria 111-A/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Reduction for diesel, cents per 1000 l. -/
def dieselReduction : Cents := 3432

theorem implied_previous_rates :
    petrolRate + petrolReduction = 52664 ∧ dieselRate + dieselReduction = 34315 := by decide

/-- Source: Portaria 111-A/2022 [decreto] art. 6 (vigor 1900-01-01). In effect from 2022-03-14 to 2022-03-20. -/
def p111InEffect (d : Date) : Bool := decide ((⟨2022, 3, 14⟩ : Date) ≤ d) && decide (d ≤ ⟨2022, 3, 20⟩)

theorem p111_effect_days :
    (⟨2022, 3, 20⟩ : Date).toDays + 1 - (⟨2022, 3, 14⟩ : Date).toDays = 7 := by decide

/-! ## Portaria 352/2024 -/

/-- Activities of art. 2 n.º 2. -/
inductive Activity | teachingResearch | cfiQualifiedJob | highlyQualifiedProfession | relevantEconomicActivity
  | rdStaff | startup
  deriving DecidableEq, Repr

inductive Entity | FCT | AICEP | AT | AICEPorIAPMEI | ANI | StartupPortugal
  deriving DecidableEq, Repr

/-- Source: Portaria 352/2024 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Entity with which the registration request is filed. -/
def competentEntity : Activity → Entity
  | .teachingResearch => .FCT
  | .cfiQualifiedJob => .AICEP
  | .highlyQualifiedProfession => .AT
  | .relevantEconomicActivity => .AICEPorIAPMEI
  | .rdStaff => .ANI
  | .startup => .StartupPortugal

/-- Source: Portaria 352/2024 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Registration deadline: 15 January of the year after becoming resident. -/
def registrationDeadline (residentYear : Nat) : Date := ⟨residentYear + 1, 1, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 2 n.º 3 (vigor 1900-01-01). A new request is needed when the competent entity or the certifying company changes. -/
def newRequestNeeded (oldA newA : Activity) (companyChanged : Bool) : Bool :=
  competentEntity oldA != competentEntity newA || companyChanged

/-- Source: Portaria 352/2024 [decreto] art. 5 (vigor 1900-01-01). Change notice by 15 January of the year after the facts. -/
def changeNoticeDeadline (factYear : Nat) : Date := ⟨factYear + 1, 1, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 4 n.º 3 (vigor 2025-02-26). AT makes the elements to confirm available by the end of February. -/
def atElementsDeadline (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: Portaria 352/2024 [decreto] art. 4 n.º 2 (vigor 2025-02-26). The company confirms the art. 58.º-A n.º 1 c) EBF requirements by 15 March. -/
def companyConfirmDeadline (y : Nat) : Date := ⟨y, 3, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The other entities communicate requests, changes and compliance to AT by 15 February. -/
def entityCommDeadline (y : Nat) : Date := ⟨y, 2, 15⟩

/-- Source: Portaria 352/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). AT informs taxpayers of their registration status by 31 March. -/
def atInfoDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

theorem p352_calendar_ordered (y : Nat) :
    registrationDeadline y < entityCommDeadline (y + 1) ∧
    entityCommDeadline (y + 1) < atElementsDeadline (y + 1) ∧
    atElementsDeadline (y + 1) < companyConfirmDeadline (y + 1) ∧
    companyConfirmDeadline (y + 1) < atInfoDeadline (y + 1) := by
  have h28 : 28 ≤ Date.daysInMonth (y + 1) 2 ∧ Date.daysInMonth (y + 1) 2 ≤ 29 := by
    unfold Date.daysInMonth; cases Date.isLeap (y + 1) <;> simp
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    simp only [registrationDeadline, entityCommDeadline, atElementsDeadline,
      companyConfirmDeadline, atInfoDeadline] <;> apply Nat.lt_of_sub_pos <;> simp only [Date.key] <;> omega

/-- Source: Portaria 352/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Minimum qualification for a highly qualified profession: EQF/ISCED level 8, or level 6 with three years' proven experience. -/
def qualificationOk (level yearsExperience : Nat) : Bool :=
  8 ≤ level || (6 ≤ level && 3 ≤ yearsExperience)

theorem master_without_experience_fails : qualificationOk 7 2 = false := by decide
theorem doctorate_without_experience_ok : qualificationOk 8 0 = true := by decide

end Law.Acts.Varios.P1894
