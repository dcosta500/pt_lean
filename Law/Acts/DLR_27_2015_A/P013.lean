import Law.Common
import Law.Publico.Contratos

/-!
# DLR 27/2015/A — Azores regional public-procurement regime, batch 013

Text: `DLR 27/2015/A [corpo]` as stored in `data/dre.sqlite3` (vigor shown as 1900-01-01, i.e. the
original 2015 text). The regime adapts the Código dos Contratos Públicos (CCP); comparisons are made with
the national figures already encoded in `Law.Publico.Contratos` (CCP as in force from 2026-10-01, plus
art. 128 whose DB text is the 1900-01-01 one).

## Articles formalized
2 (regional contracting entities, seat condition, which CCP regime applies), 6 (in-house > 80 %,
cooperation < 20 %, non-market prestations), 19, 20, 21 (ajuste direto ceilings 150 000 € / 75 000 € /
75 000 €; concurso without JOUE capped by the Directive thresholds), 24 (lots: per-lot use of AD / national
concurso, aggregate sums, the 1 000 000 € / 80 000 € small-lot exemption within 20 %), 29 (abnormally low
price ≥ 40 % below; exclusion conditions), 31 (resolution grounds, ≥ 25 % price increase), 33 (impediments;
one-year maximum for alínea d)), 34 (reserved contracts, ≥ 30 % workers), 37 (suspension ≤ 60 days in total),
39 (minimum proposal deadlines 30 / 35 / 15 / 10 days), 41 (no written form; ten-day stand-still before
execution and its exceptions), 43 (no caução below 200 000 €; reinforcement ≤ 2 %), 45 (simplified AD
≤ 25 000 € works / ≤ 15 000 € goods), 46 (no price revision, ≤ 3 years), 53 (30 days), 54 (documents within
5 days), 55 (signature within 10 days, caducidade), 57 (hearing ≥ 5 days), 67 (40 days), 74 (direct payment
to subcontractors), 75 (modification grounds, 10/20/15/50 %, cumulation, publicity), 78 (trabalhos a mais,
20 % cumulative cap).

## Modelling choices and readings
* Money in cents (`Nat`), percentages kept exact by cross-multiplication.
* Directive 2014/24/UE art. 4 thresholds (arts. 19 b), 20 b), 21 b)) are not in the DB: parameter `dir`.
* Day periods are counted as offsets (days elapsed since the trigger). Art. 41 n.º 4 "antes de decorrido o
  prazo de dez dias": execution may start once more than 10 days have elapsed.
* Year periods (arts. 33 n.º 2, 46) use calendar anniversaries on `Date.key` (a 29 February start in a
  non-leap target year is not normalised).
* Art. 24 n.º 8 "a escolha, nos termos do disposto nos artigos anteriores, do ajuste direto …": read as
  keeping the per-lot ceilings of arts. 19–21. On that reading the n.º 8 small-lot caps never bind for ajuste
  direto (`smallLot_redundant_for_AD`); they matter only for concurso without JOUE.
* Art. 24 n.ºs 6 a)/b): the relevant sum (simultaneous base prices, or one-year rolling sum) is an input.
* Art. 75 n.º 2: alíneas a)–e) read as alternative grounds. Alínea e) "inferior a ambos os seguintes
  valores": main reading applies i) to supply/services and ii) to works; the literal "both" reading (min of the
  two) is encoded as `pct75Literal` and `art75_readings_differ` gives the gap (works: 15→10 %, 50→20 %).
* Judgment facts ("controlo análogo", "satisfatoriamente esclarecedores", "interesse público", …) are inputs.

## Notes (not findings)
* Art. 74 n.º 4 a) and c) state the same condition (payment obligation due); redundancy only.
* Art. 6 n.º 3 is garbled ("… e exercer influência decisiva na entidade controlada"); read as the
  no-direct-private-capital condition with the stated exception.
* Art. 2 n.º 2 c)/e): the three dominance limbs (financing, management control, board) are read disjunctively.
* Art. 39 n.º 3 lets urgency reduce "o prazo mínimo … previsto nos números anteriores", so even the 35-day
  non-electronic floor drops to 15 days (`urgency_undercuts_nonElectronic`).
* Art. 43 n.º 2: every contract the regional ajuste direto permits (works < 150 000 €) is caução-free, as is
  every contract below 200 000 €; the national CCP only makes caução dispensable (< 1 000 000 €).
* Art. 45: the regional simplified AD caps are 2,5× (works) and 3× (goods) the national art. 128 caps.

## Findings
* `art75e_exceeds_art78` (depends on the reading): art. 78 n.º 2 allows trabalhos a mais only while
  their cumulative price «não excede 20 % do preço contratual inicial», and n.º 4 sends anything
  beyond to a new procedure; yet art. 75 n.º 2 e) ii) allows a modification of a works contract not
  advertised in the JOUE of up to (just under) 50 % of the initial value. If extra works are a
  modification within art. 75 and its alíneas a)–e) are alternative grounds (as «c) Quando se
  verificarem as circunstâncias previstas nos artigos 78.º e 79.º» suggests), any extra work between
  20 % and 50 % fails art. 78 but passes art. 75 n.º 2 e). If art. 78 is the special rule for
  trabalhos a mais and prevails over the general rule of art. 75, the two limits govern different
  objects and the defect disappears; no definition encodes that precedence. For works advertised in
  the JOUE (15 %) there is no conflict in either reading (`art75e_joue_within_art78`).

## Left out
Art. 24 n.ºs 3–5 (lot-combination options: procedural), art. 29 n.º 4 (list of admissible justifications),
art. 33 n.º 1 b)–e) contents (inputs), art. 54 n.º 2 (contents of the invitation), the CCP rules the articles
point to (arts. 55, 57, 61, 77, 106, 181 CCP).
-/

namespace Law.Acts.DLR_27_2015_A.P013


/-! ## Art. 2 — regional contracting entities -/

/-- Kinds of body named in art. 2. -/
inductive Kind
  | regiao | autarquiaAcores | institutoRegional            -- n.º 1
  | fundacaoPublica | associacaoPublica                      -- n.º 2 a), b)
  | organismo                                                 -- n.º 2 c), d)
  | associacaoDeEntidades                                    -- n.º 2 e)
  | outra
  deriving DecidableEq, Repr

/-- Facts about a body relevant to art. 2 n.º 2 c)–e). `dominated`: majority-financed by, under the
management control of, or with a board majority appointed by, entities of n.º 1 / n.º 2 (or, for d), by a
c)-entity). `market`: its activity follows market logic (n.º 3). -/
structure Body where
  kind : Kind
  seatAzores : Bool
  generalInterest : Bool
  market : Bool
  dominated : Bool

/-- Source: DLR 27/2015/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). Entities that are regional without any
seat condition. -/
def isN1 (b : Body) : Bool :=
  match b.kind with
  | .regiao | .autarquiaAcores | .institutoRegional => true
  | _ => false

/-- Source: DLR 27/2015/A [corpo] art. 2 n.ºs 2-3 (vigor 1900-01-01). Entities regional only when seated in
the Azores; c)/d) need general interest without industrial/commercial character (= not market logic, n.º 3)
and dominance; e) needs dominance. -/
def isN2 (b : Body) : Bool :=
  b.seatAzores &&
  match b.kind with
  | .fundacaoPublica | .associacaoPublica => true
  | .organismo => b.generalInterest && !b.market && b.dominated
  | .associacaoDeEntidades => b.dominated
  | _ => false

/-- Which CCP regime applies. Source: DLR 27/2015/A [corpo] art. 2 n.ºs 4-5 (vigor 1900-01-01): n.º 1
entities follow CCP art. 2 n.º 1 rules, n.º 2 entities CCP art. 2 n.º 2 rules. -/
inductive CcpRegime | art2n1 | art2n2 | none
  deriving DecidableEq, Repr

def regime (b : Body) : CcpRegime :=
  if isN1 b then .art2n1 else if isN2 b then .art2n2 else .none

/-- A body of n.º 2 seated outside the Azores is never a regional contracting entity. -/
theorem n2_needs_seat (b : Body) (h : b.seatAzores = false) (hk : isN1 b = false) :
    regime b = .none := by
  simp [regime, hk, isN2, h]

/-- A body whose activity follows market logic is never a c)-organism. -/
theorem market_organismo_excluded (b : Body) (hk : b.kind = .organismo) (hm : b.market = true) :
    regime b = .none := by
  simp [regime, isN1, isN2, hk, hm]

/-! ## Art. 6 — excluded contracts -/

/-- Source: DLR 27/2015/A [corpo] art. 6 n.ºs 2, 4, 5, 7 (vigor 1900-01-01). In-house exclusion:
analogous control (isolated per n.º 4, or joint per n.º 5 a)+b)) and more than 80 % of activity for the
controllers (`ctrl` of `total`, three-year average or credible projection per n.ºs 7-8). -/
def inHouse (isolatedDecisive jointAllRepresented jointNoContrary : Bool) (ctrl total : Nat) : Bool :=
  (isolatedDecisive || (jointAllRepresented && jointNoContrary)) && decide (100 * ctrl > 80 * total)

/-- Source: DLR 27/2015/A [corpo] art. 6 n.º 3 (vigor 1900-01-01). No direct private capital, except
participation without control or veto required by law in conformity with the Treaties. -/
def capitalOK (directPrivate : Bool) (requiredNoControl : Bool) : Bool :=
  !directPrivate || requiredNoControl

/-- Source: DLR 27/2015/A [corpo] art. 6 n.ºs 1, 2, 3, 6 (vigor 1900-01-01). Part II does not apply:
non-market prestations (n.º 1), in-house (n.ºs 2-3), or public-public cooperation (n.º 6 a)-c), with less
than 20 % of the activities on the open market). -/
def partIIExcluded (nonMarket : Bool) (inHouseOK capOK : Bool)
    (coopCommon coopPublicInterest : Bool) (marketAct coopTotal : Nat) : Bool :=
  nonMarket || (inHouseOK && capOK) ||
  (coopCommon && coopPublicInterest && decide (100 * marketAct < 20 * coopTotal))

/-- The 80 % and 20 % tests are complementary: if strictly more than 80 % goes to the controllers, the rest is
strictly under 20 %. -/
theorem inHouse_share_complement (ctrl total : Nat) (h : ctrl ≤ total) (h80 : 100 * ctrl > 80 * total) :
    100 * (total - ctrl) < 20 * total := by omega

/-! ## Arts. 19–21 — choice of procedure by value -/

/-- Contract types of arts. 19, 20, 21. -/
inductive RTipo | obras | bens | social
  deriving DecidableEq, Repr

/-- Procedures regulated by arts. 19–21. -/
inductive RProc | ad | concNac | concJOUE
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 19 a) (vigor 1900-01-01) "inferior a (euro) 150.000,00";
art. 20 a) "inferior a (euro) 75.000,00"; art. 21 a) "inferior (euro) 75.000,00". Ajuste direto ceilings. -/
def adThr : RTipo → Nat
  | .obras => 15000000
  | .bens => 7500000
  | .social => 7500000

/-- Admissibility by value; `dir k` is the Directive 2014/24/UE art. 4 a) / c) / d) threshold.
Source: DLR 27/2015/A [corpo] art. 19 a)-b), art. 20 a)-b), art. 21 a)-b) (vigor 1900-01-01). -/
def admissible (dir : RTipo → Nat) (k : RTipo) (v : Nat) : RProc → Bool
  | .ad => decide (v < adThr k)
  | .concNac => decide (v < dir k)
  | .concJOUE => true

/-- Regional AD ceilings coincide with the national ones currently in force (CCP arts. 19 d), 20 n.º 1 d)). -/
theorem adThr_eq_national :
    adThr .obras = Law.Publico.Contratos.adThr .obras ∧ adThr .bens = Law.Publico.Contratos.adThr (.bens .outra) := ⟨rfl, rfl⟩

/-! ## Art. 24 — division in lots -/

/-- Source: DLR 27/2015/A [corpo] art. 24 n.ºs 1-2 (vigor 1900-01-01). Divisible single object must be split
into lots (one contract each) unless the competent organ gives a reasoned decision stating motives and
advantages for the public interest. -/
def mustDivide (divisibleSameType reasonedNoDivision : Bool) : Bool :=
  divisibleSameType && !reasonedNoDivision

/-- Source: DLR 27/2015/A [corpo] art. 24 n.º 8 (vigor 1900-01-01). Small-lot caps: 1 000 000 € works,
80 000 € goods/services. -/
def smallLot : RTipo → Nat
  | .obras => 100000000
  | _ => 8000000

/-- Ceiling of art. 19–21 for an AD or national concurso (JOUE: no ceiling, `none`). -/
def ceiling (dir : RTipo → Nat) (k : RTipo) : RProc → Option Nat
  | .ad => some (adThr k)
  | .concNac => some (dir k)
  | .concJOUE => none

/-- May the contract for one lot be concluded after choosing `p`?
Source: DLR 27/2015/A [corpo] art. 24 n.ºs 6-9 (vigor 1900-01-01). For AD / concurso without JOUE: the lot
fits its own ceiling ("nos termos do disposto nos artigos anteriores") and either the aggregate sum `agg`
(n.º 6 a) or b), or n.º 7 forecast) is below the ceiling, or (n.ºs 8-9) the lot's base price is below the
small-lot cap and the cumulated base prices of such lots `smallCum` do not exceed 20 % of all lots `total`. -/
def lotOK (dir : RTipo → Nat) (k : RTipo) (p : RProc) (lotBase agg smallCum total : Nat) : Bool :=
  match ceiling dir k p with
  | none => true
  | some c =>
    decide (lotBase < c) &&
    (decide (agg < c) ||
     (decide (lotBase < smallLot k) && decide (100 * smallCum ≤ 20 * total)))

/-- On the per-lot reading, the n.º 8 cap never binds for ajuste direto: every lot below the AD ceiling
is below the small-lot cap (150 000 < 1 000 000; 75 000 < 80 000). -/
theorem smallLot_redundant_for_AD (k : RTipo) (b : Nat) (h : b < adThr k) : b < smallLot k := by
  cases k <;> simp [adThr, smallLot] at * <;> omega

/-- The small-lot caps and the 20 % share equal the national CCP 17-B n.º 4 exemption. -/
theorem smallLot_eq_national :
    smallLot .obras = Law.Publico.Contratos.aggCap .obras ∧ smallLot .bens = Law.Publico.Contratos.aggCap (.bens .outra) := ⟨rfl, rfl⟩

/-! ## Art. 29 — abnormally low price -/

/-- Source: DLR 27/2015/A [corpo] art. 29 n.º 2 (vigor 1900-01-01). Default rule (when the caderno fixes a
base or abnormal price and the programme sets no other criterion): abnormally low iff 40 % or more below. -/
def abnormallyLow (ref price : Nat) : Bool := decide (100 * price ≤ 60 * ref)

/-- Source: DLR 27/2015/A [corpo] art. 29 n.ºs 3, 5, 6, 7 (vigor 1900-01-01). An abnormally low proposal is
excluded only after a written request for clarification, and then if the clarification was not presented
or not satisfactory, if the low price results from breach of the art. 4 n.º 3 obligations (n.º 5), or if it
results from State aid whose compatibility the bidder did not prove (n.º 6). -/
def excluded (low asked presented satisfactory breach aid aidProved : Bool) : Bool :=
  low && asked && (!presented || !satisfactory || breach || (aid && !aidProved))

theorem no_exclusion_without_request (low pr s b a ap : Bool) :
    excluded low false pr s b a ap = false := by simp [excluded]

theorem abnormallyLow_mono (ref p q : Nat) (hpq : p ≤ q) (h : abnormallyLow ref q = true) :
    abnormallyLow ref p = true := by
  simp [abnormallyLow] at *; omega

/-! ## Art. 31 — project copyright, resolution grounds -/

/-- Source: DLR 27/2015/A [corpo] art. 31 n.º 4 (vigor 1900-01-01). With no agreement or no repudiation of
authorship, the public contractor may resolve when a) the solutions are inadequate for a supervening law,
b) the changes raise the works price by at least 25 %, or c) weighty public-interest reasons. -/
def mayResolve (noAgreementOrNoRepudiation : Bool) (inadequateLaw : Bool) (price increase : Nat)
    (publicInterest : Bool) : Bool :=
  noAgreementOrNoRepudiation && (inadequateLaw || decide (100 * increase ≥ 25 * price) || publicInterest)

/-! ## Art. 33 — impediments -/

/-- One calendar year after `d`. -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Source: DLR 27/2015/A [corpo] art. 33 n.ºs 1-2 (vigor 1900-01-01). Impeded if a), b), c) or e) holds, or
d) (persistent deficiencies) holds and less than one year has elapsed since the resolution / final judgment /
sanction decision (`dStart`). -/
def impeded (a b c e : Bool) (d : Bool) (dStart today : Date) : Bool :=
  a || b || c || e || (d && decide (today.key < (plusYears dStart 1).key))

theorem impediment_d_expires (dStart today : Date) (h : (plusYears dStart 1).key ≤ today.key) :
    impeded false false false false true dStart today = false := by
  simp [impeded]; omega

/-! ## Art. 34 — reserved contracts -/

/-- Source: DLR 27/2015/A [corpo] art. 34 n.ºs 1-2 (vigor 1900-01-01). Reservation allowed when at least 30 %
of the entity's workers are disabled or disadvantaged and the decision to contract states the reasons. -/
def reservable (protected_ total : Nat) (reasoned : Bool) : Bool :=
  reasoned && decide (100 * protected_ ≥ 30 * total)

/-! ## Art. 37 — suspension for errors and omissions -/

def sumL : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumL xs

/-- Source: DLR 27/2015/A [corpo] art. 37 (vigor 1900-01-01). The suspension may be kept for one or more
periods, the total not exceeding 60 continuous days. -/
def suspensionOK (periods : List Nat) : Bool := decide (sumL periods ≤ 60)

/-! ## Art. 39 — minimum deadlines (JOUE + DR) -/

inductive P39 | publico | limitado | outro
  deriving DecidableEq, Repr

inductive Start | anuncio | convite
  deriving DecidableEq, Repr

/-- Minimum days for proposals/candidacies; `none` = CCP deadlines apply (n.º 5).
Source: DLR 27/2015/A [corpo] art. 39 n.ºs 1-5 (vigor 1900-01-01). 30 days (n.º 1), 35 for a concurso
público accepting non-electronic proposals (n.º 2); urgency: 15 from the anúncio / 10 from the convite
(n.º 3); unused pre-information notice meeting n.º 4 a)-b): 15 (público) / 10 (limitado). -/
def min39 (joue : Bool) (p : P39) (s : Start) (nonElec urgent preinfo : Bool) : Option Nat :=
  if !joue || p = .outro then none else
  let base := if p = .publico && nonElec then 35 else 30
  let u := if urgent then (if s = .anuncio then 15 else 10) else base
  let q := if preinfo then (if p = .publico then 15 else 10) else base
  some (min base (min u q))

/-- Source: DLR 27/2015/A [corpo] art. 39 n.º 4 b) (vigor 1900-01-01). The pre-information notice was sent
at least 35 days and at most 12 months before the contract notice. -/
def preinfoTimely (sent notice : Date) : Bool :=
  decide ((sent.addDays 35).key ≤ notice.key) && decide (notice.key ≤ (⟨sent.y + 1, sent.m, sent.d⟩ : Date).key)

theorem urgency_undercuts_nonElectronic :
    min39 true .publico .anuncio true true false = some 15 ∧
    min39 true .publico .anuncio true false false = some 35 := by decide

theorem min39_bounds (j : Bool) (p : P39) (s : Start) (n u pr : Bool) (d : Nat)
    (h : min39 j p s n u pr = some d) : 10 ≤ d ∧ d ≤ 35 := by
  cases j <;> cases p <;> cases s <;> cases n <;> cases u <;> cases pr <;>
    simp [min39] at h <;> omega

/-! ## Art. 41 — written form and stand-still -/

/-- Source: DLR 27/2015/A [corpo] art. 41 n.ºs 1-3 (vigor 1900-01-01). Written contract required unless:
simplified AD (n.º 1 a)); goods/services delivered within 30 days of caução/notification with the relation
extinguished (n.º 1 b)); in both cases unless the programme/invitation requires writing (n.º 2); or a reasoned
dispensation for security, urgent concurso, or unforeseeable imperative urgency (n.º 3). -/
def writingRequired (simplified : Bool) (goodsServ : Bool) (daysToDeliver : Nat) (extinguishes : Bool)
    (requiredByProgramme : Bool) (dispensed : Bool) : Bool :=
  let n1 := simplified || (goodsServ && decide (daysToDeliver ≤ 30) && extinguishes)
  !((n1 && !requiredByProgramme) || dispensed)

/-- Source: DLR 27/2015/A [corpo] art. 41 n.ºs 4-5 (vigor 1900-01-01). Without written contract, execution
may start only after the 10-day period from notification of the award (unless no JOUE+DR notice, a single
proposal, or a call-off under a complete / single-supplier framework) and never before all habilitação
documents, caução and art. 77 n.º 2 c) CCP commitments are in (`docsDone`). `elapsed` = days since notice. -/
def mayStart (elapsed : Nat) (noJoue singleProposal frameworkCallOff : Bool) (docsDone : Bool) : Bool :=
  docsDone && (noJoue || singleProposal || frameworkCallOff || decide (10 < elapsed))

/-! ## Art. 43 — caução -/

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). Caução is not exigible below 200 000 €. -/
def caucaoExigible (price : Nat) : Bool := decide (20000000 ≤ price)

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 3 (vigor 1900-01-01). Works: the reinforcement demanded at each
partial payment may not exceed 2 % (of that payment). -/
def reinforcementOK (payment reinforcement : Nat) : Bool := decide (100 * reinforcement ≤ 2 * payment)

/-- Every contract formable by regional ajuste direto (price ≤ estimated value) is caução-free. -/
theorem ad_caucao_free (k : RTipo) (v price : Nat) (dir : RTipo → Nat)
    (h : admissible dir k v .ad = true) (hp : price ≤ v) : caucaoExigible price = false := by
  cases k <;> simp [admissible, adThr, caucaoExigible] at * <;> omega

/-- Regional non-exigibility (< 200 000 €) lies strictly inside the national dispensability band (< 1 000 000 €). -/
theorem caucao_band_inside_national (price : Nat) (h : caucaoExigible price = false) :
    Law.Publico.Contratos.caucaoDispensable price = true := by
  simp [caucaoExigible, Law.Publico.Contratos.caucaoDispensable] at *; omega

/-! ## Arts. 45–46 — simplified ajuste direto -/

/-- Source: DLR 27/2015/A [corpo] art. 45 n.º 1 (vigor 1900-01-01). Simplified AD (award on an invoice):
works ≤ 25 000 €, goods/services ≤ 15 000 € ("não seja superior a"). Not available for art. 21 contracts. -/
def simplifiedCap : RTipo → Nat
  | .obras => 2500000
  | .bens => 1500000
  | .social => 0

def simplified (k : RTipo) (price : Nat) : Bool :=
  k != .social && decide (price ≤ simplifiedCap k)

theorem simplified_sub_AD (k : RTipo) (price : Nat) (dir : RTipo → Nat) (h : simplified k price = true) :
    admissible dir k price .ad = true := by
  cases k <;> simp [simplified, simplifiedCap, admissible, adThr] at * <;> omega

/-- Regional caps are 2,5× (works) and 3× (goods) the national CCP art. 128 n.º 1 caps. -/
theorem simplified_vs_national :
    2 * simplifiedCap .obras = 5 * Law.Publico.Contratos.simplifiedCap .obras ∧
    simplifiedCap .bens = 3 * Law.Publico.Contratos.simplifiedCap (.bens .outra) := by decide

/-- Source: DLR 27/2015/A [corpo] art. 46 (vigor 1900-01-01). After a simplified AD the price is not
revisable and the term, extensions included, ends no later than three years after the award decision. -/
def art46OK (priceRevised : Bool) (award endDate : Date) : Bool :=
  !priceRevised && decide (endDate.key ≤ (plusYears award 3).key)

/-! ## Arts. 53–57, 67 — innovation partnership and negotiated deadlines -/

/-- Source: DLR 27/2015/A [corpo] art. 53 (vigor 1900-01-01). Candidacy deadline ≥ 30 days from sending the
notice. -/
def candidacyDeadlineOK (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DLR 27/2015/A [corpo] art. 54 n.ºs 1, 3 (vigor 1900-01-01). Habilitação documents submitted at most
5 days after the qualification notice and invitation. -/
def docsTimely (daysAfterNotice : Nat) : Bool := decide (daysAfterNotice ≤ 5)

/-- Source: DLR 27/2015/A [corpo] art. 55 n.ºs 1-2 (vigor 1900-01-01). Signature within 10 days of the
notice, only with candidates who presented all documents; qualification lapses if the candidate fails to
appear for a reason imputable to it, or a grouping has not associated. -/
def mayOutorgar (dayOfSignature : Nat) (allDocs absentImputable groupNotAssociated : Bool) : Bool :=
  allDocs && !absentImputable && !groupNotAssociated && decide (dayOfSignature ≤ 10)

/-- The 5-day document period fits inside the 10-day signature period. -/
theorem docs_before_signature (d : Nat) (h : docsTimely d = true) : d ≤ 10 := by
  simp [docsTimely] at h; omega

/-- Source: DLR 27/2015/A [corpo] art. 57 n.º 1 (vigor 1900-01-01). Prior-hearing period of at least 5 days. -/
def hearingOK (days : Nat) : Bool := decide (5 ≤ days)

/-- Source: DLR 27/2015/A [corpo] art. 67 (vigor 1900-01-01). Proposal deadline ≥ 40 days from sending the
invitation. -/
def art67OK (days : Nat) : Bool := decide (40 ≤ days)

/-! ## Art. 74 — direct payments to subcontractors -/

/-- Source: DLR 27/2015/A [corpo] art. 74 n.ºs 3-7, 11 (vigor 1900-01-01). The public contractor *may* pay the
subcontractor directly when the mode is set in the procedure documents (n.º 3), the n.º 4 a)-d) conditions
hold, the subcontractor applied with reasons and the contractor was heard (n.º 5), and none of the n.º 7
grounds applies (contractor in mora, prior assignment, attachment, sums not owed). It is never obliged to
(n.º 11), so this is permission, not duty. -/
def mayPayDirect (inDocs due inContract subDue agreement : Bool) (requested heard : Bool)
    (mora assigned attached notOwed : Bool) : Bool :=
  inDocs && due && inContract && subDue && agreement && requested && heard &&
  !(mora || assigned || attached || notOwed)

/-- Source: DLR 27/2015/A [corpo] art. 74 n.º 6 (vigor 1900-01-01). The contractor has 15 days from receipt
of the notification to pay or oppose. -/
def contractorReplyTimely (days : Nat) : Bool := decide (days ≤ 15)

/-! ## Art. 75 — modifications during the contract -/

inductive MTipo | fornServ | obras
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 75 n.º 2 e) i)-ii) (vigor 1900-01-01). Percentage caps: supply /
services 10 % (JOUE+DR) or 20 %; works 15 % (JOUE+DR) or 50 %. -/
def pct75 : MTipo → Bool → Nat
  | .fornServ, true => 10
  | .fornServ, false => 20
  | .obras, true => 15
  | .obras, false => 50

/-- Literal "inferior a ambos" reading: the smaller of i) and ii). -/
def pct75Literal (joue : Bool) : Nat := min (pct75 .fornServ joue) (pct75 .obras joue)

/-- Source: DLR 27/2015/A [corpo] art. 75 n.ºs 2 e), 3, 4 (vigor 1900-01-01). Ground e): the global nature
is unchanged and the cumulated value of successive modifications is below the cap of the (updated, if
indexed: `P`) initial value. -/
def modE (k : MTipo) (joue natureKept : Bool) (P : Nat) (mods : List Nat) : Bool :=
  natureKept && decide (100 * sumL mods < pct75 k joue * P)

/-- Source: DLR 27/2015/A [corpo] art. 75 n.º 2 a)-e) (vigor 1900-01-01). Alternative grounds: a)+b) review
clauses, c) art. 78/79 circumstances, d) non-substantial (none of d) i)-iv)), e). -/
def modAllowed (clause scopeStated art7879 : Bool) (d1 d2 d3 d4 : Bool) (e : Bool) : Bool :=
  (clause && scopeStated) || art7879 || !(d1 || d2 || d3 || d4) || e

/-- Source: DLR 27/2015/A [corpo] art. 75 n.º 5 (vigor 1900-01-01). Publication of the modification mirrors
that of the initial notice: (JOUE+DR, JORAA). -/
def publicity (initialJoue initialJoraa : Bool) : Bool × Bool := (initialJoue, initialJoraa)

theorem art75_readings_differ :
    pct75 .obras true = 15 ∧ pct75Literal true = 10 ∧ pct75 .obras false = 50 ∧ pct75Literal false = 20 := by
  decide

/-! ## Art. 78 — trabalhos a mais -/

/-- Source: DLR 27/2015/A [corpo] art. 78 n.ºs 1, 3 (vigor 1900-01-01). Extra works: not foreseen in the
contract, necessary after an unforeseen circumstance, not separable without serious inconvenience, and not
meant to correct errors or omissions. -/
def isTrabalhoMais (notForeseen unforeseen inseparable errorsOmissions : Bool) : Bool :=
  notForeseen && unforeseen && inseparable && !errorsOmissions

/-- Source: DLR 27/2015/A [corpo] art. 78 n.ºs 2, 4, 5 (vigor 1900-01-01). Extra works may be ordered only if
their price plus previous extra works does not exceed 20 % of the initial price, and never in an innovation
partnership; otherwise a new procedure is required. -/
def mayOrder (partnership : Bool) (P prev new : Nat) : Bool :=
  !partnership && decide (100 * (prev + new) ≤ 20 * P)

/-- Finding (depends on the reading): for works not advertised in the JOUE, any extra work strictly
between 20 % and 50 % of the initial price is barred by art. 78 n.º 2 but passes art. 75 n.º 2 e)
ii). It is a defect if alínea e) also serves for trabalhos a mais, not if art. 78 prevails as the
special rule. -/
theorem art75e_exceeds_art78 (P m : Nat) (h1 : 20 * P < 100 * m) (h2 : 100 * m < 50 * P) :
    mayOrder false P 0 m = false ∧ modE .obras false true P [m] = true := by
  simp [mayOrder, modE, pct75, sumL]; omega

/-- Witness: 40 000 € of extra work on a 100 000 € contract. -/
theorem art75e_exceeds_art78_witness :
    mayOrder false 10000000 0 4000000 = false ∧ modE .obras false true 10000000 [4000000] = true := by
  decide

/-- For JOUE-advertised works the 15 % cap of art. 75 n.º 2 e) ii) stays within art. 78's 20 %. -/
theorem art75e_joue_within_art78 (P : Nat) (mods : List Nat) (h : modE .obras true true P mods = true) :
    mayOrder false P 0 (sumL mods) = true := by
  simp [modE, mayOrder, pct75] at *; omega

end Law.Acts.DLR_27_2015_A.P013
