import Law.Common

/-!
# Varios batch 1861: DL 6/2004 arts. 10, 15, 19, 20; DL 64/2006 art. 8; DL 298/2009 arts. 9, 20, 22, 25, 26,
# 27, 28; DL 176/2012 arts. 2, 6, 7, 8, 11; DL 209/2012 art. 17

## Articles formalized
* DL 6/2004 (price revision in public works): art. 10 (cost guarantee only for items of at least 3 % of the
  adjudication value, revision only on a variation of at least 2 %, labour difference weighted by 0,90, advance
  payments), art. 15 n.ºs 3, 4 (60 days to answer the contractor's calculations, tacit acceptance), art. 19
  (caducity one year after provisional reception, exceptions, definitive reception when no final account),
  art. 20 n.º 2 (alternative cost sources for items of at least 3 % of the estimated total).
* DL 64/2006 art. 8 (registration for the over-23 exams: 23 completed by 31 December of the preceding year).
* DL 298/2009 (GNR pay): art. 9 (uniform allowance after two years), art. 20 (security-forces supplement: 20 % of
  base pay + fixed €300/€350/€400 by date), art. 22 (patrol supplement: requirements and 2026/2027 amounts,
  CPI update from 2028), art. 25 (residence supplement), art. 26 (representation allowance net of command
  supplement), art. 27 (reserve pay formula), art. 28 (service time counted for reserve pay).
* DL 176/2012 (compulsory schooling): art. 2 and art. 6 (scope 6–18, duty, cessation), art. 7 (first enrolment
  cases, deemed enrolment over 16), art. 8 (who enrols, first enrolment by 15 June), art. 11 (age restrictions,
  referral after retentions, third attendance, new course only with vacancy).
* DL 209/2012 art. 17 (identification codes expire 6 / 3 months after entry into force on 2012-10-01, art. 19).

## Modelling choices and readings
* Money in cents; percentages and coefficients in milli-percent (`Rate`); amounts that the statute multiplies by a
  rate are kept exact in units of 10⁻⁵ cent (`scaled`), since the statute does not say how to round.
* DL 6/2004 art. 10 n.º 2 «quando a variação for igual ou superior a 2%, para mais ou para menos»
  is |new − old| ≥ 2 % of old. n.º 3: revision = (new cost − guaranteed cost) × quantity, × 0,90
  for labour. n.º 5: for material quantities covered by an advance, the reference price is the
  price at the date the advance was paid.
* DL 6/2004 art. 15 n.º 3: the 60 days are counted as plain days after the contractor's submission (the act's
  counting rules are not read here); a communication on day 60 is in time.
* DL 6/2004 art. 19: when no final account is prepared, n.º 2 (definitive reception) governs; otherwise n.º 1
  applies and any of its exceptions a) to c) prevents caducity (the text gives no other end for them).
* DL 64/2006 art. 8: "completem 23 anos até ao dia 31 de Dezembro" is inclusive.
* DL 298/2009 art. 9 n.º 4 "decorridos dois anos": on or after the second anniversary of the distribution.
* DL 298/2009 art. 20: before 2024-07-01 the fixed component is not given by this text (`none`).
* DL 298/2009 art. 22 n.º 4: from 2028 the CPI-updated value is a parameter.
* DL 298/2009 art. 25: n.º 3 (autonomous regions) is read as fixing the amount, without the 50 km test; the other
  conditions (housing right, moving, exclusions, proof) still apply. n.º 4 is read as reducing by 25 % the value
  that applies under n.ºs 1 to 3 (for a militar without a household that is the "não acompanhado" value).
  n.º 9 (exceptional higher value by despacho) and n.º 8 (updates) are left as outside parameters.
* DL 298/2009 art. 27 n.º 1: "multiplicada pela expressão em anos do número de meses ..., o qual não pode ser
  superior a 36" is read as capping the *years* at 36 (consistent with art. 28 n.º 1 "até ao limite de 36 anos").
  Reserve pay = (base + other pay) × min(months, 432) / 432, kept as a numerator over 432.
* DL 298/2009 art. 26 n.º 3: the deduction is floored at 0 (the text does not say what happens if the command
  supplement exceeds the allowance).
* DL 176/2012: ages are completed years. "Entre os 6 e os 18 anos" (arts. 2, 6 n.º 1) is read inclusively for
  scope; the duty itself ends at 18 (art. 6 n.º 4 b)). "Maior de 16 anos" (art. 7 n.º 3) is read as 16 completed.
  "Atingido os 18" / "completado os 20" are age ≥ 18 / ≥ 20 at the start of the school year.

## Findings
* DL 298/2009 art. 25 n.º 7 vs n.ºs 10 and 11 (depends on the reading): n.º 7 gives militaries
  without a housing right the residence subsidy «sempre que colocados, por escolha ou por imposição,
  a mais de 50 km ... e mudem efectivamente de residência», with no time limit; n.º 10 gives the
  same militaries the subsidy «por um período até 24 meses» when the placement results from the
  extinction of their subunit, and n.º 11 denies it if they had asked for that destination.
  - If n.º 10 is a special rule for that placement, a militar moved by extinction of his subunit is
    capped at 24 months, while one who chose his post keeps the subsidy indefinitely
    (`extinction_cap_worse_than_choice`). In this reading n.ºs 10 and 11 do have an effect.
  - If n.º 7 governs all placements, extinction being a placement «por imposição», that difference
    disappears, but the cap of n.º 10 and the exclusion of n.º 11 never change the outcome
    (`general_reading_makes_n10_n11_dead`).
  - `residenceEntitled` encodes both readings; no rule of the act says which one holds.

## Notes (not findings)
* DL 298/2009 art. 27 n.º 1: read literally (the number of *months* capped at 36) a militar with 36 years of
  service would get 1/12 of the full reserve pay; art. 28 n.º 1 ("36 anos") resolves it
  (`literal_months_cap_differs`).
* DL 298/2009 art. 25 n.º 4: if the 25 % cut were applied to the n.º 1 value, a militar without a household would
  get more than one with a household left behind 100 km away (`n4_on_n1_value_exceeds_n2a`); the reading adopted
  avoids this. n.º 2 b) (> 50 km) contains a) (> 100 km): a) is applied first.
* DL 6/2004 art. 10 n.º 1 and art. 20 n.º 2 share the 3 % threshold but on different bases (adjudication value vs
  estimated total value).
* DL 176/2012 art. 7 n.º 3 asks for the encarregado de educação's authorisation also for students of 18 or more,
  for whom art. 8 n.º 1 b) makes the student himself responsible: kept as an input.
* DL 209/2012 art. 17 is spent (codes expired on 2013-04-01 and 2013-01-01).

## Left out
DL 6/2004 art. 10 n.º 4, art. 15 n.ºs 1, 2, 5, 6 (who computes, indicators per month), art. 20 n.º 1 (publication);
DL 298/2009 art. 9 n.ºs 2, 3 (entry endowment, specific uniform), art. 20 n.ºs 4, 5 (holiday/Christmas pay,
non-cumulation), art. 26 n.ºs 1, 2 (equivalence of posts, amounts in another act); DL 176/2012 art. 6 n.ºs 2, 3, 5
to 7, art. 7 n.º 4, art. 8 n.ºs 3, 4. Triaged: DL 64/2006 arts. 1, 17; DL 80/2008 arts. 14, 20, 25; DL 176/2012
art. 1.
-/

namespace Law.Acts.Varios.P1861

open Law

/-! ## Helpers -/

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- The same calendar day `k` months later (clamped to the month's last day). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 6/2004: price revision in public works -/

/-- Source: DL 6/2004 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Minimum share of the adjudication value (3 %) for a
cost type to be guaranteed. -/
def guaranteeMinShare : Rate := 3000

/-- Source: DL 6/2004 [corpo] art. 10 n.º 1 (vigor 1900-01-01). A labour or material cost type may be guaranteed only if
the contracting entity finds it justified and it represents at least 3 % of the adjudication value. -/
def costGuaranteeAllowed (justified : Bool) (itemValue adjudicationValue : Cents) : Bool :=
  justified && decide (itemValue * 100000 ≥ guaranteeMinShare * adjudicationValue)

/-- Source: DL 6/2004 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Minimum variation (2 %, up or down) that triggers the
revision of a guaranteed cost. -/
def revisionMinVariation : Rate := 2000

/-- Source: DL 6/2004 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Revision of a guaranteed cost only when
|new − guaranteed| ≥ 2 % of the guaranteed cost. -/
def revisionTriggered (guaranteed current : Cents) : Bool :=
  decide ((current - guaranteed).natAbs * 100000 ≥ revisionMinVariation * guaranteed)

inductive CostKind where
  | labour
  | material
  deriving DecidableEq, Repr

/-- Source: DL 6/2004 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Coefficient 0,90 applied to labour differences. -/
def labourCoefficient : Rate := 90000

/-- Source: DL 6/2004 [corpo] art. 10 n.ºs 2, 3, 5 (vigor 1900-01-01). Revision amount (10⁻⁵ cent) for a guaranteed cost
type: the difference between the reference price and the guaranteed price times the quantity, ×0,90 for labour,
zero when the variation is below 2 %. For material quantities covered by an advance (n.º 5) the reference price is
the price at the date the advance was paid; otherwise the current price. -/
def revisionAmount (kind : CostKind) (guaranteed currentPrice : Cents) (priceAtAdvance : Option Cents)
    (quantity : Nat) : Int :=
  let ref := match kind, priceAtAdvance with
    | .material, some p => p
    | _, _ => currentPrice
  if revisionTriggered guaranteed ref then
    let diff := (ref - guaranteed) * quantity
    match kind with
    | .labour => scaled diff labourCoefficient
    | .material => scaled diff 100000
  else 0

/-- A variation below 2 % gives no revision at all (the threshold is a cliff, not a deductible). -/
theorem no_revision_below_threshold (k : CostKind) (g c : Cents) (q : Nat)
    (h : revisionTriggered g c = false) : revisionAmount k g c none q = 0 := by
  cases k <;> (show (if revisionTriggered g c = true then _ else (0:Int)) = 0; rw [h]; rfl)

/-- At exactly 2 % the revision is due in full: 1 000,00 € guaranteed, 1 020,00 € current, 10 units of material give
200,00 € (in 10⁻⁵ cent); a labour item gives 180,00 €. -/
theorem revision_at_two_percent :
    revisionAmount .material 100000 102000 none 10 = 20000 * 100000 ∧
    revisionAmount .labour 100000 102000 none 10 = 18000 * 100000 ∧
    revisionAmount .material 100000 101999 none 10 = 0 := by decide +kernel

/-- Source: DL 6/2004 [corpo] art. 15 n.º 3 (vigor 2021-09-17). Days the owner has to answer the contractor's revision
calculations. -/
def ownerAnswerDays : Nat := 60

inductive OwnerAnswer where
  | accept
  | counterproposal
  deriving DecidableEq, Repr

/-- Source: DL 6/2004 [corpo] art. 15 n.ºs 3, 4 (vigor 2021-09-17). Outcome of the contractor's calculations: the owner's
answer given within 60 days of the submission counts; with no communication within that period the calculations
are deemed accepted. `answer` is the day (after submission) and content of the owner's communication, if any. -/
def calculationsAccepted (answer : Option (Nat × OwnerAnswer)) : Bool :=
  match answer with
  | some (day, a) => if day ≤ ownerAnswerDays then a == .accept else true
  | none => true

/-- A counterproposal sent on day 61 is too late: the calculations stand. -/
theorem late_counterproposal_is_acceptance :
    calculationsAccepted (some (61, .counterproposal)) = true ∧
    calculationsAccepted (some (60, .counterproposal)) = false := by decide

/-- Source: DL 6/2004 [corpo] art. 19 n.º 1 a)–c) (vigor 2021-09-17). Exceptions to the one-year caducity. -/
structure CaducityExceptions where
  pendingClaims : Bool
  indicatorsUnavailable : Bool
  ownerMustComputeAndFinalAccountOmitsRevision : Bool

def CaducityExceptions.any (e : CaducityExceptions) : Bool :=
  e.pendingClaims || e.indicatorsUnavailable || e.ownerMustComputeAndFinalAccountOmitsRevision

/-- Source: DL 6/2004 [corpo] art. 19 n.ºs 1, 2 (vigor 2021-09-17). Whether the right to price revision has lapsed on
`today`. With no final account (n.º 2) it lapses at definitive reception; otherwise one year after provisional
reception, unless an exception of n.º 1 applies. -/
def revisionRightLapsed (today provisional : Date) (definitive : Option Date) (finalAccountPrepared : Bool)
    (exc : CaducityExceptions) : Bool :=
  if finalAccountPrepared then
    decide (addYears provisional 1 ≤ today) && !exc.any
  else
    match definitive with
    | some d => decide (d ≤ today)
    | none => false

/-- Source: DL 6/2004 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Specifications may allow other reliable sources for a
cost type when the published indicators are inadequate, the type represents alone at least 3 % of the estimated
total, and its evolution can be confirmed. -/
def alternativeSourceAllowed (indicatorsInadequate evolutionVerifiable : Bool)
    (itemValue estimatedTotal : Cents) : Bool :=
  indicatorsInadequate && evolutionVerifiable && decide (itemValue * 100000 ≥ 3000 * estimatedTotal)

/-! ## DL 64/2006 art. 8 -/

/-- Source: DL 64/2006 [corpo] art. 8 (vigor 1900-01-01). A candidate may register for the exams of `examYear` if he
completes 23 years on or before 31 December of the preceding year. -/
def over23Eligible (birth : Date) (examYear : Nat) : Bool :=
  decide (1 ≤ examYear) && decide ((⟨birth.y + 23, birth.m, birth.d⟩ : Date) ≤ ⟨examYear - 1, 12, 31⟩)

/-- Eligibility depends only on the birth year: born in year `y`, one may sit the exams from year `y + 24`. -/
theorem over23_iff_birth_year (birth : Date) (examYear : Nat) (hm : birth.m ≤ 12) (hd : birth.d ≤ 31) :
    over23Eligible birth examYear = true ↔ birth.y + 24 ≤ examYear := by
  simp only [over23Eligible, Bool.and_eq_true, decide_eq_true_eq]
  show 1 ≤ examYear ∧ (birth.y + 23) * 10000 + birth.m * 100 + birth.d ≤ (examYear - 1) * 10000 + 12 * 100 + 31
    ↔ _
  omega

/-! ## DL 298/2009: GNR pay -/

/-- Source: DL 298/2009 [decreto] art. 9 n.ºs 1, 4 (vigor 1900-01-01). The annual uniform allowance is due to militaries
in effective service only once two years have passed since the entry uniform endowment was distributed. -/
def uniformAllowanceDue (inEffectiveService : Bool) (endowmentDistributed today : Date) : Bool :=
  inEffectiveService && decide (addYears endowmentDistributed 2 ≤ today)

/-- Source: DL 298/2009 [decreto] art. 20 n.º 1 a) (vigor 2024-08-24). Variable component: 20 % of base pay. -/
def ssfsVariableRate : Rate := 20000

/-- Source: DL 298/2009 [decreto] art. 20 n.º 1 b) (vigor 2024-08-24). Fixed component by date: €300 from 2024-07-01,
€350 from 2025-01-01, €400 from 2026-01-01; not given by this text before 2024-07-01. -/
def ssfsFixed (d : Date) : Option Cents :=
  if 20260101 ≤ d.key then some 40000        -- 2026-01-01
  else if 20250101 ≤ d.key then some 35000   -- 2025-01-01
  else if 20240701 ≤ d.key then some 30000   -- 2024-07-01
  else none

/-- Source: DL 298/2009 [decreto] art. 20 n.º 1 (vigor 2024-08-24). Monthly security-forces supplement (10⁻⁵ cent) for a
militar in effective service: 20 % of base pay plus the fixed component in force. -/
def ssfsMonthly (basePay : Cents) (d : Date) : Option Int :=
  (ssfsFixed d).map fun f => scaled basePay ssfsVariableRate + f * 100000

/-- The fixed component never decreases over time. -/
theorem ssfsFixed_monotone (d₁ d₂ : Date) (h : d₁ ≤ d₂) (f₁ f₂ : Cents)
    (h₁ : ssfsFixed d₁ = some f₁) (h₂ : ssfsFixed d₂ = some f₂) : f₁ ≤ f₂ := by
  have hk : d₁.key ≤ d₂.key := h
  unfold ssfsFixed at h₁ h₂
  generalize d₁.key = a at *
  generalize d₂.key = b at *
  split at h₁ <;> split at h₂ <;> (try split at h₁) <;> (try split at h₂) <;>
    (try split at h₁) <;> (try split at h₂) <;>
    (cases h₁ <;> cases h₂ <;> first | decide | omega)

inductive PatrolRank where
  | sargento
  | guarda
  deriving DecidableEq, Repr

/-- Source: DL 298/2009 [decreto] art. 22 n.º 2 (vigor 2026-01-01). Cumulative requirements of the patrol supplement:
approved duty roster and effective service outside the subunit's premises. -/
def patrolEligible (onApprovedRoster servesOutside : Bool) : Bool :=
  onApprovedRoster && servesOutside

/-- Source: DL 298/2009 [decreto] art. 22 n.ºs 3, 4 (vigor 2026-01-01). Monthly patrol supplement by year: 2026
(90,03 € / 84,13 €), 2027 (115,03 € / 109,13 €), from 2028 the CPI-updated value (`cpiUpdated`). -/
def patrolAmount (year : Nat) (r : PatrolRank) (cpiUpdated : Nat → PatrolRank → Cents) : Option Cents :=
  if year < 2026 then none
  else if year = 2026 then some (match r with | .sargento => 9003 | .guarda => 8413)
  else if year = 2027 then some (match r with | .sargento => 11503 | .guarda => 10913)
  else some (cpiUpdated year r)

/-- Both ranks rise by the same 25 € in 2027, and the sergeant/guard gap stays at 5,90 €. -/
theorem patrol_uniform_step (u : Nat → PatrolRank → Cents) :
    (patrolAmount 2027 .sargento u).get! - (patrolAmount 2026 .sargento u).get! = 2500 ∧
    (patrolAmount 2027 .guarda u).get! - (patrolAmount 2026 .guarda u).get! = 2500 ∧
    (patrolAmount 2026 .sargento u).get! - (patrolAmount 2026 .guarda u).get! = 590 := by
  simp [patrolAmount]

/-! ### Art. 25: residence supplement -/

inductive Placement where
  | choice
  | imposition
  | subunitExtinction
  deriving DecidableEq, Repr

/-- Inputs of art. 25. -/
structure ResidenceCase where
  /-- right to state housing under the Estatuto -/
  hasHousingRight : Bool
  stateHousingAvailable : Bool
  distanceKm : Nat
  movedResidence : Bool
  hasHousehold : Bool
  accompaniedByHousehold : Bool
  /-- n.º 3: placed in the Azores/Madeira, or resident there and placed on the mainland -/
  islandsCase : Bool
  /-- n.º 5 a) militar or spouse owns a home within 50 km -/
  ownHomeWithin50 : Bool
  /-- n.º 5 b) -/
  perDiemEntitled : Bool
  /-- n.º 5 c) -/
  spouseReceivesSame : Bool
  /-- n.º 6 -/
  proofPresented : Bool
  placement : Placement
  /-- n.º 11: had asked for a placement to the same destination -/
  requestedThisDestination : Bool
  /-- months already paid under this placement -/
  monthsPaid : Nat

/-- Source: DL 298/2009 [decreto] art. 25 n.ºs 1–4 (vigor 1900-01-01). Monthly amount (10⁻⁵ cent): islands 329,43 € /
282,37 €; otherwise 329,43 € if accompanied, else 235,20 € (> 100 km) or 188,25 € (> 50 km); cut by 25 % when the
militar has no household. -/
def residenceAmount (c : ResidenceCase) : Int :=
  let accompanied := c.hasHousehold && c.accompaniedByHousehold
  let base : Cents :=
    if c.islandsCase then (if accompanied then 32943 else 28237)
    else if accompanied then 32943
    else if c.distanceKm > 100 then 23520
    else 18825
  if c.hasHousehold then base * 100000 else scaled base 75000

/-- Source: DL 298/2009 [decreto] art. 25 n.ºs 1, 5, 6, 7 (vigor 1900-01-01). Common conditions: (housing right without
state housing) or (no housing right, n.º 7); more than 50 km (or the islands case); effective change of residence;
none of the exclusions of n.º 5; proof of n.º 6. -/
def residenceBaseConditions (c : ResidenceCase) : Bool :=
  (if c.hasHousingRight then !c.stateHousingAvailable else true) &&
  (c.islandsCase || decide (c.distanceKm > 50)) &&
  c.movedResidence &&
  !(c.ownHomeWithin50 || c.perDiemEntitled || c.spouseReceivesSame) &&
  c.proofPresented

/-- Source: DL 298/2009 [decreto] art. 25 n.ºs 7, 10, 11 (vigor 1900-01-01). Entitlement. `n10Special` selects the reading:
`true` = n.º 10 is a special rule for militaries without a housing right placed because their subunit was extinguished
(capped at 24 months, excluded under n.º 11); `false` = n.º 7 covers every placement «por escolha ou por imposição». -/
def residenceEntitled (n10Special : Bool) (c : ResidenceCase) : Bool :=
  residenceBaseConditions c &&
  (if !c.hasHousingRight && n10Special && c.placement == .subunitExtinction then
      decide (c.monthsPaid < 24) && !c.requestedThisDestination
   else true)

/-- A sample case: no housing right, 120 km, moved with household, proof given. -/
def sampleCase (p : Placement) (months : Nat) : ResidenceCase :=
  { hasHousingRight := false, stateHousingAvailable := false, distanceKm := 120, movedResidence := true,
    hasHousehold := true, accompaniedByHousehold := true, islandsCase := false, ownHomeWithin50 := false,
    perDiemEntitled := false, spouseReceivesSame := false, proofPresented := true, placement := p,
    requestedThisDestination := false, monthsPaid := months }

/-- Finding (depends on the reading): if n.º 10 is a special rule, in month 25 the militar moved by
extinction of his subunit loses the subsidy, while one who chose the same post keeps it. If n.º 7
governs, both keep it. -/
theorem extinction_cap_worse_than_choice :
    residenceEntitled true (sampleCase .subunitExtinction 24) = false ∧
    residenceEntitled true (sampleCase .choice 24) = true := by decide

/-- Finding (depends on the reading): if n.º 7 governs every placement, the 24-month cap and the
exclusion of n.º 11 never change the outcome. If n.º 10 is a special rule, they do. -/
theorem general_reading_makes_n10_n11_dead (c : ResidenceCase) (m : Nat) (r : Bool) :
    residenceEntitled false c =
    residenceEntitled false { c with monthsPaid := m, requestedThisDestination := r } := by
  simp [residenceEntitled, residenceBaseConditions]

/-- Note: applying the n.º 4 cut to the n.º 1 value (247,0725 €) would give a militar with no household more than one
whose household stays behind 100 km away (235,20 €, n.º 2 a)). -/
theorem n4_on_n1_value_exceeds_n2a : scaled 32943 75000 > (23520 : Int) * 100000 := by decide

/-- Under the reading adopted, the militar without a household never gets more than one with a household. -/
theorem no_household_never_better (c : ResidenceCase) :
    residenceAmount { c with hasHousehold := false } ≤ residenceAmount { c with hasHousehold := true } := by
  cases h1 : c.accompaniedByHousehold <;> cases h2 : c.islandsCase <;> by_cases h3 : c.distanceKm > 100 <;>
    simp [residenceAmount, scaled, *]

/-! ### Arts. 26 to 28 -/

/-- Source: DL 298/2009 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Representation allowance actually paid: when the
militar receives both, the command supplement is deducted (floored at 0). -/
def representationPaid (allowance commandSupplement : Cents) (receivesCommand : Bool) : Cents :=
  if receivesCommand then max 0 (allowance - commandSupplement) else allowance

/-- Source: DL 298/2009 [decreto] art. 27 n.º 2 a)–c) (vigor 1900-01-01). Ways of moving to the reserve. -/
inductive ReserveReason where
  | ageLimit
  | ownDeclaration (serviceYears : Nat)
  | serviceIncapacity
  | other
  deriving DecidableEq, Repr

/-- Source: DL 298/2009 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The security-forces supplement enters the reserve
pay base on age limit, own declaration after 36 years of service, or incapacity from a service accident/illness. -/
def ssfsCountsForReserve : ReserveReason → Bool
  | .ageLimit => true
  | .ownDeclaration y => decide (36 ≤ y)
  | .serviceIncapacity => true
  | .other => false

/-- Source: DL 298/2009 [decreto] art. 28 n.ºs 1–3 (vigor 1900-01-01). Months counted for reserve pay: service months
minus unpaid-leave and non-countable months, plus completed years in the reserve in effective service, at most 36
years. -/
def countedReserveMonths (serviceMonths unpaidMonths nonCountableMonths reserveEffectiveMonths : Nat) : Nat :=
  min 432 (serviceMonths - unpaidMonths - nonCountableMonths + reserveEffectiveMonths / 12 * 12)

/-- Source: DL 298/2009 [decreto] art. 27 n.ºs 1, 2 (vigor 1900-01-01). Reserve pay × 432: (base + other pay under EA
art. 47 n.º 1 [+ security-forces supplement when n.º 2 applies]) × min(months, 432), i.e. 1/36 per year, at most 36
years. -/
def reservePayTimes432 (basePay otherPay ssfs : Cents) (r : ReserveReason) (months : Nat) : Int :=
  (basePay + otherPay + (if ssfsCountsForReserve r then ssfs else 0)) * (min months 432 : Nat)

/-- With 36 years counted the reserve pay equals the full pay base; more years add nothing. -/
theorem reserve_full_at_36_years (b o s : Cents) (r : ReserveReason) (m : Nat) (h : 432 ≤ m) :
    reservePayTimes432 b o s r m = (b + o + (if ssfsCountsForReserve r then s else 0)) * 432 := by
  simp [reservePayTimes432, Nat.min_eq_right h]

/-- Note: the literal reading (number of *months* capped at 36) gives, for 36 years of service, 36/12 = 3 years, i.e.
1/12 of what the years-cap reading gives. -/
theorem literal_months_cap_differs (b : Int) (hb : 0 < b) :
    let literal := b * ((min 432 36 : Nat) : Int) -- months capped at 36
    let adopted := reservePayTimes432 b 0 0 .other 432
    adopted = 12 * literal ∧ literal < adopted := by
  show (b + 0 + 0) * (432 : Int) = 12 * (b * (36 : Int)) ∧ b * (36 : Int) < (b + 0 + 0) * (432 : Int)
  omega

/-! ## DL 176/2012: compulsory schooling -/

/-- Source: DL 176/2012 [corpo] art. 2 (vigor 1900-01-01). Scope: children and young people aged 6 to 18. -/
def inScope (age : Nat) : Bool := decide (6 ≤ age) && decide (age ≤ 18)

/-- Source: DL 176/2012 [corpo] art. 6 n.ºs 1, 4 (vigor 1900-01-01). Compulsory schooling applies from 6 and ceases with
the secondary diploma or when the student turns 18. -/
def compulsorySchooling (age : Nat) (hasSecondaryDiploma : Bool) : Bool :=
  decide (6 ≤ age) && decide (age < 18) && !hasSecondaryDiploma

/-- An 18-year-old is within the scope of art. 2 but no longer bound by the duty (consistent: art. 6 n.º 4 b)). -/
theorem duty_within_scope (a : Nat) (d : Bool) (h : compulsorySchooling a d = true) : inScope a = true := by
  simp [compulsorySchooling, inScope] at *; omega

/-- Source: DL 176/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Situations requiring a (first) matrícula. -/
inductive EnrolmentSituation where
  | firstCycleEntry
  | secondaryRecurrentEntry
  | pathChange
  | foreignQualifications
  | continuing
  deriving DecidableEq, Repr

/-- Source: DL 176/2012 [corpo] art. 7 n.ºs 1, 2 (vigor 1900-01-01). Matrícula in the cases of n.º 2, renewal otherwise. -/
def needsMatricula : EnrolmentSituation → Bool
  | .continuing => false
  | _ => true

/-- Source: DL 176/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). A student over 16 is deemed enrolled when registered in
a part-time, modular or per-subject course, attending assiduously, with the encarregado's proven authorisation. -/
def deemedEnrolled (age : Nat) (registered assiduous guardianAuthorised : Bool) : Bool :=
  decide (16 ≤ age) && registered && assiduous && guardianAuthorised

inductive Responsible where
  | encarregado
  | student
  deriving DecidableEq, Repr

/-- Source: DL 176/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The encarregado enrols a minor; an adult or emancipated
student enrols himself. -/
def enrolmentResponsible (isAdult emancipated : Bool) : Responsible :=
  if isAdult || emancipated then .student else .encarregado

/-- Source: DL 176/2012 [corpo] art. 8 n.º 2 (vigor 1900-01-01). First matrícula due by 15 June of the year in which the
child reaches the legal entry age. -/
def firstEnrolmentDeadline (yearReachingEntryAge : Nat) : Date := ⟨yearReachingEntryAge, 6, 15⟩

/-- Source: DL 176/2012 [corpo] art. 11 n.ºs 1, 2 (vigor 1900-01-01). Matrícula (or renewal) in basic education is barred
for students already 18 at the start of the school year, unless they did not interrupt studies last year and
passed the year. -/
def basicEnrolmentAllowed (ageAtStart : Nat) (noInterruption passedYear : Bool) : Bool :=
  decide (ageAtStart < 18) || (noInterruption && passedYear)

/-- Source: DL 176/2012 [corpo] art. 11 n.ºs 5, 6 (vigor 1900-01-01). From 20 completed at the start of the school year
only recurrent/adult offers, unless the student passed and did not interrupt, or a specific age limit above 20
applies. -/
def regularOfferAllowed (ageAtStart : Nat) (noInterruption passedYear : Bool) (specificLimitAbove20 : Bool) : Bool :=
  decide (ageAtStart < 20) || (passedYear && noInterruption) || specificLimitAbove20

/-- Source: DL 176/2012 [corpo] art. 11 n.ºs 3, 4 (vigor 1900-01-01). Students of the 2nd/3rd cycles with two retentions in
the same cycle or three in basic education are referred to another offer (with the encarregado's agreement), unless
the retentions were due to proven illness. -/
def referredToOtherOffer (inSecondOrThirdCycle : Bool) (retentionsSameCycle retentionsTotal : Nat)
    (illnessCaused : Bool) : Bool :=
  inSecondOrThirdCycle && (decide (2 ≤ retentionsSameCycle) || decide (3 ≤ retentionsTotal)) && !illnessCaused

/-- Source: DL 176/2012 [corpo] art. 11 n.º 7 (vigor 1900-01-01). A secondary student aged 18 at the start of the school
year may not attend the same course in the same year for the third time. -/
def secondaryAttendanceAllowed (ageAtStart : Nat) (previousAttendancesSameYear : Nat) : Bool :=
  decide (ageAtStart < 18) || decide (previousAttendancesSameYear < 2)

/-- Source: DL 176/2012 [corpo] art. 11 n.º 8 (vigor 1900-01-01). Holders of a secondary course may take a new course or
new subjects only if, after allocation of students, there is a vacancy. -/
def newCourseAllowed (hasSecondaryCourse vacancyAfterAllocation : Bool) : Bool :=
  !hasSecondaryCourse || vacancyAfterAllocation

/-- The exceptions of n.ºs 2 and 6 coincide: a student who passed without interruption is never barred by age. -/
theorem passing_student_never_barred (a : Nat) (s : Bool) :
    basicEnrolmentAllowed a true true = true ∧ regularOfferAllowed a true true s = true := by
  simp [basicEnrolmentAllowed, regularOfferAllowed]

/-! ## DL 209/2012 art. 17 -/

/-- Source: DL 209/2012 [corpo] art. 19 (vigor 1900-01-01). Entry into force: 1 October 2012. -/
def dl209EntryIntoForce : Date := ⟨2012, 10, 1⟩

/-- Source: DL 209/2012 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Codes of deposited authenticated private documents
expire six months after entry into force. -/
def dpaCodeExpiry : Date := addMonths dl209EntryIntoForce 6

/-- Source: DL 209/2012 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Codes of electronically registered powers of attorney
expire three months after entry into force. -/
def powerOfAttorneyCodeExpiry : Date := addMonths dl209EntryIntoForce 3

theorem dl209_expiries :
    dpaCodeExpiry = ⟨2013, 4, 1⟩ ∧ powerOfAttorneyCodeExpiry = ⟨2013, 1, 1⟩ := by decide

end Law.Acts.Varios.P1861
