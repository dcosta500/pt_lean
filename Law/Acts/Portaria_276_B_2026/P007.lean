import Law.Common

/-!
# Portaria 276-B/2026 (republished RIPAC, Regulamento do Regime de Incentivos à Produção Audiovisual e
# Cinematográfica, and the Regulamento relativo às Despesas Elegíveis para Atividades de Prospeção), batch 007

## Articles formalized
RIPAC (first `[anexo]`): 5 (project types, de facto coproduction, >50 % confirmed financing, minimum eligible spend,
six-month start, commercial exploitation), 6 (eligible formats, independence and its exceptions, 3 000 €/min for
fiction series, exclusions, film/series duplicate), 7 (cultural points thresholds 45/18, 20/8, 25/9), 9 (rates
30 % + up to 25 %, 30 % special; 30 %/40 %; caps 6 M€, 3 M€/episode, 1 M€; half-annual per phase; 15 % for
non-independents), 10 (eligible expenses: Portuguese suppliers, 20 % EU/EEA, 12-month development, 35 %/10 % and
20 %/5 % remuneration caps, 24/36-month window, six-month start + one extension, revocation), 11 (no cumulation of
RIPAC incentives, 30 % per entity), 12 (first come first served; two phases of five 10-working-day periods; 2026
window), 14 (decision deadlines, Commission silence = approval, contract in 10 working days), 15 (significant
modifications incl. >15 % budget variation; increase only within limits; scoring failure), 16 and 17 (final
assessment: conditions, 24/36 + 12 months, deadlines, increase only with budget), 18 (payment by end of April;
10/40/30/20 % instalments; over-intensity reduction), 20 (15 % reduction / resolution), 21 (five-year bar for false
declarations), 22 (refund + EURIBOR 6 m + 3 % penalty clause, five-year interdiction).
Prospection regulation (second `[anexo]`, same DB ctx): 4 (eligible mission expenses: 4 + 4 members, 100 €/day food,
250 €/day lodging, business class over 7 h, 15 000 € cap) and 9 (payment conditions, 12-month caducidade).

## Modelling choices and readings
* Money in cents; rates in milli-percent; incentive amounts are exact (`Law.scaled`, units of 10⁻⁵ cent). Caps are
  compared in the same unit. No rounding is applied (the text gives none).
* Months: `monthsAfter` adds calendar months keeping the day number; an overflowing day (e.g. 31 Feb) compares as
  the end of that month, since comparisons use `Date.key`. Working-day periods are kept as counts (no holiday
  calendar).
* 9 n.º 1/2 (large production): the special 30 % expenses of n.º 2 are taken out first and the two bands of n.º 1
  apply to the remaining expense; both inputs are the part not covered by State grants ("na parte que não tenha
  sido objeto de comparticipação financeira do Estado a fundo perdido"). The excess rate is an input ≤ 25 %
  ("até um máximo de 25 %").
* 10 n.º 2: "até ao limite de 20 % da despesa elegível" read with the EU/EEA part inside the base, so the admitted
  EU/EEA amount is at most a quarter of the domestic amount (`admittedEU`).
* 12 n.º 1: projects are funded in order of entry while the cumulative amount fits the year's budget (prefix rule).
* 15 n.º 8 b) ("não corresponder à pontuação que permitiu a sua admissão ... através dos critérios de desempate") is
  a `Bool` input; read numerically as `≠` it would disqualify a score increase, read as `<` it repeats a).
* 22 n.º 1: the penalty "taxa de juro" is read as an annual simple rate, pro rata over days/365 (our choice).
* Judgment facts (commercial exploitation assured, market failure, dolo, "motivo fundamentado", repairability)
  are `Bool` inputs. Values set outside the batch (annual allocations, maximum aid intensity, the limits of
  DL 74/2021 art. 5 n.º 8 and of Lei 55/2012 art. 17.º-A n.º 11, the phase ceiling by despacho) are parameters.

## Findings
* 7 n.os 3 and 4 (depends on the reading) overlap with different thresholds: a foreign-initiative
  work made through a Portuguese executive producer (or a de facto coproduction) whose activities in
  Portugal do not include shooting falls under both «a elegibilidade atinge-se com um mínimo de 20
  pontos na tabela, dos quais pelo menos 8 pontos no subtotal da parte A» (n.º 3) and «... um mínimo
  de 25 pontos na tabela, dos quais pelo menos 9 pontos no subtotal da parte A» (n.º 4). Neither the
  article nor Anexo I says which prevails.
  - If n.os 3 and 4 are independent special regimes, a project scoring 22 (8 in part A) is eligible
    under one and not under the other (`art7_overlap_conflict`).
  - If n.º 4 prevails as the narrower case (a work with no shooting in Portugal), that project is
    not eligible and the defect disappears. No definition encodes that second reading.

## Notes (not findings)
* 12 n.º 3 says each phase is «composta por quatro distintos períodos» but lists five (a–e), each 10 working days.
  The four periods b–e add up to the 40 working days of n.º 2 «entre o encerramento das candidaturas e a decisão
  final» (`art12_periods_after_close`), so the count is a drafting slip with no effect.
* 12 n.º 5: 29 June–10 July 2026 spans exactly 10 weekdays, matching the 10-day submission period
  (`art12_2026_window_weekdays`).
* 16 n.º 5 cites «n.º 2 do artigo 6.º» for the scoring conditions and «artigo 7.º» for the incentive percentages;
  these are art. 7 and art. 9 (as art. 17 n.º 5 has it). Only the auditor's certification scope; no rule changes.
* 17 n.º 2 cites «n.º 8 do artigo 10.º» for the start of eligibility; the 24/36-month window is art. 10 n.º 9. The
  deadline is stated in art. 17 n.º 2 itself.
* 18 n.º 3 is a verbless fragment ("O valor da última prestação ... até ao valor de 20 %"); read as a 20 % cap.
  The maxima 10 + 40 + 30 + 20 add up to exactly 100 % (`art18_instalments_full`).
* 10 n.º 5: five 10 % sublimits allow 50 %, so the 35 % overall cap can bind with every sublimit respected
  (`art10_overall_cap_binds`); same for 20 % vs 5 × 5 % (n.º 6).
* Medium vs large: at the large-production entry threshold (2,5 M€ of ordinary expense) the medium-budget rate
  pays more than the large one even at its maximum excess rate (`medium_beats_large_at_entry`); the two are not
  cumulable (11 n.º 2). Large cap of 6 M€ is reached at 23,6 M€ of ordinary expense (`large_cap_reached`).
* Prospection: a full team (8) at the food and lodging ceilings costs 2 800 €/day, so the 15 000 € cap binds from
  the sixth day (`prospection_cap_sixth_day`).

## Left out
Content of the cultural points table (Anexo I) beyond the thresholds; the procedural content of 14 n.os 4, 10–12,
16 n.os 6–8 and 17 n.os 6–8 (documents to deliver), which have no decidable condition beyond what is encoded.
-/

namespace Law.Acts.Portaria_276_B_2026.P007

open Law

/-- Add `k` calendar months, keeping the day number (see header). -/
def monthsAfter (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Add `k` years, same day and month. -/
def yearsAfter (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- 1 € in cents. -/
def euro : Cents := 100

/-- The two RIPAC incentives. -/
inductive Incentive
  | medium   -- Incentivo Financeiro à Produção Cinematográfica e Audiovisual de Médio Orçamento
  | large    -- Incentivo Financeiro à Grande Produção Cinematográfica e Audiovisual
  deriving DecidableEq, Repr

/-! ## Article 5 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Project types by holding of production rights. -/
inductive ProjectKind
  | portuguese            -- a) all producers established in Portugal
  | officialCoproduction  -- b) recognised under co-production agreements
  | deFactoCoproduction   -- c)
  | foreignExecProducer   -- d) i) local executive producer is applicant and beneficiary
  | foreignVehicle        -- d) ii) company/branch set up in Portugal (art. 3 n.os 2 and 3 cases)
  deriving DecidableEq, Repr

/-- Facts of a co-production contract relevant to 5 n.º 2. -/
structure CoproductionFacts where
  officialRecognitionPossible : Bool
  contractualLink : Bool
  coOwnershipOfRights : Bool     -- production, reproduction and exploitation
  coOwnershipOfMaster : Bool     -- negative or master
  sharesFixed : Bool
  revenueSplitFixed : Bool
  applicableLawFixed : Bool
  portugueseCoproducer : Bool    -- 5 n.º 1 c)
  deriving Repr

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.º 2 (vigor 1900-01-01). De facto coproduction: no official recognition possible and a contract with all the listed contents. -/
def isDeFactoCoproduction (c : CoproductionFacts) : Bool :=
  !c.officialRecognitionPossible && c.contractualLink && c.coOwnershipOfRights && c.coOwnershipOfMaster &&
    c.sharesFixed && c.revenueSplitFixed && c.applicableLawFixed && c.portugueseCoproducer

/-- Financing declared with the application (5 n.os 3 and 4). -/
structure Financing where
  /-- contracts, or firm and final public support decisions, dated up to the application date -/
  contractedOrFirmDecision : Cents
  /-- producer's own capital backed by a bank or certified accountant declaration -/
  ownCapitalCertified : Cents
  /-- producer's own capital without such declaration -/
  ownCapitalUncertified : Cents
  /-- support or participation in kind or services -/
  inKind : Cents
  deriving Repr

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Confirmed financing: contracts/firm decisions and certified own capital; in-kind support excluded. -/
def confirmedFinancing (f : Financing) : Cents := f.contractedOrFirmDecision + f.ownCapitalCertified

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Confirmed financing must cover MORE than 50 % of the planned eligible expense. -/
def financingRequirementMet (f : Financing) (plannedEligible : Cents) : Bool :=
  2 * confirmedFinancing f > plannedEligible

/-- Exactly half is not enough (strict "mais de 50 %"). -/
theorem art5_exactly_half_fails (f : Financing) (h : 2 * confirmedFinancing f = 1000000) :
    financingRequirementMet f 1000000 = false := by
  simp [financingRequirementMet, h]

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.º 5 (vigor 1900-01-01). Minimum certified eligible expense in Portugal: medium 500 000 € (200 000 € documentaries / no shooting), large 2 500 000 € per work or season. -/
def minEligibleSpend : Incentive → (documentaryOrNoShooting : Bool) → Cents
  | .medium, false => 500000 * euro
  | .medium, true  => 200000 * euro
  | .large, _      => 2500000 * euro

/-- Source: Portaria 276-B/2026 [anexo] art. 5 n.os 6 e 7 (vigor 1900-01-01). Principal shooting/animation (or, without shooting in Portugal, works in Portugal) must start within six months of the application or prior registration. -/
def startDeadlineMet (applicationOrRegistration : Date) (shootsInPortugal : Bool)
    (shootingStart worksInPortugalStart : Date) : Bool :=
  let s := if shootsInPortugal then shootingStart else worksInPortugalStart
  decide (s ≤ monthsAfter applicationOrRegistration 6)

/-- Inputs to art. 5. -/
structure Art5Input where
  producedInPortugal : Bool          -- totally or partly
  kind : ProjectKind
  deFacto : CoproductionFacts        -- used when kind = deFactoCoproduction
  financing : Financing
  plannedEligible : Cents
  incentive : Incentive
  documentaryOrNoShooting : Bool
  certifiedEligibleInPortugal : Cents
  applicationOrRegistration : Date
  shootsInPortugal : Bool
  shootingStart : Date
  worksInPortugalStart : Date
  commercialExploitationAssured : Bool   -- n.º 8, judgment

/-- Source: Portaria 276-B/2026 [anexo] art. 5 (vigor 1900-01-01). All art. 5 requirements (admission and, for n.º 5, the award at final assessment). -/
def art5Met (i : Art5Input) : Bool :=
  i.producedInPortugal &&
  (i.kind != .deFactoCoproduction || isDeFactoCoproduction i.deFacto) &&
  financingRequirementMet i.financing i.plannedEligible &&
  decide (i.certifiedEligibleInPortugal ≥ minEligibleSpend i.incentive i.documentaryOrNoShooting) &&
  startDeadlineMet i.applicationOrRegistration i.shootsInPortugal i.shootingStart i.worksInPortugalStart &&
  i.commercialExploitationAssured

/-! ## Article 6 -/

/-- Inputs to art. 6. -/
structure Art6Input where
  theatricalFeature : Bool        -- 1 a)
  tvOrVodWork : Bool              -- 1 b)
  interactiveOrXR : Bool          -- 1 c) (of the same types)
  independent : Bool              -- art. 7 DL 74/2021 notion, input
  foreign : Bool                  -- 2 b)
  portugueseOrCoproduction : Bool
  nonIndependentQuotaAvailable : Bool   -- 2 a) via art. 9 n.º 8
  fictionSeries : Bool
  costPerMinute : Cents
  excludedContent : Bool          -- 4 a), judgment
  marketFailureAndIncentiveEffect : Bool  -- 4 b), judgment
  sameTitleOtherFormatAdmitted : Bool     -- 5

/-- Source: Portaria 276-B/2026 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Fiction series: production cost per minute at least 3 000,00 €. -/
def seriesCostOk (fictionSeries : Bool) (costPerMinute : Cents) : Bool :=
  !fictionSeries || decide (costPerMinute ≥ 3000 * euro)

/-- Source: Portaria 276-B/2026 [anexo] art. 6 (vigor 1900-01-01). Eligible type and format, independence or its exceptions, cost per minute, no exclusion, no duplicate film/series. -/
def art6Met (i : Art6Input) : Bool :=
  (i.theatricalFeature || i.tvOrVodWork || i.interactiveOrXR) &&
  (i.independent || i.foreign || (i.portugueseOrCoproduction && i.nonIndependentQuotaAvailable)) &&
  seriesCostOk i.fictionSeries i.costPerMinute &&
  !i.excludedContent && i.marketFailureAndIncentiveEffect &&
  !i.sameTitleOtherFormatAdmitted

/-! ## Article 7 -/

/-- Scoring regimes of art. 7. -/
inductive ScoringRegime
  | general                  -- n.º 2
  | foreignExecOrDeFacto     -- n.º 3
  | noShooting               -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 276-B/2026 [anexo] art. 7 n.os 2 a 4 (vigor 1900-01-01). (minimum total of parts A+B, minimum of part A). -/
def threshold : ScoringRegime → Nat × Nat
  | .general => (45, 18)
  | .foreignExecOrDeFacto => (20, 8)
  | .noShooting => (25, 9)

/-- Source: Portaria 276-B/2026 [anexo] art. 7 n.os 2 a 4 (vigor 1900-01-01). Cultural eligibility test. -/
def passesScoring (r : ScoringRegime) (total partA : Nat) : Bool :=
  decide (total ≥ (threshold r).1) && decide (partA ≥ (threshold r).2)

/-- The general threshold is the strictest: passing it passes the other two. -/
theorem art7_general_strictest (r : ScoringRegime) (t a : Nat) (h : passesScoring .general t a = true) :
    passesScoring r t a = true := by
  cases r <;> simp_all [passesScoring, threshold] <;> omega

/-- Finding (depends on the reading): a project in both n.º 3 and n.º 4 (foreign, executive
producer, no shooting) scoring 22 with 8 in part A is eligible under n.º 3 and ineligible under
n.º 4. If n.º 4 prevails as the narrower case, only its threshold counts and the defect
disappears. -/
theorem art7_overlap_conflict :
    passesScoring .foreignExecOrDeFacto 22 8 = true ∧ passesScoring .noShooting 22 8 = false := by decide

/-! ## Article 9 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Large production bands: 30 % on the first 2 000 000 € of base, up to 25 % on the excess (exact, 10⁻⁵ cent). -/
def largeBanded (ordinary : Cents) (excessRate : Rate) : Int :=
  let first := min ordinary (2000000 * euro)
  let excess := max (ordinary - 2000000 * euro) 0
  scaled first 30000 + scaled excess (min (max excessRate 0) 25000)

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Large production cap per project: 6 000 000 € per work; 3 000 000 € per episode of a series, at most 6 000 000 € per project. -/
def largeCap (series : Bool) (episodes : Nat) : Cents :=
  if series then min (3000000 * euro * (episodes : Int)) (6000000 * euro) else 6000000 * euro

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.os 1 a 3 (vigor 1900-01-01). Large production incentive: 30 % on special expenses (low-density territories, autonomous regions, disabled crew) plus the bands on the rest, capped. Inputs net of State grants. -/
def largeIncentive (special ordinary : Cents) (excessRate : Rate) (series : Bool) (episodes : Nat) : Int :=
  min (scaled special 30000 + largeBanded ordinary excessRate) (largeCap series episodes * 100000)

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.os 4 a 6 (vigor 1900-01-01). Medium budget incentive: 30 % general, 40 % on special expenses, capped at 1 000 000,00 € (exact, 10⁻⁵ cent). -/
def mediumIncentive (special ordinary : Cents) : Int :=
  min (scaled special 40000 + scaled ordinary 30000) (1000000 * euro * 100000)

/-- The large cap of 6 M€ for a single work is reached at 23,6 M€ of ordinary expense at the maximum 25 %. -/
theorem large_cap_reached :
    scaled 0 30000 + largeBanded (23600000 * euro) 25000 = largeCap false 0 * 100000 := by decide

/-- At the large-production entry threshold (2,5 M€ ordinary), the medium-budget incentive (750 000 €) exceeds the
large one even at the maximum excess rate (725 000 €). -/
theorem medium_beats_large_at_entry :
    largeIncentive 0 (2500000 * euro) 25000 false 0 < mediumIncentive 0 (2500000 * euro) := by decide

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.º 7 (vigor 1900-01-01). Medium budget: awards in a phase at most half of the annual amount (annual amount from art. 10 n.os 1 e 2 of the approving portaria, a parameter). -/
def phaseWithinLimit (awardedInPhase annualAmount : Cents) : Bool :=
  decide (2 * awardedInPhase ≤ annualAmount)

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.os 8 e 9 (vigor 1900-01-01). Non-independent works (art. 6 n.º 2 a)): yearly total at most 15 % of each incentive's allocation, plus the DL 74/2021 limit (input); once reached, no further such projects that year. -/
def nonIndependentAwardAllowed (alreadyAwarded newAward allocation : Cents) (dl74LimitRespected : Bool) : Bool :=
  decide (100 * alreadyAwarded < 15 * allocation) &&
  decide (100 * (alreadyAwarded + newAward) ≤ 15 * allocation) && dl74LimitRespected

/-- n.º 9: once the 15 % has been reached, no new award, however small. -/
theorem art9_quota_closed (a n alloc : Cents) (b : Bool) (h : 100 * a ≥ 15 * alloc) :
    nonIndependentAwardAllowed a n alloc b = false := by
  unfold Cents at *
  have h' : ¬ (100 * a < 15 * alloc) := by omega
  simp [nonIndependentAwardAllowed, h']

/-! ## Article 10 -/

/-- Supplier facts for 10 n.º 1 b). -/
structure Supplier where
  seatOrPEInPortugalRegistered : Bool   -- i)
  permanentEmployeeInPortugal : Bool    -- ii)
  invoiceFromPortugueseEntity : Bool    -- iii)
  servicesOrMaterialInPortugal : Bool   -- iv)
  mobileEquipmentObtainedInPortugal : Bool  -- v) (true when not applicable)

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.º 1 b) (vigor 1900-01-01). Goods and services from companies are eligible only if all five conditions hold. -/
def supplierEligible (s : Supplier) : Bool :=
  s.seatOrPEInPortugalRegistered && s.permanentEmployeeInPortugal && s.invoiceFromPortugueseEntity &&
    s.servicesOrMaterialInPortugal && s.mobileEquipmentObtainedInPortugal

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Expenses with EU/EEA providers count up to 20 % of the eligible expense (base including them): at most a quarter of the domestic amount. -/
def admittedEU (domestic eu : Cents) : Cents := min eu (domestic / 4)

theorem art10_eu_share (d e : Cents) :
    5 * admittedEU d e ≤ d + admittedEU d e := by
  unfold Cents at *
  simp only [admittedEU]
  omega

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.os 3 e 4 (vigor 1900-01-01). Prior development expense eligible if within 12 months before the application (author rights: no time limit), incorporated in budget and accounts and certified. -/
def developmentExpenseEligible (spent application : Date) (authorRights incorporatedAndCertified : Bool) : Bool :=
  incorporatedAndCertified && decide (spent ≤ application) &&
    (authorRights || decide (application ≤ monthsAfter spent 12))

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.os 5 e 6 (vigor 1900-01-01). Capped remuneration lines a)–e): each at 10 % (5 % without shooting) and together 35 % (20 %) of the eligible expense in Portugal. -/
def admittedRemunerations (noShooting : Bool) (eligibleInPortugal : Cents) (lines : List Cents) : Cents :=
  let (overall, sub) : Int × Int := if noShooting then (20, 5) else (35, 10)
  let capped := lines.map fun x => min x (sub * eligibleInPortugal / 100)
  min (capped.foldl (· + ·) 0) (overall * eligibleInPortugal / 100)

/-- With every line at its 10 % sublimit (50 % in all), the 35 % overall cap binds. -/
theorem art10_overall_cap_binds :
    admittedRemunerations false 100000000 [10000000, 10000000, 10000000, 10000000, 10000000] = 35000000 := by
  decide

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.º 9 (vigor 1900-01-01). Production expenses only eligible within 24 months (36 for animation) after the start of eligibility. -/
def withinExpenseWindow (eligibilityStart spent : Date) (animation : Bool) : Bool :=
  decide (eligibilityStart ≤ spent) && decide (spent ≤ monthsAfter eligibilityStart (if animation then 36 else 24))

/-- Source: Portaria 276-B/2026 [anexo] art. 10 n.os 10 e 11 (vigor 1900-01-01). Medium budget: eligible expenses must start within six months of contract signature, extendable once by six months (justified, ICA decision); otherwise the contract is revoked. Returns `true` if the contract is revoked. -/
def art10ContractRevoked (signature expenseStart : Date) (extensionGranted : Bool) : Bool :=
  let limit := monthsAfter signature (if extensionGranted then 12 else 6)
  !decide (expenseStart ≤ limit)

/-! ## Article 11 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 11 n.os 2 e 3 (vigor 1900-01-01). No two RIPAC incentives for the same production; medium budget: per (direct or indirect) beneficiary at most 30 % of the year's allocation. -/
def art11Allowed (otherRipacForSameProduction : Bool) (inc : Incentive)
    (entityYearTotalWithNew allocation : Cents) : Bool :=
  !otherRipacForSameProduction &&
  (inc != .medium || decide (100 * entityYearTotalWithNew ≤ 30 * allocation))

/-! ## Article 12 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Large production: eligible projects funded in order of entry up to the year's budget (prefix rule); returns which are funded. -/
def fundedInOrder (budget : Cents) : List Cents → List Bool
  | [] => []
  | x :: xs => if x ≤ budget then true :: fundedInOrder (budget - x) xs else false :: xs.map (fun _ => false)

/-- Source: Portaria 276-B/2026 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Working days of the five periods a)–e) of a medium-budget phase. -/
def phasePeriods : List Nat := [10, 10, 10, 10, 10]

/-- Periods b)–e) give the 40 working days of n.º 2 between close of submissions and final decision, although
n.º 3 announces «quatro» periods and lists five. -/
theorem art12_periods_after_close : (phasePeriods.drop 1).foldl (· + ·) 0 = 40 ∧ phasePeriods.length = 5 := by
  decide

/-- Source: Portaria 276-B/2026 [anexo] art. 12 n.os 2 e 4 (vigor 1900-01-01). Medium budget: two phases a year, the first opening by the end of March, the second by the end of September, unless postponed by despacho. -/
def phaseOpeningOk (year : Nat) (secondPhase : Bool) (opening : Date) (postponedByDespacho : Bool) : Bool :=
  postponedByDespacho ||
    decide (opening ≤ (if secondPhase then (⟨year, 9, 30⟩ : Date) else ⟨year, 3, 31⟩))

/-- Source: Portaria 276-B/2026 [anexo] art. 12 n.º 5 (vigor 1900-01-01). 2026 submission window. -/
def window2026 : Date × Date := (⟨2026, 6, 29⟩, ⟨2026, 7, 10⟩)

/-- Number of Monday–Friday days in `[a, a + n)`. -/
def weekdaysFrom (a : Date) : Nat → Nat
  | 0 => 0
  | n + 1 => weekdaysFrom a n + (if Date.weekday (Date.addDays a n) < 5 then 1 else 0)

theorem art12_2026_window_weekdays :
    weekdaysFrom window2026.1 (window2026.2.toDays - window2026.1.toDays + 1) = 10 := by decide

/-! ## Article 14 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 14 n.os 1 a 3, 6, 7 e 13 (vigor 1900-01-01). Working-day deadlines: ICA analysis 10, hearing 10, Commission 10, ICA reply to clarification 2, contract 10. -/
structure Art14Deadlines where
  icaAnalysis : Nat := 10
  hearing : Nat := 10
  commission : Nat := 10
  icaClarificationReply : Nat := 2
  contract : Nat := 10

/-- Commission behaviour within its 10 working days. -/
inductive CommissionResponse | approve | requestClarification | silent
  deriving DecidableEq

/-- Source: Portaria 276-B/2026 [anexo] art. 14 n.os 6 e 8 (vigor 1900-01-01). Silence of the Commission within the period counts as approval. -/
def commissionApproved : CommissionResponse → Bool
  | .approve => true
  | .silent => true
  | .requestClarification => false

/-! ## Article 15 -/

/-- Inputs to 15 n.º 2. -/
structure ProjectChanges where
  coproductionOrExecProducerChange : Bool   -- a)
  scoredPersonnelChange : Bool              -- b)
  scriptOrProductionChangeAffectingScore : Bool  -- c)
  budget : Cents
  newBudget : Cents
  eligibleReductionRisksEligibility : Bool  -- d) second part

/-- Source: Portaria 276-B/2026 [anexo] art. 15 n.os 1 e 2 (vigor 1900-01-01). Revision must be requested on significant modifications, incl. budget variations above 15 %. -/
def revisionRequired (c : ProjectChanges) : Bool :=
  c.coproductionOrExecProducerChange || c.scoredPersonnelChange || c.scriptOrProductionChangeAffectingScore ||
  decide (100 * (c.newBudget - c.budget) > 15 * c.budget) ||
  decide (100 * (c.budget - c.newBudget) > 15 * c.budget) ||
  c.eligibleReductionRisksEligibility

/-- Exactly 15 % is not a significant variation. -/
theorem art15_exactly_15_not_significant :
    revisionRequired ⟨false, false, false, 10000000, 11500000, false⟩ = false := by decide

/-- Source: Portaria 276-B/2026 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Revision may increase the provisional incentive only within art. 9 limits and Lei 55/2012 art. 17.º-A n.º 11 (input). -/
def revisedIncentive (initial requested art9Cap : Int) (externalLimitOk : Bool) : Int :=
  if requested ≤ initial then requested
  else if requested ≤ art9Cap && externalLimitOk then requested else initial

/-- Source: Portaria 276-B/2026 [anexo] art. 15 n.os 7 e 8 (vigor 1900-01-01). Scoring failure after revision or final assessment (score below the last supported project of the phase, or tie-break basis lost); leads to resolution with just cause. -/
def scoringFailure (score lastSupportedInPhase : Nat) (tieBreakBasisLost : Bool) : Bool :=
  decide (score < lastSupportedInPhase) || tieBreakBasisLost

/-! ## Articles 16 and 17 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 16 n.os 2 e 3 (vigor 1900-01-01). Large production: final assessment request within 24 months (36 animation) of provisional admission, +12 on reasoned request; otherwise breach and revocation. -/
def largeFinalRequestInTime (admission request : Date) (animation extended : Bool) : Bool :=
  decide (request ≤ monthsAfter admission ((if animation then 36 else 24) + (if extended then 12 else 0)))

/-- Source: Portaria 276-B/2026 [anexo] art. 16 n.os 1, 4 e 9 a 11 (vigor 1900-01-01). Request admissible after completion (delivery of final version etc.) and the ROC audit report; ICA 10 working days, complaint 10, decision on complaint 10 (final). -/
structure Art16Procedure where
  workCompleted : Bool
  auditReportDelivered : Bool
  icaDecision : Nat := 10
  complaint : Nat := 10
  complaintDecision : Nat := 10

def art16RequestAdmissible (p : Art16Procedure) : Bool := p.workCompleted && p.auditReportDelivered

/-- Source: Portaria 276-B/2026 [anexo] art. 17 n.os 1 a 3 (vigor 1900-01-01). Medium budget: request after completion + audit and demonstrated commercial exploitation; within 24 months (36 animation) of start of eligibility, +12 at most; otherwise breach (art. 22). -/
def mediumFinalRequestOk (eligibilityStart request : Date) (animation extended completedAndAudited exploitationShown : Bool) : Bool :=
  completedAndAudited && exploitationShown &&
  decide (request ≤ monthsAfter eligibilityStart ((if animation then 36 else 24) + (if extended then 12 else 0)))

/-- Source: Portaria 276-B/2026 [anexo] art. 17 n.º 12 (vigor 1900-01-01). Final assessment may exceed the admission amount only for higher eligible expense, respecting art. 15, budget availability and the phase ceiling (despacho, parameter). -/
def mediumFinalAmount (admitted computed : Int) (higherExpense art15Ok budgetAvailable : Bool) (phaseCeiling : Int) : Int :=
  if computed ≤ admitted then computed
  else if higherExpense && art15Ok && budgetAvailable then min computed phaseCeiling
  else admitted

/-! ## Article 18 -/

/-- Source: Portaria 276-B/2026 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Large production: payment by the end of April of the year after completion, taken as the date of final assessment. -/
def largePaymentDeadline (finalAssessment : Date) : Date := ⟨finalAssessment.y + 1, 4, 30⟩

/-- Source: Portaria 276-B/2026 [anexo] art. 18 n.os 2 e 3 (vigor 1900-01-01). Medium budget instalment maxima (milli-percent of the benefit): 10 %, up to 40 %, up to 30 %, last up to 20 %. -/
def instalmentMax : List Rate := [10000, 40000, 30000, 20000]

theorem art18_instalments_full : instalmentMax.foldl (· + ·) 0 = 100000 := by decide

/-- Source: Portaria 276-B/2026 [anexo] art. 18 n.os 4 e 5 (vigor 1900-01-01). Each instalment against certified execution of the previous one; ICA validates in 10 working days and pays in 10 more. -/
def instalmentPayable (previousExecutionCertified : Bool) (index : Nat) : Bool :=
  index == 0 || previousExecutionCertified

/-- Source: Portaria 276-B/2026 [anexo] art. 18 n.º 6 (vigor 1900-01-01). Reduction when total public funding exceeds the maximum aid intensity (parameter, as amount). -/
def overIntensityReduction (totalPublic maxAllowed : Cents) : Cents := max (totalPublic - maxAllowed) 0

/-! ## Articles 20 to 22 -/

/-- Outcome of an omitted mention. -/
inductive MentionOutcome | none | repair | reduce15 | resolution
  deriving DecidableEq, Repr

/-- Source: Portaria 276-B/2026 [anexo] art. 20 n.os 2 e 3 (vigor 1900-01-01). Missing mention: repair if possible; else 15 % reduction; with dolo, gross negligence or bad faith and no repair, resolution. -/
def mentionOutcome (omitted repairable culpable : Bool) : MentionOutcome :=
  if !omitted then .none
  else if repairable then .repair
  else if culpable then .resolution
  else .reduce15

/-- Source: Portaria 276-B/2026 [anexo] art. 20 n.º 2 b) (vigor 1900-01-01). Support after the 15 % reduction (exact, 10⁻⁵ cent). -/
def reducedSupport (support : Cents) : Int := scaled support 85000

/-- Source: Portaria 276-B/2026 [anexo] art. 21 n.º 2 (vigor 1900-01-01). False declarations: barred from applying for five years (end date). -/
def falseDeclarationBarEnds (established : Date) : Date := yearsAfter established 5

/-- Source: Portaria 276-B/2026 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Penalty clause on resolution: EURIBOR 6 m + 3 % (annual, simple, days/365) since release, in 10⁻⁵ cent. -/
def penaltyClause (received : Cents) (euribor6m : Rate) (days : Nat) : Int :=
  scaled received (euribor6m + 3000) * days / 365

/-- Source: Portaria 276-B/2026 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Total to return: whole incentive received plus penalty (10⁻⁵ cent). -/
def refundDue (received : Cents) (euribor6m : Rate) (days : Nat) : Int :=
  received * 100000 + penaltyClause received euribor6m days

/-- Source: Portaria 276-B/2026 [anexo] art. 22 n.os 2 e 3 (vigor 1900-01-01). Optional five-year interdiction only for dolo or gross negligence (also against indirect beneficiaries). -/
def interdictionAvailable (doloOrGrossNegligence : Bool) : Bool := doloOrGrossNegligence

/-! ## Prospection regulation (second annex) -/

/-- One mission participant. -/
structure Participant where
  foreignTeam : Bool
  days : Nat
  food : Cents
  lodging : Cents   -- APA regime
  transport : Cents
  flightHours : Nat
  businessClass : Bool

/-- Source: Portaria 276-B/2026 [anexo] art. 4 n.os 3, 4 e 6 (vigor 1900-01-01). Prospection regulation: food up to 100 €/day, APA lodging up to 250 €/day per member; business class only for itineraries over 7 hours. -/
def participantEligible (p : Participant) : Cents :=
  min p.food (100 * euro * p.days) + min p.lodging (250 * euro * p.days) +
    (if p.businessClass && p.flightHours ≤ 7 then 0 else p.transport)

/-- Source: Portaria 276-B/2026 [anexo] art. 4 n.os 2 e 7 (vigor 1900-01-01). Prospection regulation: at most four members of each team; support capped at 15 000,00 € per project. -/
def prospectionSupport (ps : List Participant) : Cents :=
  let f := (ps.filter (·.foreignTeam)).take 4
  let p := (ps.filter (!·.foreignTeam)).take 4
  min ((f ++ p).foldl (fun s x => s + participantEligible x) 0) (15000 * euro)

/-- Full team at the ceilings: 8 × 350 € = 2 800 €/day; 5 days fit under 15 000 €, 6 days exceed it. -/
theorem prospection_cap_sixth_day :
    8 * (100 + 250) * 5 ≤ 15000 ∧ 8 * (100 + 250) * 6 > 15000 := by decide

/-- Source: Portaria 276-B/2026 [anexo] art. 9 n.os 1 a 3 (vigor 1900-01-01). Prospection regulation payment: obligations and tax/SS regularity, mission done, accounts validated by a certified accountant, and request within 12 months of the award decision (else caducidade). -/
def prospectionPaymentDue (award request : Date) (obligationsAndRegular missionDone accountsValidated : Bool) : Bool :=
  obligationsAndRegular && missionDone && accountsValidated && decide (request ≤ monthsAfter award 12)

end Law.Acts.Portaria_276_B_2026.P007
