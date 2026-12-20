import Law.Common

/-!
# Varios batch 2028: Portaria 11/2012 (IPDJ regional councils), Portaria 379/2012 (IG «Minho»),
# Portaria 285/2012 (permanent certificate), Portaria 108/2013 (APA structure), Portaria 145/2014 (team heads),
# Portaria 283/2014 (GNS fee reductions), Portaria 10/2014 (PJ supplements), Portaria 342/2015 (DGRM fees),
# Portaria 223/2015 (prescriptions and pharmacy invoicing)

## Articles formalized
* Portaria 11/2012 [anexo] art. 22 (CCR: 7 members, at least 2 ordinary meetings a year, extraordinary meeting when
  convened by the Regional Director or asked by one third of the members).
* Portaria 379/2012 art. 7 (20 000 kg/ha; Alvarinho 10 666 kg/ha, 13 500 kg/ha when the CVRVV requirements are met),
  art. 8 (must yield 75 l / 100 kg, Alvarinho-labelled 65 l; authorisation of operations outside the area; natural
  alcohol 7 % vol, liqueur wines 12 % vol), art. 10 (analytical minima per product, approval), art. 13 (Alvarinho
  labelling 100 % alone / 30 % with others; «Sujeito a depósito»).
* Portaria 285/2012 art. 7 (subscription of 1 to 4 years), art. 8 (fees 55/88/132/154 € and 20/35/45/50 €).
* Portaria 108/2013 [anexo] art. 1 n.º 4-5 (at most 55 divisions/offices; at most 5 simultaneous teams; at most 2 team
  heads paid as 1st-grade intermediate managers).
* Portaria 145/2014 art. 14 (3 team heads, up to 4 for PRR projects while they last).
* Portaria 283/2014 art. 4 (PME −25 %), art. 5 (−50 % for credentialing of natural persons for MNE, Defence, Armed
  Forces).
* Portaria 10/2014 arts. 1-4 (PJ piquete supplement as % of TRU level 19 rounded up to the tenth of a euro; prevention
  40 %; hourly value piquete/12, doubled from 24 h; caps; shift supplement).
* Portaria 342/2015 art. 2-A (digital −10 %; 10 % to the terminal provider), art. 3 (cancellation more than 24 h
  before), art. 4 (surcharges 150 % / 200 % / 50 % / 100 %), art. 7 (3 % of port revenue excluding pilotage; monthly
  remittance), art. 8 (−20 % for DRAP resale of items 3.1-3.3; postage).
* Portaria 223/2015 art. 2 (30-day validity), art. 3 (which package may be dispensed; price window), art. 5 (documents
  by day 10 of the following month).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`). Alcohol in tenths of % vol, acidity in tenths of g/l (Nat).
* Portaria 379/2012 art. 7 n.º 2 «10.666 kg»: the dot is the Portuguese thousands separator (10 666 kg), consistent
  with the 13 500 kg exception being higher.
* Portaria 285/2012 art. 8: durations outside 1-4 years have no fee (`none`), matching art. 7.
* Portaria 10/2014 art. 1 n.º 2 «arredondados para as décimas de euros imediatamente superiores» read as a ceiling to
  a multiple of 10 cents (an exact multiple stays). TRU level 19 and the base pay are parameters. Art. 3 amounts are
  kept exact in 1/60 cent (prevention = 24/60 of the piquete, one hour = 5/60). «a partir das 24 horas» is an input
  split of the hours (before / from 24 h).
* Portaria 342/2015 art. 4: surcharges are each computed on the annex I value and added (n.º 2-4 all say «sobre o
  valor respetivo fixado no anexo i»). The art. 2-A digital reduction is applied to the whole fee due (another reading
  applies it to the annex value only; they differ by 10 % of the surcharges).
* Portaria 223/2015 art. 2: «30 dias a contar ... da data da prescrição» = valid up to prescription + 30 days.
  Art. 3 n.º 4: the price window opens on the first day of the previous calendar quarter.

## Findings
* Portaria 10/2014 art. 3 n.º 3: depends on the reading. «Em caso algum o montante total auferido em
  função do disposto nos artigos 2.º a 4.º pode exceder o do correspondente suplemento de piquete»,
  and art. 4 is the shift supplement (15-25 % of base pay).
  - literal, with art. 4: the shift supplement counts towards a cap of one piquete supplement and is
    cut when it exceeds it (`literal_cap_cuts_shift`);
  - limited to arts. 2 and 3 (prevention and hours): both are measured by the piquete supplement,
    while a shift has no «correspondente suplemento de piquete», and DL 138/2019 art. 75 n.º 1 names
    «suplementos de piquete, de prevenção ou de turnos» as separate. The shift supplement is not
    cut, and there is no defect.
  `shift_cap_readings_differ` compares them. Portaria 98/97, the earlier act, is not in the DB.

## Notes (not findings)
* Portaria 10/2014 art. 1 n.º 2 says «números anteriores» with only one number before it; art. 2 «nos termos dos
  números anteriores» means art. 1. Drafting slips with no effect.
* Portaria 10/2014 art. 3: prevention takes 40 % of the cap, so at most 7.2 hours of work are payable before the cap of
  n.º 3 binds (`eight_hours_hit_cap`).
* Portaria 285/2012 art. 8 n.º 1: 2 and 3-year subscriptions cost the same per year (44 €), and the third year costs
  more at the margin (44 €) than the second (33 €) (`record_per_year_flat_2_3`). Pacto social prices fall strictly.
* Portaria 342/2015 art. 3 n.º 2 points to «despesas de natureza administrativa, previstas no n.º 2 do artigo 5.º»,
  but art. 5 n.º 2 (read in the DB) lists transport, lodging and allowances for services abroad; no administrative
  expense is defined anywhere in the act. Kept as a parameter (`adminExpenses`).
* Portaria 342/2015 art. 4 n.º 1 defines normal hours as Monday-Friday 8-20 h without excluding holidays; read
  literally, n.º 2 b) (holidays 200 %) reaches a weekday holiday only outside 8-20 h (`weekday_holiday_daytime_no_surcharge`).
  Left as a note: the evident intent is that holidays are outside normal hours.
* Portaria 379/2012: art. 8 n.º 5 (natural alcohol of the must 7 % vol) is below art. 10 n.º 1 a) (acquired 8,5 % vol)
  — not a conflict (enrichment / different stage).
* Portaria 283/2014 arts. 4-5: the beneficiaries (PME / State areas) are disjoint, so no stacking question arises.
* Portaria 142/2015 art. 3-A is triaged (spent: hunting season 2017/2018 and the 2018 fee exemption).

## Left out
Portaria 11/2012 art. 22 n.º 1-2, 5 (organisational); Portaria 379/2012 art. 8 n.º 1-2, art. 10 n.º 6-7 content of
other norms; Portaria 108/2013 art. 1 n.º 1-3, 6 (list of units, only counted); Portaria 223/2015 art. 3 n.º 5-6 and
art. 5 n.º 2-6 (form of documents).
-/

namespace Law.Acts.Varios.P2028

open Law

/-! ## Portaria 11/2012 -/

/-- Source: Portaria 11/2012 [anexo] art. 22 n.º 3 (vigor 1900-01-01). CCR composition: the Regional Director (presiding) plus six representatives (b) to g)). -/
def ccrMembers : Nat := 1 + 6

/-- Source: Portaria 11/2012 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Ordinary meetings at least twice a year; an extraordinary meeting when convened by the Regional Director or asked by one third of the members. -/
def ccrOrdinaryOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: Portaria 11/2012 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Extraordinary meeting trigger. -/
def ccrExtraordinary (convenedByDirector : Bool) (requesters members : Nat) : Bool :=
  convenedByDirector || decide (members ≤ 3 * requesters)

/-- With the full council, three members can force an extraordinary meeting, two cannot. -/
theorem ccr_three_requesters_needed :
    ccrExtraordinary false 3 ccrMembers = true ∧ ccrExtraordinary false 2 ccrMembers = false := by decide

/-! ## Portaria 379/2012 (IG «Minho») -/

/-- Source: Portaria 379/2012 [decreto] art. 7 (vigor 2015-08-01). Maximum yield in kg/ha: 20 000 in general; Alvarinho 10 666, or 13 500 for vineyards meeting the productivity and quality requirements set by the CVRVV general council. -/
def maxYieldKgHa (alvarinho meetsCvrvvRequirements : Bool) : Nat :=
  if alvarinho then (if meetsCvrvvRequirements then 13500 else 10666) else 20000

/-- Alvarinho's ceiling stays below the general one even with the CVRVV exception. -/
theorem alvarinho_yield_below_general (q : Bool) : maxYieldKgHa true q < maxYieldKgHa false q := by
  cases q <;> decide

/-- Source: Portaria 379/2012 [decreto] art. 8 n.º 3 (vigor 2015-08-01). Maximum must yield in litres per 100 kg of grapes: 75, or 65 for musts for wines labelled with the Alvarinho variety. -/
def maxMustLPer100kg (forAlvarinhoLabel : Bool) : Nat := if forAlvarinhoLabel then 65 else 75

/-- Source: Portaria 379/2012 [decreto] art. 8 n.º 3 (vigor 2015-08-01). Must yield respected. -/
def mustYieldOk (forAlvarinhoLabel : Bool) (litres grapesKg : Nat) : Bool :=
  decide (100 * litres ≤ maxMustLPer100kg forAlvarinhoLabel * grapesKg)

/-- Combined arts. 7 and 8: at most 8 775 l of Alvarinho must per hectare against 15 000 l in general. -/
theorem max_must_per_ha :
    maxYieldKgHa true true * maxMustLPer100kg true / 100 = 8775 ∧
    maxYieldKgHa false false * maxMustLPer100kg false / 100 = 15000 := by decide

/-- Source: Portaria 379/2012 [decreto] art. 8 n.º 4 (vigor 2015-08-01). Desulphitation and fermentation of muted musts in the proximity area may be authorised only on request of a registered agent who bears the cost of compulsory transit controls and bottles the products. -/
def outsideAreaOperationAuthorisable (requestedByRegisteredAgent inProximityArea agentBearsControlCost
    agentIsBottler : Bool) : Bool :=
  requestedByRegisteredAgent && inProximityArea && agentBearsControlCost && agentIsBottler

/-- Source: Portaria 379/2012 [decreto] art. 8 n.º 5 (vigor 2015-08-01). Minimum natural alcohol of the must (tenths of % vol): 7 % vol, 12 % vol for liqueur wines. -/
def mustNaturalAlcoholOk (forLiqueurWine : Bool) (alcTenths : Nat) : Bool :=
  decide ((if forLiqueurWine then 120 else 70) ≤ alcTenths)

/-- IG «Minho» product categories of art. 10. -/
inductive MinhoProduct
  | wine | liqueurWine | sparkling | semiSparkling | wineSpirit | marcSpirit | vinegar
  deriving DecidableEq, Repr

/-- Analytical data of a lot (alcohol in tenths of % vol, fixed acidity in tenths of g/l tartaric). -/
structure MinhoLot where
  kind : MinhoProduct
  alc : Nat
  acid : Nat
  baseWineMeetsWineRules : Bool   -- n.º 3 a)
  fromEligibleWineAndNorms : Bool -- n.º 6
  deriving Repr

/-- Source: Portaria 379/2012 [decreto] art. 10 n.º 1-6 (vigor 1900-01-01). Analytical minima: wine 8,5 % vol and 4,5 g/l; liqueur wine 4,5 g/l; sparkling: base wine as wine, 10 % vol, 4,5 g/l; semi-sparkling 4,5 g/l; wine spirit 37,5 % vol; marc spirit 40 % vol; vinegar from eligible wine. -/
def minhoAnalyticalOk (l : MinhoLot) : Bool :=
  match l.kind with
  | .wine => decide (85 ≤ l.alc) && decide (45 ≤ l.acid)
  | .liqueurWine => decide (45 ≤ l.acid)
  | .sparkling => l.baseWineMeetsWineRules && decide (100 ≤ l.alc) && decide (45 ≤ l.acid)
  | .semiSparkling => decide (45 ≤ l.acid)
  | .wineSpirit => decide (375 ≤ l.alc)
  | .marcSpirit => decide (400 ≤ l.alc)
  | .vinegar => l.fromEligibleWineAndNorms

/-- Source: Portaria 379/2012 [decreto] art. 10 n.º 7-8 (vigor 1900-01-01). Approval requires the minima, the other legal and certifier parameters, confirmed by physico-chemical and organoleptic analysis. -/
def minhoApproved (l : MinhoLot) (otherParametersOk analysesConfirm : Bool) : Bool :=
  minhoAnalyticalOk l && otherParametersOk && analysesConfirm

/-- A wine that passes also meets the acquired-alcohol floor above the must's natural floor of art. 8 n.º 5. -/
theorem approved_wine_above_must_floor (l : MinhoLot) (o a : Bool) (hk : l.kind = .wine)
    (h : minhoApproved l o a = true) : 70 < l.alc := by
  simp [minhoApproved, minhoAnalyticalOk, hk] at h
  omega

/-- How the Alvarinho variety appears on the label. -/
inductive AlvarinhoMention | none | alone | withOthers
  deriving DecidableEq, Repr

/-- Source: Portaria 379/2012 [decreto] art. 13 n.º 1-4 (vigor 2015-08-01). Label approved beforehand by the certifier; Alvarinho alone only for 100 % Alvarinho, with other varieties at least 30 %; products that may show deposit only with «Sujeito a depósito» or equivalent. -/
def minhoLabelOk (approvedByCertifier : Bool) (m : AlvarinhoMention) (alvarinhoPct : Nat)
    (mayShowDeposit depositMention : Bool) : Bool :=
  approvedByCertifier &&
  (match m with
   | .none => true
   | .alone => decide (alvarinhoPct = 100)
   | .withOthers => decide (30 ≤ alvarinhoPct)) &&
  (!mayShowDeposit || depositMention)

/-! ## Portaria 285/2012 -/

/-- Service subscribed. -/
inductive CertService | recordsAndDocuments | articlesOfAssociation
  deriving DecidableEq, Repr

/-- Source: Portaria 285/2012 [corpo] art. 8 n.º 1-2 (vigor 2015-11-01). One-off fee for a subscription of 1-4 years (art. 7, vigor 1900-01-01): records and documents 55/88/132/154 €; updated articles 20/35/45/50 €. -/
def subscriptionFee (s : CertService) (years : Nat) : Option Cents :=
  match s, years with
  | .recordsAndDocuments, 1 => some 5500
  | .recordsAndDocuments, 2 => some 8800
  | .recordsAndDocuments, 3 => some 13200
  | .recordsAndDocuments, 4 => some 15400
  | .articlesOfAssociation, 1 => some 2000
  | .articlesOfAssociation, 2 => some 3500
  | .articlesOfAssociation, 3 => some 4500
  | .articlesOfAssociation, 4 => some 5000
  | _, _ => none

/-- Source: Portaria 285/2012 [corpo] art. 7 (vigor 1900-01-01). The subscription lasts one, two, three or four years. -/
def subscriptionDurationOk (years : Nat) : Bool := decide (1 ≤ years ∧ years ≤ 4)

/-- A fee exists exactly for the durations art. 7 allows. -/
theorem fee_iff_duration (s : CertService) (y : Nat) :
    (subscriptionFee s y).isSome = subscriptionDurationOk y := by
  cases s <;> rcases y with _ | _ | _ | _ | _ | y <;> simp [subscriptionFee, subscriptionDurationOk]

/-- Records: 2 and 3 years cost the same per year (44 €), and the third year costs more at the margin than the second. -/
theorem record_per_year_flat_2_3 :
    8800 * 3 = 13200 * 2 ∧ (13200 - 8800 : Int) > 8800 - 5500 := by decide

/-! ## Portaria 108/2013 and Portaria 145/2014 -/

/-- Source: Portaria 108/2013 [anexo] art. 1 n.º 4-5 (vigor 2025-01-01). APA: at most 55 divisions and offices at any time; at most 5 simultaneous multidisciplinary teams, each led by one head; at most 2 heads with the 1st-grade intermediate-manager pay status. -/
def apaStructureOk (divisionsAndOffices teams firstGradeHeads : Nat) : Bool :=
  decide (divisionsAndOffices ≤ 55) && decide (teams ≤ 5) && decide (firstGradeHeads ≤ 2)
    && decide (firstGradeHeads ≤ teams)

/-- Source: Portaria 145/2014 [corpo] art. 14 (vigor 2021-12-14). At most 3 heads of multidisciplinary teams, or 4 when the extra head serves PRR projects, only while those projects last. -/
def teamHeadsOk (nonPrrHeads prrHeads : Nat) (prrProjectsRunning : Bool) : Bool :=
  decide (nonPrrHeads + prrHeads ≤ 3) ||
  (prrProjectsRunning && decide (nonPrrHeads + prrHeads ≤ 4) && decide (nonPrrHeads ≤ 3))

/-- The fourth head is never available for non-PRR work. -/
theorem fourth_head_only_prr (n : Nat) (r : Bool) : teamHeadsOk n 0 r = decide (n ≤ 3) := by
  cases r <;> simp [teamHeadsOk] <;> omega

/-! ## Portaria 283/2014 (GNS) -/

/-- Who receives the service. -/
inductive GnsClient | pme | stateMneDefenceArmedForces | other
  deriving DecidableEq, Repr

/-- Source: Portaria 283/2014 [decreto] art. 4 n.º 1 (vigor 1900-01-01). PME: 25 % reduction on every applicable fee. Also Source: Portaria 283/2014 [decreto] art. 5 (vigor 2018-05-16). 50 % reduction of the credentialing / renewal / upgrade of natural persons fee for MNE, Defence and the Armed Forces. Result in 10⁻⁵ cent. -/
def gnsFeeScaled (c : GnsClient) (isPersonCredentialing : Bool) (fee : Cents) : Int :=
  match c with
  | .pme => scaled fee 75000
  | .stateMneDefenceArmedForces => scaled fee (if isPersonCredentialing then 50000 else 100000)
  | .other => scaled fee 100000

/-! ## Portaria 10/2014 (Polícia Judiciária) -/

/-- PJ categories of art. 1. -/
inductive PjCategory | coordinator | inspectorChief | inspectorOrOther
  deriving DecidableEq, Repr

/-- Source: Portaria 10/2014 [corpo] art. 1 n.º 1 (vigor 2023-04-27). Piquete percentage (milli-percent) of TRU level 19: working days 9,3 / 8,5 / 8,3 %; Saturdays, Sundays and holidays 11,6 / 10,7 / 10,5 %. -/
def piquetePct (c : PjCategory) (restDay : Bool) : Rate :=
  match c, restDay with
  | .coordinator, false => 9300
  | .inspectorChief, false => 8500
  | .inspectorOrOther, false => 8300
  | .coordinator, true => 11600
  | .inspectorChief, true => 10700
  | .inspectorOrOther, true => 10500

/-- Source: Portaria 10/2014 [corpo] art. 1 n.º 2 (vigor 2023-04-27). Piquete supplement in cents: % of TRU level 19, rounded up to the tenth of a euro. -/
def piquete (tru19 : Cents) (c : PjCategory) (restDay : Bool) : Cents :=
  (scaled tru19 (piquetePct c restDay) + 999999) / 1000000 * 10

/-- The supplement is higher on rest days and grows with the category, for every TRU value. -/
theorem piquete_ordered (t : Cents) (r : Bool) (ht : 0 ≤ t) :
    piquete t .inspectorOrOther r ≤ piquete t .inspectorChief r ∧
    piquete t .inspectorChief r ≤ piquete t .coordinator r ∧
    (∀ c, piquete t c false ≤ piquete t c true) := by
  refine ⟨?_, ?_, ?_⟩
  · cases r <;> simp only [piquete, piquetePct, scaled, Cents] at * <;> omega
  · cases r <;> simp only [piquete, piquetePct, scaled, Cents] at * <;> omega
  · intro c; cases c <;> simp only [piquete, piquetePct, scaled, Cents] at * <;> omega

/-- Source: Portaria 10/2014 [corpo] art. 2 (vigor 1900-01-01). Prevention supplement: 40 % of the piquete value, in 1/60 cent. -/
def prevention60 (piq : Cents) : Int := 24 * piq

/-- Source: Portaria 10/2014 [corpo] art. 3 n.º 1-2 (vigor 1900-01-01). Effective work in prevention: hourly value = piquete / 12, plus 100 % for hours from 24 h; in 1/60 cent. -/
def hoursPay60 (piq : Cents) (hoursBefore24 hoursFrom24 : Nat) : Int :=
  5 * piq * (hoursBefore24 + 2 * hoursFrom24 : Nat)

/-- Shift regimes of Portaria 10/2014 art. 4. -/
inductive ShiftRegime | permanent | weeklyProlonged | weekly
  deriving DecidableEq, Repr

/-- Source: Portaria 10/2014 [corpo] art. 4 (vigor 1900-01-01). Shift supplement (milli-percent of base pay): permanent 22 / 25 %, prolonged weekly 20 / 22 %, weekly 15 / 20 % (partial / total). -/
def shiftPct (s : ShiftRegime) (total : Bool) : Rate :=
  match s, total with
  | .permanent, false => 22000 | .permanent, true => 25000
  | .weeklyProlonged, false => 20000 | .weeklyProlonged, true => 22000
  | .weekly, false => 15000 | .weekly, true => 20000

/-- Source: Portaria 10/2014 [corpo] art. 4 (vigor 1900-01-01). Shift supplement in 1/60 cent (exact). -/
def shift60 (base : Cents) (s : ShiftRegime) (total : Bool) : Int :=
  base * shiftPct s total * 60 / 100000

/-- Source: Portaria 10/2014 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Cap «artigos 2.º a 4.º»: restricted reading counts prevention and hours (arts. 2-3) against the piquete value. -/
def capOkRestricted (piq : Cents) (prev hours : Int) : Bool := decide (prev + hours ≤ 60 * piq)

/-- Source: Portaria 10/2014 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Literal reading: the shift supplement of art. 4 also counts against the piquete value. -/
def capOkLiteral (piq : Cents) (prev hours shift : Int) : Bool := decide (prev + hours + shift ≤ 60 * piq)

/-- Source: Portaria 10/2014 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Monthly payments of art. 3 never above one third of base pay (in 1/60 cent). -/
def monthlyCapOk (monthlyPay60 : Int) (base : Cents) : Bool := decide (3 * monthlyPay60 ≤ 60 * base)

/-- Eight hours of work on top of prevention already exceed the piquete value (7 hours do not). -/
theorem eight_hours_hit_cap (p : Cents) (hp : 0 < p) :
    capOkRestricted p (prevention60 p) (hoursPay60 p 8 0) = false ∧
    capOkRestricted p (prevention60 p) (hoursPay60 p 7 0) = true := by
  simp only [capOkRestricted, prevention60, hoursPay60, Cents] at *
  constructor <;> simp <;> omega

/-- Finding that depends on the reading: the two readings of «artigos 2.º a 4.º» differ for every
worker with a positive shift supplement whose prevention and hours are at the restricted cap. -/
theorem shift_cap_readings_differ (p : Cents) (prev hours sh : Int) (hsh : 0 < sh)
    (hcap : prev + hours = 60 * p) :
    capOkRestricted p prev hours = true ∧ capOkLiteral p prev hours sh = false := by
  simp only [capOkRestricted, capOkLiteral, Cents] at *
  constructor <;> simp <;> omega

/-- Finding that depends on the reading: if the cap includes art. 4, a permanent total-shift worker
whose 25 % of base pay exceeds the piquete value breaches it with no prevention or overtime at all.
If it covers only arts. 2 and 3, it does not apply to the shift supplement. -/
theorem literal_cap_cuts_shift (base p : Cents) (h : 60 * p < shift60 base .permanent true) :
    capOkLiteral p 0 0 (shift60 base .permanent true) = false := by
  simp only [capOkLiteral, Cents] at *
  simp; omega

/-! ## Portaria 342/2015 (DGRM) -/

/-- Source: Portaria 342/2015 [decreto] art. 2-A n.º 1 (vigor 2019-05-29). Fees reduced to 90 % when the licence or certificate is requested exclusively in digital form (10⁻⁵ cent). -/
def digitalFeeScaled (fee : Cents) (exclusivelyDigital : Bool) : Int :=
  scaled fee (if exclusivelyDigital then 90000 else 100000)

/-- Source: Portaria 342/2015 [decreto] art. 2-A n.º 2 (vigor 2019-05-29). Service through an access terminal (DL 43/2018 art. 4 n.º 3): 10 % of the fees collected goes to the terminal provider (10⁻⁵ cent). -/
def terminalTransferScaled (collected : Cents) (viaTerminal : Bool) : Int :=
  if viaTerminal then scaled collected 10000 else 0

/-- Source: Portaria 342/2015 [decreto] art. 3 n.º 2-3 (vigor 1900-01-01). Cancellation by the applicant more than 24 h before the service: only the administrative expenses are charged, deducted from any refund; otherwise this article gives no rule (`none`). -/
def cancellationRefund (hoursBefore : Nat) (paid adminExpenses : Cents) : Option Cents :=
  if 24 < hoursBefore then some (max 0 (paid - adminExpenses)) else none

/-- Time slot of the service. -/
inductive DgrmSlot | normal | workingDayNight | restDayOrHoliday
  deriving DecidableEq, Repr

/-- Source: Portaria 342/2015 [decreto] art. 4 n.º 1-2 (vigor 1900-01-01). Literal slot: normal hours Monday-Friday 8-20 h; working days 20-8 h; Saturdays, Sundays and holidays (weekday 0 = Monday). -/
def dgrmSlot (weekday hour : Nat) (holiday : Bool) : DgrmSlot :=
  if weekday < 5 ∧ 8 ≤ hour ∧ hour < 20 then .normal
  else if weekday < 5 ∧ !holiday then .workingDayNight
  else .restDayOrHoliday

/-- Source: Portaria 342/2015 [decreto] art. 4 n.º 1-4 (vigor 1900-01-01). Total fee in percent of the annex I value: 100 + outside-hours surcharge at the applicant's request (150 % / 200 %) + change of place in the last 24 h (50 %) + urgency within 24 h (100 %). -/
def dgrmTotalPct (s : DgrmSlot) (atApplicantRequest placeChangedLast24h urgent : Bool) : Nat :=
  100 + (if atApplicantRequest then (match s with | .normal => 0 | .workingDayNight => 150 | .restDayOrHoliday => 200) else 0)
      + (if placeChangedLast24h then 50 else 0) + (if urgent then 100 else 0)

/-- The surcharges stack to at most 4,5 times the annex value. -/
theorem dgrm_max_total (s : DgrmSlot) (a b c : Bool) : dgrmTotalPct s a b c ≤ 450 := by
  cases s <;> cases a <;> cases b <;> cases c <;> decide

/-- Note: read literally, a service on a weekday holiday between 8 and 20 h is within normal hours. -/
theorem weekday_holiday_daytime_no_surcharge :
    dgrmTotalPct (dgrmSlot 1 10 true) true false false = 100 := by decide

/-- Source: Portaria 342/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). DGRM own revenue: 3 % of account 72 «Prestação de Serviços» of each port administration, excluding pilotage (10⁻⁵ cent). -/
def portRevenueShareScaled (account72 pilotage : Cents) : Int := scaled (account72 - pilotage) 3000

/-- Source: Portaria 342/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Monthly amounts sent by the last working day of the following month (that day is an input). -/
def remittanceOnTime (lastWorkingDayNextMonth sent : Date) : Bool := decide (sent ≤ lastWorkingDayNextMonth)

/-- Source: Portaria 342/2015 [decreto] art. 8 n.º 2-3 (vigor 1900-01-01). Annex II price, reduced by 20 % for DRAP purchases for resale of items 3.1-3.3, plus postage when mailed at the buyer's request (10⁻⁵ cent). -/
def goodsPriceScaled (price : Cents) (drapResaleOfItems3_1to3_3 : Bool) (postage : Cents) (mailed : Bool) : Int :=
  scaled price (if drapResaleOfItems3_1to3_3 then 80000 else 100000)
    + (if mailed then scaled postage 100000 else 0)

/-! ## Portaria 223/2015 -/

/-- Source: Portaria 223/2015 [corpo] art. 2 (vigor 1900-01-01). For State reimbursement, a prescription of reimbursed medicines is valid 30 continuous days from prescription, except renewable prescriptions and sold-out medicines. -/
def prescriptionValid (renewable soldOut : Bool) (prescribed dispensed : Date) : Bool :=
  renewable || soldOut || (decide (prescribed ≤ dispensed) && decide (dispensed ≤ prescribed.addDays 30))

/-- Source: Portaria 223/2015 [corpo] art. 3 n.º 1-3 (vigor 1900-01-01). Packages that may be dispensed: size not specified → the smallest available; prescribed package available → it; sold out and justified → packages totalling at most the prescribed quantity, or, if only larger packages exist, only the smallest larger one. -/
def dispensingOk (sizeSpecified : Bool) (prescribedQty : Nat) (prescribedAvailable justified : Bool)
    (available dispensed : List Nat) : Bool :=
  let minAvail := available.foldl min (available.headD 0)
  if !sizeSpecified then dispensed == [minAvail] && !available.isEmpty
  else if prescribedAvailable then dispensed == [prescribedQty]
  else if !justified then false
  else if available.any (· ≤ prescribedQty) then
    dispensed.all (fun q => available.contains q && decide (q ≤ prescribedQty))
      && decide (dispensed.foldl (· + ·) 0 ≤ prescribedQty)
  else dispensed == [minAvail] && !available.isEmpty

/-- When only larger packages exist, a pharmacy cannot dispense a larger one than the smallest. -/
example : dispensingOk true 20 false true [28, 56] [56] = false ∧
    dispensingOk true 20 false true [28, 56] [28] = true := by decide

/-- First day of the calendar quarter preceding the one containing `d`. -/
def prevQuarterStart (d : Date) : Date :=
  let q := (d.m - 1) / 3
  if q = 0 then ⟨d.y - 1, 10, 1⟩ else ⟨d.y, 3 * (q - 1) + 1, 1⟩

/-- Source: Portaria 223/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). For brand-exception prescriptions for treatments over 28 days, prices considered: in force on the dispensing date and whose validity began on or after the first day of the previous calendar quarter. -/
def priceConsidered (brandExceptionContinuity : Bool) (treatmentDays : Nat) (dispensing priceStart : Date)
    (inForceAtDispensing : Bool) : Bool :=
  inForceAtDispensing &&
    (!(brandExceptionContinuity && decide (28 < treatmentDays)) || decide (prevQuarterStart dispensing ≤ priceStart))

/-- Source: Portaria 223/2015 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Prescriptions, dispensing data, monthly e-invoice and debit/credit notes sent to the Invoice Checking Centre by day 10 of the month after supply. -/
def invoiceDeadline (supply : Date) : Date :=
  if supply.m = 12 then ⟨supply.y + 1, 1, 10⟩ else ⟨supply.y, supply.m + 1, 10⟩

/-- Source: Portaria 223/2015 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Sent on time. -/
def invoiceOnTime (supply sent : Date) : Bool := decide (sent ≤ invoiceDeadline supply)

/-- The deadline always falls after the supply date (any day number up to 31). -/
theorem invoice_deadline_window (y m d : Nat) (hd : 1 ≤ d ∧ d ≤ 31) :
    (⟨y, m, d⟩ : Date) < invoiceDeadline ⟨y, m, d⟩ := by
  simp only [invoiceDeadline, LT.lt, Date.key]
  split <;> simp <;> omega

end Law.Acts.Varios.P2028
