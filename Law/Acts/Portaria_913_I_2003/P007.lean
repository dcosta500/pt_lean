import Law.Common

/-!
# Portaria 913-I/2003 (CMVM continuous-supervision fees), batch 007

## Articles formalized
* art. 1 (trading platforms and data reporting services: 0,002 % of the previous month's volume within
  [1 500 €, 40 000 €]; fixed fees for APA, ARM and CTP).
* art. 2 n.ºs 1 to 5 (settlement systems, central securities depositories, central counterparties, clearing
  houses; only the highest fee when one entity has several roles; depositary-run UP systems excluded from n.º 1 b)).
* art. 3 n.ºs 1 to 5 (financial intermediaries: logistic formula within [750 €, 37 500 €], minimum fee, foreign
  branches, the n.º 4 exemption, start of liability).
* art. 4 n.ºs 1 to 8 (collective investment undertakings: per-mille rates on NAV, with floors and ceilings).
* art. 4-A (securitisation, venture-capital and social-entrepreneurship companies).
* art. 5-A (real-estate valuers: 600 € or 300 € a year depending on the previous year's valuations).
* art. 6 (individual portfolio management: 0,01 per mille within [250 €, 25 000 €]; start of liability).
* art. 6-B (issuers: quarterly fixed fees by kind of security and market capitalisation).

## Modelling choices and readings
* Money is in cents. Percentages and per-mille rates are exact fractions `num/den`; the product is floored to the
  cent (the statute does not say how to round). Bases are assumed non-negative.
* "não podendo a coleta ser inferior a L nem superior a H" is `clampFee L H`.
* Art. 2 n.º 1 b): the floor and ceiling are printed at the end of subalínea ii) but are read as applying to the
  whole alínea b) (both valuation methods), since they end with "quando se trate de sistema centralizado".
* Art. 2 n.º 4: "a taxa mais elevada" is the maximum of the fees of the roles the entity has; a role it does not
  have contributes nothing (all fees are positive, so 0 is neutral).
* Art. 3 n.º 1: the formula f(x) = N/[1 + A·b^(-(1+x)^c)] has a real exponent. It is given as a `Float` function
  for evaluation (`art3FormulaFloat`, x in euros); the legal rule takes the formula value as an input in cents.
  With t = b^(-(1+x)^c), b > 1 and x ≥ 0 give 0 < t < 1; for every such rational t the floored value is already
  inside [750 €, 37 500 €] (`art3_formula_within_caps`), so the floor and ceiling never bind (note, not a finding).
* Art. 3 n.º 4 b) allows only the auxiliary services of CVM art. 291 c), d) and g); registo e depósito is art. 291
  a) (read from the DB), so an exempt intermediary can never fall under n.º 1 and owes nothing
  (`art3_exempt_pays_nothing`). Foreign intermediaries without a branch are outside the article (n.º 3 names only
  branches).
* Art. 3 n.º 5 a) / art. 6 n.º 2 a): "final do terceiro mês posterior ao da data da concessão" is the last day of
  the third calendar month after the month of the grant.
* Art. 4: the floor and ceiling are applied per undertaking ("de cada um dos OIC"); the per-manager reading
  (clamp of the summed NAV) is also given and the two differ (`art4_readings_differ`). n.º 7: each compartment is an
  undertaking. n.º 6 says "a taxa a que se refere o número anterior", so read literally the fallback to the most
  recent NAV applies only to n.º 5; it is modelled with a scope flag (note: the text may be deliberate, since n.º 5
  funds are the ones without frequent NAV).
* Art. 5-A n.º 2: for a natural-person valuer, valuations made on behalf of a legal-person valuer are left out.
* Art. 6-B: an issuer is classified by one kind (equity, debt, other); the text does not say which tier applies to
  an issuer with both shares and bonds admitted. n.º 1 is read as Portuguese regulated markets (n.º 3 covers
  issuers with no securities on a regulated market "situado ou a funcionar em Portugal").
* Art. 1: one fee per service category; the article has no "highest fee only" rule like art. 2 n.º 4.

## Theorems
* `art1a_floor_region`, `art1a_ceiling_region`: the 1 500 € floor binds up to 75 M€ monthly volume, the 40 000 €
  ceiling from 2 000 M€.
* `art2_csd_dominates`: an entity managing a (non-excluded) CSD always pays exactly the CSD fee under n.º 4, because
  the CSD floor (45 000 €) exceeds every other ceiling.
* `art3_formula_within_caps`, `art3_exempt_pays_nothing`, `art4_readings_differ`, `art6B_mono`.

## Findings
None.

## Left out
* art. 9 (transitional rule for August–December 2003, triaged as superseded).
* Payment procedure and the other articles of the Portaria (other batches).
-/

namespace Law.Acts.Portaria_913_I_2003.P007

open Law

/-- `base · num / den`, floored to the cent. -/
def feeOn (base : Cents) (num den : Int) : Cents := base * num / den

/-- Floor `lo` and ceiling `hi` on a computed fee. -/
def clampFee (lo hi v : Cents) : Cents := max lo (min hi v)

theorem clampFee_bounds {lo hi : Cents} (v : Cents) (h : lo ≤ hi) :
    lo ≤ clampFee lo hi v ∧ clampFee lo hi v ≤ hi := by
  unfold clampFee Cents at *; omega

/-! ## Art. 1 -/

/-- Kinds of entity in art. 1. -/
inductive Art1Kind
  | tradingVenue   -- a) regulated market, MTF or OTF
  | apa            -- b) sistema de publicação autorizado
  | arm            -- c) sistema de reporte autorizado
  | ctp            -- d) sistema de prestação de informação consolidada
  deriving DecidableEq, Repr

/-- Source: Portaria 913-I/2003 [corpo] art. 1 (vigor 2017-01-01). Monthly fee: 0,002 % of the previous month's
traded volume within [1 500 €, 40 000 €] for trading venues; 1 500 €, 3 000 €, 5 000 € for APA, ARM, CTP. -/
def art1Fee : Art1Kind → Cents → Cents
  | .tradingVenue, vol => clampFee 150000 4000000 (feeOn vol 2 100000)
  | .apa, _ => 150000
  | .arm, _ => 300000
  | .ctp, _ => 500000

theorem art1a_floor_region (vol : Cents) (h0 : 0 ≤ vol) (h : vol ≤ 7500000000) :
    art1Fee .tradingVenue vol = 150000 := by
  simp only [art1Fee, clampFee, feeOn]; unfold Cents at *; omega

theorem art1a_ceiling_region (vol : Cents) (h : 200000000000 ≤ vol) :
    art1Fee .tradingVenue vol = 4000000 := by
  simp only [art1Fee, clampFee, feeOn]; unfold Cents at *; omega

/-! ## Art. 2 -/

/-- Source: Portaria 913-I/2003 [corpo] art. 2 n.º 1 a) (vigor 2017-01-01). Settlement system: 0,00019 % of the
amount settled in the previous month, within [1 500 €, 7 500 €]. -/
def settlementFee (settled : Cents) : Cents := clampFee 150000 750000 (feeOn settled 19 10000000)

/-- Source: Portaria 913-I/2003 [corpo] art. 2 n.º 1 b) (vigor 2017-01-01). Central securities depository:
0,000019 % of the integrated issues on the last day of the month (closing price, or nominal value for debt and
unlisted securities, computed by the caller), within [45 000 €, 60 000 €]. -/
def csdFee (issues : Cents) : Cents := clampFee 4500000 6000000 (feeOn issues 19 100000000)

/-- Source: Portaria 913-I/2003 [corpo] art. 2 n.º 2 (vigor 2017-01-01). Central counterparty acting in Portugal:
0,00025 % of the volume cleared in the previous month, within [1 500 €, 13 000 €]. -/
def ccpFee (cleared : Cents) : Cents := clampFee 150000 1300000 (feeOn cleared 25 10000000)

/-- Source: Portaria 913-I/2003 [corpo] art. 2 n.º 3 (vigor 2017-01-01). Clearing house acting in Portugal:
0,000025 % of the volume cleared in the previous month, within [1 500 €, 13 000 €]. -/
def clearingFee (cleared : Cents) : Cents := clampFee 150000 1300000 (feeOn cleared 25 100000000)

/-- The roles of an art. 2 entity, with the base of each role it has. -/
structure Art2Entity where
  settlement : Option Cents
  csd : Option Cents
  ccp : Option Cents
  clearing : Option Cents
  /-- n.º 5: the CSD is a centralised system of units of participation run by the depositary. -/
  csdIsDepositaryUP : Bool

def optFee (o : Option Cents) (f : Cents → Cents) : Cents :=
  match o with
  | some b => f b
  | none => 0

/-- Source: Portaria 913-I/2003 [corpo] art. 2 n.ºs 4, 5 (vigor 2017-01-01). An entity with several roles pays
only the highest fee; n.º 1 b) does not apply to UP systems run by depositaries. -/
def art2Payable (e : Art2Entity) : Cents :=
  let csd := if e.csdIsDepositaryUP then 0 else optFee e.csd csdFee
  max (max (optFee e.settlement settlementFee) csd)
      (max (optFee e.ccp ccpFee) (optFee e.clearing clearingFee))

theorem art2_csd_dominates (e : Art2Entity) (b : Cents) (hc : e.csd = some b)
    (hx : e.csdIsDepositaryUP = false) : art2Payable e = csdFee b := by
  have hcsd := (clampFee_bounds (feeOn b 19 100000000) (by decide : (4500000 : Int) ≤ 6000000)).1
  have h1 : optFee e.settlement settlementFee ≤ 750000 := by
    cases e.settlement <;> simp only [optFee, settlementFee, clampFee] <;> unfold Cents at * <;> omega
  have h2 : optFee e.ccp ccpFee ≤ 1300000 := by
    cases e.ccp <;> simp only [optFee, ccpFee, clampFee] <;> unfold Cents at * <;> omega
  have h3 : optFee e.clearing clearingFee ≤ 1300000 := by
    cases e.clearing <;> simp only [optFee, clearingFee, clampFee] <;> unfold Cents at * <;> omega
  simp only [art2Payable, hc, hx, optFee, csdFee] at *
  simp only [Bool.false_eq_true, if_false]
  unfold Cents at *
  omega

/-! ## Art. 3 -/

/-- Source: DL 486/1999 [anexo] art. 291 a) (vigor 2022-01-01). Registo e depósito de instrumentos financeiros is
the auxiliary service of alínea a) of CVM art. 291. -/
def registoDepositoLetter : Char := 'a'

/-- Authorisations of a financial intermediary. -/
structure Activities where
  mtf : Bool
  otf : Bool
  portfolioMgmt : Bool
  advice : Bool
  rto : Bool
  /-- Any other investment service or activity. -/
  otherInvestment : Bool
  /-- Letters of CVM art. 291 for the auxiliary services it may provide. -/
  auxiliary : List Char

/-- Source: Portaria 913-I/2003 [corpo] art. 3 n.º 4 (vigor 2022-02-01). Exempt from n.ºs 2 and 3: only one or more
of MTF, OTF, portfolio management, investment advice (optionally with RTO), and no auxiliary service other than
CVM art. 291 c), d), g). -/
def art3Exempt (a : Activities) : Bool :=
  (a.mtf || a.otf || a.portfolioMgmt || a.advice) && !a.otherInvestment &&
    a.auxiliary.all (fun l => l == 'c' || l == 'd' || l == 'g')

inductive Presence
  | domestic
  | branch     -- foreign intermediary acting through a branch in Portugal (n.º 3)
  | noBranch
  deriving DecidableEq, Repr

structure Intermediary where
  presence : Presence
  acts : Activities
  /-- x: securities registered or deposited on the last day of the month. -/
  holdings : Cents

def habilitatedRegisto (i : Intermediary) : Bool := i.acts.auxiliary.contains registoDepositoLetter

/-- Source: Portaria 913-I/2003 [corpo] art. 3 n.º 1 (vigor 2022-02-01). Formula
f(x) = N/[1 + A·b^(-(1+x)^c)], A = 49, N = 37 500, b = 1,0000011, c = 0,6975 (x and result in euros, real
arithmetic, evaluated in `Float`). -/
def art3FormulaFloat (x : Float) : Float :=
  37500 / (1 + 49 * Float.pow 1.0000011 (-(Float.pow (1 + x) 0.6975)))

/-- Source: Portaria 913-I/2003 [corpo] art. 3 n.ºs 1 to 4 (vigor 2022-02-01). Monthly fee: formula value
(`formula`, in cents, an input) within [750 €, 37 500 €] for intermediaries with registo e depósito and holdings;
750 € for those without the service or without holdings (n.º 2); foreign branches likewise (n.º 3); nothing for
n.º 4-exempt intermediaries under n.ºs 2 and 3. -/
def art3Fee (formula : Cents → Cents) (i : Intermediary) : Cents :=
  if i.presence = .noBranch then 0
  else if habilitatedRegisto i && decide (0 < i.holdings) then clampFee 75000 3750000 (formula i.holdings)
  else if art3Exempt i.acts then 0
  else 75000

theorem art3_exempt_pays_nothing (formula : Cents → Cents) (i : Intermediary)
    (h : art3Exempt i.acts = true) : art3Fee formula i = 0 := by
  have hreg : habilitatedRegisto i = false := by
    simp only [art3Exempt, Bool.and_eq_true, List.all_eq_true] at h
    simp only [habilitatedRegisto, registoDepositoLetter]
    cases hc : i.acts.auxiliary.contains 'a' with
    | false => rfl
    | true =>
      have hm : 'a' ∈ i.acts.auxiliary := by simpa using hc
      have := h.2 'a' hm
      simp at this
  unfold art3Fee
  simp [hreg, h]

/-- The formula with t = b^(-(1+x)^c) = p/q, 0 < p < q, in cents: N·q/(q + A·p). -/
def art3FormulaAt (p q : Int) : Cents := 3750000 * q / (q + 49 * p)

/-- For every t in (0, 1) the formula already lies in [750 €, 37 500 €): the caps of n.º 1 never bind. -/
theorem art3_formula_within_caps (p q : Int) (hp : 0 < p) (hpq : p < q) :
    75000 ≤ art3FormulaAt p q ∧ art3FormulaAt p q < 3750000 ∧
      clampFee 75000 3750000 (art3FormulaAt p q) = art3FormulaAt p q := by
  have hd : 0 < q + 49 * p := by omega
  have h1 : 75000 ≤ art3FormulaAt p q := by
    unfold art3FormulaAt
    rw [Int.le_ediv_iff_mul_le hd]; rw [Int.mul_add]; omega
  have h2 : art3FormulaAt p q < 3750000 := by
    unfold art3FormulaAt
    rw [Int.ediv_lt_iff_lt_mul hd]; omega
  refine ⟨h1, h2, ?_⟩
  unfold clampFee Cents at *; omega

/-- Last day of the third calendar month after the month of `t`. -/
def endOfThirdMonthAfter (t : Date) : Date :=
  let m' := t.m + 3
  let y := t.y + (m' - 1) / 12
  let m := (m' - 1) % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Portaria 913-I/2003 [corpo] art. 3 n.º 5 (vigor 2022-02-01). Liability starts at the end of the third
month after the grant of authorisation or registration (a), or at habilitation when it results from converting
earlier permissions of a pre-existing entity (b). -/
def art3LiabilityStart (grant habilitation : Date) (conversion : Bool) : Date :=
  if conversion then habilitation else endOfThirdMonthAfter grant

/-- Source: Portaria 913-I/2003 [corpo] art. 3 n.º 5 (vigor 2022-02-01). The fee is due on date `t`. -/
def art3Due (grant habilitation : Date) (conversion : Bool) (t : Date) : Prop :=
  art3LiabilityStart grant habilitation conversion ≤ t

example : endOfThirdMonthAfter ⟨2023, 11, 15⟩ = ⟨2024, 2, 29⟩ := by decide

/-! ## Art. 4 -/

inductive OicKind
  | ucits            -- n.º 1
  | aif              -- n.º 2
  | moneyMarket      -- n.º 3
  | securitisation   -- n.º 4 (semestral)
  | ventureCapital   -- n.º 5 (semestral)
  deriving DecidableEq, Repr

/-- Source: Portaria 913-I/2003 [corpo] art. 4 n.ºs 1 to 5 (vigor 2017-01-01). Fee for one undertaking (or
compartment, n.º 7) on its NAV: 0,012 ‰ [100 €, 12 500 €]; 0,026 ‰ [200 €, 20 000 €]; 0,0067 ‰ [100 €, 12 500 €]
monthly; 0,0402 ‰ and 0,072 ‰ [600 €, 60 000 €] half-yearly. -/
def art4Fee : OicKind → Cents → Cents
  | .ucits, v => clampFee 10000 1250000 (feeOn v 12 1000000)
  | .aif, v => clampFee 20000 2000000 (feeOn v 26 1000000)
  | .moneyMarket, v => clampFee 10000 1250000 (feeOn v 67 10000000)
  | .securitisation, v => clampFee 60000 6000000 (feeOn v 402 10000000)
  | .ventureCapital, v => clampFee 60000 6000000 (feeOn v 72 1000000)

/-- Source: Portaria 913-I/2003 [corpo] art. 4 n.º 6 (vigor 2017-01-01). NAV used: the one of the last day of the
period if computed, else the most recent earlier one; read literally only for n.º 5 ("número anterior") unless
`wideScope`. `none` means the article gives no base. -/
def art4Base (k : OicKind) (wideScope : Bool) (navLastDay mostRecent : Option Cents) : Option Cents :=
  match navLastDay with
  | some v => some v
  | none => if k = .ventureCapital || wideScope then mostRecent else none

/-- Source: Portaria 913-I/2003 [corpo] art. 4 n.ºs 1 to 5, 7, 8 (vigor 2017-01-01). Per-undertaking reading:
total due by a manager (domestic, or third-country manager for funds set up and managed in Portugal). -/
def art4ManagerTotal (k : OicKind) (navs : List Cents) : Cents := (navs.map (art4Fee k)).sum

/-- Alternative reading: floor and ceiling on the manager's total NAV. -/
def art4ManagerPooled (k : OicKind) (navs : List Cents) : Cents := art4Fee k navs.sum

theorem art4_readings_differ :
    art4ManagerTotal .ucits [0, 0] = 20000 ∧ art4ManagerPooled .ucits [0, 0] = 10000 := by decide

/-! ## Art. 4-A -/

inductive Art4AKind
  | securitisationCo
  | ventureCapitalCo
  | socialEntrepreneurshipCo
  deriving DecidableEq, Repr

/-- Source: Portaria 913-I/2003 [corpo] art. 4-A (vigor 2017-01-01). Half-yearly fee: 0,0402 ‰ of outstanding
securitisation bonds, 0,072 ‰ of venture-capital or social-entrepreneurship holdings, within [600 €, 60 000 €];
without holdings, the minimum (n.º 2). -/
def art4AFee : Art4AKind → Cents → Cents
  | .securitisationCo, v => clampFee 60000 6000000 (feeOn v 402 10000000)
  | .ventureCapitalCo, v => if v = 0 then 60000 else clampFee 60000 6000000 (feeOn v 72 1000000)
  | .socialEntrepreneurshipCo, v => if v = 0 then 60000 else clampFee 60000 6000000 (feeOn v 72 1000000)

/-! ## Art. 5-A -/

structure Valuation where
  value : Cents
  onBehalfOfLegalPersonValuer : Bool

/-- Source: Portaria 913-I/2003 [corpo] art. 5-A n.º 2 (vigor 2017-01-01). Total of the previous year's valuations;
for a natural person, those made on behalf of a legal-person valuer are excluded. -/
def art5ATotal (naturalPerson : Bool) (vs : List Valuation) : Cents :=
  ((vs.filter (fun v => !(naturalPerson && v.onBehalfOfLegalPersonValuer))).map (·.value)).sum

/-- Source: Portaria 913-I/2003 [corpo] art. 5-A n.º 1 (vigor 2017-01-01). Annual fee: 600 € above 20 000 000 €
of valuations in the previous year, 300 € otherwise. -/
def art5AFee (naturalPerson : Bool) (vs : List Valuation) : Cents :=
  if art5ATotal naturalPerson vs > 2000000000 then 60000 else 30000

/-! ## Art. 6 -/

/-- Source: Portaria 913-I/2003 [corpo] art. 6 n.º 1 (vigor 2022-02-01). Monthly fee: 0,01 ‰ of assets under
individual portfolio management on the last day of the month, within [250 €, 25 000 €]. -/
def art6Fee (managed : Cents) : Cents := clampFee 25000 2500000 (feeOn managed 1 100000)

/-- Source: Portaria 913-I/2003 [corpo] art. 6 n.º 2 (vigor 2022-02-01). Liability starts at the end of the third
month after the grant (a), or at habilitation for conversions of earlier permissions (b). -/
def art6LiabilityStart (grant habilitation : Date) (conversion : Bool) : Date :=
  if conversion then habilitation else endOfThirdMonthAfter grant

/-! ## Art. 6-B -/

inductive SecurityKind
  | equity
  | debt
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 913-I/2003 [corpo] art. 6-B n.º 1 (vigor 2017-01-01). Quarterly fee for issuers on a regulated
market: equity 1 500 € (≤ 500 M€), 3 000 € (≤ 1 000 M€), 5 000 €; debt 750 € (≤ 100 M€), 1 500 € (≤ 1 000 M€),
2 500 €; other securities 1 500 €. -/
def art6BFee : SecurityKind → Cents → Cents
  | .equity, cap =>
      if cap ≤ 50000000000 then 150000 else if cap ≤ 100000000000 then 300000 else 500000
  | .debt, cap =>
      if cap ≤ 10000000000 then 75000 else if cap ≤ 100000000000 then 150000 else 250000
  | .other, _ => 150000

/-- Source: Portaria 913-I/2003 [corpo] art. 6-B n.º 2 (vigor 2017-01-01). Quarterly fee for issuers on an MTF or
OTF: 250 €. -/
def art6BMtfFee : Cents := 25000

/-- Source: Portaria 913-I/2003 [corpo] art. 6-B n.º 3 (vigor 2017-01-01). Quarterly fee for issuers that chose the
CMVM as competent authority and have no securities on a regulated market in Portugal: 500 €. -/
def art6BHomeStateFee (choseCmvm admittedOnPtRegulatedMarket : Bool) : Cents :=
  if choseCmvm && !admittedOnPtRegulatedMarket then 50000 else 0

theorem art6B_mono (k : SecurityKind) (c₁ c₂ : Cents) (h : c₁ ≤ c₂) :
    art6BFee k c₁ ≤ art6BFee k c₂ := by
  cases k <;> simp only [art6BFee]
  · by_cases a1 : c₁ ≤ 50000000000 <;> by_cases a2 : c₁ ≤ 100000000000 <;>
      by_cases b1 : c₂ ≤ 50000000000 <;> by_cases b2 : c₂ ≤ 100000000000 <;>
      simp only [a1, a2, b1, b2, if_true, if_false] <;> unfold Cents at * <;> omega
  · by_cases a1 : c₁ ≤ 10000000000 <;> by_cases a2 : c₁ ≤ 100000000000 <;>
      by_cases b1 : c₂ ≤ 10000000000 <;> by_cases b2 : c₂ ≤ 100000000000 <;>
      simp only [a1, a2, b1, b2, if_true, if_false] <;> unfold Cents at * <;> omega
  · exact Int.le_refl _

end Law.Acts.Portaria_913_I_2003.P007
