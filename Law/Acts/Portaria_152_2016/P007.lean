import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 152/2016 (PDR 2020, LEADER: small investments, diversification, short chains, local quality
# products, village renewal), batch 007

## Articles formalized
* 4 b), v) (short supply chains / proximity sales: at most one intermediary) and f) (net job creation: posts of
  1800 h/year, last payment request vs the monthly average of the six months before the application, with the four
  cumulative conditions i)-iv)).
* 8 (beneficiaries, small farm investments): conditions a)-h), the 100 000 € turnover + direct-payments ceiling,
  tax/social-security regularity assessable up to the first payment request (n.º 2), drought / safety exemption (n.º 4).
* 9, 16, 23, 30, 38, 46 (operations): eligible-cost bands (100 € - 50 000 €; 10 000 € - 200 000 €; 500 € - 50 000 € or
  5 000 € - 200 000 €; 5 000 € - 200 000 € / 400 000 €), start after the application, territory, other conditions;
  16 n.º 2 and 23 n.º 2: at most 30 % of environmental / energy component costs enter the viability indicators.
* 15, 22, 45 (beneficiaries with a financial-autonomy test): AF ≥ 20 %, its exemptions (25 % of eligible cost in 15 and
  22; 20 % of total cost in 45), later proof of accounting, interim certified balance; 22 i) farm holder or family member
  authorised for five years or until conclusion; 45 i), j) and partnerships (n.º 5).
* 26 n.º 3, 34, 42, 49: support rates (50 % material / 80 % immaterial; 70 %; 80 %), trip support of 48 € per delivery
  day capped at 7 488 € per farm holder, cap of 200 000 € per beneficiary over the programming period.
* 28 (beneficiaries, short chains and local markets), 50 (obligations with their periods), 53 (analysis and decision
  periods in business days, competence), 55 (30 business days for the acceptance term), 56 (6 / 24 or 36 months),
  57 (advances, invoice advances, regularisation, ≤ 5 payment requests, last instalment ≥ 20 %, 90 days, closure year),
  61 (reductions: total return, 25 % reduction, revocation, COVID-19 exception).

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Rate`); `Cents × Rate` products are compared without rounding.
* Judgment facts (coerência técnica, viabilidade via VAL, licenciamento, interesse reconhecido, motivo justificado) are
  `Bool` inputs. The VAL itself (discounted at the ECB REFI rate) is not computed.
* Business-day periods (53, 55, 57 n.ºs 7-8) use `Law.Prazos.addC` over a calendar `Cal`; days are `Date.toDays`
  numbers. Month periods (50, 56, 57 n.º 13) use `Law.Prazos.addMonths`; "cinco anos" = 60 months.
* 55: the article does not say from when the 30 business days run; read as from notification of the approval.
* 57 n.º 8: the 30 business days for repayment are read as running from the end of the 45-day regularisation period.
* 57 n.º 11: "90 dias" (not "dias úteis", unlike the other periods of the article) is read as calendar days.
* 57 n.º 13: "até três meses antes" is encoded as submission + 3 months ≤ closure date.
* 45 g): "autonomia financeira (AF), pré-projeto de 20 %" is read as AF ≥ 20 % (as in 15 g) and 22 g)); an exact
  equality reading would be absurd.
* 61 n.º 5 «redução ... em 25 %, incluindo a perda de majoração» has two readings: A, the majoração is removed and the
  rest cut by 25 %; B, the whole payment is cut by 25 % and that cut absorbs the majoração. 61 n.º 8 replaces the cut by
  «apenas a retirada da majoração de 10 %» (10 percentage points). Under A the COVID rule is always milder
  (`covid_milder_readingA`); under B it is milder only when the base rate is at least 30 % (`covid_readingB_iff`).
  The base rates are in annex VIII, which is «ver documento original» in the DB, so it cannot be decided whether B ever
  makes n.º 8 harsher: recorded as a reading, not a finding.
* 26 n.º 2 (levels in annex VIII) is not encoded: the annex table is missing from the DB.
* The cap "sem prejuízo do disposto no artigo 5.º" (de minimis regime of Reg. (UE) 1407/2013) is not modelled.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Theorems
* `jobs_nonqualifying_irrelevant`: a hire failing 4 f) i)-iv) never changes the net job creation.
* `ceiling8_cliff`: one cent over 100 000 € excludes the applicant unless n.º 4 applies.
* `trip_cap_iff`: the 7 488 € trip cap equals exactly 156 delivery days at 48 €.
* `cap34_never_binds_single`, `cap49_never_binds_single`: within one operation the 200 000 € cap is unreachable
  (max 160 000 €); it only matters across operations. `cap42_binds_iff`: in chapter VI it binds from 285 714,29 € of
  eligible cost, reachable only through the 400 000 € band of 38 a).
* `opinion_before_decision`, `notification_floor`: the ETL opinion deadline always precedes the decision deadline,
  and the latest notification of a confirmed GAL decision is never less than 89 calendar days after the closing date.

## Findings
None.

## Notes (not findings)
* 23 n.º 1 d) cites «subalínea i) do n.º 1 do artigo 22.º»; art. 22 n.º 1 i) is an alínea. Harmless slip.
* 34 n.º 1 dates DL 159/2014 «de 17 de outubro»; the other articles of the batch say «27 de outubro». Harmless slip.
* 9 a) sets the floor at 100 €, far below the other chapters; taken as written.
* 45 n.º 5 does not list alíneas a) and f) for partners; partnerships may lack legal personality (4 e)).

## Left out
Annex-dependent amounts (annex VIII rates, annex IX n.º 14 unit-cost table, annex XII reductions) and the Regulations
cited by 61 n.ºs 1 and 6. Nothing is triaged.
-/

namespace Law.Acts.Portaria_152_2016.P007

open Law Law.Prazos

/-- Later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a
/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- Eligible cost within `[lo, hi]` (cents). -/
def inBand (lo hi c : Cents) : Bool := decide (lo ≤ c) && decide (c ≤ hi)

/-! ## Article 4 — definitions -/

/-- Source: Portaria 152/2016 [decreto] art. 4 b), v) (vigor 2023-06-08). A short supply chain / proximity sale
involves at most one intermediary between producer and consumer. -/
def shortChain (intermediaries : Nat) : Bool := decide (intermediaries ≤ 1)

/-- Source: Portaria 152/2016 [decreto] art. 4 f) (vigor 2023-06-08). One full-time post is 1800 hours per year. -/
def postHours : Nat := 1800

/-- A worker hired for the operation, with the facts conditions 4 f) i)-iv) test. -/
structure Hire where
  annualHours : Nat
  writtenContract : Bool
  /-- months between the end of the last link with the beneficiary (or partner / associated companies) and the
  application; `none` = never linked. -/
  monthsSinceLink : Option Nat
  isManagerOrPartner : Bool
  /-- self-employment created by an unemployment-benefit recipient. -/
  unemployedSelfEmployment : Bool
  /-- paid manager of a new company. -/
  paidManagerNewCompany : Bool
  companyConstitution : Date
  firstExpense : Date
  directlyAssociated : Bool

/-- Source: Portaria 152/2016 [decreto] art. 4 f) i)-iv) (vigor 2023-06-08). The four cumulative conditions:
written contract; no link in the 12 months before the application; not a manager / administrator / partner, except
unemployed self-employment or a paid manager of a new company whose first expense is within 3 months of constitution;
post directly associated with the operation. -/
def Hire.qualifies (h : Hire) : Bool :=
  h.writtenContract &&
  (match h.monthsSinceLink with | none => true | some m => decide (12 ≤ m)) &&
  (!h.isManagerOrPartner || h.unemployedSelfEmployment ||
    (h.paidManagerNewCompany && decide (h.firstExpense ≤ addMonths h.companyConstitution 3))) &&
  h.directlyAssociated

/-- Source: Portaria 152/2016 [decreto] art. 4 f) (vigor 2023-06-08). Net job creation, in hours × 6 (divide by
`6 * postHours` for posts): hours of the workforce at the last payment request, minus the hours of hires that fail
i)-iv), times six, minus the sum of the six monthly workforce figures before the application. -/
def netCreation6 (hoursAtLastClaim : Int) (sixMonths : List Int) (hires : List Hire) : Int :=
  6 * (hoursAtLastClaim - ((hires.filter (fun h => !h.qualifies)).map (fun h => (h.annualHours : Int))).sum)
    - sixMonths.sum

theorem jobs_nonqualifying_irrelevant (a : Int) (m : List Int) (hs : List Hire) (h : Hire)
    (hq : h.qualifies = false) :
    netCreation6 (a + h.annualHours) m (h :: hs) = netCreation6 a m hs := by
  simp [netCreation6, List.filter, hq]; omega

/-! ## Article 8 — beneficiaries, small investments in farms -/

structure Applicant8 where
  legallyConstituted : Bool
  activityConditions : Bool
  taxRegularFrom : Option Date
  reimbursementsOk : Bool
  notConvicted : Bool
  accounting : Bool
  farmHolderSIP : Bool
  turnover : Cents
  directPayments : Cents
  drought : Bool
  safetyInvestment : Bool

/-- Source: Portaria 152/2016 [decreto] art. 8 n.º 1 h), n.º 4 (vigor 2023-06-08). Turnover plus direct payments
in the previous year ≤ 100 000 €, unless drought-hit farm or work-safety investment. -/
def ceiling8 (a : Applicant8) : Bool :=
  decide (a.turnover + a.directPayments ≤ 10000000) || a.drought || a.safetyInvestment

/-- Source: Portaria 152/2016 [decreto] art. 8 n.º 1 c), n.º 2 (vigor 2023-06-08). Tax and social-security
situation regular at the latest on the date of the first payment request. -/
def taxOk (regularFrom : Option Date) (firstPaymentRequest : Date) : Bool :=
  match regularFrom with
  | none => false
  | some d => decide (d ≤ firstPaymentRequest)

/-- Source: Portaria 152/2016 [decreto] art. 8 n.º 1 a)-h) (vigor 2023-06-08). All conditions (beyond DL 159/2014
art. 13, not modelled). -/
def eligible8 (a : Applicant8) (firstPaymentRequest : Date) : Bool :=
  a.legallyConstituted && a.activityConditions && taxOk a.taxRegularFrom firstPaymentRequest &&
  a.reimbursementsOk && a.notConvicted && a.accounting && a.farmHolderSIP && ceiling8 a

theorem ceiling8_cliff (a : Applicant8) (hd : a.drought = false) (hs : a.safetyInvestment = false) :
    (a.turnover + a.directPayments = 10000000 → ceiling8 a = true) ∧
    (a.turnover + a.directPayments = 10000001 → ceiling8 a = false) := by
  constructor <;> intro h <;> simp [ceiling8, hd, hs, h]

/-! ## Article 9 — operations, small investments in farms -/

/-- Source: Portaria 152/2016 [decreto] art. 9 c) (vigor 2021-09-08). Start after the application date, or after a
later date set in the announcement. -/
def startOk9 (application start : Date) (announced : Option Date) : Bool :=
  match announced with
  | none => decide (application < start)
  | some d => decide (dmax application d < start)

/-- Source: Portaria 152/2016 [decreto] art. 9 a)-e) (vigor 2021-09-08). Eligible cost 100 € - 50 000 €, in the
GAL territory, start rule, technical coherence, licensing. -/
def eligible9 (cost : Cents) (inTerritory : Bool) (application start : Date) (announced : Option Date)
    (coherent licensed : Bool) : Bool :=
  inBand 10000 5000000 cost && inTerritory && startOk9 application start announced && coherent && licensed

/-! ## Articles 15, 22 — financial autonomy test -/

/-- Source: Portaria 152/2016 [decreto] art. 15 n.º 4 (vigor 2017-07-29). AF indicator: the previous year's, or a
more recent ROC-certified interim balance dated before the application. -/
def afIndicator (prevYear : Rate) (interim : Option (Rate × Date × Bool)) (application : Date) : Rate :=
  match interim with
  | some (r, d, certified) => if certified && decide (d < application) then r else prevYear
  | none => prevYear

/-- Source: Portaria 152/2016 [decreto] art. 15 n.º 1 g), n.º 5 (vigor 2017-07-29). AF ≥ 20 %, or (no activity or
simplified accounting) and own capital ≥ 25 % of the total eligible cost. -/
def afOk15 (af : Rate) (noActivity simplified : Bool) (ownCapital eligibleCost : Cents) : Bool :=
  decide (20000 ≤ af) || ((noActivity || simplified) && decide (ownCapital * 100 ≥ eligibleCost * 25))

/-- Source: Portaria 152/2016 [decreto] art. 15 n.º 1 f), n.º 3 (vigor 2017-07-29). Accounting system at the
application, or, for an applicant with no activity, by the acceptance of the support. -/
def accountingOk (atApplication noActivity byAcceptance : Bool) : Bool :=
  atApplication || (noActivity && byAcceptance)

structure Applicant15 where
  legallyConstituted : Bool
  activityConditions : Bool
  taxRegularFrom : Option Date
  reimbursementsOk : Bool
  notConvicted : Bool
  accountingAtApplication : Bool
  accountingByAcceptance : Bool
  noActivity : Bool
  simplified : Bool
  af : Rate
  ownCapital : Cents
  loansToEquityPledge : Bool

/-- Source: Portaria 152/2016 [decreto] art. 15 n.º 1 a)-h), n.º 2 (vigor 2017-07-29). All conditions. -/
def eligible15 (a : Applicant15) (eligibleCost : Cents) (firstPaymentRequest : Date) : Bool :=
  a.legallyConstituted && a.activityConditions && taxOk a.taxRegularFrom firstPaymentRequest &&
  a.reimbursementsOk && a.notConvicted &&
  accountingOk a.accountingAtApplication a.noActivity a.accountingByAcceptance &&
  afOk15 a.af a.noActivity a.simplified a.ownCapital eligibleCost && a.loansToEquityPledge

/-- Source: Portaria 152/2016 [decreto] art. 22 n.º 1 i) (vigor 2017-07-29). Farm holder registered in SIP, or a
family member authorised to use the means of production for five years from acceptance or until conclusion if later. -/
def farmLink22 (holderSIP familyMember : Bool) (authorisedUntil acceptance conclusion : Option Date) : Bool :=
  holderSIP ||
  (familyMember &&
    match authorisedUntil, acceptance, conclusion with
    | some u, some a, some c => decide (dmax (addMonths a 60) c ≤ u)
    | _, _, _ => false)

/-- Source: Portaria 152/2016 [decreto] art. 22 n.º 1 a)-i), n.ºs 2-5 (vigor 2017-07-29). Chapter IV applicants:
the art. 15-type conditions (same text) plus the farm link of i). -/
def eligible22 (a : Applicant15) (eligibleCost : Cents) (firstPaymentRequest : Date) (farm : Bool) : Bool :=
  eligible15 a eligibleCost firstPaymentRequest && farm

/-! ## Articles 16, 23 — operations, processing and diversification -/

/-- Source: Portaria 152/2016 [decreto] art. 16 n.º 2 (vigor 2021-09-08). At most 30 % of the costs of the
environmental, energy-efficiency and renewable components count in the viability indicators. -/
def countedOk16 (counted componentCost : Cents) : Bool := decide (counted * 100 ≤ componentCost * 30)

/-- Source: Portaria 152/2016 [decreto] art. 16 n.º 1 a)-i) (vigor 2021-09-08). Eligible cost 10 000 € - 200 000 €,
start after the application, and the judgment conditions. -/
def eligible16 (cost : Cents) (application start : Date)
    (agriProduct inTerritory valueAdded financing viableVAL coherent licensed : Bool) : Bool :=
  agriProduct && inTerritory && inBand 1000000 20000000 cost && valueAdded && financing && viableVAL &&
  decide (application < start) && coherent && licensed

/-- Source: Portaria 152/2016 [decreto] art. 23 n.º 2 (vigor 1900-01-01). At most 30 % of the energy-efficiency
costs count in the viability indicators. -/
def countedOk23 (counted energyEfficiencyCost : Cents) : Bool :=
  decide (counted * 100 ≤ energyEfficiencyCost * 30)

/-- Source: Portaria 152/2016 [decreto] art. 23 n.º 1 a)-i) (vigor 1900-01-01). Activity in annex VI or defined by
the GAL, eligible cost 10 000 € - 200 000 €, in the GAL territory, on the farm of art. 22 n.º 1 i), start after the
application, and the judgment conditions. -/
def eligible23 (cost : Cents) (application start : Date)
    (activityListed inTerritory onFarm22 financing viableVAL coherent licensed : Bool) : Bool :=
  activityListed && inBand 1000000 20000000 cost && inTerritory && onFarm22 && financing && viableVAL &&
  decide (application < start) && coherent && licensed

/-! ## Support caps (26, 34, 42, 49) -/

/-- Support still available under a cap per beneficiary, given support already granted in the period. -/
def underCap (cap granted requested : Cents) : Cents :=
  if requested ≤ cap - granted then requested else max 0 (cap - granted)

/-- Source: Portaria 152/2016 [decreto] art. 26 n.º 3 (vigor 2021-09-08). Chapter IV: at most 200 000 € per
beneficiary in the programming period. -/
def support26 (granted requested : Cents) : Cents := underCap 20000000 granted requested

/-- Source: Portaria 152/2016 [decreto] art. 34 n.º 4 (vigor 2021-09-08). Trip support: 48 € per delivery day, at
most 7 488 € per farm holder over the project. -/
def tripSupport (deliveryDays : Nat) : Cents :=
  if 4800 * (deliveryDays : Int) ≤ 748800 then 4800 * deliveryDays else 748800

theorem trip_cap_iff (n : Nat) : tripSupport n = 4800 * (n : Int) ↔ n ≤ 156 := by
  unfold tripSupport; unfold Cents at *; split <;> constructor <;> intro h <;> omega

/-- Source: Portaria 152/2016 [decreto] art. 34 n.º 3 (vigor 2021-09-08). Support (10⁻⁵ cent): 50 % of eligible
material and 80 % of eligible immaterial investment. -/
def raw34 (material immaterial : Cents) : Int := scaled material 50000 + scaled immaterial 80000

/-- Source: Portaria 152/2016 [decreto] art. 34 n.º 5 (vigor 2021-09-08). At most 200 000 € per beneficiary in the
programming period. -/
def support34 (granted requested : Cents) : Cents := underCap 20000000 granted requested

theorem cap34_never_binds_single (m i : Cents) (hm : 0 ≤ m) (hi : 0 ≤ i) (h : m + i ≤ 20000000) :
    raw34 m i ≤ scaled 16000000 100000 := by
  unfold raw34 scaled; unfold Cents at *; omega

/-- Source: Portaria 152/2016 [decreto] art. 42 n.ºs 2-3 (vigor 2019-05-10). 70 % of the total eligible investment
(10⁻⁵ cent). -/
def raw42 (cost : Cents) : Int := scaled cost 70000

/-- Source: Portaria 152/2016 [decreto] art. 42 n.º 3 (vigor 2019-05-10). Cap of 200 000 € per beneficiary. -/
def support42 (granted requested : Cents) : Cents := underCap 20000000 granted requested

theorem cap42_binds_iff (c : Cents) : scaled 20000000 100000 < raw42 c ↔ 28571429 ≤ c := by
  unfold raw42 scaled; unfold Cents at *; omega

/-- Source: Portaria 152/2016 [decreto] art. 49 n.ºs 2-3 (vigor 2019-05-10). 80 % of the total eligible investment
(10⁻⁵ cent). -/
def raw49 (cost : Cents) : Int := scaled cost 80000

/-- Source: Portaria 152/2016 [decreto] art. 49 n.º 3 (vigor 2019-05-10). Cap of 200 000 € per beneficiary. -/
def support49 (granted requested : Cents) : Cents := underCap 20000000 granted requested

/-! ## Article 28 — beneficiaries, short chains and local markets -/

inductive Entity | gal | eg | devAssociation | producerAssociation | partnership | municipality | other
  deriving DecidableEq, Repr

inductive Component | localMarkets | shortChains
  deriving DecidableEq, Repr

/-- Source: Portaria 152/2016 [decreto] art. 28 n.º 1 a)-e) (vigor 2021-09-08). Entities for 'mercados locais'
(an EG only where the GAL has no legal personality). -/
def entity28 (e : Entity) (galHasPersonality : Bool) : Bool :=
  match e with
  | .gal => true
  | .eg => !galHasPersonality
  | .devAssociation | .producerAssociation | .partnership | .municipality => true
  | .other => false

/-- Source: Portaria 152/2016 [decreto] art. 28 n.ºs 1-3 (vigor 2021-09-08). 'Mercados locais': n.º 1 entities;
'cadeias curtas': farm holders with turnover + direct payments ≤ 100 000 € (n.º 2), or n.º 1 entities for adapting
spaces for delivery points (n.º 3). -/
def eligible28 (c : Component) (e : Entity) (galHasPersonality farmHolder : Bool) (turnover directPayments : Cents)
    (deliveryPointSpace : Bool) : Bool :=
  match c with
  | .localMarkets => entity28 e galHasPersonality
  | .shortChains =>
      (farmHolder && decide (turnover + directPayments ≤ 10000000)) ||
      (entity28 e galHasPersonality && deliveryPointSpace)

/-! ## Article 30 — operations, short chains and local markets -/

inductive Area | galTerritory | extended | outside
  deriving DecidableEq, Repr

/-- Source: Portaria 152/2016 [decreto] art. 30 a) (vigor 2021-09-08). GAL territory, or the extended area
(concelhos of the territory, limítrofes, same CIM), except fixed local markets / collective sale points. -/
def area30 (a : Area) (fixedMarketStructure : Bool) : Bool :=
  match a with
  | .galTerritory => true
  | .extended => !fixedMarketStructure
  | .outside => false

/-- Source: Portaria 152/2016 [decreto] art. 30 b) (vigor 2021-09-08). 500 € - 50 000 € for short chains,
5 000 € - 200 000 € for local markets. -/
def band30 : Component → Cents → Bool
  | .shortChains, c => inBand 50000 5000000 c
  | .localMarkets, c => inBand 500000 20000000 c

/-- Source: Portaria 152/2016 [decreto] art. 30 a)-i) (vigor 2021-09-08). All conditions; i) only for local
authorities. -/
def eligible30 (comp : Component) (a : Area) (fixed : Bool) (cost : Cents) (application start : Date)
    (actionType plan financing coherent licensed isMunicipality inGOP : Bool) : Bool :=
  area30 a fixed && band30 comp cost && actionType && plan && financing && decide (application < start) &&
  coherent && licensed && (!isMunicipality || inGOP)

/-! ## Article 38 — operations, local quality products -/

/-- Source: Portaria 152/2016 [decreto] art. 38 n.º 1 a) (vigor 1900-01-01). Upper bound 400 000 € for partnerships of
operator groups covering ≥ 3 products, or for products qualified from 1 January 2014; else 200 000 €. -/
def upper38 (partnershipProducts : Option Nat) (qualifiedOn : Option Date) : Cents :=
  let big := (match partnershipProducts with | some n => decide (3 ≤ n) | none => false) ||
    (match qualifiedOn with | some d => decide ((⟨2014, 1, 1⟩ : Date) ≤ d) | none => false)
  if big then 40000000 else 20000000

/-- Source: Portaria 152/2016 [decreto] art. 38 n.º 1 a)-e) (vigor 1900-01-01). Cost band, action type, financing,
start after the application, action plan with items i)-iv). -/
def eligible38 (cost : Cents) (partnershipProducts : Option Nat) (qualifiedOn : Option Date)
    (application start : Date) (actionType financing actionPlan : Bool) : Bool :=
  inBand 500000 (upper38 partnershipProducts qualifiedOn) cost && actionType && financing &&
  decide (application < start) && actionPlan

/-! ## Articles 45, 46 — village renewal -/

inductive Kind45 | forProfit | association | other
  deriving DecidableEq, Repr

structure Applicant45 where
  kind : Kind45
  legallyConstituted : Bool
  activityConditions : Bool
  taxRegularFrom : Option Date
  reimbursementsOk : Bool
  notConvicted : Bool
  accounting : Bool
  af : Rate
  noActivity : Bool
  ownCapital : Cents
  loansToEquityPledge : Bool
  netEquity : Cents
  holdsAsset : Bool

/-- Source: Portaria 152/2016 [decreto] art. 45 n.º 1 g)-i), n.º 4 (vigor 1900-01-01). For-profit private legal
persons: AF ≥ 20 % (or no activity and own capital ≥ 20 % of total cost) and the loans pledge; private associations:
positive net equity; others: none. -/
def financial45 (a : Applicant45) (totalCost : Cents) : Bool :=
  match a.kind with
  | .forProfit =>
      (decide (20000 ≤ a.af) || (a.noActivity && decide (a.ownCapital * 100 ≥ totalCost * 20))) &&
      a.loansToEquityPledge
  | .association => decide (0 < a.netEquity)
  | .other => true

/-- Source: Portaria 152/2016 [decreto] art. 45 n.º 1 a)-j), n.º 2 (vigor 1900-01-01). Individual application. -/
def eligible45 (a : Applicant45) (totalCost : Cents) (firstPaymentRequest : Date) : Bool :=
  a.legallyConstituted && a.activityConditions && taxOk a.taxRegularFrom firstPaymentRequest &&
  a.reimbursementsOk && a.notConvicted && a.accounting && financial45 a totalCost && a.holdsAsset

/-- Source: Portaria 152/2016 [decreto] art. 45 n.º 5 (vigor 1900-01-01). Partnership: contract presented; every
member meets b)-e) and g)-i) where applicable; at least one member holds the asset (j)). -/
def eligible45Partnership (contract : Bool) (ms : List Applicant45) (totalCost : Cents)
    (firstPaymentRequest : Date) : Bool :=
  contract && ms.all (fun a => a.activityConditions && taxOk a.taxRegularFrom firstPaymentRequest &&
    a.reimbursementsOk && a.notConvicted && financial45 a totalCost) && ms.any (·.holdsAsset)

/-- Source: Portaria 152/2016 [decreto] art. 46 a)-j) (vigor 2021-09-08). Eligible cost 5 000 € - 200 000 €, start
after the application, the plan, three-year sustainability, recognised interest, GOP registration for local
authorities. -/
def eligible46 (cost : Cents) (application start : Date)
    (objectives inParishList plan financing sustainable3y licensed interest isMunicipality inGOP : Bool) : Bool :=
  objectives && inParishList && inBand 500000 20000000 cost && plan && financing && sustainable3y &&
  decide (application < start) && licensed && interest && (!isMunicipality || inGOP)

theorem cap49_never_binds_single (c : Cents) (h0 : 0 ≤ c) (h : c ≤ 20000000) :
    raw49 c ≤ scaled 16000000 100000 := by
  unfold raw49 scaled; unfold Cents at *; omega

/-! ## Article 50 — obligations -/

/-- Source: Portaria 152/2016 [decreto] art. 50 n.º 1 g), h), m) (vigor 2018-11-27). End of the holding period:
five years from acceptance, or the conclusion of the operation if later. -/
def holdingEnd (acceptance conclusion : Date) : Date := dmax (addMonths acceptance 60) conclusion

/-- Source: Portaria 152/2016 [decreto] art. 50 n.º 1 l) (vigor 2018-11-27). Deadline to acquire professional
capacity (diversification): 24 months from acceptance or the last payment request, whichever is earlier. -/
def capacityDeadline (acceptance lastPaymentRequest : Date) : Date :=
  dmin (addMonths acceptance 24) lastPaymentRequest

/-- Source: Portaria 152/2016 [decreto] art. 50 n.º 1 h) (vigor 2018-11-27). Leasing or selling a co-financed
investment breaches h) if before the end of the holding period without prior authorisation. -/
def disposalBreach (acceptance conclusion disposal : Date) (authorised : Bool) : Bool :=
  decide (disposal < holdingEnd acceptance conclusion) && !authorised

/-- Source: Portaria 152/2016 [decreto] art. 50 n.º 1 m) (vigor 2018-11-27). Jobs created must be kept until the end
of the holding period if the operation benefited from criterion b) of art. 18/25 or the annex VIII majoração. -/
def jobsBreach (acceptance conclusion lostOn : Date) (usedJobCriterion : Bool) : Bool :=
  usedJobCriterion && decide (lostOn < holdingEnd acceptance conclusion)

/-- Source: Portaria 152/2016 [decreto] art. 50 n.º 1 n), n.º 2 (vigor 2018-11-27). Start of physical execution is
shown by a (non-advance) payment request within the set period, unless the manager extended it. -/
def startProven (deadline : Date) (firstNonAdvanceRequest : Option Date) (extended : Bool) : Bool :=
  extended || match firstNonAdvanceRequest with | some d => decide (d ≤ deadline) | none => false

/-! ## Article 53 — analysis and decision (business days from the closing date `s`) -/

/-- Source: Portaria 152/2016 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Analysis by the DRAP (and decision by the
manager) for applications by a GAL, an EG, OG or ETL members, or persons under CPA art. 69 n.º 1 b). -/
def conflicted (galOrEG ogOrEtlMember cpa69 : Bool) : Bool := galOrEG || ogOrEtlMember || cpa69

/-- Source: Portaria 152/2016 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Opinions within 35 business days. -/
def opinionDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 35

/-- Source: Portaria 152/2016 [decreto] art. 53 n.º 6 (vigor 1900-01-01). Decision within 50 business days; a GAL
decision is communicated to the manager within 5 business days of its date. -/
def decisionDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 50
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 152/2016 [decreto] art. 53 n.º 7 (vigor 1900-01-01). A GAL decision takes effect only on the
manager's confirmation, within 10 business days of the decision, notified in the following 5 business days. -/
def confirmationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 10
def notificationDeadline (C : Cal) (confirmation : Nat) : Nat := addC C.biz confirmation 5

/-- Source: Portaria 152/2016 [decreto] art. 53 n.ºs 6-7 (vigor 1900-01-01). Latest notification when the GAL decides
on the last day: 50 + 10 + 5 business days. -/
def latestNotification (C : Cal) (s : Nat) : Nat :=
  notificationDeadline C (confirmationDeadline C (decisionDeadline C s))

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict _ _ (by decide)

theorem notification_floor (C : Cal) (s : Nat) : s + 89 ≤ latestNotification C s := by
  have e : latestNotification C s = addC C.biz s 65 := by
    unfold latestNotification notificationDeadline confirmationDeadline decisionDeadline
    rw [← addC_add, ← addC_add]
  rw [e]
  have h1 := (bizW_bounds s 65 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) s 65
  omega

/-! ## Article 55 — acceptance term -/

/-- Source: Portaria 152/2016 [decreto] art. 55 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance
term is not submitted within 30 business days (from notification), unless a justified reason not attributable to the
beneficiary is accepted (by the OG of the GAL, or the manager for GAL/EG/OG/ETL/CPA 69 beneficiaries). -/
def approvalLapses (C : Cal) (notified : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submitted with
    | some d => decide (addC C.biz notified 30 < d)
    | none => true

/-! ## Article 56 — execution periods -/

/-- Source: Portaria 152/2016 [decreto] art. 56 n.ºs 1-2 (vigor 2019-10-01). Start within 6 months and conclusion
within 24 months of the authenticated acceptance (36 for 'circuitos curtos e mercados locais'), unless extended. -/
def executionOk (acceptance start finish : Date) (shortChains extended : Bool) : Bool :=
  extended ||
    (decide (start ≤ addMonths acceptance 6) &&
     decide (finish ≤ addMonths acceptance (if shortChains then 36 else 24)))

/-! ## Article 57 — payment requests -/

/-- Source: Portaria 152/2016 [decreto] art. 57 n.º 4 (vigor 2025-06-18). Advance of at most 50 % of the approved
public expense, against a guarantee covering the whole advance. -/
def advanceOk (advance approvedPublic guarantee : Cents) : Bool :=
  decide (advance * 2 ≤ approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 152/2016 [decreto] art. 57 n.ºs 5-6 (vigor 2025-06-18). Invoice advance (instead of the n.º 4
advance): only operations 10.2.1.3 and 10.2.1.6, unless the announcement forbids it, on the beneficiary's express
option; amount (10⁻⁵ cent) = approved rate × eligible invoice items. -/
def invoiceAdvance (op1013or1016 forbidden opted usedN4Advance : Bool) (rate : Rate) (items : Cents) :
    Option Int :=
  if op1013or1016 && !forbidden && opted && !usedN4Advance then some (scaled items rate) else none

/-- Source: Portaria 152/2016 [decreto] art. 57 n.ºs 7-8 (vigor 2025-06-18). Regularisation within 45 business days
of receipt; failing it, repayment within the next 30 business days. -/
def regularisationDeadline (C : Cal) (received : Nat) : Nat := addC C.biz received 45
def repaymentDeadline (C : Cal) (received : Nat) : Nat := addC C.biz (regularisationDeadline C received) 30

/-- Source: Portaria 152/2016 [decreto] art. 57 n.ºs 9-10 (vigor 2025-06-18). At most five (non-advance) payment
requests, the last worth at least 20 % of the total eligible expense. -/
def requestsOk (requests : List Cents) (totalEligible : Cents) : Bool :=
  decide (requests.length ≤ 5) &&
    match requests.getLast? with
    | some l => decide (l * 100 ≥ totalEligible * 20)
    | none => true

/-- Source: Portaria 152/2016 [decreto] art. 57 n.ºs 11-13 (vigor 2025-06-18); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. The last request within 90 days of conclusion (unless
IFAP extends); in the PDR 2020 closing year, also at least three months before the closing date. -/
def lastRequestOk (conclusion submitted : Date) (extended : Bool) (closing : Option Date) : Bool :=
  (extended || decide (submitted.toDays ≤ conclusion.toDays + 90)) &&
    match closing with
    | some c => decide (submitted ≤ mesesAntes c 3)
    | none => true

/-- Last request on 31 March for a closing date of 30 June: the last day was 30 March. -/
example : lastRequestOk ⟨2026, 1, 15⟩ ⟨2026, 3, 31⟩ false (some ⟨2026, 6, 30⟩) = false := by decide

/-! ## Article 61 — reductions and exclusions -/

inductive Outcome61 | full | reduced25 | returnAll | revocable | returnAllPossible
  deriving DecidableEq, Repr

/-- Source: Portaria 152/2016 [decreto] art. 61 n.ºs 3-5, 7 (vigor 2021-09-08). False information on selection
criteria → exclusion / annulment and return of everything (n.º 4); eligibility breach → possible total return (n.º 3);
mandatory selection criterion unmet at the last payment request → 25 % reduction (n.º 5); start not proven in time →
possible revocation (n.º 7). -/
def outcome61 (falseInfo eligibilityBreach selectionBreach startNotProven : Bool) : Outcome61 :=
  if falseInfo then .returnAll
  else if eligibilityBreach then .returnAllPossible
  else if startNotProven then .revocable
  else if selectionBreach then .reduced25
  else .full

/-- Source: Portaria 152/2016 [decreto] art. 61 n.º 5 (vigor 2021-09-08). Reading A: majoração removed, the rest cut
by 25 % (10⁻⁵ cent × 100). -/
def paidReadingA (cost : Cents) (base _maj : Rate) : Int := cost * (base * 75)

/-- Source: Portaria 152/2016 [decreto] art. 61 n.º 5 (vigor 2021-09-08). Reading B: whole payment (with majoração)
cut by 25 % (10⁻⁵ cent × 100). -/
def paidReadingB (cost : Cents) (base maj : Rate) : Int := cost * ((base + maj) * 75)

/-- Source: Portaria 152/2016 [decreto] art. 61 n.º 8 (vigor 2021-09-08). Operation 10.2.1.3, job criterion missed
because of COVID-19 revenue loss: only the 10 % majoração (10 percentage points) is withdrawn (10⁻⁵ cent × 100). -/
def paidCovid (cost : Cents) (base maj : Rate) : Int := cost * ((base + maj - 10000) * 100)

theorem covid_milder_readingA (cost : Cents) (base : Rate) (h0 : 0 ≤ cost) (hb : 0 ≤ base) :
    paidReadingA cost base 10000 ≤ paidCovid cost base 10000 := by
  unfold paidReadingA paidCovid
  exact Int.mul_le_mul_of_nonneg_left (by unfold Rate at *; omega) h0

theorem covid_readingB_iff (cost : Cents) (base : Rate) (h0 : 0 < cost) :
    paidReadingB cost base 10000 ≤ paidCovid cost base 10000 ↔ 30000 ≤ base := by
  unfold paidReadingB paidCovid
  unfold Rate Cents at *
  constructor
  · intro h
    have := Int.le_of_mul_le_mul_left h h0
    omega
  · intro h
    exact Int.mul_le_mul_of_nonneg_left (by omega) (Int.le_of_lt h0)

end Law.Acts.Portaria_152_2016.P007
