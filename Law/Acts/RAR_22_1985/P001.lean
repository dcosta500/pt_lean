import Law.Common

/-!
# Act of Accession of Spain (RAR 22/1985, annex): transitional rules of Title II, part 2

## Articles formalized
Annex arts. 31 (elimination of customs duties between the Community and Spain), 32 (cap at the most-favoured-nation
duty), 37 and 39 (Spain's approach to the Common Customs Tariff and rounding), 43 and 44 (Spanish quotas and local
content), 45 (Community export quotas on copper scrap), 47 (patents), 50 n.º 2 (1970 Agreement), 51 (customs territory
for the value, nomenclature), 52 (steel restructuring), 53 (fixed element of the duty on agricultural goods),
56 and 57 (workers and their families), 60 (family benefits of Spanish workers), 62 to 64 (capital movements),
69, 70 and 72 (agricultural prices and compensatory amounts).
Triaged: 25, 33, 68.

## Modelling choices and readings
* Rates are milli-percent (`Law.Rate`), 90 % = 90000. Calendars are step functions of a `Law.Date`.
* Art. 31 and art. 37 n.º 1 are the same calendar seen from two sides: the residual duty is 100 % minus the cumulative
  reduction of art. 37 (`residual31_add_reduction37`). The reductions of art. 37 are read as cumulative parts of the
  ORIGINAL difference (10 + 12,5 + 15 + 15 + 12,5 + 12,5 + 12,5 = 90, and the CCT in full on 1 January 1993 closes the
  remaining 10). The other reading (each percentage taken from the difference still left) is `compound_reading_differs`.
* "não se afastem em mais de 15%" is measured against the CCT duty: |base - CCT| ≤ 15 % of the CCT duty.
* Rounding (art. 31 n.º 3 and art. 39 n.º 5) is to the first decimal of the rate, i.e. to a multiple of 100
  milli-percent, applied only to duties computed by a calendar; art. 31 truncates; art. 39 n.º 5 truncates when the
  Spanish duty approaches a CCT duty lower than the base duty and rounds up otherwise.
* Art. 43: "1.º ano ... 4.º ano" are the successive annual increases, the first applying at the start of 1987 (1986
  quotas are those of the annexes). Increases compound. The result is kept as an exact fraction, since the statute does
  not say how to round a quota.
* Art. 45 n.º 4: "durante os anos de 1986 e 1987 inferiores a 90%" is encoded as a test for each year (the natural
  reading) and as a test on the two years together; the first implies the second and not conversely.
* Art. 70: prices are exact fractions. "Preço comum" is a parameter. The proportional adjustment of the second
  clause of n.º 2 uses the next campaign's common price.
* Facts of judgment or outside the text (Commission decisions, minimal amounts, accession date, signature date) are
  inputs.

## Findings
None. Remarks, not findings: `fourth_increase_outside_derogation` (the 4th annual increase of annex IV quotas 6 to 9
would fall in 1990, after the derogation of art. 43 n.º 1 has ended, so that branch is never used);
`cliff_at_15_percent` (a base duty just above the 15 % margin gets a reduction of only 10 % of the gap, one just
below gets the CCT in full).

## Left out
Powers of the Council and the Commission (arts. 25, 32 2nd and 3rd paragraphs, 33, 37 n.º 1 last sentence on the other
Spanish measures, 39 n.ºs 2 to 4, 50 n.ºs 1 and 3, 52 2nd paragraph conditions, 56 n.º 2, 70 n.º 3 b), 72 n.º 6),
the calendar of art. 75 n.º 2 mentioned in art. 39 n.º 1 (not in the batch), the contents of annexes III, IV, VII, the accession date for art. 57 a) (assessments are taken to be after accession), art. 53 n.ºs 1, 4, 6 and the exact list of art. 60 n.º 2, annexes not in the DB.
-/

namespace Law.Acts.RAR_22_1985.P001

open Law

/-- Shorthand for a calendar date. -/
def D (y m d : Nat) : Date := ⟨y, m, d⟩

theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl
theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-! ## Art. 31: duties between the Community and Spain -/

/-- The calendar of art. 31 n.º 1 as a function of the date key `y*10000 + m*100 + d`. -/
def residualK (k : Nat) : Nat :=
  if k < 19860301 then 100000
  else if k < 19870101 then 90000
  else if k < 19880101 then 77500
  else if k < 19890101 then 62500
  else if k < 19900101 then 47500
  else if k < 19910101 then 35000
  else if k < 19920101 then 22500
  else if k < 19930101 then 10000
  else 0

/-- Source: RAR 22/1985 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Percentage (milli-percent) of the base duty still
charged between the Community and Spain: 90 %, 77,5 %, 62,5 %, 47,5 %, 35 %, 22,5 %, 10 % on the dates of the
calendar (1 March 1986, then each 1 January from 1987 to 1992) and nothing from 1 January 1993; before 1 March 1986 the base duty. -/
def residual31 (t : Date) : Nat := residualK t.key

/-- Source: RAR 22/1985 [anexo] art. 31 n.ºs 1 to 3 (vigor 1900-01-01). Import duty rate (milli-percent) between the
Community and Spain on a given date: exempt from 1 March 1986 for the two cases of n.º 2 (travellers, small non-commercial
parcels), otherwise the base duty times the residual percentage of n.º 1, truncated to the first decimal (n.º 3). -/
def duty31 (base : Int) (t : Date) (travellersExemption smallParcelExemption : Bool) : Int :=
  if (travellersExemption || smallParcelExemption) && decide (19860301 ≤ t.key) then 0
  else (base * (residual31 t : Int) / 10000000) * 100

theorem residualK_cases (k : Nat) :
    (k < 19860301 ∧ residualK k = 100000) ∨ (19860301 ≤ k ∧ k < 19870101 ∧ residualK k = 90000) ∨
    (19870101 ≤ k ∧ k < 19880101 ∧ residualK k = 77500) ∨ (19880101 ≤ k ∧ k < 19890101 ∧ residualK k = 62500) ∨
    (19890101 ≤ k ∧ k < 19900101 ∧ residualK k = 47500) ∨ (19900101 ≤ k ∧ k < 19910101 ∧ residualK k = 35000) ∨
    (19910101 ≤ k ∧ k < 19920101 ∧ residualK k = 22500) ∨ (19920101 ≤ k ∧ k < 19930101 ∧ residualK k = 10000) ∨
    (19930101 ≤ k ∧ residualK k = 0) := by
  unfold residualK
  repeat' split
  all_goals omega

theorem residualK_antitone (a b : Nat) (h : a ≤ b) : residualK b ≤ residualK a := by
  have := residualK_cases a
  have := residualK_cases b
  omega

theorem residual31_antitone (s t : Date) (h : s ≤ t) : residual31 t ≤ residual31 s :=
  residualK_antitone _ _ h

/-- The seven reductions of art. 37 n.º 1 b) (cumulative parts of the gap) plus the 10 % of 1 January 1993 add up to 100 %. -/
theorem schedule_complete :
    [10000, 12500, 15000, 15000, 12500, 12500, 12500].sum + 10000 = 100000 := by decide

/-- The duty never rises over time (monotone in the date): exemption included. -/
theorem duty31_antitone (base : Int) (hb : 0 ≤ base) (s t : Date) (h : s ≤ t) (a b : Bool) :
    duty31 base t a b ≤ duty31 base s a b := by
  have h1 := residual31_antitone s t h
  have h2 : base * (residual31 t : Int) / 10000000 ≤ base * (residual31 s : Int) / 10000000 :=
    Int.ediv_le_ediv (by decide)
      (Int.mul_le_mul_of_nonneg_left (by exact_mod_cast h1) hb)
  have h3 : 0 ≤ base * (residual31 t : Int) / 10000000 :=
    Int.ediv_nonneg (Int.mul_nonneg hb (by omega)) (by decide)
  have h3s : 0 ≤ base * (residual31 s : Int) / 10000000 :=
    Int.ediv_nonneg (Int.mul_nonneg hb (by omega)) (by decide)
  have h' : s.key ≤ t.key := h
  unfold duty31
  by_cases hs : ((a || b) && decide (19860301 ≤ s.key)) = true
  · have ht : ((a || b) && decide (19860301 ≤ t.key)) = true := by
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hs ⊢
      exact ⟨hs.1, by omega⟩
    rw [if_pos hs, if_pos ht]
    exact Int.le_refl _
  · rw [if_neg hs]
    by_cases ht : ((a || b) && decide (19860301 ≤ t.key)) = true
    · rw [if_pos ht]; omega
    · rw [if_neg ht]; omega

/-- Source: RAR 22/1985 [anexo] art. 32 first paragraph (vigor 1900-01-01). The duty applied in the Community never exceeds
the duty applied to third countries that enjoy the most-favoured-nation clause. -/
def mfnCapRespected (applied mfn : Rate) : Bool := applied ≤ mfn

/-! ## Arts. 37 and 39: Spain's approach to the Common Customs Tariff -/

/-- The seven partial reductions of art. 37 n.º 1 b): (start date, part of the original gap closed from then, in milli-percent). -/
def increments37 : List (Date × Nat) :=
  [(D 1986 3 1, 10000), (D 1987 1 1, 12500), (D 1988 1 1, 15000), (D 1989 1 1, 15000),
   (D 1990 1 1, 12500), (D 1991 1 1, 12500), (D 1992 1 1, 12500)]

/-- The calendar of art. 37 n.º 1 as a function of the date key: running sum of `increments37`, all of it from 1993. -/
def reductionK (k : Nat) : Nat :=
  if k < 19860301 then 0
  else if k < 19870101 then 10000
  else if k < 19880101 then 22500
  else if k < 19890101 then 37500
  else if k < 19900101 then 52500
  else if k < 19910101 then 65000
  else if k < 19920101 then 77500
  else if k < 19930101 then 90000
  else 100000

/-- Source: RAR 22/1985 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Part (milli-percent) of the gap between the base duty
and the CCT / ECSC duty already closed: the sum of the reductions of `increments37` in force, and everything from
1 January 1993 ("integralmente"). -/
def reduction37 (t : Date) : Nat := reductionK t.key

/-- The step function `reduction37` is the running sum of the seven reductions listed in the article. -/
theorem reduction37_is_running_sum :
    increments37.all (fun p => reduction37 p.1 ==
      ((increments37.filter (fun q => decide (q.1 ≤ p.1))).map Prod.snd).sum) = true := by decide

/-- Art. 31 n.º 1 and art. 37 n.º 1 are the same calendar: what is not yet eliminated plus what is approached is 100 %. -/
theorem residual31_add_reduction37 (t : Date) : residual31 t + reduction37 t = 100000 := by
  have := residualK_cases t.key
  have h2 : (t.key < 19860301 ∧ reductionK t.key = 0) ∨ (19860301 ≤ t.key ∧ t.key < 19870101 ∧ reductionK t.key = 10000) ∨
    (19870101 ≤ t.key ∧ t.key < 19880101 ∧ reductionK t.key = 22500) ∨ (19880101 ≤ t.key ∧ t.key < 19890101 ∧ reductionK t.key = 37500) ∨
    (19890101 ≤ t.key ∧ t.key < 19900101 ∧ reductionK t.key = 52500) ∨ (19900101 ≤ t.key ∧ t.key < 19910101 ∧ reductionK t.key = 65000) ∨
    (19910101 ≤ t.key ∧ t.key < 19920101 ∧ reductionK t.key = 77500) ∨ (19920101 ≤ t.key ∧ t.key < 19930101 ∧ reductionK t.key = 90000) ∨
    (19930101 ≤ t.key ∧ reductionK t.key = 100000) := by
    unfold reductionK
    repeat' split
    all_goals omega
  unfold residual31 reduction37
  omega

/-- Source: RAR 22/1985 [anexo] art. 39 n.º 5 (vigor 1900-01-01). Rounding to the first decimal of a rate in milli-percent
given as `n` in units of 10⁻⁵ milli-percent: down when `down`, up otherwise. -/
def roundFirstDecimal (n : Int) (down : Bool) : Int :=
  if down then (n / 10000000) * 100 else ((n + 9999999) / 10000000) * 100

/-- Source: RAR 22/1985 [anexo] art. 37 n.º 1 and art. 39 n.º 5 (vigor 1900-01-01). Duty rate (milli-percent) applied by Spain
to third countries: base duty before 1 March 1986; from then the CCT duty if the base duty is within 15 % of it (a), otherwise
the base duty with its difference to the CCT cut by the reduction in force (b), rounded as in art. 39 n.º 5; the CCT in full
from 1 January 1993 and, for civil-aircraft products, from 1 March 1986 (n.º 2). -/
def duty37 (base cet : Int) (t : Date) (civilAircraftProduct : Bool) : Int :=
  if t < D 1986 3 1 then base
  else if D 1993 1 1 ≤ t then cet
  else if civilAircraftProduct then cet
  else if (base - cet).natAbs * 100 ≤ 15 * cet.natAbs then cet
  else
    roundFirstDecimal (cet * 100000 + (base - cet) * (100000 - (reduction37 t : Int))) (decide (cet < base))

/-- Same schedule with reductions compounded on the remaining gap (the reading not adopted). Gap left after the `k`
reductions of art. 37 n.º 1 b), in milli-percent of the original gap. -/
def compoundGapLeft : List Nat → Nat
  | [] => 100000
  | p :: ps => (100000 - p) * compoundGapLeft ps / 100000

/-- After the three steps up to 1 January 1988 the compounded reading leaves 66,9 % of the gap, the additive reading used leaves 62,5 %. -/
theorem compound_reading_differs :
    compoundGapLeft [10000, 12500, 15000] ≠ 100000 - (10000 + 12500 + 15000) := by decide

/-- Cliff at the 15 % margin: with a CCT duty of 10 %, a base duty of 11,5 % (exactly 15 % above) is replaced by the CCT
duty on 1 March 1986, a base duty of 11,6 % keeps a duty of 11,4 %. -/
theorem cliff_at_15_percent :
    duty37 11500 10000 (D 1986 3 1) false = 10000 ∧ duty37 11600 10000 (D 1986 3 1) false = 11400 := by decide

/-- From 1 January 1993 Spain applies the CCT whatever the base duty (art. 37 n.º 1 last paragraph). -/
theorem duty37_final (base cet : Rate) (t : Date) (h : D 1993 1 1 ≤ t) (a : Bool) : duty37 base cet t a = cet := by
  unfold duty37
  simp only [lt_iff, le_iff, D, Date.key] at *
  repeat' split
  all_goals first | rfl | omega

/-- Before the first reduction the base duty applies unchanged. -/
theorem duty37_initial (base cet : Rate) (t : Date) (h : t < D 1986 3 1) (a : Bool) : duty37 base cet t a = base := by
  unfold duty37
  simp [h]

/-- With the rounding of art. 39 n.º 5 the duty of case b) stays between the CCT duty and the base duty when both are whole tenths. -/
theorem duty37_between (base cet : Int) (t : Date) (hc : cet % 100 = 0) (hb : base % 100 = 0)
    (hlt : cet < base) (hd : ¬ t < D 1986 3 1) (hn : ¬ D 1993 1 1 ≤ t) :
    cet ≤ duty37 base cet t false ∧ duty37 base cet t false ≤ base := by
  have h1 : reduction37 t ≤ 100000 := by
    have := residual31_add_reduction37 t; omega
  have e : decide (cet < base) = true := by simp [hlt]
  have hp0 : 0 ≤ (base - cet) * (100000 - (reduction37 t : Int)) :=
    Int.mul_nonneg (by omega) (by omega)
  have hp1 : (base - cet) * (100000 - (reduction37 t : Int)) ≤ (base - cet) * 100000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  unfold duty37 roundFirstDecimal
  simp only [hd, hn, e, if_false, if_true, Bool.false_eq_true]
  generalize (base - cet) * (100000 - (reduction37 t : Int)) = q at hp0 hp1
  have : (base - cet) * 100000 = base * 100000 - cet * 100000 := by rw [Int.sub_mul]
  split
  · exact ⟨Int.le_refl _, by omega⟩
  · omega

/-- Source: RAR 22/1985 [anexo] art. 39 n.º 1 (vigor 1900-01-01). When the Spanish duty and the CCT duty are of a different
nature, the Spanish element is reduced to zero and the CCT element built up from zero on the calendar of art. 37 (shares in
milli-percent of each element: Spanish, CCT). -/
def mixedShares (t : Date) : Nat × Nat := (100000 - reduction37 t, reduction37 t)

/-- Source: RAR 22/1985 [anexo] art. 39 n.º 3 (vigor 1900-01-01). From 1 March 1986 Spain applies the nomenclature of the CCT and of the ECSC tariff. -/
def appliesCCTNomenclature (t : Date) : Bool := !decide (t < D 1986 3 1)

/-! ## Art. 43: Spanish import quotas -/

/-- Unit in which a quota is expressed. -/
inductive QuotaUnit | ecu | volume
  deriving DecidableEq, Repr

/-- A quota of annex III, or quota number `n` of annex IV. -/
inductive Contingent | annexIII | annexIV (n : Nat)
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Annual increase (percent) applied at the start of the
`i`-th year after 1986 (`i` from 1): 25 % for quotas in ECU and 20 % for quotas in volume (annex III and annex IV quotas 1 to 5 and
10 to 14); 13, 18, 20, 20 % for annex IV quotas 6 to 9. `none` for a quota not covered. -/
def annualIncrease (c : Contingent) (u : QuotaUnit) (i : Nat) : Option Nat :=
  match c with
  | .annexIII => some (if u = .ecu then 25 else 20)
  | .annexIV n =>
    if (1 ≤ n ∧ n ≤ 5) ∨ (10 ≤ n ∧ n ≤ 14) then some (if u = .ecu then 25 else 20)
    else if 6 ≤ n ∧ n ≤ 9 then
      (match i with | 1 => some 13 | 2 => some 18 | 3 => some 20 | 4 => some 20 | _ => none)
    else none

/-- Source: RAR 22/1985 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Quota of year `1986 + k` as the fraction (numerator,
denominator) of the 1986 quota, each increase being added to the quota already increased. -/
def quotaFraction (q1986 : Nat) (c : Contingent) (u : QuotaUnit) : Nat → Option (Nat × Nat)
  | 0 => some (q1986, 1)
  | k + 1 => do
    let (n, d) ← quotaFraction q1986 c u k
    let p ← annualIncrease c u (k + 1)
    pure (n * (100 + p), d * 100)

/-- Source: RAR 22/1985 [anexo] art. 43 n.º 1 (vigor 1900-01-01). Spain may keep the quota in `year` while it is within the
derogation: until 31 December 1988 for annex III, until 31 December 1989 for annex IV. -/
def quotaMayBeMaintained (c : Contingent) (year : Nat) : Bool :=
  match c with
  | .annexIII => year ≤ 1988
  | .annexIV _ => year ≤ 1989

/-- Source: RAR 22/1985 [anexo] art. 43 n.º 4 (vigor 1900-01-01). First year in which Spain must liberalise a product:
if the Commission has declared by decision that imports in `year` and in `year + 1` were both below 90 % of the quota,
from the start of `year + 2`. -/
def liberalisedFrom (year importsY quotaY importsY1 quotaY1 : Nat) (commissionDecision : Bool) : Option Nat :=
  if commissionDecision && decide (importsY * 100 < 90 * quotaY) && decide (importsY1 * 100 < 90 * quotaY1)
  then some (year + 2) else none

/-- The 4th annual increase (1990) of annex IV quotas 6 to 9 lies outside the derogation (which ends in 1989). -/
theorem fourth_increase_outside_derogation (n year : Nat) (h : quotaMayBeMaintained (.annexIV n) year = true) :
    year - 1986 < 4 := by
  unfold quotaMayBeMaintained at h
  simp at h
  omega

/-- Quota 6 of annex IV in 1989, in ECU, from a 1986 quota of 1000: 1000 x 1,13 x 1,18 x 1,20. -/
theorem quota_annexIV_6_1989 :
    quotaFraction 1000 (.annexIV 6) .ecu 3 = some (1000 * 113 * 118 * 120, 1000000) := by decide

/-! ## Art. 44: local content in Spanish car parts -/

/-- Source: RAR 22/1985 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Spain may maintain, until 31 December 1989, a national
content level of at most 60 % for parts, components and accessories for passenger cars (excluding buses of subheading 87.02 A I b)). -/
def localContentWithinDerogation (levelPercent : Nat) (t : Date) (passengerCarPart : Bool) : Bool :=
  passengerCarPart && decide (levelPercent ≤ 60) && decide (t ≤ D 1989 12 31)

/-- Source: RAR 22/1985 [anexo] art. 44 n.º 2 (vigor 1900-01-01). The level is the same for national makers of other Member
States established in Spain and for all Spanish makers, and their treatment is not less favourable than that of third-country makers. -/
def localContentTreatmentLawful (levelOtherMsMakersInSpain levelSpanishMakers : Nat) (lessFavourableThanThirdCountryMakers : Bool) : Bool :=
  decide (levelOtherMsMakersInSpain = levelSpanishMakers) && !lessFavourableThanThirdCountryMakers

/-! ## Art. 45: Community export quotas to Spain -/

/-- The two products of art. 45 n.º 3. -/
inductive CopperProduct | ashesAndResidues | scrapAndWaste
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 45 n.º 3 (vigor 1900-01-01). Quota for 1986 in tonnes: 5000 t for copper ashes and
residues (ex 26.03), 14000 t for copper scrap and waste (ex 74.01). -/
def quota1986 : CopperProduct → Nat
  | .ashesAndResidues => 5000
  | .scrapAndWaste => 14000

/-- Source: RAR 22/1985 [anexo] art. 45 n.º 3 (vigor 1900-01-01). Quota of a year in tonnes: from the 2nd year 10 % more at
the start of each year, each increase added to the quota already increased (exact for 1986 to 1988). -/
def quota45 (p : CopperProduct) (year : Nat) : Nat := quota1986 p * 11 ^ (year - 1986) / 10 ^ (year - 1986)

/-- Source: RAR 22/1985 [anexo] art. 45 n.º 1 (vigor 1900-01-01). The Community may keep export quotas on these products
until 31 December 1988. -/
def exportQuotaMayBeKept (t : Date) : Bool := decide (t ≤ D 1988 12 31)

/-- Source: RAR 22/1985 [anexo] art. 45 n.º 4 (vigor 1900-01-01). The restriction is abolished on 1 January 1988 if the
exports of both 1986 and 1987 were below 90 % of the open quota (reading: each year separately). -/
def abolished1988Each (exports86 quota86 exports87 quota87 : Nat) : Bool :=
  decide (exports86 * 100 < 90 * quota86) && decide (exports87 * 100 < 90 * quota87)

/-- Source: RAR 22/1985 [anexo] art. 45 n.º 4 (vigor 1900-01-01). Same test on the two years taken together (alternative reading). -/
def abolished1988Together (exports86 quota86 exports87 quota87 : Nat) : Bool :=
  decide ((exports86 + exports87) * 100 < 90 * (quota86 + quota87))

theorem quota45_exact (p : CopperProduct) (y : Nat) (h1 : 1986 ≤ y) (h2 : y ≤ 1988) :
    quota45 p y * 10 ^ (y - 1986) = quota1986 p * 11 ^ (y - 1986) := by
  have : y = 1986 ∨ y = 1987 ∨ y = 1988 := by omega
  rcases this with rfl | rfl | rfl <;> cases p <;> decide

theorem abolished_each_implies_together (a b c d : Nat) :
    abolished1988Each a b c d = true → abolished1988Together a b c d = true := by
  unfold abolished1988Each abolished1988Together
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The two readings of n.º 4 differ: copper ashes exported 2500 t in 1986 and 5225 t in 1987 (quotas 5000 and 5500). -/
theorem readings_of_45_4_differ :
    abolished1988Together 2500 (quota45 .ashesAndResidues 1986) 5225 (quota45 .ashesAndResidues 1987) = true ∧
    abolished1988Each 2500 (quota45 .ashesAndResidues 1986) 5225 (quota45 .ashesAndResidues 1987) = false := by decide

/-! ## Art. 47: patents -/

/-- Source: RAR 22/1985 [anexo] art. 47 n.ºs 1 and 2 (vigor 1900-01-01). The holder (or legal successor) of a chemical,
pharmaceutical or plant-protection product patent registered in a Member State when no product patent could be obtained in
Spain may rely on it to prevent import and marketing in the present Member States where the product is patent-protected, even
if the product was first marketed in Spain by him or with his consent; the right can be invoked until 3 years after Spain
introduced product patents (the end date is the same day and month three years later). -/
def mayBlockParallelImport (chemPharmaOrPlantProduct patentFiledWhenSpainHadNoProductPatent protectedInImportingState : Bool)
    (t : Date) (spainIntroducedProductPatents : Option Date) : Bool :=
  chemPharmaOrPlantProduct && patentFiledWhenSpainHadNoProductPatent && protectedInImportingState &&
  (match spainIntroducedProductPatents with
   | none => true
   | some s => decide (t ≤ D (s.y + 3) s.m s.d))

/-! ## Art. 50 n.º 2 and art. 51 -/

/-- Source: RAR 22/1985 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Until 28 February 1986 inclusive the customs rules of the 1970
Agreement continue to apply to trade between the Community and Spain. -/
def agreement1970Applies (t : Date) : Bool := decide (t ≤ D 1986 2 28)

/-- For every valid date the 1970 Agreement applies exactly when the date is before 1 March 1986, the day on which the
calendar of art. 31 begins: no gap, no overlap. -/
theorem agreement1970_until_art31 (t : Date) (hv : t.valid = true) :
    agreement1970Applies t = true ↔ t < D 1986 3 1 := by
  unfold agreement1970Applies
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  simp only [lt_iff, le_iff, D, Date.key, decide_eq_true_eq]
  have h31 : Date.daysInMonth t.y t.m ≤ 31 := by
    unfold Date.daysInMonth
    repeat' split
    all_goals omega
  by_cases hy : t.y = 1986 ∧ t.m = 2
  · obtain ⟨hy, hm⟩ := hy
    rw [hy, hm] at h4
    have : t.d ≤ 28 := by simpa [Date.daysInMonth, Date.isLeap] using h4
    omega
  · omega

/-- Source: RAR 22/1985 [anexo] art. 51 n.º 1 (vigor 1900-01-01). For the customs value the territory is the one defined in
the Community and Spain on 31 December 1985, until 31 December 1992 for industrial products and until 31 December 1995 for
agricultural products. -/
def customsTerritoryFrozen (agricultural : Bool) (t : Date) : Bool :=
  if agricultural then decide (t ≤ D 1995 12 31) else decide (t ≤ D 1992 12 31)

/-- Source: RAR 22/1985 [anexo] art. 51 n.º 2 (vigor 1900-01-01). From 1 March 1986 Spain applies the nomenclature of the CCT
and of the ECSC tariff in intra-Community trade. -/
def appliesNomenclatureIntraCommunity (t : Date) : Bool := !decide (t < D 1986 3 1)

/-! ## Art. 52: steel restructuring -/

/-- Source: RAR 22/1985 [anexo] art. 52 (vigor 1900-01-01). Last day of Spain's period to finish restructuring its steel
industry: three years from accession, which the Commission may shorten after a favourable opinion of the Council. -/
def steelRestructuringDeadline (accession : Date) (commissionShortenedTo : Option Date) (councilFavourable : Bool) : Date :=
  let nominal := D (accession.y + 3) accession.m accession.d
  match commissionShortenedTo with
  | some s => if councilFavourable && decide (s < nominal) then s else nominal
  | none => nominal

/-! ## Art. 53: fixed element of duties on goods of Regulation 3033/80 -/

/-- Source: RAR 22/1985 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Fixed element of the duty on imports into Spain from the
Community: the base duty minus the mobile element adjusted by the compensatory amount (`compensatory` is positive when
added); for the goods of annex VII, the duty listed there. -/
def fixedElementFromCommunity (baseDuty mobile compensatory : Int) (annexVIIDuty : Option Int) : Int :=
  match annexVIIDuty with
  | some d => d
  | none => baseDuty - (mobile + compensatory)

/-- Source: RAR 22/1985 [anexo] art. 53 n.º 3 (vigor 1900-01-01). Fixed element of the duty on imports into Spain from
third countries: the higher of (base duty on third countries minus the adjusted mobile element) and (the fixed element
from the Community plus the fixed element of the CCT, or the preferential one for GSP countries). -/
def fixedElementFromThirdCountries (baseDutyThird mobile compensatory fixedFromCommunity fixedCCT : Int) : Int :=
  max (baseDutyThird - (mobile + compensatory)) (fixedFromCommunity + fixedCCT)

/-- If Spain's base duty on third countries is not below the one on the Community, the third-country fixed element is never lower than the one for Community goods (preference preserved). -/
theorem third_country_not_below_community (baseC baseT mobile comp fixedCCT : Int) (hb : baseC ≤ baseT) :
    fixedElementFromCommunity baseC mobile comp none ≤
      fixedElementFromThirdCountries baseT mobile comp (fixedElementFromCommunity baseC mobile comp none) fixedCCT := by
  unfold fixedElementFromCommunity fixedElementFromThirdCountries
  simp only
  omega

/-- Source: RAR 22/1985 [anexo] art. 53 n.º 5 (vigor 1900-01-01). Fixed element in trade with the Community: eliminated on the
calendar of art. 31 (including its rounding). Fixed element on third-country imports: approached to the CCT fixed element on
the calendar of art. 37. -/
def fixedElementIntraCommunityAt (fixed : Int) (t : Date) : Int := duty31 fixed t false false

/-- Source: RAR 22/1985 [anexo] art. 53 n.º 5 (vigor 1900-01-01). Approach of the Spanish fixed element on third-country
imports to the fixed element of the CCT, on the calendar of art. 37. -/
def fixedElementThirdAt (fixed fixedCCT : Int) (t : Date) : Int := duty37 fixed fixedCCT t false

/-- Source: RAR 22/1985 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Spain may subject annex VII products and spirits of
subheading 22.09 C to Community statistical surveillance for 7 years (counted from accession, since the text names no start), purely for statistics, without delaying
the import. -/
def statisticalSurveillanceLawful (annexVIIOrSpirit : Bool) (accession t : Date) (delaysImport : Bool) : Bool :=
  annexVIIOrSpirit && decide (t ≤ D (accession.y + 7) accession.m accession.d) && !delaysImport

/-! ## Arts. 56 and 57: workers -/

/-- State of host or nationality, for the transitional rules on workers. -/
inductive Party | spain | luxembourg | otherMemberState
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Arts. 1 to 6 of Regulation 1612/68 apply between Spain and
the other Member States only from 1 January 1993. -/
def regulation1612Arts1to6Apply (t : Date) : Bool := !decide (t < D 1993 1 1)

/-- Source: RAR 22/1985 [anexo] art. 56 n.º 1 (vigor 1900-01-01). A host State may keep a national or bilateral rule
requiring prior authorisation for immigration to take up employment: until 31 December 1992 for Spain towards nationals of
other Member States and for the others towards Spanish nationals; until 31 December 1995 between Spain and Luxembourg (Spain towards
Luxembourg nationals and Luxembourg towards Spanish nationals). -/
def mayKeepPriorAuthorisation (host nationality : Party) (t : Date) : Bool :=
  match host, nationality with
  | .spain, .luxembourg => decide (t ≤ D 1995 12 31)
  | .luxembourg, .spain => decide (t ≤ D 1995 12 31)
  | .spain, .spain => false
  | .spain, _ => decide (t ≤ D 1992 12 31)
  | _, .spain => decide (t ≤ D 1992 12 31)
  | _, _ => false

/-- Facts about a worker's family member for art. 57. -/
structure FamilyCase where
  /-- Legally settled with the worker in the Member State at the date of signature of the Act. -/
  settledBeforeSignature : Bool
  /-- Whole months of residence in that State. -/
  residenceMonths : Nat
  /-- Date on which the right is assessed. -/
  assessedOn : Date
  /-- The Spanish worker's family is outside the earlier date set by special bilateral agreements. -/
  limitedByBilateralDate : Bool
  /-- More favourable national or bilateral provisions give access. -/
  moreFavourableNationalRule : Bool

/-- Source: RAR 22/1985 [anexo] art. 57 n.ºs 1 and 2 (vigor 1900-01-01). Until 31 December 1990, a family member (of an employed
or self-employed worker) may take any paid activity: if settled with the worker before the signature, from accession (unless
limited by the bilateral earlier date for Spanish workers' families); if settled after signature, after 3 years of residence,
reduced to 18 months from 1 January 1989; more favourable national rules are not prejudiced. -/
def familyMayWork (c : FamilyCase) : Bool :=
  (decide (c.assessedOn ≤ D 1990 12 31) &&
    (if c.settledBeforeSignature then !c.limitedByBilateralDate
     else decide ((if c.assessedOn < D 1989 1 1 then 36 else 18) ≤ c.residenceMonths)))
  || c.moreFavourableNationalRule

/-! ## Art. 60 -/

/-- Source: RAR 22/1985 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Arts. 73 n.ºs 1 and 3, 74 n.º 1 and 75 n.º 1 of Regulation
1408/71 (and arts. 86 and 88 of Regulation 574/72) do not apply to a Spanish worker employed in a Member State other than Spain
whose family lives in Spain, until the uniform solution of art. 99 enters into force and at the latest 31 December 1988; national
laws paying family benefits whatever the family's residence are not affected. -/
def regulation1408FamilyProvisionsDisapplied (spanishWorker workInOtherMemberState familyResidesInSpain : Bool)
    (t : Date) (uniformSolutionInForceFrom : Option Date) (nationalLawPaysRegardlessOfResidence : Bool) : Bool :=
  spanishWorker && workInOtherMemberState && familyResidesInSpain && !nationalLawPaysRegardlessOfResidence &&
  decide (t ≤ D 1988 12 31) &&
  (match uniformSolutionInForceFrom with | none => true | some u => decide (t < u))

/-! ## Arts. 62 to 64: capital movements -/

/-- Source: RAR 22/1985 [anexo] art. 62 (vigor 1900-01-01). Last day up to which Spain may postpone liberalising direct
investment by residents in firms of the other Member States: 31 December 1988 for the acquisition of securities, 31 December 1990 for real estate. -/
def directInvestmentPostponable (realEstate : Bool) (t : Date) : Bool :=
  if realEstate then decide (t ≤ D 1990 12 31) else decide (t ≤ D 1988 12 31)

/-- Source: RAR 22/1985 [anexo] art. 63 (vigor 1900-01-01). Spain may postpone until 31 December 1990 liberalising real-estate
investment by residents in other Member States, except as it relates to emigration under free movement of workers or the
right of establishment. -/
def realEstateInvestmentPostponable (t : Date) (relatedToEmigrationOrEstablishment : Bool) : Bool :=
  decide (t ≤ D 1990 12 31) && !relatedToEmigrationOrEstablishment

/-- Buyers of foreign listed securities in art. 64. -/
inductive Buyer64
  /-- Insurer, deposit bank or industrial bank: amount bought and increase in own funds, same unit. -/
  | insurerOrBank (purchase ownFundsIncrease : Nat)
  /-- Investment fund or company; whether the purchase is within the conditions of national rules. -/
  | investmentFund (withinNationalConditions : Bool)
  /-- Fixed-income securities issued by the Communities or the EIB. -/
  | communityFixedIncome
  /-- Any other buyer. -/
  | other

/-- Source: RAR 22/1985 [anexo] art. 64 (vigor 1900-01-01). Spain may postpone until 31 December 1988 liberalising purchases
of foreign listed securities, except those by insurers and banks up to 10 % of the increase in their own funds, by investment
funds within national conditions, and of Community or EIB fixed-income securities, which are free from accession. -/
def securitiesPurchasePostponable (b : Buyer64) (t : Date) : Bool :=
  decide (t ≤ D 1988 12 31) &&
  !(match b with
    | .insurerOrBank p inc => decide (p * 10 ≤ inc)
    | .investmentFund ok => ok
    | .communityFixedIncome => true
    | .other => false)

/-! ## Art. 69: minimal difference of prices -/

/-- Source: RAR 22/1985 [anexo] art. 69 n.º 2 (vigor 1900-01-01). The difference between the Spanish price and the common
price is minimal when it is at most 3 % of the common price. -/
def minimalPriceDifference (spanishPrice commonPrice : Int) : Bool :=
  decide ((spanishPrice - commonPrice).natAbs * 100 ≤ 3 * commonPrice.natAbs)

/-- Source: RAR 22/1985 [anexo] art. 69 n.º 1 (vigor 1900-01-01). At accession the common price may be applied in Spain for a
product whose price difference is minimal. -/
def mayApplyCommonPriceAtAccession (spanishPrice commonPrice : Int) : Bool := minimalPriceDifference spanishPrice commonPrice

/-! ## Art. 70: approach of prices -/

/-- A rational number (denominator positive). -/
structure Frac where
  num : Int
  den : Nat

/-- Equality of fractions. -/
def Frac.equiv (a b : Frac) : Prop := a.num * b.den = b.num * a.den

/-- Source: RAR 22/1985 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Spanish price below the common price: at the `k`-th
approximation (1 to 6) it rises by one seventh, sixth, fifth, quarter, third and half of the existing difference to the
common price `c` valid before that approximation (before the adjustment to the next common price). -/
def approachStep (k : Nat) (p : Frac) (c : Int) : Frac :=
  ⟨p.num * ((8 - k : Nat) - 1 : Int) + c * p.den, p.den * (8 - k)⟩

/-- Source: RAR 22/1985 [anexo] art. 70 n.º 2 (vigor 1900-01-01). The price so obtained is raised or lowered in proportion to
the change from the common price `c` to the common price `c'` of the next campaign. -/
def adjustToNextCommonPrice (x : Frac) (c c' : Int) : Frac := ⟨x.num * c', x.den * c.toNat⟩

/-- Source: RAR 22/1985 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Spanish price after the `k`-th approximation (k from 1
to 7) when it was below the common price; at the 7th the common price applies. -/
def priceAfterApproach (k : Nat) (p : Frac) (c c' : Int) : Frac :=
  if k = 7 then ⟨c', 1⟩ else adjustToNextCommonPrice (approachStep k p c) c c'

/-- Iteration with a constant common price (unadjusted steps). -/
def approachIter (c : Int) (p : Frac) : Nat → Frac
  | 0 => p
  | n + 1 => approachStep (n + 1) (approachIter c p n) c

/-- With an unchanged common price each of the six approximations closes exactly a seventh of the ORIGINAL gap, so that
the 7th brings the price to the common price: the fractions 1/7, 1/6, ..., 1/2 are equal instalments. -/
theorem equal_instalments (p c : Int) (k : Nat) (hk : k ≤ 6) :
    (approachIter c ⟨p, 1⟩ k).equiv ⟨7 * p + k * (c - p), 7⟩ := by
  have : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [approachIter, approachStep, Frac.equiv] <;> omega

/-- Source: RAR 22/1985 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Spanish price above the common price: it is kept at the level
of the previous article (68) and adapted only as needed so that the difference to the common price does not grow. -/
def highPriceAdaptationLawful (spanishBefore commonBefore spanishAfter commonAfter : Int) : Bool :=
  decide ((spanishAfter - commonAfter).natAbs ≤ (spanishBefore - commonBefore).natAbs)

/-- Source: RAR 22/1985 [anexo] art. 70 n.º 4 (vigor 1900-01-01). A decided deviation of the Spanish price from the one
resulting from n.º 2 may not exceed 10 % of the price change to be made, and is not allowed at the last approximation. -/
def deviationAllowed (deviation priceChange : Int) (approximation : Nat) : Bool :=
  decide (approximation ≠ 7) && decide (deviation.natAbs * 10 ≤ priceChange.natAbs)

/-! ## Art. 72: compensatory amounts -/

/-- Source: RAR 22/1985 [anexo] art. 72 n.ºs 1, 2 and 5 (vigor 1900-01-01). Compensatory amount: the difference between the
Spanish price and the common price, corrected for the effect of the national aids permitted by art. 80 (`aidCorrection`, signed,
as the text gives no formula); none if minimal (n.º 2); not above the total levied on most-favoured-nation third-country
imports unless the Council derogates (n.º 5). -/
def compensatoryAmount (spanishPrice commonPrice aidCorrection : Int) (minimal : Bool) (mfnTotalLevied : Int)
    (councilDerogatesCap : Bool) : Int :=
  if minimal then 0
  else
    if councilDerogatesCap then (spanishPrice - commonPrice).natAbs + aidCorrection
    else min ((spanishPrice - commonPrice).natAbs + aidCorrection) mfnTotalLevied

/-- Source: RAR 22/1985 [anexo] art. 72 n.º 3 b) (vigor 1900-01-01). Levy or refund in trade with third countries after the
compensatory amount is subtracted (`reduce`) or added; customs duties are never reduced by it. -/
def adjustedByCompensatory (levy compensatory : Int) (isCustomsDuty reduce : Bool) : Int :=
  if reduce then (if isCustomsDuty then levy else levy - compensatory) else levy + compensatory

/-- The compensatory amount never exceeds the cap of n.º 5 unless the Council derogates. -/
theorem compensatory_capped (s c a m : Int) (mini : Bool) :
    compensatoryAmount s c a mini m false ≤ max 0 m := by
  unfold compensatoryAmount
  simp only [Bool.false_eq_true, if_false]
  repeat' split
  all_goals omega

end Law.Acts.RAR_22_1985.P001
