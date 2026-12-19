import Law.Common

/-!
# Lei 2110/1961 (Regulamento Geral das Estradas e Caminhos Municipais), batch 014

## Articles formalized
* Art. 74 and §§ 1.º, 2.º (summons to repair buildings/fences of bad aspect; municipal labour for small owners;
  execution at the owner's cost on default).
* Art. 75 and §§ 1.º, 2.º (lowering of fence walls / cutting trees at the council's expense; terrain above 1,20 m;
  exclusion of the art. 59 n.ºs 2.º-4.º cases).
* Art. 79 and §§ 1.º, 2.º («faixas de respeito»: 8 m / 6 m / 100 m; agricultural and forestry exemptions).
* Art. 94 and §§ 1.º, 2.º (fine of 500$00; recidivism "mais um terço"; prior notification).
* Art. 95 and § único (fine of 100$00 plus one third per recidivism; 500$00 for continuing suspended works).
* Art. 96 (residual fine of 100$00 plus one third per recidivism).
* Art. 98 (10-day voluntary payment after postal notification; otherwise the auto goes to court).
* Art. 106 and §§ 1.º, 2.º (works ban on the strip of a planned road; indemnity after 3 years, expropriation after 5).

## Modelling choices and readings
* Money is in centavos (`Centavos := Nat`, 1$00 = 100 centavos). Fines with a "terço" are not whole centavos
  (500$00 / 3), so fines are computed exactly in **thirds of a centavo** (`Thirds`); `toThirds` converts.
* Lengths are in centimetres (1,20 m = 120) and strip widths in metres.
* Art. 74: "mau aspecto, em virtude de deficiente conservação ou imperfeita construção" is a judgment `Bool`.
  § 1.º "rendimento colectável da totalidade dos seus prédios inferior a 250$00" is strict (`<`). The council
  supplying labour is a discretionary choice ("poderão"), an input; it is only lawful for a small owner.
  § 2.º: on default the works are done at the owner's cost; the text does not carve out the labour of a small owner,
  so the owner's cost on default is modelled as the full cost (noted, not a finding: § 1.º is a favour the council
  "poderá" grant to an owner who carries out the works).
* Art. 75: the harms ("prejudicarem a vista de panoramas considerados de interesse ou apresentarem inconvenientes...")
  are judgment `Bool`s, alternatives. The target height "fixada no artigo 59.º" is read as the general 1,20 m above
  the berma (art. 59 corpo), defined locally. § 2.º: the art. 59 case of the fence is an input; for n.ºs 2.º-4.º the
  article applies only if "circunstâncias especiais" AND isolation preserved AND aesthetics not prejudiced.
  § 1.º "nível superior a 1,20 m" is strict; indemnity is due only "se houver prejuízos".
* Art. 79: "estende-se até à distância de 8 m" is read inclusively (distance ≤ width) and measured beyond the
  limit line of the road zone. A licence is needed inside the strip unless § 1.º (cultivation of the land) or
  § 2.º (forest land in charge of the forestry services, for their specific activity) applies.
* Art. 94 § 1.º "mais um terço" is a single increment (contrast arts. 95/96 "por cada reincidência").
  § 2.º is read as: opposition under n.ºs 1.º and 2.º is punishable only if the owner/tenant/usufructuary was notified
  beforehand; destroying markers needs no notification. "Intencionalmente" and "sem justa causa" are `Bool`s.
* Arts. 95/96 "acrescida de um terço por cada reincidência" is read linearly (100$00 × (1 + k/3) for the k-th
  recidivism); the compound reading (× (4/3)^k) is also defined, and `fine95_readings_differ` shows they first
  differ at k = 2.
* Art. 98: "no prazo de dez dias, a seguir à notificação" counts calendar days from the day after notification:
  the last day is notification + 10 days. Payment on or before it is voluntary; otherwise the auto goes to court.
* Art. 106: "durar mais de três anos" / "mais de cinco anos" is read as: the evaluation date is strictly after the
  same calendar day 3 / 5 years after the start of the ban (compared by `Date.key`, so 29 February is harmless).

## Theorems
* `smallOwner_threshold`: the § 1.º favour switches off exactly at 250$00.
* `advertising_strip_contains_works_strip`: the advertising strip (100 m) covers the works strip for both road kinds.
* `fine94_recidivism_not_whole_centavos`: 500$00 + 1/3 is not a whole number of centavos (drafting note).
* `fine95_linear_mono`, `fine95_readings_differ`: growth of the per-recidivism fine and the two readings.
* `fine95_overtakes_fine94`: under the linear reading, from the 18th recidivism unlicensed works are fined more than
  recidivist destruction of road markers (art. 94), whose increment does not grow.
* `fine95_overtakes_suspended`: from the 13th recidivism, unlicensed works cost more than continuing works
  whose suspension was ordered (§ único, flat 500$00 without recidivism increment).
* `expropriation_implies_indemnity`: the 5-year right implies the 3-year right.
* `voluntary_iff_by_deadline`.

## Findings
None. The flat § único fine versus the growing art. 95 corpo fine (`fine95_overtakes_suspended`) is a design
oddity of the 1961 text (fines in escudos, long since converted/overtaken), recorded as a note only.

## Left out
Art. 95 reference to art. 165.º §§ 1.º, 3.º of the RGEU (another act, not read here); art. 101 collection procedure
(only cited by art. 74 § 2.º); art. 109 (triaged: transitional rule expired on 31 December 1969).
-/

namespace Law.Acts.Lei_2110_1961.P014

open Law

/-- Amounts in centavos (1$00 = 100 centavos). -/
abbrev Centavos := Nat
/-- Amounts in thirds of a centavo, for exact "um terço" increments. -/
abbrev Thirds := Nat

def toThirds (c : Centavos) : Thirds := 3 * c

/-! ### Art. 74 -/

/-- Source: Lei 2110/1961 [decreto] art. 74 (vigor 1900-01-01). The council may summon the owner/usufructuary of a building or fence adjoining a municipal road that shows bad aspect due to poor upkeep or imperfect construction. -/
def maySummonRepair (adjoinsMunicipalRoad badAspectFromUpkeepOrConstruction : Bool) : Bool :=
  adjoinsMunicipalRoad && badAspectFromUpkeepOrConstruction

/-- Source: Lei 2110/1961 [decreto] art. 74 § 1.º (vigor 1900-01-01). Income ceiling: 250$00 of total rendimento colectável. -/
def smallOwnerCeiling : Centavos := 25000

/-- Source: Lei 2110/1961 [decreto] art. 74 § 1.º (vigor 1900-01-01). The council may supply the labour only if the owner's total taxable income from all his buildings is below 250$00. -/
def mayProvideLabour (totalTaxableIncome : Centavos) : Bool :=
  decide (totalTaxableIncome < smallOwnerCeiling)

/-- Who bears what. -/
structure Burden where
  ownerPaysLabour : Bool
  ownerPaysMaterials : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 74 §§ 1.º, 2.º (vigor 1900-01-01). Burden of the works: if the summons is complied with in time, the owner pays materials and pays labour unless the council lawfully supplied it (§ 1.º); on default the works are done under municipal staff at the owner's cost (§ 2.º, collected under art. 101). -/
def burden (totalTaxableIncome : Centavos) (councilSuppliesLabour compliedInTime : Bool) : Burden :=
  if compliedInTime then
    { ownerPaysLabour := !(councilSuppliesLabour && mayProvideLabour totalTaxableIncome),
      ownerPaysMaterials := true }
  else
    { ownerPaysLabour := true, ownerPaysMaterials := true }

theorem smallOwner_threshold :
    mayProvideLabour 24999 = true ∧ mayProvideLabour 25000 = false := by decide

/-- A council's offer of labour to an owner at or above the ceiling has no effect: he still pays labour. -/
theorem labour_offer_ineffective_above_ceiling (i : Nat) (h : 25000 ≤ i) (c : Bool) :
    (burden i c true).ownerPaysLabour = true := by
  have : ¬ i < 25000 := by omega
  simp [burden, mayProvideLabour, smallOwnerCeiling, this]

/-! ### Art. 75 -/

/-- Source: Lei 2110/1961 [decreto] art. 59 (vigor 1900-01-01). General maximum height of non-openwork fences: 1,20 m above the berma (in cm). -/
def generalFenceHeight : Nat := 120

/-- The art. 59 case a fence falls under (`general` = corpo; `n k` = n.º k.º). -/
inductive Art59Case
  | general | n1 | n2 | n3 | n4 | n5
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 75 § 2.º (vigor 1900-01-01). The article does not apply to the art. 59 n.ºs 2.º, 3.º, 4.º cases, unless special circumstances require it AND the new walls still ensure isolation AND the aesthetics of the whole is not prejudiced. -/
def art75Applies (c : Art59Case) (specialCircumstances isolationKept aestheticsKept : Bool) : Bool :=
  match c with
  | .n2 | .n3 | .n4 => specialCircumstances && isolationKept && aestheticsKept
  | _ => true

/-- Source: Lei 2110/1961 [decreto] art. 75 (vigor 1900-01-01). The council may, at its own expense, lower the fence wall to the art. 59 height (or cut trees) if they harm a panorama of interest, are inconvenient to the road or to traffic visibility, and the owner did not do it within the fixed time. -/
def mayLowerOrCut (c : Art59Case) (specialCircumstances isolationKept aestheticsKept : Bool)
    (harmsPanorama inconvenientForRoad harmsVisibility : Bool) (ownerActedInTime : Bool) : Bool :=
  art75Applies c specialCircumstances isolationKept aestheticsKept &&
  (harmsPanorama || inconvenientForRoad || harmsVisibility) && !ownerActedInTime

/-- Source: Lei 2110/1961 [decreto] art. 75 (vigor 1900-01-01). Height the wall is reduced to (cm): the general art. 59 height, never raising a lower wall. -/
def reducedHeight (wallHeight : Nat) : Nat := min wallHeight generalFenceHeight

/-- Source: Lei 2110/1961 [decreto] art. 75 § 1.º (vigor 1900-01-01). Where the adjoining terrain is more than 1,20 m above the berma/pavement, after prior notice the council may lower the walls to 1,20 m and slope the terrain above. -/
def mayLowerAndSlope (c : Art59Case) (specialCircumstances isolationKept aestheticsKept : Bool)
    (terrainAboveBerma : Nat) (ownerNotified : Bool) : Bool :=
  art75Applies c specialCircumstances isolationKept aestheticsKept &&
  decide (terrainAboveBerma > generalFenceHeight) && ownerNotified

/-- Source: Lei 2110/1961 [decreto] art. 75 § 1.º (vigor 1900-01-01). Indemnity is owed under § 1.º only if there is damage ("justa indemnização, se houver prejuízos"). -/
def indemnityOwed75 (lowered damage : Bool) : Bool := lowered && damage

/-- A retaining wall (art. 59 n.º 1.º) is not shielded by § 2.º: it can always be lowered under § 1.º once notified. -/
theorem retaining_wall_not_exempt (t : Nat) (h : t > 120) (s i a : Bool) :
    mayLowerAndSlope .n1 s i a t true = true := by
  simp [mayLowerAndSlope, art75Applies, generalFenceHeight]; omega

theorem reducedHeight_le (w : Nat) : reducedHeight w ≤ 120 ∧ reducedHeight w ≤ w := by
  unfold reducedHeight generalFenceHeight; omega

/-! ### Art. 79 -/

inductive RoadKind | estrada | caminho
  deriving DecidableEq, Repr

inductive Purpose
  | works        -- construção, reconstrução, reparação de edifícios e vedações, trabalhos de qualquer natureza
  | advertising  -- inscrições, tabuletas, anúncios, outros meios de publicidade
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 79 a), b) (vigor 1900-01-01). Width (m) of the «faixa de respeito» beyond the limit line of the road zone: 8 m (estradas) / 6 m (caminhos) for works, 100 m for advertising. -/
def stripWidth : Purpose → RoadKind → Nat
  | .works, .estrada => 8
  | .works, .caminho => 6
  | .advertising, _ => 100

/-- Source: Lei 2110/1961 [decreto] art. 79 §§ 1.º, 2.º (vigor 1900-01-01). A municipal licence is required for the act iff it lies within the strip, is not farming of the land (§ 1.º), and is not a forestry-services activity on a crossing of forest land in their charge (§ 2.º). -/
def licenceRequired (p : Purpose) (r : RoadKind) (distanceBeyondZone : Nat)
    (isCultivation forestryServicesActivityOnTheirLand : Bool) : Bool :=
  decide (distanceBeyondZone ≤ stripWidth p r) && !isCultivation && !forestryServicesActivityOnTheirLand

theorem advertising_strip_contains_works_strip (r : RoadKind) (d : Nat) (a b : Bool) :
    licenceRequired .works r d a b = true → licenceRequired .advertising r d a b = true := by
  cases r <;> simp only [licenceRequired, stripWidth, Bool.and_eq_true, decide_eq_true_eq] <;>
    exact fun ⟨⟨h1, h2⟩, h3⟩ => ⟨⟨by omega, h2⟩, h3⟩

/-! ### Arts. 94, 95, 96 -/

/-- Source: Lei 2110/1961 [decreto] art. 94 (vigor 1900-01-01). Base fine: 500$00. -/
def fine94Base : Centavos := 50000

/-- Source: Lei 2110/1961 [decreto] art. 94 corpo, § 2.º (vigor 1900-01-01). Punishable conduct: intentionally destroying/moving markers; or, without just cause, opposing entry of municipal technical staff (1.º) or the road servitudes (2.º), the latter only after prior notification of the owner, tenant or usufructuary. -/
def art94Offence (intentionalMarkerDamage opposedEntry opposedServitude justCause notified : Bool) : Bool :=
  intentionalMarkerDamage || ((opposedEntry || opposedServitude) && !justCause && notified)

/-- Source: Lei 2110/1961 [decreto] art. 94 § 1.º (vigor 1900-01-01). Fine in thirds of a centavo: 500$00, plus one third (a single increment) for a recidivist. -/
def fine94 (recidivist : Bool) : Thirds :=
  if recidivist then toThirds fine94Base + fine94Base else toThirds fine94Base

/-- Source: Lei 2110/1961 [decreto] art. 95 (vigor 1900-01-01). Base fine for acts/works without or in breach of the licence: 100$00. -/
def fine95Base : Centavos := 10000

/-- Source: Lei 2110/1961 [decreto] art. 95 (vigor 1900-01-01). Fine (thirds of a centavo) for the `k`-th recidivism (k = 0: first offence), linear reading: 100$00 + k × (100$00 / 3). -/
def fine95 (k : Nat) : Thirds := toThirds fine95Base + k * fine95Base

/-- Source: Lei 2110/1961 [decreto] art. 95 (vigor 1900-01-01). Compound reading of "acrescida de um terço por cada reincidência": 100$00 × (4/3)^k; this is the exact numerator in centavos over the denominator 3^k. -/
def fine95CompoundNum (k : Nat) : Nat := fine95Base * 4 ^ k

/-- Source: Lei 2110/1961 [decreto] art. 95 § único (vigor 1900-01-01). Continuing works whose suspension was ordered: flat 500$00 (no recidivism increment). -/
def fineSuspendedWorks : Thirds := toThirds 50000

/-- Source: Lei 2110/1961 [decreto] art. 96 (vigor 1900-01-01). Residual fine for breaches with no special penalty: 100$00 plus one third per recidivism, without prejudice to damages. -/
def fine96 (k : Nat) : Thirds := toThirds 10000 + k * 10000

theorem fine94_recidivism_not_whole_centavos : fine94 true % 3 ≠ 0 := by decide

theorem fine95_linear_mono (k : Nat) : fine95 k < fine95 (k + 1) := by
  simp only [fine95, toThirds, fine95Base, Thirds, Centavos]; omega

/-- Linear vs compound: equal at k = 1 (both over denominator 3), differ at k = 2 (166$66(6) vs 177$77(7), over 9). -/
theorem fine95_readings_differ :
    fine95 1 = fine95CompoundNum 1 ∧ 3 * fine95 2 ≠ fine95CompoundNum 2 := by decide

theorem fine96_eq_fine95 (k : Nat) : fine96 k = fine95 k := rfl

theorem fine95_overtakes_fine94 (k : Nat) : fine95 k > fine94 true ↔ k ≥ 18 := by
  simp only [fine95, fine94, toThirds, fine95Base, fine94Base, Thirds, Centavos, if_true]; omega

theorem fine95_overtakes_suspended (k : Nat) : fine95 k > fineSuspendedWorks ↔ k ≥ 13 := by
  simp only [fine95, fineSuspendedWorks, toThirds, fine95Base, Thirds, Centavos]; omega

/-! ### Art. 98 -/

/-- Source: Lei 2110/1961 [decreto] art. 98 (vigor 1900-01-01). Last day for voluntary payment: 10 days after the postal notification (with acknowledgement of receipt). -/
def voluntaryPaymentDeadline (notification : Date) : Date := notification.addDays 10

inductive FineOutcome | paidVoluntarily | sentToCourt
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 98 (vigor 1900-01-01). Payment by the deadline is voluntary; otherwise the auto is sent to court for judgment. -/
def fineOutcome (notification : Date) (paidOn : Option Date) : FineOutcome :=
  match paidOn with
  | some p => if p ≤ voluntaryPaymentDeadline notification then .paidVoluntarily else .sentToCourt
  | none => .sentToCourt

theorem voluntary_iff_by_deadline (n p : Date) :
    fineOutcome n (some p) = .paidVoluntarily ↔ p ≤ voluntaryPaymentDeadline n := by
  unfold fineOutcome; split <;> simp_all

/-! ### Art. 106 -/

/-- Same calendar day `n` years later (compared by key only). -/
def yearsAfter (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: Lei 2110/1961 [decreto] art. 106 § 1.º (vigor 1900-01-01). After more than three years of the works ban, the owner may claim indemnity for the damage directly and necessarily caused by the reservation. -/
def mayClaimIndemnity (banStart now : Date) (banOngoing : Bool) : Bool :=
  banOngoing && decide (yearsAfter banStart 3 < now)

/-- Source: Lei 2110/1961 [decreto] art. 106 § 2.º (vigor 1900-01-01). After more than five years of the ban, the owner may demand immediate expropriation. -/
def mayDemandExpropriation (banStart now : Date) (banOngoing : Bool) : Bool :=
  banOngoing && decide (yearsAfter banStart 5 < now)

theorem expropriation_implies_indemnity (s n : Date) (b : Bool) :
    mayDemandExpropriation s n b = true → mayClaimIndemnity s n b = true := by
  simp only [mayDemandExpropriation, mayClaimIndemnity, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨hb, h⟩
  refine ⟨hb, ?_⟩
  show (yearsAfter s 3).key < n.key
  have h' : (yearsAfter s 5).key < n.key := h
  simp only [yearsAfter, Date.key] at h' ⊢
  omega

end Law.Acts.Lei_2110_1961.P014
