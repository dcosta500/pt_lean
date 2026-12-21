import Law.Common

/-!
# Portaria 933/2006 (regulamento de segurança das instalações de armeiros, coleções e entidades), batch 007

## Articles formalized (all of the annexed Regulamento)
* 3: minimum construction conditions and security systems of every installation averbada a alvará de armeiro.
* 5: storage in armazém (when the installation is closed), armazém construction (20 cm reinforced concrete, no
  openings, art. 3 n.º 1 d) doors), cofre substitute (grau 3, wall-fixed), what may be kept in the armazém,
  Classe D ammunition stores, other goods.
* 9: type 1 (fabrico): exclusive use, 3 m perimeter wall, no display, ducts at most 30 cm, water/sewer protection,
  delayed two-key armazém door, reserved inspection space.
* 13: type 2: ram raid protection "sempre que possível", ducts at most 30 cm.
* 16: type 4: same as 13 n.º 2, plus class A weapons never exposed and always in the casa-forte.
* 18: type 4 obligations: triplicate written contract sent to the PSP at least 48 hours before use, register,
  accompaniment, transport security, safety briefing.
* 20: auctions outside the armeiro's own space: prior PSP authorization, requested at least 30 days before.
* 21: type 5: only collection weapons may be sold, 5-day prior communication of auctions, who may buy.
* 23: storage of collections (casa-forte/fortificada/wall cofre; domicile measures; museums).
* 26: storage at federations, shooting ranges, etc.: casa-forte grau 3; cofre alternative up to 25 weapons with
  extra measures; guard during competitions.

## Modelling choices and readings
* Technical standard compliance ("classe de resistência 3", "grau 3") is modelled as the numeric class/grade the
  installation reaches; "ou equivalente" and "ou outro material de equivalente ou superior resistência" are folded
  into named `Bool` inputs (the PSP's appreciation).
* The dispensation of art. 2 n.º 3 (Diretor Nacional, same security level) is a `Bool` input `dispensed` that
  waives a measure; it is not an article of this batch (read from the DB).
* "sempre que possível" (13, 16 n.º 2 a)) is an input `ramRaidPossible`; the duty only binds when it is true.
* Periods: 48 hours (18 a)) on an hour clock (`Nat`); 30 days (20 n.º 2) and 5 days (21 n.º 2) are calendar days
  on `Date.toDays`, read as "at least k days between request/communication and the auction day".
* 21 n.º 1: the class list is "nomeadamente", hence illustrative; the operative condition is that the weapon is
  destined to collection.

## Findings
* `armazem_conflict`: depends on the reading. Art. 5 n.º 1 requires finished weapons to be kept in
  armazém whenever the installation is closed, while n.º 5 says «Só podem ser guardadas em armazém
  as armas produzidas ou reparadas ao abrigo do alvará de armeiro do tipo 1».
  - If n.º 5 is general (it sits in the general Secção I, and arts. 16 and 19 extend arts. 2 to 6 to
    types 4 and 5), a dealer's finished weapon that was not produced or repaired under a type-1
    alvará has no lawful place when the shop is closed, unless the cofre substitute of n.º 4 is open
    to it (sale installation where a casa-forte armazém cannot be built).
  - If n.º 5 covers only the type-1 armazém, that of n.º 6, the other types keep their weapons in
    their own armazém and the defect disappears. Art. 14 n.º 1 (read from the DB) points this way:
    «Podem ser armazenadas as armas e munições ou outros equipamentos importados pelos titulares de
    alvará de armeiro do tipo 2», if also certified by the Ministério da Defesa Nacional.

## Notes (not findings)
* 13 n.º 1 extends only arts. 2 and 6 to type 2, while 16 and 19 extend arts. 2 to 6; arts. 3 to 5 apply anyway
  (Secção I, "instalações averbadas a alvará de armeiro"), so nothing changes.
* 20 n.º 3 (type-5 auction venues) points to arts. 13 and 14, the type-2 rules (ram raid/ducts and MDN-certified
  imports, read from the DB); applied "com as devidas adaptações", it only adds 13's conditions to the venue.
* 13 n.º 2 and 16 n.º 2 end b) with ";" with no further alínea: drafting/DB artefact.
* Standards "EN 11450-S1" (23, 26) and "EN 11431" (26) look like garbled references (EN 14450 / EN 1143-1?);
  treated as opaque grade-3 requirements.
* 5 n.º 4 speaks of "instalações de venda ao público" only; elsewhere the cofre substitute is unavailable.

## Left out
Purely descriptive or judgment parts beyond the named inputs: content of the safety briefing (18 e)), the PSP's
power to impose extra measures (20 n.º 1) or police presence (26 n.º 6).
-/

namespace Law.Acts.Portaria_933_2006.P007

open Law

/-! ## Art. 3 — minimum conditions -/

/-- Physical and security features of an installation (art. 3). -/
structure Installation where
  alsoDwelling : Bool
  restrictedAccess : Bool
  masonryWallsConcreteRoofOrEquivalent : Bool
  windowsBarred : Bool
  /-- EN 1627 resistance class of exterior and fabrication-zone doors. -/
  doorClass : Nat
  doorEquivalent : Bool
  doorBallistic : Bool
  hasInteriorArmazem : Bool
  /-- EN 50131-1 grade of the intrusion detection system (0 = none). -/
  intrusionGrade : Nat
  intrusionEquivalent : Bool
  /-- CCTV allowing identification, covering perimeter (where applicable), access control, loading, fabrication
  and storage zones. -/
  cctvFullCoverage : Bool

/-- Source: Portaria 933/2006 [anexo] art. 3 n.º 1 d) (vigor 2017-07-25). Door: class ≥ 3 (EN 1627 or equivalent) and ballistic. -/
def doorOk (i : Installation) : Bool :=
  (decide (3 ≤ i.doorClass) || i.doorEquivalent) && i.doorBallistic

/-- Source: Portaria 933/2006 [anexo] art. 3 n.º 1-2 (vigor 2017-07-25). Minimum conditions and security systems of an installation averbada a alvará de armeiro. -/
def art3Compliant (i : Installation) : Bool :=
  !i.alsoDwelling && i.restrictedAccess && i.masonryWallsConcreteRoofOrEquivalent && i.windowsBarred
  && doorOk i && i.hasInteriorArmazem
  && (decide (3 ≤ i.intrusionGrade) || i.intrusionEquivalent) && i.cctvFullCoverage

/-- An installation that doubles as a dwelling never complies, whatever its other features. -/
theorem dwelling_never_compliant (i : Installation) (h : i.alsoDwelling = true) :
    art3Compliant i = false := by
  simp [art3Compliant, h]

/-! ## Art. 5 — armazém -/

/-- Construction of an armazém (art. 5 n.º 2-3, 7). -/
structure Armazem where
  reinforcedConcrete : Bool
  wallCeilingThicknessCm : Nat
  hasPersonOpenings : Bool
  doorsOk : Bool            -- doors per art. 3 n.º 1 d)
  permanentCctv : Bool
  intrusionAlarmWithInteriorMotion : Bool

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 2-3 (vigor 2017-07-25). Armazém: reinforced concrete, walls and ceilings ≥ 20 cm, no openings for persons, doors per art. 3 n.º 1 d). -/
def armazemOk (a : Armazem) : Bool :=
  a.reinforcedConcrete && decide (20 ≤ a.wallCeilingThicknessCm) && !a.hasPersonOpenings && a.doorsOk

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 6 (vigor 2017-07-25). Armazém inside type-1 factory: requirements of n.º 2-3, waivable by the art. 2 n.º 3 dispensation. -/
def type1ArmazemOk (a : Armazem) (dispensed : Bool) : Bool := armazemOk a || dispensed

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 7 (vigor 2017-07-25). Classe D ammunition store: no openings, permanent CCTV and intrusion alarm with interior motion record. -/
def classDStoreOk (a : Armazem) : Bool :=
  !a.hasPersonOpenings && a.permanentCctv && a.intrusionAlarmWithInteriorMotion

/-- Where an item is kept when the installation is closed. -/
inductive Place | armazem | cofreSubstitute | elsewhere
  deriving DecidableEq, Repr

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 4 (vigor 2017-07-25). The cofre substitute is available only in sale installations where a casa-forte armazém cannot be built; cofre wall-fixed, EN 1143-1 grade ≥ 3 or equivalent. -/
def cofreSubstituteOk (saleInstallation casaForteImpossible wallFixed : Bool) (grade : Nat)
    (equivalent : Bool) : Bool :=
  saleInstallation && casaForteImpossible && wallFixed && (decide (3 ≤ grade) || equivalent)

/-- Kinds of item covered by art. 5. -/
inductive Item
  | weapon (producedOrRepairedUnderType1 : Bool)  -- essential part or finished weapon
  | ammunition
  | type1Accessory      -- accessories used in production / for repair under a type-1 alvará
  | relatedGoods (packedAndSeparate : Bool)  -- n.º 8 goods
  deriving DecidableEq, Repr

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 5, 8 (vigor 2017-07-25). Whether an item may be kept in the armazém (literal reading of n.º 5 for weapons). -/
def mayBeInArmazem : Item → Bool
  | .weapon t1 => t1
  | .ammunition => true
  | .type1Accessory => true
  | .relatedGoods ok => ok

/-- Source: Portaria 933/2006 [anexo] art. 5 n.º 1 (vigor 2017-07-25). When the installation is not operating, essential parts, finished weapons and ammunition must be in the armazém (or its n.º 4 substitute, when available). -/
def closedStorageOk (item : Item) (p : Place) (cofreAvailable : Bool) : Bool :=
  match item with
  | .weapon _ | .ammunition =>
    match p with
    | .armazem => mayBeInArmazem item
    | .cofreSubstitute => cofreAvailable
    | .elsewhere => false
  | _ =>
    match p with
    | .armazem => mayBeInArmazem item
    | _ => true

/-- Finding that depends on the reading: if art. 5 n.º 5 is general, a weapon not produced or
repaired under a type-1 alvará has no lawful place when the installation is closed, unless the n.º 4
cofre substitute is available. If n.º 5 covers only the type-1 armazém, there is no conflict. -/
theorem armazem_conflict (p : Place) :
    closedStorageOk (.weapon false) p false = false := by
  cases p <;> rfl

/-- With the cofre substitute available, the conflict disappears. -/
theorem cofre_resolves : closedStorageOk (.weapon false) .cofreSubstitute true = true := rfl

/-! ## Art. 9 — type 1 -/

structure Type1Site where
  exclusiveUse : Bool
  perimeterWallHeightCm : Nat
  wallMaterialOk : Bool
  hasDisplay : Bool
  maxDuctDiameterCm : Nat
  waterSewerProtected : Bool
  armazemDoorDelayTwoKeys : Bool
  reservedInspectionSpace : Bool

/-- Source: Portaria 933/2006 [anexo] art. 9 n.º 1 d) (vigor 2017-07-25). Ventilation/exhaust ducts at most 30 cm (also 13 n.º 2 b), 16 n.º 2 b)). -/
def ductsOk (maxDiameterCm : Nat) : Bool := decide (maxDiameterCm ≤ 30)

/-- Source: Portaria 933/2006 [anexo] art. 9 n.º 1-3 (vigor 2017-07-25). Specific conditions of a type-1 installation. -/
def type1Ok (s : Type1Site) : Bool :=
  s.exclusiveUse && decide (300 ≤ s.perimeterWallHeightCm) && s.wallMaterialOk && !s.hasDisplay
  && ductsOk s.maxDuctDiameterCm && s.waterSewerProtected && s.armazemDoorDelayTwoKeys
  && s.reservedInspectionSpace

/-! ## Arts. 13 and 16 — types 2 and 4 -/

/-- Source: Portaria 933/2006 [anexo] art. 13 n.º 2 (vigor 2017-07-25). Type 2: ram raid protection where possible, ducts ≤ 30 cm. -/
def type2Ok (ramRaidPossible hasRamRaid : Bool) (maxDuctCm : Nat) : Bool :=
  (!ramRaidPossible || hasRamRaid) && ductsOk maxDuctCm

/-- Source: Portaria 933/2006 [anexo] art. 16 n.º 2-3 (vigor 2017-07-25). Type 4: as type 2, and no class A weapon exposed or outside the casa-forte. -/
def type4Ok (ramRaidPossible hasRamRaid : Bool) (maxDuctCm : Nat)
    (classAExposed classAOutsideCasaForte : Bool) : Bool :=
  type2Ok ramRaidPossible hasRamRaid maxDuctCm && !classAExposed && !classAOutsideCasaForte

/-- Ram raid protection is never required where it is not possible. -/
theorem ramRaid_not_required (d : Nat) : type2Ok false false d = ductsOk d := by
  simp [type2Ok]

/-! ## Art. 18 — type 4 obligations -/

structure BlankUse where
  writtenTriplicateContract : Bool
  usedOnlyAtContractedActAndPlace : Bool
  /-- Hour at which the triplicate reached the PSP Direção Nacional. -/
  sentAtHour : Nat
  /-- Hour of use in the theatrical/cinematographic performance. -/
  useAtHour : Nat
  /-- Day/hour, weapon identification and number of blanks indicated. -/
  contentComplete : Bool
  registerUpdated : Bool
  accompaniedByHolderOrEmployee : Bool
  transportAndGuardSecured : Bool
  safetyBriefingGiven : Bool

/-- Source: Portaria 933/2006 [anexo] art. 18 a) (vigor 2017-07-25). Triplicate sent to the PSP at least 48 hours before use. -/
def noticeInTime (sent use : Nat) : Bool := decide (sent + 48 ≤ use)

/-- Source: Portaria 933/2006 [anexo] art. 18 (vigor 2017-07-25). All special obligations of a type-4 holder for one event. -/
def art18Ok (b : BlankUse) : Bool :=
  b.writtenTriplicateContract && b.usedOnlyAtContractedActAndPlace && noticeInTime b.sentAtHour b.useAtHour
  && b.contentComplete && b.registerUpdated && b.accompaniedByHolderOrEmployee
  && b.transportAndGuardSecured && b.safetyBriefingGiven

theorem notice_47h_late (t : Nat) : noticeInTime t (t + 47) = false := by
  simp [noticeInTime]

/-! ## Art. 20 — auctions in non-averbado places -/

/-- Source: Portaria 933/2006 [anexo] art. 20 n.º 2 (vigor 2017-07-25). Authorization requested at least 30 days before the planned auction. -/
def auctionRequestInTime (request auction : Date) : Bool :=
  decide (request.toDays + 30 ≤ auction.toDays)

/-- Source: Portaria 933/2006 [anexo] art. 20 n.º 1-2 (vigor 2017-07-25). An auction may take place: in the armeiro's own space, or in a place authorized beforehand by the PSP, requested in time and meeting the imposed measures. -/
def auctionVenueOk (ownSpace authorized extraMeasuresMet : Bool) (request auction : Date) : Bool :=
  ownSpace || (authorized && auctionRequestInTime request auction && extraMeasuresMet)

/-! ## Art. 21 — type 5 -/

/-- Source: Portaria 933/2006 [anexo] art. 21 n.º 1 (vigor 2017-07-25). Type-5 establishments sell only weapons destined to collection (class list illustrative). -/
def type5MaySell (destinedToCollection : Bool) : Bool := destinedToCollection

/-- Source: Portaria 933/2006 [anexo] art. 21 n.º 2 (vigor 2017-07-25). Auction communicated to the PSP at least 5 days before. -/
def type5AuctionNoticeOk (communication auction : Date) : Bool :=
  decide (communication.toDays + 5 ≤ auction.toDays)

inductive Buyer
  | collectorLicence
  | collectorsAssociation (hasMuseum : Bool)
  | armeiro (alvaraType : Nat)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 933/2006 [anexo] art. 21 n.º 3 (vigor 2017-07-25). Who may acquire weapons from a type-5 armeiro. -/
def mayBuyType5 : Buyer → Bool
  | .collectorLicence => true
  | .collectorsAssociation m => m
  | .armeiro t => decide (2 ≤ t ∧ t ≤ 5)
  | .other => false

/-- A type-1 armeiro (manufacturer) cannot buy at a type-5 sale. -/
theorem type1_cannot_buy : mayBuyType5 (.armeiro 1) = false := by decide

/-- The two auction periods differ: a type-5 auction outside its own space, communicated and requested 9 days ahead,
satisfies 21 n.º 2 but not 20 n.º 2. -/
theorem auction_periods_differ :
    type5AuctionNoticeOk ⟨2026, 1, 1⟩ ⟨2026, 1, 10⟩ = true ∧
    auctionVenueOk false true true ⟨2026, 1, 1⟩ ⟨2026, 1, 10⟩ = false := by decide

/-! ## Art. 23 — collections -/

inductive CollectionPlace
  | casaForte | wallCofre | domicile | museum (meetsConditions : Bool) | securityForces
  deriving DecidableEq, Repr

structure DomicileMeasures where
  cofreGrade : Nat
  cofreEquivalent : Bool
  doorClass : Nat
  doorEquivalent : Bool
  openingsBarred : Bool
  intrusionGrade : Nat
  intrusionEquivalent : Bool

/-- Source: Portaria 933/2006 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Domicile storage: grade-3 cofre, class-3 doors, barred openings, grade-3 intrusion detection. -/
def domicileOk (m : DomicileMeasures) : Bool :=
  (decide (3 ≤ m.cofreGrade) || m.cofreEquivalent) && (decide (3 ≤ m.doorClass) || m.doorEquivalent)
  && m.openingsBarred && (decide (3 ≤ m.intrusionGrade) || m.intrusionEquivalent)

/-- Source: Portaria 933/2006 [anexo] art. 23 n.º 1-3 (vigor 1900-01-01). Lawful keeping of a collection's firearms. -/
def collectionPlaceOk (p : CollectionPlace) (dom : DomicileMeasures) : Bool :=
  match p with
  | .casaForte | .wallCofre | .securityForces => true
  | .domicile => domicileOk dom
  | .museum ok => ok

/-! ## Art. 26 — federations, ranges and other entities -/

structure EntitySite where
  numWeapons : Nat
  casaForteGrade : Nat
  casaForteEquivalent : Bool
  cofreGrade : Nat
  cofreEquivalent : Bool
  cofreWallFixed : Bool
  doorClass : Nat
  doorEquivalent : Bool
  openingsBarred : Bool
  intrusionGrade : Nat
  intrusionEquivalent : Bool
  cctvOnCofreAccess : Bool

/-- Source: Portaria 933/2006 [anexo] art. 26 n.º 1 (vigor 2020-11-26). Casa-forte or fortificada of grade ≥ 3. -/
def entityCasaForteOk (s : EntitySite) : Bool := decide (3 ≤ s.casaForteGrade) || s.casaForteEquivalent

/-- Source: Portaria 933/2006 [anexo] art. 26 n.º 3 (vigor 2020-11-26). Cofre alternative: at most 25 weapons, grade-3 wall-fixed cofre, and measures a) to d). -/
def entityCofreOk (s : EntitySite) : Bool :=
  decide (s.numWeapons ≤ 25) && (decide (3 ≤ s.cofreGrade) || s.cofreEquivalent) && s.cofreWallFixed
  && (decide (3 ≤ s.doorClass) || s.doorEquivalent) && s.openingsBarred
  && (decide (3 ≤ s.intrusionGrade) || s.intrusionEquivalent) && s.cctvOnCofreAccess

/-- Source: Portaria 933/2006 [anexo] art. 26 n.º 1, 3 (vigor 2020-11-26). Weapons are lawfully kept in the casa-forte, or in the cofre alternative. -/
def entityStorageOk (useCofre : Bool) (s : EntitySite) : Bool :=
  if useCofre then entityCofreOk s else entityCasaForteOk s

/-- Source: Portaria 933/2006 [anexo] art. 26 n.º 4-5 (vigor 2020-11-26). During competitions a range may guard weapons only if the chapter's conditions are met and outsiders have no access. -/
def competitionGuardOk (conditionsMet outsidersExcluded : Bool) : Bool :=
  conditionsMet && outsidersExcluded

/-- Cliff at 25: the 26th weapon forces the casa-forte, however good the cofre and measures. -/
theorem cofre_cliff (s : EntitySite) (h : 26 ≤ s.numWeapons) : entityCofreOk s = false := by
  have : decide (s.numWeapons ≤ 25) = false := by simp; omega
  simp [entityCofreOk, this]

end Law.Acts.Portaria_933_2006.P007
