import Law.Common

/-!
# Portaria 232-A/2008, Regulamento anexo, Capítulo II: Secção III (arts. 26-34) and Secção IV, Subsecção I (arts. 36-38)

## Articles formalized
26, 36 (eligibility of the agricultural supports), 27, 37 (commitments of those supports), 28, 38 (amounts),
29, 32 (eligibility of the forest supports, individual owners and baldios), 30, 33 (their commitments),
31, 34 (their amounts).

## Modelling choices and readings
* Areas are `Nat` (hundredths of a hectare, `Nat`): 0,10 ha = 10, 1,50 ha = 150, 5 ha = 500. Money per hectare is
  `Nat` cents (144 € = 14400, 37,50 € = 3750). A support total is computed exactly in units of 10⁻² cent
  (cents per hectare times centiha); the statute never says how to round, so no rounding is applied.
* Amounts (arts. 28, 31, 34, 38): the statute gives "por hectare e por ano" rates by area bracket and says the
  total is computed "pela aplicação sucessiva dos respectivos escalões" to the eligible area: marginal brackets,
  as in an income tax (`tierTotal`). Where the last bracket is bounded ("até 10 ha"), the area above it earns
  nothing: this is the reading of "sujeita aos limites máximos" in the cap clauses (n.º 4 of art. 28,
  n.º 3 of art. 38, n.º 2 of art. 31 and art. 34).
* Art. 28 n.º 3 / art. 38 n.º 2: the additional direct-sowing amount is computed by the same bracket method on the
  area where the direct-sowing commitment is honoured ("nas áreas em que o mesmo se verificar"), at most the
  rotation area. Art. 27 n.º 7-8 / art. 37 n.º 6-7: an exception technique used on an area removes that area from
  the additional support in that year (read per area, not for the whole holding).
* Art. 28 n.º 2: one isolated chestnut tree counts as 400 m² = 4 centiha.
* "Caso exista" in art. 26 n.º 1 c)-e) and art. 36 n.º 1 c)-d) is read as: if the holding has a qualifying area, at
  least one qualifying area is applied for (`appliesIfExists`); the stronger "all eligible areas" required by n.º 2
  is `appliesToAll`. When no qualifying area exists the condition holds vacuously.
* Art. 26 n.º 1 e): the age requirement ("desde que os castanheiros tenham pelo menos 60 anos") is applied to both
  alternatives (five trees, or 0,50 ha of orchard with 25 trees/ha); the age is that of the youngest tree.
* Art. 26 n.º 6 / art. 29 n.º 3 / art. 36 n.º 5: a SIP parcel crossing the boundary of the geographic area is
  wholly eligible if its area is at most 3 ha (300 centiha).
* Art. 26 n.º 7-8, art. 36 n.º 6-7, art. 29 n.º 4: "área elegível" for the duty to apply for all eligible area is
  read as the n.º 8 definition (agricultural and agro-forestry surface except non-wooded forage space), parcel by
  parcel (`forageUnwoodedOnly` marks a parcel that is exclusively such space).
* Commitments (arts. 27, 30, 33, 37): the decidable conditions (shares of area, strip widths and spacings, dates,
  distances, ratios, exceptions with their conditions) are encoded exactly. Obligations whose content is only
  "de acordo com as indicações da ELA", "boas práticas", "proteger", "promover", "manter em bom estado" are
  `Bool` inputs (the statute leaves them to the ELA or to judgment); they are conjoined with the decidable rules.
  Obligations listed as "(Revogada.)" are omitted.
* Art. 27 n.º 4 d): "Não mobilizar o solo, excepto se autorizado pela ELA, designadamente para controlo de
  infestações e em áreas inferiores a 10 % da parcela". Read here as: tillage only with ELA authorisation and on
  less than 10 % of the parcel (`soilTillageOk`); the weaker reading (authorisation alone) is `soilTillageOkWeak` and
  `tillage_readings_differ` gives the exact case where they differ.
* Art. 27 n.º 3 g): "maioritariamente" is read as more than half of the rotation area.
* Art. 30 n.º 5 a), art. 33 n.º 3 c) i): the clearing of "pelo menos 20 % da área candidatada até um limite a
  indicar pela ELA" is read as: cleared area at least 20 % of the candidate area, or at least the limit if the ELA
  fixed one; "semear ... um quarto dessa área" (IQFP ≤ 2) is read as at least a quarter of the cleared area.
* Art. 33 n.º 1 d): the lists of comproprietors are updated on a date within the calendar year and not after 31
  December of that year.
* Arts. 31/34 al. a) list five supports with one scale; al. b) (maciços) has no bracket above 50 ha.
* Commitments bind "a partir de 1 de Outubro do ano do pedido de apoio" (`commitmentStart`).

## Findings
* `rotation_access_ignores_stocking`: depends on the reading. Art. 26 n.º 1 opens with «Podem
  beneficiar dos apoios previstos nesta subsecção os candidatos que reúnam as seguintes condições»,
  and b) is the limit of 2 CN/ha; n.º 3 says that «A verificação das condições previstas nas alíneas
  a) e c) do n.º 1 permite o acesso» to the support «Manutenção da rotação de sequeiro cereal -
  pousio», without b). The wording is the one of Portaria 1234/2010, which is not in the database.
  - n.º 1 requires its conditions for every support of the subsection, and n.º 3 only chooses the
    support: a candidate above 2 CN/ha has access by n.º 3 and is excluded by n.º 1;
  - n.º 3 is the special rule for this support and waives b), as modelled here. No defect.

## Observations (not findings)
* `ecoAccess_without_special_areas`: the «Ajuda à conservação da estrutura ecológica de base» needs,
  besides a) and b), only c) to e) of art. 26 n.º 1, which are vacuous for a holding without
  rotation, high-value pasture or old chestnut areas. It is an express condition and not a defect:
  each of the three says «Candidatem, caso exista».
* `relic_stands_capped`, `riparian_not_capped`: art. 31 n.º 1 b) has no bracket above 50 ha, while
  a) keeps one of 10 €/ha there, so a relic-stand area above 50 ha earns nothing for the excess. It
  is an express choice and not a defect: by n.º 2 the area is «sujeita aos limites máximos previstos
  no número anterior», and that is the only such limit in n.º 1.

## Left out
Judgment-only obligations listed above (they are `Bool` inputs); revoked paragraphs; art. 27 n.º 1 and art. 30 n.º 1
references to "artigo 5.º" (common commitments of the Regulation, outside this batch); the form and content of
the PIP / PGP (model on www.proder.pt) beyond "approved and on the model".
-/

namespace Law.Acts.Portaria_232_A_2008.P002

open Law

/-- Area in hundredths of a hectare (1 ha = 100). -/
abbrev CentiHa := Nat

/-- A payment bracket: upper limit of the cumulative area (`none` = no upper limit) and the rate in cents per ha. -/
abbrev Tier := Option Nat × Nat

/-- Area of the eligible area falling at or below the bracket's upper limit. -/
def topOf (a : Nat) : Option Nat → Nat
  | none => a
  | some u => min a u

/-- The lower limit of the next bracket. -/
def nextPrev (prev : Nat) : Option Nat → Nat
  | none => prev
  | some u => u

/-- Successive application of brackets starting above cumulative area `prev`. -/
def tierGo (a : Nat) : Nat → List Tier → Nat
  | _, [] => 0
  | prev, (up, r) :: ts => r * (topOf a up - prev) + tierGo a (nextPrev prev up) ts

/-- Total of a bracket schedule on `a` centiha, in units of 10⁻² cent (cents per ha times centiha). -/
def tierTotal (ts : List Tier) (a : Nat) : Nat := tierGo a 0 ts

theorem tierGo_mono {a b : Nat} (h : a ≤ b) :
    ∀ (ts : List Tier) (prev : Nat), tierGo a prev ts ≤ tierGo b prev ts
  | [], _ => Nat.le_refl _
  | (up, r) :: ts, prev => by
    simp only [tierGo]
    have h1 : topOf a up - prev ≤ topOf b up - prev := by
      cases up <;> simp only [topOf] <;> omega
    exact Nat.add_le_add (Nat.mul_le_mul_left r h1) (tierGo_mono h ts _)

/-- More eligible area never yields a smaller total: successive brackets have no cliffs. -/
theorem tierTotal_mono (ts : List Tier) {a b : Nat} (h : a ≤ b) : tierTotal ts a ≤ tierTotal ts b :=
  tierGo_mono h ts 0

/-! ## Arts. 28 and 38: amounts of the agricultural supports -/

/-- The supports of the agricultural subsection (art. 28) and of the Secção IV subsection (art. 38). -/
inductive Aid28 where
  | ecoStructure      -- «Ajuda à conservação da estrutura ecológica de base»
  | rotation          -- «Manutenção da rotação de sequeiro cereal - pousio»
  | pastureDry        -- «Manutenção de pastagens permanentes com alto valor natural», em sequeiro
  | pastureIrrigated  -- «...», em regadio
  | soutos            -- «Conservação dos soutos notáveis da Terra Fria»
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 28 n.º 1 (vigor 2010-12-11). Rate brackets (cents per ha per year; 5 ha = 500 centiha) of each support. -/
def tiers28 : Aid28 → List Tier
  | .ecoStructure => [(some 500, 14400), (some 1000, 10000)]
  | .rotation => [(some 2000, 12000), (some 10000, 9000), (some 25000, 4500), (none, 1000)]
  | .pastureDry => [(some 1000, 12000), (some 5000, 9000), (some 10000, 5000), (none, 1500)]
  | .pastureIrrigated => [(some 500, 24000), (some 1000, 10000), (none, 5000)]
  | .soutos => [(some 200, 60000), (some 500, 45000), (none, 25000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 28 n.º 3 (vigor 2010-12-11). Additional direct-sowing brackets, cumulative with the rotation support. -/
def addOn28 : List Tier := [(some 5000, 7500), (some 10000, 6000), (some 25000, 3750), (none, 1500)]

/-- Source: Portaria 232-A/2008 [anexo] art. 28 n.º 2 (vigor 2010-12-11). Area of `n` isolated Castanea sativa trees: 400 m² each = 4 centiha. -/
def isolatedChestnutArea (n : Nat) : Nat := 4 * n

/-- Source: Portaria 232-A/2008 [anexo] art. 28 n.º 1, 3, 4, 5 (vigor 2010-12-11). Annual support (10⁻² cent) for `area` eligible centiha; for the rotation support the direct-sowing supplement is added on the (at most rotation-sized) area with the commitment. -/
def support28 (aid : Aid28) (area directSowingArea : Nat) : Nat :=
  tierTotal (tiers28 aid) area + (if aid = .rotation then tierTotal addOn28 (min directSowingArea area) else 0)

/-- Source: Portaria 232-A/2008 [anexo] art. 38 n.º 1 (vigor 2010-12-11). Rate brackets of the supports of the second subsection (no soutos support there). -/
def tiers38 : Aid28 → Option (List Tier)
  | .ecoStructure => some [(some 500, 14400), (some 1000, 10000)]
  | .rotation => some [(some 2000, 12000), (some 10000, 9000), (some 25000, 4500), (none, 1000)]
  | .pastureDry => some [(some 1000, 12000), (some 5000, 9000), (some 10000, 5000), (none, 1500)]
  | .pastureIrrigated => some [(some 500, 24000), (some 1000, 10000), (none, 5000)]
  | .soutos => none

/-- Source: Portaria 232-A/2008 [anexo] art. 38 n.º 2 (vigor 2010-12-11). Additional direct-sowing brackets (37,50 € = 3750 cents). -/
def addOn38 : List Tier := [(some 5000, 7500), (some 10000, 6000), (some 25000, 3750), (none, 1500)]

/-- Source: Portaria 232-A/2008 [anexo] art. 38 n.º 1, 2, 3, 4 (vigor 2010-12-11). Annual support (10⁻² cent); `none` for the support that does not exist in this subsection. -/
def support38 (aid : Aid28) (area directSowingArea : Nat) : Option Nat :=
  (tiers38 aid).map fun ts =>
    tierTotal ts area + (if aid = .rotation then tierTotal addOn38 (min directSowingArea area) else 0)

/-- Arts. 28 and 38 give the same schedules for every support that exists in both. -/
theorem tiers38_eq_tiers28 : ∀ a, a ≠ Aid28.soutos → tiers38 a = some (tiers28 a) := by
  intro a h; cases a <;> first | rfl | exact absurd rfl h

theorem addOn38_eq_addOn28 : addOn38 = addOn28 := rfl

theorem support38_eq_support28 (a : Aid28) (h : a ≠ Aid28.soutos) (x y : Nat) :
    support38 a x y = some (support28 a x y) := by
  cases a <;> first | exact absurd rfl h | rfl

/-- The ecological-structure support stops at 10 ha: the area beyond earns nothing, so the most a holding can
receive is 1 220 € (12 200 000 in units of 10⁻² cent). -/
theorem eco_support_capped (a : Nat) (h : 1000 ≤ a) : tierTotal (tiers28 .ecoStructure) a = 12200000 := by
  simp [tierTotal, tierGo, tiers28, topOf, nextPrev]
  omega

/-- Exact value at the end of each bracket (no cliff: the next hectare is paid at the lower bracket rate). -/
theorem rotation_at_20ha_vs_21ha :
    tierTotal (tiers28 .rotation) 2000 = 24000000 ∧ tierTotal (tiers28 .rotation) 2100 = 24900000 := by decide

/-! ## Arts. 31 and 34: amounts of the forest supports -/

/-- The six forest supports of arts. 29-34. -/
inductive ForestAid where
  | renaturalization  -- «Renaturalização de manchas florestais»
  | diversity         -- «Conservação e recuperação da diversidade interespecífica nos povoamentos florestais»
  | scrub             -- «Requalificação de matagais estremes de baixo valor de conservação»
  | relicStands       -- «Manutenção de maciços, bosquetes ou núcleos ... reliquiais ou notáveis»
  | riparian          -- «Manutenção de galerias ripícolas»
  | corridors         -- «Conservação da rede de corredores ecológicos»
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 31 n.º 1, 2, 3 (vigor 2010-12-11). Brackets: al. b) (relic stands) stops at 50 ha, al. a) (the other five) has a final 10 €/ha bracket. -/
def tiers31 : ForestAid → List Tier
  | .relicStands => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | _ => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

/-- Source: Portaria 232-A/2008 [anexo] art. 34 n.º 1, 2, 3 (vigor 2010-12-11). Brackets of the supports for baldios (same text as the individual-owner subsection). -/
def tiers34 : ForestAid → List Tier
  | .relicStands => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000)]
  | _ => [(some 500, 20000), (some 2500, 10000), (some 5000, 5000), (none, 1000)]

theorem tiers34_eq_tiers31 : ∀ a, tiers34 a = tiers31 a := by intro a; cases a <;> rfl

/-- A relic-stand area above 50 ha earns nothing for the excess: the total is 4 250 € (42 500 000 units). -/
theorem relic_stands_capped (a : Nat) (h : 5000 ≤ a) : tierTotal (tiers31 .relicStands) a = 42500000 := by
  simp [tierTotal, tierGo, tiers31, topOf, nextPrev]
  omega

/-- By contrast the other five supports keep paying 10 €/ha above 50 ha. -/
theorem riparian_not_capped : tierTotal (tiers31 .riparian) 6000 > tierTotal (tiers31 .relicStands) 6000 := by decide

/-! ## Arts. 26 and 36: eligibility of the agricultural supports -/

/-- A parcel for the location and declaration rules. -/
structure GeoParcel where
  area : Nat
  inside : Bool                 -- wholly inside the geographic area of application (art. 25)
  crosses : Bool                -- SIP parcel intercepted by the boundary of that area
  declared : Bool               -- declared in the application
  candidated : Bool             -- applied for
  titledForCommitment : Bool    -- the applicant secures title for the commitment period

/-- An agricultural or agro-forestry parcel. -/
structure AgriParcel extends GeoParcel where
  forageUnwoodedOnly : Bool     -- exclusively non-wooded agro-forestry space with forage use

/-- A rotation parcel (rain-fed rotation including a cereal). -/
structure RotationPlot where
  includesCereal : Bool
  iqfp : Nat
  treesPerHa : Nat
  candidated : Bool

/-- An area of permanent pasture; `highNaturalValue` is the judgment "alto valor natural". -/
structure PastureArea where
  area : Nat
  highNaturalValue : Bool
  candidated : Bool

/-- A chestnut stand. -/
structure ChestnutStand where
  nTrees : Nat                  -- Castanea sativa trees
  area : Nat
  orchard : Bool
  treesPerHa : Nat
  youngestAge : Nat             -- years
  candidated : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 6 (vigor 2010-12-11). A parcel is in the area if inside it, or crossing its boundary with at most 3 ha (300 centiha). -/
def art26n6 (p : GeoParcel) : Bool := p.inside || (p.crosses && p.area ≤ 300)

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 5 (vigor 2010-12-11). Same boundary rule for the second subsection. -/
def art36n5 (p : GeoParcel) : Bool := p.inside || (p.crosses && p.area ≤ 300)

/-- Qualifying rotation parcel (al. c): includes cereal, IQFP ≤ 3, at most 60 trees per ha. -/
def RotationPlot.qualifies (r : RotationPlot) : Bool := r.includesCereal && r.iqfp ≤ 3 && r.treesPerHa ≤ 60

/-- Qualifying pasture (al. d): high natural value, at least 0,10 ha. -/
def PastureArea.qualifies (p : PastureArea) : Bool := p.highNaturalValue && 10 ≤ p.area

/-- Qualifying chestnut stand (al. e): at least 60 years old, and five trees or 0,50 ha of orchard with 25 trees/ha. -/
def ChestnutStand.qualifies (s : ChestnutStand) : Bool :=
  60 ≤ s.youngestAge && (5 ≤ s.nTrees || (s.orchard && 50 ≤ s.area && 25 ≤ s.treesPerHa))

/-- "Candidatem, caso exista": if some qualifying area exists, one is applied for. -/
def appliesIfExists {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  !(xs.any qual) || xs.any (fun x => qual x && cand x)

/-- "Candidate todas as áreas elegíveis": every qualifying area is applied for. -/
def appliesToAll {α : Type} (qual cand : α → Bool) (xs : List α) : Bool :=
  xs.all (fun x => !qual x || cand x)

/-- An applicant's data for arts. 26 and 36. `stockingMilliCN` is CN per ha of forage surface times 1000. -/
structure Applicant26 where
  parcels : List AgriParcel
  stockingMilliCN : Nat
  rotation : List RotationPlot
  pastures : List PastureArea
  chestnuts : List ChestnutStand

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 1 a) (vigor 2010-12-11). Farms a surface in the area that is not exclusively non-wooded forage agro-forestry space. -/
def cond26a (ap : Applicant26) : Bool := ap.parcels.any fun p => art26n6 p.toGeoParcel && !p.forageUnwoodedOnly

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 1 b) (vigor 2010-12-11). Stocking at most 2,000 CN/ha of forage surface. -/
def cond26b (ap : Applicant26) : Bool := ap.stockingMilliCN ≤ 2000

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 1 c) (vigor 2010-12-11). Applies for the qualifying rotation area, if it exists. -/
def cond26c (ap : Applicant26) : Bool := appliesIfExists RotationPlot.qualifies (·.candidated) ap.rotation

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 1 d) (vigor 2010-12-11). Applies for the high-value permanent pasture of at least 0,10 ha, if it exists. -/
def cond26d (ap : Applicant26) : Bool := appliesIfExists PastureArea.qualifies (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 1 e) (vigor 2010-12-11). Applies for the qualifying chestnut stands (5 trees or 0,50 ha orchard with 25/ha, 60 years), if they exist. -/
def cond26e (ap : Applicant26) : Bool := appliesIfExists ChestnutStand.qualifies (·.candidated) ap.chestnuts

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 2 (vigor 2010-12-11). Access to the ecological-structure support: all of n.º 1 a)-e), and all eligible areas of c), d), e) applied for. -/
def art26n2 (ap : Applicant26) : Bool :=
  cond26a ap && cond26b ap && cond26c ap && cond26d ap && cond26e ap &&
  appliesToAll RotationPlot.qualifies (·.candidated) ap.rotation &&
  appliesToAll PastureArea.qualifies (·.candidated) ap.pastures &&
  appliesToAll ChestnutStand.qualifies (·.candidated) ap.chestnuts

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 3 (vigor 2010-12-11). Access to the rotation support: conditions a) and c). -/
def art26n3 (ap : Applicant26) : Bool := cond26a ap && cond26c ap

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 4 (vigor 2010-12-11). Access to the pasture support: conditions a) and d). -/
def art26n4 (ap : Applicant26) : Bool := cond26a ap && cond26d ap

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 5 (vigor 2010-12-11). Access to the soutos support: conditions a) and e). -/
def art26n5 (ap : Applicant26) : Bool := cond26a ap && cond26e ap

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 7 (vigor 2010-12-11). Declares the whole agricultural and agro-forestry surface and applies for all eligible area whose title is secured. -/
def art26n7 (ps : List AgriParcel) : Bool :=
  ps.all (·.declared) && ps.all (fun p => !(p.titledForCommitment && !p.forageUnwoodedOnly) || p.candidated)

/-- Source: Portaria 232-A/2008 [anexo] art. 26 n.º 8 (vigor 2010-12-11). Eligible area of the ecological-structure support: all agricultural and agro-forestry surface except non-wooded forage space. -/
def art26n8 (ps : List AgriParcel) : Nat :=
  ((ps.filter fun p => !p.forageUnwoodedOnly).map fun p => p.area).sum

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 1 (vigor 2010-12-11). Conditions a)-d) (same as article 26, no chestnut condition) of the second subsection. -/
def art36n1 (ap : Applicant26) : Bool :=
  (ap.parcels.any fun p => art36n5 p.toGeoParcel && !p.forageUnwoodedOnly) && ap.stockingMilliCN ≤ 2000 &&
  appliesIfExists RotationPlot.qualifies (·.candidated) ap.rotation &&
  appliesIfExists PastureArea.qualifies (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 2 (vigor 2010-12-11). Access to the ecological-structure support: all of n.º 1 and all eligible areas of c) and d) applied for. -/
def art36n2 (ap : Applicant26) : Bool :=
  art36n1 ap &&
  appliesToAll RotationPlot.qualifies (·.candidated) ap.rotation &&
  appliesToAll PastureArea.qualifies (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 3 (vigor 2010-12-11). Access to the rotation support: conditions a) and c). -/
def art36n3 (ap : Applicant26) : Bool :=
  (ap.parcels.any fun p => art36n5 p.toGeoParcel && !p.forageUnwoodedOnly) &&
  appliesIfExists RotationPlot.qualifies (·.candidated) ap.rotation

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 4 (vigor 2010-12-11). Access to the pasture support: conditions a) and d). -/
def art36n4 (ap : Applicant26) : Bool :=
  (ap.parcels.any fun p => art36n5 p.toGeoParcel && !p.forageUnwoodedOnly) &&
  appliesIfExists PastureArea.qualifies (·.candidated) ap.pastures

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 6 (vigor 2010-12-11). Same declaration and application duty as article 26 n.º 7. -/
def art36n6 (ps : List AgriParcel) : Bool := art26n7 ps

/-- Source: Portaria 232-A/2008 [anexo] art. 36 n.º 7 (vigor 2010-12-11). Eligible area of the ecological-structure support, as in article 26 n.º 8. -/
def art36n7 (ps : List AgriParcel) : Nat := art26n8 ps

/-- Without chestnut stands the two articles give the same access to the ecological-structure support. -/
theorem art26n2_eq_art36n2_without_chestnuts (ap : Applicant26) (h : ap.chestnuts = []) :
    art26n2 ap = art36n2 ap := by
  simp [art26n2, art36n2, art36n1, cond26a, cond26b, cond26c, cond26d, cond26e, art26n6, art36n5, appliesIfExists,
    appliesToAll, h, Bool.and_assoc]

/-- Not a finding: a holding with no rotation, pasture or chestnut area reaches the
ecological-structure support on a) and b) alone, because c) to e) apply only «caso exista» the
area. -/
theorem ecoAccess_without_special_areas (ap : Applicant26)
    (h1 : ap.rotation = []) (h2 : ap.pastures = []) (h3 : ap.chestnuts = []) :
    art26n2 ap = (cond26a ap && cond26b ap) := by
  simp [art26n2, cond26c, cond26d, cond26e, appliesIfExists, appliesToAll, h1, h2, h3]

/-- Finding that depends on the reading: access to the rotation support (n.º 3) does not look at the
stocking limit of n.º 1 b), which n.º 1, read alone, requires for every support. No defect if n.º 3
is the special rule. -/
theorem rotation_access_ignores_stocking :
    ∃ ap : Applicant26, art26n3 ap = true ∧ cond26b ap = false ∧ art26n2 ap = false :=
  ⟨⟨[⟨⟨100, true, false, true, true, true⟩, false⟩], 5000, [], [], []⟩, by decide⟩

/-- A condition read as "if it exists" is weaker than the "all areas" of n.º 2: one qualifying parcel applied for
and another not satisfies c) but fails n.º 2. -/
theorem all_stronger_than_exists :
    ∃ ap : Applicant26, cond26c ap = true ∧ art26n2 ap = false :=
  ⟨⟨[⟨⟨100, true, false, true, true, true⟩, false⟩], 1000,
    [⟨true, 2, 10, true⟩, ⟨true, 2, 10, false⟩], [], []⟩, by decide⟩

/-! ## Arts. 29 and 32: eligibility of the forest supports -/

/-- What the surface must be, per support (art. 29 n.º 2 and art. 32 n.º 2). -/
structure Surface where
  area : Nat
  matchesDescription : Bool     -- the occupation described for that support
  confirmedByELA : Bool
  widthM : Nat
  lengthM : Nat
  enclosingForestArea : Nat -- forest area in which a gallery is inserted
  inCorridorNetwork : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 29 n.º 2 (vigor 2010-12-11). Required occupation and minimum dimension per support (0,50 ha; galleries 5 m wide, 100 m long inside 0,50 ha of forest; corridors inside the network). -/
def occupation29 (aid : ForestAid) (s : Surface) : Bool :=
  s.matchesDescription &&
  match aid with
  | .renaturalization => s.confirmedByELA && 50 ≤ s.area
  | .diversity => s.confirmedByELA && 50 ≤ s.area
  | .scrub => 50 ≤ s.area
  | .relicStands => 50 ≤ s.area
  | .riparian => 5 ≤ s.widthM && 100 ≤ s.lengthM && 50 ≤ s.enclosingForestArea
  | .corridors => s.inCorridorNetwork && s.confirmedByELA && 50 ≤ s.area

/-- Source: Portaria 232-A/2008 [anexo] art. 32 n.º 2 (vigor 2010-12-11). Same occupations and dimensions as article 29 n.º 2 (text compared word for word), for baldios. -/
def occupation32 (aid : ForestAid) (s : Surface) : Bool := occupation29 aid s

/-- The forest intervention plan (PIP) of art. 29. -/
structure PipFacts where
  approvedByELA : Bool
  onProderModel : Bool
  pgfApplies : Bool
  respectsPgf : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 29 n.º 3 (vigor 2010-12-11). Boundary-crossing SIP parcels are wholly eligible up to 3 ha. -/
def art29n3 (p : GeoParcel) : Bool := p.inside || (p.crosses && p.area ≤ 300)

/-- Source: Portaria 232-A/2008 [anexo] art. 29 n.º 1 (vigor 2010-12-11). Cumulative: forest surface in the area, in a zone delimited by the ELA for the support, and an approved PIP on the model respecting the applicable PGF. -/
def art29n1 (ps : List GeoParcel) (inELAZone : Bool) (pip : PipFacts) : Bool :=
  ps.any art29n3 && inELAZone && pip.approvedByELA && pip.onProderModel && (!pip.pgfApplies || pip.respectsPgf)

/-- Source: Portaria 232-A/2008 [anexo] art. 29 n.º 4 (vigor 2010-12-11). Declares all agricultural, agro-forestry and forest surface and applies for all eligible area whose title is secured. -/
def art29n4 (ps : List GeoParcel) : Bool :=
  ps.all (·.declared) && ps.all (fun p => !p.titledForCommitment || p.candidated)

/-- A change to a management plan. -/
structure PlanChange where
  approvedByELA : Bool
  presentedWithNextPaymentRequest : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 29 n.º 5 (vigor 2010-12-11). Every change to the PIP is approved by the ELA and presented with the next payment request. -/
def art29n5 (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-- The baldio management plan (PGP). -/
structure PgpFacts where
  approvedByAssembly : Bool
  approvedByELA : Bool
  onProderModel : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 32 n.º 1 (vigor 2010-12-11). Cumulative: forest surface in the area in a zone delimited by the ELA, the whole forest surface of the baldio declared, and a PGP on the model approved by the assembly of comproprietors and the ELA. -/
def art32n1 (ps : List GeoParcel) (inELAZone : Bool) (baldioFullyDeclared : Bool) (pgp : PgpFacts) : Bool :=
  ps.any art29n3 && inELAZone && baldioFullyDeclared && pgp.approvedByAssembly && pgp.approvedByELA && pgp.onProderModel

/-- Source: Portaria 232-A/2008 [anexo] art. 32 n.º 3 (vigor 2010-12-11). Every change to the PGP is approved by the ELA and presented with the next payment request. -/
def art32n3 (cs : List PlanChange) : Bool := cs.all fun c => c.approvedByELA && c.presentedWithNextPaymentRequest

/-! ## Commitments (arts. 27, 30, 33, 37) -/

/-- First day on which commitments bind: 1 October of the year of the application. -/
def commitmentStart (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 10 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art27n10 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 30 n.º 9 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art30n9 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 33 n.º 5 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art33n5 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 8 (vigor 2010-12-11). The commitments bind from 1 October of the application year. -/
def art37n8 (applicationYear : Nat) (d : Date) : Bool := commitmentStart applicationYear ≤ d

/-- The common duties a)-g) of art. 27 n.º 1, art. 30 n.º 1 and art. 37 n.º 1 (h and i are revoked). -/
structure CommonDuties where
  keepsEligibility : Bool
  keepsLandFreeOfShrubsAndGoodPractice : Bool
  keepsLandscapeElementsWithoutHerbicide : Bool
  keepsWaterPointsAccessible : Bool
  keepsRiparianVegetation : Bool
  usesOnlyAdvisedProducts : Bool
  listedPestOutbreak : Bool
  otherProductsPerOfficialInstructions : Bool
  noBurning : Bool

/-- Duties a)-g); f) allows other products only if a listed pest outbreak occurs and official instructions are followed. -/
def CommonDuties.compliant (c : CommonDuties) : Bool :=
  c.keepsEligibility && c.keepsLandFreeOfShrubsAndGoodPractice && c.keepsLandscapeElementsWithoutHerbicide &&
  c.keepsWaterPointsAccessible && c.keepsRiparianVegetation &&
  (c.usesOnlyAdvisedProducts || (c.listedPestOutbreak && c.otherProductsPerOfficialInstructions)) && c.noBurning

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 1 (vigor 2010-12-11). Common duties of the agricultural supports, for the whole agricultural and agro-forestry surface of the holding. -/
def art27n1 (c : CommonDuties) : Bool := c.compliant

/-- Source: Portaria 232-A/2008 [anexo] art. 30 n.º 1 (vigor 2010-12-11). Common duties of the forest supports, for the whole agricultural, agro-forestry and forest surface. -/
def art30n1 (c : CommonDuties) : Bool := c.compliant

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 1 (vigor 2010-12-11). Common duties of the second subsection's supports. -/
def art37n1 (c : CommonDuties) : Bool := c.compliant

/-- Largest spacing (m) allowed between non-tilled strips (IQFP 2: parcels over 2 ha, 25 m; IQFP 3: over 1,50 ha, 20 m). -/
def stripSpacingLimit (iqfp : Nat) (parcelArea : Nat) : Option Nat :=
  if iqfp = 2 ∧ 200 < parcelArea then some 25
  else if iqfp = 3 ∧ 150 < parcelArea then some 20
  else none

/-- Strips of untilled soil at least 5 m wide, at most the limit apart, in annual crops. -/
def stripsOk (annualCrop : Bool) (iqfp : Nat) (parcelArea : Nat) (widthM spacingM : Nat) : Bool :=
  !annualCrop ||
  match stripSpacingLimit iqfp parcelArea with
  | none => true
  | some l => 5 ≤ widthM && spacingM ≤ l

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 2 (vigor 2010-12-11). Extra duty on the ecological-structure support area: contour strips of untilled soil in annual crops, by IQFP and parcel size. -/
def art27n2 (annualCrop : Bool) (iqfp : Nat) (parcelArea : Nat) (widthM spacingM : Nat) : Bool :=
  stripsOk annualCrop iqfp parcelArea widthM spacingM

/-- A parcel of exactly 2 ha with IQFP 2 needs no strips, one of 2,01 ha does: a cliff in the obligation. -/
theorem strips_cliff_iqfp2 :
    stripsOk true 2 200 0 100 = true ∧ stripsOk true 2 201 0 100 = false := by decide

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 2 (vigor 2010-12-11). Strip duty as in article 27 n.º 2, plus no sod-inverting tillage in installed permanent crops on IQFP > 2 parcels unless terraced or in a valley floor. -/
def art37n2 (annualCrop : Bool) (iqfp : Nat) (parcelArea : Nat) (widthM spacingM : Nat)
    (permanentCrop invertedSod terracedOrValley : Bool) : Bool :=
  stripsOk annualCrop iqfp parcelArea widthM spacingM &&
  !(permanentCrop && 2 < iqfp && invertedSod && !terracedOrValley)

/-- Tillage rule of the rotation support: contour lines on IQFP 2-3, strips (IQFP 3), at most one ploughing on IQFP > 1. -/
structure RotationPlotYear where
  iqfp : Nat
  area : Nat
  contourTillage : Bool
  ploughings : Nat
  stripWidthM : Nat
  stripSpacingM : Nat

/-- Per-parcel duties d), e), h) of the rotation support. -/
def RotationPlotYear.ok (p : RotationPlotYear) : Bool :=
  (!(p.iqfp = 2 || p.iqfp = 3) || p.contourTillage) && (p.iqfp ≤ 1 || p.ploughings ≤ 1) &&
  (!(p.iqfp = 3 && 150 < p.area) || (5 ≤ p.stripWidthM && p.stripSpacingM ≤ 20))

/-- A year of the rotation support. -/
structure RotationYear where
  plots : List RotationPlotYear
  cerealSown : Nat
  fallow : Nat
  stubbleAtLeast15cm : Nat     -- area mown leaving stubble of at least 15 cm
  traditionalRotationApproved : Bool
  followsELADatesAndTechniques : Bool
  grainReachesMaturity : Bool

/-- Total rotation area of the year. -/
def RotationYear.area (y : RotationYear) : Nat := (y.plots.map (·.area)).sum

/-- Cereal sown 25 %-60 % of the rotation area and fallow at least 40 %. -/
def RotationYear.shareOk (y : RotationYear) : Bool :=
  25 * y.area ≤ 100 * y.cerealSown && 100 * y.cerealSown ≤ 60 * y.area && 40 * y.area ≤ 100 * y.fallow

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 3 (vigor 2010-12-11). Duties of the rotation support: approved traditional rotations, area shares, dates, contour tillage, one ploughing, grain maturity, stubble over most of the area, strips. -/
def art27n3 (y : RotationYear) : Bool :=
  y.traditionalRotationApproved && y.shareOk && y.followsELADatesAndTechniques && y.plots.all (·.ok) &&
  y.grainReachesMaturity && y.area < 2 * y.stubbleAtLeast15cm

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 3 (vigor 2010-12-11). Same duties of the rotation support as article 27 n.º 3. -/
def art37n3 (y : RotationYear) : Bool := art27n3 y

/-- When the rotation area is all cereal or fallow, the 60 % ceiling on cereal and the 40 % floor on fallow
say the same thing: the ceiling adds nothing. -/
theorem fallow_floor_implies_cereal_ceiling (y : RotationYear) (h : y.cerealSown + y.fallow = y.area) :
    (40 * y.area ≤ 100 * y.fallow) ↔ (100 * y.cerealSown ≤ 60 * y.area) := by
  constructor <;> intro _ <;> omega

/-- A year of the pasture support. -/
structure PastureYear where
  goodProductionConditions : Bool
  cleaningPerELANorm : Bool
  tilledArea : Nat
  parcelArea : Nat
  tillageAuthorised : Bool
  grazed : Bool
  mownAndCollectedPerELANorm : Bool
  usedPlantProtection : Bool
  plantProtectionAuthorised : Bool
  keepsNativeTrees : Bool
  respectsGrazingSeasons : Bool
  irrigated : Bool
  irrigationAndDrainageWork : Bool

/-- No tillage unless ELA-authorised and on less than 10 % of the parcel (reading of n.º 4 d)). -/
def PastureYear.soilTillageOk (y : PastureYear) : Bool :=
  y.tilledArea == 0 || (y.tillageAuthorised && 10 * y.tilledArea < y.parcelArea)

/-- Weaker reading: authorisation alone lifts the prohibition. -/
def PastureYear.soilTillageOkWeak (y : PastureYear) : Bool := y.tilledArea == 0 || y.tillageAuthorised

/-- The two readings of the tillage rule differ exactly when tillage is authorised on 10 % or more of the parcel. -/
theorem tillage_readings_differ :
    ∃ y : PastureYear, y.soilTillageOkWeak = true ∧ y.soilTillageOk = false :=
  ⟨⟨true, true, 50, 100, true, true, true, false, false, true, true, false, false⟩, by decide⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 4 (vigor 2010-12-11). Duties of the high-natural-value pasture support: conditions, cleaning, tillage, grass cut and collected if not grazed, plant protection only if authorised, native trees, seasons, irrigation. -/
def art27n4 (y : PastureYear) : Bool :=
  y.goodProductionConditions && y.cleaningPerELANorm && y.soilTillageOk &&
  (y.grazed || y.mownAndCollectedPerELANorm) && (!y.usedPlantProtection || y.plantProtectionAuthorised) &&
  y.keepsNativeTrees && y.respectsGrazingSeasons && (!y.irrigated || y.irrigationAndDrainageWork)

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 4 (vigor 2010-12-11). Same duties of the pasture support as article 27 n.º 4. -/
def art37n4 (y : PastureYear) : Bool := art27n4 y

/-- A year of the soutos support. -/
structure SoutoYear where
  hasCanker : Bool
  reportedToELA : Bool
  sanitaryPruningPerELA : Bool
  hasInkDisease : Bool
  cutRootsRemovedBurntOnSite : Bool
  soilTreatmentPerManual : Bool
  cropsUnderCanopy : Bool
  tillageOtherThanScarifier : Bool
  scarifierUsed : Bool
  scarifierExceptionalPerELARules : Bool
  pruningPerManual : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 5 (vigor 2010-12-11). Duties of the soutos support: report and prune cankered trees, remove ink-diseased trees, soil care, no crops under the canopy, no tillage except an exceptional scarifier, pruning. -/
def art27n5 (y : SoutoYear) : Bool :=
  (!y.hasCanker || (y.reportedToELA && y.sanitaryPruningPerELA)) &&
  (!y.hasInkDisease || y.cutRootsRemovedBurntOnSite) && y.soilTreatmentPerManual && !y.cropsUnderCanopy &&
  !y.tillageOtherThanScarifier && (!y.scarifierUsed || y.scarifierExceptionalPerELARules) && y.pruningPerManual

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 9 (vigor 2010-12-11). The soutos duties extend to all trees if notable trees are in a stand not qualifying under the chestnut eligibility condition. -/
def art27n9 (notableTreesInStand standQualifies : Bool) : Bool := notableTreesInStand && !standQualifies

/-- An exception technique used on an area (n.º 7). -/
inductive ExceptionKind where
  | compaction     -- al. a): subsoiler, chisel or scarifier in the first sowing year, in case of compaction
  | noAlternative  -- al. b): other technique, no viable alternative, ELA favourable opinion
  deriving DecidableEq, Repr

structure TillageException where
  kind : ExceptionKind
  area : Nat
  communicatedBeforeToIFAP : Bool
  firstSowingYearAfterStart : Bool
  soilCompacted : Bool
  noViableAlternative : Bool
  elaFavourable : Bool

/-- Is the exception permitted? -/
def TillageException.permitted (e : TillageException) : Bool :=
  e.communicatedBeforeToIFAP &&
  match e.kind with
  | .compaction => e.firstSowingYearAfterStart && e.soilCompacted
  | .noAlternative => e.noViableAlternative && e.elaFavourable

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 7 (vigor 2010-12-11). Exceptions to direct sowing / in-line tillage allowed only if communicated beforehand to IFAP, with the stated conditions. -/
def art27n7 (es : List TillageException) : Bool := es.all (·.permitted)

/-- Source: Portaria 232-A/2008 [anexo] art. 27 n.º 8 (vigor 2010-12-11). Area still entitled to the additional direct-sowing support in the year: the committed area minus the areas where an exception technique was used. -/
def art27n8 (committedArea : Nat) (es : List TillageException) : Nat := committedArea - (es.map (·.area)).sum

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 6 (vigor 2010-12-11). Exceptions as in article 27 n.º 7. -/
def art37n6 (es : List TillageException) : Bool := es.all (·.permitted)

/-- Source: Portaria 232-A/2008 [anexo] art. 37 n.º 7 (vigor 2010-12-11). Area entitled to the additional support, as in article 27 n.º 8. -/
def art37n7 (committedArea : Nat) (es : List TillageException) : Nat := committedArea - (es.map (·.area)).sum

/-- Using an exception technique (even a permitted one) never increases the rotation support. -/
theorem exception_never_increases_support (area committed : Nat) (es : List TillageException) :
    support28 .rotation area (art27n8 committed es) ≤ support28 .rotation area committed := by
  unfold support28 art27n8
  have h : min (committed - (es.map (·.area)).sum) area ≤ min committed area := by omega
  simp only [if_true]
  exact Nat.add_le_add_left (tierTotal_mono _ h) _

/-! ## Forest commitments (arts. 30 and 33) -/

/-- A year of a forest support. `otherDutiesMet` stands for the judgment- or ELA-directed duties listed for that
support (protect regeneration, adensamento, no cuts of target species, invasive control, ...). -/
structure ForestYear where
  otherDutiesMet : Bool
  candidateArea : Nat
  clearedArea : Nat
  sownArea : Nat
  clearingLimitByELA : Option Nat
  iqfp : Nat
  firstGrazing : Option Date
  nearestCropOrHerbicideM : Option Nat   -- distance from the water line of the nearest crop or herbicide use

/-- Clearing of at least 20 % of the candidate area (or the ELA limit) and, if IQFP ≤ 2, sowing a quarter of it. -/
def ForestYear.clearingOk (y : ForestYear) : Bool :=
  (y.candidateArea ≤ 5 * y.clearedArea || (match y.clearingLimitByELA with | some l => l ≤ y.clearedArea | none => false)) &&
  (2 < y.iqfp || y.clearedArea ≤ 4 * y.sownArea)

/-- Grazing only from 15 July of each year. -/
def ForestYear.grazingOk (y : ForestYear) : Bool :=
  match y.firstGrazing with
  | none => true
  | some d => (⟨d.y, 7, 15⟩ : Date) ≤ d

/-- No crops or herbicides within 10 m of the water line. -/
def ForestYear.bufferOk (y : ForestYear) : Bool :=
  match y.nearestCropOrHerbicideM with
  | none => true
  | some m => 10 ≤ m

/-- Support-specific duties (shared by art. 30 and art. 33): scrub requalification adds clearing and the 15 July grazing rule; riparian galleries add the 10 m buffer. -/
def forestDuties (aid : ForestAid) (y : ForestYear) : Bool :=
  y.otherDutiesMet &&
  match aid with
  | .scrub => y.clearingOk && y.grazingOk
  | .riparian => y.bufferOk
  | _ => true

/-- Source: Portaria 232-A/2008 [anexo] art. 30 n.º 3, 4, 5, 6, 7, 8 (vigor 2010-12-11). Additional duties of each forest support (individual owners). -/
def art30Aid (aid : ForestAid) (y : ForestYear) : Bool := forestDuties aid y

/-- Source: Portaria 232-A/2008 [anexo] art. 30 n.º 2 (vigor 2010-12-11). Follow the PIP and record operations; comply with the forest fire-protection duties of DL 124/2006. -/
def art30n2 (followsPip recordsOperations meetsFireDuties : Bool) : Bool := followsPip && recordsOperations && meetsFireDuties

/-- Duties of art. 33 n.º 1 for a baldio in a given year. -/
structure BaldioYear where
  keepsEligibility : Bool
  followsPlan : Bool
  recordsOperations : Bool
  listsUpdatedOn : Option Date
  annualReportDone : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 33 n.º 1 (vigor 2010-12-11). Keep eligibility, follow the plan, record operations, update the lists of comproprietors within the year (by 31 December), annual activity report. -/
def art33n1 (year : Nat) (y : BaldioYear) : Bool :=
  y.keepsEligibility && y.followsPlan && y.recordsOperations && y.annualReportDone &&
  match y.listsUpdatedOn with
  | none => false
  | some d => (⟨year, 1, 1⟩ : Date) ≤ d && d ≤ ⟨year, 12, 31⟩

/-- Source: Portaria 232-A/2008 [anexo] art. 33 n.º 2 (vigor 2010-12-11). Comply with the forest fire-protection duties of DL 124/2006. -/
def art33n2 (meetsFireDuties : Bool) : Bool := meetsFireDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 33 n.º 3 (vigor 2010-12-11). Additional duties of each forest support for baldios; same decidable rules as for individual owners. -/
def art33Aid (aid : ForestAid) (y : ForestYear) : Bool := forestDuties aid y

/-- A scrub-requalification area may be grazed on 15 July but not on 14 July. -/
theorem grazing_cliff :
    ({ otherDutiesMet := true, candidateArea := 0, clearedArea := 0, sownArea := 0, clearingLimitByELA := none,
       iqfp := 3, firstGrazing := some ⟨2026, 7, 15⟩, nearestCropOrHerbicideM := none } : ForestYear).grazingOk = true ∧
    ({ otherDutiesMet := true, candidateArea := 0, clearedArea := 0, sownArea := 0, clearingLimitByELA := none,
       iqfp := 3, firstGrazing := some ⟨2026, 7, 14⟩, nearestCropOrHerbicideM := none } : ForestYear).grazingOk = false := by
  decide

end Law.Acts.Portaria_232_A_2008.P002
