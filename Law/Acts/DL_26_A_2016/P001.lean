import Law.Common

/-!
# DL 26-A/2016 (embarcações de recreio e motas de água) — batch 001

## Articles formalized
arts. 2, 3, 6, 7, 8, 12, 19, 20, 22, 26, 29, 33, 45 (all thirteen; nothing is triaged)
* art. 2: scope (n.º 1 list of products; n.º 2 exclusions, separately for Part A
  design/construction, Part B exhaust emissions, Part C noise; n.º 3 hire/teaching use does not
  remove a craft from the scope).
* art. 3: the decidable definitions (embarcação de recreio, mota de água, alteração importante no
  motor, transformação importante, economic operators, importer vs. private importer).
* art. 6, 7, 8, 12: ten-year retention periods, marking/identification placement, mandate content,
  importer pre-conditions, corrective/information duties, identification of suppliers and customers.
* art. 19: who must apply art. 23 (as opposed to the modules of arts. 20-22).
* art. 20: which conformity-assessment modules are open for design and construction (category, hull
  length, standards).
* art. 22: which modules are open for noise emissions (test method and engine configuration).
* art. 26: notification by IPQ (accreditation precondition, two-week objection window, withdrawal on
  IPAC information).
* art. 29: the five-day request to IPAC.
* art. 33: the national-risk procedure (what the market-surveillance authority must do, the
  three-month tacit justification of provisional measures).
* art. 45: transitional rule (18 January 2017 and 18 January 2020).

## Modelling choices and readings
* Dates use `Law.Date`; "N anos"/"N meses" are calendar years/months with the day clamped to the
  month length. A period "durante 10 anos depois de X" is read as ending exclusively on X + 10
  years.
* Lengths are hull lengths in millimetres (`Nat`). "entre A e B" is ambiguous (inclusive or
  exclusive); where it matters the definitions take a flag `incl` and the theorems are stated for
  both readings.
* "classificadas como tal pelo fabricante" and similar are inputs (Bool): the manufacturer's
  classification is a fact.
* art. 2 n.º 2 a) viii), b) i), c) i) say "sem prejuízo do número seguinte"; with n.º 3 this is read
  as: a craft placed on the market for recreational purposes is not "specifically intended" for
  commercial crewed passenger transport, even if it may also be hired out or used for teaching.
* art. 2 n.º 2 c) i) "todas as embarcações referidas na alínea anterior" is read as the craft listed
  in b) i).
* art. 2 n.º 2 b) iii) / a) vii) / c) ii): the five years run from the craft's entry into service; a
  placing on the market at any time before that anniversary counts.
* art. 3 f)/d): placing on the market is the first making available in a commercial activity, so an
  importer (who places products) acts commercially, whereas a private importer (art. 3 q) acts "no
  âmbito de uma atividade não comercial".
* art. 22 n.º 1: the second limb (craft subject to a major transformation and placed within five
  years) is already inside the first limb read literally; it is kept and shown to be redundant
  (`art22_conversion_clause_redundant`).
* art. 26 n.º 7: "nas duas semanas seguintes à notificação" is read as the 14 days after the
  notification date; the body may act only once the window has closed without objection.
* art. 29 n.º 2: "cinco dias" does not say whether the days are calendar or working days; how days
  are counted is a parameter (`advance`).
* art. 33 n.º 4/11: there is no deadline for the private importer's measures, so "measures overdue"
  is an input there.
* art. 33 n.º 16 is read as applying whenever the authority has found non-compliance.
* art. 45: "até 18 de janeiro de 2017" is inclusive; "antes de 18 de janeiro de 2020" is exclusive.
* Facts left to judgment (SME status, whether tests used the harmonised standard, risk, "motivos
  para crer") are inputs.
* "Parte A/B/C do anexo I" and arts. 21, 23 and 46 are outside the batch; only their existence is
  referred to.

## Findings
* `art20_gap_between_inclusive` / `art20_gap_between_exclusive`: a recreational craft has a hull
  «compreendido entre 2,5 m e 24 m» (art. 3 j)), but for categories A, B and C art. 20 n.os 1 and
  2 give modules only to hulls «superior a 2,5 m e inferior a 12 m» and «entre 12 m e 24 m».
  Whichever way «entre» is read, one exact length has no permitted module: 2,5 m if it includes
  the ends, 12 m if it excludes them. The text does not say which. No other article gives a module
  to that length, and only «entre» with one sense in art. 3 and another in art. 20 would leave no
  gap. Category D (n.º 3, «entre 2,5 m e 24 m») has none.

## Left out
the pure definitions of art. 3 a), c), e), k), l), n), o), r)-u), w)-aa), cc), dd) (they only name
concepts or point to EU acts); organisational statements of art. 26 n.º 1-5, 9-11, 13-14 (competence
of IPQ/IAPMEI, information to the Commission, participation in sector groups); the content of the
manufacturer duties of art. 6 a)-c), f), g), m), n) and the corresponding importer duties, which
only say "cumprir"/"cooperar".
-/

namespace Law.Acts.DL_26_A_2016.P001

open Law

/-! ## Date helpers (not in `Law.Common`) -/

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Add `k` calendar months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Whether a placing on the market (if any) happens before the fifth anniversary of the entry into
service. -/
def placedWithinFiveYears (entry : Date) (placed : Option Date) : Bool :=
  match placed with
  | none => false
  | some p => decide (p < addYears entry 5)

/-! ## Art. 3 — definitions -/

/-- "entre lo e hi": inclusive or exclusive according to `incl`. -/
def between (incl : Bool) (lo hi x : Nat) : Bool :=
  if incl then decide (lo ≤ x ∧ x ≤ hi) else decide (lo < x ∧ x < hi)

/-- Facts about a hull that art. 3 j) and v) look at. Length in mm. -/
structure HullFacts where
  lengthMm : Nat
  sportsOrRecreational : Bool
  /-- uses a propulsion engine with a water-jet pump as the main source of propulsion -/
  waterJetMainPropulsion : Bool
  /-- designed to be handled by persons sitting, standing or kneeling on top of the hull, not inside
  it -/
  handledOnTopOfHull : Bool

/-- Source: DL 26-A/2016 [decreto] art. 3 al. v) (vigor 1900-01-01). Mota de água: sport/recreation
craft shorter than 4 m, water-jet main propulsion, handled on top of the hull. -/
def isPersonalWatercraft (h : HullFacts) : Bool :=
  h.sportsOrRecreational && decide (h.lengthMm < 4000) && h.waterJetMainPropulsion &&
  h.handledOnTopOfHull

/-- Source: DL 26-A/2016 [decreto] art. 3 al. j) (vigor 1900-01-01). Embarcação de recreio: not a
mota de água, hull length between 2,5 m and 24 m, for sport/recreation. -/
def isRecreationalCraft (incl : Bool) (h : HullFacts) : Bool :=
  !isPersonalWatercraft h && between incl 2500 24000 h.lengthMm && h.sportsOrRecreational

/-- Source: DL 26-A/2016 [decreto] art. 3 al. h) (vigor 1900-01-01). "Embarcações" are recreational
craft and personal watercraft. -/
def isCraft (incl : Bool) (h : HullFacts) : Bool :=
  isRecreationalCraft incl h || isPersonalWatercraft h

/-- Source: DL 26-A/2016 [decreto] art. 3 al. b) (vigor 1900-01-01). Major engine alteration: may
push the engine over the Part B limits, or raises rated power by more than 15 % (powers in watts, so
`new > 1,15 × old`). -/
def isMajorEngineAlteration (mayExceedPartBLimits : Bool) (oldPowerW newPowerW : Nat) : Bool :=
  mayExceedPartBLimits || decide (115 * oldPowerW < 100 * newPowerW)

/-- Source: DL 26-A/2016 [decreto] art. 3 al. bb) (vigor 1900-01-01). Major conversion of a craft:
changes the means of propulsion, involves a major engine alteration, or may make it stop meeting the
essential requirements. -/
def isMajorConversion
    (changesPropulsion majorEngineAlteration mayStopMeetingRequirements : Bool) : Bool :=
  changesPropulsion || majorEngineAlteration || mayStopMeetingRequirements

/-- Participants in the supply chain. -/
inductive Role
  | manufacturer | authorisedRepresentative | importer | distributor | privateImporter
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 3 al. y) (vigor 1900-01-01). Economic operators are the
manufacturer, the representative, the importer and the distributor (not the private importer). -/
def isEconomicOperator : Role → Bool
  | .privateImporter => false
  | _ => true

/-- A person's relevant facts for importer / private importer. -/
structure ImportFacts where
  establishedInEU : Bool
  productFromThirdCountry : Bool
  commercialActivity : Bool
  intendsOwnUse : Bool

/-- Source: DL 26-A/2016 [decreto] art. 3 al. p) (vigor 1900-01-01). Importer: established in the
EU, places a third-country product on the market (a commercial act, art. 3 d), f)). -/
def isImporter (a : ImportFacts) : Bool :=
  a.establishedInEU && a.productFromThirdCountry && a.commercialActivity

/-- Source: DL 26-A/2016 [decreto] art. 3 al. q) (vigor 1900-01-01). Private importer: established
in the EU, imports a third-country product in a non-commercial activity to put it into service for
own use. -/
def isPrivateImporter (a : ImportFacts) : Bool :=
  a.establishedInEU && a.productFromThirdCountry && !a.commercialActivity && a.intendsOwnUse

/-! ## Art. 2 — scope -/

inductive ComponentKind
  | fireproofEquipment  -- i) equipamento ignífugo para motores a gasolina interiores
  | outboardStartProtection  -- ii) dispositivos de proteção de arranque de motores fora de borda
  | steeringGear  -- iii) rodas de leme, mecanismos de governo e cabos
  | fuelTankOrLine  -- iv) reservatórios de combustível de instalação fixa e condutas
  | prefabricatedHatch  -- v) vigias e escotilhas prefabricadas
  deriving DecidableEq, Repr

inductive Product
  | recreationalCraft
  | semiFinishedRecreationalCraft
  | personalWatercraft
  | semiFinishedPersonalWatercraft
  | component (kind : ComponentKind) (soldSeparately intendedForBoats clutched : Bool)
  | propulsionEngine (installedOrIntendedForBoats : Bool)
  | engineAfterMajorAlteration (installedInBoat : Bool)
  | craftAfterMajorConversion
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 1 a) a f) (vigor 1900-01-01). The decree-law applies
to the listed products; components only when placed on the market separately and meant for boats
(and, for outboard start protection, when clutched). -/
def inScopeList : Product → Bool
  | .recreationalCraft | .semiFinishedRecreationalCraft
  | .personalWatercraft | .semiFinishedPersonalWatercraft => true
  | .component k sep boats clutched =>
      sep && boats && (match k with | .outboardStartProtection => clutched | _ => true)
  | .propulsionEngine ib => ib
  | .engineAfterMajorAlteration ib => ib
  | .craftAfterMajorConversion => true

/-- Facts about a craft needed by art. 2 n.º 2. Each flag is the stated fact (for "classificadas
como tal pelo fabricante" the classification is part of the flag). -/
structure CraftFacts where
  competitionOnly : Bool
  humanPoweredCanoeEtc : Bool
  sailboard : Bool
  surfboard : Bool
  /-- original or unique replica of an old craft designed before 1950, mostly original materials, so
  classified by the manufacturer -/
  antiqueOriginal : Bool
  experimental : Bool
  ownUse : Bool
  entryIntoService : Option Date
  placedOnMarket : Option Date
  /-- specifically intended to be crewed and carry passengers for commercial purposes -/
  commercialCrewPassengers : Bool
  /-- placed on the market for recreational purposes (art. 2 n.º 3) -/
  placedForRecreation : Bool
  submersible : Bool
  hovercraft : Bool
  hydrofoil : Bool
  steamExternalCombustion : Bool
  amphibious : Bool

/-- Own-use craft placed on the market within five years of its entry into service. -/
def CraftFacts.ownUsePlacedWithinFive (c : CraftFacts) : Bool :=
  c.ownUse && (match c.entryIntoService with
    | none => false
    | some e => placedWithinFiveYears e c.placedOnMarket)

/-- Own-use craft that was not placed on the market within five years (the condition of vii). -/
def CraftFacts.ownUseNotPlaced (c : CraftFacts) : Bool := c.ownUse && !c.ownUsePlacedWithinFive

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 2 a) viii) e n.º 3 (vigor 1900-01-01). Commercially
crewed craft are excluded, but not a craft placed on the market for recreation even if it can also
be hired out or used for teaching. -/
def CraftFacts.commercialExcluded (c : CraftFacts) : Bool :=
  c.commercialCrewPassengers && !c.placedForRecreation

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 2 a) i) a xiii) (vigor 1900-01-01). Craft excluded
from the Part A (design and construction) requirements. -/
def excludedPartA (c : CraftFacts) : Bool :=
  c.competitionOnly || c.humanPoweredCanoeEtc || c.sailboard || c.surfboard || c.antiqueOriginal
  || (c.experimental && c.placedOnMarket.isNone) || c.ownUseNotPlaced || c.commercialExcluded
  || c.submersible || c.hovercraft || c.hydrofoil || c.steamExternalCombustion || c.amphibious

/-- The craft types listed in art. 2 n.º 2 b) i) (and therefore in c) i)). -/
def CraftFacts.partBListedType (c : CraftFacts) : Bool :=
  c.competitionOnly || (c.experimental && c.placedOnMarket.isNone) || c.commercialExcluded
  || c.submersible || c.hovercraft || c.hydrofoil || c.amphibious

/-- Facts about an engine and the craft it is installed in (or meant for). -/
structure EngineFacts where
  craft : CraftFacts
  /-- original or unique replica of an old engine based on a pre-1950 model, not mass-produced -/
  antiqueEngine : Bool
  ownUseEngine : Bool
  enginePlacedOnMarket : Option Date

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 2 b) i) a iii) (vigor 1900-01-01). Engines excluded
from the Part B (exhaust emission) requirements. -/
def excludedPartB (e : EngineFacts) : Bool :=
  e.craft.partBListedType
  || (e.antiqueEngine && (e.craft.antiqueOriginal || e.craft.ownUseNotPlaced))
  || (e.ownUseEngine && (match e.craft.entryIntoService with
        | none => true
        | some en => !placedWithinFiveYears en e.enginePlacedOnMarket))

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 2 c) i) e ii) (vigor 1900-01-01). Craft excluded from
the Part C (noise) requirements. -/
def excludedPartC (c : CraftFacts) : Bool := c.partBListedType || c.ownUseNotPlaced

/-- Source: DL 26-A/2016 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Being also usable for hire or
sports teaching does not take a craft placed on the market for recreation out of the scope: the
commercial exclusion does not apply to it. -/
def hireUseKeepsInScope (c : CraftFacts) (alsoHiredOrTaught : Bool) : Bool :=
  c.placedForRecreation && alsoHiredOrTaught && !c.commercialExcluded

/-! ## Art. 6, 7, 8, 12 — operators -/

/-- End (exclusive) of a ten-year period that starts on `d`. -/
def tenYearsEnd (d : Date) : Date := addYears d 10

/-- Source: DL 26-A/2016 [decreto] art. 6 al. e) (vigor 1900-01-01). The manufacturer keeps the
technical documentation and the declarations for ten years after placing on the market. -/
def manufacturerMustStillKeep (placed today : Date) : Bool := decide (today < tenYearsEnd placed)

/-- Source: DL 26-A/2016 [decreto] art. 7 n.º 3 a) (vigor 1900-01-01). The representative keeps them
available to the authority for ten years after placing on the market. -/
def representativeMustStillKeep (placed today : Date) : Bool := decide (today < tenYearsEnd placed)

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 12 (vigor 1900-01-01). The importer keeps copies of
the declarations (and provides the technical documentation on request) for ten years after placing
on the market. -/
def importerMustStillKeep (placed today : Date) : Bool := decide (today < tenYearsEnd placed)

/-- Marking requirement shared by art. 6 h), i) and art. 8 n.º 6: on the product, or, if that is not
possible, on the packaging or in an accompanying document. -/
def markingPlaced (feasibleOnProduct onProduct onPackagingOrDocument : Bool) : Bool :=
  if feasibleOnProduct then onProduct else onProduct || onPackagingOrDocument

/-- Source: DL 26-A/2016 [decreto] art. 6 al. h) (vigor 1900-01-01). Type/lot/series identification
on the product or, where size or nature do not allow it, on the packaging or a document. -/
def manufacturerIdentificationOk
    (feasibleOnProduct onProduct onPackagingOrDocument : Bool) : Bool :=
  markingPlaced feasibleOnProduct onProduct onPackagingOrDocument

/-- Source: DL 26-A/2016 [decreto] art. 6 al. i) (vigor 1900-01-01). Manufacturer name and single
contact address on the product or, if not possible, packaging/document. -/
def manufacturerAddressOk (feasibleOnProduct onProduct onPackagingOrDocument : Bool) : Bool :=
  markingPlaced feasibleOnProduct onProduct onPackagingOrDocument

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Importer name and contact
address on the product or, for components where impossible, packaging/document. -/
def importerAddressOk (feasibleOnProduct onProduct onPackagingOrDocument : Bool) : Bool :=
  markingPlaced feasibleOnProduct onProduct onPackagingOrDocument

/-- Source: DL 26-A/2016 [decreto] art. 6 al. j) e art. 8 n.º 7 (vigor 1900-01-01). Instructions and
safety information in the owner's manual, in Portuguese. -/
def manualOk (hasInstructionsAndSafetyInfo inPortuguese : Bool) : Bool :=
  hasInstructionsAndSafetyInfo && inPortuguese

/-- What the operator owes once it believes a product is non-conforming. -/
inductive Obligation
  | correctiveMeasures | informMarketSurveillance | informManufacturer | refrainFromPlacing
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 6 al. k) e l) (vigor 1900-01-01). A manufacturer that
considers or has reason to believe a placed product is non-conforming must at once take corrective
measures and, if there is a risk, inform the market-surveillance authority. -/
def manufacturerObligations (believesNonConforming presentsRisk : Bool) : List Obligation :=
  if believesNonConforming then
    .correctiveMeasures :: (if presentsRisk then [.informMarketSurveillance] else [])
  else []

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 4, 5, 10 e 11 (vigor 1900-01-01). An importer that
believes a product is non-conforming must not place it until it conforms (and, if it presents a
risk, informs manufacturer and authority); if already placed, it must take corrective measures and,
if there is a risk, inform the authority. -/
def importerObligations
    (believesNonConforming alreadyPlaced presentsRisk : Bool) : List Obligation :=
  if !believesNonConforming then []
  else if alreadyPlaced then
    .correctiveMeasures :: (if presentsRisk then [.informMarketSurveillance] else [])
  else
    .refrainFromPlacing ::
      (if presentsRisk then [.informManufacturer, .informMarketSurveillance] else [])

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 2 a) a e) (vigor 1900-01-01). Pre-placing checks the
importer must have assured. -/
structure ImporterChecks where
  conformityAssessmentApplied : Bool
  technicalDocumentationDrawnUp : Bool
  ceMarkingPresent : Bool
  documentsAccompany : Bool
  manufacturerMarkingOk : Bool

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 1, 2 e 4 (vigor 1900-01-01). An importer may place a
product only if every n.º 2 check holds and it has no reason to believe the product is
non-conforming (or has been brought into conformity). -/
def importerMayPlace (c : ImporterChecks)
    (believesNonConforming broughtIntoConformity : Bool) : Bool :=
  c.conformityAssessmentApplied && c.technicalDocumentationDrawnUp && c.ceMarkingPresent &&
  c.documentsAccompany
  && c.manufacturerMarkingOk && (!believesNonConforming || broughtIntoConformity)

/-- Source: DL 26-A/2016 [decreto] art. 8 n.º 3 e art. 6 al. d) (vigor 1900-01-01). For a
semi-finished craft the declaration of art. 15 falls on the importer when the manufacturer did not
draw it up. -/
def importerMustDraftSemiFinishedDeclaration (semiFinished manufacturerDrafted : Bool) : Bool :=
  semiFinished && !manufacturerDrafted

/-- Acts that can be part of a mandate. -/
inductive MandateAct
  | keepDeclarationsAndTechDoc | provideInformation | cooperate
  | ensureDesignConformity  -- art. 6 a)
  | draftTechnicalDocumentation
  | other
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 7 n.º 2 e 3 (vigor 1900-01-01). A mandate must allow at
least the three acts of n.º 3 and cannot include the art. 6 a) duty or drawing up the technical
documentation. -/
def validMandate (acts : List MandateAct) : Bool :=
  acts.contains .keepDeclarationsAndTechDoc && acts.contains .provideInformation &&
  acts.contains .cooperate
  && !acts.contains .ensureDesignConformity && !acts.contains .draftTechnicalDocumentation

inductive Direction | upstream | downstream deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 12 n.º 1 a 4 (vigor 1900-01-01). Whether the holder must be
able to identify, on request, the operator that supplied it (upstream) or that it supplied
(downstream); private importers only owe the upstream one. -/
def mustIdentify (holder : Role) : Direction → Bool
  | .upstream => true
  | .downstream => isEconomicOperator holder

/-- Source: DL 26-A/2016 [decreto] art. 12 n.º 2 e 4 (vigor 1900-01-01). The identification must
still be available until ten years after the product was supplied to the holder (upstream) or by the
holder (downstream). -/
def mustBeAbleToIdentify (holder : Role) (dir : Direction) (supplyDate today : Date) : Bool :=
  mustIdentify holder dir && decide (today < tenYearsEnd supplyDate)

/-! ## Art. 19 — who applies which procedure -/

/-- Situation looked at by art. 19. -/
structure Art19Case where
  /-- manufacturer placing a product of art. 2 n.º 1 on the market (n.º 1) -/
  manufacturerPlacing : Bool
  /-- private importer about to put into service (n.º 2) -/
  privateImporterEntering : Bool
  manufacturerAssessedConformity : Bool
  /-- n.º 3: places/puts into service an engine or craft after major alteration or conversion -/
  majorAlterationPlacedOrEntered : Bool
  /-- n.º 3: changes the intended purpose of a craft outside the scope so that it falls inside -/
  repurposedIntoScope : Bool
  /-- n.º 4: the own-use craft concerned -/
  ownUseCraft : CraftFacts

/-- Source: DL 26-A/2016 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The manufacturer applies the
modules of arts. 20, 21 and 22 before placing on the market. -/
def modulesRequired (c : Art19Case) : Bool := c.manufacturerPlacing

/-- Source: DL 26-A/2016 [decreto] art. 19 n.º 2 a 4 (vigor 1900-01-01). Whether the art. 23
procedure must be applied: private importer when the manufacturer did not assess; after major
alteration/conversion or repurposing into scope; own-use craft placed within five years of entry
into service. -/
def art23Required (c : Art19Case) : Bool :=
  (c.privateImporterEntering && !c.manufacturerAssessedConformity)
  || c.majorAlterationPlacedOrEntered || c.repurposedIntoScope
  || c.ownUseCraft.ownUsePlacedWithinFive

/-! ## Art. 20 — modules for design and construction -/

inductive Companion | C | D | E | F deriving DecidableEq, Repr

/-- Modules of Decision 768/2008/CE annex II named in arts. 20 and 22. `B` must be combined with C,
D, E or F. -/
inductive Route
  | A | A1 | B (c : Companion) | G | H
  deriving DecidableEq, Repr

/-- All routes (for exhaustive statements). -/
def allRoutes : List Route :=
  [.A, .A1, .B .C, .B .D, .B .E, .B .F, .G, .H]

inductive Category | A | B | C | D deriving DecidableEq, Repr

inductive Subject20
  /-- craft, its design category (annex I part A n.º 1), hull length in mm, whether the harmonised
  standards for part A n.º 3.2 and 3.3 are met -/
  | craft (cat : Category) (lengthMm : Nat) (harmonisedStds32_33 : Bool)
  | personalWatercraft
  | component

/-- Source: DL 26-A/2016 [decreto] art. 20 n.º 1 a 5 (vigor 1900-01-01). Modules open for design and
construction: categories A/B (n.º 1), C (n.º 2, with the standards condition), D (n.º 3), personal
watercraft (n.º 4), components (n.º 5). Lengths: "superior a 2,5 m e inferior a 12 m" is strict,
"entre" follows `incl`. -/
def allowed20 (incl : Bool) : Subject20 → Route → Bool
  | .craft .A len _, r | .craft .B len _, r =>
      if 2500 < len && len < 12000 then (match r with | .A => false | _ => true)
      else if between incl 12000 24000 len then (match r with | .B _ | .G | .H => true | _ => false)
      else false
  | .craft .C len std, r =>
      if 2500 < len && len < 12000 then (if std then true else decide (r ≠ .A))
      else if between incl 12000 24000 len then (match r with | .B _ | .G | .H => true | _ => false)
      else false
  | .craft .D len _, _ => between incl 2500 24000 len
  | .personalWatercraft, _ => true
  | .component, r => (match r with | .B _ | .G | .H => true | _ => false)

/-! ## Art. 22 — modules for noise -/

inductive PropulsionKind
  | sterndriveNoIntegratedExhaust | inboard   -- n.º 1
  | outboard | sterndriveIntegratedExhaust | personalWatercraft  -- n.º 2
  deriving DecidableEq, Repr

inductive NoiseMethod
  | harmonisedStandard | otherMeasurement | froudeNumberPowerDisplacement
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Craft with sterndrive without
integrated exhaust, or inboard, including those converted and placed within five years: scope of
n.º 1 (the clause on converted craft is already contained in the first limb). -/
def noiseN1Scope (kind : PropulsionKind) (majorConversionPlacedWithinFive : Bool) : Bool :=
  (match kind with | .sterndriveNoIntegratedExhaust | .inboard => true | _ => false)
  || ((match kind with | .sterndriveNoIntegratedExhaust | .inboard => true | _ => false)
    && majorConversionPlacedWithinFive)

/-- Source: DL 26-A/2016 [decreto] art. 22 n.º 1 e 2 (vigor 1900-01-01). Modules open for noise
emissions according to propulsion kind and test method; the Froude/power-displacement method exists
only in n.º 1. -/
def allowed22 (kind : PropulsionKind) (method : NoiseMethod) (r : Route) : Bool :=
  let n1 := noiseN1Scope kind false
  match method with
  | .harmonisedStandard => (match r with | .A1 | .G | .H => true | _ => false)
  | .otherMeasurement => (match r with | .G => true | _ => false)
  | .froudeNumberPowerDisplacement => n1 && (match r with | .A | .G | .H => true | _ => false)

/-! ## Art. 26 and 29 — notification -/

/-- Source: DL 26-A/2016 [decreto] art. 26 n.º 6 (vigor 1900-01-01). IPQ may notify only accredited
conformity-assessment bodies. -/
def ipqMayNotify (accredited : Bool) : Bool := accredited

/-- Source: DL 26-A/2016 [decreto] art. 26 n.º 7 (vigor 1900-01-01). A body may act as notified body
only once the two weeks after notification (14 days) have passed without objection from the
Commission or another Member State. -/
def mayActAsNotifiedBody (notifiedOn today : Date) (objectionDates : List Date) : Bool :=
  decide (notifiedOn.addDays 14 < today) &&
  objectionDates.all (fun d => decide (notifiedOn.addDays 14 < d))

/-- Source: DL 26-A/2016 [decreto] art. 26 n.º 8 (vigor 1900-01-01). Bodies proving compliance with
the applicable harmonised standards are presumed to meet annex IX to the extent the standards cover
it. -/
def presumedToMeetAnnexIX (provesHarmonisedStandards standardsCoverRequirement : Bool) : Bool :=
  provesHarmonisedStandards && standardsCoverRequirement

/-- What IPQ must do on information from IPAC. -/
inductive NotificationAction | restrict | suspend | withdraw | informCommissionAndStates
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 26 n.º 12 (vigor 1900-01-01). When IPAC informs that a
notified body no longer meets annex IX or does not fulfil its duties, IPQ must restrict, suspend or
withdraw the notification (as appropriate: `chosen`) and immediately inform the Commission and the
Member States. -/
def ipqDutiesOnIpacInfo (ipacInformed : Bool)
    (chosen : NotificationAction) : List NotificationAction :=
  if ipacInformed then [chosen, .informCommissionAndStates] else []

/-- Source: DL 26-A/2016 [decreto] art. 29 n.º 2 (vigor 1900-01-01). IPQ asks IPAC for the
accreditation certificate within five days of the form submission; `advance` says how days are
counted. -/
def ipacRequestDeadline (advance : Date → Nat → Date) (submitted : Date) : Date :=
  advance submitted 5

/-! ## Art. 33 — national risk procedure -/

inductive Addressee | economicOperator | privateImporter deriving DecidableEq, Repr

structure RiskCase where
  sufficientGrounds : Bool
  nonCompliantFound : Bool
  addressee : Addressee
  notifiedBodyInvolved : Bool
  /-- operator: the n.º 3 deadline passed without measures; private importer: measures of n.º 4 not
  taken -/
  measuresOverdue : Bool
  nonComplianceBeyondNationalTerritory : Bool

inductive RiskAction
  | assessProduct | demandCorrectiveMeasures | informPrivateImporter | informNotifiedBody
  | informCommissionOfFindings | provisionalMeasures | informCommissionOfProvisional
  | immediateRestrictiveMeasures
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2016 [decreto] art. 33 n.º 1, 3, 4, 5, 7, 10, 11, 12 e 16 (vigor 1900-01-01).
What the market-surveillance authority must do. -/
def authorityDuties (c : RiskCase) : List RiskAction :=
  if !c.sufficientGrounds then []
  else
    .assessProduct ::
    (if c.nonCompliantFound then
      (match c.addressee with
        | .economicOperator => [RiskAction.demandCorrectiveMeasures]
        | .privateImporter => [RiskAction.informPrivateImporter])
      ++ (if c.notifiedBodyInvolved then [RiskAction.informNotifiedBody] else [])
      ++ (if c.nonComplianceBeyondNationalTerritory
          then [RiskAction.informCommissionOfFindings] else [])
      ++ (if c.measuresOverdue
          then [RiskAction.provisionalMeasures, RiskAction.informCommissionOfProvisional] else [])
      ++ [RiskAction.immediateRestrictiveMeasures]
    else [])

/-- Source: DL 26-A/2016 [decreto] art. 33 n.º 15 (vigor 1900-01-01). A provisional measure is
deemed justified if, within three months of receipt of the information, no Member State and not the
Commission raised an objection. -/
def provisionalMeasureDeemedJustified (informationReceived today : Date)
    (objectionDates : List Date) : Bool :=
  decide (addMonths informationReceived 3 < today) &&
  objectionDates.all (fun d => decide (addMonths informationReceived 3 < d))

/-! ## Art. 45 — transitional -/

/-- Source: DL 26-A/2016 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Products complying with
DL 168/2005 may be made available and put into service until 18 January 2017 (inclusive). -/
def oldRegimeProductAllowed (compliesWithDL168_2005 : Bool) (today : Date) : Bool :=
  compliesWithDL168_2005 && decide (today ≤ ⟨2017, 1, 18⟩)

/-- Source: DL 26-A/2016 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Outboard spark-ignition engines
of at most 15 kW meeting phase I, made by SMEs and placed on the market before 18 January 2020, may
be made available and put into service. -/
def smeOutboardPhaseIAllowed (outboardSI meetsPhaseI madeBySME : Bool) (powerW : Nat)
    (placed : Date) : Bool :=
  outboardSI && meetsPhaseI && madeBySME && decide (powerW ≤ 15000) &&
  decide (placed < ⟨2020, 1, 18⟩)

/-! ## Theorems -/

/-- Part C exclusions are a subset of Part A exclusions: whatever escapes the noise requirements
also escapes the design ones. -/
theorem partC_subset_partA (c : CraftFacts)
    (h : excludedPartC c = true) : excludedPartA c = true := by
  simp only [excludedPartC, CraftFacts.partBListedType, excludedPartA, Bool.or_eq_true] at *
  rcases h with ((((((h | h) | h) | h) | h) | h) | h) | h <;> simp [h]

/-- A craft placed on the market for recreation is never excluded as commercially crewed (art. 2
n.º 3). -/
theorem recreational_placing_not_commercially_excluded (c : CraftFacts)
    (h : c.placedForRecreation = true) :
    c.commercialExcluded = false := by
  simp [CraftFacts.commercialExcluded, h]

/-- An own-use craft placed on the market within five years is in the Part A scope (arts. 2 n.º 2 a)
vii) and 19 n.º 4 agree): it is not excluded on the own-use ground and needs the art. 23
procedure. -/
theorem own_use_within_five_in_scope_and_art23 (c : Art19Case)
    (h : c.ownUseCraft.ownUsePlacedWithinFive = true) :
    c.ownUseCraft.ownUseNotPlaced = false ∧ art23Required c = true := by
  refine ⟨?_, ?_⟩
  · simp [CraftFacts.ownUseNotPlaced, h]
  · simp [art23Required, h]

/-- The own-use exclusion and the art. 19 n.º 4 duty are exact complements for own-use craft. -/
theorem own_use_exclusion_complements_art23 (c : CraftFacts) (h : c.ownUse = true) :
    c.ownUseNotPlaced = !c.ownUsePlacedWithinFive := by
  simp [CraftFacts.ownUseNotPlaced, h]

/-- A hull that satisfies the personal-watercraft test is never a recreational craft, whichever way
"entre" is read. -/
theorem pwc_not_recreational (incl : Bool) (h : HullFacts) (hp : isPersonalWatercraft h = true) :
    isRecreationalCraft incl h = false := by
  simp [isRecreationalCraft, hp]

/-- Every craft is at most 24 m long and is for sport/recreation. -/
theorem craft_length_bound (incl : Bool) (h : HullFacts) (hc : isCraft incl h = true) :
    h.lengthMm ≤ 24000 ∧ h.sportsOrRecreational = true := by
  simp only [isCraft, isRecreationalCraft, isPersonalWatercraft, Bool.or_eq_true, Bool.and_eq_true,
    Bool.not_eq_true', decide_eq_true_eq] at hc
  rcases hc with ⟨⟨_, hb⟩, hs⟩ | ⟨⟨⟨hs, hl⟩, _⟩, _⟩
  · cases incl <;> simp [between] at hb <;> exact ⟨by omega, hs⟩
  · exact ⟨by omega, hs⟩

/-- A 15 % power increase is not major by itself; one more watt above 15 % (on 1000 W) is. -/
theorem power_boundary :
    isMajorEngineAlteration false 1000 1150 = false ∧
    isMajorEngineAlteration false 1000 1151 = true := by
  decide

/-- Importer and private importer are mutually exclusive roles. -/
theorem importer_private_importer_exclusive (a : ImportFacts) :
    ¬ (isImporter a = true ∧ isPrivateImporter a = true) := by
  intro ⟨h1, h2⟩
  simp [isImporter, isPrivateImporter] at h1 h2
  simp_all

/-- A private importer owes no downstream identification, an economic operator owes both
directions. -/
theorem private_importer_only_upstream :
    mustIdentify .privateImporter .downstream = false ∧
    mustIdentify .privateImporter .upstream = true
    ∧ (∀ r, r ≠ Role.privateImporter → mustIdentify r .downstream = true) := by
  refine ⟨rfl, rfl, ?_⟩
  intro r hr
  cases r <;> simp_all [mustIdentify, isEconomicOperator]

/-- The mandatory acts alone make a valid mandate; adding the art. 6 a) duty or drafting the
technical documentation does not. -/
theorem mandate_examples :
    validMandate [.keepDeclarationsAndTechDoc, .provideInformation, .cooperate] = true
    ∧ validMandate [.keepDeclarationsAndTechDoc, .provideInformation, .cooperate,
        .draftTechnicalDocumentation] = false
    ∧ validMandate [.keepDeclarationsAndTechDoc, .provideInformation, .cooperate,
        .ensureDesignConformity] = false := by
  decide

/-- **Finding (inclusive reading of "entre").** Under the inclusive reading, a hull of exactly 2,5 m
is a recreational craft (art. 3 j) but for categories A, B and C no module is open (art. 20 n.º 1
a), 2 a) require "superior a 2,5 m"). -/
theorem art20_gap_between_inclusive (cat : Category) (hcat : cat ≠ .D) (std : Bool)
    (hull : HullFacts) (hl : hull.lengthMm = 2500) (hs : hull.sportsOrRecreational = true)
    (hnp : isPersonalWatercraft hull = false) :
    isRecreationalCraft true hull = true ∧ ∀ r, allowed20 true (.craft cat 2500 std) r = false := by
  refine ⟨?_, ?_⟩
  · simp [isRecreationalCraft, hnp, between, hl, hs]
  · intro r
    cases cat <;> simp_all [allowed20, between]

/-- **Finding (exclusive reading of "entre").** Under the exclusive reading, a hull of exactly 12 m
is a recreational craft but for categories A, B and C the module lists of art. 20 n.º 1 and 2
("inferior a 12 m" / "entre 12 m e 24 m") skip it. -/
theorem art20_gap_between_exclusive (cat : Category) (hcat : cat ≠ .D) (std : Bool)
    (hull : HullFacts) (hl : hull.lengthMm = 12000) (hs : hull.sportsOrRecreational = true)
    (hnp : isPersonalWatercraft hull = false) :
    isRecreationalCraft false hull = true ∧
    ∀ r, allowed20 false (.craft cat 12000 std) r = false := by
  refine ⟨?_, ?_⟩
  · simp [isRecreationalCraft, hnp, between, hl, hs]
  · intro r
    cases cat <;> simp_all [allowed20, between]

/-- Category D has no gap: every length in the craft range has all routes (inclusive reading). -/
theorem art20_catD_all_routes (len : Nat) (std : Bool) (h : 2500 ≤ len ∧ len ≤ 24000) :
    ∀ r ∈ allRoutes, allowed20 true (.craft .D len std) r = true := by
  intro r _
  simp [allowed20, between, h.1, h.2]

/-- Module A (internal production control alone) is never open for categories A and B, nor for
components. -/
theorem art20_module_A_restricted (incl : Bool) (len : Nat) (std : Bool) :
    allowed20 incl (.craft .A len std) .A = false ∧ allowed20 incl (.craft .B len std) .A = false
    ∧ allowed20 incl .component .A = false := by
  refine ⟨?_, ?_, rfl⟩ <;> (unfold allowed20; split <;> simp_all)

/-- For a category C craft below 12 m, meeting the harmonised standards opens module A; otherwise
every other route stays. -/
theorem art20_catC_standards (len : Nat) (h : 2500 < len ∧ len < 12000) (incl : Bool) :
    (∀ r ∈ allRoutes, allowed20 incl (.craft .C len true) r = true)
    ∧ (∀ r ∈ allRoutes, r ≠ .A → allowed20 incl (.craft .C len false) r = true) := by
  have h1 : (2500 < len && len < 12000) = true := by simp [h.1, h.2]
  refine ⟨?_, ?_⟩
  · intro r _; simp [allowed20, h1]
  · intro r _ hr; simp [allowed20, h1, hr]

/-- Longer craft (12–24 m) never have more routes than shorter ones of the same category (A, B, C),
when the standards are met. -/
theorem art20_long_subset_short (incl : Bool) (cat : Category) (hcat : cat ≠ .D) (std : Bool)
    (l1 l2 : Nat) (hl1 : 2500 < l1 ∧ l1 < 12000) (hl2 : 12000 ≤ l2 ∧ l2 ≤ 24000) (r : Route)
    (hr : allowed20 incl (.craft cat l2 std) r = true) :
    allowed20 incl (.craft cat l1 true) r = true := by
  have h1 : (2500 < l1 && l1 < 12000) = true := by simp [hl1.1, hl1.2]
  have h2 : (2500 < l2 && l2 < 12000) = false := by simp; omega
  cases cat <;> cases r <;> simp_all [allowed20]

/-- Module G is open for every subject in the art. 22 table except Froude-method outboard/PWC, and A
is open only under the Froude method. -/
theorem art22_structure :
    (∀ k, ∀ m, m ≠ .froudeNumberPowerDisplacement → allowed22 k m .G = true)
    ∧ (∀ k m, allowed22 k m .A = true → m = .froudeNumberPowerDisplacement)
    ∧ (∀ k, noiseN1Scope k false = false →
        ∀ r, allowed22 k .froudeNumberPowerDisplacement r = false)
    ∧ (∀ k r, allowed22 k .harmonisedStandard r = allowed22 .inboard .harmonisedStandard r) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro k m hm; cases m <;> simp_all [allowed22]
  · intro k m h; cases m <;> simp_all [allowed22]
  · intro k hk r; simp [allowed22, hk]
  · intro k r; simp [allowed22]

/-- The second limb of art. 22 n.º 1 (converted craft placed within five years) adds nothing to the
first. -/
theorem art22_conversion_clause_redundant (k : PropulsionKind) :
    noiseN1Scope k true = noiseN1Scope k false := by
  cases k <;> rfl

/-- A body notified on day d may not act on day d + 14 (an objection may still arrive on the last
day), but may on d + 15. -/
theorem notified_body_waits_full_window :
    mayActAsNotifiedBody ⟨2024, 3, 1⟩ (Date.addDays ⟨2024, 3, 1⟩ 14) [] = false
    ∧ mayActAsNotifiedBody ⟨2024, 3, 1⟩ (Date.addDays ⟨2024, 3, 1⟩ 15) [] = true := by
  decide

/-- An objection within the two weeks blocks the body for good. -/
theorem objection_in_window_blocks (n today d : Date) (hd : d ≤ n.addDays 14) :
    mayActAsNotifiedBody n today [d] = false := by
  simp [mayActAsNotifiedBody]
  intro _
  exact Nat.not_lt.mpr hd

/-- The authority's provisional measure is always paired with the information to the Commission, and
only arises after a finding of non-compliance and overdue measures. -/
theorem provisional_requires_finding_and_is_reported (c : RiskCase) :
    (RiskAction.provisionalMeasures ∈ authorityDuties c →
      c.sufficientGrounds = true ∧ c.nonCompliantFound = true ∧ c.measuresOverdue = true
      ∧ RiskAction.informCommissionOfProvisional ∈ authorityDuties c) := by
  rcases c with ⟨a, b, d, e, f, g⟩
  cases a <;> cases b <;> cases d <;> cases e <;> cases f <;> cases g <;> simp [authorityDuties]

/-- The three-month tacit approval needs the whole window to have passed. -/
theorem tacit_approval_needs_window (r today : Date) (h : today ≤ addMonths r 3) (os : List Date) :
    provisionalMeasureDeemedJustified r today os = false := by
  simp [provisionalMeasureDeemedJustified]
  intro h'
  exact absurd h' (Nat.not_lt.mpr h)

/-- Art. 45: the 2017 cut-off for the old regime is before the 2020 cut-off for SME outboards. -/
theorem art45_cutoffs_ordered : (⟨2017, 1, 18⟩ : Date) < ⟨2020, 1, 18⟩ := by decide

/-- The 15 kW limit and the SME condition are cumulative: a 15 000 W engine passes, 15 001 W does
not. -/
theorem art45_n2_power_limit :
    smeOutboardPhaseIAllowed true true true 15000 ⟨2019, 12, 31⟩ = true
    ∧ smeOutboardPhaseIAllowed true true true 15001 ⟨2019, 12, 31⟩ = false
    ∧ smeOutboardPhaseIAllowed true true true 15000 ⟨2020, 1, 18⟩ = false := by
  decide

end Law.Acts.DL_26_A_2016.P001
