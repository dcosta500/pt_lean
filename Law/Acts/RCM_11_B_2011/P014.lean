import Law.Common
import Law.Prazos.Counting

/-!
# RCM 11-B/2011 (Plano de Ordenamento do Parque Natural do Sudoeste Alentejano e Costa Vicentina), batch 014

## Articles formalized
* art. 56: admissible tourist typologies (n.º 1), recognition as turismo de natureza only after classification (n.º 2),
  location of new construction (n.º 3), the ICNB opinion conditions for combined ventures (n.º 4) and for the other
  typologies (n.º 5), the general conditions of n.º 6, and the reconstruction / extension conditions in áreas de
  protecção parcial do tipo II (n.º 8) and complementar (n.º 9), with the 20 % bonus of n.º 10.
* art. 74: fishing up to one mile and in inland waters (n.º 2), lapse of the special licence (n.º 3), fleet renewal
  (n.º 4), ban in non-maritime ribeiras (n.º 5), zoning of n.ºs 7-9.
* art. 84: binding opinions (n.º 2), the 40 working-day default term (n.º 3), tacit approval (n.º 4), dispensation after a
  favourable DIA (n.º 5), two-year lapse (n.º 6).
* art. 86: the three possible decisions of the working group (n.º 3) and its 90-day term (n.º 4).
* art. 87: transitional regime, n.ºs 1-8.

## Modelling choices and readings
* Areas are in m² (`Nat`), 1 ha = 10 000 m²; percentages are cross-multiplied (exact). Distances at sea are in
  thousandths of a nautical mile (`Nat`), depths in metres. Days are `Date.toDays` numbers.
* "Índice de construção 0,1 … aplica-se à área de concentração": construction area ≤ concentration area / 10.
* Art. 56 n.º 4 g): beds are split between parcels occupied only by hotels / hotéis rurais / pousadas (30 per ha) and the
  rest (20 per ha); each group is checked against its own parcels' area (`densityOk`).
* Art. 56 n.ºs 8-9 b) "não pode exceder as existências ou 3 m": main reading = the façade may reach the larger of the
  existing height and 3 m (`facadeOk`); the alternative "whichever is lower" is `facadeOkMin`;
  `facade_readings_differ`.
* Art. 56 n.ºs 8-9 c) "ampliação até 50 % da área existente, desde que não exceda os 150 m2": main reading = the
  resulting total construction area is capped (`areaOk`); the alternative where only the extension is capped is
  `areaOkExtension`. Under the main reading a building already above the cap cannot be extended at all
  (`total_reading_blocks_large_buildings`). Note, not a finding: the text is ambiguous, not contradictory.
* Art. 56 n.º 10 increases "o limite máximo da área de construção" (the 150 / 500 m² cap) by 20 %, not the 50 %.
* Art. 74 n.º 2: conditions a) and b) are cumulative ("às seguintes condições"). The one-mile boundary: n.º 2 applies the
  general regime "a partir de uma milha", n.º 9 c) "para além da 1 milha"; exactly 1 mile is treated as general regime.
* Art. 74 n.º 2 b) "actividade comprovada nos últimos 12 meses": a `Bool` input (the text does not say 12 months before
  what). Judgments (n.º 6 "adequada integração", "devidamente justificados", "abandono da actividade") are `Bool` inputs.
* Art. 84 n.º 3 "40 dias úteis": counted with `Law.Prazos.cpaEnd` (business days, end rolled to an open day);
  n.º 6 "dois anos": `Law.Prazos.addMonths` 24. Art. 86 n.º 4 "90 dias" has no "úteis": encoded with the same
  `cpaEnd` regime (administrative procedure); `calendar90` is the calendar-day alternative.
* Art. 87: the regulation's date of entry into force is not in the batch text (DB vigor is the 1900-01-01 placeholder),
  so it is a parameter `entry`.

## Notes (not findings)
* Art. 56 n.º 4 c) "até ao máximo de 10 ha" binds only for estates above 100 ha (`cap10ha_binds_only_above_100ha`); for
  n.º 5 the 5 ha cap binds above 50 ha.
* Art. 56: a combined venture (n.º 4) may reach 300 beds (`combined_beds_le_300`), a single venture at most 120 (n.º 5 g)).
* Art. 87 n.º 8 lets the thresholds of art. 56 n.º 4 b)-g) be derogated, but not the 70 ha minimum of a)
  (`derogation_keeps_70ha`), and art. 56 n.º 3 still confines new construction to áreas de protecção complementar do tipo
  II, so the derogation of n.º 4 b) only frees the 500 m distance. Redundant overlap, not a finding.
* Art. 87 n.º 8 expired on 2012-12-31 (`derogationOpen`).
* Art. 74 n.º 2 a) refers to an AFN professional licence for inland non-maritime waters while n.º 5 bans professional
  fishing in non-maritime ribeiras; ribeiras are a subset of inland waters, so there is no conflict.

## Findings
None.

## Left out
Art. 56 n.º 7 (preference for existing paths), art. 74 n.ºs 1, 6, 10 (aims, enabling portarias), art. 84 n.ºs 1 and 7
(non-preclusion, nullity), art. 86 n.ºs 1-2, 5 (request, composition, delegation).
-/

namespace Law.Acts.RCM_11_B_2011.P014

open Law Law.Prazos

def ha : Nat := 10000

/-! ## Art. 56 — tourist developments -/

/-- Tourist typologies (art. 56 n.º 1 a)-e)), plus everything else in the general regime. -/
inductive Typology
  | pousada | hotel (stars : Nat) | turismoHabitacao | campismo | hotelRural | casaCampo | agroTurismo | other
  deriving DecidableEq, Repr

/-- The alínea of art. 56 n.º 1 under which a typology falls (`none` = not admitted). -/
def alinea : Typology → Option Nat
  | .pousada => some 1
  | .hotel s => if 4 ≤ s then some 1 else none
  | .turismoHabitacao => some 2
  | .campismo => some 3
  | .hotelRural => some 4
  | .casaCampo | .agroTurismo => some 5
  | .other => none

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 1 (vigor 1900-01-01). Admissible typologies a)-e) (hotels only with
4 or more stars), and f) a justified combination under common administration with at most one unit per alínea. -/
def admissible (units : List Typology) (justified commonAdmin : Bool) : Bool :=
  match units with
  | [t] => (alinea t).isSome
  | _ =>
    let as := units.map alinea
    units.length ≥ 2 && as.all Option.isSome && (as.eraseDups.length == as.length)
      && justified && commonAdmin

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 2 (vigor 1900-01-01). Recognition as turismo de natureza must come
after the tourist classification (days). -/
def recognitionOrderOk (classification recognition : Nat) : Bool := classification < recognition

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 3 (vigor 1900-01-01). New tourist construction only outside the coastal
zone and in áreas de protecção complementar do tipo II. -/
def newConstructionSiteOk (coastal inAPC2 : Bool) : Bool := !coastal && inAPC2

/-- Site description used by the n.ºs 4-5 opinion conditions. -/
structure Site where
  estate : Nat            -- continuous area of the venture (al. a))
  inAPC : Nat             -- part of it in áreas de protecção complementar
  property : Nat          -- total area of the property (al. c))
  conc : Nat              -- área de concentração das edificações
  concInAPC2 : Bool
  distToAPT : Nat        -- metres to the nearest área de protecção total
  concContinuous : Bool  -- not polinucleada (al. d))
  construction : Nat
  floors : Nat

/-- Common conditions b)-f) of art. 56 n.ºs 4 and 5, with the concentration cap in m². -/
def commonOk (s : Site) (cap : Nat) : Bool :=
  s.concInAPC2 && 500 ≤ s.distToAPT
  && 10 * s.conc ≤ s.property && s.conc ≤ cap
  && s.concContinuous
  && 10 * s.construction ≤ s.conc
  && s.floors ≤ 2

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 4 g) (vigor 1900-01-01). At most 20 beds per ha of concentration area,
30 per ha in parcels occupied only by hotels, hotéis rurais and pousadas. -/
def densityOk (hotelArea otherArea hotelBeds otherBeds : Nat) : Bool :=
  hotelBeds * ha ≤ 30 * hotelArea && otherBeds * ha ≤ 20 * otherArea

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 4 a)-g) (vigor 1900-01-01). ICNB favourable opinion for a combined
venture (n.º 1 f)): 70 ha continuous with ≥ 80 % in APC, concentration ≤ 10 % of the property and ≤ 10 ha, plus b), d),
e), f) and the bed density of g). -/
def combinedOk (s : Site) (hotelArea hotelBeds otherBeds : Nat) : Bool :=
  70 * ha ≤ s.estate && 100 * s.inAPC ≥ 80 * s.estate
  && commonOk s (10 * ha)
  && hotelArea ≤ s.conc
  && densityOk hotelArea (s.conc - hotelArea) hotelBeds otherBeds

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 5 a)-g) (vigor 1900-01-01). ICNB favourable opinion for the other
typologies: 40 ha continuous with ≥ 80 % in APC, concentration ≤ 10 % and ≤ 5 ha, b), d), e), f), at most 120 beds. -/
def singleOk (s : Site) (beds : Nat) : Bool :=
  40 * ha ≤ s.estate && 100 * s.inAPC ≥ 80 * s.estate
  && commonOk s (5 * ha)
  && beds ≤ 120

/-- Energy classes. -/
inductive EnergyClass | aPlus | a | bOrWorse deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.º 6 a)-e) (vigor 1900-01-01). Extra conditions on any new tourist
construction: natural-values map at 1:2 000 (scale denominator ≤ 2000), landscape integration, energy class A+ or A,
biodiversity plan, visitor facilities. -/
def newConstructionExtraOk (mapScaleDenominator : Nat) (landscapeIntegrated : Bool) (ec : EnergyClass)
    (biodiversityPlan visitorFacilities : Bool) : Bool :=
  mapScaleDenominator ≤ 2000 && landscapeIntegrated && (ec == .aPlus || ec == .a)
  && biodiversityPlan && visitorFacilities

/-- Protection levels relevant to n.ºs 8-9. -/
inductive Zone | APT | APP1 | APP2 | APC deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.ºs 8 b), 9 b) (vigor 1900-01-01). Façade height limit (cm): 3 m in APP II,
3,5 m in APC. -/
def facadeLimit : Zone → Option Nat
  | .APP2 => some 300
  | .APC => some 350
  | _ => none

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.ºs 8 c), 9 c), 10 (vigor 1900-01-01). Construction-area cap (m²): 150 in
APP II, 500 in APC, +20 % for classified or representative buildings. -/
def areaCap (z : Zone) (classified : Bool) : Option Nat :=
  match z with
  | .APP2 => some (if classified then 180 else 150)
  | .APC => some (if classified then 600 else 500)
  | _ => none

/-- Main reading of b): not above the larger of existing height and the limit. -/
def facadeOk (lim existing new : Nat) : Bool := new ≤ max existing lim
/-- Alternative reading of b): not above the smaller. -/
def facadeOkMin (lim existing new : Nat) : Bool := new ≤ min existing lim

/-- Main reading of c): extension ≤ 50 % of existing and resulting total ≤ cap. -/
def areaOk (cap existing ext : Nat) : Bool := 2 * ext ≤ existing && existing + ext ≤ cap
/-- Alternative reading of c): extension ≤ 50 % of existing and extension ≤ cap. -/
def areaOkExtension (cap existing ext : Nat) : Bool := 2 * ext ≤ existing && ext ≤ cap

/-- Source: RCM 11-B/2011 [corpo] art. 56 n.ºs 8, 9, 10 (vigor 1900-01-01). ICNB favourable opinion on reconstruction,
extension or alteration of existing buildings for tourism in APP II / APC: one floor, façade, area (main readings). -/
def rehabOk (z : Zone) (classified : Bool) (floors existingH newH existingA ext : Nat) : Bool :=
  match facadeLimit z, areaCap z classified with
  | some h, some c => floors ≤ 1 && facadeOk h existingH newH && areaOk c existingA ext
  | _, _ => false

theorem combined_needs_70ha (s : Site) (a b c : Nat) (h : combinedOk s a b c = true) : 700000 ≤ s.estate := by
  simp [combinedOk, ha] at h; exact h.1.1.1.1

/-- The 10 ha cap of n.º 4 c) adds nothing on properties up to 100 ha. -/
theorem cap10ha_binds_only_above_100ha (prop conc : Nat) (hp : prop ≤ 100 * ha) (h : 10 * conc ≤ prop) :
    conc ≤ 10 * ha := by
  simp [ha] at *; omega

/-- A combined venture can hold at most 300 beds (30 per ha on at most 10 ha). -/
theorem combined_beds_le_300 (s : Site) (a hb ob : Nat) (h : combinedOk s a hb ob = true) : hb + ob ≤ 300 := by
  simp [combinedOk, commonOk, densityOk, ha] at h; omega

/-- ... and 300 is reached: 10 ha of hotel-only parcels. -/
theorem combined_300_reachable :
    combinedOk ⟨700000, 700000, 1000000, 100000, true, 500, true, 10000, 2⟩ 100000 300 0 = true := by decide

/-- Construction under n.ºs 4-5 is at most 1 ha (index 0,1 on ≤ 10 ha). -/
theorem combined_construction_le_1ha (s : Site) (a b c : Nat) (h : combinedOk s a b c = true) :
    s.construction ≤ ha := by
  simp [combinedOk, commonOk, ha] at h ⊢; omega

theorem facade_readings_differ : facadeOk 300 250 300 = true ∧ facadeOkMin 300 250 300 = false := by decide

/-- Under the total-cap reading a building already at or above the cap cannot grow; the extension-cap reading allows
it. -/
theorem total_reading_blocks_large_buildings (cap e x : Nat) (hc : cap ≤ e) (hx : 0 < x) : areaOk cap e x = false := by
  simp [areaOk]; omega

theorem area_readings_differ : areaOk 150 200 50 = false ∧ areaOkExtension 150 200 50 = true := by decide

/-- APC is never stricter than APP II for the same works. -/
theorem rehab_APP2_implies_APC (cl : Bool) (f eh nh ea x : Nat) (h : rehabOk .APP2 cl f eh nh ea x = true) :
    rehabOk .APC cl f eh nh ea x = true := by
  cases cl <;> simp [rehabOk, facadeLimit, areaCap, facadeOk, areaOk] at h ⊢ <;> omega

/-- No reconstruction opinion can be favourable outside APP II / APC under n.ºs 8-9. -/
theorem rehab_only_APP2_APC (z : Zone) (cl : Bool) (f eh nh ea x : Nat) (h : rehabOk z cl f eh nh ea x = true) :
    z = .APP2 ∨ z = .APC := by
  cases z <;> simp_all [rehabOk, facadeLimit]

/-! ## Art. 74 — commercial fishing -/

/-- Source: RCM 11-B/2011 [corpo] art. 74 n.º 2 (vigor 1900-01-01). Fishing up to one mile from the coast or in
inland waters: a) licensed for the park with a DGPA special licence (maritime) or AFN professional licence (inland
non-maritime), and b) local / coastal vessel registered at Sines, Lagos or Sagres, licensed in 2010 with proven
activity in the last 12 months, or a replacement of the same owner. Beyond one mile the general regime applies. -/
def nearshoreAllowed (distance : Nat) (inlandWaters : Bool)
    (parkLicence specialOrAFNLicence : Bool)
    (registeredSinesLagosSagres : Bool) (licensedIn : Nat) (activity12m replacementSameOwner : Bool) : Bool :=
  if 1000 ≤ distance && !inlandWaters then true
  else (parkLicence && specialOrAFNLicence)
    && (registeredSinesLagosSagres && ((licensedIn == 2010 && activity12m) || replacementSameOwner))

/-- Source: RCM 11-B/2011 [corpo] art. 74 n.º 3 (vigor 1900-01-01). The special licence lapses on abandonment of the
activity, unless transferred to a resident of a park municipality or a direct descendant of the owner. -/
def licenceLapses (abandoned transferredToResident transferredToDescendant : Bool) : Bool :=
  abandoned && !(transferredToResident || transferredToDescendant)

/-- Source: RCM 11-B/2011 [corpo] art. 74 n.º 4 (vigor 1900-01-01). Replacement of a licensed vessel by one of the
same size, against withdrawal of the old one. -/
def replacementOk (oldSize newSize : Nat) (oldWithdrawn : Bool) : Bool := oldSize == newSize && oldWithdrawn

/-- Fishing gears / activities relevant to n.ºs 7-9. -/
inductive Gear | cana | linhaMao | cerco | palangreFundo | percebeArribas | otherGear deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 74 n.ºs 5, 7, 8, 9 (vigor 1900-01-01). Zoning of commercial / professional
fishing: banned in non-maritime ribeiras (n.º 5); banned in APT and APP I except percebe on the cliffs (n.º 7); only
rod and hand line in APP II unless the Mira estuary regulation provides otherwise (n.º 8); in APC, coastal vessels may
use purse seine only from 1/4 mile and deeper than 20 m, bottom longline only from 1/2 mile (n.º 9 a)-b)). -/
def zoneAllows (z : Zone) (nonMaritimeRibeira miraRegulationAllows coastalVessel : Bool) (g : Gear)
    (distance : Nat) (depth : Nat) : Bool :=
  if nonMaritimeRibeira then false else
  match z with
  | .APT | .APP1 => g == .percebeArribas
  | .APP2 => g == .cana || g == .linhaMao || miraRegulationAllows
  | .APC =>
    if coastalVessel && distance < 1000 then
      match g with
      | .cerco => 250 ≤ distance && 20 < depth
      | .palangreFundo => 500 ≤ distance
      | _ => true
    else true

theorem cerco_APC_needs_quarter_mile (d dep : Nat) (hd : d < 1000)
    (h : zoneAllows .APC false false true .cerco d dep = true) : 250 ≤ d ∧ 20 < dep := by
  simp [zoneAllows, hd] at h; omega

theorem APT_only_percebe (r m cv : Bool) (g : Gear) (d dep : Nat) (h : zoneAllows .APT r m cv g d dep = true) :
    g = .percebeArribas := by
  cases r <;> simp_all [zoneAllows]

/-! ## Art. 84 — authorisations and opinions -/

/-- Source: RCM 11-B/2011 [corpo] art. 84 n.º 3 (vigor 1900-01-01). Default term for ICNB authorisations and opinions:
40 working days from the request (day numbers). -/
def icnbDeadline (C : Cal) (request : Nat) (specialTerm : Option Nat) : Nat :=
  cpaEnd C false request (specialTerm.getD 40)

/-- Outcome of an ICNB opinion. -/
inductive Opinion | favourable | unfavourable | dispensed deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 84 n.ºs 2, 4, 5 (vigor 1900-01-01). Effective ICNB position: dispensed when the
act is under AIA and a favourable (or conditionally favourable, express or tacit) DIA was issued (n.º 5); otherwise the
express answer given by the deadline, which binds (n.º 2); silence by the deadline counts as favourable (n.º 4). -/
def effectiveOpinion (C : Cal) (request : Nat) (specialTerm : Option Nat) (favourableDIA : Bool)
    (answer : Option (Nat × Bool)) : Opinion :=
  if favourableDIA then .dispensed else
  match answer with
  | some (day, fav) => if day ≤ icnbDeadline C request specialTerm then (if fav then .favourable else .unfavourable)
                       else .favourable
  | none => .favourable

/-- Source: RCM 11-B/2011 [corpo] art. 84 n.º 6 (vigor 1900-01-01). ICNB authorisations and opinions lapse two years
after issue: valid on dates strictly before issue + 24 months. -/
def stillValid (issued onDate : Date) : Bool := decide (onDate < addMonths issued 24)

/-- A late refusal does not count: silence or a late answer gives a favourable opinion. -/
theorem late_refusal_is_favourable (C : Cal) (r day : Nat) (st : Option Nat) (h : icnbDeadline C r st < day) :
    effectiveOpinion C r st false (some (day, false)) = .favourable := by
  simp [effectiveOpinion]; omega

theorem unfavourable_needs_timely_answer (C : Cal) (r : Nat) (st : Option Nat) (dia : Bool) (a : Option (Nat × Bool))
    (h : effectiveOpinion C r st dia a = .unfavourable) :
    ∃ day, a = some (day, false) ∧ day ≤ icnbDeadline C r st := by
  unfold effectiveOpinion at h
  cases dia <;> simp at h
  rcases a with _ | ⟨day, fav⟩ <;> simp at h
  by_cases hd : day ≤ icnbDeadline C r st <;> cases fav <;> simp_all

/-- The 40 working days always take at least 40 calendar days (and so more than eight weeks of five days). -/
theorem icnbDeadline_ge (C : Cal) (r : Nat) : r + 40 ≤ icnbDeadline C r none := by
  unfold icnbDeadline cpaEnd
  have h1 := addC_ge C.biz r 40
  have h2 := firstFrom_ge C.opn W (addC C.biz r 40)
  simp [roll] at *; omega

/-! ## Art. 86 — working group on legality of buildings -/

/-- Source: RCM 11-B/2011 [corpo] art. 86 n.º 3 (vigor 1900-01-01). The group's decision: confirms legality, does not
confirm it, or confirms it partially. -/
inductive LegalityDecision | confirms | doesNotConfirm | partiallyConfirms deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 86 n.º 4 (vigor 1900-01-01). Decision due within 90 days of the start of the
group's work (CPA counting, see header). -/
def groupDeadline (C : Cal) (start : Nat) : Nat := cpaEnd C false start 90

/-- Calendar-day alternative reading of art. 86 n.º 4. -/
def calendar90 (start : Nat) : Nat := start + 90

theorem group_cpa_not_earlier (C : Cal) (s : Nat) : calendar90 s ≤ groupDeadline C s := by
  unfold groupDeadline calendar90 cpaEnd
  have h1 := addC_ge C.biz s 90
  have h2 := firstFrom_ge C.opn W (addC C.biz s 90)
  simp [roll] at *; omega

/-! ## Art. 87 — transitional regime -/

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.º 1 (vigor 1900-01-01). The hunting ban in non-ordered hunting land
(art. 8 s)) applies from the first hunting season starting after entry into force. -/
def huntingBanApplies (entry seasonStart : Nat) (seasonIsFirstAfterEntry laterSeason : Bool) : Bool :=
  entry < seasonStart && (seasonIsFirstAfterEntry || laterSeason)

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.ºs 2-3 (vigor 1900-01-01). Pre-existing wind shelters and greenhouses are
kept; greenhouses may not be enlarged except in the Mira irrigation perimeter. -/
def greenhouseEnlargementOk (existedAtEntry inMiraPerimeter : Bool) : Bool := !existedAtEntry || inMiraPerimeter

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.ºs 4-5 (vigor 1900-01-01). Landless intensive livestock farms existing at
entry into force must comply within five years; investments with a useful life above one year already installed adapt
only when altered or reinstalled. -/
def livestockMustComply (entry today : Date) (longLivedInvestment alteredOrReinstalled : Bool) : Bool :=
  if longLivedInvestment then alteredOrReinstalled
  else decide (addMonths entry 60 ≤ today)

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.º 6 (vigor 1900-01-01). Commercial fishing licences in force at entry
remain valid in the park until the next annual renewal. -/
def oldLicenceValid (issuedBeforeEntry renewedSinceEntry : Bool) : Bool := issuedBeforeEntry && !renewedSinceEntry

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.º 7 (vigor 1900-01-01). Art. 76 n.º 3 b)-c) does not apply to marine
culture establishments existing at the POPNSACV's entry into force in APP / APC, for species already farmed. -/
def art76_3bc_applies (existing inAPPorAPC speciesFarmed : Bool) : Bool := !(existing && inAPPorAPC && speciesFarmed)

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.º 8 (vigor 1900-01-01). Until 2012-12-31, exceptionally. -/
def derogationOpen (decisionDate : Date) : Bool := decide (decisionDate ≤ ⟨2012, 12, 31⟩)

/-- Source: RCM 11-B/2011 [corpo] art. 87 n.º 8 (vigor 1900-01-01). Derogation of art. 56 n.º 4 b)-g): exceptional
case, by 2012-12-31, venture on a tourist specific-intervention area of the 1995 plan's management map not covered by
one of this plan, outside the coastal zone, after environmental impact assessment. -/
def derogationAllowed (decisionDate : Date) (exceptional onOldTouristArea coveredByNewArea coastal aiaDone : Bool) :
    Bool :=
  exceptional && derogationOpen decisionDate && onOldTouristArea && !coveredByNewArea && !coastal && aiaDone

/-- The art. 56 n.º 4 test with the art. 87 n.º 8 derogation: only al. a) remains. -/
def combinedOkWithDerogation (s : Site) (a hb ob : Nat) (derog : Bool) : Bool :=
  if derog then 70 * ha ≤ s.estate && 100 * s.inAPC ≥ 80 * s.estate else combinedOk s a hb ob

theorem derogation_keeps_70ha (s : Site) (a hb ob : Nat) (d : Bool) (h : combinedOkWithDerogation s a hb ob d = true) :
    700000 ≤ s.estate := by
  cases d
  · exact combined_needs_70ha s a hb ob (by simpa [combinedOkWithDerogation] using h)
  · simp [combinedOkWithDerogation, ha] at h; omega

theorem derogation_expired (d : Date) (e c1 c2 c3 c4 : Bool) (h : (⟨2013, 1, 1⟩ : Date) ≤ d) :
    derogationAllowed d e c1 c2 c3 c4 = false := by
  have hk : (⟨2013, 1, 1⟩ : Date).key ≤ d.key := h
  have hn : ¬ (d ≤ (⟨2012, 12, 31⟩ : Date)) := by
    show ¬ (d.key ≤ (⟨2012, 12, 31⟩ : Date).key)
    simp [Date.key] at *; omega
  simp [derogationAllowed, derogationOpen, hn]

end Law.Acts.RCM_11_B_2011.P014
