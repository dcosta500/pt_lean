import Law.Common

/-!
# Lei 56/2023 (Mais Habitação), selected articles

## Articles formalized
* 6: affordable-housing credit line (ceiling 250 000 000 €, promotion deadline 45 days or approval date,
  sub-letting to public entities).
* 7: cession of public land by surface right (maximum 90 years, renewal by agreement for the same purpose,
  transmissibility with the duties attached, no transfer of full ownership).
* 9: minimum affectation to affordable renting (90 years with surface right, 25 otherwise) and the right of
  preference of municipalities and IHRU after that period.
* 10: external evaluation after 18 months of execution, then every year.
* 11: regulation by portaria within 90 days of entry into force.
* 12: cooperative pilot projects (protocol within 30 days, 25 % non-repayable grant for rehabilitation, surface right
  never under 75 years with reversion to the State, six-month deadline of n.º 7).
* 23: credit line for coercive works (ceiling 150 000 000 €, same 45-day deadline).
* 34: cap on the initial rent of new housing leases (coefficient 1,02, scope via the Portaria 176/2019 limits,
  missed annual updates within three years, 2023 coefficient 1,0543, works up to 15 % a year, once per calendar year),
  with its time window from art. 54 n.º 2.
* 41: 60-day deadline for the integrated information system.
* 42: end of new investment residence permits, renewal of existing ones, family reunification, permanent permit,
  conversion and minimum stay (7 days in the first year, 14 days per later two-year period).
* 47: ASF report deadline (end of 2023).
* 50: IRS exclusion of gains reinvested in amortising own-home credit (conditions, 3-month deadline, partial
  reinvestment, 2022-2024 window, n.º 5 deadline for earlier transmissions), suspension of the art. 10 n.º 5 b) CIRS
  period (n.º 6), transitional rate rule (n.º 7-8), VAT verba 2.23 exceptions (n.º 9), substitute return deadline
  (n.º 10), the n.º 12 window.
* 54: production of effects (120 days; art. 34 until 2029-12-31; 2024-01-01).

## Modelling choices and readings
* Entry into force: art. 55 ("dia seguinte ao da sua publicação"), publication 2023-10-06 (DR header), so
  2023-10-07 (`entryIntoForce`). All deadlines "a contar da entrada em vigor" are counted from that day with
  `Date.addDays`; month periods use `addMonths` (same day of the month, clamped to the last day).
* 6 n.º 2 / 23 n.º 2: "no prazo de 45 dias ... ou, quando posterior, na data da aprovação das condições": reading A
  compares the approval date with the end of the 45 days (deadline = later of the two), reading B with entry into force.
  `promotion_readings_differ` shows they differ exactly when approval falls inside the 45 days.
* 7 / 9: a surface right may be ceded for less than 90 years (art. 7 n.º 2, maximum), while the affectation lasts at
  least 90 years (art. 9 n.º 1 a)). `affectation_outlasts_short_surface_right`: for any shorter cession, the affectation
  outlives the beneficiary's right. Read as a burden on the fogos (which revert with the affectation), not a finding.
* 12 n.º 6 b) (≥ 75 years) is a separate regime from art. 7 n.º 2 (≤ 90 years, "ao abrigo do presente apoio");
  `coop_and_section_terms_overlap` only records that a 75-90 year cession satisfies both.
* 34 n.º 2: "contratos que excedam os limites gerais" is read as the new rent exceeding the Portaria limit for the
  typology (a parameter, the table is not in this act). The effective ceiling is therefore the larger of the limit and
  the capped rent (`effective_ceiling`); a rent at the limit is free even when it is far above 1,02 × last rent.
* 34 n.º 1 window: previous contract concluded in the five years before entry into force, read as
  [2018-10-07, 2023-10-07). Effects of art. 34 run from entry into force to 2029-12-31 (art. 54 n.º 2).
* 34 n.º 3-4: each missed update is (year, coefficient, first possible date); for 2023 the coefficient must be 1,0543,
  for other years it is a parameter (NRAU art. 24). The three-year limit is checked at the new contract's date.
* 34 n.º 5: "até ao limite anual de 15 %" is read as a monthly addition of at most 15 % of the capped rent, and not
  more than the works expenses spread over 12 months; "obras ... profundos" and the municipal certificate are inputs.
* 34 n.º 6: whether the 1,02 of n.º 1 counts as a "coeficiente" for the year of the new contract (so that no n.º 3
  coefficient of that same year can be added) is a flag; `once_per_year_readings_differ`.
* 41: "no prazo de 60 dias" names no trigger, and art. 41 sits in Secção II of Capítulo IV, which art. 54 n.º 1 a)
  puts into effect only 120 days after entry into force. Counted from entry into force, the deadline (2023-12-06)
  ends before the article produces effects (2024-02-04): `art41_deadline_before_effects`. Counted from the date of
  effects it is 2024-04-04. Noted, not a finding: the second reading is coherent.
* 50 n.º 2: "o valor remanescente é sujeito a tributação" is read either as the gain in proportion to the
  non-reinvested part (A) or as the non-reinvested amount capped by the gain (B); `partial_readings_differ`.
* 50 n.º 5 always lengthens the n.º 1 b) deadline for earlier transmissions (`n5_extends_deadline`).
* 50 n.º 6: the length of the art. 10 n.º 5 b) CIRS period is a parameter (days); the suspension window is
  [2020-01-01, 2022-01-01).
* 50 n.º 8: the new and previous rates are parameters (art. 72 CIRS is outside the batch). Contracts of five years or
  more that already had a lower rate fall under neither a) nor b); they keep the old rate until renewal by n.º 7.

## Findings
None.

## Left out
Art. 1 (object and list of amended acts: triaged). The guarantee limit of art. 106 n.º 3 Lei 24-D/2022 and
Lei 112/97 (art. 6 n.º 5, 23 n.º 5), the content of the portarias, the HCC price formula of art. 9 n.º 2 (parameter),
the protocol contents of art. 12 n.º 2, 4 a)-d), 5, 6 a), c)-g), 8, 9, art. 42 n.º 4 exceptions to art. 85 Lei 23/2007,
art. 50 n.º 3 (AT may require proof) and n.º 11 (pure remission to Lei 19/2022).
-/

namespace Law.Acts.Lei_56_2023.P007

open Law

/-! ## Common dates -/

/-- Source: Lei 56/2023 [decreto] art. 55 (vigor 1900-01-01). Entry into force on the day after publication
(DR n.º 194/2023 of 2023-10-06). -/
def entryIntoForce : Date := ⟨2023, 10, 7⟩

/-- Add `k` calendar months, keeping the day of the month and clamping to the month's last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Later of two dates. -/
def later (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ## Article 6 and 23: credit lines -/

/-- Source: Lei 56/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Global ceiling of the affordable-housing line:
250 000 000 €, in cents. -/
def housingLineCeiling : Cents := 25000000000

/-- Source: Lei 56/2023 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Global ceiling of the coercive-works line:
150 000 000 €, in cents. -/
def coerciveWorksLineCeiling : Cents := 15000000000

/-- Purposes eligible under art. 6 n.º 1. -/
inductive HousingPurpose | construction | rehabilitation | acquisitionForWorks | other
  deriving DecidableEq, Repr

/-- Source: Lei 56/2023 [decreto] art. 6 n.º 1 e 4 (vigor 1900-01-01). A financing is admissible if it is for
construction, rehabilitation (or acquisition for it) followed by renting, keeps the line under its ceiling, and the
renting is either direct or to a public entity that sub-lets to eligible candidates of its programmes. -/
def housingLineAdmissible (purpose : HousingPurpose) (followedByRenting : Bool)
    (alreadyCommitted amount : Cents) (renterIsPublicEntity subletToEligible : Bool) : Bool :=
  purpose != .other && followedByRenting && decide (alreadyCommitted + amount ≤ housingLineCeiling) &&
    (!renterIsPublicEntity || subletToEligible)

/-- Source: Lei 56/2023 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Financing of coercive works by a municipality
under arts. 89 ff. RJUE, within the 150 M€ ceiling. -/
def coerciveLineAdmissible (byMunicipality coerciveWorksRJUE : Bool) (alreadyCommitted amount : Cents) : Bool :=
  byMunicipality && coerciveWorksRJUE && decide (alreadyCommitted + amount ≤ coerciveWorksLineCeiling)

/-- Source: Lei 56/2023 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Promotion deadline, reading A: 45 days after
entry into force, or the approval date of the required conditions if that is later than the 45-day end.
Also art. 23 n.º 2 (same wording). -/
def promotionDeadlineA (approval : Date) : Date := later (entryIntoForce.addDays 45) approval

/-- Source: Lei 56/2023 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Promotion deadline, reading B: the approval date
if it is later than entry into force, otherwise 45 days after entry into force. Also art. 6 n.º 2. -/
def promotionDeadlineB (approval : Date) : Date :=
  if entryIntoForce.key < approval.key then approval else entryIntoForce.addDays 45

/-- The 45-day period ends on 2023-11-21. -/
theorem promotion_45_days : entryIntoForce.addDays 45 = ⟨2023, 11, 21⟩ := by decide +kernel

/-- The two readings differ for an approval inside the 45 days (B is shorter) and agree afterwards. -/
theorem promotion_readings_differ :
    promotionDeadlineA ⟨2023, 10, 20⟩ = ⟨2023, 11, 21⟩ ∧ promotionDeadlineB ⟨2023, 10, 20⟩ = ⟨2023, 10, 20⟩ ∧
    promotionDeadlineA ⟨2024, 1, 10⟩ = promotionDeadlineB ⟨2024, 1, 10⟩ := by decide +kernel

/-! ## Articles 7 and 9: surface right and affectation -/

/-- Source: Lei 56/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Maximum term of a surface-right cession (years). -/
def surfaceRightMaxYears : Nat := 90

/-- Source: Lei 56/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). A cession term is valid if it is positive and at
most 90 years; a renewal requires agreement of the parties and keeps the same purpose. -/
def cessionValid (years : Nat) : Bool := 0 < years && years ≤ surfaceRightMaxYears

/-- Source: Lei 56/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Renewal of the surface right. -/
def renewalValid (agreement samePurpose : Bool) (years : Nat) : Bool :=
  agreement && samePurpose && cessionValid years

/-- Kinds of transfer of ceded public property. -/
inductive Transfer | surfaceRight | fullOwnership
  deriving DecidableEq, Repr

/-- Source: Lei 56/2023 [decreto] art. 7 n.º 3 e 4 (vigor 1900-01-01). The surface right is transmissible if all
rights and duties (in particular the affectation to affordable renting) are kept; full ownership never passes to the
beneficiaries. -/
def transferAllowed : Transfer → (dutiesKept : Bool) → Bool
  | .surfaceRight, k => k
  | .fullOwnership, _ => false

/-- Source: Lei 56/2023 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Minimum affectation to affordable renting:
90 years (renewable) with a surface-right cession, 25 years otherwise. -/
def minAffectationYears (surfaceRightCeded : Bool) : Nat := if surfaceRightCeded then 90 else 25

/-- Source: Lei 56/2023 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Municipalities and IHRU have a right of preference
on a sale after the affectation period; the price is the HCC value at completion, updated by the monetary
correction factor (both inputs). Returns the preference price if the right exists. -/
def preferencePrice (surfaceRightCeded : Bool) (yearsElapsed : Nat) (isSale : Bool)
    (hccValueAtCompletion correctionFactorMilli : Nat) : Option Nat :=
  if isSale && minAffectationYears surfaceRightCeded ≤ yearsElapsed then
    some (hccValueAtCompletion * correctionFactorMilli / 1000)
  else none

/-- The affectation of art. 9 n.º 1 a) is never shorter than a valid surface right of art. 7 n.º 2, and equals it
only for a 90-year cession: any shorter cession leaves the affectation running after the right ends. -/
theorem affectation_outlasts_short_surface_right (years : Nat) (h : cessionValid years = true) :
    years ≤ minAffectationYears true ∧ (years = minAffectationYears true ↔ years = 90) := by
  simp [cessionValid, surfaceRightMaxYears] at h
  simp [minAffectationYears]; omega

/-! ## Articles 10 and 11 -/

/-- Source: Lei 56/2023 [decreto] art. 10 n.º 1 e 2 (vigor 1900-01-01). Months of execution at which an external
evaluation is due: 18, then every 12 months. -/
def evaluationDue (monthsOfExecution : Nat) : Bool :=
  18 ≤ monthsOfExecution && (monthsOfExecution - 18) % 12 == 0

/-- Source: Lei 56/2023 [decreto] art. 11 (vigor 1900-01-01). Deadline for the portaria regulating the section:
90 days after entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 90

theorem regulation_deadline_value : regulationDeadline = ⟨2024, 1, 5⟩ := by decide +kernel

/-! ## Article 12: cooperatives -/

/-- Source: Lei 56/2023 [decreto] art. 12 n.º 4 (vigor 1900-01-01). The protocol is concluded within 30 days after
entry into force. -/
def coopProtocolDeadline : Date := entryIntoForce.addDays 30

/-- Source: Lei 56/2023 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Six months after entry into force for developing
the cooperative models on public property. -/
def coopModelsDeadline : Date := addMonths entryIntoForce 6

/-- Source: Lei 56/2023 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Non-repayable public financing for rehabilitation
of existing housing: 25 % of the total construction cost (exact, in 10⁻⁵ cent). -/
def coopGrantScaled (rehabilitation : Bool) (totalConstructionCost : Cents) : Int :=
  if rehabilitation then scaled totalConstructionCost 25000 else 0

/-- Source: Lei 56/2023 [decreto] art. 12 n.º 6 b) (vigor 1900-01-01). The surface right is never under 75 years
and the lot and building revert to the State at its end. -/
def coopSurfaceTermValid (years : Nat) : Bool := 75 ≤ years

/-- The grant never exceeds the cost (for a non-negative cost). -/
theorem coopGrant_le_cost (r : Bool) (c : Cents) (h : 0 ≤ c) : coopGrantScaled r c ≤ c * 100000 := by
  unfold coopGrantScaled scaled; simp only [Cents] at *; cases r <;> simp <;> omega

theorem coop_and_section_terms_overlap (y : Nat) :
    (coopSurfaceTermValid y = true ∧ cessionValid y = true) ↔ (75 ≤ y ∧ y ≤ 90) := by
  simp [coopSurfaceTermValid, cessionValid, surfaceRightMaxYears]; omega

/-! ## Article 34: initial rent of new contracts -/

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Coefficient 1,02, in units of 1/10000. -/
def baseCoef : Nat := 10200

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 4 (vigor 1900-01-01). Coefficient for 2023: 1,0543 (1/10000). -/
def coef2023 : Nat := 10543

/-- Source: Lei 56/2023 [decreto] art. 54 n.º 2 (vigor 1900-01-01). Art. 34 produces effects until 2029-12-31. -/
def art34End : Date := ⟨2029, 12, 31⟩

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Start of the five-year window before entry
into force. -/
def art34WindowStart : Date := ⟨2018, 10, 7⟩

/-- A missed annual update of the previous contract (art. 34 n.º 3). -/
structure MissedUpdate where
  year : Nat
  coef : Nat       -- in 1/10000
  firstPossible : Date
  deriving Repr

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 3 e 4 (vigor 1900-01-01). A missed update may be applied if at most
three years have passed since it could first be applied, and the 2023 coefficient is 1,0543. -/
def missedUpdateValid (contractDate : Date) (u : MissedUpdate) : Bool :=
  decide (contractDate.key ≤ (⟨u.firstPossible.y + 3, u.firstPossible.m, u.firstPossible.d⟩ : Date).key) &&
    (u.year != 2023 || u.coef == coef2023)

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 6 (vigor 1900-01-01). Coefficients only once per calendar year:
no two missed updates share a year; under the strict reading the 1,02 of n.º 1 also uses up the year of the new
contract. -/
def oncePerYear (strict : Bool) (contractYear : Nat) (us : List MissedUpdate) : Bool :=
  let ys := us.map (·.year)
  (ys.eraseDups.length == ys.length) && (!strict || !ys.contains contractYear)

/-- Numerator and denominator of the capped rent: last × 1,02 × Π coefficients. -/
def capFraction (lastRent : Nat) (us : List MissedUpdate) : Nat × Nat :=
  us.foldl (fun (p : Nat × Nat) u => (p.1 * u.coef, p.2 * 10000)) (lastRent * baseCoef, 10000)

/-- Inputs of art. 34. -/
structure NewLease where
  date : Date
  housing : Bool
  prevContractDate : Option Date   -- conclusion date of the previous lease on the same property, if any
  lastRent : Nat                   -- last rent of that lease (cents)
  rent : Nat                       -- proposed initial rent (cents)
  portariaLimit : Nat              -- Portaria 176/2019 general limit for the typology (parameter)
  missed : List MissedUpdate
  deepWorksCertified : Bool        -- "obras de remodelação ou restauro profundos, devidamente atestadas"
  worksExpenses : Nat              -- expenses borne by the landlord (cents)
  worksAddition : Nat              -- monthly addition claimed for the works (cents)

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 1 e 2 (vigor 1900-01-01). The cap applies to a new housing lease within
the effects window of art. 54 n.º 2, on a property with a lease concluded in the five years before entry into force,
when the proposed rent exceeds the Portaria limit. -/
def art34Applies (c : NewLease) : Bool :=
  c.housing && decide (entryIntoForce.key ≤ c.date.key) && decide (c.date.key ≤ art34End.key) &&
  (match c.prevContractDate with
   | some p => decide (art34WindowStart.key ≤ p.key) && decide (p.key < entryIntoForce.key)
   | none => false) &&
  decide (c.portariaLimit < c.rent)

/-- Source: Lei 56/2023 [decreto] art. 34 n.º 1 a 6 (vigor 1900-01-01). The proposed rent is lawful: either the
article does not apply, or the missed updates are valid and once per year, the works addition is certified, at most
15 % of the capped rent and at most the expenses spread over 12 months, and rent ≤ capped rent + addition. -/
def rentLawful (strict : Bool) (c : NewLease) : Bool :=
  !art34Applies c ||
  (let (num, den) := capFraction c.lastRent c.missed
   c.missed.all (missedUpdateValid c.date) && oncePerYear strict c.date.y c.missed &&
   (c.worksAddition == 0 ||
     (c.deepWorksCertified && decide (c.worksAddition * 100 * den ≤ 15 * num) &&
      decide (c.worksAddition * 12 ≤ c.worksExpenses))) &&
   decide (c.rent * den ≤ num + c.worksAddition * den))

/-- Plain case of n.º 1-2: no missed updates, no works. The rent is lawful iff it is at most the Portaria limit or
at most 1,02 × last rent: the effective ceiling is the larger of the two. -/
theorem effective_ceiling (strict : Bool) (c : NewLease) (hh : c.housing = true)
    (hd1 : entryIntoForce.key ≤ c.date.key) (hd2 : c.date.key ≤ art34End.key)
    (p : Date) (hp : c.prevContractDate = some p) (hp1 : art34WindowStart.key ≤ p.key)
    (hp2 : p.key < entryIntoForce.key) (hm : c.missed = []) (hw : c.worksAddition = 0) :
    rentLawful strict c = true ↔ (c.rent ≤ c.portariaLimit ∨ c.rent * 10000 ≤ c.lastRent * 10200) := by
  simp [rentLawful, art34Applies, hh, hd1, hd2, hp, hp1, hp2, hm, hw, capFraction, baseCoef, oncePerYear]

/-- Cliff of n.º 2: with a last rent of 500 € and a Portaria limit of 1 000 €, a rent of 1 000 € is lawful while
1 000,01 € is not (the cap is 510 €). -/
theorem portaria_cliff :
    let mk (r : Nat) : NewLease := ⟨⟨2024, 3, 1⟩, true, some ⟨2020, 1, 1⟩, 50000, r, 100000, [], false, 0, 0⟩
    rentLawful false (mk 100000) = true ∧ rentLawful false (mk 100001) = false ∧
    rentLawful false (mk 51000) = true := by decide

/-- A missed coefficient of at least 1 never lowers the cap: a rent under the cap without it stays under the cap
with it. -/
theorem missed_coef_raises_cap (r num den c : Nat) (hc : 10000 ≤ c) (h : r * den ≤ num) :
    r * (den * 10000) ≤ num * c := by
  have h1 : r * den * 10000 ≤ num * 10000 := Nat.mul_le_mul_right _ h
  have h2 : num * 10000 ≤ num * c := Nat.mul_le_mul_left _ hc
  rw [← Nat.mul_assoc]; omega

/-- n.º 6: a 2023 missed update on a 2023 contract is allowed under the lax reading and refused under the strict one. -/
theorem once_per_year_readings_differ :
    oncePerYear false 2023 [⟨2023, 10543, ⟨2023, 1, 1⟩⟩] = true ∧
    oncePerYear true 2023 [⟨2023, 10543, ⟨2023, 1, 1⟩⟩] = false := by decide

/-! ## Article 41 and article 54 -/

/-- Source: Lei 56/2023 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Section II of Chapter IV (with exceptions) and
art. 53 c) and e) produce effects 120 days after entry into force. -/
def deferredEffectsDate : Date := entryIntoForce.addDays 120

/-- Source: Lei 56/2023 [decreto] art. 54 n.º 3 (vigor 1900-01-01). NRAU art. 15.º-LA produces effects on
2024-01-01. -/
def nrau15LAEffects : Date := ⟨2024, 1, 1⟩

/-- Source: Lei 56/2023 [decreto] art. 54 n.º 2 (vigor 1900-01-01). Art. 34 is in effect on a date between entry into
force and 2029-12-31. -/
def art34InEffect (d : Date) : Bool := decide (entryIntoForce.key ≤ d.key) && decide (d.key ≤ art34End.key)

/-- Source: Lei 56/2023 [decreto] art. 41 (vigor 1900-01-01). Deadline of 60 days for the integrated information
system; `fromEffects` counts it from the date art. 41 produces effects (art. 54 n.º 1 a)) instead of entry into
force. -/
def infoSystemDeadline (fromEffects : Bool) : Date :=
  (if fromEffects then deferredEffectsDate else entryIntoForce).addDays 60

theorem deferred_effects_value : deferredEffectsDate = ⟨2024, 2, 4⟩ := by decide +kernel

/-- Counted from entry into force, the art. 41 deadline ends before art. 41 produces effects. -/
theorem art41_deadline_before_effects :
    infoSystemDeadline false = ⟨2023, 12, 6⟩ ∧ (infoSystemDeadline false).key < deferredEffectsDate.key ∧
    infoSystemDeadline true = ⟨2024, 4, 4⟩ := by decide +kernel

/-! ## Article 42: investment residence permits -/

/-- Investment sub-paragraphs of art. 3 n.º 1 d) Lei 23/2007 named in art. 42 n.º 1. -/
inductive InvestmentType | i | ii | iii | iv | other
  deriving DecidableEq, Repr

/-- Source: Lei 56/2023 [decreto] art. 42 n.º 1 (vigor 1900-01-01). New applications under subparagraphs i), iii)
and iv) are not admitted from entry into force. -/
def newApplicationAdmitted (t : InvestmentType) (submitted : Date) : Bool :=
  !(t == .i || t == .iii || t == .iv) || decide (submitted.key < entryIntoForce.key)

/-- Kinds of request covered by art. 42 n.º 2-4. -/
inductive PermitRequest | renewal | familyReunification | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 56/2023 [decreto] art. 42 n.º 2 a 4 (vigor 1900-01-01). Renewal, family reunification (art. 98) and
the permanent permit (holders meeting art. 80) remain possible when the investment permit was granted under the
regime in force before entry into force. -/
def requestAdmitted (r : PermitRequest) (permitGranted : Date) (meetsArt80 : Bool) : Bool :=
  decide (permitGranted.key < entryIntoForce.key) &&
  (match r with
   | .permanent => meetsArt80
   | _ => true)

/-- Source: Lei 56/2023 [decreto] art. 42 n.º 5 (vigor 1900-01-01). After conversion into an entrepreneur permit, the
minimum stay is 7 days (consecutive or not) in the first year and 14 days in each later two-year period; `later`
lists the days in each two-year period. -/
def minimumStayMet (firstYearDays : Nat) (laterPeriods : List Nat) : Bool :=
  7 ≤ firstYearDays && laterPeriods.all (14 ≤ ·)

/-! ## Article 47 -/

/-- Source: Lei 56/2023 [decreto] art. 47 (vigor 1900-01-01). The ASF reports its conclusions to the Assembleia and
the Government by the end of 2023. -/
def asfReportOnTime (d : Date) : Bool := decide (d.key ≤ (⟨2023, 12, 31⟩ : Date).key)

/-! ## Article 50: transitional tax rules -/

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 4 (vigor 2024-01-01). Transmissions covered: 2022-01-01 to 2024-12-31. -/
def transmissionCovered (d : Date) : Bool :=
  decide ((⟨2022, 1, 1⟩ : Date).key ≤ d.key) && decide (d.key ≤ (⟨2024, 12, 31⟩ : Date).key)

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 1 b) e 5 (vigor 2024-01-01). Amortisation deadline: three months from
realisation, or, for transmissions before entry into force, three months after entry into force. -/
def amortisationDeadline (realisation : Date) : Date :=
  if realisation.key < entryIntoForce.key then addMonths entryIntoForce 3 else addMonths realisation 3

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 1 (vigor 2024-01-01). Full exclusion: covered transmission of building
land or a non-own-home dwelling, net realisation (after repaying the acquisition loan) fully applied in amortising
own-home credit (of the taxpayer, household or descendants) by the deadline. -/
def fullyExcluded (realisation amortisedOn : Date) (landOrNonOwnHome ownHomeCredit : Bool)
    (netRealisation amortised : Nat) : Bool :=
  transmissionCovered realisation && landOrNonOwnHome && ownHomeCredit &&
    decide (netRealisation ≤ amortised) && decide (amortisedOn.key ≤ (amortisationDeadline realisation).key)

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 2 (vigor 2024-01-01). Partial reinvestment, reading A: the taxable gain
is the gain in proportion to the non-reinvested part of the net realisation value (floored); a zero net value leaves nothing to reinvest. -/
def taxableGainA (gain netRealisation amortised : Nat) : Nat :=
  if netRealisation = 0 then 0 else gain * (netRealisation - min amortised netRealisation) / netRealisation

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 2 (vigor 2024-01-01). Partial reinvestment, reading B: the
non-reinvested amount is taxed, capped by the gain. -/
def taxableGainB (gain netRealisation amortised : Nat) : Nat :=
  min gain (netRealisation - min amortised netRealisation)

/-- Full reinvestment gives no taxable gain under both readings. -/
theorem full_reinvestment_zero (g n a : Nat) (h : n ≤ a) : taxableGainA g n a = 0 ∧ taxableGainB g n a = 0 := by
  unfold taxableGainA taxableGainB
  have : min a n = n := Nat.min_eq_right h
  rw [this]; constructor
  · split <;> simp
  · simp [Nat.sub_self]

/-- The readings of n.º 2 differ: gain 100 000 €, net value 300 000 €, half reinvested. -/
theorem partial_readings_differ :
    taxableGainA 10000000 30000000 15000000 = 5000000 ∧ taxableGainB 10000000 30000000 15000000 = 10000000 := by
  decide

/-- n.º 5 lengthens the deadline for every transmission before entry into force (from 2022 on). -/
theorem n5_extends_deadline (d : Date) (h1 : d.key < entryIntoForce.key) (hm1 : 1 ≤ d.m) (hm : d.m ≤ 12) :
    (addMonths d 3).key ≤ (amortisationDeadline d).key := by
  have he : addMonths entryIntoForce 3 = ⟨2024, 1, 7⟩ := by decide +kernel
  simp only [amortisationDeadline, if_pos h1, he]
  simp only [entryIntoForce, Date.key] at h1
  simp only [addMonths, Date.key]
  generalize Date.daysInMonth _ _ = D
  have : min d.d D ≤ d.d := Nat.min_le_left _ _
  omega

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 6 (vigor 2024-01-01). Reinvestment deadline of art. 10 n.º 5 b) CIRS
(length `periodDays`, a parameter) with its counting suspended from 2020-01-01 for two years: returns the day number
(`Date.toDays`) of the deadline. -/
def reinvestmentDeadlineDays (start periodDays : Nat) : Nat :=
  let s0 := (⟨2020, 1, 1⟩ : Date).toDays
  let s1 := (⟨2022, 1, 1⟩ : Date).toDays
  if s1 ≤ start then start + periodDays
  else if s0 ≤ start then s1 + periodDays
  else if start + periodDays < s0 then start + periodDays
  else start + periodDays + (s1 - s0)

/-- The suspension never shortens the period and adds at most the two years. -/
theorem suspension_bounds (start p : Nat) :
    start + p ≤ reinvestmentDeadlineDays start p ∧
    reinvestmentDeadlineDays start p ≤ start + p + ((⟨2022, 1, 1⟩ : Date).toDays - (⟨2020, 1, 1⟩ : Date).toDays) := by
  unfold reinvestmentDeadlineDays
  dsimp only
  repeat' split
  all_goals omega

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 10 (vigor 2024-01-01). Substitute return under the n.º 6 suspension:
due by the end of 2024 where the gains were already taxed. -/
def substituteReturnOnTime (alreadyTaxed : Bool) (filed : Date) : Bool :=
  !alreadyTaxed || decide (filed.key ≤ (⟨2024, 12, 31⟩ : Date).key)

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 7 e 8 (vigor 2024-01-01). Rate applicable to rental income on `d`:
the new art. 72 n.º 2 rate applies to new contracts and renewals from entry into force (n.º 7) and to contracts that
did not have a lower rate (n.º 8 b)); housing contracts under five years that had a lower rate keep it until the end
of the contract or its renewal, whichever comes first (n.º 8 a)). -/
def rentalIncomeRate (newRate oldRate : Rate) (newOrRenewedAfterEIF hadLowerRate underFiveYears : Bool)
    (d contractEnd : Date) (renewal : Option Date) : Rate :=
  let stop := match renewal with | some r => if r.key < contractEnd.key then r else contractEnd | none => contractEnd
  if hadLowerRate then
    if underFiveYears then (if d.key < stop.key then oldRate else newRate)
    else (if newOrRenewedAfterEIF then newRate else oldRate)
  else newRate

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 9 (vigor 2024-01-01). Verba 2.23 of list I CIVA does not apply to
licensing, prior-communication or prior-information requests submitted before entry into force, nor to later
licensing or prior-communication requests under a favourable prior information in force. -/
def verba223Applies (submitted : Date) (isPIP underFavourablePIP : Bool) : Bool :=
  !(decide (submitted.key < entryIntoForce.key) ||
    (!isPIP && underFavourablePIP && decide (entryIntoForce.key ≤ submitted.key)))

/-- Source: Lei 56/2023 [decreto] art. 50 n.º 12 (vigor 2024-01-01). Window of n.º 12 for non-housing contracts and
n.º 8 housing contracts renewed after entry into force: 2023-10-07 to 2023-12-31. -/
def n12Window (d : Date) : Bool :=
  decide ((⟨2023, 10, 7⟩ : Date).key ≤ d.key) && decide (d.key ≤ (⟨2023, 12, 31⟩ : Date).key)

/-- The n.º 12 window opens on the day of entry into force. -/
theorem n12_window_starts_at_eif : n12Window entryIntoForce = true ∧ n12Window ⟨2023, 10, 6⟩ = false := by decide

end Law.Acts.Lei_56_2023.P007
