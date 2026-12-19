import Law.Common

/-!
# Azores Regional Budget 2019 (DLR 1/2019/A), batch 007: OPRAA, freezes, recruitment, debt, active operations,
shareholdings, spending powers, caução, tax benefits, social supplements, teachers, school meals, labour certificate

## Articles formalized
DLR 1/2019/A arts. 2 (OPRAA), 3 (cativação), 9 (≥ 200 recruitment procedures by September 2020), 14 (loan
ceiling), 16 (active operations), 18 (sale of shareholdings), 26 (spending powers), 29 (caução), 35 (contractual tax
benefits), 43 (remuneração complementar +12 %), 44 (family-allowance supplement +6 %), 49 (teachers' caducity
compensation), 50 (teaching-practice support), 52 (meal compensation at EBS Mouzinho da Silveira), 67 («Responsabilidade
Laboral» certificate). Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Values fixed by other acts (the 2018 amounts of the
  remuneração complementar and of the family supplement, the maximum meal cost of DLR 18/2007/A anexo art. 109
  n.º 1) are parameters. Judgment calls ("razões excecionais", "setores considerados estratégicos", "reconhecida e
  notória relevância estratégica", "apoios sociais") are named `Bool` inputs.
* Art. 2 n.º 5: island share kept exact as a numerator over `4·n·P·A·100000` (investment share in milli-percent);
  `art2_shares_sum` proves the four 25 % parts exhaust the island pool for two islands.
* Art. 9: "até setembro de 2020" read as on or before 30 September 2020; "pelo menos duzentos" inclusive.
* Art. 14: refinancing ≤ € 163.55 M, the rest of the € 223.55 M (€ 60 M) for FEEI-cofunded projects; n.º 1 b)
  (all debt from liquidated public companies) and n.º 2 (consolidation debt) are on top and unbounded here.
* Art. 18 n.º 2: the SATA Internacional exception lifts the strategic-sector bar only for partial sale up to 49 % of
  the indirect holding, read as cumulative. N.º 3: a sale complies only if the special commission is set up and the
  corruption-risk plan drawn up.
* Art. 26: limits inclusive ("até"); the Council of the Government has no limit.
* Art. 29 with DLR 27/2015/A art. 43 n.º 2 (read from the DB): no caução below € 200 000, otherwise 2 % of the price;
  the caução jumps from 0 to € 4 000 at € 200 000 (`art29_cliff`). A design choice, noted only.
* Art. 35: "valor superior a" is strict. Where several thresholds apply the lowest is taken; n.º 3 is excluded for a
  delocalisation (n.º 4). N.º 4 says "aplica-se o disposto no n.º 1"; read as excluding only n.º 3, so a delocalised
  project on Terceira that also meets n.º 2 b) keeps the € 200 000 threshold (a literal reading would raise it to
  € 2 M). Note, not a finding: n.º 4 addresses n.º 3 only.
* Art. 49: "31 de dezembro do ano letivo seguinte" read as 31 December of the calendar year in which the next school
  year starts (input); payment from the next 1 January (n.º 2).
* Art. 52: the percentages apply to the maximum meal cost (n.º 2) and give the daily individual maximum; nothing is
  due if the pupil is absent that day (n.º 4) or if the school does not meet both conditions of n.º 3.
* Art. 67 c): "mais de 75 %" strict; d): at least one worker with disability; a): pay strictly above the sector
  average.

## Findings
None.

## Left out
Art. 2 n.os 1, 2, 6; art. 3 (the amount released is discretionary, only its conditions are modelled); art. 26 n.º 2
(delegation); art. 35 n.º 5 (publication duty); art. 50 n.º 4; art. 67 n.º 1 (instruction to create the certificate
in 2019).
-/

namespace Law.Acts.DLR_1_2019_A.P007

open Law

/-! ## Art. 2 — OPRAA -/

/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). OPRAA total for 2019: € 1 000 000. -/
def opraaTotal : Cents := 100000000
/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). Island-scope projects: € 800 000. -/
def opraaIsland : Cents := 80000000
/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). Regional-scope projects: € 200 000. -/
def opraaRegional : Cents := 20000000
/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 4 (vigor 1900-01-01). 20 % of the island pool is earmarked for youth
projects (cents). -/
def opraaYouth : Cents := opraaIsland * 20000 / 100000

theorem opraa_parts_sum : opraaIsland + opraaRegional = opraaTotal := by decide
theorem opraa_youth_value : opraaYouth = 16000000 := by decide

/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 5 (vigor 1900-01-01). Numerator of an island's share of the island pool
over `4·n·P·A·100000`: 25 % equal parts + 25 % population + 25 % area + 25 % × share of n-1 budgeted public
investment (`invShare` in milli-percent). -/
def islandWeight (n P A pop area invShare : Nat) : Nat :=
  P * A * 100000 + n * pop * A * 100000 + n * P * area * 100000 + n * P * A * invShare

/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 5 (vigor 1900-01-01). Common denominator of the formula. -/
def islandDenom (n P A : Nat) : Nat := 4 * n * P * A * 100000

/-- With two islands the four 25 % parts exhaust the island pool exactly. -/
theorem art2_shares_sum (p1 p2 a1 a2 s1 s2 : Nat) (hs : s1 + s2 = 100000) :
    islandWeight 2 (p1 + p2) (a1 + a2) p1 a1 s1 + islandWeight 2 (p1 + p2) (a1 + a2) p2 a2 s2
      = islandDenom 2 (p1 + p2) (a1 + a2) := by
  unfold islandWeight islandDenom
  rw [← hs]
  grind

/-! ## Art. 3 — cativação -/

/-- Source: DLR 1/2019/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). 6 % of the goods-and-services budget is frozen
(exact, 10⁻⁵ cent). -/
def captive (goodsServicesBudget : Cents) : Int := scaled goodsServicesBudget 6000

/-- Source: DLR 1/2019/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). A release is valid only for exceptional reasons,
authorised by the finance member, within the frozen amount. -/
def releaseValid (exceptional authorisedByFinance : Bool) (released frozen : Int) : Bool :=
  exceptional && authorisedByFinance && decide (0 ≤ released) && decide (released ≤ frozen)

/-! ## Art. 9 — recruitment procedures -/

/-- Source: DLR 1/2019/A [corpo] art. 9 (vigor 1900-01-01). The Government meets the commitment if at least 200
procedures (public-service employment contracts, education and health) are opened by 30 September 2020;
`openings` lists the opening date of each procedure. -/
def recruitmentCommitmentMet (openings : List Date) : Bool :=
  decide (200 ≤ (openings.filter (fun d => decide (d ≤ ⟨2020, 9, 30⟩))).length)

/-! ## Art. 14 — loans -/

/-- Source: DLR 1/2019/A [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). Loan ceiling € 223 550 000. -/
def loanCeiling : Cents := 22355000000
/-- Source: DLR 1/2019/A [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). Refinancing part € 163 550 000. -/
def refinancing : Cents := 16355000000

/-- Source: DLR 1/2019/A [corpo] art. 14 n.os 1 a) e 2 (vigor 1900-01-01). Loans within the authorisation:
refinancing ≤ € 163.55 M, FEEI-project loans ≤ the remainder; consolidation debt (n.º 2) is outside the limit. -/
def borrowingAuthorised (refin feei : Cents) : Bool :=
  decide (0 ≤ refin) && decide (0 ≤ feei) && decide (refin ≤ refinancing) &&
  decide (feei ≤ loanCeiling - refinancing)

theorem feei_part : loanCeiling - refinancing = 6000000000 := by decide

/-! ## Art. 16 — active operations -/

/-- Source: DLR 1/2019/A [corpo] art. 16 (vigor 1900-01-01). Active operations up to € 40 000 000. -/
def activeOpsWithin (ops : Cents) : Bool := decide (ops ≤ 4000000000)

/-! ## Art. 18 — shareholdings -/

/-- Source: DLR 1/2019/A [corpo] art. 18 n.os 1 e 2 (vigor 1900-01-01). Sale allowed except in strategic /
first-necessity sectors; SATA Internacional - Azores Airlines may be sold in part, up to 49 % of the indirect
holding (cumulative share sold, milli-percent). -/
def saleAllowed (isSataInternacional strategic : Bool) (cumulativeShareSold : Rate) : Bool :=
  if isSataInternacional then decide (cumulativeShareSold ≤ 49000) else !strategic

/-- Source: DLR 1/2019/A [corpo] art. 18 n.º 3 (vigor 1900-01-01). A sale complies only if a special monitoring
commission is constituted and the Government drew up a corruption-risk prevention plan. -/
def saleCompliant (isSata strategic : Bool) (share : Rate) (commission riskPlan : Bool) : Bool :=
  saleAllowed isSata strategic share && commission && riskPlan

/-- The SATA exception never lets a majority of the holding go. -/
theorem sata_never_majority (s : Bool) (x : Rate) (h : saleAllowed true s x = true) : x < 50000 := by
  unfold saleAllowed at h
  simp only [if_true, decide_eq_true_eq] at h
  unfold Rate at *; omega

/-! ## Art. 26 — spending powers -/

/-- Authorities of art. 26 n.º 1. -/
inductive Authority
  | directorRegional    -- a) also top organs of services with administrative autonomy
  | autonomousBody      -- b) top organs of bodies with administrative and financial autonomy
  | secretary           -- c) vice-president, regional secretaries and under-secretaries
  | president           -- d)
  | council             -- e)
  deriving DecidableEq, Repr

/-- Source: DLR 1/2019/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Spending limit of each authority (`none` = no
limit). -/
def spendingLimit : Authority → Option Cents
  | .directorRegional => some 10000000
  | .autonomousBody => some 20000000
  | .secretary => some 100000000
  | .president => some 400000000
  | .council => none

/-- Source: DLR 1/2019/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Whether an authority may authorise an expense
on public works, leasing or acquisition of goods and services (limits inclusive). -/
def mayAuthorise (a : Authority) (amount : Cents) : Bool :=
  match spendingLimit a with
  | some l => decide (amount ≤ l)
  | none => true

/-- The lowest authority competent for an amount. -/
def lowestCompetent (amount : Cents) : Authority :=
  if amount ≤ 10000000 then .directorRegional
  else if amount ≤ 20000000 then .autonomousBody
  else if amount ≤ 100000000 then .secretary
  else if amount ≤ 400000000 then .president
  else .council

theorem lowestCompetent_competent (x : Cents) : mayAuthorise (lowestCompetent x) x = true := by
  unfold lowestCompetent
  split <;> (try split) <;> (try split) <;> (try split) <;>
    simp_all [mayAuthorise, spendingLimit]

/-! ## Art. 29 — caução -/

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). No caução for prices below € 200 000. -/
def cauçãoExemptBelow : Cents := 20000000

/-- Source: DLR 1/2019/A [corpo] art. 29 (vigor 1900-01-01). Caução in the contracts of DLR 27/2015/A art. 43
n.º 1: 2 % of the contract price (exact, 10⁻⁵ cent), none below € 200 000. -/
def caução (price : Cents) : Int :=
  if price < cauçãoExemptBelow then 0 else scaled price 2000

theorem art29_cliff : caução 19999999 = 0 ∧ caução 20000000 = 400000 * 100000 := by decide

/-! ## Art. 35 — contractual tax benefits -/

/-- Azores islands. -/
inductive Island
  | corvo | flores | faial | pico | saoJorge | graciosa | santaMaria | terceira | saoMiguel
  deriving DecidableEq, Repr

/-- Source: DLR 1/2019/A [corpo] art. 35 n.º 2 a) (vigor 1900-01-01). Islands with the € 400 000 threshold. -/
def smallIsland : Island → Bool
  | .terceira | .saoMiguel => false
  | _ => true

/-- Source: DLR 1/2019/A [corpo] art. 35 n.os 1 a 4 (vigor 1900-01-01). Investment threshold (to be strictly
exceeded): € 2 M; € 400 000 on the small islands; € 200 000 for marine biotechnology / aquaculture with R&D
≥ 10 % of the planned investment; € 1 M on Terceira for job-creating projects unless delocalised from another
island. The lowest applicable threshold is taken. -/
def threshold (isl : Island) (biotech : Bool) (rdSpend investment : Cents) (createsJobs delocalised : Bool) :
    Cents :=
  let t1 : Cents := 200000000
  let t2 : Cents := if smallIsland isl then min t1 40000000 else t1
  let t3 : Cents := if biotech && decide (rdSpend * 10 ≥ investment) then min t2 20000000 else t2
  if isl = .terceira && createsJobs && !delocalised then min t3 100000000 else t3

/-- Source: DLR 1/2019/A [corpo] art. 35 n.º 1 (vigor 1900-01-01). Project relevant for contractual tax benefits:
value above the threshold and recognised strategic relevance. -/
def relevantProject (isl : Island) (biotech : Bool) (rd inv : Cents) (jobs deloc strategic : Bool) : Bool :=
  strategic && decide (threshold isl biotech rd inv jobs deloc < inv)

/-- Exactly € 2 M is not enough on São Miguel ("superior a"). -/
theorem art35_strict : relevantProject .saoMiguel false 0 200000000 true false true = false := by decide

/-- On Terceira, creating jobs halves the threshold, unless the activity is delocalised from another island. -/
theorem art35_terceira_delocalisation :
    threshold .terceira false 0 150000000 true false = 100000000 ∧
    threshold .terceira false 0 150000000 true true = 200000000 := by decide

/-! ## Arts. 43, 44 — regional supplements -/

/-- Source: DLR 1/2019/A [corpo] art. 43 (vigor 1900-01-01). Remuneração complementar regional updated by 12 % from
1 January 2019 (exact, 10⁻⁵ cent). -/
def remComplementar2019 (amount2018 : Cents) : Int := scaled amount2018 112000

/-- Source: DLR 1/2019/A [corpo] art. 44 (vigor 1900-01-01). Complemento açoriano ao abono de família updated by
6 % from 1 January 2019 (exact, 10⁻⁵ cent). -/
def familySupplement2019 (amount2018 : Cents) : Int := scaled amount2018 106000

/-! ## Art. 49 — teachers' caducity compensation -/

/-- Source: DLR 1/2019/A [corpo] art. 49 n.os 1 e 2 (vigor 1900-01-01). Compensation for caducity of a fixed-term
teacher contract: `none` if a new successive contract is signed by 31 December of the next school year (calendar
year `nextSchoolYearStart`); otherwise payable from 1 January of the following year. -/
def compensationPayableFrom (nextSchoolYearStart : Nat) (newContract : Option Date) : Option Date :=
  match newContract with
  | some d => if d ≤ ⟨nextSchoolYearStart, 12, 31⟩ then none else some ⟨nextSchoolYearStart + 1, 1, 1⟩
  | none => some ⟨nextSchoolYearStart + 1, 1, 1⟩

/-! ## Art. 50 — teaching-practice support -/

/-- Source: DLR 1/2019/A [corpo] art. 50 n.os 1 e 2 (vigor 1900-01-01). Request to the Regional Director plus the
cumulative requirements a) to e) for support with the supervisor's travel costs (still discretionary: "poderá"). -/
def internshipEligible (requested residentStudyingOutside sameParishDomicile azoresTaxDomicile
    holdsTeachingQualification costsCoveredByInstitution : Bool) : Bool :=
  requested && residentStudyingOutside && sameParishDomicile && azoresTaxDomicile &&
  !holdsTeachingQualification && !costsCoveredByInstitution

/-- Source: DLR 1/2019/A [corpo] art. 50 n.º 3 (vigor 1900-01-01). Repayment of the full amount spent, within three
years of completing the master's. -/
def repaymentDeadline (completion : Date) : Date := ⟨completion.y + 3, completion.m, completion.d⟩

/-! ## Art. 52 — meal compensation -/

/-- Source: DLR 1/2019/A [corpo] art. 52 n.º 2 (vigor 1900-01-01). Percentage of the maximum meal cost per income
bracket (I to V), milli-percent; `none` outside the brackets. -/
def mealRate : Nat → Option Rate
  | 1 => some 100000
  | 2 => some 80000
  | 3 => some 60000
  | 4 => some 40000
  | 5 => some 20000
  | _ => none

/-- Source: DLR 1/2019/A [corpo] art. 52 n.os 1, 3 e 4 (vigor 1900-01-01). Daily individual compensation (exact,
10⁻⁵ cent): due only when the school has no canteen nor access to another school's, and no outsourced meals; not
due on a day of absence. `maxMealCost` is the cost of DLR 18/2007/A anexo art. 109 n.º 1 (parameter). -/
def mealCompensation (noCanteenNorAccess noOutsourcing present : Bool) (bracket : Nat) (maxMealCost : Cents) :
    Int :=
  if noCanteenNorAccess && noOutsourcing && present then
    match mealRate bracket with
    | some r => scaled maxMealCost r
    | none => 0
  else 0

/-- Compensation decreases as the income bracket rises, and never exceeds the maximum meal cost. -/
theorem meal_monotone (c : Cents) (h : 0 ≤ c) (b : Nat) (hb : 1 ≤ b) (hb5 : b < 5) :
    mealCompensation true true true (b + 1) c ≤ mealCompensation true true true b c ∧
    mealCompensation true true true b c ≤ scaled c 100000 := by
  unfold Cents at *
  have : b = 1 ∨ b = 2 ∨ b = 3 ∨ b = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;>
    simp [mealCompensation, mealRate, scaled] <;> omega

/-! ## Art. 67 — «Responsabilidade Laboral» certificate -/

/-- Source: DLR 1/2019/A [corpo] art. 67 n.º 2 (vigor 1900-01-01). Certificate for companies seated in the Azores
meeting cumulatively: pay above the sector average, social support to workers, more than 75 % of staff on
open-ended contracts, and at least one worker with disability or incapacity. -/
def certificateEligible (seatedInAzores : Bool) (avgWage sectorAvg : Cents) (socialSupport : Bool)
    (permanentStaff totalStaff disabledStaff : Nat) : Bool :=
  seatedInAzores && decide (sectorAvg < avgWage) && socialSupport &&
  decide (3 * totalStaff < 4 * permanentStaff) && decide (1 ≤ disabledStaff)

/-- Exactly 75 % open-ended contracts is not enough ("mais de 75 %"). -/
theorem art67_exactly75_fails : certificateEligible true 2 1 true 75 100 1 = false := by decide

end Law.Acts.DLR_1_2019_A.P007
