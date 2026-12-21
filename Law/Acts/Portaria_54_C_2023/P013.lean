import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-C/2023 (PEPAC continente support interventions), part 13

## Articles formalized
[decreto] 3 (definitions with numeric content: amendoal / figueiral densities 45 / 60 trees per ha, age of linha-pura
females 12 / 6 months, montado > 75 % quercíneas, olival tradicional >= 80 % olives >= 30 years, pastagem arbustiva
> 50 % shrubs > 50 cm, prados >= 5 years with shrubs <= 50 %, pastagem biodiversa >= 6 species and >= 25 %
leguminosas, retention periods, socalco <= 40 m deep and >= 1 m drop),
6 (5-year commitment, 2 years for «Manutenção de raças autóctones», 1 Jan of the application year to 31 Dec),
12 (>= 3 ha arable; soil analysis not older than 3 years before 30 June), 13 (sow >= 25 % yearly; direct sowing and
its four exceptions; i), ii), iv) unpaid that year; 15 working-day communications), 14 (optional: cereals <= 50 %,
dicotyledons >= 25 %), 17 (>= 0,5 ha grassed permanent crops), 18 (contour lines when IQFP > 2), 22 (<= 1,500 CN/ha;
biodiversa composition), 23 n.ºs 4-5 (70 % forage autonomy not met under grave weather: unpaid, no breach; cumulative),
23-A (>= 70 % forage autonomy), 27 (>= 7,5 % water saving; from year 2 non-irrigation loses the year's support),
28 n.º 3 (+5 % with >= 10 % ApR and a licence), 31 (>= 1 ha; 40 sobreiros/ha, 60 trees/ha or 10 % cover;
georeferencing), 32 (<= 0,600 CN/ha, <= 0,750 with montanheira pigs), 33 (<= 20 % regeneration area; option ii)
from year 2), 34 n.ºs 3-6 (>= 0,200 / 0,100 CN/ha per species; +50 % montanheira), 38 n.ºs 3-4 (same minimum),
42 (shrubs <= 10 %, no herbicides), 43 n.º 3 (olival 60-80 % old trees: -20 % / -10 %), 47 (€ 1,25 per metre of
wall per ha, cap € 1 200/ha), 51 (fallow shrubs <= 10 %, 3 m strip before 1 July on fallow > 1 ha, 0,200 / 0,100
CN/ha, contour for IQFP > 2, winter cover for IQFP < 3), 56 (reproducer kept outside retention; register by 30 April),
57 (€ 250 / 160 / 325 / 208 per CN; calving intervals; age windows; doubling), 61 n.ºs 4, 5, 7 (herd reduction up to
20 %, 50 % below 4 CN; amendment without repayment).
Triaged: none.

## Modelling choices and readings
* Areas in m² (1 ha = 10 000 m²), livestock in milli-CN, rates in milli-percent, money in cents. A stocking level
  "x CN/ha" with x in milli-CN is tested by cross-multiplication `cn * 10000 ≤ x * area` (no rounding).
* Shares ("% de", "pelo menos 25 %") are compared by cross-multiplication of the two quantities.
* Days of the year are `(month, day)` keys `m * 100 + d`; ranges are inclusive at both ends.
* Judgement facts (DRAP admission, "alternativa viável", OC verification, grave weather recognised by the authority,
  anexo IV densities, list of crops) are `Bool` inputs. Annex tables (anexo VI, VII, VIII, XII, XV) are not in the
  batch text; the base amounts are inputs.
* Art. 12 / 17 b): "até ao limite de três anos anteriores à data de 30 de junho do ano de candidatura" is read as
  analysis date >= 30 June (Y-3), inclusive, and held in the start year (<= 31 Dec Y).
* Art. 13 n.ºs 3-4: 15 working days counted with `Law.Prazos.addC` on an input working-day calendar, trigger excluded.
* Art. 14 b): "pelo menos, 25 % dessa área" is read as 25 % of the total commitment area.
* Art. 31 n.º 2: georeferencing is required when the parcel qualifies only through the 10 % cover route.
* Art. 34 n.º 3 / 38 n.º 3 "para cada espécie": three readings are modelled (each species present, all five species,
  aggregate); see the finding.
* Art. 43 n.º 3: the reductions apply to the art. 43 n.º 1 amount; below 60 % there is no support.
* Art. 47: per-hectare amount = (metres * 10 000 / area m²) * € 1,25, floored to the cent, then capped at € 1 200.
* Art. 61 n.º 5: "o limite máximo do efetivo sob compromisso pode ser reduzido em 50 %" is read as raising the
  allowed reduction to 50 % of the herd (reading A, `maxReduction61`); the alternative (the 20 % limit itself halved,
  reading B) is `maxReduction61B`; `reading61_differ` shows where they differ.

## Notes (not findings)
* Art. 3 x) and cc) split the non-baldio pastures exactly at 50 % shrub cover (`arbustiva_vs_prado_partition`).
* Art. 51 n.º 4 c) and d) split every IQFP: exactly one of contour mobilisation / winter cover applies
  (`iqfp51_exactly_one`).
* Art. 57 n.º 4 lower age bounds are never below the art. 3 i) linha-pura minimum (`age57_ge_def3i`).
* Art. 57 n.º 2 c), d) are exactly 130 % of a), b) (`baldio57_is_130pct`).
* Art. 61 n.º 5 creates a cliff: a herd of 3,999 CN may drop 1,999 CN, a herd of 4 CN only 0,8 CN
  (`reduction61_cliff`); a design choice, not an error.
* Art. 61 n.º 4 says «Manutenção das raças autóctones», art. 6 n.º 2 «Manutenção de raças autóctones»: naming slip.
* Art. 13 n.º 1 e) ii) lets horticultural crops use line / minimum tillage "durante o período do compromisso", but
  n.º 2 makes such areas unpaid each year it is used (`exception13_ii_unpaid`): the exception only avoids a breach.
* The lameiros maximum (art. 37 n.º 1 b), read from the DB: <= 2 CN/ha of superfície agrícola) does not clash with
  art. 38 n.º 3 (five species × 0,200 = 1,000), so the finding below is limited to the montado subsection.

## Findings
* `conflict34_32_four_species`, `conflict34_32_allFive`: depends on the reading. By art. 34 n.º 3
  «A superfície elegível é paga, caso se verifique durante o período de retenção, para cada
  espécie, um encabeçamento mínimo de 0,200 CN/ha de superfície forrageira da exploração», while
  art. 32 n.º 1 b) caps the whole stocking (own or others') at 0,600 CN/ha of the same superfície
  forrageira (0,750 with montanheira pigs, c)).
  - «para cada espécie» goes with the minimum: a farm that grazes four or more of the five species
    can never both keep its commitment and be paid (4 × 0,200 = 0,800 > 0,750); if all five are
    required (`paid34_allFive`), no farm can ever be paid;
  - «para cada espécie» goes with «período de retenção», which art. 3 z) fixes species by species,
    and the minimum is that of the whole herd: the two articles are compatible
    (`aggregate34_32_compatible`). No defect.
  In epizootia or drought (n.º 4, 0,100) there is no conflict in any reading
  (`drought34_32_compatible`). No paragraph says whether the minimum is per species or summed.

## Left out
Art. 3 definitions without a decidable number (b, c, d, f, g, h, k, l, m, n, o, p, q, r, t, u, w, dd, ee, ff, hh-ll
are used as vocabulary only); art. 6 n.º 3 prorrogation is an input; the data-sharing duty (13 n.º 1 g), 18 g), 22 n.º 1 c), 27 n.º 1 f)); art. 23 n.ºs 1-3, 28 n.ºs
1-2, 34 n.ºs 1-2, 38 n.ºs 1-2, 43 n.ºs 1-2, 57 n.º 1 (annex tables, inputs here); art. 27 n.º 2 (regantes regime);
art. 47 n.º 3 (anexo XII formula); art. 22 n.º 1 a)-b) and art. 51 n.º 1 (keep the eligibility and
the records); art. 57 n.º 5 (only for the PU 2023); art. 57 n.ºs 8-10 (annex XV, Portaria 54-L/2023
art. 16, despacho: inputs).
-/

namespace Law.Acts.Portaria_54_C_2023.P013

open Law

/-! ## Helpers -/

/-- `r` milli-percent of `x` cents, floored. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-- `part` is at least `p` percent of `whole` (cross-multiplied). -/
def atLeastPct (part whole p : Nat) : Bool := 100 * part ≥ p * whole

/-- `part` is at most `p` percent of `whole`. -/
def atMostPct (part whole p : Nat) : Bool := 100 * part ≤ p * whole

/-- Stocking `cn` milli-CN over `area` m² is at most `x` milli-CN/ha. -/
def stockLe (cn area x : Nat) : Bool := cn * 10000 ≤ x * area

/-- Stocking `cn` milli-CN over `area` m² is at least `x` milli-CN/ha. -/
def stockGe (cn area x : Nat) : Bool := cn * 10000 ≥ x * area

/-- Density of `n` trees over `area` m² is at least `x` trees/ha. -/
def densityGe (n area x : Nat) : Bool := n * 10000 ≥ x * area

/-- Day-of-year key. -/
def md (m d : Nat) : Nat := m * 100 + d

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 54-C/2023 [decreto] art. 3 a) (vigor 2024-12-31). Mixed permanent crops count as extensive dry almond orchard when almond trees reach 45 trees/ha. -/
def amendoalMistoOk (almondTrees areaM2 : Nat) : Bool := densityGe almondTrees areaM2 45

/-- Source: Portaria 54-C/2023 [decreto] art. 3 j) (vigor 2024-12-31). Mixed permanent crops count as extensive dry fig orchard when fig trees reach 60 trees/ha. -/
def figueiralMistoOk (figTrees areaM2 : Nat) : Bool := densityGe figTrees areaM2 60

inductive Sp3i | equideo | bovino | ovino | caprino | suino | galinaceo | outraAve
  deriving DecidableEq, Repr

/-- Source: Portaria 54-C/2023 [decreto] art. 3 i) (vigor 2024-12-31). Minimum age (months) at the start of the retention period of a not-yet-reproduced female in the herd-book: 12 for equines, cattle, sheep, goats; 6 for pigs and poultry. -/
def minAgeLinhaPura : Sp3i → Nat
  | .equideo | .bovino | .ovino | .caprino => 12
  | .suino | .galinaceo | .outraAve => 6

/-- Source: Portaria 54-C/2023 [decreto] art. 3 i) (vigor 2024-12-31). A herd-book female counts as linha pura if it has registered births, or has reached the minimum age at the start of retention. -/
def femeaLinhaPura (sp : Sp3i) (inscrita hasRegisteredBirths : Bool) (ageMonthsAtRetentionStart : Nat) : Bool :=
  inscrita && (hasRegisteredBirths || decide (ageMonthsAtRetentionStart ≥ minAgeLinhaPura sp))

/-- Source: Portaria 54-C/2023 [decreto] art. 3 s) (vigor 2024-12-31). Montado: sobreiro, azinheira or carvalho negral above 75 % of the tree cover, understorey used by grazing ruminants or montanheira pigs. -/
def montado (quercusCover totalCover : Nat) (understoreyGrazed : Bool) : Bool :=
  decide (100 * quercusCover > 75 * totalCover) && understoreyGrazed

/-- Source: Portaria 54-C/2023 [decreto] art. 3 v) (vigor 2024-12-31). Olival tradicional: at least 80 % of the olive trees are 30 years old or more. -/
def olivalTradicional (oldTrees totalTrees : Nat) : Bool := atLeastPct oldTrees totalTrees 80

/-- Source: Portaria 54-C/2023 [decreto] art. 3 x) (vigor 2024-12-31). Pastagem arbustiva: shrubs taller than 50 cm on more than 50 % of the subparcel, not in a baldio (shrubArea counts only shrubs above 50 cm). -/
def pastagemArbustiva (shrubAreaOver50cm areaM2 : Nat) (baldio : Bool) : Bool :=
  decide (100 * shrubAreaOver50cm > 50 * areaM2) && !baldio

/-- Source: Portaria 54-C/2023 [decreto] art. 3 cc) (vigor 2024-12-31). Prados e pastagens permanentes sem predominância arbustiva: grass for 5 years or more, outside rotation, shrubs above 50 cm on at most 50 % of the subparcel. -/
def pradoSemPredominancia (yearsUnderGrass : Nat) (inRotation : Bool) (shrubAreaOver50cm areaM2 : Nat) : Bool :=
  decide (yearsUnderGrass ≥ 5) && !inRotation && atMostPct shrubAreaOver50cm areaM2 50

/-- Source: Portaria 54-C/2023 [decreto] art. 3 y) (vigor 2024-12-31). Pastagem permanente biodiversa: no shrub predominance, at least 6 species or varieties and at least 25 % leguminosas in the cover. -/
def pastagemBiodiversa (noShrubPredominance : Bool) (species legumeCover totalCover : Nat) : Bool :=
  noShrubPredominance && decide (species ≥ 6) && atLeastPct legumeCover totalCover 25

/-- Source: Portaria 54-C/2023 [decreto] art. 3 gg) (vigor 2024-12-31). Socalco: platform up to 40 m deep with at least 1 m drop between platforms, held by a stone wall or slope (lengths in cm). -/
def socalco (depthCm dropCm : Nat) (supported : Bool) : Bool :=
  decide (depthCm ≤ 4000) && decide (dropCm ≥ 100) && supported

inductive RetClass | bovino | ovino | caprino | suino | equideo | ave | porcoMontanheira
  deriving DecidableEq, Repr

/-- Source: Portaria 54-C/2023 [decreto] art. 3 z) (vigor 2024-12-31). Retention period (inclusive day-of-year keys): 1 Jan-30 Apr cattle, sheep, goats; 1 Jan-31 Dec pigs, equines, poultry; 15 Nov-31 Dec montanheira pigs. -/
def retention : RetClass → Nat × Nat
  | .bovino | .ovino | .caprino => (md 1 1, md 4 30)
  | .suino | .equideo | .ave => (md 1 1, md 12 31)
  | .porcoMontanheira => (md 11 15, md 12 31)

def inRetention (c : RetClass) (m d : Nat) : Bool :=
  decide ((retention c).1 ≤ md m d) && decide (md m d ≤ (retention c).2)

/-- Source: Portaria 54-C/2023 [decreto] art. 3 bb) (vigor 2024-12-31). Montanheira grazing window 15 Nov - 31 Dec, unconfined pigs on montado. -/
def montanheiraWindow (m d : Nat) (onMontado unconfined : Bool) : Bool :=
  decide (md 11 15 ≤ md m d) && decide (md m d ≤ md 12 31) && onMontado && unconfined

/-- Art. 3 x) and cc): outside baldios the shrub test splits every subparcel exactly at 50 %. -/
theorem arbustiva_vs_prado_partition (s a : Nat) :
    pastagemArbustiva s a false = !atMostPct s a 50 := by
  unfold pastagemArbustiva atMostPct
  by_cases h : 100 * s ≤ 50 * a <;> simp [h] <;> omega

/-- The montanheira retention period lies within the ordinary pig retention period. -/
theorem montanheira_within_suino (m d : Nat) :
    inRetention .porcoMontanheira m d = true → inRetention .suino m d = true := by
  simp [inRetention, retention, md]; omega

/-- The montanheira retention period equals the bb) grazing window (for unconfined pigs on montado). -/
theorem montanheira_eq_window (m d : Nat) :
    inRetention .porcoMontanheira m d = montanheiraWindow m d true true := by
  simp [inRetention, retention, montanheiraWindow]

/-! ## Art. 6 — duration -/

/-- Source: Portaria 54-C/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Commitment period: 5 consecutive years. -/
def baseYears : Nat := 5

/-- Source: Portaria 54-C/2023 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Years of commitment, 2 for «Manutenção de raças autóctones», plus any extension granted under n.º 3 (input). -/
def commitmentYears (racasAutoctones : Bool) (extension : Nat) : Nat :=
  (if racasAutoctones then 2 else baseYears) + extension

/-- Source: Portaria 54-C/2023 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Commitments take effect on 1 January of the application year and run to 31 December of the last year. -/
def commitmentSpan (applicationYear : Nat) (racasAutoctones : Bool) (extension : Nat) : Date × Date :=
  (⟨applicationYear, 1, 1⟩, ⟨applicationYear + commitmentYears racasAutoctones extension - 1, 12, 31⟩)

/-! ## Art. 12 / 17 — eligibility of soil-conservation interventions -/

/-- Soil analysis window shared by art. 12 b) and 17 b): from 30 June (Y-3) to the end of the start year. -/
def analysisInWindow (applicationYear : Nat) (analysis : Date) : Bool :=
  decide ((⟨applicationYear - 3, 6, 30⟩ : Date) ≤ analysis) && decide (analysis ≤ (⟨applicationYear, 12, 31⟩ : Date))

/-- Source: Portaria 54-C/2023 [decreto] art. 12 (vigor 1900-01-01). Direct sowing: at least 3 ha of arable land and organic-matter soil analysis (identifying the subparcels) no older than 3 years before 30 June of the application year. -/
def elig12 (arableM2 : Nat) (applicationYear : Nat) (analysis : Option Date) (identifiesSubparcels : Bool) : Bool :=
  decide (arableM2 ≥ 30000) && identifiesSubparcels &&
  (match analysis with | some a => analysisInWindow applicationYear a | none => false)

/-- Source: Portaria 54-C/2023 [decreto] art. 17 (vigor 1900-01-01). Grassed permanent crops: at least 0,5 ha, grassed, anexo IV densities met (input) and the same soil analysis window. -/
def elig17 (areaM2 : Nat) (grassed anexoIVDensities : Bool) (applicationYear : Nat) (analysis : Option Date)
    (identifiesSubparcels : Bool) : Bool :=
  decide (areaM2 ≥ 5000) && grassed && anexoIVDensities && identifiesSubparcels &&
  (match analysis with | some a => analysisInWindow applicationYear a | none => false)

/-! ## Art. 13 — direct sowing commitments -/

inductive Technique13
  | direct
  | excI   -- subsoiler/chisel/scarifier in the first sowing year, soil compaction, DRAP admitted
  | excII  -- line / minimum tillage for horticultural, horto-industrial, sunflower, cotton, beet
  | excIII -- rice: lowering with rice wheels and stubble incorporation
  | excIV  -- other technique, no viable alternative, DRAP admitted
  | other
  deriving DecidableEq, Repr

structure Ctx13 where
  firstSowingYear : Bool
  compaction : Bool
  drapAdmitted : Bool
  listedCrop : Bool       -- hortícolas, horto-industriais, girassol, algodão, beterraba
  rice : Bool
  noViableAlternative : Bool

/-- Source: Portaria 54-C/2023 [decreto] art. 13 n.º 1 e) (vigor 1900-01-01). Direct sowing on the whole area, unless one of the exceptions i)-iv) holds. -/
def techniqueAllowed (c : Ctx13) : Technique13 → Bool
  | .direct => true
  | .excI => c.firstSowingYear && c.compaction && c.drapAdmitted
  | .excII => c.listedCrop
  | .excIII => c.rice
  | .excIV => c.noViableAlternative && c.drapAdmitted
  | .other => false

/-- Source: Portaria 54-C/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Areas under exceptions i), ii), iv) are not paid in that commitment year (iii) keeps support). -/
def paidThisYear13 (c : Ctx13) (t : Technique13) : Bool :=
  techniqueAllowed c t && !(t == .excI || t == .excII || t == .excIV)

/-- Source: Portaria 54-C/2023 [decreto] art. 13 n.º 1 d) (vigor 1900-01-01). At least 25 % of the commitment area sown each year. -/
def sowing13Ok (sownM2 commitmentM2 : Nat) : Bool := atLeastPct sownM2 commitmentM2 25

/-- Source: Portaria 54-C/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Beneficiary tells IFAP of a use of exception i) or ii) within 15 working days of its start (day numbers, input working-day calendar). -/
def deadline13Beneficiary (workingDay : Nat → Bool) (startDay : Nat) : Nat :=
  Law.Prazos.addC workingDay startDay 15

/-- Source: Portaria 54-C/2023 [decreto] art. 13 n.º 4 (vigor 1900-01-01). DRAP sends IFAP its favourable prior opinion for exception iv) within 15 working days of issuing it. -/
def deadline13DRAP (workingDay : Nat → Bool) (issueDay : Nat) : Nat :=
  Law.Prazos.addC workingDay issueDay 15

/-- Exception ii) never yields payment for the year it is used. -/
theorem exception13_ii_unpaid (c : Ctx13) : paidThisYear13 c .excII = false := by
  simp [paidThisYear13]

/-- The only exception that keeps payment is the rice one. -/
theorem paid13_iff (c : Ctx13) (t : Technique13) :
    paidThisYear13 c t = true ↔ (t = .direct ∨ (t = .excIII ∧ c.rice = true)) := by
  cases t <;> simp [paidThisYear13, techniqueAllowed]

/-! ## Art. 14 — optional commitments -/

/-- Source: Portaria 54-C/2023 [decreto] art. 14 b) (vigor 1900-01-01). Soil-improving rotation: autumn-winter cereals on at most 50 % and listed dicotyledons on at least 25 % of the commitment area. -/
def optional14b (cerealM2 dicotM2 commitmentM2 : Nat) : Bool :=
  atMostPct cerealM2 commitmentM2 50 && atLeastPct dicotM2 commitmentM2 25

/-! ## Art. 18 — grassed permanent crops -/

/-- Source: Portaria 54-C/2023 [decreto] art. 18 f) (vigor 1900-01-01). Tillage to install permanent crops on parcels with IQFP above 2 must follow contour lines. -/
def tillage18Ok (iqfp : Nat) (tillage contour : Bool) : Bool :=
  !(tillage && decide (iqfp > 2)) || contour

/-- Source: Portaria 54-C/2023 [decreto] art. 18 (vigor 1900-01-01). Mandatory commitments a)-g): eligibility kept, cover kept in the inter-row, analyses every 3 years, records, cuts without burial, contour tillage, data sharing. -/
def obligations18 (eligKept coverKept yearsSinceAnalysis : Nat → Bool) (records cutsNoBurial : Bool)
    (iqfp : Nat) (tillage contour dataShared : Bool) (year : Nat) : Bool :=
  eligKept year && coverKept year && yearsSinceAnalysis 3 && records && cutsNoBurial &&
  tillage18Ok iqfp tillage contour && dataShared

/-! ## Art. 22 / 23 / 23-A — pastagens biodiversas -/

/-- Source: Portaria 54-C/2023 [decreto] art. 22 n.º 2 (vigor 1900-01-01). During retention the grazing stocking (own or others') is at most 1,500 CN/ha of forage area. -/
def stock22Ok (cnMilli forageM2 : Nat) : Bool := stockLe cnMilli forageM2 1500

/-- Source: Portaria 54-C/2023 [decreto] art. 22 n.º 3 (vigor 1900-01-01). OC-verified requirements: grazing plan, at least 6 species and 25 % leguminosas, compatible grazing, no nitrogen after installation, no tillage (fire breaks allowed), direct sowing for reseeding. -/
def requirements22 (planOk : Bool) (species legume cover : Nat) (grazingCompatible noNitrogen noTillage directReseed : Bool) : Bool :=
  planOk && decide (species ≥ 6) && atLeastPct legume cover 25 && grazingCompatible && noNitrogen && noTillage && directReseed

/-- Source: Portaria 54-C/2023 [decreto] art. 23-A (vigor 2024-12-31). Optional commitment: forage autonomy at least 70 % (milli-percent). -/
def autonomy23AOk (autonomy : Rate) : Bool := decide (autonomy ≥ 70000)

inductive Outcome23 | paid | unpaidNoBreach | breach
  deriving DecidableEq, Repr

/-- Source: Portaria 54-C/2023 [decreto] art. 23 n.º 4 (vigor 2026-06-02). The optional-commitment areas are paid if the 70 % autonomy is met; if a recognised extreme/severe drought or grave weather event prevents it, they are unpaid that year; otherwise the commitment is breached. -/
def optional23 (autonomy : Rate) (recognisedGraveEvent : Bool) : Outcome23 :=
  if autonomy23AOk autonomy then .paid else if recognisedGraveEvent then .unpaidNoBreach else .breach

/-- Source: Portaria 54-C/2023 [decreto] art. 23 n.º 5 (vigor 2026-06-02). Optional support is cumulative with the base anexo VI support (both inputs). -/
def total23 (base optionalAmount : Cents) (autonomy : Rate) (graveEvent : Bool) : Cents :=
  base + (if optional23 autonomy graveEvent == .paid then optionalAmount else 0)

/-! ## Art. 27 / 28 — efficient irrigation -/

/-- Source: Portaria 54-C/2023 [decreto] art. 27 n.º 1 c) (vigor 2024-10-29). Annual irrigation use shows a saving of at least 7,5 % against the DGADR reference allocation. -/
def saving27Ok (consumed reference : Nat) : Bool := 100000 * consumed ≤ (100000 - 7500) * reference

/-- Source: Portaria 54-C/2023 [decreto] art. 27 n.º 3 (vigor 2024-10-29). From the second commitment year, a crop not irrigated for a year loses the support of that area for that year, without breaking the commitment. -/
def paid27 (commitmentYear : Nat) (irrigated : Bool) : Bool :=
  irrigated || commitmentYear < 2

/-- Source: Portaria 54-C/2023 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The total of each crop group is raised 5 % when reclaimed water is at least 10 % of total consumption (own meter) and the beneficiary holds an ApR licence. -/
def amount28 (groupTotal : Cents) (aprVolume totalVolume : Nat) (exclusiveMeter licence : Bool) : Cents :=
  if atLeastPct aprVolume totalVolume 10 && exclusiveMeter && licence then groupTotal + pct groupTotal 5000
  else groupTotal

/-! ## Art. 31-34 — montado -/

inductive Montado31 | sobro | other
  deriving DecidableEq, Repr

/-- Source: Portaria 54-C/2023 [decreto] art. 31 n.º 1 (vigor 1900-01-01). At least 1 ha of grassland under montado with 40 sobreiros/ha (sobro) or 60 trees/ha (others, incl. mixed) or at least 10 % cover. -/
def densityRoute31 (kind : Montado31) (trees areaM2 : Nat) : Bool :=
  match kind with
  | .sobro => densityGe trees areaM2 40
  | .other => densityGe trees areaM2 60

/-- Source: Portaria 54-C/2023 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Eligibility: area >= 1 ha and density route, or the 10 % cover route with trees georeferenced with crown size. -/
def elig31 (kind : Montado31) (trees coverM2 areaM2 : Nat) (georeferenced : Bool) : Bool :=
  decide (areaM2 ≥ 10000) &&
  (densityRoute31 kind trees areaM2 || (atLeastPct coverM2 areaM2 10 && georeferenced))

/-- Source: Portaria 54-C/2023 [decreto] art. 32 n.º 1 b) (vigor 1900-01-01). Maximum stocking (own or others') during retention: 0,600 CN/ha of forage area, 0,750 when montanheira pigs graze (c)). -/
def maxStock32 (montanheira : Bool) : Nat := if montanheira then 750 else 600

def stock32Ok (totalCnMilli forageM2 : Nat) (montanheira : Bool) : Bool :=
  stockLe totalCnMilli forageM2 (maxStock32 montanheira)

/-- Source: Portaria 54-C/2023 [decreto] art. 33 n.º 1 a) (vigor 1900-01-01). Regeneration subparcels at most 20 % of the commitment area. -/
def regen33Ok (regenM2 commitmentM2 : Nat) : Bool := atMostPct regenM2 commitmentM2 20

/-- Source: Portaria 54-C/2023 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The optional commitment is taken for the whole period (year 1), except option a) ii) (grazed with protectors), which may start in year 2. -/
def regen33StartOk (optionII : Bool) (startYear : Nat) : Bool :=
  startYear == 1 || (optionII && startYear == 2)

inductive Sp5 | bovino | ovino | caprino | suino | equideo
  deriving DecidableEq, Repr

def sumSp5 (o : Sp5 → Nat) : Nat := o .bovino + o .ovino + o .caprino + o .suino + o .equideo

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 4 (vigor 2026-01-01). Minimum stocking 0,200 CN/ha, 0,100 under recognised epizootia or extreme/severe drought. -/
def minStock34 (epizootiaOuSeca : Bool) : Nat := if epizootiaOuSeca then 100 else 200

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 3 (vigor 2026-01-01). Reading "each species present": every species with own grazing animals reaches the minimum. -/
def paid34_eachPresent (own : Sp5 → Nat) (forageM2 : Nat) (ev : Bool) : Bool :=
  [Sp5.bovino, .ovino, .caprino, .suino, .equideo].all fun s =>
    own s == 0 || stockGe (own s) forageM2 (minStock34 ev)

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 3 (vigor 2026-01-01). Reading "each of the five species": all five reach the minimum. -/
def paid34_allFive (own : Sp5 → Nat) (forageM2 : Nat) (ev : Bool) : Bool :=
  [Sp5.bovino, .ovino, .caprino, .suino, .equideo].all fun s => stockGe (own s) forageM2 (minStock34 ev)

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 3 (vigor 2026-01-01). Aggregate reading: own grazing stock of the five species together reaches the minimum. -/
def paid34_aggregate (own : Sp5 → Nat) (forageM2 : Nat) (ev : Bool) : Bool :=
  stockGe (sumSp5 own) forageM2 (minStock34 ev)

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 6 (vigor 2026-01-01). Total support raised 50 % for montanheira pigs (annual register updated). -/
def amount34 (total : Cents) (montanheira registerUpdated : Bool) : Cents :=
  if montanheira && registerUpdated then total + pct total 50000 else total

/-- Source: Portaria 54-C/2023 [decreto] art. 34 n.º 5 (vigor 2026-01-01). Optional-commitment support is cumulative with the base support. -/
def total34 (base optionalAmount : Cents) : Cents := base + optionalAmount

/-- Finding that depends on the reading: if the minimum of art. 34 n.º 3 is per species present,
four species at 0,200 already exceed the art. 32 cap, with or without montanheira, since the cap
counts own and others' animals together. No defect if the minimum is of the whole herd
(`aggregate34_32_compatible`). -/
theorem conflict34_32_four_species (own : Sp5 → Nat) (total forageM2 : Nat) (mont : Bool)
    (hT : sumSp5 own ≤ total) (hA : 0 < forageM2)
    (hb : stockGe (own .bovino) forageM2 200 = true) (ho : stockGe (own .ovino) forageM2 200 = true)
    (hc : stockGe (own .caprino) forageM2 200 = true) (hs : stockGe (own .suino) forageM2 200 = true) :
    stock32Ok total forageM2 mont = false := by
  simp only [stockGe, decide_eq_true_eq, ge_iff_le] at hb ho hc hs
  unfold stock32Ok stockLe maxStock32 sumSp5 at *
  cases mont <;> simp <;> omega

/-- Finding that depends on the reading: if all five species must reach the minimum, no farm can be
paid under art. 34 n.º 3 while keeping art. 32 n.º 1 b). No defect if the minimum is of the whole
herd (`aggregate34_32_compatible`). -/
theorem conflict34_32_allFive (own : Sp5 → Nat) (total forageM2 : Nat) (mont : Bool)
    (hT : sumSp5 own ≤ total) (hA : 0 < forageM2) (h : paid34_allFive own forageM2 false = true) :
    stock32Ok total forageM2 mont = false := by
  simp [paid34_allFive, List.all, stockGe, minStock34] at h
  exact conflict34_32_four_species own total forageM2 mont hT hA
    (by simp [stockGe]; omega) (by simp [stockGe]; omega) (by simp [stockGe]; omega) (by simp [stockGe]; omega)

/-- Under the aggregate reading the two articles are compatible (1 ha, 0,300 CN of own cattle). -/
theorem aggregate34_32_compatible :
    paid34_aggregate (fun s => if s = .bovino then 300 else 0) 10000 false = true ∧
    stock32Ok 300 10000 false = true := by decide

/-- Under epizootia or drought even all five species at the minimum fit under the 0,600 cap. -/
theorem drought34_32_compatible :
    paid34_allFive (fun _ => 100) 10000 true = true ∧ stock32Ok 500 10000 false = true := by decide

/-- Three species at the minimum are still possible (exactly at the 0,600 cap). -/
theorem three_species_ok :
    paid34_eachPresent (fun s => if s = .bovino ∨ s = .ovino ∨ s = .caprino then 200 else 0) 10000 false = true ∧
    stock32Ok 600 10000 false = true := by decide

/-! ## Art. 38 — lameiros -/

/-- Source: Portaria 54-C/2023 [decreto] art. 38 n.º 3 (vigor 2025-10-25). Lameiros are paid if, for each species, own grazing stock reaches 0,200 CN/ha of forage area (0,100 under epizootia or drought, n.º 4); read per species present. -/
def paid38 (own : Sp5 → Nat) (forageM2 : Nat) (epizootiaOuSeca : Bool) : Bool :=
  paid34_eachPresent own forageM2 epizootiaOuSeca

/-- Source: Portaria 54-C/2023 [decreto] art. 38 n.º 4 (vigor 2025-10-25). Minimum lowered to 0,100 CN/ha under recognised epizootia or extreme/severe drought. -/
def minStock38 (ev : Bool) : Nat := minStock34 ev

/-! ## Art. 42 / 43 / 47 — traditional permanent crops and terraces -/

/-- Source: Portaria 54-C/2023 [decreto] art. 42 (vigor 1900-01-01). Woody shrubs above 50 cm on at most 10 % of the commitment area, trees kept in good state, no herbicides. -/
def obligations42 (eligKept treesCared : Bool) (shrubM2 areaM2 : Nat) (noHerbicide : Bool) : Bool :=
  eligKept && treesCared && atMostPct shrubM2 areaM2 10 && noHerbicide

/-- Source: Portaria 54-C/2023 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Reduction of the olival tradicional support: none at 80 % old trees or more, 10 % in [70, 80), 20 % in [60, 70); `none` below 60 % (not supported). -/
def reduction43 (oldTrees totalTrees : Nat) : Option Rate :=
  if atLeastPct oldTrees totalTrees 80 then some 0
  else if atLeastPct oldTrees totalTrees 70 then some 10000
  else if atLeastPct oldTrees totalTrees 60 then some 20000
  else none

def amount43 (base : Cents) (oldTrees totalTrees : Nat) : Cents :=
  match reduction43 oldTrees totalTrees with
  | some r => base - pct base r
  | none => 0

/-- Art. 43 n.º 3 and art. 3 v): the reduction is zero exactly for olival tradicional. -/
theorem reduction43_zero_iff (o t : Nat) : reduction43 o t = some 0 ↔ olivalTradicional o t = true := by
  unfold reduction43 olivalTradicional atLeastPct
  by_cases h1 : 100 * o ≥ 80 * t
  · simp [h1]
  · by_cases h2 : 100 * o ≥ 70 * t <;> by_cases h3 : 100 * o ≥ 60 * t <;> simp [h1, h2, h3]

/-- Source: Portaria 54-C/2023 [decreto] art. 47 n.º 2 (vigor 2024-10-29). Cap of € 1 200 per hectare. -/
def cap47 : Cents := 120000

/-- Source: Portaria 54-C/2023 [decreto] art. 47 n.º 1 (vigor 2024-10-29). Support per hectare: metres of stone wall per hectare of candidate area times € 1,25, capped (n.º 2). -/
def perHa47 (wallMetres areaM2 : Nat) : Cents :=
  if cap47 ≤ ((wallMetres * 125 * 10000 / areaM2 : Nat) : Int) then cap47
  else ((wallMetres * 125 * 10000 / areaM2 : Nat) : Int)

/-- The € 1 200 cap binds exactly from 960 m of wall per hectare. -/
theorem cap47_binds (m a : Nat) (ha : 0 < a) :
    perHa47 m a = cap47 ↔ m * 10000 ≥ 960 * a := by
  unfold perHa47 cap47
  have key : 120000 ≤ m * 125 * 10000 / a ↔ 120000 * a ≤ m * 125 * 10000 :=
    Nat.le_div_iff_mul_le ha
  generalize m * 125 * 10000 / a = q at key ⊢
  split <;> rename_i hs <;> simp only [Cents] at *
  · have := key.mp (by omega)
    clear key hs; constructor <;> intro _ <;> first | trivial | omega
  · have : ¬ 120000 * a ≤ m * 125 * 10000 := fun h => by have := key.mpr h; omega
    constructor <;> intro h <;> omega

/-! ## Art. 51 — chapter V commitments -/

/-- Source: Portaria 54-C/2023 [decreto] art. 51 n.º 2 (vigor 2025-10-25). Temporary crops: fallow shrubs above 50 cm <= 10 %; on fallow subparcels above 1 ha, a strip of at least 3 m along the edges cleaned yearly before 1 July; traditional irrigation kept working. -/
def temporary51 (shrubM2 fallowM2 stripCm : Nat) (cleanedOn : Option (Nat × Nat)) (irrigationKept : Bool) : Bool :=
  atMostPct shrubM2 fallowM2 10 && irrigationKept &&
  (decide (fallowM2 ≤ 10000) ||
    (decide (stripCm ≥ 300) && match cleanedOn with | some (m, d) => decide (md m d < md 7 1) | none => false))

/-- Source: Portaria 54-C/2023 [decreto] art. 51 n.º 3 (vigor 2025-10-25). Permanent pastures: own grazing stock at least 0,200 CN/ha of forage area during retention, 0,100 under epizootia or drought (aggregate: no "por espécie" here). -/
def pasture51 (ownCnMilli forageM2 : Nat) (epizootiaOuSeca : Bool) : Bool :=
  stockGe ownCnMilli forageM2 (if epizootiaOuSeca then 100 else 200)

/-- Source: Portaria 54-C/2023 [decreto] art. 51 n.º 4 c) (vigor 2025-10-25). Permanent crops: tillage along contour lines when IQFP > 2. -/
def contourRequired51 (iqfp : Nat) : Bool := decide (iqfp > 2)

/-- Source: Portaria 54-C/2023 [decreto] art. 51 n.º 4 d) (vigor 2025-10-25). Permanent crops: soil cover from 15 Nov to 1 Mar, controlled by grazing or cuts, when IQFP < 3. -/
def winterCoverRequired51 (iqfp : Nat) : Bool := decide (iqfp < 3)

def inWinterCover51 (m d : Nat) : Bool := decide (md 11 15 ≤ md m d) || decide (md m d ≤ md 3 1)

/-- Source: Portaria 54-C/2023 [decreto] art. 51 n.º 4 b) (vigor 2025-10-25). Permanent crops: woody shrubs above 50 cm on at most 10 % of the subparcel. -/
def shrubs51Ok (shrubM2 areaM2 : Nat) : Bool := atMostPct shrubM2 areaM2 10

/-- For every IQFP exactly one of art. 51 n.º 4 c) and d) applies. -/
theorem iqfp51_exactly_one (q : Nat) : contourRequired51 q = !winterCoverRequired51 q := by
  unfold contourRequired51 winterCoverRequired51
  by_cases h : q < 3 <;> simp [h] <;> omega

/-! ## Art. 56 / 57 — native breeds -/

/-- Source: Portaria 54-C/2023 [decreto] art. 56 b) (vigor 1900-01-01). Outside retention at least one linha-pura breeding female is kept, or one breeding male where the herd is only up to two breeding males. -/
def outside56Ok (pureFemales males : Nat) (onlyMales : Bool) : Bool :=
  decide (pureFemales ≥ 1) || (onlyMales && decide (males ≤ 2) && decide (males ≥ 1))

/-- Source: Portaria 54-C/2023 [decreto] art. 56 d) (vigor 1900-01-01). The herd-book register must be correct by 30 April of each year. -/
def register56Ok (registerCorrectFrom : Nat × Nat) : Bool :=
  decide (md registerCorrectFrom.1 registerCorrectFrom.2 ≤ md 4 30)

inductive Threat | rara | emRisco
  deriving DecidableEq, Repr

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.º 2 (vigor 2026-01-01). Unit support per CN (cents): rara 250 €, em risco 160 €; with a baldio commoner's mark in the same or bordering concelhos, 325 € / 208 €. -/
def rate57 : Threat → Bool → Cents
  | .rara, false => 25000
  | .emRisco, false => 16000
  | .rara, true => 32500
  | .emRisco, true => 20800

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.º 3 (vigor 2026-01-01). Maximum calving interval (months): equines 36, cattle 24, sheep and goats 18, pigs 16. -/
def maxInterval57 : Sp5 → Option Nat → Nat
  | _, some despacho => despacho   -- n.º 10: under epizootia the intervals are set by despacho
  | .equideo, none => 36
  | .bovino, none => 24
  | .ovino, none => 18
  | .caprino, none => 18
  | .suino, none => 16

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.º 4 (vigor 2026-01-01). Age window (months) of not-yet-reproduced females: equines 18-54, cattle 12-36, sheep and goats 12-27, pigs 6-24. -/
def ageWindow57 : Sp5 → Nat × Nat
  | .equideo => (18, 54)
  | .bovino => (12, 36)
  | .ovino | .caprino => (12, 27)
  | .suino => (6, 24)

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.º 3 (vigor 2026-01-01). A breeding female counts: Sorraia and Burro de Miranda always; otherwise its interval is within the maximum, or (not yet reproduced) its age is within the n.º 4 window. -/
def femaleCounts57 (sp : Sp5) (exemptBreed : Bool) (epizootiaDespacho : Option Nat)
    (interval : Option Nat) (ageMonths : Nat) : Bool :=
  exemptBreed ||
  match interval with
  | some i => decide (i ≤ maxInterval57 sp epizootiaDespacho)
  | none => decide ((ageWindow57 sp).1 ≤ ageMonths) && decide (ageMonths ≤ (ageWindow57 sp).2)

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.ºs 6-7 (vigor 2026-01-01). Breeding females get double support in the year of the first offspring registration: cattle and equines when the breeding herd is at most 10 CN; pigs, sheep, goats of 'Rara' breeds. -/
def doubled57 (sp : Sp5) (threat : Threat) (firstOffspringYear : Bool) (breedingHerdMilliCN : Nat) : Bool :=
  firstOffspringYear &&
  match sp with
  | .bovino | .equideo => decide (breedingHerdMilliCN ≤ 10000)
  | .suino | .ovino | .caprino => threat == .rara

/-- Source: Portaria 54-C/2023 [decreto] art. 57 n.º 1 (vigor 2026-01-01). Annual support per CN (milli-CN, floored to the cent), doubled where n.ºs 6-7 apply. -/
def amount57 (threat : Threat) (baldio : Bool) (cnMilli : Nat) (doubled : Bool) : Cents :=
  (if doubled then 2 else 1) * (rate57 threat baldio * cnMilli / 1000)

/-- The baldio rates are exactly 130 % of the base rates. -/
theorem baldio57_is_130pct (t : Threat) : rate57 t true * 10 = rate57 t false * 13 := by
  cases t <;> decide

def sp5to3 : Sp5 → Sp3i
  | .bovino => .bovino | .ovino => .ovino | .caprino => .caprino | .suino => .suino | .equideo => .equideo

/-- The n.º 4 age windows never start below the art. 3 i) linha-pura minimum age. -/
theorem age57_ge_def3i (s : Sp5) : minAgeLinhaPura (sp5to3 s) ≤ (ageWindow57 s).1 := by
  cases s <;> decide

/-! ## Art. 61 — changes to the application -/

/-- Source: Portaria 54-C/2023 [decreto] art. 61 n.º 4 (vigor 2024-01-06). Maximum herd reduction at the annual payment claim without repayment: 20 % of the herd under commitment; 50 % if it is below 4 CN (n.º 5, reading A). In milli-percent. -/
def maxReduction61 (herdMilliCN : Nat) : Nat := if herdMilliCN < 4000 then 50000 else 20000

/-- Source: Portaria 54-C/2023 [decreto] art. 61 n.º 5 (vigor 2024-01-06). Reading B: below 4 CN the 20 % limit itself is halved (10 %). -/
def maxReduction61B (herdMilliCN : Nat) : Nat := if herdMilliCN < 4000 then 10000 else 20000

def reductionAllowed61 (herdMilliCN reductionMilliCN : Nat) : Bool :=
  reductionMilliCN * 100000 ≤ maxReduction61 herdMilliCN * herdMilliCN

/-- Source: Portaria 54-C/2023 [decreto] art. 61 n.º 7 (vigor 2024-01-06). Outside the application period the application may be changed without repaying aid in the listed situations a)-f) ("designadamente": any other accepted case is an input). -/
def amendment61 (landConsolidationOrUnforeseenExpropriation catastrophe phytosanitary buildingsDestroyedNotImputable
    epizootiaNotNegligent theftOrNaturalLossNoReplacement otherAccepted : Bool) : Bool :=
  landConsolidationOrUnforeseenExpropriation || catastrophe || phytosanitary || buildingsDestroyedNotImputable ||
  epizootiaNotNegligent || theftOrNaturalLossNoReplacement || otherAccepted

/-- Cliff: 3,999 CN may drop 1,999 CN, a herd of 4 CN only 0,8 CN. -/
theorem reduction61_cliff :
    reductionAllowed61 3999 1999 = true ∧ reductionAllowed61 4000 801 = false := by decide

/-- The two readings of n.º 5 differ for every herd below 4 CN. -/
theorem reading61_differ (h : Nat) (hh : h < 4000) : maxReduction61 h ≠ maxReduction61B h := by
  simp [maxReduction61, maxReduction61B, hh]

end Law.Acts.Portaria_54_C_2023.P013
