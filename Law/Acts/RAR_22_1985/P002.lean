import Law.Common

/-!
# Acto de Adesão de Espanha (RAR 22/1985, anexo), Título II secção II: agricultural transitional rules

## Articles formalized
74 (who finances), 75 (tariff dismantling and approximation to the CCT), 76 (regime from accession; national market
organisations), 78 (industry protection element), 79 (aid convergence), 81 (MCT period and window for new products),
82 (ad hoc committee procedure), 85 (safeguard measures and MFN floor), 90 (transitional measures deadline),
92 (olive oil price), 93 (oilseeds and flax), 94 (control regime for oils), 97 (preferential regimes), 98 (butter and
skimmed milk powder), 99 (milk concessions), 110 (beet aid cap), 112 (barley table), 114 (pigmeat).
Triaged: 77 and 84 (the decisive tables are missing), 89 and 91 (Council powers only).

## Modelling choices and readings
* Rates in milli-percent (`Law.Rate`, written `Int` below so that `omega` sees through it), amounts in cents (`Law.Cents`); so 87,5 % is `87500`; "100 %" is `100000`. Duties are `Rate`s (ad valorem), and
  money amounts that need a percentage are scaled by 10^5 (no rounding is prescribed anywhere in the text).
* Dismantling schedules are `(date, remaining %)` lists read by `scheduleAt`: the value of the latest entry whose date has
  been reached; before the first entry nothing has changed (100 %). Entries are copied from the statute; the date of the
  "início da campanha de comercialização" is not in the text, so the campaign-based rules (75 n.º 1 b), 78 n.º 3, 79, 93, 98,
  112, 114) take the campaign number as an input (1 = first campaign after accession).
* 75 n.º 1 a), reference price products: the eleven tranches are subtracted cumulatively (`refPriceTranches`).
* 75 n.º 2 "não se afastem em mais de 15%": ambiguous between 15 % of the CCT duty (`relative`) and 15 percentage points
  (`points`). Both are encoded (`Reading15`); see `leituras15_diferem` and `relativa_implica_pontos`.
* 75 n.º 2 c): the freeze "durante o período de aplicação ... artigo 94.º" is read as running to 31 Dec 1990, the end date
  of the control regime in art. 94 n.º 1; the schedule then starts on 1 Jan 1991 as the text lists.
* 75 n.º 4 and 5, 70-based price steps (92, 93, 98) and decisions of the Council or the Commission are left out except the
  hard limits stated in the text (the floor at the duty applied to other Member States, 75 n.º 4 last paragraph).
* 79: the aid level moves by 1/7, 1/6, ..., 1/2, 1/1 of the gap at each of the first seven campaigns. Integer division
  floors; the text is silent on rounding. When there was no earlier national aid the level starts at 0, which makes the
  "introduced at one seventh" case a special case of the "approach" case.
* 81 n.º 3 (dates by which products may be withdrawn from the MCT) depend on campaign dates not in the text and are left out.
* 82 n.º 2 weights (art. 148 n.º 2 of the EEC Treaty) are not in the text: the vote count is an input. "maioria de 54 votos"
  is read as at least 54 votes in favour. The one-month period ends on the same day of the next month and the Commission
  acts only after that day has passed.
* 85 n.º 2: "nas 24 horas seguintes" means the Commission is late once more than 24 hours have elapsed.
* 92 n.º 2 second dash: the proportional adaptation to later changes of the common price is not encoded.
* Accession is 1 March 1986 (art. 76 n.º 1 and the schedules).

## Findings
None.

## Remarks that are not findings
* `oliveoil_half_gap_after_ten`: during the ten-year period, the first dash of art. 92 n.º 2 closes only half of the initial
  gap; the rest comes only through the second dash after the Community acquis is adapted.
* `leituras15_diferem` shows the two readings of the 15 % margin differ for duties below 100 %.
-/

namespace Law.Acts.RAR_22_1985.P002

open Law

/-- Shorthand for a date. -/
def dt (y m d : Nat) : Date := ⟨y, m, d⟩

/-- Accession date used throughout the chapter. -/
def accession : Date := dt 1986 3 1

/-! ## Schedules -/

/-- Remaining percentage of the base amount at date `d`: the entry of the latest schedule row already reached, or
`init` before the first row. -/
def scheduleAt (init : Int) (sched : List (Nat × Int)) (d : Date) : Int :=
  sched.foldl (fun acc e => if e.1 ≤ d.key then e.2 else acc) init

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 (vigor 1900-01-01). General dismantling of duties in 8 steps of 12,5 %
(also the 12,5 % steps of n.º 2 d) aa) and bb) ii)). -/
def mainSched : List (Nat × Int) :=
  [(19860301, 87500), (19870101, 75000), (19880101, 62500), (19890101, 50000),
   (19900101, 37500), (19910101, 25000), (19920101, 12500), (19930101, 0)]

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 a) second dash (vigor 1900-01-01). Products other than those with a
reference price, under Regulation 1035/72: ten years, 90,9 % down to 0. Same table as n.º 1 c) and n.º 2 b) bb). -/
def tenYearSched : List (Nat × Int) :=
  [(19860301, 90900), (19870101, 81800), (19880101, 72700), (19890101, 63600),
   (19900101, 54500), (19910101, 45400), (19920101, 36300), (19930101, 27200),
   (19940101, 18100), (19950101, 9000), (19960101, 0)]

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 a) first dash (vigor 1900-01-01). Eleven annual tranches, as a percentage
of the base duty removed on each date, for products with a reference price. -/
def refPriceTranches : List (Nat × Int) :=
  [(19860301, 10000), (19870101, 10000), (19880101, 10000), (19890101, 10000),
   (19900101, 25000), (19910101, 15000), (19920101, 4000), (19930101, 4000),
   (19940101, 4000), (19950101, 4000), (19960101, 4000)]

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 a) first dash (vigor 1900-01-01). Remaining percentage of the base duty
for reference price products: 100 % minus the tranches already due. -/
def refPriceRemaining (d : Date) : Int :=
  100000 - refPriceTranches.foldl (fun s e => if e.1 ≤ d.key then s + e.2 else s) 0

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 d) and n.º 2 c) bb) (vigor 1900-01-01). Schedule starting after the end of
the control mechanisms of art. 94 (1 Jan 1991). -/
def afterControlSched : List (Nat × Int) :=
  [(19910101, 83300), (19920101, 66600), (19930101, 49900), (19940101, 33200),
   (19950101, 16500), (19960101, 0)]

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 d) aa) second dash (vigor 1900-01-01). Cocoa and unroasted coffee:
five steps of the gap from 1 Mar 1986, full CCT from 1 Jan 1991. -/
def cocoaCoffeeSched : List (Nat × Int) :=
  [(19860301, 83300), (19870101, 66600), (19880101, 49900), (19890101, 33200),
   (19900101, 16500), (19910101, 0)]

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 and 78 n.º 3 and 114-type campaign steps (vigor 1900-01-01). Remaining
percentage after `k` campaigns when the duty falls by 12,5 % at the start of each of the first 8 campaigns
(75 n.º 1 b) beef; 78 n.º 3 cereals and rice protection element). -/
def campaignRemaining (k : Nat) : Int := 100000 - 12500 * (min k 8 : Nat)

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Duty applied by the Community of Ten to Spanish
goods: remaining percentage, by product group, at date `d`. -/
inductive ImportGroup
  | general             -- n.º 1, opening words
  | referencePrice      -- n.º 1 a), products with reference price (Reg. 1035/72)
  | otherFruitVeg       -- n.º 1 a), other products of Reg. 1035/72
  | oilseeds            -- n.º 1 c)
  | fats                -- n.º 1 d), Reg. 133/66 art. 1 n.º 2 b) (control mechanisms)
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Percentage of the base duty still charged on imports
from Spain into the Community at date `d` (`beef` products use `campaignRemaining`, see n.º 1 b)). The fats group
(d) pays the whole base duty until the control period ends on 31 Dec 1990 (art. 94 n.º 1). -/
def communityDutyRemaining (g : ImportGroup) (d : Date) : Int :=
  match g with
  | .general => scheduleAt 100000 mainSched d
  | .referencePrice => refPriceRemaining d
  | .otherFruitVeg => scheduleAt 100000 tenYearSched d
  | .oilseeds => scheduleAt 100000 tenYearSched d
  | .fats => scheduleAt 100000 afterControlSched d

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Duty applied = base duty × remaining percentage,
scaled by 10^5 (no rounding is prescribed). -/
def reducedDuty (base : Int) (remaining : Int) : Int := base * remaining

/-! ### Spain's alignment on the Common Customs Tariff (n.º 2) -/

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 (vigor 1900-01-01). Product classes with distinct treatment. -/
inductive CctClass
  | cmoReference        -- a) beef, reference price fruit/veg, reference price wine
  | oilseedsB           -- b) oilseeds 12.01 B, 12.02, 23.04 B
  | controlled          -- c) Reg. 133/66 art. 1 n.º 2 b), excluding 12.02 and 23.04 B
  | otherHoneyTobacco   -- d) aa) first dash
  | otherCocoaCoffee    -- d) aa) second dash
  | other               -- d) other products
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 b) aa) (vigor 1900-01-01). Two readings of "não se afastem em mais de 15%". -/
inductive Reading15 | relative | points
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 b) aa), c) aa), d) bb) i) (vigor 1900-01-01). The base duty is within 15 %
of the CCT duty: relative = at most 15 % of the CCT duty; points = at most 15 percentage points. -/
def closeToCct (r : Reading15) (base cct : Int) : Bool :=
  match r with
  | .relative => decide (100 * (if base ≥ cct then base - cct else cct - base) ≤ 15 * cct)
  | .points => decide ((if base ≥ cct then base - cct else cct - base) ≤ 15000)

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 (vigor 1900-01-01). Share of the initial gap between Spain's base duty and
the CCT duty that is still in force at date `d` (100000 = full gap, 0 = full CCT). -/
def gapRemaining (c : CctClass) (r : Reading15) (base cct : Int) (d : Date) : Int :=
  match c with
  | .cmoReference => if accession.key ≤ d.key then 0 else 100000
  | .oilseedsB =>
      if closeToCct r base cct then (if accession.key ≤ d.key then 0 else 100000)
      else scheduleAt 100000 tenYearSched d
  | .controlled =>
      if closeToCct r base cct then (if 19910101 ≤ d.key then 0 else 100000)
      else scheduleAt 100000 afterControlSched d
  | .otherHoneyTobacco =>
      if base ≤ cct then scheduleAt 100000 mainSched d
      else if closeToCct r base cct then (if accession.key ≤ d.key then 0 else 100000)
      else scheduleAt 100000 mainSched d
  | .otherCocoaCoffee =>
      if base ≤ cct then scheduleAt 100000 cocoaCoffeeSched d
      else if closeToCct r base cct then (if accession.key ≤ d.key then 0 else 100000)
      else scheduleAt 100000 mainSched d
  | .other =>
      if base ≤ cct then (if accession.key ≤ d.key then 0 else 100000)
      else if closeToCct r base cct then (if accession.key ≤ d.key then 0 else 100000)
      else scheduleAt 100000 mainSched d

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 2 (vigor 1900-01-01). Duty applied by Spain to third countries, scaled by
10^5: CCT duty plus the remaining share of the initial gap (the gap may be negative when the base duty is below the CCT). -/
def spanishDuty (c : CctClass) (r : Reading15) (base cct : Int) (d : Date) : Int :=
  cct * 100000 + (base - cct) * gapRemaining c r base cct d

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 3 (vigor 1900-01-01). Base duty: the one in Annex VIII if listed, the oilseed
"reguladores" case is the 1984-85 representative level, otherwise the duty of art. 30. -/
def baseDuty (annexVIII : Option Int) (art30 : Int) (variableLevyRegime : Bool) (rep8485 : Int) : Int :=
  if variableLevyRegime then rep8485
  else match annexVIII with
    | some r => r
    | none => art30

/-- Source: RAR 22/1985 [anexo] art. 75 n.º 4 last paragraph (vigor 1900-01-01). Accelerated or suspended duties
may not be lower than those applied to the same products from other Member States. -/
def acceleratedDutyAllowed (accelerated otherMemberStates : Int) : Bool :=
  decide (otherMemberStates ≤ accelerated)

/-! ## Article 74: financing -/

/-- Source: RAR 22/1985 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Kinds of expenditure. -/
inductive Expense | intervention | refundThirdCountries | refundOtherMembers
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Who pays. -/
inductive Payer | national | shared | community | unspecified
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Compensatory amounts are financed by the Community
(EAGGF Guarantee). -/
def compensatoryPayer : Payer := .community

/-- Source: RAR 22/1985 [anexo] art. 74 n.º 2 (vigor 1900-01-01). For fruit and vegetables (Reg. 1035/72): first paragraph,
national until 31 Dec 1989; second, intervention during the convergence verification phase is shared; third, from the
2nd phase the Community pays intervention and refunds to third countries. `phase` is 1 or 2. Where the paragraphs say
nothing the answer is `unspecified`. -/
def fruitVegPayer (e : Expense) (d : Date) (phase : Nat) (verificationPhase : Bool) : Payer :=
  if 2 ≤ phase && e ≠ .refundOtherMembers then .community
  else if e = .intervention && verificationPhase then .shared
  else if d.key ≤ 19891231 then .national
  else .unspecified

/-! ## Article 76 -/

/-- Source: RAR 22/1985 [anexo] art. 76 n.º 1 (vigor 1900-01-01). From 1 Mar 1986 the Community regime on duties and
quantitative restrictions applies in Spain (except contrary provisions for products under a market organisation). -/
def communityRegimeApplies (d : Date) (underOrganisationAtAccession : Bool) (contraryProvision : Bool) : Bool :=
  accession.key ≤ d.key && !(underOrganisationAtAccession && contraryProvision)

/-- Source: RAR 22/1985 [anexo] art. 76 n.º 2 (vigor 1900-01-01). The exception for charges and restrictions forming part
of a national market organisation applies to products not under a market organisation on 1 Mar 1986, only until the common
organisation starts (`none` if it has not) and in any event until 31 Dec 1995, and only if strictly necessary. -/
def nationalOrganisationExceptionApplies (d : Date) (cmoStart : Option Date) (integralPart strictlyNecessary : Bool) : Bool :=
  integralPart && strictlyNecessary && d.key ≤ 19951231 &&
    (match cmoStart with | some s => decide (d.key < s.key) | none => true)

/-! ## Article 78 -/

/-- Source: RAR 22/1985 [anexo] art. 78 n.º 2 (vigor 1900-01-01). Spain's industry protection element: the part of the
protection applied on 1 Jan 1985, never more than the Community element; if quantification is specially difficult, the
Community element applies at once. -/
def spanishProtectionElement (separated community : Int) (quantificationDifficulty : Bool) : Int :=
  if quantificationDifficulty then community else min separated community

/-! ## Article 79: aid convergence -/

/-- Source: RAR 22/1985 [anexo] art. 79 n.º 2 a) (vigor 1900-01-01). Aid level in Spain at 1 Mar 1986: that based on the
earlier national aid, capped at the Community aid on that date; none if there was no national aid. -/
def initialAidLevel (hadNationalAid : Bool) (nationalBased communityAtAccession : Int) : Int :=
  if hadNationalAid then min nationalBased communityAtAccession else 0

/-- Source: RAR 22/1985 [anexo] art. 79 n.º 2 b), c) and d) (vigor 1900-01-01). At the start of campaign `k` (1 to 7) the
level approaches the Community aid of that campaign by 1/(8-k) of the gap: 1/7, 1/6, 1/5, 1/4, 1/3, 1/2 and the whole
at the 7th. -/
def aidStep (k : Nat) (level community : Int) : Int :=
  level + (community - level) / ((8 - k : Nat) : Int)

/-- Source: RAR 22/1985 [anexo] art. 79 n.º 2 b) to d) (vigor 1900-01-01). Level after the campaigns `1..k` given the
Community aid of each campaign (`comm i` for campaign i). -/
def aidLevel (init : Int) (comm : Nat → Int) : Nat → Int
  | 0 => init
  | k + 1 => if k + 1 ≤ 7 then aidStep (k + 1) (aidLevel init comm k) (comm (k + 1)) else comm (k + 1)

/-! ## Article 81: MCT -/

/-- Source: RAR 22/1985 [anexo] art. 81 n.º 1 (vigor 1900-01-01). The MCT applies from 1 Mar 1986 to 31 Dec 1995, or from
1 Jan 1990 to 31 Dec 1995 for the products of n.º 2 a) first dash and b) cc). -/
def mctApplies (d : Date) (lateStartProduct : Bool) : Bool :=
  (if lateStartProduct then 19900101 else accession.key) ≤ d.key && d.key ≤ 19951231

/-- Source: RAR 22/1985 [anexo] art. 81 n.º 4 (vigor 1900-01-01). Certified seed potatoes of lower grades may be put under
the MCT only by a decision taken between 1 Mar 1986 and 31 Dec 1989. -/
def seedPotatoDecisionWindow (d : Date) : Bool :=
  accession.key ≤ d.key && d.key ≤ 19891231

/-! ## Article 82: ad hoc committee -/

/-- Source: RAR 22/1985 [anexo] art. 82 n.º 4 (vigor 1900-01-01). The committee delivers an opinion with 54 votes
(weights of art. 148 n.º 2 EEC are an input, the chair does not vote). -/
def committeeOpinion (votesInFavour : Nat) : Bool := decide (54 ≤ votesInFavour)

/-- Date one month later, day clamped to the month length. -/
def addOneMonth (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: RAR 22/1985 [anexo] art. 82 n.º 5 (vigor 1900-01-01). Outcomes of the procedure. -/
inductive Procedure82 | commissionAdopts | councilAdopts | blockedByCouncil | pending
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 82 n.º 5 (vigor 1900-01-01). The Commission adopts and applies at once measures that
conform to the opinion. Otherwise (or with no opinion) the Council decides by qualified majority; if it has not by the end
of one month from submission, the Commission adopts its proposal unless the Council has pronounced against by simple
majority. -/
def outcome82 (conformsToOpinion councilQualifiedApproval councilSimpleMajorityAgainst : Bool)
    (submitted today : Date) : Procedure82 :=
  if conformsToOpinion then .commissionAdopts
  else if councilQualifiedApproval then .councilAdopts
  else if (addOneMonth submitted).key < today.key then
    (if councilSimpleMajorityAgainst then .blockedByCouncil else .commissionAdopts)
  else .pending

/-! ## Article 85 -/

/-- Source: RAR 22/1985 [anexo] art. 85 n.º 1 (vigor 1900-01-01). Precautionary measures by the Commission require a
significant rise of imports and that the indicative import limit be reached or exceeded. -/
def safeguardTriggered (significantIncrease limitReachedOrExceeded : Bool) : Bool :=
  significantIncrease && limitReachedOrExceeded

/-- Source: RAR 22/1985 [anexo] art. 85 n.º 2 (vigor 1900-01-01). A Member State may take its own precautionary measures
when the situation causes serious disturbance, it asked the Commission, more than 24 hours have passed and the Commission
has not decided; they last until the Commission decides. -/
def memberStateMayActAlone (seriousDisturbance requested commissionDecided : Bool) (hoursSinceRequest : Nat) : Bool :=
  safeguardTriggered true true && seriousDisturbance && requested && !commissionDecided && 24 < hoursSinceRequest

/-- Source: RAR 22/1985 [anexo] art. 85 n.º 4 (vigor 1900-01-01). Treatment under the MCT of products from Spain or the
Community may not be less favourable than that of most-favoured-nation third country products (`burden` is any measure
where higher is worse). -/
def mfnRespected (burdenOnIntraTrade burdenOnMfnImports : Int) : Bool :=
  decide (burdenOnIntraTrade ≤ burdenOnMfnImports)

/-! ## Article 90 -/

/-- Source: RAR 22/1985 [anexo] art. 90 n.º 1 and 2 (vigor 1900-01-01). Transitional measures may be taken, and applied,
until 31 Dec 1987, or the date to which the Council extended it unanimously. -/
def transitionalMeasureValid (adopted applicationEnd : Date) (extendedTo : Option Date) : Bool :=
  let limit := match extendedTo with | some e => e.key | none => 19871231
  adopted.key ≤ limit && applicationEnd.key ≤ limit

/-! ## Article 92: olive oil -/

/-- Source: RAR 22/1985 [anexo] art. 92 n.º 2 first dash (vigor 1900-01-01). Price in Spain, times 20, after `k` annual
approximations of 1/20 of the initial gap to the common price. -/
def oliveOilPriceTimes20 (spain common : Int) (k : Nat) : Int := 20 * spain + (k : Int) * (common - spain)

/-- Source: RAR 22/1985 [anexo] art. 92 n.º 2 second dash (vigor 1900-01-01). Once the acquis is adapted, the price,
times `n`, after one approximation by 1/n of the gap, `n` being the campaigns left to the end of the period (n > 0). -/
def oliveOilStepTimesN (price common : Int) (n : Nat) : Int := (n : Int) * price + (common - price)

/-! ## Article 93: oilseeds -/

/-- Source: RAR 22/1985 [anexo] art. 93 n.º 1 second paragraph (vigor 1900-01-01). Flax objective price in Spain: set from the
price gap of competing crops but never above the common price. -/
def flaxObjectivePrice (fromCompetitors common : Int) : Int := min fromCompetitors common

/-- Source: RAR 22/1985 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Approximation in 10 phases: number of phases done
after `k` campaigns. -/
def oilseedPhasesDone (k : Nat) : Nat := min k 10

/-- Source: RAR 22/1985 [anexo] art. 93 n.º 4 (vigor 1900-01-01). Measures for the price difference of processed oil
products apply until 31 Dec 1990 (excluding olive oil products and heading 15.13). -/
def processedOilMeasuresWindow (d : Date) (oliveOrHeading1513 : Bool) : Bool :=
  !oliveOrHeading1513 && d.key ≤ 19901231

/-! ## Article 94 -/

/-- Source: RAR 22/1985 [anexo] art. 94 n.º 1 (vigor 1900-01-01). The control regime for vegetable oils runs until
31 Dec 1990. -/
def controlRegimeInForce (d : Date) : Bool := d.key ≤ 19901231

/-- Source: RAR 22/1985 [anexo] art. 94 n.º 1 a) (vigor 1900-01-01). Ceiling for quantities on the Spanish market: the
average consumption of 1983 and 1984, adapted (`adaptation`, a judgement on foreseeable needs) . -/
def consumptionCeiling (c1983 c1984 : Nat) (adaptation : Int) : Int := ((c1983 + c1984 : Nat) : Int) / 2 + adaptation

/-- Source: RAR 22/1985 [anexo] art. 94 n.º 1 b) (vigor 1900-01-01). In principle, consumer prices in ECU of the oils and
margarine are kept at the 1984-85 level until 31 Dec 1990. -/
def consumerPriceWithinControl (d : Date) (priceEcu ref8485Ecu : Int) : Bool :=
  !controlRegimeInForce d || decide (priceEcu ≤ ref8485Ecu)

/-- Source: RAR 22/1985 [anexo] art. 94 n.º 2 (vigor 1900-01-01). Until 31 Dec 1990 imported soya must be matched by the
export of the oil from its crushing produced beyond the quantity admitted on the Spanish market. -/
def soyaOilToExport (d : Date) (oilProduced admittedOnMarket : Nat) : Nat :=
  if controlRegimeInForce d then oilProduced - admittedOnMarket else 0

/-! ## Article 97 -/

/-- Source: RAR 22/1985 [anexo] art. 97 n.º 1 (vigor 1900-01-01). Preferential regimes for olive oil, oilseeds and
derivatives are deferred to the end of the control regime (31 Dec 1990). -/
def preferentialRegimeDeferred (d : Date) : Bool := controlRegimeInForce d

/-- Source: RAR 22/1985 [anexo] art. 97 n.º 2 (vigor 1900-01-01). Duty applied by Spain (scaled 10^5): preferential rate
plus the remaining share of the gap to the duty applied on 31 Dec 1990; the preferential rate in full from 1 Jan 1996. -/
def preferentialDuty (appliedDec1990 preferential : Int) (d : Date) : Int :=
  if controlRegimeInForce d then appliedDec1990 * 100000
  else preferential * 100000 + (appliedDec1990 - preferential) * scheduleAt 100000 afterControlSched d

/-! ## Article 98 -/

/-- Source: RAR 22/1985 [anexo] art. 98 n.º 1 second paragraph (vigor 1900-01-01). The gap between the Spanish
intervention price and the calculated price is half the initial gap at the 4th approximation and nil from the 7th. -/
def gap98Consistent (initialGap : Int) (k : Nat) (gapAtK : Int) : Bool :=
  (k != 4 || decide (2 * gapAtK = initialGap)) && (k < 7 || decide (gapAtK = 0))

/-! ## Article 99 -/

/-- Source: RAR 22/1985 [anexo] art. 99 n.º 1 (vigor 1900-01-01). National exclusive concessions to dairies for fresh
pasteurised milk may be kept until 31 Dec 1986, and may not obstruct free marketing of milk imported from the Community of Ten. -/
def milkConcessionAllowed (d : Date) (obstructsImportsFromTen : Bool) : Bool :=
  d.key ≤ 19861231 && !obstructsImportsFromTen

/-- Source: RAR 22/1985 [anexo] art. 99 n.º 2 (vigor 1900-01-01). Spain must notify the Commission at the latest 3 months
before accession, i.e. by 1 Dec 1985. -/
def notificationInTime (notified : Date) : Bool := notified.key ≤ 19851201

/-! ## Article 110 -/

/-- Source: RAR 22/1985 [anexo] art. 110 (vigor 1900-01-01). National adaptation aid to type A and B beet growers: at most
23,64 % of the Community basic price of the campaign, and only until 31 Dec 1995. -/
def beetAidAllowed (d : Date) (basicPrice aid : Int) : Bool :=
  d.key ≤ 19951231 && decide (aid * 100000 ≤ basicPrice * 23640)

/-! ## Article 112: barley -/

/-- Source: RAR 22/1985 [anexo] art. 112 (vigor 1900-01-01). The three periods of the table. -/
inductive BarleyPeriod | firstUntil1987 | campaign8788 | campaign8889
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 112 (vigor 1900-01-01). Minimum specific weight (kg/hl) accepted for intervention. -/
def barleyMinWeight : BarleyPeriod → Nat
  | .firstUntil1987 => 60 | .campaign8788 => 61 | .campaign8889 => 62

/-- Source: RAR 22/1985 [anexo] art. 112 (vigor 1900-01-01). Reduction on the barley intervention price, in milli-percent. -/
def barleyReduction : BarleyPeriod → Int
  | .firstUntil1987 => 4000 | .campaign8788 => 3000 | .campaign8889 => 2000

/-- Source: RAR 22/1985 [anexo] art. 112 (vigor 1900-01-01). Spanish barley accepted for intervention at a given weight. -/
def barleyAccepted (p : BarleyPeriod) (weightKgHl : Nat) : Bool := decide (barleyMinWeight p ≤ weightKgHl)

/-- Source: RAR 22/1985 [anexo] art. 112 (vigor 1900-01-01). Intervention price in Spain (scaled 10^5) after the reduction. -/
def barleyInterventionPrice (p : BarleyPeriod) (price : Int) : Int := price * (100000 - barleyReduction p)

/-! ## Article 114: pigmeat -/

/-- Source: RAR 22/1985 [anexo] art. 114 n.º 1 and 2 (vigor 1900-01-01). Compensatory amount per kg of slaughtered pig:
the cereal compensatory amounts for the feed needed in the Community per kg of meat (`cerealKg` kg times
`cerealAmountPerKg`), nil during the first 4 campaigns after accession; other products multiply by a coefficient
(milli-units, 1000 = 1) to be determined. -/
def pigCompensatory (campaign : Nat) (cerealKgMilli : Nat) (cerealAmountPerKg : Int) (coefMilli : Nat) : Int :=
  if campaign ≤ 4 then 0 else ((cerealKgMilli : Int) * cerealAmountPerKg * (coefMilli : Int))

/-- Source: RAR 22/1985 [anexo] art. 114 n.º 3 (vigor 1900-01-01). Import restrictive measures may be decided until
31 Dec 1989 if there is a risk of excessive intervention in Spain. -/
def pigImportRestrictionDecidable (d : Date) (riskOfExcessiveIntervention : Bool) : Bool :=
  d.key ≤ 19891231 && riskOfExcessiveIntervention

/-! ## Theorems -/

/-- Each schedule is strictly decreasing, so no duty rises over time. -/
theorem schedules_decreasing :
    ((mainSched.map (·.2)).zip (mainSched.map (·.2)).tail).all (fun p => decide (p.2 < p.1)) = true ∧
    ((tenYearSched.map (·.2)).zip (tenYearSched.map (·.2)).tail).all (fun p => decide (p.2 < p.1)) = true ∧
    ((afterControlSched.map (·.2)).zip (afterControlSched.map (·.2)).tail).all (fun p => decide (p.2 < p.1)) = true ∧
    ((cocoaCoffeeSched.map (·.2)).zip (cocoaCoffeeSched.map (·.2)).tail).all (fun p => decide (p.2 < p.1)) = true := by
  decide

/-- The eleven tranches of 75 n.º 1 a) add up to exactly 100 %, and all reference-price duties are gone from 1996. -/
theorem refPrice_tranches_total :
    (refPriceTranches.foldl (fun s e => s + e.2) 0 = 100000 ∧ refPriceTranches.length = 11) ∧
    ∀ d : Date, 19960101 ≤ d.key → refPriceRemaining d = 0 := by
  refine ⟨by decide, fun d h => ?_⟩
  have hk : ∀ n : Nat, n ≤ 19960101 → n ≤ d.key := fun n hn => by omega
  simp [refPriceRemaining, refPriceTranches, List.foldl, hk]

/-- General dismantling: every duty is gone from 1 Jan 1993. -/
theorem general_zero_from_1993 (d : Date) (h : 19930101 ≤ d.key) : communityDutyRemaining .general d = 0 := by
  have hk : ∀ n : Nat, n ≤ 19930101 → n ≤ d.key := fun n hn => by omega
  simp [communityDutyRemaining, scheduleAt, mainSched, List.foldl, hk]

/-- Nothing changes before accession. -/
theorem general_untouched_before_accession (d : Date) (h : d.key < 19860301) :
    communityDutyRemaining .general d = 100000 := by
  have hk : ∀ n : Nat, 19860301 ≤ n → ¬ n ≤ d.key := fun n hn => by omega
  simp [communityDutyRemaining, scheduleAt, mainSched, List.foldl, hk]

/-- The "other products" (10-year) schedule is never below the general 8-year one on the dates of the general schedule:
the longer transition keeps duties higher or equal. -/
theorem tenYear_slower_than_main :
    [dt 1986 3 1, dt 1987 1 1, dt 1988 1 1, dt 1989 1 1, dt 1990 1 1, dt 1991 1 1, dt 1992 1 1, dt 1993 1 1].all
      (fun d => decide (scheduleAt 100000 mainSched d ≤ scheduleAt 100000 tenYearSched d)) = true := by
  decide

/-- Beef and the protection element: 8 steps remove everything, nothing more is removed after the 8th campaign. -/
theorem campaign_steps_end (k : Nat) (h : 8 ≤ k) : campaignRemaining k = 0 := by
  simp only [campaignRemaining]
  have : min k 8 = 8 := Nat.min_eq_right h
  rw [this]; decide

/-- The two readings of the 15 % margin differ: a 5 % CCT duty and a 6 % base duty are within 15 points, but the gap
(20 % of the CCT duty) is more than 15 % of it. -/
theorem leituras15_diferem :
    closeToCct .points 6000 5000 = true ∧ closeToCct .relative 6000 5000 = false := by decide

/-- When the CCT duty is at most 100 %, being within 15 % of it (relative) implies being within 15 points. -/
theorem relativa_implica_pontos (base cct : Int) (h : cct ≤ 100000)
    (hr : closeToCct .relative base cct = true) : closeToCct .points base cct = true := by
  simp only [closeToCct, decide_eq_true_eq] at *
  by_cases hb : base ≥ cct
  · rw [if_pos hb] at hr ⊢; omega
  · rw [if_neg hb] at hr ⊢; omega

/-- With a CMO-reference product Spain applies the full CCT from accession. -/
theorem cmo_full_cct (r : Reading15) (base cct : Int) (d : Date) (h : 19860301 ≤ d.key) :
    spanishDuty .cmoReference r base cct d = cct * 100000 := by
  have h' : accession.key ≤ d.key := by simpa [accession, dt, Date.key] using h
  simp [spanishDuty, gapRemaining, h']

/-- Whatever the class and reading, from 1 Jan 1996 Spain applies the full CCT. -/
theorem full_cct_from_1996 (c : CctClass) (r : Reading15) (base cct : Int) (d : Date) (h : 19960101 ≤ d.key) :
    spanishDuty c r base cct d = cct * 100000 := by
  have h1 : accession.key ≤ d.key := by simp only [accession, dt, Date.key] at *; omega
  have h2 : 19910101 ≤ d.key := by omega
  have hk : ∀ n : Nat, n ≤ 19960101 → n ≤ d.key := fun n hn => by omega
  have g : gapRemaining c r base cct d = 0 := by
    cases c <;> simp [gapRemaining, scheduleAt, mainSched, tenYearSched, afterControlSched, cocoaCoffeeSched,
      List.foldl, h1, h2, hk]
  simp [spanishDuty, g]

/-- 79: with no earlier aid and a constant Community aid of 7m, the Spanish level rises by exactly m per campaign. -/
theorem aid_linear_sevenths (m : Int) :
    aidLevel 0 (fun _ => 7 * m) 1 = m ∧ aidLevel 0 (fun _ => 7 * m) 2 = 2 * m ∧
    aidLevel 0 (fun _ => 7 * m) 3 = 3 * m ∧ aidLevel 0 (fun _ => 7 * m) 4 = 4 * m ∧
    aidLevel 0 (fun _ => 7 * m) 5 = 5 * m ∧ aidLevel 0 (fun _ => 7 * m) 6 = 6 * m ∧
    aidLevel 0 (fun _ => 7 * m) 7 = 7 * m := by
  simp [aidLevel, aidStep]
  omega

/-- 79 d): from the 7th campaign the Community aid applies in full, whatever the earlier level. -/
theorem aid_full_at_seventh (init : Int) (comm : Nat → Int) : aidLevel init comm 7 = comm 7 := by
  have h : aidLevel init comm 7 = aidStep 7 (aidLevel init comm 6) (comm 7) := by simp [aidLevel]
  rw [h]; simp [aidStep]; omega

/-- 79: a step never overshoots the Community aid and never goes backwards when the level is below it. -/
theorem aid_step_bounded (k : Nat) (hk : 1 ≤ k) (hk7 : k ≤ 7) (level community : Int) (h : level ≤ community) :
    level ≤ aidStep k level community ∧ aidStep k level community ≤ community := by
  simp only [aidStep]
  have hd : (0 : Int) < ((8 - k : Nat) : Int) := by omega
  have hn : (0 : Int) ≤ community - level := by omega
  have h0 : 0 ≤ (community - level) / ((8 - k : Nat) : Int) := Int.ediv_nonneg hn (Int.le_of_lt hd)
  have h1 : (community - level) / ((8 - k : Nat) : Int) ≤ community - level := Int.ediv_le_self _ hn
  exact ⟨by omega, by omega⟩

/-- 79 a): without national aid the starting level is zero, whatever the Community aid. -/
theorem no_national_aid_no_start (a b : Int) : initialAidLevel false a b = 0 := rfl

/-- 81: a late-start product has a strictly shorter MCT window (1990-1995 versus 1986-1995). -/
theorem mct_late_start_subset (d : Date) (h : mctApplies d true = true) : mctApplies d false = true := by
  simp [mctApplies, accession, dt, Date.key] at *
  omega

/-- 81: after 1995 the MCT never applies. -/
theorem mct_ends_1995 (d : Date) (late : Bool) (h : 19960101 ≤ d.key) : mctApplies d late = false := by
  simp only [mctApplies, Date.key] at *
  cases late <;> simp <;> omega

/-- 82 n.º 5: if the Council has voted against by simple majority after the month, no measure passes (unless the measure
conforms to the opinion or the Council approved it). -/
theorem blocked_by_simple_majority (submitted today : Date) (h : (addOneMonth submitted).key < today.key) :
    outcome82 false false true submitted today = .blockedByCouncil := by
  simp [outcome82, h]

/-- 82 n.º 5: silence of the Council for a month lets the Commission adopt its proposal. -/
theorem silence_commission_adopts (submitted today : Date) (h : (addOneMonth submitted).key < today.key) :
    outcome82 false false false submitted today = .commissionAdopts := by
  simp [outcome82, h]

/-- 85 n.º 2: the Member State cannot act alone within the 24 hours. -/
theorem no_unilateral_within_24h (a b : Bool) (c : Bool) (h : Nat) (hh : h ≤ 24) :
    memberStateMayActAlone a b c h = false := by
  simp [memberStateMayActAlone]
  omega

/-- 90: with no extension no transitional measure can run past 1987. -/
theorem transitional_ends_1987 (a e : Date) (h : transitionalMeasureValid a e none = true) :
    e.key ≤ 19871231 := by
  simp [transitionalMeasureValid] at h
  omega

/-- 92 n.º 2 first dash: after the ten years of the transitional period only half of the initial gap is closed. -/
theorem oliveoil_half_gap_after_ten (spain common : Int) :
    2 * oliveOilPriceTimes20 spain common 10 = 20 * (spain + common) := by
  simp only [oliveOilPriceTimes20]
  omega

/-- 92 n.º 2 second dash: with one campaign left the price reaches the common one. -/
theorem oliveoil_last_step (price common : Int) : oliveOilStepTimesN price common 1 = common := by
  simp only [oliveOilStepTimesN]
  omega

/-- 93 n.º 1: the flax objective price never exceeds the common price. -/
theorem flax_not_above_common (a c : Int) : flaxObjectivePrice a c ≤ c := by
  simp only [flaxObjectivePrice]; omega

/-- 97: Spain applies the preferential rate from 1996, and keeps the applied duty until the end of 1990. -/
theorem preferential_from_1996 (a p : Int) (d : Date) (h : 19960101 ≤ d.key) :
    preferentialDuty a p d = p * 100000 := by
  have hk : ∀ n : Nat, n ≤ 19960101 → n ≤ d.key := fun n hn => by omega
  have hc : ¬ d.key ≤ 19901231 := by omega
  simp [preferentialDuty, controlRegimeInForce, scheduleAt, afterControlSched, List.foldl, hk, hc]

/-- 110: at the cap (23,64 % of the basic price) is allowed, one cent more is not (for a basic price of 100 €). -/
theorem beet_cap_edge :
    beetAidAllowed (dt 1990 1 1) 10000 2364 = true ∧ beetAidAllowed (dt 1990 1 1) 10000 2365 = false := by decide

/-- 112: the minimum weight rises by 1 kg/hl and the price reduction falls by 1 point each period. -/
theorem barley_table :
    barleyMinWeight .campaign8788 = barleyMinWeight .firstUntil1987 + 1 ∧
    barleyMinWeight .campaign8889 = barleyMinWeight .campaign8788 + 1 ∧
    barleyReduction .campaign8788 + 1000 = barleyReduction .firstUntil1987 ∧
    barleyReduction .campaign8889 + 1000 = barleyReduction .campaign8788 := by decide

/-- 114 n.º 1: during the first four campaigns no compensatory amount is paid for slaughtered pigs. -/
theorem pig_none_first_four (c k a f : Nat) (hc : c ≤ 4) : pigCompensatory c k (a : Int) f = 0 := by
  simp [pigCompensatory, hc]

end Law.Acts.RAR_22_1985.P002
