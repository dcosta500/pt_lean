import Law.Common

/-!
# DL 26/2008 (regime público de capitalização, "certificados de reforma"), batch 007

## Articles formalized (all in [corpo])
Art. 8 (permanence and annual renewal), 11 (contributory base), 12 (contribution rate), 16 (suspension of the
contributory obligation), 19 (right to the complement), 22 (transmission on death), 36 (when adhesion takes effect),
38 (annual communication), 41 (right of option).

## Modelling choices and readings
* Months are absolute indices `y * 12 + (m - 1)` (`Nat`), so January of year `y` is `y * 12` and March is
  `y * 12 + 2`. Statute periods counted "no mês seguinte" are `m + 1`.
* Art. 8: the first period runs from the month adhesion takes effect up to the first March strictly after it
  (`firstRenewal`); later periods are 12 months. n.º 2 says the first period may be shorter than a year "no ano de
  adesão"; with renewals always in March, an adhesion in April–December gives a first period that ends in March of
  the following year (still under 12 months). This is read as covered by n.º 2 (note, not a finding).
* Art. 11: the reference window for a base fixed at month `A` is the 12 months before "o 2.º mês anterior", i.e.
  `A - 14 … A - 3`. Each month's value is `Option Cents` (`none` = no remuneration registered; n.º 2 equivalence
  registrations are just `some` values). "A média dos valores" has two readings: average over the months with a
  registered value (`avgRecorded`, used) or over all 12 months (`avgTwelve`); they differ as soon as one month is
  missing (`base_readings_differ`). Averages are floored to the cent (the statute does not round).
  n.º 4 refers only to the n.º 1 criterion: for an annual redefinition with no remuneration in the window the text
  gives no value; we fall back to the base declared at adhesion (n.º 3) — a reading.
  "Data da adesão" is taken as the month the adhesion takes effect (art. 36).
* Art. 12 n.º 2: the age condition is checked when the rate is chosen (adhesion or renewal).
* Art. 16: the effect month is `none` where the article states none (alíneas e) and h), oficiosa verification or
  art. 10 n.º 4); n.º 8 (no prior hearing) is procedural and not modelled. Judgment facts are `Bool` inputs.
* Art. 22 n.º 2: payment months are counted from 1; a death after the right is acquired but before the first payment
  (k = 0) is put in the first band (a reading). Amounts are in 10⁻⁵ cent (`Law.scaled`).
* Art. 41 n.º 2: "no prazo de 90 dias" is counted in calendar days from the award / recognition date, inclusive.
  n.º 4 (which plans receive a transfer) and n.º 5 (unit value of the month of rescue) are not computed.
* Art. 19 n.º 3 and 41 n.º 3 take the annuity value as an input (it comes from the fund management regulation).

## Notes (not findings)
* Art. 41 n.º 4 cites "alínea c) do n.º 1 do artigo 5.º", but art. 5 has no numbered paragraphs (one paragraph with
  alíneas a)–c)). The intended target (art. 5 c), transfer to children/spouse plans) is unambiguous.
* Art. 38 communicates in January the contribution "a vigorar nos 12 meses seguintes", while the redefined base only
  takes effect in March (art. 11 n.º 4) and the rate may change at the March renewal (art. 12 n.º 3); the text itself
  says the communicated value uses the rate then applied. An information duty only; changes no rule.
* Art. 16 n.º 5 (voluntary suspension in March "sem prejuízo do artigo 8.º") never conflicts with the permanence
  rule: the effect month is always a renewal month (`voluntary_suspension_at_renewal`).
* Art. 12 n.º 3 rate changes and art. 8 renewals coincide exactly (`rate_change_iff_renewal`).

## Findings
None.

## Left out
Art. 16 n.º 8; art. 41 n.º 4, 5; art. 44 (triaged: Government's 30-day mandate to approve portarias).
-/

namespace Law.Acts.DL_26_2008.P007

open Law

/-- Absolute month index `y * 12 + (m - 1)` (month indices are plain `Nat` throughout). -/

def monthIx (y m : Nat) : Nat := y * 12 + (m - 1)

def monthOfDate (d : Date) : Nat := monthIx d.y d.m

/-! ### Art. 8 — permanence and renewal -/

/-- Source: DL 26/2008 [corpo] art. 8 n.º 1 a 3 (vigor 1900-01-01). First renewal: the first March strictly after
the month `s` in which adhesion took effect; the first period ends there (it may be under a year, n.º 2). -/
def firstRenewal (s : Nat) : Nat :=
  if s % 12 < 2 then (s / 12) * 12 + 2 else (s / 12 + 1) * 12 + 2

/-- Source: DL 26/2008 [corpo] art. 8 n.º 1 e 3 (vigor 1900-01-01). `t` is a renewal month: the first renewal plus a
whole number of one-year periods. Permanence is compulsory until the next renewal. -/
def isRenewal (s t : Nat) : Prop := ∃ k, t = firstRenewal s + 12 * k

/-- The first period lasts between 1 and 12 months; exactly 12 only when adhesion takes effect in March. -/
theorem first_period_bounds (s : Nat) :
    s < firstRenewal s ∧ firstRenewal s ≤ s + 12 ∧ (firstRenewal s = s + 12 ↔ s % 12 = 2) := by
  unfold firstRenewal; split <;> omega

/-- Renewals are always in March. -/
theorem renewal_in_march (s t : Nat) (h : isRenewal s t) : t % 12 = 2 := by
  obtain ⟨k, rfl⟩ := h; unfold firstRenewal; split <;> omega

/-! ### Art. 11 — contributory base -/

/-- Source: DL 26/2008 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The reference window for a base fixed at month `A`:
the 12 months preceding the 2nd month before `A`, i.e. `A - 14 … A - 3`. -/
def window (A : Nat) : List Nat := (List.range 12).map (fun i => A - 14 + i)

/-- Registered values in the window (n.º 2: equivalence registrations count as values). -/
def recorded (rem : Nat → Option Cents) (A : Nat) : List Cents :=
  (window A).filterMap rem

/-- Source: DL 26/2008 [corpo] art. 11 n.º 1 e 2 (vigor 1900-01-01). Average over the months with a registered value
(reading used), floored to the cent; `none` if there is none. -/
def avgRecorded (rem : Nat → Option Cents) (A : Nat) : Option Cents :=
  let l := recorded rem A
  if l.length = 0 then none else some (l.foldl (· + ·) 0 / (l.length : Int))

/-- Alternative reading of "a média": sum over the 12 months divided by 12. -/
def avgTwelve (rem : Nat → Option Cents) (A : Nat) : Option Cents :=
  let l := recorded rem A
  if l.length = 0 then none else some (l.foldl (· + ·) 0 / 12)

/-- Source: DL 26/2008 [corpo] art. 11 n.º 1 a 3 (vigor 1900-01-01). Base fixed at adhesion month `s`: the n.º 1
average, or the value declared by the adherent if there is no remuneration in the window (n.º 3). -/
def adhesionBase (rem : Nat → Option Cents) (declared : Cents) (s : Nat) : Cents :=
  (avgRecorded rem s).getD declared

/-- Source: DL 26/2008 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Base applicable in month `t ≥ s`: the latest
January redefinition (made in January of year `y`, effective from March of `y`) for which the person had already
adhered by that January; otherwise the adhesion base. No value in the window: fall back to the declared base. -/
def baseAt (rem : Nat → Option Cents) (declared : Cents) (s t : Nat) : Cents :=
  let y := if t % 12 ≥ 2 then t / 12 else t / 12 - 1
  if s ≤ y * 12 ∧ y * 12 + 2 ≤ t then (avgRecorded rem (y * 12)).getD declared
  else adhesionBase rem declared s

/-- An adhesion taking effect in January: the January redefinition of the same year (effective in March) uses the
same window and gives the same base, so there is no jump in March of the adhesion year. -/
theorem january_adhesion_no_jump (rem : Nat → Option Cents) (d : Cents) (y : Nat) :
    baseAt rem d (y * 12) (y * 12 + 2) = adhesionBase rem d (y * 12) := by
  unfold baseAt adhesionBase
  have h1 : (y * 12 + 2) % 12 ≥ 2 := by omega
  have h2 : (y * 12 + 2) / 12 = y := by omega
  simp [h2]

/-- The two readings of "a média" differ when a month in the window has no registered value. -/
theorem base_readings_differ :
    let rem : Nat → Option Cents := fun m => if m = 3 then none else some 120000
    avgRecorded rem 17 = some 120000 ∧ avgTwelve rem 17 = some 110000 := by
  decide

/-! ### Art. 12 — contribution rate -/

/-- Source: DL 26/2008 [corpo] art. 12 n.º 1 e 2 (vigor 1900-01-01). Admissible rates (milli-percent): 2 % or 4 %;
6 % also for an adherent aged 50 or more when choosing. -/
def rateAllowed (age : Nat) (r : Rate) : Bool :=
  r == 2000 || r == 4000 || (decide (50 ≤ age) && r == 6000)

/-- Source: DL 26/2008 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The chosen rate can only be changed at a renewal
of the adhesion (art. 8): a March after the adhesion month. -/
def rateChangeAllowed (s t : Nat) : Prop := s < t ∧ t % 12 = 2

/-- Art. 12 n.º 3 and art. 8 agree: a rate change is allowed exactly in the renewal months. -/
theorem rate_change_iff_renewal (s t : Nat) : rateChangeAllowed s t ↔ isRenewal s t := by
  unfold rateChangeAllowed isRenewal firstRenewal
  constructor
  · intro ⟨h1, h2⟩
    split
    · exact ⟨(t - ((s / 12) * 12 + 2)) / 12, by omega⟩
    · exact ⟨(t - ((s / 12 + 1) * 12 + 2)) / 12, by omega⟩
  · intro ⟨k, hk⟩; split at hk <;> omega

/-- 6 % is only open from 50 years of age. -/
theorem six_percent_needs_50 (age : Nat) : rateAllowed age 6000 = true ↔ 50 ≤ age := by
  unfold rateAllowed; by_cases h : 50 ≤ age <;> simp [h]

/-- Source: DL 26/2008 [corpo] art. 12 n.º 1 (vigor 1900-01-01) with art. 11. Monthly contribution, in 10⁻⁵ cent. -/
def contribution (base : Cents) (r : Rate) : Int := scaled base r

/-! ### Art. 16 — suspension of the contributory obligation -/

/-- Grounds of suspension, art. 16 n.º 1 a) to h). -/
inductive Ground where
  | endEmployment          -- a)
  | endSelfEmployment      -- b)
  | voluntary              -- c)
  | absoluteInvalidity     -- d)
  | nonPaymentOrNoCapital  -- e)
  | sickness               -- f)
  | relativeInvalidity     -- g)
  | employerStops          -- h)
  deriving DecidableEq, Repr

/-- Facts of the case (months are `Nat`). -/
structure SuspCase where
  ground : Ground
  /-- a), b): month of oficiosa verification (SS/CGA members) or of the adherent's declaration (others). -/
  verifiedOrCommunicated : Nat := 0
  /-- a), b): unemployment / cessation-of-activity benefit recognised, and last month of its concession. -/
  benefitEnd : Option Nat := none
  /-- Month of the adherent's request (n.º 4, n.º 7) or manifestation of will (c)). -/
  request : Option Nat := none
  /-- d): the adherent opted to leave the capital invested (art. 19 n.º 4 final part). -/
  optedToDefer : Bool := false
  /-- d): month of the declaration of permanent and absolute incapacity. -/
  incapacityDeclared : Nat := 0
  /-- e): consecutive months of non-payment, and capital in the individual account. -/
  consecutiveUnpaid : Nat := 0
  capital : Cents := 0
  /-- f): consecutive days of sickness absence. -/
  sickDays : Nat := 0

/-- First March strictly after month `m` (art. 16 n.º 5 "mês de Março subsequente"). -/
def nextMarch (m : Nat) : Nat := firstRenewal m

/-- Source: DL 26/2008 [corpo] art. 16 n.º 1 (vigor 2018-11-01). The ground's own condition holds
(e): 3 consecutive unpaid months or no capital; f): more than 30 consecutive days; d): only with the art. 19 n.º 4
option, n.º 6). -/
def groundHolds (c : SuspCase) : Bool :=
  match c.ground with
  | .nonPaymentOrNoCapital => decide (3 ≤ c.consecutiveUnpaid) || decide (c.capital ≤ 0)
  | .sickness => decide (30 < c.sickDays)
  | .absoluteInvalidity => c.optedToDefer
  | _ => true

/-- Source: DL 26/2008 [corpo] art. 16 n.º 2 a 7 (vigor 2018-11-01). Month from which the suspension takes effect;
`none` if the ground does not hold, a required request is missing, or the article states no effect month (e), h)). -/
def suspensionEffect (c : SuspCase) : Option Nat :=
  if !groundHolds c then none else
  match c.ground with
  | .endEmployment | .endSelfEmployment =>
      match c.benefitEnd, c.request with
      | none, _ => some (c.verifiedOrCommunicated + 1)
      | some e, none => some (e + 1)
      | some e, some r => some (min e r + 1)
  | .voluntary => c.request.map nextMarch
  | .absoluteInvalidity => some (c.incapacityDeclared + 1)
  | .sickness | .relativeInvalidity => c.request.map (· + 1)
  | .nonPaymentOrNoCapital | .employerStops => none

/-- Art. 16 n.º 5 and art. 8: a voluntary suspension expressed in a month `m ≥ s` takes effect in a renewal month,
never before the end of the compulsory permanence. -/
theorem voluntary_suspension_at_renewal (s m : Nat) (h : s ≤ m) :
    isRenewal s (nextMarch m) ∧ firstRenewal s ≤ nextMarch m := by
  unfold isRenewal nextMarch firstRenewal
  refine ⟨?_, ?_⟩
  · split <;> split
    · exact ⟨(m / 12 - s / 12), by omega⟩
    · exact ⟨(m / 12 - s / 12) - 1, by omega⟩
    · exact ⟨(m / 12 - s / 12) + 1, by omega⟩
    · exact ⟨(m / 12 - s / 12), by omega⟩
  · split <;> split <;> omega

/-- Sickness of exactly 30 days does not suspend; 31 days does (with a request). -/
theorem sickness_threshold :
    suspensionEffect { ground := .sickness, sickDays := 30, request := some 100 } = none ∧
    suspensionEffect { ground := .sickness, sickDays := 31, request := some 100 } = some 101 := by
  decide

/-! ### Art. 19 — right to the complement -/

/-- Source: DL 26/2008 [corpo] art. 19 n.º 1 e 2 (vigor 2018-11-01). Month the right is acquired: the month after
the start of the (first) old-age or absolute-invalidity pension / aposentação. -/
def acquisitionMonth (pension aposentacao : Option Nat) : Option Nat :=
  match pension, aposentacao with
  | some p, some a => some (min p a + 1)
  | some p, none => some (p + 1)
  | none, some a => some (a + 1)
  | none, none => none

/-- Source: DL 26/2008 [corpo] art. 19 n.º 3 (vigor 2018-11-01). The complement given by the accumulated capital is
below 2,5 % of the IAS (compared exactly, in 10⁻⁵ cent). -/
def belowFloor (complement ias : Cents) : Bool := decide (complement * 100000 < scaled ias 2500)

inductive ComplementOutcome where
  | complementRight
  | capitalHandedOver
  | capitalKeptInvested
  deriving DecidableEq, Repr

/-- Source: DL 26/2008 [corpo] art. 19 n.º 3 e 4 (vigor 2018-11-01). Below the floor the capital is handed over and
there is no complement, unless an absolute-invalidity retiree opts to keep it invested until conversion. -/
def complementOutcome (complement ias : Cents) (absInvalidity defers : Bool) : ComplementOutcome :=
  if absInvalidity && defers then .capitalKeptInvested
  else if belowFloor complement ias then .capitalHandedOver
  else .complementRight

/-! ### Art. 22 — transmission on death -/

/-- Source: DL 26/2008 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Share (milli-percent) of the unconsumed
mathematical reserve transmitted on death in payment month `k`: 100 % (1–12), 66 % (13–24), 33 % (25–36), none after. -/
def deathShare (k : Nat) : Int :=
  if k ≤ 12 then 100000 else if k ≤ 24 then 66000 else if k ≤ 36 then 33000 else 0

/-- Source: DL 26/2008 [corpo] art. 22 n.º 1 e 2 (vigor 1900-01-01). Amount transmitted to the heirs (10⁻⁵ cent):
the whole capital before the right is acquired; afterwards the share of the unconsumed reserve. -/
def transmitted (rightAcquired : Bool) (capital reserve : Cents) (k : Nat) : Int :=
  if rightAcquired then scaled reserve (deathShare k) else scaled capital 100000

theorem deathShare_antitone (k₁ k₂ : Nat) (h : k₁ ≤ k₂) : deathShare k₂ ≤ deathShare k₁ := by
  unfold deathShare; split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Cliffs: a death in payment month 13 instead of 12 cuts the heirs' share by 34 points; after month 36 nothing. -/
theorem deathShare_cliffs :
    deathShare 12 - deathShare 13 = 34000 ∧ deathShare 36 = 33000 ∧ ∀ k, 36 < k → deathShare k = 0 := by
  refine ⟨by decide, by decide, fun k hk => ?_⟩
  unfold deathShare; split <;> (try split) <;> (try split) <;> omega

/-! ### Art. 36 — effect of adhesion -/

inductive Channel where
  | inPersonOrOnline
  | phone
  deriving DecidableEq, Repr

/-- `d` plus `n` months, same day or the last day of the target month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- Source: DL 26/2008 [corpo] art. 36 n.º 1 e 2 (vigor 1900-01-01). Month adhesion takes effect: the month after
the in-person/online manifestation, or after reception of the confirming form for a phone manifestation; a phone
adhesion whose form arrives more than three months after the manifestation (or never) is cancelled (`none`). -/
def adhesionEffect (ch : Channel) (manifested : Date) (formReceived : Option Date) : Option Nat :=
  match ch with
  | .inPersonOrOnline => some (monthOfDate manifested + 1)
  | .phone =>
      match formReceived with
      | some r => if r ≤ addMonths manifested 3 then some (monthOfDate r + 1) else none
      | none => none

/-- Phone adhesion: a form received on the three-month anniversary still counts; one day later it is cancelled. -/
theorem phone_deadline_edge :
    adhesionEffect .phone ⟨2024, 1, 31⟩ (some ⟨2024, 4, 30⟩) = some (monthIx 2024 5) ∧
    adhesionEffect .phone ⟨2024, 1, 31⟩ (some ⟨2024, 5, 1⟩) = none := by
  decide

/-! ### Art. 38 — annual communication -/

/-- Source: DL 26/2008 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Contribution communicated in January of year `y`:
the base redefined that January (art. 11 n.º 4) times the rate currently applied (10⁻⁵ cent). -/
def communicatedContribution (rem : Nat → Option Cents) (declared : Cents) (y : Nat) (currentRate : Rate) : Int :=
  contribution ((avgRecorded rem (y * 12)).getD declared) currentRate

/-! ### Art. 41 — right of option -/

/-- Source: DL 26/2008 [corpo] art. 41 n.º 1 e 2 (vigor 2018-11-01). The option is exercised on time: from the award
of the old-age pension / recognition of absolute invalidity, within 90 days. -/
def optionOnTime (award exercise : Date) : Bool :=
  decide (award.toDays ≤ exercise.toDays) && decide (exercise.toDays ≤ award.toDays + 90)

/-- Options of art. 5 a) to c). -/
inductive Choice where
  | annuity | rescue | transfer
  deriving DecidableEq, Repr

inductive OptionOutcome where
  | chosen (c : Choice)
  | officialDelivery
  deriving DecidableEq, Repr

/-- Source: DL 26/2008 [corpo] art. 41 n.º 2 (vigor 2018-11-01). Without a timely option, official knowledge of the
award leads to official delivery of the accumulated capital. -/
def optionOutcome (award : Date) (exercise : Option (Date × Choice)) : OptionOutcome :=
  match exercise with
  | some (e, c) => if optionOnTime award e then .chosen c else .officialDelivery
  | none => .officialDelivery

/-- Source: DL 26/2008 [corpo] art. 41 n.º 3 (vigor 2018-11-01). Partial rescue or transfer (art. 5 b), c)) is
allowed only if the remaining capital converts into a life annuity of at least 10 % of the IAS. -/
def partialAllowed (remainderAnnuity ias : Cents) : Bool :=
  decide (scaled ias 10000 ≤ remainderAnnuity * 100000)

/-- Art. 19 n.º 3 vs 41 n.º 3: whenever a partial rescue is allowed, the complement on the full capital is above the
2,5 % floor (taking the remainder's annuity not above the full one and a non-negative IAS), so the two thresholds never
clash; but a complement between 2,5 % and 10 % of the IAS is paid with no partial-rescue option. -/
theorem partial_implies_above_floor (rem full ias : Int) (hias : 0 ≤ ias) (hle : rem ≤ full)
    (h : partialAllowed rem ias = true) : belowFloor full ias = false := by
  unfold partialAllowed belowFloor scaled at *
  have h' : ias * 10000 ≤ rem * 100000 := of_decide_eq_true h
  exact decide_eq_false (show ¬ (full * 100000 < ias * 2500) by omega)

theorem floor_band_no_partial :
    belowFloor 5000 100000 = false ∧ partialAllowed 5000 100000 = false := by decide

end Law.Acts.DL_26_2008.P007
