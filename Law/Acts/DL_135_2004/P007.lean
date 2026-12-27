import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 135/2004 (PROHABITA) — batch 007

## Validity
DL 37/2018 art. 85 n.º 1 b) revoked DL 135/2004 from 2018-06-05 (art. 87). This module formalizes
the text before the revocation; the «vigor 2018-06-05» of the DB is the day of the revocation.
* The agreements still in force on that day lapse five years later, «sem prejuízo da
  possibilidade de conversão total ou parcial dos mesmos para o 1.º Direito» if the households meet
  the requirements of that programme (art. 85 n.º 2).
* DL 29/2018 art. 30 had already revoked arts. 23-E to 23-I from 2018-05-05. The agreements of
  direct financing with less than five years were kept for at most three years (art. 28 n.º 2).

## Articles formalized ([corpo], all vigor 2018-06-05)
3 (definitions: needy household < 3 RMNA, dependants, de facto union > 2 years, vacant dwellings, signs of
vacancy), 6 (5-year collaboration agreements, extension, new agreements), 16 (financing ceilings per purpose),
16-A (construction: 30 % / 50 %), 16-B (acquisition + rehabilitation of vacant degraded buildings, ×1,5 in ACRRU,
45 %, two-thirds subsidy), 16-C (rehabilitation cost = area × 50 % of the T5 price per m², 45 % / 40 %,
> two-thirds housing area), 18 (loans: 25 years, 30-month drawdown, 60 % subsidy), 20 (advances ≤ 40 %),
23-B (co-owner grant 20 %, + 10 for pensioners ≥ 65), 23-C (common-parts rehabilitation, loan ≤ 60 %),
23-G (direct financing 40/60 or 60/40, two-thirds or 75 % subsidy), 23-H (displaced households, 2 years,
1,25 × technical rent), 23-I (conditions, refusal), 27 (20- / 10-year special alienation regimes),
28 (sale to tenants, inflation cap, 50 % refund minus 5 points a year), 30 (second transfers, ×1,20,
60-day pre-emption), 33 (breach, resolution grounds, 60-day restitution), 38 (entry into force + 30 days).

## Modelling choices and readings
* Art. 33 n.º 3 a): «por período superior a um ano» is read from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the year ends.
* Art. 3 n.º 1 c) iii) and iv): «há mais de dois anos» is read from date to date: from the day
  after the one on which the two years end (art. 279 c)).
* Art. 33 n.º 3 e): the ground needs the sums not paid to the INH in the period it set, and also one
  of the two conditions, another use of the sums or the works not proved in time.
* Art. 33 n.º 3 e) and f): the proof is missing only after the last day of the two years or 12
  months, which passes from a Sunday or holiday to the next working day (art. 279 c), e)); a late
  proof does not undo the ground. The other reading: the last day does not move.
* Money in cents, rates in milli-percent (`Law.Common`). Ceilings "não pode exceder x % de B" are the exact
  test `amount * 100000 ≤ B * x` (`within`); nothing is rounded unless stated.
* The purposes of art. 12 are an enum named by their letters (`Fim`); art. 12 f) is revoked.
* Loan subsidies ("bonificação") are a share of `min(reference rate, contractual rate)`; shares 60 %, 2/3 and
  75 % are expressed in sixtieths (`36`, `40`, `45`) so they stay exact (`bonif60`).
* RMNA / RMMG, the HCC values, the Portaria prices, the INE inflation rates, the legal interest rate and the
  renda apoiada / renda técnica amounts are parameters. Judgment calls ("casos devidamente justificados",
  "adequado", "não imputável", INH approval) are Bool inputs. "Menor" is an input (age of majority not restated).
* Years are calendar anniversaries (`addYears`, no 29-February normalisation); months likewise (`addMonths`);
  "n dias a contar de" is `Date.addDays n` (last day of the period).
* Art. 23-B n.º 2 "acrescida de 10%": main reading +10 percentage points (30 %); multiplicative reading (22 %)
  also encoded, `condo_readings_differ`.
* Art. 23-C n.º 1 "um quarto do preço máximo ali indicado": read as ¼ of the T5 price per m² that art. 16-C
  n.º 1 cites (not ¼ of the 50 % figure).
* Art. 28 n.º 2: the refund share is clamped at 0 (literal arithmetic would go negative after the 15th year of a
  20-year regime). Inflation update per year rounds down to the cent (the article does not say).
* Art. 18 c): day-count basis (360 / 365) not stated; it is a parameter.

## Findings
None. The act is revoked (see Validity), so the two conflicts below are notes.

## Notes (not findings)
1. Art. 16 n.º 1 b) caps the loan for purpose 12 c) at 40 % of the HCC maximum values; art. 16-A caps the same
   loan, on the same base, at 50 %. Both were in force until the revocation of the act.
   `construction_loan_conflict`: any loan in (40 %, 50 %]
   is allowed by 16-A and forbidden by 16 n.º 1 b); read cumulatively, 16-A's 50 % is dead. (The grant ceilings
   30 % / 40 % nest, the stricter 30 % binds.) Depends on reading both "alínea c) do artigo 12.º" and
   "alínea c) do n.º 1 do artigo 12.º" as the same purpose (art. 12 in the DB has no numbered paragraphs).
2. Art. 16 n.º 1 d) caps grant and loan for acquisition + rehabilitation of vacant degraded buildings at 50 % of
   the Portaria price each; art. 16-B n.º 1-2 caps them at 45 % of a reference value that is 1,5 × that price in
   ACRRU areas, i.e. 67,5 %. `acrru_conflict`: in ACRRU any amount in (50 %, 67,5 %] of the price is allowed by
   16-B and forbidden by 16 d); outside ACRRU the two nest (45 % binds, `outside_acrru_nested`).
* Art. 16 n.º 1 e) and art. 20 n.º 3 refer to art. 12 f), which is revoked: dead clauses.
* Art. 16 n.º 1 c) (30 % of the per-dwelling Portaria price) and art. 16-C (45 % / 40 % of area × 50 % of the
  T5 price per m²) use different bases; both are encoded and applied cumulatively, no comparison is claimed.
* Art. 18 f) gives a 60 % subsidy; arts. 16-B n.º 3, 16-C n.º 3, 23-C n.º 3, 23-G n.º 4 give two-thirds for
  their specific financings (special rule), 23-G n.º 5 gives 75 %.
* Art. 23-G n.º 5 "referidos no número anterior" points to n.º 4 (subsidy) while the percentages are in n.º 3;
  the new values are stated, so the rule is clear. The n.º 6 deduction is applied in the n.º 5 case too.
* Art. 23-C: under n.º 2 the loan equals what co-owners bear, which is always ≥ 70 % of the total cost because
  grants are ≤ 30 % of each share (art. 23-B); so the n.º 4 cap of 60 % always cuts it
  (`condo_loan_cap_always_binds`). "Em qualquer caso" makes that explicit; noted only.
* Art. 27 a) (renda apoiada, 20 years) and b) (12 d) rehabilitation in renda apoiada, 10 years) overlap
  (`alienation_overlap`); read b) as the special rule.
* Art. 3 n.º 2 b) compares *annual* income with the *monthly* minimum wage; c) has no period; d) uses "inferior"
  (strict) while b)/c) use "não superior". Encoded literally.
* Art. 16-A/16-C n.º 4 cite "n.º 1 do artigo 12.º" and 23-A cites "n.º 2"; art. 12 in the DB is unnumbered
  (DB/consolidation artefact).

## Left out
Art. 3 n.º 1 a), b), e)–i), l)–n) and n.º 3 (pure definitions / pointer to DL 158/2006); art. 18 d), e), g), h) and
n.º 2 (free agreement, INH approval, per-project autonomy beyond a flag); art. 30 n.º 3-5 and art. 33 n.º 5
(pointers to other acts / notarial documents).
-/

namespace Law.Acts.DL_135_2004.P007

open Law

/-! ### Helpers -/

/-- Same day, `k` months later (no end-of-month normalisation). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  ⟨t.y + n / 12, n % 12 + 1, t.d⟩

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `amount ≤ r % of base`, exact (`r` in milli-percent). -/
def within (amount base : Cents) (r : Rate) : Prop := amount * 100000 ≤ base * r

instance (a b : Cents) (r : Rate) : Decidable (within a b r) := by unfold within; infer_instance

/-- Loan subsidy as `share/60` of `min(ref, contractual)`; result is 60 × the subsidy rate (milli-percent). -/
def bonif60 (share : Int) (ref contractual : Rate) : Int := share * min ref contractual

/-! ### Art. 3 — definitions -/

/-- Source: DL 135/2004 [corpo] art. 3 n.º 1 d) (vigor 2018-06-05). Needy household: RABC < 3 RMNA. -/
def carenciado (rabc rmna : Cents) : Bool := decide (rabc < 3 * rmna)

/-- Kinds of dependant (art. 3 n.º 2 a)–d)). -/
inductive DepKind | childOrWard | adultChildStudent | adultChildUnfit | ascendant
  deriving DecidableEq, Repr

structure DepInput where
  kind : DepKind
  minor : Bool
  emancipated : Bool
  age : Nat
  annualIncome : Cents
  monthlyIncome : Cents
  /-- 11.º / 12.º ano, ensino médio or superior. -/
  studying : Bool
  unfitForWork : Bool

/-- Source: DL 135/2004 [corpo] art. 3 n.º 2 (vigor 2018-06-05). Who counts as a dependant
(minors not emancipated; students ≤ 25 with annual income ≤ RMMG; unfit adults with income ≤ RMMG;
ascendants with monthly income < RMMG). -/
def isDependant (rmmg : Cents) (p : DepInput) : Bool :=
  match p.kind with
  | .childOrWard => p.minor && !p.emancipated
  | .adultChildStudent => !p.minor && decide (p.age ≤ 25) && decide (p.annualIncome ≤ rmmg) && p.studying
  | .adultChildUnfit => !p.minor && p.unfitForWork && decide (p.monthlyIncome ≤ rmmg)
  | .ascendant => decide (p.monthlyIncome < rmmg)

/-- Persons who may join the tenant's household (art. 3 n.º 1 c) i)–iv)). -/
inductive Relation
  | spouseNotSeparated | separatedOrExSpouse
  /-- `since`: first day of the de facto union -/
  | deFactoPartner (since : Date)
  | ascendant
  /-- ascendant of the de facto partner; `partnerSince`: first day of that union -/
  | ascendantOfPartner (partnerSince : Date)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 135/2004 [corpo] art. 3 n.º 1 c) (vigor 2018-06-05). Membership of the household for a person
living with the tenant (de facto union must exceed two years on `today`). -/
def householdMember (livesWith : Bool) (today : Date) : Relation → Bool
  | .spouseNotSeparated | .separatedOrExSpouse | .ascendant => livesWith
  | .deFactoPartner d | .ascendantOfPartner d =>
      livesWith && decide (Law.Prazos.addMonths d 24 < today)
  | .other => false

/-- A union since 10 January 2024: two years to the day, on 10 January 2026, are not enough; two
years and twenty days are. -/
example : householdMember true ⟨2026, 1, 10⟩ (.deFactoPartner ⟨2024, 1, 10⟩) = false ∧
    householdMember true ⟨2026, 1, 30⟩ (.deFactoPartner ⟨2024, 1, 10⟩) = true ∧
    householdMember true ⟨2026, 1, 30⟩ (.ascendantOfPartner ⟨2024, 1, 10⟩) = true := by
  decide

/-- Source: DL 135/2004 [corpo] art. 3 n.º 1 j) (vigor 2018-06-05). Vacant dwelling: unoccupied and completed by
18-11-1990, or (HCC) completed or under construction on 31-12-2003. -/
def devoluta (unoccupied hcc : Bool) (completed started : Option Date) : Bool :=
  unoccupied &&
    ((match completed with | some c => decide (c ≤ ⟨1990, 11, 18⟩) | none => false) ||
     (hcc && match started with | some s => decide (s ≤ ⟨2003, 12, 31⟩) | none => false))

/-- Source: DL 135/2004 [corpo] art. 3 n.º 4 (vigor 2018-06-05). Sign of vacancy: no utility / telecom
contracts in force, or no billing for those consumptions in the last 12 months. -/
def indicioDesocupacao (noContracts : Bool) (monthsWithoutBilling : Nat) : Bool :=
  noContracts || decide (monthsWithoutBilling ≥ 12)

/-! ### Art. 6 — collaboration agreements -/

/-- Source: DL 135/2004 [corpo] art. 6 n.º 2 (vigor 2018-06-05). Agreement runs 5 years from signature; after that
only an extension for construction / acquisition in progress, limited to what is needed for completion. -/
def agreementInForce (signed today : Date) (worksInProgress neededForCompletion extended : Bool) : Bool :=
  decide (today < addYears signed 5) || (extended && worksInProgress && neededForCompletion)

/-- Source: DL 135/2004 [corpo] art. 6 n.º 3 (vigor 2018-06-05). New agreement only if earlier obligations were
regularly met and the requirements of the decree are verified. -/
def newAgreementAllowed (priorObligationsMet requirementsMet : Bool) : Bool :=
  priorObligationsMet && requirementsMet

/-! ### Art. 16 / 16-A / 16-B / 16-C — financing ceilings -/

/-- Purposes of art. 12 (letters a)–e); f) revoked). -/
inductive Fim | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Bases for the ceilings of art. 16. -/
structure Bases where
  /-- Portaria price (art. 13 n.º 1), for the final typology (art. 16 n.º 2). -/
  portariaPrice : Cents
  /-- Maximum values of the HCC regime. -/
  hccValue : Cents

/-- Source: DL 135/2004 [corpo] art. 16 n.º 1 a)-d) e n.º 2 (vigor 2018-06-05). Ceiling (base, rate) applying to
each of grant and loan, per purpose. -/
def art16Ceiling (b : Bases) : Fim → Cents × Rate
  | .a | .b => (b.portariaPrice, 40000)
  | .c => (b.hccValue, 40000)
  | .d => (b.portariaPrice, 30000)
  | .e => (b.portariaPrice, 50000)

/-- Source: DL 135/2004 [corpo] art. 16 n.º 1 (vigor 2018-06-05). Grant and loan each within art. 16. -/
def art16Ok (b : Bases) (f : Fim) (grant loan : Cents) : Prop :=
  within grant (art16Ceiling b f).1 (art16Ceiling b f).2 ∧ within loan (art16Ceiling b f).1 (art16Ceiling b f).2

/-- Source: DL 135/2004 [corpo] art. 16 n.º 1 e) (vigor 2018-06-05). Rent grant (purpose 12 f), revoked): ≤ 40 %
of the conditioned rent (60 % for vacant dwellings), ≤ 12 years, never above the rent gap. -/
def art16eOk (condRent grant paidRent subRent : Cents) (vacant : Bool) (years : Nat) : Prop :=
  within grant condRent (if vacant then 60000 else 40000) ∧ years ≤ 12 ∧ grant ≤ paidRent - subRent

/-- Source: DL 135/2004 [corpo] art. 16-A (vigor 2018-06-05). Construction (12 c)): grant ≤ 30 %, loan ≤ 50 % of
the HCC values. -/
def art16AOk (hcc grant loan : Cents) : Prop := within grant hcc 30000 ∧ within loan hcc 50000

/-- Source: DL 135/2004 [corpo] art. 16-B n.º 1 (vigor 2018-06-05). Reference value: Portaria price, ×1,5 in ACRRU
areas (kept in tenths: returns 10 × the value). -/
def refValue16B10 (price : Cents) (acrru : Bool) : Int := if acrru then 15 * price else 10 * price

/-- Source: DL 135/2004 [corpo] art. 16-B n.º 1 e n.º 2 (vigor 2018-06-05). Financing ≤ acquisition + works and ≤
reference value; grant and loan each ≤ 45 % of the reference value. -/
def art16BOk (price acq works grant loan : Cents) (acrru : Bool) : Prop :=
  10 * (grant + loan) ≤ 10 * (acq + works) ∧ 10 * (grant + loan) ≤ refValue16B10 price acrru ∧
  grant * 100000 * 10 ≤ refValue16B10 price acrru * 45000 ∧
  loan * 100000 * 10 ≤ refValue16B10 price acrru * 45000

/-- Source: DL 135/2004 [corpo] art. 16-B n.º 3 (vigor 2018-06-05). Subsidy: two-thirds of min(ref, contractual). -/
def bonif16B (ref contractual : Rate) : Int := bonif60 40 ref contractual

/-- Source: DL 135/2004 [corpo] art. 16-C n.º 1 (vigor 2018-06-05). Maximum rehabilitation cost: gross area × 50 % of
the Portaria T5 price per m² (exact, in units of 10⁻⁵ cent). -/
def maxCost16C (area : Nat) (t5PerM2 : Cents) : Int := (area : Int) * t5PerM2 * 50000

/-- Source: DL 135/2004 [corpo] art. 16-C n.º 2 (vigor 2018-06-05). Grant ≤ 45 %, loan ≤ 40 % of the maximum cost. -/
def art16COk (area : Nat) (t5PerM2 grant loan : Cents) : Prop :=
  grant * 100000 * 100000 ≤ maxCost16C area t5PerM2 * 45000 ∧
  loan * 100000 * 100000 ≤ maxCost16C area t5PerM2 * 40000

/-- Source: DL 135/2004 [corpo] art. 16-C n.º 3 (vigor 2018-06-05). Subsidy: two-thirds of min(ref, contractual). -/
def bonif16C (ref contractual : Rate) : Int := bonif60 40 ref contractual

/-- Source: DL 135/2004 [corpo] art. 16-C n.º 4 (vigor 2018-06-05). Purpose 12 e): more than two-thirds of the gross
area for housing and accessory parts, and the works target those areas and common / external parts. -/
def art16CAccess (housingArea grossArea : Nat) (worksOnThoseAreas : Bool) : Bool :=
  decide (3 * housingArea > 2 * grossArea) && worksOnThoseAreas

/-- Note 1, not a finding (the act is revoked): for purpose 12 c) a loan in (40 %, 50 %] of the HCC
values satisfies art. 16-A and violates art. 16 n.º 1 b). -/
theorem construction_loan_conflict (b : Bases) (grant loan : Cents) (hg : within grant b.hccValue 30000)
    (hlo : b.hccValue * 40000 < loan * 100000) (hhi : loan * 100000 ≤ b.hccValue * 50000) :
    art16AOk b.hccValue grant loan ∧ ¬ art16Ok b .c grant loan := by
  refine ⟨⟨hg, hhi⟩, ?_⟩
  intro ⟨_, h⟩
  simp only [art16Ceiling, within] at h
  unfold Cents Rate at *; omega

/-- The grant ceilings nest: art. 16-A (30 %) implies art. 16 n.º 1 b) (40 %) for non-negative bases. -/
theorem construction_grant_nested (hcc grant : Cents) (h0 : 0 ≤ hcc) (h : within grant hcc 30000) :
    within grant hcc 40000 := by
  unfold within Cents Rate at *; omega

/-- Note 2, not a finding (the act is revoked): in an ACRRU area an amount in (50 %, 67,5 %] of the
price satisfies the 45 % ceiling of art. 16-B n.º 2 and violates art. 16 n.º 1 d) (purpose
12 e)). -/
theorem acrru_conflict (b : Bases) (x : Cents)
    (hlo : b.portariaPrice * 50000 < x * 100000) (hhi : x * 100000 * 10 ≤ 15 * b.portariaPrice * 45000) :
    x * 100000 * 10 ≤ refValue16B10 b.portariaPrice true * 45000 ∧ ¬ within x (art16Ceiling b .e).1 (art16Ceiling b .e).2 := by
  refine ⟨by simpa [refValue16B10] using hhi, ?_⟩
  simp only [art16Ceiling, within]; unfold Cents Rate at *; omega

/-- Outside ACRRU, the 45 % ceiling of art. 16-B implies the 50 % of art. 16 n.º 1 d). -/
theorem outside_acrru_nested (price x : Cents) (h0 : 0 ≤ price)
    (h : x * 100000 * 10 ≤ refValue16B10 price false * 45000) : within x price 50000 := by
  simp [refValue16B10, within] at *; unfold Cents Rate at *; omega

/-! ### Art. 18 — loan conditions -/

structure Loan where
  firstUse : Date
  maturity : Date
  drawdownEnd : Date
  /-- Extension of the drawdown requested with justification and authorised by the INH. -/
  extensionAuthorised : Bool

/-- Source: DL 135/2004 [corpo] art. 18 n.º 1 a) e b) (vigor 2018-06-05). Term ≤ 25 years from first use (and within
the external limit `extLimit`, Lei 42/98); drawdown ≤ 30 months unless an authorised extension, which can never
push past the maturity. -/
def loanTermsOk (l : Loan) (extLimit : Date) : Bool :=
  decide (l.maturity ≤ addYears l.firstUse 25) && decide (l.maturity ≤ extLimit) &&
  (decide (l.drawdownEnd ≤ addMonths l.firstUse 30) || l.extensionAuthorised) &&
  decide (l.drawdownEnd ≤ l.maturity)

/-- Source: DL 135/2004 [corpo] art. 18 n.º 1 c) (vigor 2018-06-05). Interest during drawdown: proportional rates,
day by day on outstanding capital (exact, units 10⁻⁵ cent / `basis`). -/
def drawdownInterestNum (capital : Cents) (rate : Rate) (days : Nat) : Int := capital * rate * days

/-- Source: DL 135/2004 [corpo] art. 18 n.º 1 f) (vigor 2018-06-05). State subsidy: 60 % of min(TRCB, contractual). -/
def bonif18 (trcb contractual : Rate) : Int := bonif60 36 trcb contractual

/-! ### Art. 20 — advances -/

/-- Source: DL 135/2004 [corpo] art. 20 n.º 1 (vigor 2018-06-05). Advance ≤ 40 % of the financing (purposes a)–e));
in acquisitions also ≤ the deposit / first payment made. -/
def advanceOk (financing advance deposit : Cents) (acquisition : Bool) : Prop :=
  within advance financing 40000 ∧ (acquisition → advance ≤ deposit)

/-- Source: DL 135/2004 [corpo] art. 20 n.º 2 (vigor 2018-06-05). Deduction from each draw, proportional to the
advance (rounded down; rounding not stated). -/
def advanceDeduction (draw advance financing : Cents) : Int := draw * advance / financing

/-! ### Art. 23-B / 23-C — co-owners in social neighbourhoods -/

/-- Source: DL 135/2004 [corpo] art. 23-B n.º 1 e n.º 2 (vigor 2018-06-05). Grant share for a co-owner: 20 % if the
household is needy; +10 points if owner ≥ 65 living only on pensions (main reading). -/
def condoRate (needy : Bool) (age : Nat) (onlyPensions : Bool) : Rate :=
  if !needy then 0 else if age ≥ 65 && onlyPensions then 30000 else 20000

/-- Alternative reading of art. 23-B n.º 2: 20 % increased by 10 % of itself (22 %). -/
def condoRateMult (needy : Bool) (age : Nat) (onlyPensions : Bool) : Rate :=
  if !needy then 0 else if age ≥ 65 && onlyPensions then 22000 else 20000

/-- Source: DL 135/2004 [corpo] art. 23-B n.º 1 (vigor 2018-06-05). Grant on the co-owner's share `qp` (exact). -/
def condoGrant (qp : Cents) (needy : Bool) (age : Nat) (onlyPensions : Bool) : Int :=
  scaled qp (condoRate needy age onlyPensions)

theorem condo_readings_differ : condoRate true 65 true ≠ condoRateMult true 65 true := by decide

/-- Source: DL 135/2004 [corpo] art. 23-C n.º 1 (vigor 2018-06-05). Maximum cost for common parts / envelope: as for
16-C, with ¼ of the T5 price per m² as reference (units 10⁻⁵ cent). -/
def maxCost23C (area : Nat) (t5PerM2 : Cents) : Int := (area : Int) * t5PerM2 * 25000

/-- Source: DL 135/2004 [corpo] art. 23-C n.º 2 e n.º 4 (vigor 2018-06-05). Loan to the municipality: what co-owners
bear (total − grants), capped at 60 % of the total cost (exact, units 10⁻⁵ cent). -/
def condoLoan (total grants : Cents) : Int := min ((total - grants) * 100000) (total * 60000)

/-- Source: DL 135/2004 [corpo] art. 23-C n.º 3 (vigor 2018-06-05). Subsidy: two-thirds of min(ref, contractual). -/
def bonif23C (ref contractual : Rate) : Int := bonif60 40 ref contractual

/-- With grants ≤ 30 % of the total (art. 23-B), what co-owners bear exceeds 60 %: the cap of art. 23-C n.º 4
always binds. -/
theorem condo_loan_cap_always_binds (total grants : Cents) (hpos : 0 < total)
    (hg : grants * 100000 ≤ total * 30000) : condoLoan total grants = total * 60000 := by
  unfold condoLoan; unfold Cents at *; omega

/-! ### Art. 23-G — direct financing for construction / rehabilitation -/

/-- Source: DL 135/2004 [corpo] art. 23-G n.º 1 e n.º 2 (vigor 2018-06-05). Eligible cost: construction ≤ HCC cost of
an adequate typology; rehabilitation ≤ the 16-C maximum (both given in cents). -/
def eligibleCost (construction : Bool) (cost hccCost max16C : Cents) : Cents :=
  min cost (if construction then hccCost else max16C)

/-- Source: DL 135/2004 [corpo] art. 23-G n.º 3, n.º 5 e n.º 6 (vigor 2018-06-05). (grant, loan) in units of 10⁻⁵
cent: 40 / 60 % of the cost net of other support; 60 / 40 % if RABC < 2 RMNA. -/
def directFinancing (cost otherSupport rabc rmna : Cents) : Int × Int :=
  let base := cost - otherSupport
  if rabc < 2 * rmna then (scaled base 60000, scaled base 40000) else (scaled base 40000, scaled base 60000)

/-- Source: DL 135/2004 [corpo] art. 23-G n.º 4 e n.º 5 (vigor 2018-06-05). Subsidy: two-thirds, or 75 % if
RABC < 2 RMNA, of min(ref, contractual) (in sixtieths). -/
def bonif23G (rabc rmna : Cents) (ref contractual : Rate) : Int :=
  if rabc < 2 * rmna then bonif60 45 ref contractual else bonif60 40 ref contractual

/-- Grant + loan always cover exactly the net cost (100 %). -/
theorem directFinancing_total (cost other rabc rmna : Cents) :
    (directFinancing cost other rabc rmna).1 + (directFinancing cost other rabc rmna).2 = (cost - other) * 100000 := by
  unfold directFinancing scaled; unfold Cents Rate at *; split <;> simp <;> omega

/-- The 2-RMNA tier lies inside the needy class (3 RMNA). -/
theorem tier_inside_needy (rabc rmna : Cents) (h0 : 0 ≤ rmna) (h : rabc < 2 * rmna) : carenciado rabc rmna = true := by
  unfold carenciado; unfold Cents at *; exact decide_eq_true (by omega)

/-- Subsidy shares: art. 18 (60 %) < two-thirds < art. 23-G n.º 5 (75 %) for positive rates. -/
theorem subsidy_order (r : Rate) (h : 0 < r) : bonif18 r r < bonif16B r r ∧ bonif16B r r < bonif23G 0 1 r r := by
  unfold Rate at *; simp [bonif18, bonif16B, bonif23G, bonif60]; omega

/-! ### Art. 23-H / 23-I — displaced households -/

inductive Lodging | rental | hotel
  deriving DecidableEq, Repr

/-- Source: DL 135/2004 [corpo] art. 23-H n.º 4 (vigor 2018-06-05). Cap on the rent / price: 1,25 × technical rent
(rental) or the value the INH deems reasonable (hotel). Returns 100 × the cap in cents. -/
def lodgingCap100 (k : Lodging) (technicalRent inhReasonable : Cents) : Int :=
  match k with
  | .rental => 125 * technicalRent
  | .hotel => 100 * inhReasonable

/-- Source: DL 135/2004 [corpo] art. 23-H n.º 1 e n.º 2 (vigor 2018-06-05). Monthly INH grant: capped rent / price
minus what the household can pay (its renda apoiada), never negative. Returns 100 × the grant in cents. -/
def displacedGrant100 (k : Lodging) (rent technicalRent inhReasonable rendaApoiada : Cents) : Int :=
  max 0 (min (100 * rent) (lodgingCap100 k technicalRent inhReasonable) - 100 * rendaApoiada)

/-- Source: DL 135/2004 [corpo] art. 23-I n.º 1 c) (vigor 2018-06-05). Duration: at most 2 years,
beyond only in exceptional cases approved by the Government member after a favourable INH opinion. -/
def durationOk (start today : Date) (exceptionalApproved inhFavourable : Bool) : Bool :=
  decide (today < addYears start 2) || (exceptionalApproved && inhFavourable)

/-- Source: DL 135/2004 [corpo] art. 23-H n.º 5 (vigor 2018-06-05). Payment is suspended while the monthly proof of
payment has not been sent. -/
def grantPayable (withinDuration proofSent : Bool) : Bool := withinDuration && proofSent

/-- Source: DL 135/2004 [corpo] art. 23-I n.º 1 a) b), n.º 2 e n.º 3 (vigor 2018-06-05). The INH may refuse if
the rent is not at zone average, the lodging is not adequate, INH / municipal housing in those conditions was
available (it must be used first), or the household refused adequate lodging. -/
def inhMayRefuse (zoneAverage adequate publicAvailable usedPublic refusedAdequate : Bool) : Bool :=
  !zoneAverage || !adequate || (publicAvailable && !usedPublic) || refusedAdequate

theorem displacedGrant_le_cap (k : Lodging) (rent tr ir ra : Cents) (hra : 0 ≤ ra) :
    displacedGrant100 k rent tr ir ra ≤ max 0 (lodgingCap100 k tr ir) := by
  unfold displacedGrant100; unfold Cents at *; omega

/-! ### Art. 27 / 28 / 30 — special alienation regime -/

inductive RegimeCase
  /-- Renda apoiada, unidades residenciais or equipamento social (art. 27 a)). -/
  | general
  /-- Dwellings rehabilitated under art. 12 d) and let in renda apoiada (art. 27 b)). -/
  | rehab12d
  deriving DecidableEq, Repr

/-- Source: DL 135/2004 [corpo] art. 27 a) e b) (vigor 2018-06-05). Duration of the special alienation regime:
20 years from acquisition / completion, or 10 years from completion of the 12 d) rehabilitation. -/
def regimeYears : RegimeCase → Nat
  | .general => 20
  | .rehab12d => 10

/-- Source: DL 135/2004 [corpo] art. 27 (vigor 2018-06-05). Whether a transfer on `t` falls inside the regime. -/
def underRegime (c : RegimeCase) (start t : Date) : Bool := decide (t < addYears start (regimeYears c))

/-- A 12 d) dwelling in renda apoiada also fits art. 27 a) wording; the two periods differ by 10 years. -/
theorem alienation_overlap : regimeYears .general = regimeYears .rehab12d + 10 := rfl

/-- One year of INE inflation update, rounded down to the cent. -/
def inflate (p : Cents) (r : Rate) : Cents := p * (100000 + r) / 100000

/-- Source: DL 135/2004 [corpo] art. 28 n.º 1 (vigor 2018-06-05). Maximum sale price to the tenant: financed value
updated by the annual inflation rates from the year after acquisition / completion. -/
def maxSalePrice (financed : Cents) (inflation : List Rate) : Cents := inflation.foldl inflate financed

/-- Source: DL 135/2004 [corpo] art. 28 n.º 2 (vigor 2018-06-05). Share of the INH grant to refund when selling in
year `k` (1-based) of the regime: 50 % up to the 5th year inclusive, then minus 5 points a year (clamped at 0). -/
def refundRate (k : Nat) : Rate := if k ≤ 5 then 50000 else max 0 (50000 - 5000 * ((k : Int) - 5))

/-- Source: DL 135/2004 [corpo] art. 28 n.º 2 e n.º 3 (vigor 2018-06-05). Refund due (exact), unless the INH waives
it because the sums go to rehabilitation of the entity's social housing. -/
def refundDue (grant : Cents) (k : Nat) (waived : Bool) : Int := if waived then 0 else scaled grant (refundRate k)

/-- Source: DL 135/2004 [corpo] art. 28 n.º 5 (vigor 2018-06-05). Resolvable-ownership sale: price fixed under
DL 167/93 (input) minus the refund that would be due (exact units). -/
def resolvablePrice (price167 grant : Cents) (k : Nat) : Int := price167 * 100000 - scaled grant (refundRate k)

theorem refund_antitone (j k : Nat) (h : j ≤ k) : refundRate k ≤ refundRate j := by
  unfold refundRate; unfold Rate; split <;> split <;> omega

theorem refund_zero_from_15 (k : Nat) (h : 15 ≤ k) : refundRate k = 0 := by
  unfold refundRate; unfold Rate; split <;> omega

/-- In the 10-year regime (art. 27 b)) the refund never drops below 25 %. -/
theorem refund_min_in_10y (k : Nat) (h : k ≤ 10) : 25000 ≤ refundRate k := by
  unfold refundRate; unfold Rate; split <;> omega

/-- Source: DL 135/2004 [corpo] art. 30 n.º 1 a) e n.º 2 (vigor 2018-06-05). Price cap on a second transfer inside the
regime: previous price × inflation × conservation coefficient ≤ 1,20 (coefficient in milli-units, 1000 = 1 when no evaluation was requested). -/
def secondTransferOk (prev price : Cents) (inflation : List Rate) (coef : Nat) : Prop :=
  coef ≤ 1200 ∧ price * 1000 ≤ maxSalePrice prev inflation * coef

/-- Source: DL 135/2004 [corpo] art. 30 n.º 1 b) (vigor 2018-06-05). Last day to exercise the pre-emption right:
60 days from receipt of the communication. -/
def preemptionDeadline (received : Date) : Date := received.addDays 60

/-! ### Art. 33 — breach -/

/-- Source: DL 135/2004 [corpo] art. 33 n.º 1 e n.º 2 (vigor 2018-06-05). Non-definitive breach lets the INH suspend
grant / subsidy; failure to update sublet rents bars new financing and cuts the grant by the CPI percentage. -/
def rentBreachGrant (grant : Cents) (cpi : Rate) : Int := grant * (100000 - cpi)

structure BreachFacts where
  /-- since when the rents are not updated, the INH regularisation deadline having passed
  (n.º 3 a)); `today` is the day it ended, or the current day while it lasts -/
  rentNotUpdatedSince : Option Date
  unpaidArt14 : Bool
  missedArt14n3 : Bool
  ineligibleAllocation : Bool
  allocationImputable : Bool
  /-- the sums waived under art. 28 n.º 3 were not paid to the INH in the period it set (e)) -/
  unpaidWaivedSums : Bool
  waivedSumsMisused : Bool
  /-- day of sale of the dwelling, and day the start of the works was proved (n.º 3 e)) -/
  saleDate : Option Date
  worksProof : Option Date
  /-- start of the registration period, and day the registrations were proved (n.º 3 f)) -/
  registrationStart : Option Date
  registrationProof : Option Date
  registrationImputable : Bool
  today : Date

/-- Source: DL 135/2004 [corpo] art. 33 n.º 3 (vigor 2018-06-05). Listed grounds for the INH to resolve the grant
contract (> 1 year, 2 years, 12 months). -/
def resolutionGround (f : BreachFacts) : Bool :=
  let unproved (start : Option Date) (months : Nat) (proof : Option Date) : Bool :=
    start.any (fun d =>
      Law.Prazos.emFalta (Law.Prazos.passaFim (Law.Prazos.addMonths d months)) f.today proof)
  f.rentNotUpdatedSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) ||
  f.unpaidArt14 || f.missedArt14n3 || (f.ineligibleAllocation && f.allocationImputable) ||
  (f.unpaidWaivedSums && (f.waivedSumsMisused || unproved f.saleDate 24 f.worksProof)) ||
  (unproved f.registrationStart 12 f.registrationProof && f.registrationImputable)

/-- Rents not updated since 10 January 2025: a ground from 11 January 2026 on. -/
example : [10, 11].map (fun d => resolutionGround ⟨some ⟨2025, 1, 10⟩, false, false, false, false,
    false, false, none, none, none, none, false, ⟨2026, 1, d⟩⟩) = [false, true] := by
  decide +kernel

/-- Sold on 10 March 2025, sums not paid: on 10 March 2027 the works may still be proved, the next
day not. -/
example : [10, 11].map (fun d => resolutionGround ⟨none, false, false, false, false, true, false,
    some ⟨2025, 3, 10⟩, none, none, none, false, ⟨2027, 3, d⟩⟩) = [false, true] := by
  decide +kernel

/-- Sums paid to the INH: neither another use nor the missing proof is a ground under e). -/
example : resolutionGround ⟨none, false, false, false, false, false, true,
    some ⟨2025, 3, 10⟩, none, none, none, false, ⟨2027, 3, 11⟩⟩ = false := by
  decide +kernel

/-- Source: DL 135/2004 [corpo] art. 33 n.º 4 (vigor 2018-06-05). Restitution deadline: 60 days from notification;
amount = sums received + legal-rate default interest since disbursement (numerator over `basis`). -/
def restitutionDeadline (notified : Date) : Date := notified.addDays 60

def restitutionNum (amount : Cents) (legalRate : Rate) (daysSinceDisbursement basis : Nat) : Int :=
  amount * 100000 * basis + amount * legalRate * daysSinceDisbursement

/-! ### Art. 38 — entry into force -/

/-- Source: DL 135/2004 [corpo] art. 38 (vigor 2018-06-05). In force 30 days after publication (DR 2004-06-03). -/
def entryIntoForce : Date := Date.addDays ⟨2004, 6, 3⟩ 30

example : entryIntoForce = ⟨2004, 7, 3⟩ := by decide

end Law.Acts.DL_135_2004.P007
