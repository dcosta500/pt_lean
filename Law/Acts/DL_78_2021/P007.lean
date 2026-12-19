import Law.Common

/-!
# DL 78/2021 (single-use plastics): reduction targets, recycled content, collection, awareness, reporting

## Articles formalized
DL 78/2021 [decreto] art. 5 (80 % / 90 % reduction targets vs. 2022, by mass; product scope; n.º 6 trigger for new
measures; n.º 7 evaluation deadline), 7 (R&D results due 2024-06-30), 8 (sectoral agreements: adhesion, deadline
2023-06-30, no public financial counterpart), 10 (recycled plastic in bottles: 25 % from 2025 for PET bottles, 30 % from
2030, per packer annual average, exclusions, metal caps with plastic seals), 12 (separate collection 77 % / 90 % by
weight, exclusions), 13 (awareness campaigns: product list, report by 15 April of the following year, first period 2022),
14 (SIRER declarations by 31 March of year n for n-1 and n; exempt producers; first reporting years 2022 / 2023),
19 (who instructs and decides the contraordenação processes).
DL 78/2021 [anexo2] art. 2 c), e), f) (definitions of plastic, single-use plastic containers, very light bags),
art. 9 (regulation within 90 days of entry into force), art. 10 (entry into force 120 days after publication).
Triaged: [anexo2] art. 7-A (reference-only).

## Modelling choices and readings
* Masses are natural numbers in grams; rates are `Rate` (milli-percent). Compliance compares exact products, no
  rounding (the statute does not round).
* Art. 5 n.º 1: "Até 31 de dezembro de 2026 / 2030" is read as checkpoints: consumption (n.º 4: plastic mass placed on
  the market) in the checkpoint year must be at most 20 % / 10 % of the 2022 mass. The text does not say whether the
  90 % level holds after 2030; we only encode the two checkpoints. Art. 5 n.º 6 is encoded as: missing a checkpoint
  obliges the Government to adopt new measures; the "redução ambiciosa e sustentada" limb is a `Bool` judgment input.
* Art. 10 n.º 1–2 "A partir de 1 de janeiro de 2025 / 2030": the yearly target applies to every year from that one on.
  Art. 12 n.º 1 "Até 31 de dezembro de 2025 / 2029 ... em cada ano" is read the same way (year ≥ 2025 → 77 %,
  year ≥ 2029 → 90 %).
* Art. 10 n.º 3: compliance is per packer per year on the average over the bottles it places on the market (the sum of
  recycled mass over the sum of plastic mass). N.º 5 is encoded by not counting a metal cap with a plastic seal in the
  plastic mass.
* Art. 19: an offence is either environmental (art. 18) or economic (art. 17), as art. 19 n.º 2 names them; the
  competence of the entity that recorded it is an input.
* Anexo II art. 9 / 10: day counts from the trigger; the publication date of the annexed law is a parameter (the DB does
  not give it here). "120 dias após a sua publicação" is publication + 120 days.

## Notes (not findings)
* Art. 10 n.º 1 limits the 25 % target to bottles whose main component is PET («garrafas de PET»); n.º 2 (30 % from
  2030) has no PET limitation, so non-PET single-use plastic bottles enter the scope only in 2030
  (`nonPet_enters_2030`). A scope difference stated by the text, not an inconsistency. N.º 2 also has a stray
  "tampas.," (drafting slip).
* Art. 5 n.º 2 (targeted products) is a subset of the art. 13 n.º 3 campaign list (`art5_scope_sub_art13`).
* Art. 13 n.º 7 (first report 15 April 2023 for 2022) agrees with the general rule of n.º 6 (`art13_first_report_consistent`).
* Art. 14 n.º 6 refers to "deveres previstos no número anterior" (n.º 5, which sets no duty); the intended reference is
  plainly to the duties of the article; this changes no rule.
* Art. 19 n.º 1 lists the AT among the instructing entities, but the fallback of n.º 2 never sends a case to the AT
  (`fallback_never_AT`).

## Findings
None.

## Left out
Art. 5 n.º 3, 5 (revision; EU methodology), art. 7 n.º 2, art. 8 n.º 3, 5, 6 (content of agreements, monitoring),
art. 10 n.º 6–7, art. 12 n.º 3–4, art. 13 n.º 2, 5, 8, 9 (content and channel of campaigns), art. 14 n.º 1 detail
(RGGR / portaria references), n.º 3 (list of APA data); anexo II art. 2 a), d) (definitions turning on other acts or on
judgment).
-/

namespace Law.Acts.DL_78_2021.P007

open Law

/-! ## Art. 5 — national reduction targets -/

/-- Source: DL 78/2021 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Checkpoint years and required reduction vs. 2022
(milli-percent): 2026 → 80 %, 2030 → 90 %. -/
def reductionTarget (y : Nat) : Option Rate :=
  if y = 2026 then some 80000 else if y = 2030 then some 90000 else none

/-- Source: DL 78/2021 [decreto] art. 5 n.º 1 e n.º 4 (vigor 1900-01-01). A reduction of `r` relative to 2022, measured
by plastic mass placed on the market (grams): `mass ≤ (100 % − r) · base2022`. -/
def reductionMet (base2022 mass : Nat) (r : Rate) : Prop :=
  (mass : Int) * 100000 ≤ (100000 - r) * base2022

instance (b m : Nat) (r : Rate) : Decidable (reductionMet b m r) := by
  unfold reductionMet; infer_instance

/-- Source: DL 78/2021 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The checkpoint of year `y` is met (true when `y` is
not a checkpoint year). -/
def checkpointMet (base2022 : Nat) (y mass : Nat) : Prop :=
  match reductionTarget y with
  | some r => reductionMet base2022 mass r
  | none => True

/-- Source: DL 78/2021 [decreto] art. 5 n.º 6 (vigor 1900-01-01). The Government must adopt new measures when the
reduction is not "ambiciosa e sustentada" (judgment input) or when a checkpoint of n.º 1 is missed. -/
def newMeasuresRequired (sustainedReduction : Bool) (base2022 : Nat) (mass2026 mass2030 : Nat) : Prop :=
  sustainedReduction = false ∨ ¬ checkpointMet base2022 2026 mass2026 ∨ ¬ checkpointMet base2022 2030 mass2030

/-- Source: DL 78/2021 [decreto] art. 5 n.º 7 (vigor 1900-01-01). APA and DGAE assess the need for new measures by
31 December 2025. -/
def evaluationDeadline : Date := ⟨2025, 12, 31⟩

/-- Single-use plastic product categories used by art. 5 n.º 2 and art. 13 n.º 3. -/
inductive Kind
  | cup | foodContainer | flexibleBagWrapper | beverageContainer | tobaccoFilter | wetWipe | balloon
  | lightBag | sanitary | plate | other
  deriving DecidableEq, Repr

/-- A single-use plastic item with the facts the scope rules turn on. -/
structure Item where
  kind : Kind
  /-- i) intended for immediate consumption, on site or take-away -/
  immediate : Bool
  /-- ii) typically consumed from the container -/
  fromContainer : Bool
  /-- iii) ready to eat without further preparation -/
  noPreparation : Bool
  /-- capacity in millilitres (beverage containers) -/
  capacityMl : Nat
  /-- glass or metal beverage container with plastic caps -/
  glassOrMetalWithPlasticCaps : Bool
  /-- balloon for industrial/professional use not distributed to consumers -/
  professionalBalloon : Bool

/-- Source: DL 78/2021 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Products subject to the reduction targets: cups
(with lids), and food containers meeting i), ii) and iii); beverage containers, plates and bags/wrappers are
excluded by being other kinds. -/
def art5Scope (p : Item) : Bool :=
  p.kind == .cup || (p.kind == .foodContainer && p.immediate && p.fromContainer && p.noPreparation)

/-- Source: DL 78/2021 [decreto] art. 13 n.º 3 e n.º 4 (vigor 1900-01-01). Products covered by the awareness campaigns
of n.º 1 (a)–i)); food containers under a) need i)–iii), flexible bags/wrappers under b) need immediate consumption
without preparation from the pack, beverage containers under c) are below 3 litres and not glass/metal with plastic
caps, balloons under g) exclude professional ones not supplied to consumers. -/
def art13Scope (p : Item) : Bool :=
  match p.kind with
  | .foodContainer => p.immediate && p.fromContainer && p.noPreparation
  | .flexibleBagWrapper => p.immediate && p.noPreparation
  | .beverageContainer => decide (p.capacityMl < 3000) && !p.glassOrMetalWithPlasticCaps
  | .cup | .tobaccoFilter | .wetWipe | .lightBag | .sanitary => true
  | .balloon => !p.professionalBalloon
  | .plate | .other => false

/-- Every product under the reduction targets of art. 5 is also under the campaign duty of art. 13. -/
theorem art5_scope_sub_art13 (p : Item) (h : art5Scope p = true) : art13Scope p = true := by
  cases p with
  | mk k i f n c g b =>
    cases k <;> simp_all [art5Scope, art13Scope]

/-- Meeting the 2030 level (90 %) implies meeting the 2026 level (80 %). -/
theorem target2030_implies_2026 (b m : Nat) (h : reductionMet b m 90000) : reductionMet b m 80000 := by
  unfold reductionMet at *; omega

/-- A stagnant consumption (2026 mass equal to the 2022 mass, base positive) misses the 2026 checkpoint and so
triggers n.º 6 whatever the judgment input. -/
theorem stagnation_triggers_measures (b m30 : Nat) (hb : 0 < b) (s : Bool) :
    newMeasuresRequired s b b m30 := by
  right; left
  simp only [checkpointMet, reductionTarget, if_pos, reductionMet]
  omega

/-! ## Art. 7 and 8 — R&D and sectoral agreements -/

/-- Source: DL 78/2021 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Producers of the art. 5 n.º 2 products present R&D
results to APA and DGAE by 30 June 2024. -/
def rdResultsDeadline : Date := ⟨2024, 6, 30⟩

/-- Source: DL 78/2021 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Whether a producer of `p` presenting on `d` is on
time (the duty only binds producers of art. 5 n.º 2 products). -/
def rdOnTime (p : Item) (d : Date) : Bool :=
  !art5Scope p || decide (d ≤ rdResultsDeadline)

/-- Sectors whose associations conclude the art. 8 agreements. -/
inductive Sector | industry | commerce | distribution | restaurants | other
  deriving DecidableEq, Repr

/-- Source: DL 78/2021 [decreto] art. 8 n.º 1 e n.º 2 (vigor 1900-01-01). An entity may adhere to an agreement when it
belongs to one of the four sectors (membership of the association is not required). -/
def mayAdhere (s : Sector) : Bool := s != .other

/-- Source: DL 78/2021 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Agreements concluded and published on the DGAE site
by 30 June 2023. -/
def agreementsDeadline : Date := ⟨2023, 6, 30⟩

/-- Source: DL 78/2021 [decreto] art. 8 n.º 7 (vigor 1900-01-01). An agreement is admissible only if it includes no
financial counterpart from DGAE or any public entity (in cents). -/
def agreementAdmissible (publicCounterpart : Cents) : Bool := publicCounterpart == 0

/-! ## Art. 10 — recycled plastic in beverage bottles -/

/-- A single-use beverage bottle as placed on the market by a packer. -/
structure Bottle where
  singleUsePlastic : Bool
  capacityMl : Nat
  /-- polyethylene terephthalate is the main component («garrafa de PET») -/
  petMain : Bool
  /-- n.º 4 a): glass or metal bottle with plastic caps -/
  glassOrMetalWithPlasticCaps : Bool
  /-- n.º 4 b): for food for special medical purposes, in liquid form -/
  medicalLiquidFood : Bool
  bodyPlasticG : Nat
  capPlasticG : Nat
  /-- n.º 5: the cap is metal with a plastic seal -/
  capMetalWithSeal : Bool
  recycledG : Nat

/-- Source: DL 78/2021 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Exclusions from n.º 1 and 2. -/
def art10Excluded (b : Bottle) : Bool := b.glassOrMetalWithPlasticCaps || b.medicalLiquidFood

/-- Source: DL 78/2021 [decreto] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Bottle in scope in year `y`: single-use plastic,
below 3 litres, not excluded; before 2030 it must also be a PET bottle (n.º 1), from 2030 any such bottle (n.º 2);
nothing before 2025. -/
def art10Scope (y : Nat) (b : Bottle) : Bool :=
  b.singleUsePlastic && decide (b.capacityMl < 3000) && !art10Excluded b &&
    (decide (2030 ≤ y) || (decide (2025 ≤ y) && b.petMain))

/-- Source: DL 78/2021 [decreto] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Minimum recycled content in year `y`:
25 % from 2025, 30 % from 2030 (milli-percent). -/
def recycledTarget (y : Nat) : Rate :=
  if 2030 ≤ y then 30000 else if 2025 ≤ y then 25000 else 0

/-- Source: DL 78/2021 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Plastic mass of a bottle: a metal cap with a plastic
seal is not plastic. -/
def plasticMass (b : Bottle) : Nat := b.bodyPlasticG + (if b.capMetalWithSeal then 0 else b.capPlasticG)

/-- Source: DL 78/2021 [decreto] art. 10 n.º 3 (vigor 1900-01-01). A packer complies in year `y` when, averaged over
the in-scope bottles it placed on the market, recycled mass ≥ target × plastic mass. -/
def packerComplies (y : Nat) (bs : List Bottle) : Prop :=
  let s := bs.filter (art10Scope y)
  recycledTarget y * ((s.map plasticMass).sum : Int) ≤ ((s.map Bottle.recycledG).sum : Int) * 100000

/-- The yearly target never decreases. -/
theorem recycledTarget_mono (y y' : Nat) (h : y ≤ y') : recycledTarget y ≤ recycledTarget y' := by
  unfold recycledTarget Rate
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- A non-PET single-use plastic bottle (not excluded, below 3 l) is outside the target in 2029 and inside in 2030. -/
theorem nonPet_enters_2030 (b : Bottle) (h1 : b.singleUsePlastic = true) (h2 : b.capacityMl < 3000)
    (h3 : art10Excluded b = false) (h4 : b.petMain = false) :
    art10Scope 2029 b = false ∧ art10Scope 2030 b = true := by
  simp [art10Scope, h1, h2, h3, h4]

/-! ## Art. 12 — separate collection of bottles -/

/-- Source: DL 78/2021 [decreto] art. 12 n.º 1 e n.º 2 (vigor 1900-01-01). Bottles in scope: single-use plastic, below
3 litres, not glass/metal with plastic caps nor liquid medical food. -/
def art12Scope (b : Bottle) : Bool :=
  b.singleUsePlastic && decide (b.capacityMl < 3000) && !b.glassOrMetalWithPlasticCaps && !b.medicalLiquidFood

/-- Source: DL 78/2021 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Required separate collection by weight in year `y`:
77 % from 2025, 90 % from 2029. -/
def collectionTarget (y : Nat) : Rate :=
  if 2029 ≤ y then 90000 else if 2025 ≤ y then 77000 else 0

/-- Source: DL 78/2021 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Collection met: collected mass ≥ target × mass placed
on the market that year (grams). -/
def collectionMet (y placedG collectedG : Nat) : Prop :=
  collectionTarget y * (placedG : Int) ≤ (collectedG : Int) * 100000

/-- Art. 12 n.º 2 and art. 10 n.º 4 list the same exclusions: in-scope bottles coincide apart from art. 10's PET and
year conditions. -/
theorem art12_eq_art10_2030 (b : Bottle) : art10Scope 2030 b = art12Scope b := by
  simp [art10Scope, art12Scope, art10Excluded, Bool.and_assoc]

/-! ## Art. 13 — awareness campaigns -/

/-- Source: DL 78/2021 [decreto] art. 13 n.º 6 (vigor 1900-01-01). The report on the campaigns of year `y` is due by
15 April of `y + 1`. -/
def campaignReportDeadline (y : Nat) : Date := ⟨y + 1, 4, 15⟩

/-- Source: DL 78/2021 [decreto] art. 13 n.º 7 (vigor 1900-01-01). First compliance period 2022, report by
15 April 2023. -/
def firstCampaignYear : Nat := 2022

/-- Source: DL 78/2021 [decreto] art. 13 n.º 7 (vigor 1900-01-01). Report deadline stated for the first period. -/
def firstCampaignReportDeadline : Date := ⟨2023, 4, 15⟩

/-- Source: DL 78/2021 [decreto] art. 13 n.º 1 e n.º 7 (vigor 1900-01-01). A yearly campaign is due for year `y` from
2022 on, for producers of the n.º 3 products and of fishing gear. -/
def campaignDue (p : Item) (fishingGear : Bool) (y : Nat) : Bool :=
  (art13Scope p || fishingGear) && decide (firstCampaignYear ≤ y)

theorem art13_first_report_consistent :
    campaignReportDeadline firstCampaignYear = firstCampaignReportDeadline := rfl

/-! ## Art. 14 — SIRER registration and reporting -/

/-- Source: DL 78/2021 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Producers obliged to register and submit data in
SIRER: all producers covered, except those of art. 4 and art. 11 n.º 1 a) (inputs). -/
def sirerObliged (covered underArt4 underArt11_1a : Bool) : Bool :=
  covered && !underArt4 && !underArt11_1a

/-- The two declarations due by 31 March of year n. -/
inductive Declaration | correction | estimate
  deriving DecidableEq, Repr

/-- Source: DL 78/2021 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The declaration filed by 31 March of year `n`
concerns year n-1 (correction, a)) or year n (estimate, b)). -/
def declarationYear (n : Nat) : Declaration → Nat
  | .correction => n - 1
  | .estimate => n

/-- Source: DL 78/2021 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Filing deadline in year `n`. -/
def declarationDeadline (n : Nat) : Date := ⟨n, 3, 31⟩

/-- Data categories of art. 14 n.º 3. -/
inductive DataCat | cupsContainers | bottlesCollected | fishingGear | recycledContent | tobaccoWaste
  deriving DecidableEq, Repr

/-- Source: DL 78/2021 [decreto] art. 14 n.º 4 e n.º 5 (vigor 1900-01-01). First reporting year: 2022 for a)–c),
2023 for d) and e). -/
def firstReportingYear : DataCat → Nat
  | .cupsContainers | .bottlesCollected | .fishingGear => 2022
  | .recycledContent | .tobaccoWaste => 2023

/-- The estimate filed in year n and the correction filed in year n+1 concern the same year. -/
theorem estimate_then_correction (n : Nat) :
    declarationYear (n + 1) .correction = declarationYear n .estimate := by
  simp [declarationYear]

/-! ## Art. 19 — instruction and decision -/

inductive Authority | IGAMAOT | ASAE | AT | other
  deriving DecidableEq, Repr

/-- Environmental contraordenação (art. 18) or economic contraordenação (art. 17), as named in art. 19 n.º 2. -/
inductive OffenceKind | environmental | economic
  deriving DecidableEq, Repr

/-- Source: DL 78/2021 [decreto] art. 19 n.º 1 e n.º 2 (vigor 1900-01-01). Who instructs and decides: the recording
entity if it is competent (IGAMAOT, ASAE or AT within their competences); otherwise IGAMAOT for environmental and
ASAE for economic offences. -/
def instructingAuthority (recorder : Authority) (recorderCompetent : Bool) (k : OffenceKind) : Authority :=
  if recorderCompetent && recorder != .other then recorder
  else match k with
    | .environmental => .IGAMAOT
    | .economic => .ASAE

theorem fallback_never_AT (r : Authority) (k : OffenceKind) :
    instructingAuthority r false k ≠ .AT := by
  cases k <;> simp [instructingAuthority]

/-! ## Anexo II — definitions, regulation, entry into force -/

/-- Source: DL 78/2021 [anexo2] art. 2 c) (vigor 1900-01-01). Plastic: a polymer material (REACH sense), excluding
natural polymers not chemically modified. -/
def isPlastic (polymer naturalPolymer chemicallyModified : Bool) : Bool :=
  polymer && !(naturalPolymer && !chemicallyModified)

/-- Source: DL 78/2021 [anexo2] art. 2 e) (vigor 1900-01-01). Single-use plastic container: for bakery products, fruit
or vegetables, made wholly or partly of plastic, not designed for multiple trips or reuse. -/
def isSingleUsePlasticContainer (forBakeryFruitVeg madeOfPlastic designedForReuse : Bool) : Bool :=
  forBakeryFruitVeg && madeOfPlastic && !designedForReuse

/-- Source: DL 78/2021 [anexo2] art. 2 f) (vigor 1900-01-01). Very light plastic bag: wall thickness below 15 micron
(thickness in nanometres) and needed for hygiene or supplied as primary packaging for loose bread, fruit or
vegetables. -/
def isVeryLightBag (thicknessNm : Nat) (forHygiene primaryForLooseBreadFruitVeg : Bool) : Bool :=
  decide (thicknessNm < 15000) && (forHygiene || primaryForLooseBreadFruitVeg)

/-- Source: DL 78/2021 [anexo2] art. 10 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 120

/-- Source: DL 78/2021 [anexo2] art. 9 (vigor 1900-01-01). The Government regulates the law within 90 days after its
entry into force. -/
def regulationDeadline (publication : Date) : Date := (entryIntoForce publication).addDays 90

/-- A bag exactly 15 micron thick is not "muito leve" (strict threshold). -/
theorem fifteen_micron_not_very_light (h p : Bool) : isVeryLightBag 15000 h p = false := by
  simp [isVeryLightBag]

end Law.Acts.DL_78_2021.P007
