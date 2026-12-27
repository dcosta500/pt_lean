import Law.Common
import Law.Prazos.Suspensos

/-!
# Azores Regional Budget 2020 (DLR 1/2020/A), batch 007: OPRAA, freezes, staff regularisation, debt,
spending powers, guarantees, tax benefits, social supplements, COVID-19 measures

## Articles formalized
DLR 1/2020/A arts. 2 (OPRAA), 3 (cativação), 8 (staff regularisation), 12 (labour inspectorate staff),
17 (loan ceiling), 19 (active operations), 21 (sale of shareholdings), 29 (spending powers), 32 (caução),
39 (contractual tax benefits), 47 (family-allowance supplement), 50 (crèche exemption), 55 (teachers' caducity
compensation), 56 (teaching-practice support), 69 (FUNDOPESCA), 73 (COMPAMID +25 %), 75 (CEDO +10 %),
83-A (extra holidays, COVID-19), 83-B (COVID-19 bonus), 84 (COMPAMID transitional), 84-C (seafarers).
Triaged: art. 78 (superseded).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Values fixed by other acts (the family-allowance
  supplement, COMPAMID, CEDO daily allowance, base pay) are parameters. Judgment calls ("razões excecionais",
  "setores considerados estratégicos", "situações excecionais e devidamente justificadas", "de forma continuada e
  relevante") are named `Bool` inputs.
* Publication 8 January 2020 (DB header); art. 86 (read from the DB): effects from 1 January 2020. "À data da
  publicação" in art. 8 is 8 January 2020.
* Art. 2 n.º 5: the island share is 25 % equal parts (1/n of the island pool) + 25 % population share + 25 % area
  share + 25 % × the island's share of n-1 public investment. Kept exact as a numerator over the common denominator
  `4·n·P·A·100000` (share of investment in milli-percent). `art2_shares_sum` proves the four parts exhaust the pool
  for two islands; the general n-island sum is not proved here.
* Art. 8: periods counted in days; "dois anos" (n.º 1) and "vinte e quatro meses" (n.º 3) are the
  same length but the tolerated interruptions differ: n.º 2 tolerates interruptions in the last two
  years up to 5 % of the whole period of service (plus any interruption the law equates to service),
  n.º 4 tolerates interruptions totalling at most 30 days, n.º 7 tolerates gaps of at most 120 days
  between each pair of programmes (each gap separately). `art8_tolerance_differs` shows a 35-day
  interruption over two years passes n.º 2 and fails n.º 4. N.º 11: ten working days of the national
  calendar (CPA art. 87). N.º 15: the input of `concludedInTime` counts working days (CPA art. 87:
  the article sets no rule of its own, and n.º 11 writes "dias úteis"); the other reading counts
  calendar days.
* Art. 21 n.º 2: "alienação parcial até 49 %" of the indirect holding in SATA Internacional, read as cumulative.
* Art. 29: limits read inclusive ("até"); the council of the Government has no limit.
* Art. 32 with DLR 27/2015/A art. 43 n.º 2 (read from the DB): no caução below € 200 000, otherwise 2 % of the
  contract price; the caução jumps from 0 to € 4 000 at € 200 000 (`art32_cliff`). Note: a design choice, not a
  finding.
* Art. 39: "valor superior a" is strict. Where several thresholds apply (e.g. a biotechnology project with ≥ 10 %
  R&D on Terceira or on Flores), read the most favourable (lowest) one; n.º 3 is excluded for a delocalisation
  (n.º 4). The islands of n.º 2 a) do not include Terceira, so a) and n.º 3 never overlap. Theorem
  `art39_terceira_jobs_never_decisive_for_biotech`: for a qualifying biotech project n.º 3 never matters.
* Art. 55: "31 de dezembro do ano letivo seguinte" read as 31 December of the calendar year in which
  the next school year starts (given as input); payment from the next 1 January (n.º 2). The date
  does not move from a Sunday or holiday, as n.º 2 pays from 1 January. The other reading passes the
  last day for signing the contract (CC art. 279 e)); 31 December 2023, for one, was a Sunday.
* Art. 56 n.º 3: the three years end on the corresponding day (CC art. 279 c)), passed from a Sunday
  or holiday (art. 279 e)).
* Azores regional and municipal holidays are not in the calendar.
* Art. 69: base limit 60 days (DLR 19/2013/A art. 6 n.º 2 as it reads in the DB, vigor 2024-01-01; the 2020 wording
  is not in the DB, so this comparison rests on the current text), extended to 120 days in 2020 for Lorenzo-affected
  beneficiaries, still subject to the fund's budget.
* Arts. 73 and 84 n.º 2: both raise COMPAMID in 2020 (25 % of "o valor do complemento"; 50 % of "o valor previsto
  no n.º 3 do artigo 3.º" of DLR 4/2008/A). The DB text of DLR 4/2008/A art. 3 n.º 3 is the 2022 version (a
  minimum of 50 % of the regional minimum wage), so it is not known here whether both increases hit the same
  value. If they do, the compounded reading gives +87.5 % and the additive reading +75 % (`compamid_readings_differ`).
  Note only: the overlap cannot be established from the DB.
* Art. 83-A: one day per complete 80 normal hours and one per complete 48 overtime hours (floor division);
  83-B: 50 % of the monthly base pay, once.
* Year-on-year (values read from DLR 1/2019/A in the DB, defined locally): OPRAA from € 1 M to € 1.2 M; loans from
  € 223.55 M to € 668.55 M, new money from € 60 M to € 353 M; active operations from € 40 M to € 70 M; family
  supplement update from 6 % to 5 %. Arts. 3, 21, 29, 32 and 39 are unchanged from 2019.

## Findings
None.

## Left out
Art. 2 n.os 1, 2, 6; art. 8 n.os 9, 10 (method), 12, 13, 14, 16, 17 (cessation of ongoing competitions turns on
discretionary exceptions), 18; art. 17 b), d) (unlimited assumption of debt); art. 19 n.º 2 (open-ended additions);
art. 21 n.º 3 (organisational); art. 29 n.º 2; art. 39 n.º 5; art. 56 n.º 4; art. 83-A n.º 2 and art. 83-B n.º 2
(regulation within 30 days of approval, an instruction to the Government).
-/

namespace Law.Acts.DLR_1_2020_A.P007

open Law
open Law.Prazos (passaFim cpaEnd calendario addMonths)

/-- Publication date of DLR 1/2020/A (DB header: Diário da República n.º 5/2020, 2020-01-08). -/
def publication : Date := ⟨2020, 1, 8⟩

/-! ## Art. 2 — OPRAA -/

/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 3 (vigor 1900-01-01). OPRAA total for 2020: € 1 200 000. -/
def opraaTotal : Cents := 120000000
/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 3 (vigor 1900-01-01). Island-scope projects: € 960 000. -/
def opraaIsland : Cents := 96000000
/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 3 (vigor 1900-01-01). Regional-scope projects: € 240 000. -/
def opraaRegional : Cents := 24000000
/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 4 (vigor 1900-01-01). 20 % of the island pool goes to youth. -/
def opraaYouthRate : Rate := 20000
/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 4 (vigor 1900-01-01). Youth earmark of the island pool, in cents. -/
def opraaYouth : Cents := opraaIsland * opraaYouthRate / 100000

theorem opraa_parts_sum : opraaIsland + opraaRegional = opraaTotal := by decide
theorem opraa_youth_value : opraaYouth = 19200000 := by decide

/-- Source: DLR 1/2019/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). OPRAA total for 2019: € 1 000 000. -/
def opraaTotal2019 : Cents := 100000000

/-- The OPRAA grew by 20 % from 2019 to 2020. -/
theorem opraa_up_20pct : opraaTotal * 100 = opraaTotal2019 * 120 := by decide

/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 5 (vigor 1900-01-01). Numerator of an island's share of the island
pool over the common denominator `4·n·P·A·100000`: 25 % equal parts + 25 % population + 25 % area + 25 % × share
of n-1 public investment (`invShare` in milli-percent, 100000 = 100 %). -/
def islandWeight (n P A pop area invShare : Nat) : Nat :=
  P * A * 100000 + n * pop * A * 100000 + n * P * area * 100000 + n * P * A * invShare

/-- Source: DLR 1/2020/A [decreto] art. 2 n.º 5 (vigor 1900-01-01). Common denominator of the formula. -/
def islandDenom (n P A : Nat) : Nat := 4 * n * P * A * 100000

/-- With two islands whose populations, areas and investment shares add up to the totals, the four 25 % parts
exhaust the island pool exactly. -/
theorem art2_shares_sum (p1 p2 a1 a2 s1 s2 : Nat) (hs : s1 + s2 = 100000) :
    islandWeight 2 (p1 + p2) (a1 + a2) p1 a1 s1 + islandWeight 2 (p1 + p2) (a1 + a2) p2 a2 s2
      = islandDenom 2 (p1 + p2) (a1 + a2) := by
  unfold islandWeight islandDenom
  rw [← hs]
  grind

/-! ## Art. 3 — cativação -/

/-- Source: DLR 1/2020/A [decreto] art. 3 n.º 1 (vigor 1900-01-01). 6 % of the acquisitions of goods and services
budget is frozen. -/
def captiveRate : Rate := 6000

/-- Source: DLR 1/2020/A [decreto] art. 3 n.º 1 (vigor 1900-01-01). Frozen amount, exact in 10⁻⁵ cent. -/
def captive (goodsServicesBudget : Cents) : Int := scaled goodsServicesBudget captiveRate

/-- Source: DLR 1/2020/A [decreto] art. 3 n.º 2 (vigor 1900-01-01). A release is valid only for exceptional
reasons, with the authorisation of the finance member, and within the frozen amount. -/
def releaseValid (exceptional authorisedByFinance : Bool) (released frozen : Int) : Bool :=
  exceptional && authorisedByFinance && decide (0 ≤ released) && decide (released ≤ frozen)

/-! ## Art. 8 — staff regularisation -/

/-- Source: DLR 1/2020/A [decreto] art. 8 n.º 1 (vigor 1900-01-01). Minimum service in each body: two years
(730 days). -/
def minDaysN1 : Nat := 730

/-- Source: DLR 1/2020/A [decreto] art. 8 n.os 1 e 2 (vigor 1900-01-01). Case of n.º 1: fixed-term contract or
transitory appointment, permanent needs, hierarchy and full time, ≥ 2 years in the body; interruptions in the last
two years that are not equated to service count against continuity only if they exceed 5 % of the whole period
of service. Integration requires passing the selection (n.º 1). -/
def eligibleN1 (fixedTermOrTransitory permanentNeeds subordinateFullTime : Bool)
    (serviceDays interruptionDaysLast2y : Nat) : Bool :=
  fixedTermOrTransitory && permanentNeeds && subordinateFullTime &&
  decide (minDaysN1 ≤ serviceDays) && decide (interruptionDaysLast2y * 100 ≤ 5 * serviceDays)

/-- Source: DLR 1/2020/A [decreto] art. 8 n.os 3 e 4 (vigor 1900-01-01). Case of n.º 3: service providers (or the
contractual forms of n.º 1) not covered by n.º 1, ≥ 24 months, time in both forms added up; interruptions totalling
at most 30 days are irrelevant. -/
def eligibleN3 (coveredByN1 permanentNeeds : Bool) (cumulatedDays totalInterruptionDays : Nat) : Bool :=
  !coveredByN1 && permanentNeeds && decide (730 ≤ cumulatedDays) && decide (totalInterruptionDays ≤ 30)

/-- A 35-day interruption over exactly two years: tolerated by n.º 2 (5 % of 730 = 36.5 days), not by n.º 4. -/
theorem art8_tolerance_differs :
    eligibleN1 true true true 730 35 = true ∧ eligibleN3 false true 730 35 = false := by decide

/-- Source: DLR 1/2020/A [decreto] art. 8 n.os 5, 6 e 7 (vigor 1900-01-01). Socio-professional insertion
programmes (in regional bodies, n.º 5, or reclassified public entities, n.º 6): ≥ 3 years (1095 days) of permanent
needs; each gap between programmes must be ≤ 120 days. -/
def eligibleN5 (permanentNeeds : Bool) (programmeDays : Nat) (gaps : List Nat) : Bool :=
  permanentNeeds && decide (1095 ≤ programmeDays) && gaps.all (fun g => decide (g ≤ 120))

/-- Source: DLR 1/2020/A [decreto] art. 8 n.º 8 (vigor 1900-01-01). End of the occupational programme in 2020,
before the selection is published, does not bar regularisation if the person stayed registered as unemployed
without interruption. -/
def n8_notBarred (programEnded : Date) (selectionPublished : Date) (otherReqs continuouslyUnemployed : Bool) :
    Bool :=
  if programEnded.y = 2020 && decide (programEnded ≤ selectionPublished) then otherReqs && continuouslyUnemployed
  else otherReqs

/-- Source: DLR 1/2020/A [decreto] art. 8 n.º 11 (vigor 1900-01-01). Applications: ten working days
from the start date (CPA art. 87). -/
def applicationDeadline (start : Date) : Date :=
  Date.ofDays (cpaEnd calendario false start.toDays 10)

/-- Source: DLR 1/2020/A [decreto] art. 8 n.º 15 (vigor 1900-01-01). Regularisation finished within 45 days of the
opening of the procedure; `daysSinceOpening` counts working days. -/
def concludedInTime (daysSinceOpening : Nat) : Bool := decide (daysSinceOpening ≤ 45)

/-! ## Art. 12 — labour inspectorate -/

/-- Source: DLR 1/2020/A [decreto] art. 12 (vigor 1900-01-01). Minimum staff of the inspectorate careers after the
10 % reinforcement in 2020 (rounded up to whole posts). -/
def iritTarget (current : Nat) : Nat := (current * 110 + 99) / 100

theorem iritTarget_ge (c : Nat) : c * 110 ≤ iritTarget c * 100 := by unfold iritTarget; omega

/-! ## Art. 17 — loans -/

/-- Source: DLR 1/2020/A [decreto] art. 17 a) (vigor 2020-08-14). Loan ceiling: € 668 550 000. -/
def loanCeiling : Cents := 66855000000
/-- Source: DLR 1/2020/A [decreto] art. 17 a) (vigor 2020-08-14). Refinancing part: € 315 550 000. -/
def refinancing : Cents := 31555000000
/-- Source: DLR 1/2020/A [decreto] art. 17 c) (vigor 2020-08-14). Financial leasing for social housing and
property, on top of a): € 7 500 000. -/
def leasingCeiling : Cents := 750000000

/-- Source: DLR 1/2020/A [decreto] art. 17 a) e c) (vigor 2020-08-14). Borrowing within the authorisation: total
loans ≤ € 668.55 M, refinancing loans ≤ € 315.55 M, other loans (FEEI and COVID-19) ≤ the remainder; leasing
≤ € 7.5 M on top, each authorised by the finance member. -/
def borrowingAuthorised (refin other leasing : Cents) (leasingAuthorised : Bool) : Bool :=
  decide (0 ≤ refin) && decide (0 ≤ other) && decide (0 ≤ leasing) &&
  decide (refin ≤ refinancing) && decide (other ≤ loanCeiling - refinancing) &&
  decide (leasing ≤ leasingCeiling) && (leasing == 0 || leasingAuthorised)

/-- Source: DLR 1/2019/A [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). 2019 ceiling € 223 550 000, of which
€ 163 550 000 refinancing. -/
def loanCeiling2019 : Cents := 22355000000
/-- Source: DLR 1/2019/A [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). 2019 refinancing part. -/
def refinancing2019 : Cents := 16355000000

/-- New money rose from € 60 M (2019) to € 353 M (2020). -/
theorem newMoney_2019_vs_2020 :
    loanCeiling2019 - refinancing2019 = 6000000000 ∧ loanCeiling - refinancing = 35300000000 := by decide

/-! ## Art. 19 — active operations -/

/-- Source: DLR 1/2020/A [decreto] art. 19 n.º 1 (vigor 2020-08-14). Active operations up to € 70 000 000; capital
increases in regional public companies and repayable incentive loans (n.º 2) are outside the limit. -/
def activeOpsWithin (countedOps : Cents) : Bool := decide (countedOps ≤ 7000000000)

/-- Source: DLR 1/2019/A [corpo] art. 16 (vigor 1900-01-01). 2019 active operations ceiling: € 40 000 000. -/
def activeOps2019 : Cents := 4000000000

theorem activeOps_up : activeOps2019 < 7000000000 ∧ activeOpsWithin 7000000000 = true := by decide

/-! ## Art. 21 — shareholdings -/

/-- Source: DLR 1/2020/A [decreto] art. 21 n.os 1 e 2 (vigor 1900-01-01). Sale allowed, except strategic /
first-necessity sectors; SATA Internacional - Azores Airlines may be sold in part, up to 49 % of the indirect
holding (cumulative share sold, milli-percent). -/
def saleAllowed (isSataInternacional strategic : Bool) (cumulativeShareSold : Rate) : Bool :=
  if isSataInternacional then decide (cumulativeShareSold ≤ 49000)
  else !strategic

/-- The SATA exception never allows control of the holding to pass. -/
theorem sata_never_majority (s : Bool) (x : Rate) (h : saleAllowed true s x = true) : x < 50000 := by
  unfold saleAllowed at h
  simp only [if_true, decide_eq_true_eq] at h
  unfold Rate at *; omega

/-! ## Art. 29 — spending powers -/

/-- Authorities of art. 29 n.º 1. -/
inductive Authority
  | directorRegional    -- a) also top organs of services with administrative autonomy
  | autonomousBody      -- b) top organs of bodies with administrative and financial autonomy
  | secretary           -- c) vice-president, regional secretaries and under-secretaries
  | president           -- d)
  | council             -- e)
  deriving DecidableEq, Repr

/-- Source: DLR 1/2020/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Spending limit of each authority (`none` = no
limit). -/
def spendingLimit : Authority → Option Cents
  | .directorRegional => some 10000000
  | .autonomousBody => some 20000000
  | .secretary => some 100000000
  | .president => some 400000000
  | .council => none

/-- Source: DLR 1/2020/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Whether an authority may authorise a public
works or acquisition expense of `amount` (limits inclusive). -/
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

/-! ## Art. 32 — caução -/

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). No caução for contract prices below
€ 200 000. -/
def cauçãoExemptBelow : Cents := 20000000

/-- Source: DLR 1/2020/A [decreto] art. 32 (vigor 1900-01-01). Caução in the contracts of DLR 27/2015/A art. 43
n.º 1: 2 % of the contract price (exact, 10⁻⁵ cent), none when the price is below € 200 000. -/
def caução (price : Cents) : Int :=
  if price < cauçãoExemptBelow then 0 else scaled price 2000

/-- At the € 200 000 threshold the caução jumps from 0 to € 4 000. -/
theorem art32_cliff : caução 19999999 = 0 ∧ caução 20000000 = 400000 * 100000 := by decide

/-! ## Art. 39 — contractual tax benefits -/

/-- Islands of art. 39 n.º 2 a). -/
inductive Island
  | corvo | flores | faial | pico | saoJorge | graciosa | santaMaria | terceira | saoMiguel
  deriving DecidableEq, Repr

/-- Source: DLR 1/2020/A [decreto] art. 39 n.º 2 a) (vigor 1900-01-01). Islands with the € 400 000 threshold. -/
def smallIsland : Island → Bool
  | .terceira | .saoMiguel => false
  | _ => true

/-- Source: DLR 1/2020/A [decreto] art. 39 n.os 1 a 4 (vigor 1900-01-01). Investment threshold (strictly exceeded)
for a project to be relevant: € 2 M; € 400 000 on the small islands; € 200 000 for marine biotechnology /
aquaculture with R&D ≥ 10 % of the investment (anywhere); € 1 M on Terceira for job-creating projects, except a
delocalisation from another island. The lowest applicable threshold is taken. -/
def threshold (isl : Island) (biotech : Bool) (rdSpend investment : Cents) (createsJobs delocalised : Bool) :
    Cents :=
  let t1 : Cents := 200000000
  let t2 : Cents := if smallIsland isl then min t1 40000000 else t1
  let t3 : Cents := if biotech && decide (rdSpend * 10 ≥ investment) then min t2 20000000 else t2
  if isl = .terceira && createsJobs && !delocalised then min t3 100000000 else t3

/-- Source: DLR 1/2020/A [decreto] art. 39 n.º 1 (vigor 1900-01-01). Relevance for contractual tax benefits:
value above the threshold and recognised strategic relevance. -/
def relevantProject (isl : Island) (biotech : Bool) (rd inv : Cents) (jobs deloc strategic : Bool) : Bool :=
  strategic && decide (threshold isl biotech rd inv jobs deloc < inv)

/-- Exactly € 2 M is not enough on São Miguel ("superior a"). -/
theorem art39_strict : relevantProject .saoMiguel false 0 200000000 true false true = false := by decide

/-- For a qualifying biotech project the Terceira rule of n.º 3 never changes the threshold. -/
theorem art39_terceira_jobs_never_decisive_for_biotech (rd inv : Cents) (h : rd * 10 ≥ inv) (d : Bool) :
    threshold .terceira true rd inv true d = threshold .terceira true rd inv false d := by
  cases d <;> simp [threshold, smallIsland, h, Int.min_def]

/-! ## Art. 47 — family-allowance supplement -/

/-- Source: DLR 1/2020/A [decreto] art. 47 (vigor 1900-01-01). Supplement updated by 5 % from 1 January 2020
(exact, 10⁻⁵ cent). -/
def familySupplement2020 (amount2019 : Cents) : Int := scaled amount2019 105000

/-- Source: DLR 1/2019/A [corpo] art. 44 (vigor 1900-01-01). 2019 update: 6 %. -/
def familyUpdate2019 : Rate := 6000

theorem familyUpdate_lower_in_2020 : (5000 : Rate) < familyUpdate2019 := by decide

/-! ## Art. 50 — crèche -/

/-- Source: DLR 1/2020/A [decreto] art. 50 (vigor 1900-01-01). Households up to the 7th bracket (inclusive) of
table I of Portaria 2/2003 pay no crèche contributions. -/
def crecheExempt (bracket : Nat) : Bool := decide (bracket ≤ 7)

/-! ## Art. 55 — teachers' caducity compensation -/

/-- Source: DLR 1/2020/A [decreto] art. 55 n.os 1 e 2 (vigor 1900-01-01). Compensation for caducity of a
fixed-term teacher contract: `none` if a new successive contract is signed by 31 December of the next school year
(the calendar year `nextSchoolYearStart` in which it begins); otherwise payable from 1 January of the following
year. -/
def compensationPayableFrom (nextSchoolYearStart : Nat) (newContract : Option Date) : Option Date :=
  match newContract with
  | some d => if d ≤ ⟨nextSchoolYearStart, 12, 31⟩ then none else some ⟨nextSchoolYearStart + 1, 1, 1⟩
  | none => some ⟨nextSchoolYearStart + 1, 1, 1⟩

/-! ## Art. 56 — teaching-practice support -/

/-- Source: DLR 1/2020/A [decreto] art. 56 n.º 2 (vigor 1900-01-01). Cumulative requirements a) to e) for support
with the supervisor's travel costs. -/
def internshipEligible (residentStudyingOutside sameParishDomicile azoresTaxDomicile
    holdsTeachingQualification costsCoveredByInstitution : Bool) : Bool :=
  residentStudyingOutside && sameParishDomicile && azoresTaxDomicile &&
  !holdsTeachingQualification && !costsCoveredByInstitution

/-- Source: DLR 1/2020/A [decreto] art. 56 n.º 3 (vigor 1900-01-01). Repayment: the full amount spent, within
three years of completing the master's, the end passed from a Sunday or holiday. -/
def repaymentDeadline (completion : Date) : Date := passaFim (addMonths completion 36)

/-- Applications opened on 6 April 2020 close on 21 April, after Good Friday. A master's completed
on 1 May 2020 is repaid by 2 May 2023, and one completed on 29 February 2024 by 1 March 2027. -/
example : applicationDeadline ⟨2020, 4, 6⟩ = ⟨2020, 4, 21⟩ ∧
    repaymentDeadline ⟨2020, 5, 1⟩ = ⟨2023, 5, 2⟩ ∧
    repaymentDeadline ⟨2024, 2, 29⟩ = ⟨2027, 3, 1⟩ := by
  decide +kernel

/-! ## Art. 69 — FUNDOPESCA -/

/-- Source: DLR 19/2013/A [corpo] art. 6 n.º 2 (vigor 2024-01-01). General limit: 60 days per year per island. -/
def fundopescaBase : Nat := 60

/-- Source: DLR 1/2020/A [decreto] art. 69 (vigor 1900-01-01). Maximum days of wage compensation in 2020 per
island: 120 for beneficiaries affected by hurricane Lorenzo, else the general limit; always within the fund's
budget (`budgetDays`). -/
def fundopescaMaxDays (year : Nat) (lorenzo : Bool) (budgetDays : Nat) : Nat :=
  min budgetDays (if year = 2020 && lorenzo then 120 else fundopescaBase)

theorem fundopesca_doubled : fundopescaMaxDays 2020 true 1000 = 2 * fundopescaMaxDays 2020 false 1000 := by decide

/-! ## Arts. 73, 75, 84 — COMPAMID and CEDO -/

/-- Source: DLR 1/2020/A [decreto] art. 73 (vigor 1900-01-01). COMPAMID raised by 25 % in the first quarter of
2020 (exact, 10⁻⁵ cent). -/
def compamid2020 (v : Cents) : Int := scaled v 125000

/-- Source: DLR 1/2020/A [decreto] art. 84 n.º 2 (vigor 1900-01-01). In 2020 the value of DLR 4/2008/A art. 3
n.º 3 is raised by 50 % (exact, 10⁻⁵ cent). -/
def compamidArt84 (v : Cents) : Int := scaled v 150000

/-- Source: DLR 1/2020/A [decreto] art. 84 n.º 1 (vigor 1900-01-01). Beneficiaries whose cycle ends in April 2020
keep the supplement until the next annual cycle starts. -/
def compamidKept (cycleEnd : Date) (nextCycleStarted : Bool) : Bool :=
  (cycleEnd.y == 2020 && cycleEnd.m == 4) && !nextCycleStarted

/-- If arts. 73 and 84 n.º 2 hit the same value, compounding (+87.5 %) and adding (+75 %) differ for every
positive value. -/
theorem compamid_readings_differ (v : Cents) (h : 0 < v) :
    scaled (compamid2020 v) 150000 ≠ scaled v (100000 + 25000 + 50000) * 100000 := by
  unfold compamid2020 scaled Cents at *
  rw [Int.mul_assoc, Int.mul_assoc]
  intro h'
  omega

/-- Source: DLR 1/2020/A [decreto] art. 75 (vigor 1900-01-01). CEDO daily allowance raised by 10 % in 2020. -/
def cedoDaily2020 (v : Cents) : Int := scaled v 110000

/-! ## Arts. 83-A, 83-B — COVID-19 measures for health workers -/

/-- Source: DLR 1/2020/A [decreto] art. 83-A n.º 1 (vigor 2020-08-14). Eligibility shared with art. 83-B: employed
in the SRS during the state of emergency and continued, relevant direct contact with suspected or infected
persons. -/
def covidEligible (subordinateInSRS continuedRelevantContact : Bool) : Bool :=
  subordinateInSRS && continuedRelevantContact

/-- Source: DLR 1/2020/A [decreto] art. 83-A n.º 1 a) e b) (vigor 2020-08-14). Extra holidays: one day per 80
normal hours and one per 48 overtime hours worked during the calamity period. -/
def extraHolidays (eligible : Bool) (normalHours overtimeHours : Nat) : Nat :=
  if eligible then normalHours / 80 + overtimeHours / 48 else 0

/-- Source: DLR 1/2020/A [decreto] art. 83-B n.º 1 (vigor 2020-08-14). One-off bonus: 50 % of the monthly base
pay. -/
def covidBonus (eligible : Bool) (basePay : Cents) : Cents :=
  if eligible then basePay / 2 else 0

/-- Overtime earns holidays faster: 48 overtime hours give the same day as 80 normal hours. -/
theorem overtime_faster : extraHolidays true 0 48 = extraHolidays true 80 0 := by decide

/-! ## Art. 84-C — seafarers -/

/-- Source: DLR 1/2020/A [decreto] art. 84-C (vigor 2020-08-14). Until 31 December 2020 a seafarer may be authorised
to work in a different category, in exceptional justified cases, if previously informed and familiarised and no
qualified seafarer is available. -/
def seafarerOtherCategory (d : Date) (exceptionalJustified informedFamiliarised qualifiedAvailable : Bool) :
    Bool :=
  decide (d ≤ ⟨2020, 12, 31⟩) && exceptionalJustified && informedFamiliarised && !qualifiedAvailable

end Law.Acts.DLR_1_2020_A.P007
