import Law.Common

/-!
# Varios batch 2006: DL 115/2005 arts. 1, 2, 4, 6, 7, 8; DL 113/2005 arts. 3, 4, 5; DL 70/2006 (annex,
# FMD statutes) arts. 5, 9, 12, 15, 17; DL 169/2006 art. 8; DL 28/2007 art. 10; DL 193/2007 art. 2;
# DL 377/2007 art. 4; DL 336/2007 decreto art. 3 and annex arts. 2, 10, 12, 14

## Articles formalized
* DL 115/2005 (six-month waiver of the RSTI contribution for farmers): art. 1 (scope, six months, six-month
  prior registration), art. 2 (cumulative eligibility conditions, per spouse), art. 4 (regularisation counts as
  regularised, at most 36 instalments, interest waiver conditional on payment), art. 6 (request until
  2005-11-30, after the DRA decision of art. 7 n.º 1), art. 7 (20-day instruction, extendable by at most 10),
  art. 8 (30-day decision, effects from the first day of the following month).
* DL 113/2005 (special compensation for security forces): art. 3 (beneficiary shares, envelope opened only on
  death, 30-day term to provide forms), art. 4 (250 × RMMG on death; invalidity 150 × RMMG + 2,8 × RMMG per
  remaining year of service, capped at 250 × RMMG; remainder on later death), art. 5 n.º 2 (30-day inquiry).
* DL 70/2006 annex: art. 5 a), b), d) i) (endowments, 30-year right of use), art. 9 (three members, five-year
  mandate, no remuneration), art. 12 (quorum 2, majority, casting vote), art. 15 n.ºs 4, 5, 8 (casting vote,
  five-year representation, non-voting vogais), art. 17 (ordinary meetings in March and November, convening by
  the president or at least four members, simple majority of those present, 20-day opinion term).
* DL 169/2006 art. 8 (transitional terms: 30 days, 2006-12-31, 2006-10-30).
* DL 28/2007 art. 10 and DL 377/2007 art. 4 n.º 2 (30 and 60 days after publication).
* DL 193/2007 art. 2 a) to c) (additive / complete / complementary feed classification).
* DL 336/2007: decreto art. 3 (ban on side-facing seats and its exceptions, exemption until 2010-10-20), annex
  art. 2 (motor vehicle), art. 10 b) i) and c) (5 % mass tolerance; seat orientation by angle), art. 12 n.ºs 4 to 12
  (energy dissipation, curvature radii and their exceptions), art. 14 (head-restraint heights, gaps, width,
  displacement, transitional values).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de / após" a date does not count that date (last day = date + N). "Até" a
  date is inclusive.
* Publication dates are read from the DB header of each act: DL 115/2005 2005-07-14 (in force the next day,
  art. 11, read in this session), DL 113/2005 2005-07-13, DL 169/2006 2006-08-17 (in force the next day, art. 10,
  read in this session), DL 28/2007 2007-02-12, DL 377/2007 2007-11-09.
* DL 115/2005 art. 1 n.º 3 «inscritos ... nos seis meses anteriores» is read as registered throughout the six
  months before entry into force, i.e. registered on or before 2005-01-15. The six-month waiver runs from the
  art. 8 n.º 3 start date to the day before the same day six months later.
* DL 115/2005 art. 2 e): the loss is in milli-percent (`Rate`); 20 % in disadvantaged regions, 30 % elsewhere.
  The UDE size is an input in whole UDE times 1 (the 1 UDE = 1 200 € conversion of art. 3 is not needed).
* DL 113/2005 art. 4: amounts are computed in tenths of a cent (the 2,8 index makes cents non-integral);
  `RMMG` is a parameter, the one in force at the date of the facts (n.º 5).
* DL 70/2006 art. 12 and 17: "maioria" / "maioria simples" read as more yes than no votes among those voting;
  the casting vote breaks a tie only. Art. 15 n.º 8: board vogais sit without vote and are not counted.
* DL 336/2007 annex art. 10 c): the angle is in whole degrees, 0 = facing forward, 180 = facing rearward;
  "inferior a +10° ou −10°" is read as strictly within 10° of the axis. Art. 12 n.º 5: "3 m." is read as 3 ms.
  Radii are in tenths of a millimetre.
* DL 336/2007 annex art. 14 n.º 4: where the roof, windows or structure prevent the base height, the height may be
  reduced provided the clearance does not exceed 25 mm; that obstruction is an input.

## Findings
None.

## Notes (not findings)
* DL 115/2005 art. 8 n.º 3 says «sem prejuízo do disposto no número seguinte», but n.º 4 only provides for
  communication of the final decision to the DRA; the cross-reference qualifies nothing.
* DL 115/2005: from a request on the last day (2005-11-30), the art. 7 and art. 8 maximum terms put the start of the
  waiver at 2006-02-01 at the latest (`latest_waiver_start`) (assuming the DRA forwards it on the last instruction day).
* DL 113/2005 art. 4: the invalidity cap of 250 × RMMG binds from 36 remaining years of service
  (`invalidity_cap_binds_iff`); invalidity never exceeds the death compensation, so the n.º 4 remainder is never
  negative (`remainder_nonneg`). Art. 3 does not require the declared shares to sum to 100 %; `sharesComplete` is
  provided but not imposed.
* DL 336/2007 annex art. 10 c): a seat at exactly 10° from the axis is neither forward- nor rearward-facing and so is
  side-facing (`ten_degrees_is_side`).
* DL 336/2007 annex art. 14 n.ºs 20 and 21: the transitional 750/700 mm values ended on 2001-10-01 at the latest,
  before the decree's publication (2007-10-11): spent text. Art. 14 n.º 6 (rear central seats, 700 mm) derogates
  from n.º 3 b) (`rear_centre_derogation`).
* DL 336/2007 decreto art. 3 n.º 4: the exemption of n.º 3 expired on 2010-10-20 unless extended (extension is an input).

## Left out
DL 115/2005 art. 6 n.ºs 2, 3, art. 7 n.º 2, art. 8 n.ºs 1, 4 (procedure); DL 113/2005 art. 3 n.ºs 3, 4, art. 5
n.ºs 1, 3 to 5 (procedure, competence); DL 70/2006 art. 5 c), e) to j) (patrimony items without amounts), art. 9 n.ºs
2, 3, art. 15 n.ºs 1 to 3, 6, 7, 9 (designation, composition); DL 169/2006 art. 8 n.º 1 beyond the entry-into-force
cutoff; DL 193/2007 art. 2 d) to m); DL 377/2007 art. 4 n.ºs 1, 3; DL 336/2007 annex art. 10 other definitions,
art. 12 n.ºs 1 to 3, 13 to 18, art. 14 n.ºs 1, 7, 11 to 13, 16 to 19 (test procedures in the annexes).
DL 49/2007 art. 9 is triaged (reference-only).
-/

namespace Law.Acts.Varios.P2006

open Law

/-! ## Helpers -/

/-- The same calendar day `k` months later (day clamped to the month length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- First day of the month following the month of `t`. -/
def firstDayOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## DL 115/2005 -/

/-- Source: DL 115/2005 [corpo] art. 11 (vigor 1900-01-01). Entry into force the day after publication (2005-07-14). -/
def dl115EntryIntoForce : Date := Date.addDays ⟨2005, 7, 14⟩ 1

/-- Regional agriculture directorates named in art. 1 n.º 1 (others: `other`). -/
inductive DRA where
  | trasOsMontes | beiraInterior | ribatejoOeste | alentejo | algarve | other
  deriving DecidableEq, Repr

/-- Source: DL 115/2005 [corpo] art. 1 n.º 1 (vigor 1900-01-01). The farm must lie in one of the five DRA areas. -/
def DRA.covered : DRA → Bool
  | .other => false
  | _ => true

/-- Source: DL 115/2005 [corpo] art. 1 n.º 1 (vigor 1900-01-01). The waiver lasts six months. -/
def waiverMonths : Nat := 6

/-- Source: DL 115/2005 [corpo] art. 1 n.º 3 (vigor 1900-01-01). Registered with social security throughout the six
months before entry into force (registration on or before 2005-01-15). -/
def registeredSixMonthsBefore (registration : Date) : Bool :=
  decide (registration ≤ (⟨2005, 1, 15⟩ : Date))

/-- Applicant data for art. 2. -/
structure Farmer where
  ude : Nat                     -- farm size in UDE
  otherWorkIncome : Bool        -- b)
  contributionsRegular : Bool   -- c)
  requestedRegularisation : Bool -- art. 4 n.º 1
  baseCents : Cents             -- d) contribution base
  disadvantagedRegion : Bool    -- e)
  productionLoss : Rate         -- e) loss vs. three-year average, milli-percent
  pensioner : Bool              -- f)
  deriving Repr

/-- Source: DL 115/2005 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Requesting regularisation of debts counts as having
the contributory situation regularised. -/
def Farmer.regularised (f : Farmer) : Bool := f.contributionsRegular || f.requestedRegularisation

/-- Source: DL 115/2005 [corpo] art. 2 n.º 1 e) (vigor 2005-11-05). Minimum loss: 20 % in disadvantaged regions,
30 % elsewhere. -/
def minLoss (disadvantaged : Bool) : Rate := if disadvantaged then 20000 else 30000

/-- Source: DL 115/2005 [corpo] art. 2 n.º 1 (vigor 2005-11-05). Cumulative conditions a) to f); assessed per spouse
(n.º 2: one spouse's failure does not affect the other). `rmmg` in cents. -/
def eligibleArt2 (rmmg : Cents) (f : Farmer) : Bool :=
  decide (f.ude ≤ 16) && !f.otherWorkIncome && f.regularised &&
  decide (f.baseCents ≤ 2 * rmmg) && decide (minLoss f.disadvantagedRegion ≤ f.productionLoss) && !f.pensioner

/-- Source: DL 115/2005 [corpo] art. 1 n.ºs 1, 3 (vigor 1900-01-01). Within the waiver's scope: RSTI farmer or
spouse, farm in a covered DRA, art. 2 conditions met, six-month prior registration. -/
def inScope (rmmg : Cents) (rsti : Bool) (dra : DRA) (registration : Date) (f : Farmer) : Bool :=
  rsti && dra.covered && eligibleArt2 rmmg f && registeredSixMonthsBefore registration

/-- Source: DL 115/2005 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Deferred payment of debts in at most 36 monthly
instalments. -/
def instalmentsAllowed (n : Nat) : Bool := decide (1 ≤ n) && decide (n ≤ 36)

/-- Source: DL 115/2005 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Late-payment interest is waived only if the debt is
actually paid on the approved terms. -/
def interestWaived (deferredPaymentApproved paidAsApproved : Bool) : Bool :=
  deferredPaymentApproved && paidAsApproved

/-- Source: DL 115/2005 [corpo] art. 6 n.º 1 (vigor 2005-11-05). Last day to file the request. -/
def requestDeadline : Date := ⟨2005, 11, 30⟩

/-- Source: DL 115/2005 [corpo] art. 6 n.º 1 (vigor 2005-11-05); art. 7 n.º 1 (vigor 1900-01-01). A request is
admissible if filed by 2005-11-30 at the DRA of the farm, preceded by the DRA decision on art. 2 e). -/
def requestAdmissible (filed : Date) (draLossDecisionBefore : Bool) : Bool :=
  decide (filed ≤ requestDeadline) && draLossDecisionBefore

/-- Source: DL 115/2005 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Instruction within 20 days of receipt, extendable
by at most 10 days. -/
def instructionDeadline (receipt : Date) (extension : Nat) : Option Date :=
  if extension ≤ 10 then some (Date.addDays receipt (20 + extension)) else none

/-- Source: DL 115/2005 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Social security decides within 30 days of receipt. -/
def decisionDeadline (ssReceipt : Date) : Date := Date.addDays ssReceipt 30

/-- Source: DL 115/2005 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The waiver takes effect on the first day of the month
after approval. -/
def waiverStart (approval : Date) : Date := firstDayOfNextMonth approval

/-- Source: DL 115/2005 [corpo] art. 1 n.º 1 (vigor 1900-01-01); art. 8 n.º 3 (vigor 1900-01-01). The waiver covers
the months from its start, exclusive end six months later. -/
def waiverEndExclusive (approval : Date) : Date := addMonths (waiverStart approval) waiverMonths

/-- A request filed on the last day, instructed in the maximum 30 days, forwarded that day and decided on the last
day: the waiver starts 2006-02-01 and runs until 2006-07-31. -/
theorem latest_waiver_start :
    instructionDeadline requestDeadline 10 = some ⟨2005, 12, 30⟩ ∧
    decisionDeadline ⟨2005, 12, 30⟩ = ⟨2006, 1, 29⟩ ∧
    waiverStart ⟨2006, 1, 29⟩ = ⟨2006, 2, 1⟩ ∧
    waiverEndExclusive ⟨2006, 1, 29⟩ = ⟨2006, 8, 1⟩ := by decide +kernel

/-- The loss threshold is lower in disadvantaged regions: a 25 % loss qualifies there only. -/
theorem loss_threshold_cliff : minLoss true ≤ 25000 ∧ ¬ (minLoss false ≤ 25000) := by decide

/-- Entry into force is 2005-07-15. -/
theorem dl115_in_force : dl115EntryIntoForce = ⟨2005, 7, 15⟩ := by decide +kernel

/-! ## DL 113/2005 -/

/-- Source: DL 113/2005 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Payment to a beneficiary of `pct` % of the
compensation (truncated to the cent). -/
def beneficiaryShare (compensation : Cents) (pct : Nat) : Cents := compensation * pct / 100

/-- Source: DL 113/2005 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Whether declared percentages cover the whole
compensation (the article does not require it). -/
def sharesComplete (pcts : List Nat) : Bool := pcts.foldl (· + ·) 0 == 100

/-- Source: DL 113/2005 [corpo] art. 3 n.º 5 (vigor 1900-01-01). The sealed envelope is opened only on death. -/
def envelopeMayBeOpened (agentDied : Bool) : Bool := agentDied

/-- Source: DL 113/2005 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Forms must be provided within 30 days of
publication (2005-07-13). -/
def formsDeadline : Date := Date.addDays ⟨2005, 7, 13⟩ 30

theorem formsDeadline_eq : formsDeadline = ⟨2005, 8, 12⟩ := by decide +kernel

/-- Source: DL 113/2005 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Death compensation, in tenths of a cent:
250 × RMMG. -/
def deathCompensation (rmmg : Cents) : Int := 2500 * rmmg

/-- Source: DL 113/2005 [corpo] art. 4 n.ºs 2, 3 (vigor 1900-01-01). Invalidity multiple of RMMG in tenths:
150 + 2,8 per remaining year of service, capped at 250. -/
def invalidityTenths (remainingYears : Nat) : Nat := min (1500 + 28 * remainingYears) 2500

/-- Source: DL 113/2005 [corpo] art. 4 n.ºs 2, 3, 5 (vigor 1900-01-01). Permanent invalidity compensation, in tenths
of a cent, with the RMMG in force at the date of the facts. -/
def invalidityCompensation (rmmg : Cents) (remainingYears : Nat) : Int :=
  (invalidityTenths remainingYears : Int) * rmmg

/-- Source: DL 113/2005 [corpo] art. 4 n.º 4 (vigor 1900-01-01). If death follows the invalidity from the same facts,
the beneficiaries receive the remaining difference. -/
def deathAfterInvalidityRemainder (rmmg : Cents) (remainingYears : Nat) : Int :=
  deathCompensation rmmg - invalidityCompensation rmmg remainingYears

theorem invalidity_bounds (y : Nat) : 1500 ≤ invalidityTenths y ∧ invalidityTenths y ≤ 2500 := by
  unfold invalidityTenths; omega

/-- The 250 × RMMG cap binds exactly from 36 remaining years of service. -/
theorem invalidity_cap_binds_iff (y : Nat) : invalidityTenths y = 2500 ↔ 36 ≤ y := by
  unfold invalidityTenths; omega

theorem invalidity_monotone (a b : Nat) (h : a ≤ b) : invalidityTenths a ≤ invalidityTenths b := by
  unfold invalidityTenths; omega

/-- The death remainder of n.º 4 is never negative. -/
theorem remainder_nonneg (rmmg : Cents) (h : 0 ≤ rmmg) (y : Nat) :
    0 ≤ deathAfterInvalidityRemainder rmmg y := by
  unfold deathAfterInvalidityRemainder deathCompensation invalidityCompensation
  have hb := (invalidity_bounds y).2
  have : ((invalidityTenths y : Nat) : Int) ≤ 2500 := by omega
  have := Int.mul_le_mul_of_nonneg_right this h
  omega

/-- Source: DL 113/2005 [corpo] art. 5 n.º 2 (vigor 2025-03-11). The inquiry instructor concludes within 30 days
(trigger: appointment, a parameter). -/
def inquiryDeadline (appointment : Date) : Date := Date.addDays appointment 30

/-! ## DL 70/2006 annex (FMD statutes) -/

/-- Source: DL 70/2006 [anexo] art. 5 a) (vigor 2015-02-07). State's initial endowment, euro, by year (1st, 2nd). -/
def stateEndowment : Nat × Nat := (300000, 200000)

/-- Source: DL 70/2006 [anexo] art. 5 b) (vigor 2015-02-07). Global endowment of the other founders, euro, which may
be spread over at most two years. -/
def otherFoundersEndowment : Nat := 500000

/-- Source: DL 70/2006 [anexo] art. 5 b) (vigor 2015-02-07). A spread of the other founders' endowment is valid if it
totals the global amount over at most two years. -/
def otherFoundersSpreadValid (years : List Nat) : Bool :=
  decide (years.length ≤ 2) && years.foldl (· + ·) 0 == otherFoundersEndowment

/-- Source: DL 70/2006 [anexo] art. 5 d) i) (vigor 2015-02-07). Right of use of «Casa da Companhia»: 30 years,
renewable for equal periods. -/
def casaCompanhiaTermYears (renewals : Nat) : Nat := 30 * (renewals + 1)

theorem state_endowment_total : stateEndowment.1 + stateEndowment.2 = 500000 := by decide

/-- Source: DL 70/2006 [anexo] art. 9 n.ºs 1, 4 (vigor 2015-02-07). Board: president and two vogais; five-year
mandate. -/
def boardMembers : Nat := 3
/-- Source: DL 70/2006 [anexo] art. 9 n.º 4 (vigor 2015-02-07). Board mandate, years. -/
def boardMandateYears : Nat := 5

/-- Source: DL 70/2006 [anexo] art. 9 n.º 5 (vigor 2015-02-07). No remuneration or attendance fees; only travel
expenses are reimbursed. -/
def boardPayment (travelExpenses : Cents) : Cents := travelExpenses

/-- Source: DL 70/2006 [anexo] art. 12 n.ºs 1, 2 (vigor 2015-02-07). Board resolution: quorum of two members,
majority of votes, president's casting vote on a tie. -/
def boardResolves (present yes no : Nat) (presidentPresent presidentYes : Bool) : Bool :=
  decide (2 ≤ present) && decide (present ≤ boardMembers) && decide (yes + no ≤ present) &&
  (decide (yes > no) || (decide (yes = no) && presidentPresent && presidentYes))

/-- With only the president and one vogal present and split, the president decides. -/
theorem two_present_split_president_decides (p : Bool) :
    boardResolves 2 1 1 true p = p := by cases p <;> decide

/-- A single member cannot resolve. -/
theorem no_quorum_one (y n : Nat) (pp py : Bool) : boardResolves 1 y n pp py = false := by
  simp [boardResolves]

/-- Source: DL 70/2006 [anexo] art. 15 n.º 5 (vigor 2015-02-07). Representatives of corporate members serve five-year
renewable mandates. -/
def representativeMandateYears : Nat := 5

/-- Source: DL 70/2006 [anexo] art. 15 n.º 8 (vigor 2015-02-07). Board vogais sit on the consultative council
without vote. -/
def votesInCouncil (isBoardVogal : Bool) : Bool := !isBoardVogal

/-- Source: DL 70/2006 [anexo] art. 17 n.º 1 (vigor 2015-02-07). Ordinary meetings in March and November. -/
def ordinaryMeetingMonth (m : Nat) : Bool := m == 3 || m == 11

/-- Source: DL 70/2006 [anexo] art. 17 n.º 1 (vigor 2015-02-07). An extraordinary meeting is validly convened by the
president or by at least four members. -/
def extraordinaryConvened (byPresident : Bool) (requestingMembers : Nat) : Bool :=
  byPresident || decide (4 ≤ requestingMembers)

/-- Source: DL 70/2006 [anexo] art. 17 n.º 3 (vigor 2015-02-07); art. 15 n.º 4 (vigor 2015-02-07). Council
resolutions by simple majority of voting members present; the council president's casting vote breaks a tie. -/
def councilResolves (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentYes)

/-- Source: DL 70/2006 [anexo] art. 17 n.º 4 (vigor 2015-02-07). The council's opinion is due within 20 days of the
president's request. -/
def councilOpinionDeadline (request : Date) : Date := Date.addDays request 20

/-! ## DL 169/2006 art. 8 -/

/-- Source: DL 169/2006 [corpo] art. 10 (vigor 1900-01-01). In force the day after publication (2006-08-17). -/
def dl169EntryIntoForce : Date := Date.addDays ⟨2006, 8, 17⟩ 1

/-- Source: DL 169/2006 [corpo] art. 8 n.º 1 (vigor 1900-01-01). New art. 11 of DL 41/84 does not apply to
appointments from external competitions already open at entry into force. -/
def newArt11Applies (competitionExternal : Bool) (competitionOpened : Date) : Bool :=
  !(competitionExternal && decide (competitionOpened ≤ dl169EntryIntoForce))

/-- Source: DL 169/2006 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Services report the task/avença contracts they need
within 30 days of entry into force. -/
def contractsReportDeadline : Date := Date.addDays dl169EntryIntoForce 30

/-- Source: DL 169/2006 [corpo] art. 8 n.º 3 (vigor 1900-01-01). An avença contract must be terminated by
2006-12-31 if it was not reported or was judged unnecessary. -/
def avencaMustCease (reported judgedNecessary : Bool) : Bool := !(reported && judgedNecessary)

/-- Source: DL 169/2006 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Termination deadline. -/
def avencaCessationDeadline : Date := ⟨2006, 12, 31⟩

/-- Source: DL 169/2006 [corpo] art. 8 n.º 4 (vigor 1900-01-01). DL 323/95 keeps applying to operations whose
financing request was filed by entry into force and which are contracted by 2006-10-30. -/
def dl323Applies (requestFiled contracted : Date) : Bool :=
  decide (requestFiled ≤ dl169EntryIntoForce) && decide (contracted ≤ (⟨2006, 10, 30⟩ : Date))

theorem dl169_dates : dl169EntryIntoForce = ⟨2006, 8, 18⟩ ∧ contractsReportDeadline = ⟨2006, 9, 17⟩ := by
  decide +kernel

/-! ## DL 28/2007, DL 377/2007 -/

/-- Source: DL 28/2007 [corpo] art. 10 (vigor 1900-01-01). In force 30 days after publication (2007-02-12). -/
def dl28EntryIntoForce : Date := Date.addDays ⟨2007, 2, 12⟩ 30

theorem dl28_in_force : dl28EntryIntoForce = ⟨2007, 3, 14⟩ := by decide +kernel

/-- Source: DL 377/2007 [corpo] art. 4 n.º 2 (vigor 2019-01-01). The implementing portarias and regulation are due
within 60 days of publication (2007-11-09). -/
def dl377RegulationDeadline : Date := Date.addDays ⟨2007, 11, 9⟩ 60

theorem dl377_deadline : dl377RegulationDeadline = ⟨2008, 1, 8⟩ := by decide +kernel

/-! ## DL 193/2007 art. 2 -/

/-- Source: DL 193/2007 [decreto] art. 2 a) (vigor 1900-01-01). An additive: not a feed material nor a premix,
intentionally added to feed or water, performing at least one listed function (i to vii). -/
def isAdditive (feedMaterialOrPremix intentionallyAdded : Bool) (functions : List Bool) : Bool :=
  !feedMaterialOrPremix && intentionallyAdded && functions.any id

/-- Feed type for compound feed. -/
inductive CompoundKind where
  | complete | complementary | neither
  deriving DecidableEq, Repr

/-- Source: DL 193/2007 [decreto] art. 2 b), c) (vigor 1900-01-01). Complete if it suffices for the daily ration;
complementary if highly concentrated and sufficient only combined with other feed. -/
def classifyMix (sufficesForRation highConcentration : Bool) : CompoundKind :=
  if sufficesForRation then .complete
  else if highConcentration then .complementary else .neither

/-! ## DL 336/2007 -/

/-- Vehicle categories distinguished by decreto art. 3. -/
inductive Category where
  | M1 | N1 | M2 | M3 | other
  deriving DecidableEq, Repr

/-- Bus classes. -/
inductive BusClass where
  | III | B | other
  deriving DecidableEq, Repr

/-- Source: DL 336/2007 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Categories in which side-facing seats are banned:
M1, N1, and M2/M3 of class III or B. -/
def sideSeatBanCategory (c : Category) (k : BusClass) : Bool :=
  match c with
  | .M1 | .N1 => true
  | .M2 | .M3 => k == .III || k == .B
  | .other => false

/-- Data for the exemption of decreto art. 3 n.º 3. -/
structure CoachLayout where
  maxMassKg : Nat
  groupedAtRear : Bool
  sideSeats : Nat
  headRestraint : Bool
  twoPointRetractorBelt : Bool
  deriving Repr

/-- Source: DL 336/2007 [decreto] art. 3 n.ºs 3, 4 (vigor 1900-01-01). Exemption for M3 class III/B coaches over 10 t
with at most 10 side-facing seats grouped at the rear and equipped, until 2010-10-20 unless extended. -/
def heavyCoachExempt (c : Category) (k : BusClass) (l : CoachLayout) (d : Date) (extended : Bool) : Bool :=
  c == .M3 && (k == .III || k == .B) && decide (l.maxMassKg > 10000) && l.groupedAtRear &&
  decide (l.sideSeats ≤ 10) && l.headRestraint && l.twoPointRetractorBelt &&
  (decide (d ≤ (⟨2010, 10, 20⟩ : Date)) || extended)

/-- Source: DL 336/2007 [decreto] art. 3 (vigor 1900-01-01). Side-facing seats are prohibited unless an ambulance,
an art. 23 vehicle, or the heavy-coach exemption applies. -/
def sideSeatsProhibited (c : Category) (k : BusClass) (ambulanceOrArt23 : Bool) (l : CoachLayout) (d : Date)
    (extended : Bool) : Bool :=
  sideSeatBanCategory c k && !ambulanceOrArt23 && !heavyCoachExempt c k l d extended

/-- After 2010-10-20, without extension, a compliant heavy coach loses the exemption. -/
theorem coach_exemption_expires :
    let l : CoachLayout := ⟨18000, true, 10, true, true⟩
    sideSeatsProhibited .M3 .III false l ⟨2010, 10, 20⟩ false = false ∧
    sideSeatsProhibited .M3 .III false l ⟨2010, 10, 21⟩ false = true := by decide

/-- Source: DL 336/2007 [anexo] art. 2 (vigor 1900-01-01). Motor vehicle: at least four wheels, design speed above
25 km/h, not rail, not an agricultural/forestry tractor, not a mobile machine. -/
def isMotorVehicle (wheels maxSpeedKmh : Nat) (rail tractor mobileMachine : Bool) : Bool :=
  decide (4 ≤ wheels) && decide (maxSpeedKmh > 25) && !rail && !tractor && !mobileMachine

theorem speed_25_excluded : isMotorVehicle 4 25 false false false = false := by decide

/-- Source: DL 336/2007 [anexo] art. 10 b) i) (vigor 1900-01-01). Seat mass differences up to 5 % of the
homologated seat type are not significant. -/
def massDifferenceInsignificant (homologatedMass diff : Nat) : Bool := decide (100 * diff ≤ 5 * homologatedMass)

/-- Seat orientation. -/
inductive Orientation where
  | forward | rearward | side
  deriving DecidableEq, Repr

/-- Source: DL 336/2007 [anexo] art. 10 c) (vigor 1900-01-01). Orientation from the angle (degrees, 0..359, 0 =
forward) between the seat and vehicle symmetry planes: strictly within 10° of forward or of rearward, else side. -/
def orientation (angle : Nat) : Orientation :=
  let a := angle % 360
  if a < 10 ∨ a > 350 then .forward
  else if 170 < a ∧ a < 190 then .rearward
  else .side

theorem ten_degrees_is_side : orientation 10 = .side ∧ orientation 350 = .side ∧ orientation 9 = .forward := by
  decide

/-- Back-of-seat zones of annex VII point 8.1. -/
inductive Zone where
  | z1 | z2 | z3
  deriving DecidableEq, Repr

/-- Source: DL 336/2007 [anexo] art. 12 n.º 7 (vigor 1900-01-01). Minimum curvature radius per zone, tenths of mm. -/
def minRadius : Zone → Nat
  | .z1 => 25
  | .z2 => 50
  | .z3 => 32

/-- Source: DL 336/2007 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Energy test passed: head-form deceleration not
above 80 g continuously for more than 3 ms, and no dangerous edges. -/
def energyTestPassed (msContinuouslyAbove80g : Nat) (dangerousEdges : Bool) : Bool :=
  decide (msContinuouslyAbove80g ≤ 3) && !dangerousEdges

/-- Data for a part of a seat back. -/
structure SeatBackPart where
  zone : Zone
  radius : Nat            -- tenths of mm
  rearOrBackToBack : Bool -- n.º 9 b)
  protrusion : Nat        -- tenths of mm, n.º 9 a)
  protrusionWidth : Nat   -- tenths of mm
  bluntEdges : Bool
  belowRPlane : Bool      -- n.º 9 c)
  flexibleWireMesh : Bool -- n.º 9 d)
  padded : Bool           -- n.º 10
  energyPassed : Bool
  deriving Repr

/-- Source: DL 336/2007 [anexo] art. 12 n.º 9 (vigor 1900-01-01). Parts exempt from the radius requirement. -/
def radiusExempt (p : SeatBackPart) : Bool :=
  (p.bluntEdges && decide (p.protrusion < 32) && decide (2 * p.protrusion ≤ p.protrusionWidth)) ||
  p.rearOrBackToBack || p.belowRPlane || p.flexibleWireMesh

/-- Source: DL 336/2007 [anexo] art. 12 n.ºs 7, 9, 10 (vigor 1900-01-01). Radius requirement: zone minimum, unless
exempt; in zone 2 radii down to 2,5 mm if the energy test is passed and the surface is padded. -/
def radiusCompliant (p : SeatBackPart) : Bool :=
  radiusExempt p || decide (minRadius p.zone ≤ p.radius) ||
  (p.zone == .z2 && decide (25 ≤ p.radius) && p.energyPassed && p.padded)

/-- Source: DL 336/2007 [anexo] art. 12 n.ºs 4, 6, 12 (vigor 1900-01-01). The zone-1 energy test is required except
for rear and back-to-back seats; M1 vehicles meeting DL 297/2001 are deemed compliant. -/
def energyTestRequired (zone : Zone) (rearOrBackToBack m1MeetsDl297 : Bool) : Bool :=
  zone == .z1 && !rearOrBackToBack && !m1MeetsDl297

/-- With the energy test and padding, zone 2 accepts the zone-1 radius. -/
theorem zone2_relief (p : SeatBackPart) (hz : p.zone = .z2) (hr : 25 ≤ p.radius) (he : p.energyPassed = true)
    (hp : p.padded = true) : radiusCompliant p = true := by
  simp [radiusCompliant, hz, hr, he, hp]

/-- Head-restraint data for annex art. 14. -/
structure HeadRestraint where
  front : Bool
  rearCentre : Bool
  adjustable : Bool
  seatAdjustable : Bool       -- n.º 5: seat with displacement/adjustment systems
  height : Nat                -- mm, best (highest) position for non-adjustable it is the only one
  lowestUsePosition : Nat     -- mm
  obstructed : Bool           -- n.º 4: roof/window/structure prevents the base height
  clearance : Nat             -- mm
  stowedBelow750 : Bool       -- a non-use position below 750 mm exists
  clearlySignalled : Bool     -- n.º 3 c)
  autoReturn : Bool           -- n.º 3 d)
  contactHeight : Nat         -- mm, n.º 8
  gapToBackrest : Nat         -- mm, n.ºs 9, 10
  halfWidth : Nat             -- mm each side, n.º 14
  displacement : Nat          -- mm, n.º 15
  deriving Repr

/-- Source: DL 336/2007 [anexo] art. 14 n.ºs 20, 21 (vigor 1900-01-01). Transitional period: before 1999-10-01 for
new vehicle models, before 2001-10-01 for all vehicles. -/
def inTransition (newModel : Bool) (d : Date) : Bool :=
  decide (d < (if newModel then (⟨1999, 10, 1⟩ : Date) else ⟨2001, 10, 1⟩))

/-- Source: DL 336/2007 [anexo] art. 14 n.ºs 2, 3 a), 6, 20, 21 (vigor 1900-01-01). Base minimum height: 800 mm front,
750 mm others, 700 mm rear central; front 750 / others 700 before 1999-10-01 (new models) or 2001-10-01 (all). -/
def baseHeight (front rearCentre newModel : Bool) (d : Date) : Nat :=
  if rearCentre then 700
  else if front then (if inTransition newModel d then 750 else 800)
  else (if inTransition newModel d then 700 else 750)

/-- Source: DL 336/2007 [anexo] art. 14 n.ºs 3 b), 5, 6, 21 (vigor 1900-01-01). Lowest admissible use position:
750 mm; 700 mm for seats with displacement/adjustment systems, rear central seats, or during the transition. -/
def minUseHeight (rearCentre seatAdjustable newModel : Bool) (d : Date) : Nat :=
  if rearCentre || seatAdjustable || inTransition newModel d then 700 else 750

/-- Source: DL 336/2007 [anexo] art. 14 (vigor 1900-01-01). Dimensional compliance of a head restraint. -/
def headRestraintCompliant (h : HeadRestraint) (newModel : Bool) (d : Date) : Bool :=
  let base := baseHeight h.front h.rearCentre newModel d
  -- n.ºs 2, 3 a), 4
  (decide (base ≤ h.height) || (h.obstructed && decide (h.clearance ≤ 25))) &&
  -- n.ºs 3 b), 5, 6 (use positions); non-adjustable ones have a single position
  (!h.adjustable || decide (minUseHeight h.rearCentre h.seatAdjustable newModel d ≤ h.lowestUsePosition)) &&
  -- n.º 3 c), d)
  (!h.adjustable || !h.stowedBelow750 ||
    (!h.front && h.clearlySignalled) || (h.front && h.autoReturn)) &&
  -- n.º 8
  (!h.adjustable || decide (100 ≤ h.contactHeight)) &&
  -- n.ºs 9, 10
  (if h.adjustable then decide (h.gapToBackrest ≤ 25) else decide (h.gapToBackrest ≤ 60)) &&
  -- n.º 14, 15
  decide (85 ≤ h.halfWidth) && decide (h.displacement < 102)

/-- Rear central seats may go to 700 mm, below the 750 mm general floor of n.º 3 b). -/
theorem rear_centre_derogation (d : Date) (n : Bool) :
    baseHeight false true n d = 700 ∧ minUseHeight true false n d = 700 := by
  simp [baseHeight, minUseHeight]

/-- After the transition, front seats need 800 mm and other seats 750 mm. -/
theorem post_transition_heights :
    baseHeight true false false ⟨2007, 10, 11⟩ = 800 ∧ baseHeight false false false ⟨2007, 10, 11⟩ = 750 := by
  decide

/-- The base height never falls below 700 mm nor exceeds 800 mm. -/
theorem base_height_range (f r n : Bool) (d : Date) :
    700 ≤ baseHeight f r n d ∧ baseHeight f r n d ≤ 800 := by
  unfold baseHeight
  cases f <;> cases r <;> cases inTransition n d <;> decide

end Law.Acts.Varios.P2006
