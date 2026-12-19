import Law.Common

/-!
# Varios batch 2063: small decree-laws 1993-2000 (CESFA, Douro vintage benefit, reprivatisation of the
# Rodoviária companies, military peace missions, 1997 storm credit line, commemorative coins, EPAC, coimas)

## Articles formalized
* DL 201/1993 [decreto] art. 3 (CESFA composition, elected members at least 50 %) and art. 4 (two-year mandate).
* DL 91/1993 art. 2 (minimum benefit percentages 70/80/90 % for the 1993-1995 vintages, 100 % from 90 000 pipas).
* DL 140/1994 art. 2 (25 % reserved tranche, at least 75 % block sale, block buyers take the leftovers),
  art. 3 (5 % individual ceiling and reduction, 15-day publication of the shareholder list), art. 4 (one-year
  lock-up, nullity of transfers and promise contracts, voting restrictions), art. 5 (forced extension of transport
  concessions expiring within five years), art. 9 (30-day and 90-day deadlines).
* DL 233/1996 art. 8 (two and a half days of leave per complete month of mission) and art. 11 (15/20/25 % service
  time increase by country class).
* DL 259/1997 art. 1 (credit line ceiling, damage window 1996-12-05..1997-01-07), art. 4 (application and contract
  deadlines), art. 5 (loan terms), art. 6 (interest subsidy: 40 % of the TRCB, capped at 5 points, only while compliant).
* DL 171/1997 art. 2 (coin specifications and weight tolerances), art. 6 (emission limits), art. 7 (numismatic
  specimens within the limits, silver specimen specifications).
* DL 71/1998 art. 7 (entry into force 30 days after publication).
* DL 572-A/1999 art. 1 (EPAC dissolution with effect from 1999-12-28, registration within 7 days of entry into force).
* DL 147/1999 art. 4 (proof silver specimens, up to 15 000, within the emission limit).
* DL 196/2000 art. 2 (coima frames, ordinary and reduced for ancestral local traditions).

## Triaged
DL 171/1997 arts. 3 and 5 and DL 147/1999 art. 2 (coin engravings: pure design description).

## Modelling choices and readings
* Escudo amounts are kept as `Escudos := Nat` (whole escudos); no conversion to euros.
* Percentages are integer percent where the statute uses whole percentages; DL 259/1997 art. 6 is computed exactly
  in units of 10⁻⁵ percentage point (`Rate` × 100) because 40 % of the TRCB is not a whole milli-percent in general.
* "N dias após / nos N dias seguintes a" a date: the trigger day is not counted (`Date.addDays t N` is the last day).
  DL 71/1998 art. 7: entry into force = publication (1998-03-26, from the DR header in the DB) + 30 days.
* DL 201/1993 art. 4: "dois anos, com início no ano civil da eleição" is read as the election year and the next one.
* DL 91/1993 art. 2: "percentagens que se alargarão até 100%, a partir de quantitativos ... ≥ 90000 pipas" is read as
  a jump of the floor to 100 % once the other vineyards are assured at least 90 000 pipas (the alternative,
  a gradual rise, is not determined by the text).
* DL 140/1994 art. 5: "cinco anos a contar daquela data" = same day and month five years later; a concession whose
  term falls in (alienation, alienation + 5 years] is extended to that date unless the public interest is shown to be
  affected (a `Bool` input).
* DL 140/1994 art. 4 n.º 4: "um ano a contar da data da respectiva aquisição" = same day and month the next year;
  a transfer on or after that day is free.
* DL 233/1996 art. 8: leave is counted in half days (2,5 days = 5 half days). N.º 2 ("não deverá") is encoded as the
  months in which in-theatre leave is permitted: neither the first nor the last month of stay.
* DL 171/1997 art. 2: weight and fineness tolerances are checked exactly (`withinTol`, permille of the nominal value);
  masses in mg, diameters in tenths of mm.

## Findings
None.

## Notes (not findings)
* DL 171/1997 art. 2 n.º 2 gives the 100$00 cupro-nickel 75/25 ring a nickel tolerance of «mais ou menos, 5%», while
  n.º 3 gives the same alloy (core of the 200$00) «mais ou menos 1,5%»; the stray comma suggests a lost «1» in the
  text. Encoded literally (`nickelTol_same_alloy_differs`); it is a technical specification, not a legal conflict.
* DL 147/1999 art. 4 n.º 1 says «Dentro do limite estabelecido no número anterior», but it is n.º 1: the limit is the
  one of art. 3 (515 000 000$00), which is used here (`specimens147_within_limit`). Wrong cross-reference, no change.
* DL 572-A/1999 art. 1 dissolves EPAC with effect from 1999-12-28, the day before publication (1999-12-29) and
  two days before entry into force (art. 5: day after publication): a retroactive effect, stated expressly.
* DL 233/1996 art. 8: a mission of two months or less accrues leave that n.º 2 forbids enjoying in theatre, so it is
  necessarily enjoyed after the mission under n.º 3 (`short_mission_no_inTheatre_month`).
* DL 196/2000 art. 2: the reduced frame divides the minimum by 20 and the maximum by 10 for both kinds of offender.
  The content of Lei 12-B/2000 art. 1 n.º 1 is not in the DB and is not described here.
* DL 259/1997 art. 6 does not say what happens when the subsidy would exceed the contractual rate; the borrower rate
  is computed as a difference and may then be negative (`borrowerRate`).

## Left out
DL 201/1993 art. 3 n.os 4-5 (organisation into CEO/CES and committees), DL 140/1994 art. 3 n.os 1-2 and art. 4 n.os
1-3 (quantities and prices left to a Council of Ministers resolution: parameters), DL 233/1996 art. 11 n.º 2
(classification by portaria: an input), DL 259/1997 art. 5 n.º 3 (day-by-day interest at the contractual rate,
no number), coin alloys other than the toleranced figures.
-/

namespace Law.Acts.Varios.P2063
open Law

/-- Whole escudos. -/
abbrev Escudos := Nat

/-! ## DL 201/1993: CESFA -/

/-- Membership of a CESFA, by category (art. 3 n.º 1). -/
structure Cesfa where
  inerencia : Nat
  eleitosEspecialidade : Nat
  eleitosComuns : Nat
  deriving Repr

def Cesfa.total (c : Cesfa) : Nat := c.inerencia + c.eleitosEspecialidade + c.eleitosComuns
def Cesfa.eleitos (c : Cesfa) : Nat := c.eleitosEspecialidade + c.eleitosComuns

/-- Source: DL 201/1993 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Elected members are "em número não inferior a 50%
do quantitativo global" of the council; `representsAll` is the judgment that every specialty is represented. -/
def cesfaCompositionOk (c : Cesfa) (representsAll : Bool) : Bool :=
  2 * c.eleitos ≥ c.total && representsAll

/-- Source: DL 201/1993 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Common members are elected by and from the elected
specialty members of all specialties: a candidate (and a voter) must be an elected specialty member. -/
def eligibleForCommonSeat (isElectedSpecialtyMember : Bool) : Bool := isElectedSpecialtyMember

/-- The 50 % rule is the same as: elected members at least as many as ex officio members. -/
theorem cesfa_half_iff_elected_ge_inerencia (c : Cesfa) :
    cesfaCompositionOk c true = true ↔ c.inerencia ≤ c.eleitos := by
  simp [cesfaCompositionOk, Cesfa.total, Cesfa.eleitos]; omega

/-- Source: DL 201/1993 [decreto] art. 4 (vigor 1993-09-30). The mandate of elected members lasts two years starting in
the calendar year of the election: it covers the election year and the next one. -/
def mandateCovers (electionYear year : Nat) : Bool :=
  electionYear ≤ year && year ≤ electionYear + 1

/-! ## DL 91/1993 art. 2: benefit of the vineyards of art. 1 -/

/-- Source: DL 91/1993 [corpo] art. 2 (vigor 1993-06-30). Minimum benefit right, in percent of the coefficients applied to
the other vineyards, for the vintages 1993, 1994, 1995 (70, 80, 90 %), rising to 100 % when the benefit quantities assure
the other vineyards a production of at least 90 000 pipas. `none` outside those vintages. -/
def minBenefitPct (vintage : Nat) (othersProductionPipas : Nat) : Option Nat :=
  let base : Option Nat :=
    match vintage with
    | 1993 => some 70
    | 1994 => some 80
    | 1995 => some 90
    | _ => none
  base.map fun p => if othersProductionPipas ≥ 90000 then 100 else p

theorem minBenefit_cliff_90000 :
    minBenefitPct 1993 89999 = some 70 ∧ minBenefitPct 1993 90000 = some 100 := by decide

theorem minBenefit_le_100 (v q p : Nat) (h : minBenefitPct v q = some p) : p ≤ 100 := by
  unfold minBenefitPct at h
  split at h <;> simp at h <;> split at h <;> omega

/-! ## DL 140/1994: reprivatisation (Rodoviária da Estremadura, Rodoviária do Sul do Tejo) -/

/-- Source: DL 140/1994 [corpo] art. 2 n.os 1-2 (vigor 1900-01-01). A sale plan in percent of the share capital: reserved
tranche (workers, small subscribers, emigrants) up to 25 %, block sale by competitive auction at least 75 %. -/
def salePlanOk (reservedPct blockPct : Nat) : Bool :=
  reservedPct ≤ 25 && blockPct ≥ 75 && reservedPct + blockPct ≤ 100

/-- Source: DL 140/1994 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Shares the block buyers must take over (at the block base
price): the unsold part of the reserved tranche. -/
def blockBuyersLeftover (reservedShares soldReservedShares : Nat) : Nat := reservedShares - soldReservedShares

/-- With n.º 3, a valid plan leaves nothing unsold outside the block: block + reserved tranche, leftovers included, cover
the whole sale when they add up to 100 %. -/
theorem leftover_closes_sale (r s : Nat) (h : s ≤ r) : s + blockBuyersLeftover r s = r := by
  unfold blockBuyersLeftover; omega

/-- Source: DL 140/1994 [corpo] art. 3 n.os 3-4 (vigor 1900-01-01). A bid under art. 3 n.os 1-2, in shares, is reduced to
5 % of the share capital if it exceeds it (with `capital` shares in total; exact comparison `20 * q ≤ capital`). -/
def reducedBid (capital bid : Nat) : Nat :=
  if 20 * bid ≤ capital then bid else capital / 20

theorem reducedBid_le_five_pct (capital bid : Nat) : 20 * reducedBid capital bid ≤ capital := by
  unfold reducedBid; split <;> omega

/-- Source: DL 140/1994 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Last day to publish the list of shareholders: 15 days after
the end of the reprivatisation process. -/
def shareholderListDeadline (endOfProcess : Date) : Date := endOfProcess.addDays 15

/-- Same day and month `k` years later (no 29 February in the dates used here). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Who acquired the shares under art. 4 n.º 2 (special fixed prices). -/
inductive SpecialBuyer | trabalhador | pequenoSubscritor | emigrante
  deriving DecidableEq, Repr

/-- Source: DL 140/1994 [corpo] art. 4 n.º 4 (vigor 1900-01-01). A charge or transfer (even with future effect) on `act` of
shares acquired under n.º 2 on `acq` is null while the one-year unavailability period runs. -/
def transferNull (acq act : Date) : Bool := decide (act < plusYears acq 1)

/-- Source: DL 140/1994 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Promise, option or other contracts agreeing a future sale
of those shares are null when concluded before the period ends (before it started included). -/
def promiseNull (acq concluded : Date) : Bool := decide (concluded < plusYears acq 1)

/-- Source: DL 140/1994 [corpo] art. 4 n.os 6-8 (vigor 1900-01-01). Voting during the unavailability period: workers may not
vote by proxy (n.º 6) and voting agreements binding them are null (n.º 7); small subscribers and emigrants have no vote
(n.º 8). Returns whether the vote cast is valid. -/
def voteAllowed (b : SpecialBuyer) (acq meeting : Date) (byProxy bindingAgreement : Bool) : Bool :=
  if meeting < plusYears acq 1 then
    match b with
    | .trabalhador => !byProxy && !bindingAgreement
    | _ => false
  else true

theorem lockup_ends_after_one_year (acq : Date) : transferNull acq (plusYears acq 1) = false := by
  unfold transferNull; exact decide_eq_false (Nat.lt_irrefl _)

/-- Source: DL 140/1994 [corpo] art. 5 (vigor 1900-01-01). Term of a passenger transport concession held at the date of
alienation: if it expires within five years of the alienation it is extended to the end of that period, unless it is
proven that the public interest is affected. -/
def concessionTerm (alienation term : Date) (publicInterestAffected : Bool) : Date :=
  if alienation < term ∧ term ≤ plusYears alienation 5 ∧ !publicInterestAffected then plusYears alienation 5
  else term

theorem concession_never_shortened (a t : Date) (p : Bool) : t ≤ concessionTerm a t p := by
  unfold concessionTerm
  split
  · next h => exact h.2.1
  · exact Nat.le_refl _

/-- Source: DL 140/1994 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Last day to convene the general meeting electing the
corporate bodies: 30 days after the alienation of the shares. -/
def agmConveneDeadline (alienation : Date) : Date := alienation.addDays 30

/-- Source: DL 140/1994 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day for the statutory adaptations: 90 days after the
conclusion of the reprivatisation. -/
def statutesDeadline (conclusion : Date) : Date := conclusion.addDays 90

/-! ## DL 233/1996: peace and humanitarian missions -/

/-- Source: DL 233/1996 [corpo] art. 8 n.º 1 (vigor 2003-12-09). Special leave in half days: two and a half days per complete
month of mission, unless another leave granted by the international organisation is enjoyed. -/
def specialLeaveHalfDays (completeMonths : Nat) (orgLeaveEnjoyed : Bool) : Nat :=
  if orgLeaveEnjoyed then 0 else 5 * completeMonths

/-- Source: DL 233/1996 [corpo] art. 8 n.os 2-3 (vigor 2003-12-09). In-theatre leave is permitted in month `m` (1-based)
of a stay of `n` months only if it is neither the first nor the last; leave not enjoyed during the mission is enjoyed
after it. -/
def inTheatreMonthAllowed (n m : Nat) : Bool := 1 < m && m < n

theorem short_mission_no_inTheatre_month (n m : Nat) (h : n ≤ 2) : inTheatreMonthAllowed n m = false := by
  simp [inTheatreMonthAllowed]; omega

/-- Country class (portaria under art. 11 n.º 2). -/
inductive CountryClass | A | B | C
  deriving DecidableEq, Repr

/-- Source: DL 233/1996 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Increase of mission service time for retirement: 15, 20 or
25 % for class A, B or C. -/
def serviceIncreasePct : CountryClass → Nat
  | .A => 15 | .B => 20 | .C => 25

/-- Source: DL 233/1996 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Service time counted for retirement, ×100 (exact), for
`days` of service effectively rendered in the mission. -/
def countedServiceX100 (c : CountryClass) (days : Nat) : Nat := days * (100 + serviceIncreasePct c)

theorem counted_monotone_in_class (d : Nat) :
    countedServiceX100 .A d ≤ countedServiceX100 .B d ∧ countedServiceX100 .B d ≤ countedServiceX100 .C d := by
  simp [countedServiceX100, serviceIncreasePct]; omega

/-! ## DL 259/1997: credit line for the 1996-1997 climatic damage -/

/-- Source: DL 259/1997 [corpo] art. 1 (vigor 1900-01-01). Global ceiling of the credit line. -/
def creditLineCeiling : Escudos := 300000000

/-- Source: DL 259/1997 [corpo] art. 1 (vigor 1900-01-01). The damage must result directly from the abnormal climatic
conditions between 5 December 1996 and 7 January 1997 (inclusive), in commercial or industrial activity. -/
def damageEligible (damageDate : Date) (directEffect commercialOrIndustrial : Bool) : Bool :=
  decide (Date.mk 1996 12 5 ≤ damageDate) && decide (damageDate ≤ Date.mk 1997 1 7) &&
    directEffect && commercialOrIndustrial

/-- Source: DL 259/1997 [corpo] art. 1 (vigor 1900-01-01). A new loan fits in the line if the amount already authorised
plus the loan does not exceed the ceiling. -/
def fitsCreditLine (alreadyAuthorised loan : Escudos) : Bool := alreadyAuthorised + loan ≤ creditLineCeiling

/-- Source: DL 259/1997 [corpo] art. 4 (vigor 1997-10-31). Loan requests are submitted by 30 November 1997 and contracts
concluded by 15 December 1997. -/
def loanTimely (request contract : Date) : Bool :=
  decide (request ≤ Date.mk 1997 11 30) && decide (contract ≤ Date.mk 1997 12 15)

/-- Loan terms, in months, and the instalment period. -/
structure LoanTerms where
  deferralMonths : Nat
  totalMonths : Nat
  drawdownMonthsAfterContract : Nat
  instalmentPeriodMonths : Nat
  equalInstalments : Bool

/-- Source: DL 259/1997 [corpo] art. 5 (vigor 1900-01-01). Deferral up to two years, total term not over six years,
drawdown within six months of the contract, repayments and interest in equal successive quarterly instalments. -/
def loanTermsOk (t : LoanTerms) : Bool :=
  t.deferralMonths ≤ 24 && t.totalMonths ≤ 72 && t.deferralMonths ≤ t.totalMonths &&
    t.drawdownMonthsAfterContract ≤ 6 && t.instalmentPeriodMonths == 3 && t.equalInstalments

/-- Source: DL 259/1997 [corpo] art. 6 n.os 1-2 (vigor 1900-01-01). Interest subsidy (borne by IAPMEI) in units of
10⁻⁵ percentage point, for a TRCB given in milli-percent: 40 % of the TRCB, not exceeding 5 points. -/
def subsidyE5 (trcb : Rate) : Int := min (trcb * 40) (5000 * 100)

/-- Source: DL 259/1997 [corpo] art. 6 n.os 3-5 (vigor 1900-01-01). Rate borne by the borrower (units of 10⁻⁵ point): the
subsidy is processed only while all contractual obligations are met on time; on default it is suspended and the
contractual rate is due (from the last due date before the default). -/
def borrowerRate (contractual trcb : Rate) (compliant : Bool) : Int :=
  if compliant then contractual * 100 - subsidyE5 trcb else contractual * 100

/-- The 5-point cap binds exactly when the TRCB exceeds 12,5 %. -/
theorem subsidy_cap_binds_iff (trcb : Rate) : subsidyE5 trcb = 500000 ↔ 12500 ≤ trcb := by
  unfold subsidyE5 Rate at *; omega

theorem default_never_cheaper (c t : Rate) (ht : 0 ≤ t) : borrowerRate c t true ≤ borrowerRate c t false := by
  unfold borrowerRate subsidyE5 Rate at *; simp; omega

/-! ## Commemorative coins: DL 171/1997 (EXPO 98, first series) and DL 147/1999 (25 de Abril) -/

/-- `actual` is within ± `tolPermille`/1000 of `nominal` (exact). -/
def withinTol (nominal tolPermille actual : Nat) : Bool :=
  actual * 1000 ≤ nominal * (1000 + tolPermille) && nominal * (1000 - tolPermille) ≤ actual * 1000

/-- Nominal specification: diameter (tenths of mm), mass (mg), mass tolerance (permille). -/
structure CoinSpec where
  diameterDmm : Nat
  massMg : Nat
  massTolPermille : Nat
  deriving Repr

def CoinSpec.massOk (s : CoinSpec) (actualMg : Nat) : Bool := withinTol s.massMg s.massTolPermille actualMg

/-- Source: DL 171/1997 [corpo] art. 2 n.º 2 (vigor 1900-01-01). 100$00 bimetallic coin: 25 mm, 8,3 g ± 3,5 %. -/
def coin100 : CoinSpec := ⟨250, 8300, 35⟩
/-- Source: DL 171/1997 [corpo] art. 2 n.º 3 (vigor 1900-01-01). 200$00 bimetallic coin: 28 mm, 9,8 g ± 3,5 %. -/
def coin200 : CoinSpec := ⟨280, 9800, 35⟩
/-- Source: DL 171/1997 [corpo] art. 2 n.º 4 (vigor 1900-01-01). 1000$00 silver coin (fineness 500/1000 ± 1 %):
40 mm, 28 g ± 1 %. -/
def coin1000 : CoinSpec := ⟨400, 28000, 10⟩
/-- Source: DL 171/1997 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Fineness of the 1000$00 coin, permille. -/
def coin1000Fineness : Nat := 500

/-- Source: DL 171/1997 [corpo] art. 2 n.os 2-3 (vigor 1900-01-01). Nickel tolerance (tenths of a percent) of the
cupro-nickel 75/25 part: ring of the 100$00 («mais ou menos, 5%»), core of the 200$00 («1,5%»). -/
def nickelTolCuNi100 : Nat := 50
/-- Source: DL 171/1997 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Nickel tolerance of the 200$00 cupro-nickel core. -/
def nickelTolCuNi200 : Nat := 15

theorem nickelTol_same_alloy_differs : nickelTolCuNi100 ≠ nickelTolCuNi200 := by decide

theorem coin100_mass_bounds :
    coin100.massOk 8009 = false ∧ coin100.massOk 8010 = true ∧
    coin100.massOk 8590 = true ∧ coin100.massOk 8591 = false := by decide

/-- Source: DL 171/1997 [corpo] art. 6 (vigor 1997-09-30). Emission limits (face value) for the 100$00, 200$00, 1000$00
coins. -/
def emissionLimit171 : Nat → Option Escudos
  | 100 => some 105000000
  | 200 => some 210000000
  | 1000 => some 535000000
  | _ => none

/-- Maximum number of pieces that a face-value limit allows. -/
def maxPieces (face limit : Nat) : Nat := limit / face

theorem pieces171 :
    maxPieces 100 105000000 = 1050000 ∧ maxPieces 200 210000000 = 1050000 ∧
    maxPieces 1000 535000000 = 535000 := by decide

/-- Source: DL 171/1997 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Maximum numismatic specimens: for 100$00 and 200$00 each,
20 000 bimetallic BNC, 10 000 bimetallic proof, 20 000 silver proof; for 1000$00, 15 000 silver proof. -/
def maxSpecimens171 : Nat → Nat
  | 100 => 20000 + 10000 + 20000
  | 200 => 20000 + 10000 + 20000
  | 1000 => 15000
  | _ => 0

/-- Source: DL 171/1997 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Specimens are minted within the art. 6 limits: the
pieces of a coin (circulating + specimens) times the face value must not exceed its limit. -/
def issueOk171 (face circulating specimens : Nat) : Bool :=
  match emissionLimit171 face with
  | some lim => specimens ≤ maxSpecimens171 face && face * (circulating + specimens) ≤ lim
  | none => false

theorem specimens171_fit : ∀ f ∈ [100, 200, 1000], issueOk171 f 0 (maxSpecimens171 f) = true := by decide

/-- Source: DL 171/1997 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Silver specimens of the 100$00 and 200$00 coins:
fineness 925/1000, 36 mm, 26,5 g, ± 1 % in mass and fineness. -/
def silverSpecimen100_200 : CoinSpec := ⟨360, 26500, 10⟩
/-- Source: DL 171/1997 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Specimens of the 1000$00 coin: fineness 925/1000,
40 mm, 28 g, ± 1 %. -/
def silverSpecimen1000 : CoinSpec := ⟨400, 28000, 10⟩
/-- Source: DL 171/1997 [corpo] art. 7 n.os 2-3 (vigor 1900-01-01). Fineness of all silver specimens, permille. -/
def specimenFineness171 : Nat := 925

/-- The 1000$00 specimen has the same size and mass as the circulating coin; only the fineness differs. -/
theorem specimen1000_differs_only_in_fineness :
    silverSpecimen1000.diameterDmm = coin1000.diameterDmm ∧ silverSpecimen1000.massMg = coin1000.massMg ∧
    specimenFineness171 ≠ coin1000Fineness := by decide

/-- Source: DL 147/1999 [corpo] art. 3 (vigor 1900-01-01). Emission limit of the 25 de Abril commemorative coin (read
for art. 4, which refers to it). -/
def emissionLimit147 : Escudos := 515000000

/-- Source: DL 147/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Up to 15 000 proof silver specimens of the 1000$00 coin,
within the emission limit. -/
def issueOk147 (circulating specimens : Nat) : Bool :=
  specimens ≤ 15000 && 1000 * (circulating + specimens) ≤ emissionLimit147

/-- Source: DL 147/1999 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Silver specimen (fineness 925/1000): 40 mm, 27 g,
tolerance ± 1/100 in mass and fineness. -/
def silverSpecimen147 : CoinSpec := ⟨400, 27000, 10⟩

theorem specimens147_within_limit : issueOk147 500000 15000 = true ∧ issueOk147 500001 15000 = false := by decide

/-! ## DL 71/1998, DL 572-A/1999: dates -/

/-- Source: DL 71/1998 [corpo] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 1998-03-26). -/
def entryIntoForce71_1998 : Date := (Date.mk 1998 3 26).addDays 30

theorem entryIntoForce71_1998_value : entryIntoForce71_1998 = ⟨1998, 4, 25⟩ := by decide

/-- Source: DL 572-A/1999 [corpo] art. 5 (vigor 1900-01-01). Entry into force the day after publication (DR of
1999-12-29). -/
def entryIntoForce572A : Date := (Date.mk 1999 12 29).addDays 1

/-- Source: DL 572-A/1999 [corpo] art. 1 n.º 1 (vigor 1900-01-01). EPAC is dissolved with effect from 28 December 1999. -/
def epacDissolutionEffect : Date := ⟨1999, 12, 28⟩

/-- Source: DL 572-A/1999 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Registration of the dissolution (no public deed) must be
requested within seven days after the entry into force. -/
def epacRegistrationDeadline : Date := entryIntoForce572A.addDays 7

theorem epac_dates :
    entryIntoForce572A = ⟨1999, 12, 30⟩ ∧ epacRegistrationDeadline = ⟨2000, 1, 6⟩ ∧
    epacDissolutionEffect < entryIntoForce572A := by decide +kernel

/-! ## DL 196/2000 art. 2: coimas -/

inductive Offender | singular | colectiva  -- colectiva includes associations without legal personality
  deriving DecidableEq, Repr

/-- Source: DL 196/2000 [corpo] art. 2 (vigor 1900-01-01). Coima frame (min, max) in escudos for the contra-ordenações of
Lei 12-B/2000 art. 1 n.º 1: 20-50 M (singular), 30-80 M (colectiva); reduced to 1-5 M and 1,5-8 M when the conduct is an
ancestral practice of a local tradition held every year without interruption. -/
def coimaFrame (o : Offender) (ancestralTradition : Bool) : Escudos × Escudos :=
  match o, ancestralTradition with
  | .singular, false => (20000000, 50000000)
  | .colectiva, false => (30000000, 80000000)
  | .singular, true => (1000000, 5000000)
  | .colectiva, true => (1500000, 8000000)

/-- The reduced frames lie wholly below the ordinary ones (the reduced maximum for a colectiva, 8 M, is below the
ordinary minimum for a singular person, 20 M). -/
theorem reduced_below_ordinary :
    ∀ o o' : Offender, (coimaFrame o true).2 < (coimaFrame o' false).1 := by
  intro o o'; cases o <;> cases o' <;> decide

/-- Minimum divided by 20, maximum by 10, for both kinds of offender. -/
theorem reduction_ratios :
    ∀ o : Offender, (coimaFrame o false).1 = 20 * (coimaFrame o true).1 ∧
      (coimaFrame o false).2 = 10 * (coimaFrame o true).2 := by
  intro o; cases o <;> decide

end Law.Acts.Varios.P2063
