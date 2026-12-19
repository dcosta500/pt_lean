import Law.Common

/-!
# DL 257/2007: road freight transport regime, final provisions (batch 014)

## Articles formalized
* 38: distribution of coima proceeds (20 % IMTT, 20 % enforcing entity, 60 % State).
* 41: the transitional regime: the 30-06-2009 deadline for light-vehicle carriers (n.º 1), the transitional
  licensing of light vehicles used before 15-08-2007 with art. 14 n.º 3 applying to replacements and fleet
  increases (n.º 2), the alvará dispensation for holders of other IMTT alvarás (n.º 3), the six-month window for
  the professional-capacity dispensation (n.º 4), the transitional five-year filter reduction (n.º 5).
* 42: entry into force 30 days after publication (n.º 1); the 01-01-2010 start of the art. 9 n.º 2 capital
  requirement for existing alvará holders, checked at renewal (n.º 2).

Triaged: art. 37 (organisational: competence of IMTT and its president, register of infractions).

Local definitions from outside the batch, each with its own `Source:` line: art. 9 n.º 2 (minimum share capital),
art. 14 n.ºs 3 and 5 (fleet average age ≤ 10 years, filter −5 years).

## Modelling choices and readings
* Coima amounts in cents; shares are exact (`Rate`, milli-percent, via `scaled`), so no rounding rule is invented.
* Publication date 2007-07-16 is taken from the DRE header of the act ("Série I de 2007-07-16"); "30 dias após a
  sua publicação" is read as publication date + 30 days.
* 41 n.º 4: "nos primeiros seis meses após 15 de Agosto de 2007" read as requests made after 15-08-2007 and up to
  15-02-2008 inclusive.
* 41 n.º 2: the old vehicles admitted in the transitional period are read as exempt from the age tests of art. 14;
  the average-age test of art. 14 n.º 3 applies only when the company replaces vehicles or enlarges the fleet.
* 41 n.º 5: the filter reduction is truncated at age 0; the average is tested exactly (`Σ age ≤ 10 · n`).
* Judgments ("comprove documentalmente", "preenchendo as restantes condições") are `Bool` inputs.

## Theorems of interest (no findings)
* `art38_split_exact`: the three shares distribute the whole coima.
* `art42_entry_into_force`: 30 days after 16-07-2007 is 15-08-2007, the date art. 41 n.ºs 2 and 4 use.
* `art41_deadline_after_entry`: the 30-06-2009 deadline falls after entry into force.
* `art42_existing_holder_exempt_before_2010` / `art42_new_entrant_always_bound`: the capital cliff of n.º 2.
* `art41_filter_raises_ceiling`: with filters on every vehicle a fleet aged on average 15 years passes.

## Notes (not findings)
* Art. 41 n.º 5 repeats the five-year reduction of art. 14 n.º 5 for the period before filter approval procedures
  exist; the amounts coincide (`art41_filter_same_as_art14`).
-/

namespace Law.Acts.DL_257_2007.P014

open Law

/-! ## Art. 38: coima proceeds -/

/-- Source: DL 257/2007 [decreto] art. 38 a) (vigor 1900-01-01). IMTT share, 20 % (own revenue). -/
def shareIMTT : Rate := 20000
/-- Source: DL 257/2007 [decreto] art. 38 b) (vigor 1900-01-01). Enforcing entity share, 20 %. -/
def shareEnforcer : Rate := 20000
/-- Source: DL 257/2007 [decreto] art. 38 c) (vigor 1900-01-01). State share, 60 %. -/
def shareState : Rate := 60000

/-- Source: DL 257/2007 [decreto] art. 38 (vigor 1900-01-01). Split of a coima, exact, in 10⁻⁵ cent:
(IMTT, enforcing entity, State). -/
def splitCoima (amount : Cents) : Int × Int × Int :=
  (scaled amount shareIMTT, scaled amount shareEnforcer, scaled amount shareState)

/-- The three shares add up to the whole coima (100 % = 100 000 milli-percent). -/
theorem art38_split_exact (amount : Cents) :
    let s := splitCoima amount
    s.1 + s.2.1 + s.2.2 = scaled amount 100000 := by
  simp only [splitCoima, scaled, shareIMTT, shareEnforcer, shareState]
  omega

/-- The State always receives three times what the IMTT receives. -/
theorem art38_state_triple (amount : Cents) :
    (splitCoima amount).2.2 = 3 * (splitCoima amount).1 := by
  simp only [splitCoima, scaled, shareIMTT, shareState]
  omega

/-! ## Art. 42: entry into force -/

/-- Source: DL 257/2007 [decreto] art. 42 n.º 1 (vigor 2009-06-06). Publication date (DR n.º 135/2007, Série I). -/
def publication : Date := ⟨2007, 7, 16⟩

/-- Source: DL 257/2007 [decreto] art. 42 n.º 1 (vigor 2009-06-06). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Art. 42 n.º 1 gives exactly the date art. 41 n.ºs 2 and 4 name ("15 de Agosto de 2007"). -/
theorem art42_entry_into_force : entryIntoForce = ⟨2007, 8, 15⟩ := by decide +kernel

/-- Source: DL 257/2007 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Minimum share capital to start the activity,
in cents: 125 000 €, or 50 000 € for light-vehicle-only carriers. -/
def minShareCapital (lightOnly : Bool) : Cents :=
  if lightOnly then 5000000 else 12500000

/-- Source: DL 257/2007 [decreto] art. 42 n.º 2 (vigor 2009-06-06). Date from which existing holders are bound. -/
def capitalStartExisting : Date := ⟨2010, 1, 1⟩

/-- Source: DL 257/2007 [decreto] art. 42 n.º 2 (vigor 2009-06-06). Whether the art. 9 n.º 2 capital requirement
is checked: always for new entrants; for holders of an alvará at entry into force only at a renewal on or after
01-01-2010. -/
def capitalChecked (holderAtEntry : Bool) (renewal : Date) : Bool :=
  !holderAtEntry || decide (capitalStartExisting ≤ renewal)

/-- Source: DL 257/2007 [decreto] art. 42 n.º 2 (vigor 2009-06-06). Capital condition met at a check. -/
def capitalOk (holderAtEntry lightOnly : Bool) (renewal : Date) (capital : Cents) : Bool :=
  !capitalChecked holderAtEntry renewal || decide (minShareCapital lightOnly ≤ capital)

theorem art42_existing_holder_exempt_before_2010 (lightOnly : Bool) (r : Date) (c : Cents)
    (h : r < capitalStartExisting) : capitalOk true lightOnly r c = true := by
  have : ¬ capitalStartExisting ≤ r := Nat.not_le.mpr h
  simp [capitalOk, capitalChecked, this]

theorem art42_new_entrant_always_bound (lightOnly : Bool) (r : Date) (c : Cents) :
    capitalOk false lightOnly r c = decide (minShareCapital lightOnly ≤ c) := by
  simp [capitalOk, capitalChecked]

/-! ## Art. 41: transitional regime -/

/-- Source: DL 257/2007 [decreto] art. 41 n.º 1 (vigor 2009-06-06). Deadline to conform and license light
vehicles (≥ 2 500 kg) for carriers already operating with light vehicles only at entry into force. -/
def lightCarrierDeadline : Date := ⟨2009, 6, 30⟩

/-- Source: DL 257/2007 [decreto] art. 41 n.º 1 (vigor 2009-06-06). A carrier operating at entry into force
exclusively with light vehicles of gross weight ≥ 2 500 kg is in time if it conforms and licenses by 30-06-2009. -/
def art41n1InTime (lightOnlyAtEntry : Bool) (grossKg : Nat) (licensedOn : Date) : Bool :=
  !(lightOnlyAtEntry && decide (2500 ≤ grossKg)) || decide (licensedOn ≤ lightCarrierDeadline)

theorem art41_deadline_after_entry : entryIntoForce < lightCarrierDeadline := by decide +kernel

/-- Source: DL 257/2007 [decreto] art. 14 n.º 3 (vigor 2009-06-06). Fleet average age not above 10 years. -/
def maxAverageAge : Nat := 10

/-- Source: DL 257/2007 [decreto] art. 14 n.º 5 (vigor 2009-06-06). Age reduction for an approved particle filter. -/
def filterReduction : Nat := 5

/-- A vehicle: age in completed years (from first registration) and whether a particle filter is fitted. -/
structure Vehicle where
  age : Nat
  filter : Bool

/-- Source: DL 257/2007 [decreto] art. 41 n.º 5 (vigor 2009-06-06). Transitional five-year age reduction for a
fitted particle filter, before approval procedures exist (truncated at 0). -/
def transitionalReduction : Nat := 5

/-- Source: DL 257/2007 [decreto] art. 41 n.º 5 (vigor 2009-06-06). Age counted for the average-age test. -/
def countedAge (v : Vehicle) : Nat := if v.filter then v.age - transitionalReduction else v.age

/-- Source: DL 257/2007 [decreto] art. 14 n.º 3 (vigor 2009-06-06). Average-age test, exact: Σ age ≤ 10 · n. -/
def averageAgeOk (fleet : List Vehicle) : Bool :=
  decide ((fleet.map countedAge).foldr (· + ·) 0 ≤ maxAverageAge * fleet.length)

theorem art41_filter_same_as_art14 : transitionalReduction = filterReduction := rfl

/-- With a filter on every vehicle, a fleet whose vehicles are all 15 years old passes. -/
theorem art41_filter_raises_ceiling (n : Nat) :
    averageAgeOk (List.replicate n ⟨15, true⟩) = true := by
  simp only [averageAgeOk, countedAge, transitionalReduction, maxAverageAge, List.map_replicate,
    List.length_replicate, if_true]
  induction n with
  | zero => decide
  | succ k ih =>
    simp only [List.replicate_succ, List.foldr_cons, decide_eq_true_eq] at *
    omega

/-- Source: DL 257/2007 [decreto] art. 41 n.º 2 (vigor 2009-06-06). Transitional licence of a light vehicle:
requested by 30-06-2009, with documentary proof of use for hire before 15-08-2007; when the request replaces
vehicles or enlarges the fleet, the art. 14 n.º 3 average-age test applies to the resulting fleet. -/
def art41n2Licensable (requestedOn : Date) (provenUseBefore : Bool) (usedSince : Date)
    (replacesOrEnlarges : Bool) (resultingFleet : List Vehicle) : Bool :=
  decide (requestedOn ≤ lightCarrierDeadline) && provenUseBefore &&
  decide (usedSince < (⟨2007, 8, 15⟩ : Date)) &&
  (!replacesOrEnlarges || averageAgeOk resultingFleet)

/-- After the deadline no transitional licence can be granted. -/
theorem art41n2_closed_after_deadline (r : Date) (p : Bool) (u : Date) (b : Bool) (f : List Vehicle)
    (h : lightCarrierDeadline < r) : art41n2Licensable r p u b f = false := by
  have : ¬ r ≤ lightCarrierDeadline := Nat.not_le.mpr h
  simp [art41n2Licensable, this]

/-- Source: DL 257/2007 [decreto] art. 41 n.º 3 (vigor 2009-06-06). A holder of an IMTT alvará for another
transport activity or for freight forwarding may license light vehicles without the art. 3 alvará. -/
def art41n3NeedsOwnAlvara (holdsOtherIMTTAlvara : Bool) (lightVehicle : Bool) : Bool :=
  !(holdsOtherIMTTAlvara && lightVehicle)

/-- Source: DL 257/2007 [decreto] art. 41 n.º 4 (vigor 2009-06-06). Last day of the six-month window. -/
def capacityWaiverEnd : Date := ⟨2008, 2, 15⟩

/-- Source: DL 257/2007 [decreto] art. 41 n.º 4 (vigor 2009-06-06). The light-vehicle alvará may be granted
without professional capacity to a sociedade or cooperativa meeting the other conditions that requests it in the
first six months after 15-08-2007 (the grant is discretionary: "pode ser concedido"). -/
def art41n4WaiverAvailable (socOrCoop otherConditions : Bool) (requestedOn : Date) : Bool :=
  socOrCoop && otherConditions && decide ((⟨2007, 8, 15⟩ : Date) < requestedOn) &&
  decide (requestedOn ≤ capacityWaiverEnd)

/-- The waiver window closes before the light-carrier deadline of n.º 1. -/
theorem art41n4_window_before_n1_deadline : capacityWaiverEnd < lightCarrierDeadline := by decide

end Law.Acts.DL_257_2007.P014
