import Law.Common

/-!
# RCM 103/2005 (Regulamento do POOC Vilamoura–Vila Real de Santo António, Ria Formosa) — batch 013

## Articles formalized
Context `decreto`: 4, 11, 26, 34, 35, 36, 37, 38, 40, 43, 48.
Triaged: none.

## Modelling choices and readings
* Units: lengths and heights in cm, areas in m², depths/levels in cm relative to the zero hidrográfico (ZH),
  speeds in tenths of a knot, time in hours, dates via `Law.Date`.
* Art. 4: only the definitions that carry a number are encoded (reference tide levels ooo)/ppp), margin width
  qqq), plano de água associado hhhh), coastal navigation uuu), cliff-height stretches i), núcleo de equipamentos
  xxx), índice de construção jjj)). The rest are verbal definitions with nothing to decide.
* Art. 11: each act is a constructor carrying the facts its exception depends on; `prohibited11` decides.
  "profundidade de 15 m" (d) has no stated datum: the datum is a parameter `datumAboveZH` (cm above ZH).
* Art. 26: zones are main channel, secondary channel, rest of the lagoon (n.º 7 "restante espaço lagunar", read
  to include the n.º 4 c) "outros canais"). N.º 3 applies only outside port jurisdiction; n.º 5–7 everywhere.
  N.º 6 a) reading: the 9 m length cap binds every craft except coastal fishing vessels; the "< 5 nós" limit
  binds all craft (except inspection/emergency). N.º 5 "máxima de 15 nós" is inclusive; n.º 6 "inferior a 5 nós"
  strict; n.º 7 "máxima ... 3 nós" inclusive.
* Art. 34 n.º 6 / 35 n.º 8: "até um máximo de 15% da área impermeabilizada" = the increase in impermeabilized area
  is at most 15 % of the existing one; "área bruta de construção máxima de 150 m2" = total after extension.
* Art. 34 n.º 8 / 35 n.º 6: the gross construction index 0,03 is read as a ceiling: `100 * abc ≤ 3 * plot`.
* Art. 35 n.º 3 to 6 bind, literally, only "nas áreas do aproveitamento hidroagrícola do Sotavento Algarvio";
  outside them art. 35 bans no new construction (only art. 11 applies). Encoded literally (`inHydroAgri`).
* Art. 35 n.º 6 a): the minimum cultivation unit in RAN is external: parameter `minCultureUnitRAN`.
* Art. 37 n.º 2 a): the survey deadline runs from the approval of the diploma; the approval date is an input
  (the DB gives only the publication date). One year = same day next year (last day of month if missing).
* Art. 38 n.º 2: start within 3 months and finish within 3 years after publication; publication date
  2005-06-27 (DR n.º 121/2005, Série I-B, as shown by the DB header). Deadlines inclusive.
* Art. 40 n.º 1: "batimétrica dos 30 m" read as 30 m below ZH (chart datum, art. 4 ddddd)).

## Findings
* Art. 34 n.ºs 5 and 6 (depends on the reading): n.º 5 permits «obras de reconstrução, conservação e
  ampliação de edificações destinadas a habitação e a turismo em espaço rural», with the approval of
  the competent entities, but n.º 6, the only limit in figures, names just the «edificações
  destinadas a habitação e a equipamentos de interesse público».
  - If n.º 6 only limits the extensions that it names (`art34ExtensionOk`), a rural-tourism building
    in protection forest can be extended with no limit in figures, whereas the same extension of a
    dwelling is refused (`art34_n6_refuses_housing_not_tourism`).
  - If n.º 6 were the full list of the extensions admitted, rural tourism would have none and the
    missing limit would disappear, as in art. 35 n.º 8, which leaves tourism out of the extensions
    («com excepção da alínea b)», `art35_tourism_never_extends`). Against it, n.º 5 names the
    extension of rural-tourism buildings. No definition encodes this reading.

## Notes (not findings)
* Art. 4 hhhh) refers to "LMBMAVE", which is not defined; nnn) defines "LMBMAV". Art. 4 lists two items "bbbb)"
  and no "dddd)" (lettering slips).
* Art. 11 d) and art. 40 n.º 3 overlap: for any datum at or above ZH, the art. 40 ban (to −15 ZH) contains the
  art. 11 d) ban (to 15 m depth) (`art11d_within_art40`).
* Art. 35 n.º 6: outside RAN the minimum plot (5000 m²) times the index 0,03 is exactly 150 m², so the index
  never binds there; the 150 m² cap always decides (`art35_index_redundant_outside_RAN`). In art. 34 n.º 8 (no
  minimum plot) the index binds for plots under 5000 m² (`art34_index_binds_below_5000`).
* Art. 26 n.º 3 a) allows motorised recreational craft in all marked channels, but n.º 7 a) keeps them out of
  the "outros canais"; the rules are cumulative, not conflicting.
* Art. 26 speed limits fall from main channels to the rest of the lagoon (`art26_speed_limits_nested`).

## Left out
Art. 26 n.º 1, 2, 4 (composition, subcategories, channel list: kept only as the zone type), art. 34 n.º 1, 2, 4,
art. 35 n.º 1, 2, art. 36 n.º 1, 4, art. 37 n.º 1, 2 b)–e), 3–5 (commission composition: organisational),
art. 38 n.º 1, 3 a), c)–f), 4, 5, art. 40 n.º 2 (temporary restriction left to the authorities: a `Bool` input),
art. 43 n.º 3, art. 48 n.º 1, 2.
-/

namespace Law.Acts.RCM_103_2005.P013

open Law

/-! ## Calendar helpers -/

/-- Same day `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years later (last day of the month if missing). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 4 — definitions with a number -/

/-- Exposure of a coastal stretch (art. 4 ooo), ppp)). -/
inductive Exposure | waveExposed | lagoonEstuarine
  deriving DecidableEq, Repr

/-- Source: RCM 103/2005 [decreto] art. 4 ooo) (vigor 2016-10-24). LMPMAVE reference level in cm above ZH:
+5,5 ZH under direct wave action, +4 ZH in lagoon/estuarine areas (local variation not modelled). -/
def lmpmave : Exposure → Nat
  | .waveExposed => 550
  | .lagoonEstuarine => 400

/-- Source: RCM 103/2005 [decreto] art. 4 ppp) (vigor 2016-10-24). LMPMPB reference level in cm above ZH:
+3,6 ZH on gently sloping wave-exposed beaches (may be higher on steeper ones: `steepBonus`), +3 ZH in lagoons. -/
def lmpmpb (e : Exposure) (steepBonus : Nat := 0) : Nat :=
  match e with
  | .waveExposed => 360 + steepBonus
  | .lagoonEstuarine => 300

/-- The mean bathing-season high-tide line lies below the equinoctial spring high-tide line on gentle beaches
and in lagoons (and stays below on steeper beaches as long as the local excess is under 1,9 m). -/
theorem lmpmpb_below_lmpmave (e : Exposure) (b : Nat) (hb : b < 190) : lmpmpb e b < lmpmave e := by
  cases e <;> simp [lmpmpb, lmpmave] <;> omega

/-- Source: RCM 103/2005 [decreto] art. 4 qqq) (vigor 2016-10-24). The margem das águas do mar has width at least
50 m and extends further as far as the land has beach character: width in cm. -/
def seaMarginWidthCm (beachExtentCm : Nat) : Nat := max 5000 beachExtentCm

/-- Source: RCM 103/2005 [decreto] art. 4 hhhh) (vigor 2016-10-24). A sea point belongs to the plano de água
associado of a beach iff it lies alongshore within the beach's sand length and at most 300 m seaward of the low
spring-tide line. -/
def inAssociatedWaterPlane (alongshoreWithinBeach : Bool) (seawardOfLowTideCm : Nat) : Bool :=
  alongshoreWithinBeach && seawardOfLowTideCm ≤ 30000

/-- Source: RCM 103/2005 [decreto] art. 4 uuu) (vigor 2016-10-24). Coastal navigation: up to 6 miles from the
coast with land references (distance in tenths of a mile). -/
def isCoastalNavigation (distTenthsMile : Nat) (landReferences : Bool) : Bool :=
  landReferences && distTenthsMile ≤ 60

/-- Source: RCM 103/2005 [decreto] art. 4 i) (vigor 2016-10-24). A stretch may carry one cliff height when no
measured height differs from the mean by more than 10 % of the mean (heights in cm). -/
def homogeneousCliffStretch (mean : Nat) (heights : List Nat) : Bool :=
  heights.all fun h => 10 * (if h ≥ mean then h - mean else mean - h) ≤ mean

/-- Source: RCM 103/2005 [decreto] art. 4 xxx) (vigor 2016-10-24). A núcleo de equipamentos com apoio de praia
associado needs two or more equipments sharing the mandatory beach-support area. -/
def isEquipmentCluster (nEquipments : Nat) (shareSupportArea : Bool) : Bool :=
  shareSupportArea && nEquipments ≥ 2

/-- Source: RCM 103/2005 [decreto] art. 4 jjj) (vigor 2016-10-24). Construction index IC = construction area /
plot area; "IC ≤ k/100" checked without division as `100 * construction ≤ k * plot` (gross index: whole plot;
net index: plot minus public-equipment areas). -/
def indexWithin (constructionM2 plotM2 kHundredths : Nat) : Bool :=
  100 * constructionM2 ≤ kHundredths * plotM2

/-! ## Art. 11 — activities banned in the whole POOC area -/

/-- The acts listed in art. 11, with the facts their exceptions depend on. -/
inductive Act11
  | a_alterMorphologyOrCover (allowedByRegulation : Bool)
  | b_extractInertsForSale
  | c_useDredgedSand (forCoastalProtection : Bool)
  /-- borrowing sand from the submerged beach for nourishment; depth in cm below the (unspecified) datum -/
  | d_borrowSand (depthCm : Nat)
  | e_destroyNativeVegetation
  | e_introduceInvasiveSpecies
  | f_sealOrPolluteSand
  | g_polluteWater
  | h_tentsOrMobileEquipment (licensed : Bool)
  | i_vendingOrKiosk (inDomainioHidrico : Bool) (religiousCulturalSportsSite : Bool)
  | j_advertising (inUrbanPerimeter : Bool) (inBeachSupportProject : Bool)
  | l_landfill
  | m_effluentDischarge (adequatelyTreated : Bool)
  | n_wasteFacility
  | o_dumpOrScrapyard
  | p_constructionOrToxicDeposit
  | q_camping (designatedSite : Bool)
  | r_pollutingSports
  | s_motorVehicleOffRoad (onRoadOrMarkedParking : Bool) (emergencySafetyOrCoastService : Bool)
  | t_tinAntifouling

/-- Source: RCM 103/2005 [decreto] art. 11 (vigor 1900-01-01). Whether an act is banned in the POOC area. -/
def prohibited11 : Act11 → Bool
  | .a_alterMorphologyOrCover allowed => !allowed
  | .b_extractInertsForSale => true
  | .c_useDredgedSand coastal => !coastal
  | .d_borrowSand depth => depth ≤ 1500
  | .e_destroyNativeVegetation => true
  | .e_introduceInvasiveSpecies => true
  | .f_sealOrPolluteSand => true
  | .g_polluteWater => true
  | .h_tentsOrMobileEquipment licensed => !licensed
  | .i_vendingOrKiosk inDH site => inDH && !site
  | .j_advertising urban project => !(urban || project)
  | .l_landfill => true
  | .m_effluentDischarge treated => !treated
  | .n_wasteFacility => true
  | .o_dumpOrScrapyard => true
  | .p_constructionOrToxicDeposit => true
  | .q_camping site => !site
  | .r_pollutingSports => true
  | .s_motorVehicleOffRoad onRoad service => !(onRoad || service)
  | .t_tinAntifouling => true

/-! ## Art. 40 — zona marítima de protecção -/

/-- Source: RCM 103/2005 [decreto] art. 40 n.º 1 (vigor 1900-01-01). A sea point is in the maritime protection zone
iff it lies seaward of the LMBMAV and not deeper than the 30 m bathymetric line (depth in cm below ZH). -/
def inMaritimeProtectionZone (seawardOfLMBMAV : Bool) (depthBelowZHCm : Nat) : Bool :=
  seawardOfLMBMAV && depthBelowZHCm ≤ 3000

/-- Source: RCM 103/2005 [decreto] art. 40 n.º 2, 3 (vigor 1900-01-01). Use of the zone is barred if the
authorities have temporarily barred it (n.º 2); sand borrowing for beach nourishment is barred down to −15 ZH
(n.º 3). -/
def art40Barred (temporarilyBarred : Bool) (sandBorrowing : Bool) (depthBelowZHCm : Nat) : Bool :=
  temporarilyBarred || (sandBorrowing && depthBelowZHCm ≤ 1500)

/-- Art. 11 d) is contained in art. 40 n.º 3: whatever datum (at or above ZH) "15 m de profundidade" is measured
from, a borrow site banned by art. 11 d) is also banned by art. 40 n.º 3 (depth below the datum = depth below ZH
+ height of the datum above ZH). -/
theorem art11d_within_art40 (datumAboveZH depthBelowZH : Nat)
    (h : prohibited11 (.d_borrowSand (depthBelowZH + datumAboveZH)) = true) :
    art40Barred false true depthBelowZH = true := by
  simp [prohibited11, art40Barred] at *
  omega

/-- The two bans differ when the datum is above ZH: with mean sea level 2 m above ZH (art. 4 ddddd)) as datum, a
site 12 m below ZH (14 m below MSL) is banned by both, but a site 14 m below ZH (16 m below MSL) only by
art. 40. -/
theorem art40_strictly_wider :
    prohibited11 (.d_borrowSand (1200 + 200)) = true ∧ art40Barred false true 1200 = true ∧
    prohibited11 (.d_borrowSand (1400 + 200)) = false ∧ art40Barred false true 1400 = true := by decide

/-! ## Art. 26 — espaço lagunar -/

inductive LagoonZone | mainChannel | secondaryChannel | restOfLagoon
  deriving DecidableEq, Repr

inductive Craft
  | localFishing | coastalFishing | nurserySupport | recreationalMotor | recreationalNonMotor
  | maritimeTourism | inspection | emergency | shipyardAccess | other
  deriving DecidableEq, Repr

/-- A navigation event in the lagoon. -/
structure Voyage where
  zone : LagoonZone
  craft : Craft
  lengthCm : Nat
  /-- speed in tenths of a knot -/
  speed : Nat
  outsidePortJurisdiction : Bool
  /-- motonáutica activity (n.º 3 b)) -/
  motonautica : Bool
  /-- n.º 7 a): otherwise authorized by the competent entities or deemed compatible -/
  authorizedOrCompatible : Bool

def Voyage.exempt (v : Voyage) : Bool := v.craft == .inspection || v.craft == .emergency

/-- Source: RCM 103/2005 [decreto] art. 26 n.º 5 a), 6 a), 7 b) (vigor 1900-01-01). Speed limit (tenths of a
knot) and whether it is strict: main 15 kn (≤), secondary < 5 kn, rest ≤ 3 kn; none for inspection/emergency. -/
def speedOk (v : Voyage) : Bool :=
  v.exempt ||
  match v.zone with
  | .mainChannel => v.speed ≤ 150
  | .secondaryChannel => v.speed < 50
  | .restOfLagoon => v.speed ≤ 30

/-- Source: RCM 103/2005 [decreto] art. 26 n.º 3, 6 a), 7 a) (vigor 1900-01-01). Whether the craft may be in the
zone at all: outside port jurisdiction no motonáutica and motorised recreation / maritime tourism only in marked
channels (n.º 3); secondary channels only craft up to 9 m, except coastal fishing vessels (n.º 6 a), reading);
rest of the lagoon only the listed craft or authorized/compatible ones (n.º 7 a)). -/
def accessOk (v : Voyage) : Bool :=
  let n3 := !v.outsidePortJurisdiction ||
    (!v.motonautica &&
      (v.zone != .restOfLagoon || !(v.craft == .recreationalMotor || v.craft == .maritimeTourism)))
  let zoneRule := match v.zone with
    | .mainChannel => true
    | .secondaryChannel => v.exempt || v.craft == .coastalFishing || v.lengthCm ≤ 900
    | .restOfLagoon =>
      v.authorizedOrCompatible ||
      v.craft == .localFishing || v.craft == .nurserySupport || v.craft == .recreationalNonMotor ||
      v.craft == .inspection || v.craft == .emergency || v.craft == .shipyardAccess
  n3 && zoneRule

/-- Source: RCM 103/2005 [decreto] art. 26 n.º 3, 5, 6, 7 (vigor 1900-01-01). A voyage is lawful under art. 26. -/
def lawfulVoyage (v : Voyage) : Bool := accessOk v && speedOk v

/-- Speed limits are nested: any speed lawful in the rest of the lagoon is lawful in a secondary channel, and any
speed lawful there is lawful in a main channel. -/
theorem art26_speed_limits_nested (s : Nat) :
    (s ≤ 30 → s < 50) ∧ (s < 50 → s ≤ 150) := by omega

/-- Without authorization, motorised recreation never lawfully enters the rest of the lagoon, inside or outside
port jurisdiction (n.º 7 a) does not depend on n.º 3). -/
theorem art26_motor_recreation_kept_in_channels (v : Voyage)
    (hz : v.zone = .restOfLagoon) (hc : v.craft = .recreationalMotor) (ha : v.authorizedOrCompatible = false) :
    lawfulVoyage v = false := by
  simp [lawfulVoyage, accessOk, hz, hc, ha]

/-- Kinds of dredging work (n.º 5 b), 6 b), 9). -/
structure Dredging where
  zone : LagoonZone
  maintenance : Bool
  firstEstablishment : Bool
  /-- n.º 5 b): PNRF approved the annual dredging plan beforehand; n.º 6 b): PNRF approved beforehand -/
  pnrfApproved : Bool
  justified : Bool
  sedimentAnalyses : Bool
  impactStudiesOrEIA : Bool
  /-- all dredged sand goes to coastal protection (n.º 9 a)) -/
  sandToCoastalProtection : Bool
  /-- deposits of dredged material or fill in the lagoon (n.º 9 b)) -/
  depositInLagoon : Bool

/-- Source: RCM 103/2005 [decreto] art. 26 n.º 5 b), 6 b), 9 (vigor 1900-01-01). Dredging is lawful iff it is
first-establishment or maintenance, justified with sediment analyses and impact studies (or EIA), sand goes to
coastal protection, nothing is deposited in the lagoon, and, in a main or secondary channel, maintenance dredging
has prior PNRF approval. -/
def dredgingOk (d : Dredging) : Bool :=
  (d.maintenance || d.firstEstablishment) && d.justified && d.sedimentAnalyses && d.impactStudiesOrEIA &&
  d.sandToCoastalProtection && !d.depositInLagoon &&
  (match d.zone with
   | .mainChannel | .secondaryChannel => !d.maintenance || d.pnrfApproved
   | .restOfLagoon => true)

/-- Source: RCM 103/2005 [decreto] art. 26 n.º 8 (vigor 1900-01-01). Non aedificandi: only constructions
essential to exploiting the directly associated resources, duly licensed. -/
def lagoonConstructionOk (essentialForResourceUse licensed : Bool) : Bool :=
  essentialForResourceUse && licensed

/-! ## Art. 34 — espaços florestais de protecção -/

inductive Use | housing | ruralTourism | publicEquipment | agriSupport | agriCultural | other
  deriving DecidableEq, Repr

/-- An extension of an existing building. -/
structure Extension where
  use : Use
  /-- existing impermeabilized area (m²) and its increase (m²) -/
  imperm : Nat
  impermIncrease : Nat
  /-- gross construction area after the extension (m²) -/
  abcAfter : Nat
  heightIncrease : Bool
  floorsIncrease : Bool
  approved : Bool

/-- Source: RCM 103/2005 [decreto] art. 34 n.º 5, 6 (vigor 1900-01-01). Extension of an existing building in
protection forest: allowed for housing, rural tourism and public-interest equipment with approval (n.º 5); for
housing and equipment, at most +15 % impermeabilized area, total ABC ≤ 150 m², no higher cércea (n.º 6). -/
def art34ExtensionOk (e : Extension) : Bool :=
  e.approved &&
  match e.use with
  | .housing | .publicEquipment =>
      100 * e.impermIncrease ≤ 15 * e.imperm && e.abcAfter ≤ 150 && !e.heightIncrease
  | .ruralTourism => true
  | _ => false

/-- Finding that depends on the reading: if art. 34 n.º 6 only limits the extensions that it names,
a rural-tourism building in protection forest can be extended with no limit in figures, while the
very same extension of a dwelling is refused. If n.º 6 were the full list of the extensions
admitted, rural tourism would have none. -/
theorem art34_n6_refuses_housing_not_tourism :
    let e : Extension := ⟨.ruralTourism, 100, 10000, 10100, true, true, true⟩
    art34ExtensionOk e = true ∧ art34ExtensionOk { e with use := .housing } = false := by decide

/-- A new public environmental equipment in protection forest (n.º 7, 8). -/
structure ForestEquipment where
  plotM2 : Nat
  abcM2 : Nat
  heightCm : Nat
  /-- water tanks or justified special installations are exempt from the height cap -/
  specialInstallation : Bool
  floors : Nat
  /-- access, water, sewage and power ensured by an autonomous system where no public network exists -/
  servicesEnsured : Bool

/-- Source: RCM 103/2005 [decreto] art. 34 n.º 3 a), 7, 8 (vigor 1900-01-01). New buildings are banned in
protection forest except public environmental equipment meeting: services ensured, height ≤ 6,5 m (unless special
installation), ≤ 2 floors, gross index ≤ 0,03, ABC ≤ 150 m². -/
def art34NewBuildingOk (environmentalPublicEquipment : Bool) (f : ForestEquipment) : Bool :=
  environmentalPublicEquipment && f.servicesEnsured &&
  (f.specialInstallation || f.heightCm ≤ 650) && f.floors ≤ 2 &&
  indexWithin f.abcM2 f.plotM2 3 && f.abcM2 ≤ 150

/-- Source: RCM 103/2005 [decreto] art. 34 n.º 3 b), c) (vigor 1900-01-01). Opening a new path is banned unless
strictly needed for forestry, nature trails or access to public environmental equipment, with approval; improving
an existing one is banned on the same terms, which also admit housing and rural tourism access. -/
def art34PathOk (improveExisting forForestryTrailOrEquipment forHousingOrTourism approved : Bool) : Bool :=
  approved && (forForestryTrailOrEquipment || (improveExisting && forHousingOrTourism))

/-- Source: RCM 103/2005 [decreto] art. 34 n.º 3 d), e) (vigor 1900-01-01). Further bans: new eucalyptus or other
fast-growing short-rotation stands; cutting native vegetation beyond the forest-management plan. -/
def art34OtherBanned (newFastGrowingStand cutBeyondPlan : Bool) : Bool :=
  newFastGrowingStand || cutBeyondPlan

/-- In art. 34 n.º 8 (no minimum plot) the index binds below 5000 m²: a 4000 m² plot allows only 120 m². -/
theorem art34_index_binds_below_5000 :
    art34NewBuildingOk true ⟨4000, 150, 600, false, 2, true⟩ = false ∧
    art34NewBuildingOk true ⟨4000, 120, 600, false, 2, true⟩ = true ∧
    art34NewBuildingOk true ⟨5000, 150, 600, false, 2, true⟩ = true := by decide

/-! ## Art. 35 — espaços agrícolas -/

/-- A new construction in an agricultural space. -/
structure AgriBuilding where
  inHydroAgri : Bool
  inRAN : Bool
  use : Use
  noAlternativeOutsidePOOC : Bool
  plotLegallyConstituted : Bool
  plotM2 : Nat
  abcM2 : Nat
  heightCm : Nat
  /-- silos, water tanks or justified special installations are exempt from the height cap -/
  specialInstallation : Bool
  floors : Nat
  servicesEnsured : Bool

/-- Source: RCM 103/2005 [decreto] art. 35 n.º 3 a), 5, 6 (vigor 1900-01-01). New constructions are banned in the
Sotavento hydro-agricultural area unless for agricultural support or agri-linked cultural/pedagogical initiatives
with no alternative outside the POOC, on a legal plot of at least the RAN minimum unit (in RAN) or 5000 m²
(outside), services ensured, height ≤ 3 m (except silos etc.), one floor, gross index ≤ 0,03, ABC ≤ 150 m².
Outside the hydro-agricultural area art. 35 bans nothing (literal scope). -/
def art35NewBuildingOk (minCultureUnitRAN : Nat) (b : AgriBuilding) : Bool :=
  !b.inHydroAgri ||
  ((b.use == .agriSupport || b.use == .agriCultural) && b.noAlternativeOutsidePOOC &&
   b.plotLegallyConstituted && b.plotM2 ≥ (if b.inRAN then minCultureUnitRAN else 5000) &&
   b.servicesEnsured && (b.specialInstallation || b.heightCm ≤ 300) && b.floors ≤ 1 &&
   indexWithin b.abcM2 b.plotM2 3 && b.abcM2 ≤ 150)

/-- Outside RAN, the minimum plot already allows 150 m² under the index, so only the 150 m² cap decides. -/
theorem art35_index_redundant_outside_RAN (plot abc : Nat) (hp : plot ≥ 5000) (ha : abc ≤ 150) :
    indexWithin abc plot 3 = true := by
  simp [indexWithin]; omega

/-- Source: RCM 103/2005 [decreto] art. 35 n.º 3 b), c), 4 (vigor 1900-01-01). In the hydro-agricultural area:
changes of dominant land use and permanent greenhouses are banned (n.º 3); relief-altering farming, tree felling,
drainage, and opening/widening accesses (unless strictly needed for agro-forestry or nature trails, approved,
with permeable materials) are conditioned (n.º 4). -/
inductive AgriActOutcome | banned | conditioned | free
  deriving DecidableEq, Repr

inductive AgriAct
  | landUseChange | permanentGreenhouse | reliefAlterOrFellingOrDrainage
  | openOrWidenAccess (agroForestryOrTrail approved permeable : Bool)
  deriving DecidableEq, Repr

/-- Source: RCM 103/2005 [decreto] art. 35 n.º 3 b), c), 4 (vigor 1900-01-01). Outcome of an act in the
Sotavento hydro-agricultural area (outside it art. 35 n.º 3–4 do not apply). -/
def art35Act (inHydroAgri : Bool) : AgriAct → AgriActOutcome
  | a => if !inHydroAgri then .free else
    match a with
    | .landUseChange | .permanentGreenhouse => .banned
    | .reliefAlterOrFellingOrDrainage => .conditioned
    | .openOrWidenAccess af ap pm => if af && ap && pm then .free else .conditioned

/-- Source: RCM 103/2005 [decreto] art. 35 n.º 7, 8 (vigor 1900-01-01). Works on existing licensed buildings:
reconstruction, conservation, remodelling only for housing, rural tourism, agricultural support or agri-linked
cultural use (n.º 7); extensions for those uses except rural tourism, up to +15 % impermeabilized area, total ABC
≤ 150 m², no extra floors (n.º 8). -/
def art35ExtensionOk (e : Extension) : Bool :=
  (e.use == .housing || e.use == .agriSupport || e.use == .agriCultural) &&
  100 * e.impermIncrease ≤ 15 * e.imperm && e.abcAfter ≤ 150 && !e.floorsIncrease

/-- In agricultural spaces a rural-tourism building can never be extended (contrast art. 34 n.º 5,
which names the extension of rural-tourism buildings). -/
theorem art35_tourism_never_extends (e : Extension) (h : e.use = .ruralTourism) :
    art35ExtensionOk e = false := by
  simp [art35ExtensionOk, h]

/-- Source: RCM 103/2005 [decreto] art. 35 n.º 9 (vigor 1900-01-01). In agricultural spaces within UOP2 of the
Olhão PDM, hotels associated with a sports equipment are allowed up to 15000 m² total construction and 3 floors. -/
def art35HotelOk (inUOP2Olhao withSportsEquipment : Bool) (totalM2 floors : Nat) : Bool :=
  inUOP2Olhao && withSportsEquipment && totalM2 ≤ 15000 && floors ≤ 3

/-! ## Art. 36 — aquaculture -/

/-- Source: RCM 103/2005 [decreto] art. 36 n.º 2, 3 (vigor 1900-01-01). Supplementary feeding requires an
authorized unit in a mapped area with intake tank, effluent-treatment tank, independent production tanks, correct
pumping, and an internal monitoring plan. -/
def supplementaryFeedOk (authorizedMappedUnit intakeTank effluentTank independentTanks pumpingOk
    monitoringPlan : Bool) : Bool :=
  authorizedMappedUnit && intakeTank && effluentTank && independentTanks && pumpingOk && monitoringPlan

/-- Source: RCM 103/2005 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Antibiotics only as prophylaxis, on
veterinary prescription, with monitoring by the competent services. -/
def antibioticsOk (prophylactic vetPrescription monitored : Bool) : Bool :=
  prophylactic && vetPrescription && monitored

/-- Source: RCM 103/2005 [decreto] art. 36 n.º 6 (vigor 1900-01-01). Therapeutic chemicals in areas draining to
the lagoon must be notified to PNRF at least 24 h before use (times in hours), stating products, quantities and
reasons. -/
def chemicalNoticeOk (drainsToLagoon : Bool) (noticeHour useHour : Nat) (detailsGiven : Bool) : Bool :=
  !drainsToLagoon || (noticeHour + 24 ≤ useHour && detailsGiven)

/-- Source: RCM 103/2005 [decreto] art. 36 n.º 7 (vigor 1900-01-01). Predator control only by selective methods
with prior PNRF authorization; an accident with protected species is reported within 48 h. -/
def predatorControlOk (selective priorAuthorization : Bool) (accident : Bool) (accidentHour reportHour : Nat) :
    Bool :=
  selective && priorAuthorization && (!accident || (accidentHour ≤ reportHour && reportHour ≤ accidentHour + 48))

/-! ## Art. 37 — espaços edificados a renaturalizar -/

/-- Source: RCM 103/2005 [decreto] art. 37 n.º 2 a) (vigor 1900-01-01). The survey of all existing occupations is
due within one year of the approval of the diploma (approval date is an input). -/
def surveyDeadline (approval : Date) : Date := addYears approval 1

/-- Source: RCM 103/2005 [decreto] art. 37 n.º 2 a) (vigor 1900-01-01). The survey is timely iff done on or before
the deadline. -/
def surveyTimely (approval done : Date) : Bool := decide (done ≤ surveyDeadline approval)

/-- Source: RCM 103/2005 [decreto] art. 37 n.º 6 (vigor 1900-01-01). In spaces to be renaturalized all building
works are banned. -/
def art37WorkAllowed (isBuildingWork : Bool) : Bool := !isBuildingWork

/-! ## Art. 38 — espaços edificados a reestruturar -/

/-- Publication of RCM 103/2005 (DR n.º 121/2005, Série I-B, 2005-06-27), as given in the DB header. -/
def publication : Date := ⟨2005, 6, 27⟩

/-- Source: RCM 103/2005 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Intervention projects must start within
three months and be finished within three years of publication of the Regulamento. -/
def projectTimely (started finished : Date) : Bool :=
  decide (started ≤ addMonths publication 3) && decide (finished ≤ addYears publication 3)

theorem art38_deadlines :
    addMonths publication 3 = ⟨2005, 9, 27⟩ ∧ addYears publication 3 = ⟨2008, 6, 27⟩ := by decide

/-- Source: RCM 103/2005 [decreto] art. 38 n.º 3 b), 6 (vigor 1900-01-01). New construction or extension is banned
except rehousing actions of the Regulamento; constructions under the recovery plan have a single floor. -/
def art38ConstructionOk (newOrExtension rehousing : Bool) (inRecoveryPlan : Bool) (floors : Nat) : Bool :=
  (!newOrExtension || rehousing) && (!inRecoveryPlan || floors ≤ 1)

/-! ## Art. 43 — cliff-coast protection bands -/

/-- Source: RCM 103/2005 [decreto] art. 43 n.º 1, 2 (vigor 1900-01-01). The erosion-absorbing band extends 140 m
landward of the cliff crest (sized for at least 50 years of erosion); distance in cm landward from the crest. -/
def inErosionBand (landwardOfCrestCm : Nat) : Bool := landwardOfCrestCm ≤ 14000

/-- Source: RCM 103/2005 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Sub-bands: outer protection on the upper
beach (seaward), and landward bands of banned and of light occupation. -/
inductive CliffBand | outerUpperBeach | occupationBanned | lightOccupation
  deriving DecidableEq, Repr

/-- Source: RCM 103/2005 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Seaward vs landward position of each sub-band. -/
def CliffBand.seaward : CliffBand → Bool
  | .outerUpperBeach => true
  | _ => false

/-! ## Art. 48 — tidal-inlet migration bands -/

/-- Source: RCM 103/2005 [decreto] art. 48 n.º 3 (vigor 1900-01-01). No construction or installation except
removable, seasonal beach supports, during the bathing season, as provided in the beach plans. -/
def art48InstallationOk (removableSeasonalBeachSupport inBathingSeason inBeachPlan : Bool) : Bool :=
  removableSeasonalBeachSupport && inBathingSeason && inBeachPlan

end Law.Acts.RCM_103_2005.P013
