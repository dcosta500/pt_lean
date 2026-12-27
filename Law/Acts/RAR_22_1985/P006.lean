import Law.Common
import Law.Prazos.Counting

/-!
# Act of Accession of Portugal (RAR 22/85, anexo), Título III (agriculture): transition by stages

## Articles formalized
Secção II: 257 (transitional measures, deadline and its extension).
Secção III: 260 (the two stages), 261 (postponement of the Community market rules), 265 (price discipline, a) and c)),
268 (customs duties: the dismantling calendars), 269 (quantitative restrictions: quotas), 270 n.os 2 and 3 (prior
statistical import document), 276 (consultation committee), 280 and 282 (third countries), 285 (approximation of
prices in the 2nd stage), 286 (what applies from the 2nd stage, fixed elements), 288 (aids), 289 (preferences).
Secção IV: 290 (olive oil), 291 (oilseeds), 292 (vegetable oils: control regime), 295 (preferences for oils),
303 (raw cane sugar), 304 (processed fruit and vegetables, tomato aid).
Triaged (results/triage/RAR_22_1985_006.jsonl): 258, 263, 266.

## Modelling choices and readings
* Dates are `Law.Date`. The stage calendar is a function of one Bool, `reduced`: whether the Council used art. 260 n.º 2
  to shorten the 1st stage to 3 years. The decision is the structure `Stage1Decision`; it counts only if all three
  of its conditions hold (qualified majority, proposal of the Commission, consultation of the Assembly).
* Percentages of a base duty are milli-percent (`Rate`), as printed (88,9 % is `88900`). A schedule is a list of
  (date, percentage of the base) steps; before the first step the base duty (100 %) applies.
* Prices and aids are integers (ECU, any fixed sub-unit). The statute says nothing about rounding; divisions are
  floor divisions of `Int`, and the theorems that need exactness assume divisibility.
* "Aproximação" of prices (art. 285 n.º 3, also 238 and 291 n.º 2): in an `n`-phase approximation the price rises, at
  the i-th approximation, by 1/(n+1-i) of the gap to the common price ruling before it, is then scaled by the change
  of the common price, and at the n-th approximation the common price is applied (`approachPrice`).
* Art. 265 1) a) bb): "pode atingir, sem o exceder, o nível da fracção resultante de uma aproximação dos preços
  efectuada em 10 anos" is read as an extra allowance: the annual increase may be as large as one tenth of the
  initial gap, if that is more than the general limit (the maximum of the two).
* Art. 269: the 10 % / 15 % increases are computed on the total of the previous year's annual quota (not on the
  reduced quota of 1 March to 31 December 1986); `readings_1987_differ` shows that the other reading gives a
  different quota. "Pelo menos 15 %" is rounded up (`minNext`). "2 anos consecutivos" below 90 % of the quota open,
  each year compared with the quota actually open in it.
* Working days (270, 276) use a calendar passed as a parameter `biz : Nat → Bool` (the Community calendar is not in
  the text); the first day is excluded (`Law.Prazos.addC`).
* Art. 303: the seven years run from an `accession` date that this batch does not state; with 1 January 1986 they end
  on 31 December 1992, which is the end of the second reduced period named in the article (`sugar_period_end_1986`).
  The pro rata reduction counts both named days and divides by the length of the calendar year of the period.
  For an accession on 29 February the seven years end on 28 February, the last day of that month
  (Código Civil, art. 279 c)); taking the eve of that day would drop it from the period.
* Art. 304 n.º 3 a): the aid is a Community amount adjusted for the difference of minimum prices; the adjustment
  itself is an input, only the ceiling (never above the Community aid) and the phases are computed.

## Findings
None. Checked and not findings: the stage 1 "5 years" are 4 years 10 months by the printed dates (the dates govern);
the 1/20 annual step of art. 290 n.º 2 first dash closes only half the gap in 10 years
(`first_dash_alone_closes_half`), but the second dash and n.º 3 take over when the Community rules are adapted;
the fixed elements calendar of art. 286 n.º 3 starts in 1991 even if the 2nd stage began in 1989
(`fixed_elements_wait_if_reduced`), but the dates are explicit.

## Left out
Art. 265 1) a) the "quantity" aa/bb details beyond the cap, b) (approach "nos termos a determinar"), d), 2) and 3)
(duties of conduct, no decidable condition); 268 n.º 4 and the residual calendar "a determinar" for annex XXIII (only
the trigger `none` is modelled); 270 n.º 1; 276 duties to communicate to the Council; 285 n.º 4 b) (review);
289 n.º 2 c) and 290 n.º 4, 291 n.º 4 (text cut off in the DRE, after "a partir de 1 de Janeiro de", "em Port",
"na sua composição ac"); 292 n.º 1 a) (volumes "a determinar"); 304 n.º 6 (cut off).
-/

namespace Law.Acts.RAR_22_1985.P006

open Law

/-! ## Stages (art. 260) and what depends on them -/

/-- Council decision to shorten the 1st stage. -/
structure Stage1Decision where
  qualifiedMajority : Bool
  commissionProposal : Bool
  assemblyConsulted : Bool

/-- Source: RAR 22/1985 [anexo] art. 260 n.º 2 (vigor 1900-01-01). The Council decides by qualified majority, on a proposal of the Commission and after consulting the Assembly. -/
def Stage1Decision.valid (d : Stage1Decision) : Bool :=
  d.qualifiedMajority && d.commissionProposal && d.assemblyConsulted

/-- Whether the 1st stage was reduced to 3 years. -/
def reduced (d : Option Stage1Decision) : Bool :=
  match d with
  | some x => x.valid
  | none => false

/-- Source: RAR 22/1985 [anexo] art. 260 n.º 1 (vigor 1900-01-01). The 1st stage begins on 1 March 1986. -/
def stage1Start : Date := ⟨1986, 3, 1⟩

/-- Source: RAR 22/1985 [anexo] art. 260 n.os 1 e 2 (vigor 1900-01-01). The 1st stage ends on 31 December 1990, or on 31 December 1988 if reduced. -/
def stage1End (red : Bool) : Date := if red then ⟨1988, 12, 31⟩ else ⟨1990, 12, 31⟩

/-- Source: RAR 22/1985 [anexo] art. 260 n.os 1 e 2 (vigor 1900-01-01). The 2nd stage begins on 1 January 1991, or on 1 January 1989 if the 1st was reduced. -/
def stage2Start (red : Bool) : Date := if red then ⟨1989, 1, 1⟩ else ⟨1991, 1, 1⟩

/-- Source: RAR 22/1985 [anexo] art. 260 n.os 1 e 2 (vigor 1900-01-01). The 2nd stage ends on 31 December 1995 in both cases. -/
def stage2End : Date := ⟨1995, 12, 31⟩

/-- Source: RAR 22/1985 [anexo] art. 260 n.os 1 e 2 (vigor 1900-01-01). The 2nd stage lasts 5 years, or 7 if the 1st was reduced. -/
def stage2Years (red : Bool) : Nat := if red then 7 else 5

inductive Stage | before | first | second | after
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 260 n.º 1 (vigor 1900-01-01). The stage a date falls in; the passage from the 1st to the 2nd is automatic (no condition). -/
def stageOf (red : Bool) (t : Date) : Stage :=
  if t < stage1Start then .before
  else if t ≤ stage1End red then .first
  else if t ≤ stage2End then .second
  else .after

theorem stage2_follows_stage1 (red : Bool) :
    stage2Start red = Date.addDays (stage1End red) 1 := by
  cases red <;> decide +kernel

theorem stage1_reduced_ends_two_years_earlier :
    (stage1End true).y + 2 = (stage1End false).y ∧ (stage2Start true).y + 2 = (stage2Start false).y := by decide

/-- Every date from the start of the 1st stage to the end of the 2nd is in exactly one stage; the shortening
never changes the end of the 2nd stage. -/
theorem stage_boundaries (red : Bool) :
    stageOf red (stage1End red) = .first ∧ stageOf red (stage2Start red) = .second ∧
    stageOf red stage2End = .second := by
  cases red <;> decide

/-! ## Art. 257: transitional measures -/

/-- Council decision extending the period of art. 257 n.º 1. -/
structure CouncilExtension where
  unanimous : Bool
  commissionProposal : Bool
  assemblyConsulted : Bool
  newEnd : Date

/-- Source: RAR 22/1985 [anexo] art. 257 n.º 2 (vigor 1900-01-01). An extension needs unanimity, a proposal of the Commission and consultation of the Assembly, and must actually prolong the period. -/
def CouncilExtension.valid (e : CouncilExtension) : Bool :=
  e.unanimous && e.commissionProposal && e.assemblyConsulted && decide ((⟨1987, 12, 31⟩ : Date) < e.newEnd)

/-- Source: RAR 22/1985 [anexo] art. 257 n.os 1 e 2 (vigor 1900-01-01). Last day for adopting and applying transitional measures: 31 December 1987, or the end fixed by a valid extension. -/
def measuresLimit (ext : Option CouncilExtension) : Date :=
  match ext with
  | some e => if e.valid then e.newEnd else ⟨1987, 12, 31⟩
  | none => ⟨1987, 12, 31⟩

/-- Source: RAR 22/1985 [anexo] art. 257 n.º 1 (vigor 1900-01-01). A measure is admissible if it is needed and both its adoption and its application fall within the limit. -/
def measureAdmissible (limit adopted appliedUntil : Date) (needed : Bool) : Bool :=
  needed && decide (adopted ≤ limit) && decide (appliedUntil ≤ limit)

/-- Source: RAR 22/1985 [anexo] art. 286 n.º 1 (vigor 1900-01-01). From the 2nd stage the date of art. 257 is replaced by 31 December of the 2nd year of the 2nd stage. -/
def measuresLimitStage2 (red : Bool) : Date := ⟨(stage2Start red).y + 1, 12, 31⟩

/-- Source: RAR 22/1985 [anexo] art. 286 n.º 2 (vigor 1900-01-01). The list of products under the MCT can be completed during the first 2 years of the 2nd stage. -/
def mctListOpen (red : Bool) (t : Date) : Bool :=
  decide (stage2Start red ≤ t) && decide (t ≤ ⟨(stage2Start red).y + 1, 12, 31⟩)

/-- Source: RAR 22/1985 [anexo] art. 286 n.º 2 (vigor 1900-01-01). The MCT applies from the start of the 2nd stage until 31 December 1995. -/
def mctInForce (red : Bool) (t : Date) : Bool :=
  decide (stage2Start red ≤ t) && decide (t ≤ stage2End)

/-- The window to complete the MCT list is exactly the extended period of art. 257 as it applies in the 2nd stage. -/
theorem mct_window_is_art257_window (red : Bool) (t : Date) :
    mctListOpen red t = (decide (stage2Start red ≤ t) && decide (t ≤ measuresLimitStage2 red)) := rfl

theorem measuresLimit_default : measuresLimit none = ⟨1987, 12, 31⟩ := rfl

/-- An extension that is not unanimous is ignored. -/
theorem extension_needs_unanimity (e : CouncilExtension) (h : e.unanimous = false) :
    measuresLimit (some e) = ⟨1987, 12, 31⟩ := by
  simp [measuresLimit, CouncilExtension.valid, h]

/-! ## Art. 261: postponement of the Community market rules -/

/-- Source: RAR 22/1985 [anexo] art. 261 n.os 1 e 2 (vigor 1900-01-01). For the products of art. 259 the Community internal-market rules, and the changes made under art. 396, apply in Portugal only after the 1st stage, unless a specific provision says otherwise. -/
def communityMarketRulesApply (red : Bool) (t : Date) (specificProvision : Bool) : Bool :=
  specificProvision || decide (stage1End red < t)

/-! ## Art. 265: price discipline -/

/-- Source: RAR 22/1985 [anexo] art. 265 n.º 1 a) (vigor 1900-01-01). Largest annual increase of a Portuguese price at or under the common price: the increase of the common price, plus (aa, only if Portuguese price is lower) the incidence of the suppressed aids on producers' income, or (bb, position 22.05) one tenth of the initial gap if larger. -/
def maxAnnualIncrease (ptPrev commonPrev commonNext : Int) (aidIncidence : Option Int) (wineGap : Option Int) : Int :=
  let general := (commonNext - commonPrev) + (if ptPrev < commonPrev then aidIncidence.getD 0 else 0)
  match wineGap with
  | some g => max general (g / 10)
  | none => general

/-- Source: RAR 22/1985 [anexo] art. 265 n.º 1 a) (vigor 1900-01-01). If the Portuguese price is at most the common price, its annual increase is within `maxAnnualIncrease` and the new price does not exceed the new common price. -/
def priceDisciplineA (ptPrev commonPrev ptNext commonNext : Int) (aidIncidence wineGap : Option Int) : Bool :=
  !decide (ptPrev ≤ commonPrev) ||
    (decide (ptNext - ptPrev ≤ maxAnnualIncrease ptPrev commonPrev commonNext aidIncidence wineGap) &&
     decide (ptNext ≤ commonNext))

/-- Source: RAR 22/1985 [anexo] art. 265 n.º 1 c) (vigor 1900-01-01). If the Portuguese price for 1985-1986 exceeds the common price, it may not be raised above its previous level, and the gap to the common price may not widen. -/
def priceDisciplineC (ptPrev commonPrev ptNext commonNext : Int) : Bool :=
  !decide (commonPrev < ptPrev) ||
    (decide (ptNext ≤ ptPrev) && decide (ptNext - commonNext ≤ ptPrev - commonPrev))

/-- Source: RAR 22/1985 [anexo] art. 265 n.º 1 c) (vigor 1900-01-01). The excess to be reabsorbed: how much the 1985-1986 gap to the common price exceeds the 1984-1985 gap (nothing if it does not). -/
def excessToReabsorb (pt8586 common8586 pt8485 common8485 : Int) : Int :=
  max 0 ((pt8586 - common8586) - (pt8485 - common8485))

/-- Source: RAR 22/1985 [anexo] art. 265 n.º 1 c) (vigor 1900-01-01). The excess is fully reabsorbed during the first 7 campaigns after accession: the reductions of the first 7 campaigns add up to at least the excess. -/
def excessReabsorbed (excess : Int) (reductions : List Int) : Bool :=
  decide (excess ≤ (reductions.take 7).foldl (· + ·) 0)

/-- Under rule a), if the common price does not move, the Portuguese price can never rise more than the
gap allows: it stays at or below the common price. -/
theorem priceA_never_above_common (p c p' : Int) (a w : Option Int)
    (h : priceDisciplineA p c p' c a w = true) (hle : p ≤ c) : p' ≤ c := by
  simp only [priceDisciplineA, Bool.or_eq_true, Bool.not_eq_true', decide_eq_false_iff_not,
    Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with h | ⟨_, h2⟩
  · exact absurd hle h
  · exact h2

/-- Rules a) and c) do not overlap on the starting point: a price cannot be both at or below and above the common one. -/
theorem priceA_and_C_exclusive (p c p' c' : Int)
    (h1 : p ≤ c) : priceDisciplineC p c p' c' = true := by
  simp [priceDisciplineC]
  omega

/-! ## Art. 268: customs duty calendars -/

/-- A schedule: from each date the duty is the given percentage (milli-percent) of the base duty. -/
abbrev Schedule := List (Date × Rate)

/-- Percentage of the base duty on date `t`; before the first step, 100 %. -/
def pctOn (s : Schedule) (t : Date) : Rate :=
  s.foldl (fun acc x => if x.1 ≤ t then x.2 else acc) 100000

/-- Dates strictly increasing and percentages not increasing. -/
def wellFormed (s : Schedule) : Bool :=
  (s.zip s.tail).all fun (a, b) => decide (a.1.key < b.1.key) && decide (b.2 ≤ a.2)

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). Community duty on Portuguese products: 88,9 % on 1.3.1986, then minus 11,1 points a year, 11,2 % in 1993, nothing from 1.1.1994. -/
def communityGeneral : Schedule :=
  [(⟨1986,3,1⟩, 88900), (⟨1987,1,1⟩, 77800), (⟨1988,1,1⟩, 66700), (⟨1989,1,1⟩, 55600), (⟨1990,1,1⟩, 44500),
   (⟨1991,1,1⟩, 33400), (⟨1992,1,1⟩, 22300), (⟨1993,1,1⟩, 11200), (⟨1994,1,1⟩, 0)]

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). Community duty on quality liqueur wines of position 22.05: 66,7 %, 33,4 %, nothing from 1.1.1988. -/
def communityLiqueur : Schedule :=
  [(⟨1986,3,1⟩, 66700), (⟨1987,1,1⟩, 33400), (⟨1988,1,1⟩, 0)]

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). Community duty on vinhos verdes and Dão wines: four equal fractions of 25 % on 1.3.1986, 1.1.1987, 1.1.1988 and 1.1.1989. -/
def communityVerdeDao : Schedule :=
  [(⟨1986,3,1⟩, 75000), (⟨1987,1,1⟩, 50000), (⟨1988,1,1⟩, 25000), (⟨1989,1,1⟩, 0)]

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). Community duty on the other wines equivalent to v.q.p.r.d. of position 22.05: 83,3 %, 66,6 %, 49,9 %, 33,2 %, 16,5 %, nothing from 1.1.1991. -/
def communityOtherVqprd : Schedule :=
  [(⟨1986,3,1⟩, 83300), (⟨1987,1,1⟩, 66600), (⟨1988,1,1⟩, 49900), (⟨1989,1,1⟩, 33200), (⟨1990,1,1⟩, 16500),
   (⟨1991,1,1⟩, 0)]

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 b) (vigor 1900-01-01). Portuguese duty on Community products: 90,9 % on 1.3.1986, then minus 9,1 points a year, 9 % in 1995, nothing from 1.1.1996. -/
def portugalOnCommunity : Schedule :=
  [(⟨1986,3,1⟩, 90900), (⟨1987,1,1⟩, 81800), (⟨1988,1,1⟩, 72700), (⟨1989,1,1⟩, 63600), (⟨1990,1,1⟩, 54500),
   (⟨1991,1,1⟩, 45400), (⟨1992,1,1⟩, 36300), (⟨1993,1,1⟩, 27200), (⟨1994,1,1⟩, 18100), (⟨1995,1,1⟩, 9000),
   (⟨1996,1,1⟩, 0)]

inductive CommunityProduct | general | liqueurWine | verdeOrDao | otherVqprd
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). The calendar of the Community's duty by kind of product. -/
def communitySchedule : CommunityProduct → Schedule
  | .general => communityGeneral
  | .liqueurWine => communityLiqueur
  | .verdeOrDao => communityVerdeDao
  | .otherVqprd => communityOtherVqprd

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 a) (vigor 1900-01-01). Percentage of the base duty charged by the Community on a Portuguese product on `t`. -/
def communityDutyPct (p : CommunityProduct) (t : Date) : Rate := pctOn (communitySchedule p) t

/-- Source: RAR 22/1985 [anexo] art. 268 n.os 1 e 2 b) (vigor 1900-01-01). Percentage of the base duty charged by Portugal on a Community product: the n.º 2 b) calendar for products whose import into the Community is dutiable; otherwise (n.º 1) nothing from 1 March 1986. If the annex XXIII residual regime holds at the start of the 2nd stage, from then on the calendar is "a determinar" (`none`). -/
def portugalDutyPct (red : Bool) (inScopeN2 residualAnnexXXIII : Bool) (t : Date) : Option Rate :=
  if inScopeN2 then
    if residualAnnexXXIII && decide (stage2Start red ≤ t) then none else some (pctOn portugalOnCommunity t)
  else if t < stage1Start then some 100000 else some 0

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 3 (vigor 1900-01-01). Base duty for n.º 2 b): the duty of art. 189, but not above the Common Customs Tariff duty, except for annex XXIII products. -/
def baseDutyPT (art189 cct : Int) (annexXXIII : Bool) : Int :=
  if annexXXIII then art189 else min art189 cct

/-- Source: RAR 22/1985 [anexo] art. 268 n.º 2 (vigor 1900-01-01). The duty charged: the base duty times the percentage (milli-percent). -/
def dutyCharged (base : Int) (pct : Rate) : Int := base * pct / 100000

theorem schedules_wellFormed :
    wellFormed communityGeneral = true ∧ wellFormed communityLiqueur = true ∧
    wellFormed communityVerdeDao = true ∧ wellFormed communityOtherVqprd = true ∧
    wellFormed portugalOnCommunity = true := by decide

/-- Each Community calendar goes down to nothing, and the quality liqueur, verdes/Dão and other v.q.p.r.d. wines
reach nothing strictly before the general calendar does (1994). -/
theorem wine_calendars_end_before_general :
    (∀ p ∈ [CommunityProduct.general, .liqueurWine, .verdeOrDao, .otherVqprd], communityDutyPct p ⟨1994, 1, 1⟩ = 0) ∧
    communityDutyPct .liqueurWine ⟨1988, 1, 1⟩ = 0 ∧ communityDutyPct .verdeOrDao ⟨1989, 1, 1⟩ = 0 ∧
    communityDutyPct .otherVqprd ⟨1991, 1, 1⟩ = 0 ∧
    0 < communityDutyPct .general ⟨1993, 12, 31⟩ := by decide

/-- On every date where any calendar changes, the wine calendars charge no more than the general one. -/
theorem wine_never_above_general :
    ∀ p ∈ [CommunityProduct.general, .liqueurWine, .verdeOrDao, .otherVqprd],
      ∀ s ∈ communitySchedule p, communityDutyPct p s.1 ≤ communityDutyPct .general s.1 := by
  decide

/-- Portugal's duty on Community products is positive up to the last day of the 2nd stage and nil from the next
day: the dismantling is completed only after the 2nd stage. -/
theorem portugal_dismantled_the_day_after_stage2 :
    pctOn portugalOnCommunity stage2End = 9000 ∧
    pctOn portugalOnCommunity (Date.addDays stage2End 1) = 0 := by decide

/-- The Community's (general) duty is nil before the end of the 2nd stage, and even in the shortened-stage case
only after the 1st stage has ended. -/
theorem community_general_nil_during_stage2 (red : Bool) :
    communityDutyPct .general (stage2Start red) < communityDutyPct .general (stage1End red) ∨ red = true := by
  cases red <;> decide

/-- The base duty never exceeds the CCT duty unless annex XXIII. -/
theorem baseDutyPT_le_cct (a c : Int) : baseDutyPT a c false ≤ c := by
  simp [baseDutyPT]; omega

/-! ## Art. 269: quotas on imports from the Community -/

inductive QuotaUnit | volume | value
  deriving DecidableEq, Repr

private def sumNat (l : List Nat) : Nat := l.foldl (· + ·) 0

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 b) (vigor 1900-01-01). Initial 1986 quota: the larger of 3 % of the average Portuguese production and the average Portuguese imports, over the last 3 years before accession with statistics. -/
def initialQuota (production imports : List Nat) : Nat :=
  max (3 * sumNat production / (100 * production.length)) (sumNat imports / imports.length)

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 e) (vigor 1900-01-01). Quota for 1 March to 31 December 1986: the initial quota less one sixth. -/
def quota1986 (q0 : Nat) : Nat := q0 - q0 / 6

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 c) (vigor 1900-01-01). Smallest quota of the next year: the quota plus at least 15 % (quotas in value) or 10 % (in volume), rounded up. -/
def minNext (u : QuotaUnit) (q : Nat) : Nat :=
  q + (q * (match u with | .value => 15 | .volume => 10) + 99) / 100

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 c) (vigor 1900-01-01). Smallest annual quota `k` years after 1986; each increase is added and the next one computed on the total. -/
def minQuota (u : QuotaUnit) (q0 : Nat) : Nat → Nat
  | 0 => q0
  | k + 1 => minNext u (minQuota u q0 k)

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 c) (vigor 1900-01-01). A series of annual quotas (indexed by years after 1986) respects the minimum growth. -/
def quotasRespectGrowth (u : QuotaUnit) (q0 : Nat) (quota : Nat → Nat) (years : Nat) : Bool :=
  (List.range years).all fun k => decide (minQuota u q0 (k + 1) ≤ quota (k + 1)) && decide (quota 0 = q0)

/-- Source: RAR 22/1985 [anexo] art. 269 n.º 2 d) (vigor 1900-01-01). The restrictions are abolished once imports in two consecutive years (`y-1` and `y`, years after 1986) are each under 90 % of the quota open in that year. -/
def restrictionsAbolished (quota imports : Nat → Nat) (y : Nat) : Bool :=
  decide (1 ≤ y) && decide (imports (y - 1) * 100 < 90 * quota (y - 1)) && decide (imports y * 100 < 90 * quota y)

/-- Source: RAR 22/1985 [anexo] art. 269 n.os 1 e 2 a) (vigor 1900-01-01). Quantitative restrictions on imports from the Community: none from 1 March 1986 (n.º 1), except for annex XXIII products, which may be kept until the end of the 1st stage (n.º 2 a)) and until abolished under d). -/
def mayRestrict (red : Bool) (annexXXIII abolished : Bool) (t : Date) : Bool :=
  annexXXIII && !abolished && decide (t ≤ stage1End red) && decide (stage1Start ≤ t)

theorem minNext_mono (u : QuotaUnit) {a b : Nat} (h : a ≤ b) : minNext u a ≤ minNext u b := by
  cases u <;> simp only [minNext] <;> omega

theorem minQuota_mono_k (u : QuotaUnit) (q0 k : Nat) : minQuota u q0 k ≤ minQuota u q0 (k + 1) := by
  cases u <;> simp only [minQuota, minNext] <;> omega

/-- Quotas in value must grow at least as fast as quotas in volume, year after year. -/
theorem value_quota_ge_volume_quota (q0 k : Nat) : minQuota .volume q0 k ≤ minQuota .value q0 k := by
  induction k with
  | zero => simp [minQuota]
  | succ k ih =>
    simp only [minQuota]
    have h1 : minNext .volume (minQuota .volume q0 k) ≤ minNext .volume (minQuota .value q0 k) :=
      minNext_mono _ ih
    have h2 : minNext .volume (minQuota .value q0 k) ≤ minNext .value (minQuota .value q0 k) := by
      simp only [minNext]; omega
    omega

/-- The initial quota is at least each of the two criteria. -/
theorem initialQuota_ge (p i : List Nat) :
    3 * sumNat p / (100 * p.length) ≤ initialQuota p i ∧ sumNat i / i.length ≤ initialQuota p i := by
  simp only [initialQuota]; omega

/-- The two readings of the base of the first increase differ: if the 1987 minimum is computed on the full
annual 1986 quota (600) the value quota is at least 690, if on the 10-month quota (500) only 575. -/
theorem readings_1987_differ :
    minNext .value 600 = 690 ∧ minNext .value (quota1986 600) = 575 := by decide

/-- A 1986 quota in volume is never less than 5/6 of the initial one. -/
theorem quota1986_ge (q : Nat) : 5 * q ≤ 6 * quota1986 q := by
  simp only [quota1986]; omega

/-! ## Art. 270: prior statistical import document; art. 276: committee -/

/-- Source: RAR 22/1985 [anexo] art. 270 n.º 2 (vigor 1900-01-01). Last day (day number) on which the document must be issued: 4 working days after the application is lodged. -/
def documentDeadline (biz : Nat → Bool) (lodged : Date) : Nat :=
  Law.Prazos.addC biz lodged.toDays 4

/-- Source: RAR 22/1985 [anexo] art. 270 n.º 2 (vigor 1900-01-01). Import is free if the document was not issued within the period (never issued, or issued after it) and the period has run out; the system may exist only until 31 December 1988 and only for products not under quantitative restrictions. -/
def importFree (biz : Nat → Bool) (lodged : Date) (issuedOn : Option Date) (today : Date) : Bool :=
  let ddl := documentDeadline biz lodged
  let inTime := match issuedOn with
    | some i => decide (i.toDays ≤ ddl)
    | none => false
  !inTime && decide (ddl < today.toDays)

/-- Source: RAR 22/1985 [anexo] art. 270 n.º 2 (vigor 1900-01-01). The statistical system is allowed only until 31 December 1988, for products with no restriction under arts. 269 and 280. -/
def statisticalSystemAllowed (restrictedUnder269or280 : Bool) (t : Date) : Bool :=
  !restrictedUnder269or280 && decide (t ≤ ⟨1988, 12, 31⟩)

/-- Source: RAR 22/1985 [anexo] art. 270 n.º 3 (vigor 1900-01-01). The rules of the systems must be communicated to the Commission at the latest 3 months before the date of accession. -/
def communicatedInTime (accession communicated : Date) : Bool :=
  decide (communicated ≤ Law.Prazos.mesesAntes accession 3)

/-- Source: RAR 22/1985 [anexo] art. 276 n.º 3 (vigor 1900-01-01). The committee's opinion is adopted with at least 54 votes. -/
def committeeOpinionAdopted (votesFor : Nat) : Bool := decide (54 ≤ votesFor)

/-- Source: RAR 22/1985 [anexo] art. 276 n.º 4 (vigor 1900-01-01). A fixing contrary to a negative opinion may be applied only after 10 working days from the opinion; one that conforms, or follows a favourable opinion, needs no wait. -/
def mayApplyFixing (biz : Nat → Bool) (opinion : Date) (negative conforms : Bool) (today : Date) : Bool :=
  !negative || conforms || decide (Law.Prazos.addC biz opinion.toDays 10 < today.toDays)

example : communicatedInTime ⟨1986, 3, 1⟩ ⟨1985, 12, 1⟩ = true ∧
    communicatedInTime ⟨1986, 3, 1⟩ ⟨1985, 12, 2⟩ = false := by decide

/-- The wait of art. 276 never lets a contrary fixing take effect on the day of the opinion or before. -/
theorem contrary_fixing_waits (biz : Nat → Bool) (o t : Date) (h : t.toDays ≤ o.toDays) :
    mayApplyFixing biz o true false t = false := by
  simp only [mayApplyFixing, Bool.not_true, Bool.false_or, Bool.or_false, decide_eq_false_iff_not, Nat.not_lt]
  have := Law.Prazos.addC_ge biz o.toDays 10
  omega

/-! ## Arts. 280 and 282: third countries -/

/-- Source: RAR 22/1985 [anexo] art. 280 (vigor 1900-01-01). Until 31 December 1995 Portugal may keep quantitative restrictions on imports from third countries for the products of the annex named in the article (the annex number is cut off in the DRE; the input says whether the product is in it). -/
def mayRestrictThirdCountries (inAnnex : Bool) (t : Date) : Bool :=
  inAnnex && decide (t ≤ ⟨1995, 12, 31⟩)

/-- Source: RAR 22/1985 [anexo] art. 282 (vigor 1900-01-01). Portugal may postpone until the start of the 2nd stage the progressive application of the Community's preferences to certain third countries. -/
def mayPostponePreferences (red : Bool) (t : Date) : Bool := decide (t < stage2Start red)

/-- Art. 280 ends with the 2nd stage. -/
theorem restrictions_third_end_with_stage2 : (⟨1995, 12, 31⟩ : Date) = stage2End := rfl

/-! ## Art. 285: approximation of prices in the 2nd stage -/

/-- Source: RAR 22/1985 [anexo] art. 285 n.º 3 (vigor 1900-01-01). The fractions of the gap added at the successive approximations: 1/5, 1/4, 1/3, 1/2 (5 years), 1/7 to 1/2 (7 years). -/
def approachDenoms (n : Nat) : List Nat := (List.range (n - 1)).map fun i => n - i

/-- Source: RAR 22/1985 [anexo] art. 285 n.º 3 (vigor 1900-01-01). One approximation: add 1/d of the gap to the common price applicable before it, then scale by the change of the common price. -/
def priceNext (d : Nat) (p c cNext : Int) : Int := (p + (c - p) / d) * cNext / c

/-- Source: RAR 22/1985 [anexo] art. 285 n.os 1 a), 1 b) e 3 (vigor 1900-01-01). Portuguese price after `k` approximations, starting from `p0` below the common price (`common j` is the common price of campaign `j`); at the n-th approximation the common price is applied. -/
def approachPrice (n : Nat) (p0 : Int) (common : Nat → Int) : Nat → Int
  | 0 => p0
  | k + 1 => if n ≤ k + 1 then common (k + 1)
             else priceNext (n - k) (approachPrice n p0 common k) (common k) (common (k + 1))

/-- Source: RAR 22/1985 [anexo] art. 285 n.º 4 a) (vigor 1900-01-01). If the Portuguese price is above the common price it is kept at the starting level, adapted as needed so that the gap to the common price does not widen. -/
def aboveCommonOk (p0 pPrev cPrev pNext cNext : Int) : Bool :=
  decide (pNext ≤ p0) && decide (pNext - cNext ≤ pPrev - cPrev)

/-- Source: RAR 22/1985 [anexo] art. 285 n.º 5 (vigor 1900-01-01). At the start of the 2nd stage the common price may be applied at once if the gap does not exceed 3 % of the common price. -/
def mayJumpToCommon (p c : Int) : Bool := decide ((c - p).natAbs * 100 ≤ 3 * c.natAbs)

/-- Source: RAR 22/1985 [anexo] art. 285 n.º 6 (vigor 1900-01-01). A deviation for one campaign may not exceed 10 % of the price change to be made, and is not allowed at the last approximation. -/
def deviationOk (lastApproximation : Bool) (deviation change : Int) : Bool :=
  !lastApproximation && decide (deviation.natAbs * 100 ≤ 10 * change.natAbs)

/-- Remaining gap after applying the successive fractions, the common price staying constant. -/
def remGap (ds : List Nat) (g : Int) : Int := ds.foldl (fun (g : Int) (d : Nat) => g - g / (d : Int)) g

/-- With a constant common price, after the four majorations of a 5-year approximation a fifth of the initial gap
is left (when the gap is a multiple of 60); the fifth approximation closes it. -/
theorem five_year_leaves_a_fifth (m : Int) : remGap (approachDenoms 5) (60 * m) = 12 * m := by
  simp only [remGap, approachDenoms, List.range, List.range.loop, List.map, List.foldl]
  omega

/-- The same for the 7-year approximation (gap a multiple of 420): a seventh is left. -/
theorem seven_year_leaves_a_seventh (m : Int) : remGap (approachDenoms 7) (420 * m) = 60 * m := by
  simp only [remGap, approachDenoms, List.range, List.range.loop, List.map, List.foldl]
  omega

/-- The common price is applied in 1995 in both cases: the n-th approximation falls in 1995. -/
theorem common_price_in_1995 (red : Bool) :
    (stage2Start red).y + (stage2Years red) - 1 = 1995 := by
  cases red <;> decide

/-- The extra approximations (5 or 7) cover the whole 2nd stage: the 2nd stage ends the year the common price is applied. -/
theorem approach_ends_with_stage2 (red : Bool) : (stage2Start red).y + stage2Years red - 1 = stage2End.y := by
  cases red <;> decide

/-- The last approximation is the common price, whatever happened before. -/
theorem approach_final (n : Nat) (p0 : Int) (common : Nat → Int) (k : Nat) (h : n ≤ k + 1) :
    approachPrice n p0 common (k + 1) = common (k + 1) := by
  simp [approachPrice, h]

/-! ## Art. 286: from the 2nd stage -/

/-- Source: RAR 22/1985 [anexo] art. 286 n.º 3 (vigor 1900-01-01). The fixed elements protecting the processing industry fall to 83,3 %, 66,6 %, 49,9 %, 33,2 % and 16,5 % of the base on 1 January 1991 to 1995, and are abolished on 1 January 1996. -/
def fixedElements : Schedule :=
  [(⟨1991,1,1⟩, 83300), (⟨1992,1,1⟩, 66600), (⟨1993,1,1⟩, 49900), (⟨1994,1,1⟩, 33200), (⟨1995,1,1⟩, 16500),
   (⟨1996,1,1⟩, 0)]

theorem fixedElements_wellFormed : wellFormed fixedElements = true := by decide

/-- The fixed elements are untouched for the first two years of the 2nd stage if the 1st stage was shortened (the
calendar dates are explicit); they are abolished after the end of the 2nd stage. -/
theorem fixed_elements_wait_if_reduced :
    pctOn fixedElements (stage2Start true) = 100000 ∧ pctOn fixedElements stage2End = 16500 ∧
    pctOn fixedElements (Date.addDays stage2End 1) = 0 := by decide

/-! ## Art. 288: aids -/

/-- Source: RAR 22/1985 [anexo] art. 288 b) a d) (vigor 1900-01-01). Portuguese aid in campaign `j` of the 2nd stage (j = 1 is the first), from the level `a0` at the end of the 1st stage (a)): in the first campaign either 1/n of the next Community aid (`introduce`, aa) or an approach of 1/n of the gap (bb), then 1/(n-1) ... 1/2 of the gap, and in the n-th campaign (1995) the full Community aid (d). -/
def aidAt (n : Nat) (introduce : Bool) (a0 : Int) (comm : Nat → Int) : Nat → Int
  | 0 => a0
  | j + 1 => if n ≤ j + 1 then comm (j + 1)
             else if j = 0 then (if introduce then comm 1 / n else a0 + (comm 1 - a0) / n)
             else aidAt n introduce a0 comm j + (comm (j + 1) - aidAt n introduce a0 comm j) / (n - j)

/-- Source: RAR 22/1985 [anexo] art. 288 a) (vigor 1900-01-01). The aid at the start of the 2nd stage equals that at the end of the 1st stage; if there was none, none. -/
def aidAtStage2Start (aidEndStage1 : Option Int) : Int := aidEndStage1.getD 0

/-- With a constant Community aid, a gap multiple of 60 and approach (bb) by a fifth, the Portuguese aid in the
4th campaign leaves a fifth of the initial gap, which the 5th (1995) closes. -/
theorem aid_five_years_leaves_a_fifth (c m : Int) :
    c - aidAt 5 false (c - 60 * m) (fun _ => c) 4 = 12 * m := by
  simp [aidAt]
  omega

/-- The last campaign pays the full Community aid. -/
theorem aid_final (n : Nat) (b : Bool) (a0 : Int) (comm : Nat → Int) (j : Nat) (h : n ≤ j + 1) :
    aidAt n b a0 comm (j + 1) = comm (j + 1) := by
  simp [aidAt, h]

/-! ## Art. 289: preferences -/

/-- Source: RAR 22/1985 [anexo] art. 289 n.º 2 a) (vigor 1900-01-01). 2nd stage of 5 years: the gap between the duty applied at the end of the 1st stage and the preferential duty falls to 83,3 %, 66,6 %, 49,9 %, 33,2 % and 16,5 % of the initial gap, on 1 January 1991 to 1995. -/
def preferenceGap5 : Schedule :=
  [(⟨1991,1,1⟩, 83300), (⟨1992,1,1⟩, 66600), (⟨1993,1,1⟩, 49900), (⟨1994,1,1⟩, 33200), (⟨1995,1,1⟩, 16500)]

/-- Source: RAR 22/1985 [anexo] art. 289 n.º 2 b) (vigor 1900-01-01). 2nd stage of 7 years: the gap falls to 87,5 %, 75 %, 62,5 %, 50 %, 37,5 %, 25 % and 12,5 % of the initial gap, on 1 January 1989 to 1995. -/
def preferenceGap7 : Schedule :=
  [(⟨1989,1,1⟩, 87500), (⟨1990,1,1⟩, 75000), (⟨1991,1,1⟩, 62500), (⟨1992,1,1⟩, 50000), (⟨1993,1,1⟩, 37500),
   (⟨1994,1,1⟩, 25000), (⟨1995,1,1⟩, 12500)]

/-- Source: RAR 22/1985 [anexo] art. 289 n.os 1 e 2 (vigor 1900-01-01). Percentage of the initial gap still applied on `t`; 100 % before the 2nd stage. After 31 December 1995 the text printed in the DRE stops ("a partir de 1 de Janeiro de"), so the result is `none`. -/
def preferenceGapPct (red : Bool) (t : Date) : Option Rate :=
  if stage2End < t then none
  else some (pctOn (if red then preferenceGap7 else preferenceGap5) t)

/-- Source: RAR 22/1985 [anexo] art. 289 n.º 2 (vigor 1900-01-01). The duty Portugal applies: the preferential duty plus the remaining percentage of the gap to the duty applied at the end of the 1st stage. -/
def preferenceDuty (applied1stEnd preferential : Int) (pct : Rate) : Int :=
  preferential + (applied1stEnd - preferential) * pct / 100000

/-- Each calendar starts on the first day of the 2nd stage it is meant for and has one step a year to 1995. -/
theorem preference_calendars_match_stages :
    (preferenceGap5.head?.map (·.1) = some (stage2Start false)) ∧
    (preferenceGap7.head?.map (·.1) = some (stage2Start true)) ∧
    preferenceGap5.length = (stage2Years false) ∧ preferenceGap7.length = (stage2Years true) ∧
    wellFormed preferenceGap5 = true ∧ wellFormed preferenceGap7 = true := by decide

/-! ## Art. 290: olive oil -/

/-- Source: RAR 22/1985 [anexo] art. 290 n.º 2 (vigor 1900-01-01). Annual change of the Portuguese olive-oil price: before the Community rules are adapted, plus a twentieth of the initial gap; after (declared by the Council, n.º 3), plus the gap divided by the number of campaigns left in the transitional period, then scaled by the change in the common price. -/
def olivePriceNext (adaptationsInForce : Bool) (p0 c0 p c cNext : Int) (campaignsLeft : Nat) : Int :=
  if adaptationsInForce then (p + (c - p) / campaignsLeft) * cNext / c
  else p + (c0 - p0) / 20

/-- The 1/20 step on its own would close only half of the initial gap in the ten years of the transitional period. -/
theorem first_dash_alone_closes_half (g : Int) (h : 20 ∣ g) : 10 * (g / 20) = g / 2 := by
  omega

/-- With the last campaign left, the second dash closes the whole gap (before scaling). -/
theorem last_campaign_closes_gap (p c : Int) : p + (c - p) / 1 = c := by omega

/-! ## Art. 291: oilseeds -/

/-- Source: RAR 22/1985 [anexo] art. 291 n.os 1 e 2 (vigor 1900-01-01). Price for rape, turnip rape, soya and flax in Portugal: the price fixed from the gap between competing products, never above the common price; then approached in 10 phases. -/
def oilseedPriceAt (fixedStart common0 : Int) (commonPrice : Nat → Int) (k : Nat) : Int :=
  approachPrice 10 (min fixedStart common0) commonPrice k

/-- Source: RAR 22/1985 [anexo] art. 291 n.º 4 (vigor 1900-01-01). Until 31 December 1990 measures must take into account the price difference of vegetable oils for human consumption (other than olive oil) in trade of processed products. -/
def oilMeasuresRequired (basedOnVegOilForFood basedOnOliveOil : Bool) (t : Date) : Bool :=
  basedOnVegOilForFood && !basedOnOliveOil && decide (t ≤ ⟨1990, 12, 31⟩)

/-- The starting price is never above the common price. -/
theorem oilseed_start_le_common (f c : Int) : min f c ≤ c := by omega

/-! ## Art. 292: control of vegetable oils -/

/-- Source: RAR 22/1985 [anexo] art. 292 n.º 1 (vigor 1900-01-01). The control regime for vegetable oils (other than olive oil) applies from 1 March 1986 until 31 December 1990. -/
def controlRegimeActive (t : Date) : Bool :=
  decide (stage1Start ≤ t) && decide (t ≤ ⟨1990, 12, 31⟩)

/-- Source: RAR 22/1985 [anexo] art. 292 n.º 1 b) (vigor 1900-01-01). Consumer prices of those oils are, in principle, kept at the ECU level reached in 1984-1985. -/
def consumerPriceHeld (price8485 priceNow : Int) : Bool := decide (priceNow ≤ price8485)

/-- Source: RAR 22/1985 [anexo] art. 292 n.º 2 (vigor 1900-01-01). The control regime may be altered only in exceptional circumstances, to the extent needed to avoid imbalances, by the art. 38 procedure of Regulation 136/66. -/
def controlRegimeMayChange (exceptional neededToAvoidImbalance procedureOfReg136_66 : Bool) : Bool :=
  exceptional && neededToAvoidImbalance && procedureOfReg136_66

/-! ## Art. 295: preferences for oils -/

/-- Source: RAR 22/1985 [anexo] art. 295 n.º 1 (vigor 1900-01-01). Preferential regimes for olive oil, oilseeds and derivatives are postponed until the control regime of art. 292 ends. -/
def oilPreferencesPostponed (t : Date) : Bool := controlRegimeActive t

/-- Source: RAR 22/1985 [anexo] art. 295 n.º 2 (vigor 1900-01-01). From 1 January 1991 the gap to the preferential duty falls to 83,3 %, 66,6 %, 49,9 %, 33,2 % and 16,5 % of the gap at 31 December 1990 (1991 to 1995); the preferential rates apply in full from 1 January 1996. -/
def oilPreferenceGap : Schedule :=
  [(⟨1991,1,1⟩, 83300), (⟨1992,1,1⟩, 66600), (⟨1993,1,1⟩, 49900), (⟨1994,1,1⟩, 33200), (⟨1995,1,1⟩, 16500),
   (⟨1996,1,1⟩, 0)]

/-- The calendar of art. 295 is that of art. 289 for a 5-year 2nd stage, plus the final step of 1996. -/
theorem oil_calendar_is_5_year_calendar : oilPreferenceGap = preferenceGap5 ++ [(⟨1996, 1, 1⟩, 0)] := rfl

/-- The calendar starts the day after the control regime ends. -/
theorem oil_calendar_starts_after_control :
    controlRegimeActive ⟨1990, 12, 31⟩ = true ∧ controlRegimeActive ⟨1991, 1, 1⟩ = false ∧
    oilPreferenceGap.head?.map (·.1) = some ⟨1991, 1, 1⟩ := by decide

/-- Art. 295 fixes its dates whatever the length of the 1st stage: it starts in 1991, which is the start of a 5-year
2nd stage and two years after the start of a 7-year one. -/
theorem oil_calendar_start_vs_stage2 :
    oilPreferenceGap.head?.map (·.1) = some (stage2Start false) ∧
    (stage2Start true).y + 2 = (stage2Start false).y := by decide

/-! ## Art. 303: raw cane sugar -/

inductive SugarOrigin | costaDoMarfim | malawi | zimbabwe | suazilandia
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). Maximum annual quantity at the reduced levy: 75 000 t of white sugar equivalent. -/
def sugarMaxAnnualTonnes : Nat := 75000

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). Last day of the 7 years after accession. -/
def sugarPeriodEnd (accession : Date) : Date :=
  Date.ofDays (Date.toDays ⟨accession.y + 7, accession.m, accession.d⟩ - 1)

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). Whether `t` is in the 7 years after accession. -/
def inSugarPeriod (accession t : Date) : Bool := decide (accession ≤ t) && decide (t ≤ sugarPeriodEnd accession)

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). Levy on raw cane sugar from the four named countries: the levy on raw sugar under the common market organisation minus the difference between the threshold price and the intervention price of raw sugar. -/
def reducedLevy (rawSugarLevy thresholdPrice interventionPrice : Int) : Int :=
  rawSugarLevy - (thresholdPrice - interventionPrice)

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). Maximum quantity for a period shorter than a year (1 March to 1 July 1986, 1 July to 31 December 1992): 75 000 t pro rata of its length, both named days counted. -/
def sugarMaxForPeriod (first lastDay : Date) : Nat :=
  sugarMaxAnnualTonnes * (lastDay.toDays + 1 - first.toDays) / (if Date.isLeap first.y then 366 else 365)

/-- Source: RAR 22/1985 [anexo] art. 303 (vigor 1900-01-01). The reduced levy applies to an import from a listed country within the period if the quantity already imported this year plus this one stays within the maximum (the origin is one of the four by construction of `SugarOrigin`). -/
def reducedLevyApplies (accession t : Date) (_o : SugarOrigin) (alreadyTonnes thisTonnes maxForPeriod : Nat) : Bool :=
  inSugarPeriod accession t && decide (alreadyTonnes + thisTonnes ≤ maxForPeriod)

/-- Source: RAR 22/1985 [anexo] art. 303 a) e b) (vigor 1900-01-01). Portugal may be authorised, under art. 41 of Reg. 1785/81, to import the missing quantities at the reduced levy during the period if the forecast balance shows insufficient raw sugar for the refineries, or exceptional and unforeseeable circumstances justify it. -/
def extraQuantityMayBeAuthorised (accession t : Date) (balanceInsufficient exceptionalCircumstances : Bool) : Bool :=
  inSugarPeriod accession t && (balanceInsufficient || exceptionalCircumstances)

theorem sugar_period_end_1986 : sugarPeriodEnd ⟨1986, 1, 1⟩ = ⟨1992, 12, 31⟩ := by decide

/-- A hypothetical accession on 29 February 1988: 1995 has no such day. -/
example : sugarPeriodEnd ⟨1988, 2, 29⟩ = ⟨1995, 2, 28⟩ := by decide

/-- The pro rata quantity of the 1992 period (184 days of 366) and of 1986 (123 days of 365). -/
theorem sugar_pro_rata_values :
    sugarMaxForPeriod ⟨1992, 7, 1⟩ ⟨1992, 12, 31⟩ = 37704 ∧ sugarMaxForPeriod ⟨1986, 3, 1⟩ ⟨1986, 7, 1⟩ = 25273 := by
  decide

/-- A partial period never gets more than the annual maximum. -/
theorem sugar_partial_below_annual :
    sugarMaxForPeriod ⟨1992, 7, 1⟩ ⟨1992, 12, 31⟩ < sugarMaxAnnualTonnes ∧
    sugarMaxForPeriod ⟨1986, 3, 1⟩ ⟨1986, 7, 1⟩ < sugarMaxAnnualTonnes := by decide

/-! ## Art. 304: processed fruit and vegetables, tomato aid -/

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 1 (vigor 1900-01-01). Basis of the Portuguese minimum price: the price fixed under the previous national regime, or, if none, the prices paid to producers in a representative period. -/
def minPriceBasis (nationalPrice : Option Int) (representativePeriodPrice : Int) : Int :=
  nationalPrice.getD representativePeriodPrice

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 2 (vigor 1900-01-01). At accession: a minimum price above the common price is replaced by it; one below stays and is then moved campaign by campaign under art. 238 (7 approximations). -/
def minPriceAtAccession (pt common : Int) : Int := if common < pt then common else pt

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 2 (vigor 1900-01-01). Minimum price after `k` campaigns when it started below the common price: the 7-phase approximation of art. 238. -/
def minPriceAfter (p0 : Int) (common : Nat → Int) (k : Nat) : Int := approachPrice 7 p0 common k

inductive TomatoProduct | concentrate | wholePeeled | other
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 3 b) (vigor 1900-01-01). Annual ceiling on the aid per campaign, in tonnes of fresh tomatoes: 685 000 (concentrate), 9 600 (whole peeled), 137 (other). -/
def tomatoCeiling : TomatoProduct → Nat
  | .concentrate => 685000
  | .wholePeeled => 9600
  | .other => 137

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 3 b) (vigor 1900-01-01). Aid is granted only up to the ceiling. -/
def withinCeiling (p : TomatoProduct) (freshTonnes : Nat) : Bool := decide (freshTonnes ≤ tomatoCeiling p)

/-- Source: RAR 22/1985 [anexo] art. 304 n.º 3 a) (vigor 1900-01-01). In no case may the aid applicable in Portugal exceed the Community aid. -/
def aidWithinCommunity (ptAid communityAid : Int) : Bool := decide (ptAid ≤ communityAid)

inductive AidPhase | quotaAndPriceDifference | priceDifference | full
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 304 n.os 3 a), 4 e 5 (vigor 1900-01-01). Regime of campaign `c` (1 = first after accession): tomato products, for 5 campaigns (3 if the 1st stage was shortened), aid adjusted for the price difference with the ceilings; then, and for other products during the first 6, adjusted for the price difference; from the 7th, the full Community aid. -/
def aidPhase (tomato red : Bool) (c : Nat) : AidPhase :=
  if 7 ≤ c then .full
  else if tomato && decide (c ≤ (if red then 3 else 5)) then .quotaAndPriceDifference
  else .priceDifference

/-- The ceilings protect only the first 5 campaigns (3 if shortened); from the 7th the aid is full, so the
ceiling regime never overlaps the full-aid regime. -/
theorem ceilings_end_before_full (red : Bool) :
    (∀ c, aidPhase true red c = .quotaAndPriceDifference → c ≤ 5) ∧
    (∀ c, aidPhase false red c ≠ .quotaAndPriceDifference) ∧
    (∀ c, 7 ≤ c → aidPhase true red c = .full) := by
  refine ⟨?_, ?_, ?_⟩
  · intro c h
    cases red <;> simp only [aidPhase] at h <;> split at h <;> first | contradiction | (split at h <;> simp_all <;> omega)
  · intro c; simp [aidPhase]; split <;> simp
  · intro c hc; simp [aidPhase, hc]

/-- Tomatoes: after the quota phase the aid is the price-difference one until the 6th campaign, then full:
in the shortened case the quota phase is 2 campaigns shorter. -/
theorem tomato_phases :
    aidPhase true false 5 = .quotaAndPriceDifference ∧ aidPhase true false 6 = .priceDifference ∧
    aidPhase true true 3 = .quotaAndPriceDifference ∧ aidPhase true true 4 = .priceDifference ∧
    aidPhase true false 7 = .full ∧ aidPhase false false 6 = .priceDifference := by decide

theorem minPriceAtAccession_le_common (p c : Int) : minPriceAtAccession p c ≤ c := by
  unfold minPriceAtAccession; split <;> omega

end Law.Acts.RAR_22_1985.P006
