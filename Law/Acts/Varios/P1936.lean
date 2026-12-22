import Law.Common

/-!
# Varios batch 1936: Portaria 262/2021 (Bioeconomy PRR regulation, annex) and Portaria 29-A/2022
# (PRR financing of higher-education student housing)

## Articles formalized
* Portaria 262/2021 [anexo]
  * art. 2: the decidable definitions: v) «trabalhador desfavorecido» (alíneas a)-g)), x) the TRL scale and the TRL
    bands of j), k), l), aa) «empresa em dificuldade» (i)-(iv)), y)/z) PME vs não PME.
  * art. 10: ineligible expenses, with the cash-payment exception (most frequent means and unit amount < 250 €) and
    the vehicle exception (PRR-approved investments).
  * art. 11: maximum co-financing rates per RGIC category (n.º 1 a)-n)), the bonuses and the caps on the rate, the
    absolute ceilings per company/project, the conditions in g) (100 % consulting up to 220 000 € in three years),
    h) (large companies only with effective cooperation and PME bearing ≥ 30 %), the a) v) 20 % flat rate, the m) iii)
    combination limit, n.º 3 (no cumulation) and n.º 4 (non-business entities up to 100 %).
  * art. 14: the procedure deadlines (60 days, 10 business days, 30 days, acceptance deadline never under 10 business
    days, 60 days for the detailed project) and n.º 10 (invitation of the next candidate).
  * art. 15: 10/20/30 business-day deadlines and caducity of the approval (n.º 4).
  * art. 16: n.º 1 start deadline, n.º 7 repayment (30 days, limit 2026-06-30), n.º 13 maintenance period (5 years,
    3 for PME, or a longer one), n.º 15 proportional recovery.
  * art. 21: RGIC version and de minimis regime by grant date (200 000 € / 300 000 € over three years).
* Portaria 29-A/2022 [decreto]
  * art. 5: financing per bed = total / beds; reference caps 37 553 € / 11 607 €, index update, +20 % in the
    autonomous regions.
  * art. 6: semi-annual reports, due one month after the end of each semester.
  * art. 7: annual reports (end of March), first report, 30-year horizon, the returns of n.os 4-7.

## Modelling choices and readings
* Rates are milli-percent (`Rate`), money in cents. The "majorações de X %" are read as percentage points added to
  the base rate. Grants are kept exact as `eligible × rate` (units of 10⁻⁵ cent); the text sets no rounding.
* "No prazo de N dias": the last day is the trigger + N calendar days (`Date.addDays`). Business days ("dias úteis")
  use a calendar input `isBD`; `addBD isBD d n` is the n-th business day after `d`.
* Art. 11 n.º 1 b): the sentence «não podendo em qualquer dos casos ultrapassar a taxa máxima de 80 %» comes before
  the sentence adding the c)/d) bonuses (5 % / 25 %). Two readings are modelled (`industrialRateCapAll`,
  `industrialRateCapBeforeCD`); `art11b_readings_differ_iff` shows they differ exactly for the 25 % bonus with a
  micro/small/medium company (95 % or 85 % vs 80 %), and `art11c_readings_agree` that for c) they never differ.
  Since n.º 1 refers to the RGIC limits, which this repo does not hold, this is recorded as a note, not a finding.
* Art. 11 n.º 1 h): a large company that does not meet the cooperation condition gets no grant (`none`).
  k), l), m) are PME-only categories (large → `none`); n) states a ceiling but no rate (rate left as input).
* Art. 2 v) c): «não tenha atingido ... ensino secundário ... ou tenha terminado a sua formação a tempo inteiro no
  máximo há dois anos e que não tenha obtido anteriormente um primeiro emprego» — the "first job" clause is read as
  qualifying only the second limb. Ages 15-24 are inclusive; "mais de 50 anos" is age > 50.
  f) «desequilíbrio ... superior em 25 % ou mais» read as sector imbalance ≥ 125 % of the average imbalance.
* Art. 2 aa) (iv): «nos dois últimos anos» read as both of the last two years.
* Art. 7 n.º 5: «a diferença entre o valor mensal previsto na alínea a) do artigo 8.º e o custo operacional mensal»
  is a loss, so it is computed as cost − price when positive, per bed-month occupied by art. 4 a) recipients.
  The annex table (columns (c), (d), (e)) is «ver documento original» in the DB: its values are parameters.
* Art. 7 n.º 2: «no mês de março seguinte à conclusão» = the first March strictly after the completion month.
* Art. 7 n.º 7 cites «n.os 5 e 6»: n.º 5 is not itself a return but governs how the n.º 4 return is applied, so the
  cap is applied to the n.º 4/5 return and the n.º 6 return together (note, not a finding).

## Notes (not findings)
* Art. 2 l) ends «O desenvolvimento industrial corresponde aos níveis ... 5 a 8»: the term defined is
  "desenvolvimento experimental" (slip). TRL 9 falls in none of the R&D bands (`trl9_in_no_rd_band`).
* Art. 16 n.º 1 repeats art. 15 n.º 3 (start within 30 business days of signature); same definition reused.
* Art. 21 n.º 2 reads «Para custos financiados ao acessão do auxílio seja anterior a 1 de janeiro de 2024» (garbled
  text); read as n.º 3's mirror: grant date before 2024-01-01. The two date cases partition all dates.
* Art. 14 n.º 6 counts from «a data da pronúncia»; with no pronúncia the trigger is undefined (input date).

## Findings
* `art16_no_timely_repayment_after_limit`, `art16_maintenance_outlasts_limit` (depend on the
  reading): Portaria 262/2021 [anexo] art. 16 n.º 7 orders the repayment of amounts unduly received
  «no prazo máximo de 30 dias após notificação da entidade contratante, para o efeito, tendo por
  limite a data de 30 de junho de 2026». N.º 13 keeps the maintenance obligation for 5 years (PME:
  3) from the final payment, and by n.º 15 the amounts of a breach «são recuperados de forma
  proporcional ao período relativamente ao qual as obrigações não foram cumpridas». If the date
  also limits the recoveries of n.º 15, a notification after it leaves no day to repay in time, and
  for any final payment from 2023-07-01 the maintenance period ends after it. If the date limits
  only the repayments of n.º 7 («designadamente no caso de não cumprimento dos indicadores
  contratados»), n.º 15 follows its own rule, which has no date, and the conflict with n.os 13 and
  15 disappears; a notification under n.º 7 itself after that date still leaves no day to repay in
  time. No paragraph says which.
* `art7_6_literal_full_in_15_years`, `art7_6_annual_half_in_15_years` (depend on the reading):
  Portaria 29-A/2022 [decreto] art. 7 n.º 6: «devolve, até ao final de cada semestre, um montante
  correspondente a 1/30 do valor do financiamento por cama multiplicado pelo número de camas
  desocupadas durante a totalidade do ano anterior». If each semester has its own payment of 1/30,
  the same previous year is charged twice, 2/30 a year, and a bed that is empty every year repays
  its whole financing in 15 years. If there is one 1/30 for each year, as the annual base and the
  30-year horizon of n.os 3 and 7 suggest («até ao 30.º ano após o primeiro desembolso»), it repays
  half in 15 years and the whole in 30, and the defect disappears. No paragraph says which.

## Left out
* Art. 2 definitions without a decidable test (a)-i), m)-u), w), bb)-dd)); art. 16 n.os 2-6, 8-12, 14 (conduct
  obligations, kept as the input of n.º 15); art. 11 n.º 2 (which regional-aid map applies; region is an input).
-/

namespace Law.Acts.Varios.P1936

open Law

/-! ## Calendar helpers -/

/-- Next business day strictly after `d` (search bounded by `fuel`). -/
def nextBD (isBD : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | fuel + 1 => let e := d.addDays 1; if isBD e then e else nextBD isBD e fuel

/-- The `n`-th business day after `d`. -/
def addBD (isBD : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextBD isBD (addBD isBD d n) 30

/-- Same day `n` years later (29 February clamped to 28 in a non-leap year). -/
def addYears (t : Date) (n : Nat) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + n) = false then ⟨t.y + n, 2, 28⟩ else ⟨t.y + n, t.m, t.d⟩

/-! ## Portaria 262/2021 art. 2 — definitions -/

/-- Source: Portaria 262/2021 [anexo] art. 2 v) (vigor 2024-03-08). Facts for «trabalhador desfavorecido». -/
structure WorkerFacts where
  regularPaidWorkLast6Months : Bool
  age : Nat
  belowUpperSecondary : Bool          -- below ISCED 3
  yearsSinceFullTimeEducation : Option Nat
  hadRegularPaidJob : Bool
  adultLivingAloneWithDependants : Bool
  sectorImbalance : Nat               -- gender imbalance of the worker's sector/profession (any unit)
  averageImbalance : Nat              -- average gender imbalance across all sectors (same unit)
  inUnderrepresentedGender : Bool
  ethnicMinorityNeedingDevelopment : Bool

/-- Source: Portaria 262/2021 [anexo] art. 2 v) (vigor 2024-03-08). «Trabalhador desfavorecido»: any of a)-g). -/
def disadvantagedWorker (w : WorkerFacts) : Bool :=
  !w.regularPaidWorkLast6Months                                         -- a)
  || (15 ≤ w.age && w.age ≤ 24)                                         -- b)
  || w.belowUpperSecondary                                              -- c) first limb
  || (match w.yearsSinceFullTimeEducation with
      | some y => decide (y ≤ 2) && !w.hadRegularPaidJob | none => false) -- c) second limb
  || decide (w.age > 50)                                                -- d)
  || w.adultLivingAloneWithDependants                                   -- e)
  || (decide (100 * w.sectorImbalance ≥ 125 * w.averageImbalance) && w.inUnderrepresentedGender) -- f)
  || w.ethnicMinorityNeedingDevelopment                                 -- g)

/-- Source: Portaria 262/2021 [anexo] art. 2 j) (vigor 2024-03-08). Fundamental research = TRL 1. -/
def fundamentalResearchTRL (trl : Nat) : Bool := trl == 1

/-- Source: Portaria 262/2021 [anexo] art. 2 k) (vigor 2024-03-08). Industrial research = TRL 2 to 4. -/
def industrialResearchTRL (trl : Nat) : Bool := 2 ≤ trl && trl ≤ 4

/-- Source: Portaria 262/2021 [anexo] art. 2 l) (vigor 2024-03-08). Experimental development = TRL 5 to 8. -/
def experimentalDevelopmentTRL (trl : Nat) : Bool := 5 ≤ trl && trl ≤ 8

/-- Source: Portaria 262/2021 [anexo] art. 2 x) (vigor 2024-03-08). The TRL scale has levels 1 to 9. -/
def validTRL (trl : Nat) : Bool := 1 ≤ trl && trl ≤ 9

/-- The three R&D bands are pairwise disjoint and cover TRL 1-8. -/
theorem rd_bands_partition (t : Nat) (h : 1 ≤ t ∧ t ≤ 8) :
    (fundamentalResearchTRL t || industrialResearchTRL t || experimentalDevelopmentTRL t) = true ∧
    !(fundamentalResearchTRL t && industrialResearchTRL t) ∧
    !(industrialResearchTRL t && experimentalDevelopmentTRL t) ∧
    !(fundamentalResearchTRL t && experimentalDevelopmentTRL t) := by
  obtain ⟨h1, h2⟩ := h
  have : t = 1 ∨ t = 2 ∨ t = 3 ∨ t = 4 ∨ t = 5 ∨ t = 6 ∨ t = 7 ∨ t = 8 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-- TRL 9 («sistema aprovado em ambiente de produção de série») is in no R&D band. -/
theorem trl9_in_no_rd_band :
    validTRL 9 = true ∧ fundamentalResearchTRL 9 = false ∧ industrialResearchTRL 9 = false ∧
    experimentalDevelopmentTRL 9 = false := by decide

/-- Company size per Recommendation 2003/361/CE (art. 2 y), z)). -/
inductive Size | micro | small | medium | large
  deriving DecidableEq, Repr

/-- Source: Portaria 262/2021 [anexo] art. 2 y) (vigor 2024-03-08). PME = micro, small or medium; z) the rest. -/
def isPME : Size → Bool
  | .large => false
  | _ => true

/-- Facts for «empresa em dificuldade» (amounts in cents; ratios in thousandths). -/
structure DifficultyFacts where
  limitedLiability : Bool
  someMembersUnlimited : Bool
  subscribedCapital : Cents
  /-- reserves and all other own-funds items, net of accumulated losses (negative = cumulative deficit) -/
  reservesNetOfLosses : Cents
  /-- capital shown in the accounts that has disappeared through accumulated losses -/
  capitalLost : Cents
  collectiveInsolvency : Bool
  size : Size
  /-- debt/equity ratio × 1000 for each of the last two years -/
  debtEquity : Int × Int
  /-- EBITDA interest coverage ratio × 1000 for each of the last two years -/
  interestCoverage : Int × Int

/-- Source: Portaria 262/2021 [anexo] art. 2 aa) (vigor 2024-03-08). «Empresa em dificuldade»: any of (i)-(iv). -/
def inDifficulty (f : DifficultyFacts) : Bool :=
  (f.limitedLiability && decide (-2 * f.reservesNetOfLosses > f.subscribedCapital))          -- (i)
  || (f.someMembersUnlimited && decide (2 * f.capitalLost > f.subscribedCapital))           -- (ii)
  || f.collectiveInsolvency                                                                  -- (iii)
  || (!isPME f.size && decide (f.debtEquity.1 > 7500 ∧ f.debtEquity.2 > 7500)
        && decide (f.interestCoverage.1 < 1000 ∧ f.interestCoverage.2 < 1000))              -- (iv)

/-- (iv) never applies to a PME: a PME with neither (i)-(iii) is never in difficulty, whatever its ratios. -/
theorem pme_ratios_irrelevant (f : DifficultyFacts) (hs : isPME f.size = true)
    (h1 : f.limitedLiability = false) (h2 : f.someMembersUnlimited = false)
    (h3 : f.collectiveInsolvency = false) : inDifficulty f = false := by
  simp [inDifficulty, hs, h1, h2, h3]

/-! ## Portaria 262/2021 art. 10 — ineligible expenses -/

/-- Facts about one expense item. -/
structure Expense where
  normalRunningCostNotInInvestment : Bool  -- a)
  paidInCash : Bool
  cashIsMostFrequentMeans : Bool
  unitAmount : Cents
  intermediaryFeeAsPercentage : Bool        -- c)
  secondHandGoods : Bool                    -- d)
  isVAT : Bool                              -- e)
  transportEquipment : Bool                 -- f)
  inApprovedPRRInvestment : Bool
  interestOrFinancialCharges : Bool         -- g)
  realEstateOrLand : Bool                   -- h)
  goodwillOrSpaceRights : Bool              -- i)
  currentAdvertising : Bool                 -- j)
  workingCapital : Bool                     -- k)

/-- Source: Portaria 262/2021 [anexo] art. 10 b) (vigor 1900-01-01). Cash allowed only as most frequent means and
unit amount < 250 €. -/
def cashExcepted (e : Expense) : Bool := e.cashIsMostFrequentMeans && decide (e.unitAmount < 25000)

/-- Source: Portaria 262/2021 [anexo] art. 10 (vigor 1900-01-01). The expense is ineligible under a)-k). -/
def ineligibleExpense (e : Expense) : Bool :=
  e.normalRunningCostNotInInvestment
  || (e.paidInCash && !cashExcepted e)
  || e.intermediaryFeeAsPercentage || e.secondHandGoods || e.isVAT
  || (e.transportEquipment && !e.inApprovedPRRInvestment)
  || e.interestOrFinancialCharges || e.realEstateOrLand || e.goodwillOrSpaceRights
  || e.currentAdvertising || e.workingCapital

/-- A cash payment of 250 € or more is always ineligible. -/
theorem cash_250_ineligible (e : Expense) (hc : e.paidInCash = true) (h : e.unitAmount ≥ 25000) :
    ineligibleExpense e = true := by
  have : cashExcepted e = false := by
    simp [cashExcepted]; intro _; omega
  simp [ineligibleExpense, hc, this]

/-! ## Portaria 262/2021 art. 11 — rates and ceilings -/

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 b) (vigor 2024-03-08). Size bonus: +10 medium, +20 micro/small. -/
def sizeBonus : Size → Rate
  | .micro | .small => 20000
  | .medium => 10000
  | .large => 0

/-- The (mutually exclusive) bonuses of RGIC art. 25 n.º 6 b), c), d) cited in art. 11 n.º 1 b) and c). -/
inductive Art25Bonus | none | b | c | d
  deriving DecidableEq, Repr

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 b) (vigor 2024-03-08). +15 (b), +5 (c), +25 (d), not combinable. -/
def art25BonusPts : Art25Bonus → Rate
  | .none => 0 | .b => 15000 | .c => 5000 | .d => 25000

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 b) (vigor 2024-03-08). Industrial research, reading 1: the 80 %
cap covers every bonus. -/
def industrialRateCapAll (s : Size) (x : Art25Bonus) : Rate :=
  min 80000 (50000 + sizeBonus s + art25BonusPts x)

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 b) (vigor 2024-03-08). Industrial research, reading 2: the 80 %
cap covers base, size and b) only; c)/d), stated after the cap, are added on top. -/
def industrialRateCapBeforeCD (s : Size) (x : Art25Bonus) : Rate :=
  match x with
  | .c | .d => 50000 + sizeBonus s + art25BonusPts x
  | _ => min 80000 (50000 + sizeBonus s + art25BonusPts x)

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 c) (vigor 2024-03-08). Experimental development, reading 1. -/
def experimentalRateCapAll (s : Size) (x : Art25Bonus) : Rate :=
  min 80000 (25000 + sizeBonus s + art25BonusPts x)

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 c) (vigor 2024-03-08). Experimental development, reading 2. -/
def experimentalRateCapBeforeCD (s : Size) (x : Art25Bonus) : Rate :=
  match x with
  | .c | .d => 25000 + sizeBonus s + art25BonusPts x
  | _ => min 80000 (25000 + sizeBonus s + art25BonusPts x)

/-- The two readings of b) differ exactly for the 25 % bonus and a non-large company. -/
theorem art11b_readings_differ_iff (s : Size) (x : Art25Bonus) :
    industrialRateCapAll s x ≠ industrialRateCapBeforeCD s x ↔ (x = .d ∧ s ≠ .large) := by
  cases s <;> cases x <;> decide

/-- For c) (base 25 %) the two readings never differ: the 80 % cap cannot bind. -/
theorem art11c_readings_agree (s : Size) (x : Art25Bonus) :
    experimentalRateCapAll s x = experimentalRateCapBeforeCD s x := by
  cases s <;> cases x <;> decide

/-- With the b) bonus the 80 % cap binds for micro/small companies (50 + 20 + 15 = 85). -/
theorem art11b_cap_binds_small : industrialRateCapAll .small .b = 80000 ∧
    50000 + sizeBonus .small + art25BonusPts .b = 85000 := by decide

/-- Region of art. 107 n.º 3 TFEU for the regional bonus (art. 11 n.º 1 f), i), n.º 2). -/
inductive Region | a | c | other
  deriving DecidableEq, Repr

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 f) (vigor 2024-03-08). Regional bonus +15 (a) / +5 (c). -/
def regionBonus : Region → Rate
  | .a => 15000 | .c => 5000 | .other => 0

/-- RGIC aid categories of art. 11 n.º 1 a)-n). -/
inductive Category
  | fundamental | industrial | experimental | feasibility | infrastructure | innovationCluster
  | smeInnovation | processOrganisation | circular | training | fairs | smeConsulting | smeInvestment | etc
  deriving DecidableEq, Repr

/-- Facts of an application relevant to the rate. -/
structure RateFacts where
  size : Size
  bonus : Art25Bonus := .none
  region : Region := .other
  /-- e): two Member States fund it, or EU-level evaluated and selected infrastructure -/
  infraEUOrTwoStates : Bool := false
  /-- g): grant is for innovation consulting / support services -/
  innovationConsulting : Bool := false
  /-- g): total aid for consulting/support in the three-year period, this grant included -/
  consultingAid3y : Cents := 0
  /-- h): large company cooperates effectively with PME in the activity -/
  effectiveCooperationWithPME : Bool := false
  /-- h): share (milli-percent) of the total eligible costs borne by the PME -/
  pmeCostShare : Rate := 0
  /-- j): training for workers with disability or disadvantaged workers -/
  disadvantagedTrainees : Bool := false
  /-- j): training to meet mandatory national standards -/
  mandatoryTraining : Bool := false
  /-- n): rate set elsewhere (art. 20 RGIC) -/
  etcRate : Rate := 0

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 (vigor 2024-03-08). Maximum co-financing rate per category
(reading 1 for b)/c)); `none` = no grant. -/
def maxRate (cat : Category) (f : RateFacts) : Option Rate :=
  match cat with
  | .fundamental => some 100000
  | .industrial => some (industrialRateCapAll f.size f.bonus)
  | .experimental => some (experimentalRateCapAll f.size f.bonus)
  | .feasibility => some (50000 + sizeBonus f.size)
  | .infrastructure => some (if f.infraEUOrTwoStates then 60000 else 50000)
  | .innovationCluster => some (50000 + regionBonus f.region)
  | .smeInnovation =>
      if !isPME f.size then none
      else if f.innovationConsulting && decide (f.consultingAid3y ≤ 22000000) then some 100000
      else some 50000
  | .processOrganisation =>
      if isPME f.size then some 50000
      else if f.effectiveCooperationWithPME && decide (f.pmeCostShare ≥ 30000) then some 15000
      else none
  | .circular => some (40000 + sizeBonus f.size + regionBonus f.region)
  | .training =>
      if f.mandatoryTraining then none
      else some (min 70000 (50000 + (if f.disadvantagedTrainees then 10000 else 0) + sizeBonus f.size))
  | .fairs => if isPME f.size then some 50000 else none
  | .smeConsulting => if isPME f.size then some 50000 else none
  | .smeInvestment =>
      match f.size with
      | .micro | .small => some 20000
      | .medium => some 10000
      | .large => none
  | .etc => some f.etcRate

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 (vigor 2024-03-08). Absolute ceiling of aid (cents) per
company and project (d: per study; e: per infrastructure; f: per cluster; j: per training project; k: per year). -/
def ceiling : Category → Cents
  | .fundamental => 5500000000
  | .industrial => 3500000000
  | .experimental => 2500000000
  | .feasibility => 825000000
  | .infrastructure => 3500000000
  | .innovationCluster => 1000000000
  | .smeInnovation => 1000000000
  | .processOrganisation => 1250000000
  | .circular => 3000000000
  | .training => 300000000
  | .fairs => 220000000
  | .smeConsulting => 220000000
  | .smeInvestment => 825000000
  | .etc => 220000000

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 3 (vigor 2024-03-08). Maximum grant, exact in units of 10⁻⁵ cent
(`eligible × rate`, capped at the ceiling); `none` if no grant or cumulated with other State aid on the same costs;
n.º 4: non-business entities outside State-aid rules up to 100 %. -/
def maxGrantScaled (cat : Category) (f : RateFacts) (eligible : Cents)
    (otherStateAidSameCosts nonBusinessOutsideStateAid : Bool) : Option Int :=
  if nonBusinessOutsideStateAid then some (eligible * 100000)
  else if otherStateAidSameCosts then none
  else (maxRate cat f).map fun r => min (eligible * r) (ceiling cat * 100000)

/-- The grant never exceeds the category ceiling (business entities). -/
theorem grant_le_ceiling (cat : Category) (f : RateFacts) (e : Cents) (o : Bool) (g : Int)
    (h : maxGrantScaled cat f e o false = some g) : g ≤ ceiling cat * 100000 := by
  unfold maxGrantScaled at h
  cases o <;> simp at h
  obtain ⟨r, _, rfl⟩ := h
  exact Int.min_le_right _ _

/-- Training (j)): the 70 % cap binds for micro/small companies training disadvantaged workers (50+10+20). -/
theorem training_cap_binds :
    maxRate .training { size := .micro, disadvantagedTrainees := true } = some 70000 ∧
    maxRate .training { size := .medium, disadvantagedTrainees := true } = some 70000 := by decide

/-- Circular economy (i)) peaks at 75 % (40 + 20 + 15) and has no stated rate cap. -/
theorem circular_max (f : RateFacts) : ∃ r, maxRate .circular f = some r ∧ r ≤ 75000 := by
  refine ⟨_, rfl, ?_⟩
  cases f.size <;> cases f.region <;> decide

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 a) v) (vigor 2024-03-08). Optional flat rate for indirect costs:
at most 20 % of the eligible costs i)-iv) (exact, units of 10⁻⁵ cent). -/
def indirectFlatMaxScaled (directCostsItoIV : Cents) : Int := directCostsItoIV * 20000

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 m) (vigor 2024-03-08). iii): a combination of i) and ii) may
not exceed the higher of the two. -/
def smeInvestmentEligible (assets wages2y combination : Cents) : Cents :=
  min combination (max assets wages2y)

/-- Source: Portaria 262/2021 [anexo] art. 11 n.º 1 m) (vigor 2024-03-08). The investment qualifies (new
establishment, capacity, diversification, fundamental change, or acquisition of a closing establishment), not a mere
share purchase, at market conditions and meeting RGIC art. 17. -/
def smeInvestmentQualifies (initialInvestment acquisitionOfClosingEstablishment mereSharePurchase
    marketConditions rgic17 : Bool) : Bool :=
  (initialInvestment || acquisitionOfClosingEstablishment) && !mereSharePurchase && marketConditions && rgic17

/-! ## Portaria 262/2021 arts. 14-15 — procedure deadlines -/

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Proposed decision within 60 days of the
deadline for submitting consortia. -/
def proposalDue (submissionDeadline : Date) : Date := submissionDeadline.addDays 60

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Hearing: at most 10 business days from the
notification of the proposed decision. -/
def hearingDue (isBD : Date → Bool) (notification : Date) : Date := addBD isBD notification 10

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 6 (vigor 1900-01-01). Final decision notified within 30 days
of the pronúncia. -/
def finalNotificationDue (pronuncia : Date) : Date := pronuncia.addDays 30

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 7 (vigor 1900-01-01). The acceptance deadline fixed in the
communication is lawful only if not earlier than 10 business days after receipt. -/
def acceptanceDeadlineLawful (isBD : Date → Bool) (received fixedDeadline : Date) : Bool :=
  decide (addBD isBD received 10 ≤ fixedDeadline)

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 8 (vigor 1900-01-01). Detailed (integrated) project within 60
days of the acceptance communication. -/
def detailedProjectDue (acceptance : Date) : Date := acceptance.addDays 60

/-- Source: Portaria 262/2021 [anexo] art. 14 n.º 10 (vigor 1900-01-01). Failure of n.º 7 or n.º 8 → the next
ranked candidate is invited. `detailed = none` means never presented. -/
def inviteNextCandidate (fixedDeadline : Date) (acceptance : Option Date) (detailed : Option Date) : Bool :=
  match acceptance with
  | none => true
  | some a =>
      if fixedDeadline < a then true
      else match detailed with
        | none => true
        | some p => decide (detailedProjectDue a < p)

/-- Source: Portaria 262/2021 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Draft contract sent within 10 business
days of the finalisation of the integrated project. -/
def draftContractDue (isBD : Date → Bool) (projectFinalised : Date) : Date := addBD isBD projectFinalised 10

/-- Source: Portaria 262/2021 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Signed contract returned within 20
business days of receipt of the draft. -/
def signedReturnDue (isBD : Date → Bool) (draftReceived : Date) : Date := addBD isBD draftReceived 20

/-- Source: Portaria 262/2021 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Project start within 30 business days of
signature of the contract (also art. 16 n.º 1). -/
def startDue (isBD : Date → Bool) (signature : Date) : Date := addBD isBD signature 30

/-- Source: Portaria 262/2021 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Beneficiary's duty to start within 30
business days of signature (same rule as art. 15 n.º 3). -/
def startTimely (isBD : Date → Bool) (signature start : Date) : Bool := decide (start ≤ startDue isBD signature)

/-- Source: Portaria 262/2021 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Approval lapses if the contract is not
signed within the n.º 2 period, unless for a justified reason not attributable to the beneficiary. -/
def approvalLapses (isBD : Date → Bool) (draftReceived : Date) (returned : Option Date)
    (justifiedNotImputable : Bool) : Bool :=
  !justifiedNotImputable &&
    match returned with
    | none => true
    | some r => decide (signedReturnDue isBD draftReceived < r)

/-- A justified, non-imputable delay never makes the approval lapse. -/
theorem no_lapse_if_justified (isBD : Date → Bool) (d : Date) (r : Option Date) :
    approvalLapses isBD d r true = false := by simp [approvalLapses]

/-! ## Portaria 262/2021 art. 16 — obligations -/

/-- Source: Portaria 262/2021 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Absolute limit for repayments. -/
def repaymentLimit : Date := ⟨2026, 6, 30⟩

/-- Source: Portaria 262/2021 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Repayment is timely if made within 30 days
of notification and by 2026-06-30. -/
def repaymentTimely (notification paid : Date) : Bool :=
  decide (paid ≤ notification.addDays 30) && decide (paid ≤ repaymentLimit)

/-- Finding (depends on the reading): a notification after 2026-06-30 leaves no date (on or after
it) on which repayment is timely. If that date limits only the repayments of n.º 7 and not the
recoveries of n.º 15, there is no conflict with n.os 13 and 15, but this still holds for a
notification under n.º 7. -/
theorem art16_no_timely_repayment_after_limit (notification paid : Date)
    (hn : repaymentLimit < notification) (hp : notification ≤ paid) :
    repaymentTimely notification paid = false := by
  have : ¬ (paid ≤ repaymentLimit) := by
    show ¬ (paid.key ≤ repaymentLimit.key)
    have h1 : repaymentLimit.key < notification.key := hn
    have h2 : notification.key ≤ paid.key := hp
    omega
  simp [repaymentTimely, this]

/-- Source: Portaria 262/2021 [anexo] art. 16 n.º 13 (vigor 1900-01-01). Maintenance period: 5 years, 3 for PME
investments, or a longer period set by EU law / State-aid rules, from the final payment. -/
def maintenanceEnd (finalPayment : Date) (pme : Bool) (longerYears : Nat := 0) : Date :=
  addYears finalPayment (max (if pme then 3 else 5) longerYears)

/-- Finding (depends on the reading, with the previous one): for any final payment from 2023-07-01
the maintenance obligation, whose breach gives recovery under n.º 15, runs past the date of n.º 7.
There is no defect if n.º 15 is not bound by that date. -/
theorem art16_maintenance_outlasts_limit (fp : Date) (pme : Bool) (k : Nat)
    (hv : fp.valid = true) (h : (⟨2023, 7, 1⟩ : Date) ≤ fp) :
    repaymentLimit < maintenanceEnd fp pme k := by
  have hk : (⟨2023, 7, 1⟩ : Date).key ≤ fp.key := h
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨hm1, hm2⟩, hd1⟩, _⟩ := hv
  show repaymentLimit.key < (maintenanceEnd fp pme k).key
  have hy : 3 ≤ max (if pme then 3 else 5) k := by
    cases pme <;> simp <;> omega
  simp only [maintenanceEnd, repaymentLimit]
  generalize max (if pme then 3 else 5) k = n at hy ⊢
  unfold addYears
  split <;> simp only [Date.key] at * <;> omega

/-- Source: Portaria 262/2021 [anexo] art. 16 n.º 15 (vigor 1900-01-01). Recovery proportional to the part of the
maintenance period in which the n.º 14 obligations were not met (rounded down; the text sets no rounding). -/
def proportionalRecovery (paidUnduly : Cents) (periodDays breachDays : Nat) : Cents :=
  if periodDays = 0 then 0 else paidUnduly * (min breachDays periodDays : Nat) / (periodDays : Int)

/-- Breach over the whole period recovers the whole amount. -/
theorem full_breach_full_recovery (p : Cents) (n : Nat) (h : 0 < n) :
    proportionalRecovery p n n = p := by
  unfold proportionalRecovery
  rw [if_neg (by omega), Nat.min_self]
  exact Int.mul_ediv_cancel p (by omega)

/-! ## Portaria 262/2021 art. 21 — State-aid framework -/

/-- Source: Portaria 262/2021 [anexo] art. 21 n.º 2 (vigor 2024-03-08). Grant date before 2024-01-01: RGIC in the
wording prior to Reg. 2023/1315 (n.º 3 otherwise). -/
def preReformRGIC (grantDate : Date) : Bool := decide (grantDate < ⟨2024, 1, 1⟩)

/-- Source: Portaria 262/2021 [anexo] art. 21 n.º 4 (vigor 2024-03-08). De minimis ceiling over three years per
single undertaking: 200 000 € (Reg. 1407/2013) before 2024-01-01, 300 000 € (Reg. 2023/2831, n.º 5) after
2023-12-31. -/
def deMinimisCeiling (grantDate : Date) : Cents := if preReformRGIC grantDate then 20000000 else 30000000

/-- Source: Portaria 262/2021 [anexo] art. 21 n.º 5 (vigor 2024-03-08). Non-RGIC costs: de minimis aid within the
three-year ceiling applicable at the grant date. -/
def deMinimisOk (grantDate : Date) (aid3y : Cents) : Bool := decide (aid3y ≤ deMinimisCeiling grantDate)

/-- Cliff: 250 000 € over three years fails if granted on 2023-12-31 and passes on 2024-01-01. -/
theorem deMinimis_cliff :
    deMinimisOk ⟨2023, 12, 31⟩ 25000000 = false ∧ deMinimisOk ⟨2024, 1, 1⟩ 25000000 = true := by decide

/-! ## Portaria 29-A/2022 art. 5 — financing per bed -/

/-- Project types of art. 3 of Portaria 29-A/2022, as grouped in art. 5 n.º 2. -/
inductive HousingType | abc | d
  deriving DecidableEq, Repr

/-- Source: Portaria 29-A/2022 [decreto] art. 5 n.º 2 (vigor 2024-04-04). Reference maximum per bed, excl. VAT
(n.º 4): 37 553 € for art. 3 a)-c), 11 607 € for art. 3 d). -/
def refPerBed : HousingType → Cents
  | .abc => 3755300
  | .d => 1160700

/-- Source: Portaria 29-A/2022 [decreto] art. 5 n.º 5 (vigor 2024-04-04). The per-bed maximum, updated by the INE
new-housing construction cost index (n.º 3, ratio `idxNum/idxDen` at contract date) and +20 % in Madeira/Azores, is
respected iff total PRR financing / beds ≤ maximum (n.º 1 b)), checked without division. -/
def perBedWithinMax (t : HousingType) (totalPRR : Cents) (beds : Nat) (idxNum idxDen : Nat)
    (autonomousRegion : Bool) : Bool :=
  decide (totalPRR * idxDen * 100 ≤ refPerBed t * idxNum * beds * (if autonomousRegion then 120 else 100))

/-- The regional uplift only widens the admissible financing. -/
theorem region_uplift_monotone (t : HousingType) (tot : Cents) (b n dn : Nat)
    (h : perBedWithinMax t tot b n dn false = true) : perBedWithinMax t tot b n dn true = true := by
  simp only [perBedWithinMax, decide_eq_true_eq, Bool.false_eq_true, if_false, if_true] at *
  have h0 : 0 ≤ refPerBed t * (n : Int) * (b : Int) := by
    cases t <;> simp only [refPerBed] <;>
      exact Int.mul_nonneg (Int.mul_nonneg (by decide) (Int.natCast_nonneg n)) (Int.natCast_nonneg b)
  generalize refPerBed t * (n : Int) * (b : Int) = X at *
  generalize tot * (dn : Int) = Y at *
  unfold Cents at *
  omega

/-! ## Portaria 29-A/2022 arts. 6-7 — reporting and returns -/

/-- Source: Portaria 29-A/2022 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Semi-annual report due one month after
the end of the semester (first semester ends 30 June → 30 July; second ends 31 December → 31 January). -/
def semiannualReportDue (year : Nat) (firstSemester : Bool) : Date :=
  if firstSemester then ⟨year, 7, 30⟩ else ⟨year + 1, 1, 31⟩

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Annual operating report on calendar
year `y` due by the last day of March of `y + 1`. -/
def annualReportDue (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 2 (vigor 1900-01-01). First annual report: in the March
following the physical and financial completion. -/
def firstAnnualReportDue (completion : Date) : Date :=
  if completion.m < 3 then ⟨completion.y, 3, 31⟩ else ⟨completion.y + 1, 3, 31⟩

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The annual reporting duty ends 30 years
after the first disbursement (advance). -/
def reportingDutyApplies (firstDisbursement due : Date) : Bool := decide (due < addYears firstDisbursement 30)

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Annual return when the operating result is
positive: column (e) per bed × available beds, minus (n.º 5) the loss from beds occupied by art. 4 a) recipients,
(column (c) monthly cost − art. 8 a) monthly price) per bed-month. Columns are parameters (annex missing in DB). -/
def annualResultReturn (positiveResult : Bool) (colEPerBed : Cents) (beds : Nat)
    (colCMonthlyCost art8aMonthlyPrice : Cents) (socialBedMonths : Nat) : Cents :=
  if positiveResult then
    max 0 (colEPerBed * beds - max 0 (colCMonthlyCost - art8aMonthlyPrice) * socialBedMonths)
  else 0

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Return per semester for beds empty the
whole previous year: 1/30 of financing per bed × empty beds. Kept in thirtieths of a cent (exact). -/
def emptyBedReturnPerSemester30 (financingPerBed : Cents) (emptyBeds : Nat) : Int := financingPerBed * emptyBeds

/-- Literal reading: due at the end of each of the two semesters → twice a year (thirtieths of a cent). -/
def emptyBedReturnPerYearLiteral30 (f : Cents) (e : Nat) : Int := 2 * emptyBedReturnPerSemester30 f e

/-- Annual reading: one 1/30 payment per year (thirtieths of a cent). -/
def emptyBedReturnPerYearAnnual30 (f : Cents) (e : Nat) : Int := emptyBedReturnPerSemester30 f e

/-- Source: Portaria 29-A/2022 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Returns of n.os 5-6 only until the 30th
year after the first disbursement and until they cumulatively reach the total financing. -/
def cappedReturn (yearsSinceFirstDisbursement : Nat) (cumulativeSoFar due totalFinancing : Int) : Int :=
  if yearsSinceFirstDisbursement ≤ 30 then max 0 (min due (totalFinancing - cumulativeSoFar)) else 0

/-- Finding (depends on the reading): with one payment of 1/30 each semester, a bed empty every year
has repaid its whole financing after 15 years. -/
theorem art7_6_literal_full_in_15_years (f : Cents) :
    15 * emptyBedReturnPerYearLiteral30 f 1 = 30 * f := by
  simp [emptyBedReturnPerYearLiteral30, emptyBedReturnPerSemester30]; omega

/-- The other reading: with one payment of 1/30 for each year, the same bed has repaid half after 15
years and the whole after 30, and there is no defect. -/
theorem art7_6_annual_half_in_15_years (f : Cents) :
    2 * (15 * emptyBedReturnPerYearAnnual30 f 1) = 30 * f ∧
    30 * emptyBedReturnPerYearAnnual30 f 1 = 30 * f := by
  simp [emptyBedReturnPerYearAnnual30, emptyBedReturnPerSemester30]; omega

/-- n.º 7: returns never push the cumulative total above the financing. -/
theorem capped_return_bounded (y : Nat) (c d t : Int) (hc : c ≤ t) :
    c + cappedReturn y c d t ≤ t := by
  unfold cappedReturn; split <;> omega

end Law.Acts.Varios.P1936
