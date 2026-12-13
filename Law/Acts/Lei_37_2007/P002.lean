import Law.Common

/-!
# Lei n.º 37/2007 (tobacco law) - batch 002

## Formalized
* Art. 14-G (herbal smoking products): n.º 1 (the warning text on every individual and outer package), n.º 2 (front and back
  external surfaces, requirements of art. 11-A n.º 3), n.º 3 (30 % of the area), n.º 4 (forbidden elements and claims).
* Art. 15 (ban on sales): n.º 1 a) to e), n.º 2 (extension of a) to d) to further products), n.º 3 (loyalty techniques),
  n.º 5 (the notice at points of sale), n.º 6 (promotional or reduced-price packs).
* Art. 24 n.º 2 and 3 (the periodic report to the Assembleia da República: first one after three years, then every five).
* Art. 27 (joint liability for fines): n.º 1 to 5 as a table from the infringed provision to the jointly liable parties, and
  n.º 6 (the exemption of the owner or concessionaire of the advertising medium).

## Modelling choices and readings
* Art. 14-G n.º 3 "deve cobrir 30 %" is read as "at least 30 %" of the corresponding surface (the text gives no maximum).
  The warning is checked on each of the two surfaces (front and back) of each package. The areas are `Nat` (any common unit);
  `100 * warning >= 30 * surface`. The content of art. 11-A n.º 3 (font, position, etc.) and of art. 13 n.º 1 a), b), d)
  is not reproduced here: whether the package meets the former and carries any element of the latter are `Bool` inputs.
* Art. 15: the places of art. 4 n.º 1 that art. 15 n.º 1 a) names are the constructors of `Place`; `Place.other` stands for
  every other place. "Instalações referidas na alínea m)" is `Place.m`. The four infringements of n.º 1 b) i) and ii)
  (blocking device, inside the establishment, seen by the person in charge, not in access zones) are four `Bool`s, all
  required ("cumulativamente"). Art. 15 n.º 1 c) is the sale to someone under 18; the statute adds that age must be proved by
  photo ID, which is the means of proof and does not change who may not be sold to, so it is not a separate condition here.
  n.º 5 says "alínea c) do número anterior", but n.º 4 was revoked and the ban on selling to minors is in n.º 1 c); the notice
  is modelled as announcing that ban.
* Art. 15 n.º 2 extends a) to d) (not e)) to the items `Item.eCigNoNicotine` (e-cigarettes and components that are not in
  n.º 1), heated-tobacco devices and other devices or refills, rolling paper and narguilés (`Item.otherAccessory`).
  n.º 1 itself covers tobacco, herbal smoking products and nicotine e-cigarette cartridges, reservoirs and refills.
  `Item.eCigNicotine` is in both n.º 1 and n.º 2.
* Art. 15 n.º 3 applies to tobacco products, herbal smoking products and e-cigarettes (all e-cigarettes, not only the
  nicotine ones, since this paragraph does not repeat the restriction of n.º 1).
* Art. 27: provisions are identified by article (as written, e.g. "14-G"), paragraph (0 when the whole article is meant) and
  letter ("" when none). n.º 3 "o fabricante ou importador e o proprietário ... ou os titulares da exploração" is read as all
  four roles being liable (manufacturer, importer, owner of the premises, holder of the exploitation); a person is liable
  in whichever role applies to them. In n.º 6 the exemption is for the medium owner or concessionaire
  who prove they had no prior knowledge, and covers only the liability of n.º 4.
* Art. 24: dates are `Law.Date`; "três anos" and "cinco anos" add to the year (29 February is not treated specially).
  "Decorridos três anos" is read as: the report is due once the third anniversary is past.

## Findings
None.

## Left out
Art. 28 (competence and procedure) is triaged as organisational. Art. 24 n.º 1 (the statistical monitoring duty) has no
decidable condition.
-/

namespace Law.Acts.Lei_37_2007.P002

open Law

/-! ## Art. 14-G -/

/-- The health warning of art. 14-G n.º 1, verbatim. -/
def herbalWarningText : String := "Fumar este produto prejudica a sua saúde"

/-- One external surface (front or back) of a package. Areas are in any common unit. -/
structure Surface where
  /-- Total area of the surface. -/
  area : Nat
  /-- Area covered by the warning. -/
  warningArea : Nat
  /-- The wording printed on that surface. -/
  text : String

/-- A package of a herbal smoking product (individual or outer). -/
structure HerbalPack where
  front : Surface
  back : Surface
  /-- The warning meets the requirements of art. 11-A n.º 3 (a judgment about format, left as an input). -/
  meets11A3 : Bool
  /-- The pack includes an element or feature of art. 13 n.º 1 a), b) or d). -/
  hasArt13Element : Bool
  /-- The pack indicates that the product is free of additives or flavourings. -/
  claimsAdditiveFree : Bool

/-- Source: Lei 37/2007 [decreto] art. 14-G n.º 3 (vigor 2016-01-01). The warning covers at least 30 % of the surface. -/
def Surface.coversThirty (s : Surface) : Bool := decide (30 * s.area ≤ 100 * s.warningArea)

/-- Source: Lei 37/2007 [decreto] art. 14-G n.º 1 (vigor 2016-01-01). The surface carries the exact warning wording. -/
def Surface.hasWarning (s : Surface) : Bool := s.text == herbalWarningText

/-- Source: Lei 37/2007 [decreto] art. 14-G n.º 1, 2 and 3 (vigor 2016-01-01). The warning is on the front and back
external surfaces, with the prescribed text, covering 30 % of each, and meeting art. 11-A n.º 3. -/
def HerbalPack.warningOk (p : HerbalPack) : Bool :=
  p.front.hasWarning && p.back.hasWarning && p.front.coversThirty && p.back.coversThirty && p.meets11A3

/-- Source: Lei 37/2007 [decreto] art. 14-G n.º 4 (vigor 2016-01-01). The pack may not include art. 13 n.º 1 a), b), d)
elements or indicate absence of additives or flavourings. -/
def HerbalPack.contentOk (p : HerbalPack) : Bool := !p.hasArt13Element && !p.claimsAdditiveFree

/-- Source: Lei 37/2007 [decreto] art. 14-G n.º 1 to 4 (vigor 2016-01-01). A pack (individual or outer) complies. -/
def HerbalPack.compliant (p : HerbalPack) : Bool := p.warningOk && p.contentOk

/-- A warning covering exactly 30 % of both surfaces and complying otherwise is accepted, and 29 % is not. -/
theorem coversThirty_boundary :
    (Surface.coversThirty ⟨100, 30, ""⟩ = true) ∧ (Surface.coversThirty ⟨100, 29, ""⟩ = false) := by decide

/-- The 30 % rule is monotone in the area covered by the warning. -/
theorem coversThirty_mono (s : Surface) (k : Nat) (h : s.coversThirty = true) :
    ({ s with warningArea := s.warningArea + k } : Surface).coversThirty = true := by
  simp only [Surface.coversThirty, decide_eq_true_eq] at *
  omega

/-! ## Art. 15 -/

/-- Places of art. 4 n.º 1 named in art. 15 n.º 1 a); `m` stands for the installations of art. 4 n.º 1 m). -/
inductive Place where
  | a | d | e | f | g | h | i | r | v | aa | bb | m
  /-- Any other place. -/
  | other
  deriving DecidableEq, Repr

/-- What is sold. -/
inductive Item where
  /-- Tobacco products. -/
  | tobacco
  /-- Herbal smoking products. -/
  | herbalSmoking
  /-- E-cigarettes with a cartridge or reservoir (or refills) with nicotine liquid. -/
  | eCigNicotine
  /-- E-cigarettes and components not in the previous case. -/
  | eCigOther
  /-- Heated-tobacco devices and other devices or refills, rolling paper, narguilés (art. 15 n.º 2). -/
  | otherAccessory
  deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 1 (vigor 2018-01-01). Items covered by n.º 1. -/
def Item.inN1 : Item → Bool
  | .tobacco | .herbalSmoking | .eCigNicotine => true
  | _ => false

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 2 (vigor 2018-01-01). Items covered by the extension of n.º 2. -/
def Item.inN2 : Item → Bool
  | .eCigNicotine | .eCigOther | .otherAccessory => true
  | _ => false

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 3 (vigor 2018-01-01). Items covered by the loyalty ban: tobacco,
herbal smoking products and e-cigarettes. -/
def Item.inN3 : Item → Bool
  | .tobacco | .herbalSmoking | .eCigNicotine | .eCigOther => true
  | .otherAccessory => false

/-- The conditions of art. 15 n.º 1 b) i) and ii) on a vending machine. -/
structure Machine where
  /-- i) it has an electronic device or blocking system preventing access by under-18s. -/
  blocksMinors : Bool
  /-- ii) it is inside the commercial establishment. -/
  inside : Bool
  /-- ii) it can be seen by the person in charge of the establishment. -/
  seenByManager : Bool
  /-- ii) it is not in access zones, stairs, similar zones, or corridors of shopping centres or large stores. -/
  notInAccessZones : Bool

/-- A sale. -/
structure Sale where
  item : Item
  place : Place
  /-- The sale is made through a vending machine, with these characteristics. -/
  machine : Option Machine
  /-- The buyer is under 18. -/
  buyerUnder18 : Bool
  /-- Teleshopping, telephone or postal sale. -/
  viaTeleOrPostal : Bool
  /-- Sale over the Internet. -/
  viaInternet : Bool
  /-- The sale uses a database, electronic customer registry, loyalty card, points or prizes, or other loyalty technique. -/
  loyaltyTechnique : Bool

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 1 b) (vigor 2018-01-01). A machine sale is banned unless the machine meets all
requirements together. -/
def Machine.compliant (m : Machine) : Bool := m.blocksMinors && m.inside && m.seenByManager && m.notInAccessZones

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 1 a) to d) (vigor 2018-01-01). Cases a) to d) of the ban, ignoring which items
are covered. -/
def Sale.bannedAtoD (s : Sale) : Bool :=
  (s.place != .other)
  || (match s.machine with | some m => !m.compliant | none => false)
  || s.buyerUnder18
  || s.viaTeleOrPostal

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 1 and 2 (vigor 2018-01-01). The sale is prohibited by n.º 1 (a to e) or
by n.º 2 (a to d for the extended items). -/
def Sale.prohibited (s : Sale) : Bool :=
  (s.item.inN1 && (s.bannedAtoD || s.viaInternet)) || (s.item.inN2 && s.bannedAtoD)

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 3 (vigor 2018-01-01). Sales using loyalty techniques are prohibited. -/
def Sale.loyaltyProhibited (s : Sale) : Bool := s.item.inN3 && s.loyaltyTechnique

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 6 (vigor 2018-01-01). Promotional packs and reduced-price packs may not be
marketed. -/
def promoPackProhibited (isPromotionalOrReducedPrice : Bool) : Bool := isPromotionalOrReducedPrice

/-- The notice of art. 15 n.º 5. -/
structure Notice where
  /-- It announces the ban on sales to under-18s. -/
  announcesMinorBan : Bool
  /-- Printed in easily legible characters. -/
  legible : Bool
  /-- On a contrasting background. -/
  contrastingBackground : Bool
  /-- Posted visibly at the point of sale. -/
  visible : Bool

/-- Source: Lei 37/2007 [decreto] art. 15 n.º 5 (vigor 2018-01-01). A point of sale satisfies the notice duty (`none` is
no notice). -/
def noticeOk : Option Notice → Bool
  | none => false
  | some n => n.announcesMinorBan && n.legible && n.contrastingBackground && n.visible

/-- Sales over the Internet of a nicotine-free e-cigarette (n.º 2 items, not in n.º 1) are not covered by the ban of
art. 15: n.º 2 stops at d) and n.º 1 e) only reaches the nicotine products. This is the reading of the text, not
necessarily the intent. -/
theorem internet_eCigOther_not_prohibited (s : Sale) (h : s.item = .eCigOther)
    (hp : s.place = .other) (hm : s.machine = none) (hu : s.buyerUnder18 = false)
    (ht : s.viaTeleOrPostal = false) : s.prohibited = false := by
  simp [Sale.prohibited, Sale.bannedAtoD, h, hp, hm, hu, ht, Item.inN1, Item.inN2]

/-- Internet sales of the n.º 1 products are always prohibited. -/
theorem internet_n1_prohibited (s : Sale) (h : s.item.inN1 = true) (hi : s.viaInternet = true) :
    s.prohibited = true := by
  simp [Sale.prohibited, h, hi]

/-- A machine missing any of the four requirements makes a sale of an n.º 1 or n.º 2 item prohibited. -/
theorem machine_missing_requirement (s : Sale) (m : Machine) (hm : s.machine = some m)
    (hc : m.compliant = false) (hi : s.item.inN1 = true ∨ s.item.inN2 = true) : s.prohibited = true := by
  rcases hi with hi | hi <;> simp [Sale.prohibited, Sale.bannedAtoD, hm, hc, hi]

/-- Every sale to an under-18 buyer of a covered item is prohibited, whatever the channel. -/
theorem minor_prohibited (s : Sale) (hu : s.buyerUnder18 = true) (hi : s.item.inN1 = true ∨ s.item.inN2 = true) :
    s.prohibited = true := by
  rcases hi with hi | hi <;> simp [Sale.prohibited, Sale.bannedAtoD, hu, hi]

/-- The `eCigNicotine` item is covered by both paragraphs, so the extension of n.º 2 adds nothing for it. -/
theorem n2_adds_nothing_for_nicotine_ecig (s : Sale) (h : s.item = .eCigNicotine) :
    (s.item.inN1 && s.item.inN2) = true := by simp [h, Item.inN1, Item.inN2]

/-! ## Art. 24 -/

/-- `n` years after `d` (29 February is not special-cased). -/
def addYears (d : Date) (n : Nat) : Date := { d with y := d.y + n }

/-- Source: Lei 37/2007 [decreto] art. 24 n.º 3 (vigor 1900-01-01). The first report is due once three years have passed
since the law entered into force: the last day is the third anniversary. -/
def firstReportDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 3

/-- Source: Lei 37/2007 [decreto] art. 24 n.º 2 (vigor 1900-01-01). The next report is due five years after the previous
one ("de cinco em cinco anos"). -/
def nextReportDeadline (previousReport : Date) : Date := addYears previousReport 5

/-- Source: Lei 37/2007 [decreto] art. 24 n.º 2 and 3 (vigor 1900-01-01). The report is overdue on `today` when the
deadline has passed and no report has been delivered. -/
def reportOverdue (deadline today : Date) (delivered : Bool) : Bool := decide (deadline < today) && !delivered

/-- The reports are strictly spaced: each deadline falls after the report it follows. -/
theorem nextReportDeadline_after (d : Date) : d.key < (nextReportDeadline d).key := by
  simp [nextReportDeadline, addYears, Date.key]

/-! ## Art. 27 -/

/-- A provision whose infringement gives rise to a fine. `article` is as written ("9-A"); `para` is the n.º (0 when not
relevant); `letter` is the alínea ("" when none). -/
structure Provision where
  article : String
  para : Nat
  letter : String
  deriving DecidableEq, Repr

/-- The persons who may be jointly liable. -/
inductive Party where
  | manufacturer | importer
  | vendingMachineOwner | premisesDirector
  | premisesOwner | exploitationHolder
  | advertiser | professional | adAgency | otherAdvertisingEntity
  | mediaOwner | mediaConcessionaire | otherInMessage
  | sponsor | sponsored
  deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 1 (vigor 2016-01-01). The infringed provisions whose fines make the
manufacturer and importer jointly liable. -/
def inGroup1 (p : Provision) : Bool :=
  let a := p.article
  let n := p.para
  (a == "8" && n == 1) || (a == "9" && n == 6)
  || (a == "9-A" && ((1 ≤ n && n ≤ 7) || n == 10))
  || (a == "10" && (n == 2 || n == 4))
  || (a == "10-A" && (n == 1 || n == 4 || n == 5))
  || (a == "11" && 1 ≤ n && n ≤ 8)
  || a == "11-A" || a == "11-B" || a == "11-C" || a == "12" || a == "13"
  || (a == "13-A" && ((1 ≤ n && n ≤ 6) || n == 8 || n == 10 || n == 14))
  || (a == "13-B" && (n == 1 || n == 4))
  || a == "14"
  || (a == "14-B" && 1 ≤ n && n ≤ 3)
  || (a == "14-C" && ((1 ≤ n && n ≤ 4) || n == 6 || n == 8))
  || a == "14-D" || a == "14-E" || a == "14-F" || a == "14-G"
  || (a == "14-H" && (n == 1 || n == 2 || n == 4))

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 2 (vigor 2016-01-01). Art. 15 n.º 1 b) and art. 16 n.º 2: owner of the
vending machine and the person in effective charge of the space. -/
def inGroup2 (p : Provision) : Bool :=
  (p.article == "15" && p.para == 1 && p.letter == "b") || (p.article == "16" && p.para == 2)

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 3 (vigor 2016-01-01). Art. 17. -/
def inGroup3 (p : Provision) : Bool := p.article == "17"

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 4 (vigor 2016-01-01). Art. 15 n.º 1 d), art. 16 n.os 1, 5, 6, 8, 9, 10 and
11, and art. 19. -/
def inGroup4 (p : Provision) : Bool :=
  (p.article == "15" && p.para == 1 && p.letter == "d")
  || (p.article == "16" && (p.para == 1 || p.para == 5 || p.para == 6 || (8 ≤ p.para && p.para ≤ 11)))
  || p.article == "19"

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 5 (vigor 2016-01-01). Art. 18. -/
def inGroup5 (p : Provision) : Bool := p.article == "18"

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 1 to 5 (vigor 2016-01-01). The parties jointly liable for the fine for
infringing `p` (before the exemption of n.º 6). -/
def jointlyLiable (p : Provision) (q : Party) : Bool :=
  (inGroup1 p && (q == .manufacturer || q == .importer))
  || (inGroup2 p && (q == .vendingMachineOwner || q == .premisesDirector))
  || (inGroup3 p && (q == .manufacturer || q == .importer || q == .premisesOwner || q == .exploitationHolder))
  || (inGroup4 p && (q == .advertiser || q == .professional || q == .adAgency || q == .otherAdvertisingEntity
        || q == .mediaOwner || q == .mediaConcessionaire || q == .otherInMessage))
  || (inGroup5 p && (q == .sponsor || q == .sponsored))

/-- Source: Lei 37/2007 [decreto] art. 27 n.º 4 and 6 (vigor 2016-01-01). Liability after the n.º 6 exemption: the medium
owner or concessionaire is released, for n.º 4 infringements, if they show no prior knowledge of the message. -/
def liable (p : Provision) (q : Party) (provedNoPriorKnowledge : Bool) : Bool :=
  jointlyLiable p q && !(inGroup4 p && (q == .mediaOwner || q == .mediaConcessionaire) && provedNoPriorKnowledge)

/-- The groups of n.º 1, 2, 3, 4 and 5 never overlap on one provision, so each fine has a single list of liable parties. -/
theorem groups_disjoint (p : Provision) :
    ¬ (inGroup1 p = true ∧ inGroup2 p = true) ∧ ¬ (inGroup1 p = true ∧ inGroup3 p = true) ∧
    ¬ (inGroup1 p = true ∧ inGroup4 p = true) ∧ ¬ (inGroup1 p = true ∧ inGroup5 p = true) ∧
    ¬ (inGroup2 p = true ∧ inGroup3 p = true) ∧ ¬ (inGroup2 p = true ∧ inGroup4 p = true) ∧
    ¬ (inGroup2 p = true ∧ inGroup5 p = true) ∧ ¬ (inGroup3 p = true ∧ inGroup4 p = true) ∧
    ¬ (inGroup3 p = true ∧ inGroup5 p = true) ∧ ¬ (inGroup4 p = true ∧ inGroup5 p = true) := by
  obtain ⟨a, n, l⟩ := p
  simp only [inGroup1, inGroup2, inGroup3, inGroup4, inGroup5]
  by_cases h8 : a = "8" <;> by_cases h9 : a = "9" <;> by_cases h9a : a = "9-A" <;> by_cases h10 : a = "10" <;>
    by_cases h15 : a = "15" <;> by_cases h16 : a = "16" <;> by_cases h17 : a = "17" <;>
    by_cases h18 : a = "18" <;> by_cases h19 : a = "19" <;> (try simp_all) <;> (try omega)

/-- The exemption of n.º 6 never helps parties other than the owner and concessionaire of the medium. -/
theorem exemption_only_media (p : Provision) (q : Party) (h : q ≠ .mediaOwner ∧ q ≠ .mediaConcessionaire) :
    liable p q true = jointlyLiable p q := by
  obtain ⟨h1, h2⟩ := h
  simp [liable, h1, h2]

/-- The exemption is only for the n.º 4 infringements: a medium owner liable under n.º 1 to 3 or 5 is not released. -/
theorem exemption_not_outside_group4 (p : Provision) (q : Party) (h : inGroup4 p = false) :
    liable p q true = jointlyLiable p q := by
  simp [liable, h]

end Law.Acts.Lei_37_2007.P002
