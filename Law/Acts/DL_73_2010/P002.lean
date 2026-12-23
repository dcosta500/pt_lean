import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting
import Law.Fiscal.CIEC

/-!
# Código dos IEC (`DL 73/2010 [anexo]`), batch 002: 65, 67, 69, 70, 84, 86, 87, 87-A, 89, 90, 92-A, 100, 101, 102, 106, 108, 110, 111

Rates of the same Code are in `Law.Fiscal.CIEC` and are reused here.

## Formalized
* **65** irregularities with products already released elsewhere: where the tax falls due, the three-year
  shift, who owes it, refund and release of the guarantee, missing registration.
* **67** alcohol exemptions, including the home-production rules. **69** denaturing operations.
  **70** sale of therapeutic alcohol. **84** storage tax warehouses.
* **86 / 110** stamps for spirits and tobacco: tax on missing stamps, the 25 % guarantee.
* **87** sale or destruction of seized goods. **87-A** scope of the tax on non-alcoholic drinks.
* **89** exemptions for fuels and electricity, with their NC codes. **90** biofuels and renewable gases.
* **92-A** CO2 add-on: the yearly rate, its floor, its scope. **100** products that need movement documents.
* **101** what is manufactured tobacco. **102** tobacco exemptions. **106** autumn quota on releases.
  **108** new brands and discontinued brands. **111** holding and selling prohibited tobacco.

## Units
Strength in hundredths of % vol (as in `CIEC`), NC codes as 8-digit numbers (`NC 2710 19 43` = `27101943`),
weights in mg, roll length and perimeter in tenths of mm, money in cents. Other units are in the docstrings.
Open-textured facts and facts fixed by other acts are `Bool` inputs.

## Readings
* Periods counted from an event exclude its day, and periods in years or months end on the matching day
  (Código Civil 279.º b), c)), through `Date.addDays`, `addMonths`, `addYears`.
* 67 n.º 5 a): the 50 litres are a condition on the producer, so the 51st litre loses the whole exemption.
* 69 n.º 3: "no prazo de dois dias úteis anteriores à operação" is left as two readings
  (`denaturingNotice*`), both counted back from the operation, whose own day does not count.
* 84 n.º 2: the text asks a starting business only to *declare* the estimated turnover and does not say
  that the estimate must pass the threshold; the estimate is therefore an input that is not compared.
* 84 n.º 3 applies to every alcohol warehouse, also to the bodies that n.º 1 dispenses.
* 89 n.º 1 d): "consumidos nas Regiões Autónomas" is attached to the gas oils only (flag for the other reading).
* 89 n.º 2 e): "as instalações previstas na alínea f)" is read with the exclusion that f) itself makes of entities
  whose main activity is producing power.
* 89 n.º 2 f): the 1 MW is read as a condition on the installation.
* 106 n.º 2: the "fator de majoração" is read as a percentage added to the average.
* 100 n.º 1 c): the distillation test is left as two readings (`DistilScope`).
* 106 n.º 9: excess measured month by month or over the whole period, both given.
* 110 n.º 4: the "ou" before "que não sejam apresentadas" is taken literally; the narrower reading is
  `stampDeemedReleasedNarrow`.

## Findings
* `heated_substitute_never_equated`, `substitute_literal_eq_intended`: 101 n.º 13 equates tobacco-free
  products to heated tobacco when they meet the criteria "definidos nos n.os 4 a 9", but heated tobacco is
  defined in n.º 10. Lei 82-B/2014 (207.º) wrote "n.os 4 a 9" when heated tobacco was n.º 9;
  Lei 7-A/2016 (157.º) inserted n.º 3 and renumbered without updating the reference. It depends
  on reading "n.os 4 a 9" literally; the alternative, "n.os 5 a 10", is the intended range
  (`substitute_literal_eq_intended`).
* `cited_paragraph_sets_no_limit`: 106 n.º 9 taxes what exceeds "o limite quantitativo referido no n.º 6";
  n.º 6 sets none (the limit is in n.º 2). It depends on reading the reference literally: n.º 6
  only gives the months of the average for new products, so it can be read as pointing at the
  limit those months feed.
  Lei 83-C/2013 and Lei 82-B/2014 already say "n.º 4" there; Lei 24-E/2022 is not in the DB.
* `beer_mix_in_both_taxes`, `beer_mix_double_charge`: a sweetened beer mix of NC 2206 with more than 0,5 % and
  up to 1,2 % vol. is "cerveja" (66 n.º 2 a)) and also a "bebida não alcoólica" (87-A n.º 1 b)).
  No rule of 87-A to 87-F takes it out of one of them. It depends on reading the two scopes as
  written; the alternative is that a drink taxed as "bebida alcoólica" (66 n.º 1) is not a
  "bebida não alcoólica".
* `highest_price_gives_lowest_tax`: 110 n.º 6 taxes missing cigarette stamps on the operator's highest price;
  when all its prices are at or below the national average, that is the price with the *lowest* tax
  (103 n.º 5: minimum tax = reference minimum less the VAT on the package's price, so it falls
  as the price rises).
* `strong_pouch_untaxed`: 101 n.º 12 defines the taxed pouch by a cap of 12 mg of (natural) nicotine, so
  a stronger pouch, or one with only synthetic nicotine, is outside the tax. It depends on reading "até 12 mg" as
  part of the definition, per sachet, and matters only if such pouches may be sold; no ban was found in the DB.

## Noted, not claimed as findings
* 101 n.º 4 ("critérios definidos no número anterior") has the same slip: n.º 3 only separates cigars from
  cigarillos by weight. The criteria are plainly those of n.º 2, and that is how it is encoded.
* 100 n.º 1 h) still lists NC 3824 90 91 and 3824 90 97, while 88 n.º 2 h) taxes biofuels under other codes
  (`taxed_biofuels_not_listed`). 5.º n.º 2 refers to the updated Nomenclature, which may bridge the two lists.
* 111 n.º 2–3 and 61 n.º 3: `car_limit_stricter`. 61 is about the tax, 111 about possession.
* 106 n.º 7 repeats n.º 5 word for word; n.º 6 repeats n.º 4 but now points to the period of n.º 5.
* 89 n.º 8 still names alínea j) of n.º 1, which is revoked.

## Left out
* The factor table of 92-A n.º 1 is not in the DB ("ver documento original"): the factor is a parameter.
* Duties with nothing to compute: 69 n.º 5, 70 n.º 6, 87 n.º 6, 89 n.º 7 (quarterly report by the DGEG),
  92-A n.º 6, 108 n.º 4, 110 n.º 2; and everything left to a portaria.
-/

namespace Law.Acts.DL_73_2010.P002
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Fiscal

/-! ## 65 — irregularities with products already released for consumption in another Member State -/

/-- Where the irregularity is known to have happened. -/
inductive Place | national | otherMemberState | undetermined
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 65 n.º 1, 2 and 3 (vigor 2026-01-01). Is the tax due in Portugal? Yes if
the irregularity happened here (n.º 1), or if the place cannot be determined and it was detected here
(n.º 2), unless within three years of the acquisition of the products it is found that it really happened in
another Member State (n.º 3). `foundElsewhere` is the date of that finding, if any. -/
def irregularityTaxedHere (place : Place) (detectedHere : Bool) (acquired : Date)
    (foundElsewhere : Option Date) : Bool :=
  match place with
  | .national => true
  | .otherMemberState => false
  | .undetermined => detectedHere &&
      match foundElsewhere with
      | some d => !decide (d ≤ addYears acquired 3)
      | none => true

/-- Persons who owe the tax under 65 n.º 4. -/
inductive IrregularityDebtor | guarantor | everyParticipant | purchaser
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 65 n.º 4 (vigor 2026-01-01). The tax is owed by the person who guaranteed
its payment (tax representative, 62.º n.º 4 a)) or by all who took part in the irregularity; when the
representative failed its obligations (62.º n.º 5) the purchaser answers instead. -/
def irregularityDebtors (representativeDefaulted : Bool) : List IrregularityDebtor :=
  if representativeDefaulted then [.purchaser] else [.guarantor, .everyParticipant]

/-- What is given back in Portugal under 65 n.º 5. -/
structure Relief where
  refund : Bool
  releaseGuarantee : Bool
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 65 n.º 5 (vigor 2026-01-01). When the irregularity happened in another
Member State during a movement of products already released for consumption, and payment there is proved:
a) refund of the tax on products released for consumption here; b) release of the guarantee lodged by the
certified consignee or the tax representative, according to the case. -/
def irregularityRelief (inOtherMemberState paymentThereProved releasedHere guaranteeLodged : Bool) : Relief :=
  let ok := inOtherMemberState && paymentThereProved
  ⟨ok && releasedHere, ok && guaranteeLodged⟩

/-- Source: DL 73/2010 [anexo] art. 65 n.º 6 (vigor 2026-01-01). It is itself an irregularity if any person
involved in the movement lacks the required registration or certification. The list says, for each person
involved, whether it is registered or certified. -/
def statusIrregularity (registered : List Bool) : Bool := registered.any (fun r => !r)

/-- The finding on the last day of the three years still moves the tax; on the next day it does not. -/
theorem three_year_shift_boundary :
    irregularityTaxedHere .undetermined true ⟨2026, 3, 10⟩ (some ⟨2029, 3, 10⟩) = false ∧
    irregularityTaxedHere .undetermined true ⟨2026, 3, 10⟩ (some ⟨2029, 3, 11⟩) = true := by decide

/-! ## 67 — exemptions: alcohol and alcoholic drinks -/

/-- Uses listed in 67 n.º 1, for alcohol and alcoholic drinks. -/
inductive DrinkUse
  /-- a) making products not for human consumption. -/
  | nonHumanProduct (denatured distributedLawfully : Bool)
  /-- b) making vinegar of NC 2209. -/
  | vinegar2209
  /-- c) making aromas for foodstuffs and non-alcoholic drinks of strength `alc`. -/
  | aromas (alc : Nat)
  /-- d) making foodstuffs; `centilitres` of pure alcohol per 100 kg of product. -/
  | foodstuff (chocolate : Bool) (centilitres : Nat)
  /-- e) production tests, scientific purposes, samples for analysis. -/
  | testsOrScience
  /-- f) manufacturing processes. -/
  | process (finalProductHasAlcohol : Bool)
  /-- g) making constituent products not subject to the tax. -/
  | untaxedConstituent
  /-- h) making agri-food products. -/
  | agriFood (modifiedWines : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 67 n.º 1 a)–h) (vigor 1900-01-01). Exempt uses of alcohol and alcoholic
drinks. Limits: 1,2 % vol. for the product flavoured (c); 8,5 l of pure alcohol per 100 kg of chocolate and
5 l per 100 kg of other food (d). -/
def drinkUseExempt : DrinkUse → Bool
  | .nonHumanProduct denatured lawful => denatured && lawful
  | .vinegar2209 => true
  | .aromas alc => alc ≤ 120
  | .foodstuff chocolate cl => cl ≤ (if chocolate then 850 else 500)
  | .testsOrScience => true
  | .process hasAlcohol => !hasAlcohol
  | .untaxedConstituent => true
  | .agriFood modifiedWines => modifiedWines

/-- Uses listed in 67 n.º 3, for alcohol only. -/
inductive AlcoholUse
  /-- a) industrial purposes; the flag says whether 68.º is met (denatured, or authorised not to be). -/
  | industrial (meetsDenaturingRule : Bool)
  /-- b) distributed fully denatured under Regulation (EU) 162/2013. -/
  | fullyDenatured
  /-- c) own consumption of hospitals and other health establishments, public or private. -/
  | healthEstablishment
  /-- d) laboratory tests and scientific research. -/
  | laboratory
  /-- e) therapeutic and sanitary purposes. -/
  | therapeutic
  /-- f) making medicines, human or veterinary. -/
  | medicines
  /-- g) making food supplements, individual package in millilitres. -/
  | foodSupplement (packageMl : Nat) (marketedLawfully : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 67 n.º 3 a)–g) (vigor 1900-01-01). Further exemptions for alcohol; food
supplements only in individual packages of at most 0,15 l. -/
def alcoholUseExempt : AlcoholUse → Bool
  | .industrial ok => ok
  | .fullyDenatured | .healthEstablishment | .laboratory | .therapeutic | .medicines => true
  | .foodSupplement ml lawful => ml ≤ 150 && lawful

/-- Source: DL 73/2010 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Beer and other fermented drinks made by a
private person and drunk by the producer, the household or guests, with nothing paid in return: exempt and
free of every obligation, with no limit of quantity. -/
def homeFermentedExempt (madeByPrivatePerson drunkByProducerHouseholdOrGuests paidFor : Bool) : Bool :=
  madeByPrivatePerson && drunkByProducerHouseholdOrGuests && !paidFor

/-- Source: DL 73/2010 [anexo] art. 67 n.º 5 a)–c) (vigor 1900-01-01). Fruit spirits made by a private person:
the conditions of n.º 4, and at most 50 litres a year, own fruit from land held by the producer, and an
authorised distillery or a small simple still registered with customs. -/
def homeSpiritsExempt (madeByPrivatePerson drunkByProducerHouseholdOrGuests paidFor : Bool) (litresPerYear : Nat)
    (ownFruitFromOwnLand authorisedDistillery smallSimpleStill stillRegistered : Bool) : Bool :=
  homeFermentedExempt madeByPrivatePerson drunkByProducerHouseholdOrGuests paidFor && litresPerYear ≤ 50 &&
  ownFruitFromOwnLand && (authorisedDistillery || (smallSimpleStill && stillRegistered))

/-! ## 69 — denaturing operations -/

/-- Source: DL 73/2010 [anexo] art. 69 n.º 1, 2 (vigor 1900-01-01). Denaturing needs the authorisation of the
customs office and takes place in a tax warehouse, or exceptionally where the alcohol will be used, if the
entity receiving it asks. -/
def denaturingPlaceAllowed (authorised inTaxWarehouse atPlaceOfUse requestedByRecipient : Bool) : Bool :=
  authorised && (inTaxWarehouse || (atPlaceOfUse && requestedByRecipient))

/-- Reading 1: the declaration (kind and volume of alcohol, kind and quantity of denaturant) is
lodged at least two business days before the operation: two of them from the day of the declaration
to the eve of the operation. Dates are day numbers, `biz` says which days are business days.

Source: DL 73/2010 [anexo] art. 69 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def denaturingNoticeMinimum (biz : Nat → Bool) (declared operation : Nat) : Prop :=
  Law.Prazos.addC biz (declared - 1) 2 < operation

/-- Reading 2, closer to the words "no prazo de dois dias úteis anteriores à operação": it is lodged
before the operation and not before the second business day that precedes it, so at most one
business day lies strictly between the two. A declaration on a closed day just before that second
business day is outside the period.

Source: DL 73/2010 [anexo] art. 69 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def denaturingNoticeWindow (biz : Nat → Bool) (declared operation : Nat) : Prop :=
  declared < operation ∧ operation ≤ Law.Prazos.addC biz declared 2

/-- The first day of kind `biz` counted from `day` itself. -/
theorem next_da_vespera (biz : Nat → Bool) (hA : Law.Prazos.Adequate biz) (day : Nat)
    (hd : 1 ≤ day) :
    Law.Prazos.next biz (day - 1) = if biz day then day else Law.Prazos.next biz day := by
  have hs : day - 1 + 1 = day := by omega
  have hge := Law.Prazos.next_gt biz (day - 1)
  split
  · rename_i hb
    have := Law.Prazos.firstFrom_self biz Law.Prazos.W day hb
    unfold Law.Prazos.next; rw [hs]; exact this
  · rename_i hb
    have hmono := Law.Prazos.next_mono biz (Nat.sub_le day 1)
    have hhit := Law.Prazos.next_hit biz hA (day - 1)
    have hne : Law.Prazos.next biz (day - 1) ≠ day := fun h => hb (h ▸ hhit)
    have hle : Law.Prazos.next biz day ≤ Law.Prazos.next biz (day - 1) :=
      Law.Prazos.firstFrom_le_of biz Law.Prazos.W _ _
        (by have := Law.Prazos.next_le biz (day - 1); omega) hhit
    omega

/-- The two readings of 69 n.º 3 agree only for a declaration on a business day, namely the second
one before the operation: an operator who wants to be safe has a single day to declare. -/
theorem denaturing_notice_readings (biz : Nat → Bool) (hA : Law.Prazos.Adequate biz)
    (declared operation : Nat) (hd : 1 ≤ declared) :
    (denaturingNoticeMinimum biz declared operation ∧
        denaturingNoticeWindow biz declared operation) ↔
      biz declared = true ∧ Law.Prazos.addC biz declared 1 < operation ∧
        operation ≤ Law.Prazos.addC biz declared 2 := by
  have h1 := Law.Prazos.next_gt biz declared
  have h2 := next_da_vespera biz hA declared hd
  have h3 : Law.Prazos.addC biz (declared - 1) 2 =
      Law.Prazos.next biz (Law.Prazos.next biz (declared - 1)) := rfl
  have h4 : Law.Prazos.addC biz declared 2 =
      Law.Prazos.next biz (Law.Prazos.addC biz declared 1) := rfl
  have h5 : Law.Prazos.addC biz declared 1 = Law.Prazos.next biz declared := rfl
  unfold denaturingNoticeMinimum denaturingNoticeWindow
  rw [h3, h4, h5, h2]
  cases biz declared
  · simp only [Bool.false_eq_true, if_false, false_and, iff_false]
    omega
  · simp only [if_true, true_and]
    omega

/-- For an operation on Tuesday 17 March 2026, a declaration on Sunday the 15th misses the two
business days of reading 1. The safe day is Friday the 13th. -/
example :
    ¬ denaturingNoticeMinimum Law.Prazos.pt.biz (toDays ⟨2026, 3, 15⟩) (toDays ⟨2026, 3, 17⟩) ∧
    denaturingNoticeMinimum Law.Prazos.pt.biz (toDays ⟨2026, 3, 13⟩) (toDays ⟨2026, 3, 17⟩) ∧
    denaturingNoticeWindow Law.Prazos.pt.biz (toDays ⟨2026, 3, 13⟩) (toDays ⟨2026, 3, 17⟩) := by
  unfold denaturingNoticeMinimum denaturingNoticeWindow; decide +kernel

/-- Source: DL 73/2010 [anexo] art. 69 n.º 4 (vigor 1900-01-01). On the mainland each operation must cover at
least 20 hl (given in litres), unless customs authorises a smaller one for duly founded reasons. No minimum
applies in the Autonomous Regions. -/
def denaturingVolumeAllowed (onMainland : Bool) (litres : Nat) (foundedAndAuthorised : Bool) : Bool :=
  !onMainland || 2000 ≤ litres || foundedAndAuthorised

/-- Source: DL 73/2010 [anexo] art. 69 n.º 6 (vigor 1900-01-01). Ethyl distillate (66.º n.º 2 i)) can be declared
for consumption only after denaturing; the paragraph puts no such condition on other alcohol. -/
def declarableForConsumption (isEthylDistillate denatured : Bool) : Bool := !isEthylDistillate || denatured

/-! ## 70 — alcohol for therapeutic and sanitary purposes -/

/-- Outlets for the sale to the public. -/
inductive Outlet | pharmacy | drugstore | shopWithDrugstoreSection | other
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 70 n.º 1, 2 (vigor 1900-01-01). Sale to the public: only in pharmacies,
drugstores and shops with a drugstore section, packaged, and at most 0,25 l (250 ml). It covers diluted and
denatured alcohol too. -/
def therapeuticSaleAllowed (o : Outlet) (packaged : Bool) (ml : Nat) : Bool :=
  o != .other && packaged && ml ≤ 250

/-- Source: DL 73/2010 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Packages of partially denatured alcohol are
colourless and the label states the strength, which must lie between 70 % and 96 % v/v inclusive, the
percentage and name of the denaturant, "uso externo", and the tax warehouse of denaturing and packaging. -/
def partiallyDenaturedPackageOk (colourless : Bool) (strengthOnLabel : Option Nat)
    (denaturantStated externalUseStated warehouseStated : Bool) : Bool :=
  colourless && (match strengthOnLabel with | some s => 7000 ≤ s && s ≤ 9600 | none => false) &&
  denaturantStated && externalUseStated && warehouseStated

/-- Source: DL 73/2010 [anexo] art. 70 n.º 4, 5 (vigor 1900-01-01). Who may bottle alcohol for sale to the public:
holders of tax warehouses; for therapeutic and sanitary alcohol also makers of pharmaceutical specialities,
who must register with customs. Alcohol imported already packaged is outside the rule. -/
def bottlingAllowed (importedPackaged warehouseHolder therapeutic pharmaceuticalMaker registered : Bool) : Bool :=
  importedPackaged || warehouseHolder || (therapeutic && pharmaceuticalMaker && registered)

/-! ## 84 — storage tax warehouses -/

/-- Mainland and the two Autonomous Regions. -/
inductive Territory | mainland | azores | madeira
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 84 n.º 1 a) (vigor 1900-01-01). Turnover of the previous year that must be
exceeded, in cents: 150 000 € on the mainland, 75 000 € in the Autonomous Regions. -/
def storageTurnover : Territory → Int
  | .mainland => 15000000
  | _ => 7500000

/-- An application for a storage warehouse for alcohol or alcoholic drinks. -/
structure StorageApplicant where
  territory : Territory
  /-- Public body, or entity for intervention, quality control or protection of designations of origin. -/
  publicOrControlBody : Bool
  turnoverPreviousYear : Cents
  startingActivity : Bool
  declaredEstimatedTurnover : Bool
  areaM2 : Nat
  easyAccess : Bool
  controlsPossible : Bool
  wholesaleLicence : Bool
  mainlyStorageServices : Bool

/-- Source: DL 73/2010 [anexo] art. 84 n.º 1, 2 (vigor 1900-01-01). Conditions on top of those of 24.º, not
required from public and control bodies: a) turnover above the threshold, which a starting business may
replace by a commitment declaring its estimate; b) at least 100 m2, easy access and effective control;
c) wholesale licence, except for operators whose main activity is storage services. -/
def storageGeneralOk (a : StorageApplicant) : Bool :=
  a.publicOrControlBody ||
  ((storageTurnover a.territory < a.turnoverPreviousYear || (a.startingActivity && a.declaredEstimatedTurnover)) &&
   (100 ≤ a.areaM2 && a.easyAccess && a.controlsPossible) &&
   (a.wholesaleLicence || a.mainlyStorageServices))

/-- Products stored, for the extra conditions of 84 n.º 3 and 4. -/
inductive Stored
  /-- Alcohol, with the founded forecast of the average yearly movement in hl. -/
  | alcohol (forecastHl : Nat)
  /-- Wine-sector products; the flag says whether the tanks meet 83.º n.º 2. -/
  | wineSector (tanksCompliant : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 84 n.º 3, 4 (vigor 1900-01-01). Alcohol warehouses also need a founded
forecast of an average yearly movement of at least 5000 hl on the mainland or 1000 hl in the Autonomous
Regions; tanks for wine-sector products must meet 83.º n.º 2. -/
def storageExtraOk (t : Territory) : Stored → Bool
  | .alcohol hl => (if t = .mainland then 5000 else 1000) ≤ hl
  | .wineSector ok => ok
  | .other => true

/-! ## 86 — stamps on spirits -/

/-- Source: DL 73/2010 [anexo] art. 86 n.º 1, 2 and 8 (vigor 1900-01-01). Spirits packaged for sale to the public
may be released, or held for sale, only with the special stamp, fixed indelibly on a visible place. -/
def spiritsPackageLawful (packagedForPublic stamped indelible visible : Bool) : Bool :=
  !packagedForPublic || (stamped && indelible && visible)

/-- Persons who may buy stamps for spirits. -/
inductive StampBuyer
  /-- Operator of 4.º n.º 1. -/
  | operator (mainlyStorageServices : Bool)
  /-- Depositor of goods with such an operator. -/
  | depositor (operatorMainlyStorageServices : Bool)
  /-- n.º 4: person liable for the customs debt on import, holder for commercial purposes, buyer at a judicial
  or administrative sale, taxable persons of 4.º n.º 2 d) to h). -/
  | regularised (taxSituationRegularised : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 86 n.º 3, 4 (vigor 1900-01-01). Stamps are sold to the operators, except that
the depositors buy them when the operator mainly provides storage services; and to the persons of n.º 4 once
their tax situation is regularised. -/
def mayBuySpiritsStamps : StampBuyer → Bool
  | .operator storage => !storage
  | .depositor storage => storage
  | .regularised ok => ok

/-- A spirits product: contents of one package in ml and strength in hundredths of % vol. -/
structure Spirit where
  ml : Nat
  alc : Nat
  deriving DecidableEq, Repr

/-- Tax on one package in units of 10⁻⁹ cent: `rate` (cents per hl of pure alcohol) × ml × strength. -/
def packageTax (rate : Nat) (s : Spirit) : Nat := rate * (s.ml * s.alc)

/-- Largest tax per package over the products sold by the operator. -/
def worstTax (rate : Nat) (sold : List Spirit) : Nat := sold.foldr (fun s m => max (packageTax rate s) m) 0

/-- Source: DL 73/2010 [anexo] art. 86 n.º 5, 6 and 7 (vigor 1900-01-01). Tax due when the use of `missing` stamps
is not proved, in units of 10⁻⁹ cent. `rate` is the rate of 76.º n.º 2 (the full rate, today
`CIEC.spiritsRate` cents/hl). If the product the stamps were meant for is known, its contents and usual
strength count; otherwise the product sold by the operator that gives the most tax. -/
def missingSpiritsStampTax (rate missing : Nat) (intended : Option Spirit) (sold : List Spirit) : Nat :=
  missing * match intended with
    | some s => packageTax rate s
    | none => worstTax rate sold

theorem packageTax_le_worst (rate : Nat) (sold : List Spirit) (s : Spirit) (h : s ∈ sold) :
    packageTax rate s ≤ worstTax rate sold := by
  induction sold with
  | nil => cases h
  | cons a t ih =>
    simp only [worstTax, List.foldr_cons]
    rcases List.mem_cons.mp h with rfl | h
    · exact Nat.le_max_left _ _
    · exact Nat.le_trans (ih h) (Nat.le_max_right _ _)

/-- Proving which product the stamps were for never costs the operator more than staying silent. -/
theorem identifying_product_never_costs (rate missing : Nat) (sold : List Spirit) (s : Spirit) (h : s ∈ sold) :
    missingSpiritsStampTax rate missing (some s) sold ≤ missingSpiritsStampTax rate missing none sold :=
  Nat.mul_le_mul_left _ (packageTax_le_worst rate sold s h)

/-- Source: DL 73/2010 [anexo] art. 86 n.º 9 (vigor 1900-01-01).
Source: DL 73/2010 [anexo] art. 110 n.º 8 (vigor 1900-01-01). An operator without IEC status must lodge, before it
can order stamps, a guarantee of at least 25 % of the tax on the corresponding products; holders of a status
need none under these paragraphs. -/
def stampGuaranteeOk (hasIecStatus : Bool) (guarantee taxOnProducts : Cents) : Bool :=
  hasIecStatus || taxOnProducts * 25 ≤ guarantee * 100

/-! ## 87 — sale or destruction of seized, abandoned or overdue goods -/

/-- Events that start the 60 days of 87 n.º 1. -/
inductive DisposalStart
  | forfeitureFinal          -- res judicata of the declaration of forfeiture to the Treasury
  | abandonmentDeclared      -- declaration of abandonment
  | courtCertificateSent     -- court certificate sent
  | destinationTermExpired   -- end of the term to give the goods a customs or tax destination
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Last day to sell or destroy the goods: 60 days
from the event, even if there is no court judgment yet. Goods not in bottles are covered always, bottled
ones only if the interested party asks (`none` = the rule does not apply). -/
def disposalDeadline (bottled requestedByInterested : Bool) (start : DisposalStart × Date) : Option Date :=
  if bottled && !requestedByInterested then none else some (start.2.addDays 60)

/-- Source: DL 73/2010 [anexo] art. 87 n.º 2 (vigor 1900-01-01). If the seizing body is not the customs authority it
must report the seizure to it, with the identification of the goods, within 15 days of the seizure. -/
def seizureReportDeadline (seizedByCustoms : Bool) (seizure : Date) : Option Date :=
  if seizedByCustoms then none else some (seizure.addDays 15)

/-- Source: DL 73/2010 [anexo] art. 87 n.º 3 (vigor 1900-01-01). Amount deposited to the order of the case: the price
less the sums due, among them EU own resources and transport, analysis and storage. The text has no rule
for charges above the price (negative result). -/
def depositedProceeds (price ownResources transport analyses storage otherDue : Cents) : Cents :=
  price - (ownResources + transport + analyses + storage + otherDue)

/-- Source: DL 73/2010 [anexo] art. 87 n.º 4, 5 (vigor 1900-01-01). First component: may this person bid? For alcohol
only authorised warehousekeepers holding a tax warehouse for alcohol; no restriction for alcoholic drinks.
Second component: must the winner issue the electronic administrative document, with its own tax warehouse
as destination? Only if it is an authorised warehousekeeper. -/
def auctionRules (isAlcohol authorisedWarehousekeeper holdsAlcoholWarehouse : Bool) : Bool × Bool :=
  (!isAlcohol || (authorisedWarehousekeeper && holdsAlcoholWarehouse), authorisedWarehousekeeper)

/-! ## 87-A — non-alcoholic drinks subject to the tax -/

/-- Drinks and concentrates, with the four-digit NC heading and the strength in hundredths of % vol. -/
inductive SoftProduct
  | drink (heading : Nat) (sweetened forHumanConsumption : Bool) (alc : Nat)
  /-- Syrup, other liquid, powder, granules or other solid form. -/
  | concentrate (forTaxedDrinks preparedAtConsumerOrRetailer : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 87-A n.º 1 a)–c) (vigor 1900-01-01). Subject to the tax: a) drinks of NC 2202
for human consumption with added sugar or sweetener; b) drinks of NC 2204, 2205, 2206 and 2208 with more
than 0,5 % and at most 1,2 % vol.; c) concentrates to prepare them on the premises of the final consumer or
of a retailer. -/
def softTaxed : SoftProduct → Bool
  | .drink h sweetened human alc =>
      (h == 2202 && sweetened && human) ||
      ((h == 2204 || h == 2205 || h == 2206 || h == 2208) && 50 < alc && alc ≤ 120)
  | .concentrate forTaxed atPremises => forTaxed && atPremises

/-- Source: DL 73/2010 [anexo] art. 87-A n.º 2 (vigor 1900-01-01). Products bought in another Member State are taxed
here, unless it is a purchase for personal use (criteria of 61.º n.º 2, an input) carried by the buyer. -/
def softTaxedFromOtherMemberState (p : SoftProduct) (personalUse carriedByBuyer : Bool) : Bool :=
  softTaxed p && !(personalUse && carriedByBuyer)

/-- "Cerveja" in 66.º n.º 2 a): NC 2203, or a mix of beer with non-alcoholic drinks of NC 2206, in both cases
above 0,5 % vol. (Helper for the comparison below.) -/
def isBeer (heading : Nat) (beerMix : Bool) (alc : Nat) : Bool :=
  (heading == 2203 || (heading == 2206 && beerMix)) && 50 < alc

/-- **Finding.** Every beer mix of NC 2206 above 0,5 % and up to 1,2 % vol. is in the scope of both taxes.
87-B n.º 1 e) takes out of the second tax only drinks with no added sugar or sweetener. -/
theorem beer_mix_in_both_taxes (alc : Nat) (sweetened human : Bool) (h1 : 50 < alc) (h2 : alc ≤ 120) :
    isBeer 2206 true alc = true ∧ softTaxed (.drink 2206 sweetened human alc) = true := by
  simp [isBeer, softTaxed, h1, h2]

/-- What the overlap costs a mix with added sugar or sweetener (without them 87-B n.º 1 e) exempts it from the
second tax): 9,64 €/hl of beer tax plus at least 1,16 €/hl (87-C n.º 2), for any degree Plato
`pl` and any sugar content `g`. -/
theorem beer_mix_double_charge (alc pl g : Nat) (h1 : 50 < alc) (h2 : alc ≤ 120) :
    CIEC.beerRate alc pl = 964 ∧ 964 + 116 ≤ CIEC.beerRate alc pl + CIEC.drinkRate (CIEC.sugarBand g) := by
  have hb : CIEC.beerRate alc pl = 964 := by
    unfold CIEC.beerRate
    rw [if_neg (by omega), if_pos (by omega)]
  refine ⟨hb, ?_⟩
  rw [hb]
  unfold CIEC.sugarBand
  split
  · decide
  · split
    · decide
    · split <;> decide

/-- Plain beer (NC 2203) has no overlap, whatever its strength. -/
theorem plain_beer_no_overlap (sweetened human : Bool) (alc : Nat) :
    softTaxed (.drink 2203 sweetened human alc) = false := by simp [softTaxed]

/-! ## 89 — exemptions for petroleum and energy products and electricity -/

/-- `code` lies in heading `h` (four digits). -/
def inHeading (h code : Nat) : Bool := code / 10000 == h

/-- NC 2710 19 43 to 2710 19 48 and 2710 20 11 to 2710 20 19 (gas oils). -/
def gasOil (c : Nat) : Bool := (27101943 ≤ c && c ≤ 27101948) || (27102011 ≤ c && c ≤ 27102019)

/-- Use of a petroleum or energy product, one constructor per alínea of 89 n.º 1. -/
inductive FuelUse
  /-- a) use other than as motor fuel or as heating fuel. -/
  | neitherFuelNorHeating
  /-- b) air navigation. -/
  | aviation (privateLeisure : Bool)
  /-- c) coastal maritime and inland navigation, fishing and aquaculture included. -/
  | navigation (privateLeisure : Bool)
  /-- d) production of electricity or of electricity and heat. -/
  | powerProduction (mainActivity inAutonomousRegion : Bool)
  /-- e) public passenger transport. -/
  | publicTransport
  /-- f) installation under the EU emissions trading system (CELE) or a rationalisation agreement (ARCE). -/
  | emissionsOrEfficiencyScheme (sulphurAtMostHalfPercent mainlyPowerProducer : Bool)
  /-- g) content of normal tanks and special containers of vehicles coming from other Member States. -/
  | vehicleTank (normalTankOrSpecialContainer fromOtherMemberState : Bool)
  /-- i) rail transport of passengers and goods. -/
  | rail
  /-- l) economically vulnerable final customers with the social tariff. -/
  | socialTariff
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 89 n.º 1 a)–g), i), l) (vigor 2023-05-18). Is the product `c` exempt in the use
`u` (proved)? `regionsForAll` is the alternative reading of d), in which "consumidos nas Regiões Autónomas"
limits the fuel oils and the gases too, and not only the gas oils. Alíneas h) and j) are revoked. -/
def fuelExempt (regionsForAll : Bool) (c : Nat) : FuelUse → Bool
  | .neitherFuelNorHeating => !(27101981 ≤ c && c ≤ 27101999)
  | .aviation leisure => !leisure
  | .navigation leisure => !leisure &&
      (gasOil c || (27101962 ≤ c && c ≤ 27101967) || c == 27102032 || c == 27102038)
  | .powerProduction main region => main &&
      ((((27101962 ≤ c && c ≤ 27101967) || (27102032 ≤ c && c ≤ 27102038) || inHeading 2711 c)
          && (region || !regionsForAll)) ||
       (gasOil c && region))
  | .publicTransport => inHeading 2711 c
  | .emissionsOrEfficiencyScheme lowSulphur mainlyPower => !mainlyPower &&
      (inHeading 2701 c || inHeading 2702 c || inHeading 2704 c || inHeading 2713 c ||
       ((c == 27101962 || c == 27101966) && lowSulphur) || inHeading 2711 c)
  | .vehicleTank normal fromOther => normal && fromOther
  | .rail => gasOil c
  | .socialTariff => c == 27111100 || c == 27112100

/-- Source: DL 73/2010 [anexo] art. 89 n.º 3, 4 (vigor 2023-05-18). "Recreio privada", for aircraft and boats: used by
the owner, or by whoever may use it by hire or otherwise, for non-commercial purposes, in particular other
than carrying people or goods, or providing services, for payment or for public authorities. -/
def privateLeisure (usedByOwnerOrEntitledUser commercialPurpose paidTransportOrServices forPublicAuthorities : Bool) :
    Bool :=
  usedByOwnerOrEntitledUser && !commercialPurpose && !paidTransportOrServices && !forPublicAuthorities

/-- Tanks described in 89 n.º 5. -/
inductive Tank
  /-- a) on motor vehicles. -/
  | vehicle (fixedByMakerOnAllOfType directUseOfFuel : Bool)
  /-- b) gas tanks for use as motor fuel, or for other devices the vehicle may have. -/
  | gas (directUseAsMotorFuel forOtherDevices : Bool)
  /-- c) on containers, for refrigeration and similar systems during transport. -/
  | container (fixedByMakerOnAllOfType directUseOfFuel : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 89 n.º 5 a)–c) (vigor 2023-05-18). "Reservatórios normais": fixed permanently by
the maker on every vehicle or container of the type and allowing direct use of the fuel; or gas tanks for
direct use as motor fuel or for other devices of the vehicle. -/
def normalTank : Tank → Bool
  | .vehicle fixed direct | .container fixed direct => fixed && direct
  | .gas motor devices => motor || devices

/-- Source: DL 73/2010 [anexo] art. 89 n.º 6 (vigor 2023-05-18). "Contentores especiais": containers with devices
specially adapted for refrigeration, ventilation, thermal insulation or similar systems. -/
def specialContainer (refrigeration ventilation insulation similar : Bool) : Bool :=
  refrigeration || ventilation || insulation || similar

/-- Use of electricity, one constructor per alínea of 89 n.º 2. -/
inductive PowerUse
  /-- a) to produce electricity or keep the capacity to produce it. -/
  | producePower
  /-- b) produced on board vessels. -/
  | madeOnBoard
  /-- c) passenger and goods transport by train, metro, tram and trolleybus. -/
  | railOrTrolley
  /-- d) vulnerable final customers with the social tariff. -/
  | socialTariff
  /-- e) in the installations of n.º 1 f). -/
  | emissionsOrEfficiencyScheme (mainlyPowerProducer : Bool)
  /-- f) own consumption; installed capacity in kW. -/
  | selfConsumption (renewable : Bool) (kW : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 89 n.º 2 a)–f) (vigor 2023-05-18). Exempt uses of electricity, if proved; own consumption
from renewable sources up to 1 MW (1000 kW) of installed capacity. -/
def powerExempt : PowerUse → Bool
  | .producePower | .madeOnBoard | .railOrTrolley | .socialTariff => true
  | .emissionsOrEfficiencyScheme mainlyPower => !mainlyPower
  | .selfConsumption renewable kW => renewable && kW ≤ 1000

/-- Source: DL 73/2010 [anexo] art. 89 n.º 8 (vigor 2023-05-18). Exemptions of n.º 1 that depend on prior recognition
by customs: a), c), d), e), f), i) (and the revoked j)). -/
def fuelNeedsRecognition : FuelUse → Bool
  | .neitherFuelNorHeating | .navigation _ | .powerProduction _ _ | .publicTransport
  | .emissionsOrEfficiencyScheme _ _ | .rail => true
  | .aviation _ | .vehicleTank _ _ | .socialTariff => false

/-- Source: DL 73/2010 [anexo] art. 89 n.º 8 (vigor 2023-05-18). Exemptions of n.º 2 that depend on prior recognition
by customs: a), c) and e). -/
def powerNeedsRecognition : PowerUse → Bool
  | .producePower | .railOrTrolley | .emissionsOrEfficiencyScheme _ => true
  | .madeOnBoard | .socialTariff | .selfConsumption _ _ => false

/-- An exemption produces effects only if recognised when recognition is required. -/
def effective (exempt needsRecognition recognised : Bool) : Bool := exempt && (!needsRecognition || recognised)

/-- Coal, lignite, coke and petroleum coke (NC 2701, 2702, 2704, 2713) burnt by an entity whose main activity
is producing power are exempt neither as fuel for power nor as fuel of a CELE or ARCE installation. -/
theorem coal_power_not_exempt (r region s : Bool) (c : Nat)
    (h : inHeading 2701 c || inHeading 2702 c || inHeading 2704 c || inHeading 2713 c) :
    fuelExempt r c (.powerProduction true region) = false ∧
    fuelExempt r c (.emissionsOrEfficiencyScheme s true) = false := by
  refine ⟨?_, by simp [fuelExempt]⟩
  simp only [inHeading, Bool.or_eq_true, beq_iff_eq] at h
  have e1 : inHeading 2711 c = false := by simp only [inHeading, beq_eq_false_iff_ne]; omega
  have e2 : gasOil c = false := by
    simp only [gasOil, Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  have e3 : (decide (27101962 ≤ c) && decide (c ≤ 27101967)) = false := by
    simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  have e4 : (decide (27102032 ≤ c) && decide (c ≤ 27102038)) = false := by
    simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  simp [fuelExempt, e1, e2, e3, e4]

/-- For gas (NC 2711) the exclusion of power producers in f) has no effect under the main reading, because
d) exempts the same gas; under the other reading it bites on the mainland. -/
theorem gas_power_exempt_by_other_route (c : Nat) (region s : Bool) (h : inHeading 2711 c = true) :
    fuelExempt false c (.emissionsOrEfficiencyScheme s true) = false ∧
    fuelExempt false c (.powerProduction true region) = true := by
  simp [fuelExempt, h]

/-! ## 90 — biofuels and gases of renewable origin -/

/-- Source: DL 73/2010 [anexo] art. 90 n.º 1 a)–d) (vigor 2026-11-06). Pure biofuels that may be exempt: a) NC 1507 to
1518; b) the listed codes of 3824 99 (except antirust preparations and composite solvents and thinners) and
3826 00, for components made from biomass; c) NC 2207 20 00 and 2905 11 00 not of synthetic origin;
d) products obtained from biomass, NC 4401 and 4402 included. -/
def listedBiofuel (c : Nat) (fromBiomass synthetic antirustOrSolvent : Bool) : Bool :=
  (1507 ≤ c / 10000 && c / 10000 ≤ 1518) ||
  ([38249955, 38249980, 38249985, 38249986, 38249992, 38249993, 38249996].contains c && !antirustOrSolvent
    && fromBiomass) ||
  ([38260010, 38260090].contains c && fromBiomass) ||
  ((c == 22072000 || c == 29051100) && !synthetic) ||
  fromBiomass

/-- Source: DL 73/2010 [anexo] art. 90 n.º 1, 2 (vigor 2026-11-06). Tonnes of a delivery that get the exemption: only
listed pure biofuels from a recognised small dedicated producer, within the overall ceiling of 40 000 t a
year. `alreadyExempted` is the quantity of all producers so far in the year. -/
def biofuelExemptTonnes (listedAndPure recognisedSmallProducer : Bool) (alreadyExempted delivery : Nat) : Nat :=
  if listedAndPure && recognisedSmallProducer then min delivery (40000 - alreadyExempted) else 0

/-- Source: DL 73/2010 [anexo] art. 90 n.º 1, 3 and 4 (vigor 2026-11-06). Limits on the value of the exemption that the
portaria fixes: at most the whole tax ("total ou parcial"), and no more than the extra cost of producing the
biofuel over the fossil fuel it replaces, so that there is no overcompensation. -/
def exemptionValueAllowed (value tax extraCost : Cents) : Prop := 0 ≤ value ∧ value ≤ tax ∧ value ≤ extraCost

/-- Products with a full exemption under 90 n.º 11. -/
inductive GreenProduct
  /-- Advanced biofuel; made with palm-oil mill effluent or empty palm fruit bunches? -/
  | advancedBiofuel (palmResidues : Bool)
  | renewableGas
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 90 n.º 11, 12 and 13 (vigor 2026-11-06). Full exemption for advanced biofuels
certified with a TdB and renewable gases certified with a guarantee of origin, if the certificate was
issued by the competent authority and cancelled by it; palm-residue biofuels are excluded. No ceiling. -/
def greenFullyExempt (p : GreenProduct) (certified issuedByCompetentAuthority cancelled : Bool) : Bool :=
  certified && issuedByCompetentAuthority && cancelled &&
  match p with
  | .advancedBiofuel palm => !palm
  | .renewableGas => true

/-- The yearly ceiling is never passed, whatever is delivered. -/
theorem biofuel_ceiling (l p : Bool) (already delivery : Nat) (h : already ≤ 40000) :
    already + biofuelExemptTonnes l p already delivery ≤ 40000 := by
  unfold biofuelExemptTonnes; split <;> omega

/-! ## 92-A — add-on for CO2 emissions -/

/-- Source: DL 73/2010 [anexo] art. 92-A n.º 2 (vigor 2023-01-01). Does an auction held on `d` count for the rate of
year `n`? From 1 October of year n-2 to 30 September of year n-1. -/
def auctionCounts (n : Nat) (d : Date) : Prop := (⟨n - 2, 10, 1⟩ : Date) ≤ d ∧ d ≤ (⟨n - 1, 9, 30⟩ : Date)

instance (n : Nat) (d : Date) : Decidable (auctionCounts n d) := inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DL 73/2010 [anexo] art. 92-A n.º 2 (vigor 2023-01-01). Rate per tonne of CO2 for year `n`: the arithmetic
mean of the auction prices in the window, as an exact fraction (sum of prices in cents, number of
auctions). Each auction weighs the same, whatever the volume sold. Rounding is not regulated. -/
def co2Rate (n : Nat) (auctions : List (Date × Nat)) : Nat × Nat :=
  let w := auctions.filter (fun a => decide (auctionCounts n a.1))
  ((w.map (·.2)).sum, w.length)

/-- Source: DL 73/2010 [anexo] art. 92-A n.º 4 (vigor 2023-01-01). A portaria may fix a minimum value per tonne of CO2;
the rate (fraction) is then the larger of the two. -/
def co2RateWithFloor (rate : Nat × Nat) (minimum : Option Nat) : Nat × Nat :=
  match minimum with
  | some m => (max rate.1 (m * rate.2), rate.2)
  | none => rate

/-- Source: DL 73/2010 [anexo] art. 92-A n.º 3 (vigor 2023-01-01). Last day for the tax authority to publish the rate
of year `n`: 30 November of the year before. -/
def co2PublicationDeadline (n : Nat) : Date := ⟨n - 1, 11, 30⟩

/-- Source: DL 73/2010 [anexo] art. 92-A n.º 1, 5 and 7 (vigor 2023-01-01). Add-on per unit of product, as a fraction:
rate × add-on factor of the product (tonnes of CO2 per unit, from the table that is missing in the DB; here
a whole number in a scale chosen by the caller). It is due only on products subject to the tax and not
exempt, and not on products that could have the exemption of 89.º n.º 1 f) used in installations covered by
the CELE that chose the voluntary exclusion. -/
def co2AddOn (subjectToTax exemptFromTax eligibleForCeleExemption inOptedOutCeleInstallation : Bool)
    (factor : Nat) (rate : Nat × Nat) : Nat × Nat :=
  if subjectToTax && !exemptFromTax && !(eligibleForCeleExemption && inOptedOutCeleInstallation)
  then (factor * rate.1, rate.2) else (0, rate.2)

/-- The year whose rate an auction on `d` feeds. -/
def rateYear (d : Date) : Nat := if 10 ≤ d.m then d.y + 2 else d.y + 1

/-- Every auction counts for one year and one only: the windows of consecutive years neither overlap nor
leave a day out. A price reaches the tax between 3 and 15 months later. -/
theorem auction_counts_once (n : Nat) (d : Date) (hn : 2 ≤ n) (hm : 1 ≤ d.m ∧ d.m ≤ 12) (hd : 1 ≤ d.d ∧ d.d ≤ 31)
    (hs : d.m = 9 → d.d ≤ 30) : auctionCounts n d ↔ n = rateYear d := by
  show ((n - 2) * 10000 + 10 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d ∧
    d.y * 10000 + d.m * 100 + d.d ≤ (n - 1) * 10000 + 9 * 100 + 30) ↔ _
  unfold rateYear
  split <;> omega

/-! ## 100 — products whose movement needs a document -/

/-- To which products of 100 n.º 1 c) the distillation test ("apenas para os produtos dos quais menos de 90 %
... destile a 210ºC e 65 % ou mais ... a 250ºC") belongs. -/
inductive DistilScope
  | lastTwoCodes   -- only NC 2710 19 29 and 2710 20 90
  | everyCode      -- all the codes of the alínea
  deriving DecidableEq, Repr

/-- The test: less than 90 % by volume distils at 210 ºC and at least 65 % at 250 ºC (hundredths of %). -/
def distilTest (at210 at250 : Nat) : Bool := at210 < 9000 && 6500 ≤ at250

/-- NC codes of 100 n.º 1 c), before the test. -/
def code100c (c : Nat) : Bool :=
  (27101200 ≤ c && c ≤ 27101968) || (27102000 ≤ c && c ≤ 27102039) || c == 27102090

/-- Source: DL 73/2010 [anexo] art. 100 n.º 1 c) (vigor 2023-01-01). Codes 2710 12 to 2710 19 68, 2710 20 to 2710 20 39
and 2710 20 90 (2710 19 29 is already in the first range), with the distillation test under either reading;
for 2710 12 21, 2710 12 25, 2710 19 29 and 2710 20 90 only commercial movements in bulk. -/
def document100c (r : DistilScope) (c at210 at250 : Nat) (commercialBulk : Bool) : Bool :=
  code100c c &&
  (if r = .everyCode ∨ c = 27101929 ∨ c = 27102090 then distilTest at210 at250 else true) &&
  (if c = 27101221 ∨ c = 27101225 ∨ c = 27101929 ∨ c = 27102090 then commercialBulk else true)

/-- Source: DL 73/2010 [anexo] art. 100 n.º 1 a), b), d)–i) (vigor 2023-01-01). The other products subject to the
documents of 36.º and 60.º, by NC code. `motorOrHeating`: meant for use as motor or heating fuel. -/
def document100other (c : Nat) (motorOrHeating synthetic : Bool) : Bool :=
  (1507 ≤ c / 10000 && c / 10000 ≤ 1518 && motorOrHeating) ||                                    -- a)
  [270710, 270720, 270730, 270750].contains (c / 100) ||                                         -- b)
  (inHeading 2711 c && ![271111, 271121, 271129].contains (c / 100)) ||                          -- d)
  c / 100 == 290110 ||                                                                           -- e)
  [290220, 290230, 290241, 290242, 290243, 290244].contains (c / 100) ||                         -- f)
  (c == 29051100 && !synthetic && motorOrHeating) ||                                             -- g)
  ((c == 38249091 || c == 38249097) && motorOrHeating) ||                                        -- h)
  [38111110, 38111190, 38111900, 38119000].contains c                                            -- i)

/-- Source: DL 73/2010 [anexo] art. 100 n.º 2 (vigor 2023-01-01). No electronic administrative document (36.º) for
petroleum and energy products moving under tax suspension through fixed pipelines in national territory. -/
def pipelineDispensed (underSuspension byFixedPipeline inNationalTerritory : Bool) : Bool :=
  underSuspension && byFixedPipeline && inNationalTerritory

/-- The readings of 100 n.º 1 c) differ exactly for products of the alínea other than 2710 19 29 and 2710 20 90
that fail the distillation test (and, for 2710 12 21 and 25, move in bulk): with the wide reading they need
no document. -/
theorem distil_readings_differ_iff (c a b : Nat) (bulk : Bool) :
    document100c .lastTwoCodes c a b bulk ≠ document100c .everyCode c a b bulk ↔
      code100c c = true ∧ c ≠ 27101929 ∧ c ≠ 27102090 ∧ distilTest a b = false ∧
        ((c = 27101221 ∨ c = 27101225) → bulk = true) := by
  unfold document100c
  by_cases h1 : c = 27101929 <;> by_cases h2 : c = 27102090 <;> by_cases h3 : c = 27101221 <;>
    by_cases h4 : c = 27101225 <;> cases h : code100c c <;> cases h' : distilTest a b <;> cases bulk <;> simp_all

/-- None of the biofuel codes taxed by 88.º n.º 2 h) is in the list of 100 n.º 1, where alínea h) keeps the
codes 3824 90 91 and 3824 90 97. -/
theorem taxed_biofuels_not_listed (r : DistilScope) (a b : Nat) (bulk fuel synthetic : Bool) :
    ∀ c ∈ [38249986, 38249992, 38249993, 38249996, 29091010, 38260010, 38260090],
      (document100c r c a b bulk || document100other c fuel synthetic) = false := by
  intro c hc
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [document100c, document100other, code100c, inHeading]

/-! ## 101 — manufactured tobacco -/

/-- The products of 101 n.º 1, a) to i). -/
inductive Tobacco
  | cigarOrCigarillo | cigarette | smoking | waterPipe | snuff | chewing | heated | eLiquid | nicotinePouch
  deriving DecidableEq, Repr

/-- A roll of tobacco. Weights in mg, lengths in tenths of mm. -/
structure Roll where
  smokableAsIs : Bool
  /-- Meant only to be smoked as it is, given its features and normal consumer expectations. -/
  meantOnlyForThat : Bool
  naturalTobaccoWrapper : Bool
  /-- Threshed blend filler with an outer wrapper of reconstituted tobacco in the normal colour of a cigar,
  covering the whole product (filter included, tip not). -/
  blendWithReconstitutedWrapper : Bool
  weight : Nat
  /-- Weight without filter or mouthpiece. -/
  netWeight : Nat
  /-- Perimeter reached over at least one third of the length. -/
  perimeter : Nat
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 101 n.º 2 b), d) and n.º 4 (vigor 2026-01-01). Cigars and cigarillos: smokable as
they are and meant only for that, and b) with an outer wrapper of natural tobacco, or d) with a threshed
blend filler and a reconstituted wrapper, net weight from 2,3 g to under 10 g, and perimeter of at least 34 mm
over a third of the length. By n.º 4 the same test covers products made partly of other substances. -/
def isCigarOrCigarillo (r : Roll) : Bool :=
  r.smokableAsIs && r.meantOnlyForThat &&
  (r.naturalTobaccoWrapper ||
   (r.blendWithReconstitutedWrapper && 2300 ≤ r.netWeight && r.netWeight < 10000 && 340 ≤ r.perimeter))

/-- Source: DL 73/2010 [anexo] art. 101 n.º 3 (vigor 2026-01-01). Among those rolls: cigarillo up to 3 g per unit,
cigar above 3 g. -/
def isCigarillo (r : Roll) : Bool := isCigarOrCigarillo r && r.weight ≤ 3000

/-- Source: DL 73/2010 [anexo] art. 101 n.º 5 a)–c) (vigor 2026-01-01). Cigarettes: rolls smokable as they are that are
not cigars or cigarillos, and rolls put into paper tubes or wrapped in paper by simple non-industrial
handling. -/
def isCigarette (r : Roll) (forPaperTube forPaperWrap : Bool) : Bool :=
  (r.smokableAsIs && !isCigarOrCigarillo r) || forPaperTube || forPaperWrap

/-- Source: DL 73/2010 [anexo] art. 101 n.º 5 d) (vigor 2026-01-01). Number of cigarettes a roll counts for, by its
length without filter or mouthpiece in tenths of mm: one up to 8 cm, two above 8 and up to 11 cm, three above
11 and up to 14 cm, and so on. -/
def cigaretteUnits (length : Nat) : Nat := if length ≤ 800 then 1 else (length - 801) / 300 + 2

/-- The "e assim sucessivamente": `k + 2` cigarettes exactly for lengths above 8 + 3k cm and up to 11 + 3k cm. -/
theorem cigaretteUnits_iff (length k : Nat) :
    cigaretteUnits length = k + 2 ↔ 800 + 300 * k < length ∧ length ≤ 1100 + 300 * k := by
  unfold cigaretteUnits; split <;> omega

/-- A roll with a reconstituted wrapper and no natural one that weighs 10 g or more, or less than 2,3 g, is not a
cigar: the law taxes it as a cigarette, however large it is. -/
theorem reconstituted_roll_outside_weight_is_cigarette (r : Roll) (t w : Bool) (hs : r.smokableAsIs = true)
    (hn : r.naturalTobaccoWrapper = false) (hw : r.netWeight < 2300 ∨ 10000 ≤ r.netWeight) :
    isCigarette r t w = true := by
  have : isCigarOrCigarillo r = false := by
    unfold isCigarOrCigarillo
    rcases hw with h | h
    · simp [hn, show ¬ 2300 ≤ r.netWeight by omega]
    · simp [hn, show ¬ r.netWeight < 10000 by omega]
  simp [isCigarette, this, hs]

/-- Source: DL 73/2010 [anexo] art. 101 n.º 6 a), b), d) (vigor 2026-01-01). Smoking tobacco: a) tobacco cut or
split, in threads or plates, smokable without further industrial processing; b) smokable waste packaged for
sale to the public and not covered by n.os 2 and 4; d) tobacco leaves for sale to the public. -/
def isSmokingTobacco (cut smokableWithoutIndustry waste smokable packagedForPublic coveredByCigarRules
    leavesForPublic : Bool) : Bool :=
  (cut && smokableWithoutIndustry) ||
  (waste && smokable && packagedForPublic && !coveredByCigarRules) || leavesForPublic

/-- Source: DL 73/2010 [anexo] art. 101 n.º 6 c) (vigor 2026-01-01). Fine-cut tobacco for rolling: smoking tobacco in
which more than 25 % by weight of the particles have a cut width below 1,5 mm, or above 1,5 mm if it was
sold or is meant to be sold for rolling cigarettes. Shares in hundredths of %; the text does not mention a
width of exactly 1,5 mm. -/
def isFineCut (smokingTobacco : Bool) (shareBelow shareAbove : Nat) (soldForRolling : Bool) : Bool :=
  smokingTobacco && (2500 < shareBelow || (2500 < shareAbove && soldForRolling))

/-- Source: DL 73/2010 [anexo] art. 101 n.º 7, 8, 9 and 10 (vigor 2026-01-01). The definitions of water-pipe tobacco
(only for a water pipe, mix of tobacco and glycerol), snuff (powder or grain, specially prepared to be sniffed
and not smoked), chewing tobacco (rolls, bars, strips, cubes or plates, packaged for the public, specially
prepared to be chewed and not smoked) and heated tobacco (specially prepared to give off vapour without
combustion). Other kinds are not decided here. -/
def meetsDefinition (onlyForWaterPipe tobaccoAndGlycerol powderOrGrain toBeSniffed pieces packagedForPublic
    toBeChewed smoked vapourWithoutCombustion : Bool) : Tobacco → Bool
  | .waterPipe => onlyForWaterPipe && tobaccoAndGlycerol
  | .snuff => powderOrGrain && toBeSniffed && !smoked
  | .chewing => pieces && packagedForPublic && toBeChewed && !smoked
  | .heated => vapourWithoutCombustion
  | _ => false

/-- Source: DL 73/2010 [anexo] art. 101 n.º 1 h) and n.º 11 (vigor 2026-01-01). E-liquid: liquid, with or without
nicotine, in containers used to fill or refill electronic cigarettes, reusable or not. An electronic cigarette
is a product, or any component of it, that can be used to inhale nicotine vapour through a mouthpiece. -/
def isELiquid (liquid inFillOrRefillContainer deviceCanDeliverNicotineVapour : Bool) : Bool :=
  liquid && inFillOrRefillContainer && deviceCanDeliverNicotineVapour

/-- Source: DL 73/2010 [anexo] art. 101 n.º 1 i) and n.º 12 (vigor 2026-01-01). Nicotine pouch: contains natural
nicotine, is packed in single sachets or other unit devices with at most 12 mg of nicotine (here in tenths of
mg) and no form of tobacco, and is placed in the mouth, where the nicotine is absorbed. -/
def isNicotinePouch (naturalNicotine unitPacked : Bool) (nicotineTenthsMg : Nat) (containsTobacco oral : Bool) : Bool :=
  naturalNicotine && unitPacked && nicotineTenthsMg ≤ 120 && !containsTobacco && oral

/-- **Finding.** A pouch with more than 12 mg of nicotine, or with no natural nicotine, is not a "bolsa de
nicotina", so it is outside the tax of 104-D; and n.º 13 does not equate anything to pouches. -/
theorem strong_pouch_untaxed (natural unit tob oral : Bool) (mg : Nat) (h : 120 < mg ∨ natural = false) :
    isNicotinePouch natural unit mg tob oral = false := by
  unfold isNicotinePouch
  rcases h with h | h
  · simp [show ¬ mg ≤ 120 by omega]
  · simp [h]

/-- The paragraph of 101 that holds the criteria of each kind named in n.º 13 (n.os 5 to 10). -/
def criteriaParagraph : Tobacco → Option Nat
  | .cigarette => some 5
  | .smoking => some 6
  | .waterPipe => some 7
  | .snuff => some 8
  | .chewing => some 9
  | .heated => some 10
  | _ => none

/-- Source: DL 73/2010 [anexo] art. 101 n.º 13 (vigor 2026-01-01). A product made wholly or partly of substances other
than tobacco is equated to kind `k` (cigarettes, smoking, water-pipe, snuff, chewing, heated) if it meets the
other criteria of that kind "definidos nos n.os 4 a 9", unless its function is only medicinal. `last` is the
last paragraph covered: 9 in the text, 10 in the evident intention. -/
def substituteEquated (last : Nat) (k : Tobacco) (meetsOtherCriteria onlyMedicinal : Bool) : Bool :=
  match criteriaParagraph k with
  | some p => 4 ≤ p && p ≤ last && meetsOtherCriteria && !onlyMedicinal
  | none => false

/-- **Finding.** With the range as written, nothing is ever equated to heated tobacco, although n.º 13 names it:
its criteria are in n.º 10. -/
theorem heated_substitute_never_equated (meets medicinal : Bool) :
    substituteEquated 9 .heated meets medicinal = false := by
  simp [substituteEquated, criteriaParagraph]

/-- Heated tobacco is the only kind for which the written range ("n.os 4 a 9") and the corrected
one ("n.os 5 a 10", after the renumbering by Lei 7-A/2016) differ. -/
theorem substitute_literal_eq_intended (k : Tobacco) (h : k ≠ .heated) (meets medicinal : Bool) :
    substituteEquated 9 k meets medicinal = substituteEquated 10 k meets medicinal := by
  cases k <;> cases meets <;> cases medicinal <;> first | contradiction | decide

/-! ## 102 — tobacco exemptions -/

/-- Exempt uses of tobacco, a) to d) of 102 n.º 1. -/
inductive TobaccoUse
  | denaturedIndustrialOrHorticultural | scientificOrQualityTests | trials
  /-- Recycled by the producer, from tobacco proved spoilt and unfit for human consumption. -/
  | recycledByProducer (provedSpoilt : Bool)
  deriving DecidableEq, Repr

/-- What must be done before using the exemption. -/
inductive Formality | priorAuthorisation | priorNotice
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 102 n.º 1–4 (vigor 1900-01-01). The formality on which the exemption depends, or
`none` if the use is not exempt. Denatured tobacco needs prior authorisation; the other uses prior notice;
tests and trials need prior authorisation once their quantity passes 0,01 % of the operator's releases of the
previous year. `testQuantity` is the exempt quantity under b) and c), same unit as the releases. -/
def tobaccoExemption (u : TobaccoUse) (testQuantity releasedPreviousYear : Nat) : Option Formality :=
  match u with
  | .denaturedIndustrialOrHorticultural => some .priorAuthorisation
  | .scientificOrQualityTests | .trials =>
      some (if releasedPreviousYear < 10000 * testQuantity then .priorAuthorisation else .priorNotice)
  | .recycledByProducer spoilt => if spoilt then some .priorNotice else none

/-- An operator that released nothing in the previous year (a newcomer) can never test on mere notice. -/
theorem newcomer_tests_need_authorisation (q : Nat) (h : 0 < q) :
    tobaccoExemption .scientificOrQualityTests q 0 = some .priorAuthorisation := by
  simp only [tobaccoExemption]; rw [if_pos (by omega)]

/-! ## 106 — quota on releases from September to December -/

/-- Months since year 0. -/
def ym (y m : Nat) : Nat := y * 12 + (m - 1)

/-- Source: DL 73/2010 [anexo] art. 106 n.º 1 and 12 (vigor 2026-01-01). Is a release on `d` under the quota rules?
From 1 September to 31 December, and only for cigarettes, cigarillos and smoking tobacco other than water-pipe:
n.º 12 takes out cigars, water-pipe, snuff, chewing and heated tobacco, e-liquids and pouches. -/
def quotaApplies (k : Tobacco) (isCigar : Bool) (d : Date) : Bool :=
  (9 ≤ d.m && d.m ≤ 12) &&
  match k with
  | .cigarette | .smoking => true
  | .cigarOrCigarillo => !isCigar
  | _ => false

/-- Source: DL 73/2010 [anexo] art. 106 n.º 3, 4 and 6 (vigor 2026-01-01). Number of months used for the monthly average
of year `y`: the twelve from 1 September of y-1 to 31 August of y, or, for a product first released after
September of y-1 (month index `first`), those from the first day of the month of first release to 31 August.
N.º 6 gives the same count to products launched during the previous quota period. -/
def averageMonths (y first : Nat) : Nat :=
  if first ≤ ym (y - 1) 9 then 12 else ym y 8 + 1 - first

/-- Source: DL 73/2010 [anexo] art. 106 n.º 2, 3, 5, 7 and 10 (vigor 2026-01-01). Monthly limit of one operator for one
type of product in one territory (mainland, Azores and Madeira are separate), as an exact fraction
(numerator, denominator): releases not exempt in the reference period, divided by the months, increased by the
factor `majoration` (milli-percent) fixed by portaria. `none`: products first released from 1 September of `y` on
have no limit in that year. -/
def monthlyLimit (y first releasedInReference majoration : Nat) : Option (Nat × Nat) :=
  if ym y 9 ≤ first then none
  else some (releasedInReference * (100000 + majoration), averageMonths y first * 100000)

/-- For a product that has a limit the average is taken over one to twelve months, never zero. -/
theorem averageMonths_bounds (y first : Nat) (hy : 1 ≤ y) (h : first < ym y 9) :
    1 ≤ averageMonths y first ∧ averageMonths y first ≤ 12 := by
  unfold averageMonths; unfold ym at *; split <;> omega

/-- Quantity `q` released in a month above the limit, in units of 1/denominator. -/
def monthExcess (limit : Nat × Nat) (q : Nat) : Nat := q * limit.2 - limit.1

/-- Source: DL 73/2010 [anexo] art. 106 n.º 2 and 9 (vigor 2026-01-01). Excess taxed, reading 1: each of the four months
is compared with the monthly limit, as n.º 2 does. Units of 1/denominator. -/
def excessByMonth (limit : Nat × Nat) (sep oct nov dec : Nat) : Nat :=
  monthExcess limit sep + monthExcess limit oct + monthExcess limit nov + monthExcess limit dec

/-- Source: DL 73/2010 [anexo] art. 106 n.º 8 and 9 (vigor 2026-01-01). Excess taxed, reading 2: the total of the period,
which is what the clearance declaration shows, is compared with four monthly limits. -/
def excessByPeriod (limit : Nat × Nat) (sep oct nov dec : Nat) : Nat :=
  (sep + oct + nov + dec) * limit.2 - 4 * limit.1

/-- Source: DL 73/2010 [anexo] art. 106 n.º 9 (vigor 2026-01-01). The excess is taxed only when it is proved by
comparing the operator's declaration with the records of the administration. Infringement proceedings are separate. -/
def taxedExcess (provedAgainstRecords : Bool) (excess : Nat) : Nat := if provedAgainstRecords then excess else 0

/-- The period reading never taxes more than the monthly one: it lets a slack month offset a heavy one. -/
theorem period_reading_le_month_reading (l : Nat × Nat) (a b c d : Nat) :
    excessByPeriod l a b c d ≤ excessByMonth l a b c d := by
  unfold excessByPeriod excessByMonth monthExcess
  have : (a + b + c + d) * l.2 = a * l.2 + b * l.2 + c * l.2 + d * l.2 := by simp [Nat.add_mul]
  omega

/-- The limit set by each numbered paragraph of 106. Only n.º 2 (with the average of n.os 3 to 7) sets one. -/
def limitSetBy (paragraph y first released majoration : Nat) : Option (Nat × Nat) :=
  if paragraph = 2 then monthlyLimit y first released majoration else none

/-- **Finding.** N.º 9 taxes the quantities above "o limite quantitativo referido no n.º 6", and n.º 6 sets no limit.
Read literally there is no excess to tax; the rule works only if the reference is corrected to
n.º 2. (`limitSetBy` records the reading of the text, so the theorem restates it.) -/
theorem cited_paragraph_sets_no_limit (y first released majoration : Nat) :
    limitSetBy 6 y first released majoration = none ∧
    limitSetBy 2 y first released majoration = monthlyLimit y first released majoration := by
  simp [limitSetBy]

/-- Source: DL 73/2010 [anexo] art. 106 n.º 8 (vigor 2026-01-01). Last day for the operator to lodge the clearance
declaration of the quota period of year `y`: end of January of the next year. -/
def clearanceDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: DL 73/2010 [anexo] art. 106 n.º 9 (vigor 2026-01-01). Rate for the excess: the one in force on the day the
clearance declaration is lodged, not on the day of release (`rateOn` gives the rate in force on a date). -/
def excessRate (rateOn : Date → Int) (declarationLodged : Date) : Int := rateOn declarationLodged

/-- Products under the quota, for the assessment of 106 n.º 11. -/
inductive QuotaProduct
  /-- Retail price per thousand, in cents, and territory of release. -/
  | cigarettes (price : Int) (t : Territory)
  | cigarillos
  | smokingTobacco
  deriving DecidableEq, Repr

/-- Source: DL 73/2010 [anexo] art. 106 n.º 11 a)–c) (vigor 2026-01-01). Tax on the excess, assessed at the minimum-tax
provisions, as a fraction of the units U of `CIEC`: cigarettes per thousand at 103.º n.º 5, or 80 % of it in the
Azores, or 87 % in Madeira; cigarillos per thousand at 50 % of the minimum tax at the average price (104.º n.º 2);
smoking tobacco per 500 g (0,5 g per cigarette) at two thirds of it (104-A n.º 5). `vat` is the VAT rate and `pmp`
the weighted average price; the VAT term of the minimum is reading A of `CIEC`. -/
def excessTax (vat pmp : Int) : QuotaProduct → Int × Int
  | .cigarettes p .mainland => (CIEC.minA (CIEC.cont vat pmp) p, 1)
  | .cigarettes p .azores => (80 * CIEC.minA (CIEC.cont vat pmp) p, 100)
  | .cigarettes p .madeira => (87 * CIEC.minA (CIEC.cont vat pmp) p, 100)
  | .cigarillos => (50 * CIEC.minA (CIEC.cont vat pmp) pmp, 100)
  | .smokingTobacco => (2 * CIEC.minA (CIEC.cont vat pmp) pmp, 3)

/-! ## 108 — marketing conditions for tobacco -/

/-- Source: DL 73/2010 [anexo] art. 108 n.º 1 (vigor 2026-01-01). Tobacco may be marketed only if it meets the legal
conditions and matches what was declared. -/
def marketable (meetsLegalConditions matchesDeclaration : Bool) : Bool := meetsLegalConditions && matchesDeclaration

/-- Source: DL 73/2010 [anexo] art. 108 n.º 2 (vigor 2026-01-01). First day on which a new brand, or a change to an
existing one, may be marketed: 30 days after customs was told. -/
def earliestMarketing (notice : Date) : Date := notice.addDays 30

/-- Source: DL 73/2010 [anexo] art. 108 n.º 3 a)–d) (vigor 2026-01-01). Contents of the notice: presentation, physical
features with the classification under 101.º, nicotine content (only e-liquid containers and pouches), and the
intended retail price with its grounds. -/
def brandNoticeComplete (k : Tobacco) (presentation physicalAndClass nicotine priceWithGrounds : Bool) : Bool :=
  presentation && physicalAndClass && priceWithGrounds && (nicotine || !(k == .eLiquid || k == .nicotinePouch))

/-- Source: DL 73/2010 [anexo] art. 108 n.º 6 (vigor 2026-01-01). For products not meant for release in Portugal the
operator must first state the prices it would charge here, and their later changes. -/
def foreignProductOk (forNationalRelease hypotheticalPriceStated laterChangesStated : Bool) : Bool :=
  forNationalRelease || (hypotheticalPriceStated && laterChangesStated)

/-- Source: DL 73/2010 [anexo] art. 108 n.º 7 (vigor 2026-01-01). A brand counts as discontinued on `today` if it was not
released for 12 months in a row since `lastRelease`; the operator must report it and the date. -/
def brandDiscontinued (lastRelease today : Date) : Bool := decide (addMonths lastRelease 12 ≤ today)

/-! ## 110 — stamps on tobacco -/

/-- Source: DL 73/2010 [anexo] art. 110 n.º 1, 3 (vigor 1900-01-01). A retail package for consumption in Portugal may be
marketed only with the special stamp put on before release, the one of the marketing period (except in the cases
and periods of the portaria), and with the unique identifier when one is required. -/
def tobaccoPackageLawful (stampedBeforeRelease stampOfPeriod portariaException uniqueIdRequired uniqueId : Bool) : Bool :=
  stampedBeforeRelease && (stampOfPeriod || portariaException) && (!uniqueIdRequired || uniqueId)

/-- Source: DL 73/2010 [anexo] art. 110 n.º 4, 5 (vigor 1900-01-01). The tobacco matching the stamps supplied counts as
released for consumption if the stamps are not shown to be regularly used on packages that left the warehouse or
were regularly released, "ou" if they are not presented to customs on request. Failure to present is excused by a
declaration of the country they were sent to, or by proof accepted by the director-general. -/
def stampDeemedReleased (shownRegularlyUsed requested presented foreignDeclaration proofAccepted : Bool) : Bool :=
  !shownRegularlyUsed || (requested && !presented && !(foreignDeclaration || proofAccepted))

/-- Source: DL 73/2010 [anexo] art. 110 n.º 4, 5 (vigor 1900-01-01). Narrower reading of the same "ou": stamps still in
stock that the operator presents are not deemed used, so both failures are needed. -/
def stampDeemedReleasedNarrow (shownRegularlyUsed requested presented foreignDeclaration proofAccepted : Bool) : Bool :=
  !shownRegularlyUsed && (requested && !presented && !(foreignDeclaration || proofAccepted))

/-- Source: DL 73/2010 [anexo] art. 110 n.º 6, 7 (vigor 1900-01-01). Retail price on which the tax of n.º 4 is assessed:
the highest one practised by the operator when the tax falls due; with no approved price, the price of
comparable brands already on the national market. -/
def stampTaxPrice (operatorPrices : List Int) (comparablePrice : Int) : Int :=
  match operatorPrices with
  | [] => comparablePrice
  | p :: ps => ps.foldl max p

theorem le_foldl_max (ps : List Int) (a x : Int) (h : x ≤ a ∨ x ∈ ps) : x ≤ ps.foldl max a := by
  induction ps generalizing a with
  | nil => simpa using h
  | cons b t ih =>
    apply ih
    rcases h with h | h
    · left; omega
    · rcases List.mem_cons.mp h with h | h
      · left; omega
      · exact Or.inr h

theorem foldl_max_le (ps : List Int) (a m : Int) (ha : a ≤ m) (h : ∀ x ∈ ps, x ≤ m) : ps.foldl max a ≤ m := by
  induction ps generalizing a with
  | nil => simpa using ha
  | cons b t ih =>
    apply ih
    · have := h b (List.mem_cons_self ..); omega
    · exact fun x hx => h x (List.mem_cons_of_mem _ hx)

/-- **Finding.** For cigarettes whose prices are all at or below the weighted average price, the highest price of
110 n.º 6 gives the lowest tobacco tax among the operator's own prices, strictly lower than that of any cheaper
brand. Reason: below the average the minimum tax of 103.º n.º 5 falls as the price rises (reading A of the VAT
term in `CIEC`). 86 n.º 7, for spirits, asks for the largest *tax* instead. -/
theorem highest_price_gives_lowest_tax (c : CIEC.Cig) (ha : 0 ≤ c.a) (ht : 0 < c.t) (ps : List Int) (q p : Int)
    (hp : p ∈ ps) (hall : ∀ x ∈ ps, x ≤ c.P) :
    CIEC.taxA c (stampTaxPrice ps q) ≤ CIEC.taxA c p ∧
    (p < stampTaxPrice ps q → CIEC.taxA c (stampTaxPrice ps q) < CIEC.taxA c p) := by
  cases ps with
  | nil => cases hp
  | cons a t =>
    have h1 : p ≤ stampTaxPrice (a :: t) q := by
      apply le_foldl_max
      rcases List.mem_cons.mp hp with h | h
      · left; omega
      · exact Or.inr h
    have h2 : stampTaxPrice (a :: t) q ≤ c.P :=
      foldl_max_le t a c.P (hall a (List.mem_cons_self ..)) (fun x hx => hall x (List.mem_cons_of_mem _ hx))
    have h3 : p < stampTaxPrice (a :: t) q → CIEC.taxA c (stampTaxPrice (a :: t) q) < CIEC.taxA c p :=
      fun h => CIEC.taxA_strict_anti_below c ha ht h h2
    refine ⟨?_, h3⟩
    rcases Int.lt_or_eq_of_le h1 with h | h
    · exact Int.le_of_lt (h3 h)
    · rw [← h]; exact Int.le_refl _

/-! ## 111 — prohibited possession and sale -/

/-- Source: DL 73/2010 [anexo] art. 111 n.º 1, 4 (vigor 1900-01-01). Tobacco meant for one of the three territories may
not be marketed in another, distance selling included. -/
def saleProhibited (meantFor soldIn : Territory) : Bool := meantFor != soldIn

/-- Tobacco without a valid stamp held by one person: cigarettes (units) and other products (grams). -/
structure Holding where
  cigarettes : Nat
  otherGrams : Nat
  deriving DecidableEq, Repr

/-- Above 800 cigarettes or 2 kg of other tobacco products. -/
def overLimit (h : Holding) : Bool := 800 < h.cigarettes || 2000 < h.otherGrams

/-- Sum of the holdings. -/
def total (l : List Holding) : Holding := ⟨(l.map (·.cigarettes)).sum, (l.map (·.otherGrams)).sum⟩

/-- Source: DL 73/2010 [anexo] art. 111 n.º 2, 3 (vigor 1900-01-01). Prohibited possession by private persons of tobacco
without a valid special stamp: above 800 cigarettes or 2 kg of other products per person; if it moves in a
private vehicle, the same quantities apply to the vehicle as a whole and the driver is presumed to be the
holder. The list gives what each person holds. -/
def possessionProhibited (inPrivateVehicle : Bool) (people : List Holding) : Bool :=
  if inPrivateVehicle then overLimit (total people) else people.any overLimit

theorem le_total (l : List Holding) (h : Holding) (hm : h ∈ l) :
    h.cigarettes ≤ (total l).cigarettes ∧ h.otherGrams ≤ (total l).otherGrams := by
  induction l with
  | nil => cases hm
  | cons a t ih =>
    simp only [total, List.map_cons, List.sum_cons] at ih ⊢
    rcases List.mem_cons.mp hm with rfl | hm
    · omega
    · have := ih hm; omega

/-- Travelling by private car is never more lenient than on foot, and it can be stricter: two travellers with
800 cigarettes each, the quantity up to which 61.º n.º 3 a) presumes no commercial purpose, are within the limit
on foot or by train and above it in the same car. -/
theorem car_limit_stricter :
    (∀ l, possessionProhibited false l = true → possessionProhibited true l = true) ∧
    possessionProhibited false [⟨800, 0⟩, ⟨800, 0⟩] = false ∧
    possessionProhibited true [⟨800, 0⟩, ⟨800, 0⟩] = true := by
  refine ⟨?_, by decide, by decide⟩
  intro l h
  simp only [possessionProhibited, Bool.false_eq_true, if_false, List.any_eq_true, if_true] at h ⊢
  obtain ⟨x, hx, ho⟩ := h
  have := le_total l x hx
  simp only [overLimit, Bool.or_eq_true, decide_eq_true_eq] at ho ⊢
  omega

end Law.Acts.DL_73_2010.P002
