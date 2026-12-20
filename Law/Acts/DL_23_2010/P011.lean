import Law.Common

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
* Powers are `Nat` kW (1 MW = 1000 kW), months/days/hours are `Nat`, percentages are milli-percent (`Rate`, 1 % = 1000)
  or cross-multiplied integers; no rounding is stated by the statute so none is applied.
* Judgment facts ("procura economicamente justificável", "motivo", opinions, fundamentação) are `Bool`/`Nat` inputs.
* 2-A e): "pelo menos 10 %" is non-strict; for pequena dimensão/microcogeração any positive saving is enough ("de que
  resulte uma poupança"), read as strictly positive. d) "cogeração eficiente" is the positive-saving case that is not e).
* 2-A a) calor útil is read as the thermal energy minus auxiliary consumption, capped by the justified demand.
* 4 n.º 1: the special modality is available to installations meeting both requirements; whether the cogerador opts
  for it is an input (art. 18 n.º 1 b) speaks of "regime de opção"). Otherwise the general modality applies.
* 4-B n.º 5: "primeiros 10 anos" is read as strictly fewer than 120 months after the title.
* 4-C: the formula is C = P × V × Kt with Kt in milli-percent, so the result is in units of 10⁻⁵ cent (`Law.scaled`).
  VCIEG (n.º 2) is taken as an input: the DB text of its formula is garbled (summation signs lost, constants "13" and
  "4.50012" unreadable as to meaning), so the expression is not encoded. Kt thresholds: > 7,5 % gives 50 %; 5 % to 7,5 %
  both inclusive gives 30 %; < 5 % gives 0, so there is no gap (`kt_boundaries`).
* 5: "120 meses" means the regime runs while fewer than 120 months have elapsed since the title; the extension is
  60 months; art. 18-A n.º 6 adds at most 36 months (`maxSpecialDuration`).
* 5-A n.º 2 a): an opposition to renewal is effective only if made in writing at least 60 days before the end of the
  term; n.º 3 makes the CUR's opposition mandatory when DGEG's reasoned dispatch is homologated.
* 6: "pelo menos dois anos" is read as at least 24 months.
* 10 n.º 2 a): the favourable opinion must be at most 6 months old at the application.
* 15 n.º 1/2: the 10 days run from the request and a supplement delivered on day 10 is in time.
* 16 n.º 5-7: a license start period of at most 36 months, plus up to two extensions of 12 months each.
* 18-A n.º 1 a): the 20 % limit is inclusive ("até ao limite"). b): the exception "exceto quando ... perda de cliente"
  is read as making the zone change an ordinary alteration also when it involves relocation.
* 19-B n.º 7-10: payments are modelled per tariff amount `T` and art. 24 DL 153/2014 value `V` (inputs); n.º 9 "a
  diferença" is read as received minus V truncated at zero.
* 24 n.º 2: "um terço" is read as at least ceil(N/3) audits (3 × audits ≥ N); n.º 4 "mais de cinco pontos
  percentuais" is strict on the absolute change.

## Findings
* Art. 14 n.º 4 has a wrong cross-reference: it speaks of «A informação referida na primeira parte
  da alínea b) do número anterior», but the number before is n.º 3, which has no alíneas. The
  information is the one of n.º 2 b).

## Notes (not findings)
* `art14_n4_stricter_than_art10_n5`: the network operator has «40 dias, ou de 90 dias» for the
  information of art. 14 n.º 4 and «44 dias úteis, ou de 88 dias úteis» for the opinion of art. 10
  n.º 5. The two deadlines would conflict only if the information of art. 14 n.º 2 b) («Informação
  sobre a existência de capacidade de receção e as condições de ligação à rede») and the «parecer
  favorável» of art. 10 n.º 2 a) were the same document. Read as different documents, each has its
  own deadline, so this part is not a finding.

## Left out
2-A: definitions without a decidable condition (b, c, g to i, k, l, n to q, s); 4 n.º 2-3 (portaria), 4-B n.º 3-4, 6
(commercial prices by contract), 5 n.º 1 prémios review (Bool only), 6 n.º 4 (portaria), 9 n.º 3, 14 n.º 5, 16 n.º 1
audiência prévia, 16 n.º 3-4 (reasons and publicity), 18-A n.º 3 portaria, 19-B n.º 2, 11 (term keeps running: no decidable condition), 5 notifications as events,
24 n.º 1, 5 content of competences, 26 n.º 2-3 (content of the study), 27 n.º 1-2.
-/

namespace Law.Acts.DL_23_2010.P011

open Law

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

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 5 (vigor 1900-01-01). Fixed monthly compensation is due by grid-connected self-consumption units in the first 10 years (fewer than 120 months) after the operating title. -/
def compensationDue (selfConsumptionOrAssociatedUnitConsumes connectedToRESP : Bool) (monthsSinceTitle : Nat) : Prop :=
  selfConsumptionOrAssociatedUnitConsumes = true ∧ connectedToRESP = true ∧ monthsSinceTitle < 120

instance (a b : Bool) (m : Nat) : Decidable (compensationDue a b m) := by unfold compensationDue; infer_instance

/-- Source: DL 23/2010 [decreto] art. 4-B n.º 4 (vigor 1900-01-01). Refusing the CUR contract places the producer in B. -/
theorem refuses_cur_goes_B (a : Prop) [Decidable a] : submodalityOf a false = .B := by
  unfold submodalityOf; simp

/-! ## Article 4-C -/

inductive VoltageLevel | MAT | AT | MT | BTE | BTNge | BTNlt
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 1 f) (vigor 1900-01-01). Normal low voltage level: BTN(>) when contracted power is at least 20,7 kVA (20 700 VA), BTN(<) below. -/
def btnLevel (contractedVA : Nat) : VoltageLevel := if contractedVA ≥ 20700 then .BTNge else .BTNlt

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 3 (vigor 1900-01-01). Kt in milli-percent from the share of associated-unit cogeneration (submodality A plus B consuming in associated units) in the SEN installed power: above 7,5 % gives 50 %; 5 % to 7,5 % gives 30 %; below 5 % gives 0. -/
def ktMilliPct (assocKW totalKW : Nat) : Nat :=
  if assocKW * 1000 > totalKW * 75 then 50000
  else if assocKW * 20 ≥ totalKW then 30000
  else 0

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 1 (vigor 1900-01-01). Compensation C = PCOG × VCIEG × Kt (kW × cents/kW × milli-percent, units of 10⁻⁵ cent). -/
def compensation (pKW : Nat) (vcieg : Int) (kt : Nat) : Int := scaled ((pKW : Int) * vcieg) (kt : Int)

/-- Source: DL 23/2010 [decreto] art. 4-C n.º 4 (vigor 1900-01-01). The DGEG verification for year `year` is communicated to ERSE by 30 September of the previous year. -/
def thresholdCommunicationOnTime (year : Nat) (d : Date) : Prop := d ≤ ⟨year - 1, 9, 30⟩

instance (y : Nat) (d : Date) : Decidable (thresholdCommunicationOnTime y d) := by
  unfold thresholdCommunicationOnTime; infer_instance

theorem kt_values (a t : Nat) : ktMilliPct a t = 0 ∨ ktMilliPct a t = 30000 ∨ ktMilliPct a t = 50000 := by
  unfold ktMilliPct; split <;> (try split) <;> simp

/-- Kt always lies in the 0 % to 50 % range of art. 4-C n.º 1 d). -/
theorem kt_in_range (a t : Nat) : ktMilliPct a t ≤ 50000 := by
  unfold ktMilliPct; split <;> (try split) <;> omega

theorem kt_monotone (a b t : Nat) (h : a ≤ b) : ktMilliPct a t ≤ ktMilliPct b t := by
  unfold ktMilliPct
  split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Exactly 7,5 % and exactly 5 % both give 30 %: the three cases of n.º 3 leave no gap. -/
theorem kt_boundaries (t : Nat) (h : 0 < t) :
    ktMilliPct (3 * t) (40 * t) = 30000 ∧ ktMilliPct t (20 * t) = 30000 := by
  unfold ktMilliPct
  refine ⟨?_, ?_⟩ <;> (split <;> (try split) <;> omega)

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

/-- Source: DL 23/2010 [decreto] art. 5 n.º 1 (vigor 2015-05-05). Special modality in force while its conditions hold and fewer than 120 months (180 with the extension) have elapsed since the title. -/
def specialModalityInForce (conditionsHold : Bool) (extended : Bool) (monthsSinceTitle : Nat) : Prop :=
  conditionsHold = true ∧ monthsSinceTitle < (if extended then 120 + 60 else 120)

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 6 (vigor 1900-01-01). Supplementary extension of the special modality of at most three years for a qualifying non-substantial alteration. -/
def supplementaryExtensionMonths : Nat := 36

/-- Source: DL 23/2010 [decreto] art. 5 n.º 1 (vigor 2015-05-05). Maximum duration in months of the special modality: 120 + 60 + (art. 18-A n.º 6) 36. -/
def maxSpecialDuration : Nat := 120 + 60 + supplementaryExtensionMonths

theorem maxSpecialDuration_eq : maxSpecialDuration = 216 := by decide

theorem extension_only_once : extensionGranted true true true true = false := by decide

/-! ## Article 5-A -/

/-- Source: DL 23/2010 [decreto] art. 5-A n.º 2 (vigor 1900-01-01). CUR contract terms: initial term at most 10 years, renewals of 5 years, invoicing at most every two months. -/
def curContractTermsOk (termMonths billingMonths : Nat) : Prop := termMonths ≤ 120 ∧ billingMonths ≤ 2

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

/-- Source: DL 23/2010 [decreto] art. 10 n.º 2 (vigor 2015-05-05). Connection conditions exist: general modality needs a favourable operator opinion issued in the 6 months before the application; special needs DGEG's allocation of injection power. -/
def connectionConditionsExist (special : Bool) (opinionFavourable : Bool) (opinionAgeMonths : Nat) (injectionAllocated : Bool) : Prop :=
  if special then injectionAllocated = true else opinionFavourable = true ∧ opinionAgeMonths ≤ 6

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

/-- Source: DL 23/2010 [decreto] art. 10 n.º 5 (vigor 2015-05-05). Opinion due within 44 working days, or 88 when the other interconnected operator must be consulted. -/
def opinionOnTime10 (workingDays : Nat) (consultsOtherOperator : Bool) : Prop :=
  workingDays ≤ (if consultsOtherOperator then 88 else 44)

/-- Source: DL 23/2010 [decreto] art. 10 n.º 6 (vigor 2015-05-05). Priority in obtaining connection: fuel emission coefficient not above that of natural gas. -/
def hasConnectionPriority (fuelEmissionCoeff gasCoeff : Nat) : Prop := fuelEmissionCoeff ≤ gasCoeff

/-! ## Article 14 -/

/-- Source: DL 23/2010 [decreto] art. 14 n.º 4 (vigor 2015-05-05). Network information due within 40 calendar days, or 90 when another operator must be consulted. -/
def infoOnTime14 (days : Nat) (consultsOtherOperator : Bool) : Prop :=
  days ≤ (if consultsOtherOperator then 90 else 40)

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

/-- Not a finding: the deadlines of art. 14 n.º 4 and art. 10 n.º 5 differ, so the same document
would be late under one and on time under the other. They are read as two documents, each with its
own deadline. -/
theorem art14_n4_stricter_than_art10_n5 :
    ∃ calendar working : Nat, working ≤ calendar ∧
      ¬ infoOnTime14 calendar false ∧ opinionOnTime10 working false := by
  refine ⟨41, 30, by omega, ?_, ?_⟩
  · unfold infoOnTime14; simp
  · unfold opinionOnTime10; simp

/-- Whatever is on time under art. 14 n.º 4 (no consultation) is on time under art. 10 n.º 5: the second never bites. -/
theorem art14_implies_art10 (c w : Nat) (hw : w ≤ c) (h : infoOnTime14 c false) : opinionOnTime10 w false := by
  unfold infoOnTime14 opinionOnTime10 at *; simp at *; omega

/-! ## Article 15 -/

/-- Source: DL 23/2010 [decreto] art. 15 n.º 1 (vigor 1900-01-01). DGEG checks conformity within 20 days of receipt. -/
def conformityCheckOnTime (daysSinceReceipt : Nat) : Prop := daysSinceReceipt ≤ 20

/-- Source: DL 23/2010 [decreto] art. 15 n.º 1 2 (vigor 1900-01-01). The application is rejected when requested missing elements are not supplied within 10 days. -/
def rejectedForMissingElements (requested : Bool) (suppliedWithinDays : Option Nat) : Prop :=
  requested = true ∧ (match suppliedWithinDays with | none => True | some d => d > 10)

/-- Source: DL 23/2010 [decreto] art. 15 n.º 3 4 (vigor 1900-01-01). The operator's opinion is due within 20 days of DGEG's request. -/
def operatorOpinionOnTime (daysSinceRequest : Nat) : Prop := daysSinceRequest ≤ 20

theorem day10_supplement_in_time : ¬ rejectedForMissingElements true (some 10) := by
  unfold rejectedForMissingElements; simp

/-! ## Article 16 -/

/-- Source: DL 23/2010 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The licensor decides (or drafts a decision) within 30 days of concluding the procedure. -/
def decisionOnTime (daysSinceConclusion : Nat) : Prop := daysSinceConclusion ≤ 30

/-- Source: DL 23/2010 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A favourable or conditionally favourable final decision grants the license. -/
def licenseGranted (favourable conditionallyFavourable : Bool) : Prop := favourable = true ∨ conditionallyFavourable = true

/-- Source: DL 23/2010 [decreto] art. 16 n.º 5 6 (vigor 1900-01-01). Start-of-operation deadline in months after the grant: the period fixed in the license (at most 36), plus up to two 12-month extensions. -/
def startDeadlineMonths (fixed : Nat) (extensions : Nat) : Nat := fixed + 12 * extensions

/-- Source: DL 23/2010 [decreto] art. 16 n.º 5 6 (vigor 1900-01-01). Valid parameters: fixed period at most 36 months and at most two extensions, only if the impossibility is not imputable to the cogerador. -/
def startParametersValid (fixed extensions : Nat) (notImputable : Bool) : Prop :=
  fixed ≤ 36 ∧ extensions ≤ 2 ∧ (extensions > 0 → notImputable = true)

/-- Source: DL 23/2010 [decreto] art. 16 n.º 7 (vigor 1900-01-01). The license lapses if operation has not started within the deadline. -/
def licenseLapses (fixed extensions startedAtMonth : Nat) : Prop := startedAtMonth > startDeadlineMonths fixed extensions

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

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 1 2 3 (vigor 1900-01-01). Authorization for the ordinary alterations a) to c); prior communication for d); anything else (including a substantial renewal) needs a new control procedure. -/
def treatment (c : ChangeKind) : Treatment :=
  match c with
  | .powerIncrease inc title => if inc * 100 ≤ 20 * title then .authorization else .newControlProcedure
  | .zoneChangeOther reloc lost => if reloc = false ∨ lost = true then .authorization else .newControlProcedure
  | .conversionHighEfficiency renewOrGas subst => if renewOrGas = true ∧ subst = false then .authorization else .newControlProcedure
  | .minorTechnical => .priorCommunication
  | .other => .newControlProcedure

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 5 (vigor 1900-01-01). Premiums are due from the month after the authorised alteration enters operation (month index of entry plus one). -/
def premiumStartMonth (entryMonth : Nat) : Nat := entryMonth + 1

/-- Source: DL 23/2010 [decreto] art. 18-A n.º 6 (vigor 1900-01-01). Non-substantial alteration raising global efficiency and costing more than 25 % of a new comparable unit allows a supplementary extension request (up to 36 months). -/
def supplementaryExtensionAvailable (cost newUnitCost : Nat) (efficiencyIncreases : Bool) : Prop :=
  4 * cost > newUnitCost ∧ efficiencyIncreases = true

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

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 1 (vigor 1900-01-01). Restoration period in months: the period fixed by DGEG (between 3 and 8, not extendable), or 6 when none is fixed. -/
def restorationPeriod (fixed : Option Nat) : Nat := fixed.getD 6

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 1 (vigor 1900-01-01). A period fixed by DGEG is valid only between 3 and 8 months. -/
def fixedPeriodValid (k : Nat) : Prop := 3 ≤ k ∧ k ≤ 8

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 3 (vigor 1900-01-01). DGEG promotes a new audit when three months after notification neither a conversion request nor an auditor's report was filed. -/
def newAuditPromoted (monthsSinceNotification : Nat) (conversionRequested auditorReportFiled : Bool) : Prop :=
  monthsSinceNotification ≥ 3 ∧ conversionRequested = false ∧ auditorReportFiled = false

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 4 5 (vigor 1900-01-01). Disqualification is declared when non-compliance persists after the cogerador's 5-working-day pronouncement; the title then lapses at once. -/
def disqualificationDeclared (stillNonCompliant : Bool) (pronouncementWorkingDays : Nat) : Prop :=
  stillNonCompliant = true ∧ pronouncementWorkingDays ≥ 5

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 5 (vigor 1900-01-01). Notification of the declaration within 24 hours. -/
def disqualificationNotifiedOnTime (hours : Nat) : Prop := hours ≤ 24

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 6 7 8 10 (vigor 1900-01-01). Payment during the loss period: a self-reported cogerador taking measures gets 75 % of the tariff `T`; if the loss was found by audit the electricity is paid at the art. 24 DL 153/2014 value `V`; otherwise the tariff is suspended (0). -/
def paymentDuringLoss (T V : Nat) (reportedWithMeasures foundByAudit : Bool) : Nat :=
  if reportedWithMeasures then 75 * T / 100 else if foundByAudit then V else 0

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 8 (vigor 1900-01-01). The withheld 25 % is paid the month after the requirements are shown to be recovered within the period. -/
def withheldPaid (T : Nat) (recoveredInTime : Bool) : Nat := if recoveredInTime then T - 75 * T / 100 else 0

/-- Source: DL 23/2010 [decreto] art. 19-B n.º 9 (vigor 1900-01-01). If not restored in time the cogerador returns the received tariff minus the art. 24 DL 153/2014 value (truncated at zero). -/
def refundToCur (T V : Nat) : Nat := 75 * T / 100 - V

theorem fixed_period_valid_range (k : Nat) (h : fixedPeriodValid k) : 3 ≤ restorationPeriod (some k) ∧ restorationPeriod (some k) ≤ 8 := by
  unfold fixedPeriodValid at h; simp [restorationPeriod]; omega

/-- A cogerador who reports and recovers in time ends up with the full tariff. -/
theorem recovered_gets_full_tariff (T V : Nat) :
    paymentDuringLoss T V true false + withheldPaid T true = T := by
  unfold paymentDuringLoss withheldPaid; simp; omega

/-- Reported but not restored: net amount kept is capped by V. -/
theorem unrestored_nets_min (T V : Nat) :
    paymentDuringLoss T V true false - refundToCur T V = min (75 * T / 100) V := by
  unfold paymentDuringLoss refundToCur; simp; omega

/-! ## Article 24 -/

/-- Source: DL 23/2010 [decreto] art. 24 n.º 2 (vigor 1900-01-01). EEGO audits at least one third of installations a year, so that all are audited every three years. -/
def annualAuditsSufficient (audits installations : Nat) : Prop := 3 * audits ≥ installations

/-- Source: DL 23/2010 [decreto] art. 24 n.º 4 (vigor 1900-01-01). The cogerador must inform the EEGO when, in a quarter, the primary savings differ from the last audit by more than five percentage points. -/
def mustInformEEGO (savingsNowMilliPct savingsAuditMilliPct : Int) : Prop :=
  (savingsNowMilliPct - savingsAuditMilliPct).natAbs > 5000

/-- Source: DL 23/2010 [decreto] art. 24 n.º 3 (vigor 1900-01-01). In a year without audit the guarantee may be issued on licensing data or the last audit data. -/
def originGuaranteeBasisAllowed (auditedThisYear usesLicensingOrLastAuditData : Bool) : Prop :=
  auditedThisYear = true ∨ usesLicensingOrLastAuditData = true

/-- Source: DL 23/2010 [decreto] art. 24 n.º 5 (vigor 1900-01-01). The procedures manual is due within 90 days of the EEGO starting functions. -/
def manualOnTime (daysSinceStart : Nat) : Prop := daysSinceStart ≤ 90

theorem five_points_strict : ¬ mustInformEEGO 15000 10000 ∧ mustInformEEGO 15001 10000 := by
  unfold mustInformEEGO; decide

/-! ## Articles 26 and 27 -/

/-- Source: DL 23/2010 [decreto] art. 26 n.º 1 (vigor 2015-05-05). DGEG concludes the high-efficiency potential assessment by 31 October 2015. -/
def assessmentOnTime (d : Date) : Prop := d ≤ ⟨2015, 10, 31⟩

/-- Source: DL 23/2010 [decreto] art. 26 n.º 6 (vigor 2015-05-05). The assessment report is sent to the European Commission by 31 December 2015. -/
def reportToCommissionOnTime (d : Date) : Prop := d ≤ ⟨2015, 12, 31⟩

/-- Source: DL 23/2010 [decreto] art. 26 n.º 4 5 (vigor 2015-05-05). If benefits exceed costs the minister promotes measures; otherwise measures may include exempting from the cost-benefit analysis. -/
def mustPromoteMeasures (benefits costs : Nat) : Prop := benefits > costs

/-- Source: DL 23/2010 [decreto] art. 27 n.º 3 (vigor 2015-05-05). The EEGO annual report on year `y` is due by 30 April of year `y + 1`. -/
def eegoReportOnTime (y : Nat) (d : Date) : Prop := d ≤ ⟨y + 1, 4, 30⟩

instance (d : Date) : Decidable (assessmentOnTime d) := by unfold assessmentOnTime; infer_instance
instance (d : Date) : Decidable (reportToCommissionOnTime d) := by unfold reportToCommissionOnTime; infer_instance
instance (y : Nat) (d : Date) : Decidable (eegoReportOnTime y d) := by unfold eegoReportOnTime; infer_instance

theorem assessment_precedes_report : ∀ d : Date, assessmentOnTime d → reportToCommissionOnTime d := by
  intro d h; unfold assessmentOnTime reportToCommissionOnTime at *
  show d.key ≤ _; have : d.key ≤ (Date.mk 2015 10 31).key := h
  simp [Date.key] at *; omega

end Law.Acts.DL_23_2010.P011
