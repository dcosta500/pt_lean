import Law.Common

/-!
# DL 98/2007 (incentivo à leitura de publicações periódicas — porte pago), batch 007

## Articles formalized
* 1: the State pays part of the postage of subscribed copies; only up to 200 g per copy (supplements and inserts
  included) is subsidised; the owner/publisher must have organised accounts and a regularised tax and social-security
  position; gifts (brindes) are excluded.
* 2: the excluded publications (a)-g)), with the 50 % advertising-surface cliff of f).
* 3: the cumulative general access conditions (ERC classification, ≥ 1 year of registration, minimum run of
  uninterrupted editions, maximum periodicity).
* 4: the 80 % rate for general-information publications and its staffing tiers a)-d), the alternative e) (≤ 25 %
  advertising), the low-density reduction of n.º 2 and the one-publication-per-worker rule of n.º 3.
* 4-A, 4-B, 4-C: the 90 % / 85 % / 100 % ceilings ("pode ... atingir"), their conditions and time limits; 4-B n.º 2
  definition of low-density territory (NUTS III < 100 inhabitants/km²).
* 5: 95 % for disability publications edited by representative associations (registered at application), 80 % for
  the n.º 2-5 categories with ≤ 20 % advertising, 200 g ceiling (n.º 9).
* 8: the renewal grace period: 3/4 of the subscription period, at most 9 months; renewal back-dated (n.º 2).
* 10: the access title is valid for two years.
* 11: the 15-day reporting duty, the 60-day substitution duty, the 15-day duty on transfer of ownership.
* 13, 14, 15: coima frames (natural / legal persons), halved for negligence.
* 16: the accessory sanctions (muito grave; two graves within three years), at most two years.
* 17 n.º 3: the 60 % / 40 % split of the coimas.
* 18-A n.º 3: ANACOM reports due by 31 January of the following year.
* 19: repayment within 30 days of notification; late-payment interest from the following day.
* 20 n.º 2: 10 % of the appropriation earmarked for inspection costs.

## Modelling choices and readings
* Rates in milli-percent (`Law.Rate`), money in cents. Weight in grams.
* Periodicity is the interval between editions in hours over a 365-day year: daily 24, trissemanal 56,
  semanal 168, quinzenal 336, mensal 730, anual 8760. "Periodicidade superior a X" = a longer interval than X.
* ERC classification, "conceito de imprensa", content tests (2 e)), "manifesto interesse", CCDR decisions and the
  deferral of the 4-A / 4-C candidaturas are `Bool` inputs.
* 4-A/4-B/4-C say the rate "pode ... atingir": the model gives the maximum attainable rate as the largest ceiling
  whose conditions hold (`maxGeneralRate`). They only apply to the art. 4 regime and (all three) only to subscribers
  in Portugal.
* 8 n.º 1: the grace period is kept in quarter-months: `min (3 × months) 36`.
* 10 n.º 2: "válido por dois anos": valid on day `t` iff `issue ≤ t < issue + 2 years` (same calendar day).
* 11 / 19: deadlines as `Date.addDays`; no CPA rules for counting are applied (the act states none).
* Negligence (13-15 n.º 2): both bounds halved; cents exact.

## Findings
* `ads_limit_penalises_staff_path`: depends on the reading. Art. 15 n.º 1 d) punishes as muito grave
  the use of the benefit when the publication exceeds the advertising limits «referidos na alínea f)
  do artigo 2.º, na alínea e) do n.º 1 do artigo 4.º» (25 %) and others. Alínea e) punishes the
  staff shortfall only «caso tenha concorrido para a determinação do regime aplicável».
  - the difference between d) and e) is deliberate: a publication that qualified by its staff (4 n.º
    1 a) to d)), bound only by the 50 % of 2 f), and that carries 30 % of advertising is eligible
    and yet commits a muito grave offence by using the benefit;
  - the 25 % is only a condition of those who qualify by 4 n.º 1 e), and only they are bound by it:
    that publication commits no offence. No defect.
* `communities_no_min_run`: depends on the reading. Art. 3 a) admits publications of «informação
  geral de âmbito regional ou especialmente dirigidas às comunidades portuguesas no estrangeiro ou
  de informação especializada». For a non-daily periodicity, c) ii) sets the minimum run only for
  «publicações de informação geral de âmbito regional» (5 years) and «de informação especializada»
  (2 years).
  - the publications for the communities are a category of their own, as in 3 a): they get no
    minimum run, and one with no past editions passes c);
  - c) ii) only abbreviates the categories of a), and those publications follow the 5 years of
    general information, the regime where art. 4 n.º 1 also puts them. No defect. No theorem encodes
    this reading.

## Notes (not findings)
* `staff_path_irrelevant_below_25` — under 4 n.º 1 the conditions are alternatives ("numa das seguintes"), and e)
  covers every periodicity art. 3 d) admits, so a publication with ≤ 25 % advertising qualifies with no staff;
  a)-d) only matter between 25 % and 50 %. This is what the text says; recorded, not claimed as an error.
* 5 n.º 9 repeats art. 1 n.º 2 (it mentions only supplements; art. 1 n.º 2 also counts inserts and applies to all).
* 11 n.º 6 refers to "publicações referidas no número anterior", but n.º 5 is revoked; n.º 6 (best market prices)
  is not computable and is left out.
* 15 n.º 1 c) refers to a minimum print run "fixada para o enquadramento"; no such minimum appears in the articles
  of this batch; c) is modelled as a `Bool` input.
* 13 n.º 1 a) (via art. 11 n.º 3) and d) overlap on the 60-day substitution; same frame, harmless.

## Left out
Triaged: 17 n.º 1-2, 18-A n.º 1-2, 20 n.º 1 (competence, organisational); 22 (spent transitional
regime, see triage).
-/

namespace Law.Acts.DL_98_2007.P007

open Law

/-! ## Art. 1 — the incentive, the 200 g ceiling, entity requirements -/

/-- Source: DL 98/2007 [corpo] art. 1 n.º 2 (vigor 2015-03-01). Weight ceiling per copy, in grams. -/
def maxWeight : Nat := 200

/-- Source: DL 98/2007 [corpo] art. 1 n.º 2 (vigor 2015-03-01). Subsidisable grams of a copy (copy, supplements
and inserts together): the part above 200 g is not covered. -/
def coveredWeight (copy supplements inserts : Nat) : Nat := min (copy + supplements + inserts) maxWeight

/-- Source: DL 98/2007 [corpo] art. 1 n.º 4-5 (vigor 2015-03-01). Entity requirements and the exclusion of gifts. -/
def entityAndItemOk (organisedAccounts taxAndSocialSecurityOk isGift : Bool) : Bool :=
  organisedAccounts && taxAndSocialSecurityOk && !isGift

theorem covered_le_200 (c s i : Nat) : coveredWeight c s i ≤ 200 := by
  unfold coveredWeight maxWeight; omega

/-! ## Art. 2 — excluded publications -/

structure Exclusion where
  politicalOwner : Bool      -- a)
  associationOwner : Bool    -- b)
  publicAdminOwner : Bool    -- c)
  free : Bool                -- d)
  prohibitedContent : Bool   -- e)
  adsPermille : Nat          -- f) advertising surface over 12 months, in ‰ of the space
  notPress : Bool            -- g)

/-- Source: DL 98/2007 [corpo] art. 2 (vigor 1900-01-01). Excluded iff any of a)-g); f) bites strictly above 50 %. -/
def excluded (e : Exclusion) : Bool :=
  e.politicalOwner || e.associationOwner || e.publicAdminOwner || e.free || e.prohibitedContent
    || decide (e.adsPermille > 500) || e.notPress

/-! ## Art. 3 — general access conditions -/

inductive Category | regional | communities | specialised
  deriving DecidableEq, Repr

/-- Hours between editions, by named periodicity (modelling choice, see header). -/
def hDaily : Nat := 24
def hTriweekly : Nat := 56
def hWeekly : Nat := 168
def hFortnightly : Nat := 336
def hMonthly : Nat := 730
def hAnnual : Nat := 8760

/-- Source: DL 98/2007 [corpo] art. 3 c) (vigor 1900-01-01). Minimum years of uninterrupted editions before the
application: daily 1; non-daily 5 (regional general information) or 2 (specialised); `none` when the text sets
nothing (non-daily publications for the communities abroad). -/
def minRunYears (c : Category) (intervalHours : Nat) : Option Nat :=
  if intervalHours ≤ hDaily then some 1
  else match c with
    | .regional => some 5
    | .specialised => some 2
    | .communities => none

/-- Source: DL 98/2007 [corpo] art. 3 d) (vigor 1900-01-01). Maximum interval: monthly (general) or annual
(specialised). -/
def maxInterval : Category → Nat
  | .specialised => hAnnual
  | _ => hMonthly

structure Applicant where
  category : Category
  ercClassified : Bool        -- a)
  yearsRegistered : Nat       -- b) full years of ERC registration
  yearsUninterrupted : Nat    -- c) full years of uninterrupted editions just before the application
  intervalHours : Nat         -- periodicity

/-- Source: DL 98/2007 [corpo] art. 3 (vigor 1900-01-01). The cumulative conditions a)-d). -/
def generalAccess (a : Applicant) : Bool :=
  a.ercClassified && decide (a.yearsRegistered ≥ 1)
    && (match minRunYears a.category a.intervalHours with
        | some n => decide (a.yearsUninterrupted ≥ n)
        | none => true)
    && decide (a.intervalHours ≤ maxInterval a.category)

/-- Finding that depends on the reading: if 3 c) ii) covers only the two categories that it names, a
weekly communities publication with no edition history passes 3 c). If it follows the 5 years of
general information, there is no defect. -/
theorem communities_no_min_run :
    generalAccess ⟨.communities, true, 1, 0, hWeekly⟩ = true ∧
    generalAccess ⟨.regional, true, 1, 4, hWeekly⟩ = false := by decide

/-! ## Art. 4 — general-information publications (80 %) -/

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1 (vigor 2025-03-27). Base rate for general-information publications. -/
def rateGeneral : Rate := 80000

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1 a)-d), n.º 2 (vigor 2025-03-27). Required (professionals with
employment contract, of whom journalists with card) by registered periodicity; `none` above monthly. Low-density
seat lowers a) to (3, 2). -/
def staffRequired (intervalHours : Nat) (lowDensity : Bool) : Option (Nat × Nat) :=
  if intervalHours ≤ hTriweekly then some (if lowDensity then (3, 2) else (5, 3))
  else if intervalHours ≤ hWeekly then some (3, 2)
  else if intervalHours ≤ hFortnightly then some (2, 1)
  else if intervalHours ≤ hMonthly then some (1, 1)
  else none

structure GeneralPub where
  intervalHours : Nat
  lowDensity : Bool
  professionals : Nat       -- n.º 3: each counted for this publication only
  journalists : Nat         -- among the professionals, with professional card
  workersExclusive : Bool   -- n.º 3: none is also counted for another publication
  adsPermille : Nat         -- advertising surface, ‰

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1 a)-d), n.º 2-3 (vigor 2025-03-27). The staffing paths. -/
def staffPath (p : GeneralPub) : Bool :=
  match staffRequired p.intervalHours p.lowDensity with
  | some (n, j) => p.workersExclusive && decide (p.professionals ≥ n) && decide (p.journalists ≥ j)
      && decide (p.journalists ≤ p.professionals)
  | none => false

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1 e) (vigor 2025-03-27). The advertising path: periodicity ≤ monthly and
advertising ≤ 25 %. -/
def adsPath (p : GeneralPub) : Bool :=
  decide (p.intervalHours ≤ hMonthly) && decide (p.adsPermille ≤ 250)

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1 (vigor 2025-03-27). 80 % iff art. 3 holds and one of a)-e) holds. -/
def qualifies80 (art3 : Bool) (p : GeneralPub) : Bool := art3 && (staffPath p || adsPath p)

/-- Note: with ≤ 25 % advertising, no staff is needed for any periodicity art. 3 d) admits. -/
theorem staff_path_irrelevant_below_25 (p : GeneralPub) (h1 : p.intervalHours ≤ hMonthly)
    (h2 : p.adsPermille ≤ 250) : qualifies80 true p = true := by
  simp [qualifies80, adsPath, h1, h2]

/-- Low density relaxes only tier a), down to tier b). -/
theorem low_density_only_tier_a (h : Nat) (hh : hTriweekly < h) :
    staffRequired h true = staffRequired h false := by
  unfold staffRequired; simp [Nat.not_le.mpr hh]

/-! ## Arts. 4-A, 4-B, 4-C — ceilings -/

/-- Source: DL 98/2007 [corpo] art. 4-A n.º 1 (vigor 2025-03-27). Digital-development ceiling. -/
def rateDigital : Rate := 90000
/-- Source: DL 98/2007 [corpo] art. 4-A n.º 2 (vigor 2025-03-27). Maximum duration, in consecutive months. -/
def digitalMaxMonths : Nat := 24
/-- Source: DL 98/2007 [corpo] art. 4-B n.º 1 (vigor 2025-03-27). Low-density / low-GDP ceiling. -/
def rateLowDensity : Rate := 85000
/-- Source: DL 98/2007 [corpo] art. 4-C n.º 1 (vigor 2015-03-01). School-subscriber ceiling. -/
def rateSchool : Rate := 100000

/-- Source: DL 98/2007 [corpo] art. 4-B n.º 2 (vigor 2025-03-27). NUTS III with fewer than 100 inhabitants per km²
(density given as inhabitants and area in km²). -/
def isLowDensity (inhabitants areaKm2 : Nat) : Bool := decide (inhabitants < 100 * areaKm2)

/-- Source: DL 98/2007 [corpo] art. 4-B n.º 1 (vigor 2025-03-27). Regional GDP per capita below 75 % of the
national one (both in cents). -/
def lowGdp (regional national : Nat) : Bool := decide (100 * regional < 75 * national)

structure Subscription where
  nationalResident : Bool
  digitalApproved : Bool         -- 4-A: candidatura deferida
  digitalMonthsElapsed : Nat     -- months since the majoração started
  lowDensityOrLowGdp : Bool      -- 4-B
  schoolSubscriber : Bool        -- 4-C: basic, secondary or higher education establishment in Portugal
  literacyApproved : Bool        -- 4-C: candidatura deferida
  withinProject : Bool           -- 4-C n.º 2
  firstSchoolSubscription : Bool -- 4-C n.º 2: one per establishment

/-- Source: DL 98/2007 [corpo] art. 4-A (vigor 2025-03-27). -/
def digitalApplies (s : Subscription) : Bool :=
  s.nationalResident && s.digitalApproved && decide (s.digitalMonthsElapsed < digitalMaxMonths)

/-- Source: DL 98/2007 [corpo] art. 4-C (vigor 2015-03-01). -/
def schoolApplies (s : Subscription) : Bool :=
  s.nationalResident && s.schoolSubscriber && s.literacyApproved && s.withinProject && s.firstSchoolSubscription

/-- Source: DL 98/2007 [corpo] art. 4-B n.º 1 (vigor 2025-03-27). -/
def lowDensityApplies (s : Subscription) : Bool := s.nationalResident && s.lowDensityOrLowGdp

/-- Source: DL 98/2007 [corpo] art. 4 n.º 1, 4-A n.º 1, 4-B n.º 1, 4-C n.º 1 (vigor 2025-03-27). Maximum attainable
rate for a qualifying general-information publication. -/
def maxGeneralRate (s : Subscription) : Rate :=
  if schoolApplies s then rateSchool
  else if digitalApplies s then rateDigital
  else if lowDensityApplies s then rateLowDensity
  else rateGeneral

theorem abroad_only_base (s : Subscription) (h : s.nationalResident = false) :
    maxGeneralRate s = rateGeneral := by
  simp [maxGeneralRate, schoolApplies, digitalApplies, lowDensityApplies, h]

theorem general_rate_bounds (s : Subscription) :
    rateGeneral ≤ maxGeneralRate s ∧ maxGeneralRate s ≤ 100000 := by
  unfold maxGeneralRate rateGeneral rateSchool rateDigital rateLowDensity
  split <;> (try split) <;> (try split) <;> decide

theorem digital_expires (s : Subscription) (h : s.digitalMonthsElapsed ≥ 24) : digitalApplies s = false := by
  simp [digitalApplies, digitalMaxMonths]; intros; omega

/-! ## Art. 5 — specialised publications -/

inductive Specialised | disability | science | literatureArts | lusophone | genderEquality
  deriving DecidableEq, Repr

/-- Source: DL 98/2007 [corpo] art. 5 n.º 1-5, 7 (vigor 2025-03-27). Rate, or `none` if not eligible. Disability
publications must be edited by a representative association and registered at application; the others must carry
≤ 20 % advertising. CCDR framing (n.º 6) is an input. -/
def specialisedRate (k : Specialised) (ccdrFramed representativeAssoc registered : Bool) (adsPermille : Nat) :
    Option Rate :=
  if !ccdrFramed then none else
  match k with
  | .disability => if representativeAssoc && registered then some 95000 else none
  | _ => if adsPermille ≤ 200 then some 80000 else none

/-- Source: DL 98/2007 [corpo] art. 5 n.º 9 (vigor 2025-03-27). Same 200 g ceiling as art. 1 n.º 2. -/
def specialisedMaxWeight : Nat := 200

theorem disability_no_ads_limit (a : Nat) : specialisedRate .disability true true true a = some 95000 := by
  simp [specialisedRate]

/-! ## Art. 8 — renewal grace -/

/-- Source: DL 98/2007 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Grace period after a subscription of `months`
months, in quarter-months: three quarters of the period, at most nine months. -/
def graceQuarterMonths (months : Nat) : Nat := min (3 * months) 36

theorem grace_cap_binds_from_year (m : Nat) (h : 12 ≤ m) : graceQuarterMonths m = 36 := by
  unfold graceQuarterMonths; omega

theorem grace_semester : graceQuarterMonths 6 = 18 := by decide  -- 4,5 months

/-- Source: DL 98/2007 [corpo] art. 8 n.º 2 (vigor 1900-01-01). A renewal made during the grace period starts at
the first edition after the end of the old period (an edition index), not at the payment. -/
def renewalStartEdition (lastEditionOfOldPeriod : Nat) : Nat := lastEditionOfOldPeriod + 1

/-! ## Art. 10 — access title -/

/-- Source: DL 98/2007 [corpo] art. 10 n.º 2 (vigor 2015-03-01). The title is valid for two years from issue. -/
def titleValid (issue t : Date) : Bool := decide (issue ≤ t) && decide (t < ⟨issue.y + 2, issue.m, issue.d⟩)

/-! ## Art. 11 — duties -/

/-- Source: DL 98/2007 [corpo] art. 11 n.º 1 (vigor 2025-03-27). Change reported within 15 days. -/
def changeReportedInTime (change report : Date) : Bool := decide (report ≤ change.addDays 15)

/-- Source: DL 98/2007 [corpo] art. 11 n.º 3 (vigor 2025-03-27). Professional replaced within 60 days. -/
def substitutedInTime (fact replacement : Date) : Bool := decide (replacement ≤ fact.addDays 60)

/-- Source: DL 98/2007 [corpo] art. 11 n.º 4 (vigor 2025-03-27). Transfer communicated and title returned within
15 days. -/
def transferHandledInTime (transfer communicated returned : Date) : Bool :=
  decide (communicated ≤ transfer.addDays 15) && decide (returned ≤ transfer.addDays 15)

/-! ## Arts. 13-15 — coimas -/

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 98/2007 [corpo] art. 13 n.º 1 (vigor 2015-03-01), art. 14 n.º 1 (vigor 1900-01-01), art. 15 n.º 1
(vigor 2015-03-01). Coima frame (min, max) in cents for intentional conduct. -/
def frame : Severity → Bool → Cents × Cents
  | .leve, false => (50000, 200000)
  | .leve, true => (250000, 2000000)
  | .grave, false => (100000, 300000)
  | .grave, true => (1000000, 3000000)
  | .muitoGrave, false => (150000, 350000)
  | .muitoGrave, true => (1500000, 4000000)

/-- Source: DL 98/2007 [corpo] art. 13 n.º 2 (vigor 2015-03-01), art. 14 n.º 2 (vigor 1900-01-01), art. 15 n.º 2
(vigor 2015-03-01). Negligence halves both bounds. -/
def frameFor (s : Severity) (legalPerson negligent : Bool) : Cents × Cents :=
  let f := frame s legalPerson
  if negligent then (f.1 / 2, f.2 / 2) else f

theorem frames_monotone (lp : Bool) :
    (frame .leve lp).1 ≤ (frame .grave lp).1 ∧ (frame .grave lp).1 ≤ (frame .muitoGrave lp).1 ∧
    (frame .leve lp).2 ≤ (frame .grave lp).2 ∧ (frame .grave lp).2 ≤ (frame .muitoGrave lp).2 := by
  cases lp <;> decide

theorem frames_wellformed (s : Severity) (lp ng : Bool) : (frameFor s lp ng).1 ≤ (frameFor s lp ng).2 := by
  cases s <;> cases lp <;> cases ng <;> decide

/-- Source: DL 98/2007 [corpo] art. 15 n.º 1 d) (vigor 2015-03-01). Muito grave: exceeding the advertising limits
of 2 f) (50 %), 4 n.º 1 e) (25 %) or 5 n.º 2-5 (20 %), read literally (no "caso tenha concorrido" qualifier);
`specialised` selects the 5 n.º 2-5 limit. -/
def adsOffence (specialised : Bool) (adsPermille : Nat) : Bool :=
  decide (adsPermille > 500) || decide (adsPermille > 250) || (specialised && decide (adsPermille > 200))

/-- Source: DL 98/2007 [corpo] art. 15 n.º 1 e) (vigor 2015-03-01). Muito grave: staff below the 4 n.º 1 a)-d)
tier, only if the staff criterion determined the regime. -/
def staffOffence (staffDeterminedRegime staffNowShort : Bool) : Bool := staffDeterminedRegime && staffNowShort

/-- Finding that depends on the reading: if 15 n.º 1 d) applies the 25 % of 4 n.º 1 e) to every
publication, a weekly one with 5 staff (3 journalists) and 30 % advertising qualifies for 80 % by 4
n.º 1 a)/b), is not excluded by 2 f), and yet commits a muito grave offence. No defect if the 25 %
binds only those who qualify by e). -/
theorem ads_limit_penalises_staff_path :
    let p : GeneralPub := ⟨hWeekly, false, 5, 3, true, 300⟩
    qualifies80 true p = true ∧ adsPath p = false ∧
    excluded ⟨false, false, false, false, false, 300, false⟩ = false ∧
    adsOffence false 300 = true ∧ staffOffence true false = false := by decide

/-! ## Art. 16 — accessory sanctions -/

/-- Source: DL 98/2007 [corpo] art. 16 n.º 1-2 (vigor 2015-03-01). Accessory privation may be imposed (by judgment,
an input elsewhere) iff a muito grave offence, or two graves within three years; the term is at most 24 months.
`graveGapMonths` is the time between two grave offences, if there were two. -/
def accessoryAvailable (muitoGrave : Bool) (graveGapMonths : Option Nat) : Bool :=
  muitoGrave || (match graveGapMonths with | some g => decide (g ≤ 36) | none => false)

/-- Source: DL 98/2007 [corpo] art. 16 n.º 1-2 (vigor 2015-03-01). Maximum privation, in months. -/
def accessoryMaxMonths : Nat := 24

/-! ## Art. 17 n.º 3 — destination of coimas -/

/-- Source: DL 98/2007 [corpo] art. 17 n.º 3 (vigor 2015-03-01). (State, CCDR) shares of a coima, exact in units
of 10⁻⁵ cent. -/
def coimaSplit (c : Cents) : Int × Int := (scaled c 60000, scaled c 40000)

theorem coima_split_total (c : Cents) : (coimaSplit c).1 + (coimaSplit c).2 = scaled c 100000 := by
  simp [coimaSplit, scaled]; omega

/-! ## Art. 18-A n.º 3 — ANACOM reports -/

/-- Source: DL 98/2007 [corpo] art. 18-A n.º 3 (vigor 2025-03-27). Reports on year `y` due by 31 January of
`y + 1`. -/
def anacomReportDue (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-! ## Art. 19 — repayment -/

/-- Source: DL 98/2007 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Last day to repay. -/
def repaymentDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: DL 98/2007 [corpo] art. 19 n.º 2-3 (vigor 1900-01-01). Coercive collection allowed and interest at the
legal rate due on day `t` iff not repaid and `t` is after the deadline. -/
def interestRuns (notified t : Date) (repaid : Bool) : Bool :=
  !repaid && decide (repaymentDeadline notified < t)

/-! ## Art. 20 n.º 2 — earmarking -/

/-- Source: DL 98/2007 [corpo] art. 20 n.º 2 (vigor 2025-03-27). Share of the appropriation earmarked for
inspection of media legislation (exact, 10⁻⁵ cent). -/
def inspectionEarmark (appropriation : Cents) : Int := scaled appropriation 10000

end Law.Acts.DL_98_2007.P007
