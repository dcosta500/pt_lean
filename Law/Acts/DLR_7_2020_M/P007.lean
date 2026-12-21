import Law.Common

/-!
# DLR 7/2020/M — Madeira regime for cider, cider vinegar and apple vinegar, batch 007

## Articles formalized ([corpo])
5 (classification of cider: natural / reconstituted / ice / fortified and their types, alcohol and sugar bands),
6 (characteristics: minimum alcohol per type, dry residue, volatile acidity, SO₂ with the 10 mg/l "inexistent" rule),
13 (characteristics of cider and apple vinegar), 18 (licensing procedure by industrial type, local productive
activity criteria and production caps, coordinating entity), 19 (120 / 60-day regularisation deadlines),
25 (mandatory and voluntary labelling of pre-packed cider), 26 (labelling of pre-packed vinegar),
29 (prior approval of labelling, 5 / 10 working-day decision deadline), 34 (coima frames, halving and doubling),
35 (accessory sanctions, 2-year cap), 39 (entry into force 90 days after publication).


## Units and modelling choices
* Alcohol in hundredths of % vol (5 % vol = 500); concentrations in mg/l (g/l × 1000; 5 g/100 ml = 50 000 mg/l);
  letter height in tenths of mm; money in cents; durations in months or days as the article states.
* Facts left to judgment (colour/aroma/taste "próprios", "limpido", gravity of the offence, whether omission of the
  origin "induz em erro") are `Bool` inputs.
* Art. 6 n.º 1 a) "pode variar entre 1 % vol. e um máximo de 3 % vol." is read as inclusive at both ends.
* Art. 18 n.º 1: the local-productive-activity regime (d)) is read as taking precedence over the type 1–3 classification.
* Art. 19 deadlines are counted from the entry into force fixed by art. 39 (publication 2020-07-03, from the
  `show` header); the start day is excluded (`Date.addDays`). The DB `vigor` 1900-01-01 is an artefact.
* Art. 29 deadlines are in working days: the count of elapsed working days is an input.
* Art. 34: when negligence (n.º 3) and recidivism (n.º 4) concur the act does not say how they combine; we compose
  them (halve, then double), which gives back the n.º 1 frame (`negligent_recidivist_eq_base`).

## Findings
* `fortified_sweetness_gaps` — art. 5 d) ii)–v) define the sweetness types of fortified cider with strict bounds on
  both sides («inferior a 50 g/l», «superior a 50 g/l e inferior a 100 g/l», …): a fortified cider with exactly
  50, 100 or 150 g/l of total sugars falls in no type and cannot bear any sweetness designation.
* `combined_production_readings_differ` (depends on the reading) — art. 18 n.º 2 c) caps vinegar at
  3 000 l a year, and n.º 3 says that for an establishment producing «cumulativamente sidra natural
  e ou vinagre de sidra natural, vinagre de maçã» the limit «é o correspondente ao somatório», of at
  most 5 000 l. If n.º 3 replaces the per-product caps (reading A), an establishment making cider
  vinegar and apple vinegar (or 1 l of cider and 4 999 l of vinegar) qualifies as local productive
  activity with up to 5 000 l of vinegar, against the 3 000 l of n.º 2 c). If n.º 3 adds a cap on
  the sum to those of n.º 2 c) (reading B), such an establishment stays within 3 000 l of vinegar
  and the defect disappears.

## Notes (not findings)
* Art. 5 a) ii)/iii) allow a «sidra natural aromatizada / gaseificada» made from «sidra natural doce», but art. 6 n.º 1 a)
  only exempts the doce, low-alcohol and alcohol-free types from the 5 % vol minimum
  (`aromatised_natural_needs_five_percent`): an aromatised sweet natural cider at the doce strength (≤ 3 %) fails.
  The aromatised product is a distinct type, so this is recorded as a note.
* Art. 5 a) v) puts the low-alcohol band at «superior a 1 % vol.», art. 6 n.º 1 a) at «entre 1 % vol.»: at exactly
  1 % vol the product is «sem álcool» by art. 5 a) vi) anyway (`one_percent_is_sem_alcool`).
* Art. 25 n.º 1 b) i) (sulphite mention above 10 mg/l) is consistent with the 10 mg/l «inexistente» rule of
  art. 6 n.º 3 b) (`sulphite_mention_iff_effective_so2`).
* Art. 18 n.º 2 b) «4x105 kJ/h» is read as 4 × 10⁵ kJ/h (lost superscript in the DB).
* Art. 18 n.º 4: a producer of apple vinegar that obtains its own natural must but makes no cider fits neither a)
  nor b) literally; `coordinatingEntity` returns `none` there.
* Art. 34 n.º 2 sends breaches of arts. 18–21 to the regional industrial regime (not in this batch): no frame here.

## Left out
Art. 36 is triaged (competence to instruct and decide; organisational).
-/

namespace Law.Acts.DLR_7_2020_M.P007

open Law

/-! ## Art. 5 — classification -/

/-- Source: DLR 7/2020/M [corpo] art. 5 a) v)–vi) (vigor 2023-07-20). Dealcoholised natural cider: low-alcohol band
(> 1 % and ≤ 3 % vol). -/
def naturalLowAlcohol (dealcoholised : Bool) (abv : Nat) : Bool :=
  dealcoholised && 100 < abv && abv ≤ 300

/-- Source: DLR 7/2020/M [corpo] art. 5 a) vi) (vigor 2023-07-20). Dealcoholised natural cider: alcohol-free
(≤ 1 % vol). The reconstituted types of b) iii)–iv) use the same bands. -/
def alcoholFree (dealcoholised : Bool) (abv : Nat) : Bool :=
  dealcoholised && abv ≤ 100

/-- Source: DLR 7/2020/M [corpo] art. 5 c) (vigor 2023-07-20). Ice cider: must from frozen fruit (cryoextraction)
or frozen must (cryoconcentration), with at least 7 % vol at 20 ºC. -/
def isIceCider (frozenFruitOrMust : Bool) (abv : Nat) : Bool :=
  frozenFruitOrMust && 700 ≤ abv

/-- Inputs for a fortified cider (art. 5 d)). -/
structure FortifiedInput where
  /-- strength of the added neutral alcohol of vine origin (hundredths of % vol) -/
  addedAlcoholAbv : Nat
  /-- rectified concentrated must or fructose added -/
  rectifiedMustOrFructose : Bool
  /-- total ageing (months) -/
  ageingMonths : Nat
  /-- of which in wooden barrel (months) -/
  barrelMonths : Nat
  /-- final strength (hundredths of % vol) -/
  abv : Nat
  /-- total sugars (mg/l) -/
  sugars : Nat

/-- Source: DLR 7/2020/M [corpo] art. 5 d) (vigor 2023-07-20). Fortified cider: added alcohol ≥ 96 % vol, rectified
concentrated must or fructose, ageing of at least 1 year, final strength ≤ 14 % vol. -/
def isFortified (f : FortifiedInput) : Bool :=
  9600 ≤ f.addedAlcoholAbv && f.rectifiedMustOrFructose && 12 ≤ f.ageingMonths && f.abv ≤ 1400

/-- Source: DLR 7/2020/M [corpo] art. 5 d) i) (vigor 2023-07-20). «Envelhecida»: at least 3 years in barrel. -/
def isAgedFortified (f : FortifiedInput) : Bool :=
  isFortified f && 36 ≤ f.barrelMonths

inductive Sweetness | seca | meiaSeca | meioDoce | doce
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 5 d) ii)–v) (vigor 2023-07-20). Sweetness type of a fortified cider from its
total sugars (mg/l): < 50 g/l seca; > 50 and < 100 meia-seca; > 100 and < 150 meio-doce; > 150 doce. -/
def fortifiedSweetness (sugars : Nat) : Option Sweetness :=
  if sugars < 50000 then some .seca
  else if 50000 < sugars ∧ sugars < 100000 then some .meiaSeca
  else if 100000 < sugars ∧ sugars < 150000 then some .meioDoce
  else if 150000 < sugars then some .doce
  else none

/-- Finding: exactly 50, 100 and 150 g/l are the only sugar contents with no sweetness type. -/
theorem fortified_sweetness_gaps (s : Nat) :
    fortifiedSweetness s = none ↔ (s = 50000 ∨ s = 100000 ∨ s = 150000) := by
  unfold fortifiedSweetness
  constructor
  · intro h
    by_cases h1 : s < 50000
    · simp [h1] at h
    · by_cases h2 : 50000 < s ∧ s < 100000
      · simp [h1, h2] at h
      · by_cases h3 : 100000 < s ∧ s < 150000
        · simp [h1, h2, h3] at h
        · by_cases h4 : 150000 < s
          · simp [h1, h2, h3, h4] at h
          · omega
  · intro h
    rcases h with h | h | h <;> subst h <;> decide

/-- The two dealcoholised bands of art. 5 a) v)–vi) are disjoint and together cover every dealcoholised natural
cider up to 3 % vol. -/
theorem dealcoholised_bands_partition (abv : Nat) (h : abv ≤ 300) :
    (naturalLowAlcohol true abv || alcoholFree true abv) = true ∧
    ¬ (naturalLowAlcohol true abv = true ∧ alcoholFree true abv = true) := by
  unfold naturalLowAlcohol alcoholFree
  constructor
  · by_cases h1 : abv ≤ 100 <;> simp [h1] <;> omega
  · simp; omega

/-! ## Art. 6 — characteristics of cider -/

inductive NaturalType | plain | doce | aromatizada | gaseificada | espumante | baixoTeor | semAlcool
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Alcohol requirement of a natural cider:
≥ 5 % vol, except doce and low-alcohol (1–3 % vol) and alcohol-free (≤ 1 % vol). -/
def naturalAbvOk : NaturalType → Nat → Bool
  | .doce, a | .baixoTeor, a => 100 ≤ a && a ≤ 300
  | .semAlcool, a => a ≤ 100
  | _, a => 500 ≤ a

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Soluble dry residue (mg/l): ≥ 14 g/l, or
≥ 18 g/l for doce and espumante. -/
def naturalResidueOk (t : NaturalType) (residue : Nat) : Bool :=
  match t with
  | .doce | .espumante => 18000 ≤ residue
  | _ => 14000 ≤ residue

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 3 b) (vigor 1900-01-01). SO₂ not above 10 mg/l counts as inexistent.
Also used by art. 13 c). -/
def effectiveSO2 (so2 : Nat) : Nat := if so2 ≤ 10 then 0 else so2

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 3 (vigor 1900-01-01). Requirements common to every cider: volatile
acidity ≤ 1,8 g/l (as acetic acid), total SO₂ ≤ 200 mg/l. -/
def ciderCommonOk (volatileAcidity so2 : Nat) : Bool :=
  volatileAcidity ≤ 1800 && effectiveSO2 so2 ≤ 200

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 1 (vigor 1900-01-01). A natural cider complies when its alcohol, dry
residue, organoleptic characteristics (judgment input; for aromatizada, also of the labelled ingredients) and the
common requirements of n.º 3 are met. -/
def naturalCompliant (t : NaturalType) (abv residue volatileAcidity so2 : Nat) (organolepticOk : Bool) : Bool :=
  naturalAbvOk t abv && naturalResidueOk t residue && organolepticOk && ciderCommonOk volatileAcidity so2

inductive ReconstitutedType | plain | aromatizada | gaseificada | baixoTeor | semAlcool
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 2 (vigor 1900-01-01). Reconstituted cider: ≥ 4 % vol, except the
low-alcohol and alcohol-free types, which keep the bands of their definition (art. 5 b) iii)–iv)). -/
def reconstitutedAbvOk : ReconstitutedType → Nat → Bool
  | .baixoTeor, a => 100 < a && a ≤ 300
  | .semAlcool, a => a ≤ 100
  | _, a => 400 ≤ a

/-- Source: DLR 7/2020/M [corpo] art. 6 n.º 2 (vigor 1900-01-01). Reconstituted cider compliance (alcohol,
organoleptic input, common requirements of n.º 3). -/
def reconstitutedCompliant (t : ReconstitutedType) (abv volatileAcidity so2 : Nat) (organolepticOk : Bool) : Bool :=
  reconstitutedAbvOk t abv && organolepticOk && ciderCommonOk volatileAcidity so2

/-- Note: an aromatised (or carbonated) natural cider at the strength of a natural sweet cider (≤ 3 % vol) fails
art. 6 n.º 1 a), although art. 5 a) ii)–iii) let it be made from sidra natural doce. -/
theorem aromatised_natural_needs_five_percent (a : Nat) (h : a ≤ 300) :
    naturalAbvOk .doce a = true → naturalAbvOk .aromatizada a = false ∧ naturalAbvOk .gaseificada a = false := by
  intro _
  simp [naturalAbvOk]; omega

/-- Note: at exactly 1 % vol a dealcoholised natural cider is «sem álcool» (art. 5 a) vi)), not low-alcohol. -/
theorem one_percent_is_sem_alcool :
    naturalLowAlcohol true 100 = false ∧ alcoholFree true 100 = true := by decide

/-! ## Art. 13 — vinegar -/

/-- Source: DLR 7/2020/M [corpo] art. 13 (vigor 1900-01-01). Cider / apple vinegar: total acidity ≥ 5 g/100 ml
(50 000 mg/l), residual alcohol ≤ 0,5 % vol, total SO₂ ≤ 170 mg/l (≤ 10 mg/l counts as nil), organoleptic and
appearance (limpid, slight turbidity or deposit tolerated) as judgment inputs. -/
def vinegarCompliant (acidity residualAlcohol so2 : Nat) (organolepticOk appearanceOk : Bool) : Bool :=
  50000 ≤ acidity && residualAlcohol ≤ 50 && effectiveSO2 so2 ≤ 170 && organolepticOk && appearanceOk

/-- The SO₂ cap of vinegar (170 mg/l) is stricter than that of cider (200 mg/l). -/
theorem vinegar_so2_stricter (so2 : Nat) (h : 170 < so2 ∧ so2 ≤ 200) :
    ciderCommonOk 0 so2 = true ∧ vinegarCompliant 50000 0 so2 true true = false := by
  have h10 : ¬ so2 ≤ 10 := by omega
  simp [ciderCommonOk, vinegarCompliant, effectiveSO2, h10]; omega

/-! ## Art. 18 — licensing -/

inductive IndustrialType | tipo1 | tipo2 | tipo3
  deriving DecidableEq, Repr

inductive Procedure | autorizacaoPrevia | declaracaoPrevia | registo | registoSimplificado
  deriving DecidableEq, Repr

/-- Production of an establishment (litres per year). -/
structure Production where
  cider : Nat
  ciderVinegar : Nat
  appleVinegar : Nat

def Production.total (p : Production) : Nat := p.cider + p.ciderVinegar + p.appleVinegar
def Production.kinds (p : Production) : Nat :=
  (if p.cider > 0 then 1 else 0) + (if p.ciderVinegar > 0 then 1 else 0) + (if p.appleVinegar > 0 then 1 else 0)

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 2 c), n.º 3 (vigor 1900-01-01). Production caps, reading A: a single
product is capped at 5 000 l (natural cider) or 3 000 l (vinegars); when more than one is made, only the sum counts,
capped at 5 000 l. -/
def productionOkA (p : Production) : Bool :=
  if p.kinds > 1 then p.total ≤ 5000
  else p.cider ≤ 5000 && p.ciderVinegar + p.appleVinegar ≤ 3000

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 2 c), n.º 3 (vigor 1900-01-01). Production caps, reading B: the
per-product caps of n.º 2 c) always apply and n.º 3 adds the 5 000 l cap on the sum. -/
def productionOkB (p : Production) : Bool :=
  p.cider ≤ 5000 && p.ciderVinegar + p.appleVinegar ≤ 3000 && p.total ≤ 5000

/-- Finding (depends on the reading of art. 18 n.º 3): under reading A a vinegar-only establishment
making both vinegars, or one adding a token litre of cider, reaches 5 000 l of vinegar. Under
reading B the 3 000 l cap still applies to them. -/
theorem combined_production_readings_differ :
    productionOkA ⟨0, 2500, 2500⟩ = true ∧ productionOkB ⟨0, 2500, 2500⟩ = false ∧
    productionOkA ⟨1, 4999, 0⟩ = true ∧ productionOkB ⟨1, 4999, 0⟩ = false ∧
    productionOkA ⟨0, 3001, 0⟩ = false := by decide

/-- Reading B is always at least as strict as reading A. -/
theorem readingB_implies_readingA (p : Production) : productionOkB p = true → productionOkA p = true := by
  unfold productionOkB productionOkA Production.total
  intro h
  simp at h
  split <;> simp <;> omega

/-- Inputs for the local productive activity test (art. 18 n.º 2). -/
structure LocalActivityInput where
  /-- exclusively dedicated to natural cider, natural cider vinegar or apple vinegar -/
  exclusivelyDedicated : Bool
  /-- individual activity or micro-enterprise -/
  individualOrMicro : Bool
  workers : Nat
  /-- contracted electrical power (kVA) -/
  electricKVA : Nat
  /-- thermal power (kJ/h) -/
  thermalKJh : Nat
  production : Production

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 2 (vigor 1900-01-01). Local productive activity: exclusive dedication,
individual or micro-enterprise of up to five workers, ≤ 15 kVA, ≤ 4 × 10⁵ kJ/h and the production caps
(parametrised by the reading of n.º 3). -/
def isLocalActivity (prodOk : Production → Bool) (i : LocalActivityInput) : Bool :=
  i.exclusivelyDedicated && i.individualOrMicro && i.workers ≤ 5 && i.electricKVA ≤ 15 &&
    i.thermalKJh ≤ 400000 && prodOk i.production

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 1 (vigor 1900-01-01). Licensing procedure: registo simplificado for a
local productive activity, otherwise by industrial type (1 autorização prévia, 2 declaração prévia, 3 registo). -/
def procedure (isLocal : Bool) (t : IndustrialType) : Procedure :=
  if isLocal then .registoSimplificado else
  match t with
  | .tipo1 => .autorizacaoPrevia
  | .tipo2 => .declaracaoPrevia
  | .tipo3 => .registo

inductive Coordinator | direcaoRegional | industryDepartment
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 4 (vigor 1900-01-01). Coordinating entity: Direção Regional when the
establishment produces cider (alone or with vinegar); the industry department when it produces only vinegar not
associated with obtaining the cider or natural must; `none` for a vinegar-only producer that obtains its own must
but no cider (not covered literally). -/
def coordinatingEntity (producesCider producesVinegar obtainsOwnCiderOrMust : Bool) : Option Coordinator :=
  if producesCider then some .direcaoRegional
  else if producesVinegar && !obtainsOwnCiderOrMust then some .industryDepartment
  else none

/-- Source: DLR 7/2020/M [corpo] art. 18 n.º 5 (vigor 1900-01-01). A holder licensed for other agri-food industrial
activities who starts making cider or vinegar must notify its coordinating entity of the change. -/
def mustNotifyExtension (licensedForOtherAgrifood startsCiderOrVinegar : Bool) : Bool :=
  licensedForOtherAgrifood && startsCiderOrVinegar

/-! ## Art. 39 and art. 19 — entry into force and regularisation -/

/-- Publication date, from the DB header of the act (Diário da República n.º 128/2020, 2020-07-03). -/
def publication : Date := ⟨2020, 7, 3⟩

/-- Source: DLR 7/2020/M [corpo] art. 39 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

/-- Source: DLR 7/2020/M [corpo] art. 19 (vigor 1900-01-01). Regularisation deadline: 120 days from entry into force
for unlicensed producers (n.º 1), 60 days for holders licensed for other activities who started production (n.º 2). -/
def regularisationDeadline (licensedForOtherActivities : Bool) : Date :=
  entryIntoForce.addDays (if licensedForOtherActivities then 60 else 120)

/-- Source: DLR 7/2020/M [corpo] art. 19 (vigor 1900-01-01). Regularisation is on time when made by the deadline. -/
def regularisedOnTime (licensedForOtherActivities : Bool) (d : Date) : Bool :=
  decide (d ≤ regularisationDeadline licensedForOtherActivities)

theorem entry_and_deadlines :
    entryIntoForce = ⟨2020, 10, 1⟩ ∧ regularisationDeadline false = ⟨2021, 1, 29⟩ ∧
    regularisationDeadline true = ⟨2020, 11, 30⟩ := by decide +kernel

/-! ## Art. 25 — labelling of pre-packed cider -/

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 1 b) i) (vigor 1900-01-01). The sulphites mention is mandatory when
SO₂ was used and is present above 10 mg/l. Applied to vinegar by art. 26 n.º 1 c). -/
def sulphiteMentionRequired (so2Used : Bool) (so2 : Nat) : Bool := so2Used && 10 < so2

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 1 b) ii)–iii) (vigor 1900-01-01). Egg / milk mentions are mandatory when
a processing aid based on them was used for fining. -/
def eggMentionRequired (eggFining : Bool) : Bool := eggFining
def milkMentionRequired (milkFining : Bool) : Bool := milkFining

/-- Consistency of art. 25 n.º 1 b) i) with art. 6 n.º 3 b): the mention is required exactly when the SO₂ is not
deemed inexistent. -/
theorem sulphite_mention_iff_effective_so2 (s : Nat) :
    sulphiteMentionRequired true s = true ↔ effectiveSO2 s > 0 := by
  unfold sulphiteMentionRequired effectiveSO2
  by_cases h : s ≤ 10 <;> simp [h] <;> omega

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 1 c)–e), n.º 2, n.º 3 (vigor 1900-01-01). Formal checks of the cider
label: alcohol stated with at most one decimal (labelled value in hundredths must be a multiple of 10), x-height ≥
1,2 mm (tenths of mm), and, above 1,2 % vol, name, quantity and alcohol in the same visual field. -/
def ciderLabelFormOk (labelledAbv : Nat) (xHeight : Nat) (abv : Nat) (sameField : Bool) : Bool :=
  labelledAbv % 10 == 0 && 12 ≤ xHeight && (abv ≤ 120 || sameField)

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 4–5 (vigor 1900-01-01). Labelled alcohol within ± 1 % vol of the actual
value, plus the analytical tolerance of the method (parameter). -/
def abvWithinTolerance (labelled actual methodTolerance : Nat) : Bool :=
  labelled ≤ actual + 100 + methodTolerance && actual ≤ labelled + 100 + methodTolerance

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 1 f), n.º 6 (vigor 1900-01-01). Origin: mandatory when its omission
would mislead (judgment input); when the primary ingredient comes from elsewhere, its origin (or the fact that it
differs) must also be stated. -/
def originMentionsOk (omissionMisleads originStated primaryDiffers primaryOriginStated : Bool) : Bool :=
  (!omissionMisleads || originStated) && (!primaryDiffers || primaryOriginStated)

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 7 a), n.º 9 (vigor 1900-01-01). Above 1,2 % vol, a voluntary ingredient
list containing an allergen must emphasise it. -/
def allergenEmphasisRequired (abv : Nat) (listGiven containsAllergen : Bool) : Bool :=
  120 < abv && listGiven && containsAllergen

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 7 b) (vigor 1900-01-01). The voluntary date of minimum durability is
foreseen only for natural cider. -/
def durabilityDateAllowed (isNatural : Bool) : Bool := isNatural

/-- Source: DLR 7/2020/M [corpo] art. 25 n.º 10 (vigor 1900-01-01). Vintage or variety mention on natural cider:
allowed when at least 80 % of the volume (in permille) comes from that harvest year / variety. -/
def vintageOrVarietyAllowed (isNatural : Bool) (permilleFromYearOrVariety : Nat) : Bool :=
  isNatural && 800 ≤ permilleFromYearOrVariety

/-! ## Art. 26 — labelling of pre-packed vinegar -/

/-- Source: DLR 7/2020/M [corpo] art. 26 n.º 1 b), c) (vigor 1900-01-01). Vinegar: an ingredient list (headed
«ingredientes») is mandatory for aromatised vinegar; the sulphites mention follows art. 25 n.º 1 b). -/
def vinegarMandatoryList (aromatised : Bool) : Bool := aromatised

/-- Source: DLR 7/2020/M [corpo] art. 26 n.º 2 (vigor 1900-01-01). Vinegar label x-height ≥ 1,2 mm (tenths of mm). -/
def vinegarLetterOk (xHeight : Nat) : Bool := 12 ≤ xHeight

/-- Source: DLR 7/2020/M [corpo] art. 26 n.º 1 f), n.º 3 (vigor 1900-01-01). Origin mentions of vinegar, same
structure as cider. -/
def vinegarOriginOk (omissionMisleads originStated primaryDiffers primaryOriginStated : Bool) : Bool :=
  originMentionsOk omissionMisleads originStated primaryDiffers primaryOriginStated

/-- Source: DLR 7/2020/M [corpo] art. 26 n.º 4 (vigor 1900-01-01). Age or variety mention on natural cider vinegar /
apple vinegar: at least 80 % (permille) from the ageing lot / initial infusion, or from the named variety. -/
def vinegarAgeOrVarietyAllowed (permille : Nat) : Bool := 800 ≤ permille

/-! ## Art. 29 — approval of labelling -/

/-- Source: DLR 7/2020/M [corpo] art. 29 n.º 1 (vigor 1900-01-01). Pre-packed products may be marketed only after
prior approval of their labelling. -/
def mayFirstMarket (labelApproved : Bool) : Bool := labelApproved

/-- Source: DLR 7/2020/M [corpo] art. 29 n.º 3–5 (vigor 1900-01-01). Decision deadline in working days from the
registration of the submission: 5, or 10 when artisanal references require the IVBAM opinion. -/
def approvalDeadline (artisanalOpinion : Bool) : Nat := if artisanalOpinion then 10 else 5

/-- Source: DLR 7/2020/M [corpo] art. 29 n.º 4–5 (vigor 1900-01-01). Decision notified on time. -/
def notifiedOnTime (artisanalOpinion : Bool) (workingDaysElapsed : Nat) : Bool :=
  workingDaysElapsed ≤ approvalDeadline artisanalOpinion

/-- Source: DLR 7/2020/M [corpo] art. 29 n.º 6 (vigor 1900-01-01). An approval does not expire but is usable only
while the label complies with the legislation in force at the date of use. -/
def approvalUsable (approved compliesWithCurrentLaw : Bool) : Bool := approved && compliesWithCurrentLaw

/-! ## Art. 34 — coimas -/

inductive Offender | singular | colectiva
  deriving DecidableEq, Repr

inductive Breach
  | ciderRules        -- arts. 5–10
  | vinegarRules      -- arts. 11–17
  | installations     -- arts. 18–21 (n.º 2: regional industrial regime)
  | marketingLabels   -- arts. 22–31
  | nonCooperation    -- art. 32
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 34 n.º 1 (vigor 1900-01-01). Base frame in cents: € 100–3 740 (singular),
€ 250–44 890 (colectiva). -/
def baseFrame : Offender → Cents × Cents
  | .singular => (10000, 374000)
  | .colectiva => (25000, 4489000)

/-- Source: DLR 7/2020/M [corpo] art. 34 (vigor 1900-01-01). Frame for a breach: `none` for arts. 18–21 (n.º 2,
external regime); otherwise the n.º 1 frame, halved for negligence or attempt (n.º 3) and doubled for recidivism
(n.º 4), composed when both apply. -/
def coimaFrame (b : Breach) (o : Offender) (negligentOrAttempt recidivist : Bool) : Option (Cents × Cents) :=
  if b = .installations then none else
  let (lo, hi) := baseFrame o
  let (lo, hi) := if negligentOrAttempt then (lo / 2, hi / 2) else (lo, hi)
  some (if recidivist then (lo * 2, hi * 2) else (lo, hi))

theorem negligent_recidivist_eq_base (b : Breach) (o : Offender) (hb : b ≠ .installations) :
    coimaFrame b o true true = coimaFrame b o false false := by
  cases o <;> simp [coimaFrame, hb, baseFrame]

/-- The widest frame reachable is the doubled collective one, € 500–89 780. -/
theorem max_frame (b : Breach) (o : Offender) (n r : Bool) (lo hi : Cents)
    (h : coimaFrame b o n r = some (lo, hi)) : 5000 ≤ lo ∧ hi ≤ 8978000 := by
  cases o <;> cases n <;> cases r <;> by_cases hb : b = .installations <;>
    simp [coimaFrame, baseFrame, hb] at h
  all_goals (obtain ⟨rfl, rfl⟩ := h; decide)

/-! ## Art. 35 — accessory sanctions -/

inductive Accessory | seizure | activityBan | subsidyLoss | fairsBan
  deriving DecidableEq, Repr

/-- Source: DLR 7/2020/M [corpo] art. 35 (vigor 1900-01-01). An accessory sanction requires a coima for the same
offence (and a judgment on gravity and guilt); the bans of n.º 1 b)–d) last at most 2 years (24 months) from the
final decision; seizure has no duration. -/
def accessoryOk (coimaImposed gravityJustifies : Bool) (s : Accessory) (months : Nat) : Bool :=
  coimaImposed && gravityJustifies &&
    match s with
    | .seizure => true
    | _ => months ≤ 24

end Law.Acts.DLR_7_2020_M.P007
