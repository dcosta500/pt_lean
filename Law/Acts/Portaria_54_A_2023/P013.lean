import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-A/2023 (PEPAC agro-environmental "zonal" support) — batch 013

## Articles formalized
art. 3 (definitions with a decidable content: retention period, castanheiro notável, socalco,
pastagem temporária natural, prados prática local), 6 (commitment duration and dates), 13–14
(baldio grazing / socalcos), 15–16 (soutos notáveis / cereal-fallow rotation), 18, 20, 22 (steppe
rotations), 25 (montado), 30–32 (Barroso), 35–37 (livestock guard dogs), 41 (wetland support
tiers + bonus), 44–45 (Montagu's harrier), 48 (lynx habitat), 52 and 54 (raptor nests), 59
(extinction of commitments without repayment).

## Units and modelling choices
* Areas are `Nat` square metres (1 ha = 10 000 m²); livestock is `Nat` hundredths of a CN; a
  stocking density test "x CN/ha" with `d` hundredths CN/ha is `cn * 10000 ≤ d * area`.
* Percent shares are integer cross-multiplications (`p * total ≤ 100 * part`).
* Money per hectare: `rate (cents/ha) * area (m²)` is kept exact in units of 10⁻⁴ cent; a bonus
  in milli-percent multiplies that by `100000 + bonus` (units of 10⁻⁹ cent). The portaria never
  says how to round.
* Facts left to the administration or to judgment (plan approved, ELA authorisation, "bom estado",
  drought recognised by the authorities, Annex amounts) are `Bool` inputs or parameters.
* Annex amounts (anexo VIII, X, XII) are not in the article text: they are parameters (`tiers`,
  `annexX`) and only the operative rules around them (successive tiers, bonus, minimum stocking)
  are encoded.
* Date windows use `month * 100 + day`; "período compreendido entre A e B" is read inclusive.
* art. 36 f) "30 dias úteis": the portaria gives no counting rule; we count business days after the
  replacement with `Law.Prazos.addC`, start day excluded, for any holiday calendar.

## Readings / notes (no findings)
* art. 3 h) defines «castanheiros notáveis» as older *than* 60 years ("superior a 60 anos") while
  art. 15 n.º 1 a) requires castanheiros "com pelo menos 60 anos": a tree of exactly 60 years
  qualifies under art. 15 but is not "notável" (`exactly_60_eligible_not_notable`). Art. 15 does
  not use the defined term, so its own threshold governs; a drafting mismatch, not a finding.
* art. 13 n.º 2 (and art. 30 n.º 2): with ≥ 80 % of the baldio inside the area, the *whole* baldio
  pasture counts, so the 5 ha minimum can be met with < 5 ha inside the area
  (`baldio_80_lets_min_be_met_outside`). This is the purpose of n.º 2. Art. 30 n.º 2 is attached
  to al. b) (prados "prática local") but speaks of "prados e pastagens permanentes"; and al. a) i)
  of art. 30 has no 80 % rule. Both encoded literally.
* arts. 16 n.º 3 a), 18 n.º 1 e): the 60 % cereal ceiling is implied by the 40 % fallow floor
  (`cereal_ceiling_redundant16`); the drought derogation only lifts the 25 % cereal floor.
* art. 16 n.º 1 c) / 18 n.º 1 c): three cases, exhaustive, with a cliff at 2 ha
  (`stocking_cliff_2ha`: 6 CN allowed on 2 ha, not on 2,0001 ha). Case iii) is measured on forage
  area, so a > 2 ha farm outside mountain zones with no forage surface may graze no animal at all
  (`no_forage_no_grazing`).
* arts. 20/22 n.º 1 e): "≤ 0,60 CN por ha de superfície forrageira e 10 % da superfície de cereal
  praganoso para grão" is read as a denominator of forage area plus 10 % of grain-cereal area.
* art. 20 n.º 1 p): "um ponto por cada 100 hectares" read as ⌊area / 100 ha⌋ points minimum.
* art. 32 n.º 3 counts only the beneficiary's *own* animals (min 0,20 CN/ha), while art. 31 n.º 3 d)
  caps own *and* others' animals (compartes) at 0,60 CN/ha: a baldio is paid and compliant only if
  others' animals stay ≤ 0,40 CN/ha (`barroso_baldio_others_bound`). Not claimed as a finding: who
  "o próprio" is for a baldio (the managing entity or its compartes) is outside the text.
* Unlike the single bonus of art. 37 n.º 2, art. 45 n.ºs 2 and 3 give two bonuses (10 %, 40 %) "do montante total"
  without saying whether they add (+50 %) or compound (+54 %); `bonus45_readings` gives the gap
  (exactly 4 % of the base). Recorded as a reading, not a finding.
* art. 35 a) "3,00 CN de ovinos ou caprinos" read as ovine + caprine together.
* art. 59 n.º 2 is non-exhaustive ("designadamente"): an `other` case is an accepted-by-IFAP input.
  Incapacity counts only if strictly longer than three months (`incapacity_3_months_cliff`).

## Left out
Pure qualitative definitions in art. 3 (abutre, Rede Natura, etc.); reporting formats (n.º 4 of
art. 14, art. 16 n.º 4, ...); the content of art. 7 (data sharing) and art. 58 n.º 6 (referenced
only as `Bool` inputs); annex amounts.
-/

namespace Law.Acts.Portaria_54_A_2023.P013
open Law

/-- One hectare in square metres. -/
def ha : Nat := 10000

/-- Stocking density `cn` (hundredths of CN) over `area` (m²) is at most `d` hundredths CN/ha. -/
def densLe (cn area d : Nat) : Bool := decide (cn * 10000 ≤ d * area)
/-- Stocking density `cn` over `area` is at least `d` hundredths CN/ha. -/
def densGe (cn area d : Nat) : Bool := decide (d * area ≤ cn * 10000)
/-- `part` is at least `p` % of `total`. -/
def shareGe (part total p : Nat) : Bool := decide (p * total ≤ 100 * part)
/-- `part` is at most `p` % of `total`. -/
def shareLe (part total p : Nat) : Bool := decide (100 * part ≤ p * total)

/-! ## art. 3 — definitions -/

inductive Species | bovino | ovino | caprino | suino | equideo
  deriving DecidableEq, Repr

/-- Source: Portaria 54-A/2023 [decreto] art. 3 p) (vigor 1900-01-01). Retention period: 1 Jan–30 Apr
for bovines, ovines, caprines; 1 Jan–31 Dec for pigs and equines (`month*100+day`, inclusive). -/
def inRetention : Species → Nat → Nat → Bool
  | .bovino, m, d | .ovino, m, d | .caprino, m, d => decide (101 ≤ m * 100 + d ∧ m * 100 + d ≤ 430)
  | .suino, m, d | .equideo, m, d => decide (101 ≤ m * 100 + d ∧ m * 100 + d ≤ 1231)

/-- Source: Portaria 54-A/2023 [decreto] art. 3 h) (vigor 1900-01-01). Castanheiro notável: older than
60 years and standing out from the surrounding cover by crown size (judgment input). -/
def castanheiroNotavel (ageYears : Nat) (standsOut : Bool) : Bool := decide (60 < ageYears) && standsOut

/-- Source: Portaria 54-A/2023 [decreto] art. 3 v) (vigor 1900-01-01). Socalco: platform up to 40 m deep,
at least 1 m drop between platforms, supported by a dry-stone wall or a talude (lengths in cm). -/
def isSocalco (depthCm dropCm : Nat) (wallOrTalude : Bool) : Bool :=
  decide (depthCm ≤ 4000) && decide (100 ≤ dropCm) && wallOrTalude

/-- Source: Portaria 54-A/2023 [decreto] art. 3 o) (vigor 1900-01-01). Pastagem temporária natural:
spontaneous temporary meadow, for cutting and/or grazing, for less than five years. -/
def pastagemTemporariaNatural (spontaneous : Bool) (years : Nat) : Bool := spontaneous && decide (years < 5)

/-- Source: Portaria 54-A/2023 [decreto] art. 3 s) (vigor 1900-01-01). Prados e pastagens permanentes
prática local: in a baldio, shrub vegetation predominantly taller than 50 cm, traditional grazing. -/
def pradosPraticaLocal (inBaldio shrubPredominant : Bool) (shrubHeightCm : Nat) (traditionalGrazing : Bool) : Bool :=
  inBaldio && shrubPredominant && decide (50 < shrubHeightCm) && traditionalGrazing

theorem retention_ruminants_within_pigs (m d : Nat) (h : inRetention .bovino m d = true) :
    inRetention .suino m d = true := by
  simp [inRetention] at *; omega

/-! ## art. 6 — duration -/

/-- Source: Portaria 54-A/2023 [decreto] art. 6 n.º 1 e n.º 2 e n.º 3 (vigor 1900-01-01). Commitment
length: 5 consecutive years, 1 year for «Proteção da Águia-Caçadeira», plus any extension granted
by the PEPAContinente managing authority. -/
def commitmentYears (aguiaCacadeira : Bool) (extensionGranted : Nat) : Nat :=
  (if aguiaCacadeira then 1 else 5) + extensionGranted

/-- Source: Portaria 54-A/2023 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Effects from 1 January of the
application year; each year runs to 31 December. -/
def commitmentStart (applicationYear : Nat) : Date := ⟨applicationYear, 1, 1⟩
def commitmentEnd (applicationYear years : Nat) : Date := ⟨applicationYear + years - 1, 12, 31⟩

theorem aguia_same_calendar_year (y : Nat) :
    (commitmentEnd y (commitmentYears true 0)).y = (commitmentStart y).y := by
  simp [commitmentEnd, commitmentYears, commitmentStart]

/-! ## art. 13 and 14 — baldio grazing and socalcos -/

/-- Source: Portaria 54-A/2023 [decreto] art. 13 n.º 2 (vigor 2024-10-29). Counted surface: the whole
baldio pasture if ≥ 80 % of the baldio lies inside the support area; otherwise (reading) only the
part inside the area. -/
def baldioCountedArea (pastureInside pastureTotal baldioInside baldioTotal : Nat) : Nat :=
  if shareGe baldioInside baldioTotal 80 then pastureTotal else pastureInside

/-- Source: Portaria 54-A/2023 [decreto] art. 13 n.º 1 a) (vigor 2024-10-29). Baldio grazing component:
≥ 5 ha of permanent pasture in baldio and an ICNF-approved management plan with a grazing part. -/
def eligibleBaldio13 (pastureInside pastureTotal baldioInside baldioTotal : Nat) (planApproved : Bool) : Bool :=
  decide (5 * ha ≤ baldioCountedArea pastureInside pastureTotal baldioInside baldioTotal) && planApproved

/-- Source: Portaria 54-A/2023 [decreto] art. 13 n.º 1 b) (vigor 2024-10-29). Socalcos component: apply
with the whole socalco area of the holding, which must total ≥ 0,2 ha. -/
def eligibleSocalcos13 (socalcoTotal applied : Nat) : Bool :=
  decide (applied = socalcoTotal) && decide (2000 ≤ socalcoTotal)

theorem baldio_80_lets_min_be_met_outside :
    eligibleBaldio13 41000 50000 82 100 true = true ∧ 41000 < 5 * ha := by decide

/-- Source: Portaria 54-A/2023 [decreto] art. 14 n.º 2 d) e e) (vigor 2025-10-25). Baldio stocking
during the retention period (own or others' animals, compartes included): 0,2–0,6 CN/ha forage;
in a recognised epizootic or severe drought the floor is 0,10 CN/ha, ceiling unchanged. -/
def baldioStocking14 (crisis : Bool) (cn forage : Nat) : Bool :=
  densGe cn forage (if crisis then 10 else 20) && densLe cn forage 60

/-- Source: Portaria 54-A/2023 [decreto] art. 14 n.º 1 e n.º 2 e n.º 3 (vigor 2025-10-25). Compliance
for the year: keep eligibility and areas; soil/fertiliser records except for the baldio component;
baldio: plan, lists of compartes, annual report, stocking; socalcos: walls, traditional irrigation
(if any), data sharing under art. 7. -/
def compliant14 (baldio : Bool) (keepsEligibility records plan lists report : Bool)
    (crisis : Bool) (cn forage : Nat) (walls irrigationOk dataShared : Bool) : Bool :=
  keepsEligibility &&
  (if baldio then plan && lists && report && baldioStocking14 crisis cn forage
   else records && walls && irrigationOk && dataShared)

/-! ## art. 15 and 16 — soutos notáveis and cereal-fallow rotation -/

/-- Source: Portaria 54-A/2023 [decreto] art. 15 n.º 1 a) e n.º 2 (vigor 2026-06-02). Soutos notáveis:
≥ 5 castanheiros of ≥ 60 years (400 m² supported per tree) or ≥ 0,5 ha of chestnut orchard of
≥ 60 years with ≥ 25 trees/ha in the subparcel; elements georeferenced. Returns the supported area
(m²) if eligible. -/
def soutoSupportedArea (oldTrees : Nat) (orchardArea orchardTrees : Nat) (orchardOld georef : Bool) : Option Nat :=
  if !georef then none
  else if 5 ≤ oldTrees then some (400 * oldTrees)
  else if orchardOld && 5000 ≤ orchardArea && 25 * orchardArea ≤ orchardTrees * 10000 then some orchardArea
  else none

theorem exactly_60_eligible_not_notable :
    castanheiroNotavel 60 true = false ∧ (soutoSupportedArea 5 0 0 false true).isSome = true := by decide

/-- Source: Portaria 54-A/2023 [decreto] art. 15 n.º 1 b) e n.º 3 (vigor 2026-06-02). Cereal-fallow
rotation: ≥ 1 ha of dryland straw cereals and fallow, counted only in subparcels with IQFP ≤ 3
(subparcels as `(area, IQFP)`). Under a recognised drought the temporary crops may be declared as
fallow (that does not change the counted surface). -/
def eligibleRotation15 (subparcels : List (Nat × Nat)) : Bool :=
  decide (ha ≤ ((subparcels.filter (fun p => p.2 ≤ 3)).map Prod.fst).foldl (· + ·) 0)

/-- Source: Portaria 54-A/2023 [decreto] art. 16 n.º 1 c) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 18 n.º 1 c) (vigor 2026-06-02).
Stocking ceiling in the retention period: ≤ 3,00 CN/ha agricultural area if the holding has ≤ 2 ha;
≤ 2,00 CN/ha agricultural area in mountain zones above 2 ha; otherwise ≤ 2,00 CN/ha forage area. -/
def stockingOk16 (agri forage : Nat) (mountain : Bool) (cn : Nat) : Bool :=
  if agri ≤ 2 * ha then densLe cn agri 300
  else if mountain then densLe cn agri 200
  else densLe cn forage 200

theorem stocking_cliff_2ha (m : Bool) :
    stockingOk16 20000 20000 m 600 = true ∧ stockingOk16 20001 20001 m 600 = false := by
  cases m <;> decide

theorem no_forage_no_grazing (agri cn : Nat) (h : 2 * ha < agri) (hc : 0 < cn) :
    stockingOk16 agri 0 false cn = false := by
  have h2 : ¬ agri ≤ 2 * ha := by omega
  unfold stockingOk16 densLe; rw [if_neg h2]; simp; omega

/-- Source: Portaria 54-A/2023 [decreto] art. 16 n.º 3 a) e n.º 5 (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 18 n.º 1 e) e n.º 3 (vigor 2026-06-02).
Rotation: only dryland temporary crops; straw cereal 25–60 % and fallow ≥ 40 % of the rotation
area; under recognised drought the 25 % cereal floor is lifted (ELA approval as input). -/
def rotationOk16 (cereal fallow total : Nat) (onlyDryTemp elaApproved drought : Bool) : Bool :=
  onlyDryTemp && elaApproved && (drought || shareGe cereal total 25) && shareLe cereal total 60 &&
  shareGe fallow total 40

theorem cereal_ceiling_redundant16 (cereal fallow total : Nat) (hs : cereal + fallow ≤ total)
    (hf : shareGe fallow total 40 = true) : shareLe cereal total 60 = true := by
  simp [shareGe, shareLe] at *; omega

/-- Source: Portaria 54-A/2023 [decreto] art. 16 n.º 3 c) e d) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 18 n.º 1 g) e h) (vigor 2026-06-02).
Soil work along contour lines when IQFP > 1; in annual crops with IQFP = 3 and subparcel > 1 ha,
at least 2 untilled strips per ha, each ≥ 5 m wide (`minStripWidthCm`). -/
def soilOk16 (iqfp area : Nat) (annual contour : Bool) (strips minStripWidthCm : Nat) : Bool :=
  (decide (iqfp ≤ 1) || contour) &&
  (!(annual && iqfp == 3 && decide (ha < area)) || (decide (2 * area ≤ strips * 10000) && decide (500 ≤ minStripWidthCm)))

/-- Source: Portaria 54-A/2023 [decreto] art. 16 n.º 1 a) b) e n.º 2 e n.º 3 b) e) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 18 n.º 1 a) b) d) f) (vigor 2026-06-02).
Remaining yearly obligations (eligibility, records, souto care, cut dates, data sharing). -/
def otherObligations16 (keepsEligibility records soutoCare cutDates dataShared : Bool) : Bool :=
  keepsEligibility && records && soutoCare && cutDates && dataShared

/-! ## art. 20 and 22 — steppe-bird rotations -/

/-- Source: Portaria 54-A/2023 [decreto] art. 20 n.º 1 e) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 22 n.º 1 e) (vigor 2026-06-02).
Stocking of bovines, ovines, caprines ≤ 0,60 CN/ha of forage area plus 10 % of grain straw-cereal
area (reading of "e 10 %"). -/
def steppeStocking (cn forage cerealGrain : Nat) : Bool :=
  decide (cn * 100000 ≤ 60 * (10 * forage + cerealGrain))

/-- Source: Portaria 54-A/2023 [decreto] art. 20 n.º 1 d) f) e n.º 3 (vigor 2026-06-02). Rotation:
straw cereal 20–50 %, fallow or natural temporary pasture ≥ 40 %, hay ≤ 20 % of sown area; drought
lifts the cereal floor. -/
def rotationOk20 (cereal fallowPasture total hay sown : Nat) (onlyDryTemp elaApproved drought : Bool) : Bool :=
  onlyDryTemp && elaApproved && (drought || shareGe cereal total 20) && shareLe cereal total 50 &&
  shareGe fallowPasture total 40 && shareLe hay sown 20

/-- Source: Portaria 54-A/2023 [decreto] art. 22 n.º 1 d) f) e n.º 3 (vigor 2026-06-02). Rotation:
straw cereal 20–50 % and fallow 10–30 % of the rotation area; drought lifts the cereal floor. -/
def rotationOk22 (cereal fallow total : Nat) (onlyDryTemp elaApproved drought : Bool) : Bool :=
  onlyDryTemp && elaApproved && (drought || shareGe cereal total 20) && shareLe cereal total 50 &&
  shareGe fallow total 10 && shareLe fallow total 30

theorem rotation22_leaves_other_crops (cereal fallow total : Nat)
    (h : rotationOk22 cereal fallow total true true false = true) : 20 * total ≤ 100 * (total - cereal - fallow) := by
  simp [rotationOk22, shareGe, shareLe] at h; omega

/-- Source: Portaria 54-A/2023 [decreto] art. 20 n.º 1 h) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 22 n.º 1 g) (vigor 2026-06-02).
No cuts between 15 March and 15 June (inclusive); in exceptional years set by the ELA an early
harvest is allowed, but never before 15 May. -/
def cutAllowed (exceptionalYear : Bool) (m d : Nat) : Bool :=
  let k := m * 100 + d
  decide (k < 315 ∨ 615 < k) || (exceptionalYear && decide (515 ≤ k))

theorem cut_never_before_15_may (exc : Bool) (d : Nat) (h1 : 1 ≤ d) (h : d < 15) :
    cutAllowed exc 5 d = false := by
  cases exc <;> simp [cutAllowed] <;> omega

theorem cut_15_may_exceptional : cutAllowed true 5 15 = true ∧ cutAllowed false 5 15 = false := by decide

/-- Source: Portaria 54-A/2023 [decreto] art. 20 n.º 1 g) (vigor 2026-06-02).
Source: Portaria 54-A/2023 [decreto] art. 22 n.º 1 h) (vigor 2026-06-02).
On 1 March–30 June no grazing nor soil work on the protected 20 % of natural temporary pasture,
unless authorised by the ELA. -/
def grazingBanDay (m d : Nat) : Bool := decide (301 ≤ m * 100 + d ∧ m * 100 + d ≤ 630)
def protectedPastureOk (prot pasture : Nat) : Bool := shareGe prot pasture 20

/-- Source: Portaria 54-A/2023 [decreto] art. 20 n.º 1 i) j) l) m) p) (vigor 2026-06-02).
Contour tillage if IQFP > 1; annual crops with IQFP = 3 and > 1 ha: ≥ 1 untilled strip per ha wider
than 10 m; ≥ 5 % unweeded strips under chemical weeding; above 50 ha, sow ≥ 2 % with legumes (or
less per ELA), grazing on them from 1 August; ≥ ⌊area / 100 ha⌋ water points (or per ELA). -/
def fieldOk20 (iqfp area : Nat) (annual contour : Bool) (strips minStripWidthCm : Nat)
    (chemWeeding : Bool) (unweeded commitArea legumes : Nat) (elaLower : Bool) (waterPoints : Nat) (elaWater : Bool) : Bool :=
  (decide (iqfp ≤ 1) || contour) &&
  (!(annual && iqfp == 3 && decide (ha < area)) || (decide (area ≤ strips * 10000) && decide (1000 < minStripWidthCm))) &&
  (!chemWeeding || shareGe unweeded area 5) &&
  (decide (commitArea ≤ 50 * ha) || elaLower || shareGe legumes commitArea 2) &&
  (elaWater || decide (commitArea / (100 * ha) ≤ waterPoints))

/-- Legume plots of art. 20 n.º 1 m) may be grazed from 1 August. -/
def legumeGrazingAllowed (m d : Nat) : Bool := decide (801 ≤ m * 100 + d)

/-- Source: Portaria 54-A/2023 [decreto] art. 22 n.º 1 i) k) l) (vigor 2026-06-02). Contour tillage if
IQFP > 1; ≥ 5 % unweeded strips under chemical weeding; above 50 ha sow ≥ 2 % legumes (or less per ELA). -/
def fieldOk22 (iqfp : Nat) (contour chemWeeding : Bool) (unweeded subparcel commitArea legumes : Nat) (elaLower : Bool) : Bool :=
  (decide (iqfp ≤ 1) || contour) && (!chemWeeding || shareGe unweeded subparcel 5) &&
  (decide (commitArea ≤ 50 * ha) || elaLower || shareGe legumes commitArea 2)

/-! ## art. 25 — montado -/

/-- Source: Portaria 54-A/2023 [decreto] art. 25 n.º 1 e n.º 2 (vigor 1900-01-01). ≥ 10 ha of permanent
pasture under cork/holm/Pyrenean oak with ≥ 40 trees/ha or ≥ 10 % crown cover (trees georeferenced
for the cover test), plus a GLA technical support contract. -/
def eligibleMontado25 (area trees crownCover : Nat) (georef glaContract : Bool) : Bool :=
  decide (10 * ha ≤ area) && glaContract &&
  (decide (40 * area ≤ trees * 10000) || (georef && shareGe crownCover area 10))

/-! ## art. 30–32 — Barroso -/

/-- Source: Portaria 54-A/2023 [decreto] art. 30 n.º 1 a) (vigor 2024-10-29). Mosaico do Barroso: ≥ 5 ha
of permanent pasture in baldio in the area; all socalco area applied, total ≥ 0,2 ha; GLA contract. -/
def eligibleMosaico30 (pastureInArea socalcoTotal socalcoApplied : Nat) (gla : Bool) : Bool :=
  decide (5 * ha ≤ pastureInArea) && eligibleSocalcos13 socalcoTotal socalcoApplied && gla

/-- Source: Portaria 54-A/2023 [decreto] art. 30 n.º 1 b) e n.º 2 (vigor 2024-10-29). Baldio grazing in
Barroso: ≥ 5 ha of prados prática local in baldio (whole baldio counted when ≥ 80 % inside the area),
ICNF-approved plan, GLA contract. -/
def eligibleBaldioBarroso30 (inside total baldioInside baldioTotal : Nat) (plan gla : Bool) : Bool :=
  decide (5 * ha ≤ baldioCountedArea inside total baldioInside baldioTotal) && plan && gla

/-- Source: Portaria 54-A/2023 [decreto] art. 31 n.º 2 c) (vigor 2024-12-31). Mosaico: ≤ 2,00 CN/ha of
agricultural area in the retention period. -/
def mosaicoStocking31 (cn agri : Nat) : Bool := densLe cn agri 200

/-- Source: Portaria 54-A/2023 [decreto] art. 31 n.º 2 d) e) g) (vigor 2024-12-31). Before 1 July clean a
strip ≥ 3 m along the boundary of temporary-crop subparcels with > 1 ha fallow; lameiros: no tillage
except infestation approved by the GLA, contour if IQFP > 2; permanent crops: spontaneous shrubs
> 50 cm on ≤ 10 % of the subparcel, contour if IQFP > 2. -/
def stripCleanedInTime (fallowArea : Nat) (cleanedMonth cleanedDay stripWidthCm : Nat) (cleaned : Bool) : Bool :=
  decide (fallowArea ≤ ha) || (cleaned && decide (cleanedMonth * 100 + cleanedDay < 701) && decide (300 ≤ stripWidthCm))
def lameiroTillageOk (tilled infestation glaApproves contour : Bool) (iqfp : Nat) : Bool :=
  !tilled || (infestation && glaApproves && (decide (iqfp ≤ 2) || contour))
def permanentCropOk (shrubArea subparcel iqfp : Nat) (contour : Bool) : Bool :=
  shareLe shrubArea subparcel 10 && (decide (iqfp ≤ 2) || contour)

/-- Source: Portaria 54-A/2023 [decreto] art. 31 n.º 1 e n.º 3 d) (vigor 2024-12-31). Barroso baldio:
own and others' (compartes') grazing animals ≤ 0,60 CN/ha forage in the retention period. -/
def barrosoBaldioStocking31 (ownCn othersCn forage : Nat) : Bool := densLe (ownCn + othersCn) forage 60

/-- Source: Portaria 54-A/2023 [decreto] art. 32 n.º 3 e n.º 4 (vigor 2025-10-25). Forage or baldio
surface is paid only if the beneficiary's own grazing animals reach 0,20 CN/ha forage (0,10 in a
recognised epizootic or severe drought). -/
def foragePayable32 (crisis : Bool) (ownCn forage : Nat) : Bool := densGe ownCn forage (if crisis then 10 else 20)

theorem barroso_baldio_others_bound (own others forage : Nat)
    (hc : barrosoBaldioStocking31 own others forage = true) (hp : foragePayable32 false own forage = true) :
    others * 10000 ≤ 40 * forage := by
  simp [barrosoBaldioStocking31, foragePayable32, densLe, densGe] at *; omega

/-- Successive area tiers: each `(width m², rate cents/ha)` is applied to the next slice of area;
result in units of 10⁻⁴ cent. Area beyond the last tier is not paid. -/
def tiered : List (Nat × Nat) → Nat → Nat
  | [], _ => 0
  | (w, r) :: ts, a => r * min a w + tiered ts (a - w)

/-- Source: Portaria 54-A/2023 [decreto] art. 32 n.º 1 e n.º 2 (vigor 2025-10-25). Barroso payment per
ha of eligible area by successive area tiers of anexo VIII (parameter); forage/baldio area paid only
under the minimum-stocking rule of n.ºs 3–4. -/
def payBarroso32 (tiersVIII : List (Nat × Nat)) (otherArea forageArea : Nat) (crisis : Bool) (ownCn : Nat) : Nat :=
  tiered tiersVIII (otherArea + (if foragePayable32 crisis ownCn forageArea then forageArea else 0))

/-! ## art. 35–37 — livestock guard dogs -/

/-- Source: Portaria 54-A/2023 [decreto] art. 35 (vigor 1900-01-01). ≥ 3,00 CN of own ovines/caprines
or ≥ 10,00 CN of own bovines, with exploitation marks in the area, and a guard dog attested by
ICNF declaration plus DIAC. -/
def eligibleDog35 (ovCapCn bovCn : Nat) (marksInArea dogDeclared diac : Bool) : Bool :=
  (decide (300 ≤ ovCapCn) || decide (1000 ≤ bovCn)) && marksInArea && dogDeclared && diac

/-- Source: Portaria 54-A/2023 [decreto] art. 36 f) (vigor 1900-01-01). Replacement of the guard dog must
be communicated to IFAP within 30 business days (day numbers, start day excluded, calendar `C`). -/
def dogReplacementDeadline (C : Law.Prazos.Cal) (replacementDay : Nat) : Nat :=
  Law.Prazos.addC C.biz replacementDay 30

/-- Source: Portaria 54-A/2023 [decreto] art. 36 a) b) c) d) e) (vigor 1900-01-01). Yearly compliance:
eligibility, CN under commitment kept in the retention period, dog kept with valid declaration and
sanitary/registration duties, replacement communicated on time. -/
def compliantDog36 (C : Law.Prazos.Cal) (eligible : Bool) (cnKept cnCommitted : Nat) (dogKept declValid sanitary : Bool)
    (replacement : Option (Nat × Nat)) : Bool :=
  eligible && decide (cnCommitted ≤ cnKept) && dogKept && declValid && sanitary &&
  (match replacement with
   | none => true
   | some (day, communicated) => decide (communicated ≤ dogReplacementDeadline C day))

theorem dog_deadline_at_least_40_days (C : Law.Prazos.Cal) (s : Nat) : s + 40 ≤ dogReplacementDeadline C s := by
  have h1 := (Law.Prazos.bizW_bounds s 30 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) s 30
  unfold dogReplacementDeadline; omega

/-- Source: Portaria 54-A/2023 [decreto] art. 37 n.º 1 e n.º 2 (vigor 1900-01-01). Amount per beneficiary
from anexo X by number of guard dogs (parameter), +15 % if trained with an authorised entity
(result in 10⁻⁵ cent). -/
def payDog37 (annexX : Nat → Cents) (dogs : Nat) (trained : Bool) : Int :=
  scaled (annexX dogs) (100000 + if trained then 15000 else 0)

/-! ## art. 41 — wetlands -/

/-- Source: Portaria 54-A/2023 [decreto] art. 41 (vigor 1900-01-01). Annual amount from the anexo XII
area tiers applied successively (parameter), +5 % with a wetland-bird ONGA (units 10⁻⁹ cent). -/
def payWetland41 (tiersXII : List (Nat × Nat)) (area : Nat) (onga : Bool) : Nat :=
  tiered tiersXII area * (100000 + if onga then 5000 else 0)

/-! ## art. 44–45 — Montagu's harrier -/

/-- Source: Portaria 54-A/2023 [decreto] art. 44 n.º 1 b) e n.º 3 (vigor 1900-01-01). Protected area:
1 ha around each validated nest (early-harvest grain cereal or forage cereal), the whole applied
area when it is below 1 ha. -/
def protectedArea44 (applied nests : Nat) : Nat :=
  if applied < ha then applied else min applied (nests * ha)

/-- Source: Portaria 54-A/2023 [decreto] art. 44 n.º 2 (vigor 1900-01-01). No agricultural activity,
grazing included, on the protected area until the end of 30 July. -/
def harrierActivityAllowed (m d : Nat) : Bool := decide (730 < m * 100 + d)

theorem protected_le_applied (a n : Nat) : protectedArea44 a n ≤ a := by
  unfold protectedArea44; split <;> omega

/-- Source: Portaria 54-A/2023 [decreto] art. 45 n.º 1 (vigor 2024-12-31). 250 €/ha of cereal (grain or
forage consociation) area not harvested, cut green or grazed until 30 July (units 10⁻⁴ cent). -/
def baseHarrier45 (unharvestedArea : Nat) : Nat := 25000 * unharvestedArea

/-- Source: Portaria 54-A/2023 [decreto] art. 45 n.º 2 e n.º 3 (vigor 2024-12-31). Bonus of 10 % (ICNF or
ONGA support) and 40 % (grazing-exclusion fences around the art. 44 area); additive reading
(`payHarrier45`) and compounding reading (`payHarrier45Comp`), units 10⁻⁹ cent and 10⁻¹⁴ cent. -/
def payHarrier45 (area : Nat) (support fence : Bool) : Nat :=
  baseHarrier45 area * (100000 + (if support then 10000 else 0) + (if fence then 40000 else 0))
def payHarrier45Comp (area : Nat) (support fence : Bool) : Nat :=
  baseHarrier45 area * (100000 + if support then 10000 else 0) * (100000 + if fence then 40000 else 0)

theorem bonus45_readings (a : Nat) :
    payHarrier45Comp a true true - payHarrier45 a true true * 100000 = baseHarrier45 a * 400000000 := by
  simp [payHarrier45Comp, payHarrier45]; rw [Nat.mul_assoc]; omega

/-! ## art. 48, 52, 54 — lynx and raptors -/

inductive Approver | ela | icnf deriving DecidableEq, Repr

/-- Source: Portaria 54-A/2023 [decreto] art. 48 (vigor 2026-01-01). ≥ 0,5 ha of forest surface (incl.
pasture under oaks / stone pine) with shrubs on > 50 %, and a lynx habitat plan in the first year,
approved by the ELA (or equivalent) or, if none exists, by ICNF. -/
def planApprover48 (elaOrEquivalentExists : Bool) : Approver := if elaOrEquivalentExists then .ela else .icnf
def eligibleLynx48 (area shrubArea : Nat) (planApprovedByRightBody : Bool) : Bool :=
  decide (5000 ≤ area) && decide (100 * area < 2 * 50 * shrubArea) && planApprovedByRightBody

/-- Source: Portaria 54-A/2023 [decreto] art. 52 (vigor 1900-01-01). ≥ 0,5 ha of forest surface with
shrubs on > 50 %, around a signalled raptor or vulture nest; other beneficiaries may apply for the
same nest when their subparcel lies within the 250 m radius. -/
def eligibleNest52 (area shrubArea : Nat) (signalled isHolder : Bool) (distanceM : Nat) : Bool :=
  decide (5000 ≤ area) && decide (area < 2 * shrubArea) && signalled && (isHolder || decide (distanceM ≤ 250))

/-- Source: Portaria 54-A/2023 [decreto] art. 54 (vigor 2024-03-06). 200 €/ha around raptor/vulture
nests, +5 % with ICNF or ONGA support (units 10⁻⁹ cent). -/
def payNest54 (area : Nat) (support : Bool) : Nat := 20000 * area * (100000 + if support then 5000 else 0)

/-! ## art. 59 — extinction without repayment -/

inductive ExtCause
  | landConsolidation (amendmentPossible : Bool)
  | death
  | incapacity (months : Nat)
  | familyMember (died : Bool) (incapMonths : Nat) (cohabits significantWork familyFarm : Bool)
  | expropriation (significant unforeseeable : Bool)
  | catastrophe (significant : Bool)
  | phytosanitary
  | facilitiesDestroyed (notImputable : Bool)
  | epizootic (notNegligent : Bool)
  | herdLoss (dogCommitmentKept notImputable cannotKeepOrReplace : Bool)
  | otherForceMajeure (acceptedByIfap : Bool)

/-- Source: Portaria 54-A/2023 [decreto] art. 59 n.º 1 e n.º 2 (vigor 1900-01-01). Commitment ends
without repayment: land consolidation when the application cannot be amended; force majeure cases
(non-exhaustive list), with incapacities only above three months. -/
def extinguishesWithoutRepayment : ExtCause → Bool
  | .landConsolidation amend => !amend
  | .death => true
  | .incapacity m => decide (3 < m)
  | .familyMember died m coh sig fam => (died || decide (3 < m)) && coh && sig && fam
  | .expropriation s u => s && u
  | .catastrophe s => s
  | .phytosanitary => true
  | .facilitiesDestroyed n => n
  | .epizootic n => n
  | .herdLoss k n c => k && n && c
  | .otherForceMajeure a => a

/-- Source: Portaria 54-A/2023 [decreto] art. 59 n.º 4 e n.º 5 (vigor 1900-01-01). Full payment of the
year of the event if a payment request was filed; unilateral revocation without repayment of the
effective period after a change of mandatory rules (art. 70(7) Reg. 2021/2115, input). -/
def fullYearPayment (c : ExtCause) (paymentRequested : Bool) : Bool :=
  extinguishesWithoutRepayment c && paymentRequested
def mayRevokeUnilaterally (mandatoryRulesChanged : Bool) : Bool := mandatoryRulesChanged

theorem incapacity_3_months_cliff :
    extinguishesWithoutRepayment (.incapacity 3) = false ∧ extinguishesWithoutRepayment (.incapacity 4) = true := by
  decide

end Law.Acts.Portaria_54_A_2023.P013
