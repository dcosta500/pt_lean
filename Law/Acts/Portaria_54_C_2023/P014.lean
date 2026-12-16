import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-C/2023 (PEPAC agro-environmental and animal interventions), part 14

## Articles formalized
[decreto] 62 (extinction of commitments without refund: land consolidation when the application cannot be amended,
force majeure / exceptional circumstances a)-i), full payment of the year, unilateral revocation after a change of
mandatory rules), 66 (reductions and exclusions: identification of animals, animal over-declaration bands 20 % / 30 %,
area over-declaration 3 % / 2 ha / 50 % with 1,5 × penalty and 0,1 ha tolerance, total refund cases, candidate area
cap), 68 (transitional rules for 2023-2025: electronic data holding, 2023 pure-breed derogation, 9 October dates
of PU 2023).
Triaged: none.

## Modelling choices and readings
* Areas are whole square metres (`Nat`): 0,1 ha = 1 000 m², 2 ha = 20 000 m². Animals are whole heads.
* Art. 66 n.º 5 a) "diminuída de 1,5 vezes a diferença": the deduction 3·diff/2 is floored to the m² (the text does
  not round; flooring favours the beneficiary by at most half a square metre).
* Art. 66 n.º 5: the case "difference ≤ 3 % of the determined area and ≤ 2 ha" (and above 0,1 ha) is not dealt with
  by the article; it is read as aid on the determined area without penalty (the n.º 1 reference to the national /
  EU rules). This is a modelling choice, flagged by `areaNoPenaltyBand`.
* Art. 66 n.º 5 c) and a) overlap (`tolerance_and_penalty_overlap`): c) is a deeming rule ("considera-se a superfície
  determinada igual à candidata"), so it is read as applied first (`toleranceFirst := true`); the other order is kept
  as a parameter and the two readings are shown to differ (`readings_differ`).
* Art. 66 n.º 3 applies only when declared > determined; otherwise `animalAidBase` returns `none` (outside n.º 3).
  The percentages are of the determined number (the text says so in a) and b); c) is read the same way).
* Art. 66 n.º 6 b) "no segundo ano de compromisso, no caso da intervenção «Manutenção das raças autóctones»" is read
  as: for that intervention, missing the payment request of commitment year 2 alone triggers the refund.
* Art. 62 n.º 2 "designadamente": the list a)-i) is non-exhaustive, so `other` carries any further situation judged
  force majeure. "Superior a três meses" is computed with calendar months (`Law.Prazos.addMonths`): the incapacity
  must still last after start + 3 months. Judgement words ("parte significativa", "não era previsível",
  "não imputável", "incúria") are `Bool` inputs.
* Art. 62 n.º 1: whether the application can be amended under art. 61 n.º 7 is an input (`amendable61n7`).
* Art. 68 n.º 3-5: "9 de outubro" of the "PU de 2023" is read as 9 October 2023. n.º 3/4 extend the ordinary deadline
  (an input); n.º 5 fixes the check date of art. 21 n.º 1 b). Art. 55 a) and the ordinary data-sharing obligation
  are `Bool` inputs (not re-read here).

## Notes (not findings)
* Art. 68 is spent: every rule is limited to 2023-2025 or to the PU of 2023 (DB vigor 2026-01-01 notwithstanding).
* Art. 66 n.º 3 has cliffs at 20 % and 30 % (`animal_cliff_20`, `animal_cliff_30`) and n.º 5 at 50 %
  (`area_cliff_50`), the usual EU penalty design; the base never increases with over-declaration
  (`animalAidBase_antitone`).
* Art. 66 n.º 5 c) creates a reverse cliff: declaring 1 m² more than the tolerance can cost the whole 0,1 ha
  (`tolerance_cliff`). The tolerance can never coincide with n.º 5 b) (`tolerance_excludes_exclusion`).
* Art. 66 n.º 7-8 (reductions "nos termos a fixar em diploma próprio") and n.º 10 (definitions of Portaria 54-L/2023)
  are references, n.º 4 is revoked; art. 62 n.º 3 (communication to IFAP under its regulation) is procedural.

## Findings
None.
-/

namespace Law.Acts.Portaria_54_C_2023.P014

open Law

/-! ## Art. 62 — Extinção dos compromissos -/

/-- The situations of art. 62 n.º 2 a)-i), plus `other` for the open "designadamente". -/
inductive ForceMajeure where
  | deathOfBeneficiary
  /-- b) incapacity starting at `start`, still lasting at `stillOn`. -/
  | incapacityBeneficiary (start stillOn : Date)
  /-- c) death (`death = true`) or incapacity of a cohabiting household member, family farm, significant work. -/
  | householdMember (death : Bool) (start stillOn : Date) (cohabits familyFarm significantWork : Bool)
  /-- d) expropriation of all or a significant part, not foreseeable when the commitment was taken. -/
  | expropriation (allOrSignificantPart notForeseeable : Bool)
  /-- e) natural catastrophe affecting a significant part of the farm or of the herd. -/
  | catastrophe (significantPart : Bool)
  /-- f) phytosanitary problems affecting part or all of the crops. -/
  | phytosanitary (affectsCrops : Bool)
  /-- g) destruction of livestock buildings. -/
  | livestockBuildingsDestroyed (notImputable : Bool)
  /-- h) epizootic, or zootechnical sanitary reasons. -/
  | epizooticOrSanitary (affectsHerd notFromNegligence : Bool)
  /-- i) theft or natural reasons in the life of the herd. -/
  | theftOrNatural (notImputable cannotKeepNorReplace : Bool)
  | other (judgedForceMajeure : Bool)

/-- "Incapacidade profissional ... superior a três meses": still lasting after start + 3 calendar months. -/
def lastsMoreThanThreeMonths (start stillOn : Date) : Bool :=
  decide (Law.Prazos.addMonths start 3 < stillOn)

/-- Source: Portaria 54-C/2023 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Whether a situation is a case of force
majeure / exceptional circumstance under a)-i) (or the open "designadamente"). -/
def ForceMajeure.qualifies : ForceMajeure → Bool
  | .deathOfBeneficiary => true
  | .incapacityBeneficiary s t => lastsMoreThanThreeMonths s t
  | .householdMember death s t coh fam sig =>
      (death || lastsMoreThanThreeMonths s t) && coh && fam && sig
  | .expropriation part nf => part && nf
  | .catastrophe sig => sig
  | .phytosanitary a => a
  | .livestockBuildingsDestroyed ni => ni
  | .epizooticOrSanitary a nn => a && nn
  | .theftOrNatural ni c => ni && c
  | .other j => j

/-- Facts relevant to art. 62. -/
structure ExtinctionFacts where
  /-- n.º 1: farm subject to integral land consolidation or similar public land-planning intervention (Lei 111/2015). -/
  consolidation : Bool
  /-- n.º 1: the application can be amended under art. 61 n.º 7. -/
  amendable61n7 : Bool
  /-- n.º 2: the force-majeure situation invoked, if any. -/
  forceMajeure : Option ForceMajeure

/-- Source: Portaria 54-C/2023 [decreto] art. 62 n.º 1 e 2 (vigor 1900-01-01). Commitments end without refund of the
support: consolidation when no amendment under art. 61 n.º 7 is possible (n.º 1), or force majeure (n.º 2). -/
def extinguishesWithoutRefund (f : ExtinctionFacts) : Bool :=
  (f.consolidation && !f.amendable61n7) ||
  (match f.forceMajeure with
   | some c => c.qualifies
   | none => false)

/-- Source: Portaria 54-C/2023 [decreto] art. 62 n.º 4 (vigor 1900-01-01). A beneficiary who could not respect the
commitments because of n.º 1 or 2 keeps the whole payment of the year of the event, if the payment request was
presented. Returns the payment for that year. -/
def paymentOfEventYear (f : ExtinctionFacts) (paymentRequested : Bool) (fullPayment : Cents) : Cents :=
  if extinguishesWithoutRefund f && paymentRequested then fullPayment else 0

/-- Source: Portaria 54-C/2023 [decreto] art. 62 n.º 5 (vigor 1900-01-01). After a change of mandatory norms under
art. 70 n.º 7 Reg. (UE) 2021/2115 the beneficiary may unilaterally revoke the multiannual commitment; the support
for the effective period is not reclaimed. Returns the refund of the support paid for the effective period on
revocation, or `none` when n.º 5 gives no unilateral revocation right. -/
def refundOnRevocation (rulesChanged : Bool) : Option Cents :=
  if rulesChanged then some 0 else none

/-- When the application can be amended under art. 61 n.º 7, consolidation alone does not end the commitments
without refund (only a force-majeure case can). -/
theorem consolidation_needs_no_amendment (f : ExtinctionFacts) (h : f.amendable61n7 = true)
    (hf : f.forceMajeure = none) : extinguishesWithoutRefund f = false := by
  simp [extinguishesWithoutRefund, h, hf]

/-- Exactly three months of incapacity is not enough under n.º 2 b). -/
theorem three_months_exact_not_enough :
    (ForceMajeure.incapacityBeneficiary ⟨2024, 1, 31⟩ ⟨2024, 4, 30⟩).qualifies = false ∧
    (ForceMajeure.incapacityBeneficiary ⟨2024, 1, 31⟩ ⟨2024, 5, 1⟩).qualifies = true := by
  decide

/-! ## Art. 66 — Reduções ou exclusões do apoio -/

/-- Identification state of one potentially eligible animal (n.º 2). -/
structure AnimalIdState where
  correctlyIdentifiedAndRegistered : Bool
  presentOnFarm : Bool
  /-- number of identification means lost (relevant: 1 or 2) -/
  lostMeans : Nat
  /-- a) clearly and individually identified by the remaining elements of the system -/
  identifiedByRemaining : Bool
  /-- b) still identifiable by register, passport, database or other DL 142/2006 means -/
  identifiableOtherwise : Bool
  /-- b) keeper proves corrective steps taken before the announcement of the on-the-spot check -/
  priorCorrectiveProof : Bool

/-- Source: Portaria 54-C/2023 [decreto] art. 66 n.º 2 (vigor 2026-01-01). Whether an animal counts as determined;
otherwise it counts as an animal with non-compliance. `onlyOneLostTwo`: only one animal on the farm lost two means. -/
def animalDetermined (onlyOneLostTwo : Bool) (a : AnimalIdState) : Bool :=
  a.correctlyIdentifiedAndRegistered ||
  (a.presentOnFarm && a.lostMeans == 1 && a.identifiedByRemaining) ||
  (a.presentOnFarm && a.lostMeans == 2 && onlyOneLostTwo && a.identifiableOtherwise && a.priorCorrectiveProof)

/-- Source: Portaria 54-C/2023 [decreto] art. 66 n.º 3 (vigor 2026-01-01). Number of animals on which the aid is
calculated when the declared number exceeds the determined one: determined − diff up to 20 %, determined − 2·diff
above 20 % up to 30 %, nothing above 30 %. `none` when n.º 3 does not apply (no over-declaration). -/
def animalAidBase (declared determined : Nat) : Option Nat :=
  if declared ≤ determined then none
  else
    let diff := declared - determined
    if diff * 100 ≤ 20 * determined then some (determined - diff)
    else if diff * 100 ≤ 30 * determined then some (determined - 2 * diff)
    else some 0

/-- More over-declaration never yields a larger base (n.º 3). -/
theorem animalAidBase_antitone (det d1 d2 : Nat) (h1 : det < d1) (h12 : d1 ≤ d2) :
    ((animalAidBase d2 det).getD 0) ≤ ((animalAidBase d1 det).getD 0) := by
  unfold animalAidBase
  have n1 : ¬ d1 ≤ det := by omega
  have n2 : ¬ d2 ≤ det := by omega
  simp only [n1, n2, if_false]
  split <;> split <;> (try split) <;> (try split) <;> simp <;> omega

/-- Cliff at 20 %: with 10 determined, declaring 12 pays on 8, declaring 13 pays on 4. -/
theorem animal_cliff_20 : animalAidBase 12 10 = some 8 ∧ animalAidBase 13 10 = some 4 := by decide

/-- Cliff at 30 %: with 10 determined, declaring 13 pays on 4, declaring 14 pays on nothing. -/
theorem animal_cliff_30 : animalAidBase 13 10 = some 4 ∧ animalAidBase 14 10 = some 0 := by decide

/-- 0,1 ha in m². -/
def toleranceM2 : Nat := 1000
/-- 2 ha in m². -/
def twoHectaresM2 : Nat := 20000

/-- n.º 5 c) applies: difference ≤ 0,1 ha and ≤ 20 % of the candidate area. -/
def toleranceApplies (cand det : Nat) : Bool :=
  let diff := cand - det
  decide (diff ≤ toleranceM2 ∧ diff * 100 ≤ 20 * cand)

/-- n.º 5 b) applies: difference above 50 % (of the determined area). -/
def exclusionApplies (cand det : Nat) : Bool :=
  decide ((cand - det) * 100 > 50 * det)

/-- n.º 5 a) threshold: difference above 3 % of the determined area or above 2 ha. -/
def penaltyThreshold (cand det : Nat) : Bool :=
  let diff := cand - det
  decide (diff * 100 > 3 * det ∨ diff > twoHectaresM2)

/-- The band not dealt with by n.º 5 (over-declaration, no tolerance, below both a) thresholds). -/
def areaNoPenaltyBand (cand det : Nat) : Bool :=
  decide (det < cand) && !toleranceApplies cand det && !penaltyThreshold cand det

/-- Source: Portaria 54-C/2023 [decreto] art. 66 n.º 5 a), b), c) e n.º 9 (vigor 2026-01-01). Area (m²) on which
the aid is calculated after an on-the-spot check: candidate area if the determined one is larger (n.º 9); tolerance
of 0,1 ha / 20 % (c); exclusion above 50 % (b); determined − 1,5·diff above 3 % or 2 ha (a); otherwise the
determined area (unregulated band, see header). `toleranceFirst` chooses the order of c) and a). -/
def aidArea (toleranceFirst : Bool) (cand det : Nat) : Nat :=
  if cand ≤ det then cand
  else
    if toleranceFirst && toleranceApplies cand det then cand
    else if exclusionApplies cand det then 0
    else if penaltyThreshold cand det then det - (3 * (cand - det)) / 2
    else if toleranceApplies cand det then cand
    else det

/-- n.º 9: the aid area never exceeds the candidate area, under either reading. -/
theorem aidArea_le_cand (b : Bool) (cand det : Nat) : aidArea b cand det ≤ cand := by
  unfold aidArea
  split
  · omega
  · split
    · omega
    · split
      · omega
      · split
        · omega
        · split <;> omega

/-- The tolerance of c) (≤ 20 % of the candidate) implies a difference ≤ 25 % of the determined area, so it can never
meet the exclusion of b). -/
theorem tolerance_excludes_exclusion (cand det : Nat) (h : toleranceApplies cand det = true) :
    exclusionApplies cand det = false := by
  simp [toleranceApplies, exclusionApplies] at *
  omega

/-- c) and a) overlap: 1 ha determined, 1,1 ha candidate is within the tolerance and above 3 %. -/
theorem tolerance_and_penalty_overlap :
    toleranceApplies 11000 10000 = true ∧ penaltyThreshold 11000 10000 = true := by decide

/-- The two orders of c) and a) give different areas: 1,1 ha vs 0,85 ha. -/
theorem readings_differ : aidArea true 11000 10000 = 11000 ∧ aidArea false 11000 10000 = 8500 := by decide

/-- Reverse cliff of c): with 10 ha determined, declaring 0,1 ha more is paid in full, declaring 1 m² more than that
is paid only on the determined area. -/
theorem tolerance_cliff :
    aidArea true 101000 100000 = 101000 ∧ aidArea true 101001 100000 = 100000 ∧
    areaNoPenaltyBand 101001 100000 = true := by decide

/-- Cliff at 50 %: 1 ha determined, 1,5 ha candidate pays on 0,25 ha; one more m² pays nothing. -/
theorem area_cliff_50 : aidArea true 15000 10000 = 2500 ∧ aidArea true 15001 10000 = 0 := by decide

/-- Payment-request history by commitment year (index 0 = year 1); `true` = request presented. -/
def missedTwoConsecutive : List Bool → Bool
  | a :: b :: rest => (!a && !b) || missedTwoConsecutive (b :: rest)
  | _ => false

/-- Source: Portaria 54-C/2023 [decreto] art. 66 n.º 6 (vigor 2026-01-01). Total refund of the support and
extinction of the commitment: breach of any eligibility criterion (a), or no payment request in two consecutive years,
or, for «Manutenção das raças autóctones», in the second commitment year (b). -/
def totalRefund (eligibilityBreached racasAutoctones : Bool) (requests : List Bool) : Bool :=
  eligibilityBreached || missedTwoConsecutive requests ||
  (racasAutoctones && requests[1]? == some false)

/-- For «Manutenção das raças autóctones» a single missed request in year 2 suffices; for other interventions it
does not. -/
theorem racas_single_miss :
    totalRefund false true [true, false, true] = true ∧
    totalRefund false false [true, false, true] = false := by decide

/-! ## Art. 68 — Disposição transitória -/

/-- Source: Portaria 54-C/2023 [decreto] art. 68 n.º 1 (vigor 2026-01-01). For 2023 to 2025 the data-sharing
commitment (art. 13 n.º 1 g), 18 g), 22 n.º 1 c), 27 n.º 1 f)) is met by holding the data in electronic form. -/
def dataSharingMet (year : Nat) (holdsElectronic ordinaryCompliance : Bool) : Bool :=
  ordinaryCompliance || (decide (2023 ≤ year ∧ year ≤ 2025) && holdsElectronic)

/-- Source: Portaria 54-C/2023 [decreto] art. 68 n.º 2 (vigor 2026-01-01). In 2023, by derogation from art. 55 a),
farms whose breeding females are not bred pure may benefit if they have a male registered in the herd-book of the
same breed or joined the herd-book entity's artificial insemination programme. -/
def meetsArt55aOrDerogation (year : Nat) (meetsArt55a registeredMale aiProgramme : Bool) : Bool :=
  meetsArt55a || (year == 2023 && (registeredMale || aiProgramme))

/-- 9 October 2023. -/
def ninthOctober2023 : Date := ⟨2023, 10, 9⟩

/-- Source: Portaria 54-C/2023 [decreto] art. 68 n.º 3 e 4 (vigor 2026-01-01). In the PU of 2023 the analysis
results (art. 12 b), 17 b)) and the PGPF (art. 21 n.º 1 c)) may be delivered until 9 October; the ordinary deadline
is an input. -/
def deliveredInTime (puYear : Nat) (ordinaryDeadline delivered : Date) : Bool :=
  decide (delivered ≤ ordinaryDeadline) || (puYear == 2023 && decide (delivered ≤ ninthOctober2023))

/-- Source: Portaria 54-C/2023 [decreto] art. 68 n.º 5 (vigor 2026-01-01). In the PU of 2023 the criterion of
art. 21 n.º 1 b) is verified from 9 October. -/
def art21bCheckDate (puYear : Nat) (ordinaryCheckDate : Date) : Date :=
  if puYear == 2023 then ninthOctober2023 else ordinaryCheckDate

/-- The 2023 extension never makes a delivery that was in time under the ordinary deadline late. -/
theorem extension_only_extends (y : Nat) (o d : Date) (h : d ≤ o) : deliveredInTime y o d = true := by
  simp [deliveredInTime, h]

end Law.Acts.Portaria_54_C_2023.P014
