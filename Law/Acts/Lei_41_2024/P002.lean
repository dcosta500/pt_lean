import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 41/2024 (Pillar Two, imposto complementar) — batch 002: definitions and qualifying net income

## Formalized
* Art. 3 (Definições), n.º 1 points 1) to 45), n.ºs 2 and 3: the definitions that have a decidable test. Each
  definition is a Boolean function whose arguments are the facts the statute tests. The numbers are: minimum rate 15 %
  (point 15), 75 000 000 EUR distortion threshold (point 27), 20 % (point 22), 95 % and 85 % (point 30), 10 %
  (n.º 3 point 3), four years (point 39), 1 July 2021 (point 43).
* Art. 11 (Determinação do resultado líquido admissível), n.ºs 1 to 4, including the 1 000 000 EUR threshold of n.º 2 c).

## Modelling choices
* Money in cents (`Cents`), rates in milli-percent (`Rate`). A group is described by the jurisdiction of the
  ultimate parent entity and the jurisdictions of all its entities and permanent establishments.
* Facts the statute leaves to judgment ("quase totalidade", "exclusivamente ou quase exclusivamente", "razoavelmente
  viável", "fiáveis", equivalence to the Directive or the OECD rules, "administrado de forma coerente") are `Bool`
  inputs. Facts about other articles (excluded entity, covered tax, art. 12 to 15 adjustments) are inputs too.
* "na medida em que" (to the extent that) in points 12), 38) and n.º 2 is modelled at the level of the whole entity or
  income item, as a yes/no test; the statute allows the test to be applied item by item, which callers do by calling
  the function once per item.
* Lists introduced by "cumulativamente" or "todas as seguintes condições" (points 9, 10, 11, 18, 31, 44) are
  conjunctions. Lists ending in "; ou" or "; e" before the last item follow that connective.
* Point 6): a), b), c), d) are tried in that order; d) applies only when none of a) to c) applies ("se a entidade-mãe
  final não elaborar demonstrações financeiras conforme descrito nalguma das alíneas anteriores").
* Point 13) d): "não descrita nas alíneas anteriores" is modelled as: none of a) to c) holds.
* Point 36) is encoded by `qualifyingNetIncome` (art. 11 n.º 1).

## Readings
* Point 22): "mais de 20 % dos interesses de propriedade sobre os seus lucros" is read as the profits of the
  entity-parent itself held outside the group; the strict `>` is used.
* Point 24): "que não seja" is read as governing only "uma entidade excluída", so the point lists
  three kinds of parent entity (`isParentEntity`). The reading in which it governs the whole list is
  `isParentEntityExclusionList`; `parent_entity_readings_differ` gives a case where they differ.
* Point 27): "variação agregada superior a 75 000 000 EUR" is read as the absolute value of the aggregate variation, so
  that a variation in either direction counts. If only increases were meant, `significantDistortion` is too wide.
* Point 38): the list a) to d) ends in "; ou", so it is read as alternatives (`qualifiedImputationTax`). The cumulative
  reading (a) and one of b), c), d)) is `qualifiedImputationTaxCumulative`; `imputation_readings_differ` gives a case
  where they differ.
* n.º 3 point 3): "menos de 10 % dos lucros, do capital ou reservas ou dos direitos de voto" is read as less than 10 %
  on each of the four measures. `portfolioInterestAny` is the "any one measure" reading.
* Art. 11 n.º 2 c): each permanent difference above 1 000 000 EUR must be adjusted; smaller ones need not be. The
  statute does not say whether the 1 000 000 EUR is per item or per principle; per difference is used.
* Point 39): "no prazo de quatro anos a contar da data" is read as: due on or before the day four years after the date
  on which the right was acquired (`Law.Prazos.addMonths` 48).
* Point 40): the amount of a partly refundable credit not paid within four years is the non-qualified part.

## Findings
* `parent_entity_exclusions_vacuous` (point 24, depends on the reading): "Entidade-mãe" is "uma
  entidade-mãe final que não seja uma entidade excluída, uma entidade-mãe intermédia ou uma
  entidade-mãe parcialmente detida". If "que não seja" governs the whole list
  (`isParentEntityExclusionList`), the last two exclusions never apply, because points 20) and 22)
  already say that those entities are not an ultimate parent entity. If it governs only "uma
  entidade excluída", the point lists three kinds of parent entity and nothing is empty. Arts. 5 n.º
  1 and 6 n.º 1 need the second reading: they charge the IIR on intermediate and partially-owned
  parent entities and compute the tax due "nos termos do artigo anterior por uma entidade-mãe". It
  is the one in `isParentEntity`.

## Left out
Points 8), 16), 45) (cross-references to arts. 23 and 45), n.º 3 points 1), 2), 4) (verbal definitions with no test),
and the content of the concepts that other articles define (covered taxes, excluded entities, art. 12 to 15
adjustments).
-/

namespace Law.Acts.Lei_41_2024.P002

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-- Whole percent to milli-percent. -/
def pct (x : Int) : Rate := 1000 * x

/-- Tag for a jurisdiction; Portugal is the tag `portugal`. -/
abbrev Jur := Nat
def portugal : Jur := 0

/-! ## Groups -/

/-- A group, seen from the point of view of the places where it is located. `locs` lists the jurisdiction of every
constituent entity and permanent establishment, the ultimate parent entity included. -/
structure GroupFacts where
  upeLoc : Jur
  locs : List Jur

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 4) (vigor 1900-01-01). MNE group: at least one entity or permanent establishment not in the jurisdiction of the ultimate parent entity. -/
def isMNEGroup (g : GroupFacts) : Bool := g.locs.any (fun l => l != g.upeLoc)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 5) (vigor 1900-01-01). Large domestic group: every constituent entity is located in Portugal. -/
def isLargeDomesticGroup (g : GroupFacts) : Bool := g.locs.all (fun l => l == portugal)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 1) (vigor 1900-01-01). Entity: a legal person or other legal arrangement that prepares separate financial accounts. -/
def isEntity (legalPersonOrArrangement preparesSeparateAccounts : Bool) : Bool :=
  legalPersonOrArrangement && preparesSeparateAccounts

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 2) (vigor 1900-01-01). Constituent entity: an entity of an MNE group or of a large domestic group, or a permanent establishment of a main entity that is part of an MNE group. -/
def isConstituentEntity (entityInGroup groupIsMNE groupIsLDG isPEOfMainEntity mainEntityGroupIsMNE : Bool) : Bool :=
  (entityInGroup && (groupIsMNE || groupIsLDG)) || (isPEOfMainEntity && mainEntityGroupIsMNE)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 3) (vigor 1900-01-01). Group: a) entities related by ownership or control (including those left out of the consolidation for size, materiality or being held for sale), or b) an entity with permanent establishments that is not part of a group under a). -/
def isGroup (relatedByOwnershipOrControl entityWithPEs partOfGroupUnderA : Bool) : Bool :=
  relatedByOwnershipOrControl || (entityWithPEs && !partOfGroupUnderA)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 14) (vigor 1900-01-01). Ultimate parent entity: a) holds, directly or indirectly, a controlling interest in another entity and is not itself held through a controlling interest of another entity, or b) the main entity of a group under point 3) b). -/
def isUltimateParentEntity (holdsControllingInterest heldByControllingEntity isMainEntityOfGroupB : Bool) : Bool :=
  (holdsControllingInterest && !heldByControllingEntity) || isMainEntityOfGroupB

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 21) (vigor 1900-01-01). Controlling interest: the holder must consolidate line by line under an acceptable accounting standard, or would have to if it prepared consolidated statements; a main entity holds the controlling interests in its permanent establishments. -/
def hasControllingInterest (mustConsolidateLineByLine wouldHaveToConsolidate isMainEntityHoldingItsPE : Bool) : Bool :=
  mustConsolidateLineByLine || wouldHaveToConsolidate || isMainEntityHoldingItsPE

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 23) (vigor 1900-01-01). Ownership interest: any equity interest giving rights over the profits, capital or reserves of an entity or permanent establishment. -/
def isOwnershipInterest (rightsOverProfits rightsOverCapital rightsOverReserves : Bool) : Bool :=
  rightsOverProfits || rightsOverCapital || rightsOverReserves

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 41) (vigor 1900-01-01). Main entity: an entity that includes in its financial statements the financial accounting net result of a permanent establishment. -/
def isMainEntity (includesPEResultInItsStatements : Bool) : Bool := includesPEResultInItsStatements

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 42) (vigor 1900-01-01). Owning constituent entity: a constituent entity holding, directly or indirectly, an ownership interest in another constituent entity of the same group. -/
def isOwningConstituentEntity (isCE holdsInterestInOtherCEOfSameGroup : Bool) : Bool :=
  isCE && holdsInterestInOtherCEOfSameGroup

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 20) (vigor 1900-01-01). Intermediate parent entity: a constituent entity holding an ownership interest in another constituent entity of the same group that is not an ultimate parent entity, partially-owned parent entity, permanent establishment or investment entity (insurance investment entities included). -/
def isIntermediateParentEntity (isCE holdsInterestInOtherCE isUPE isPOPE isPE isInvestmentEntity : Bool) : Bool :=
  isCE && holdsInterestInOtherCE && !isUPE && !isPOPE && !isPE && !isInvestmentEntity

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 22) (vigor 1900-01-01). Partially-owned parent entity: a constituent entity, not an ultimate parent entity, permanent establishment or investment entity, holding an ownership interest in another constituent entity of the group, with more than 20 % of the interests in its profits held by persons outside the group. `outsideShare` in milli-percent. -/
def isPartiallyOwnedParentEntity (isCE holdsInterestInOtherCE isUPE isPE isInvestmentEntity : Bool)
    (outsideShare : Rate) : Bool :=
  isCE && !isUPE && !isPE && !isInvestmentEntity && holdsInterestInOtherCE && decide (outsideShare > pct 20)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 24) (vigor 1900-01-01). Parent entity, as arts. 5 n.º 1
and 6 n.º 1 use the term: one of three kinds, where "que não seja uma entidade excluída" qualifies
only the first. -/
def isParentEntity (isUPE isExcluded isIntermediate isPOPE : Bool) : Bool :=
  (isUPE && !isExcluded) || isIntermediate || isPOPE

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 24) (vigor 1900-01-01). The other reading of the same
words: an ultimate parent entity that is none of the three listed. -/
def isParentEntityExclusionList (isUPE isExcluded isIntermediate isPOPE : Bool) : Bool :=
  isUPE && !isExcluded && !isIntermediate && !isPOPE

/-- For an intermediate parent entity the two readings of point 24) differ: it is a parent entity if
the point lists three kinds, and it is not if "que não seja" governs the whole list. -/
theorem parent_entity_readings_differ :
    isParentEntity false false true false = true ∧
      isParentEntityExclusionList false false true false = false := by
  decide

/-- Finding (point 24, read as a list of exclusions). Given the definitions of points 20) and 22)
(neither can be an ultimate parent entity), the exclusions of intermediate and partially-owned
parent entities in the definition of parent entity never apply: the definition equals "ultimate
parent entity that is not an excluded entity". -/
theorem parent_entity_exclusions_vacuous
    (isCE holdsInterest isUPE isPE isInv isExcluded : Bool) (outsideShare : Rate) :
    isParentEntityExclusionList isUPE isExcluded
        (isIntermediateParentEntity isCE holdsInterest isUPE false isPE isInv)
        (isPartiallyOwnedParentEntity isCE holdsInterest isUPE isPE isInv outsideShare)
      = (isUPE && !isExcluded) := by
  cases isUPE <;>
    simp [isParentEntityExclusionList, isIntermediateParentEntity, isPartiallyOwnedParentEntity]

/-- No group is both an MNE group and a large domestic group, once the ultimate parent entity is one of the entities of the group. -/
theorem mne_and_large_domestic_exclusive (g : GroupFacts) (h : g.upeLoc ∈ g.locs) :
    ¬ (isMNEGroup g = true ∧ isLargeDomesticGroup g = true) := by
  intro ⟨h1, h2⟩
  unfold isMNEGroup at h1
  unfold isLargeDomesticGroup at h2
  simp only [List.any_eq_true, List.all_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at h1 h2
  obtain ⟨l, hl, hne⟩ := h1
  have a := h2 l hl
  have b := h2 g.upeLoc h
  exact hne (a.trans b.symm)

/-- A group whose entities, ultimate parent entity included, all sit in one jurisdiction other than Portugal is neither an MNE group nor a large domestic group: the two definitions do not cover all groups. -/
theorem single_foreign_jurisdiction_group_is_neither :
    isMNEGroup ⟨5, [5, 5]⟩ = false ∧ isLargeDomesticGroup ⟨5, [5, 5]⟩ = false := by
  decide

/-! ## Accounting standards, consolidated statements, fiscal year -/

/-- The accounting frameworks of point 25), plus every other framework. -/
inductive GaapOrigin
  | australia | brazil | canada | euMemberState | eeaMemberState | hongKongSAR | japan | mexico
  | newZealand | china | india | korea | russia | singapore | switzerland | unitedKingdom | unitedStates
  | notListed
  deriving DecidableEq, Repr

inductive AccountingStandard
  | ifrs                -- Normas Internacionais de Relato Financeiro
  | ifrsAsAdoptedByEU   -- NIRF adotadas pela União Europeia nos termos do Regulamento (CE) n.º 1606/2002
  | gaap (origin : GaapOrigin)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 25) (vigor 1900-01-01). Acceptable financial accounting standard: IFRS, EU-adopted IFRS, and the generally accepted accounting principles of the listed jurisdictions. -/
def isAcceptableStandard : AccountingStandard → Bool
  | .ifrs => true
  | .ifrsAsAdoptedByEU => true
  | .gaap .notListed => false
  | .gaap _ => true

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 26) (vigor 1900-01-01). Authorised financial accounting standard of an entity: generally accepted principles permitted by the body with legal authority to prescribe, establish or accept accounting standards in the entity's jurisdiction. -/
def isAuthorisedStandard (permittedByBodyInEntityJurisdiction bodyHasLegalAuthority : Bool) : Bool :=
  permittedByBodyInEntityJurisdiction && bodyHasLegalAuthority

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 27) (vigor 1900-01-01). Significant distortion of competition: the aggregate variation in a fiscal year, against the value under IFRS or EU-adopted IFRS, exceeds 75 000 000 EUR (absolute value; cents). -/
def significantDistortion (aggregateVariation : Cents) : Bool :=
  decide (aggregateVariation.natAbs > (eur 75000000).natAbs)

theorem distortion_threshold :
    significantDistortion (eur 75000000) = false ∧ significantDistortion (eur 75000000 + 1) = true ∧
    significantDistortion (-(eur 75000000)) = false ∧ significantDistortion (-(eur 75000000) - 1) = true := by
  decide

/-- Facts about the statements prepared by an ultimate parent entity (point 6). -/
structure UpeStatements where
  preparedUnderAcceptableStandard : Bool
  consolidatesAsSingleEconomicUnit : Bool   -- a): assets, liabilities, income, expenses and cash flows of entity and controlled entities
  groupUnderPoint3b : Bool                  -- b): the group is a point 3) b) group
  adjustedToAvoidDistortion : Bool          -- c)
  hypotheticalUnderAcceptableStandard : Bool        -- d) i)
  hypotheticalUnderOtherStandardAdjusted : Bool     -- d) ii)

/-- The limb of point 6) that the statements fall under. -/
inductive ConsolidatedKind
  | a | b | c | dI | dII | none
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 6) (vigor 1900-01-01). Consolidated financial statements: a) under an acceptable standard, as one economic unit; b) under an acceptable standard, for a point 3) b) group; c) not under an acceptable standard but adjusted to avoid significant distortion; d) if none of those, the statements that would have been prepared under (i) an acceptable standard or (ii) another standard adjusted to avoid significant distortion. -/
def consolidatedKind (s : UpeStatements) : ConsolidatedKind :=
  if s.preparedUnderAcceptableStandard && s.consolidatesAsSingleEconomicUnit then .a
  else if s.preparedUnderAcceptableStandard && s.groupUnderPoint3b then .b
  else if !s.preparedUnderAcceptableStandard && s.adjustedToAvoidDistortion then .c
  else if s.hypotheticalUnderAcceptableStandard then .dI
  else if s.hypotheticalUnderOtherStandardAdjusted then .dII
  else .none

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 7) (vigor 1900-01-01). Fiscal year: the accounting period for which the ultimate parent entity prepares consolidated statements, or, if it prepares none, the calendar year (given by its first and last day). -/
def fiscalYear (consolidatedPeriod : Option (Date × Date)) (calendarYear : Nat) : Date × Date :=
  match consolidatedPeriod with
  | some p => p
  | none => (⟨calendarYear, 1, 1⟩, ⟨calendarYear, 12, 31⟩)

/-! ## Public entity, international organisation, non-profit -/

structure PublicEntityFacts where
  partOfStateOrWhollyOwned : Bool            -- a), incl. political subdivision or local authority
  businessActivityOutsideAssetManagement : Bool   -- b): any business activity other than the one allowed by ii)
  mainObjectivePublicFunctions : Bool        -- b) i)
  mainObjectiveManageStateAssets : Bool      -- b) ii)
  accountableAndReportsAnnuallyToState : Bool    -- c)
  assetsRevertToStateOnDissolution : Bool    -- d)
  incomeDistributedOnlyToState : Bool        -- d), to the extent income is distributed
  anyIncomeToPrivatePersonsOrNonPublicEntities : Bool  -- d)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 9) (vigor 1900-01-01). Public entity: cumulatively a) part of or wholly owned by a State, b) no business activity (except the asset management of ii)) and as main objective public functions or managing and investing State assets, c) accountable to the State with annual reports, d) assets revert to the State and income goes only to the State. -/
def isPublicEntity (f : PublicEntityFacts) : Bool :=
  f.partOfStateOrWhollyOwned
  && (!f.businessActivityOutsideAssetManagement && (f.mainObjectivePublicFunctions || f.mainObjectiveManageStateAssets))
  && f.accountableAndReportsAnnuallyToState
  && (f.assetsRevertToStateOnDissolution && f.incomeDistributedOnlyToState
      && !f.anyIncomeToPrivatePersonsOrNonPublicEntities)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 10) (vigor 1900-01-01). International organisation: an intergovernmental organisation (or a body wholly owned by one) that cumulatively a) is composed essentially of States, b) has a headquarters agreement with its jurisdiction, c) is barred by law or statute from letting income go to private persons or non-public entities. -/
def isInternationalOrganisation (intergovernmentalOrWhollyOwnedBody composedEssentiallyOfStates hasHeadquartersAgreement
    barredFromPrivateIncome : Bool) : Bool :=
  intergovernmentalOrWhollyOwnedBody && composedEssentiallyOfStates && hasHeadquartersAgreement && barredFromPrivateIncome

/-- The kinds of use of income or assets that point 11) d) allows. -/
inductive PrivateBenefit
  | charitableActivities | reasonableRemuneration | fairMarketValuePurchase | other
  deriving DecidableEq, Repr

structure NonProfitFacts where
  establishedForListedPurposes : Bool          -- a), exclusively
  almostAllIncomeTaxExempt : Bool              -- b), "quase totalidade"
  hasMembersWithEconomicInterest : Bool        -- c)
  benefitsToPrivatePersons : List PrivateBenefit   -- d)
  assetsOnWindingUpGoToNonProfitOrState : Bool -- e)
  unrelatedBusinessActivity : Bool             -- f)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 11) (vigor 1900-01-01). Non-profit organisation: cumulatively a) exclusively for the listed purposes, b) almost all related income exempt, c) no members with an economic interest in income or assets, d) no distribution to private persons except charitable activity, reasonable remuneration or fair market value purchases, e) assets on winding up go to a non-profit or the State, f) no unrelated business activity. -/
def isNonProfitOrganisation (f : NonProfitFacts) : Bool :=
  f.establishedForListedPurposes && f.almostAllIncomeTaxExempt && !f.hasMembersWithEconomicInterest
  && f.benefitsToPrivatePersons.all (fun b => b != .other)
  && f.assetsOnWindingUpGoToNonProfitOrState && !f.unrelatedBusinessActivity

/-! ## Transparent entities and permanent establishments -/

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 12) (vigor 1900-01-01). Transparent entity: transparent for tax in the jurisdiction where it was created, unless it is tax resident in another jurisdiction and its income is subject to a covered tax there. -/
def isTransparentEntity (transparentInJurisdictionOfCreation residentElsewhere subjectToCoveredTaxThere : Bool) : Bool :=
  transparentInJurisdictionOfCreation && !(residentElsewhere && subjectToCoveredTaxThere)

inductive TransparencyClass
  | fiscallyTransparent | reverseHybrid
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 2 1) (vigor 1900-01-01). A transparent entity is "fiscally transparent" to the extent it is transparent in the owner's jurisdiction, and a "reverse hybrid" to the extent it is not. -/
def transparencyClass (transparentInOwnerJurisdiction : Bool) : TransparencyClass :=
  if transparentInOwnerJurisdiction then .fiscallyTransparent else .reverseHybrid

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 2 2) (vigor 1900-01-01). Tax-transparent entity: its income, expenses, profits or losses are treated as those of the direct owner in proportion to the owner's interest (stake in milli-percent; result in units of 10⁻⁵ cent). -/
def attributedToDirectOwner (amount : Cents) (stake : Rate) : Int := scaled amount stake

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 2 3) (vigor 1900-01-01). Hybrid entity: treated as a separate entity for income tax where it is located but as transparent in the jurisdiction of its owner. -/
def isHybridEntity (separateEntityWhereLocated transparentInOwnerJurisdiction : Bool) : Bool :=
  separateEntityWhereLocated && transparentInOwnerJurisdiction

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 2 4) (vigor 1900-01-01). An ownership interest is held through a fiscally transparent structure if it is held indirectly through a (non-empty) chain of fiscally transparent entities; the list says whether each link is fiscally transparent. -/
def heldThroughTransparentStructure (heldIndirectly : Bool) (chainIsFiscallyTransparent : List Bool) : Bool :=
  heldIndirectly && !chainIsFiscallyTransparent.isEmpty && chainIsFiscallyTransparent.all id

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 2 5) (vigor 1900-01-01). A constituent entity with no tax residence and not subject to a covered tax or qualified domestic top-up tax on the basis of place of management, creation or similar is a transparent and fiscally transparent entity to the extent that its owners' jurisdiction treats it as transparent, it has no fixed place where created, and its income is not attributable to a permanent establishment. -/
def isStatelessTransparent (notTaxResident notSubjectToCoveredTaxOrQDMTT ownersJurisdictionTreatsAsTransparent
    noFixedPlaceInJurisdictionOfCreation notAttributableToPE : Bool) : Bool :=
  notTaxResident && notSubjectToCoveredTaxOrQDMTT && ownersJurisdictionTreatsAsTransparent
  && noFixedPlaceInJurisdictionOfCreation && notAttributableToPE

structure PEFacts where
  fixedPlaceOrOtherReality : Bool
  applicableTreatyInForce : Bool
  treatedAsPEUnderTreaty : Bool
  jurisdictionTaxesAsOECDModelArt7 : Bool        -- a): provision like art. 7 of the OECD Model
  jurisdictionTaxesNetIncomeAsResidents : Bool   -- b)
  jurisdictionHasCorporateIncomeTax : Bool
  wouldBePEUnderOECDModel : Bool                 -- c)
  jurisdictionWouldHaveRightToTaxUnderModelArt7 : Bool   -- c)
  operationsOutsideJurisdictionOfOwnerEntity : Bool      -- d)
  jurisdictionOfPEExemptsTheIncome : Bool        -- d)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 13) (vigor 1900-01-01). Permanent establishment: a) under an applicable treaty in force, where the jurisdiction taxes the attributable income like art. 7 of the OECD Model; b) with no treaty in force, where the jurisdiction taxes the income on a net basis as for residents; c) where the jurisdiction has no corporate income tax, what would be a permanent establishment under the OECD Model and the jurisdiction would have the right to tax; d) otherwise, a fixed place through which operations are conducted outside the jurisdiction of the owning entity, where that jurisdiction exempts the income. -/
def isPermanentEstablishment (f : PEFacts) : Bool :=
  let a := f.fixedPlaceOrOtherReality && f.applicableTreatyInForce && f.treatedAsPEUnderTreaty && f.jurisdictionTaxesAsOECDModelArt7
  let b := f.fixedPlaceOrOtherReality && !f.applicableTreatyInForce && f.jurisdictionTaxesNetIncomeAsResidents
  let c := f.fixedPlaceOrOtherReality && !f.jurisdictionHasCorporateIncomeTax && f.wouldBePEUnderOECDModel
           && f.jurisdictionWouldHaveRightToTaxUnderModelArt7
  let d := f.fixedPlaceOrOtherReality && f.operationsOutsideJurisdictionOfOwnerEntity && f.jurisdictionOfPEExemptsTheIncome
  a || b || c || (!(a || b || c) && d)

/-! ## Rates and low-tax tests -/

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 15) (vigor 1900-01-01). Minimum tax rate: 15 % (15 000 milli-percent). -/
def minimumTaxRate : Rate := pct 15

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 35) (vigor 1900-01-01). Low-tax jurisdiction: the group has positive qualifying net income of the constituent entities located there and an effective tax rate below the minimum rate. -/
def isLowTaxJurisdiction (qualifyingNetIncomeOfJurisdiction : Cents) (effectiveRate : Rate) : Bool :=
  decide (0 < qualifyingNetIncomeOfJurisdiction) && decide (effectiveRate < minimumTaxRate)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 19) (vigor 1900-01-01). Low-taxed constituent entity: a) located in a low-tax jurisdiction, or b) stateless, with positive qualifying net income for the fiscal year and an effective rate below the minimum rate. -/
def isLowTaxedConstituentEntity (isCE locatedInLowTaxJurisdiction isStateless : Bool) (qualifyingNetIncome : Cents)
    (effectiveRate : Rate) : Bool :=
  isCE && (locatedInLowTaxJurisdiction
    || (isStateless && decide (0 < qualifyingNetIncome) && decide (effectiveRate < minimumTaxRate)))

/-- The 15 % rate is a cliff: an effective rate of exactly 15 % is not low, 14,999 % is, and a zero or negative income is never low-tax. -/
theorem low_tax_jurisdiction_cliff :
    isLowTaxJurisdiction 1 (minimumTaxRate - 1) = true ∧ isLowTaxJurisdiction 1 minimumTaxRate = false
    ∧ isLowTaxJurisdiction 0 0 = false := by
  decide

/-! ## Qualified regimes -/

/-- Equivalence benchmark of the qualified regimes: the Directive for jurisdictions bound by it, the OECD model rules for the others. -/
def meetsBenchmark (boundByDirective matchesDirective matchesModelRules : Bool) : Bool :=
  if boundByDirective then matchesDirective else matchesModelRules

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 18) (vigor 1900-01-01). Qualified IIR: domestic rules, with no benefits tied to them, that cumulatively a) are equivalent to the Directive (or OECD model rules) under which the parent calculates and pays its share of the top-up tax of low-taxed entities and b) are administered consistently with them. -/
def isQualifiedIIR (grantsNoBenefit boundByDirective equivalentToDirective equivalentToModel
    administeredConsistentlyDirective administeredConsistentlyModel : Bool) : Bool :=
  grantsNoBenefit && meetsBenchmark boundByDirective equivalentToDirective equivalentToModel
  && meetsBenchmark boundByDirective administeredConsistentlyDirective administeredConsistentlyModel

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 44) (vigor 1900-01-01). Qualified UTPR: domestic rules, with no benefits tied to them, that cumulatively a) are equivalent to the Directive (or OECD model rules) under which the jurisdiction collects its share of the top-up tax not collected through a qualified IIR and b) are administered consistently with them. -/
def isQualifiedUTPR (grantsNoBenefit boundByDirective equivalentToDirective equivalentToModel
    administeredConsistentlyDirective administeredConsistentlyModel : Bool) : Bool :=
  isQualifiedIIR grantsNoBenefit boundByDirective equivalentToDirective equivalentToModel
    administeredConsistentlyDirective administeredConsistentlyModel

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 28) (vigor 1900-01-01). Qualified domestic minimum top-up tax: domestic top-up tax, with no benefits tied to it, that a) determines excess profits of the constituent entities located there and applies the minimum rate in line with the Directive (or the QDMTT of the OECD model rules, with commentary and administrative guidance) and b) is administered consistently. -/
def isQualifiedDomesticTopUpTax (grantsNoBenefit boundByDirective determinesExcessProfitsAsDirective
    determinesExcessProfitsAsModel administeredConsistentlyDirective administeredConsistentlyModel : Bool) : Bool :=
  grantsNoBenefit && meetsBenchmark boundByDirective determinesExcessProfitsAsDirective determinesExcessProfitsAsModel
  && meetsBenchmark boundByDirective administeredConsistentlyDirective administeredConsistentlyModel

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 17) (vigor 1900-01-01). Controlled foreign company tax regime: tax rules, other than a qualified IIR, under which a direct or indirect shareholder (or the main entity of a permanent establishment) is taxed on its share of the income of a foreign constituent entity whether or not distributed. -/
def isCFCTaxRegime (isQualifiedIIRRegime shareholderTaxedOnShareOfForeignEntityIncome : Bool) : Bool :=
  !isQualifiedIIRRegime && shareholderTaxedOnShareOfForeignEntityIncome

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 43) (vigor 1900-01-01). Qualifying distribution tax regime: a corporate income tax that a) taxes profits only when distributed or deemed distributed (or on certain non-business expenses), b) at a rate of at least the minimum rate (milli-percent), and c) was in force on 1 July 2021. -/
def isQualifyingDistributionTaxRegime (taxesOnlyOnDistributionOrNonBusinessExpenses : Bool) (rate : Rate)
    (inForceOn20210701 : Bool) : Bool :=
  taxesOnlyOnDistributionOrNonBusinessExpenses && decide (rate ≥ minimumTaxRate) && inForceOn20210701

/-! ## Investment entities, pension funds -/

structure InvestmentFundFacts where
  poolsAssetsOfSeveralInvestorsSomeUnrelated : Bool   -- a)
  followsDefinedInvestmentPolicy : Bool               -- b)
  reducesCostsOrSpreadsRisk : Bool                    -- c)
  aimsAtInvestmentIncomeOrProtection : Bool           -- d)
  investorsEntitledToReturnByContribution : Bool      -- e)
  subjectToFundRegulationAndAML : Bool                -- f)
  managedByProfessionalsForInvestors : Bool           -- g)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 31) (vigor 1900-01-01). Investment fund: an entity or structure satisfying all of conditions a) to g). -/
def isInvestmentFund (f : InvestmentFundFacts) : Bool :=
  f.poolsAssetsOfSeveralInvestorsSomeUnrelated && f.followsDefinedInvestmentPolicy && f.reducesCostsOrSpreadsRisk
  && f.aimsAtInvestmentIncomeOrProtection && f.investorsEntitledToReturnByContribution
  && f.subjectToFundRegulationAndAML && f.managedByProfessionalsForInvestors

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 32) (vigor 1900-01-01). Real estate investment vehicle: a widely held entity that predominantly holds real estate and is subject to a single level of tax, in its hands or its holders', with at most one year (12 months) of deferral. -/
def isRealEstateInvestmentVehicle (widelyHeld predominantlyRealEstate singleLevelOfTax : Bool) (deferralMonths : Nat) : Bool :=
  widelyHeld && predominantlyRealEstate && singleLevelOfTax && decide (deferralMonths ≤ 12)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 30) (vigor 1900-01-01). Investment entity: a) an investment fund or real estate investment vehicle; b) an entity at least 95 % held by an a)-entity, directly or through a chain, operating (almost) exclusively to hold assets or invest for them; c) an entity at least 85 % held by an a)-entity, almost all of whose income is dividends or equity gains and losses excluded under the qualifying-income rules. Shares in milli-percent. -/
def isInvestmentEntity (isFundOrREIV : Bool) (shareHeldByFundOrREIV : Rate) (operatesToHoldAssetsForThem : Bool)
    (almostAllIncomeExcludedDividendsAndEquityGains : Bool) : Bool :=
  isFundOrREIV
  || (decide (shareHeldByFundOrREIV ≥ pct 95) && operatesToHoldAssetsForThem)
  || (decide (shareHeldByFundOrREIV ≥ pct 85) && almostAllIncomeExcludedDividendsAndEquityGains)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 34) (vigor 1900-01-01). Pension services entity: established and operating (almost) exclusively to invest for pension funds under point 33) a) or for activities ancillary to theirs, and part of the same group as the entities carrying on those regulated activities. -/
def isPensionServicesEntity (operatesExclusivelyForPensionFundsOrAncillary partOfSameGroupAsRegulatedEntities : Bool) : Bool :=
  operatesExclusivelyForPensionFundsOrAncillary && partOfSameGroupAsRegulatedEntities

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 33) (vigor 1900-01-01). Pension fund: a) an entity established and operating (almost) exclusively to administer retirement and related benefits for natural persons, that is (i) regulated as such or (ii) has its benefits guaranteed or protected by national regulation and funded by assets held in a fiduciary structure; or b) a pension services entity. -/
def isPensionFund (operatesExclusivelyForRetirementBenefits regulatedAsSuch benefitsProtectedAndFiduciarilyFunded
    isPensionServices : Bool) : Bool :=
  (operatesExclusivelyForRetirementBenefits && (regulatedAsSuch || benefitsProtectedAndFiduciarilyFunded)) || isPensionServices

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 3 5) (vigor 1900-01-01). Insurance investment entity: an entity that would be an investment fund or real estate investment vehicle were it not established in respect of insurance or annuity liabilities and not wholly owned by an entity regulated as an insurer in its jurisdiction. -/
def isInsuranceInvestmentEntity (wouldBeFundOrREIV establishedForInsuranceLiabilities whollyOwnedByRegulatedInsurer : Bool) : Bool :=
  wouldBeFundOrREIV && establishedForInsuranceLiabilities && !whollyOwnedByRegulatedInsurer

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 3 3) (vigor 1900-01-01). Portfolio interest: an ownership interest entitling to less than 10 % of the profits, of the capital or reserves, and of the voting rights (each measure in milli-percent). -/
def isPortfolioInterest (profits capitalOrReserves votes : Rate) : Bool :=
  decide (profits < pct 10) && decide (capitalOrReserves < pct 10) && decide (votes < pct 10)

/-- The other reading of n.º 3 point 3): it suffices that one of the measures is below 10 %. -/
def portfolioInterestAny (profits capitalOrReserves votes : Rate) : Bool :=
  decide (profits < pct 10) || decide (capitalOrReserves < pct 10) || decide (votes < pct 10)

/-- A holder with 5 % of the profits but 50 % of the votes is a portfolio holder under the "any measure" reading and not under the "every measure" reading. -/
theorem portfolio_readings_differ :
    isPortfolioInterest (pct 5) (pct 5) (pct 50) = false ∧ portfolioInterestAny (pct 5) (pct 5) (pct 50) = true := by
  decide

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 29) (vigor 1900-01-01). Net book value of tangible assets, doubled: the sum of the opening and closing values, each after accumulated depreciation, amortisation and impairment; the statute takes the average, i.e. half of this sum. -/
def netBookValueTangibleAssetsTwice (openingGross openingAccumulated closingGross closingAccumulated : Cents) : Cents :=
  (openingGross - openingAccumulated) + (closingGross - closingAccumulated)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 29) (vigor 1900-01-01). Net book value of tangible assets: the average of the opening and closing values after accumulated depreciation, amortisation and impairment (whole cents, rounding down; the statute gives no rounding rule). -/
def netBookValueTangibleAssets (openingGross openingAccumulated closingGross closingAccumulated : Cents) : Cents :=
  netBookValueTangibleAssetsTwice openingGross openingAccumulated closingGross closingAccumulated / 2

theorem net_book_value_between_opening_and_closing (og oa cg ca : Cents) :
    min (og - oa) (cg - ca) ≤ netBookValueTangibleAssets og oa cg ca
    ∧ netBookValueTangibleAssets og oa cg ca ≤ max (og - oa) (cg - ca) := by
  unfold netBookValueTangibleAssets netBookValueTangibleAssetsTwice
  have h : ∀ x y : Int, min x y ≤ (x + y) / 2 ∧ (x + y) / 2 ≤ max x y := by
    intro x y
    simp only [Int.min_def, Int.max_def]
    split <;> constructor <;> omega
  exact h (og - oa) (cg - ca)

/-! ## Imputation tax and refundable credits -/

inductive ImputationBeneficiaryKind
  | publicEntity | internationalOrganisation | nonProfitOrganisation | pensionFund | investmentEntity | lifeInsurer
  | otherBeneficiary
  deriving DecidableEq, Repr

structure ImputationBeneficiary where
  kind : ImputationBeneficiaryKind
  constituted : Bool        -- constituted in the jurisdiction
  managed : Bool            -- managed in the jurisdiction
  regulated : Bool          -- regulated in the jurisdiction
  located : Bool            -- located in the jurisdiction
  outsideGroup : Bool       -- not part of the MNE group or large domestic group
  dividendInPensionFundActivitiesTaxedLikePensionFund : Bool

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 38) e) (vigor 1900-01-01). Residence of the d)-beneficiaries: a non-profit or pension fund is resident if constituted and managed there; an investment entity if constituted and regulated there; a life insurer if located there. -/
def ImputationBeneficiary.resident (b : ImputationBeneficiary) : Bool :=
  match b.kind with
  | .nonProfitOrganisation => b.constituted && b.managed
  | .pensionFund => b.constituted && b.managed
  | .investmentEntity => b.constituted && b.regulated
  | .lifeInsurer => b.located
  | _ => false

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 38) d) (vigor 1900-01-01). Beneficiaries of d): a public entity, international organisation, resident non-profit, resident pension fund, resident investment entity outside the group, or resident life insurer to the extent the dividend is received in a pension fund's activities and taxed like one. -/
def ImputationBeneficiary.isQualifyingForD (b : ImputationBeneficiary) : Bool :=
  match b.kind with
  | .publicEntity => true
  | .internationalOrganisation => true
  | .nonProfitOrganisation => b.resident
  | .pensionFund => b.resident
  | .investmentEntity => b.resident && b.outsideGroup
  | .lifeInsurer => b.resident && b.dividendInPensionFundActivitiesTaxedLikePensionFund
  | .otherBeneficiary => false

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 38) (vigor 1900-01-01). Qualified imputation tax: a covered tax refundable or creditable to the beneficial owner of the dividend, to the extent the refund or credit is given a) by a jurisdiction other than the one that applied the tax; b) to a beneficial owner taxed at a nominal rate of at least the minimum rate on the dividend; c) to a resident natural person taxed at a nominal rate of at least the general rate on normal income; or d) to one of the beneficiaries of d). The four limbs are read as alternatives (the list ends in "ou"). -/
def qualifiedImputationTax (refundOrCreditByOtherJurisdiction : Bool) (ownerNominalRateOnDividend : Rate)
    (naturalPersonResidentAtLeastGeneralRate : Bool) (dBeneficiary : ImputationBeneficiary) : Bool :=
  refundOrCreditByOtherJurisdiction || decide (ownerNominalRateOnDividend ≥ minimumTaxRate)
  || naturalPersonResidentAtLeastGeneralRate || dBeneficiary.isQualifyingForD

/-- The other reading of point 38): limb a) is a condition of every case and b), c), d) are the alternatives. -/
def qualifiedImputationTaxCumulative (refundOrCreditByOtherJurisdiction : Bool) (ownerNominalRateOnDividend : Rate)
    (naturalPersonResidentAtLeastGeneralRate : Bool) (dBeneficiary : ImputationBeneficiary) : Bool :=
  refundOrCreditByOtherJurisdiction
  && (decide (ownerNominalRateOnDividend ≥ minimumTaxRate) || naturalPersonResidentAtLeastGeneralRate
      || dBeneficiary.isQualifyingForD)

/-- A refund by another jurisdiction to a beneficial owner taxed at 0 % (not a natural person, not a d)-beneficiary):
qualified under the "alternatives" reading, not under the cumulative reading; and the reverse for a refund by the same
jurisdiction to a public entity. -/
theorem imputation_readings_differ :
    let other : ImputationBeneficiary := ⟨.otherBeneficiary, false, false, false, false, false, false⟩
    let pub : ImputationBeneficiary := ⟨.publicEntity, false, false, false, false, false, false⟩
    (qualifiedImputationTax true 0 false other = true ∧ qualifiedImputationTaxCumulative true 0 false other = false)
    ∧ (qualifiedImputationTax false 0 false pub = true ∧ qualifiedImputationTaxCumulative false 0 false pub = false) := by
  decide

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 37) (vigor 1900-01-01). Non-qualified refundable imputation tax: a tax, other than a qualified imputation tax, due or paid by a constituent entity and refundable to the distributing company at the time of distribution, or refundable to the beneficial owner of the dividend, or creditable by the owner against a tax debt other than the one on that dividend. -/
def isNonQualifiedRefundableImputationTax (isQualifiedImputationTax refundableToDistributor refundableToBeneficialOwner
    creditableAgainstOtherTaxDebt : Bool) : Bool :=
  !isQualifiedImputationTax && (refundableToDistributor || refundableToBeneficialOwner || creditableAgainstOtherTaxDebt)

/-- A part of a refundable tax credit: amount, date on which it is payable in cash (or equivalent), and whether it
is credited or refunded as qualified imputation tax or non-qualified refundable imputation tax. -/
structure CreditPart where
  amount : Cents
  payableOn : Date
  isImputationTaxAmount : Bool

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 39) (vigor 1900-01-01). A part of a refundable credit is qualified if paid in cash (or equivalent) within four years from the date the entity acquired the right to it. -/
def paidWithinFourYears (acquiredOn : Date) (p : CreditPart) : Bool :=
  decide (p.payableOn ≤ addMonths acquiredOn 48)

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 39) (vigor 1900-01-01). Amount of a qualified refundable tax credit: the parts payable in cash within four years of acquiring the right (a partly refundable credit counts only through such parts), excluding amounts creditable or refundable as imputation tax. -/
def qualifiedRefundableCreditAmount (acquiredOn : Date) (parts : List CreditPart) : Cents :=
  ((parts.filter (fun p => paidWithinFourYears acquiredOn p && !p.isImputationTaxAmount)).map CreditPart.amount).sum

/-- Source: Lei 41/2024 [anexo] art. 3 n.º 1 40) (vigor 1900-01-01). Amount of a non-qualified refundable tax credit: the refundable parts of the credit that are not qualified (those payable only after four years), imputation-tax amounts excluded as in point 39) c). -/
def nonQualifiedRefundableCreditAmount (acquiredOn : Date) (parts : List CreditPart) : Cents :=
  ((parts.filter (fun p => !paidWithinFourYears acquiredOn p && !p.isImputationTaxAmount)).map CreditPart.amount).sum

/-- A part payable on the four-year anniversary is qualified; one day later it is not. -/
theorem four_year_cliff :
    paidWithinFourYears ⟨2024, 1, 15⟩ ⟨100, ⟨2028, 1, 15⟩, false⟩ = true
    ∧ paidWithinFourYears ⟨2024, 1, 15⟩ ⟨100, ⟨2028, 1, 16⟩, false⟩ = false := by
  decide

/-- The two amounts partition the non-imputation refundable parts: qualified plus non-qualified is the total. -/
theorem qualified_plus_nonqualified (acquiredOn : Date) (parts : List CreditPart) :
    qualifiedRefundableCreditAmount acquiredOn parts + nonQualifiedRefundableCreditAmount acquiredOn parts
      = ((parts.filter (fun p => !p.isImputationTaxAmount)).map CreditPart.amount).sum := by
  unfold qualifiedRefundableCreditAmount nonQualifiedRefundableCreditAmount
  induction parts with
  | nil => simp
  | cons x xs ih =>
    by_cases h1 : paidWithinFourYears acquiredOn x = true <;> by_cases h2 : x.isImputationTaxAmount = true <;>
      simp [h1, h2] <;> (first | omega | (rw [← ih]; omega) | (rw [← ih]; ac_rfl))

/-! ## Article 11: qualifying net income -/

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Qualifying net income of a constituent entity (also point 36) of art. 3 n.º 1): the financial accounting net result for the fiscal year, before consolidation adjustments eliminating intragroup transactions, plus the adjustments of the four adjustment articles (12 to 15), given here as four amounts. -/
def qualifyingNetIncome (financialNetResultBeforeConsolidation : Cents)
    (adjustmentsA12 adjustmentsA13 adjustmentsA14 adjustmentsA15 : Cents) : Cents :=
  financialNetResultBeforeConsolidation + adjustmentsA12 + adjustmentsA13 + adjustmentsA14 + adjustmentsA15

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 2 c) (vigor 1900-01-01). A permanent difference must be adjusted to the UPE's standard when it exceeds 1 000 000 EUR (strictly more). -/
def permanentDifferenceMustBeAdjusted (difference : Cents) : Bool :=
  decide (difference > eur 1000000)

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Another acceptable or authorised standard may be used when determining the result under the UPE's standard is not reasonably feasible, provided a) the entity's accounts are kept on it, b) the information is reliable and c) every permanent difference above 1 000 000 EUR has been adjusted to the UPE's standard. `differences` lists the permanent differences, `adjusted` says whether each one was adjusted (same order). -/
def mayUseAlternativeStandard (notReasonablyFeasibleUnderUpeStandard alternativeIsAcceptableOrAuthorised
    accountsKeptOnAlternative informationReliable : Bool) (differences : List Cents) (adjusted : List Bool) : Bool :=
  notReasonablyFeasibleUnderUpeStandard && alternativeIsAcceptableOrAuthorised && accountsKeptOnAlternative
  && informationReliable
  && (differences.zip adjusted).all (fun d => !permanentDifferenceMustBeAdjusted d.1 || d.2)

/-- An unadjusted difference of exactly 1 000 000 EUR does not prevent the alternative standard; one cent more does. -/
theorem permanent_difference_cliff :
    mayUseAlternativeStandard true true true true [eur 1000000] [false] = true
    ∧ mayUseAlternativeStandard true true true true [eur 1000000 + 1] [false] = false
    ∧ mayUseAlternativeStandard true true true true [eur 1000000 + 1] [true] = true := by
  decide

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Adjustment needed where the UPE's statements are of kind c) or d) ii) of art. 3 n.º 1 point 6): the item or transaction that gave rise to the significant distortion is accounted for as IFRS or EU-adopted IFRS require; otherwise the statements' own treatment stands. -/
def adjustmentRequiredByDistortion (k : ConsolidatedKind) : Bool :=
  match k with
  | .c => true
  | .dII => true
  | _ => false

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Treatment of an item: the IFRS treatment if the statements need adjustment and the item gave rise to the significant distortion, else the treatment under the standard actually used. -/
def itemTreatment (k : ConsolidatedKind) (itemGaveRiseToDistortion : Bool) (underStandardUsed underIFRS : Cents) : Cents :=
  if adjustmentRequiredByDistortion k && itemGaveRiseToDistortion then underIFRS else underStandardUsed

/-- Kinds a), b), d) i) and none never call for an adjustment under art. 11 n.º 3, whatever the item. -/
theorem no_adjustment_for_a_b_dI_none (k : ConsolidatedKind) (hk : k = .a ∨ k = .b ∨ k = .dI ∨ k = .none)
    (g : Bool) (u i : Cents) : itemTreatment k g u i = u := by
  rcases hk with rfl | rfl | rfl | rfl <;> simp [itemTreatment, adjustmentRequiredByDistortion]

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 4 (vigor 1900-01-01). For Portugal's recognition of a qualified domestic top-up tax of another jurisdiction: the net result of a constituent entity located there is adjusted to avoid significant distortion when its qualified domestic top-up tax uses a standard different from the UPE's and the QDMTT rules (OECD model rules 5.2.3 and 10.1, with commentary) require the adjustment. -/
def qdmttResultAdjustmentApplies (otherJurisdictionAppliesQDMTT standardDiffersFromUpeStandard requiredByQDMTTRules : Bool) : Bool :=
  otherJurisdictionAppliesQDMTT && standardDiffersFromUpeStandard && requiredByQDMTTRules

/-- Source: Lei 41/2024 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Net result used for the QDMTT: the adjusted result when the adjustment applies, else the unadjusted one. -/
def netResultForQDMTT (applies : Bool) (unadjusted adjustedForDistortion : Cents) : Cents :=
  if applies then adjustedForDistortion else unadjusted

end Law.Acts.Lei_41_2024.P002
