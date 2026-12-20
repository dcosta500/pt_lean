import Law.Common

/-!
# Lei 55/2012 (Lei do Cinema), batch 007: arts. 2, 7, 10, 10-A, 10-B, 12, 12-A, 13, 14-A, 14-B, 16, 17, 17-A, 27

## Articles formalized
art. 2 (definitions with thresholds: independent producer, national work, European and assimilated works, low
turnover, low audience), 7 (non-commercial exhibition right: who holds it when), 10 (exhibition tax 4 %, 2 € per
subscription with NS = SNST/4, 1 % VOD tax, foreign-jurisdiction services), 10-A (audit costs capped at 100 000 €,
30-day payment), 10-B (officious assessment, 30-day payment), 12 (infractions mapped to RGIT articles, 60/40 split of
coimas), 12-A (75 % transfer from ANACOM, CPI update from 2021), 13 (earmarking of revenue, 80/20 split and its
increase), 14-A (who is obliged to invest, exemptions, 50 % reduction, public-service 10 %), 14-B (TV investment: 30 %
minimum, 1,5 coefficient, two-year cycles with carry-over, January delivery), 16 (VOD investment, same structure),
17 (exhibitors: 7,5 % retention, 5 % + 2,5 %, 25 % floor, 1,5 coefficient, delivery), 17-A (large-production incentive:
bands, caps, eligibility, payment date, annual envelope), 27 n.º 4 (public-service percentage after a channel sale).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent; products are kept exact in 10⁻⁵ cent (`scaled`) since no rounding is given.
* Facts left to judgment or to other bodies (certificate of cultural qualification, "salvo exceções impostas pelo
  argumento", "motivos objetivos devidamente fundamentados", the annex investment amount, RGIT coima frames, CPI) are
  inputs.
* Art. 2 r) ii) "Limite de 90 % de proveitos totais, ou no último exercício social ou acumulados nos últimos três
  exercícios": read as satisfied if either measure is ≤ 90 %.
* Art. 7 n.º 4 / n.º 5: "nos dois anos após a primeira exibição" is read as the two-year window following first
  exhibition; n.º 5 transfers the right to the Cinemateca at five years after first commercial exhibition. Under this
  literal reading nobody holds the right between years 2 and 5 (`art7_gap`), and n.º 5 transfers a right that has
  lapsed. Recorded as a note: n.º 3 could be read as a standing right of the body, which closes the gap.
* Art. 10 n.º 3: NS = SNST/4 may be fractional, but 2 € × SNST/4 = 50 cents × SNST exactly (`subscriptionTax_exact`).
* Art. 10-A n.º 7 / 10-B n.º 3: 30 days counted as calendar days from the notification (`Date.addDays`); LGT/CPPT
  counting rules are not modelled.
* Art. 13 n.º 6: "aumentada em cada ano civil em 5 %" read as 5 percentage points per qualifying year, capped at 30 %.
  N.º 5 a) keeps 80 % literally, so the literal shares sum to more than 100 % once the increase applies
  (`art13_literal_overallocates`); the evident intent is that a) shrinks. Drafting slip, note only.
* Art. 13 n.º 3 earmarks "a taxa prevista no n.º 4 do artigo 10.º", which is revoked: dead, harmless.
* Art. 14-B n.º 6 is subsumed by n.º 5 (a first work with ≥ 50 % of cost already meets n.º 5): `n6_implies_n5`.
  Coefficients are not stacked.
* Art. 16 n.º 6 says unspent amounts are delivered "nos termos do n.º 1" (revoked) and "por cada operador de
  televisão" in the VOD article; modelled as a duty of the VOD operator (evident intent). See also
  the note on art. 12 n.º 4 a).
* Art. 17 n.º 6: unspent 2,5 % amounts not used "no ano civil da retenção ou ano seguinte" are delivered in January of
  the year after that, i.e. retention year + 2.
* Art. 17-A n.º 3 / 4: expenses under n.º 4 (low-density / autonomous regions / disabled staff) always get 30 %; they
  are allocated to the excess band first (most favourable reading, the text gives no order). Series cap: 3 M€ × number
  of episodes (n.º 5 b)), films 6 M€.

## Findings
* `lowAudience_vs_exemption`: depends on the reading. Art. 2 u) defines «Baixa audiência» as
  audiences «inferiores a 0,5 %», and art. 14-A n.º 4 exempts the operators «com um baixo volume de
  negócios ou com baixas audiências no mercado nacional, nos seguintes termos: […] b) Cuja parte no
  respetivo segmento de mercado seja inferior a 1 %».
  - the share of b) measures the audience of art. 2 u): the two limits do not agree, and an operator
    between 0,5 % and 1 % has no low audience but is exempt for having one;
  - art. 14-A n.º 4 sets its own terms («nos seguintes termos»), and the share of the market segment
    is not the audience: each limit applies to its own measure. No defect.
* `art27_readings_differ`: art. 27 n.º 4 sets "a percentagem prevista no n.º 3 do artigo 14.º" at 5 % after a channel
  sale, but art. 14 is revoked; the public-service obligation now sits in 14-A n.º 10 (10 %). Either the reduction is
  lost (10 %) or it carries over (5 %).

## Notes (not findings)
* `art12_delivery_refs_wrong`: the consolidated text is out of date. In the DB, art. 12 n.º 4 a)
  punishes the non-delivery of the amounts «previstos no n.º 7 do artigo 14.º-B, no n.º 4 do artigo
  15.º, no n.º 3 do artigo 16.º e no n.º 6 do artigo 17.º», and only the last of these numbers sets
  a delivery duty. Lei 74/2020 art. 5.º, which gave art. 12 this wording, reads, as rectified by the
  Declaração de Retificação n.º 2-A/2021, «no n.º 8 do artigo 14.º-B, no n.º 6 do artigo 15.º, no
  n.º 6 do artigo 16.º e no n.º 6 do artigo 17.º», which are the four numbers with the duty.

## Left out
Art. 2 a)–h), n)–s) (pure definitions without thresholds), art. 7 n.os 1–2 (principles for regulation), 10-A n.os 2–4,
8, 9 and 10-B n.os 2, 4 (procedure), 12 n.os 2–3 (subsidiary law, competence), 12-A n.º 3 (portaria), 14-A n.os 3, 11,
the annex table (outside the batch, input), 14-B n.º 7, 16 n.º 5, 17-A n.os 1, 10, 12, 13, 27 n.os 1–2 (transitional
survival of DL 227/2006 and Lei 42/2004 provisions, no decidable rule).
-/

namespace Law.Acts.Lei_55_2012.P007
open Law

/-! ## Art. 2 — definitions with thresholds -/

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 r) (vigor 2021-02-17). Independent producer: principal activity is
production; no single TV/VOD operator holds > 12,5 % and several hold ≤ 25 % of capital; ≤ 90 % of revenue with a
single operator, in the last exercise or cumulated over three. Shares in milli-percent. -/
def independentProducer (principalProduction : Bool) (singleOpStake severalOpsStake : Rate)
    (shareLastYear shareThreeYears : Rate) : Bool :=
  principalProduction && decide (singleOpStake ≤ 12500) && decide (severalOpsStake ≤ 25000) &&
    (decide (shareLastYear ≤ 90000) || decide (shareThreeYears ≤ 90000))

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 j) (vigor 2021-02-17). Independent production work: produced by an
independent producer who holds the rights and has creative autonomy. -/
def independentWork (byIndependentProducer holdsRights creativeAutonomy : Bool) : Bool :=
  byIndependentProducer && holdsRights && creativeAutonomy

/-- Inputs for the national-work test of art. 2 n.º 1 m). -/
structure NationalWorkFacts where
  authorsEU : Nat
  authorsTotal : Nat
  portugueseProduction : Bool
  crewEU : Nat
  crewTotal : Nat
  actorsEU : Nat
  actorsTotal : Nat
  scriptPreventsActors : Bool
  majorityIntlCoproduction : Bool
  portugueseOriginal : Bool
  scriptExceptsLanguage : Bool
  animation : Bool
  animationAllNational : Bool
  animationException : Bool

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 m) (vigor 2021-02-17). National work: ≥ 50 % EU/EEA authors, Portuguese
production or coproduction, ≥ 75 % EU/EEA crew, ≥ 75 % EU/EEA actors (unless script or majority international
coproduction), Portuguese original version (unless script), animation produced in Portugal (unless exceptions). -/
def nationalWork (f : NationalWorkFacts) : Bool :=
  decide (2 * f.authorsEU ≥ f.authorsTotal) && f.portugueseProduction &&
  decide (4 * f.crewEU ≥ 3 * f.crewTotal) &&
  (decide (4 * f.actorsEU ≥ 3 * f.actorsTotal) || f.scriptPreventsActors || f.majorityIntlCoproduction) &&
  (f.portugueseOriginal || f.scriptExceptsLanguage) &&
  (!f.animation || f.animationAllNational || f.animationException)

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 3 (vigor 2021-02-17). Made essentially with residents of the States
concerned and meeting one of: producer established there, production controlled from there, or majority coproduction
contribution not controlled from outside. -/
def residentsCondition (essentiallyResidents producerThere controlledThere majorityNotControlledOutside : Bool) :
    Bool :=
  essentiallyResidents && (producerThere || controlledThere || majorityNotControlledOutside)

/-- Origin of a work for art. 2 n.º 1 k). -/
inductive Origin | memberState | europeanThirdStateParty | euAgreementCoproduction | other
  deriving DecidableEq, Repr

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 k), n.º 2, n.º 3 (vigor 2021-02-17). European work: i) member-state
works and ii) Convention-party works meeting n.º 3; iii) EU-agreement coproductions meeting the agreement; ii) and
iii) only if member-state works are not discriminated against in that third country (n.º 2). -/
def europeanWork (o : Origin) (meetsN3 meetsAgreement noDiscrimination : Bool) : Bool :=
  match o with
  | .memberState => meetsN3
  | .europeanThirdStateParty => meetsN3 && noDiscrimination
  | .euAgreementCoproduction => meetsAgreement && noDiscrimination
  | .other => false

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 l) (vigor 2021-02-17). Assimilated to European: bilateral coproduction
where EU coproducers bear the majority of cost and control is not outside the EU. -/
def assimilatedEuropean (isEuropean bilateralCoproduction : Bool) (euCost totalCost : Cents)
    (controlledOutside : Bool) : Bool :=
  !isEuropean && bilateralCoproduction && decide (2 * euCost > totalCost) && !controlledOutside

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 t) (vigor 2021-02-17). Low turnover: relevant revenue < 200 000 €/year. -/
def lowTurnover (relevantRevenue : Cents) : Bool := decide (relevantRevenue < 20000000)

/-- Source: Lei 55/2012 [decreto] art. 2 n.º 1 u) (vigor 2021-02-17). Low audience: audience share < 0,5 %. -/
def lowAudience (share : Rate) : Bool := decide (share < 500)

/-! ## Art. 7 — non-commercial exhibition right -/

inductive Holder | supportBody | cinemateca | none
  deriving DecidableEq, Repr

/-- Source: Lei 55/2012 [decreto] art. 7 n.º 4, n.º 5 (vigor 1900-01-01). Holder of the non-commercial exhibition right
by full years since first exhibition and since first commercial exhibition (literal reading: two-year window, transfer
at five years). -/
def nonCommercialHolder (yearsSinceFirst yearsSinceFirstCommercial : Nat) : Holder :=
  if yearsSinceFirstCommercial ≥ 5 then .cinemateca
  else if yearsSinceFirst < 2 then .supportBody
  else .none

/-- Source: Lei 55/2012 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The support body may use the right if it holds it,
consulted the rightholders, and either no grounded objection was made or it decided to override it. -/
def mayUseNonCommercial (y yc : Nat) (consulted groundedObjection bodyOverrides : Bool) : Bool :=
  decide (nonCommercialHolder y yc = .supportBody) && consulted && (!groundedObjection || bodyOverrides)

/-- Under the literal reading, a work 3 years after first (commercial) exhibition has no holder. -/
theorem art7_gap : nonCommercialHolder 3 3 = .none := by decide

/-! ## Art. 10 — taxes -/

/-- Source: Lei 55/2012 [decreto] art. 10 n.º 1, n.º 6 (vigor 1900-01-01). Exhibition tax, borne by the advertiser:
4 % of the price paid (for foreign-jurisdiction services, the price realised in the national market). Exact. -/
def exhibitionTax (price : Cents) : Int := scaled price 4000

/-- Source: Lei 55/2012 [decreto] art. 10 n.º 2, n.º 3 (vigor 1900-01-01). Annual subscription tax: 2 € × NS, with
NS = SNST/4, SNST the sum of the four quarterly subscription counts of the previous year. -/
def subscriptionTax (q1 q2 q3 q4 : Nat) : Cents := 200 * ((q1 + q2 + q3 + q4 : Nat) : Int) / 4

/-- The NS = SNST/4 averaging never needs rounding: the tax is exactly 50 cents per quarterly subscription. -/
theorem subscriptionTax_exact (q1 q2 q3 q4 : Nat) :
    subscriptionTax q1 q2 q3 q4 = 50 * ((q1 + q2 + q3 + q4 : Nat) : Int) := by
  unfold subscriptionTax; simp only [Cents] at *; omega

/-- Source: Lei 55/2012 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Subscription VOD operators: 1 % of relevant
revenue. Exact. -/
def vodTax (relevantRevenue : Cents) : Int := scaled relevantRevenue 1000

/-! ## Art. 10-A / 10-B — audits and officious assessment -/

/-- Source: Lei 55/2012 [decreto] art. 10-A n.º 5 (vigor 1900-01-01). Audit expenses charged to the operator: only
for errors or omissions imputable to it, up to 100 000 €. -/
def auditCostCharged (cost : Cents) (imputableError : Bool) : Cents :=
  if imputableError then min cost 10000000 else 0

theorem auditCost_le_cap (c : Cents) (b : Bool) : auditCostCharged c b ≤ 10000000 := by
  unfold auditCostCharged; simp only [Cents] at *; split <;> omega

/-- Source: Lei 55/2012 [decreto] art. 10-A n.º 6 (vigor 1900-01-01). Officious assessment after audit: when the
audit finds imputable errors or omissions causing loss to the ICA. -/
def officiousAfterAudit (imputableError lossToICA : Bool) : Bool := imputableError && lossToICA

/-- Source: Lei 55/2012 [decreto] art. 10-A n.º 7 (vigor 1900-01-01). Last day to pay an officious assessment:
30 days after notification by registered letter; otherwise coercive collection. -/
def payDeadlineAudit (notified : Date) : Date := notified.addDays 30

/-- Source: Lei 55/2012 [decreto] art. 10-B n.º 1 (vigor 1900-01-01). Officious assessment of the subscription tax
(with compensatory interest) when self-assessment was not made. -/
def officiousNoSelfAssessment (selfAssessed : Bool) : Bool := !selfAssessed

/-- Source: Lei 55/2012 [decreto] art. 10-B n.º 3 (vigor 1900-01-01). Last day to pay: 30 days after notification. -/
def payDeadlineOfficious (notified : Date) : Date := notified.addDays 30

/-- Source: Lei 55/2012 [decreto] art. 10-B n.º 3 (vigor 1900-01-01). Coercive collection if unpaid by the deadline. -/
def coerciveCollection (notified paid : Date) : Bool := decide (payDeadlineOfficious notified < paid)

/-! ## Art. 12 — infractions -/

inductive Infraction | nonDelivery | underAssessment | lateDeclaration | inaccurateDeclaration | falsification
  deriving DecidableEq, Repr

/-- Source: Lei 55/2012 [decreto] art. 12 n.º 4 a), c), d), e) (vigor 1900-01-01). RGIT provision whose frame applies
(article number; frames themselves are in the RGIT). Under-assessment is punished "como falta de entrega". -/
def rgitArticle : Infraction → Nat
  | .nonDelivery | .underAssessment => 114
  | .lateDeclaration => 117
  | .inaccurateDeclaration => 119
  | .falsification => 118

/-- Source: Lei 55/2012 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Negligence is punishable for every infraction. -/
def punishable (_i : Infraction) (_negligent : Bool) : Bool := true

/-- Source: Lei 55/2012 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Destination of a coima: 60 % State, 40 % ICA
(exact, 10⁻⁵ cent). -/
def coimaToState (c : Cents) : Int := scaled c 60000
def coimaToICA (c : Cents) : Int := scaled c 40000

theorem coima_split_total (c : Cents) : coimaToState c + coimaToICA c = scaled c 100000 := by
  unfold coimaToState coimaToICA scaled; omega

/-- Paragraphs cited in art. 12 n.º 4 a) for end-of-January delivery, with whether that paragraph (as read in the DB)
actually imposes a delivery to the ICA. -/
structure CitedPara where
  article : String
  para : Nat
  setsDeliveryDuty : Bool
  deliveryParaActual : Nat

/-- Source: Lei 55/2012 [decreto] art. 12 n.º 4 a) (vigor 1900-01-01). The four citations; the delivery duty is read
from 14-B n.º 8, 15 n.º 6 (read in the DB: art. 15 n.º 4 excludes video rental), 16 n.º 6, 17 n.º 6. -/
def art12Citations : List CitedPara :=
  [⟨"14-B", 7, false, 8⟩, ⟨"15", 4, false, 6⟩, ⟨"16", 3, false, 6⟩, ⟨"17", 6, true, 6⟩]

/-- Not a finding: the consolidated text is out of date (see the notes of the header). Three of the
four paragraphs it cites impose no delivery duty; the duty sits in the paragraphs that Lei 74/2020
art. 5.º, as rectified, cites. -/
theorem art12_delivery_refs_wrong :
    (art12Citations.filter (fun c => !c.setsDeliveryDuty)).length = 3 ∧
    art12Citations.all (fun c => c.setsDeliveryDuty == (c.para == c.deliveryParaActual)) := by decide

/-! ## Art. 12-A — transfer from ANACOM -/

/-- Source: Lei 55/2012 [decreto] art. 12-A n.º 1, n.º 2 (vigor 1900-01-01). Annual transfer to ICA: 75 % of the
subscription tax due, multiplied from 2021 by the CPI factor relative to 2020 (given as `fNum/fDen`), in 10⁻⁵ cent,
floor at the final division only. -/
def anacomTransfer (totalDue : Cents) (year : Nat) (fNum fDen : Int) : Int :=
  if year ≥ 2021 then scaled totalDue 75000 * fNum / fDen else scaled totalDue 75000

/-! ## Art. 13 — earmarking -/

/-- Source: Lei 55/2012 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Exhibition-tax revenue: 3,2 % (of the price) to
the ICA, 0,8 % to the Cinemateca. -/
def exhibitionToICA (price : Cents) : Int := scaled price 3200
def exhibitionToCinemateca (price : Cents) : Int := scaled price 800

theorem exhibition_split_exact (p : Cents) :
    exhibitionToICA p + exhibitionToCinemateca p = exhibitionTax p := by
  unfold exhibitionToICA exhibitionToCinemateca exhibitionTax scaled; omega

/-- Source: Lei 55/2012 [decreto] art. 13 n.º 5 b), n.º 6 (vigor 1900-01-01). Audiovisual share of available ICA
revenue after `k` qualifying years: 20 % + 5 points per year, capped at 30 %. -/
def audiovisualShare (k : Nat) : Rate := min (20000 + 5000 * (k : Int)) 30000

/-- Source: Lei 55/2012 [decreto] art. 13 n.º 5 a) (vigor 1900-01-01). Cinematographic art share, literally fixed. -/
def cinemaShareLiteral : Rate := 80000

theorem audiovisualShare_le_cap (k : Nat) : audiovisualShare k ≤ 30000 := by
  unfold audiovisualShare; simp only [Rate] at *; omega

/-- Literally, once one increase applies the two shares exceed 100 % (note: a) must shrink). -/
theorem art13_literal_overallocates (k : Nat) (h : k ≥ 1) :
    cinemaShareLiteral + audiovisualShare k > 100000 := by
  unfold cinemaShareLiteral audiovisualShare; simp only [Rate] at *; omega

/-! ## Art. 14-A — who invests and how much -/

inductive Obliged | tvOperator | vodOperator | filmDistributor | videoEditor | exhibitor
  deriving DecidableEq, Repr

/-- Source: Lei 55/2012 [decreto] art. 14-A n.º 1, n.º 2, n.º 4, n.º 8 (vigor 1900-01-01). Whether an entity is subject
to the investment obligation. N.º 4 exempts n.º 1 entities with national revenue < 200 000 € or segment share < 1 %;
n.º 8 limits TV/VOD to those carrying the listed creative genres and excludes exclusively-pornographic services.
Exhibitors (n.º 2) are not covered by the n.º 4 exemption. -/
def investmentObliged (k : Obliged) (nationalRevenue : Cents) (segmentShare : Rate)
    (carriesCreativeGenres exclusivelyPorn : Bool) : Bool :=
  match k with
  | .exhibitor => true
  | _ =>
    let exempt := decide (nationalRevenue < 20000000) || decide (segmentShare < 1000)
    let genreOk := match k with
      | .tvOperator | .vodOperator => carriesCreativeGenres && !exclusivelyPorn
      | _ => true
    !exempt && genreOk

/-- Finding that depends on the reading: if the market share of 14-A n.º 4 b) is the audience of
art. 2 u), an operator with 0,7 % is not of «baixa audiência» and yet is exempt for having «baixas
audiências». No defect if they are two different measures. -/
theorem lowAudience_vs_exemption :
    lowAudience 700 = false ∧ investmentObliged .tvOperator 100000000 700 true false = false := by decide

/-- Every share in [0,5 %, 1 %) shows the mismatch. -/
theorem lowAudience_gap (s : Rate) (h1 : 500 ≤ s) (h2 : s < 1000) (rev : Cents) (k : Obliged)
    (hk : k ≠ .exhibitor) (g p : Bool) :
    lowAudience s = false ∧ investmentObliged k rev s g p = false := by
  refine ⟨by simp [lowAudience]; omega, ?_⟩
  cases k <;> simp_all [investmentObliged] <;> omega

/-- Source: Lei 55/2012 [decreto] art. 14-A n.º 6 (vigor 1900-01-01). Relevant revenue (previous year) by kind:
commercial communications (TV, VOD), subscriptions (conditional-access TV), film distribution, videogram distribution
excluding rental, VOD subscriptions/transactions. -/
def relevantRevenue (k : Obliged) (conditionalAccess : Bool)
    (commComm subscriptions filmDistr videoDistr vodTransactions : Cents) : Cents :=
  match k with
  | .tvOperator => commComm + (if conditionalAccess then subscriptions else 0)
  | .vodOperator => commComm + vodTransactions
  | .filmDistributor => filmDistr
  | .videoEditor => videoDistr
  | .exhibitor => 0

/-- Source: Lei 55/2012 [decreto] art. 14-A n.º 5, n.º 9 (vigor 1900-01-01). Private operator's investment: the annex
amount (input), halved for generalist services or where creative genres are < 50 % of programming hours. -/
def privateInvestment (annexAmount : Cents) (generalist : Bool) (creativeHours totalHours : Nat) : Cents :=
  if generalist || 2 * creativeHours < totalHours then annexAmount / 2 else annexAmount

/-- Source: Lei 55/2012 [decreto] art. 14-A n.º 10 (vigor 1900-01-01). Public-service TV: 10 % of the audiovisual
contribution revenue excluding the part reserved for radio (exact). -/
def publicServiceInvestment (contribution radioPart : Cents) : Int := scaled (contribution - radioPart) 10000

/-! ## Art. 14-B and 16 — investment of TV and VOD operators -/

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 2 (vigor 1900-01-01). At least 30 % of the obligatory investment in
modalities a) and b) of n.º 1. -/
def tvMinimumMet (inAB obligatory : Cents) : Bool := decide (100 * inAB ≥ 30 * obligatory)

/-- Source: Lei 55/2012 [decreto] art. 16 n.º 3 (vigor 1900-01-01). VOD: at least 30 % in modalities a) and b) of
n.º 2. -/
def vodMinimumMet (inAB obligatory : Cents) : Bool := tvMinimumMet inAB obligatory

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 5 (vigor 1900-01-01). 1,5 coefficient: modality b) i)–iii) investment in a
creative independent European Portuguese-language work covering ≥ 50 % of its cost, independence preserved. -/
def coefN5 (modalityB creativeIndepEuroPt keepsIndependence : Bool) (amount workCost : Cents) : Bool :=
  modalityB && creativeIndepEuroPt && keepsIndependence && decide (2 * amount ≥ workCost)

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 6 (vigor 1900-01-01). 1,5 coefficient for first works with ≥ 50 % of
cost. -/
def coefN6 (modalityB creativeIndepEuroPt firstWork keepsIndependence : Bool) (amount workCost : Cents) : Bool :=
  modalityB && creativeIndepEuroPt && firstWork && keepsIndependence && decide (2 * amount ≥ workCost)

/-- N.º 6 adds nothing to n.º 5. -/
theorem n6_implies_n5 (m c f k : Bool) (a w : Cents) (h : coefN6 m c f k a w = true) :
    coefN5 m c k a w = true := by
  cases m <;> cases c <;> cases f <;> cases k <;> simp_all [coefN5, coefN6]

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Counted amount, in half-cents
(×2): zero if the work is not transmitted; ×1,5 when a coefficient applies. -/
def tvCountedTimes2 (amount : Cents) (transmitted coef : Bool) : Int :=
  if !transmitted then 0 else if coef then 3 * amount else 2 * amount

/-- Result of a two-year cycle: amount delivered to the ICA and credit carried to the next cycle. -/
structure CycleResult where
  delivered : Cents
  carried : Cents
  deriving Repr

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 3, n.º 8 (vigor 1900-01-01). Two-exercise cycle: counted investment
plus the previous credit against the amount due; excess carries as credit, shortfall is delivered to the ICA. -/
def cycle (due counted creditIn : Cents) : CycleResult :=
  let avail := counted + creditIn
  { delivered := max (due - avail) 0, carried := max (avail - due) 0 }

/-- Source: Lei 55/2012 [decreto] art. 16 n.º 6 (vigor 1900-01-01). VOD: same two-cycle shortfall delivery. -/
def vodCycle (due counted creditIn : Cents) : CycleResult := cycle due counted creditIn

theorem cycle_not_both (d c k : Cents) : (cycle d c k).delivered = 0 ∨ (cycle d c k).carried = 0 := by
  simp only [cycle, Cents] at *; omega

/-- Source: Lei 55/2012 [decreto] art. 14-B n.º 8 (vigor 1900-01-01). Delivery month: January of the year after the
cycle ends. -/
def cycleDeliveryYear (cycleEndYear : Nat) : Nat := cycleEndYear + 1

/-- Source: Lei 55/2012 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Subscription VOD: own/commissioned works (al. f)) count
only if originally in Portuguese, or national coproductions under treaties. -/
def vodFCountable (subscriptionVod portugueseOriginal treatyCoproduction : Bool) : Bool :=
  !subscriptionVod || portugueseOriginal || treatyCoproduction

/-! ## Art. 17 — exhibitors -/

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Retention: 7,5 % of ticket price (exact). -/
def exhibitorRetention (ticketRevenue : Cents) : Int := scaled ticketRevenue 7500

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 2 a), b) (vigor 1900-01-01). 5 % for exhibition and room upkeep, 2,5 % for
European/national works and digital equipment. -/
def retentionUpkeep (t : Cents) : Int := scaled t 5000
def retentionWorks (t : Cents) : Int := scaled t 2500

theorem retention_split_exact (t : Cents) : retentionUpkeep t + retentionWorks t = exhibitorRetention t := by
  unfold retentionUpkeep retentionWorks exhibitorRetention scaled; omega

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 2 b), n.º 4 (vigor 1900-01-01). At least 25 % of the 2,5 % part on
supported national works; amounts for ICA-supported works or unsupported national first works count ×1,5
(`spentNationalTimes2` already in half-units). -/
def nationalFloorMet (spentNationalTimes2 worksPart : Int) : Bool := decide (4 * spentNationalTimes2 ≥ 2 * worksPart)

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Counted amount ×2. -/
def exhibitorCountedTimes2 (amount : Cents) (icaSupported nationalFirstWork : Bool) : Int :=
  if icaSupported || nationalFirstWork then 3 * amount else 2 * amount

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 5 (vigor 1900-01-01). The retention is not counted in film exhibition
receipts (exact base, 10⁻⁵ cent). -/
def exhibitionReceiptsBase (ticketRevenue : Cents) : Int := scaled ticketRevenue 100000 - exhibitorRetention ticketRevenue

/-- Source: Lei 55/2012 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Year of delivery to the ICA of unspent 2,5 % amounts
(not applied in the retention year or the next): January of the year after. -/
def exhibitorDeliveryYear (retentionYear : Nat) : Nat := retentionYear + 2

/-! ## Art. 17-A — large-production incentive -/

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 3, n.º 4 (vigor 2024-01-01). Incentive before caps (10⁻⁵ cent): base =
eligible expenses not state-financed; 30 % on the first 2 000 000 €, rate `r` (≤ 25 %, set by regulation) on the
excess, except n.º 4 expenses which get 30 % (allocated to the excess first). -/
def incentiveRaw (eligible stateFunded special : Int) (r : Int) : Int :=
  let base : Int := max ((eligible : Int) - stateFunded) 0
  let first : Int := min base 200000000
  let excess : Int := base - first
  let specEx : Int := min (max (special : Int) 0) excess
  scaled first 30000 + scaled (excess - specEx) r + scaled specEx 30000

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 5 (vigor 2024-01-01). Cap: 6 000 000 € per work; 3 000 000 € per
episode for series (in 10⁻⁵ cent). -/
def incentiveCap (series : Bool) (episodes : Nat) : Int :=
  if series then 300000000 * 100000 * (episodes : Int) else 600000000 * 100000

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 3, n.º 5 (vigor 2024-01-01). Incentive after the cap. -/
def incentive (eligible stateFunded special : Cents) (r : Rate) (series : Bool) (episodes : Nat) : Int :=
  min (incentiveRaw eligible stateFunded special r) (incentiveCap series episodes)

/-- Inputs for eligibility under art. 17-A n.º 2, 6, 7. -/
structure IncentiveFacts where
  ircResidentOrPE : Bool
  registered : Bool
  culturalCertificate : Bool
  eligibleRegime : Bool          -- n.º 6 b) i)–iii)
  initialTheatricalOrAV : Bool
  nationalEligibleSpend : Cents  -- per work or per season
  excludedContent : Bool
  debtsToStateOrSS : Bool
  debtsSecured : Bool

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 2, n.º 6, n.º 7 (vigor 2024-01-01). Eligibility: IRC resident or PE,
registered, certificate, eligible regime, initial theatrical/AV exploitation, ≥ 2 500 000 € eligible spend in Portugal,
no excluded content, no unsecured debts to State or social security. -/
def incentiveEligible (f : IncentiveFacts) : Bool :=
  f.ircResidentOrPE && f.registered && f.culturalCertificate && f.eligibleRegime && f.initialTheatricalOrAV &&
  decide (f.nationalEligibleSpend ≥ 250000000) && !f.excludedContent && (!f.debtsToStateOrSS || f.debtsSecured)

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 9 (vigor 2024-01-01). Payment by the end of April of the year after
completion. -/
def incentivePaymentDeadline (completionYear : Nat) : Date := ⟨completionYear + 1, 4, 30⟩

/-- Source: Lei 55/2012 [decreto] art. 17-A n.º 11 (vigor 2024-01-01). Annual total ≤ 20 000 000 € (10⁻⁵ cent). -/
def withinAnnualEnvelope (awards : List Int) : Bool := decide (awards.foldl (· + ·) 0 ≤ 2000000000 * 100000)

/-- The incentive never exceeds the cap. -/
theorem incentive_le_cap (e s sp : Cents) (r : Rate) (se : Bool) (n : Nat) :
    incentive e s sp r se n ≤ incentiveCap se n := by
  unfold incentive; omega

/-- At the minimum eligible spend (2,5 M€, no state funding, no n.º 4 expenses, r = 25 %) the incentive is 725 000 €. -/
theorem incentive_at_threshold : incentive 250000000 0 0 25000 false 0 = 72500000 * 100000 := by decide

/-- With r = 25 % and no special expenses, a film reaches the 6 M€ cap only at a base of 23,6 M€. -/
theorem film_cap_reached_at :
    incentiveRaw 2360000000 0 0 25000 = 600000000 * 100000 ∧
    incentiveRaw 2359999999 0 0 25000 < 600000000 * 100000 := by decide

/-- The excess-band rate never pays more than the n.º 4 rate: raw incentive is bounded by 30 % of the base. -/
theorem incentiveRaw_le_30 (e sp : Int) (r : Int) (hr2 : r ≤ 25000) (he : 0 ≤ e) :
    incentiveRaw e 0 sp r ≤ scaled e 30000 := by
  unfold incentiveRaw scaled
  dsimp only
  have h1 : 0 ≤ min (max sp 0) (max (e - 0) 0 - min (max (e - 0) 0) 200000000) := by omega
  have h2 : min (max sp 0) (max (e - 0) 0 - min (max (e - 0) 0) 200000000)
      ≤ max (e - 0) 0 - min (max (e - 0) 0) 200000000 := by omega
  generalize min (max sp 0) (max (e - 0) 0 - min (max (e - 0) 0) 200000000) = x at *
  have hb : max (e - 0) 0 = e := by omega
  rw [hb] at *
  generalize hf : min e 200000000 = f at *
  have h3 : (e - f - x) * r ≤ (e - f - x) * 30000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  omega

/-- Three films at the 6 M€ cap fit in the 20 M€ envelope, four do not. -/
theorem envelope_capped_films :
    withinAnnualEnvelope [incentiveCap false 0, incentiveCap false 0, incentiveCap false 0] = true ∧
    withinAnnualEnvelope [incentiveCap false 0, incentiveCap false 0, incentiveCap false 0,
      incentiveCap false 0] = false := by decide

/-! ## Art. 27 n.º 4 — public-service percentage after a channel sale -/

/-- Source: Lei 55/2012 [decreto] art. 27 n.º 4 (vigor 2014-05-20). Reading A: the 5 % substitution follows the
public-service obligation into 14-A n.º 10 after the sale of a channel. -/
def publicServiceRateCarried (channelSold : Bool) : Rate := if channelSold then 5000 else 10000

/-- Source: Lei 55/2012 [decreto] art. 27 n.º 4 (vigor 2014-05-20). Reading B: the cited art. 14 n.º 3 is revoked, so
nothing is substituted and 14-A n.º 10 (10 %) applies regardless. -/
def publicServiceRateLiteral (_channelSold : Bool) : Rate := 10000

/-- Finding: after a channel sale the two readings differ by half the obligation. -/
theorem art27_readings_differ :
    publicServiceRateCarried true = 5000 ∧ publicServiceRateLiteral true = 10000 := by decide

end Law.Acts.Lei_55_2012.P007
