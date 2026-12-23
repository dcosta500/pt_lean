import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 103-A/2023, annex (incentive regulation), batch 021

## Articles formalized
* 118 (regime contratual de investimento, RCI): typologies that may enter the RCI (n.º 1), the special-interest
  thresholds per system (n.º 3: 10 M€ SI I&D, 25 M€ SI Competitividade Empresarial and SI Transição Climática e
  Energética), the exceptional ministerial route (n.º 4), and the extra conditions for nationally funded large
  enterprises in SI Competitividade Empresarial (n.º 2 and 6).
* 126 n.º 2-4: climate-target coefficients (40 % / 100 %) for SME digitalisation, new buildings and public renovation.
* 128: decidable beneficiary obligations: 10 business days' notice of dissemination actions (d), asset lock (g),
  start of execution within 90 business days of the financing decision (i), climate resilience of infrastructure with
  useful life of at least five years (k).
* 133 n.º 5, 7-9: financial correction for under-achievement of contracted indicators (0,5 p.p. of the co-financing
  rate or 0,5 % of the eligible cost per p.p. below the threshold, capped at 5), forced cost mode (n.º 8), total
  loss for fixed-amount simplified costs (n.º 9).
* 141: support rates for IC&DT, Provas de conceito, Infraestruturas Científicas (85 % ENESII, 65 % / 40 % for
  companies, +10 / +20 p.p. bonus, 80 % / 60 % caps), 85 % for IP protection and I&D internationalisation, 100 % STEP.
* 152: rate of up to 85 %.
* 155: free publication for at least three years after project conclusion.
* 164: 85 % (non-aid) or 50 % + 15 p.p. (Norte, Centro, Alentejo) + 5 p.p. (zonas c)); STEP 100 % under n.º 2.
* 167 a)-c): five-year maintenance from payment of the final balance, climate resilience, DNSH items.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Rate`, 1 % = 1000). "Taxa de até X %" is encoded as a
  maximum rate; the actual rate chosen below it is not modelled.
* Judgment facts ("especial interesse", "motivo devidamente fundamentado e aceite", "reduções substanciais
  comprovadas", DNSH compliance) are `Bool` inputs.
* 118 n.º 4: read as still limited to the n.º 1 typologies ("Podem ainda"). Its words "não atingindo os limiares"
  could restrict the despacho route to operations below the threshold, which would make the regime non-monotone in
  cost (`literal_n4_not_monotone`); the closing words "independentemente do seu custo total elegível" exclude that
  reading, so `rciEligible` uses the route for every cost.
* 126: where the article's condition fails (n.º 2-3) the coefficient comes from annex I of Reg. (UE) 2021/1060 (n.º 1),
  not in the DB text here: `none`. "Inferior em, pelo menos, 20 % ao requisito NZEB" = demand ≤ 80 % of NZEB.
* 128 d) and i): business days use `Law.Prazos.addC` with a calendar `Cal`. d) counts back from the
  action: 10 business days from the day of the communication, which counts, to its eve.
  `start_deadline_floor`: the 90 business days of i) are never fewer than 124 calendar days, for
  every holiday calendar.
* 133 n.º 7: "por cada ponto percentual" has two readings (whole points only, or proportional to fractions);
  `penalty_readings_differ`. The two alternatives of n.º 7 are not equivalent: a reduction of the rate removes at
  least as much support as the same reduction of the cost, equal only at a 100 % rate (`rate_mode_harsher`); n.º 8
  forces the milder cost mode when the national counterpart is public money outside the beneficiary's budget.
* 141 n.º 3: the cap binds only for micro and small enterprises in industrial research (65 + 20 = 85 > 80,
  `cap_binds_iff`); for experimental development 40 + 20 = 60 equals the cap, which never binds.
* 141 n.º 4: no rate is given for an ENESII that cannot show its support falls outside State-aid rules (`none`);
  contrast 164 n.º 3, which gives a fallback.
* 164 n.º 3: a) and b) are read as cumulative ("pode ser aumentada: a) ... b) ..."); max 70 %, always 15 p.p. or more
  below the non-aid 85 % (`aid_rate_below_nonaid`). Whether one site can be in both a) and b) depends on the regional
  aid map, not in the DB: two independent flags.
* 155 and 167 a): periods in years are added as months via `Law.Prazos.addMonths` (CC 279 c) convention).

## Findings
* `step_vs_cap_conflict`: depends on the reading. By 141 n.º 6 «Às operações enquadradas na STEP
  pode ser aplicada uma taxa de até 100 %», with no condition. By n.º 3 «O apoio total atribuído a
  cada empresa não pode exceder» 80 % (investigação industrial) or 60 % (desenvolvimento
  experimental), and n.º 4 makes even the 85 % rate of the ENESII depend on showing that the support
  is not State aid.
  - n.ºs 3 and 4 also apply to STEP operations: for a company activity, or an ENESII that cannot
    make that showing, the article gives two maxima (100 % against at most 80 %, or 100 % against no
    rate);
  - n.º 6 is the special rule for STEP operations and sets n.ºs 3 and 4 aside: the maximum is
    100 %. No defect.
  The article does not say which. Art. 164 n.º 4, the same pattern in Secção III, ties the STEP
  100 % to the non-aid condition («caso se verifiquem as condições previstas no n.º 2»); art. 141
  n.º 6 does not.

## Notes (not findings)
* 128 k) and 167 b) state the same climate-resilience obligation (128 k) in the past tense «asseguraram»); 167 b) is
  redundant for Secção III.
* 118 n.º 7 (more favourable regime in another EU country) and n.º 5 (remission to the avisos) are not decidable.

## Left out
118 n.º 5 and 7 (see the notes), 128 a)-c), e), f), h), j) (judgment or remissions), 133 n.º 1-4,
6, 10, 11 (avisos define the thresholds and bonuses), 126 n.º 1 (remission to the avisos and Reg.
2021/1060). Art. 157 (objectives) is triaged.
-/

namespace Law.Acts.Portaria_103_A_2023.P021

open Law Law.Prazos

/-! ## Article 118 — regime contratual de investimento -/

/-- The three incentive systems with RCI typologies (art. 2 n.º 1 a), b), d) of the regulation). -/
inductive SistemaIncentivos | competitividade | investigacao | transicao
  deriving DecidableEq, Repr

/-- Typologies of intervention named in art. 118 n.º 1, plus every other typology. -/
inductive Typology | inovacaoProdutiva | idEmpresarial | descarbonizacao | renovaveis | other
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 1 (vigor 2025-12-05). Typologies that may enter the RCI and
the system each belongs to; any other typology cannot. -/
def rciSistema : Typology → Option SistemaIncentivos
  | .inovacaoProdutiva => some .competitividade
  | .idEmpresarial => some .investigacao
  | .descarbonizacao => some .transicao
  | .renovaveis => some .transicao
  | .other => none

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 3 a), b), c) (vigor 2025-12-05). Minimum total eligible cost
(cents): 10 M€ for SI I&D, 25 M€ for SI Competitividade Empresarial and SI Transição Climática e Energética. -/
def rciThreshold : SistemaIncentivos → Cents
  | .investigacao => 1000000000
  | .competitividade => 2500000000
  | .transicao => 2500000000

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 3 (vigor 2025-12-05). "Interesse especial": cost at or above
the system's threshold and the structuring effect described in the alínea (`structuring`, a judgment). -/
def specialInterest (s : SistemaIncentivos) (cost : Cents) (structuring : Bool) : Bool :=
  decide (rciThreshold s ≤ cost) && structuring

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 1, 3 e 4 (vigor 2025-12-05). An operation may enter the RCI if
its typology is listed in n.º 1 and either it is of special interest (n.º 3) or its strategic interest is recognised
by joint despacho (n.º 4), "independentemente do seu custo total elegível". -/
def rciEligible (t : Typology) (cost : Cents) (structuring despacho : Bool) : Bool :=
  match rciSistema t with
  | none => false
  | some s => specialInterest s cost structuring || despacho

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 4 (vigor 2025-12-05). Rejected literal reading of n.º 4: the
despacho route only for operations "não atingindo os limiares". -/
def rciEligibleLiteral (t : Typology) (cost : Cents) (structuring despacho : Bool) : Bool :=
  match rciSistema t with
  | none => false
  | some s => specialInterest s cost structuring || (decide (cost < rciThreshold s) && despacho)

/-- Under the literal reading a cheaper operation enters and a dearer one with the same despacho does not; the
closing words of n.º 4 exclude this reading. -/
theorem literal_n4_not_monotone :
    rciEligibleLiteral .inovacaoProdutiva 2000000000 false true = true ∧
    rciEligibleLiteral .inovacaoProdutiva 3000000000 false true = false := by decide

/-- The adopted reading is monotone in cost. -/
theorem rci_mono (t : Typology) (c c' : Cents) (st d : Bool) (h : c ≤ c')
    (he : rciEligible t c st d = true) : rciEligible t c' st d = true := by
  unfold rciEligible specialInterest at *
  cases hs : rciSistema t with
  | none => simp [hs] at he
  | some s =>
    simp only [hs, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at he ⊢
    rcases he with ⟨h1, h2⟩ | h3
    · exact Or.inl ⟨Int.le_trans h1 h, h2⟩
    · exact Or.inr h3

/-- Source: Portaria 103-A/2023 [anexo] art. 118 n.º 2 e 6 a), b) (vigor 2025-12-05). Extra conditions for an SI
Competitividade Empresarial operation of a large enterprise funded with national funds: a fundamental change in the
production process needs eligible costs above the amortisation and depreciation of the assets of the activity in
the three preceding fiscal years; in the mapped territories of the NUTS II Lisboa and Algarve only an initial
investment creating a new economic activity in the region is eligible. -/
def largeEnterpriseOk (fundamentalChange : Bool) (eligibleCost amortisation3y : Cents)
    (inLisboaAlgarveMapped newActivity : Bool) : Bool :=
  (!fundamentalChange || decide (eligibleCost > amortisation3y)) && (!inLisboaAlgarveMapped || newActivity)

/-! ## Article 126 — climate-target coefficients -/

/-- Cases with a coefficient set by art. 126 n.º 2-4. -/
inductive ClimateCase
  /-- n.º 2: SME digitalisation; `qualifies` = substantial proven GHG reductions or the data-centre code. -/
  | digitalSME (qualifies : Bool)
  /-- n.º 3: creation of infrastructure; primary energy demand of the new building and the NZEB requirement. -/
  | newBuilding (demand nzeb : Nat)
  /-- n.º 4: renovation of public infrastructure for energy efficiency; GHG reduction in milli-percent. -/
  | publicRenovation (mediumRenovation : Bool) (reduction : Rate)

/-- Source: Portaria 103-A/2023 [anexo] art. 126 n.º 2, 3 e 4 (vigor 2025-12-05). Share of the support counted for
climate targets; `none` where this article sets nothing (annex I of Reg. 2021/1060 applies, n.º 1). -/
def climateCoefficient : ClimateCase → Option Rate
  | .digitalSME q => if q then some 40000 else none
  | .newBuilding demand nzeb => if 100 * demand ≤ 80 * nzeb then some 40000 else none
  | .publicRenovation med red => if med || decide (30000 ≤ red) then some 100000 else some 40000

/-- 126 n.º 4 cliff: one thousandth of a point below 30 % reduction the coefficient falls from 100 % to 40 %. -/
theorem renovation_cliff :
    climateCoefficient (.publicRenovation false 29999) = some 40000 ∧
    climateCoefficient (.publicRenovation false 30000) = some 100000 := by decide

/-! ## Article 128 — beneficiary obligations -/

/-- Public dissemination actions must be communicated to the managing authority at least 10
business days in advance: 10 from the day of the communication, which counts, to the eve of the
action («com uma antecedência nunca inferior a 10 dias úteis»).

Source: Portaria 103-A/2023 [anexo] art. 128 d) (vigor 2023-10-31); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def disseminationNoticeOk (C : Cal) (commDay actionDay : Nat) : Bool :=
  decide (addC C.biz (commDay - 1) 10 < actionDay)

/-- For an action on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let action := Date.toDays ⟨2026, 3, 27⟩
    disseminationNoticeOk pt (Date.toDays ⟨2026, 3, 15⟩) action = false ∧
    disseminationNoticeOk pt (Date.toDays ⟨2026, 3, 13⟩) action = true := by decide +kernel

/-- Source: Portaria 103-A/2023 [anexo] art. 128 g) (vigor 2023-10-31). Assets bought under the operation may not be
reassigned, leased, sold or encumbered during the period set at contracting (`lockEnd`) without prior authorisation. -/
def assetDisposalOk (disposalDay lockEnd : Nat) (authorised : Bool) : Bool :=
  decide (lockEnd ≤ disposalDay) || authorised

/-- Source: Portaria 103-A/2023 [anexo] art. 128 i) (vigor 2023-10-31). Last day to start execution: 90 business days
after the communication of the financing decision. -/
def startDeadline (C : Cal) (decisionComm : Nat) : Nat := addC C.biz decisionComm 90

/-- Source: Portaria 103-A/2023 [anexo] art. 128 i) (vigor 2023-10-31). Execution starts in time, unless a duly
justified reason is accepted by the managing authority. -/
def startOk (C : Cal) (decisionComm start : Nat) (justified accepted : Bool) : Bool :=
  decide (start ≤ startDeadline C decisionComm) || (justified && accepted)

/-- Source: Portaria 103-A/2023 [anexo] art. 128 k) (vigor 2023-10-31). Infrastructure with an expected useful life
of at least five years must demonstrate climate resilience. -/
def resilienceRequired (infrastructure : Bool) (usefulLifeYears : Nat) : Bool :=
  infrastructure && decide (5 ≤ usefulLifeYears)

/-- The 90 business days of 128 i) are at least 124 calendar days, for every holiday calendar. -/
theorem start_deadline_floor (C : Cal) (s : Nat) : s + 124 ≤ startDeadline C s := by
  have h1 := (bizW_bounds s 90 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) s 90
  unfold startDeadline
  omega

/-! ## Article 133 — correction for under-achievement of indicators -/

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 5 (vigor 2024-08-09). Shortfall (milli-p.p.) of the degree of
achievement below the tolerance threshold set in the aviso; the correction runs from that threshold. -/
def shortfall (threshold achieved : Int) : Int :=
  if threshold ≤ achieved then 0 else threshold - achieved

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 7 (vigor 2024-08-09). Uncapped reduction: 0,5 per p.p. of
shortfall, counting whole points only (`wholePoints`) or fractions proportionally. -/
def rawReduction (wholePoints : Bool) (s : Int) : Int :=
  if wholePoints then 500 * (s / 1000) else s / 2

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 7 (vigor 2024-08-09). Reduction capped at 5. -/
def reduction (wholePoints : Bool) (threshold achieved : Int) : Int :=
  min (rawReduction wholePoints (shortfall threshold achieved)) 5000

/-- Two ways of applying the reduction in n.º 7. -/
inductive Mode | rate | cost
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 8 (vigor 2024-08-09). When the national counterpart comes from
public funds not of the beneficiary's budget, the reduction applies to the total eligible cost. -/
def modeApplied (chosen : Mode) (publicCounterpartOutside : Bool) : Mode :=
  if publicCounterpartOutside then .cost else chosen

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 7 (vigor 2024-08-09). Corrected support, in cents × 10⁻⁵ × 10⁻⁵:
the co-financing rate falls by `red`, or the eligible cost by `red` per cent. -/
def correctedSupport (m : Mode) (cost : Cents) (rate red : Rate) : Int :=
  match m with
  | .rate => cost * ((rate - red) * 100000)
  | .cost => cost * ((100000 - red) * rate)

/-- Source: Portaria 103-A/2023 [anexo] art. 133 n.º 9 (vigor 2024-08-09). Fixed-amount simplified costs whose only
indicator determines the eligible cost: failing it loses the whole grant. -/
def fixedAmountSupport (grant : Cents) (indicatorMet : Bool) : Cents :=
  if indicatorMet then grant else 0

theorem reduction_le_cap (w : Bool) (t a : Rate) : reduction w t a ≤ 5000 :=
  Int.min_le_right _ _

/-- The cap of 5 is reached at a shortfall of 10 p.p. under both readings. -/
theorem reduction_cap_at_10 (w : Bool) (t a : Int) (h : a + 10000 ≤ t) : reduction w t a = 5000 := by
  have hs : shortfall t a = t - a := by unfold shortfall; split <;> omega
  have hr : 5000 ≤ rawReduction w (shortfall t a) := by
    rw [hs]; unfold rawReduction; cases w <;> simp <;> omega
  exact Int.min_eq_right hr

/-- "Por cada ponto percentual": at a shortfall of 1,5 p.p. the readings give 0,5 vs 0,75. -/
theorem penalty_readings_differ :
    reduction true 80000 78500 = 500 ∧ reduction false 80000 78500 = 750 := by decide

/-- Reducing the rate is never milder than reducing the cost by the same figure (rate at most 100 %). -/
theorem rate_mode_harsher (cost rate red : Int) (hc : 0 ≤ cost) (hred : 0 ≤ red) (hr : rate ≤ 100000) :
    correctedSupport .rate cost rate red ≤ correctedSupport .cost cost rate red := by
  unfold correctedSupport
  have h := Int.mul_le_mul_of_nonneg_left hr hred
  have hin : (rate - red) * 100000 ≤ (100000 - red) * rate := by
    rw [Int.sub_mul, Int.sub_mul]; omega
  exact Int.mul_le_mul_of_nonneg_left hin hc

/-! ## Article 141 — rates, IC&DT, Provas de conceito, Infraestruturas Científicas -/

inductive Size | micro | small | medium | large
  deriving DecidableEq, Repr

inductive Activity | industrialResearch | experimentalDevelopment
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 2 a), b) (vigor 2025-12-05). Bonus on the company rates:
up to 10 p.p. for medium, 20 p.p. for micro and small enterprises. -/
def bonus141 : Size → Rate
  | .micro => 20000 | .small => 20000 | .medium => 10000 | .large => 0

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 1 b), c) (vigor 2025-12-05). Company base rates: 65 %
industrial research, 40 % experimental development. -/
def companyBase141 : Activity → Rate
  | .industrialResearch => 65000 | .experimentalDevelopment => 40000

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 3 (vigor 2025-12-05). Ceiling on the total support to each
company: 80 % industrial research, 60 % experimental development. -/
def cap141 : Activity → Rate
  | .industrialResearch => 80000 | .experimentalDevelopment => 60000

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 1, 2 e 3 (vigor 2025-12-05). Maximum company rate (no STEP). -/
def companyMax141 (s : Size) (a : Activity) : Rate :=
  min (companyBase141 a + bonus141 s) (cap141 a)

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 1 a) e 4 (vigor 2025-12-05). ENESII: up to 85 % if it shows
the support is outside State-aid rules; otherwise the article sets no rate. -/
def enesiiMax141 (nonAidShown : Bool) : Option Rate :=
  if nonAidShown then some 85000 else none

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 5 (vigor 2025-12-05). IP protection and I&D
internationalisation: up to 85 %. -/
def ipIntlMax141 : Rate := 85000

/-- Source: Portaria 103-A/2023 [anexo] art. 141 n.º 6 (vigor 2025-12-05). STEP operations: up to 100 %. -/
def stepMax141 : Rate := 100000

/-- The n.º 3 cap binds exactly for micro and small enterprises in industrial research. -/
theorem cap_binds_iff (s : Size) (a : Activity) :
    (cap141 a < companyBase141 a + bonus141 s) ↔
      (a = .industrialResearch ∧ (s = .micro ∨ s = .small)) := by
  cases s <;> cases a <;> decide

/-- Finding that depends on the reading: if n.ºs 3 and 4 also apply to STEP operations, for every
company activity n.º 6 allows a rate above the n.º 3 ceiling (by at least 20 p.p.), and for an
ENESII without the n.º 4 showing it allows 100 % where n.ºs 1 and 4 give none. No defect if n.º 6 is
the special rule for STEP operations. -/
theorem step_vs_cap_conflict (s : Size) (a : Activity) :
    companyMax141 s a + 20000 ≤ stepMax141 ∧ cap141 a < stepMax141 ∧ enesiiMax141 false = none := by
  cases s <;> cases a <;> decide

/-! ## Article 152 -/

/-- Source: Portaria 103-A/2023 [anexo] art. 152 (vigor 2023-10-31). Financing rate of up to 85 %. -/
def rateOk152 (rate : Rate) : Bool := decide (0 ≤ rate) && decide (rate ≤ 85000)

/-! ## Article 155 -/

/-- Source: Portaria 103-A/2023 [anexo] art. 155 (vigor 2023-10-31). Information and main products must remain freely
available on the beneficiary's website for at least three years after project conclusion. -/
def publicationOk (conclusion availableUntil : Date) : Bool :=
  decide (addMonths conclusion 36 ≤ availableUntil)

/-! ## Article 164 -/

/-- Source: Portaria 103-A/2023 [anexo] art. 164 n.º 1-4 (vigor 2025-12-05). Maximum rate: 100 % for STEP and
85 % otherwise when the support is shown to fall outside State aid (n.º 2); else 50 % + 15 p.p. in the NUTS II
Norte, Centro or Alentejo + 5 p.p. in zonas c) of the regional aid map (read as cumulative). -/
def max164 (nonAidShown step nutsNCA zoneC : Bool) : Rate :=
  if nonAidShown then (if step then 100000 else 85000)
  else 50000 + (if nutsNCA then 15000 else 0) + (if zoneC then 5000 else 0)

/-- Without the non-aid showing the rate is at most 70 %, at least 15 p.p. below the non-aid rate. -/
theorem aid_rate_below_nonaid (step a b : Bool) :
    max164 false step a b ≤ 70000 ∧ max164 false step a b + 15000 ≤ max164 true false a b := by
  cases step <;> cases a <;> cases b <;> decide

/-! ## Article 167 -/

/-- Source: Portaria 103-A/2023 [anexo] art. 167 a) (vigor 2024-08-09). The infrastructure stays assigned to its
activity (and location, where applicable) and usable for at least five years from payment of the final balance. -/
def maintenanceOk (finalPayment keptUntil : Date) : Bool :=
  decide (addMonths finalPayment 60 ≤ keptUntil)

/-- Source: Portaria 103-A/2023 [anexo] art. 167 b) (vigor 2024-08-09). Climate resilience for infrastructure with an
expected useful life of at least five years (same rule as 128 k)). -/
def resilienceRequired167 (infrastructure : Bool) (usefulLifeYears : Nat) : Bool :=
  resilienceRequired infrastructure usefulLifeYears

/-- DNSH items of 167 c), each a judgment. -/
structure DnshItems where
  advancedTech : Bool      -- i)
  wasteRegime : Bool       -- ii) 1)
  materialsNorms : Bool    -- ii) 2)
  noiseDust : Bool         -- ii) 3)
  energyReduction : Bool   -- ii) 4) (when applicable)
  recycledMaterials : Bool -- ii) 5)

/-- Source: Portaria 103-A/2023 [anexo] art. 167 c) (vigor 2024-08-09). Operations with eligible construction,
remodelling or expansion works or equipment acquisition must meet every DNSH item; others are unaffected. -/
def dnshOk (worksOrEquipment : Bool) (x : DnshItems) : Bool :=
  !worksOrEquipment || (x.advancedTech && x.wasteRegime && x.materialsNorms && x.noiseDust &&
    x.energyReduction && x.recycledMaterials)

end Law.Acts.Portaria_103_A_2023.P021
