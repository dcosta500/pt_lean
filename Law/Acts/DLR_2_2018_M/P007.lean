import Law.Common

/-!
# Decreto Legislativo Regional n.º 2/2018/M (Madeira regional budget for 2018) — batch 007

## Articles formalized (context `corpo`)
6, 7, 9, 10, 21, 22, 25, 26, 27, 30, 40, 41, 43, 45, 46, 50, 52, 66, 68, 73, 76. Nothing triaged
(`results/triage/DLR_2_2018_M_007.jsonl` is empty).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`); `Cents × Rate` products are kept exact (10⁻⁵ cent), as
  the act never says how to round.
* Amounts the act takes from elsewhere (the net-debt increase allowed by the State Budget Law for 2018, the 2017
  unused balances, amounts paid in 2017) are inputs. Judgment facts ("situações devidamente justificadas", "interesse
  público", "casos excecionais") are `Bool` inputs.
* Art. 9: the three regimes are cumulative, so the result is a pair of requirements (prior authorization, prior
  favourable opinion). An SEER company outside general government with negative equity that borrows from a credit
  institution for more than a year needs both (`art9_both_requirements`). N.º 4: an act without the required step is
  ineffective.
* Art. 21: the frozen share is `dotação × rate`; the n.º 2 exclusions, the alínea exceptions, n.º 3 (SESARAM, alínea
  c) only) and n.º 4 (EU co-financed project with approved application: automatically unfrozen) give rate 0. N.os 5
  to 8 (discretionary extra freezes, substitutions and unfreezing) are left to judgment.
* Art. 25 to 27: "até (euro) X" is read as `amount ≤ X`.
* Art. 26 n.º 2: "não exceda 10 % do limite da competência inicial" is read as add-on cost ≤ 10 % of the authority's
  n.º 1 limit, so the n.º 1 authority keeps competence over a total up to 110 % of its limit
  (`art26_director_total_up_to_165k`).
* Art. 40 n.º 4: "seis meses após a data da emissão" is month arithmetic on the calendar date (`addMonths`), with
  the day kept as is; a day that does not exist in the target month (e.g. 31 August + 6 months) compares as after the
  last day of that month, i.e. the period is elapsed from the 1st of the following month.
* Art. 45: "31 de dezembro do ano letivo seguinte" is 31 December falling inside the school year (September to
  August) after the one in which the contract lapses; the payment date of n.º 2, "1 de janeiro do ano letivo
  seguinte", is then the very next day (`art45_payment_day_after_deadline`).
* Art. 52: the brackets are read on the monthly remuneration (the euro figures, 750 to 2 800, cannot be annual), and
  the rate applies to a base that is an input; DLR 42-A/2016/M art. 59 n.º 7 (read from the DB) makes the base the
  annual base remuneration of the previous year including holiday and Christmas allowances. The theorems use
  base = 14 × monthly (reading A) and, as a check, base = monthly (reading B, literal "com referência à remuneração").

## Findings
None.

## Notes (not findings)
* `art52_cliff_1400_readingA`, `art52_cliff_1400_readingB`, `art52_cliffs_readingA` (art. 52): one
  cent more of monthly pay crossing a bracket limit lowers the subsidy. At 1 400 € it goes from 196
  € to about 147 € under reading A, and from the 140 € floor to 10,50 € under reading B; every one
  of the five limits gives a drop under reading A. The drop is larger than the raise, so salary plus
  subsidy falls. This is not a finding: on either base, the drops are the arithmetic of the rates
  that n.º 1 fixes by bracket, and n.º 2 expressly gives the minimum of 140 € only to «as situações
  referidas nas alíneas a) a c)».
* Art. 46 n.º 7: alíneas g), h) and j) repeat alíneas c), d) and f) word for word, and i) repeats e) with "n.º 2" in
  place of "número anterior"; harmless duplication, encoded once.
* Art. 46 n.os 2 and 4 partition new contracts: n.º 2 covers identical object or counterparty, n.º 4 different
  object and counterparty (`art46_n2_n4_partition`).
* Art. 26 n.º 3 sends the excess to the authority that "nos termos do n.º 1" covers the total, but n.º 1 stops at
  300 000 €; above that no n.º 1 authority exists (`art26_n3_no_authority_above_300k`). Art. 26 is permissive
  ("podem ser autorizadas"), so the general competence rules apply; recorded as a note.
* Art. 43 n.º 7 sanctions "n.os 1 a 2" (i.e. n.os 1 and 2) with nullity, including the communications of n.º 2.
* Art. 6 n.º 1 and art. 7 a): the ceiling of art. 7 includes the art. 6 increase, so it is never below it.

## Left out
Art. 9 n.º 4 liability; art. 10 n.º 2; art. 21 n.os 5 to 8; art. 22 n.º 3; art. 27 n.º 1 scope list; art. 40 n.º 2
and n.º 3 (refer to DLR 42-A/2016/M art. 43 requirements); art. 41 n.os 1 and 4; art. 43 n.os 3 to 6; art. 46 n.os 3,
5, 8 to 13 beyond the flags encoded; art. 50 n.os 1 to 3, 5 to 7; art. 52 n.os 3 to 5 (scope of art. 59 and proration
by time served); art. 66 n.os 1, 2, 4: competence, reporting duties or references with no decidable condition.
-/

namespace Law.Acts.DLR_2_2018_M.P007

open Law

/-- Euros to cents. -/
def eur (x : Int) : Cents := x * 100

/-! ## Art. 6 and 7 — net debt and borrowing -/

/-- Source: DLR 2/2018/M [corpo] art. 6 n.º 1 (vigor 1900-01-01). Ceiling on the regional net-debt increase: the
amount resulting from the State Budget Law for 2018 (input) plus (n.º 2) the 2017 budgeted and unused balances. -/
def netDebtIncreaseCeiling (fromStateBudget2018 unusedBalances2017 : Cents) : Cents :=
  fromStateBudget2018 + unusedBalances2017

/-- Source: DLR 2/2018/M [corpo] art. 6 n.º 2 (vigor 1900-01-01). The net-debt increase is authorized when within
the ceiling. -/
def netDebtIncreaseAllowed (increase fromStateBudget2018 unusedBalances2017 : Cents) : Bool :=
  decide (increase ≤ netDebtIncreaseCeiling fromStateBudget2018 unusedBalances2017)

/-- Source: DLR 2/2018/M [corpo] art. 7 (vigor 1900-01-01). Borrowing ceiling: sum of a) the art. 6 increase,
b) regularization of overdue debts and liabilities, c) amortizations of regional debt in the year, d) other
debt-reducing operations at market acquisition cost. -/
def borrowingCeiling (art6Increase regularization amortizations otherReductions : Cents) : Cents :=
  art6Increase + regularization + amortizations + otherReductions

/-- Source: DLR 2/2018/M [corpo] art. 7 (vigor 1900-01-01). A loan is authorized when the total is within the
ceiling and its term is at most 50 years. -/
def loanAllowed (total art6Increase regularization amortizations otherReductions : Cents) (termYears : Nat) : Bool :=
  decide (total ≤ borrowingCeiling art6Increase regularization amortizations otherReductions) && decide (termYears ≤ 50)

/-- With non-negative components b) to d), the borrowing ceiling is never below the art. 6 increase. -/
theorem borrowing_ceiling_ge_art6 (a b c d : Cents) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    a ≤ borrowingCeiling a b c d := by
  unfold borrowingCeiling; unfold Cents at *; omega

/-! ## Art. 9 — borrowing by public entities -/

structure Art9Entity where
  inGeneralGovernment : Bool   -- "universo das administrações públicas em contas nacionais"
  regionalBusinessSector : Bool -- "setor empresarial da Região Autónoma da Madeira"
  publicEntity : Bool
  negativeEquity : Bool        -- annual negative own capital
  deriving Repr

structure Art9Operation where
  isDerivative : Bool
  lenderIsCreditInstitution : Bool
  termOverOneYear : Bool
  deriving Repr

/-- Source: DLR 2/2018/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). Prior authorization of the finance member: any
financing or derivative by a general-government entity (n.º 1), or financing from a credit institution by a
non-GG regional business-sector entity with negative equity (n.º 2). -/
def art9NeedsAuthorization (e : Art9Entity) (o : Art9Operation) : Bool :=
  e.inGeneralGovernment ||
  (!e.inGeneralGovernment && e.regionalBusinessSector && e.negativeEquity && !o.isDerivative &&
    o.lenderIsCreditInstitution)

/-- Source: DLR 2/2018/M [corpo] art. 9 n.º 3 (vigor 1900-01-01). Prior favourable opinion of the finance member:
financing over one year, or a derivative, by a public entity outside general government. -/
def art9NeedsOpinion (e : Art9Entity) (o : Art9Operation) : Bool :=
  e.publicEntity && !e.inGeneralGovernment && (o.isDerivative || o.termOverOneYear)

/-- Source: DLR 2/2018/M [corpo] art. 9 n.º 4 (vigor 1900-01-01). The act is effective only when every required
step was obtained; otherwise it is ineffective. -/
def art9Effective (e : Art9Entity) (o : Art9Operation) (authorized favourableOpinion : Bool) : Bool :=
  (!art9NeedsAuthorization e o || authorized) && (!art9NeedsOpinion e o || favourableOpinion)

/-- The regimes of n.º 2 and n.º 3 stack: a public SEER company outside GG with negative equity borrowing long-term
from a bank needs both the authorization and the favourable opinion. -/
theorem art9_both_requirements :
    let e : Art9Entity := ⟨false, true, true, true⟩
    let o : Art9Operation := ⟨false, true, true⟩
    art9NeedsAuthorization e o = true ∧ art9NeedsOpinion e o = true ∧
      art9Effective e o true false = false := by decide

/-! ## Art. 10 — active treasury operations -/

/-- Source: DLR 2/2018/M [corpo] art. 10 n.º 1 (vigor 1900-01-01). Active operations (with capitalized interest,
excluding treasury applications and credit restructurings or consolidations, which are not passed in) up to
200 million euros. -/
def activeOperationsAllowed (operations capitalizedInterest : Cents) : Bool :=
  decide (operations + capitalizedInterest ≤ eur 200000000)

/-! ## Art. 21 — budget freezes -/

inductive Art21Item where
  | overtime          -- a) 01.02.02
  | otherAllowances   -- b) 01.02.14
  | goodsAndServices  -- c) 02.01.00 / 02.02.00
  | currentTransfers  -- d) 04
  | subsidies         -- e) 05
  | capitalGoods      -- f) 07
  | capitalTransfers  -- g) 08
  deriving DecidableEq, Repr

structure Art21Line where
  item : Art21Item
  /-- d): personnel of autonomous funds or transfers to health autonomous funds; e): concession liabilities;
  g): co-financed projects. -/
  alineaException : Bool
  /-- One of the n.º 2 a) to h) purposes (prior-year debts, debt-paying programme contracts, rents and utilities,
  health items, Lei de Meios / cohesion fund, multi-year charges in execution in 2018, revenue-offset or own
  revenue, credit-line contracts). -/
  n2Excluded : Bool
  sesaram : Bool
  /-- n.º 4: EU co-financed project with approved application. -/
  euCofinancedApproved : Bool
  deriving Repr

/-- Source: DLR 2/2018/M [corpo] art. 21 n.º 1 (vigor 1900-01-01). Base freeze rate per item: 40 % overtime,
30 % subsidies, 20 % otherwise. -/
def art21BaseRate : Art21Item → Rate
  | .overtime => 40000
  | .subsidies => 30000
  | _ => 20000

/-- Source: DLR 2/2018/M [corpo] art. 21 n.º 2 (vigor 1900-01-01). Effective freeze rate, after the alínea
exceptions, the n.º 2 exclusions, n.º 3 (SESARAM exempt from alínea c)) and n.º 4 (automatic unfreezing). -/
def art21Rate (l : Art21Line) : Rate :=
  let excepted := l.alineaException &&
    (l.item == .currentTransfers || l.item == .subsidies || l.item == .capitalTransfers)
  if excepted || l.n2Excluded || (l.sesaram && l.item == .goodsAndServices) || l.euCofinancedApproved then 0
  else art21BaseRate l.item

/-- Source: DLR 2/2018/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). Frozen amount of an appropriation (exact,
10⁻⁵ cent). -/
def art21Frozen (l : Art21Line) (appropriation : Cents) : Int := appropriation * art21Rate l

/-- No line is frozen above 40 %. -/
theorem art21_frozen_le_40pct (l : Art21Line) (x : Cents) (hx : 0 ≤ x) :
    art21Frozen l x ≤ x * 40000 := by
  unfold art21Frozen
  have h : art21Rate l ≤ 40000 := by
    unfold art21Rate
    dsimp only
    split
    · decide
    · cases l.item <;> decide
  unfold Cents Rate at *
  exact Int.mul_le_mul_of_nonneg_left h hx

/-! ## Art. 22 — management balances -/

/-- Source: DLR 2/2018/M [corpo] art. 22 n.º 1 (vigor 1900-01-01). Delivery deadline for own-revenue balances of
autonomous funds and services. -/
def art22DeliveryDeadline : Date := ⟨2019, 4, 30⟩

/-- Source: DLR 2/2018/M [corpo] art. 22 n.º 2 (vigor 1900-01-01). Last day to request a waiver. -/
def art22WaiverRequestDeadline : Date := ⟨2019, 2, 28⟩

/-- Source: DLR 2/2018/M [corpo] art. 22 n.º 4 (vigor 1900-01-01). Delivery duty: not for general-government
entities (whose balances go first to prior-year debts), nor when a waiver requested by 28 Feb 2019 was granted. -/
def art22MustDeliver (inGeneralGovernment waiverGranted : Bool) (waiverRequested : Option Date) : Bool :=
  !inGeneralGovernment &&
  !(waiverGranted && match waiverRequested with
    | some d => decide (d ≤ art22WaiverRequestDeadline)
    | none => false)

/-- Source: DLR 2/2018/M [corpo] art. 22 n.º 1 (vigor 1900-01-01). Compliance: either no duty, or delivered by
30 April 2019. -/
def art22Compliant (inGeneralGovernment waiverGranted : Bool) (waiverRequested : Option Date)
    (delivered : Option Date) : Bool :=
  !art22MustDeliver inGeneralGovernment waiverGranted waiverRequested ||
  match delivered with
  | some d => decide (d ≤ art22DeliveryDeadline)
  | none => false

/-- A waiver granted on a late request (after 28 February 2019) does not lift the delivery duty. -/
theorem art22_late_waiver_ineffective :
    art22MustDeliver false true (some ⟨2019, 3, 1⟩) = true := by decide

/-! ## Art. 25 — competence in public procurement -/

inductive Art25Authority where
  | regionalDirector | sfaBoard | regionalSecretary | vicePresident | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). Spending limit of each authority (`none` =
unlimited, Council of the Regional Government). -/
def art25Limit : Art25Authority → Option Cents
  | .regionalDirector => some (eur 100000)
  | .sfaBoard => some (eur 200000)
  | .regionalSecretary => some (eur 3750000)
  | .vicePresident => some (eur 5000000)
  | .president => some (eur 7500000)
  | .council => none

/-- Source: DLR 2/2018/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Competence to authorize a procurement expense;
the article does not apply to public companies inside general government. -/
def art25Competent (a : Art25Authority) (amount : Cents) (gGovPublicCompany : Bool) : Bool :=
  !gGovPublicCompany && match art25Limit a with
    | some l => decide (amount ≤ l)
    | none => true

def art25Rank : Art25Authority → Nat
  | .regionalDirector => 0 | .sfaBoard => 1 | .regionalSecretary => 2
  | .vicePresident => 3 | .president => 4 | .council => 5

/-- The scale is cumulative: whatever a lower authority may authorize, every higher one may too. -/
theorem art25_monotone (a b : Art25Authority) (h : art25Rank a ≤ art25Rank b) (x : Cents) (g : Bool) :
    art25Competent a x g = true → art25Competent b x g = true := by
  intro hx
  cases a <;> cases b <;> cases g <;>
    simp [art25Rank, art25Competent, art25Limit, eur] at hx h ⊢ <;> unfold Cents at * <;> omega

/-! ## Art. 26 — expenses included in approved activity plans -/

inductive Art26Authority where
  | regionalDirector | sfaBoard
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 26 n.º 1 (vigor 1900-01-01). Limits for itemized expenses in approved activity
plans. -/
def art26Limit : Art26Authority → Cents
  | .regionalDirector => eur 150000
  | .sfaBoard => eur 300000

/-- Source: DLR 2/2018/M [corpo] art. 26 n.º 2 (vigor 1900-01-01). The initial authority keeps competence over
alterations, variants, price revisions and additional contracts whose total cost is at most 10 % of its n.º 1
limit; above that (n.º 3) the authority competent for the whole total decides. -/
def art26KeepsCompetence (a : Art26Authority) (initial addOns : Cents) : Bool :=
  decide (initial ≤ art26Limit a) && decide (addOns * 10 ≤ art26Limit a)

/-- Source: DLR 2/2018/M [corpo] art. 26 n.º 3 (vigor 1900-01-01). Authorities that, under n.º 1, cover a total. -/
def art26CoversTotal (total : Cents) : List Art26Authority :=
  [Art26Authority.regionalDirector, .sfaBoard].filter (fun a => decide (total ≤ art26Limit a))

/-- Through add-ons a regional director may end up authorizing a total of 165 000 €, above the 150 000 € limit. -/
theorem art26_director_total_up_to_165k :
    art26KeepsCompetence .regionalDirector (eur 150000) (eur 15000) = true ∧
    art26KeepsCompetence .regionalDirector (eur 150000) (eur 15000 + 1) = false := by decide

/-- Above 300 000 € no n.º 1 authority covers the total, so n.º 3 points to nobody in n.º 1. -/
theorem art26_n3_no_authority_above_300k (t : Cents) (h : eur 300000 < t) : art26CoversTotal t = [] := by
  unfold art26CoversTotal art26Limit eur at *
  unfold Cents at *
  have h1 : ¬ t ≤ 15000000 := by omega
  have h2 : ¬ t ≤ 30000000 := by omega
  simp [List.filter, h1, h2]

/-! ## Art. 27 — multi-year commitments -/

inductive Art27Authority where
  | regionalDirector | sfaBoard | presidentOrSecretary
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 27 n.º 2 (vigor 1900-01-01). Limits for expenses executing approved multi-year
plans, once the n.º 1 prior authorization is given (`none` = unlimited). -/
def art27Limit : Art27Authority → Option Cents
  | .regionalDirector => some (eur 500000)
  | .sfaBoard => some (eur 1000000)
  | .presidentOrSecretary => none

/-- Source: DLR 2/2018/M [corpo] art. 27 n.º 1 (vigor 1900-01-01). Prior authorization of the finance member is
needed for any multi-year commitment, except (n.º 4) for a general-government entity with no payment arrears whose
commitment involves only own revenue or EU co-financing (its own direction body decides). -/
def art27NeedsFinanceAuthorization (inGeneralGovernment hasArrears onlyOwnOrEuRevenue : Bool) : Bool :=
  !(inGeneralGovernment && !hasArrears && onlyOwnOrEuRevenue)

/-- Source: DLR 2/2018/M [corpo] art. 27 n.º 3 (vigor 1900-01-01). Validity of the prior authorization: for the
Social Security Institute (ISSM) it also requires the favourable opinion of the supervising member. -/
def art27AuthorizationValid (issm financeAuthorized tutelaFavourable : Bool) : Bool :=
  financeAuthorized && (!issm || tutelaFavourable)

/-- Source: DLR 2/2018/M [corpo] art. 27 n.º 2 (vigor 1900-01-01). Competence to authorize a multi-year plan
expense. -/
def art27Competent (a : Art27Authority) (amount : Cents) : Bool :=
  match art27Limit a with
  | some l => decide (amount ≤ l)
  | none => true

/-! ## Art. 30 — prior authorization above 300 000 € -/

inductive Art30Entity where
  | generic | sesaram | issm
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 30 n.º 1 (vigor 1900-01-01). Commitments above 300 000 € need prior
authorization of the finance member; SESARAM (n.º 2) only above 500 000 €; ISSM (n.º 3) is outside the article. -/
def art30NeedsPriorAuthorization : Art30Entity → Cents → Bool
  | .generic, x => decide (eur 300000 < x)
  | .sesaram, x => decide (eur 500000 < x)
  | .issm, _ => false

/-- SESARAM's dispensation only widens: whenever SESARAM needs authorization, so would any other entity. -/
theorem art30_sesaram_weaker (x : Cents) :
    art30NeedsPriorAuthorization .sesaram x = true → art30NeedsPriorAuthorization .generic x = true := by
  intro hx
  simp [art30NeedsPriorAuthorization, eur] at hx ⊢; unfold Cents at *; omega

/-! ## Art. 40 — recruitment control -/

/-- `t` plus `k` months, keeping the day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: DLR 2/2018/M [corpo] art. 40 n.º 1 (vigor 1900-01-01). Opening a recruitment procedure for candidates
without a prior indefinite public-employment relationship needs authorization of the finance and public
administration member, until the regional adaptation of the LTFP is in force; (n.º 6) not for the regularization of
precarious bonds of art. 41. -/
def art40NeedsAuthorization (ltfpAdaptationInForce forOutsiders precariousRegularization : Bool) : Bool :=
  !ltfpAdaptationInForce && forOutsiders && !precariousRegularization

/-- Source: DLR 2/2018/M [corpo] art. 40 n.º 4 (vigor 1900-01-01). For procedures authorized in prior years: once
six months have passed since the authorization without a homologated final list, a new authorization must be
requested after the selection methods. -/
def art40MustRequestAgain (authorizedOn today : Date) (finalListHomologated : Bool) : Bool :=
  !finalListHomologated && decide (addMonths authorizedOn 6 ≤ today)

/-- Source: DLR 2/2018/M [corpo] art. 40 n.º 5 (vigor 1900-01-01). Hirings following procedures opened in breach of
n.os 1 to 3 are null (effects produced while in execution are kept). -/
def art40HiringNull (needsAuthorization authorized : Bool) : Bool :=
  needsAuthorization && !authorized

/-! ## Art. 41 — regularization of precarious bonds -/

/-- Source: DLR 2/2018/M [corpo] art. 41 n.º 2 (vigor 1900-01-01). In 2018, situations under fixed-term or service
contracts recognized as permanent needs with an inadequate bond are regularized. -/
def art41Regularizable (fixedTermOrServiceContract permanentNeedRecognized inadequateBond : Bool) : Bool :=
  fixedTermOrServiceContract && permanentNeedRecognized && inadequateBond

/-- Source: DLR 2/2018/M [corpo] art. 41 n.º 3 (vigor 1900-01-01). Recruitment procedures are opened within 90 days
of the conclusion of the regularization process. -/
def art41OpeningDeadline (conclusion : Date) : Date := conclusion.addDays 90

/-! ## Art. 43 — budget-balance measures -/

inductive Art43Act where
  | directorAppointment      -- a)
  | organicDiploma           -- b)
  | multidisciplinaryTeam    -- c)
  | missionStructure         -- d) only if it raises public expense
  | publicInterestSecondment -- e) except public managers or directors
  | mobilityOriginPays       -- f)
  | intercareerMobility      -- g)
  | returnFromUnpaidLeave    -- h)
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 43 n.º 1 (vigor 1900-01-01). Acts needing the prior opinion of the finance
and public administration member in 2018. -/
def art43NeedsOpinion (a : Art43Act) (raisesExpense managerOrDirector : Bool) : Bool :=
  match a with
  | .missionStructure => raisesExpense
  | .publicInterestSecondment => !managerOrDirector
  | _ => true

inductive Art43Communication where
  | recruitmentOfInsiders  -- a) only if headcount rose
  | mobilityIntoRegional   -- b) only if headcount rose
  | teacherNonTeaching     -- c)
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 43 n.º 2 (vigor 1900-01-01). Acts to be communicated. -/
def art43MustCommunicate (c : Art43Communication) (headcountRose : Bool) : Bool :=
  match c with
  | .teacherNonTeaching => true
  | _ => headcountRose

/-- Source: DLR 2/2018/M [corpo] art. 43 n.º 7 (vigor 1900-01-01). An act done without the required opinion or
communication is null. -/
def art43Null (required done : Bool) : Bool := required && !done

/-! ## Art. 45 — compensation on lapse of fixed-term teacher contracts -/

/-- First calendar year of the school year (September–August) containing `d`. -/
def schoolYearStart (d : Date) : Nat := if 9 ≤ d.m then d.y else d.y - 1

/-- Source: DLR 2/2018/M [corpo] art. 45 n.º 1 (vigor 1900-01-01). Deadline: 31 December of the following school
year. -/
def art45Deadline (lapse : Date) : Date := ⟨schoolYearStart lapse + 1, 12, 31⟩

/-- Source: DLR 2/2018/M [corpo] art. 45 n.º 1 (vigor 1900-01-01). No lapse compensation is due when a new contract
is concluded by the deadline. -/
def art45CompensationDue (lapse : Date) (newContract : Option Date) : Bool :=
  match newContract with
  | some d => !decide (d ≤ art45Deadline lapse)
  | none => true

/-- Source: DLR 2/2018/M [corpo] art. 45 n.º 2 (vigor 1900-01-01). The compensation is paid only from 1 January of
the following school year. -/
def art45PaymentFrom (lapse : Date) : Date := ⟨schoolYearStart lapse + 2, 1, 1⟩

/-- For a contract lapsing on 31 August 2018 the deadline is 31 December 2018 and the payment date is the very next
day, 1 January 2019: payment starts exactly when the waiting window closes. The two are always 31 Dec of year
`y` and 1 Jan of `y + 1` (`art45_deadline_payment_consecutive`). -/
theorem art45_payment_day_after_deadline :
    art45Deadline ⟨2018, 8, 31⟩ = ⟨2018, 12, 31⟩ ∧
    (art45Deadline ⟨2018, 8, 31⟩).addDays 1 = art45PaymentFrom ⟨2018, 8, 31⟩ := by decide +kernel

theorem art45_deadline_payment_consecutive (lapse : Date) :
    (art45PaymentFrom lapse).y = (art45Deadline lapse).y + 1 ∧
    (art45PaymentFrom lapse).m = 1 ∧ (art45PaymentFrom lapse).d = 1 ∧
    (art45Deadline lapse).m = 12 ∧ (art45Deadline lapse).d = 31 := by
  simp [art45PaymentFrom, art45Deadline]

/-! ## Art. 46 — service-acquisition contracts -/

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 1 (vigor 1900-01-01). Global charges with service contracts
(co-financed ones excluded, not passed in) may not exceed those paid in 2017, unless dispensed (n.º 3) or, for the
excess due to new contracts, authorized under n.º 4. -/
def art46GlobalOk (charges2018 paid2017 : Cents) (dispensed : Bool) : Bool :=
  dispensed || decide (charges2018 ≤ paid2017)

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 2 (vigor 1900-01-01). Renewal or new contract with identical object or
counterparty of a 2017 contract: a) not above the 2017 values (aggregated when the counterparty provides several
services to the same buyer) and b) not above the 2017 unit price when one is determinable; n.º 3 dispensation. -/
def art46RenewalOk (value2018 value2017 : Cents) (unitPrices : Option (Cents × Cents)) (dispensed : Bool) : Bool :=
  dispensed || (decide (value2018 ≤ value2017) &&
    match unitPrices with
    | some (p18, p17) => decide (p18 ≤ p17)
    | none => true)

/-- Which regime governs a new or renewed contract compared with the 2017 contracts. -/
inductive Art46Regime where
  | n2SameObjectOrCounterparty
  | n4NewObjectAndCounterparty
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 4 (vigor 1900-01-01). A contract with different object and
counterparty falls under n.º 4 (prior authorization, with or without compensation, when the n.º 1 limit is
exceeded); identical object or counterparty falls under n.º 2. -/
def art46Regime (sameObject sameCounterparty : Bool) : Art46Regime :=
  if sameObject || sameCounterparty then .n2SameObjectOrCounterparty else .n4NewObjectAndCounterparty

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 4 (vigor 1900-01-01). A new contract (different object and
counterparty) that takes the global charges above the 2017 total needs the prior authorization of the competent
member (n.º 9: of the executive body in SEER companies). -/
def art46NeedsAuthorization (sameObject sameCounterparty : Bool) (charges2018WithContract paid2017 : Cents) : Bool :=
  art46Regime sameObject sameCounterparty == .n4NewObjectAndCounterparty &&
    decide (paid2017 < charges2018WithContract)

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 5 (vigor 1900-01-01). The n.º 3 and 4 authorizations are communicated
to the finance member within 15 days of their issue. -/
def art46CommunicationDeadline (issued : Date) : Date := issued.addDays 15

inductive Art46Exemption where
  | essentialServices       -- n.º 7 a) Lei 23/96
  | vehicleInspection       -- b) i)
  | compulsoryInsurance     -- b) ii)
  | compulsoryPublications  -- b) iii)
  | mixedNotMainlyServices  -- c) (= g))
  | frameworkAgreement      -- d) (= h))
  | betweenCoveredBodies    -- e) (≈ i))
  | iqTraining              -- f) (= j))
  deriving DecidableEq, Repr

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 7 (vigor 1900-01-01). Exempt contracts are outside n.os 1 to 5; EU
structural-fund technical-assistance contracts (n.º 8) are outside n.os 2 and 4 only. Returns which of n.º 1, 2, 4
apply. -/
def art46Applies (exemption : Option Art46Exemption) (euTechnicalAssistance : Bool) : Bool × Bool × Bool :=
  match exemption with
  | some _ => (false, false, false)
  | none => (true, !euTechnicalAssistance, !euTechnicalAssistance)

/-- Source: DLR 2/2018/M [corpo] art. 46 n.º 14 (vigor 1900-01-01). Acts in breach of the article are null. -/
def art46Null (compliant : Bool) : Bool := !compliant

/-- N.os 2 and 4 partition new contracts: exactly one regime applies, and n.º 4 is exactly "different object and
different counterparty". -/
theorem art46_n2_n4_partition (o c : Bool) :
    (art46Regime o c = .n4NewObjectAndCounterparty) ↔ (o = false ∧ c = false) := by
  cases o <;> cases c <;> decide

/-- A technical-assistance contract stays under the n.º 1 global cap. -/
theorem art46_n8_keeps_global_cap : (art46Applies none true).1 = true := rfl

/-! ## Art. 50 — personnel information -/

/-- Source: DLR 2/2018/M [corpo] art. 50 n.º 4 (vigor 1900-01-01). On breach of the quarterly SITEPR information
duty: 10 % of the appropriations frozen, or 10 % of the transfers withheld, in the following month(s) (exact,
10⁻⁵ cent). -/
def art50Sanction (inBreach : Bool) (appropriationsOrTransfers : Cents) : Int :=
  if inBreach then appropriationsOrTransfers * 10000 else 0

/-- Source: DLR 2/2018/M [corpo] art. 50 n.º 4 (vigor 1900-01-01). On breach, HR and procurement files addressed to
the finance department are not processed. -/
def art50FilesProcessed (inBreach : Bool) : Bool := !inBreach

/-! ## Art. 52 — insularity subsidy 2018 -/

/-- Source: DLR 2/2018/M [corpo] art. 52 n.º 1 (vigor 1900-01-01). Rate by monthly remuneration bracket. -/
def art52Rate (monthly : Cents) : Rate :=
  if monthly ≤ eur 750 then 2000
  else if monthly ≤ eur 920 then 1500
  else if monthly ≤ eur 1400 then 1000
  else if monthly ≤ eur 1900 then 750
  else if monthly ≤ eur 2800 then 500
  else 250

/-- Source: DLR 2/2018/M [corpo] art. 52 n.º 2 (vigor 1900-01-01). Subsidy (10⁻⁵ cent): rate × base, with a 140 €
floor for alíneas a) to c) (monthly remuneration up to 1 400 €). -/
def art52Subsidy (monthly base : Cents) : Int :=
  let raw := base * art52Rate monthly
  if monthly ≤ eur 1400 then max raw (eur 140 * 100000) else raw

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 7 (vigor 2016-12-30). Base: annual base remuneration including
holiday and Christmas allowances, read here as 14 × monthly (reading A). -/
def annualBaseA (monthly : Cents) : Cents := 14 * monthly

/-- Reading A at 1 400 €: 196 € at the limit, 147 € one cent above. -/
theorem art52_cliff_1400_readingA :
    art52Subsidy (eur 1400) (annualBaseA (eur 1400)) = eur 196 * 100000 ∧
    art52Subsidy (eur 1400 + 1) (annualBaseA (eur 1400 + 1)) < eur 148 * 100000 := by decide

/-- Reading B (base = monthly) at 1 400 €: the 140 € floor at the limit, 10,50 € one cent above. -/
theorem art52_cliff_1400_readingB :
    art52Subsidy (eur 1400) (eur 1400) = eur 140 * 100000 ∧
    art52Subsidy (eur 1400 + 1) (eur 1400 + 1) < eur 11 * 100000 := by decide

/-- Under reading A one more cent of monthly pay gives a lower subsidy at every bracket limit. Not a
finding, because the drop is the arithmetic of the rates by bracket of art. 52 n.º 1. -/
theorem art52_cliffs_readingA :
    let drop (l : Cents) : Prop := art52Subsidy (l + 1) (annualBaseA (l + 1)) < art52Subsidy l (annualBaseA l)
    drop (eur 750) ∧ drop (eur 920) ∧ drop (eur 1400) ∧ drop (eur 1900) ∧ drop (eur 2800) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-! ## Art. 66 — rents and concessions -/

/-- Source: DLR 2/2018/M [corpo] art. 66 n.º 3 (vigor 1900-01-01). Arrears of more than 90 days with no voluntary
settlement agreement oblige the contracting entity to start out-of-court or judicial collection. -/
def art66MustStartCollection (daysOverdue : Nat) (settlementAgreed : Bool) : Bool :=
  decide (90 < daysOverdue) && !settlementAgreed

/-! ## Art. 68 — treasury balances -/

/-- Source: DLR 2/2018/M [corpo] art. 68 (vigor 1900-01-01). Use of bank and treasury balances, exceptionally, for
public-interest reasons and only if no delay results in handing funds to third parties. -/
def art68UseAllowed (publicInterest causesDelayToThirdParties : Bool) : Bool :=
  publicInterest && !causesDelayToThirdParties

/-- Source: DLR 2/2018/M [corpo] art. 68 (vigor 1900-01-01). Consigned balances used must be restored by the end of
2018. -/
def art68RestoredInTime (consigned : Bool) (restored : Option Date) : Bool :=
  !consigned || match restored with
    | some d => decide (d ≤ ⟨2018, 12, 31⟩)
    | none => false

/-! ## Art. 73 — collections -/

/-- Source: DLR 2/2018/M [corpo] art. 73 (vigor 1900-01-01). Revenue collected in 2018 and deposited by
31 January 2019 may be booked at 31 December 2018. -/
def art73MayBookIn2018 (collected deposited : Date) : Bool :=
  decide (collected.y = 2018) && decide (deposited ≤ ⟨2019, 1, 31⟩)

/-! ## Art. 76 — extension of DLR 30/2013/M -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original cutoff of the exceptional guarantee
regime: contracts concluded by 31 December 2016. -/
def dlr30_2013OriginalCutoff : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 2/2018/M [corpo] art. 76 (vigor 1900-01-01). The exceptional regime is extended to 31 December
2018: it covers contracts concluded up to that date. -/
def art76RegimeCovers (concluded : Date) : Bool := decide (concluded ≤ ⟨2018, 12, 31⟩)

end Law.Acts.DLR_2_2018_M.P007
