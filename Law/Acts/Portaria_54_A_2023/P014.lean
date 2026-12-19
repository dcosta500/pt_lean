import Law.Common

/-!
# Portaria 54-A/2023 (PEPAC support regime), part 14

## Articles formalized
* [decreto] art. 63 (reductions and exclusions): n.º 2 (which unidentified animals still count as determined),
  n.º 3 (animal over-declaration: minus the difference up to 20 %, minus twice the difference up to 30 %, nothing
  above 30 %), n.º 5 (area over-declaration: minus 1,5 times the difference above 3 % or 2 ha, nothing above 50 %,
  tolerance of 0,1 ha if not more than 20 % of the candidate area), n.º 6 (total repayment and end of commitment),
  n.º 9 (determined area above candidate area: the candidate area is used).
* [decreto] art. 65 (transitional): n.º 1 (2023-2025 data-sharing commitment met by holding the data electronically),
  n.º 2 (PU 2023 plans may be delivered until 9 October 2023).
* Triaged: none.

## Modelling choices and readings
* Areas in m² (1 ha = 10 000 m², so 2 ha = 20 000 m² and 0,1 ha = 1 000 m²); animals as natural counts.
  Percentages are tested by cross-multiplication (no rounding).
* N.º 5 a) subtracts 1,5 times the difference; to stay exact the resulting area is returned doubled
  (unit: half m²). `none` means "não é concedido o apoio".
* N.º 3 c) and n.º 5 b) say "superior a 30 % / 50 %" without naming the base; it is read as the determined
  number / area, the base named in the preceding alíneas.
* N.º 3 is silent when the declared number does not exceed the determined one; the aid base is then read as the
  declared number (no aid for undeclared animals).
* N.º 5 is silent when the difference is at most 3 % of the determined area and at most 2 ha (and n.º 5 c) does not
  apply): no penalty is read, the aid is computed on the determined area.
* N.º 5 c) is a deeming rule ("considera-se a superfície determinada igual à candidata"); it is applied first, so
  that, once it applies, there is no difference left for n.º 5 a). The alternative order (a) first) is
  `areaBaseAFirst2`; `areaReadings_differ` shows a case where the two orders differ.
* N.º 2 b) "apenas um animal ... tiver perdido dois meios de identificação" is read on the whole holding: if two or
  more present animals lost both means, none of them is saved by b).
* Judgement facts (clearly identified by the remaining elements, identifiable by register / passport / database,
  proof of prior corrective measures, eligibility breach) are `Bool` inputs.
* Art. 65 is spent (n.º 1 covers 2023-2025, n.º 2 the PU 2023); it is still formalized as a dated rule. Outside
  its window the ordinary rule is an input.

## Notes (not findings)
* N.º 3 has cliffs: with 100 determined animals, 120 declared gives a base of 80, 121 declared a base of 58
  (`animal_cliff_20`); 130 declared gives 40, 131 nothing (`animal_cliff_30`). Design choice of the scheme.
* N.º 3 b) never produces a negative base: above 20 % and up to 30 %, twice the difference is at most 60 % of the
  determined number (`animalBase_no_underflow`). Likewise n.º 5 a) keeps at least 25 % (`areaBase_no_underflow`).
* N.º 5 c) can never meet n.º 5 b): the 20 %-of-candidate condition caps the difference at 25 % of the determined
  area (`tolerance_excludes_exclusion`).
* N.º 5 a) and c) overlap for differences above 3 % of the determined area but not above 0,1 ha
  (`areaReadings_differ`); resolved by reading c) as a deeming rule (see above), so not reported as a finding.
* N.º 2 b) creates a cliff: a second animal that lost both means makes the first one count as non-compliant too
  (`second_lost_two_cliff`).
* N.ºs 7 and 8 refer to a "diploma próprio" (reductions for art. 5 minimum requirements and commitments) and n.º 10
  to the definitions of art. 1.º-A of Portaria 54-L/2023; not formalized here. N.º 4 is revoked.
-/

namespace Law.Acts.Portaria_54_A_2023.P014

open Law

/-! ## Art. 63 n.º 2: animals not correctly identified or registered -/

/-- Identification status of a potentially eligible animal. -/
inductive IdStatus where
  | correct          -- correctly identified and registered
  | lostOneMeans     -- lost one of the means of identification
  | lostTwoMeans     -- lost two means of identification
  | otherDefect      -- any other identification / registration defect
  deriving DecidableEq, Repr

structure Animal where
  status : IdStatus
  /-- The animal is present on the holding. -/
  present : Bool
  /-- a): clearly and individually identified by the remaining elements of the system. -/
  identifiedByRemaining : Bool
  /-- b): still identifiable by register, passport, database or other means of DL 142/2006. -/
  identifiableOtherMeans : Bool
  /-- b): keeper proves corrective measures were taken before the on-the-spot check was announced. -/
  priorMeasuresProved : Bool
  deriving Repr

/-- Number of present animals that lost two means of identification. -/
def lostTwoCount (herd : List Animal) : Nat :=
  (herd.filter (fun a => a.present && a.status == .lostTwoMeans)).length

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 2 (vigor 2026-01-01). Whether an animal counts as determined;
otherwise it counts as an animal with non-compliance. Exceptions a) (one means lost, identified by the rest) and
b) (only one animal on the holding lost two means, identifiable by other means, prior measures proved). -/
def countsAsDetermined (herd : List Animal) (a : Animal) : Bool :=
  match a.status with
  | .correct => true
  | .lostOneMeans => a.present && a.identifiedByRemaining
  | .lostTwoMeans =>
      a.present && lostTwoCount herd == 1 && a.identifiableOtherMeans && a.priorMeasuresProved
  | .otherDefect => false

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 2 (vigor 2026-01-01). Number of determined animals of a herd. -/
def determinedAnimals (herd : List Animal) : Nat :=
  (herd.filter (countsAsDetermined herd)).length

/-! ## Art. 63 n.º 3: over-declaration of animals -/

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 3 a)-c) (vigor 2026-01-01). Number of animals on which the
aid is computed, per species / aid rate; `none` = no support. -/
def animalBase (declared determined : Nat) : Option Nat :=
  if declared ≤ determined then some declared
  else
    let d := declared - determined
    if 100 * d ≤ 20 * determined then some (determined - d)
    else if 100 * d ≤ 30 * determined then some (determined - 2 * d)
    else none

theorem animalBase_no_underflow (declared determined : Nat)
    (h2 : 100 * (declared - determined) ≤ 30 * determined) :
    2 * (declared - determined) ≤ determined := by omega

theorem animal_cliff_20 : animalBase 120 100 = some 80 ∧ animalBase 121 100 = some 58 := by decide

theorem animal_cliff_30 : animalBase 130 100 = some 40 ∧ animalBase 131 100 = none := by decide

/-- Over-declaring never increases the aid base. -/
theorem animalBase_le_determined (declared determined b : Nat) (h : animalBase declared determined = some b) :
    b ≤ determined := by
  unfold animalBase at h
  split at h
  · simp at h; omega
  · simp only at h
    split at h
    · simp at h; omega
    · split at h
      · simp at h; omega
      · simp at h

/-! ## Art. 63 n.ºs 5 and 9: over-declaration of areas (m²) -/

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 5 c) (vigor 2026-01-01). Tolerance: difference <= 0,1 ha and
not more than 20 % of the candidate area, the determined area is deemed equal to the candidate one. -/
def tolerance (cand det : Nat) : Bool :=
  det < cand && cand - det ≤ 1000 && 100 * (cand - det) ≤ 20 * cand

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 5 a) (vigor 2026-01-01). Penalty trigger: difference above 3 %
of the determined area or above 2 ha, but not above 50 % of it. -/
def penaltyA (cand det : Nat) : Bool :=
  det < cand && (100 * (cand - det) > 3 * det || cand - det > 20000) && 100 * (cand - det) ≤ 50 * det

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 5 b) (vigor 2026-01-01). Exclusion: difference above 50 %. -/
def exclusionB (cand det : Nat) : Bool :=
  det < cand && 100 * (cand - det) > 50 * det

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.ºs 5 e 9 (vigor 2026-01-01). Area for the aid, doubled
(unit: half m²); `none` = no support. N.º 9: determined >= candidate uses the candidate area; c) applied first. -/
def areaBase2 (cand det : Nat) : Option Nat :=
  if cand ≤ det then some (2 * cand)
  else if tolerance cand det then some (2 * cand)
  else if exclusionB cand det then none
  else if penaltyA cand det then some (2 * det - 3 * (cand - det))
  else some (2 * det)

/-- Alternative order: n.º 5 a) and b) before the tolerance of c). -/
def areaBaseAFirst2 (cand det : Nat) : Option Nat :=
  if cand ≤ det then some (2 * cand)
  else if exclusionB cand det then none
  else if penaltyA cand det then some (2 * det - 3 * (cand - det))
  else if tolerance cand det then some (2 * cand)
  else some (2 * det)

theorem areaBase_no_underflow (cand det : Nat) (h : penaltyA cand det = true) :
    3 * (cand - det) ≤ 2 * det ∧ 2 * det - 3 * (cand - det) ≥ det / 2 := by
  simp [penaltyA] at h
  omega

theorem tolerance_excludes_exclusion (cand det : Nat) (h : tolerance cand det = true) :
    exclusionB cand det = false ∧ 100 * (cand - det) ≤ 25 * det := by
  simp [tolerance, exclusionB] at *
  omega

/-- 2 ha determined, 2,08 ha candidate: 800 m² is above 3 % (600 m²) but within the 0,1 ha / 20 % tolerance. -/
theorem areaReadings_differ :
    penaltyA 20800 20000 = true ∧ tolerance 20800 20000 = true ∧
    areaBase2 20800 20000 = some (2 * 20800) ∧ areaBaseAFirst2 20800 20000 = some (2 * 18800) := by decide

/-- The 2 ha limit penalises large parcels below 3 %: 100 ha determined, 2,5 ha over-declared (2,5 %). -/
theorem two_ha_trigger : areaBase2 1025000 1000000 = some (2 * 1000000 - 3 * 25000) := by decide

/-! ## Art. 63 n.º 6: total repayment -/

/-- Source: Portaria 54-A/2023 [decreto] art. 63 n.º 6 a) e b) (vigor 2026-01-01). Total repayment of the support and
end of the commitment: breach of any eligibility criterion, or no payment request in two consecutive years.
`requested y` says whether a payment request was filed for commitment year `y`; `years` lists them. -/
def totalRepayment (eligibilityBreach : Bool) (years : List Nat) (requested : Nat → Bool) : Bool :=
  eligibilityBreach || years.any (fun y => years.contains (y + 1) && !requested y && !requested (y + 1))

theorem one_missed_year_no_repayment :
    totalRepayment false [2023, 2024, 2025] (fun y => y != 2024) = false ∧
    totalRepayment false [2023, 2024, 2025] (fun y => y == 2023) = true := by decide

/-! ## Art. 65: transitional rules -/

/-- Source: Portaria 54-A/2023 [decreto] art. 65 n.º 1 (vigor 2026-01-01). For 2023 to 2025 the data-sharing
commitment (arts. 14 n.º 3 c), 16 n.º 3 e), 18 n.º 1 d), 20 n.º 1 c), 22 n.º 1 c)) is met by holding the data in
electronic format; otherwise the ordinary rule (`sharedOrdinarily`) applies. -/
def dataSharingMet (year : Nat) (holdsElectronic sharedOrdinarily : Bool) : Bool :=
  if 2023 ≤ year && year ≤ 2025 then holdsElectronic || sharedOrdinarily else sharedOrdinarily

/-- Plans covered by art. 65 n.º 2. -/
inductive Plan65 where
  | art13_1_a_ii   -- art. 13 n.º 1 a) ii)
  | art30_1_b_ii   -- art. 30 n.º 1 b) ii)
  | art48_b        -- art. 48 b)
  deriving DecidableEq, Repr

def plan65Deadline : Date := ⟨2023, 10, 9⟩

/-- Source: Portaria 54-A/2023 [decreto] art. 65 n.º 2 (vigor 2026-01-01). In the PU of 2023 the listed plans may be
delivered until 9 October (2023), in addition to the ordinary deadline (`ordinaryOnTime`). -/
def planOnTime (_plan : Plan65) (puYear : Nat) (delivered : Date) (ordinaryOnTime : Bool) : Bool :=
  ordinaryOnTime || (puYear == 2023 && decide (delivered ≤ plan65Deadline))

theorem planOnTime_window :
    planOnTime .art48_b 2023 ⟨2023, 10, 9⟩ false = true ∧
    planOnTime .art48_b 2023 ⟨2023, 10, 10⟩ false = false ∧
    planOnTime .art48_b 2024 ⟨2024, 10, 1⟩ false = false := by decide

/-! ## Art. 63 n.º 2 cliff -/

def lostTwoOk : Animal :=
  { status := .lostTwoMeans, present := true, identifiedByRemaining := false,
    identifiableOtherMeans := true, priorMeasuresProved := true }

theorem second_lost_two_cliff :
    determinedAnimals [lostTwoOk] = 1 ∧ determinedAnimals [lostTwoOk, lostTwoOk] = 0 := by decide

end Law.Acts.Portaria_54_A_2023.P014
