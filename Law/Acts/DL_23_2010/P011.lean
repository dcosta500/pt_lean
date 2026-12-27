import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 23/2010 (cogeração): definitions, remuneration modalities, licensing, alterations, disqualification

## Articles formalized
2-A (definitions that carry a threshold: pequena dimensão, microcogeração, elevada eficiência, cogeração eficiente,
renovação substancial, eficiência global, calor útil), 4 n.º 1 (modalities), 4-B (submodalities, autoconsumo, monthly
compensation duty), 4-C (compensation formula, coefficient Kt, DGEG deadline), 5 (duration of the special modality),
5-A (CUR contract terms), 6 (change of modality), 9 (competence), 10 (requirements for the title), 14 (application
content and network information deadline), 15 (procedure deadlines), 16 (decision, start of operation, lapse),
18 (cogerador duties with a condition), 18-A (alterations), 19 (transmission), 19-B (disqualification and payments),
24 (EEGO audits), 26 (national potential assessment), 27 (EEGO annual report).

## Modelling choices and readings
* Powers are `Nat` kW (1 MW = 1000 kW), periods in months, antecedences and hours are `Nat` (the
  term of the art. 5-A contract runs between two dates), percentages are
  milli-percent (`Rate`, 1 % = 1000) or cross-multiplied integers; no rounding is stated by the
  statute so none is applied.
* Judgment facts ("procura economicamente justificável", "motivo", opinions, fundamentação) are `Bool`/`Nat` inputs.
* 2-A e): "pelo menos 10 %" is non-strict; for pequena dimensão/microcogeração any positive saving is enough ("de que
  resulte uma poupança"), read as strictly positive. d) "cogeração eficiente" is the positive-saving case that is not e).
* 2-A a) calor útil is read as the thermal energy minus auxiliary consumption, capped by the justified demand.
* 4 n.º 1: the special modality is available to installations meeting both requirements; whether the cogerador opts
  for it is an input (art. 18 n.º 1 b) speaks of "regime de opção"). Otherwise the general modality applies.
* The diploma has no counting rule of its own. It says "dias úteis" only in arts. 10 n.º 5 and 19-B
  n.º 4. Deadlines in days, and ends in months, are dates.
* 4-B n.º 5: "primeiros 10 anos" runs through the last day of the 10 years after the title (CC art.
  279 c)); it is a duration, so the end does not pass.
* 4-C: the formula is C = P × V × Kt with Kt in milli-percent, so the result is in units of 10⁻⁵ cent (`Law.scaled`).
  VCIEG (n.º 2) is taken as an input: the DB text of its formula is garbled (summation signs lost, constants "13" and
  "4.50012" unreadable as to meaning), so the expression is not encoded. Kt thresholds: > 7,5 % gives 50 %; 5 % to 7,5 %
  both inclusive gives 30 %; < 5 % gives 0, so there is no gap (`kt_boundaries`). With no installed
  power in the SEN there is no share, and Kt is 0.
* 4-C n.º 4 and 27 n.º 3: 30 September and 30 April are ends for an act and pass from a Sunday or
  holiday (CC art. 279 e)). The same for the 90 days of art. 24 n.º 5. The other reading keeps the
  date.
* 5 n.º 1 and 18-A n.º 6: the special modality runs through the last day of 120 months after the
  title, 60 more with the extension, plus the supplementary months granted (36 at most). The end
  does not pass (`special_never_beyond_max`).
* 5-A n.º 2 a): an opposition to renewal is effective only if made in writing at least 60 days before the end of the
  term; n.º 3 makes the CUR's opposition mandatory when DGEG's reasoned dispatch is homologated.
* 6: "pelo menos dois anos" is read as at least 24 months.
* 10 n.º 2 a): the favourable opinion is dated between the same day 6 months before the application
  and the application.
* 10 n.º 5 and 14 n.º 4: the operator has 44 (88) working days for the opinion of art. 10 and 40
  (90) consecutive days for the information of art. 14, with the end passing from a Sunday or
  holiday. It is asked before the procedure, of an operator that does not license. The other reading
  counts working days, the information being an act of an administrative procedure: asked on
  2-3-2026, it is due on 28-4-2026 and not on 11-4-2026. The information of art. 14 n.º 2 b) and the
  opinion of art. 10 n.º 2 a) are read as two documents, each with its own deadline, so the
  difference is not a finding.
* 15 n.º 1, 2 and 4, 16 n.º 1: "dias" of the licensing procedure are working days (CPA art. 87 c));
  the other reading counts consecutive days. The request is refused only after the last of the 10
  days.
* 16 n.º 5-7: a license start period of at most 36 months, plus up to two extensions of 12 months
  each. Starting operation is an act, so the end passes from a Sunday or holiday (CC art. 279 e));
  in the other reading it does not. The license lapses only after that day.
* 18-A n.º 1 a): the 20 % limit is inclusive ("até ao limite"). b): the exception "exceto quando ... perda de cliente"
  is read as making the zone change an ordinary alteration also when it involves relocation.
* 18-A n.º 6: an alteration that costs more than 50 % of a new comparable unit is a substantial
  renewal (art. 2-A r)), so it gives no supplementary extension. In the other reading a
  reinforcement is not a "renovação", and its cost does not make it substantial.
* 19-B n.º 1: a period fixed outside 3 to 8 months counts as not fixed, and the 6 months apply. The
  other reading cuts it to the nearer limit.
* 19-B n.º 3: the new audit comes only after the last day of the three months, which does not pass:
  notified on 10-3-2026, from 11-6-2026, though 10-6 is a holiday. In the reading in which it
  passes, from 12-6-2026. A conversion request or an auditor's report dated up to today prevents it;
  in the other reading only one filed within the three months does.
* 19-B n.º 4: the declaration comes once the cogerador has pronounced, or after the last of the five
  working days.
* 19-B n.º 7-10: payments are modelled per tariff amount and art. 24 DL 153/2014 value, both in
  cents. The results are in hundredths of a cent, so 75 % is exact. n.º 9 "a diferença" is read as
  the amount received minus that value, truncated at zero. Who reports the loss without taking
  measures gets nothing, the suspension of n.º 6.
* 24 n.º 2: "um terço" is read as at least ceil(N/3) audits (3 × audits ≥ N); n.º 4 "mais de cinco pontos
  percentuais" is strict on the absolute change.
* DL 172/2006, cited in arts. 2-A g), 4 n.º 2, 19 n.º 3 and 20, was revoked by DL 15/2022 art. 305,
  and DL 15/2022 does not apply to cogeneration (art. 2 n.º 2 a)). The references are kept as
  written.

## Findings
* Art. 14 has three wrong cross-references. N.º 4 speaks of «A informação referida na primeira parte
  da alínea b) do número anterior», but the number before is n.º 3, which has no alíneas: the
  information is that of n.º 2 b). N.º 2 b) asks for «as condições de ligação à rede, nos termos do
  n.º 3», but n.º 3 is about the permit of the urban operation: the network information is in n.º 4.
  N.º 2 f) refers to «o conceito de calor útil definido no artigo 2.º», but art. 2 was revoked by DL
  68-A/2015 art. 42 n.º 1 c), and the definition is in art. 2-A a).

## Left out
2-A: definitions without a decidable condition (b, c, g to i, k, l, n to q, s); 4 n.º 2-3 (portaria), 4-B n.º 3-4, 6
(commercial prices by contract), 5 n.º 1 prémios review (Bool only), 6 n.º 4 (portaria), 9 n.º 3, 14 n.º 5, 16 n.º 1
audiência prévia, 16 n.º 3-4 (reasons and publicity), 18-A n.º 3 portaria, 19-B n.º 2, 11 (term keeps running: no decidable condition), 5 notifications as events,
24 n.º 1, 5 content of competences, 26 n.º 2-3 (content of the study), 27 n.º 1-2.
-/

namespace Law.Acts.DL_23_2010.P011

open Law
open Law.Prazos (addMonths mesesAntes passaFim emFalta fimDoPrazo fimDiasUteis cpaEnd calendario
  cpa_ge_cont)

/-! ## Article 2-A -/

/-- Source: DL 23/2010 [decreto] art. 2-A f) (vigor 2015-05-05). Cogeração de pequena dimensão: installed power below 1 MW. -/
def isSmallScale (installedKW : Nat) : Prop := installedKW < 1000

/-- Source: DL 23/2010 [decreto] art. 2-A m) (vigor 2015-05-05). Microcogeração: pequena dimensão with maximum installed power below 50 kW. -/
def isMicro (installedKW : Nat) : Prop := isSmallScale installedKW ∧ installedKW < 50

/-- A cogeneration unit: installed power in kW and primary energy savings (anexo III) in milli-percent (may be negative). -/
structure Cogeneration where
  installedKW : Nat
  savingsMilliPct : Int

/-- Source: DL 23/2010 [decreto] art. 2-A e) (vigor 2015-05-05). Cogeração de elevada eficiência: savings of at least 10 %, or a small/micro unit with positive savings. -/
def isHighEfficiency (c : Cogeneration) : Prop :=
  c.savingsMilliPct ≥ 10000 ∨ (isSmallScale c.installedKW ∧ c.savingsMilliPct > 0)

/-- Source: DL 23/2010 [decreto] art. 2-A d) (vigor 2015-05-05). Cogeração eficiente: positive primary energy savings but not high efficiency. -/
def isEfficient (c : Cogeneration) : Prop := c.savingsMilliPct > 0 ∧ ¬ isHighEfficiency c

/-- Source: DL 23/2010 [decreto] art. 2-A r) (vigor 2015-05-05). Renovação substancial: renewal cost above 50 % of the cost of a comparable new unit. -/
def isSubstantialRenewal (renewalCost newUnitCost : Nat) : Prop := 2 * renewalCost > newUnitCost

/-- Source: DL 23/2010 [decreto] art. 2-A j) (vigor 2015-05-05). Eficiência global in milli-percent: (electric+mechanical+useful heat) / fuel, annual, on net calorific value. -/
def overallEfficiencyMilliPct (elecMech usefulHeat fuel : Nat) : Nat := 100000 * (elecMech + usefulHeat) / fuel

/-- Source: DL 23/2010 [decreto] art. 2-A a) (vigor 2015-05-05). Calor útil: thermal energy produced, excluding internal auxiliary consumption, up to the economically justifiable demand. -/
def usefulHeat (thermalProduced auxiliary justifiedDemand : Nat) : Nat := min (thermalProduced - auxiliary) justifiedDemand

theorem micro_is_small (k : Nat) : isMicro k → isSmallScale k := fun h => h.1

theorem efficient_not_high (c : Cogeneration) : isEfficient c → ¬ isHighEfficiency c := fun h => h.2

/-- Any unit with positive savings is exactly one of efficient / high efficiency. -/
theorem positive_savings_classified (c : Cogeneration) (h : c.savingsMilliPct > 0) :
    (isEfficient c ∨ isHighEfficiency c) ∧ ¬ (isEfficient c ∧ isHighEfficiency c) := by
  constructor
  · by_cases hh : isHighEfficiency c
    · exact Or.inr hh
    · exact Or.inl ⟨h, hh⟩
  · intro ⟨a, b⟩; exact a.2 b

/-- Without savings the unit is neither efficient nor high efficiency. -/
theorem no_savings_unqualified (c : Cogeneration) (h : c.savingsMilliPct ≤ 0) :
    ¬ isEfficient c ∧ ¬ isHighEfficiency c := by
  unfold isEfficient isHighEfficiency
  constructor <;> (intro hh; omega)

/-- Small units need only positive savings; large units need 10 %. -/
theorem small_vs_large (c : Cogeneration) (hs : c.savingsMilliPct = 9999) :
    (isSmallScale c.installedKW → isHighEfficiency c) ∧ (¬ isSmallScale c.installedKW → isEfficient c) := by
  constructor
  · intro h; right; exact ⟨h, by omega⟩
  · intro h
    refine ⟨by omega, ?_⟩
    unfold isHighEfficiency; intro hh
    rcases hh with hh | hh
    · omega
    · exact h hh.1

theorem calorUtil_le_demand (t a d : Nat) : usefulHeat t a d ≤ d := by
  unfold usefulHeat; omega

/-! ## Article 4 n.º 1 -/

inductive Modality | general | special
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 4 n.º 1 b) (vigor 2015-05-05). Special modality requirements: injection power at most 20 MW and title obtained after prior allocation of injection power. -/
def specialEligible (injectionKW : Nat) (titleAfterInjectionAllocation : Bool) : Prop :=
  injectionKW ≤ 20000 ∧ titleAfterInjectionAllocation = true

instance (k : Nat) (b : Bool) : Decidable (specialEligible k b) := by unfold specialEligible; infer_instance

/-- Source: DL 23/2010 [decreto] art. 4 n.º 1 a) b) (vigor 2015-05-05). Modality: special when eligible and chosen, general otherwise. -/
def modalityOf (injectionKW : Nat) (titleAfterAllocation optsSpecial : Bool) : Modality :=
  if specialEligible injectionKW titleAfterAllocation ∧ optsSpecial = true then .special else .general

theorem special_requires_eligibility (k : Nat) (a o : Bool) (h : modalityOf k a o = .special) :
    k ≤ 20000 ∧ a = true := by
  unfold modalityOf at h
  split at h
  · rename_i hh; exact hh.1
  · cases h

/-! ## Article 4-B -/

inductive Submodality | A | B
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 2 (vigor 1900-01-01). Autoconsumo mode: electricity beyond auxiliary services supplies the associated utilisation unit, heat goes to the cogerador or third parties. -/
def operatesInSelfConsumption (elecToAssociatedUnit thermalToSelfOrThirds : Bool) : Prop :=
  elecToAssociatedUnit = true ∧ thermalToSelfOrThirds = true

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 1 a) (vigor 1900-01-01). Submodality A: general modality, injection at most 20 MW, autoconsumo, surplus delivered to the CUR. -/
def submodalityAEligible (injectionKW : Nat) (selfConsumption : Prop) : Prop :=
  injectionKW ≤ 20000 ∧ selfConsumption

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 1 a) b) n.º 4 (vigor 1900-01-01). A producer eligible for A who does not want a CUR contract belongs to B; B otherwise covers sales to markets or bilateral contracts. -/
def submodalityOf (aEligible : Prop) [Decidable aEligible] (wantsCurContract : Bool) : Submodality :=
  if aEligible ∧ wantsCurContract = true then .A else .B

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 5 (vigor 1900-01-01). Monthly compensation of a
grid-connected self-consumption unit, through the last day of the 10 years after the operating
title. -/
def compensationDue (selfConsumptionOrAssociatedUnitConsumes connectedToRESP : Bool)
    (titulo hoje : Date) : Prop :=
  selfConsumptionOrAssociatedUnitConsumes = true ∧ connectedToRESP = true ∧
  titulo ≤ hoje ∧ hoje ≤ addMonths titulo 120

instance (a b : Bool) (titulo hoje : Date) : Decidable (compensationDue a b titulo hoje) := by
  unfold compensationDue
  infer_instance

example : compensationDue true true ⟨2016, 1, 10⟩ ⟨2026, 1, 10⟩ ∧
    ¬ compensationDue true true ⟨2016, 1, 10⟩ ⟨2026, 1, 11⟩ := by
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 4 (vigor 1900-01-01). Refusing the CUR contract places the producer in B. -/
theorem refuses_cur_goes_B (a : Prop) [Decidable a] : submodalityOf a false = .B := by
  unfold submodalityOf; simp

/-! ## Article 4-C -/

inductive VoltageLevel | MAT | AT | MT | BTE | BTNge | BTNlt
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 1 f) (vigor 1900-01-01). Normal low voltage level: BTN(>) when contracted power is at least 20,7 kVA (20 700 VA), BTN(<) below. -/
def btnLevel (contractedVA : Nat) : VoltageLevel := if contractedVA ≥ 20700 then .BTNge else .BTNlt

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 3 (vigor 1900-01-01). Kt in milli-percent from the
share of associated-unit cogeneration (submodality A plus B consuming in associated units) in the
SEN installed power: above 7,5 % gives 50 %; 5 % to 7,5 % gives 30 %; below 5 % gives 0, as does a
SEN with no installed power. -/
def ktMilliPct (assocKW totalKW : Nat) : Nat :=
  if totalKW = 0 then 0
  else if assocKW * 1000 > totalKW * 75 then 50000
  else if assocKW * 20 ≥ totalKW then 30000
  else 0

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 1 (vigor 1900-01-01). Compensation C = PCOG × VCIEG × Kt (kW × cents/kW × milli-percent, units of 10⁻⁵ cent). -/
def compensation (pKW : Nat) (vcieg : Int) (kt : Nat) : Int := scaled ((pKW : Int) * vcieg) (kt : Int)

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 4 (vigor 1900-01-01). The DGEG verification for `year`
is communicated to ERSE by 30 September of the previous year, passed from a Sunday or holiday. -/
def thresholdCommunicationOnTime (year : Nat) (d : Date) : Prop := d ≤ passaFim ⟨year - 1, 9, 30⟩

instance (y : Nat) (d : Date) : Decidable (thresholdCommunicationOnTime y d) := by
  unfold thresholdCommunicationOnTime; infer_instance

theorem kt_values (a t : Nat) : ktMilliPct a t = 0 ∨ ktMilliPct a t = 30000 ∨ ktMilliPct a t = 50000 := by
  unfold ktMilliPct
  repeat' split
  all_goals simp

/-- Kt always lies in the 0 % to 50 % range of art. 4-C n.º 1 d). -/
theorem kt_in_range (a t : Nat) : ktMilliPct a t ≤ 50000 := by
  unfold ktMilliPct
  repeat' split
  all_goals omega

theorem kt_monotone (a b t : Nat) (h : a ≤ b) : ktMilliPct a t ≤ ktMilliPct b t := by
  unfold ktMilliPct
  repeat' split
  all_goals omega

/-- Exactly 7,5 % and exactly 5 % both give 30 %: the three cases of n.º 3 leave no gap. -/
theorem kt_boundaries (t : Nat) (h : 0 < t) :
    ktMilliPct (3 * t) (40 * t) = 30000 ∧ ktMilliPct t (20 * t) = 30000 := by
  unfold ktMilliPct
  refine ⟨?_, ?_⟩
  all_goals repeat' split
  all_goals omega

example : ktMilliPct 0 0 = 0 ∧ thresholdCommunicationOnTime 2030 ⟨2029, 10, 1⟩ ∧
    ¬ thresholdCommunicationOnTime 2030 ⟨2029, 10, 2⟩ := by
  decide +kernel

theorem compensation_zero_kt (p : Nat) (v : Int) : compensation p v 0 = 0 := by
  unfold compensation scaled; simp

theorem compensation_le_half (p : Nat) (v : Int) (hv : 0 ≤ v) (kt : Nat) (hk : kt ≤ 50000) :
    compensation p v kt ≤ scaled ((p : Int) * v) 50000 := by
  unfold compensation scaled
  have : 0 ≤ (p : Int) * v := Int.mul_nonneg (by omega) hv
  exact Int.mul_le_mul_of_nonneg_left (by omega) this

/-! ## Article 5 -/

/-- Source: DL 23/2010 [decreto] art. 5 n.º 1 (vigor 2015-05-05). DGEG extends once by 60 months at the cogerador's request if there are primary energy savings and, when applicable, the premiums for the extension period were revised. -/
def extensionGranted (requested alreadyExtended savingsOk premiumsRevisedOrNA : Bool) : Bool :=
  requested && !alreadyExtended && savingsOk && premiumsRevisedOrNA

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 6 (vigor 1900-01-01). Supplementary extension of the special modality of at most three years for a qualifying non-substantial alteration. -/
def supplementaryExtensionMonths : Nat := 36

/-- Source: DL 23/2010 [decreto] art. 5 n.º 1 (vigor 2015-05-05). Maximum duration in months of the special modality: 120 + 60 + (art. 18-A n.º 6) 36. -/
def maxSpecialDuration : Nat := 120 + 60 + supplementaryExtensionMonths

theorem maxSpecialDuration_eq : maxSpecialDuration = 216 := by decide

theorem extension_only_once : extensionGranted true true true true = false := by decide

/-- Source: DL 23/2010 [decreto] art. 5 n.º 1 (vigor 2015-05-05), art. 18-A n.º 6. In force while
its conditions hold, through the last day of 120 months after the title (180 with the extension)
plus the supplementary months granted, 36 at most. -/
def specialModalityInForce (conditionsHold extended : Bool) (titulo hoje : Date)
    (suplementar : Nat) : Prop :=
  conditionsHold = true ∧ titulo ≤ hoje ∧ hoje ≤ addMonths titulo
    ((if extended then 120 + 60 else 120) + min suplementar supplementaryExtensionMonths)

instance (c e : Bool) (titulo hoje : Date) (s : Nat) :
    Decidable (specialModalityInForce c e titulo hoje s) := by
  unfold specialModalityInForce
  infer_instance

theorem addMonths_le_addMonths (t : Date) {j k : Nat} (h : j ≤ k) :
    addMonths t j ≤ addMonths t k := by
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · exact Nat.le_refl _
  have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := fun y m => by
    unfold Date.daysInMonth
    repeat' split
    all_goals omega
  have h1 := hd (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)
  have h2 := hd (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)
  show (addMonths t j).key ≤ (addMonths t k).key
  simp only [addMonths, Date.key]
  omega

theorem special_never_beyond_max (conditions extended : Bool) (titulo hoje : Date)
    (suplementar : Nat) (h : specialModalityInForce conditions extended titulo hoje suplementar) :
    hoje ≤ addMonths titulo maxSpecialDuration := by
  refine Nat.le_trans h.2.2 (addMonths_le_addMonths titulo ?_)
  unfold maxSpecialDuration supplementaryExtensionMonths
  split <;> omega

/-- Title of 10-1-2016: the 120 months end on 10-1-2026. Month 200 (10-9-2032) is inside the
extensions only with the supplementary one, which stops at 36 months. -/
example : specialModalityInForce true false ⟨2016, 1, 10⟩ ⟨2026, 1, 10⟩ 0 ∧
    ¬ specialModalityInForce true false ⟨2016, 1, 10⟩ ⟨2026, 1, 11⟩ 0 ∧
    specialModalityInForce true true ⟨2016, 1, 10⟩ ⟨2032, 9, 10⟩ 36 ∧
    ¬ specialModalityInForce true true ⟨2016, 1, 10⟩ ⟨2032, 9, 10⟩ 0 ∧
    ¬ specialModalityInForce true true ⟨2016, 1, 10⟩ ⟨2034, 1, 11⟩ 100 := by
  decide +kernel

/-! ## Article 5-A -/

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 2 a), c) (vigor 1900-01-01). CUR contract terms: the
initial term, from `inicio` to `fim`, is at most 10 years; invoicing is at most every two months. -/
def curContractTermsOk (inicio fim : Date) (billingMonths : Nat) : Prop :=
  fim ≤ addMonths inicio 120 ∧ billingMonths ≤ 2

/-- Ten years and fifteen days are more than ten years. -/
example : ¬ curContractTermsOk ⟨2020, 1, 10⟩ ⟨2030, 1, 25⟩ 2 ∧
    curContractTermsOk ⟨2020, 1, 10⟩ ⟨2030, 1, 10⟩ 2 := by
  unfold curContractTermsOk
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 2 a) (vigor 1900-01-01). An opposition to renewal is effective only if made in writing at least 60 days before the end. -/
def oppositionEffective (inWriting : Bool) (daysBeforeEnd : Nat) : Prop := inWriting = true ∧ daysBeforeEnd ≥ 60

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 3 4 (vigor 1900-01-01). The CUR must oppose renewal when DGEG, by a reasoned dispatch homologated by the minister, determines non-renewal. -/
def curMustOppose (dispatchReasoned homologated : Bool) : Prop := dispatchReasoned = true ∧ homologated = true

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 2 3 (vigor 1900-01-01). The contract renews for 5 years unless an effective opposition, a mandatory CUR opposition or another cause of extinction occurs. -/
def contractRenews (partyOppositionEffective : Prop) (mandatoryCurOpposition : Prop) (otherExtinction : Bool) : Prop :=
  ¬ partyOppositionEffective ∧ ¬ mandatoryCurOpposition ∧ otherExtinction = false

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 1 (vigor 1900-01-01). On request the CUR must contract the purchase of the surplus once art. 4-B n.º 3 is met. -/
def curMustContract (producerRequests requirementsMet : Bool) : Prop := producerRequests = true ∧ requirementsMet = true

theorem late_opposition_ineffective : ¬ oppositionEffective true 59 := by
  unfold oppositionEffective; omega

/-! ## Article 6 -/

/-- Source: DL 23/2010 [decreto] art. 6 n.º 1 2 (vigor 2015-05-05). From special to general at any time if the destination submodality requirements are met. -/
def canSwitchToGeneral (inSpecial meetsDestinationRequirements : Bool) : Prop :=
  inSpecial = true ∧ meetsDestinationRequirements = true

/-- Source: DL 23/2010 [decreto] art. 6 n.º 2 (vigor 2015-05-05). Return to the modality of origin only after at least two years (24 months) in the general modality. -/
def canReturnToSpecial (monthsInGeneral : Nat) : Prop := monthsInGeneral ≥ 24

/-- Source: DL 23/2010 [decreto] art. 6 n.º 5 6 (vigor 2015-05-05). A change does not suspend running terms; the art. 5 CUR contract is suspended and a new art. 5-A contract is required when moving from special to submodality A. -/
def newCurContractRequired (fromSpecial toSubmodalityA : Bool) : Prop := fromSpecial = true ∧ toSubmodalityA = true

theorem no_return_before_two_years (m : Nat) (h : m < 24) : ¬ canReturnToSpecial m := by
  unfold canReturnToSpecial; omega

/-! ## Article 9 -/

inductive Licensor | minister | directorGeral
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 9 n.º 1 (vigor 2015-05-05). Competence for control titles: minister above 10 MW, director-general of DGEG at 10 MW or less. -/
def licensor (installedKW : Nat) : Licensor := if installedKW > 10000 then .minister else .directorGeral

theorem licensor_boundary : licensor 10000 = .directorGeral ∧ licensor 10001 = .minister := by decide

/-! ## Article 10 -/

/-- Source: DL 23/2010 [decreto] art. 10 n.º 2 (vigor 2015-05-05). Connection conditions exist: the
general modality needs a favourable operator opinion issued in the 6 months before the application;
the special one needs DGEG's allocation of injection power. -/
def connectionConditionsExist (special opinionFavourable : Bool) (parecer pedido : Date)
    (injectionAllocated : Bool) : Prop :=
  if special then injectionAllocated = true
  else opinionFavourable = true ∧ mesesAntes pedido 6 ≤ parecer ∧ parecer ≤ pedido

instance (s f : Bool) (parecer pedido : Date) (a : Bool) :
    Decidable (connectionConditionsExist s f parecer pedido a) := by
  unfold connectionConditionsExist
  infer_instance

example : ¬ connectionConditionsExist false true ⟨2026, 1, 5⟩ ⟨2026, 7, 25⟩ false ∧
    connectionConditionsExist false true ⟨2026, 1, 25⟩ ⟨2026, 7, 25⟩ false := by
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 10 n.º 3 (vigor 2015-05-05). Receiving capacity is inadequate when injected power exceeds capacity at the connection point, unless the network can be reinforced and the cogerador bears the cost. -/
def receptionInadequate (injectedKW capacityKW : Nat) (reinforcementPossibleAndPaid : Bool) : Prop :=
  injectedKW > capacityKW ∧ reinforcementPossibleAndPaid = false

/-- Source: DL 23/2010 [decreto] art. 10 n.º 1 (vigor 2015-05-05). A control title may be granted only if all listed requirements hold; d) applies to installations with total thermal power above 20 MW. -/
def titleRequirementsMet (connected : Bool) (connectionOk gridSafetyOk landUseOk : Bool)
    (thermalKW : Nat) (costBenefitFavourable : Bool) (savingsHeatEfficiencyOk : Bool) : Prop :=
  (connected = true → connectionOk = true) ∧ gridSafetyOk = true ∧ landUseOk = true ∧
  (thermalKW > 20000 → costBenefitFavourable = true) ∧ savingsHeatEfficiencyOk = true

inductive GridOperator | RNT | RND
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 10 n.º 4 (vigor 2015-05-05). Opinion issued by the transmission operator above 50 MW electric, by the distribution operator otherwise. -/
def opinionOperator (electricKW : Nat) : GridOperator := if electricKW > 50000 then .RNT else .RND

/-- Source: DL 23/2010 [decreto] art. 10 n.º 5 (vigor 2015-05-05). Opinion delivered on `x`, by the
last of 44 working days after the request, or of 88 when the other interconnected operator must be
consulted; the day of `fimDiasUteis`, compared as a day number. -/
def opinionOnTime10 (pedido x : Date) (consultsOtherOperator : Bool) : Bool :=
  decide (x.toDays ≤
    cpaEnd calendario false pedido.toDays (if consultsOtherOperator then 88 else 44))

/-- Source: DL 23/2010 [decreto] art. 10 n.º 6 (vigor 2015-05-05). Priority in obtaining connection: fuel emission coefficient not above that of natural gas. -/
def hasConnectionPriority (fuelEmissionCoeff gasCoeff : Nat) : Prop := fuelEmissionCoeff ≤ gasCoeff

/-! ## Article 14 -/

/-- Source: DL 23/2010 [decreto] art. 14 n.º 4 (vigor 2015-05-05). Network information given on `x`,
within 40 days of the request, or 90 when another operator must be consulted; the end passes from a
Sunday or holiday. -/
def infoOnTime14 (pedido x : Date) (consultsOtherOperator : Bool) : Bool :=
  decide (x ≤ fimDoPrazo pedido (if consultsOtherOperator then 90 else 40))

/-- Source: DL 23/2010 [decreto] art. 14 n.º 4 (vigor 2015-05-05). Information provided by the transmission operator above 50 MW electric, by the distribution operator otherwise. -/
def infoOperator14 (electricKW : Nat) : GridOperator := opinionOperator electricKW

/-- Items of the application. Each field says whether the element is present. -/
structure Application where
  identification : Bool
  connectionInfoOrInjectionNotice : Bool
  projectAndAnexoIV : Bool
  savingsDemonstration : Bool
  costBenefit : Bool
  renewableShare : Bool
  heatUseProof : Bool
  schedule : Bool
  environmentalDecision : Bool
  urbanisticProject : Bool

/-- Source: DL 23/2010 [decreto] art. 14 n.º 2 (vigor 2015-05-05). The application is fully instructed: all elements, with the cost-benefit when thermal power exceeds 20 MW, renewable share when applicable, environmental decision when legally required and the urban project when an urban operation is involved. -/
def applicationComplete (a : Application) (thermalKW : Nat) (renewableApplies envRequired urbanOperation connectsToRESP : Bool) : Prop :=
  a.identification = true ∧ (connectsToRESP = true → a.connectionInfoOrInjectionNotice = true) ∧
  a.projectAndAnexoIV = true ∧ a.savingsDemonstration = true ∧
  (thermalKW > 20000 → a.costBenefit = true) ∧ (renewableApplies = true → a.renewableShare = true) ∧
  a.heatUseProof = true ∧ a.schedule = true ∧ (envRequired = true → a.environmentalDecision = true) ∧
  (urbanOperation = true → a.urbanisticProject = true)

/-- Source: DL 23/2010 [decreto] art. 14 n.º 3 (vigor 2015-05-05). When an urban operation is involved the building permit cannot issue before the production license. -/
def permitMayIssue (urbanOperation licenseIssued : Bool) : Prop := urbanOperation = true → licenseIssued = true

/-- Whoever delivers within 40 consecutive days of the request is also on time under art. 10 n.º 5,
whether or not the other operator is consulted. -/
theorem forty_days_within_art10 (pedido x : Date) (consults : Bool)
    (h : x.toDays ≤ pedido.toDays + 40) : opinionOnTime10 pedido x consults = true := by
  have hn : 40 ≤ (if consults then 88 else 44) := by split <;> omega
  have := cpa_ge_cont calendario pedido.toDays (if consults then 88 else 44)
  simp only [opinionOnTime10, decide_eq_true_eq]
  omega

/-- Asked on 2-3-2026, the information is due on Saturday, 11-4; the opinion of art. 10 is still in
time on 13-4. -/
example : infoOnTime14 ⟨2026, 3, 2⟩ ⟨2026, 4, 11⟩ false = true ∧
    infoOnTime14 ⟨2026, 3, 2⟩ ⟨2026, 4, 13⟩ false = false ∧
    opinionOnTime10 ⟨2026, 3, 2⟩ ⟨2026, 4, 13⟩ false = true := by
  decide +kernel

/-! ## Article 15 -/

/-- Source: DL 23/2010 [decreto] art. 15 n.º 1 (vigor 1900-01-01). DGEG checks conformity, on `x`,
within 20 working days of receipt. -/
def conformityCheckOnTime (recepcao x : Date) : Bool := decide (x ≤ fimDiasUteis recepcao 20)

/-- Source: DL 23/2010 [decreto] art. 15 n.º 1 2 (vigor 1900-01-01). On `hoje`, the application is
refused: the last of the 10 working days after DGEG's request for elements has passed and they were
not supplied by it. -/
def rejectedForMissingElements (pedidoElementos hoje : Date) (entrega : Option Date) : Bool :=
  emFalta (fimDiasUteis pedidoElementos 10) hoje entrega

/-- Source: DL 23/2010 [decreto] art. 15 n.º 3 4 (vigor 1900-01-01). The operator's opinion, given
on `x`, is due within 20 working days of DGEG's request. -/
def operatorOpinionOnTime (pedido x : Date) : Bool := decide (x ≤ fimDiasUteis pedido 20)

theorem act_on_last_day_not_missing (limite hoje : Date) :
    emFalta limite hoje (some limite) = false := by
  have h : limite ≤ limite := Nat.le_refl _
  simp [emFalta, h]

theorem day10_supplement_in_time (pedidoElementos hoje : Date) :
    rejectedForMissingElements pedidoElementos hoje
      (some (fimDiasUteis pedidoElementos 10)) = false :=
  act_on_last_day_not_missing _ hoje

/-- From Monday, 2-3-2026: the elements by 16-3, the check and the opinion by 30-3. -/
example : [16, 17].map (fun d => rejectedForMissingElements ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none) =
      [false, true] ∧
    [30, 31].map (fun d => conformityCheckOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [30, 31].map (fun d => operatorOpinionOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-! ## Article 16 -/

/-- Source: DL 23/2010 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The licensor decides (or drafts a
decision), on `x`, within 30 working days of concluding the procedure. -/
def decisionOnTime (conclusao x : Date) : Bool := decide (x ≤ fimDiasUteis conclusao 30)

/-- Good Friday, 3-4-2026, is not counted. -/
example : [14, 15].map (fun d => decisionOnTime ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A favourable or conditionally favourable final decision grants the license. -/
def licenseGranted (favourable conditionallyFavourable : Bool) : Prop := favourable = true ∨ conditionallyFavourable = true

/-- Source: DL 23/2010 [decreto] art. 16 n.º 5 6 (vigor 1900-01-01). Start-of-operation deadline in months after the grant: the period fixed in the license (at most 36), plus up to two 12-month extensions. -/
def startDeadlineMonths (fixed : Nat) (extensions : Nat) : Nat := fixed + 12 * extensions

/-- Source: DL 23/2010 [decreto] art. 16 n.º 5 6 (vigor 1900-01-01). Valid parameters: fixed period at most 36 months and at most two extensions, only if the impossibility is not imputable to the cogerador. -/
def startParametersValid (fixed extensions : Nat) (notImputable : Bool) : Prop :=
  fixed ≤ 36 ∧ extensions ≤ 2 ∧ (extensions > 0 → notImputable = true)

/-- Source: DL 23/2010 [decreto] art. 16 n.º 7 (vigor 1900-01-01). On `hoje`, the license has
lapsed: the last day of the start period has passed and operation had not started by it (`inicio`,
if it ever started). -/
def licenseLapses (atribuicao : Date) (fixed extensions : Nat) (inicio : Option Date)
    (hoje : Date) : Bool :=
  emFalta (passaFim (addMonths atribuicao (startDeadlineMonths fixed extensions))) hoje inicio

/-- Granted on 5-1-2023 for 36 months: a start on 25-1-2026 is late. Granted a day earlier, the
period ends on Sunday, 4-1-2026, and passes to Monday. -/
example : licenseLapses ⟨2023, 1, 5⟩ 36 0 (some ⟨2026, 1, 25⟩) ⟨2026, 2, 1⟩ = true ∧
    [5, 6].map (fun d => licenseLapses ⟨2023, 1, 5⟩ 36 0 none ⟨2026, 1, d⟩) = [false, true] ∧
    licenseLapses ⟨2023, 1, 4⟩ 36 0 (some ⟨2026, 1, 5⟩) ⟨2026, 2, 1⟩ = false := by
  decide +kernel

theorem start_deadline_max (f e : Nat) (h : startParametersValid f e true) : startDeadlineMonths f e ≤ 60 := by
  unfold startParametersValid at h; unfold startDeadlineMonths; omega

/-! ## Article 18 -/

/-- Source: DL 23/2010 [decreto] art. 18 n.º 1 b) (vigor 2015-05-05). Opting for the special modality excludes the general one, except for supplies to clients directly connected to the installation. -/
def generalSupplyAllowed (inSpecial directlyConnectedClient : Bool) : Prop := inSpecial = false ∨ directlyConnectedClient = true

/-- Source: DL 23/2010 [decreto] art. 18 n.º 2 (vigor 2015-05-05). Duty to tell the grid manager the next-day injection regime applies above 10 MW connection power when supply is neither in organised markets nor bilateral. -/
def mustAnnounceRegime (connectionKW : Nat) (organisedMarketOrBilateral : Bool) : Prop :=
  connectionKW > 10000 ∧ organisedMarketOrBilateral = false

/-- Source: DL 23/2010 [decreto] art. 18 n.º 2 (vigor 2015-05-05). The announcement is at least 36 hours before the start of the day. -/
def announcementOnTime (hoursBeforeDayStart : Nat) : Prop := hoursBeforeDayStart ≥ 36

/-- Source: DL 23/2010 [decreto] art. 18 n.º 3 (vigor 2015-05-05). Market participation needs market-agent status or representation by a market agent. -/
def mayParticipateInMarkets (isMarketAgent representedByAgent : Bool) : Prop := isMarketAgent = true ∨ representedByAgent = true

/-! ## Article 18-A -/

inductive ChangeKind
  | powerIncrease (increaseKW titleKW : Nat)
  | zoneChangeOther (relocatesExisting neededForClientLoss : Bool)
  | conversionHighEfficiency (renewableOrGas substantialRenewal : Bool)
  | minorTechnical
  | other

inductive Treatment | authorization | priorCommunication | newControlProcedure
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 1 2 3 (vigor 1900-01-01). Authorization for a) to c);
prior communication for d); a new control procedure for the rest, a substantial renewal included. A
reinforcement within 20 % that takes the injection above 20 MW is authorised, but the installation
no longer meets art. 4 n.º 1 b) i), which a) leaves untouched. -/
def treatment (c : ChangeKind) : Treatment :=
  match c with
  | .powerIncrease inc title => if inc * 100 ≤ 20 * title then .authorization else .newControlProcedure
  | .zoneChangeOther reloc lost => if reloc = false ∨ lost = true then .authorization else .newControlProcedure
  | .conversionHighEfficiency renewOrGas subst => if renewOrGas = true ∧ subst = false then .authorization else .newControlProcedure
  | .minorTechnical => .priorCommunication
  | .other => .newControlProcedure

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 5 (vigor 1900-01-01). Premiums are due from the month after the authorised alteration enters operation (month index of entry plus one). -/
def premiumStartMonth (entryMonth : Nat) : Nat := entryMonth + 1

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 6 (vigor 1900-01-01). An authorised, non-substantial
alteration that raises global efficiency and costs more than 25 % of a new comparable unit allows a
request for a supplementary extension. -/
def supplementaryExtensionAvailable (c : ChangeKind) (cost newUnitCost : Nat)
    (efficiencyIncreases : Bool) : Prop :=
  treatment c = .authorization ∧ ¬ isSubstantialRenewal cost newUnitCost ∧
  4 * cost > newUnitCost ∧ efficiencyIncreases = true

instance (c : ChangeKind) (cost newUnitCost : Nat) (e : Bool) :
    Decidable (supplementaryExtensionAvailable c cost newUnitCost e) := by
  unfold supplementaryExtensionAvailable isSubstantialRenewal
  infer_instance

/-- A reinforcement of 15 %: it qualifies at 40 % of the cost of a new unit, not at 90 %. -/
example : supplementaryExtensionAvailable (.powerIncrease 15 100) 40 100 true ∧
    ¬ supplementaryExtensionAvailable (.powerIncrease 15 100) 90 100 true ∧
    ¬ supplementaryExtensionAvailable .minorTechnical 40 100 true := by
  decide +kernel

theorem power_increase_limit_inclusive :
    treatment (.powerIncrease 20 100) = .authorization ∧ treatment (.powerIncrease 21 100) = .newControlProcedure := by
  decide

/-! ## Article 19 -/

/-- Source: DL 23/2010 [decreto] art. 19 n.º 3 (vigor 2015-05-05). Above 20 MW electric the transmission of the license follows the ordinary-regime rules of DL 172/2006. -/
def transmissionUnderOrdinaryRegime (electricKW : Nat) : Prop := electricKW > 20000

/-- Source: DL 23/2010 [decreto] art. 19 n.º 1 2 (vigor 2015-05-05). Transmission is communicated electronically to DGEG with the contract, effective date and full identification of the transferee. -/
def transmissionCommunicationComplete (electronic contractCopy effectiveDate transfereeId : Bool) : Prop :=
  electronic = true ∧ contractCopy = true ∧ effectiveDate = true ∧ transfereeId = true

/-! ## Article 19-B -/

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 12 (vigor 1900-01-01). Requirements are lost when combined production of electricity and useful heat with primary energy savings ceases. -/
def losesQualification (combinedProduction : Bool) (usefulHeatKWh : Nat) (savingsMilliPct : Int) : Prop :=
  ¬ (combinedProduction = true ∧ usefulHeatKWh > 0 ∧ savingsMilliPct > 0)

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 1 (vigor 1900-01-01). A period fixed by DGEG is valid
only between 3 and 8 months. -/
def fixedPeriodValid (k : Nat) : Prop := 3 ≤ k ∧ k ≤ 8

instance (k : Nat) : Decidable (fixedPeriodValid k) := by
  unfold fixedPeriodValid
  infer_instance

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 1 (vigor 1900-01-01). Restoration period in months:
the one validly fixed by DGEG, not extendable, or else 6. -/
def restorationPeriod : Option Nat → Nat
  | some k => if fixedPeriodValid k then k else 6
  | none => 6

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 3 (vigor 1900-01-01). On `hoje`, DGEG promotes a new
audit: more than three months since the notification and neither a conversion request
(`convolacao`) nor an auditor's report (`relatorio`) filed. -/
def newAuditPromoted (notificacao hoje : Date) (convolacao relatorio : Option Date) : Bool :=
  decide (addMonths notificacao 3 < hoje) && !(convolacao.any fun d => decide (d ≤ hoje)) &&
    !(relatorio.any fun d => decide (d ≤ hoje))

/-- Notified on 10-3-2026: not on the holiday of 10-6, the last day; from 11-6. -/
example : [10, 11].map (fun d => newAuditPromoted ⟨2026, 3, 10⟩ ⟨2026, 6, d⟩ none none) =
      [false, true] ∧
    newAuditPromoted ⟨2026, 3, 10⟩ ⟨2026, 6, 11⟩ (some ⟨2026, 6, 11⟩) none = false := by
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 4 5 (vigor 1900-01-01). On `hoje`, disqualification
is declared: non-compliance persists and the cogerador has pronounced (`pronuncia`), or the five
working days after being called to do so (`notificacao`) have passed. -/
def disqualificationDeclared (stillNonCompliant : Bool) (notificacao hoje : Date)
    (pronuncia : Option Date) : Bool :=
  stillNonCompliant && ((pronuncia.any fun d => decide (d ≤ hoje)) ||
    decide (fimDiasUteis notificacao 5 < hoje))

/-- Called on 2-3-2026: with no answer, only after 9-3; having answered on 4-3, that day. -/
example : [9, 10].map (fun d => disqualificationDeclared true ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none) =
      [false, true] ∧
    disqualificationDeclared true ⟨2026, 3, 2⟩ ⟨2026, 3, 4⟩ (some ⟨2026, 3, 4⟩) = true := by
  decide +kernel

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 5 (vigor 1900-01-01). Notification of the declaration within 24 hours. -/
def disqualificationNotifiedOnTime (hours : Nat) : Prop := hours ≤ 24

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 6 7 8 10 (vigor 1900-01-01). Payment in the loss
period, in hundredths of a cent: 75 % of the tariff to who reported and is taking measures; the art.
24 DL 153/2014 value if found by audit; otherwise nothing, the tariff being suspended (n.º 6), as
for who reports and takes no measures. -/
def paymentDuringLoss (tarifa valor : Nat) (reportedWithMeasures foundByAudit : Bool) : Nat :=
  if reportedWithMeasures then 75 * tarifa else if foundByAudit then 100 * valor else 0

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 8 (vigor 1900-01-01). The withheld 25 %, in
hundredths of a cent, paid the month after the requirements are shown to be recovered within the
period. -/
def withheldPaid (tarifa : Nat) (recoveredInTime : Bool) : Nat :=
  if recoveredInTime then 25 * tarifa else 0

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 9 (vigor 1900-01-01). If not restored in time the
cogerador returns the received tariff minus the art. 24 DL 153/2014 value, truncated at zero, in
hundredths of a cent. -/
def refundToCur (tarifa valor : Nat) : Nat := 75 * tarifa - 100 * valor

theorem restoration_period_range (fixed : Option Nat) :
    3 ≤ restorationPeriod fixed ∧ restorationPeriod fixed ≤ 8 := by
  cases fixed with
  | none => decide
  | some k =>
    simp only [restorationPeriod, fixedPeriodValid]
    split <;> omega

/-- A cogerador who reports and recovers in time ends up with the full tariff. -/
theorem recovered_gets_full_tariff (tarifa valor : Nat) :
    paymentDuringLoss tarifa valor true false + withheldPaid tarifa true = 100 * tarifa := by
  simp [paymentDuringLoss, withheldPaid]
  omega

/-- Reported but not restored: net amount kept is capped by the value. -/
theorem unrestored_nets_min (tarifa valor : Nat) :
    paymentDuringLoss tarifa valor true false - refundToCur tarifa valor =
      min (75 * tarifa) (100 * valor) := by
  simp [paymentDuringLoss, refundToCur]
  omega

example : restorationPeriod (some 12) = 6 ∧ paymentDuringLoss 1 0 true false = 75 ∧
    withheldPaid 1 true = 25 := by
  decide

/-! ## Article 24 -/

/-- Source: DL 23/2010 [decreto] art. 24 n.º 2 (vigor 1900-01-01). EEGO audits at least one third of installations a year, so that all are audited every three years. -/
def annualAuditsSufficient (audits installations : Nat) : Prop := 3 * audits ≥ installations

/-- Source: DL 23/2010 [decreto] art. 24 n.º 4 (vigor 1900-01-01). The cogerador must inform the EEGO when, in a quarter, the primary savings differ from the last audit by more than five percentage points. -/
def mustInformEEGO (savingsNowMilliPct savingsAuditMilliPct : Int) : Prop :=
  (savingsNowMilliPct - savingsAuditMilliPct).natAbs > 5000

/-- Source: DL 23/2010 [decreto] art. 24 n.º 3 (vigor 1900-01-01). In a year without audit the guarantee may be issued on licensing data or the last audit data. -/
def originGuaranteeBasisAllowed (auditedThisYear usesLicensingOrLastAuditData : Bool) : Prop :=
  auditedThisYear = true ∨ usesLicensingOrLastAuditData = true

/-- Source: DL 23/2010 [decreto] art. 24 n.º 5 (vigor 1900-01-01). The procedures manual, ready on
`x`, is due within 90 days of the EEGO starting functions (`inicio`). -/
def manualOnTime (inicio x : Date) : Bool := decide (x ≤ fimDoPrazo inicio 90)

/-- The 90 days after 2-3-2026 end on Sunday, 31-5, and pass to 1-6. -/
example : manualOnTime ⟨2026, 3, 2⟩ ⟨2026, 6, 1⟩ = true ∧
    manualOnTime ⟨2026, 3, 2⟩ ⟨2026, 6, 2⟩ = false := by
  decide +kernel

theorem five_points_strict : ¬ mustInformEEGO 15000 10000 ∧ mustInformEEGO 15001 10000 := by
  unfold mustInformEEGO; decide

/-! ## Articles 26 and 27 -/

/-- Source: DL 23/2010 [decreto] art. 26 n.º 1 (vigor 2015-05-05). DGEG concludes the high-efficiency potential assessment by 31 October 2015. -/
def assessmentOnTime (d : Date) : Prop := d ≤ ⟨2015, 10, 31⟩

/-- Source: DL 23/2010 [decreto] art. 26 n.º 6 (vigor 2015-05-05). The assessment report is sent to the European Commission by 31 December 2015. -/
def reportToCommissionOnTime (d : Date) : Prop := d ≤ ⟨2015, 12, 31⟩

/-- Source: DL 23/2010 [decreto] art. 26 n.º 4 5 (vigor 2015-05-05). If benefits exceed costs the minister promotes measures; otherwise measures may include exempting from the cost-benefit analysis. -/
def mustPromoteMeasures (benefits costs : Nat) : Prop := benefits > costs

/-- Source: DL 23/2010 [decreto] art. 27 n.º 3 (vigor 2015-05-05). The EEGO annual report on year
`y` is due by 30 April of year `y + 1`, passed from a Sunday or holiday. -/
def eegoReportOnTime (y : Nat) (d : Date) : Prop := d ≤ passaFim ⟨y + 1, 4, 30⟩

instance (d : Date) : Decidable (assessmentOnTime d) := by unfold assessmentOnTime; infer_instance
instance (d : Date) : Decidable (reportToCommissionOnTime d) := by unfold reportToCommissionOnTime; infer_instance
instance (y : Nat) (d : Date) : Decidable (eegoReportOnTime y d) := by unfold eegoReportOnTime; infer_instance

theorem assessment_precedes_report : ∀ d : Date, assessmentOnTime d → reportToCommissionOnTime d := by
  intro d h; unfold assessmentOnTime reportToCommissionOnTime at *
  show d.key ≤ _; have : d.key ≤ (Date.mk 2015 10 31).key := h
  simp [Date.key] at *; omega

/-- The report on 2022: 30-4-2023 is a Sunday and 1-5 a holiday. -/
example : eegoReportOnTime 2022 ⟨2023, 5, 2⟩ ∧ ¬ eegoReportOnTime 2022 ⟨2023, 5, 3⟩ := by
  decide +kernel

end Law.Acts.DL_23_2010.P011
