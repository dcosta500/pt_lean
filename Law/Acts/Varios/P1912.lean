import Law.Common
import Law.Idades.Ages

/-!
# Varios batch 1912: DL 502/1999 arts. 6, 8, 11, 17, 28, 31, 33; DL 229/2000 arts. 2, 5, 6;
# DL 148/2003 arts. 4, 5, 6; DL 134/2005 arts. 3, 7, 7-A, 14; DL 55/2006 art. 4;
# DL 181/2006 arts. 2, 3, 6, 7, 9

## Articles formalized
* DL 502/1999 (housing and construction cooperatives): art. 6 (minimum capital entry 100 €), art. 8 (admission
  conditioned only on programmes, waiting list in order, at most three consecutive years), art. 11 (legal
  certification of accounts: two of three limits exceeded in two consecutive years), art. 17 (cost of a dwelling,
  construction fund ≤ 10 %), art. 28 (sale after full payment, 30-year preference, valuation formula, INH as
  subsidiary holder), art. 31 (aid may depend on ≥ 100 members), art. 33 (entry into force).
* DL 229/2000 (Tróia casino concession): art. 2 (term, 120-day signature deadline), art. 5 (10 / 12,5 / 15 %
  contrapartida, threshold, five-year and 18-month deadlines), art. 6 (distribution of the contrapartida, 30-day due).
* DL 148/2003 (financial transparency): art. 4 (exclusions), art. 5 (six-month sending, five-year retention),
  art. 6 (disclosure items, extra disclosure above 250 M€ with ≥ 50 % manufacturing).
* DL 134/2005 (MNSRM sale outside pharmacies): art. 3 (no sale under 16), art. 7 (three coima tiers, negligence and
  attempt, suspension 1–6 months, forfeiture), art. 7-A (relevant turnover), art. 14 (entry into force).
* DL 55/2006 art. 4 (contribution rate 23,08 % = 12,08 % + 11 %, bonification time included).
* DL 181/2006: art. 2 (organic compound, VOC, VOC content), art. 3 (conditions for placing on the market,
  exemptions, 12-month sell-off), art. 6 (90-day control programme), art. 7 (reports: 18 months, then every five
  years; inspection results by 31 March), art. 9 n.º 2 (publicity when the coima exceeds half the maximum).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Products `amount * rate` are kept exact (units of 10⁻⁵ cent) and
  compared without dividing. Escudo amounts of DL 229/2000 are kept in the statute's units (escudos at the stated
  base year); their index updates (art. 5 n.º 3, art. 6 n.º 1 a)) are parameters.
* "N dias após / a contar de" a date: last day = date + N (`Date.addDays`). Months/years are calendar months,
  clamped to the month's last day.
* DL 502/1999 art. 28: Cc and Vt are inputs in thousandths, area in hundredths of m², prices in cents/m². The
  formula is evaluated exactly in units of 10⁻¹¹ cent. The 30-year window counts from the first delivery,
  inclusive of the anniversary day. The preference of n.º 4 (statutory, no State support) has no time limit in the
  text and is not given one. "No prazo fixado" (n.º 5): DL 502/1999 fixes no period for the cooperative's exercise
  (searched in this session); whether it exercised in time is an input.
* DL 229/2000 art. 5: "ano da concessão" k; years 11–15 are the 3.º quinquénio, years ≥ 16 the 4.º. The revenue
  test is made once, at the start of the 3.º quinquénio, in 1997 prices (an input).
* DL 229/2000 art. 6 n.º 1 a): "até 8 %" is read as 8 % of gross revenue reduced by the two caps (whatever the caps
  cut goes to IFT under c)), floored at 0.
* DL 148/2003 art. 4 n.º 1 b): turnover "inferior a" 40 M€ (strict) but balance "máximo de" 800 M€ (≤), in each of
  the two prior exercises.
* DL 134/2005 art. 7: the coima frame of each tier is [2 000 €, min(p % × turnover, cap)]. Art. 7-A n.º 4: with a
  short period or a first exercise, only the fixed bounds apply (`relevantTurnover = none`).
* DL 181/2006 art. 2 l): g/l = mg/ml, so "teor ≤ limite" is `massMg − reactingMg ≤ limit × volMl`. Boiling point
  in tenths of °C (at 101,3 kPa). Annex I/II (product list, dates, limits) are parameters. Art. 3 n.º 1: the
  requirements apply to placements on or after the annex II date ("após as datas" read as "from").
* DL 181/2006 art. 6: the decree's entry-into-force date is not in this batch: a parameter.

## Findings
* DL 134/2005 [corpo] art. 7 n.ºs 1–3 (depends on the reading): «coima entre (euro) 2 000 e 30 % do
  volume de negócios do responsável ou (euro) 100 000, consoante o que for inferior» (10 %/75 000
  and 5 %/40 000 in n.ºs 2 and 3).
  - If «consoante o que for inferior» governs only the maximum and the minimum stays at 2 000 €, a
    turnover below 6 666,67 €, 20 000 € and 40 000 € respectively puts the maximum below the minimum
    and no coima is possible (`coima_frame_empty_small_turnover`, instances `n1_empty_below_6666`,
    `n3_empty_at_39999`). Art. 7-A n.º 4 keeps only the fixed bounds for a short period or a first
    exercise, so a first-year seller with zero turnover can be fined up to 100 000 € while a seller
    with a full year of 6 000 € turnover cannot be fined at all
    (`first_exercise_vs_small_turnover`).
  - If the minimum of 2 000 € is due even when the percentage falls below it, or the minimum comes
    down with the percentage, the frame is never empty and the defect disappears.
  - `coimaAllowed` encodes the first reading; no definition encodes the second.

## Notes (not findings)
* DL 229/2000 art. 6 n.º 1 refers to «a alínea f) do n.º 1 da cláusula anterior»; art. 5 n.º 1 (as amended, vigor
  2005-04-26) has alíneas a) to e), the contrapartida being d). The intent is unambiguous (and the word "cláusula"
  shows the text was copied from the contract); encoded as d).
* DL 229/2000 art. 6 n.º 1 a): the cap "450 000 000$00" is redundant beside "nem a diferença entre tal montante e o
  somatório das reservas" whenever reserves are non-negative (`municipal_cap_redundant`).
* DL 148/2003 art. 6 n.º 2: every non-credit public firm subject to the extra disclosure is outside the art. 4
  n.º 1 b) exclusion (`extra_disclosure_not_excluded`), so the two articles do not collide.
* DL 502/1999 art. 6 "sem prejuízo do n.º 2 do artigo 19.º do Código Cooperativo" and art. 31 "sem prejuízo do
  artigo 32.º" are not modelled (not read).

## Left out / triaged
* DL 99/2001 art. 11 (allocation of school property; organisational) is triaged.
* DL 502/1999 art. 11 n.º 2, art. 28 n.º 3 (composition of the valuation commission), DL 148/2003 art. 5 n.º 2,
  DL 181/2006 art. 3 n.º 6 (contents of the request), art. 9 n.ºs 1, 3 (discretionary sanctions/seizure) are
  organisational or open-textured parts of formalized articles.
-/

namespace Law.Acts.Varios.P1912

open Law

/-! ## Date helpers -/

/-- Calendar months after a date, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-! ## DL 502/1999 — housing and construction cooperatives -/

/-- Source: DL 502/1999 [corpo] art. 6 (vigor 1900-01-01). Minimum capital entry of 100 €; statutes may set more. -/
def minEntryCents : Cents := 10000

/-- Source: DL 502/1999 [corpo] art. 6 (vigor 1900-01-01). An entry is valid iff it reaches 100 € and any higher
statutory amount. -/
def entryValid (entry statutoryMin : Cents) : Prop := minEntryCents ≤ entry ∧ statutoryMin ≤ entry

/-- Source: DL 502/1999 [corpo] art. 8 n.º 1, n.º 3 (vigor 1900-01-01). Refusing admission is lawful only on the
ground that no programme can take the candidate, and only if the faculty has been used for fewer than three
consecutive years. -/
def refusalLawful (noProgrammeForCandidate : Bool) (consecutiveYearsUsed : Nat) : Bool :=
  noProgrammeForCandidate && consecutiveYearsUsed < 3

/-- Source: DL 502/1999 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Refused candidates are listed by order of
application; later admissions must follow that order, i.e. admitted ones form a prefix of the waiting list. -/
def admissionsRespectOrder (waitingList admitted : List Nat) : Bool := admitted.isPrefixOf waitingList

/-- One financial year of a cooperative (equity and balance in cents). -/
structure CoopYear where
  cooperators : Nat
  equity : Cents
  balance : Cents

/-- Source: DL 502/1999 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Two of the three limits (500 cooperators,
1 000 000 € equity, 5 000 000 € balance) are exceeded ("ultrapassem", strict). -/
def exceedsTwoLimits (y : CoopYear) : Prop :=
  (500 < y.cooperators ∧ (100000000 : Int) < y.equity) ∨
  (500 < y.cooperators ∧ (500000000 : Int) < y.balance) ∨
  ((100000000 : Int) < y.equity ∧ (500000000 : Int) < y.balance)

/-- Source: DL 502/1999 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Legal certification is required once two
consecutive years both exceed two of the three limits. -/
def certificationRequired (y1 y2 : CoopYear) : Prop := exceedsTwoLimits y1 ∧ exceedsTwoLimits y2

theorem exceedsTwoLimits_mono (y y' : CoopYear) (hc : y.cooperators ≤ y'.cooperators)
    (he : y.equity ≤ y'.equity) (hb : y.balance ≤ y'.balance) :
    exceedsTwoLimits y → exceedsTwoLimits y' := by
  unfold exceedsTwoLimits; simp only [Cents] at *; omega

/-- Costs a) to f) of a dwelling (cents). -/
structure DwellingCosts where
  land : Cents
  studies : Cents
  construction : Cents
  admin : Cents
  financial : Cents
  licences : Cents

def DwellingCosts.base (c : DwellingCosts) : Cents :=
  c.land + c.studies + c.construction + c.admin + c.financial + c.licences

/-- Source: DL 502/1999 [corpo] art. 17 g) (vigor 1900-01-01). The construction fund, fixed by the statutes, may not
exceed 10 % of the sum of a) to f). -/
def fundValid (c : DwellingCosts) (fund : Cents) : Prop := 0 ≤ fund ∧ fund * 100000 ≤ c.base * 10000

/-- Source: DL 502/1999 [corpo] art. 17 (vigor 1900-01-01). Cost of a dwelling = a) + … + f) + g). -/
def dwellingCost (c : DwellingCosts) (fund : Cents) : Cents := c.base + fund

theorem dwellingCost_le_110pct (c : DwellingCosts) (fund : Cents) (h : fundValid c fund) :
    dwellingCost c fund * 10 ≤ c.base * 11 := by
  unfold fundValid dwellingCost at *; simp only [Cents] at *; omega

/-- Source: DL 502/1999 [corpo] art. 28 n.º 1 (vigor 1900-01-01). A cooperator may sell only after paying the full
price. -/
def maySell (pricePaidInFull : Bool) : Bool := pricePaidInFull

/-- Source: DL 502/1999 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Preference window: 30 years from first delivery. -/
def withinPreferenceWindow (firstDelivery sale : Date) : Bool := decide (sale ≤ addYears firstDelivery 30)

/-- Source: DL 502/1999 [corpo] art. 28 n.º 2, n.º 4 (vigor 1900-01-01). The cooperative's preference: inter vivos
sale of a State-supported dwelling within 30 years, or a statutory clause for unsupported dwellings. -/
def coopHasPreference (interVivos stateSupport statutoryClause : Bool) (firstDelivery sale : Date) : Bool :=
  interVivos && ((stateSupport && withinPreferenceWindow firstDelivery sale) || (!stateSupport && statutoryClause))

/-- Source: DL 502/1999 [corpo] art. 28 n.º 5 (vigor 1900-01-01). INH holds the n.º 2 preference, on the same terms,
if the cooperative does not exercise it in time. -/
def inhHasPreference (interVivos stateSupport : Bool) (firstDelivery sale : Date) (coopExercisedInTime : Bool) :
    Bool :=
  interVivos && stateSupport && withinPreferenceWindow firstDelivery sale && !coopExercisedInTime

/-- Source: DL 502/1999 [corpo] art. 28 n.º 2 (vigor 1900-01-01). V = Cc × (Ab × Pci + Cbi) × (1 − 0,85 × Vt),
with Cc, Vt in thousandths, Ab in hundredths of m², Pci in cents/m², Cbi in cents; result in 10⁻¹¹ cent. -/
def preferenceValueScaled (ccMilli abCm2 pciCents cbiCents vtMilli : Int) : Int :=
  ccMilli * (abCm2 * pciCents + 100 * cbiCents) * (1000000 - 850 * vtMilli)

theorem preferenceValue_antitone_vt (cc ab pci cbi vt vt' : Int) (hcc : 0 ≤ cc)
    (hb : 0 ≤ ab * pci + 100 * cbi) (h : vt ≤ vt') :
    preferenceValueScaled cc ab pci cbi vt' ≤ preferenceValueScaled cc ab pci cbi vt := by
  unfold preferenceValueScaled
  exact Int.mul_le_mul_of_nonneg_left (by omega) (Int.mul_nonneg hcc hb)

/-- With Vt ≤ 1 the value never falls below 15 % of Cc × (Ab × Pci + Cbi). -/
theorem preferenceValue_floor (cc ab pci cbi vt : Int) (hcc : 0 ≤ cc)
    (hb : 0 ≤ ab * pci + 100 * cbi) (h : vt ≤ 1000) :
    cc * (ab * pci + 100 * cbi) * 150000 ≤ preferenceValueScaled cc ab pci cbi vt := by
  unfold preferenceValueScaled
  exact Int.mul_le_mul_of_nonneg_left (by omega) (Int.mul_nonneg hcc hb)

/-- Source: DL 502/1999 [corpo] art. 31 (vigor 1900-01-01). State aid may be made dependent on at least 100 members
with effective registration. -/
def aidMembershipConditionMet (effectiveMembers : Nat) : Bool := 100 ≤ effectiveMembers

/-- Publication date of DL 502/99 (DR n.º 270/1999, 1999-11-19). -/
def dl502Publication : Date := ⟨1999, 11, 19⟩

/-- Source: DL 502/1999 [corpo] art. 33 (vigor 1900-01-01). In force 30 days after publication. -/
def dl502InForce : Date := Date.addDays dl502Publication 30

example : dl502InForce = ⟨1999, 12, 19⟩ := by decide +kernel

/-! ## DL 229/2000 — Tróia casino concession -/

/-- Source: DL 229/2000 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The concession ends on 31 December of the 20th year
after the year in which the operation of gaming starts. -/
def concessionEnd (operationStartYear : Nat) : Date := ⟨operationStartYear + 20, 12, 31⟩

/-- Source: DL 229/2000 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The contract is signed within 120 days of the
notification of the provisional award. -/
def contractSignedInTime (notification signature : Date) : Bool :=
  decide (signature ≤ Date.addDays notification 120)

/-- Source: DL 229/2000 [corpo] art. 5 n.º 2 (vigor 2005-04-26). Nominal revenue threshold, escudos at 1997 prices
(updated by the CPI excluding housing, n.º 3). -/
def revenueThreshold1997 : Int := 2000000000

/-- Source: DL 229/2000 [corpo] art. 5 n.º 1 d), n.º 2 (vigor 2005-04-26). Contrapartida rate for concession year
`k`: 10 %, or 12,5 % (3.º quinquénio) and 15 % (4.º) if the revenue at the start of the 3.º quinquénio, at 1997
prices, exceeds the (updated) threshold. -/
def contrapartidaRate (k : Nat) (revenueAtYear11 threshold : Int) : Rate :=
  if threshold < revenueAtYear11 then
    if 16 ≤ k then 15000 else if 11 ≤ k then 12500 else 10000
  else 10000

theorem contrapartidaRate_bounds (k : Nat) (r t : Int) :
    10000 ≤ contrapartidaRate k r t ∧ contrapartidaRate k r t ≤ 15000 := by
  unfold contrapartidaRate; split <;> (try split) <;> (try split) <;> decide

theorem contrapartidaRate_mono (k k' : Nat) (r t : Int) (h : k ≤ k') :
    contrapartidaRate k r t ≤ contrapartidaRate k' r t := by
  unfold contrapartidaRate
  by_cases ht : t < r
  · simp only [ht, if_true]
    by_cases a : 16 ≤ k <;> by_cases b : 16 ≤ k' <;> by_cases c : 11 ≤ k <;> by_cases d : 11 ≤ k' <;>
      simp [a, b, c, d] <;> omega
  · simp [ht]

/-- Source: DL 229/2000 [corpo] art. 5 n.º 4 (vigor 2005-04-26). Projects for the casino, congress centre and hotel
are due 18 months after the UNOP 1 detailed plan is fully effective; works end five years after project approval. -/
def projectsDue (planEffective : Date) : Date := addMonths planEffective 18

/-- Source: DL 229/2000 [corpo] art. 5 n.º 4 (vigor 2005-04-26). Completion deadline: five years from approval. -/
def worksDue (projectApproval : Date) : Date := addYears projectApproval 5

/-- Source: DL 229/2000 [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Delivery to the municipal company, scaled by
10⁵: 8 % of gross revenue, capped by the (updated) 450 000 000$00 amount and by that amount minus the company's
reserves; never negative. -/
def municipalShareScaled (revenue cap reserves : Int) : Int :=
  max 0 (min (revenue * 8000) (min (cap * 100000) ((cap - reserves) * 100000)))

/-- Source: DL 229/2000 [corpo] art. 6 n.º 1 c) (vigor 1900-01-01). Remainder to IFT (scaled by 10⁵): contrapartida
minus the municipal share and the IGJ compensation of b). -/
def iftShareScaled (revenue rate cap reserves igj : Int) : Int :=
  revenue * rate - municipalShareScaled revenue cap reserves - igj * 100000

/-- Source: DL 229/2000 [corpo] art. 6 n.º 3 b) (vigor 1900-01-01). Deliveries a) and c) are due within 30 days of
the approval of the municipal company's accounts. -/
def deliveriesDue (accountsApproval : Date) : Date := Date.addDays accountsApproval 30

theorem municipal_le_contrapartida (revenue cap reserves k t : Int) (n : Nat) (hr : 0 ≤ revenue) :
    municipalShareScaled revenue cap reserves ≤ revenue * contrapartidaRate n k t := by
  have h1 := (contrapartidaRate_bounds n k t).1
  have h2 : revenue * 10000 ≤ revenue * contrapartidaRate n k t := Int.mul_le_mul_of_nonneg_left h1 hr
  unfold municipalShareScaled; omega

theorem municipal_cap_redundant (revenue cap reserves : Int) (h : 0 ≤ reserves) :
    municipalShareScaled revenue cap reserves = max 0 (min (revenue * 8000) ((cap - reserves) * 100000)) := by
  unfold municipalShareScaled; omega

theorem ift_nonneg (revenue cap reserves igj : Int) (n : Nat) (k t : Int) (hr : 0 ≤ revenue)
    (higj : igj * 100000 ≤ revenue * 2000) :
    0 ≤ iftShareScaled revenue (contrapartidaRate n k t) cap reserves igj := by
  have h1 := (contrapartidaRate_bounds n k t).1
  have h2 : revenue * 10000 ≤ revenue * contrapartidaRate n k t := Int.mul_le_mul_of_nonneg_left h1 hr
  unfold iftShareScaled municipalShareScaled; omega

/-! ## DL 148/2003 — financial transparency -/

structure Firm where
  isPublic : Bool
  isCreditInstitution : Bool
  isBancoDePortugal : Bool
  /-- net turnover in the two exercises before the relevant one (cents) -/
  turnover1 : Cents
  turnover2 : Cents
  /-- total balance in the same two exercises (cents) -/
  balance1 : Cents
  balance2 : Cents

/-- Source: DL 148/2003 [corpo] art. 4 n.º 1 b) (vigor 2005-07-31). Small public firm: turnover below 40 M€ (credit
institutions: balance at most 800 M€) in both prior exercises. -/
def smallPublicExcluded (f : Firm) : Prop :=
  f.isPublic = true ∧
  (if f.isCreditInstitution then f.balance1 ≤ 80000000000 ∧ f.balance2 ≤ 80000000000
   else f.turnover1 < 4000000000 ∧ f.turnover2 < 4000000000)

instance (f : Firm) : Decidable (smallPublicExcluded f) := by unfold smallPublicExcluded; infer_instance

/-- Source: DL 148/2003 [corpo] art. 4 n.º 1 a), b), n.º 2 (vigor 2005-07-31). The decree does not apply to: the
Banco de Portugal; small public firms; public firms as to services not liable to affect intra-EU trade. -/
def outsideScope (f : Firm) (serviceAffectsTrade : Bool) : Prop :=
  f.isBancoDePortugal = true ∨ smallPublicExcluded f ∨ (f.isPublic = true ∧ serviceAffectsTrade = false)

/-- Source: DL 148/2003 [corpo] art. 4 n.º 1 c) (vigor 2005-07-31). Other public credit institutions are exempt only
from the art. 6 n.º 1 duties, when their relations with public entities are deposits of public funds on normal
commercial terms. -/
def art6n1Exempt (f : Firm) (onlyPublicDepositsNormalTerms : Bool) : Prop :=
  f.isPublic = true ∧ f.isCreditInstitution = true ∧ ¬ smallPublicExcluded f ∧ onlyPublicDepositsNormalTerms = true

/-- Source: DL 148/2003 [corpo] art. 4 n.º 3 (vigor 2005-07-31). Art. 2 n.º 2 does not apply to firms whose right to
aid was fixed for a period after an open, transparent and non-discriminatory procedure. -/
def art2n2Applies (aidFixedForPeriod openProcedure : Bool) : Bool := !(aidFixedForPeriod && openProcedure)

/-- Source: DL 148/2003 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Arts. 6 and 7 information, certified by an ROC, is
sent to the IGF within six months of the approval of the accounts. -/
def informationDue (accountsApproval : Date) : Date := addMonths accountsApproval 6

/-- Source: DL 148/2003 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Data are kept five years from the end of the
exercise concerned (or in which the benefit was used). -/
def retainUntil (endOfRelevantExercise : Date) : Date := addYears endOfRelevantExercise 5

/-- Items of financial relations to disclose. -/
inductive DisclosureItem
  | lossCompensation | capitalEntries | grantsAndSoftLoans | foregoneRevenue | foregoneRemuneration
  | burdenCompensation | loans | guarantees | dividends | shareholderMeetings
  deriving DecidableEq, Repr

/-- Source: DL 148/2003 [corpo] art. 6 n.º 2 (vigor 2005-07-31). Extra disclosure for public firms whose latest
annual turnover exceeds 250 M€ and comes at least 50 % from manufacturing (CAE Rev. 2 section D). -/
def extraDisclosure (isPublic : Bool) (latestTurnover : Cents) (manufacturingShare : Rate) : Prop :=
  isPublic = true ∧ 25000000000 < latestTurnover ∧ 50000 ≤ manufacturingShare

/-- Source: DL 148/2003 [corpo] art. 6 n.º 1, n.º 2 (vigor 2005-07-31). Items a public firm must disclose in the
notes to its accounts (n.º 1 always; n.º 2 a) to d) when `extra`). -/
def requiredItems (extra : Bool) : List DisclosureItem :=
  [.lossCompensation, .capitalEntries, .grantsAndSoftLoans, .foregoneRevenue, .foregoneRemuneration,
   .burdenCompensation] ++ (if extra then [.loans, .guarantees, .dividends, .shareholderMeetings] else [])

/-- A non-credit public firm subject to the art. 6 n.º 2 duty (latest turnover above 250 M€) cannot be excluded by
art. 4 n.º 1 b), whose turnover test requires below 40 M€ in the prior exercise. -/
theorem extra_disclosure_not_excluded (f : Firm) (share : Rate) (hc : f.isCreditInstitution = false)
    (h : extraDisclosure f.isPublic f.turnover1 share) : ¬ smallPublicExcluded f := by
  intro hx
  obtain ⟨_, h1, _⟩ := h
  simp [smallPublicExcluded, hc] at hx
  simp only [Cents] at *
  omega

/-! ## DL 134/2005 — sale of non-prescription medicines (MNSRM) outside pharmacies -/

open Law.Idades.Ages in
/-- Source: DL 134/2005 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Selling MNSRM outside pharmacies to persons under
16 is forbidden. -/
def saleOutsidePharmacyAllowed (buyer : Age) : Prop := completed 16 buyer

/-- The three coima tiers of art. 7 n.ºs 1, 2, 3. -/
inductive Tier | n1 | n2 | n3
  deriving DecidableEq, Repr

/-- Source: DL 134/2005 [corpo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2014-08-26). Minimum of every tier: 2 000 €. -/
def Tier.minC (_ : Tier) : Cents := 200000

/-- Source: DL 134/2005 [corpo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2014-08-26). Turnover percentage of the maximum:
30 %, 10 %, 5 %. -/
def Tier.pct : Tier → Rate
  | .n1 => 30000 | .n2 => 10000 | .n3 => 5000

/-- Source: DL 134/2005 [corpo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2014-08-26). Fixed cap of the maximum:
100 000 €, 75 000 €, 40 000 €. -/
def Tier.cap : Tier → Cents
  | .n1 => 10000000 | .n2 => 7500000 | .n3 => 4000000

/-- The infractions of art. 7, by number and alínea. -/
inductive Infraction
  | n1a | n1b | n1c | n1d | n1e | n1f | n1g
  | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h
  | n3a | n3b | n3c
  deriving DecidableEq, Repr

/-- Source: DL 134/2005 [corpo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2014-08-26). Tier of each infraction. -/
def Infraction.tier : Infraction → Tier
  | .n1a | .n1b | .n1c | .n1d | .n1e | .n1f | .n1g => .n1
  | .n2a | .n2b | .n2c | .n2d | .n2e | .n2f | .n2g | .n2h => .n2
  | .n3a | .n3b | .n3c => .n3

/-- Source: DL 134/2005 [corpo] art. 7 n.º 2 g) (vigor 2014-08-26). Technical manager over-accumulation: more than
five sale points, or at least two sale points more than 50 km apart. -/
def technicalManagerOverloaded (salePoints : Nat) (maxDistanceKm : Nat) : Bool :=
  5 < salePoints || (2 ≤ salePoints && 50 < maxDistanceKm)

/-- Source: DL 134/2005 [corpo] art. 7-A n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2014-08-26). Turnover used for the coima:
the prior exercise (declared, or from the accounts if IRC-exempt), or the second prior exercise if no declaration
exists by the end of the hearing period; `none` (fixed bounds only) for a short period or a first exercise. -/
def relevantTurnover (priorExercise : Option Cents) (secondPriorExercise : Cents)
    (shortPeriodOrFirstExercise : Bool) : Option Cents :=
  if shortPeriodOrFirstExercise then none else some (priorExercise.getD secondPriorExercise)

/-- Source: DL 134/2005 [corpo] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2014-08-26). Coima `c` lies in the frame: at least
2 000 €, at most the cap and (when a turnover is relevant) at most p % of the turnover. -/
def coimaAllowed (t : Tier) (turnover : Option Cents) (c : Cents) : Prop :=
  t.minC ≤ c ∧ c ≤ t.cap ∧ (match turnover with | none => True | some v => c * 100000 ≤ v * t.pct)

/-- Source: DL 134/2005 [corpo] art. 7 n.º 4 (vigor 2014-08-26). Negligence and attempt are punishable in every
case. -/
def punishable (_negligent _attempt : Bool) : Bool := true

/-- Source: DL 134/2005 [corpo] art. 7 n.º 5, n.º 6 (vigor 2014-08-26). Suspension of 1 to 6 months, for an n.ºs 1–3
infraction or recidivism, when gravity justifies it. -/
def suspensionAllowed (months : Nat) (gravityJustifies : Bool) : Bool :=
  gravityJustifies && 1 ≤ months && months ≤ 6

/-- Finding (depends on the reading): if the minimum stays at 2 000 € and p % of the turnover is
below it, no coima fits the frame. If the minimum is due even then, or comes down with the
percentage, the frame is not empty. -/
theorem coima_frame_empty_small_turnover (t : Tier) (v : Cents) (h : v * t.pct < 200000 * 100000) (c : Cents) :
    ¬ coimaAllowed t (some v) c := by
  cases t <;> simp only [coimaAllowed, Tier.minC, Tier.cap, Tier.pct] at * <;> simp only [Cents] at * <;> omega

/-- Instance of the finding, in the same reading: n.º 1 with a turnover of 6 666,66 €. -/
theorem n1_empty_below_6666 : ∀ c, ¬ coimaAllowed .n1 (some 666666) c :=
  coima_frame_empty_small_turnover .n1 666666 (by decide)

/-- Instance of the finding, in the same reading: n.º 3 with a turnover of 39 999 €. -/
theorem n3_empty_at_39999 : ∀ c, ¬ coimaAllowed .n3 (some 3999900) c :=
  coima_frame_empty_small_turnover .n3 3999900 (by decide)

/-- With a fixed frame (art. 7-A n.º 4) the frame is never empty. -/
theorem fixed_frame_nonempty (t : Tier) : coimaAllowed t none t.cap := by
  cases t <;> simp [coimaAllowed, Tier.minC, Tier.cap]

/-- In the same reading, a first-year seller with no turnover can be fined 100 000 €, while a seller
with a full year of 6 000 € cannot be fined at all. If the minimum of 2 000 € holds in every case,
the second can be fined too. -/
theorem first_exercise_vs_small_turnover :
    coimaAllowed .n1 (relevantTurnover none 0 true) 10000000 ∧
    ∀ c, ¬ coimaAllowed .n1 (relevantTurnover (some 600000) 0 false) c := by
  refine ⟨by simp [relevantTurnover, coimaAllowed, Tier.minC, Tier.cap], ?_⟩
  exact coima_frame_empty_small_turnover .n1 600000 (by decide)

/-- Publication date of DL 134/2005 (DR n.º 156/2005, 2005-08-16). -/
def dl134Publication : Date := ⟨2005, 8, 16⟩

/-- Source: DL 134/2005 [corpo] art. 14 (vigor 1900-01-01). In force 30 days after publication. -/
def dl134InForce : Date := Date.addDays dl134Publication 30

example : dl134InForce = ⟨2005, 9, 15⟩ := by decide +kernel

/-! ## DL 55/2006 art. 4 — contribution rate -/

/-- Source: DL 55/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Employer share 12,08 %. -/
def employerRate : Rate := 12080
/-- Source: DL 55/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Worker share 11 %. -/
def workerRate : Rate := 11000
/-- Source: DL 55/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Global rate 23,08 %. -/
def globalRate : Rate := 23080

theorem rates_add_up : employerRate + workerRate = globalRate := by decide

/-- Source: DL 55/2006 [corpo] art. 4 n.º 1, n.º 2 (vigor 1900-01-01). Contributions on remunerations (10⁻⁵ cent). -/
def contribution (remuneration : Cents) : Int := remuneration * globalRate

/-- Source: DL 55/2006 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Contributable time includes bonification time when
fixed in special legislation. -/
def contributableTime (effectiveDays bonusDays : Nat) (bonusFixedBySpecialLaw : Bool) : Nat :=
  effectiveDays + (if bonusFixedBySpecialLaw then bonusDays else 0)

/-! ## DL 181/2006 — VOC in paints and varnishes -/

structure Compound where
  hasCarbon : Bool
  /-- contains H, O, S, P, Si, N or a halogen -/
  hasListedElement : Bool
  isCarbonOxide : Bool
  isInorganicCarbonateOrBicarbonate : Bool

/-- Source: DL 181/2006 [decreto] art. 2 b) (vigor 2010-08-12). Organic compound. -/
def isOrganic (c : Compound) : Bool :=
  c.hasCarbon && c.hasListedElement && !c.isCarbonOxide && !c.isInorganicCarbonateOrBicarbonate

/-- Source: DL 181/2006 [decreto] art. 2 c) (vigor 2010-08-12). VOC: organic compound with initial boiling point
≤ 250 °C at 101,3 kPa (tenths of °C). -/
def isVOC (c : Compound) (boilingPointDeciC : Int) : Bool := isOrganic c && decide (boilingPointDeciC ≤ 2500)

/-- Source: DL 181/2006 [decreto] art. 2 l) (vigor 2010-08-12). VOC content (g/l = mg/ml) of the ready-to-use
product, excluding VOC that reacts during drying, does not exceed `limit`. -/
def vocWithin (vocMg reactingMg volMl limitGPerL : Int) : Prop := vocMg - reactingMg ≤ limitGPerL * volMl

structure Product where
  inAnnexI : Bool
  /-- n.º 4: sold for exclusive use in a DL 242/2001 activity in a registered/authorised installation -/
  exclusiveIndustrialUse : Bool
  /-- n.º 5: for restoration of classified/inventoried buildings or collection vehicles -/
  classifiedRestoration : Bool
  authorisedByInstituto : Bool
  producedOn : Date
  /-- mass of VOC, reacting VOC (mg) and volume (ml) of the ready-to-use formulation (n.º 3) -/
  vocMg : Int
  reactingMg : Int
  volMl : Int
  labellingOk : Bool

/-- Source: DL 181/2006 [decreto] art. 3 n.º 1, n.º 3, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). Placing on the
market allowed: outside annex I, before the annex II date, compliant (VOC limit and labelling), industrial-use
exemption, authorised restoration product, or sell-off of earlier production within 12 months. -/
def mayPlace (p : Product) (annexDate : Date) (limit : Int) (placed : Date) : Prop :=
  p.inAnnexI = false ∨ placed < annexDate ∨
  (vocWithin p.vocMg p.reactingMg p.volMl limit ∧ p.labellingOk = true) ∨
  p.exclusiveIndustrialUse = true ∨
  (p.classifiedRestoration = true ∧ p.authorisedByInstituto = true) ∨
  (p.producedOn < annexDate ∧ placed ≤ addMonths annexDate 12)

/-- The authorisation of n.º 5 helps only restoration products: a non-compliant annex I product, not for industrial
use, made after the annex date, cannot be placed even if "authorised". -/
theorem authorisation_needs_restoration (p : Product) (d : Date) (limit : Int) (placed : Date)
    (hA : p.inAnnexI = true) (hd : ¬ placed < d) (hv : ¬ vocWithin p.vocMg p.reactingMg p.volMl limit)
    (hi : p.exclusiveIndustrialUse = false) (hr : p.classifiedRestoration = false) (hp : ¬ p.producedOn < d) :
    ¬ mayPlace p d limit placed := by
  unfold mayPlace; simp [hA, hd, hv, hi, hr, hp]

/-- Source: DL 181/2006 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The control programme is approved within 90 days
of the decree's entry into force. -/
def controlProgrammeDue (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 90

/-- Source: DL 181/2006 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The `k`-th report to the Commission: 18 months
after the annex II date, then every five years. -/
def reportDue (annexDate : Date) (k : Nat) : Date := addMonths annexDate (18 + 60 * k)

/-- Source: DL 181/2006 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Inspection results are sent by 31 March of each
year. -/
def inspectionResultsDue (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: DL 181/2006 [decreto] art. 9 n.º 2 (vigor 2010-08-12). Publicity of a conviction for a serious
infraction when the coima exceeds half the abstract maximum. -/
def publicityAllowed (serious : Bool) (coima maxCoima : Cents) : Prop := serious = true ∧ maxCoima < 2 * coima

end Law.Acts.Varios.P1912
