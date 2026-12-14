import Law.Common

/-!
# Decreto-Lei 43/2011 (segurança dos brinquedos), batch 001

## Articles formalized
* art. 2 (scope: toy definition, annex I exclusion, n.º 3 exclusions).
* art. 5 (general duties of manufacturers, n.ºs 1 to 3 and 5 to 10).
* art. 7 (mandatários: what may be mandated, minimum content).
* art. 9 (importers: immediate information, 10 years, reasoned request).
* art. 12 (identification of economic operators, 10 years).
* art. 23 (exame «CE» de tipo: n.ºs 3, 5 to 9).
* art. 24 (technical documentation: content, language, translation, 30 days, test at manufacturer's cost).
* art. 29 (EU procedure for toys presenting risks).
* art. 40 (ASAE evaluation reports: 3rd year, then every five years).
* art. 43 (transitional rules).

## Modelling choices and readings
* Dates use `Law.Date`; "N anos / meses" are calendar anniversaries, clamped to the last day of the month
  (`addMonths`, `addYears`). Day counts use `Date.addDays`.
* Facts the statute leaves to judgment (a toy "representa um risco", "indícios reveladores", "risco grave e imediato",
  "adequadas") are `Bool` inputs.
* Art. 5 n.º 7: the three duties a) to c) are cumulative ("devem: a); b); c)"), triggered by the indications.
* Art. 5 n.º 8 and 9: identification / contact data go on the toy; only if that is impossible ("se tal não for
  possível"; "se as dimensões ou a natureza do brinquedo não o permitirem") may they go on the packaging or in an
  accompanying document.
* Art. 7 n.º 2: "Não fazem parte do mandato" is read as: these duties cannot be mandated, so a mandate that includes
  them is not valid in that respect (`mandateValid`).
* Art. 23 n.º 6: "de cinco em cinco anos" is read as: review due on or after the fifth anniversary of the last review.
* Art. 24 n.º 4: the period is exactly 30 days, or shorter when a serious and immediate risk justifies it; it is never
  longer.
* Art. 29 n.º 6: "no prazo de três meses a contar da recepção" is read as ending on the same day three months later.
* Art. 40: "no final do 3.º ano, a contar da data da entrada em vigor" is read as the last day of the third year of
  the period beginning on the entry-into-force date, i.e. the day before the third anniversary; the entry-into-force
  date is a parameter (it is not in this batch's text).
* Art. 43 n.º 3: 24 months from entry into force, a parameter as above.

## Findings
None.

## Left out (triaged)
Art. 13 (essential safety requirements: wholly open-textured), art. 39 (reference only). Art. 5 n.º 4 (definition of
«CE» marking) states no condition. Art. 24 n.º 1 "devendo conter, em especial, os documentos do anexo IV" is encoded
only as a Boolean (the annex is in a portaria not in this batch). Art. 29 n.º 8 refers to "n.os 2 e 3" (sic) and is
encoded on its outcome only.
-/

namespace Law.Acts.DL_43_2011.P001

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (clamped). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The day before a date. -/
def dayBefore (t : Date) : Date := Date.ofDays (t.toDays - 1)

/-! ## Art. 2: scope -/

/-- Facts about a product for art. 2. -/
structure Product where
  /-- designed or intended, exclusively or not, for play by children under 14 -/
  forPlayUnder14 : Bool
  /-- listed in annex I -/
  inAnnexI : Bool
  /-- n.º 3 a) non-domestic playground equipment -/
  playgroundNonDomestic : Bool
  /-- n.º 3 b) automatic public game machines for children -/
  publicGameMachine : Bool
  /-- n.º 3 c) toy vehicles with combustion engine -/
  combustionVehicle : Bool
  /-- n.º 3 d) toys with steam engines -/
  steamEngine : Bool
  /-- n.º 3 e) slings and catapults -/
  slingOrCatapult : Bool

/-- Source: DL 43/2011 [decreto] art. 2 n.º 1 e 2 (vigor 1900-01-01). A product is a "brinquedo" iff designed or
intended for play by children under 14, and it is not listed in annex I. -/
def isToy (p : Product) : Bool := p.forPlayUnder14 && !p.inAnnexI

/-- Source: DL 43/2011 [decreto] art. 2 n.º 3 (vigor 1900-01-01). One of the toy kinds a) to e) to which the
decree-law does not apply. -/
def excludedKind (p : Product) : Bool :=
  p.playgroundNonDomestic || p.publicGameMachine || p.combustionVehicle || p.steamEngine || p.slingOrCatapult

/-- Source: DL 43/2011 [decreto] art. 2 n.º 1, 2 e 3 (vigor 1900-01-01). The decree-law applies to a product iff it is
a toy and not one of the excluded kinds. -/
def applies (p : Product) : Bool := isToy p && !excludedKind p

theorem applies_iff (p : Product) :
    applies p = true ↔ (p.forPlayUnder14 = true ∧ p.inAnnexI = false ∧ excludedKind p = false) := by
  unfold applies isToy; cases p.forPlayUnder14 <;> cases p.inAnnexI <;> cases excludedKind p <;> simp

/-- An annex I product is never covered, even if designed for children under 14. -/
theorem annexI_never_applies (p : Product) (h : p.inAnnexI = true) : applies p = false := by
  simp [applies, isToy, h]

/-- A toy of an excluded kind is still a "brinquedo" (n.º 3 speaks of "os seguintes brinquedos") but not covered. -/
theorem excluded_toy_is_toy_but_not_covered (p : Product) (h1 : isToy p = true) (h2 : excludedKind p = true) :
    isToy p = true ∧ applies p = false := by
  simp [applies, h1, h2]

/-! ## Ten-year periods (art. 5 n.º 5, art. 7 n.º 4 a), art. 9 n.º 2, art. 12 n.º 2) -/

/-- Source: DL 43/2011 [decreto] art. 5 n.º 5 (vigor 2022-12-05). Earliest date up to which the manufacturer must keep
the technical documentation and «CE» declaration: ten years from the date the toy is placed on the market. -/
def manufacturerRetentionEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- Source: DL 43/2011 [decreto] art. 5 n.º 5 (vigor 2022-12-05). The retention duty is met iff the documents are kept
at least until the end of the period ("não inferior a 10 anos"). -/
def retentionMet (placedOnMarket keptUntil : Date) : Bool :=
  decide (manufacturerRetentionEnd placedOnMarket ≤ keptUntil)

/-! ## Art. 5: manufacturers -/

/-- Where identification / contact data are placed. -/
inductive Place | onToy | onPackaging | onDocument
  deriving DecidableEq, Repr

/-- Compliance facts of a manufacturer for one toy. -/
structure Manufacturer where
  designedToRequirements : Bool     -- n.º 1
  hasTechnicalDocumentation : Bool  -- n.º 2 a)
  didConformityAssessment : Bool    -- n.º 2 b)
  conformityDemonstrated : Bool     -- n.º 3 condition
  issuedCEDeclaration : Bool        -- n.º 3
  affixedCEMarking : Bool           -- n.º 3
  placedOnMarket : Date
  keptDocsUntil : Date              -- n.º 5
  hasSeriesProcedures : Bool        -- n.º 6
  accountsForDesignChanges : Bool   -- n.º 6 a)
  accountsForStandardChanges : Bool -- n.º 6 b)
  hazardIndications : Bool          -- n.º 7 trigger
  didSampleTesting : Bool           -- n.º 7 a)
  keepsComplaintRegister : Bool     -- n.º 7 b)
  informedDistributors : Bool       -- n.º 7 c)
  identifierPlace : Place           -- n.º 8
  identifierPossibleOnToy : Bool    -- n.º 8 (size/nature permits)
  contactPlace : Place              -- n.º 9
  contactPossibleOnToy : Bool       -- n.º 9
  instructionsInPortuguese : Bool   -- n.º 10

/-- Source: DL 43/2011 [decreto] art. 5 n.º 1 e 2 (vigor 2022-12-05). Design/manufacture to requirements, possession
of technical documentation, and carrying out the conformity assessment. -/
def art5_n1_n2 (m : Manufacturer) : Prop :=
  m.designedToRequirements = true ∧ m.hasTechnicalDocumentation = true ∧ m.didConformityAssessment = true

/-- Source: DL 43/2011 [decreto] art. 5 n.º 3 (vigor 2022-12-05). Once conformity is demonstrated, the manufacturer
must issue the «CE» declaration and affix the «CE» marking. -/
def art5_n3 (m : Manufacturer) : Prop :=
  m.conformityDemonstrated = true → (m.issuedCEDeclaration = true ∧ m.affixedCEMarking = true)

/-- Source: DL 43/2011 [decreto] art. 5 n.º 5 (vigor 2022-12-05). Documentation and declaration kept at least ten
years from placing on the market. -/
def art5_n5 (m : Manufacturer) : Prop := retentionMet m.placedOnMarket m.keptDocsUntil = true

/-- Source: DL 43/2011 [decreto] art. 5 n.º 6 (vigor 2022-12-05). Procedures to keep series production conform, taking
into account design changes and changes in harmonised standards. -/
def art5_n6 (m : Manufacturer) : Prop :=
  m.hasSeriesProcedures = true ∧ m.accountsForDesignChanges = true ∧ m.accountsForStandardChanges = true

/-- Source: DL 43/2011 [decreto] art. 5 n.º 7 (vigor 2022-12-05). When there are indications of a hazard, the
manufacturer must sample-test, keep a complaints/non-conforming/recalled register, and inform distributors. -/
def art5_n7 (m : Manufacturer) : Prop :=
  m.hazardIndications = true →
    (m.didSampleTesting = true ∧ m.keepsComplaintRegister = true ∧ m.informedDistributors = true)

/-- Placement of identification data is acceptable: on the toy, or elsewhere only if the toy cannot carry it. -/
def placeOk (place : Place) (possibleOnToy : Bool) : Prop :=
  place = Place.onToy ∨ possibleOnToy = false

/-- Source: DL 43/2011 [decreto] art. 5 n.º 8 e 9 (vigor 2022-12-05). Type/batch/serial identification and the
manufacturer's name and single postal address go on the toy, or if that is not possible on the packaging or in an
accompanying document. -/
def art5_n8_n9 (m : Manufacturer) : Prop :=
  placeOk m.identifierPlace m.identifierPossibleOnToy ∧ placeOk m.contactPlace m.contactPossibleOnToy

/-- Source: DL 43/2011 [decreto] art. 5 n.º 10 (vigor 2022-12-05). Instructions and safety information in Portuguese. -/
def art5_n10 (m : Manufacturer) : Prop := m.instructionsInPortuguese = true

/-- Source: DL 43/2011 [decreto] art. 5 n.º 1 a 10 (vigor 2022-12-05). All general duties of the manufacturer. -/
def manufacturerCompliant (m : Manufacturer) : Prop :=
  art5_n1_n2 m ∧ art5_n3 m ∧ art5_n5 m ∧ art5_n6 m ∧ art5_n7 m ∧ art5_n8_n9 m ∧ art5_n10 m

instance (m : Manufacturer) : Decidable (manufacturerCompliant m) := by
  unfold manufacturerCompliant art5_n1_n2 art5_n3 art5_n5 art5_n6 art5_n7 art5_n8_n9 art5_n10 placeOk; infer_instance

/-- Without hazard indications, n.º 7 imposes nothing. -/
theorem n7_vacuous (m : Manufacturer) (h : m.hazardIndications = false) : art5_n7 m := by
  intro h'; rw [h] at h'; cases h'

/-- Keeping the documents one day too short breaks n.º 5: the day before the tenth anniversary is not enough. -/
theorem retention_cliff :
    retentionMet ⟨2020, 5, 10⟩ ⟨2030, 5, 10⟩ = true ∧ retentionMet ⟨2020, 5, 10⟩ ⟨2030, 5, 9⟩ = false := by decide

/-- A 29 February placing date has its ten-year period end on 28 February (clamped reading). -/
theorem retention_leap_day : manufacturerRetentionEnd ⟨2024, 2, 29⟩ = ⟨2034, 2, 28⟩ := by decide

/-! ## Art. 7: mandatários -/

/-- Duties a mandate may or may not contain. -/
inductive MandateDuty
  | designToRequirements      -- art. 5 n.º 1
  | elaborateTechDoc          -- elaboração da documentação técnica
  | keepDeclarationAndDoc     -- n.º 4 a)
  | provideInformation        -- n.º 4 b)
  | cooperateWithASAE         -- n.º 4 c)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 43/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The duties of art. 5 n.º 1 and the drawing up of the
technical documentation are not part of a mandate. -/
def mandatable (d : MandateDuty) : Bool :=
  match d with
  | .designToRequirements => false
  | .elaborateTechDoc => false
  | _ => true

/-- Source: DL 43/2011 [decreto] art. 7 n.º 1, 3 e 4 (vigor 1900-01-01). A mandate is valid iff designated in writing,
it contains at least the three minimum powers of n.º 4 a) to c), and contains no non-mandatable duty. -/
def mandateValid (inWriting : Bool) (duties : List MandateDuty) : Prop :=
  inWriting = true ∧
  MandateDuty.keepDeclarationAndDoc ∈ duties ∧ MandateDuty.provideInformation ∈ duties ∧
  MandateDuty.cooperateWithASAE ∈ duties ∧
  ∀ d ∈ duties, mandatable d = true

/-- Source: DL 43/2011 [decreto] art. 7 n.º 4 a) (vigor 1900-01-01). The mandatary keeps the declaration and technical
documentation available to ASAE ten years after placing on the market. -/
def mandataryKeepEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- The mandatary's period is the manufacturer's period (art. 7 n.º 4 a) and art. 5 n.º 5 agree). -/
theorem mandatary_period_eq_manufacturer (t : Date) : mandataryKeepEnd t = manufacturerRetentionEnd t := rfl

/-- A mandate that delegates the technical documentation is never valid, whatever else it contains. -/
theorem mandate_with_techdoc_invalid (w : Bool) (ds : List MandateDuty)
    (h : MandateDuty.elaborateTechDoc ∈ ds) : ¬ mandateValid w ds := by
  intro ⟨_, _, _, _, hall⟩
  have := hall _ h
  simp [mandatable] at this

/-- A mandate with exactly the three minimum powers is valid. -/
theorem minimal_mandate_valid :
    mandateValid true [.keepDeclarationAndDoc, .provideInformation, .cooperateWithASAE] := by
  refine ⟨rfl, by simp, by simp, by simp, ?_⟩
  intro d hd; simp at hd; rcases hd with rfl | rfl | rfl <;> rfl

/-! ## Art. 9: importers -/

/-- Source: DL 43/2011 [decreto] art. 9 n.º 1 (vigor 1900-01-01). When the toy presents a risk the importer must
inform the competent national authorities immediately. -/
def importerMustInformImmediately (toyPresentsRisk : Bool) : Bool := toyPresentsRisk

/-- Source: DL 43/2011 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The importer keeps a copy of the «CE» declaration
available to ASAE for ten years after the toy is placed on the market. -/
def importerKeepEnd (placedOnMarket : Date) : Date := addYears placedOnMarket 10

/-- Source: DL 43/2011 [decreto] art. 9 n.º 3 (vigor 1900-01-01). On a reasoned request from ASAE the importer must
supply all information and documentation, in a language ASAE easily understands. -/
def importerN3Met (reasonedRequest provided languageOk : Bool) : Prop :=
  reasonedRequest = true → provided = true ∧ languageOk = true

theorem importer_period_eq_manufacturer (t : Date) : importerKeepEnd t = manufacturerRetentionEnd t := rfl

/-- An unreasoned request creates no duty under n.º 3. -/
theorem importer_unreasoned_request_free (p l : Bool) : importerN3Met false p l := by
  intro h; cases h

/-! ## Art. 12: identification of economic operators -/

/-- Kind of operator for the retention period of art. 12 n.º 2. -/
inductive OperatorRole | manufacturer | otherOperator
  deriving DecidableEq, Repr

/-- Source: DL 43/2011 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Date until which an operator must be able to
identify its supplier and customer: ten years from placing on the market for the manufacturer, ten years from the
date the toy was supplied to it for any other operator. -/
def identificationEnd (role : OperatorRole) (placedOnMarket suppliedToOperator : Date) : Date :=
  match role with
  | .manufacturer => addYears placedOnMarket 10
  | .otherOperator => addYears suppliedToOperator 10

/-- Source: DL 43/2011 [decreto] art. 12 n.º 1 (vigor 1900-01-01). On ASAE's request the operator must identify who
supplied it the toy and whom it supplied; the request is answerable while the period of n.º 2 has not ended. -/
def mustIdentify (role : OperatorRole) (placedOnMarket suppliedToOperator requestDate : Date) : Bool :=
  decide (requestDate ≤ identificationEnd role placedOnMarket suppliedToOperator)

/-- The two clocks differ: a later distributor remains answerable after the manufacturer is released. -/
theorem later_operator_outlives_manufacturer :
    mustIdentify .manufacturer ⟨2020, 1, 1⟩ ⟨2022, 1, 1⟩ ⟨2031, 1, 1⟩ = false ∧
    mustIdentify .otherOperator ⟨2020, 1, 1⟩ ⟨2022, 1, 1⟩ ⟨2031, 1, 1⟩ = true := by decide

/-! ## Art. 23: exame «CE» de tipo -/

/-- Contents of an application for type examination. -/
structure TypeExamApplication where
  hasToyDescription : Bool
  hasManufacturingPlaceAndAddress : Bool

/-- Source: DL 43/2011 [decreto] art. 23 n.º 3 (vigor 2022-12-05). The application must include a description of the
toy and the place and address of manufacture. -/
def applicationComplete (a : TypeExamApplication) : Bool :=
  a.hasToyDescription && a.hasManufacturingPlaceAndAddress

/-- Contents of a type-examination certificate. -/
structure TypeCertificate where
  refersToDirective2009_48 : Bool
  colourReproduction : Bool
  clearDescriptionWithDimensions : Bool
  listOfTestsWithReportReferences : Bool

/-- Source: DL 43/2011 [decreto] art. 23 n.º 5 (vigor 2022-12-05). The certificate must contain a), b), c) and d). -/
def certificateComplete (c : TypeCertificate) : Bool :=
  c.refersToDirective2009_48 && c.colourReproduction && c.clearDescriptionWithDimensions &&
  c.listOfTestsWithReportReferences

/-- Source: DL 43/2011 [decreto] art. 23 n.º 6 (vigor 2022-12-05). The certificate must be reviewed when necessary
(process, raw materials or components change) and systematically every five years. -/
def certificateReviewDue (lastReview today : Date) (processOrMaterialsOrComponentsChanged : Bool) : Bool :=
  processOrMaterialsOrComponentsChanged || decide (addYears lastReview 5 ≤ today)

/-- Source: DL 43/2011 [decreto] art. 23 n.º 7 (vigor 2022-12-05). The certificate must be withdrawn if the toy does
not comply with the essential safety requirements (article 13) and the annex I requirements. -/
def certificateMustBeWithdrawn (toyMeetsArt13AndAnnexI : Bool) : Bool := !toyMeetsArt13AndAnnexI

/-- Source: DL 43/2011 [decreto] art. 23 n.º 8 (vigor 2022-12-05). A notified body may not grant a certificate for a
toy for which a certificate was refused or withdrawn. -/
def bodyMayGrant (previouslyRefused previouslyWithdrawn : Bool) : Bool :=
  !(previouslyRefused || previouslyWithdrawn)

/-- Source: DL 43/2011 [decreto] art. 23 n.º 9 (vigor 2022-12-05). Technical documentation and correspondence of the
procedure must be in Portuguese or a language accepted by the notified body. -/
def typeExamLanguageOk (portuguese acceptedByBody : Bool) : Bool := portuguese || acceptedByBody

/-- A toy that must lose its certificate can never obtain a new one from a notified body afterwards. -/
theorem withdrawn_cannot_be_regranted (meets : Bool) (refused : Bool)
    (_h : certificateMustBeWithdrawn meets = true) : bodyMayGrant refused true = false := by
  simp [bodyMayGrant]

/-- The five-year review is due exactly on the fifth anniversary, not the day before. -/
theorem review_cliff :
    certificateReviewDue ⟨2020, 3, 15⟩ ⟨2025, 3, 14⟩ false = false ∧
    certificateReviewDue ⟨2020, 3, 15⟩ ⟨2025, 3, 15⟩ false = true := by decide

/-- A change in process/materials/components makes the review due immediately. -/
theorem review_on_change (a b : Date) : certificateReviewDue a b true = true := by
  simp [certificateReviewDue]

/-! ## Art. 24: technical documentation -/

/-- Source: DL 43/2011 [decreto] art. 24 n.º 1 (vigor 2022-12-05). The documentation must contain the data showing
conformity with the essential safety requirements (article 13) and annex I, in particular the documents listed in annex IV (Boolean: all present). -/
def techDocComplete (showsConformityMeans allAnnexIVDocs : Bool) : Bool := showsConformityMeans && allAnnexIVDocs

/-- Source: DL 43/2011 [decreto] art. 24 n.º 2 (vigor 2022-12-05). The documentation is drafted in an official EU
language, subject to art. 23 n.º 9 (for the type-examination procedure: Portuguese or accepted by the body). -/
def techDocLanguageOk (officialEULanguage : Bool) (relatesToTypeExam portuguese acceptedByBody : Bool) : Bool :=
  officialEULanguage && (!relatesToTypeExam || typeExamLanguageOk portuguese acceptedByBody)

/-- Source: DL 43/2011 [decreto] art. 24 n.º 3 (vigor 2022-12-05). On ASAE's reasoned request the manufacturer must
provide a Portuguese translation of the relevant parts. -/
def translationRequired (reasonedRequest : Bool) : Bool := reasonedRequest

/-- Source: DL 43/2011 [decreto] art. 24 n.º 4 (vigor 2022-12-05). ASAE sets a period of 30 days to deliver the
documentation or translation, shorter only where a serious and immediate risk justifies it. A period (in days) set by
ASAE is lawful iff it is 30, or positive and under 30 with such a risk. -/
def asaeDeadlineValid (days : Nat) (seriousImmediateRisk : Bool) : Prop :=
  days = 30 ∨ (seriousImmediateRisk = true ∧ 0 < days ∧ days < 30)

/-- Last day of the period given a notification date. -/
def asaeDeadlineEnd (notified : Date) (days : Nat) : Date := Date.addDays notified days

/-- Source: DL 43/2011 [decreto] art. 24 n.º 5 (vigor 2022-12-05). If the manufacturer (or another operator of art. 3)
fails the duties above, ASAE may require a test by a notified body at the operator's cost, within a set period. -/
def asaeMayRequireTest (dutyBreached : Bool) : Bool := dutyBreached

/-- No lawful ASAE period exceeds 30 days. -/
theorem asaeDeadline_le_30 (d : Nat) (r : Bool) (h : asaeDeadlineValid d r) : d ≤ 30 := by
  rcases h with h | ⟨_, _, h⟩ <;> omega

/-- Without a serious and immediate risk the period is exactly 30 days. -/
theorem asaeDeadline_no_risk (d : Nat) (h : asaeDeadlineValid d false) : d = 30 := by
  rcases h with h | ⟨h, _⟩
  · exact h
  · cases h

/-! ## Art. 29: EU procedure for toys presenting risks -/

/-- Source: DL 43/2011 [decreto] art. 29 n.º 1 (vigor 1900-01-01). When the non-conformity is not limited to national
territory, ASAE must communicate the results and measures to the Commission and the other Member States. -/
def mustNotifyCommissionOfAssessment (nonConformityBeyondNational : Bool) : Bool := nonConformityBeyondNational

/-- Source: DL 43/2011 [decreto] art. 29 n.º 3 (vigor 2022-12-05). If the operator has not adopted adequate corrective
measures by the deadline given under art. 28 n.º 3 b), ASAE must inform the Commission and Member States of the
provisional measures (prohibit/restrict, withdraw/recall). -/
def mustInformOfProvisionalMeasures (correctiveAdopted : Bool) (deadline today : Date) : Bool :=
  !correctiveAdopted && decide (deadline < today)

/-- Information of n.º 4 a) to e) and n.º 5 a) or b). -/
structure ProvisionalMeasureInfo where
  identification : Bool
  origin : Bool
  natureOfNonConformityAndRisk : Bool
  natureAndDurationOfMeasures : Bool
  operatorObservations : Bool
  /-- n.º 5: indicates whether non-conformity is due to a) breach of health/safety requirements or b) deficiency of
  harmonised standards -/
  indicatesCause : Bool

/-- Source: DL 43/2011 [decreto] art. 29 n.º 4 e 5 (vigor 1900-01-01). The information must contain all details of
n.º 4 a) to e) and, in particular, state the cause of n.º 5. -/
def infoComplete (i : ProvisionalMeasureInfo) : Bool :=
  i.identification && i.origin && i.natureOfNonConformityAndRisk && i.natureAndDurationOfMeasures &&
  i.operatorObservations && i.indicatesCause

/-- Status of ASAE's provisional measure. -/
inductive MeasureStatus | pending | justified | unjustified
  deriving DecidableEq, Repr

/-- Source: DL 43/2011 [decreto] art. 29 n.º 6 e 8 (vigor 1900-01-01). Status of a provisional measure notified on
`received`: if no Member State or the Commission objected within three months of receipt, it is deemed justified; if an
objection was raised, the outcome is the Commission's finding (justified, or unjustified, in which case ASAE must
revoke it); until then it is pending. `objection` is the date of the first objection, `commissionFinding` is `none`
until decided. -/
def measureStatus (received today : Date) (objection : Option Date) (commissionFinding : Option Bool) :
    MeasureStatus :=
  let deadline := addMonths received 3
  match objection with
  | some o =>
    if o ≤ deadline then
      match commissionFinding with
      | some true => .justified
      | some false => .unjustified
      | none => .pending
    else if deadline < today then .justified else .pending
  | none => if deadline < today then .justified else .pending

/-- Source: DL 43/2011 [decreto] art. 29 n.º 7 (vigor 1900-01-01). Restrictive measures (e.g. withdrawal from the
market) apply immediately, whatever the status of the procedure. -/
def restrictiveMeasureApplies (_status : MeasureStatus) : Bool := true

/-- Source: DL 43/2011 [decreto] art. 29 n.º 8 (vigor 1900-01-01). After an unjustified finding ASAE must revoke the
measure; after a justified finding it proceeds under n.º 7. -/
def asaeMustRevoke (s : MeasureStatus) : Bool := decide (s = .unjustified)

/-- Silence for exactly three months is not yet consent; the day after it is. -/
theorem silence_cliff :
    measureStatus ⟨2025, 1, 31⟩ ⟨2025, 4, 30⟩ none none = .pending ∧
    measureStatus ⟨2025, 1, 31⟩ ⟨2025, 5, 1⟩ none none = .justified := by decide

/-- A timely objection stops the three-month presumption: with the objection undecided the measure stays pending
however long it takes. -/
theorem timely_objection_blocks_presumption (r t o : Date) (h : o ≤ addMonths r 3) :
    measureStatus r t (some o) none = .pending := by
  simp [measureStatus, h]

/-- Only a Commission finding of unjustifiedness leads to revocation. -/
theorem revoke_only_when_unjustified (r t : Date) (ob : Option Date) (cf : Option Bool)
    (h : asaeMustRevoke (measureStatus r t ob cf) = true) :
    ∃ o, ob = some o ∧ o ≤ addMonths r 3 ∧ cf = some false := by
  unfold asaeMustRevoke measureStatus at h
  cases ob with
  | none => by_cases hd : addMonths r 3 < t <;> simp [hd] at h
  | some o =>
    by_cases ho : o ≤ addMonths r 3
    · cases cf with
      | none => simp [ho] at h
      | some b => cases b <;> simp [ho] at h ⊢ <;> exact ho
    · by_cases hd : addMonths r 3 < t <;> simp [ho, hd] at h

/-! ## Art. 40: evaluation reports -/

/-- Source: DL 43/2011 [decreto] art. 40 (vigor 1900-01-01). Due date of ASAE's `k`-th evaluation report (k = 0 is the
first): the last day of the third year after entry into force, then every five years. -/
def reportDue (entryIntoForce : Date) (k : Nat) : Date :=
  dayBefore (addYears entryIntoForce (3 + 5 * k))

set_option maxRecDepth 10000 in
/-- Example: with entry into force on 20 July 2011 the first two reports fall due on 19 July 2014 and 19 July 2019. -/
theorem report_spacing_example :
    reportDue ⟨2011, 7, 20⟩ 0 = ⟨2014, 7, 19⟩ ∧ reportDue ⟨2011, 7, 20⟩ 1 = ⟨2019, 7, 19⟩ := by
  constructor <;> decide +kernel

/-! ## Art. 43: transitional rules -/

/-- Source: DL 43/2011 [decreto] art. 43 n.º 1 (vigor 2022-12-05). Toys conforming to DL 237/92 may still be made
available if placed on the market before 20 July 2011. -/
def transitional1 (conformsDL237_92 : Bool) (placed : Date) : Bool :=
  conformsDL237_92 && decide (placed < ⟨2011, 7, 20⟩)

/-- Source: DL 43/2011 [decreto] art. 43 n.º 2 (vigor 2022-12-05). Toys meeting all requirements except part III of
annex I of the portaria, and meeting n.º 3 of part II of annex II of DL 237/92, may be made available if placed on the
market before 20 July 2013. -/
def transitional2 (meetsAllExceptPartIII conformsDL237_92_annexII_n3 : Bool) (placed : Date) : Bool :=
  meetsAllExceptPartIII && conformsDL237_92_annexII_n3 && decide (placed < ⟨2013, 7, 20⟩)

/-- Source: DL 43/2011 [decreto] art. 43 n.º 3 (vigor 2022-12-05). Accreditation of notified bodies (art. 26 n.º 1)
must occur within 24 months of entry into force. -/
def accreditationDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 24

/-- A toy placed on 20 July 2011 itself no longer benefits from n.º 1 (strict "antes de"). -/
theorem transitional1_cliff :
    transitional1 true ⟨2011, 7, 19⟩ = true ∧ transitional1 true ⟨2011, 7, 20⟩ = false := by decide

/-- The n.º 2 window is a strict extension of the n.º 1 window in time: whatever n.º 1 admits by date, n.º 2 admits by
date too. -/
theorem window2_contains_window1 (p : Date) (h : transitional1 true p = true) :
    decide (p < ⟨2013, 7, 20⟩) = true := by
  simp [transitional1] at h
  simp only [decide_eq_true_eq] at h ⊢
  show p.key < (⟨2013, 7, 20⟩ : Date).key
  have : p.key < (⟨2011, 7, 20⟩ : Date).key := h
  simp [Date.key] at this ⊢; omega

end Law.Acts.DL_43_2011.P001
