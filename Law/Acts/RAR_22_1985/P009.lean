import Law.Common

/-!
# Acto de Adesão (RAR 22/1985), annex "art. 403": Annexes and Protocols, the quantitative rules of Protocols 18 to 20 and 23

The DB holds one article (403) which is in fact the whole tail of the instrument: Annex I (textual adaptations to EC acts),
the later annexes and Protocols 1 to 23. Almost all of it is lists of adaptations to other acts, tables that the DB gives
only as "(ver documento original)", and programmatic text. The decidable rules in it are the Portuguese car-import
regime (Protocols 18 and 23), the patent dates (Protocol 19) and the steel restructuring numbers (Protocol 20).

## Articles formalized
Art. 403 (single DB article), parts: Protocol 18 arts. 2 n.º 3, 4 n.º 2 and n.º 4, 5 n.º 2; Protocol 19 n.os 2 and 3;
Protocol 20 n.º 5 a) and the Annex n.os 2 (last indent) and 6; Protocol 23 arts. 1 to 5.

## Modelling choices and readings
* "adesão" (the accession date) is not in this text: it is a parameter. Dates written in the text (1986-01-01, 1987-12-31,
  1992-01-01, 1987-01-01) are used as written.
* Quotas are counts of vehicles. The "constant-price escudo equivalent" of Protocol 18 art. 4 n.º 2 is taken as a number of
  vehicles at constant prices (the 41500 / 44000 figures), with the corrector coefficient out of scope.
* Percent limits are integer percentages; "até ao limite de X%" is inclusive.
* Protocol 18 art. 2 n.º 3: "mais de um quarto do volume" is read as: a brand's share times 4 must not exceed the volume.
  The minimum of 20 units per brand is a right of each brand, and is stated separately; `minRightFitsQuarterCap` shows
  that the two only fit together when the volume is at least 80. The text does not say which prevails below that.
* Protocol 20 annex n.º 2, last indent: "autorizados o mais tardar 36 meses após a adesão" is read as: authorisation date
  at most 36 months after the accession date (month arithmetic, day clamped).
* Protocol 23 art. 5 n.º 2: "12%" is applied to the sum of the base CKD quotas of the brands in "anexo A" as printed.

## Findings
None.

## Left out
Anexos A, B, C tables (images in the DB), the corrector coefficient, the Council's power to change lists, the quotas
for vehicles over 3500 kg in Protocol 18 art. 3 (the rules are only "ver documento original"), Annex I adaptations,
the other Protocols (programmatic, organisational or reference text), and all text of the article not listed above.
-/

namespace Law.Acts.RAR_22_1985.P009

open Law

def d (y m dd : Nat) : Date := ⟨y, m, dd⟩

/-- One month later; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Protocol 18: imports from other Member States -/

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 2 n.º 3: within the CBU quota for vehicles not in the
list of annex A (under 3500 kg), no brand may get more than a quarter of the fixed volume. -/
def withinQuarterCap (volume brandShare : Nat) : Prop := 4 * brandShare ≤ volume

instance (v s : Nat) : Decidable (withinQuarterCap v s) := by unfold withinQuarterCap; infer_instance

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 2 n.º 3: each brand keeps the right to a minimum
quota of 20 units. -/
def minimumBrandQuota : Nat := 20

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 2 n.º 3: an allocation to a brand is acceptable when it
respects the quarter cap and does not leave the brand below its minimum of 20 units. -/
def brandAllocationOk (volume share : Nat) : Prop :=
  withinQuarterCap volume share ∧ minimumBrandQuota ≤ share

instance (v s : Nat) : Decidable (brandAllocationOk v s) := by unfold brandAllocationOk; infer_instance

/-- The minimum right and the quarter cap can be satisfied together exactly when the volume is at least 80. -/
theorem minRightFitsQuarterCap (v : Nat) :
    (∃ s, brandAllocationOk v s) ↔ 80 ≤ v := by
  unfold brandAllocationOk withinQuarterCap minimumBrandQuota
  constructor
  · rintro ⟨s, h1, h2⟩; omega
  · intro h; exact ⟨20, by omega, Nat.le_refl _⟩

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 4 n.º 2: the sum of all brand CKD quotas
(Community and non-Community) is fixed at 41500 vehicles for 1986 and 44000 for 1987 (at constant prices). -/
def totalCkdQuota (year : Nat) : Option Nat :=
  if year = 1986 then some 41500 else if year = 1987 then some 44000 else none

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 4 n.º 4: free use of the base brand quotas up to 90% in
1986 and 93% in 1987; the rest of the quota depends on exports (value added in Portugal), so it is not free. -/
def freeUsePercent (year : Nat) : Option Nat :=
  if year = 1986 then some 90 else if year = 1987 then some 93 else none

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 4 n.º 4: a use of a base quota is free of the export
condition when it is within the free percentage of the base quota; beyond that, it needs the export link
(`exportLinked`, an input: use of the balance "depende da exportação ... com base no valor acrescentado em Portugal"). -/
def useAllowed (year baseQuota used : Nat) (exportLinked : Bool) : Prop :=
  match freeUsePercent year with
  | none => False
  | some p => 100 * used ≤ p * baseQuota ∨ (used ≤ baseQuota ∧ exportLinked = true)

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 18 art. 5 n.º 2: ceiling the Council may later set on additional
CKD quotas of a brand, a percentage of the sum of the base quotas of all brands. -/
def additionalQuotaCeiling (percent sumBaseQuotas : Nat) : Nat := percent * sumBaseQuotas / 100

/-! ### Protocol 19: Portuguese patents -/

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 19 n.º 2: from accession for new patents on processes filed from
accession; for patents filed earlier at the latest from 1992-01-01; not applicable against the holder of another process
patent for an identical product granted before accession (then the burden stays on the patentee). -/
def reversalOfBurdenApplies (accession filed : Date) (otherPatentBeforeAccession : Bool) (today : Date) : Prop :=
  otherPatentBeforeAccession = false ∧
    (if accession ≤ filed then accession ≤ today else d 1992 1 1 ≤ today)

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 19 n.º 3: Portugal joins the Munich and Luxembourg patent
conventions on 1992-01-01; use of art. 95 n.º 4 of the Luxembourg Convention may not delay it past that date. -/
def patentConventionAccessionDate : Date := d 1992 1 1

/-! ### Protocol 20: Portuguese steel -/

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 20 n.º 5 a): ceiling on Portuguese ECSC steel deliveries to the
rest of the Community. First-year level `fixedLevel` (tonnes) is set by the Commission and is never below 80000 t; if there
is no agreement one month before accession, deliveries in the first quarter may not exceed 20000 t. -/
def firstYearLevelOk (fixedLevel : Nat) : Prop := 80000 ≤ fixedLevel

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 20 n.º 5 a): first-quarter deliveries (tonnes) when the Commission
and the Portuguese Government did not agree at least one month before accession. -/
def firstQuarterDeliveriesOk (agreedBeforeDeadline : Bool) (delivered : Nat) : Prop :=
  agreedBeforeDeadline = false → delivered ≤ 20000

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 20 annex n.º 2 last indent: restructuring aid must be authorised
at most 36 months after accession (the exception for closure aid in n.º 4 of the annex is `closureAidException`). -/
def aidAuthorisedInTime (accession authorised : Date) (closureAidException : Bool) : Prop :=
  authorised ≤ addMonths accession 36 ∨ closureAidException = true

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 20 annex n.º 6: R&D aid may not exceed 50% of eligible costs
(costs directly linked to the project, excluding production-process investment); amounts in cents. -/
def rdAidWithinCap (aid eligibleCosts : Cents) : Prop := 100 * aid ≤ 50 * eligibleCosts

instance (a c : Cents) : Decidable (rdAidWithinCap a c) := by unfold rdAidWithinCap; infer_instance

/-! ### Protocol 23: imports from third countries -/

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 23 art. 1: the regime applies from 1986-01-01 to 1987-12-31. -/
def regime23InForce (t : Date) : Prop := d 1986 1 1 ≤ t ∧ t ≤ d 1987 12 31

instance (t : Date) : Decidable (regime23InForce t) := by unfold regime23InForce; infer_instance

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 23 art. 2: yearly CBU quota per brand (under 3500 kg) from
non-co-contracting third countries: 15 units per producer for brands not assembled in Portugal, otherwise 2% of the
vehicles of that brand assembled in Portugal in the previous year (integer division, rounding down). -/
def thirdCountryCbuLimit (assembledInPortugal : Bool) (assembledPreviousYear : Nat) : Nat :=
  if assembledInPortugal then 2 * assembledPreviousYear / 100 else 15

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 23 art. 3: global yearly CBU quota of 30 units for vehicles
over 3500 kg from non-co-contracting third countries. -/
def thirdCountryHeavyCbuQuota : Nat := 30

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 23 art. 4 n.º 3: free use of the base CKD brand quotas up to
90% in 1986 and 93% in 1987; the balance depends on exports. -/
def thirdCountryUseAllowed (year baseQuota used : Nat) (exportLinked : Bool) : Prop :=
  useAllowed year baseQuota used exportLinked

/-- Source: RAR 22/1985 [anexo] art. 403 (vigor 1900-01-01). Protocol 23 art. 5 n.º 2: the additional CKD quotas of exporters that
used all their base quota are limited to a global value of at most 12% of the sum of the base CKD quotas. -/
def additionalCkdWithinCap (additionalTotal sumBaseQuotas : Nat) : Prop :=
  100 * additionalTotal ≤ 12 * sumBaseQuotas

instance (a s : Nat) : Decidable (additionalCkdWithinCap a s) := by unfold additionalCkdWithinCap; infer_instance

/-- The free-use share is higher in 1987 than in 1986, so a use that is free in 1986 is free in 1987. -/
theorem freeUse_monotone (base used : Nat) :
    useAllowed 1986 base used false → useAllowed 1987 base used false := by
  unfold useAllowed freeUsePercent
  simp
  omega

/-- The 12% cap on additional quotas is below the whole base: it never lets the additional quotas exceed the base quotas. -/
theorem additional_le_base (a s : Nat) (h : additionalCkdWithinCap a s) : a ≤ s := by
  unfold additionalCkdWithinCap at h; omega

/-- No quota is free of the export link outside 1986 and 1987. -/
theorem no_free_use_outside (y base used : Nat) (h : y ≠ 1986 ∧ y ≠ 1987) :
    ¬ useAllowed y base used true := by
  unfold useAllowed freeUsePercent
  simp [h.1, h.2]

end Law.Acts.RAR_22_1985.P009
