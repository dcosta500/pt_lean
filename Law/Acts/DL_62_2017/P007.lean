import Law.Common
import Law.Prazos.Counting

/-!
# DL 62/2017 (leite e produtos lácteos, caseínas, fórmulas para lactentes e de transição), batch 007

## Articles formalized
* 3.º: age categories (e) «crianças de pouca idade», h) «lactentes»), the casein / caseinate product
  classification (b)–d)) and the two formula kinds (f), g)).
* 6.º: DGAV evaluation report on arts. 4.º-5.º within 30 months of entry into force.
* 10.º: composition criteria, protein sources / other proven ingredients, ingredient restrictions, only water
  may be added for preparation.
* 11.º: demonstration of suitability; mandatory studies in the low-protein bands (0,5 g/100 kJ for cow / goat
  milk protein infant formulas; 0,56 g/100 kJ for hydrolysate formulas, plus anexo IX).
* 13.º: pesticide residue ceiling 0,01 mg/kg, except the anexo XII pesticides with their own ceilings.
* 17.º: mandatory label content (n.º 1), forbidden terms (n.º 2), «Informação importante» mentions for
  infant formulas (n.º 3), image ban (n.º 4), claims only per anexo VII (n.º 5), distinguishability (n.º 6).
* 22.º: marketing ban on non-compliant formulas, evidence on request, who notifies the label model on first
  marketing (n.ºs 3-4), semestral list of follow-on formulas due 30 June / 31 December and its content.
* 23.º: labelling of preserved (partially / totally dehydrated) milks of anexo XIII: reserved names,
  fat / dry-residue percentages, dilution mode, «Não se destina…» warning, the < 20 g outer-packaging rule.
* 25.º: accessory sanctions, cumulative with the coima; suspension of authorisations at most two years from the
  final decision.
* 31.º: review of arts. 4.º-5.º within three years of entry into force, after the art. 6.º evaluation.
* 33.º: transitional rule: products of art. 4.º labelled under the old rules until 31 Dec 2017 may still be
  marketed; the new rules may be adopted from entry into force.
* Entry into force (1 July 2017) is taken from art. 35.º (outside the batch, read from the DB).

## Modelling choices and readings
* Ages are in completed months. «entre 1 e 3 anos» (3.º e)) is read as completed age 1 to 3 years
  (12 ≤ months < 48, `isToddler`); the narrower reading «up to the third birthday» (12 ≤ months ≤ 36) is
  `isToddlerNarrow`; `toddler_readings_differ` gives the cases (37–47 months).
* Months are counted with `Law.Prazos.addMonths` (CC 279 c)). The 30 months / three years of arts. 6.º and 31.º
  run from 1 July 2017.
* Protein contents are in mg/100 kJ (or mg/100 kcal); «entre o valor mínimo e 0,5 g/100 kJ» is read inclusively;
  the annex minimum is a parameter. Residues are in µg/kg; «superiores a 0,01 mg/kg» → compliant iff ≤ 10 µg/kg.
* Judgment facts (suitability shown by «dados científicos geralmente aceites», studies «se necessário»,
  «impressão falsamente positiva», terms «análogos», composition per the annexes) are `Bool` inputs.
* Annex XII ceilings and the anexo XIII product groups are parameters / inputs (the annex tables are not encoded).
* 22.º n.º 5: the list for each semester is due on the last day of that semester.

## Findings
None.

## Notes (not findings)
* 11.º n.ºs 2-4 give each ceiling twice, «0,5 g/100 kJ (2 g/100 kcal)» and «0,56 g/100 kJ (2,25 g/100 kcal)».
  With 1 kcal = 4,184 kJ these are not equal (0,5 g/100 kJ ≈ 2,09 g/100 kcal): `kJ_kcal_bands_disagree` shows a
  product inside the kJ band but outside the kcal band. The parenthetical is the conventional rounded equivalent
  (as in the EU rules transposed), so this is noted, not claimed.
* 17.º n.º 7 is headed «A rotulagem das fórmulas de transição pode ainda incluir» but its alínea a) speaks of
  «fórmulas para lactentes e fórmulas de transição». n.º 7 is permissive and art. 24.º h) sanctions only
  n.ºs 1 to 6, so the mismatch changes no obligation.
* 22.º n.º 4 names «o fabricante ou importador» without the origin split of n.º 3; modelled literally (either).
* 23.º d): the exception for units under 20 g excludes only «a denominação referida na subalínea i)»; when the
  anexo XIV alternative name (subalínea ii)) is used, the text does not say whether it must stay on the unit.
  Modelled literally: the name, whichever is used, is required on the unit (`unitNameAlwaysRequired`).
* 25.º n.º 2 caps only alínea c); a) and b) have no maximum in this article. The RJCE applies subsidiarily
  (art. 24.º n.º 5) and was not read here, so no gap is claimed.
* 6.º «após a entrada em vigor do mesmo» and 31.º both run from the decree's entry into force; the evaluation
  deadline (2020-01-01) precedes the review deadline (2020-07-01): `evaluation_before_review`.

## Left out
* 11.º n.º 1 / 13.º n.º 2 study and analytical-method quality («geralmente aceites»), as judgment.
* 17.º n.º 7 optional content (no obligation); the annex tables themselves.
-/

namespace Law.Acts.DL_62_2017.P007

open Law Law.Prazos

/-! ## Entry into force (art. 35.º, outside the batch) -/

/-- Source: DL 62/2017 [decreto] art. 35 (vigor 1900-01-01). The decree enters into force on 1 July 2017. -/
def entryIntoForce : Date := ⟨2017, 7, 1⟩

/-! ## Art. 3.º — definitions -/

/-- Source: DL 62/2017 [decreto] art. 3 h) (vigor 1900-01-01). «Lactentes»: children under 12 months. -/
def isInfant (ageMonths : Nat) : Bool := ageMonths < 12

/-- Source: DL 62/2017 [decreto] art. 3 e) (vigor 1900-01-01). «Crianças de pouca idade»: aged between 1 and
3 years; reading A: completed age 1, 2 or 3 years. -/
def isToddler (ageMonths : Nat) : Bool := 12 ≤ ageMonths && ageMonths / 12 ≤ 3

/-- Source: DL 62/2017 [decreto] art. 3 e) (vigor 1900-01-01). Reading B: from the first to the third birthday
inclusive. -/
def isToddlerNarrow (ageMonths : Nat) : Bool := 12 ≤ ageMonths && ageMonths ≤ 36

/-- Infants and young children are disjoint and contiguous at 12 months (both readings). -/
theorem infant_toddler_partition (m : Nat) (h : m < 37) :
    (isInfant m || isToddlerNarrow m) = true ∧ (isInfant m && isToddler m) = false := by
  simp [isInfant, isToddlerNarrow, isToddler]; omega

/-- The two readings of «entre 1 e 3 anos» differ exactly for 37 to 47 months. -/
theorem toddler_readings_differ (m : Nat) :
    isToddler m ≠ isToddlerNarrow m ↔ 37 ≤ m ∧ m ≤ 47 := by
  simp only [isToddler, isToddlerNarrow]
  by_cases h1 : 12 ≤ m <;> by_cases h2 : m / 12 ≤ 3 <;> by_cases h3 : m ≤ 36 <;> simp [h1, h2, h3] <;> omega

/-- Formula kinds of art. 3.º f) (fórmulas para lactentes) and g) (fórmulas de transição). -/
inductive Formula | infant | followOn
  deriving DecidableEq, Repr

inductive Coagulation | acid | rennetOrEnzyme
  deriving DecidableEq, Repr

/-- Process facts for a casein-type dairy product. -/
structure CaseinProcess where
  /-- made from skimmed milk and/or other milk-derived products -/
  fromSkimmedMilk : Bool
  coagulation : Coagulation
  /-- coagulum separated, washed and dried -/
  separatedWashedDried : Bool
  /-- edible casein (or its curd) treated with neutralising agents and dried -/
  neutralisedAndDried : Bool
  deriving Repr

inductive CaseinProduct | acidCasein | rennetCasein | caseinate | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2017 [decreto] art. 3 b), c), d) (vigor 1900-01-01). Classification of «caseína ácida
alimentar», «caseína-coalho alimentar» and «caseinatos alimentares». -/
def classifyCasein (p : CaseinProcess) : CaseinProduct :=
  if p.neutralisedAndDried then .caseinate
  else if p.fromSkimmedMilk && p.separatedWashedDried then
    match p.coagulation with
    | .acid => .acidCasein
    | .rennetOrEnzyme => .rennetCasein
  else .other

/-! ## Arts. 6.º and 31.º — evaluation and review -/

/-- Source: DL 62/2017 [decreto] art. 6 (vigor 1900-01-01). DGAV evaluation report on arts. 4.º-5.º due at the
latest 30 months after entry into force. -/
def evaluationDeadline : Date := addMonths entryIntoForce 30

/-- Source: DL 62/2017 [decreto] art. 6 (vigor 1900-01-01). The report is timely if delivered by the deadline;
it then goes to the Government member for agriculture. -/
def evaluationTimely (delivered : Date) : Bool := decide (delivered ≤ evaluationDeadline)

/-- Source: DL 62/2017 [decreto] art. 31 (vigor 1900-01-01). Review of arts. 4.º-5.º within three years of
entry into force. -/
def reviewDeadline : Date := addMonths entryIntoForce 36

/-- Source: DL 62/2017 [decreto] art. 31 (vigor 1900-01-01). The review must follow the art. 6.º evaluation and
come within the three years. -/
def reviewLawful (evaluationDone : Bool) (evaluatedOn reviewedOn : Date) : Bool :=
  evaluationDone && decide (evaluatedOn ≤ reviewedOn) && decide (reviewedOn ≤ reviewDeadline)

/-- The evaluation deadline (1 Jan 2020) comes six months (182 days) before the review deadline
(1 Jul 2020), so a timely evaluation always leaves room for a timely review. -/
theorem evaluation_before_review :
    evaluationDeadline = ⟨2020, 1, 1⟩ ∧ reviewDeadline = ⟨2020, 7, 1⟩ ∧
    reviewDeadline.toDays - evaluationDeadline.toDays = 182 := by decide

theorem timely_evaluation_allows_review (e : Date) (h : evaluationTimely e = true) :
    reviewLawful true e reviewDeadline = true := by
  simp only [evaluationTimely, decide_eq_true_eq] at h
  have : e ≤ reviewDeadline := by
    show e.key ≤ reviewDeadline.key
    have h' : e.key ≤ evaluationDeadline.key := h
    have : evaluationDeadline.key ≤ reviewDeadline.key := by decide
    omega
  simp [reviewLawful, this]
  show reviewDeadline.key ≤ reviewDeadline.key
  omega

/-! ## Art. 10.º — composition -/

inductive Addition | water | other
  deriving DecidableEq, Repr

structure FormulaProduct where
  kind : Formula
  /-- anexo iv (infant) / v (follow-on) composition and anexo viii specifications met -/
  meetsCompositionAnnexes : Bool
  /-- protein sources are those of n.º 2 of anexo iv / v -/
  proteinFromAnnexSources : Bool
  /-- every other ingredient has suitability for the target group (from birth / over 6 months) shown by
  generally accepted scientific data -/
  otherIngredientsProven : Bool
  /-- prohibitions and restrictions of anexos iv / v observed -/
  respectsIngredientRestrictions : Bool
  /-- what must be added to make the product ready to use -/
  preparationAdditions : List Addition
  deriving Repr

/-- Source: DL 62/2017 [decreto] art. 10 n.ºs 1-4 (vigor 1900-01-01). Manufacturing complies with art. 10.º:
annex composition, annex protein sources (other ingredients only if proven suitable), ingredient restrictions,
and only water may be added for preparation. -/
def art10Compliant (p : FormulaProduct) : Bool :=
  p.meetsCompositionAnnexes && p.proteinFromAnnexSources && p.otherIngredientsProven &&
  p.respectsIngredientRestrictions && p.preparationAdditions.all (· == .water)

/-- Source: DL 62/2017 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Target group for which suitability of other
ingredients must be shown: infant formulas from birth, follow-on formulas over 6 months of age. -/
def suitabilityTarget (f : Formula) (ageMonths : Nat) (overSixMonths : Bool) : Bool :=
  match f with
  | .infant => isInfant ageMonths
  | .followOn => overSixMonths && isInfant ageMonths

/-- Any non-water addition breaks n.º 4, whatever else holds. -/
theorem non_water_addition_fails (p : FormulaProduct) (h : Addition.other ∈ p.preparationAdditions) :
    art10Compliant p = false := by
  have : p.preparationAdditions.all (· == .water) = false := by
    rw [List.all_eq_false]; exact ⟨_, h, by decide⟩
  simp [art10Compliant, this]

/-! ## Art. 11.º — demonstration of suitability -/

inductive ProteinBase | cowOrGoatMilk | hydrolysate | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2017 [decreto] art. 11 n.ºs 2-4 (vigor 1900-01-01). Upper end (mg protein / 100 kJ) of the band
in which studies are mandatory: 500 for cow / goat milk protein infant formulas (n.º 2), 560 for hydrolysate
infant (n.º 3) and follow-on (n.º 4) formulas. -/
def studyCeilingKJ : Formula → ProteinBase → Option Nat
  | .infant, .cowOrGoatMilk => some 500
  | .infant, .hydrolysate => some 560
  | .followOn, .hydrolysate => some 560
  | _, _ => none

/-- Source: DL 62/2017 [decreto] art. 11 n.ºs 2-4 (vigor 1900-01-01). The same ceilings as stated in brackets,
mg protein / 100 kcal: 2000 (2 g) and 2250 (2,25 g). -/
def studyCeilingKcal : Formula → ProteinBase → Option Nat
  | .infant, .cowOrGoatMilk => some 2000
  | .infant, .hydrolysate => some 2250
  | .followOn, .hydrolysate => some 2250
  | _, _ => none

/-- Source: DL 62/2017 [decreto] art. 11 n.ºs 2-4 (vigor 1900-01-01). Studies are mandatory when the protein
content lies between the annex minimum and the ceiling (inclusive), kJ basis. -/
def studiesMandatory (f : Formula) (b : ProteinBase) (minimum protein : Nat) : Bool :=
  match studyCeilingKJ f b with
  | some c => minimum ≤ protein && protein ≤ c
  | none => false

/-- Same test on the kcal figures. -/
def studiesMandatoryKcal (f : Formula) (b : ProteinBase) (minimum protein : Nat) : Bool :=
  match studyCeilingKcal f b with
  | some c => minimum ≤ protein && protein ≤ c
  | none => false

/-- Source: DL 62/2017 [decreto] art. 11 n.ºs 1-4 (vigor 1900-01-01). Suitability is demonstrated by a
systematic evaluation of the data (n.º 1), studies when necessary (n.º 1, judgment) or mandatory (n.ºs 2-4),
and, for hydrolysates in the band, the anexo IX specifications (n.ºs 3-4). -/
def suitabilityDemonstrated (f : Formula) (b : ProteinBase) (minimum protein : Nat)
    (systematicEvaluation studiesJudgedNecessary studiesDone annexIXMet : Bool) : Bool :=
  let band := studiesMandatory f b minimum protein
  systematicEvaluation &&
  (if band || studiesJudgedNecessary then studiesDone else true) &&
  (if band && b == .hydrolysate then annexIXMet else true)

/-- Protein in mg/100 kcal converted to mg/100 kJ (1 kcal = 4,184 kJ), rounded down. -/
def kcalToKJ (pKcal : Nat) : Nat := pKcal * 1000 / 4184

/-- The kJ and kcal ceilings of n.º 2 are not equivalent: an infant formula from cow milk protein with
2,05 g/100 kcal (≈ 0,49 g/100 kJ) is inside the kJ study band but above the 2 g/100 kcal ceiling. -/
theorem kJ_kcal_bands_disagree :
    studiesMandatory .infant .cowOrGoatMilk 0 (kcalToKJ 2050) = true ∧
    studiesMandatoryKcal .infant .cowOrGoatMilk 0 2050 = false := by decide

/-- Outside the band, a systematic evaluation alone suffices unless studies are judged necessary. -/
theorem outside_band_no_studies (f : Formula) (b : ProteinBase) (mn p : Nat)
    (h : studiesMandatory f b mn p = false) (ann : Bool) :
    suitabilityDemonstrated f b mn p true false false ann = true := by
  simp [suitabilityDemonstrated, h]

/-! ## Art. 13.º — pesticide residues -/

/-- Source: DL 62/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). General ceiling 0,01 mg/kg = 10 µg/kg of
product ready for consumption or reconstituted per the manufacturer's instructions. -/
def defaultResidueCeiling : Nat := 10

/-- Source: DL 62/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Ceiling for a pesticide: its anexo XII value
if listed, else the general 10 µg/kg. -/
def residueCeiling {P : Type} (annexXII : P → Option Nat) (p : P) : Nat :=
  (annexXII p).getD defaultResidueCeiling

/-- Source: DL 62/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). No residue may exceed its ceiling. -/
def residuesCompliant {P : Type} (annexXII : P → Option Nat) (residues : List (P × Nat)) : Bool :=
  residues.all fun r => r.2 ≤ residueCeiling annexXII r.1

/-- If every anexo XII ceiling is at most the general one, compliance under art. 13.º implies compliance with a
flat 10 µg/kg rule; the annex can only be laxer for pesticides it lists with a value above 10. -/
theorem stricter_annex_implies_flat {P : Type} (annexXII : P → Option Nat)
    (hA : ∀ p c, annexXII p = some c → c ≤ defaultResidueCeiling) (rs : List (P × Nat))
    (h : residuesCompliant annexXII rs = true) :
    residuesCompliant (fun _ => none) rs = true := by
  simp only [residuesCompliant, List.all_eq_true, decide_eq_true_eq] at *
  intro r hr
  have := h r hr
  simp only [residueCeiling, Option.getD] at *
  split at this
  · rename_i c hc; have := hA _ _ hc; omega
  · exact this

/-! ## Art. 17.º — labelling of infant and follow-on formulas -/

structure FormulaLabel where
  kind : Formula
  /-- n.º 1 a) (infant) or b) (follow-on) statement on intended use -/
  intendedUseStatement : Bool
  /-- n.º 1 c) energy (kJ and kcal), protein, carbohydrate, fat per 100 ml, numerically -/
  energyAndMacros : Bool
  /-- n.º 1 d) average minerals and vitamins (and choline, inositol, carnitine if applicable) per 100 ml -/
  mineralsAndVitamins : Bool
  /-- n.º 1 e) preparation, storage, disposal instructions and risk warning -/
  instructionsAndWarning : Bool
  /-- words appearing on the label -/
  terms : List String
  /-- n.º 2: a term analogous to the forbidden ones is used (judgment) -/
  analogousTerm : Bool
  /-- n.º 2: designed to contain the information needed and not to discourage breastfeeding -/
  doesNotDiscourageBreastfeeding : Bool
  /-- n.º 3: heading «Informação importante» or equivalent -/
  importantInfoHeading : Bool
  /-- n.º 3 a) superiority of breastfeeding -/
  breastfeedingSuperiority : Bool
  /-- n.º 3 b) use only on advice of independent qualified persons -/
  professionalAdvice : Bool
  /-- n.º 4: pictures of infants -/
  infantPictures : Bool
  /-- n.º 4: other pictures or text that may idealise the product (judgment) -/
  idealisingContent : Bool
  /-- n.º 5: nutrition or health claims present, and whether they fit anexo VII -/
  hasClaims : Bool
  claimsPerAnnexVII : Bool
  /-- n.º 6: clearly distinguishable from the other formula kind -/
  clearlyDistinguishable : Bool
  deriving Repr

/-- Source: DL 62/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Forbidden terms. -/
def forbiddenTerms : List String := ["humanizado", "maternizado", "adaptado"]

/-- Source: DL 62/2017 [decreto] art. 17 n.ºs 1-6 (vigor 1900-01-01). Label compliance: mandatory content for
both kinds; no forbidden or analogous terms; for infant formulas the «Informação importante» mentions, no infant
pictures or idealising content, and claims only per anexo VII. -/
def labelCompliant (l : FormulaLabel) : Bool :=
  let common := l.intendedUseStatement && l.energyAndMacros && l.mineralsAndVitamins &&
    l.instructionsAndWarning && !(l.terms.any (forbiddenTerms.contains ·)) && !l.analogousTerm &&
    l.doesNotDiscourageBreastfeeding && l.clearlyDistinguishable
  match l.kind with
  | .infant => common && l.importantInfoHeading && l.breastfeedingSuperiority && l.professionalAdvice &&
      !l.infantPictures && !l.idealisingContent && (!l.hasClaims || l.claimsPerAnnexVII)
  | .followOn => common

/-- n.ºs 3-5 bind infant formulas only: under art. 17.º alone, a follow-on label may show infant pictures and
claims outside anexo VII. -/
theorem infant_only_restrictions (l : FormulaLabel) (hk : l.kind = .followOn) :
    labelCompliant l = labelCompliant
      { l with infantPictures := true, idealisingContent := true, hasClaims := true,
               claimsPerAnnexVII := false, importantInfoHeading := false } := by
  simp [labelCompliant, hk]

theorem forbidden_term_fails (l : FormulaLabel) (h : "maternizado" ∈ l.terms) :
    labelCompliant l = false := by
  have : l.terms.any (forbiddenTerms.contains ·) = true :=
    List.any_eq_true.mpr ⟨_, h, by decide⟩
  unfold labelCompliant
  rw [this]
  cases l.kind <;> simp

/-! ## Art. 22.º — marketing -/

/-- Source: DL 62/2017 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Only compliant formulas may be marketed. -/
def mayMarket (compliesWithDecree : Bool) : Bool := compliesWithDecree

/-- Source: DL 62/2017 [decreto] art. 22 n.º 2 (vigor 1900-01-01). When the authority asks (at any time), the
trader or importer must produce the scientific work and data showing conformity. -/
def evidenceDutyMet (requested produced : Bool) : Bool := !requested || produced

inductive Origin | memberState | thirdCountry
  deriving DecidableEq, Repr

inductive Party | manufacturer | importer
  deriving DecidableEq, Repr

/-- Source: DL 62/2017 [decreto] art. 22 n.ºs 3, 5 (vigor 1900-01-01). Manufacturer for products originating in a
Member State, importer for products from a third country. -/
def dutyHolder : Origin → Party
  | .memberState => .manufacturer
  | .thirdCountry => .importer

structure Notification where
  sender : Party
  labelModel : Bool
  /-- authority that received the first marketing notification -/
  firstRecipientNamed : Bool
  deriving Repr

/-- Source: DL 62/2017 [decreto] art. 22 n.ºs 3-4 (vigor 1900-01-01). First EU marketing of an infant formula:
the duty holder notifies the label model (n.º 3). Already marketed in the EU: manufacturer or importer notifies
the label model and the recipient of the first notification (n.º 4). -/
def notificationCompliant (firstInEU : Bool) (o : Origin) (n : Notification) : Bool :=
  if firstInEU then n.sender == dutyHolder o && n.labelModel
  else n.labelModel && n.firstRecipientNamed

/-- Source: DL 62/2017 [decreto] art. 22 n.º 5 (vigor 1900-01-01). The list for the first semester is due by
30 June, for the second by 31 December of the same year. -/
def listDeadline (year : Nat) (semester : Fin 2) : Date :=
  if semester = 0 then ⟨year, 6, 30⟩ else ⟨year, 12, 31⟩

/-- Last day of each semester. -/
def semesterEnd (year : Nat) (semester : Fin 2) : Date :=
  if semester = 0 then ⟨year, 6, Date.daysInMonth year 6⟩ else ⟨year, 12, Date.daysInMonth year 12⟩

/-- The list is due on the very last day of the semester it covers: there is no time after the semester closes. -/
theorem list_due_on_semester_end (y : Nat) (s : Fin 2) : listDeadline y s = semesterEnd y s := by
  unfold listDeadline semesterEnd; split <;> rfl

structure ListEntry where
  tradeName : Option String
  salesName : Option String
  netQuantity : Option Nat
  deriving Repr

/-- Source: DL 62/2017 [decreto] art. 22 n.ºs 5-6 (vigor 1900-01-01). The list is sent by the duty holder by the
deadline and each entry gives trade name, sales name and net quantity. -/
def listCompliant (o : Origin) (sender : Party) (year : Nat) (s : Fin 2) (sentOn : Date)
    (entries : List ListEntry) : Bool :=
  sender == dutyHolder o && decide (sentOn ≤ listDeadline year s) &&
  entries.all fun e => e.tradeName.isSome && e.salesName.isSome && e.netQuantity.isSome

/-! ## Art. 23.º — preserved milks (anexo XIII) -/

inductive MilkGroup | n1 | n2
  deriving DecidableEq, Repr

structure MilkProduct where
  group : MilkGroup
  /-- one of anexo XIII n.º 1 a) iv), n.º 1 b) iii) or n.º 2 iv) (exempt from the fat percentage) -/
  fatExemptSubtype : Bool
  unitMassG : Nat
  inOuterPackaging : Bool
  deriving Repr

/-- Indications that a label may carry. -/
structure MilkIndications where
  /-- reserved anexo XIII name or anexo XIV alternative -/
  name : Bool
  fatPercentNearName : Bool
  dryResidueNearName : Bool
  dilutionMode : Bool
  notForUnder12Months : Bool
  deriving Repr

/-- Source: DL 62/2017 [decreto] art. 23 b), c), e) (vigor 1900-01-01). Indications other than the name required
for the product: fat % (unless exempt subtype), dry residue % (n.º 1 products), dilution / reconstitution mode
and the «Não se destina à alimentação de crianças com menos de 12 meses» warning (n.º 2 products). -/
def otherIndicationsPresent (p : MilkProduct) (i : MilkIndications) : Bool :=
  (p.fatExemptSubtype || i.fatPercentNearName) &&
  (p.group != .n1 || i.dryResidueNearName) &&
  (p.group != .n2 || (i.dilutionMode && i.notForUnder12Months))

/-- Source: DL 62/2017 [decreto] art. 23 a), d) (vigor 1900-01-01). The name must appear on the unit; the other
indications may appear only on the outer packaging when units under 20 g are packed in one. -/
def milkLabelCompliant (p : MilkProduct) (unit outer : MilkIndications) : Bool :=
  unit.name &&
  (otherIndicationsPresent p unit ||
    (p.inOuterPackaging && decide (p.unitMassG < 20) && otherIndicationsPresent p outer))

theorem unitNameAlwaysRequired (p : MilkProduct) (unit outer : MilkIndications) (h : unit.name = false) :
    milkLabelCompliant p unit outer = false := by simp [milkLabelCompliant, h]

/-- The 20 g cliff: a 20 g unit can no longer rely on the outer packaging. -/
theorem twenty_gram_cliff (p : MilkProduct) (unit outer : MilkIndications) (h20 : p.unitMassG = 20)
    (hu : otherIndicationsPresent p unit = false) : milkLabelCompliant p unit outer = false := by
  simp [milkLabelCompliant, hu, h20]

/-- The age in the 23.º e) warning coincides with the art. 3.º h) infant threshold. -/
theorem warning_age_is_infant_age (m : Nat) : (m < 12) = (isInfant m = true) := by simp [isInfant]

/-! ## Art. 25.º — accessory sanctions -/

inductive Accessory | forfeiture | suspendMarketing | suspendAuthorisations
  deriving DecidableEq, Repr

/-- Source: DL 62/2017 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Accessory sanctions are imposed together with
a coima, according to the seriousness of the offence and the agent's fault (judgment `warranted`). -/
def accessoryAvailable (coimaImposed warranted : Bool) : Bool := coimaImposed && warranted

/-- Source: DL 62/2017 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Suspension of authorisations, licences and
alvarás lasts at most two years from the final decision; no maximum is set here for a) and b). -/
def accessoryMaxEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  match s with
  | .suspendAuthorisations => some (addMonths finalDecision 24)
  | _ => none

def accessoryDurationLawful (s : Accessory) (finalDecision endsOn : Date) : Bool :=
  match accessoryMaxEnd s finalDecision with
  | some e => decide (endsOn ≤ e)
  | none => true

/-- A decision on 29 Feb 2024 caps the suspension at 28 Feb 2026 (CC 279 c)). -/
theorem leap_day_cap : accessoryMaxEnd .suspendAuthorisations ⟨2024, 2, 29⟩ = some ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 33.º — transitional rule -/

/-- Source: DL 62/2017 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Last labelling date under the old rules. -/
def oldLabelCutoff : Date := ⟨2017, 12, 31⟩

/-- Source: DL 62/2017 [decreto] art. 33 n.º 1 (vigor 1900-01-01). An art. 4.º product labelled by 31 Dec 2017
under the rules in force before 1 July 2017 may keep being marketed with that label (no sell-by limit);
otherwise the label must follow art. 4.º. -/
def labelLawful (labelledOn : Date) (oldRulesLabel art4Label : Bool) : Bool :=
  art4Label || (oldRulesLabel && decide (labelledOn ≤ oldLabelCutoff))

/-- Source: DL 62/2017 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Operators may adopt the art. 4.º labelling
from entry into force. -/
def mayAdoptNewLabel (d : Date) : Bool := decide (entryIntoForce ≤ d)

/-- Between 1 July and 31 December 2017 (184 days) both labels may lawfully be applied. -/
theorem dual_regime_window :
    oldLabelCutoff.toDays + 1 - entryIntoForce.toDays = 184 ∧
    mayAdoptNewLabel ⟨2017, 7, 1⟩ = true ∧ labelLawful ⟨2017, 12, 31⟩ true false = true ∧
    labelLawful ⟨2018, 1, 1⟩ true false = false := by decide

end Law.Acts.DL_62_2017.P007
