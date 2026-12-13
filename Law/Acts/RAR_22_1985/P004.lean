import Law.Common

/-!
# Acto de Adesão de Portugal e Espanha (RAR 22/1985), anexo: fisheries, tariff dismantling, own resources, workers

## Articles formalized
169 (price approximation, sardines and anchovy), 173 (fishery duties between Spain and the Community, and Spain's
tariff towards third countries), 174 (Spain's complementary trade mechanism), 176 (Spanish quantitative restrictions,
annex XIV), 177 (quantitative restrictions towards third countries, quotas), 178 (Spanish preferential duties),
186 (customs duties as own resources), 187 (VAT own resources and the degressive refund), 190 (Portugal: dismantling
of duties towards the Community), 191 n.º 1 (most-favoured-nation cap), 194 (Portuguese charges), 197 (Portugal's tariff
towards third countries), 199 (mixed duties, rounding), 203 (scrap export restrictions), 204 (prior statistical
registration), 207 (motor vehicle quotas), 209 (patents), 210 n.º 2 (transitional period), 211 (customs territory,
nomenclature), 216 (free movement of workers), 217 (family members of workers).

Triaged: 171, 192, 212 (see `results/triage/RAR_22_1985_004.jsonl`).

## Modelling choices and readings
* Rates are milli-percent (`Rate`). A phase-out calendar is a list of (date, level) in ascending date order and
  `stepAt init sched d` is the level of the last entry whose date is not after `d` (`init` before the first entry).
  Phase-out levels are the share of the *base duty* (or of the initial gap) still charged, in milli-percent.
* Duties that approach a target (art. 173 n.º 4, 178, 197) are returned as exact numerators in units of
  10⁻⁵ milli-percent (`base * 100000 + (target - base) * closed`). Art. 199 n.º 5 rounds them to one decimal.
* Art. 169: "um décimo, um nono, ..., metade" are fractions of the gap *remaining before each step*. They are encoded as
  numerator/denominator pairs. Dates of the phases after the first (1 March 1986) are not given and are not invented.
* Art. 173 n.º 4 b): "7 fracções iguais de 12,5%" with six listed dates is read as the 12,5% of 1 March 1986 plus the six
  dates, in total 87,5%, the rest being closed by the full Common Customs Tariff on 1 January 1993. The "15%" band
  of art. 173 n.º 4 a) and 197 n.º 1 a) is read as 15% of the CCT duty (relative); `bandReadings_differ` shows the
  other reading (15 percentage points) is different.
* Art. 197 n.º 1: the percentages of the list are increments added to the 10% of 1 March 1986 (10, 20, 35, 50, 60, 70, 85,
  then 100). This is the only reading that makes the duty towards the Community of art. 190 never exceed the one
  towards third countries (`cumulative197_complements_190`, `mfn_cap_during_phaseout`).
* Art. 174 n.º 3: the "factor de progressividade de 15%" raises the intra-Community part of that year's balance once; the
  threshold is `base * 115 / 100`, where `base` (from the three previous years) is an input because the text does not
  say how the three years are combined. "No mês seguinte" is the calendar month after the notification.
* Art. 187: the last paragraph is read as excluding the UK-correction share from the refund (`UkShare.excluded`); the
  alternative, that this share is refunded in full, is `UkShare.refundedInFull` (`ukReadings_differ`).
* Art. 190 n.º 1: "reduzido para x%" levels are shares of the base duty; the last two reductions of 15% each give 15 and 0.
* Accession date, signature date and other dates not in these articles are parameters.
* Judgment facts ("não mais restritivo", "dentro dos limites do Conselho") are Bool inputs.

## Findings
None. Observations: `bandReadings_differ`, `sardineConserves_slower`, `art216_overlap` (the derogation in art. 216 lets
Luxembourg and Portugal keep prior authorisation after the regulation applies, by express derogation).

## Left out
171, 192, 212 (triage); 173 n.º 3, 174 n.º 6, 176 text on Council limits, 177 n.º 6, 178 n.º 1 (calendar by reference to
art. 37), 191 paragraphs 2 and 3, 199 n.º 4 and the nomenclature adaptation power, 210 n.ºs 1 and 3, 211 customs
legislation in general, 216 n.º 2: powers of the Council and the Commission or references to other articles.
-/

namespace Law.Acts.RAR_22_1985.P004

open Law

/-- Shorthand for a date. -/
def dt (y m d : Nat) : Date := ⟨y, m, d⟩

/-- Date order is the order of the sortable key. -/
theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- Strict date order is the order of the sortable key. -/
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Level of a stepped calendar at `d`: the entry with the latest date not after `d`; `init` before the first entry. -/
def stepAt (init : Int) (sched : List (Date × Int)) (d : Date) : Int :=
  match sched.reverse.find? (fun e => decide (e.1 ≤ d)) with
  | some e => e.2
  | none => init

/-- Full level (100 %), in milli-percent. -/
def full : Int := 100000

/-- Calendar month after (year, month). -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-! ## Art. 169: approximation of guide prices -/

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 2 (vigor 1900-01-01). Denominators of the successive fractions (1/10, 1/9, ... 1/2) of the remaining gap closed in phases 1 to 9; the 10th phase is the common price. -/
def sardineDenominators : List Nat := [10, 9, 8, 7, 6, 5, 4, 3, 2]

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 3 (vigor 1900-01-01). Denominators of the fractions (1/5, 1/4, 1/3, 1/2) in phases 1 to 4; the 5th phase is the common price. -/
def anchovyDenominators : List Nat := [5, 4, 3, 2]

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 2 (vigor 1900-01-01). Gap still open, as numerator and denominator, after closing 1/k of what remained for each k in the list. -/
def gapAfter (dens : List Nat) (gap : Nat) : Nat × Nat :=
  dens.foldl (fun p k => (p.1 * (k - 1), p.2 * k)) (gap, 1)

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 2 (vigor 1900-01-01). Gap (numerator, denominator) after the first `n` phases. -/
def gapAfterPhases (dens : List Nat) (gap n : Nat) : Nat × Nat := gapAfter (dens.take n) gap

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 2 (vigor 1900-01-01). The common sardine price applies from the 10th approximation. -/
def sardineCommonPriceApplies (phases : Nat) : Bool := 10 ≤ phases

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 3 (vigor 1900-01-01). The common anchovy price applies from the 5th approximation. -/
def anchovyCommonPriceApplies (phases : Nat) : Bool := 5 ≤ phases

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 3 (vigor 1900-01-01). Anchovy: the closed amount `c` is applied in two halves, raising the lower price and lowering the higher one; prices are doubled to stay in integers (`(2 low + c, 2 high - c)`). -/
def anchovyHalves (low high c : Int) : Int × Int := (2 * low + c, 2 * high - c)

/-- Source: RAR 22/1985 [anexo] art. 169 n.º 1 (vigor 1900-01-01). The first approximation takes place on 1 March 1986. -/
def firstApproximation : Date := dt 1986 3 1

/-- After 9 sardine fractions one tenth of the original gap is left, and after k of them (10-k)/10: each phase closes the same tenth. -/
theorem sardine_equal_tenths (gap n : Nat) (h : n ≤ 9) :
    (gapAfterPhases sardineDenominators gap n).1 * 10 =
      (gapAfterPhases sardineDenominators gap n).2 * gap * (10 - n) := by
  rcases (by omega : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 7 ∨ n = 8 ∨ n = 9) with
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  simp only [gapAfterPhases, gapAfter, sardineDenominators, List.take, List.foldl] <;> omega

/-- Anchovy: after the four fractions one fifth of the original gap is left, so the fifth phase (common price) closes the last fifth. -/
theorem anchovy_one_fifth_left (gap : Nat) :
    (gapAfter anchovyDenominators gap).1 * 5 = (gapAfter anchovyDenominators gap).2 * gap := by
  simp only [gapAfter, anchovyDenominators, List.foldl]; omega

/-- Moving each price by half the closed amount keeps the (doubled) sum and shrinks the doubled gap by twice that amount. -/
theorem anchovyHalves_midpoint (low high c : Int) :
    (anchovyHalves low high c).1 + (anchovyHalves low high c).2 = 2 * low + 2 * high ∧
    (anchovyHalves low high c).2 - (anchovyHalves low high c).1 = 2 * (high - low) - 2 * c := by
  unfold anchovyHalves; omega

/-! ## Art. 173: fishery products, Spain -/

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 1 (vigor 1900-01-01). Share of the base duty (milli-percent) charged between the Community and Spain on fishery products; zero from 1 January 1993. -/
def sched173n1 : List (Date × Int) :=
  [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000), (dt 1990 1 1, 37500),
   (dt 1991 1 1, 25000), (dt 1992 1 1, 12500), (dt 1993 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 2 (vigor 1900-01-01). Same for prepared and tinned sardines (16.04 D) between Spain and the other member states; zero from 1 January 1996. -/
def sched173n2 : List (Date × Int) :=
  [(dt 1986 3 1, 90900), (dt 1987 1 1, 81800), (dt 1988 1 1, 72700), (dt 1989 1 1, 63600), (dt 1990 1 1, 54500),
   (dt 1991 1 1, 45400), (dt 1992 1 1, 36300), (dt 1993 1 1, 27200), (dt 1994 1 1, 18100), (dt 1995 1 1, 9000),
   (dt 1996 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 1 (vigor 1900-01-01). Share of the base duty (milli-percent) still charged at `d`; sardine preserves of 16.04 D follow n.º 2 instead (derogation). -/
def spainFisheryDutyShare (sardinePreserves : Bool) (d : Date) : Int :=
  if sardinePreserves then stepAt full sched173n2 d else stepAt full sched173n1 d

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 4 (vigor 1900-01-01). Share (milli-percent) of the gap between Spain's base duty and the CCT duty closed on each date: 12,5% each from 1 March 1986 to 1 January 1992, all from 1 January 1993. -/
def sched173n4 : List (Date × Int) :=
  [(dt 1986 3 1, 12500), (dt 1987 1 1, 25000), (dt 1988 1 1, 37500), (dt 1989 1 1, 50000), (dt 1990 1 1, 62500),
   (dt 1991 1 1, 75000), (dt 1992 1 1, 87500), (dt 1993 1 1, 100000)]

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 4 a) (vigor 1900-01-01). Band reading (relative): the base duty is not more than 15% above or below the CCT duty, measured on the CCT duty. -/
def withinBandRel (base cct : Int) : Bool := decide (100 * ((base - cct).natAbs : Int) ≤ 15 * cct)

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 4 a) (vigor 1900-01-01). Band reading (points): the two duties differ by at most 15 percentage points. -/
def withinBandPts (base cct : Int) : Bool := decide (((base - cct).natAbs : Int) ≤ 15000)

/-- Source: RAR 22/1985 [anexo] art. 173 n.º 4 (vigor 1900-01-01). Spain's duty towards third countries on fishery products, in units of 10⁻⁵ milli-percent: base duty before 1 March 1986; from 1987, the CCT duty if within the band (a); otherwise the gap is closed as in the calendar (b). -/
def spainThirdCountryDutyScaled (base cct : Int) (d : Date) : Int :=
  if dt 1987 1 1 ≤ d ∧ withinBandRel base cct = true then cct * full
  else base * full + (cct - base) * stepAt 0 sched173n4 d

/-- The two readings of the 15% band differ: base 20 %, CCT 10 % is within 15 points but is a 100% deviation. -/
theorem bandReadings_differ : withinBandPts 20000 10000 = true ∧ withinBandRel 20000 10000 = false := by decide

/-- The slower schedule of n.º 2 is never below that of n.º 1: sardine preserves are liberalised later, from 1996 instead of 1993. -/
theorem sardineConserves_slower :
    ∀ y ∈ List.range' 1986 12, stepAt full sched173n1 (dt y 3 1) ≤ stepAt full sched173n2 (dt y 3 1) := by decide

/-- Both fishery calendars end at zero from their last date, on any later day. -/
theorem fishery_calendars_end (d : Date) (h1 : dt 1993 1 1 ≤ d) (h2 : dt 1996 1 1 ≤ d) :
    stepAt full sched173n1 d = 0 ∧ stepAt full sched173n2 d = 0 := by
  have a : decide (dt 1993 1 1 ≤ d) = true := by simpa using h1
  have b : decide (dt 1996 1 1 ≤ d) = true := by simpa using h2
  constructor <;> simp [stepAt, sched173n1, sched173n2, a, b]

/-! ## Art. 174: complementary trade mechanism, Spain -/

/-- Source: RAR 22/1985 [anexo] art. 174 n.ºs 1 e 2 (vigor 1900-01-01). The mechanism applies to imports into Spain from other member states of annex XIII products until 31 December 1992, and of sardine preserves (16.04 D) from Portugal until 31 December 1990. -/
def complementaryMechanismApplies (fromMemberState annexXIII sardinePreserves fromPortugal : Bool) (d : Date) : Bool :=
  (fromMemberState && annexXIII && decide (d ≤ dt 1992 12 31)) ||
  (sardinePreserves && fromPortugal && decide (d ≤ dt 1990 12 31))

/-- Source: RAR 22/1985 [anexo] art. 174 n.º 4 (vigor 1900-01-01). Limitation or suspension of imports is possible beyond the intra-Community part of the balance, which is the base (three previous years) raised by 15%. -/
def mayLimitOrSuspend (intraImports intraBase : Nat) : Bool := decide (intraImports * 100 > intraBase * 115)

/-- Source: RAR 22/1985 [anexo] art. 174 n.º 5 (vigor 1900-01-01). Spain may take immediately applicable precautionary measures beyond the global supply balance (intra-Community and third-country imports together). -/
def mayTakePrecautionaryMeasures (totalImports globalBalance : Nat) : Bool := decide (totalImports > globalBalance)

/-- Source: RAR 22/1985 [anexo] art. 174 n.º 5 (vigor 1900-01-01). The Commission may suspend the measure in the month following the notification (calendar month after the notification). -/
def commissionMaySuspend (notified suspension : Date) : Bool :=
  decide ((suspension.y, suspension.m) = nextMonth notified.y notified.m)

/-- The 15% increase applies to the intra-Community part only: the global limit is unchanged, so imports can exceed the global balance without exceeding the intra part. -/
theorem global_without_intra : ∃ intra base total glob, mayLimitOrSuspend intra base = false ∧
    mayTakePrecautionaryMeasures total glob = true := ⟨100, 100, 11, 10, by decide, by decide⟩

/-- Sardine preserves from Portugal that are not in annex XIII leave the mechanism on 1 January 1991. -/
theorem portugal_sardines_after_1990 :
    complementaryMechanismApplies true false true true (dt 1991 1 1) = false := by decide

/-! ## Art. 176 and 177: quantitative restrictions -/

/-- Source: RAR 22/1985 [anexo] art. 176 (vigor 1900-01-01). Spain may keep quantitative restrictions towards third countries on annex XIV products, within the limits set by the Council, until 31 December 1992. -/
def mayKeepAnnexXIVRestrictions (annexXIV withinCouncilLimits : Bool) (d : Date) : Bool :=
  annexXIV && withinCouncilLimits && decide (d ≤ dt 1992 12 31)

/-- Source: RAR 22/1985 [anexo] art. 176 n.º 2 (vigor 1900-01-01). The reference price mechanism applies to a product from the date its quantitative restrictions are removed (none if still in force). -/
def referencePriceApplies (liftedOn : Option Date) (d : Date) : Bool :=
  match liftedOn with
  | some l => decide (l ≤ d)
  | none => false

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 1 (vigor 1900-01-01). Spain complies when, for products not liberalised towards the Community, it keeps its restrictions towards third countries and gives them no other advantage over the Community in the quotas. -/
def art177n1Complies (notLiberalisedForCommunity keepsRestrictions grantsOtherAdvantage : Bool) : Bool :=
  !notLiberalisedForCommunity || (keepsRestrictions && !grantsOtherAdvantage)

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 2 (vigor 1900-01-01). Same towards state-trading countries, relative to the countries of Regulation 288/82, for products not yet liberalised for the latter. -/
def art177n2Complies (notLiberalisedForRegulation288 keepsRestrictions grantsOtherAdvantage : Bool) : Bool :=
  !notLiberalisedForRegulation288 || (keepsRestrictions && !grantsOtherAdvantage)

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 3 (vigor 1900-01-01). Spain may keep annex XV import quotas until 31 December 1991; for GATT members only if they were notified before accession. -/
def mayKeepAnnexXVQuota (gattMember notifiedBeforeAccession : Bool) (d : Date) : Bool :=
  decide (d ≤ dt 1991 12 31) && (!gattMember || notifiedBeforeAccession)

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 3 (vigor 1900-01-01). From 1 January 1992 imports of those products fall fully under the common liberalisation regimes. -/
def fullyLiberalised (d : Date) : Bool := decide (dt 1992 1 1 ≤ d)

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 4 (vigor 1900-01-01). A contingent at the start of a year is acceptable when it is at least the previous one plus 17% (ECU quotas) or 12% (volume quotas), the next increase being computed on the total. -/
def contingentIncreaseOk (inEcu : Bool) (prev next : Nat) : Bool :=
  decide (next * 100 ≥ prev * (100 + if inEcu then 17 else 12))

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 4 (vigor 1900-01-01). Spain must abolish the restrictions when imports in each of two consecutive years were below 90% of the annual contingents of those years. -/
def mustAbolishRestrictions (imports1 quota1 imports2 quota2 : Nat) : Bool :=
  decide (imports1 * 100 < 90 * quota1) && decide (imports2 * 100 < 90 * quota2)

/-- Source: RAR 22/1985 [anexo] art. 177 n.º 5 (vigor 1900-01-01). Spain must keep contingents towards all third countries on annex XVI products not liberalised by the Community towards third countries and still restricted towards the Community, until the annex date. -/
def mustMaintainAnnexXVIQuota (annexXVI notLiberalisedForThirdCountries restrictedForCommunity : Bool)
    (annexDate d : Date) : Bool :=
  annexXVI && notLiberalisedForThirdCountries && restrictedForCommunity && decide (d ≤ annexDate)

/-- Any acceptable contingent increase is a strict increase of a positive contingent. -/
theorem increase_strict (e : Bool) (p n : Nat) (hp : 0 < p) (h : contingentIncreaseOk e p n = true) : p < n := by
  unfold contingentIncreaseOk at h
  cases e <;> simp at h <;> omega

/-- Exactly 90% of the contingents in both years does not force abolition (the test is strictly below 90%). -/
theorem abolition_strict : mustAbolishRestrictions 90 100 90 100 = false := by decide

/-! ## Art. 178: Spain's preferential duties -/

/-- Source: RAR 22/1985 [anexo] art. 178 n.º 2 b) (vigor 1900-01-01). Share of the initial gap between the base duty and the preferential duty still charged (milli-percent); zero from 1 January 1996. -/
def sched178b : List (Date × Int) :=
  [(dt 1986 3 1, 90900), (dt 1987 1 1, 81800), (dt 1988 1 1, 72700), (dt 1989 1 1, 63600), (dt 1990 1 1, 54500),
   (dt 1991 1 1, 45400), (dt 1992 1 1, 36300), (dt 1993 1 1, 27200), (dt 1994 1 1, 18100), (dt 1995 1 1, 9000),
   (dt 1996 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 178 n.º 2 c) (vigor 1900-01-01). Derogation for fishery products: 87,5% down to 12,5%, zero from 1 January 1993. -/
def sched178c : List (Date × Int) :=
  [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000), (dt 1990 1 1, 37500),
   (dt 1991 1 1, 25000), (dt 1992 1 1, 12500), (dt 1993 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 178 n.º 2 (vigor 1900-01-01). Duty on a product of annex II of the Treaty, in units of 10⁻⁵ milli-percent: preferential duty plus the share of the gap still charged (b), or the faster fishery calendar (c). -/
def spainPreferentialDutyScaled (base pref : Int) (fishery : Bool) (d : Date) : Int :=
  pref * full + (base - pref) * (if fishery then stepAt full sched178c d else stepAt full sched178b d)

/-- Preferential duty never exceeds the base duty when base ≥ preferential, and never goes below the preferential duty. -/
theorem preferential_between (base pref : Int) (fishery : Bool) (d : Date) (h : pref ≤ base) :
    pref * full ≤ spainPreferentialDutyScaled base pref fishery d ∧
    spainPreferentialDutyScaled base pref fishery d ≤ base * full := by
  have hs : ∀ s : List (Date × Int), (∀ e ∈ s, 0 ≤ e.2 ∧ e.2 ≤ full) → 0 ≤ stepAt full s d ∧ stepAt full s d ≤ full := by
    intro s hs
    unfold stepAt
    cases hf : s.reverse.find? (fun e => decide (e.1 ≤ d)) with
    | none => simp [full]
    | some e =>
      have hm : e ∈ s := by
        have := List.mem_of_find?_eq_some hf
        simpa using this
      simpa using hs e hm
  have hb : ∀ e ∈ sched178b, 0 ≤ e.2 ∧ e.2 ≤ full := by decide
  have hc : ∀ e ∈ sched178c, 0 ≤ e.2 ∧ e.2 ≤ full := by decide
  unfold spainPreferentialDutyScaled
  have hlevel : 0 ≤ (if fishery then stepAt full sched178c d else stepAt full sched178b d) ∧
      (if fishery then stepAt full sched178c d else stepAt full sched178b d) ≤ full := by
    cases fishery
    · simpa using hs _ hb
    · simpa using hs _ hc
  generalize (if fishery then stepAt full sched178c d else stepAt full sched178b d) = L at hlevel
  have h1 := Int.mul_nonneg (Int.sub_nonneg.mpr h) hlevel.1
  have h2 := Int.mul_nonneg (Int.sub_nonneg.mpr h) (Int.sub_nonneg.mpr hlevel.2)
  have e1 : (base - pref) * (full - L) = (base - pref) * full - (base - pref) * L := Int.mul_sub _ _ _
  have e2 : (base - pref) * full = base * full - pref * full := Int.sub_mul _ _ _
  omega

/-! ## Art. 186 and 187: own resources -/

/-- Category of goods for art. 186. -/
inductive OwnResourceCategory where
  | general
  | oilseeds      -- sementes e frutos oleaginosos e derivados (Reg. 136/66/CEE)
  | fruitVeg      -- frutas e produtos hortícolas (Reg. 1035/72/CEE)
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 186 (vigor 1900-01-01). Until 31 December 1992 (1995 for oilseeds and fruit and vegetables) the own-resource customs duties are those calculated as if Spain applied the CCT and tariff preferences from accession; for fruit and vegetables only from 1 January 1990; not for the Canaries, Ceuta and Melilla. -/
def calculatedDutiesRegime (cat : OwnResourceCategory) (accession : Date) (canariesCeutaMelilla : Bool) (d : Date) : Bool :=
  !canariesCeutaMelilla && decide (accession ≤ d) &&
  match cat with
  | .general => decide (d ≤ dt 1992 12 31)
  | .oilseeds => decide (d ≤ dt 1995 12 31)
  | .fruitVeg => decide (dt 1990 1 1 ≤ d) && decide (d ≤ dt 1995 12 31)

/-- Source: RAR 22/1985 [anexo] art. 186 (vigor 1900-01-01). The total of the duties is fully due from 1 January 1993, and from 1 January 1996 for oilseeds and fruit and vegetables. -/
def totalDutiesFullyDue (cat : OwnResourceCategory) (d : Date) : Bool :=
  match cat with
  | .general => decide (dt 1993 1 1 ≤ d)
  | .oilseeds | .fruitVeg => decide (dt 1996 1 1 ≤ d)

/-- From accession the calculated regime and full liability never apply together; fruit and vegetables are outside the calculated regime before 1990. -/
theorem own_resources_exclusive (cat : OwnResourceCategory) (acc : Date) (c : Bool) (d : Date) :
    ¬ (calculatedDutiesRegime cat acc c d = true ∧ totalDutiesFullyDue cat d = true) := by
  intro ⟨h1, h2⟩
  cases cat <;>
  simp [calculatedDutiesRegime, totalDutiesFullyDue, Bool.and_eq_true, decide_eq_true_eq, le_iff, Date.key, dt] at h1 h2 <;>
  omega

/-- Source: RAR 22/1985 [anexo] art. 187 (vigor 1900-01-01). Share (milli-percent) of the VAT own resources refunded to Spain in each year: 87, 70, 55, 40, 25, 5% for 1986 to 1991; none stated afterwards. -/
def vatRefundShare (year : Nat) : Int :=
  match year with
  | 1986 => 87000
  | 1987 => 70000
  | 1988 => 55000
  | 1989 => 40000
  | 1990 => 25000
  | 1991 => 5000
  | _ => 0

/-- How the last paragraph of art. 187 treats the share financing the UK correction. -/
inductive UkShare where
  | excluded
  | refundedInFull
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 187 (vigor 1900-01-01). Refund (units of 10⁻⁵ of the money unit) of the amount paid in `year`: the yearly share applies to the amount except the part financing the UK deduction (art. 3 n.º 3 b) c) of the 1985 Decision), which the percentage does not apply to. -/
def vatRefund (reading : UkShare) (year : Nat) (paid ukShare : Int) : Int :=
  (paid - ukShare) * vatRefundShare year + (match reading with | .excluded => 0 | .refundedInFull => ukShare * full)

/-- Source: RAR 22/1985 [anexo] art. 187 (vigor 1900-01-01). The refund is made in the month following the one in which the amount was made available to the Commission. -/
def vatRefundMonth (availableY availableM : Nat) : Nat × Nat := nextMonth availableY availableM

/-- Source: RAR 22/1985 [anexo] art. 187 (vigor 1900-01-01). The VAT resources are fully due from 1 January 1986. -/
def vatFullyDue (d : Date) : Bool := decide (dt 1986 1 1 ≤ d)

/-- The yearly refund shares strictly decrease from 1986 to 1991. -/
theorem vatRefund_decreasing : ∀ y ∈ List.range' 1986 5, vatRefundShare (y + 1) < vatRefundShare y := by decide

/-- The two readings of the last paragraph differ whenever the UK share is positive. -/
theorem ukReadings_differ (year : Nat) (paid ukShare : Int) (h : 0 < ukShare) :
    vatRefund .excluded year paid ukShare < vatRefund .refundedInFull year paid ukShare := by
  unfold vatRefund full; simp; omega

/-! ## Art. 190 and 191: Portugal's duties towards the Community -/

/-- Source: RAR 22/1985 [anexo] art. 190 n.º 1 (vigor 1900-01-01). Share of the base duty charged between the Community and Portugal: 90, 80, 65, 50, 40, 30%, then two reductions of 15% each (15% in 1992, 0 in 1993). -/
def sched190 : List (Date × Int) :=
  [(dt 1986 3 1, 90000), (dt 1987 1 1, 80000), (dt 1988 1 1, 65000), (dt 1989 1 1, 50000), (dt 1990 1 1, 40000),
   (dt 1991 1 1, 30000), (dt 1992 1 1, 15000), (dt 1993 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 190 n.º 3 (vigor 1900-01-01). Rounding to the first decimal of a rate, dropping the second decimal (the input is in units of 10⁻⁵ milli-percent). -/
def truncateFirstDecimal (v : Int) : Int := v / 10000000 * 100

/-- Source: RAR 22/1985 [anexo] art. 190 n.º 2 (vigor 1900-01-01). From 1 March 1986 travellers' imports and non-commercial small consignments under the intra-member-state exemptions are duty free. -/
def exemptFromDuty (traveller smallConsignment : Bool) (d : Date) : Bool :=
  (traveller || smallConsignment) && decide (dt 1986 3 1 ≤ d)

/-- Source: RAR 22/1985 [anexo] art. 190 n.º 1 (vigor 1900-01-01). Unrounded duty, in units of 10⁻⁵ milli-percent, on imports from the Community into Portugal. -/
def communityDutyScaled (base : Int) (d : Date) : Int := base * stepAt full sched190 d

/-- Source: RAR 22/1985 [anexo] art. 190 n.ºs 1 a 3 (vigor 1900-01-01). Duty charged on imports from the Community into Portugal: zero if exempt, otherwise the calendar level rounded down to one decimal. -/
def portugueseDutyFromCommunity (base : Int) (traveller smallConsignment : Bool) (d : Date) : Int :=
  if exemptFromDuty traveller smallConsignment d then 0 else truncateFirstDecimal (communityDutyScaled base d)

/-- Source: RAR 22/1985 [anexo] art. 191 (vigor 1900-01-01). In no case may the duty applied in the Community exceed the one applied to third countries with most-favoured-nation treatment. -/
def mfnCapRespected (dutyApplied dutyMfn : Int) : Bool := decide (dutyApplied ≤ dutyMfn)

/-- The duty towards the Community falls to zero on 1 January 1993, with the 15% reductions of 1992 and 1993. -/
theorem portugal_zero_from_1993 (base : Int) (d : Date) (h : dt 1993 1 1 ≤ d) :
    portugueseDutyFromCommunity base false false d = 0 := by
  have a : decide (dt 1993 1 1 ≤ d) = true := by simpa using h
  by_cases e : exemptFromDuty false false d = true
  · simp [portugueseDutyFromCommunity, e]
  · simp [portugueseDutyFromCommunity, e, communityDutyScaled, stepAt, sched190, a, truncateFirstDecimal]

/-- Truncation never raises the rate above the exact value (the result in milli-percent times 100000 is at most the input). -/
theorem truncate_le (v : Int) : truncateFirstDecimal v * 100000 ≤ v := by
  simp only [truncateFirstDecimal]; omega

/-! ## Art. 194: Portuguese charges -/

/-- Source: RAR 22/1985 [anexo] art. 194 a) (vigor 1900-01-01). The 0,4% ad valorem charge (temporary, re-imported, drawback) is 0,2% from 1 January 1987 and zero from 1 January 1988. -/
def charge194a (d : Date) : Int := stepAt 400 [(dt 1987 1 1, 200), (dt 1988 1 1, 0)] d

/-- Source: RAR 22/1985 [anexo] art. 194 b) (vigor 1900-01-01). The 0,9% ad valorem charge on goods for consumption is 0,6% from 1 January 1989, 0,3% from 1990 and zero from 1 January 1991. -/
def charge194b (d : Date) : Int := stepAt 900 [(dt 1989 1 1, 600), (dt 1990 1 1, 300), (dt 1991 1 1, 0)] d

/-- Both charges are non-increasing at the start of each year from 1986 to 1992. -/
theorem charges_nonincreasing : ∀ y ∈ List.range' 1986 7,
    charge194a (dt (y + 1) 1 1) ≤ charge194a (dt y 1 1) ∧ charge194b (dt (y + 1) 1 1) ≤ charge194b (dt y 1 1) := by decide

/-! ## Art. 197 and 199: Portugal's tariff towards third countries -/

/-- Source: RAR 22/1985 [anexo] art. 197 n.º 1 (vigor 1900-01-01). Cumulative share (milli-percent) of the gap between the base duty and the CCT or ECSC duty that has been closed: 10% in 1986, then increments of 10, 15, 15, 10, 10, 15 (cumulative 20, 35, 50, 60, 70, 85); all from 1 January 1993. -/
def sched197cumulative : List (Date × Int) :=
  [(dt 1986 3 1, 10000), (dt 1987 1 1, 20000), (dt 1988 1 1, 35000), (dt 1989 1 1, 50000), (dt 1990 1 1, 60000),
   (dt 1991 1 1, 70000), (dt 1992 1 1, 85000), (dt 1993 1 1, 100000)]

/-- Source: RAR 22/1985 [anexo] art. 199 n.º 5 (vigor 1900-01-01). Rounding to one decimal, upwards (units of 10⁻⁵ milli-percent in, milli-percent out). -/
def roundUpFirstDecimal (v : Int) : Int := (v + 9999999) / 10000000 * 100

/-- Source: RAR 22/1985 [anexo] art. 199 n.º 5 (vigor 1900-01-01). When the Portuguese duty approaches a CCT duty below the base duty the second decimal is dropped; otherwise the next decimal up is used. -/
def roundApproach (base cct : Int) (v : Int) : Int :=
  if cct < base then truncateFirstDecimal v else roundUpFirstDecimal v

/-- Source: RAR 22/1985 [anexo] art. 197 n.º 1 (vigor 1900-01-01). Unrounded duty towards third countries at the stage of the calendar, in units of 10⁻⁵ milli-percent. -/
def thirdStageScaled (base cct : Int) (d : Date) : Int := base * full + (cct - base) * stepAt 0 sched197cumulative d

/-- Source: RAR 22/1985 [anexo] art. 197 n.ºs 1 e 2 (vigor 1900-01-01). Portugal's duty towards third countries: base duty before 1 March 1986; the CCT duty at once for aircraft products from that date; the CCT duty from 1 January 1993; from 1987 the CCT duty if within the 15% band; otherwise the stage of the calendar, rounded as in art. 199 n.º 5. -/
def portugueseThirdCountryDuty (base cct : Int) (aircraft : Bool) (d : Date) : Int :=
  if d < dt 1986 3 1 then base
  else if aircraft = true then cct
  else if dt 1993 1 1 ≤ d then cct
  else if dt 1987 1 1 ≤ d ∧ withinBandRel base cct = true then cct
  else roundApproach base cct (thirdStageScaled base cct d)

/-- Source: RAR 22/1985 [anexo] art. 199 n.º 1 (vigor 1900-01-01). For duties of different nature the two parts are added: the Portuguese base element weighted by the share not yet closed and the CCT element by the share closed (units of 10⁻⁵). -/
def mixedDutyElements (portugueseBase cctElement : Int) (closed : Int) : Int × Int :=
  (portugueseBase * (full - closed), cctElement * closed)

/-- Source: RAR 22/1985 [anexo] art. 199 n.º 3 (vigor 1900-01-01). From 1 March 1986 Portugal applies the CCT and ECSC nomenclature. -/
def appliesCctNomenclature (d : Date) : Bool := decide (dt 1986 3 1 ≤ d)

/-- Source: RAR 22/1985 [anexo] art. 199 n.º 2 (vigor 1900-01-01). When the CCT duty is changed after 1 March 1986 the Portuguese duty moves in the proportion of the stage: the change of the scaled duty is the change of the CCT duty times the share closed. -/
def dutyAfterCctChange (base newCct : Int) (d : Date) : Int := thirdStageScaled base newCct d

/-- The cumulative closing of art. 197 is the complement of the share left by art. 190 at each stage: closing the gap towards third countries and dismantling the duty towards the Community move together. -/
theorem cumulative197_complements_190 :
    ∀ d ∈ [dt 1986 3 1, dt 1987 1 1, dt 1988 1 1, dt 1989 1 1, dt 1990 1 1, dt 1991 1 1, dt 1992 1 1, dt 1993 1 1],
      stepAt 0 sched197cumulative d = full - stepAt full sched190 d := by decide

/-- Consequence: during the phase-out (before the 15% band and rounding) the duty towards the Community never exceeds the duty towards third countries, if the CCT duty is not negative. -/
theorem mfn_cap_during_phaseout (base cct : Int) (hcct : 0 ≤ cct) :
    ∀ d ∈ [dt 1986 3 1, dt 1987 1 1, dt 1988 1 1, dt 1989 1 1, dt 1990 1 1, dt 1991 1 1, dt 1992 1 1, dt 1993 1 1],
      communityDutyScaled base d ≤ thirdStageScaled base cct d := by
  have key : ∀ (c : Int), 0 ≤ c → base * (full - c) ≤ base * full + (cct - base) * c := by
    intro c hc
    simp only [full]
    have h := Int.mul_nonneg hcct hc
    have e1 : (cct - base) * c = cct * c - base * c := Int.sub_mul _ _ _
    have e2 : base * (100000 - c) = base * 100000 - base * c := Int.mul_sub _ _ _
    omega
  intro d hd
  have hc : stepAt 0 sched197cumulative d = full - stepAt full sched190 d := cumulative197_complements_190 d hd
  have h0 : 0 ≤ stepAt 0 sched197cumulative d := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  unfold communityDutyScaled thirdStageScaled
  have := key _ h0
  rw [hc] at this ⊢
  have e : full - (full - stepAt full sched190 d) = stepAt full sched190 d := by omega
  rw [e] at this
  exact this

/-- Linearity of art. 199 n.º 2: a change in the CCT duty moves the scaled Portuguese duty by that change times the share closed. -/
theorem cct_change_proportional (base cct cct' : Int) (d : Date) :
    dutyAfterCctChange base cct' d - thirdStageScaled base cct d = (cct' - cct) * stepAt 0 sched197cumulative d := by
  unfold dutyAfterCctChange thirdStageScaled
  have e1 : (cct' - base) * stepAt 0 sched197cumulative d = cct' * stepAt 0 sched197cumulative d - base * stepAt 0 sched197cumulative d := Int.sub_mul _ _ _
  have e2 : (cct - base) * stepAt 0 sched197cumulative d = cct * stepAt 0 sched197cumulative d - base * stepAt 0 sched197cumulative d := Int.sub_mul _ _ _
  have e3 : (cct' - cct) * stepAt 0 sched197cumulative d = cct' * stepAt 0 sched197cumulative d - cct * stepAt 0 sched197cumulative d := Int.sub_mul _ _ _
  omega

/-- Rounding stays between the base and the CCT duty when both have one decimal and the exact value is between them (approaching from above, then from below). -/
theorem round_between (base cct : Int) (v : Int) (hb : base % 100 = 0) (hc : cct % 100 = 0) :
    (cct < base → cct * 100000 ≤ v → v ≤ base * 100000 → cct ≤ roundApproach base cct v ∧ roundApproach base cct v ≤ base) ∧
    (base ≤ cct → base * 100000 ≤ v → v ≤ cct * 100000 → base ≤ roundApproach base cct v ∧ roundApproach base cct v ≤ cct) := by
  unfold roundApproach truncateFirstDecimal roundUpFirstDecimal
  constructor
  · intro h h1 h2
    simp only [h, if_true]; omega
  · intro h h1 h2
    have : ¬ cct < base := by omega
    simp only [this, if_false]; omega

/-- Base 20 % against CCT 10 % is in the band only under the points reading. Under the relative reading (used here) the duty on 1 January 1987 is the stage one, 18 %; under the points reading it would be the CCT duty, 10 %. -/
theorem band_changes_1987_duty :
    portugueseThirdCountryDuty 20000 10000 false (dt 1987 1 1) = 18000 ∧ withinBandPts 20000 10000 = true := by decide

/-! ## Art. 203 to 212 -/

/-- Direction of a trade flow between present member states and Portugal. -/
inductive Direction where
  | towardsPortugal
  | fromPortugal
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 203 (vigor 1900-01-01). Restrictions on exports of scrap of heading 73.03 may be kept until 31 December 1988 towards Portugal and 31 December 1990 from Portugal, if not more restrictive than towards third countries. -/
def mayKeepScrapExportRestriction (dir : Direction) (moreRestrictiveThanThirdCountries : Bool) (d : Date) : Bool :=
  !moreRestrictiveThanThirdCountries &&
  match dir with
  | .towardsPortugal => decide (d ≤ dt 1988 12 31)
  | .fromPortugal => decide (d ≤ dt 1990 12 31)

/-- Source: RAR 22/1985 [anexo] art. 204 n.º 1 (vigor 1900-01-01). Until 31 December 1988 Portugal may require prior registration, for statistics only, of products outside annex II of the EEC Treaty and of ECSC products. -/
def mayRequirePriorRegistration (inAnnexII ecsc : Bool) (d : Date) : Bool :=
  (!inAnnexII || ecsc) && decide (d ≤ dt 1988 12 31)

/-- Source: RAR 22/1985 [anexo] art. 204 n.º 2 (vigor 1900-01-01). The registration form is issued automatically within 5 working days of the application; if not issued after that period the goods may be imported or exported freely. -/
def goodsMayMoveFreely (formIssued : Bool) (workingDaysSinceApplication : Nat) : Bool :=
  formIssued || decide (workingDaysSinceApplication > 5)

/-- Source: RAR 22/1985 [anexo] art. 204 n.º 3 (vigor 1900-01-01). From accession no prior registration of the importer or exporter may be required. -/
def mayRequireOperatorRegistration (accession : Date) (d : Date) : Bool := decide (d < accession)

/-- Source: RAR 22/1985 [anexo] art. 207 (vigor 1900-01-01). Portugal may keep until 31 December 1987 quantitative restrictions on imports from other member states of the cars of protocol 18, within that protocol's quotas. -/
def mayKeepCarQuota (withinProtocolQuota : Bool) (d : Date) : Bool := withinProtocolQuota && decide (d ≤ dt 1987 12 31)

/-- Source: RAR 22/1985 [anexo] art. 209 n.ºs 1 e 2 (vigor 1900-01-01). The holder of a patent for a chemical, pharmaceutical, food or phytosanitary product, registered in a member state when no product patent was obtainable in Portugal, may block import and marketing of the product in the member states where it is patented, even if first sold in Portugal by himself or with his consent, until 3 years after Portugal introduces such patents. -/
def mayBlockImport (coveredProductKind registeredWhenNoPortuguesePatent firstSoldInPortugal : Bool)
    (portugalIntroduced : Option Date) (d : Date) : Bool :=
  let _ := firstSoldInPortugal
  coveredProductKind && registeredWhenNoPortuguesePatent &&
  match portugalIntroduced with
  | none => true
  | some t => decide (d ≤ dt (t.y + 3) t.m t.d)

/-- Source: RAR 22/1985 [anexo] art. 210 n.º 2 (vigor 1900-01-01). Until 28 February 1986 inclusive the 1972 agreement with Portugal and its protocols continue to apply to trade. -/
def agreement1972Applies (d : Date) : Bool := decide (d ≤ dt 1986 2 28)

/-- Source: RAR 22/1985 [anexo] art. 211 n.º 1 (vigor 1900-01-01). For customs valuation the customs territory is the one existing on 31 December 1985, until 31 December 1992 for industrial products and 31 December 1995 for agricultural products. -/
def customsTerritoryFrozen (agricultural : Bool) (d : Date) : Bool :=
  decide (d ≤ if agricultural then dt 1995 12 31 else dt 1992 12 31)

/-- Source: RAR 22/1985 [anexo] art. 211 n.º 2 (vigor 1900-01-01). From 1 March 1986 Portugal applies the CCT and ECSC nomenclature in intra-Community trade. -/
def appliesNomenclatureIntraCommunity (d : Date) : Bool := decide (dt 1986 3 1 ≤ d)

/-- Source: RAR 22/1985 [anexo] art. 207 (vigor 1900-01-01). Car quotas end exactly one year before the scrap restrictions towards Portugal: a derogation of art. 202 for cars cannot outlive that for scrap. -/
theorem car_quota_ends_first (d : Date) (q : Bool) (h : mayKeepCarQuota q d = true) :
    mayKeepScrapExportRestriction .towardsPortugal false d = true := by
  simp [mayKeepCarQuota, mayKeepScrapExportRestriction, Bool.and_eq_true, decide_eq_true_eq, le_iff, Date.key, dt] at h ⊢
  omega

/-- The marketing in Portugal by the holder is irrelevant to the right of art. 209. -/
theorem marketing_irrelevant (a b : Bool) (p : Option Date) (d : Date) (x y : Bool) :
    mayBlockImport a b x p d = mayBlockImport a b y p d := rfl

/-! ## Art. 216 and 217: workers -/

/-- Source: RAR 22/1985 [anexo] art. 216 n.º 1 (vigor 1900-01-01). Articles 1 to 6 of Regulation 1612/68 apply between Portugal and the other member states from 1 January 1993. -/
def regulationArts1to6Apply (d : Date) : Bool := decide (dt 1993 1 1 ≤ d)

/-- Source: RAR 22/1985 [anexo] art. 216 n.º 1 (vigor 1900-01-01). Prior authorisation for immigration to take paid work may be kept until 31 December 1992; Luxembourg and Portugal, towards each other's nationals, until 31 December 1995 for the national provisions in force at signature. -/
def mayRequirePriorAuthorisation (luxembourgPortugalPair inForceAtSignature : Bool) (d : Date) : Bool :=
  decide (d ≤ dt 1992 12 31) || (luxembourgPortugalPair && inForceAtSignature && decide (d ≤ dt 1995 12 31))

/-- Source: RAR 22/1985 [anexo] art. 217 n.ºs 1 e 2 (vigor 1900-01-01). Until 31 December 1990 family members (of an employed or self-employed worker) may take paid work: those settled before signature from accession; those settled after it after 3 years of residence, 18 months from 1 January 1989; more favourable national or bilateral rules are unaffected; after 1990 there are no such conditions. -/
def familyMayWork (settledBeforeSignature : Bool) (residenceMonths : Nat) (moreFavourableRules : Bool) (accession d : Date) : Bool :=
  decide (dt 1990 12 31 < d) || moreFavourableRules ||
  (if settledBeforeSignature then decide (accession ≤ d)
   else decide (residenceMonths ≥ (if dt 1989 1 1 ≤ d then 18 else 36)))

/-- Luxembourg-Portugal: from 1993 to 1995 the regulation applies and prior authorisation may still be required, by express derogation. -/
theorem art216_overlap :
    regulationArts1to6Apply (dt 1994 1 1) = true ∧ mayRequirePriorAuthorisation true true (dt 1994 1 1) = true ∧
    mayRequirePriorAuthorisation false true (dt 1994 1 1) = false := by decide

/-- Whoever may work with 36 months of residence may work with 18 months at the later date: the rule only becomes more permissive in time. -/
theorem family_rule_monotone (m : Nat) (acc : Date) :
    familyMayWork false m false acc (dt 1988 12 31) = true → familyMayWork false m false acc (dt 1989 1 1) = true := by
  unfold familyMayWork; simp [le_iff, lt_iff, Date.key, dt]; omega

end Law.Acts.RAR_22_1985.P004
