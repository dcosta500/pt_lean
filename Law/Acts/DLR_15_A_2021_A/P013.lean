import Law.Common

/-!
# DLR 15-A/2021/A — Azores Regional Budget 2021, batch 013

## Articles formalized (all, [corpo])
2 (OPRAA: 1,2 M€ split ilha/regional, 20 % youth, island distribution formula), 3 (6 % cativação on initial
endowments, descativação, exemption of reclassified public companies), 4 (budget alterations: n.º 1 b) only in the
cases of n.º 2), 11 (regularisation of precarious staff: four eligibility routes, interruption tolerances,
10 working days, 45-day conclusion), 16 (COVID health hirings: 40 h, first position), 17 (service contracts:
communication within 8 days), 24 (borrowing ceiling 485 M€ of which 240 M€ refinancing, + 3,5 M€ leasing, +
reclassified entities), 25 (hospital arrears plans by September 2021), 27 (IVA participation proposal within 90 days),
28 (active operations ≤ 90 M€ plus exclusions), 37 (SFA loans / guarantees need prior authorization), 38 (expense
authorization table for works and for goods/services), 39 (multi-year commitments), 42 (caução 2 %), 49 (thresholds
for contractual tax benefits), 54 (COVID employment supports: 2021 scope, 30-day regulation deadline, exclusions),
57 (one electric per two new vehicles), 58 (pedagogical internship support: cumulative requirements, repayment
within 3 years), 60 (crèche exemption up to escalão 10), 61 (+2,5 %), 62 (+5 %), 63 (+5 % real), 67 (+10 % in Q2
2021), 68 (+10 % COMPAMID).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentage updates kept exact with `Law.scaled`
  (units of 10⁻⁵ cent), since the articles do not say how to round.
* Art. 2 n.º 5: island share = ¼·(1/N) + ¼·pop/popTotal + ¼·area/areaTotal + ¼·inv/invTotal, kept as an exact
  fraction (numerator / denominator). "% investimento público orçamentado" is read as the island's share of
  the regional total for year n-1. `opraa_equal_part_floor`: every island gets at least 1/(4N) of the island pot.
* Art. 11: "anos" counted as 365 days (leap days ignored); the 5 % tolerance of n.º 2 is over the whole period
  of functions in the n.º 1 modalities; the 30-day tolerance of n.º 4 is the sum of interruptions; the 120-day
  tolerance of n.º 7 / 8 applies to each gap. Working days for n.º 12 are an input count.
* Art. 25 "até setembro de 2021" read as up to 30 September 2021.
* Art. 27 / 54 n.º 5: the act's own entry-into-force date is not stated in the article text; it is a parameter.
  (The DB `vigor` of arts. 11 and 38 is 2021-06-05.)
* Art. 38: "Sem limite" = `none`. Art. 42 is combined with DLR 27/2015/A art. 43 n.º 2 (no caução below
  200 000 €), read from the DB and defined locally.
* Art. 49: when several limits of n.º 1-3 fit the same project, we take the lowest (most favourable); the
  text does not rank them. n.º 4 removes the Terceira limit for activities relocated from another island.
* Art. 57 "por cada duas aquisições ... uma" read as electric ≥ ⌊purchases / 2⌋.
* Art. 58 n.º 3: "três anos" counted as the same calendar date three years later.
* Art. 63 "aumento de 5 % real, superior à inflação": main reading multiplicative (1+i)(1,05); the additive
  reading (i + 5 pp) is also encoded; `cpr_mult_ge_additive` shows the multiplicative one is never smaller.
* Judgment calls ("razões excecionais", "indispensável", "estritamente necessário", "relevância estratégica")
  are Bool inputs.

## Notes (not findings)
* Art. 11: a person with ≥ 600 days of service under n.º 1 tolerates more interruption (5 %) than a service
  provider under n.º 3 (flat 30 days): `reg_n1_more_tolerant_than_n3`. Different routes, so not a conflict.
* Art. 38: regional directors other than those of public works / transport / housing have no competence for
  works (n.º 1 lists them nowhere; "restantes membros do Governo Regional" excludes directors), while they have
  50 000 € for goods (`director_no_works_competence`). Secretaries other than Public Works: 25 000 € for works vs
  1 000 000 € for goods (`secretary_works_vs_goods`).
* Art. 42 + DLR 27/2015/A art. 43 n.º 2: caução jumps from 0 to 4 000 € at 200 000 € (`caucao_cliff`), intended.
* Art. 49: a marine-biotech project on Terceira that creates jobs meets both n.º 2 b) (200 000 €) and n.º 3
  (1 000 000 €); n.º 3 modifies only "o limite previsto no n.º 1", so the lowest-limit reading is natural.
* Many articles (2 n.º 2-3, 4, 37 n.º 2, 54 n.º 1, 57, 63, 67) are limited by their own text to 2021; they are
  formalized because they still state computable rules.

## Findings
None.

## Left out
Art. 4 n.º 1 a) / 3 and 37 n.º 4-5, 39 n.º 4, 38 n.º 3 (delegation, competence), 54 n.º 2-3, 6-7 (policy aims,
electronic submission, Resoluções), 49 n.º 5 (publication duty), 2 n.º 6, 58 n.º 4, 17 n.º 2 (regulation by
other instruments), the contents of DL 71/95, Lei 8/2012, DL 127/2012, Portaria 2/2003 tables.
-/

namespace Law.Acts.DLR_15_A_2021_A.P013

open Law

/-! ## Art. 2 — OPRAA -/

/-- Source: DLR 15-A/2021/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). OPRAA 2021 total, island-scope and regional-scope amounts. -/
def opraaTotal : Cents := 120000000
def opraaIlha : Cents := 96000000
def opraaRegional : Cents := 24000000

/-- Source: DLR 15-A/2021/A [corpo] art. 2 n.º 4 (vigor 1900-01-01). 20 % of the island-scope amount is earmarked for youth projects (exact, 10⁻⁵ cent). -/
def opraaYouthScaled (ilha : Cents) : Int := scaled ilha 20000

theorem opraa_split_adds_up : opraaIlha + opraaRegional = opraaTotal := by decide

/-- Inputs for one island in the distribution formula. -/
structure IslandData where
  pop : Nat
  area : Nat
  inv : Nat
  deriving Repr

/-- Source: DLR 15-A/2021/A [corpo] art. 2 n.º 5 (vigor 1900-01-01). Island share of the island pot, numerator of the exact fraction ¼(1/N + p/P + a/A + i/I). -/
def shareNum (pot N P A I : Nat) (x : IslandData) : Nat :=
  pot * (P * A * I + N * x.pop * A * I + N * P * x.area * I + N * P * A * x.inv)

/-- Source: DLR 15-A/2021/A [corpo] art. 2 n.º 5 (vigor 1900-01-01). Denominator of the island share: 4·N·P·A·I. -/
def shareDen (N P A I : Nat) : Nat := 4 * N * P * A * I

/-- Each island gets at least 1/(4N) of the pot (the equal-parts quarter). -/
theorem opraa_equal_part_floor (pot N P A I : Nat) (x : IslandData) :
    pot * shareDen N P A I ≤ 4 * N * shareNum pot N P A I x := by
  unfold shareDen shareNum
  have h : pot * (P * A * I) ≤
      pot * (P * A * I + N * x.pop * A * I + N * P * x.area * I + N * P * A * x.inv) :=
    Nat.mul_le_mul_left _ (by omega)
  have e : pot * (4 * N * P * A * I) = 4 * N * (pot * (P * A * I)) := by
    simp only [Nat.mul_assoc, Nat.mul_left_comm]
  rw [e]
  exact Nat.mul_le_mul_left _ h

/-! ## Art. 3 — cativação -/

/-- Source: DLR 15-A/2021/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). Cativação rate: 6 % (milli-percent). -/
def cativoRate : Rate := 6000

/-- Source: DLR 15-A/2021/A [corpo] art. 3 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Captive amount (10⁻⁵ cent) on the initial endowment of the current goods and services rubric; zero for reclassified public companies. -/
def cativoScaled (initialEndowment : Cents) (reclassifiedCompany : Bool) : Int :=
  if reclassifiedCompany then 0 else scaled initialEndowment cativoRate

/-- Source: DLR 15-A/2021/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). Descativação only for exceptional reasons, with the finance member's authorization, up to the captive amount. -/
def descativacaoAllowed (exceptionalReasons financeAuthorization : Bool) (amountScaled captiveScaled : Int) : Bool :=
  exceptionalReasons && financeAuthorization && decide (0 ≤ amountScaled) && decide (amountScaled ≤ captiveScaled)

theorem cativo_le_endowment (e : Cents) (h : 0 ≤ e) (r : Bool) :
    cativoScaled e r ≤ scaled e 100000 := by
  simp only [Cents] at *
  unfold cativoScaled scaled cativoRate; cases r <;> simp <;> omega

/-! ## Art. 4 — alterações orçamentais -/

/-- Cases listed in art. 4 n.º 2. -/
inductive AlterationCase
  | workerMobility | organicChange | cofinancedAdjustment | calamityCovid | staffCosts | other
  deriving DecidableEq, Repr

/-- Source: DLR 15-A/2021/A [corpo] art. 4 n.º 1 b) and n.º 2 (vigor 1900-01-01). Cross-programme alterations of n.º 1 b) are authorized only in the cases of n.º 2 a)-e); d) further requires strict necessity and imperative urgency. -/
def crossProgrammeAlterationAllowed (c : AlterationCase) (strictlyNecessaryUrgent : Bool) : Bool :=
  match c with
  | .calamityCovid => strictlyNecessaryUrgent
  | .other => false
  | _ => true

/-! ## Art. 11 — regularização de pessoal -/

def year : Nat := 365

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 2 (vigor 2021-06-05). Non-equiparated interruptions in the last two years are irrelevant if they do not exceed 5 % of the whole period of functions. -/
def n1InterruptionTolerated (interruptionDays periodDays : Nat) : Bool :=
  decide (interruptionDays * 100 ≤ 5 * periodDays)

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 1 (vigor 2021-06-05). Route 1: fixed-term contract or transitional appointment, permanent needs, hierarchy and full time, ≥ 2 years in the service, interruptions within the n.º 2 tolerance, approval in selection. -/
def route1 (fixedTermOrTransitional permanentNeeds hierarchyFullTime careerCovered : Bool)
    (serviceDays interruptionDays : Nat) : Bool :=
  fixedTermOrTransitional && permanentNeeds && hierarchyFullTime && careerCovered &&
    decide (2 * year ≤ serviceDays) && n1InterruptionTolerated interruptionDays serviceDays

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 3, n.º 4 (vigor 2021-06-05). Route 2: service providers (or the n.º 1 modalities, cumulated) for ≥ 24 months, interruptions summing ≤ 30 days. -/
def route2 (notInRoute1 careerCovered : Bool) (serviceMonths totalInterruptionDays : Nat) : Bool :=
  notInRoute1 && careerCovered && decide (24 ≤ serviceMonths) && decide (totalInterruptionDays ≤ 30)

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 5, n.º 7 (vigor 2021-06-05). Route 3: socio-professional insertion programmes, permanent needs, ≥ 3 years, each gap between programmes ≤ 120 days. -/
def route3 (permanentNeeds careerCovered serviceIsPromoter : Bool) (serviceDays : Nat) (gaps : List Nat) : Bool :=
  permanentNeeds && careerCovered && serviceIsPromoter && decide (3 * year ≤ serviceDays) &&
    gaps.all (· ≤ 120)

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 6, n.º 8 (vigor 2021-06-05). Route 4: sum of any of the above links, ≥ 3 years overall within the last 4 years, each gap ≤ 120 days. -/
def route4 (otherRequirements permanentNeeds : Bool) (daysWithinLast4Years : Nat) (gaps : List Nat) : Bool :=
  otherRequirements && permanentNeeds && decide (3 * year ≤ daysWithinLast4Years) &&
    decide (daysWithinLast4Years ≤ 4 * year) && gaps.all (· ≤ 120)

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 9 (vigor 2021-06-05). Cessation in 2021 before the selection notice does not bar regularisation if the person stays registered as unemployed without interruption. -/
def cessationNoBar (ceasedIn2021BeforeNotice continuouslyRegisteredUnemployed : Bool) : Bool :=
  !ceasedIn2021BeforeNotice || continuouslyRegisteredUnemployed

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 12 (vigor 2021-06-05). Applications period: 10 working days (elapsed working days is an input). -/
def applicationInTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-- Source: DLR 15-A/2021/A [corpo] art. 11 n.º 16 (vigor 2021-06-05). The process must be concluded within 45 days of the opening of the procedure. -/
def conclusionDeadline (opening : Date) : Date := opening.addDays 45

/-- For anyone with ≥ 600 days of functions, the n.º 1 tolerance admits at least the 30 days of n.º 4,
and there are cases (40 days over 800) admitted by n.º 2 but not by n.º 4. -/
theorem reg_n1_more_tolerant_than_n3 :
    (∀ p, 600 ≤ p → n1InterruptionTolerated 30 p = true) ∧
    n1InterruptionTolerated 40 800 = true ∧ decide (40 ≤ 30) = false := by
  refine ⟨fun p hp => ?_, by decide, by decide⟩
  simp only [n1InterruptionTolerated, decide_eq_true_eq]; omega

/-! ## Arts. 16, 17 — health hirings -/

/-- Source: DLR 15-A/2021/A [corpo] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). Uncertain-term hiring allowed while indispensable for COVID-19 care; pay at the category's first position, 40 h normal week. -/
def covidHiringAllowed (indispensable pandemicOngoing : Bool) : Bool := indispensable && pandemicOngoing
def covidHireWeeklyHours : Nat := 40
def covidHirePayPosition : Nat := 1

/-- Source: DLR 15-A/2021/A [corpo] art. 17 n.º 3 (vigor 1900-01-01). Contracts must be communicated within the 8 days following the start of their effects. -/
def communicationInTime (effects communication : Date) : Bool :=
  decide (effects ≤ communication) && decide (communication ≤ effects.addDays 8)

/-! ## Arts. 24, 28 — borrowing and active operations -/

/-- Source: DLR 15-A/2021/A [corpo] art. 24 a) (vigor 1900-01-01). Loan ceiling 485 M€, of which 240 M€ refinancing. -/
def loanCeiling : Cents := 48500000000
def refinancingPart : Cents := 24000000000

/-- Source: DLR 15-A/2021/A [corpo] art. 24 c) (vigor 1900-01-01). Additional financial leasing ceiling 3,5 M€. -/
def leasingCeiling : Cents := 350000000

/-- Source: DLR 15-A/2021/A [corpo] art. 24 a), c), d) (vigor 1900-01-01). Borrowing within authorization: loans ≤ 485 M€ with refinancing ≤ 240 M€, leasing ≤ 3,5 M€ (authorized), reclassified-entity financing only if authorized and without raising net debt. -/
def borrowingAuthorized (loans refinancing leasing reclassified : Cents)
    (leasingAuthorized reclassifiedAuthorized netDebtIncrease : Bool) : Bool :=
  decide (0 ≤ refinancing) && decide (refinancing ≤ refinancingPart) && decide (refinancing ≤ loans) &&
    decide (loans ≤ loanCeiling) &&
    decide (leasing ≤ leasingCeiling) && (leasing == 0 || leasingAuthorized) &&
    (reclassified == 0 || (reclassifiedAuthorized && !netDebtIncrease))

/-- Loans plus leasing never exceed 488,5 M€ under the authorization. -/
theorem borrowing_capped (l r s c : Cents) (a b n : Bool)
    (h : borrowingAuthorized l r s c a b n = true) : l + s ≤ 48850000000 := by
  unfold borrowingAuthorized loanCeiling leasingCeiling refinancingPart at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-- Source: DLR 15-A/2021/A [corpo] art. 28 n.º 1, n.º 2 (vigor 1900-01-01). Active operations ≤ 90 M€, not counting capital increases in the regional public business sector and reimbursable incentive loans. -/
def activeOpsAuthorized (total capitalIncreases incentiveLoans : Cents) : Bool :=
  decide (total - capitalIncreases - incentiveLoans ≤ 9000000000)

/-! ## Arts. 25, 27, 54 — deadlines -/

/-- Source: DLR 15-A/2021/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). Hospitals E.P.E.R. with arrears on 31-12-2020 must present a liquidation plan by September 2021 (read: 30-09-2021). -/
def liquidationPlanDue (arrearsAt20201231 : Bool) (presented : Option Date) : Bool :=
  !arrearsAt20201231 ||
    match presented with
    | some d => decide (d ≤ ⟨2021, 9, 30⟩)
    | none => false

/-- Source: DLR 15-A/2021/A [corpo] art. 27 (vigor 1900-01-01). The proposal on the municipal IVA participation is due 90 days after the act's entry into force. -/
def ivaProposalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DLR 15-A/2021/A [corpo] art. 54 n.º 1, n.º 4, n.º 5 (vigor 1900-01-01). Employment supports are for 2021; the implementing decree is due 30 days after entry into force; listed DLR 28/2004/A, DRR 28/2006/A and DLR 21/2003/A limits do not apply. -/
def covidSupportYear : Nat := 2021
def covidRegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30
def ordinaryLimitsApplyToCovidSupport : Bool := false

/-! ## Arts. 37, 39 — authorizations -/

/-- Source: DLR 15-A/2021/A [corpo] art. 37 n.º 2, n.º 3 (vigor 1900-01-01). SFA loans (in 2021) and guarantees to third parties need prior authorization of the finance member. -/
def sfaLoanAllowed (yr : Nat) (priorAuthorization : Bool) : Bool := yr != 2021 || priorAuthorization
def sfaGuaranteeAllowed (priorAuthorization : Bool) : Bool := priorAuthorization

/-- Source: DLR 15-A/2021/A [corpo] art. 39 n.º 1, n.º 3 (vigor 1900-01-01). Multi-year (or deferred) commitments need prior finance authorization, unless from an approved multi-year programme, or extra/unforeseen works on a contract that had the authorization, with budget cover. -/
def multiYearAllowed (multiYear authorization approvedProgramme extraWorks initialHadAuthorization budgetCover : Bool) : Bool :=
  !multiYear || authorization || approvedProgramme || (extraWorks && initialHadAuthorization && budgetCover)

/-- Source: DLR 15-A/2021/A [corpo] art. 39 n.º 2 (vigor 1900-01-01). Both the authorization and the contract must fix the yearly cap of the charge. -/
def yearlyCapFixed (inDespacho inContract : Bool) : Bool := inDespacho && inContract

/-! ## Art. 38 — expense authorization -/

inductive Authority
  | council | president | vicePresident | secPublicWorks | otherSecretary | subsecretary
  | directorWorksTransportHousing | otherRegionalDirector | autonomousBodyAAF | autonomousServiceAA
  deriving DecidableEq, Repr

/-- Source: DLR 15-A/2021/A [corpo] art. 38 n.º 1 (vigor 2021-06-05). Ceiling for public works expenses (`none` = unlimited; `some 0` = no competence). -/
def worksLimit : Authority → Option Cents
  | .council => none
  | .president => some 400000000
  | .vicePresident | .secPublicWorks => some 250000000
  | .directorWorksTransportHousing => some 10000000
  | .otherSecretary | .subsecretary => some 2500000
  | _ => some 0

/-- Source: DLR 15-A/2021/A [corpo] art. 38 n.º 2 (vigor 2021-06-05). Ceiling for leasing / acquisition of goods and services. -/
def goodsLimit : Authority → Option Cents
  | .council => none
  | .president => some 400000000
  | .vicePresident | .secPublicWorks | .otherSecretary | .subsecretary => some 100000000
  | .autonomousBodyAAF => some 20000000
  | .directorWorksTransportHousing | .otherRegionalDirector | .autonomousServiceAA => some 5000000

def withinLimit (lim : Option Cents) (amount : Cents) : Bool :=
  match lim with
  | none => true
  | some l => decide (amount ≤ l)

theorem secretary_works_vs_goods :
    worksLimit .otherSecretary = some 2500000 ∧ goodsLimit .otherSecretary = some 100000000 := ⟨rfl, rfl⟩

theorem director_no_works_competence :
    withinLimit (worksLimit .otherRegionalDirector) 1 = false ∧
    withinLimit (goodsLimit .otherRegionalDirector) 5000000 = true := by decide

/-! ## Art. 42 — caução -/

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). No caução for contracts priced below 200 000 €. -/
def caucaoExemptBelow : Cents := 20000000

/-- Source: DLR 15-A/2021/A [corpo] art. 42 (vigor 1900-01-01). Caução = 2 % of the contract price (10⁻⁵ cent), zero below the DLR 27/2015/A art. 43 n.º 2 floor. -/
def caucaoScaled (price : Cents) : Int :=
  if price < caucaoExemptBelow then 0 else scaled price 2000

theorem caucao_cliff :
    caucaoScaled 19999999 = 0 ∧ caucaoScaled 20000000 = 400000 * 100000 := by decide

/-! ## Art. 49 — contractual tax benefits -/

inductive Island
  | corvo | flores | faial | pico | saoJorge | graciosa | santaMaria | terceira | saoMiguel
  deriving DecidableEq, Repr

def smallIsland : Island → Bool
  | .terceira | .saoMiguel => false
  | _ => true

/-- Source: DLR 15-A/2021/A [corpo] art. 49 n.º 1-4 (vigor 1900-01-01). Investment threshold: 2 M€; 400 000 € on the listed islands; 200 000 € for marine biotech / aquaculture with R&D ≥ 10 %; 1 M€ on Terceira with job creation unless relocated from another island; lowest applicable. -/
def benefitThreshold (i : Island) (marineBiotech : Bool) (investment rd : Cents)
    (createsJobs relocatedFromOtherIsland : Bool) : Cents :=
  let base : Cents := 200000000
  let t1 : Cents := if smallIsland i then 40000000 else base
  let t2 : Cents := if marineBiotech && decide (10 * investment ≤ 100 * rd) then min t1 20000000 else t1
  if i == .terceira && createsJobs && !relocatedFromOtherIsland then min t2 100000000 else t2

/-- Source: DLR 15-A/2021/A [corpo] art. 49 n.º 1 (vigor 1900-01-01). Project relevant for contractual benefits: value strictly above the threshold and recognised strategic relevance. -/
def benefitRelevant (i : Island) (marineBiotech : Bool) (investment rd : Cents)
    (createsJobs relocated strategic : Bool) : Bool :=
  strategic && decide (benefitThreshold i marineBiotech investment rd createsJobs relocated < investment)

/-- Relocating a Terceira job-creating project from another island raises its threshold from 1 M€ to 2 M€. -/
theorem terceira_relocation_cliff :
    benefitThreshold .terceira false 0 0 true false = 100000000 ∧
    benefitThreshold .terceira false 0 0 true true = 200000000 := by decide

/-- Without the biotech route, São Miguel always keeps the 2 M€ threshold. -/
theorem saoMiguel_threshold (inv rd : Cents) (j r : Bool) :
    benefitThreshold .saoMiguel false inv rd j r = 200000000 := by
  simp [benefitThreshold, smallIsland]

/-- The threshold never exceeds 2 M€ nor falls below 200 000 €. -/
theorem threshold_bounds (i : Island) (b : Bool) (inv rd : Cents) (j r : Bool) :
    20000000 ≤ benefitThreshold i b inv rd j r ∧ benefitThreshold i b inv rd j r ≤ 200000000 := by
  unfold benefitThreshold
  dsimp only
  simp only [Int.min_def]
  unfold Cents at *
  repeat' split
  all_goals omega

/-! ## Arts. 57, 58, 60 -/

/-- Source: DLR 15-A/2021/A [corpo] art. 57 (vigor 1900-01-01). In 2021, one in every two onerous acquisitions of new vehicles must be 100 % electric. -/
def fleetCompliant (newPurchases electric : Nat) : Bool := decide (newPurchases / 2 ≤ electric)

/-- Source: DLR 15-A/2021/A [corpo] art. 58 n.º 1, n.º 2 (vigor 1900-01-01). Supervisor-travel support: master's in Teaching outside the Region, resident, parish domicile kept, fiscal domicile in the Region, no teaching qualification, travel not paid by the institution. -/
def internshipSupportEligible (residentStudyingOutside parishDomicile fiscalDomicile
    hasTeachingQualification institutionPays : Bool) : Bool :=
  residentStudyingOutside && parishDomicile && fiscalDomicile && !hasTeachingQualification && !institutionPays

/-- Source: DLR 15-A/2021/A [corpo] art. 58 n.º 3 (vigor 1900-01-01). Repayment of the amount spent, due within three years of completing the master's. -/
def repaymentDeadline (completion : Date) : Date := ⟨completion.y + 3, completion.m, completion.d⟩
def repaymentAmount (spent : Cents) : Cents := spent

/-- Source: DLR 15-A/2021/A [corpo] art. 60 (vigor 1900-01-01). Households up to escalão 10 (inclusive) of table I of Portaria 2/2003 are exempt from crèche contributions. -/
def crecheExempt (escalao : Nat) : Bool := decide (escalao ≤ 10)

/-! ## Arts. 61-68 — updates -/

/-- Source: DLR 15-A/2021/A [corpo] art. 61 (vigor 1900-01-01). Remuneração complementar regional updated by 2,5 % from 1-1-2021 (10⁻⁵ cent). -/
def rcrUpdatedScaled (old : Cents) : Int := scaled old (100000 + 2500)

/-- Source: DLR 15-A/2021/A [corpo] art. 62 (vigor 1900-01-01). Complemento açoriano ao abono de família updated by 5 % from 1-1-2021 (10⁻⁵ cent). -/
def abonoUpdatedScaled (old : Cents) : Int := scaled old (100000 + 5000)

/-- Source: DLR 15-A/2021/A [corpo] art. 63 (vigor 1900-01-01). Minimum 2021 complemento regional de pensão under the multiplicative reading: old·(1+i)·1,05, in 10⁻¹⁰ cent (i in milli-percent). -/
def cprMinMult (old : Cents) (inflation : Rate) : Int := old * (100000 + inflation) * 105000

/-- Source: DLR 15-A/2021/A [corpo] art. 63 (vigor 1900-01-01). Additive reading: old·(1 + i + 5 pp), same units. -/
def cprMinAdd (old : Cents) (inflation : Rate) : Int := old * (100000 + inflation + 5000) * 100000

theorem cpr_mult_ge_additive (old : Cents) (i : Rate) (ho : 0 ≤ old) (hi : 0 ≤ i) :
    cprMinAdd old i ≤ cprMinMult old i := by
  unfold cprMinAdd cprMinMult
  unfold Cents Rate at *
  have : (100000 + i + 5000) * 100000 ≤ (100000 + i) * 105000 := by omega
  have h := Int.mul_le_mul_of_nonneg_left this ho
  simpa [Int.mul_assoc] using h

/-- Source: DLR 15-A/2021/A [corpo] art. 67 (vigor 1900-01-01). Daily allowances of displaced SRS patients and companions raised by 10 %, by portaria in Q2 2021 (deadline 30-06-2021). -/
def dailyAllowanceUpdatedScaled (old : Cents) : Int := scaled old 110000
def dailyAllowanceDeadline : Date := ⟨2021, 6, 30⟩

/-- Source: DLR 15-A/2021/A [corpo] art. 68 (vigor 1900-01-01). COMPAMID raised by 10 %. -/
def compamidUpdatedScaled (old : Cents) : Int := scaled old 110000

end Law.Acts.DLR_15_A_2021_A.P013
