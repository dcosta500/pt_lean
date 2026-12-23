import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento da CMVM 2/2015 (organismos de investimento coletivo), batch 019

## Articles formalized
* 3, 4: money-market and short-term money-market funds: eligible assets (incl. the two readings of n.º 2 c)),
  full FX hedge, no shares or commodities, weighted average maturity (WAM, n.º 6-7) and weighted average life
  (WAL, n.º 8-10, with the put-option derogation), residual maturity and 397-day reset (n.º 11), daily dealing,
  name; art. 4 tightenings (397 / 60 / 120 days, short-term fund units only).
* 6, 7: bond (≥ 80 %, no ordinary shares) and equity (≥ 85 %) funds.
* 8: index funds: 75 % minimum exposure for partial replication, leverage disclosure above |100 %|, sign of the
  leverage label, adaptation/liquidation triggers and the six-month deadline.
* 13: 20 % cap on indispensable property after the first six months.
* 18: when VaR is mandatory, the VaR assumptions and the n.º 9 derogations, the 20 % / 200 % limits, the n.º 10
  adjustment (normal i.i.d. scaling), back-testing periods.
* 22: requirements of lending/repo operations, seven-day fixed-term equivalence.
* 23, 25: collateral: 100 % coverage, 20 % issuer cap, sovereign derogation (six issues, 30 %), stress tests at
  30 %, 10-business-day regularisation, cash reinvestment, identification of issuers above 20 %.
* 26: performance fee (12-month periods, positive and above-benchmark unit performance, fee on the excess).
* 28: valuation frequency, CMVM authorisation of other criteria (5 days, one equal extension, tacit approval).
* 30, 31, 32: listed / unlisted valuation (15-day rules, price criteria, amortised cost under 90 days and 0,5 %,
  firm-bid / broadcast-bid / model hierarchy, real-estate companies 12 / 6 months, fund units 3 months).
* 33: divergence of two opinions above 20 %, third valuation and the final value (relational).
* 35, 36: significant change (> 20 %) and significant works (≥ 50 %).
* 39: valuation report dates within 30 days of each other; non-compliant reports unusable.
* 41: compensation for NAV errors (0,2 % / 0,5 % cumulated, loss > 5 €), 30-day payment, 10-business-day
  disclosure, reporting deadlines of n.º 7 a)-b).
* 42 n.º 3: five-year history of valuation criteria. 44: events beyond the manager's control (5 % / 5 %).
* 50: six-year auditor rotation.

## Modelling choices and readings
* Weights and percentages: milli-percent (`Nat`, 100 % = 100000). Money in cents. Days are `Date.toDays`
  numbers; business days use `Law.Prazos.addC` over a calendar predicate (`Law.Prazos.Cal.biz`); "dias" without
  qualifier (28 n.º 8, 41 n.º 4) take a day-kind predicate as a parameter. Month periods use
  `Law.Prazos.addMonths` (CC 279 c)).
* 3 n.º 6, 8, 11: the limits "seis meses", "12 meses", "dois anos" are converted into days from the valuation
  date (`horizonDays`). `shortTerm_implies_standard` needs the 12- and 24-month spans to be at least 120 / 397
  days as hypotheses (true for every date; the six-month span is taken from `Law.Prazos.six_months_span`).
* 3 n.º 7 and 11: a fixed-rate asset is treated as resetting only at maturity (reset interval = residual life).
  n.º 10 is optional ("pode atender-se"): the WAL uses the earlier of put date and maturity when a)-c) hold.
  n.º 12 (impact of deposits and derivatives) is carried by the asset list itself.
* 3 n.º 2 c): "Instrumentos financeiros derivados, limitado a fins de cobertura de risco no caso de instrumentos
  financeiros relativos a taxas de câmbio" — reading A: any derivative, FX ones only for hedging; reading B: only
  FX hedging derivatives. `deriv_readings_differ`: they differ exactly on non-FX derivatives.
* 8 n.º 2 (75 % exposure) does not say "em valor absoluto", unlike n.º 4; read literally an inverse index fund
  with partial replication can never comply (`inverse_partial_literal_fails`), while n.º 14 b) names inverse
  leveraged funds. Since such a fund may replicate an inverse index (positive exposure to it), this is a note,
  not a finding; both readings are given.
* 18 n.º 2 c): "a 99 %" is read as exactly 99 %; n.º 9 a)/b) are alternatives ("ou"), not cumulative.
  n.º 10: VaR scales with the normal quantile and the square root of the holding period; the quantiles are not in
  the text and are parameters; the test is stated in squares to stay in integers (`varAdjustedOk`).
* 23 n.º 4 ("exclusivamente") is a global derogation for an all-sovereign collateral pool.
  `issuer_cap_empties_identification`: without the derogation no issuer exceeds 20 %, so the identification duty
  of 23 n.º 15 e) / 25 n.º 2 g) only bites under n.º 4 (coherent).
* 26: n.º 2 measures the unit value, n.º 3 the património; the fee base is the excess gain over the benchmark
  gain, in money. "Positiva relativamente ao último período" is read as a positive unit return over the period
  (not a high-water mark).
* 30 n.º 2: an instrument is "transacionado nos 15 dias que antecedem" its valuation iff its last trade is 1 to 15
  days before the valuation day (a trade on the day itself also counts).
* 31 n.º 5 c): the 0,5 % discrepancy is measured against the market value. 31 n.º 4 cites "n.os 3 a 5" of art.
  32, whose n.º 4 is revoked (vigor 2021-07-01): harmless, note.
* 41 n.º 1 a) / n.º 3: the cumulated difference is the sum of the absolute differences of unregularised errors.
* 44: price moves "iguais ou superiores a 5 %" (≥) but net subscriptions "superiores a 5 %" (>): kept as written.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `closest_pair_tie_unresolved` (depends on the reading): by 33 n.º 5 the asset is valued «pela
  média simples dos dois valores de avaliação que sejam mais próximos entre si ou pelo valor da
  terceira avaliação caso corresponda à média das anteriores». The last part resolves only the tie
  in which the third value is the midpoint (`midpoint_iff_tie`). If the first part also governs the
  case in which an original valuation is the midpoint (third value equidistant on the other side,
  e.g. 100 / 150 / 200), the two closest values are not unique and the rule admits two final values
  (125 and 175). If the first part presupposes a single closest pair, and the last part shows that a
  tie is settled by the central value, the final value would be 150 and the defect disappears. No
  paragraph says so. The RGOIC, which this regulation develops, was revoked by DL 27/2023, art. 9
  a); the DB has no act that revokes the regulation itself.

## Left out
Pure information/prospectus content (8 n.º 3, 6, 7, 12, 13; 23 n.º 5, 6, 15 a)-d); 25 n.º 1, 2 a)-e); 28 n.º 2-6;
42 n.º 1-2), the judgment criteria of 3 n.º 3 (a `highQuality` flag), 32 n.º 9 and 35 n.º 2-6.
-/

namespace Law.Acts.Regulamento_da_CMVM_2_2015.P019

open Law

/-- Percent to milli-percent. -/
def pc (n : Nat) : Nat := n * 1000

/-- `w` (milli-percent of NAV) is at most `p` %. -/
def atMost (w p : Nat) : Bool := w ≤ pc p
/-- `w` (milli-percent of NAV) is at least `p` %. -/
def atLeast (w p : Nat) : Bool := pc p ≤ w

/-! ## Articles 3 and 4: money-market funds -/

/-- Days from the valuation date `t` to the same day `k` months later (CC 279 c)). -/
def horizonDays (t : Date) (k : Nat) : Nat := (Law.Prazos.addMonths t k).toDays - t.toDays

/-- Kinds of asset relevant to 3 n.º 2. -/
inductive MMKind
  | mmiOrDeposit
  | mmfUnits (shortTermFund : Bool)
  | derivative (fx hedging : Bool)
  | other
  deriving DecidableEq, Repr

/-- The two readings of 3 n.º 2 c). -/
inductive DerivReading | anyFxHedgeOnly | onlyFxHedge
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 2 c) (vigor 1900-01-01). Admissible derivatives
under the two readings. -/
def derivAllowed : DerivReading → Bool → Bool → Bool
  | .anyFxHedgeOnly, fx, hedging => !fx || hedging
  | .onlyFxHedge, fx, hedging => fx && hedging

/-- Reading A and B differ exactly on non-FX derivatives. -/
theorem deriv_readings_differ (fx h : Bool) :
    derivAllowed .anyFxHedgeOnly fx h ≠ derivAllowed .onlyFxHedge fx h ↔ fx = false := by
  cases fx <;> cases h <;> decide

structure MMAsset where
  kind : MMKind
  /-- weight in the portfolio (any common unit) -/
  weight : Nat
  /-- days to legal maturity -/
  residualDays : Nat
  /-- days to the next rate reset (`none`: fixed rate) -/
  nextReset : Option Nat
  /-- maximum interval between resets, in days (fixed rate: residual life) -/
  resetInterval : Nat
  /-- days to the next put exercise date, if any -/
  putDays : Option Nat
  putByManager : Bool
  putLikely : Bool
  putPriceClose : Bool
  /-- n.º 3 judgment -/
  highQuality : Bool
  equityOrCommodity : Bool
  foreignCcy : Bool
  fxFullyHedged : Bool
  deriving Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Maturity used for the WAM:
time to the next rate reset for floating assets. -/
def wamMat (a : MMAsset) : Nat :=
  match a.nextReset with
  | some r => min r a.residualDays
  | none => a.residualDays

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 9-10 (vigor 1900-01-01). Maturity used for the WAL:
legal maturity, or the put date when a)-c) hold. -/
def walMat (a : MMAsset) : Nat :=
  match a.putDays with
  | some p => if a.putByManager && a.putLikely && a.putPriceClose then min p a.residualDays else a.residualDays
  | none => a.residualDays

def wSum (xs : List MMAsset) (f : MMAsset → Nat) : Nat := (xs.map fun a => a.weight * f a).sum
def totalW (xs : List MMAsset) : Nat := (xs.map (·.weight)).sum

/-- The weighted average of `f` over `xs` is at most `L` (stated without division). -/
def avgLe (xs : List MMAsset) (f : MMAsset → Nat) (L : Nat) : Bool := wSum xs f ≤ L * totalW xs

theorem avgLe_mono (xs : List MMAsset) (f : MMAsset → Nat) {L L' : Nat} (h : L ≤ L')
    (hx : avgLe xs f L = true) : avgLe xs f L' = true := by
  unfold avgLe at *
  have := Nat.mul_le_mul_right (totalW xs) h
  simp at hx ⊢; omega

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Eligible kinds; with
art. 4 n.º 1 d) for short-term funds (units of short-term MMFs only). -/
def kindOk (r : DerivReading) (shortTerm : Bool) : MMKind → Bool
  | .mmiOrDeposit => true
  | .mmfUnits st => st || !shortTerm
  | .derivative fx h => derivAllowed r fx h
  | .other => false

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 2 a), 4, 5, 11 (vigor 1900-01-01). Asset-level
conditions: high quality for MMIs and deposits, full FX hedge, no shares/commodities, residual maturity at most
two years and a reset at least every 397 days. -/
def assetOk (r : DerivReading) (t : Date) (a : MMAsset) : Bool :=
  kindOk r false a.kind && (a.kind != .mmiOrDeposit || a.highQuality) && !a.equityOrCommodity &&
  (!a.foreignCcy || a.fxFullyHedged) && a.residualDays ≤ horizonDays t 24 && a.resetInterval ≤ 397

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 4 n.º 1 a), d) (vigor 1900-01-01). Asset-level
conditions for short-term MMFs: art. 3 with residual maturity at most 397 days and short-term fund units only. -/
def assetOkShort (r : DerivReading) (a : MMAsset) : Bool :=
  kindOk r true a.kind && (a.kind != .mmiOrDeposit || a.highQuality) && !a.equityOrCommodity &&
  (!a.foreignCcy || a.fxFullyHedged) && a.residualDays ≤ 397 && a.resetInterval ≤ 397

structure MMFund where
  openEnded : Bool
  dailyDealing : Bool
  nameMM : Bool
  nameMMShort : Bool
  assets : List MMAsset

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 3 n.º 1, 6, 8, 13, 14 (vigor 1900-01-01). A standard MMF:
open-ended, WAM ≤ 6 months, WAL ≤ 12 months, daily dealing, «mercado monetário» in the name. -/
def mmFundOk (r : DerivReading) (t : Date) (f : MMFund) : Bool :=
  f.openEnded && f.dailyDealing && f.nameMM && f.assets.all (assetOk r t) &&
  avgLe f.assets wamMat (horizonDays t 6) && avgLe f.assets walMat (horizonDays t 12)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 4 n.º 1 b), c), n.º 2 (vigor 1900-01-01). A short-term MMF:
art. 3 with WAM ≤ 60 days, WAL ≤ 120 days, «mercado monetário de curto prazo» in the name. -/
def mmShortOk (r : DerivReading) (f : MMFund) : Bool :=
  f.openEnded && f.dailyDealing && f.nameMM && f.nameMMShort && f.assets.all (assetOkShort r) &&
  avgLe f.assets wamMat 60 && avgLe f.assets walMat 120

theorem kindOk_short_le (r : DerivReading) (k : MMKind) (h : kindOk r true k = true) : kindOk r false k = true := by
  cases k <;> simp_all [kindOk]

/-- Art. 4 only tightens art. 3: every compliant short-term MMF is a compliant MMF (given that 12 and 24 months
span at least 120 and 397 days; the six-month bound comes from CC 279 c)). -/
theorem shortTerm_implies_standard (r : DerivReading) (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y)
    (h12 : 120 ≤ horizonDays t 12) (h24 : 397 ≤ horizonDays t 24) (f : MMFund)
    (hf : mmShortOk r f = true) : mmFundOk r t f = true := by
  have h6 := (Law.Prazos.six_months_span t hv hy).1
  unfold mmShortOk at hf
  simp only [Bool.and_eq_true] at hf
  obtain ⟨⟨⟨⟨⟨⟨ho, hd⟩, hn⟩, _⟩, ha⟩, hwam⟩, hwal⟩ := hf
  unfold mmFundOk
  simp only [Bool.and_eq_true]
  refine ⟨⟨⟨⟨⟨ho, hd⟩, hn⟩, ?_⟩, avgLe_mono _ _ (by unfold horizonDays; omega) hwam⟩,
    avgLe_mono _ _ h12 hwal⟩
  rw [List.all_eq_true] at ha ⊢
  intro a hm
  have := ha a hm
  unfold assetOkShort at this
  unfold assetOk
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this ⊢
  obtain ⟨⟨⟨⟨⟨hk, hq⟩, he⟩, hx⟩, hr⟩, hi⟩ := this
  exact ⟨⟨⟨⟨⟨kindOk_short_le r _ hk, hq⟩, he⟩, hx⟩, by omega⟩, hi⟩

/-! ## Articles 6 and 7: bond and equity funds -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 6 n.º 1-3 (vigor 1900-01-01). Bond fund: ≥ 80 % of NAV in
bonds at all times, no ordinary shares, «obrigações» in the name. -/
def bondFundOk (bondsW nav : Nat) (holdsOrdinaryShares nameBonds : Bool) : Bool :=
  80 * nav ≤ 100 * bondsW && !holdsOrdinaryShares && nameBonds

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 7 n.º 1-2 (vigor 1900-01-01). Equity fund: ≥ 85 % of NAV in
shares at all times, «ações» in the name. -/
def equityFundOk (sharesW nav : Nat) (nameShares : Bool) : Bool :=
  85 * nav ≤ 100 * sharesW && nameShares

/-- The bond and equity categories are disjoint for any portfolio with positive NAV. -/
theorem bond_equity_exclusive (b s nav : Nat) (hn : 0 < nav) (hsum : b + s ≤ nav) (o n1 n2 : Bool) :
    ¬ (bondFundOk b nav o n1 = true ∧ equityFundOk s nav n2 = true) := by
  simp [bondFundOk, equityFundOk]; omega

/-! ## Article 8: index funds -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Partial replication requires an
exposure to the index of at least 75 % (literal reading; exposure signed, milli-percent). -/
def indexExposureOk (partialRepl : Bool) (exposure : Int) : Bool := !partialRepl || 75000 ≤ exposure

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Alternative reading: exposure in
absolute value, as in n.º 4. -/
def indexExposureOkAbs (partialRepl : Bool) (exposure : Int) : Bool :=
  !partialRepl || 75000 ≤ exposure || exposure ≤ -75000

theorem inverse_partial_literal_fails (e : Int) (h : e < 0) : indexExposureOk true e = false := by
  simp [indexExposureOk]; omega

theorem index_readings_differ (e : Int) :
    indexExposureOk true e ≠ indexExposureOkAbs true e ↔ e ≤ -75000 := by
  simp [indexExposureOk, indexExposureOkAbs]; omega

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Leverage must be identified in
the constitutive documents when |exposure| > 100 %. -/
def leverageDisclosureRequired (exposure : Int) : Bool := 100000 < exposure.natAbs

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 14 b) (vigor 1900-01-01). The name carries
«alavancado n X» or «alavancado -n X» according to the sign of the leverage, when n.º 4 applies. -/
def leverageLabelNegative (exposure : Int) : Option Bool :=
  if leverageDisclosureRequired exposure then some (decide (exposure < 0)) else none

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 10-11 (vigor 1900-01-01). When index calculation
ceases or the index breaches RGOIC arts. 167/171 (or similar), the manager adapts the policy or liquidates;
adaptation must be complete within six months of the triggering fact. -/
def adaptationDeadline (event : Date) : Date := Law.Prazos.addMonths event 6

def adaptationRequired (calcCeased breachesIndexRules otherSimilar : Bool) : Bool :=
  calcCeased || breachesIndexRules || otherSimilar

def adaptationTimely (event completed : Date) : Bool := decide (completed ≤ adaptationDeadline event)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 8 n.º 5, 8 (vigor 1900-01-01). Eligible assets (index
components, related rights and derivatives, RGOIC 169 n.º 1 assets, deposits) and settlement of listed units
(cash, or in kind if the documents allow). -/
def indexAssetOk (inIndex relatedRight derivOnIndexAsset art169Asset deposit : Bool) : Bool :=
  inIndex || relatedRight || derivOnIndexAsset || art169Asset || deposit

def indexSettlementOk (inKind docsAllowInKind : Bool) : Bool := !inKind || docsAllowInKind

/-! ## Article 13 -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 13 (vigor 1900-01-01). After the first six months of
activity, a corporate-form OIC may hold at most 20 % of NAV in property indispensable to its activity. -/
def indispensablePropertyOk (start now : Date) (propW : Nat) : Bool :=
  !(decide (Law.Prazos.addMonths start 6 < now)) || atMost propW 20

/-! ## Article 18: VaR -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). VaR approach mandatory at
least for complex strategies, exotic derivatives, or when the commitment approach is inadequate. -/
def varMandatory (complex exotic commitmentInadequate riskProfile : Bool) : Bool :=
  complex || exotic || commitmentInadequate || riskProfile

structure VarAssumptions where
  /-- days between calculations -/
  calcPeriodDays : Nat
  /-- holding period, in days -/
  holdingDays : Nat
  /-- confidence level, milli-percent -/
  confidence : Nat
  /-- length of the observation period, in days -/
  obsDays : Nat
  /-- months between updates of the historical data -/
  updateMonths : Nat

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 18 n.º 2, 9 (vigor 1900-01-01). Daily calculation, one-month
holding, 99 % confidence, at least one year of observations (shorter in exceptional volatility), quarterly update;
derogation (n.º 9): confidence in [95 %, 99 %) or a holding period shorter than one month (alternatives). -/
def varAssumptionsOk (oneMonth oneYear : Nat) (exceptionalVol : Bool) (a : VarAssumptions) : Bool :=
  a.calcPeriodDays ≤ 1 && a.updateMonths ≤ 3 && (oneYear ≤ a.obsDays || exceptionalVol) &&
  ((a.holdingDays == oneMonth && a.confidence == 99000) ||
   (a.holdingDays == oneMonth && 95000 ≤ a.confidence && a.confidence < 99000) ||
   (a.holdingDays < oneMonth && a.confidence == 99000))

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Absolute VaR ≤ 20 % of NAV;
relative VaR ≤ 200 % of the reference portfolio's VaR. -/
def varLimitOk (absolute : Bool) (var nav refVar : Nat) : Bool :=
  if absolute then 100 * var ≤ 20 * nav else 100 * var ≤ 200 * refVar

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 18 n.º 10 (vigor 1900-01-01). Absolute VaR with derogated
assumptions: the 20 % limit is scaled by `z_c / z_99` and `√(h / H)` (normal i.i.d.); stated in squares.
`z99`, `zc`: normal quantiles (parameters, not in the text); `H` one month, `h` the holding period used. -/
def varAdjustedOk (var nav z99 zc H h : Nat) : Bool :=
  (100 * var * z99) * (100 * var * z99) * H ≤ (20 * nav * zc) * (20 * nav * zc) * h

/-- With unchanged assumptions the n.º 10 test is exactly the n.º 5 a) limit. -/
theorem varAdjusted_default (var nav z H : Nat) (hz : 0 < z) (hH : 0 < H) :
    varAdjustedOk var nav z z H H = varLimitOk true var nav 0 := by
  unfold varAdjustedOk varLimitOk
  simp only [if_true]
  apply Bool.eq_iff_iff.mpr
  simp only [decide_eq_true_eq]
  constructor
  · intro h
    have h1 := Nat.le_of_mul_le_mul_right h hH
    have h2 := (Nat.mul_self_le_mul_self_iff).mp h1
    exact Nat.le_of_mul_le_mul_right h2 hz
  · intro h
    have h2 : 100 * var * z ≤ 20 * nav * z := Nat.mul_le_mul_right z h
    exact Nat.mul_le_mul_right H (Nat.mul_self_le_mul_self h2)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 18 n.º 6, 8 (vigor 1900-01-01). Back-testing at least
monthly, on a one-day horizon; AIFs may use longer periods that coincide with the NAV publication periods. -/
def backtestOk (isAIF : Bool) (testEveryMonths periodDays : Nat) (coincidesWithNavPublication : Bool) : Bool :=
  testEveryMonths ≤ 1 && (periodDays == 1 || (isAIF && coincidesWithNavPublication))

/-! ## Article 22: lending and repo -/

structure LendingOp where
  eligibleCounterparty : Bool
  inConstitutiveDocs : Bool
  standardMasterAgreement : Bool
  writtenTerms : Bool
  recallableAnyTime : Bool
  /-- fixed term in days, if any -/
  fixedTermDays : Option Nat

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 22 n.º 1-2 (vigor 1900-01-01). Requirements a)-d); the
manager must be able to recall or cancel at any time, a fixed term of at most seven days counting as such. -/
def lendingOk (o : LendingOp) : Bool :=
  o.eligibleCounterparty && o.inConstitutiveDocs && o.standardMasterAgreement && o.writtenTerms &&
  (o.recallableAnyTime || match o.fixedTermDays with | some k => k ≤ 7 | none => false)

/-! ## Articles 23 and 25: collateral -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Without a central
counterparty, collateral after haircuts must cover at least 100 % of the fair value lent, at all times. -/
def coverageOk (ccp : Bool) (collAfterHaircuts fairValueLent : Nat) : Bool :=
  ccp || fairValueLent ≤ collAfterHaircuts

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Issuer diversification: no
issuer above 20 % of NAV (exposures in milli-percent of NAV). -/
def issuerCapOk (issuerW : List Nat) : Bool := issuerW.all (atMost · 20)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Derogation: an all-sovereign
pool of at least six issues, each at most 30 % of NAV. -/
def sovereignDerogationOk (allSovereign : Bool) (issueW : List Nat) : Bool :=
  allSovereign && 6 ≤ issueW.length && issueW.all (atMost · 30)

def diversificationOk (issuerW : List Nat) (allSovereign : Bool) (issueW : List Nat) : Bool :=
  issuerCapOk issuerW || sovereignDerogationOk allSovereign issueW

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 15 d)-e) (vigor 1900-01-01). Issuers or guarantors
above 20 % of NAV must be identified in the prospectus. -/
def mustIdentify (issuerW : Nat) : Bool := pc 20 < issuerW

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 25 n.º 2 f)-g) (vigor 2021-07-01). The annual and semi-annual
reports identify the sole issuer/guarantor under art. 23 n.º 4 and every issuer above 20 % of NAV. -/
def reportMustIdentify (soleIssuer : Bool) (issuerW : Nat) : Bool := soleIssuer || mustIdentify issuerW

theorem issuer_cap_empties_identification (ws : List Nat) (h : issuerCapOk ws = true) :
    ws.all (fun w => !mustIdentify w) = true := by
  simp only [issuerCapOk, List.all_eq_true, atMost, mustIdentify, decide_eq_true_eq] at h ⊢
  intro w hw; have := h w hw; simp; omega

/-- Under the sovereign derogation a single State may stand for 180 % of NAV (six issues of 30 %). -/
theorem derogation_concentration :
    sovereignDerogationOk true [30000, 30000, 30000, 30000, 30000, 30000] = true ∧
      mustIdentify 180000 = true := by decide

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Liquidity stress tests when
collateral received reaches 30 % of NAV. -/
def stressTestRequired (collW : Nat) : Bool := atLeast collW 30

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 13-14 (vigor 1900-01-01). After enforcing the
collateral on default, a resulting breach of portfolio limits is regularised within 10 business days. -/
def regularisationDeadline (C : Law.Prazos.Cal) (enforcementDay : Nat) : Nat :=
  Law.Prazos.addC C.biz enforcementDay 10

inductive CashUse
  | deposit (onDemand : Bool) (termMonths : Nat)
  | shortTermMMF
  | highQualitySovereignBond
  | reverseRepo
  | other

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 23 n.º 9-10 (vigor 1900-01-01). Non-cash collateral cannot
be sold, reinvested or pledged; cash collateral of UCITS / securities AIFs only in the listed uses. -/
def cashUseOk (securitiesFund : Bool) : CashUse → Bool
  | .deposit od m => !securitiesFund || od || m ≤ 12
  | .shortTermMMF | .highQualitySovereignBond | .reverseRepo => true
  | .other => !securitiesFund

def nonCashCollateralUseOk (sold reinvested pledged : Bool) : Bool := !(sold || reinvested || pledged)

/-! ## Article 26: performance fee -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 26 n.º 1 c), n.º 2 (vigor 1900-01-01). The variable fee may
be charged only for periods of at least 12 months with a positive unit return above the benchmark (milli-percent),
and after it is quantified (n.º 4). -/
def perfFeeChargeable (periodMonths : Nat) (unitRet benchRet : Int) (quantified : Bool) : Bool :=
  12 ≤ periodMonths && 0 < unitRet && benchRet < unitRet && quantified

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Fee = rate × positive excess of
the NAV gain over the benchmark gain (cents × milli-percent, exact). -/
def perfFee (rate : Rate) (periodMonths : Nat) (unitRet benchRet : Int) (quantified : Bool)
    (navGain benchGain : Cents) : Int :=
  if perfFeeChargeable periodMonths unitRet benchRet quantified then scaled (max 0 (navGain - benchGain)) rate else 0

/-- Beating a falling benchmark while losing money gives no fee. -/
theorem no_fee_on_loss (rate : Rate) (m : Nat) (u b : Int) (q : Bool) (g bg : Cents) (hu : u ≤ 0) :
    perfFee rate m u b q g bg = 0 := by
  have : perfFeeChargeable m u b q = false := by
    simp [perfFeeChargeable]; intro _ h; omega
  simp [perfFee, this]

theorem perfFee_nonneg (rate : Rate) (hr : 0 ≤ rate) (m : Nat) (u b : Int) (q : Bool) (g bg : Cents) :
    0 ≤ perfFee rate m u b q g bg := by
  unfold perfFee scaled
  split
  · exact Int.mul_nonneg (by omega) hr
  · exact Int.le_refl 0

/-! ## Article 28 -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 28 n.º 1, 10 (vigor 1900-01-01). Assets valued at least as
often as the unit value is calculated and published; real estate follows arts. 34-35 instead. -/
def valuationFrequencyOk (realEstate : Bool) (valuationPeriodDays navPeriodDays : Nat) : Bool :=
  realEstate || valuationPeriodDays ≤ navPeriodDays

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 28 n.º 7-9 (vigor 1900-01-01). CMVM decides on other
valuation criteria within 5 days of the complete request (or of the additional information), extendable once by
an equal period; `c` is the kind of day counted. -/
def cmvmDeadline (c : Nat → Bool) (receipt : Nat) (extended : Bool) : Nat :=
  Law.Prazos.addC c receipt (if extended then 10 else 5)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 28 n.º 9 (vigor 1900-01-01). Without notification within the
deadline the request is deemed granted. -/
def tacitlyGranted (c : Nat → Bool) (receipt : Nat) (extended : Bool) (notified : Option Nat) : Bool :=
  match notified with
  | none => true
  | some d => cmvmDeadline c receipt extended < d

theorem extension_is_equal_period (c : Nat → Bool) (r : Nat) :
    cmvmDeadline c r true = Law.Prazos.addC c (cmvmDeadline c r false) 5 := by
  simp [cmvmDeadline, ← Law.Prazos.addC_add]

/-! ## Articles 30-32: valuation of financial instruments -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 30 n.º 1-2 (vigor 1900-01-01). Treated as traded on a
regulated market only if listed on an RGOIC 172 n.º 1 a) market and traded in the 15 days before valuation. -/
def treatedAsListed (onEligibleMarket : Bool) (daysSinceLastTrade : Nat) : Bool :=
  onEligibleMarket && daysSinceLastTrade ≤ 15

inductive ListedPrice | lastPrice | closingOrReference
  deriving DecidableEq

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 31 n.º 3-4 (vigor 1900-01-01). The management regulation
picks one of two price criteria; non-representative prices switch to art. 32 criteria, needing CMVM authorisation
for non-debt instruments. -/
def listedCriterionOk (_c : ListedPrice) (inRegulation : Bool) : Bool := inRegulation

def cmvmAuthNeeded (nonRepresentative isDebt : Bool) : Bool := nonRepresentative && !isDebt

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Amortised cost for MMIs without
embedded derivatives under 90 days to maturity, low risk, hold-to-maturity or sellable at fair value, and a
discrepancy from market value of at most 0,5 %. -/
def amortisedCostAllowed (mmi embeddedDeriv : Bool) (daysToMaturity : Nat) (lowRisk holdOrSellable : Bool)
    (amortVal marketVal : Nat) : Bool :=
  mmi && !embeddedDeriv && daysToMaturity < 90 && lowRisk && holdOrSellable &&
  (max amortVal marketVal - min amortVal marketVal) * 1000 ≤ 5 * marketVal

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 1 (vigor 2021-07-01). Reference date at most 15 days
from the unit-value calculation date. -/
def unlistedRefDateOk (refDay navDay : Nat) : Bool := max refDay navDay - min refDay navDay ≤ 15

inductive UnlistedMethod | firmBids | broadcastBidAverage | model
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 3, 5 (vigor 2021-07-01). Hierarchy: firm bids, else
average of broadcast bids, else independent models. -/
def unlistedMethod (firmBids broadcastBids : Bool) : UnlistedMethod :=
  if firmBids then .firmBids else if broadcastBids then .broadcastBidAverage else .model

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 6 a)-b) (vigor 2021-07-01). Real-estate companies:
acquisition value usable up to 12 months after acquisition; transactions usable if within the last six months. -/
def acquisitionValueUsable (acq valuation : Date) : Bool := decide (valuation ≤ Law.Prazos.addMonths acq 12)

/-- Transactions «materialmente relevantes, efetuadas nos últimos seis meses face ao momento da
avaliação». Whether one is materially relevant is a judgment (`material`).

Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 6 b) (vigor 2021-07-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def transactionUsable (material : Bool) (tx valuation : Date) : Bool :=
  material && decide (Law.Prazos.mesesAntes valuation 6 ≤ tx) && decide (tx ≤ valuation)

/-- Valuation on 31 August: a transaction of 28 February is usable, and one of the 27th is not. -/
example :
    transactionUsable true ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    transactionUsable true ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 8 (vigor 2021-07-01). Model valuation may be
outsourced if the regulation provides it and the manager defines and reviews the assumptions. -/
def outsourcingOk (inRegulation managerReviews : Bool) : Bool := inRegulation && managerReviews

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 32 n.º 10 (vigor 2021-07-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. Fund units at the last published value if
published within 3 months of the reference date, or later if the regulation so provides on
fair-value grounds. -/
def fundUnitLastValueOk (published reference : Date) (regulationProvides : Bool) : Bool :=
  decide (Law.Prazos.mesesAntes reference 3 ≤ published) || regulationProvides

/-- Reference date of 31 May: a value published on 28 February is usable, one of the 27th is not. -/
example :
    fundUnitLastValueOk ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ false = true ∧
    fundUnitLastValueOk ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ false = false := by decide

/-! ## Article 33: two opinions and a third valuation -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 33 n.º 3-4 (vigor 1900-01-01). Two opinions diverge when they
differ by more than 20 % of the lower one; they are sent to CMVM and a third valuation is made. -/
def divergent (a b : Int) : Bool := 100 * (max a b - min a b) > 20 * min a b

def dist (a b : Int) : Int := if a ≤ b then b - a else a - b

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Admissible final values
(doubled, `v2 = 2 v`): the third value if it is the mean of the first two, otherwise the mean of a pair of values
at minimal distance. -/
def finalAdmissible (a b t v2 : Int) : Prop :=
  if 2 * t = a + b then v2 = 2 * t
  else
    let m := min (dist a b) (min (dist a t) (dist b t))
    (dist a b = m ∧ v2 = a + b) ∨ (dist a t = m ∧ v2 = a + t) ∨ (dist b t = m ∧ v2 = b + t)

/-- The midpoint clause covers exactly the tie between the pairs that contain the third value. -/
theorem midpoint_iff_tie (a b t : Int) (h : a ≠ b) : dist a t = dist b t ↔ 2 * t = a + b := by
  unfold dist; split <;> split <;> omega

/-- Finding (depends on the reading): when an original valuation is the midpoint, the closest pair
is not unique and two final values qualify. There is no defect if a tie is settled by the central
value. -/
theorem closest_pair_tie_unresolved :
    divergent 100 150 = true ∧ finalAdmissible 100 150 200 250 ∧ finalAdmissible 100 150 200 350 := by
  refine ⟨by decide, ?_, ?_⟩ <;> simp [finalAdmissible, dist] <;> omega

/-! ## Articles 35, 36, 39 -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Significant change in value of
a construction project: incorporated value above 20 % of the initial estimated cost (per the measurement report). -/
def significantChange (incorporated initialCost : Nat) : Bool := 20 * initialCost < 100 * incorporated

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 36 (vigor 1900-01-01). Rehabilitation or improvement works are
significant when they represent at least 50 % of the final value of the property. -/
def significantWorks (works finalValue : Nat) : Bool := 50 * finalValue ≤ 100 * works

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 39 n.º 1, 3 (vigor 1900-01-01). Reports used for a valuation
must comply with the applicable norms and their dates may not be more than 30 days apart. -/
def reportsUsable (dates : List Nat) (allCompliant : Bool) : Bool :=
  allCompliant && dates.all (fun a => dates.all (fun b => b - a ≤ 30))

/-! ## Article 41: valuation errors -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 41 n.º 1, 3 (vigor 2021-07-01). Cumulated difference over
unregularised errors (milli-percent; `true` = regularised). -/
def cumulatedDiff (errors : List (Nat × Bool)) : Nat := ((errors.filter (fun e => !e.2)).map (·.1)).sum

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 41 n.º 1-2 (vigor 2021-07-01). Compensation is due when the
cumulated difference is at least 0,2 % (money-market funds) or 0,5 % (others) and the loss per participant
exceeds 5 €. -/
def compensationDue (moneyMarket : Bool) (cumDiff : Nat) (lossCents : Int) : Bool :=
  (if moneyMarket then 200 else 500) ≤ cumDiff && 500 < lossCents

theorem five_euro_not_enough (mm : Bool) (d : Nat) : compensationDue mm d 500 = false := by
  simp [compensationDue]

theorem mm_threshold_lower (d : Nat) (l : Int) (h : compensationDue false d l = true) :
    compensationDue true d l = true := by
  simp [compensationDue] at *; omega

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 41 n.º 4, 6 (vigor 2021-07-01). Payment within 30 days of
detection and quantification, unless CMVM sets another date; `c` is the kind of day counted. -/
def paymentDeadline (c : Nat → Bool) (detected : Nat) (cmvmDate : Option Nat) : Nat :=
  cmvmDate.getD (Law.Prazos.addC c detected 30)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 41 n.º 8 (vigor 2021-07-01). Public disclosure by the tenth
business day after detection and quantification. -/
def disclosureDeadline (C : Law.Prazos.Cal) (detected : Nat) : Nat := Law.Prazos.addC C.biz detected 10

/-- First day of the month after `m` of year `y`. -/
def firstOfNext (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 1⟩ else ⟨y, m + 1, 1⟩

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 41 n.º 7 a)-b) (vigor 2021-07-01). VaR information by the
tenth business day of the following month; turnover and SRRI information by the tenth business day after 30 April. -/
def varReportDeadline (C : Law.Prazos.Cal) (y m : Nat) : Nat :=
  Law.Prazos.addC C.biz ((firstOfNext y m).toDays - 1) 10

def annualReportDeadline (C : Law.Prazos.Cal) (y : Nat) : Nat :=
  Law.Prazos.addC C.biz (Date.toDays ⟨y, 4, 30⟩) 10

/-! ## Articles 42, 44, 50 -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 42 n.º 3 (vigor 1900-01-01). Records of valuation criteria
kept with a history of at least five years. -/
def mustStillHold (recorded now : Date) : Bool := decide (now < Law.Prazos.addMonths recorded 60)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Events beyond the manager's
control for RGOIC 151 n.º 1: daily price moves of at least 5 % (absolute), daily net subscriptions above 5 % of NAV
(absolute), or other variations recognised by CMVM. -/
def beyondControl (priceMove : Int) (netSubs : Int) (nav : Nat) (cmvmRecognised : Bool) : Bool :=
  5000 ≤ priceMove.natAbs || 5 * nav < 100 * netSubs.natAbs || cmvmRecognised

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 50 n.º 1 (vigor 1900-01-01). The auditor is rotated every
six years: tenure of at most six years. -/
def auditorTenureOk (appointed now : Date) : Bool := decide (now ≤ Law.Prazos.addMonths appointed 72)

end Law.Acts.Regulamento_da_CMVM_2_2015.P019
