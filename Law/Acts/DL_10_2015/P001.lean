import Law.Common

/-!
# DL 10/2015 (RJACSR), batch 001: scope, definitions, comunicações prévias, autorizações, grandes superfícies, closures

## Articles formalized
* Decree-law body: art. 10 n.ºs 2, 4 (no fee without entered values; electronic processing deadline), art. 11 n.ºs 1 to 4
  (regulation deadlines, no fee for closure communications, transitional regimes).
* Annex (RJACSR): art. 1 n.ºs 1 b), 2; art. 2 a), b), e), k), m), q), s), t), x), bb), cc); art. 4 (mere prior
  communication) n.ºs 1 to 8; art. 5 n.ºs 1 to 5; art. 6 n.ºs 1 to 3; art. 8 n.ºs 2 to 5; art. 9 n.ºs 1 to 3;
  art. 10 n.ºs 1, 3, 4; art. 13 n.º 3; art. 14 n.ºs 3, 4, 6; art. 15 n.ºs 1 to 3; art. 16 n.ºs 1 to 5, 7; art. 17;
  art. 18; art. 19; art. 33; art. 41; art. 42; art. 44; art. 45; art. 46; art. 47.

## Modelling choices and readings
* Periods in "dias" are plain naturals counted by the caller from the stated trigger (no working-day calendar is
  applied; the text says only "dias"). "No prazo máximo de N dias" is read as: on time iff elapsed days ≤ N.
* Art. 11 n.º 1: "a contar da data da sua publicação" is read as the publication of this decree-law (2015-01-16);
  the text does not say whose publication it is.
* Art. 10 n.º 4: "60 dias após o termo do prazo ... alínea c) do n.º 1 do artigo seguinte" is the publication date
  plus 120 plus 60 days.
* Art. 6 n.º 1: the 8 000 m2 gross lettable area threshold is read as applying to commercial complexes only; large
  surfaces outside complexes need joint authorization at any size (they are already at least 2 000 m2).
* Art. 1 n.º 1 b) and art. 4 n.º 1 b): both limbs are read as independent (group limb: accumulated area ≥ 30 000 m2
  and own area < 2 000 m2 and not in a complex; complex limb: own area ≥ 2 000 m2 and in a complex).
* Art. 2 b): the ">10 %" qualifier is read as attaching to the area increase only; change of branch, of typology and
  of ownership outside the group are significant whatever their size.
* Art. 2 q), s), cc): shares of sales are computed on exact cents; "exclusivamente" in q) is the 100 % case of the
  90 % test. Typology classification checks food first, then non-food, then mixed.
* Art. 9 n.º 3: the period of 10 days starts at the receipt of the DGAV opinion or at the end of the DGAV period
  (20 days, art. 10 n.º 3), whichever comes first. Art. 9 n.º 1 (30 days) and n.º 3 (10 days) are modelled as
  alternative regimes selected by whether DGAV consultation applies; the two ways of combining them are compared in
  `art9_readings_differ`.
* Art. 15 n.º 2: the suspension runs from the request until the elements are received or the applicant's 10 days
  end, whichever comes first.
* Art. 16: the decision-making entities are the DGAE, the mayor and the CCDR; the DGAE's own decision is an input.
  A silent entity counts as agreeing with the DGAE report (n.º 2). "Vinculativa" for a negative global value (n.º 3)
  is read as: approval is not a lawful outcome.
* Art. 17: periods in years are counted by `addMonths` (same day; last day of month if it does not exist). The
  last day of the period is the anniversary; opening on that day is in time (the text says "no prazo de").
* Art. 33 n.º 1: only establishments that are mixed, under the common insignia and larger than 300 m2 count towards
  the "mais de cinco"; the service must be provided in at least one such establishment in each concelho where the
  company has one. The concertation of n.º 2 is not modelled (it leaves the geographic split to the companies).
* Art. 41 and 44: the outcome of an inspection is `Verdict`; `none` means no rule of the article applies.
* Sanctions: the RJCE frames are outside the text; only the gravity class stated in the article is encoded.
* Facts left to judgment (e.g. "progressos significativos", "motivo atendível") are `Bool` inputs.

## Findings
* `art41_gap_conditional_without_progress` (art. 41 n.ºs 2 to 4, and identically art. 44 n.ºs 2 to
  4): depends on the reading. Closure follows only a «desfavorável» first inspection (n.º 2), and
  the extension needs «progressos significativos» (n.º 3). No number says what follows a first
  re-inspection that is «favorável condicionada» without significant progress.
  - the list of consequences is complete: the case has none, no closure and no extension;
  - n.º 3 lets the município «prorrogar o prazo de autorização condicionada», so that authorization
    has a term: without progress there is no extension, it runs out and the establishment cannot go
    on. No defect.

## Left out
Art. 10 (decree) n.ºs 1, 3, 5 and art. 11 n.º 3 only as a regime selector (the content is in other acts); art. 1
n.ºs 1 a), c) to l), n.ºs 3, 4 (lists in the annex tables, not in this text); art. 2 c), d), f) to j), l), n) to p),
r), u) to aa), y), z), dd) (definitions with no decidable test: "nomeadamente", references to EU regulations);
art. 4 n.º 1 a), c) to k), m), n) letters are only the activity list; art. 8 n.º 1, 6; art. 9 n.º 4; art. 10 n.º 2;
art. 13 n.ºs 1, 2; art. 14 n.ºs 1, 2, 5; art. 15 n.ºs 4, 5; art. 16 n.º 6; art. 33 n.ºs 2, 4, 7; art. 41 n.ºs 7, 9;
art. 42 n.º 3; art. 44 n.ºs 7, 8; art. 45 n.º 2 (flows of information and competence).
-/

namespace Law.Acts.DL_10_2015.P001

open Law

/-- Gravity class of an economic offence (contraordenação). The frames are in the RJCE. -/
inductive Gravity where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- `d` plus `n` months: same day-of-month, or the last day of the target month if it does not exist. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `d` plus `n` years (see `addMonths`). -/
def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- Generic: a communication "até/no prazo máximo de 60 dias após a ocorrência do facto" is on time iff it is made
within 60 days of the event. (Helper, not a citation.) -/
def within60 (daysAfterEvent : Nat) : Bool := daysAfterEvent ≤ 60

/-! ## Decree-law body: articles 10 and 11 -/

/-- Source: DL 10/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). No fee is due when the values or calculation
formulas are not entered in the electronic platforms; the interested party's rights are not affected (not modelled
here, they are not a fee matter). `feeOtherwiseDue` is whether the municipality would otherwise charge. -/
def feeDueOnPlatform (valuesOrFormulaEntered feeOtherwiseDue : Bool) : Bool :=
  feeOtherwiseDue && valuesOrFormulaEntered

/-- Source: DL 10/2015 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Maximum days from publication for the
regulations: 5 for the portaria referred to in n.º 3 of the RJACSR's 112th article, 60 for other portarias, 120 for
other administrative regulations. -/
inductive RegulationKind where
  | portariaOfRJACSR112 | otherPortaria | otherRegulation
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [decreto] art. 11 n.º 1 a), b), c) (vigor 1900-01-01). Latest publication date of a
regulation, counted from the publication date of the decree-law. -/
def regulationDeadline (publication : Date) : RegulationKind → Date
  | .portariaOfRJACSR112 => publication.addDays 5
  | .otherPortaria => publication.addDays 60
  | .otherRegulation => publication.addDays 120

/-- Source: DL 10/2015 [decreto] art. 10 n.º 4 (vigor 1900-01-01). The electronic processing not yet available
must be accessible within 60 days after the end of the period of art. 11 n.º 1 c) (120 days). -/
def electronicProcessingDeadline (publication : Date) : Date :=
  (regulationDeadline publication .otherRegulation).addDays 60

/-- Source: DL 10/2015 [decreto] art. 11 n.º 2 (vigor 1900-01-01). No fee may ever be charged for receiving
closure communications of establishments. -/
def mayChargeFeeForReceipt (isClosureCommunication : Bool) : Bool := !isClosureCommunication

/-- Which regime governs while the implementing instruments are not in force. -/
inductive Regime where
  | previous | newRegime
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Until the portarias on supporting documents are
in force, the procedures previously applicable continue to apply to the activities concerned. -/
def procedureRegime (portariasInForce : Bool) : Regime :=
  if portariasInForce then .newRegime else .previous

/-- Source: DL 10/2015 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Until the regulations on fees for the new
administrative permissions are in force, the fees previously applicable to the corresponding facts apply. -/
def feeRegime (feeRegulationsInForce : Bool) : Regime :=
  if feeRegulationsInForce then .newRegime else .previous

/-- For the publication date of this decree-law (2015-01-16) the three regulation deadlines and the electronic
processing deadline are strictly increasing calendar dates. -/
theorem regulation_deadlines_ordered :
    regulationDeadline ⟨2015, 1, 16⟩ .portariaOfRJACSR112 < regulationDeadline ⟨2015, 1, 16⟩ .otherPortaria ∧
    regulationDeadline ⟨2015, 1, 16⟩ .otherPortaria < regulationDeadline ⟨2015, 1, 16⟩ .otherRegulation ∧
    regulationDeadline ⟨2015, 1, 16⟩ .otherRegulation < electronicProcessingDeadline ⟨2015, 1, 16⟩ := by
  decide

/-! ## Annex, art. 1 and 2: scope and definitions -/

/-- Source: DL 10/2015 [anexo] art. 1 n.º 1 b) (vigor 1900-01-01). Retail establishments captured by the RJACSR
through size: (member of a group or insignia with accumulated national sales area ≥ 30 000 m2, own sales area
< 2 000 m2 and outside a commercial complex) or (own sales area ≥ 2 000 m2 inside a commercial complex). Areas in m2. -/
def retailCapturedBySize (inGroupOrInsignia : Bool) (accumulatedArea ownArea : Nat) (inComplex : Bool) : Bool :=
  (inGroupOrInsignia && 30000 ≤ accumulatedArea && ownArea < 2000 && !inComplex) ||
  (2000 ≤ ownArea && inComplex)

/-- Source: DL 10/2015 [anexo] art. 1 n.º 1 m), n.º 2 (vigor 1900-01-01). Laundries are in scope, except social
laundries run by IPSS and equivalent entities. -/
def laundryInScope (isLaundry isSocialLaundryOfIPSS : Bool) : Bool :=
  isLaundry && !isSocialLaundryOfIPSS

/-- Source: DL 10/2015 [anexo] art. 2 e) (vigor 1900-01-01). Accumulated sales area: the sum of the sales areas
in operation. -/
def accumulatedSalesArea (areasInOperation : List Nat) : Nat := areasInOperation.foldl (· + ·) 0

/-- Source: DL 10/2015 [anexo] art. 2 a) (vigor 1900-01-01). Significant alteration of an establishment or
warehouse: change of branch of activity, or any change of sales area (regardless of works). -/
def significantAlteration (changedBranch : Bool) (oldSalesArea newSalesArea : Nat) : Bool :=
  changedBranch || oldSalesArea != newSalesArea

/-- Source: DL 10/2015 [anexo] art. 2 b) (vigor 1900-01-01). Significant alteration of commercial complexes and
large surfaces: change of branch, change of typology, increase of the sales area (large surface) or gross lettable
area (complex) of more than 10 %, or change of ownership outside the same group. -/
def significantAlterationLarge (changedBranch changedTypology : Bool) (oldArea newArea : Nat)
    (ownershipChanged sameGroup : Bool) : Bool :=
  changedBranch || changedTypology || 10 * newArea > 11 * oldArea || (ownershipChanged && !sameGroup)

/-- Source: DL 10/2015 [anexo] art. 2 k) (vigor 1900-01-01). Non-sedentary restaurant activity in fixed
installations: fewer than 20 events a year, with a maximum accumulated duration of 30 days a year. -/
def nonSedentaryInFixedPremises (eventsPerYear accumulatedDays : Nat) : Bool :=
  eventsPerYear < 20 && accumulatedDays ≤ 30

/-- Source: DL 10/2015 [anexo] art. 2 m) (vigor 1900-01-01). Commercial complex: planned and integrated enterprise
of retail/service establishments meeting cumulatively (i) shared facilities and services for one clientele and
(ii) common management. -/
def isCommercialComplex (plannedAndIntegrated sharedFacilities commonManagement : Bool) : Bool :=
  plannedAndIntegrated && sharedFacilities && commonManagement

/-- Source: DL 10/2015 [anexo] art. 2 q) (vigor 1900-01-01). Food-trade establishment: food is at least 90 % of
total sales (exactly all sales included). Amounts in cents. -/
def isFoodEstablishment (foodSales totalSales : Nat) : Bool := 10 * foodSales ≥ 9 * totalSales

/-- Source: DL 10/2015 [anexo] art. 2 s) (vigor 1900-01-01). Mixed establishment: food and non-food both traded,
each individually under 90 % of total sales. -/
def isMixedEstablishment (foodSales nonFoodSales : Nat) : Bool :=
  0 < foodSales && 0 < nonFoodSales &&
    10 * foodSales < 9 * (foodSales + nonFoodSales) && 10 * nonFoodSales < 9 * (foodSales + nonFoodSales)

/-- Retail typology of art. 2 cc). -/
inductive Typology where
  | food | nonFood | mixed
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 2 cc) (vigor 1900-01-01). Typology of a retail establishment: food (q), mixed
(s) or non-food. Food is tested first, then non-food at 90 %, then mixed. -/
def typology (foodSales nonFoodSales : Nat) : Typology :=
  if isFoodEstablishment foodSales (foodSales + nonFoodSales) then .food
  else if 10 * nonFoodSales ≥ 9 * (foodSales + nonFoodSales) then .nonFood
  else .mixed

/-- Source: DL 10/2015 [anexo] art. 2 t) (vigor 1900-01-01). Restaurant establishment: serves food/drink for
payment, but canteens, refectories and bars of public entities, companies, schools and non-profit associations are
not, when they serve only their own personnel, pupils, members and companions and advertise that restriction. -/
def isRestaurantEstablishment (servesForPayment internalEntityBar servesOnlyOwnPeople advertisesRestriction : Bool) : Bool :=
  servesForPayment && !(internalEntityBar && servesOnlyOwnPeople && advertisesRestriction)

/-- Source: DL 10/2015 [anexo] art. 2 x) (vigor 1900-01-01). Large commercial surface: retail establishment with
a continuous sales area of at least 2 000 m2. -/
def isLargeSurface (continuousSalesArea : Nat) : Bool := 2000 ≤ continuousSalesArea

/-- Source: DL 10/2015 [anexo] art. 2 bb) (vigor 1900-01-01). Accessory section for industrial activities: CAE in
list VI, supporting the main trade, and no waste-management operation needing prior inspection and no coverage by
the AIA, integrated pollution control or major accidents regimes. -/
def isAccessoryIndustrialSection (caeInListVI supportsMainActivity wasteOpsNeedingInspection
    underAIAorPCIPorSevesoRegimes : Bool) : Bool :=
  caeInListVI && supportsMainActivity && !wasteOpsNeedingInspection && !underAIAorPCIPorSevesoRegimes

/-- A standalone large surface (≥ 2 000 m2) outside a complex is never captured by the size limb of art. 1 n.º 1
b): it is covered by the large-surface limb instead. -/
theorem retail_size_limb_excludes_standalone_large (g : Bool) (acc own : Nat) (h : 2000 ≤ own) :
    retailCapturedBySize g acc own false = false := by
  unfold retailCapturedBySize
  have : ¬ own < 2000 := Nat.not_lt.mpr h
  simp [this]

/-- Food (art. 2 q), non-food at 90 % and mixed (art. 2 s) partition every establishment with sales: the mixed
test is exactly the third class of `typology`. -/
theorem mixed_iff_typology_mixed (f n : Nat) (hf : 0 < f) (hn : 0 < n) :
    isMixedEstablishment f n = true ↔ typology f n = .mixed := by
  unfold isMixedEstablishment typology isFoodEstablishment
  by_cases h1 : 9 * (f + n) ≤ 10 * f <;> by_cases h2 : 9 * (f + n) ≤ 10 * n <;> simp [h1, h2, hf, hn] <;> omega

/-- Food and non-food (each at least 90 %) cannot both hold when there are sales. -/
theorem food_and_nonfood_exclusive (f n : Nat) (h : 0 < f + n) :
    ¬ (isFoodEstablishment f (f + n) = true ∧ 9 * (f + n) ≤ 10 * n) := by
  unfold isFoodEstablishment
  simp only [decide_eq_true_eq]
  omega

/-! ## Annex, art. 4 to 6: mere prior communication and authorizations -/

/-- Activities listed in art. 4 n.º 1 (letters a to n). -/
inductive Activity4 where
  | tradeListI | retailBySize | petRetail | sexShop | feirante | vendedorAmbulante | privateFairs
  | workshops | laundry | tanning | piercingTattoo | restaurantNoDispensation | nonSedentaryRestaurant | funeral
  deriving DecidableEq, Repr

/-- Context facts for art. 4. -/
structure Ctx4 where
  /-- art. 4 n.º 3: run by a social-economy entity of art. 110 n.º 1. -/
  socialEconomyEntity : Bool
  /-- art. 4 n.º 5: entrepreneur not established in Portugal operating under free provision of services. -/
  foreignFreeProvision : Bool

/-- Source: DL 10/2015 [anexo] art. 4 n.º 1, n.º 3, n.º 5 (vigor 2021-07-28). Access to the activity needs a mere
prior communication: every listed activity, except laundries and funeral activity of social-economy entities
(n.º 3), and except feirantes and vendedores ambulantes not established in Portugal operating under free provision
of services (n.º 5). -/
def needsMereCommunication (a : Activity4) (c : Ctx4) : Bool :=
  match a with
  | .laundry | .funeral => !c.socialEconomyEntity
  | .feirante | .vendedorAmbulante => !c.foreignFreeProvision
  | _ => true

/-- Source: DL 10/2015 [anexo] art. 4 n.º 2 (vigor 2021-07-28). A significant alteration of the conditions of
exercise, and (when applicable) a change of establishment owner, are also subject to mere prior communication. -/
def alterationNeedsMereCommunication (significantAlteration ownerChanged : Bool) : Bool :=
  significantAlteration || ownerChanged

/-- Source: DL 10/2015 [anexo] art. 4 n.º 4 (vigor 2021-07-28). Restaurant/bar establishments of n.º 1 l) and
trade establishments of n.º 1 a), b) with an accessory industrial section are subject only to the mere
communication when the contracted electric power is at most 99 kVA. -/
def exclusivelyMereCommunication (contractedPowerKVA : Nat) : Bool := contractedPowerKVA ≤ 99

/-- Source: DL 10/2015 [anexo] art. 4 n.º 6 (vigor 2021-07-28). Closure or cessation must be communicated within
60 days after the fact. -/
def closureCommunicationOnTimeArt4 (daysAfterEvent : Nat) : Bool := within60 daysAfterEvent

/-- Source: DL 10/2015 [anexo] art. 4 n.º 7, n.º 8 (vigor 2021-07-28). Missing mere communication is a "leve"
offence (n.º 7); missing closure communication is an "económica leve" offence (n.º 8). -/
def offenceArt4 (accessMissingCommunication closureCommunicationMissing : Bool) : Option Gravity :=
  if accessMissingCommunication || closureCommunicationMissing then some .leve else none

/-- Activities of art. 5 n.º 1 (letters a to c). -/
inductive Activity5 where
  | wholesaleAnimalOrigin | feedTrade | restaurantWithDispensation
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 5 n.º 1 (vigor 2021-07-28). All three listed activities need authorization of
the competent municipality. -/
def needsAuthorization (_ : Activity5) : Bool := true

/-- Source: DL 10/2015 [anexo] art. 5 n.º 2 (vigor 2021-07-28). Establishments of n.º 1 with an accessory
industrial section and contracted power ≤ 99 kVA are subject only to the authorization. -/
def exclusivelyAuthorization (contractedPowerKVA : Nat) : Bool := contractedPowerKVA ≤ 99

/-- Source: DL 10/2015 [anexo] art. 5 n.º 3 (vigor 2021-07-28). A significant alteration or a change of owner
(when applicable) needs an annotation (averbamento) in the authorization. -/
def needsAnnotation (significantAlteration ownerChanged : Bool) : Bool := significantAlteration || ownerChanged

/-- Source: DL 10/2015 [anexo] art. 5 n.º 4, n.º 5 (vigor 2021-07-28). Operating without authorization is a
"muito grave" offence; failing to annotate is a "grave" one. When both occur the more serious applies. -/
def offenceArt5 (noAuthorization noAnnotation : Bool) : Option Gravity :=
  if noAuthorization then some .muitoGrave else if noAnnotation then some .grave else none

/-- Source: DL 10/2015 [anexo] art. 6 n.º 2 (vigor 2021-07-28). Gross lettable area: the area of the complex that
yields income (rented or sold) including storage and offices serving all establishments. m2. -/
def grossLettableArea (rentedOrSoldArea storageAndOfficeArea : Nat) : Nat := rentedOrSoldArea + storageAndOfficeArea

/-- Source: DL 10/2015 [anexo] art. 6 n.º 1 (vigor 2021-07-28). Joint authorization is needed to install or
significantly alter (a) a large surface not inside a complex, or (b) a complex with gross lettable area ≥ 8 000 m2. -/
def needsJointAuthorization (installationOrSignificantAlteration : Bool) (isLargeSurfaceOutsideComplex isComplex : Bool)
    (gla : Nat) : Bool :=
  installationOrSignificantAlteration && (isLargeSurfaceOutsideComplex || (isComplex && 8000 ≤ gla))

/-- Source: DL 10/2015 [anexo] art. 6 n.º 3 (vigor 2021-07-28). Installing or significantly altering such a surface
or complex without the authorization is a "muito grave" economic offence. -/
def offenceArt6 (needsAuth hasAuth : Bool) : Option Gravity :=
  if needsAuth && !hasAuth then some .muitoGrave else none

/-- A restaurant establishment is subject to exactly one of the two regimes of arts. 4 and 5: mere communication
when no dispensation is needed, authorization otherwise. -/
theorem restaurant_exactly_one_regime (c : Ctx4) (dispensationNeeded : Bool) :
    ((needsMereCommunication .restaurantNoDispensation c && !dispensationNeeded) !=
      (needsAuthorization .restaurantWithDispensation && dispensationNeeded)) = true := by
  cases dispensationNeeded <;> simp [needsMereCommunication, needsAuthorization]

/-- Cliff of art. 6 n.º 1: a complex of 7 999 m2 gross lettable area needs no joint authorization, one of 8 000
does. -/
theorem joint_authorization_cliff :
    needsJointAuthorization true false true 7999 = false ∧ needsJointAuthorization true false true 8000 = true := by
  decide

/-- Joint authorization is monotone in gross lettable area. -/
theorem joint_authorization_monotone (inst out cx : Bool) (a b : Nat) (h : a ≤ b)
    (ha : needsJointAuthorization inst out cx a = true) : needsJointAuthorization inst out cx b = true := by
  unfold needsJointAuthorization at *
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at ha ⊢
  rcases ha with ⟨hi, ho | ⟨hc, hl⟩⟩
  · exact ⟨hi, Or.inl ho⟩
  · exact ⟨hi, Or.inr ⟨hc, by omega⟩⟩

/-! ## Annex, art. 8 to 10: authorization procedure -/

/-- Source: DL 10/2015 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The municipality must check the conformity of the
request within 5 days. -/
def conformityCheckOnTime (daysAfterReceipt : Nat) : Bool := daysAfterReceipt ≤ 5

/-- Source: DL 10/2015 [anexo] art. 8 n.º 3, n.º 4 (vigor 1900-01-01). An invitation to perfect an incomplete
request may be issued once per request. -/
def mayInvitePerfection (incomplete : Bool) (invitationsAlreadyIssued : Nat) : Bool :=
  incomplete && invitationsAlreadyIssued == 0

/-- Result of an invitation to perfect (art. 8 n.º 3). -/
inductive Perfection where
  | proceeds | outrightRejection
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 8 n.º 3 (vigor 1900-01-01). The applicant has at most 20 days to correct or
complete the request, otherwise it is rejected outright (indeferimento liminar). -/
def afterInvitation (completedWithin : Option Nat) : Perfection :=
  match completedWithin with
  | some d => if d ≤ 20 then .proceeds else .outrightRejection
  | none => .outrightRejection

/-- Source: DL 10/2015 [anexo] art. 8 n.º 5 (vigor 1900-01-01). The decision periods are suspended until the
requested elements are received: the suspension lasts from the invitation to the receipt (days). -/
def perfectionSuspension (invitationDay receiptDay : Nat) : Nat := receiptDay - invitationDay

/-- Source: DL 10/2015 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Last day for the municipality to decide: 30 days
from receipt of the request, extended by the days of suspension of art. 8 n.º 5 (days counted from receipt). -/
def deliberationDeadline (receiptDay suspendedDays : Nat) : Nat := receiptDay + 30 + suspendedDays

/-- Source: DL 10/2015 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Tacit approval: after the deadline passes without
an authorization, the request is deemed granted, except where DGAV consultation is mandatory (art. 10 n.º 4: no
tacit approval). -/
def tacitApproval (dgavConsultationApplies : Bool) (today deadline : Nat) (authorizationIssued : Bool) : Bool :=
  !dgavConsultationApplies && deadline < today && !authorizationIssued

/-- Source: DL 10/2015 [anexo] art. 9 n.º 3 (vigor 1900-01-01). For the DGAV activities the municipality decides
within 10 days from the receipt of the DGAV opinion, or from the end of the DGAV period (20 days after the file is
made available, art. 10 n.º 3) if no opinion arrives by then. Day numbers are counted from the receipt of the request. -/
def dgavDecisionDeadline (availableDay : Nat) (opinionDay : Option Nat) : Nat :=
  let periodEnd := availableDay + 20
  match opinionDay with
  | some d => (if d ≤ periodEnd then d else periodEnd) + 10
  | none => periodEnd + 10

/-- Source: DL 10/2015 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The activities of art. 5 n.º 1 a), b) (and those
of arts. 50 and 67, given by `otherSubjectToDGAV`) are subject to DGAV inspection. -/
def subjectToDGAV (a : Activity5) (otherSubjectToDGAV : Bool) : Bool :=
  match a with
  | .wholesaleAnimalOrigin | .feedTrade => true
  | .restaurantWithDispensation => otherSubjectToDGAV

/-- Source: DL 10/2015 [anexo] art. 10 n.º 3 (vigor 1900-01-01). DGAV must give its opinion within 20 days of the
file being made available. -/
def dgavOpinionOnTime (daysAfterAvailable : Nat) : Bool := daysAfterAvailable ≤ 20

/-- DGAV opinion. -/
inductive Opinion where
  | favorable | conditional | unfavorable
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The DGAV opinion is mandatory and binding, with
no tacit approval: authorization needs an opinion, and an unfavourable one rules it out. -/
def mayAuthorize (op : Option Opinion) : Bool :=
  match op with
  | some .unfavorable => false
  | some _ => true
  | none => false

/-- Where DGAV consultation applies, silence of the municipality never produces tacit approval. -/
theorem no_tacit_approval_with_dgav (today deadline : Nat) (issued : Bool) :
    tacitApproval true today deadline issued = false := by
  simp [tacitApproval]

/-- Two ways of combining art. 9 n.º 1 (30 days from receipt) and n.º 3 (10 days after DGAV): (A) n.º 3 replaces
n.º 1 for the DGAV activities; (B) the municipality must meet whichever ends first. They differ when the file is made
available to DGAV on day 5 and DGAV answers on day 25: (A) gives day 35, (B) day 30. -/
theorem art9_readings_differ :
    dgavDecisionDeadline 5 (some 25) = 35 ∧ min (dgavDecisionDeadline 5 (some 25)) (deliberationDeadline 0 0) = 30 := by
  decide

/-- The municipality's deadline after DGAV is at most 10 days after the end of the DGAV period. -/
theorem dgav_deadline_bounded (a : Nat) (o : Option Nat) : dgavDecisionDeadline a o ≤ a + 30 := by
  unfold dgavDecisionDeadline
  dsimp only
  split <;> (try split) <;> omega

/-! ## Annex, art. 13 to 19: joint authorization procedure -/

/-- Source: DL 10/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The environmental and employment criteria (d, e)
may be checked annually for five years from the start of operation: a check at `check` is within the window
when it is not before the start and not after the fifth anniversary. -/
def criteriaCheckWithinWindow (operationStart check : Date) : Bool :=
  operationStart ≤ check && check ≤ addYears operationStart 5

/-- Source: DL 10/2015 [anexo] art. 14 n.º 3 (vigor 1900-01-01). When installation or alteration depends on
urban-planning control, the file needs the favourable prior location information; when it depends on an EIA, it
needs a favourable or conditionally favourable DIA. -/
def fileInstructedArt14 (dependsOnUrbanControl hasFavourableLocationInfo dependsOnAIA hasFavourableOrConditionalDIA : Bool) : Bool :=
  (!dependsOnUrbanControl || hasFavourableLocationInfo) && (!dependsOnAIA || hasFavourableOrConditionalDIA)

/-- Source: DL 10/2015 [anexo] art. 14 n.º 4 (vigor 1900-01-01). An establishment or complex located in a
commercial subdivision needs no AIA when the subdivision itself had a favourable or conditionally favourable DIA
and its EIA covered all information needed for the establishment's EIA. -/
def exemptFromAIAViaSubdivision (inCommercialSubdivision subdivisionDIAFavourableOrConditional eiaCoveredAllInfo : Bool) : Bool :=
  inCommercialSubdivision && subdivisionDIAFavourableOrConditional && eiaCoveredAllInfo

/-- Source: DL 10/2015 [anexo] art. 14 n.º 6 (vigor 1900-01-01). The applicant has at most 10 days to answer an
invitation to perfect the request, otherwise it is rejected outright. -/
def afterInvitationArt14 (completedWithin : Option Nat) : Perfection :=
  match completedWithin with
  | some d => if d ≤ 10 then .proceeds else .outrightRejection
  | none => .outrightRejection

/-- Source: DL 10/2015 [anexo] art. 15 n.º 2, n.º 3 (vigor 1900-01-01). Suspension of the final-report period:
DGAE may ask for clarifications only in the first 10 days (`requestDay`, counted from receipt of the complete
file); the suspension lasts until the elements arrive (`replyDay`) or the applicant's 10 days end, whichever comes
first; no suspension if the request is late. -/
def reportSuspension (requestDay : Nat) (replyDay : Option Nat) : Nat :=
  if requestDay ≤ 10 then
    match replyDay with
    | some r => if r - requestDay ≤ 10 then r - requestDay else 10
    | none => 10
  else 0

/-- Source: DL 10/2015 [anexo] art. 15 n.º 1 (vigor 1900-01-01). DGAE issues the final report within 30 days of
receipt of the duly instructed file, extended by the suspension of n.º 2. -/
def reportDeadline (suspension : Nat) : Nat := 30 + suspension

/-- The final report is never later than 40 days after receipt of the complete file. -/
theorem report_deadline_le_40 (req : Nat) (rep : Option Nat) : reportDeadline (reportSuspension req rep) ≤ 40 := by
  unfold reportDeadline reportSuspension
  split <;> (try split) <;> (try split) <;> omega

/-- A decision of an entity. -/
inductive Decision where
  | approve | reject
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Silence of the mayor or the CCDR within 10 days
counts as agreement with the DGAE final report. -/
def effectiveVote (report : Decision) (vote : Option Decision) : Decision := vote.getD report

/-- Source: DL 10/2015 [anexo] art. 16 n.º 4, n.º 5 (vigor 1900-01-01). With three decision-makers (DGAE, mayor,
CCDR): if all decide the same way, DGAE notifies; otherwise a deliberation meeting is called. -/
def unanimous (report dgae : Decision) (mayor ccdr : Option Decision) : Bool :=
  dgae == effectiveVote report mayor && dgae == effectiveVote report ccdr

/-- Source: DL 10/2015 [anexo] art. 16 n.º 3 (vigor 1900-01-01). A negative global value of the project binds the
decision: approval is not lawful. -/
def decisionLawful (negativeGlobalValue : Bool) (d : Decision) : Bool := !(negativeGlobalValue && d == .approve)

/-- Source: DL 10/2015 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The mayor and CCDR respond within 10 days. -/
def responseOnTime (daysAfterSending : Nat) : Bool := daysAfterSending ≤ 10

/-- Source: DL 10/2015 [anexo] art. 16 n.º 7 (vigor 1900-01-01). The coordinating entity notifies the applicant
within 5 days (the last allowed day), and the document proving the authorization may be issued only after the fee
is paid. -/
def notificationDeadline (decisionDay : Nat) : Nat := decisionDay + 5

/-- Source: DL 10/2015 [anexo] art. 16 n.º 7 (vigor 1900-01-01). The proof document may be issued only after the
fee has been paid. -/
def mayIssueProof (feePaid : Bool) : Bool := feePaid

/-- If both other entities are silent, unanimity holds exactly when the DGAE itself follows its own report. -/
theorem silence_unanimous_iff (report dgae : Decision) :
    unanimous report dgae none none = true ↔ dgae = report := by
  cases report <;> cases dgae <;> simp [unanimous, effectiveVote]

/-- With a negative global value, a unanimous approval is not a lawful decision (the path of n.º 4 cannot lead to
approval). -/
theorem negative_value_blocks_approval : decisionLawful true .approve = false := by decide

/-- Source: DL 10/2015 [anexo] art. 17 n.º 1, n.º 3 (vigor 1900-01-01). Base expiry: 6 years from issue for a
large surface, 8 for a complex, to enter into operation; the period is neither interrupted nor suspended. -/
def baseExpiry (issued : Date) (isComplex : Bool) : Date := addYears issued (if isComplex then 8 else 6)

/-- Source: DL 10/2015 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Extension granted exceptionally on a reasoned
request filed at least 45 days before the expiry: at most 1 year (large surface) or 2 years (complex). -/
def extensionValid (issued : Date) (isComplex : Bool) (requestDate : Date) (yearsGranted : Nat) (reasoned : Bool) : Bool :=
  reasoned && requestDate.addDays 45 ≤ baseExpiry issued isComplex && yearsGranted ≤ (if isComplex then 2 else 1)

/-- Source: DL 10/2015 [anexo] art. 17 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). The authorization lapses if the
surface or complex has not entered into operation by the (possibly extended) expiry. -/
def authorizationLapsed (issued : Date) (isComplex : Bool) (extensionYears : Nat) (opened : Option Date) (today : Date) : Bool :=
  let expiry := addYears (baseExpiry issued isComplex) extensionYears
  match opened with
  | some o => expiry < o
  | none => expiry < today

/-- Source: DL 10/2015 [anexo] art. 18 (vigor 1900-01-01). Split of the fee (cents) between the entity that does
the technical instruction (1 %) and the Fundo de Modernização do Comércio (the remainder), in units of 10^-5 cent. -/
def feeSplit (fee : Cents) : Int × Int := (scaled fee 1000, scaled fee 99000)

/-- Source: DL 10/2015 [anexo] art. 19 n.º 1, n.º 2 (vigor 2021-07-28). Closure of a large surface or complex is
communicated to the DGAE within 60 days; failure is an "económica leve" offence. -/
def closureOffenceArt19 (daysAfterClosure : Nat) : Option Gravity :=
  if within60 daysAfterClosure then none else some .leve

/-- The two shares of the fee add up to the whole fee (exact, no rounding). -/
theorem feeSplit_total (fee : Cents) : (feeSplit fee).1 + (feeSplit fee).2 = fee * 100000 := by
  simp [feeSplit, scaled]; omega

/-- A complex of art. 17 that was issued on 2020-03-01 lapses on 2028-03-01 without extension and on 2030-03-01 with
the two-year maximum; a request filed on 2028-01-20 is 41 days before and therefore too late. -/
theorem art17_example :
    baseExpiry ⟨2020, 3, 1⟩ true = ⟨2028, 3, 1⟩ ∧
    extensionValid ⟨2020, 3, 1⟩ true ⟨2028, 1, 20⟩ 2 true = false ∧
    extensionValid ⟨2020, 3, 1⟩ true ⟨2028, 1, 10⟩ 2 true = true ∧
    extensionValid ⟨2020, 3, 1⟩ true ⟨2028, 1, 10⟩ 3 true = false := by
  decide

/-! ## Annex, art. 33: visually impaired customers -/

/-- A retail establishment of a company. -/
structure Shop where
  concelho : Nat
  mixed : Bool
  commonInsignia : Bool
  area : Nat
  providesServices : Bool

/-- A shop counting towards the art. 33 n.º 1 threshold: mixed, under the common insignia, area above 300 m2. -/
def Shop.counts (s : Shop) : Bool := s.mixed && s.commonInsignia && 300 < s.area

/-- Source: DL 10/2015 [anexo] art. 33 n.º 1 (vigor 2021-07-28). The duty applies to companies with more than five
qualifying shops. -/
def dutyApplies (shops : List Shop) : Bool := 5 < (shops.filter Shop.counts).length

/-- Source: DL 10/2015 [anexo] art. 33 n.º 1 (vigor 2021-07-28). Compliance: in every concelho where the company
has a qualifying shop, at least one qualifying shop provides the personal assistance and braille labelling. -/
def complies (shops : List Shop) : Bool :=
  !dutyApplies shops ||
    (shops.filter Shop.counts).all fun s => (shops.filter Shop.counts).any fun t => t.concelho == s.concelho && t.providesServices

/-- Source: DL 10/2015 [anexo] art. 33 n.º 3 (vigor 2021-07-28). Companies in the duty that sell online must offer
an option so that products bought online are delivered with the braille label. -/
def onlineOptionRequired (shops : List Shop) (sellsOnline : Bool) : Bool := dutyApplies shops && sellsOnline

/-- Source: DL 10/2015 [anexo] art. 33 n.º 5 (vigor 2021-07-28). The services may not cost the beneficiaries
anything: the maximum charge is zero cents. -/
def maxChargeToBeneficiary : Cents := 0

/-- Source: DL 10/2015 [anexo] art. 33 n.º 6 (vigor 2021-07-28). The selected shops, and any change, are
communicated to the DGC at least 8 days in advance (changes). -/
def changeNoticeOnTime (daysInAdvance : Nat) : Bool := 8 ≤ daysInAdvance

/-- Source: DL 10/2015 [anexo] art. 33 n.º 8 (vigor 2021-07-28). A breach is a "grave" economic offence. -/
def offenceArt33 (breach : Bool) : Option Gravity := if breach then some .grave else none

/-- Five qualifying shops do not trigger the duty; six do. -/
theorem art33_cliff (sh : Shop) (h : sh.counts = true) :
    dutyApplies (List.replicate 5 sh) = false ∧ dutyApplies (List.replicate 6 sh) = true := by
  simp [dutyApplies, h]

/-- A shop of exactly 300 m2 does not count towards the threshold. -/
theorem shop_300_does_not_count (s : Shop) (h : s.area = 300) : s.counts = false := by
  simp [Shop.counts, h]

/-! ## Annex, art. 41, 42, 44, 45: inspections and closures -/

/-- Outcome of a DGAV inspection. -/
inductive Verdict where
  | favourable | conditional | unfavourable
  deriving DecidableEq, Repr

/-- What follows an inspection. -/
inductive Consequence where
  | closeImmediately | mayExtendUpTo6Months | nothingRequired
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 41 n.º 1 (vigor 2021-07-28). After a conditional favourable opinion on
installation, DGAV must re-inspect within three months of the conditional authorization. -/
def reinspectionDueBy41 (conditionalAuthorization : Date) : Date := addMonths conditionalAuthorization 3

/-- Source: DL 10/2015 [anexo] art. 41 n.º 2, n.º 3 (vigor 2021-07-28). Consequence of the first re-inspection:
unfavourable closes at once; conditional with significant progress allows the municipality to extend the
conditional authorization by at most six months; favourable needs nothing. `none`: conditional without significant
progress, for which the article states no consequence. -/
def firstReinspection41 (v : Verdict) (significantProgress : Bool) : Option Consequence :=
  match v with
  | .unfavourable => some .closeImmediately
  | .favourable => some .nothingRequired
  | .conditional => if significantProgress then some .mayExtendUpTo6Months else none

/-- Source: DL 10/2015 [anexo] art. 41 n.º 3 (vigor 2021-07-28). The extension is at most six months. -/
def extensionLawful41 (months : Nat) (significantProgress : Bool) : Bool := significantProgress && months ≤ 6

/-- Source: DL 10/2015 [anexo] art. 41 n.º 4, n.º 6 (vigor 2021-07-28). After the last visit following an
extension (n.º 4), or after the inspection following a significant change of activity (n.º 6), an unfavourable or
conditional verdict closes the establishment at once. -/
def lastOrChangeInspection41 (v : Verdict) : Consequence :=
  match v with
  | .favourable => .nothingRequired
  | _ => .closeImmediately

/-- Source: DL 10/2015 [anexo] art. 41 n.º 8, n.º 10 (vigor 2021-07-28). Operating while it must stay closed is a
"muito grave" offence; reopening requires a new authorization under art. 5 n.º 1. -/
def operatingWhileClosedOffence41 (mustBeClosed operating : Bool) : Option Gravity :=
  if mustBeClosed && operating then some .muitoGrave else none

/-- Source: DL 10/2015 [anexo] art. 42 n.º 1, n.º 2, n.º 4 (vigor 2021-07-28). Closure of a food trade
establishment or warehouse is communicated to the municipality (and where the municipality authorized it, through
the Balcão) within 60 days; breach is a "leve" offence. -/
def closureOffence42 (daysAfterClosure : Nat) : Option Gravity := if within60 daysAfterClosure then none else some .leve

/-- Source: DL 10/2015 [anexo] art. 44 n.º 1 (vigor 2021-07-28). After a conditional favourable opinion for a feed
trade establishment, DGAV must re-inspect within three months. -/
def reinspectionDueBy44 (conditionalAuthorization : Date) : Date := addMonths conditionalAuthorization 3

/-- Source: DL 10/2015 [anexo] art. 44 n.º 2, n.º 3 (vigor 2021-07-28). Same structure as art. 41 for feed
establishments: unfavourable closes, conditional with progress allows an extension, conditional without progress
has no stated consequence. -/
def firstReinspection44 (v : Verdict) (significantProgress : Bool) : Option Consequence :=
  match v with
  | .unfavourable => some .closeImmediately
  | .favourable => some .nothingRequired
  | .conditional => if significantProgress then some .mayExtendUpTo6Months else none

/-- Source: DL 10/2015 [anexo] art. 44 n.º 3 (vigor 2021-07-28). Extension of at most six months. -/
def extensionLawful44 (months : Nat) (significantProgress : Bool) : Bool := significantProgress && months ≤ 6

/-- Source: DL 10/2015 [anexo] art. 44 n.º 4, n.º 6 (vigor 2021-07-28). Closure after the last visit or after the
inspection following a significant change, when unfavourable or conditional. -/
def lastOrChangeInspection44 (v : Verdict) : Consequence :=
  match v with
  | .favourable => .nothingRequired
  | _ => .closeImmediately

/-- Source: DL 10/2015 [anexo] art. 44 n.º 9, n.º 10 (vigor 2021-07-28). Operating while it must stay closed is a
"muito grave" offence; reopening requires authorization under art. 5 n.º 1. -/
def operatingWhileClosedOffence44 (mustBeClosed operating : Bool) : Option Gravity :=
  if mustBeClosed && operating then some .muitoGrave else none

/-- Source: DL 10/2015 [anexo] art. 45 n.º 1, n.º 3 (vigor 2021-07-28). Closure of a feed trade establishment or
warehouse is communicated to the municipality within 60 days; breach is a "leve" offence. -/
def closureOffence45 (daysAfterClosure : Nat) : Option Gravity := if within60 daysAfterClosure then none else some .leve

/-- Finding that depends on the reading: in art. 41 (and identically art. 44), a first re-inspection
that is conditional without significant progress has no stated consequence, no closure and no
extension. No gap if the conditional authorization runs out when it is not extended (n.º 3). -/
theorem art41_gap_conditional_without_progress :
    firstReinspection41 .conditional false = none ∧ firstReinspection44 .conditional false = none := by
  decide

/-- Contrast inside art. 41: a conditional verdict at the first re-inspection with progress only allows an
extension, while the same verdict at the change-of-activity inspection (n.º 6) closes at once. -/
theorem art41_conditional_treated_differently :
    firstReinspection41 .conditional true ≠ some (lastOrChangeInspection41 .conditional) := by
  decide

/-- Arts. 41 and 44 have the same structure. -/
theorem art41_art44_same (v : Verdict) (p : Bool) :
    firstReinspection41 v p = firstReinspection44 v p ∧ lastOrChangeInspection41 v = lastOrChangeInspection44 v := by
  cases v <;> simp [firstReinspection41, firstReinspection44, lastOrChangeInspection41, lastOrChangeInspection44]

/-! ## Annex, art. 46 and 47: sex shops -/

/-- Source: DL 10/2015 [anexo] art. 46 n.º 1 c), n.º 2, n.º 3 (vigor 2021-07-28). A sex shop may not be installed
less than 300 m (shortest pedestrian path) from schools, children's play areas or places of worship; if the
protected place arrived after the shop, the shop does not become unlawful (even with works or change of owner). -/
def sexShopLocationLawful (pedestrianDistanceM : Nat) (protectedPlaceOpenedAfterShop : Bool) : Bool :=
  300 ≤ pedestrianDistanceM || protectedPlaceOpenedAfterShop

/-- Source: DL 10/2015 [anexo] art. 46 n.º 1 a), b) (vigor 2021-07-28). Sex shops may not display pornographic or
obscene products on windows or visible public places, nor use such insignia, expressions or figures. -/
def sexShopDisplayLawful (displaysProductsVisibleFromStreet usesObsceneInsignia : Bool) : Bool :=
  !displaysProductsVisibleFromStreet && !usesObsceneInsignia

/-- Source: DL 10/2015 [anexo] art. 46 n.º 4 (vigor 2021-07-28). Entry and stay of persons under 18 is forbidden. -/
def mayEnterSexShop (age : Nat) : Bool := 18 ≤ age

/-- Source: DL 10/2015 [anexo] art. 46 n.º 5 (vigor 2021-07-28). A breach is a "grave" economic offence. -/
def offenceArt46 (breach : Bool) : Option Gravity := if breach then some .grave else none

/-- Source: DL 10/2015 [anexo] art. 47 n.º 1 (vigor 2021-07-28). Sale of pornographic or obscene products is
forbidden to or by persons under 18, and outside sex shops. -/
def pornographicSaleLawful (buyerAge sellerAge : Nat) (insideSexShop : Bool) : Bool :=
  18 ≤ buyerAge && 18 ≤ sellerAge && insideSexShop

/-- Source: DL 10/2015 [anexo] art. 47 n.º 2 (vigor 2021-07-28). A breach is a "grave" economic offence. -/
def offenceArt47 (breach : Bool) : Option Gravity := if breach then some .grave else none

/-- A lawful sale (art. 47) never involves a buyer who may not enter the shop (art. 46 n.º 4): the two rules are
consistent. -/
theorem lawful_sale_buyer_may_enter (b s : Nat) (i : Bool) (h : pornographicSaleLawful b s i = true) :
    mayEnterSexShop b = true := by
  simp [pornographicSaleLawful, mayEnterSexShop] at *
  omega

/-- A sex shop installed before a school opens 10 m away is lawful, whatever the distance (n.º 2). -/
theorem sexShop_grandfathered (d : Nat) : sexShopLocationLawful d true = true := by
  simp [sexShopLocationLawful]

end Law.Acts.DL_10_2015.P001
