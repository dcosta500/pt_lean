import Law.Common

/-!
# Varios — batch 1891

## Articles formalized
* DL 4/2024 [decreto] art. 14, art. 21 n.ºs 5-10, art. 22 n.ºs 2-8 and 10, art. 24 n.ºs 1, 2 and 5
  (voluntary carbon market: future carbon credits, reversal of sequestered emissions, guarantee
  pool, penalties).
* DL 147/2026 [corpo] art. 8 n.ºs 2-7, art. 9 n.ºs 2-3, arts. 15, 17 (mobile slaughter units:
  hygiene derogations and off-site cooling, official controls, competence for coimas, entry into
  force).
* DRR 13/2015/A [corpo] art. 10 n.ºs 5-6 (Azores: 90-day deadline to deliver assistive products,
  extensions).
* DRR 1/2022/A [corpo] art. 1 n.ºs 2, 3, 5 and 6, art. 4 n.º 1 b)-e), art. 5 n.ºs 3-8, art. 5-A
  n.º 1 (Azores: settlement incentives for doctors).

## Modelling choices and readings
* Carbon credits are counted as `Nat`. Percentage caps are compared exactly (`x * 100 ≤ p * total`); where
  the statute yields a quantity of credits (pool contribution, return) and does not say how to round, the
  floor is used.
* DL 4/2024 art. 21 n.º 8 and art. 22 n.º 7 ("num prazo máximo de um ano") do not say what starts the year;
  the start date is an input and the year ends on the same day one year later (clamped for 29 February).
* DL 4/2024 art. 22 n.º 2: the three admissible choices (pool, own insurance only, both) are an inductive
  type, so "obrigatório escolher, pelo menos, uma das opções" holds by construction.
* DL 4/2024 art. 22 n.º 5 ("limitado à contribuição que o mesmo tenha feito") is read as a cap in credits
  equal to the credits the promoter put in the pool up to the reversal. `poolDraw` is the literal reading
  (cap applies to every promoter); `poolDrawAlt` the reading where the cap applies only to contributors.
  What n.º 4 b) is for depends on a further reading (Findings).
* DL 4/2024 art. 24 n.º 1 ("pode dar origem"): the choice of penalty is discretionary; only its trigger is
  encoded. Art. 24 n.º 2 average price of the previous calendar year is a parameter (cents per credit).
* DL 147/2026 art. 17: "90 dias após a sua publicação" (DR n.º 138/2026 of 2026-07-20) is
  `Date.addDays 2026-07-20 90`. Judgment facts ("medidas para prevenir o risco de contaminação",
  "outro método eficaz", "devidamente documentado") are `Bool` inputs.
* DRR 1/2022/A art. 5: rates in milli-percent of the base pay of the first remuneration position of
  "assistente". n.º 4 "reduzidas em 10 %" has two readings: minus 10 percentage points (`ratePP`) or
  times 0,9 (`rateRel`); both are given. n.º 6 "10 % da percentagem em específico aplicável" is
  percentage × 1,1. Durations in months (5 years = 60 months). Art. 4 e) "filhos dependentes até aos 25
  anos" is read as age ≤ 25. Art. 5-A: IAS is a parameter.

## Theorems
* `ccf_needs_option_at_registration` (DL 4/2024 art. 14).
* `intentional_doubles`, `intentional_penalty_quadruple` (arts. 21 + 24: an intentional reversal with an
  empty account and no replacement costs 4 × average price per reversed credit).
* `insuranceOnly_draw_zero`, `alinea_b_adds_nothing`, `alt_reading_freeride` (art. 22 n.ºs 4 b) / 5).
* `priority_keeps_less` (art. 22 n.ºs 3/8).
* `dl147_vigor_date`, `coolingElsewhere_two_hours` (DL 147/2026).
* `extension_needs_ground` (DRR 13/2015/A art. 10).
* `zoneE_not_reduced`, `readings_differ`, `ordering_kept_temp` (DRR 1/2022/A art. 5 n.ºs 3/4),
  `consolidation_truncated` (art. 5 n.ºs 5/7).

## Findings
* `insuranceOnly_draw_zero`, `alinea_b_adds_nothing`, `alt_reading_freeride` (depend on the
  reading): DL 4/2024 art. 22 n.º 4 b) opens the pool to a promoter who «tenha constituído o seguro»
  and «tenha recorrido previamente a esse seguro», and n.º 5 limits the use of the pool «à
  contribuição que o mesmo tenha feito». If b) is for the promoter who chose only an insurance
  (n.º 2: «apenas recorrer a um seguro próprio»), it has no effect: that promoter contributed
  nothing and the limit is 0. If, to give it effect, n.º 5 binds only contributors, that promoter
  draws with no limit on the credits of others. If b) is for the promoter who chose «ambas as
  opções» (n.º 2), it has an effect of its own, the insurance first and the pool only for «créditos
  que não tiverem sido compensados», within the contribution made, and the defect disappears. No
  theorem encodes this last reading: `mayUsePool` gives that promoter the pool by a) alone.

## Notes (not findings)
* DL 4/2024 art. 24 n.º 5 says "O operador dispõe de 90 dias", while n.º 4 sends the note to the
  "agente de mercado"; read as the same person.
* DRR 1/2022/A art. 1 n.º 6 cites "os despachos a que se referem o n.º 3 do presente artigo" (n.º 3
  provides no despacho; n.º 4 does) and, in b), "o compromisso a que se refere o n.º 4" (n.º 4 sets no
  compromisso; n.º 5 and art. 7 do). These look like references not renumbered when DRR 9/2024/A amended
  art. 1 (DB `amended_by`). The 20 % supplement is encoded with the completion of the commitment as a
  `Bool` input.
* DRR 1/2022/A art. 5 n.º 4 reduces only zones A–D; zone E (55 %) is never reduced for temporary mobility.
  Under either reading the zone ordering is kept (`ordering_kept_temp`).
* DRR 1/2022/A art. 5 n.º 7: the consolidation supplement lasts as long as the temporary mobility did, but
  ends at the 5-year limit; when the mobility lasted more than 30 months it is cut short
  (`consolidation_truncated`).

## Left out
* DL 4/2024 art. 21 n.ºs 1–4 (duty to minimise risk, risk assessment content, optional insurance
  whose minimum capital is left to a portaria), art. 22 n.º 1 (purpose of the pool) and n.º 9
  (phased return "nos termos a definir pela respetiva metodologia"), art. 24 n.ºs 3-4 (destination
  of the amount, who issues the note).
* DL 147/2026 art. 8 n.º 1 and art. 9 n.ºs 1, 4 (references to EU regulations, ASAE access).
* DRR 13/2015/A art. 10 n.ºs 1-4 (internal procedure and registration).
* DRR 1/2022/A art. 1 n.ºs 1, 4 and 7 (object, joint despacho, order of the commitments), art. 4
  n.º 1 a) (air transport at cost) and n.º 2 (who pays), art. 5 n.ºs 1-2 and art. 5-A n.º 2 (areas
  in need and regulation, by despacho).
* Triaged: DL 66-A/2022 [corpo] art. 2 (`reference-only`: list of revoked COVID-19 provisions).
-/

namespace Law.Acts.Varios.P1891

open Law

/-- Same day `k` years later, clamped to the month's last day (29 February). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## DL 4/2024 art. 14 — future carbon credits (CCF) -/

/-- Source: DL 4/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). CCF ceiling: 20 % of the total credits forecast for the project's duration. -/
def ccfCeilingPct : Nat := 20

structure CcfRequest where
  /-- n.º 1: option stated when registering the project on the platform. -/
  optedAtRegistration : Bool
  /-- n.º 4: the carbon methodology provides for CCF. -/
  methodologyAllows : Bool
  /-- n.º 3: ex ante forecast confirmed in the initial validation. -/
  forecastValidated : Bool
  /-- n.º 3: total credits forecast for the project's duration. -/
  totalForecast : Nat
  /-- CCF requested. -/
  requested : Nat

/-- Source: DL 4/2024 [decreto] art. 14 n.ºs 1-4 (vigor 1900-01-01). Whether the requested quantity of CCF may be issued. -/
def ccfAllowed (r : CcfRequest) : Bool :=
  r.optedAtRegistration && r.methodologyAllows && r.forecastValidated &&
    decide (r.requested * 100 ≤ ccfCeilingPct * r.totalForecast)

theorem ccf_needs_option_at_registration (r : CcfRequest) (h : ccfAllowed r = true) :
    r.optedAtRegistration = true ∧ r.requested * 100 ≤ 20 * r.totalForecast := by
  simp [ccfAllowed, ccfCeilingPct] at h
  exact ⟨h.1.1.1, h.2⟩

/-! ## DL 4/2024 art. 21 — reversal of sequestered emissions -/

inductive Reversal | intentional | unintentional
  deriving DecidableEq, Repr

/-- Source: DL 4/2024 [decreto] art. 21 n.ºs 6, 9 (vigor 1900-01-01). Credits to cancel for a reversal of `r` credits: double if intentional, equal if not. -/
def cancelTarget : Reversal → Nat → Nat
  | .intentional, r => 2 * r
  | .unintentional, r => r

/-- Source: DL 4/2024 [decreto] art. 21 n.ºs 7, 9 (vigor 1900-01-01). Credits cancelled from the non-transacted balance of the project's registry account. -/
def cancelledFromAccount (k : Reversal) (r available : Nat) : Nat := min available (cancelTarget k r)

/-- Source: DL 4/2024 [decreto] art. 21 n.ºs 8, 10 (vigor 1900-01-01). Credits still missing after the account is used. -/
def reversalShortfall (k : Reversal) (r available : Nat) : Nat := cancelTarget k r - available

/-- Source: DL 4/2024 [decreto] art. 21 n.º 8 (vigor 1900-01-01). Intentional reversal: last day to replace and cancel the missing credits (one year). -/
def replaceDeadline (start : Date) : Date := addYears start 1

/-- How an unintentional shortfall may be covered (art. 21 n.º 10). -/
inductive UnintentionalRemedy | pool | insurance
  deriving DecidableEq, Repr

/-- Art. 21 n.º 5: credits already transacted to third parties are untouched by a reversal: only the account balance is cancelled by the platform. -/
theorem transacted_untouched (k : Reversal) (r available : Nat) :
    cancelledFromAccount k r available ≤ available := Nat.min_le_left _ _

theorem intentional_doubles (r a : Nat) :
    cancelledFromAccount .intentional r a + reversalShortfall .intentional r a = 2 * r := by
  simp only [cancelledFromAccount, reversalShortfall, cancelTarget]; omega

/-! ## DL 4/2024 art. 22 — guarantee pool -/

/-- n.º 2: the admissible choices; at least one option is mandatory. -/
inductive GuaranteeChoice | pool | insuranceOnly | both
  deriving DecidableEq, Repr

def GuaranteeChoice.contributes : GuaranteeChoice → Bool
  | .pool => true | .both => true | .insuranceOnly => false

def GuaranteeChoice.insured : GuaranteeChoice → Bool
  | .pool => false | .both => true | .insuranceOnly => true

/-- Source: DL 4/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Pool rate: 20 % of CCF and CCV issued; 10 % for projects of art. 7 n.ºs 2-3 in priority areas. -/
def poolRatePct (priority : Bool) : Nat := if priority then 10 else 20

/-- Source: DL 4/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Credits a project puts in the pool (floor). -/
def poolContribution (c : GuaranteeChoice) (priority : Bool) (issued : Nat) : Nat :=
  if c.contributes then issued * poolRatePct priority / 100 else 0

/-- Source: DL 4/2024 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Access to the pool: a) contributor, or b) insured and insurance used first. -/
def mayUsePool (c : GuaranteeChoice) (usedInsurance : Bool) : Bool :=
  c.contributes || (c.insured && usedInsurance)

/-- Source: DL 4/2024 [decreto] art. 22 n.ºs 4-6 (vigor 1900-01-01). Credits cancelled from the pool, literal reading: capped at the promoter's own contribution. -/
def poolDraw (c : GuaranteeChoice) (usedInsurance : Bool) (contribution shortfall poolBalance : Nat) : Nat :=
  if mayUsePool c usedInsurance then min shortfall (min contribution poolBalance) else 0

/-- Source: DL 4/2024 [decreto] art. 22 n.ºs 4-6 (vigor 1900-01-01). Alternative reading: the n.º 5 cap only binds contributors. -/
def poolDrawAlt (c : GuaranteeChoice) (usedInsurance : Bool) (contribution shortfall poolBalance : Nat) : Nat :=
  if !mayUsePool c usedInsurance then 0
  else if c.contributes then min shortfall (min contribution poolBalance)
  else min shortfall poolBalance

/-- Draw available under n.º 4 a) alone. -/
def poolDrawOnlyA (c : GuaranteeChoice) (contribution shortfall poolBalance : Nat) : Nat :=
  if c.contributes then min shortfall (min contribution poolBalance) else 0

/-- Source: DL 4/2024 [decreto] art. 22 n.º 7 (vigor 1900-01-01). Credits the promoter must still replace (within one year) after the pool. -/
def afterPoolShortfall (shortfall draw : Nat) : Nat := shortfall - draw

/-- Finding (depends on the reading): if n.º 4 b) is for the promoter who chose only an insurance,
the limit of n.º 5 leaves that promoter with nothing to draw. -/
theorem insuranceOnly_draw_zero (p : Bool) (issued s b : Nat) (u : Bool) :
    poolDraw .insuranceOnly u (poolContribution .insuranceOnly p issued) s b = 0 := by
  cases u <;> simp [poolDraw, poolContribution, mayUsePool, GuaranteeChoice.contributes,
    GuaranteeChoice.insured]

/-- Finding (depends on the reading): with the limit of n.º 5 for every promoter, n.º 4 b) gives
nothing beyond a). There is no defect if b) is for the promoter who chose both options and orders
the use of the insurance first, a case that `poolDraw` does not tell apart. -/
theorem alinea_b_adds_nothing (c : GuaranteeChoice) (u p : Bool) (issued s b : Nat) :
    poolDraw c u (poolContribution c p issued) s b
      = poolDrawOnlyA c (poolContribution c p issued) s b := by
  cases c <;> cases u <;> simp [poolDraw, poolDrawOnlyA, poolContribution, mayUsePool,
    GuaranteeChoice.contributes, GuaranteeChoice.insured]

/-- Finding (depends on the reading): if the limit of n.º 5 binds only contributors, an
insurance-only promoter who issued 1 000 credits draws 500 from the pool for a 500-credit shortfall,
while a pool contributor in the same position is capped at 200. -/
theorem alt_reading_freeride :
    poolDrawAlt .insuranceOnly true (poolContribution .insuranceOnly false 1000) 500 10000 = 500 ∧
    poolDrawAlt .pool false (poolContribution .pool false 1000) 500 10000 = 200 := by decide

/-- Source: DL 4/2024 [decreto] art. 22 n.º 8 (vigor 1900-01-01). Maximum return at the end of the project if no reversal occurred: 30 % of the pooled credits, 40 % in priority areas. -/
def maxReturn (priority reversalOccurred : Bool) (pooled : Nat) : Nat :=
  if reversalOccurred then 0 else pooled * (if priority then 40 else 30) / 100

/-- Credits permanently left in the pool (n.º 10) when the maximum is returned. -/
def retained (priority : Bool) (issued : Nat) : Nat :=
  let pooled := poolContribution .pool priority issued
  pooled - maxReturn priority false pooled

theorem priority_keeps_less (issued : Nat) : retained true issued ≤ retained false issued := by
  simp only [retained, poolContribution, maxReturn, poolRatePct, GuaranteeChoice.contributes]
  simp; omega

/-! ## DL 4/2024 art. 24 — penalties -/

/-- Source: DL 4/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Penalties that may be applied (c: five-year ban from the market). -/
inductive MarketPenalty | suspension | freezeAndRevertToPool | ban (years : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 4/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). The penalties are open only on false information or non-compliance; the ban lasts five years. -/
def availablePenalties (falseInfo nonCompliance : Bool) : List MarketPenalty :=
  if falseInfo || nonCompliance then [.suspension, .freezeAndRevertToPool, .ban 5] else []

/-- Source: DL 4/2024 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Penalty for failing to compensate an intentional reversal: twice the previous year's average voluntary-market price per transacted credit not replaced. -/
def reversalPenalty (avgPricePrevYear : Cents) (notReplaced : Nat) : Cents :=
  2 * avgPricePrevYear * notReplaced

/-- Source: DL 4/2024 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Last day to pay: 90 days from the issue of the liquidation note. -/
def paymentDeadline (issue : Date) : Date := issue.addDays 90

/-- Source: DL 4/2024 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Default interest at the legal rate is due when paid after the deadline. -/
def lateInterestDue (issue paid : Date) : Bool := decide (paymentDeadline issue < paid)

/-- Intentional reversal of `r` credits, empty account, nothing replaced: 4 × price per reversed credit. -/
theorem intentional_penalty_quadruple (price : Cents) (r : Nat) :
    reversalPenalty price (reversalShortfall .intentional r 0) = 4 * price * r := by
  simp only [reversalPenalty, reversalShortfall, cancelTarget, Nat.sub_zero]
  push_cast
  rw [Int.mul_assoc, Int.mul_left_comm price 2, Int.mul_assoc 4]
  rw [← Int.mul_assoc]; rfl

/-! ## DL 147/2026 — mobile slaughter units -/

structure MobileFacts where
  directTransportImmediateSlaughter : Bool
  otherEffectiveIsolation : Bool
  dressingAtDistinctTimesWithMeasures : Bool
  gutCleaningDistinctWithMeasures : Bool
  gutsAsUnemptiedByproducts : Bool
  noGutEmptying : Bool
  offalPrepDistinctWithMeasures : Bool
  detainedMeatLabelledSeparate : Bool
  byproductContainerSafe : Bool

/-- Source: DL 147/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Derogations from annex III of Reg. 853/2004, alíneas a)–g), in order. -/
def derogations (f : MobileFacts) : List Bool :=
  [ f.directTransportImmediateSlaughter,            -- a) no lairage
    f.otherEffectiveIsolation,                      -- b) no isolation facilities
    f.dressingAtDistinctTimesWithMeasures,          -- c) no separate dressing rooms
    f.gutCleaningDistinctWithMeasures || f.gutsAsUnemptiedByproducts,  -- d) no gut room
    f.noGutEmptying,                                -- e) no gut-content store
    f.offalPrepDistinctWithMeasures,                -- f) no offal room
    f.detainedMeatLabelledSeparate ]                -- g) no separate detained-meat store

/-- Source: DL 147/2026 [corpo] art. 8 n.º 3 (vigor 1900-01-01). No separate by-product store if an internal container prevents cross-contamination at proper temperature. -/
def byproductStoreDispensed (f : MobileFacts) : Bool := f.byproductContainerSafe

structure OffsiteCooling where
  coolingStartedImmediately : Bool    -- a)
  transportMinutes : Nat              -- b)
  vehicleContinuousCoolingAndLog : Bool  -- c)
  transportInFoodSafetySystem : Bool  -- d)
  fullyDocumented : Bool              -- e)
  destinationHaccpCoversWarmMeat : Bool  -- f)
  entryControlsTemperature : Bool     -- g)
  operatorLiableUntilHandover : Bool  -- h)
  destinationLiableFromReceipt : Bool -- i)

/-- Source: DL 147/2026 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Max transport time to the destination: two hours. -/
def maxTransportMinutes : Nat := 120

/-- Source: DL 147/2026 [corpo] art. 8 n.ºs 4-5 (vigor 1900-01-01). Cooling may be completed in another approved/registered establishment only if a)–i) hold cumulatively; otherwise in the unit (finishing at the parking site's cold store). -/
def coolingElsewhereAllowed (c : OffsiteCooling) : Bool :=
  c.coolingStartedImmediately && decide (c.transportMinutes ≤ maxTransportMinutes) &&
  c.vehicleContinuousCoolingAndLog && c.transportInFoodSafetySystem && c.fullyDocumented &&
  c.destinationHaccpCoversWarmMeat && c.entryControlsTemperature &&
  c.operatorLiableUntilHandover && c.destinationLiableFromReceipt

theorem coolingElsewhere_two_hours (c : OffsiteCooling) (h : coolingElsewhereAllowed c = true) :
    c.transportMinutes ≤ 120 := by
  simp [coolingElsewhereAllowed, maxTransportMinutes] at h; omega

/-- Who bears withdrawal and final liability for unsafe meat found in transit. -/
structure UnsafeMeatLiability where
  operatorWithdraws : Bool
  operatorRecourseAgainstCarrier : Bool

/-- Source: DL 147/2026 [corpo] art. 8 n.ºs 6-7 (vigor 1900-01-01). The operator withdraws the meat; it has recourse against the carrier when the non-conformity is the carrier's. -/
def unsafeMeatLiability (carrierAtFault : Bool) : UnsafeMeatLiability :=
  ⟨true, carrierAtFault⟩

/-- Source: DL 147/2026 [corpo] art. 9 n.º 2 (vigor 1900-01-01). SNIRA registration of the slaughter operations within 24 hours of the slaughter decision. -/
def snirsRegistrationOnTime (hoursAfterDecision : Nat) : Bool := decide (hoursAfterDecision ≤ 24)

inductive Species | pig | soliped | wildBoar | other
  deriving DecidableEq, Repr

/-- Source: DL 147/2026 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Trichinella testing (on site or by an authorised lab) is required for pigs, solipeds and wild boar. -/
def trichinellaRequired : Species → Bool
  | .other => false
  | _ => true

/-- Source: DL 147/2026 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Carcasses stay under observation until the Trichinella result is obtained. -/
def carcassReleasable (s : Species) (resultObtained : Bool) : Bool :=
  !trichinellaRequired s || resultObtained

inductive Authority | DGAV | ASAE
  deriving DecidableEq, Repr

/-- Source: DL 147/2026 [corpo] art. 15 (vigor 1900-01-01). Authority that instructs and decides: the issuing authority (DGAV or ASAE) if competent for the matter, otherwise DGAV. -/
def instructingAuthority (issuer : Authority) (issuerCompetent : Bool) : Authority :=
  if issuerCompetent then issuer else .DGAV

/-- Source: DL 147/2026 [corpo] art. 17 (vigor 1900-01-01). Entry into force 90 days after publication (DR n.º 138/2026 of 2026-07-20). -/
def dl147_vigor : Date := Date.addDays ⟨2026, 7, 20⟩ 90

theorem dl147_vigor_date : dl147_vigor = ⟨2026, 10, 18⟩ := by decide

/-! ## DRR 13/2015/A art. 10 — delivery of assistive products -/

/-- Source: DRR 13/2015/A [corpo] art. 10 n.º 5 (vigor 2026-02-04). Delivery deadline: 90 days from the CAA's approval of funding. -/
def deliveryDeadline (approval : Date) : Date := approval.addDays 90

/-- Source: DRR 13/2015/A [corpo] art. 10 n.º 6 (vigor 2026-02-04). Exceptional extension: reasoned decision of the acquiring entity, communicated to the CAA, on ground a) customisation or b) stock rupture needing import. -/
def extensionAllowed (customisation stockRuptureImport reasoned communicatedToCAA : Bool) : Bool :=
  (customisation || stockRuptureImport) && reasoned && communicatedToCAA

/-- Source: DRR 13/2015/A [corpo] art. 10 n.ºs 5-6 (vigor 2026-02-04). Delivery on time, with the extended deadline (length not fixed by the text) applying only if the extension is allowed. -/
def deliveredOnTime (approval delivered extendedDeadline : Date)
    (customisation stockRuptureImport reasoned communicated : Bool) : Bool :=
  decide (delivered ≤ deliveryDeadline approval) ||
  (extensionAllowed customisation stockRuptureImport reasoned communicated &&
    decide (delivered ≤ extendedDeadline))

theorem extension_needs_ground (a d e : Date) (r c : Bool)
    (hlate : ¬ d ≤ deliveryDeadline a) :
    deliveredOnTime a d e false false r c = false := by
  simp [deliveredOnTime, extensionAllowed, hlate]

/-! ## DRR 1/2022/A — settlement incentives for doctors (Azores) -/

structure Doctor where
  admitted : Bool
  temporaryMobility : Bool
  mobilityMonths : Nat
  /-- n.º 5: a bursary commitment to serve in the Region is still running. -/
  bursaryCommitmentRunning : Bool
  /-- n.º 6 a): exceptional deferral of that commitment by despacho. -/
  deferralGranted : Bool

/-- Source: DRR 1/2022/A [corpo] art. 1 n.ºs 2-3, 5, 6 a) (vigor 2024-07-05). Eligibility: admitted doctors (any contract) or in mobility, temporary mobility only if ≥ 1 year; excluded while a bursary commitment runs, unless deferred. -/
def eligible (d : Doctor) : Bool :=
  d.admitted && (!d.temporaryMobility || decide (12 ≤ d.mobilityMonths)) &&
  (!d.bursaryCommitmentRunning || d.deferralGranted)

/-- Source: DRR 1/2022/A [corpo] art. 1 n.º 6 b) (vigor 2024-07-05). Exceptional supplement of 20 % on the art. 5 incentive, after the commitment is completed and on a reasoned proposal (milli-percent). -/
def supplementRate (granted commitmentCompleted : Bool) : Rate :=
  if granted && commitmentCompleted then 20000 else 0

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 b) (vigor 2024-07-05). Sea transport of goods: up to 10 m³ for the whole household (in litres). -/
def maxGoodsLitres : Nat := 10000

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 (vigor 2024-07-05). Travel compensation applies to doctors coming from outside the Region or from another island. -/
def travelCompensationApplies (fromOutsideRegion fromOtherIsland : Bool) : Bool :=
  fromOutsideRegion || fromOtherIsland

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 b) (vigor 2024-07-05). Volume of goods whose transport is compensated. -/
def goodsCompensated (litres : Nat) : Nat := min litres maxGoodsLitres

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 c) (vigor 2024-07-05). One light car, if shipped within 90 days before or after the start of duties (day offset from start, negative = before). -/
def carCompensated (dayOffset : Int) : Bool := decide (-90 ≤ dayOffset ∧ dayOffset ≤ 90)

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 d) (vigor 2024-07-05). Three economy flights per year for the doctor, on receipts. -/
def doctorFlightsPerYear : Nat := 3

/-- Source: DRR 1/2022/A [corpo] art. 4 n.º 1 e) (vigor 2024-07-05). One economy flight per year for a spouse/partner or dependent child up to 25 not living in the Region with the doctor. -/
def familyFlightEligible (spouseOrPartner dependentChild : Bool) (age : Nat) (livesInRegion : Bool) : Bool :=
  !livesInRegion && (spouseOrPartner || (dependentChild && decide (age ≤ 25)))

inductive Zone | A | B | C | D | E
  deriving DecidableEq, Repr

/-- Source: DRR 1/2022/A [corpo] art. 5 n.º 3 (vigor 2026-03-27). Incentive rate by zone, milli-percent of the base pay of the 1st position of "assistente". -/
def zoneRate : Zone → Rate
  | .A => 35000 | .B => 40000 | .C => 45000 | .D => 50000 | .E => 55000

/-- Source: DRR 1/2022/A [corpo] art. 5 n.º 4 (vigor 2026-03-27). Temporary mobility, reading "minus 10 percentage points" for zones A–D. -/
def ratePP (z : Zone) (temp : Bool) : Rate :=
  if temp && z != .E then zoneRate z - 10000 else zoneRate z

/-- Source: DRR 1/2022/A [corpo] art. 5 n.º 4 (vigor 2026-03-27). Temporary mobility, reading "times 0,9" for zones A–D. -/
def rateRel (z : Zone) (temp : Bool) : Rate :=
  if temp && z != .E then zoneRate z * 9 / 10 else zoneRate z

/-- Source: DRR 1/2022/A [corpo] art. 5 n.º 6 (vigor 2026-03-27). On consolidation of mobility: the n.º 3 rate plus 10 % of it. -/
def consolidatedRate (z : Zone) : Rate := zoneRate z + zoneRate z / 10

/-- Source: DRR 1/2022/A [corpo] art. 5 n.ºs 3, 8 (vigor 2026-03-27). Monthly incentive (10⁻⁵ cent): rate on the base pay; in zone E a clinical director's rate also applies to the direction pay. -/
def monthlyIncentive (z : Zone) (rate : Rate) (basePay directionPay : Cents) (clinicalDirector : Bool) : Int :=
  let base := if z == .E && clinicalDirector then basePay + directionPay else basePay
  scaled base rate

/-- Source: DRR 1/2022/A [corpo] art. 5 n.º 5 (vigor 2026-03-27). Maximum duration: five years (60 months) from the contract or start of mobility, no extension. -/
def maxIncentiveMonths : Nat := 60

/-- Source: DRR 1/2022/A [corpo] art. 5 n.ºs 5, 7 (vigor 2026-03-27). Consolidation supplement due in month `t` (from the start of the mobility) when the temporary mobility lasted `c` months: for `c` months after consolidation, within the 60-month limit. -/
def consolidationSupplementDue (c t : Nat) : Bool :=
  decide (c ≤ t ∧ t < c + c ∧ t < maxIncentiveMonths)

/-- Months of supplement actually paid. -/
def consolidationMonths (c : Nat) : Nat := min c (maxIncentiveMonths - c)

theorem consolidation_truncated (c : Nat) (h : 30 < c) : consolidationMonths c < c := by
  simp only [consolidationMonths, maxIncentiveMonths]; omega

/-- Source: DRR 1/2022/A [corpo] art. 5-A n.º 1 (vigor 2024-07-05). Rent subsidy: 1 IAS for doctors coming from outside the Region or from another island. -/
def rentSubsidy (ias : Cents) (fromOutsideRegion fromOtherIsland : Bool) : Cents :=
  if fromOutsideRegion || fromOtherIsland then ias else 0

theorem zoneE_not_reduced (t : Bool) : ratePP .E t = 55000 ∧ rateRel .E t = 55000 := by
  cases t <;> decide

/-- The two readings of n.º 4 differ in every reduced zone (by 6,5 to 5 points). -/
theorem readings_differ (z : Zone) (hz : z ≠ .E) : ratePP z true ≠ rateRel z true := by
  cases z <;> simp_all [ratePP, rateRel, zoneRate] <;> decide

theorem ordering_kept_temp :
    ratePP .A true < ratePP .B true ∧ ratePP .B true < ratePP .C true ∧
    ratePP .C true < ratePP .D true ∧ ratePP .D true < ratePP .E true ∧
    rateRel .A true < rateRel .B true ∧ rateRel .B true < rateRel .C true ∧
    rateRel .C true < rateRel .D true ∧ rateRel .D true < rateRel .E true := by decide

end Law.Acts.Varios.P1891
