import Law.Common

/-!
# DL 147/2006 (retail sale of meat and meat products): accessory sanctions, entry into force, definitions,
# hygiene requirements of shops, in-shop sausage making, municipal veterinary inspection, training, handler card

## Articles formalized
* [decreto] art. 4 (accessory sanctions: list, two-year cap for b) to g) from the final decision, reopening condition).
* [decreto] art. 9 (entry into force the day after publication; handler card mandatory two years after publication).
* [anexo] art. 1 (the decidable definitions: «carne picada» with less than 1% salt, «carnes e seus produtos», the
  skinning rule inside «carcaça»).
* [anexo] art. 9 (location/installation and operating requirements of shops: ceiling at least 3 m, smooth wall lining up
  to at least 2 m, the remaining items as `Bool` inputs; separation in shared displays; project for a private water
  supply; maintenance of water tanks).
* [anexo] art. 16 (in-shop making of smoked and/or heat-treated sausages: required facilities, by process; cap of
  3000 kg of raw material per year).
* [anexo] art. 18 (yearly inspection visit, written notice of deficiencies with a cure period of at most 60 days,
  immediate suspension only when public health is at stake, yearly report to the DGV).
* [anexo] art. 26 (handlers may work only after a training course passed with success; refresher every three years).
* [anexo] art. 28 (handler card: issued by the FNACC to anyone who asks, grandfathering, three-year validity, renewal on
  proof of refresher training).

## Modelling choices and readings
* Dates use `Law.Date`. Year periods are computed with `addYears`, which keeps the day and month and clamps 29 February
  to the 28th in a non-leap year. Publication date of the decree: 2006-07-31 (DR n.º 146/2006, Série I, as shown in the
  DB heading of every article of this batch).
* Accessory sanction durations are whole months; "duração máxima de dois anos" is `≤ 24` months, counted from the
  trânsito em julgado. Forfeiture (a) has no duration, so no cap.
* Art. 4 n.º 1: "consoante a gravidade da contra-ordenação e a culpa do agente" is a `Bool` input
  (`gravityJustifies`); an accessory sanction exists only "simultaneamente com a coima".
* Salt content (anexo art. 1 f)) is in `Law.Rate` milli-percent (1% = 1000); "menos de 1%" is `< 1000`.
* Heights (anexo art. 9) are in centimetres: pé-direito "não ... inferior a 3 m" is `≥ 300`; lining "pelo menos até 2 m"
  is `≥ 200`. Adequacy, sufficiency and cleanliness items are `Bool` inputs.
* Anexo art. 16 n.º 1 b): sub-item i) applies to termizados; sub-item ii) (smoking room) is read as applying to
  fumados, since the text says "em função do processo utilizado". Sterilisation "com água a +82ºC" is read as water at
  82 °C or more. "Até 3000 kg ... por ano" is `≤ 3000`.
* Anexo art. 18 n.º 1 and n.º 4: "pelo menos uma vez por ano" is checked per calendar year.
* Anexo arts. 26 n.º 7 and 28 n.º 5: training and card are current on day `t` iff `t` is before the third anniversary
  of the last course / issue date (the anniversary itself is the first day out). Modelling choice; the decree does not
  say when the three years end.
* Decreto art. 9 n.º 2 ("cujo uso apenas se torna obrigatório dois anos após a data da publicação") is read as
  mandatory from 2008-07-31 inclusive.

## Notes (not findings)
* Decreto art. 9 n.º 2 postpones only the card (anexo art. 28); the training condition of anexo art. 26 n.º 1 applies
  from entry into force (`training_needed_before_card_date`).
* The card validity (three years) matches the refresher cycle of art. 26 n.º 7, so a card renewed on proof of each
  refresher is never out of step with the training duty (`card_renewal_needs_refresher`).
* Anexo art. 18 n.º 2 caps the period the veterinarian may set, not the period the owner actually takes; what follows
  if the deficiency is not cured is left to other provisions (not in this batch).

## Findings
None.

## Left out
Purely descriptive definitions of anexo art. 1 (other than the three encoded); the organisational parts of anexo
art. 26 n.os 2 to 6 and art. 28 n.º 2 (who organises, recognises and approves courses and the card model) appear only as
`Bool` inputs where they condition a decidable outcome.
-/

namespace Law.Acts.DL_147_2006.P007

open Law

/-- Same calendar day `k` years later (29 February clamps to the 28th in a non-leap year). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Publication date of DL 147/2006 (DR n.º 146/2006, Série I de 2006-07-31). -/
def publication : Date := ⟨2006, 7, 31⟩

/-! ## Decreto art. 4 — accessory sanctions -/

/-- Source: DL 147/2006 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The seven accessory sanctions a) to g). -/
inductive Accessory
  | forfeiture            -- a) perda de objectos
  | professionBan         -- b) interdição de profissões ou actividades
  | subsidyLoss           -- c) privação de subsídio ou benefício
  | fairsBan              -- d) privação de participar em feiras ou mercados
  | tendersBan            -- e) privação de participar em arrematações ou concursos públicos
  | closure               -- f) encerramento de estabelecimento
  | licenceSuspension     -- g) suspensão de autorizações, licenças e alvarás
  deriving DecidableEq, Repr

/-- Source: DL 147/2006 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Maximum duration in months: 24 for b) to g),
none (no duration) for a). -/
def maxMonths : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 24

/-- An imposed accessory sanction. -/
structure AccessoryImposed where
  kind : Accessory
  /-- Duration in months (ignored for forfeiture). -/
  months : Nat
  /-- A coima is imposed in the same decision. -/
  withCoima : Bool
  /-- Gravity of the offence and fault of the agent justify it (judgment). -/
  gravityJustifies : Bool

/-- Source: DL 147/2006 [decreto] art. 4 n.os 1 e 2 (vigor 1900-01-01). An accessory sanction is lawful iff it comes
with a coima, gravity and fault justify it, and its duration respects the two-year cap of n.º 2. -/
def accessoryLawful (s : AccessoryImposed) : Bool :=
  s.withCoima && s.gravityJustifies &&
    match maxMonths s.kind with
    | none => true
    | some cap => decide (s.months ≤ cap)

/-- Source: DL 147/2006 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Latest end of a sanction b) to g): two years
counted from the trânsito em julgado of the decision. -/
def latestEnd (transito : Date) : Date := addYears transito 2

/-- Source: DL 147/2006 [decreto] art. 4 n.º 3 (vigor 1900-01-01). After a closure, reopening and the issue or renewal of
the licence take place only when the legal or regulatory conditions for normal operation are met (even once the
closure period has run). -/
def mayReopen (closureEnded conditionsMet : Bool) : Bool := closureEnded && conditionsMet

theorem accessory_needs_coima (s : AccessoryImposed) (h : s.withCoima = false) :
    accessoryLawful s = false := by
  simp [accessoryLawful, h]

/-- Every sanction other than forfeiture is capped at 24 months; forfeiture of any "duration" passes. -/
theorem cap_only_for_b_to_g (k : Accessory) :
    (maxMonths k = none ↔ k = .forfeiture) := by
  cases k <;> simp [maxMonths]

theorem closure_25_months_unlawful (g : Bool) :
    accessoryLawful ⟨.closure, 25, true, g⟩ = false := by
  cases g <;> decide

theorem no_reopen_without_conditions (e : Bool) : mayReopen e false = false := by
  cases e <;> rfl

/-! ## Decreto art. 9 — entry into force -/

/-- Source: DL 147/2006 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The decree enters into force the day after its
publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DL 147/2006 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The handler card becomes mandatory two years after
publication. -/
def cardMandatoryFrom : Date := addYears publication 2

/-- Source: DL 147/2006 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Whether holding the card is required on day `t`. -/
def cardRequired (t : Date) : Bool := decide (cardMandatoryFrom ≤ t)

theorem entryIntoForce_eq : entryIntoForce = ⟨2006, 8, 1⟩ := by decide +kernel

theorem cardMandatoryFrom_eq : cardMandatoryFrom = ⟨2008, 7, 31⟩ := by decide +kernel

theorem card_not_required_day_before : cardRequired ⟨2008, 7, 30⟩ = false := by decide

/-! ## Anexo art. 1 — definitions -/

/-- Source: DL 147/2006 [anexo] art. 1 f) (vigor 2008-10-24). «Carne picada»: boned meat that was minced and contains
less than 1% salt (salt in milli-percent). -/
def isCarnePicada (boned minced : Bool) (salt : Rate) : Bool :=
  boned && minced && decide (salt < 1000)

/-- Meat categories used by anexo art. 1 d). -/
inductive MeatCategory
  | fresh | preparation | meatProduct | other
  deriving DecidableEq, Repr

/-- Source: DL 147/2006 [anexo] art. 1 d) (vigor 2008-10-24). «Carnes e seus produtos»: fresh meat, meat preparations
and meat products. -/
def isCarnesESeusProdutos : MeatCategory → Bool
  | .other => false
  | _ => true

/-- Species groups relevant to the skinning rule of «carcaça». -/
inductive Species
  | pig | sheep | goat | calf | bovine | other
  deriving DecidableEq, Repr

/-- Body parts relevant to the skinning rule of «carcaça». -/
inductive Part
  | head | feet | rest
  deriving DecidableEq, Repr

/-- Source: DL 147/2006 [anexo] art. 1 b) (vigor 2008-10-24). Whether a part of a carcass must be completely skinned:
always, except for pigs, heads of sheep, goats and calves, and feet of bovines, sheep and goats. -/
def mustBeSkinned : Species → Part → Bool
  | .pig, _ => false
  | .sheep, .head | .goat, .head | .calf, .head => false
  | .bovine, .feet | .sheep, .feet | .goat, .feet => false
  | _, _ => true

theorem salt_one_percent_not_picada : isCarnePicada true true 1000 = false := by decide

/-- Calf feet are not in the exception list (only bovine, ovine and caprine feet), while calf heads are. -/
theorem calf_feet_skinned : mustBeSkinned .calf .feet = true ∧ mustBeSkinned .calf .head = false := by decide

/-! ## Anexo art. 9 — hygiene and technical requirements of shops -/

/-- Installation facts of a meat shop (n.º 1). Heights in centimetres. -/
structure Installation where
  noPollutionNearby : Bool      -- a)
  pestProtection : Bool         -- b)
  sewerage : Bool               -- c)
  potableWater : Bool           -- d)
  hotColdWater : Bool           -- e)
  washbasins : Bool             -- f)
  separateSanitary : Bool       -- g)
  adequateArea : Bool           -- h) (area)
  ceilingCm : Nat               -- h) pé-direito
  wallLiningCm : Nat            -- i) height of the smooth impermeable lining
  wallsCeilingOk : Bool         -- i) remaining wall and ceiling finish, rounded corners
  floorOk : Bool                -- j)
  ventilation : Bool            -- l)
  lighting : Bool               -- m)
  counterOk : Bool              -- n)
  cuttingTablesOk : Bool        -- o)
  hangingOk : Bool              -- p)

/-- Source: DL 147/2006 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Location and installation requirements: every item a)
to p), with a ceiling height of at least 3 m and wall lining up to at least 2 m. -/
def installationOk (i : Installation) : Bool :=
  i.noPollutionNearby && i.pestProtection && i.sewerage && i.potableWater && i.hotColdWater && i.washbasins &&
  i.separateSanitary && i.adequateArea && decide (300 ≤ i.ceilingCm) && decide (200 ≤ i.wallLiningCm) &&
  i.wallsCeilingOk && i.floorOk && i.ventilation && i.lighting && i.counterOk && i.cuttingTablesOk && i.hangingOk

/-- Operating facts of a meat shop (n.º 2). -/
structure Operation where
  clean : Bool                  -- a)
  dryCleaningUsed : Bool        -- b) varredura a seco (prohibited)
  floorsWashed : Bool           -- b)
  hangingClean : Bool           -- c)
  separateStorage : Bool        -- d) i) to iii)
  packagingOk : Bool            -- e)
  equipmentWashed : Bool        -- f)
  airCirculation : Bool         -- g)
  cuttingTableUsedAsCounter : Bool  -- h) (prohibited)
  /-- i) a shared counter or chilled display holds fresh meat of different species, minced meat or preparations. -/
  mixedDisplay : Bool
  physicalSeparation : Bool     -- i)
  productsOwnDisplay : Bool     -- j) (temperatures of the annex: not in this batch)

/-- Source: DL 147/2006 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Operating requirements a) to j); a mixed display is
allowed only with physical separation. -/
def operationOk (o : Operation) : Bool :=
  o.clean && !o.dryCleaningUsed && o.floorsWashed && o.hangingClean && o.separateStorage && o.packagingOk &&
  o.equipmentWashed && o.airCirculation && !o.cuttingTableUsedAsCounter &&
  (!o.mixedDisplay || o.physicalSeparation) && o.productsOwnDisplay

/-- Source: DL 147/2006 [anexo] art. 9 n.os 3 e 4 (vigor 1900-01-01). Water: a private supply requires a project
(capture protection, treatment, periodic analyses) for licensing; a storage tank requires periodic maintenance. -/
def waterOk (privateSupply projectSubmitted hasTank tankMaintained : Bool) : Bool :=
  (!privateSupply || projectSubmitted) && (!hasTank || tankMaintained)

theorem ceiling_299_fails (i : Installation) (h : i.ceilingCm = 299) : installationOk i = false := by
  simp [installationOk, h]

theorem mixed_display_needs_separation (o : Operation) (h1 : o.mixedDisplay = true)
    (h2 : o.physicalSeparation = false) : operationOk o = false := by
  simp [operationOk, h1, h2]

/-! ## Anexo art. 16 — in-shop making of sausages -/

/-- Facts of a shop that makes enchidos. -/
structure SausageMaking where
  smoked : Bool                 -- fumados
  heatTreated : Bool            -- termizados
  forFinalConsumer : Bool
  hygieneRulesMet : Bool
  dedicatedRoom : Bool          -- a)
  vapourExtractionRoom : Bool   -- b) i)
  smokingRoom : Bool            -- b) ii)
  maturationCold : Bool         -- c)
  washingRoom : Bool            -- d)
  sterilisationWaterC : Int     -- d) temperature of the sterilisation water, °C
  easyCleanEquipment : Bool     -- e)
  rawMaterialCold : Bool        -- f)
  rawMaterialKgPerYear : Nat    -- n.º 2

/-- Source: DL 147/2006 [anexo] art. 16 n.os 1 e 2 (vigor 1900-01-01). Making of smoked and/or heat-treated sausages in
a meat shop is authorised iff for sale to the final consumer, hygiene rules met, the facilities a) to f) present (b) i)
for heat-treated, b) ii) for smoked), sterilisation water at +82 °C, and at most 3000 kg of raw material per year. -/
def sausageMakingAuthorised (s : SausageMaking) : Bool :=
  (s.smoked || s.heatTreated) && s.forFinalConsumer && s.hygieneRulesMet && s.dedicatedRoom &&
  (!s.heatTreated || s.vapourExtractionRoom) && (!s.smoked || s.smokingRoom) &&
  s.maturationCold && s.washingRoom && decide (82 ≤ s.sterilisationWaterC) && s.easyCleanEquipment &&
  s.rawMaterialCold && decide (s.rawMaterialKgPerYear ≤ 3000)

theorem sausage_over_3000_kg (s : SausageMaking) (h : 3000 < s.rawMaterialKgPerYear) :
    sausageMakingAuthorised s = false := by
  have : decide (s.rawMaterialKgPerYear ≤ 3000) = false := by simp; omega
  simp [sausageMakingAuthorised, this]

/-- A purely smoking shop does not need the vapour extraction room, and vice versa. -/
theorem smoked_only_needs_no_extraction (s : SausageMaking) (h1 : s.heatTreated = false) :
    sausageMakingAuthorised { s with vapourExtractionRoom := false } = sausageMakingAuthorised s := by
  simp [sausageMakingAuthorised, h1]

/-! ## Anexo art. 18 — municipal veterinarians -/

/-- Source: DL 147/2006 [anexo] art. 18 n.º 1 (vigor 2008-10-24). At least one inspection visit to the shop in calendar
year `y`. -/
def inspectedInYear (visits : List Date) (y : Nat) : Bool := visits.any (·.y == y)

/-- Source: DL 147/2006 [anexo] art. 18 n.º 2 (vigor 2008-10-24). The cure period set in the written notice of
deficiencies may never exceed 60 days. -/
def curePeriodValid (days : Nat) (writtenToOwner : Bool) : Bool := writtenToOwner && decide (days ≤ 60)

/-- Source: DL 147/2006 [anexo] art. 18 n.º 2 (vigor 2008-10-24). Last day to cure: notice date plus the period set. -/
def cureDeadline (notice : Date) (days : Nat) : Date := notice.addDays days

/-- Source: DL 147/2006 [anexo] art. 18 n.º 3 (vigor 2008-10-24). Immediate suspension of the shop may be ordered only
when public health is at stake. -/
def maySuspend (publicHealthAtStake : Bool) : Bool := publicHealthAtStake

/-- Source: DL 147/2006 [anexo] art. 18 n.º 4 (vigor 2008-10-24). At least one yearly control report sent to the DGV
(through the regional veterinary services) in calendar year `y`. -/
def reportedInYear (reports : List Date) (y : Nat) : Bool := reports.any (·.y == y)

theorem cure_61_invalid : curePeriodValid 61 true = false := by decide

/-! ## Anexo arts. 26 and 28 — training and handler card -/

/-- Source: DL 147/2006 [anexo] art. 26 n.os 1 e 7 (vigor 2008-10-24). Training is current on day `t`: the initial
course was passed and the last course (initial or refresher) is less than three years old. -/
def trainingCurrent (passedCourse : Bool) (lastCourse t : Date) : Bool :=
  passedCourse && decide (t < addYears lastCourse 3)

/-- Facts on a handler's card. -/
structure Card where
  issued : Date
  /-- Issued on a successful course, or (art. 28 n.º 4) on adequate prior training recognised by the national
  veterinary authority held on the date the Regulation entered into force. -/
  basisOk : Bool

/-- Source: DL 147/2006 [anexo] art. 28 n.os 1, 4 e 5 (vigor 1900-01-01). A card is valid on day `t` iff its basis is
lawful and it is less than three years old. -/
def cardValid (c : Card) (t : Date) : Bool := c.basisOk && decide (t < addYears c.issued 3)

/-- Source: DL 147/2006 [anexo] art. 28 n.º 3 (vigor 1900-01-01). The FNACC issues the card to whoever applies and
qualifies, regardless of membership. -/
def fnaccMustIssue (qualifies _isMember : Bool) : Bool := qualifies

/-- Source: DL 147/2006 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Renewal depends on proof of refresher training. -/
def renewalGranted (refresherProved : Bool) : Bool := refresherProved

/-- Source: DL 147/2006 [anexo] art. 26 n.º 1 (vigor 2008-10-24). A handler may work in meat distribution and sale on
day `t` iff training is current and, once the card is mandatory (decreto art. 9 n.º 2), holds a valid card. -/
def mayHandle (passedCourse : Bool) (lastCourse : Date) (card : Option Card) (t : Date) : Bool :=
  trainingCurrent passedCourse lastCourse t &&
    (!cardRequired t || match card with
      | none => false
      | some c => cardValid c t)

theorem fnacc_ignores_membership (q : Bool) : fnaccMustIssue q true = fnaccMustIssue q false := rfl

theorem card_renewal_needs_refresher : renewalGranted false = false := rfl

/-- Before 2008-07-31 a trained handler may work without a card, but never without training. -/
theorem training_needed_before_card_date (lc : Date) (c : Option Card) :
    mayHandle false lc c ⟨2007, 1, 1⟩ = false ∧ mayHandle true ⟨2006, 9, 1⟩ none ⟨2007, 1, 1⟩ = true := by
  constructor
  · simp [mayHandle, trainingCurrent]
  · decide

theorem no_card_after_mandatory_date (lc : Date) (t : Date) (h : cardMandatoryFrom ≤ t) :
    mayHandle true lc none t = false := by
  simp [mayHandle, cardRequired, h]

end Law.Acts.DL_147_2006.P007
