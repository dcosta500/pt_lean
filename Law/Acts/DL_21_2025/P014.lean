import Law.Common

/-!
# DL 21/2025 (Estatuto da Carreira Diplomática), arts. 52-103 (selected)

## Articles formalized
* 52: vacancies after 31 October go to the extraordinary placement process; temporary provision by
  missão extraordinária for at most 365 days; how that mission time counts for arts. 48 and 49 (n.º 4-6).
* 53 n.º 2: annual plan on the distribution of diplomats due by 30 September.
* 54: missões extraordinárias abroad (periods of at most 180 consecutive days, extendable); recall to Portugal
  (30 days, at most two extensions), the 50 % / 70 % reductions of the abono de atividade diplomática, the
  ministerial exception for recalls longer than 45 days, no transport costs in "demora em serviço".
* 56: representantes especiais (eligible categories, 365-day renewable terms, equivalence to dirigentes).
* 58: SEAE: stay limit (art. 48 n.º 5 plus at most 12 months), top-up allowance (n.º 7), retirement counting
  conditional on contributions (n.º 4 c)), art. 23 cap on SEAE time for category transition (n.º 6).
* 74: abono de instalação (3x / 4x the monthly allowances by post class, -25 % in equipped State housing, one
  per diplomat couple, mission-then-placement case, return allowance 5x with +5 % per companion up to 20 %).
* 75: encarregatura de negócios (95 % from day 30 of absence or day 1 of vacancy; full amount where there is no
  resident head of mission).
* 76 n.º 3: the dependants and class C/D components of the abono de atividade diplomática.
* 77: supplement for internal services (20 %), eligibility and the 90-day non-effectiveness rule.
* 78: death of a diplomat: lump sums, school-year allowance, what is covered per case, authorized companions.
* 80: paid trips to Portugal (1 or 2 per 12 months by class) and family travel for art. 54 missions > 120 days.
* 85 n.º 2: leave complement by distance band; 86: 22-working-day holiday complement in class C/D.
* 91: routing of disciplinary competence between the inspetor-geral and the minister (a, b, g).
* 93: preventive return to internal services: base pay only, at most 90 days.
* 95 n.º 1: suspension of the disciplinary limitation period for translation, at most three months.
* 98: transitional rules n.º 1, 2, 3, 5, 6, 9.
* 103: entry into force 60 days after publication (2025-03-18) and retroactive pay table (2025-01-01).

## Modelling choices and readings
* Post classes A-D are an inductive type; "classe C ou D" is `hardship`. Money in integer cents; percentages
  are applied exactly with `Law.scaled` (result in 10⁻⁵ cent), since the statute does not say how to round.
* 54 n.º 2-4: the length of each extension is not fixed by the text, so it is an input. The recall is modelled
  day by day (`activityShare`). The 45-day exception of n.º 4 can only be used when the total exceeds 45 days:
  `no_exception_up_to_45` shows that a recall of 31-45 days always suffers the 50 % reduction.
* 54 n.º 1 vs 52 n.º 3: art. 54 periods are "prorrogáveis" without a total cap, so a mission under art. 54 can
  last longer than the 365 days of art. 52 n.º 3 (`art54_can_exceed_art52_cap`). Note, not a finding: the two
  provisions have different scopes (art. 52 is the temporary provision of a vacancy).
* 52 n.º 4 and n.º 6: for a non-class-D post, the same mission days count as internal time (art. 49) and, if the
  diplomat is then placed in that post, as permanence there (art. 48): `mission_days_count_twice`. Different
  purposes, so recorded as a note.
* 58 n.º 7: "diferença" is read as a non-negative top-up (no abono when the SEAE net pay is higher).
* 74 n.º 6: the first remuneration position of conselheiro de embaixada (Anexo I) is a parameter.
* 76 n.º 3 b): whether the current posting counts toward the "três anos" is a flag (`countCurrent`).
* 85 n.º 2: distance in metres. The bands are "0-2000 km", "2001-5000", "5001-10 000", "mais de 10 001 km".
  `leave_gap_10001km` / `leave_km_gap_iff`: read literally, a post at 10 001 km (or anywhere in
  ]10 000, 10 001] km, and in ]2000, 2001[, ]5000, 5001[ km with fractional distances) gets no complement.
* 91: a) excludes "titulares dos cargos de direção superior de 1.º grau ou equiparados", but b) and g) mention
  only the 1.º grau (including heads of external services). For "equiparados" the article allocates no one
  (`equiparados_unallocated`); the opening "Sem prejuízo de outras competências estabelecidas por lei" leaves
  room for other law, so this is a note.
* 95 n.º 1: "três meses" is counted with a calendar-month addition clamped to the end of the month (`addMonths`).
* 98 n.º 5: normal pension age per year and the maximum age for public functions are parameters (months);
  the limit of a year from 2025 is `min max (pensionAge y + 4·(y−2024))`. n.º 6 ("só pode beneficiar uma vez")
  is read as freezing the limit of the year in which the diplomat first benefits.
* 103: "60 dias após a sua publicação" is publication date + 60 days = 2025-05-17.

## Findings
* `leave_gap_10001km`, `leave_km_gap_iff`: art. 85 n.º 2 c) is «Entre 5001 km e 10 000 km: quatro
  dias úteis» and d) «Mais de 10 001 km: cinco dias úteis». The limit of d) is wrong: after a band
  that ends at 10 000 km it should be «Mais de 10 000 km», and as written the exact distance of
  10 001 km is in no band. Only the drafting error is claimed. That a post at 10 001 km gives no day
  is the literal result, which nobody would defend: the bands grow with the distance, and d) is the
  open one.

## Left out
53 n.º 1 and 76 n.º 1, 2, 4-6 (judgment criteria for fixing amounts), 54 n.º 6, 58 n.º 1-3 (competence),
78 n.º 1 a)-c) as amounts (they are expenses, modelled only as covered/not covered), 80 n.º 2-3 (limits set by
despacho), 85 n.º 1 and 95 n.º 2 (remissions to general law and the CPA), 98 n.º 4 (the year of the
"30 de setembro" reference date is not stated), n.º 7, 8, 10, 11 (remissions to DL 40-A/98 and maintenance of
seniority).
-/

namespace Law.Acts.DL_21_2025.P014

open Law

/-- Class of an external service (serviço periférico externo). -/
inductive PostClass | A | B | C | D
  deriving DecidableEq, Repr

/-- "classe C ou D". -/
def hardship : PostClass → Bool
  | .C => true
  | .D => true
  | _ => false

/-! ## Article 52 -/

/-- Source: DL 21/2025 [decreto] art. 52 n.º 1 (vigor 2026-05-05). A vacancy in an existing or newly created
external service opened after 31 October of its year is filled by the extraordinary placement process. -/
def extraordinaryProcess (vacancyOpened : Date) : Bool :=
  decide (vacancyOpened > ⟨vacancyOpened.y, 10, 31⟩)

/-- Source: DL 21/2025 [decreto] art. 52 n.º 3 (vigor 2026-05-05). Temporary provision of such a vacancy by
a missão extraordinária: lawful only for a vacancy under n.º 1 and for at most 365 days. -/
def temporaryProvisionOk (vacancyOpened : Date) (missionDays : Nat) : Bool :=
  extraordinaryProcess vacancyOpened && missionDays ≤ 365

/-- Source: DL 21/2025 [decreto] art. 52 n.º 4 (vigor 2026-05-05). Internal-service time counted for art. 49
for a diplomat placed in internal services who served `missionDays` abroad under n.º 3: the mission counts as
internal time, except in a class D service. -/
def internalTimeArt49 (internalDays missionDays : Nat) (cls : PostClass) : Nat :=
  if cls = .D then internalDays else internalDays + missionDays

/-- Source: DL 21/2025 [decreto] art. 52 n.º 5 (vigor 2026-05-05). A diplomat already placed abroad who serves
a mission in another external service is not newly placed: the mission counts as permanence at the origin. -/
def permanenceAtOrigin (originDays missionDays : Nat) : Nat := originDays + missionDays

/-- Source: DL 21/2025 [decreto] art. 52 n.º 6 (vigor 2026-05-05). Mission time (n.º 3) of an internal
diplomat counts for art. 48 as permanence in that external service if he is placed there during the mission. -/
def permanenceArt48 (missionDays : Nat) (placedThereDuringMission : Bool) : Nat :=
  if placedThereDuringMission then missionDays else 0

theorem march_vacancy_ordinary : extraordinaryProcess ⟨2026, 3, 1⟩ = false := by decide
theorem november_vacancy_extraordinary : extraordinaryProcess ⟨2026, 11, 1⟩ = true := by decide

/-- For a non-class-D post, mission days of an internal diplomat later placed there count both as internal
time (art. 49, via n.º 4) and as permanence abroad (art. 48, via n.º 6). -/
theorem mission_days_count_twice (i m : Nat) (cls : PostClass) (h : cls ≠ .D) :
    internalTimeArt49 i m cls = i + m ∧ permanenceArt48 m true = m := by
  simp [internalTimeArt49, permanenceArt48, h]

/-- Class D mission days of an internal diplomat not placed there count neither for art. 49 nor art. 48. -/
theorem classD_mission_counts_nowhere (i m : Nat) :
    internalTimeArt49 i m .D = i ∧ permanenceArt48 m false = 0 := by
  simp [internalTimeArt49, permanenceArt48]

/-! ## Article 53 -/

/-- Source: DL 21/2025 [decreto] art. 53 n.º 2 (vigor 2026-05-05). The secretário-geral's plan for the
balanced distribution of diplomats must be presented to the minister by 30 September of each year. -/
def planOnTime (year : Nat) (presented : Date) : Bool :=
  decide (presented ≤ ⟨year, 9, 30⟩) && presented.y == year

/-! ## Article 54 -/

/-- Source: DL 21/2025 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Each period of a missão extraordinária in
an external service is at most 180 consecutive days; periods are extendable with no total cap. -/
def mission54Ok (periods : List Nat) : Bool := periods.all (· ≤ 180)

/-- Under art. 54 a mission of three 180-day periods (540 days) is lawful, beyond the 365-day cap that
art. 52 n.º 3 places on the temporary provision of a vacancy. -/
theorem art54_can_exceed_art52_cap :
    mission54Ok [180, 180, 180] = true ∧ [180, 180, 180].foldl (· + ·) 0 > 365 := by decide

/-- A recall to Portugal (art. 54 n.º 2): lengths of the first and second extensions (0 = none). -/
structure Recall where
  ext1 : Nat
  ext2 : Nat
  deriving Repr

/-- Source: DL 21/2025 [decreto] art. 54 n.º 2 (vigor 1900-01-01). A recall of a diplomat placed abroad lasts
30 days, extendable at most twice; a second extension presupposes a first one. -/
def recallValid (r : Recall) : Bool := r.ext2 == 0 || r.ext1 > 0

/-- Total length of a recall. -/
def recallDays (r : Recall) : Nat := 30 + r.ext1 + r.ext2

/-- Source: DL 21/2025 [decreto] art. 54 n.º 3 e 4 (vigor 1900-01-01). Share (milli-percent) of the abono de
atividade diplomática kept on day `k` (1-based) of a recall: full for the first 30 days, reduced by 50 % in the
first and 70 % in the second extension, unless the recall exceeds 45 days and the minister keeps it full. -/
def activityShare (r : Recall) (ministerKeepsFull : Bool) (k : Nat) : Rate :=
  if ministerKeepsFull && decide (recallDays r > 45) then 100000
  else if k ≤ 30 then 100000
  else if k ≤ 30 + r.ext1 then 50000
  else 30000

/-- Source: DL 21/2025 [decreto] art. 54 n.º 5 (vigor 1900-01-01). Transport costs are not paid in "demora em
serviço" when the diplomat is already in Portugal. -/
def recallTransportPaid (demora alreadyInPortugal : Bool) : Bool := !(demora && alreadyInPortugal)

/-- A recall of 31 to 45 days always loses half of the activity abono from day 31: the ministerial exception
of n.º 4 is unavailable below 46 days. -/
theorem no_exception_up_to_45 (r : Recall) (keep : Bool) (h1 : r.ext1 > 0) (h2 : recallDays r ≤ 45) :
    activityShare r keep 31 = 50000 := by
  unfold recallDays at h2
  unfold activityShare recallDays
  have : ¬ (30 + r.ext1 + r.ext2 > 45) := by omega
  simp [this]
  omega

/-- The share never rises during a recall without the exception. -/
theorem activityShare_antitone (r : Recall) (j k : Nat) (h : j ≤ k) :
    activityShare r false k ≤ activityShare r false j := by
  unfold activityShare Rate
  simp only [Bool.false_and, Bool.false_eq_true, if_false]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## Article 56 -/

/-- Diplomatic career categories named in this batch (`other` covers the remaining ones). -/
inductive Category | embaixador | ministroPlenipotenciario | conselheiroEmbaixada | secretarioEmbaixada | other
  deriving DecidableEq, Repr

/-- Dirigente grades used for the equivalence of art. 56 n.º 3. -/
inductive Dirigente | superior1 | superior2 | intermedio1
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Embaixadores, ministros plenipotenciários
and conselheiros de embaixada may be appointed special representatives, for renewable terms of 365 days. -/
def specialRepEligible : Category → Bool
  | .embaixador | .ministroPlenipotenciario | .conselheiroEmbaixada => true
  | _ => false

/-- Source: DL 21/2025 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Term of a special representative (days). -/
def specialRepTermDays : Nat := 365

/-- Source: DL 21/2025 [decreto] art. 56 n.º 3 (vigor 1900-01-01). Equivalence, including for pay, of special
representatives to dirigente grades. -/
def specialRepEquivalence : Category → Option Dirigente
  | .embaixador => some .superior1
  | .ministroPlenipotenciario => some .superior2
  | .conselheiroEmbaixada => some .intermedio1
  | _ => none

theorem specialRep_equivalence_total (c : Category) :
    (specialRepEquivalence c).isSome = specialRepEligible c := by cases c <;> rfl

/-! ## Article 58 -/

/-- Source: DL 21/2025 [decreto] art. 48 n.º 5 (vigor 2026-05-05). No diplomat may stay in external services
for an uninterrupted period over eight years (in months). -/
def maxUninterruptedAbroadMonths : Nat := 8 * 12

/-- Source: DL 21/2025 [decreto] art. 23 n.º 1 b) (vigor 1900-01-01). SEAE time counts as external time for
category transition up to six years (in months). -/
def seaeTransitionCapMonths : Nat := 6 * 12

/-- Source: DL 21/2025 [decreto] art. 58 n.º 5 (vigor 1900-01-01). Maximum stay in the SEAE: the art. 48
n.º 5 limit, extendable by at most 12 months to fulfil SEAE contractual obligations. -/
def seaeMaxStayMonths (extensionMonths : Nat) : Nat :=
  maxUninterruptedAbroadMonths + min extensionMonths 12

/-- Source: DL 21/2025 [decreto] art. 58 n.º 6 (vigor 1900-01-01). SEAE time is external time for all
purposes, without prejudice to the art. 23 limit: months counted for category transition. -/
def seaeMonthsForTransition (seaeMonths : Nat) : Nat := min seaeMonths seaeTransitionCapMonths

/-- Source: DL 21/2025 [decreto] art. 58 n.º 4 c) (vigor 1900-01-01). SEAE time counts for retirement only if
the corresponding contributions have been paid. -/
def seaeCountsForRetirement (contributionsPaid : Bool) : Bool := contributionsPaid

/-- Source: DL 21/2025 [decreto] art. 58 n.º 7 (vigor 1900-01-01). Top-up allowance: difference between the
pay and allowances (arts. 71 and 76) for an external service in the same locality and the SEAE net pay,
read as zero when the SEAE pay is higher. -/
def seaeTopUp (ptEntitlement seaeNet : Cents) : Cents := max 0 (ptEntitlement - seaeNet)

/-- Source: DL 21/2025 [decreto] art. 58 n.º 8 (vigor 1900-01-01). The installation allowance (art. 74) and
travel and transport (art. 80) are due only if not provided by the SEAE. -/
def seaeInstallationDue (providedBySeae : Bool) : Bool := !providedBySeae

theorem seaeTopUp_floor (pt net : Cents) : seaeTopUp pt net + net ≥ pt := by
  unfold seaeTopUp Cents at *; omega

/-- With the full extension a diplomat may stay 108 months in the SEAE, of which at most 72 count for
category transition: up to 36 months of SEAE service do not count for that purpose. -/
theorem seae_stay_exceeds_transition_cap :
    seaeMaxStayMonths 12 = 108 ∧ seaeMonthsForTransition (seaeMaxStayMonths 12) = 72 := by decide

/-! ## Article 74 -/

/-- Source: DL 21/2025 [decreto] art. 74 n.º 1 e 2 (vigor 1900-01-01). Multiple of the monthly allowances
(art. 73 n.º 1) paid as installation allowance: 3 in class A/B, 4 in class C/D. -/
def installMultiplier (c : PostClass) : Nat := if hardship c then 4 else 3

/-- Source: DL 21/2025 [decreto] art. 74 n.º 1 a 5 (vigor 1900-01-01). Installation allowance (10⁻⁵ cent) on
placement abroad or transfer between external services: due if the localities differ or if a diplomat on
mission is placed in the service where he serves (n.º 5); only one spouse of a diplomat couple placed in the
same service or locality receives it (n.º 4); reduced by 25 % in equipped State housing (n.º 3). -/
def installAllowance (c : PostClass) (monthlySum : Cents) (differentLocality missionThenPlacedSamePost
    spouseAlreadyReceives stateHousingEquipped : Bool) : Int :=
  if (differentLocality || missionThenPlacedSamePost) && !spouseAlreadyReceives then
    scaled (installMultiplier c * monthlySum) (if stateHousingEquipped then 75000 else 100000)
  else 0

/-- Source: DL 21/2025 [decreto] art. 74 n.º 7 (vigor 1900-01-01). Increase (milli-percent) of 5 % per
authorized companion who lived abroad with the diplomat, up to 20 %. -/
def companionIncrease (companions : Nat) : Rate := min (5000 * (companions : Int)) 20000

/-- Source: DL 21/2025 [decreto] art. 74 n.º 6 e 7 (vigor 1900-01-01). Allowance (10⁻⁵ cent) on transfer to
internal services after a placement under arts. 44, 51, 52, 58 or 59 of at least two years: five times the
first remuneration position of conselheiro de embaixada, increased per companion. -/
def returnInstallAllowance (firstPosConselheiro : Cents) (qualifyingArticle : Bool) (monthsPlaced : Nat)
    (companions : Nat) : Int :=
  if qualifyingArticle && monthsPlaced ≥ 24 then
    scaled (5 * firstPosConselheiro) (100000 + companionIncrease companions)
  else 0

theorem companionIncrease_cap (n : Nat) (h : 4 ≤ n) : companionIncrease n = 20000 := by
  unfold companionIncrease Rate; omega

theorem companionIncrease_le (n : Nat) : companionIncrease n ≤ 20000 := by
  unfold companionIncrease Rate; omega

/-- Equipped State housing in a C/D post still pays exactly three monthly sums (4 × 75 %), the A/B amount. -/
theorem hardship_housing_equals_plain (s : Cents) (b : Bool) :
    installAllowance .C s true b false true = installAllowance .A s true b false false := by
  cases b <;> simp [installAllowance, installMultiplier, hardship, scaled] <;> omega

/-! ## Article 75 -/

/-- Situation of the head of mission being replaced. -/
inductive ChiefSituation | absent | vacant
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 75 n.º 1 (vigor 1900-01-01). Day (1-based, consecutive) of interim
substitution from which the chargé d'affaires allowance is due: day 30 in absence, day 1 in vacancy. -/
def chargeFromDay : ChiefSituation → Nat
  | .absent => 30
  | .vacant => 1

/-- Source: DL 21/2025 [decreto] art. 75 n.º 1 e 2 (vigor 1900-01-01). Share (milli-percent) of the head of
mission's activity abono paid: 95 % when replacing a resident head; the full amount fixed for a resident head
where no resident head is accredited. -/
def chargeShare (residentChief : Bool) : Rate := if residentChief then 95000 else 100000

/-- Number of days of an interim substitution of `n` consecutive days that carry the allowance. -/
def chargePaidDays (s : ChiefSituation) (n : Nat) : Nat := n + 1 - chargeFromDay s

theorem absent_29_days_unpaid : chargePaidDays .absent 29 = 0 := by decide

theorem nonresident_pays_more : chargeShare false > chargeShare true := by decide

/-! ## Article 76 -/

/-- Source: DL 21/2025 [decreto] art. 76 n.º 3 a) (vigor 1900-01-01). Dependants component: due when the
dependants demonstrably live with the diplomat in the external service. -/
def dependantsComponent (dependantsResiding : Bool) : Bool := dependantsResiding

/-- Source: DL 21/2025 [decreto] art. 76 n.º 3 b) (vigor 1900-01-01). Class C/D component: due in a C/D post
when the diplomat has been placed at least three years in C/D posts; `countCurrent` says whether the current
posting counts toward the three years. -/
def hardshipComponent (current : PostClass) (priorMonthsCD currentMonths : Nat) (countCurrent : Bool) : Bool :=
  hardship current && decide (priorMonthsCD + (if countCurrent then currentMonths else 0) ≥ 36)

/-! ## Article 77 -/

/-- Situation of a diplomat in internal services. -/
structure InternalSituation where
  placedInternalOrMNEBody : Bool
  inCabinetOrSovereignOrgan : Bool
  daysWithoutAssignment : Nat
  deriving Repr

/-- Source: DL 21/2025 [decreto] art. 77 n.º 1 e 3 (vigor 1900-01-01). Eligibility for the supplement:
placed in internal services or an MNE body, not in a ministerial cabinet or with an organ of sovereignty, and in
effective functions (not without assignment or functions for more than 90 days). -/
def supplementEligible (s : InternalSituation) : Bool :=
  s.placedInternalOrMNEBody && !s.inCabinetOrSovereignOrgan && decide (s.daysWithoutAssignment ≤ 90)

/-- Source: DL 21/2025 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Monthly supplement (10⁻⁵ cent): 20 % of
the gross salary of the category and position, whatever the pay regime. -/
def internalSupplement (s : InternalSituation) (grossSalary : Cents) : Int :=
  if supplementEligible s then scaled grossSalary 20000 else 0

/-! ## Article 78 -/

/-- Who died. -/
inductive Deceased | diplomatAbroad | internalDiplomatOnMissionAbroad | companionAbroad
  deriving DecidableEq, Repr

/-- Items borne by the MNE. -/
structure DeathCover where
  funeralAndRepatriation : Bool
  familyReturnAndFinalReturn : Bool
  goodsTransport : Bool
  lumpSums : Bool
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 78 n.º 1, 4 e 5 (vigor 1900-01-01). Items borne by the MNE: all of
n.º 1 for a diplomat placed abroad; funeral, repatriation and travel of one companion for an internal diplomat
dying on mission abroad (n.º 4); n.º 1 a) and b) for a companion dying abroad (n.º 5). -/
def deathCover : Deceased → DeathCover
  | .diplomatAbroad => ⟨true, true, true, true⟩
  | .internalDiplomatOnMissionAbroad => ⟨true, false, false, false⟩
  | .companionAbroad => ⟨true, true, false, false⟩

/-- Source: DL 21/2025 [decreto] art. 78 n.º 1 d) e e) e n.º 2 (vigor 1900-01-01). One-off sum paid to the
heirs: one month of the activity and housing allowances plus five times the gross remuneration. -/
def deathLumpSum (activity housing grossRemuneration : Cents) : Cents :=
  activity + housing + 5 * grossRemuneration

/-- Source: DL 21/2025 [decreto] art. 78 n.º 3 (vigor 1900-01-01). Monthly amount (10⁻⁵ cent) due to
dependent children when the death occurs during the school year, until it ends: 50 % of the activity abono. -/
def orphanSchoolYearAllowance (deathDuringSchoolYear : Bool) (activity : Cents) : Int :=
  if deathDuringSchoolYear then scaled activity 50000 else 0

/-- Source: DL 21/2025 [decreto] art. 78 n.º 6 (vigor 1900-01-01). Authorized companions: the persons in
art. 13 n.º 4 CIRS, or ascendants living in common household with the diplomat. -/
def authorizedCompanion (cirs13n4 ascendantCommonHousehold : Bool) : Bool :=
  cirs13n4 || ascendantCommonHousehold

theorem lumpSums_only_for_posted_diplomat (d : Deceased) :
    (deathCover d).lumpSums = true ↔ d = .diplomatAbroad := by cases d <;> decide

/-! ## Article 80 -/

/-- Source: DL 21/2025 [decreto] art. 80 n.º 4 e 5 (vigor 1900-01-01). Paid trips to Portugal per 12-month
period for the diplomat and authorized companions: one in class A/B, two in class C/D. -/
def homeTripsPer12Months (c : PostClass) : Nat := if hardship c then 2 else 1

/-- Source: DL 21/2025 [decreto] art. 80 n.º 6 (vigor 1900-01-01). Family travel is paid for a missão
extraordinária under art. 54 n.º 1 of more than 120 days. -/
def familyTravelPaid (missionDays : Nat) : Bool := decide (missionDays > 120)

/-- A single maximal art. 54 n.º 1 period (180 days) already triggers family travel; 120 days does not. -/
theorem family_travel_threshold : familyTravelPaid 180 = true ∧ familyTravelPaid 120 = false := by decide

/-! ## Articles 85 and 86 -/

/-- Source: DL 21/2025 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Annual leave complement (working days)
for travel to Portugal by distance in metres: 0-2000 km 2, 2001-5000 km 3, 5001-10 000 km 4, "mais de
10 001 km" 5; `none` where the literal bands give nothing. -/
def leaveComplement (metres : Nat) : Option Nat :=
  if metres ≤ 2000000 then some 2
  else if 2001000 ≤ metres ∧ metres ≤ 5000000 then some 3
  else if 5001000 ≤ metres ∧ metres ≤ 10000000 then some 4
  else if metres > 10001000 then some 5
  else none

/-- Integer-kilometre reading of art. 85 n.º 2. -/
def leaveComplementKm (km : Nat) : Option Nat := leaveComplement (km * 1000)

/-- Finding: read literally, 10 001 km is in no band. Only the error in the limit of d) is claimed,
not that a post at that distance gives no day. -/
theorem leave_gap_10001km : leaveComplementKm 10001 = none := by decide

/-- In whole kilometres 10 001 km is the only distance that the literal bands leave out. -/
theorem leave_km_gap_iff (km : Nat) : leaveComplementKm km = none ↔ km = 10001 := by
  unfold leaveComplementKm leaveComplement
  constructor
  · intro h
    split at h <;> (try split at h) <;> (try split at h) <;> (try split at h) <;> simp_all <;> omega
  · intro h; subst h; decide

/-- With fractional distances the gaps also include ]2000, 2001[ km. -/
theorem leave_gap_2000_5km : leaveComplement 2000500 = none := by decide

/-- Source: DL 21/2025 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Annual holiday complement of 22 working days
in class C/D posts. -/
def holidayComplement (c : PostClass) : Nat := if hardship c then 22 else 0

/-- Most extra days a year (arts. 85 and 86 together): 27 in a C/D post beyond 10 001 km. -/
theorem max_extra_days (c : PostClass) (m : Nat) (k : Nat) (h : leaveComplement m = some k) :
    holidayComplement c + k ≤ 27 := by
  unfold leaveComplement at h
  have hk : k ≤ 5 := by
    split at h <;> (try split at h) <;> (try split at h) <;> (try split at h) <;> simp_all <;> omega
  cases c <;> simp [holidayComplement, hardship] <;> omega

/-! ## Article 91 -/

/-- Position of the diplomat subject to disciplinary proceedings. -/
inductive Rank | superior1 | equiparadoSuperior1 | other
  deriving DecidableEq, Repr

/-- Who acts on disciplinary proceedings under art. 91. -/
inductive Route | inspectorInstitutes | submittedToMinister | notAllocated
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 91 a) e b) (vigor 1900-01-01). The inspetor-geral institutes proceedings
except against holders of direção superior de 1.º grau "ou equiparados"; proceedings against holders of the
1.º grau (including heads of external services) are submitted to ministerial decision. -/
def disciplinaryRoute : Rank → Route
  | .other => .inspectorInstitutes
  | .superior1 => .submittedToMinister
  | .equiparadoSuperior1 => .notAllocated

/-- Source: DL 21/2025 [decreto] art. 91 g) (vigor 1900-01-01). Preventive suspension: decided by the
inspetor-geral, or proposed by him to the minister for a holder of direção superior de 1.º grau. -/
def suspensionByInspector (r : Rank) : Bool := r != .superior1

theorem equiparados_unallocated : disciplinaryRoute .equiparadoSuperior1 = .notAllocated := rfl

/-! ## Article 93 -/

/-- Source: DL 21/2025 [decreto] art. 93 (vigor 1900-01-01). Days of preventive return to internal services
of a diplomat suspended while abroad: until the decision, at most 90 days. -/
def preventiveReturnDays (daysToDecision : Nat) : Nat := min daysToDecision 90

/-- Source: DL 21/2025 [decreto] art. 93 (vigor 1900-01-01). Pay during the preventive return: base pay is
kept, the diplomatic activity component is lost. -/
def preventiveReturnPay (base _activityComponent : Cents) : Cents := base

/-! ## Article 95 -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 21/2025 [decreto] art. 95 n.º 1 (vigor 1900-01-01). End of the suspension of the disciplinary
limitation period while a translation of a foreign-language document is obtained: when it is obtained, at
most three months after the start. -/
def translationSuspensionEnd (start obtained : Date) : Date :=
  if obtained ≤ addMonths start 3 then obtained else addMonths start 3

/-- Days by which the limitation period is extended. -/
def translationSuspensionDays (start obtained : Date) : Nat :=
  (translationSuspensionEnd start obtained).toDays - start.toDays

example : translationSuspensionDays ⟨2026, 1, 10⟩ ⟨2026, 12, 1⟩ = 90 := by decide +kernel
example : translationSuspensionDays ⟨2026, 7, 1⟩ ⟨2026, 12, 1⟩ = 92 := by decide +kernel

/-! ## Article 103 -/

/-- Source: DL 21/2025 [decreto] art. 103 n.º 1 (vigor 1900-01-01). Entry into force 60 days after
publication (Diário da República of 2025-03-18). -/
def entryIntoForce : Date := Date.addDays ⟨2025, 3, 18⟩ 60

/-- Source: DL 21/2025 [decreto] art. 103 n.º 2 (vigor 1900-01-01). The Anexo I pay table produces effects
from 1 January 2025. -/
def payTableEffects : Date := ⟨2025, 1, 1⟩

theorem entryIntoForce_eq : entryIntoForce = ⟨2025, 5, 17⟩ := by decide

/-- The pay table applies retroactively, about four and a half months before the decree is in force. -/
theorem payTable_retroactive : payTableEffects < entryIntoForce ∧
    entryIntoForce.toDays - payTableEffects.toDays = 136 := by decide +kernel

/-! ## Article 98 -/

/-- Source: DL 21/2025 [decreto] art. 98 n.º 1 (vigor 1900-01-01). The class C/D requirement of art. 21
n.º 2 c) applies unless the diplomat was secretário or conselheiro de embaixada on the entry into force. -/
def art21cApplies (categoryAtEntry : Category) : Bool :=
  !(categoryAtEntry == .secretarioEmbaixada || categoryAtEntry == .conselheiroEmbaixada)

/-- Source: DL 21/2025 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Deadline for the social-security portaria:
six months from the entry into force. -/
def portariaDeadline : Date := addMonths entryIntoForce 6

theorem portariaDeadline_eq : portariaDeadline = ⟨2025, 11, 17⟩ := by decide

/-- Source: DL 21/2025 [decreto] art. 98 n.º 3 (vigor 1900-01-01). The art. 48 n.º 5 limit (months) is
extended by one year for diplomats posted abroad on the entry into force who need it to meet the art. 48 n.º 1
minimum or maximum stays. -/
def transitionalAbroadLimitMonths (postedAbroadAtEntry needsIt : Bool) : Nat :=
  maxUninterruptedAbroadMonths + (if postedAbroadAtEntry && needsIt then 12 else 0)

/-- Source: DL 21/2025 [decreto] art. 98 n.º 5 (vigor 1900-01-01). Age limit (months) for external services
in year `y` ≥ 2025: normal pension age of the year plus four months per year from 2025, up to the maximum age
for public functions (art. 50). -/
def transitionalAgeLimit (pensionAge : Nat → Nat) (maxAge y : Nat) : Nat :=
  min maxAge (pensionAge y + 4 * (y - 2024))

/-- Source: DL 21/2025 [decreto] art. 98 n.º 6 (vigor 1900-01-01). The extension benefits a diplomat once: his
limit is that of the year in which he first benefits. -/
def personalAgeLimit (pensionAge : Nat → Nat) (maxAge firstBenefitYear : Nat) : Nat :=
  transitionalAgeLimit pensionAge maxAge firstBenefitYear

/-- Source: DL 21/2025 [decreto] art. 98 n.º 9 (vigor 1900-01-01). Diplomats in disponibilidade on the entry
into force stay in that situation. -/
def staysInDisponibilidade (inDisponibilidadeAtEntry : Bool) : Bool := inDisponibilidadeAtEntry

theorem ageLimit_le_max (p : Nat → Nat) (mx y : Nat) : transitionalAgeLimit p mx y ≤ mx := by
  unfold transitionalAgeLimit; omega

/-- If the pension age does not decrease, the transitional limit does not decrease from year to year. -/
theorem ageLimit_mono (p : Nat → Nat) (mx y : Nat) (hp : p y ≤ p (y + 1)) :
    transitionalAgeLimit p mx y ≤ transitionalAgeLimit p mx (y + 1) := by
  unfold transitionalAgeLimit; omega

/-- The transition ends: from year 2024 + ⌈max/4⌉ on, the limit is the maximum age, whatever the pension age. -/
theorem ageLimit_reaches_max (p : Nat → Nat) (mx y : Nat) (h : 2024 + mx / 4 + 1 ≤ y) :
    transitionalAgeLimit p mx y = mx := by
  unfold transitionalAgeLimit; omega

end Law.Acts.DL_21_2025.P014
