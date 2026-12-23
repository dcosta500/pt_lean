import Law.Common
import Law.Prazos.Counting

/-!
# DL 102-D/2020 (Regime Geral da Gestão de Resíduos), anexo I: recolha seletiva, transferências, licenciamento

## Articles formalized
36 (recolha seletiva), 42 (transferências por via marítima), 43 (transferências a partir de portos portugueses),
44 (garantia financeira), 45 (gestão de resíduos urbanos), 59 (sujeição a licenciamento), 61 (procedimentos de
licenciamento), 64 (vistorias de conformidade), 65 (vistorias de reexame), 69 (pedido de licenciamento de projeto),
70 (entidades consultadas), 71 (decisão de aprovação de projeto), 73 (vistoria prévia), 74 (licença de exploração),
75 (licenciamento simplificado), 77 (remediação de solos), 79 (alteração), 80 (transmissão), 82 (suspensão e cessação),
85 (outros regimes de licenciamento), 86-A (licenciamento de produção de energia).

## Modelling choices and readings
* Periods counted in "dias" are calendar days (`Date.addDays`); the text does not say business days. "Prazo de N dias"
  for an act is read as: the act is on time when it happens on or before the Nth day.
* Months and years use `addMonths` / `addYears` (day clamped to the end of a shorter month).
* Facts that the statute leaves to the authority or to an outside act (a risk of negative effects, a reasonable
  correction period, an annex formula, the conditions of art. 62 n.º 1 as grounds) are Bool inputs.
* Art. 36 n.º 2: "até <data>" is read as: the municipality is compliant when the fraction is operational by that day
  or when that day has not yet passed; there is no deadline for the unlisted fractions.
* Art. 36 n.º 11: when the ANR sets no maximum contaminant percentage, any percentage is accepted (no limit exists).
* Art. 44 n.º 3: the amount is fixed by the formula in annex VII which is not part of the batch text; the module only
  requires the guarantee to cover the sum of the four cost heads of n.º 1, and keeps the n.º 6 presumption separately.
* Art. 61 n.º 3 d): the qualifier "com solos e rochas não contaminados, provenientes de obras de escavação ..." is read
  as qualifying the last excluded item (recuperação de áreas de atividade extrativa), not the whole recovery.
* Art. 61 n.º 5: "no prazo de seis meses antes do término" has two readings, given as two predicates:
  (A) at least six months before expiry, (B) within the last six months before expiry.
* Art. 64 n.º 3: the cap of three conformity vistorias is read as applying to the purpose of alínea a) only.
* Art. 73 n.º 2: the ten-day advance is read as the notice of the vistoria to operator and entities.
* Art. 79 n.º 5: the "abaixo dos limiares" qualifier is read as applying to both the area (c) and the quantity (d) increases.
* Art. 71 n.º 6 and art. 85 a): the validity extension is "por iguais períodos" of three years in art. 85 and of
  unspecified length in art. 71 n.º 6; both are modelled as three-year steps and proved to agree for the first step.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None. Overlaps found (art. 61 n.os 2 and 3 for a single installation; art. 59 n.º 8 vs art. 61 n.º 3 c)) are
resolved by n.º 4 or by the different scope of the two articles; they are recorded as theorems, not as defects.

## Left out
Art. 41 (reporting channel, triage). Art. 36 n.os 1, 4, 6, 9, 12 (general duties and powers of the ANR, no decidable
condition); art. 44 n.º 4 as to the content of the model; art. 45 n.os 4, 6; art. 59 n.os 2, 3, 9, 11 (scope and
information duties); art. 64 n.os 2, 6; art. 65 n.º 5; art. 69 n.os 1, 4; art. 70 n.º 1 (list of entities); art. 74
n.º 5; art. 79 n.os 2, 3; art. 80 n.os 6, 7; art. 82 n.os 9, 10; art. 85 b), d) (procedure and registration only).
-/

namespace Law.Acts.DL_102_D_2020.P002

open Law
open Law.Prazos (mesesAntes)

/-! ### Date helpers (not statute text) -/

/-- Add `n` years, clamping the day to the length of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Add `n` months, clamping the day to the length of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `n` calendar days. -/
def subDays (t : Date) (n : Nat) : Date := Date.ofDays (t.toDays - n)

/-- `a` is at least `n` days before `b`. -/
def daysBefore (a b : Date) (n : Nat) : Bool := decide (Date.addDays a n ≤ b)

/-- Act done on or before the `n`th day after `start`. -/
def withinDays (start done : Date) (n : Nat) : Bool := decide (done ≤ Date.addDays start n)

/-! ### Art. 36: recolha seletiva -/

/-- The fractions listed in art. 36 n.º 2. -/
inductive Fraction
  | paperMetalPlasticGlass | bioWaste | textiles | usedCookingOil | hazardous | bulky | smallConstruction
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 2 a) a g) (vigor 2025-05-23). Last day by which the municipality must have the
selective collection of the fraction operating, if the list sets a deadline. -/
def Fraction.latest : Fraction → Option Date
  | .bioWaste => some ⟨2023, 12, 31⟩
  | .textiles => some ⟨2025, 1, 1⟩
  | .hazardous => some ⟨2025, 1, 1⟩
  | .bulky => some ⟨2025, 1, 1⟩
  | _ => none

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 2 (vigor 2025-05-23). The municipality is compliant for a fraction on `today`
if it already operates the collection, or the fraction has a deadline that has not passed. Fractions without a
deadline must be collected at once. -/
def n2Compliant (f : Fraction) (today : Date) (operational : Bool) : Bool :=
  operational || (match f.latest with
    | none => false
    | some l => decide (today ≤ l))

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 5 (vigor 2025-05-23). Biowaste may be collected together with mixed urban
waste only if bagged in an optical bag, segregated, with proper separation and biological treatment ensured, and
not mixed with other waste. -/
def bioWithMixedAllowed (opticalBag segregated ensuresSeparationAndTreatment mixedWithOther : Bool) : Bool :=
  opticalBag && segregated && ensuresSeparationAndTreatment && !mixedWithOther

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 7 e 8 (vigor 2025-05-23). Entities of n.º 2 build the cost of selective
collection into the tariffs, except for waste under extended producer responsibility. -/
def costInTariff (underEPR : Bool) : Bool := !underEPR

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 10 (vigor 2025-05-23). Incineration or landfilling of waste collected selectively
for reuse preparation or recycling is allowed only for waste generated in recovery operations that gives the best
environmental result. -/
def disposalAllowed (selectiveForReuseOrRecycling incinerationOrLandfill generatedInRecovery bestEnvResult : Bool) : Bool :=
  !(selectiveForReuseOrRecycling && incinerationOrLandfill) || (generatedInRecovery && bestEnvResult)

/-- Source: DL 102-D/2020 [anexo] art. 36 n.º 11 (vigor 2025-05-23). A collection counts as selective when the contaminant
share (milli-percent) does not exceed the maximum set by the ANR, if one was set. -/
def countsAsSelective (contaminant : Rate) (maxSet : Option Rate) : Bool :=
  match maxSet with
  | none => true
  | some m => decide (contaminant ≤ m)

/-- Biowaste is the only fraction already due in 2024; textiles, hazardous and bulky waste are still within their
deadline on 2025-01-01 but overdue on 2025-01-02 if not operating. -/
theorem n2_deadlines_example :
    n2Compliant .bioWaste ⟨2024, 1, 1⟩ false = false ∧
    n2Compliant .textiles ⟨2025, 1, 1⟩ false = true ∧
    n2Compliant .textiles ⟨2025, 1, 2⟩ false = false ∧
    n2Compliant .paperMetalPlasticGlass ⟨2020, 1, 1⟩ false = false := by decide

/-- An operational fraction is always compliant, on any date. -/
theorem n2_operational_compliant (f : Fraction) (d : Date) : n2Compliant f d true = true := by
  simp [n2Compliant]

/-! ### Art. 42: transferências por via marítima -/

/-- Records and samples of a sea transfer of waste. -/
structure SeaTransfer where
  logEntriesRecorded : Bool
  cargoPlanRecorded : Bool
  bulk : Bool
  monthsSamplesKeptOnBoard : Nat
  samplesIdentifiedSealedAuthenticated : Bool
  packagedSpillDamage : Bool
  spillSamplesTaken : Bool
  spillWrittenRecord : Bool

/-- Source: DL 102-D/2020 [anexo] art. 42 (vigor 1900-01-01). The ship's log records entries, exits and delivery dates (a),
the cargo plan records location, type, packaging and quantity (b), bulk cargo samples are kept aboard at least three
months, identified, sealed and authenticated (c), and spills of packaged waste lead to sealed samples and a written record (d). -/
def seaCompliant (t : SeaTransfer) : Bool :=
  t.logEntriesRecorded && t.cargoPlanRecorded &&
  (!t.bulk || (decide (3 ≤ t.monthsSamplesKeptOnBoard) && t.samplesIdentifiedSealedAuthenticated)) &&
  (!t.packagedSpillDamage || (t.spillSamplesTaken && t.samplesIdentifiedSealedAuthenticated && t.spillWrittenRecord))

/-- A compliant bulk transfer kept samples for at least three months. -/
theorem sea_bulk_needs_three_months (t : SeaTransfer) (h : seaCompliant t = true) (hb : t.bulk = true) :
    3 ≤ t.monthsSamplesKeptOnBoard := by
  simp [seaCompliant, hb] at h
  exact h.1.2.1

/-! ### Art. 43: transferências a partir de portos portugueses -/

/-- Source: DL 102-D/2020 [anexo] art. 43 n.º 1 e 2 (vigor 1900-01-01). The ANR authorizes a transfer for disposal at sea from
a Portuguese port only if it previously licensed the operation and the binding opinion of the maritime resources
directorate (DGRM) is favourable; the opinion of the maritime authority is non-binding. -/
def mayAuthorizeAtSea (licensedBeforehand dgrmFavourable : Bool) : Bool := licensedBeforehand && dgrmFavourable

/-- Source: DL 102-D/2020 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Position of the Autoridade Marítima Nacional after
`elapsed` days since the request: its answer if given within 10 days, concordance if the 10 days have ended without
a timely answer, and still pending otherwise. -/
def amnPosition (elapsed : Nat) (answer : Option (Nat × Bool)) : Option Bool :=
  match answer with
  | some (day, fav) => if day ≤ 10 then some fav else some true
  | none => if 10 < elapsed then some true else none

/-- An unfavourable non-binding opinion of the maritime authority does not stop the authorization. -/
theorem amn_not_binding (dgrm : Bool) : mayAuthorizeAtSea true dgrm = dgrm := by
  simp [mayAuthorizeAtSea]

/-- A silent (or late) maritime authority is deemed to agree once the 10 days have passed. -/
theorem amn_silence_is_agreement (elapsed : Nat) (h : 10 < elapsed) : amnPosition elapsed none = some true := by
  simp [amnPosition, h]

/-! ### Art. 44: garantia financeira -/

/-- The forms of guarantee named in n.º 2. -/
inductive GuaranteeForm | caucao | bankGuarantee | indemnityFundCertificate | suretyInsurance
  deriving DecidableEq, Repr

/-- A financial guarantee for a transfer. -/
structure Guarantee where
  form : GuaranteeForm
  amount : Cents
  transportCost : Cents
  recoveryOrDisposalCost : Cents
  intermediateOperationsCost : Cents
  storage90DaysCost : Cents
  autonomous : Bool
  unconditional : Bool
  irrevocable : Bool
  onFirstDemand : Bool
  usesApprovedModel : Bool
  explanatoryNoteAttached : Bool

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 1 (vigor 2026-11-01). Costs the guarantee must cover: transport, recovery or
disposal, intermediate operations and storage during 90 days. -/
def requiredCover (g : Guarantee) : Cents :=
  g.transportCost + g.recoveryOrDisposalCost + g.intermediateOperationsCost + g.storage90DaysCost

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 1 e 9 (vigor 2026-11-01). A guarantee is needed for transfers under the prior
written consent procedure, except import or transit from another Member State when a declaration of that State's
authority proves an adequate guarantee was already constituted for the same purpose. -/
def guaranteeNeeded (priorConsentProcedure importOrTransitFromMemberState declarationProvesGuarantee : Bool) : Bool :=
  priorConsentProcedure && !(importOrTransitFromMemberState && declarationProvesGuarantee)

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 2, 4, 5 e 8 (vigor 2026-11-01). Guarantee in good form for a transfer from
Portugal: covers the n.º 1 costs, is autonomous, unconditional, irrevocable and payable on first demand, follows the
approved model, and comes with the explanatory note of the calculation. -/
def wellConstituted (g : Guarantee) : Bool :=
  decide (requiredCover g ≤ g.amount) && g.autonomous && g.unconditional && g.irrevocable && g.onFirstDemand &&
  g.usesApprovedModel && g.explanatoryNoteAttached

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 6 (vigor 2026-11-01). The guarantee is deemed sufficient and legally constituted
unless the ANR refuses it on the ground of insufficiency. -/
def deemedConstituted (refusedForInsufficiency : Bool) : Bool := !refusedForInsufficiency

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 7 (vigor 2026-11-01). The guarantee takes effect on notification or, with express
ANR authorization, on a later date no later than the start of the transfer. -/
def effectiveDateOk (notification effective transferStart : Date) (laterAuthorized : Bool) : Bool :=
  decide (effective = notification) || (laterAuthorized && decide (notification ≤ effective) && decide (effective ≤ transferStart))

/-- Source: DL 102-D/2020 [anexo] art. 44 n.º 8 (vigor 2026-11-01). The ANR can call the guarantee, which must be paid within
five days of the call. -/
def liquidationDeadline (call : Date) : Date := Date.addDays call 5

/-- A well constituted guarantee covers the four cost heads. -/
theorem wellConstituted_covers (g : Guarantee) (h : wellConstituted g = true) : requiredCover g ≤ g.amount := by
  simp [wellConstituted] at h
  exact h.1.1.1.1.1.1

/-- The n.º 6 presumption can go beyond n.º 1: a guarantee below the required cover is legally constituted if the
ANR does not refuse it. This is a presumption of the text, not a defect: the ANR is the one who must refuse. -/
theorem presumption_outruns_cover (g : Guarantee) (h : g.amount < requiredCover g) :
    wellConstituted g = false ∧ deemedConstituted false = true := by
  refine ⟨?_, rfl⟩
  simp only [wellConstituted]
  have : ¬ (requiredCover g ≤ g.amount) := Int.not_le.mpr h
  simp [this]

/-- Import or transit with the proof of an earlier guarantee needs none; without the proof it does. -/
theorem import_exemption_needs_proof :
    guaranteeNeeded true true true = false ∧ guaranteeNeeded true true false = true := by decide

/-! ### Art. 45: gestão de resíduos urbanos -/

/-- The exceptions of n.º 2 a) to d). -/
structure Exceptions45 where
  publicHealthProgramme : Bool
  noCollectionEquipment : Bool
  increasesSelectiveCollection : Bool
  needsPriorTreatment : Bool

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 1 e 2 (vigor 2024-03-27). A producer of municipal waste under the responsibility of
a municipal or multimunicipal system must separate and deposit selectively, unless one of the four exceptions applies. -/
def mustSeparateAndDeposit (underSystem : Bool) (e : Exceptions45) : Bool :=
  underSystem && !(e.publicHealthProgramme || e.noCollectionEquipment || e.increasesSelectiveCollection || e.needsPriorTreatment)

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 3 e 5 b) (vigor 2024-03-27). The annual report of quantities and destination by LER code is
due by 15 January of the year following the data year. -/
def reportDeadline (dataYear : Nat) : Date := ⟨dataYear + 1, 1, 15⟩

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 3 (vigor 2024-03-27). The report is on time when submitted by the deadline. -/
def reportOnTime (dataYear : Nat) (submitted : Date) : Bool := decide (submitted ≤ reportDeadline dataYear)

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 5 (vigor 2024-03-27). A humanitarian or social collection campaign needs the
system's declaration of agreement lodged with the ANR, the annual report to the system, and registration in SIRER with
e-GAR for transport. -/
def campaignAllowed (declarationOfAgreementLodged annualReportToSystem registeredInSirerWithEGar : Bool) : Bool :=
  declarationOfAgreementLodged && annualReportToSystem && registeredInSirerWithEGar

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 7 (vigor 2024-03-27). Municipal systems have a network of selective collection points for
hazardous municipal waste by 1 January 2025. -/
def hazardousNetworkDeadline : Date := ⟨2025, 1, 1⟩

/-- Source: DL 102-D/2020 [anexo] art. 45 n.º 8 (vigor 2024-03-27). Municipal systems implement biowaste recycling at source and
selective collection by 31 December 2023. -/
def bioNetworkDeadline : Date := ⟨2023, 12, 31⟩

/-- The deadlines of art. 45 n.os 7 and 8 coincide with those of art. 36 n.º 2 for hazardous waste and biowaste. -/
theorem deadlines_agree_with_art36 :
    Fraction.hazardous.latest = some hazardousNetworkDeadline ∧ Fraction.bioWaste.latest = some bioNetworkDeadline :=
  ⟨rfl, rfl⟩

/-- Each of the four exceptions on its own removes the duty. -/
theorem exception_removes_duty (e : Exceptions45)
    (h : e.publicHealthProgramme = true ∨ e.noCollectionEquipment = true ∨ e.increasesSelectiveCollection = true ∨
      e.needsPriorTreatment = true) :
    mustSeparateAndDeposit true e = false := by
  rcases h with h | h | h | h <;> simp [mustSeparateAndDeposit, h]

/-- 15 January is on time, 16 January is late. -/
theorem report_cliff : reportOnTime 2024 ⟨2025, 1, 15⟩ = true ∧ reportOnTime 2024 ⟨2025, 1, 16⟩ = false := by decide

/-! ### Art. 59: sujeição a licenciamento -/

/-- Facts about a waste treatment activity relevant to the licensing exemptions. -/
structure Activity where
  recoveryUnderGeneralRules : Bool
  disposalByProducerOnSiteNonHazardous : Bool
  artisticOrCraftNonHazardousListed : Bool
  energyRecovery : Bool
  thermalPowerKW : Nat
  coveredByIEDChapterIV : Bool
  withinScopeOfDL39_2018 : Bool
  experimental : Bool
  followedByScientificInstitution : Bool
  experimentMonths : Nat
  negativeEffectsOrNeedsValidation : Bool

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 6 (vigor 2026-11-01). Recovery operations, and disposal of non-hazardous waste by
the producer on the production site, may be exempted when covered by the general rules. -/
def mayBeExemptByRules (a : Activity) : Bool :=
  a.recoveryUnderGeneralRules || a.disposalByProducerOnSiteNonHazardous

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 7 (vigor 2026-11-01). Exempt by law: listed artistic or craft activities with
non-hazardous waste; energy recovery below 1 MW (1000 kW), outside chapter IV of the industrial emissions regime and
outside the scope of DL 39/2018. -/
def exemptByLaw7 (a : Activity) : Bool :=
  a.artisticOrCraftNonHazardousListed ||
  (a.energyRecovery && decide (a.thermalPowerKW < 1000) && !a.coveredByIEDChapterIV && !a.withinScopeOfDL39_2018)

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 8 (vigor 2026-11-01). Experimental treatment followed by an institution of the
national scientific and technological system is exempt for at most one year (12 months). -/
def exemptExperimental8 (a : Activity) : Bool :=
  a.experimental && a.followedByScientificInstitution && decide (a.experimentMonths ≤ 12)

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 10 (vigor 2026-11-01). Whether the activity is exempt from licensing: one of the
exemptions applies and the ANR or ARR has not found negative effects or a need for validation by other entities. -/
def exempt (a : Activity) : Bool :=
  !a.negativeEffectsOrNeedsValidation && (exemptByLaw7 a || exemptExperimental8 a)

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 1 e 4 (vigor 2026-11-01). Waste treatment is licensed unless exempt. -/
def needsLicence (a : Activity) : Bool := !exempt a

/-- At exactly 1 MW energy recovery is no longer exempt under n.º 7 b). -/
theorem one_megawatt_cliff (a : Activity) (h : a.thermalPowerKW = 1000) (hn : a.artisticOrCraftNonHazardousListed = false) :
    exemptByLaw7 a = false := by
  simp [exemptByLaw7, h, hn]

/-- The n.º 10 override defeats every exemption. -/
theorem override_defeats_exemption (a : Activity) (h : a.negativeEffectsOrNeedsValidation = true) :
    needsLicence a = true := by
  simp [needsLicence, exempt, h]

/-- An experimental activity running 13 months is no longer exempt under n.º 8. -/
theorem experimental_beyond_a_year (a : Activity) (h : 12 < a.experimentMonths) : exemptExperimental8 a = false := by
  have : ¬ a.experimentMonths ≤ 12 := by omega
  simp [exemptExperimental8, this]

/-! ### Art. 61: procedimentos de licenciamento -/

/-- The two licensing procedures. -/
inductive Procedure | general | simplified
  deriving DecidableEq, Repr

/-- Facts about an installation for choosing its procedure. -/
structure Facility where
  underRJAIA : Bool
  underIndustrialEmissions : Bool
  underMajorAccidents : Bool
  soilRemediation : Bool
  energyRecoveryOutsideIEDChapterIV : Bool
  energyExemptUnderArt59n7b : Bool
  punctualOrNonProductive : Bool
  experimentalRecovery : Bool
  experimentalMonths : Nat
  extensionGranted : Bool
  nonHazardousRecovery : Bool
  organicRecovery : Bool
  agriculturalRecovery : Bool
  extractiveAreaRecoveryWithCleanExcavationMaterial : Bool

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 2 a) a c) (vigor 2026-11-01). Covered by the environmental impact, industrial emissions
or major accident regimes. -/
def inGeneralRegimes (f : Facility) : Bool := f.underRJAIA || f.underIndustrialEmissions || f.underMajorAccidents

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 3 (vigor 2026-11-01). Operations for which the simplified procedure is named: soil
remediation; energy recovery outside chapter IV of the industrial emissions regime and not exempt; punctual or non-productive
treatment; experimental recovery for at most one year, up to two with an extension; recovery of non-hazardous waste
other than organic, agricultural and extractive-area recovery with clean excavation material. -/
def inSimplifiedList (f : Facility) : Bool :=
  f.soilRemediation ||
  (f.energyRecoveryOutsideIEDChapterIV && !f.energyExemptUnderArt59n7b) ||
  f.punctualOrNonProductive ||
  (f.experimentalRecovery && (decide (f.experimentalMonths ≤ 12) || (decide (f.experimentalMonths ≤ 24) && f.extensionGranted))) ||
  (f.nonHazardousRecovery && !f.organicRecovery && !f.agriculturalRecovery && !f.extractiveAreaRecoveryWithCleanExcavationMaterial)

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 2 e 3 (vigor 2026-11-01). Procedure of one installation: general if it is in any of
the regimes of n.º 2 a) to c) (read to prevail where the simplified list also applies), or if it is in none of the
simplified categories (n.º 2 d, "todos os demais"); simplified otherwise. -/
def procedure (f : Facility) : Procedure :=
  if inGeneralRegimes f then .general else if inSimplifiedList f then .simplified else .general

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 4 (vigor 2026-11-01). Simultaneous licensing of installations covered by both
procedures always follows the general procedure. -/
def procedureOfSet (fs : List Facility) : Procedure :=
  if fs.any (fun f => procedure f == .general) then .general else .simplified

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 5 (vigor 2026-11-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Reading (A): the electronic form is filled in at least six
months before the licence expires. -/
def formOnTimeA (submitted expiry : Date) : Bool := decide (submitted ≤ mesesAntes expiry 6)

/-- A form of 31 August for a licence that ends on 28 February: the last day was 28 August. -/
example : formOnTimeA ⟨2026, 8, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 5 (vigor 2026-11-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Reading (B): the form is filled in within the last six months
before expiry. -/
def formOnTimeB (submitted expiry : Date) : Bool :=
  decide (mesesAntes expiry 6 ≤ submitted) && decide (submitted ≤ expiry)

/-- The two readings of n.º 5: a year ahead only (A) accepts, three months ahead only (B) does. On
the last day of (A), which is the first of (B), both accept: 1 July for a term on 1 January, and 28
February for one on 31 August. -/
theorem n5_readings_differ :
    formOnTimeA ⟨2026, 1, 1⟩ ⟨2027, 1, 1⟩ = true ∧ formOnTimeB ⟨2026, 1, 1⟩ ⟨2027, 1, 1⟩ = false ∧
    formOnTimeA ⟨2026, 7, 1⟩ ⟨2027, 1, 1⟩ = true ∧ formOnTimeB ⟨2026, 7, 1⟩ ⟨2027, 1, 1⟩ = true ∧
    formOnTimeA ⟨2026, 10, 1⟩ ⟨2027, 1, 1⟩ = false ∧ formOnTimeB ⟨2026, 10, 1⟩ ⟨2027, 1, 1⟩ = true ∧
    formOnTimeA ⟨2027, 2, 28⟩ ⟨2027, 8, 31⟩ = true ∧
    formOnTimeB ⟨2027, 2, 28⟩ ⟨2027, 8, 31⟩ = true := by decide

/-- A set containing any general-procedure installation is licensed under the general procedure. -/
theorem set_with_general_is_general (f : Facility) (fs : List Facility) (h : procedure f = .general) (hm : f ∈ fs) :
    procedureOfSet fs = .general := by
  unfold procedureOfSet
  have : fs.any (fun g => procedure g == .general) = true := by
    rw [List.any_eq_true]
    exact ⟨f, hm, by simp [h]⟩
  simp [this]

/-- The lists of n.º 2 and n.º 3 overlap for a single installation (a punctual treatment under the impact assessment
regime): read literally both apply. The module resolves this in favour of the general procedure, as n.º 4 does for
simultaneous installations. -/
theorem lists_overlap :
    ∃ f : Facility, inGeneralRegimes f = true ∧ inSimplifiedList f = true ∧ procedure f = .general :=
  ⟨⟨true, false, false, false, false, false, true, false, 0, false, false, false, false, false⟩, by decide, by decide, by decide⟩

/-- An experimental recovery of 25 months is never in the simplified list. -/
theorem experimental_over_two_years (f : Facility) (h : 24 < f.experimentalMonths) (hs : f.soilRemediation = false)
    (he : f.energyRecoveryOutsideIEDChapterIV = false) (hp : f.punctualOrNonProductive = false)
    (hn : f.nonHazardousRecovery = false) : inSimplifiedList f = false := by
  have h1 : ¬ f.experimentalMonths ≤ 12 := by omega
  have h2 : ¬ f.experimentalMonths ≤ 24 := by omega
  simp [inSimplifiedList, hs, he, hp, hn, h1, h2]

/-! ### Art. 64: vistorias de conformidade -/

/-- The purposes of a conformity vistoria (alínea b) is revoked). -/
inductive Purpose
  | conditionsOfLicence | complaintsAndAppeals | measuresAfterDecisions | closureMeasures | operatorRequest
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 64 n.º 3 (vigor 2024-03-27). At most three conformity vistorias may be scheduled to verify the
conditions of the exploitation licence (the other purposes are not capped). -/
def mayScheduleVistoria (p : Purpose) (previousOfConditions : Nat) : Bool :=
  decide (p ≠ .conditionsOfLicence) || decide (previousOfConditions < 3)

/-- What the licensing entity does after a vistoria. -/
inductive Measure | none | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 64 n.º 4 (vigor 2024-03-27). If the third vistoria finds conditions still unmet, the entity
takes precautionary measures: suspension if the failures can be remedied, closure otherwise. -/
def afterThirdVistoria (allConditionsMet failuresRemediable : Bool) : Measure :=
  if allConditionsMet then .none else if failuresRemediable then .suspension else .closure

/-- Source: DL 102-D/2020 [anexo] art. 64 n.º 5 (vigor 2024-03-27). The inspection report is submitted on the last day of the
vistoria or within the next five days. -/
def reportSubmittedOnTime (lastDay submitted : Date) : Bool := withinDays lastDay submitted 5

/-- There is no fourth vistoria for the conditions of the licence. -/
theorem no_fourth_vistoria : mayScheduleVistoria .conditionsOfLicence 3 = false ∧
    mayScheduleVistoria .complaintsAndAppeals 7 = true := by decide

/-- After the third vistoria a failing establishment always ends up suspended or closed. -/
theorem third_failure_never_free (r : Bool) : afterThirdVistoria false r ≠ .none := by
  cases r <;> simp [afterThirdVistoria]

/-! ### Art. 65: vistorias de reexame -/

/-- Later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 102-D/2020 [anexo] art. 65 n.º 1 (vigor 1900-01-01). The global re-examination falls due seven years after the later
of: the licence issue, the last re-examination vistoria, or a vistoria held to update the licence. -/
def reexamDue (licenceIssue : Date) (lastReexam lastUpdate : Option Date) : Date :=
  let b1 := match lastReexam with | none => licenceIssue | some d => maxDate licenceIssue d
  let b2 := match lastUpdate with | none => b1 | some d => maxDate b1 d
  addYears b2 7

/-- Source: DL 102-D/2020 [anexo] art. 65 n.º 2 (vigor 1900-01-01). The vistoria takes place at least 60 days before the licence
validity ends. -/
def vistoriaTimely (vistoria licenceExpiry : Date) : Bool := daysBefore vistoria licenceExpiry 60

/-- Source: DL 102-D/2020 [anexo] art. 65 n.º 3 (vigor 1900-01-01). The vistoria date is communicated at least 30 days ahead. -/
def noticeTimely (communicated vistoria : Date) : Bool := daysBefore communicated vistoria 30

/-- Source: DL 102-D/2020 [anexo] art. 65 n.º 6 e 7 (vigor 1900-01-01). Each late re-examination is flagged as attributable to the
operator (`true`) or not (`false`); more than one attributable failure makes the licence lapse; non-attributable ones
do not affect operation. -/
def licenceLapses (failures : List Bool) : Bool := decide (1 < (failures.filter id).length)

/-- Failures not attributable to the operator never count towards lapse. -/
theorem non_attributable_irrelevant (l : List Bool) : licenceLapses (false :: l) = licenceLapses l := by
  simp [licenceLapses, List.filter]

/-- One attributable failure does not lapse the licence; two do. -/
theorem lapse_threshold : licenceLapses [true] = false ∧ licenceLapses [true, false, true] = true := by decide

/-- If the licence validity were exactly seven years, the n.º 2 deadline (60 days before expiry) falls before the seven
years of n.º 1 have elapsed: the two paragraphs fit only when the licence term exceeds the seven-year cycle. The term
is not in this article, so this is an observation about a reading and not a finding. -/
theorem sixty_days_before_seven_years :
    vistoriaTimely ⟨2033, 1, 1⟩ (reexamDue ⟨2026, 1, 1⟩ none none) = false ∧
    vistoriaTimely ⟨2032, 10, 1⟩ (reexamDue ⟨2026, 1, 1⟩ none none) = true := by decide

/-! ### Art. 69: pedido de licenciamento de projeto -/

/-- Source: DL 102-D/2020 [anexo] art. 69 n.º 2 (vigor 1900-01-01). The licensing entity checks completeness within 20 days of
the request and may ask for complementary elements only once. -/
def completenessCheckDue (request : Date) : Date := Date.addDays request 20

/-- Source: DL 102-D/2020 [anexo] art. 69 n.º 2 (vigor 1900-01-01). A request for complementary elements is allowed only if none
was made before. -/
def mayRequestComplement (alreadyRequested : Bool) : Bool := !alreadyRequested

/-- Source: DL 102-D/2020 [anexo] art. 69 n.º 3 e 5 (vigor 1900-01-01). Outright rejection: when the non-conformity cannot be
remedied, or when requested elements are not supplied within 60 days of the notification (or are supplied deficiently
or insufficiently). `suppliedDay` is the day after notification on which they were supplied. -/
def rejectedOutright (irremediable requested : Bool) (suppliedDay : Option Nat) (sufficient : Bool) (elapsed : Nat) : Bool :=
  irremediable || (requested && (match suppliedDay with
    | some d => decide (60 < d) || !sufficient
    | none => decide (60 < elapsed)))

/-- Supplying sufficient elements on day 60 saves the request; on day 61 it is rejected. -/
theorem day_60_cliff :
    rejectedOutright false true (some 60) true 100 = false ∧ rejectedOutright false true (some 61) true 100 = true := by decide

/-! ### Art. 70: entidades públicas consultadas -/

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 2, 3 e 5 (vigor 2024-03-27). Last day (counted from receipt of the request) for the
consulted entity to give its opinion: 30 days, and if it asked once, by day 9 at the latest, for the applicant to be
invited to complete the file, the clock stops at day `r` and resumes on day `resume`. -/
def opinionDeadline (requestDay resume : Option Nat) : Nat :=
  match requestDay, resume with
  | some r, some s => 30 + (s - r)
  | some _, none => 30  -- still suspended: the extended deadline is not yet known
  | none, _ => 30

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 3 (vigor 2024-03-27). The entity may ask for omissions to be remedied once, if the
request reaches the licensing entity by day 9 of the period. -/
def completionRequestValid (alreadyAsked : Bool) (day : Nat) : Bool := !alreadyAsked && decide (day ≤ 9)

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 6 e 7 (vigor 2024-03-27). Effective sense of the opinion: if it is not issued and
notified within the period it counts as favourable; and no opinion is needed when the request already comes with a
valid, unchanged act of the same entity. -/
def effectiveOpinion (deadline : Nat) (notifiedDay : Option Nat) (favourable : Bool) : Bool :=
  match notifiedDay with
  | some d => if d ≤ deadline then favourable else true
  | none => true

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 7 (vigor 2024-03-27). No opinion is required when the request is accompanied by an
opinion, authorization or title of the same entity whose factual and legal bases are still valid and unchanged. -/
def opinionNotRequired (accompaniedBySameEntityAct stillValidAndUnchanged : Bool) : Bool :=
  accompaniedBySameEntityAct && stillValidAndUnchanged

/-- A pause can only lengthen the period, never shorten it. -/
theorem opinion_deadline_ge_30 (r s : Option Nat) : 30 ≤ opinionDeadline r s := by
  cases r <;> cases s <;> simp [opinionDeadline]

/-- Silence or lateness never turns into an unfavourable opinion. -/
theorem silence_is_favourable (deadline : Nat) (fav : Bool) :
    effectiveOpinion deadline none fav = true ∧ effectiveOpinion deadline (some (deadline + 1)) fav = true := by
  simp [effectiveOpinion]

/-- A completion request on day 10 is out of time; on day 9 it is valid. -/
theorem day_nine_cliff : completionRequestValid false 9 = true ∧ completionRequestValid false 10 = false := by decide

/-! ### Art. 71: decisão de aprovação de projeto -/

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 2 e 3 (vigor 2024-03-27). The decision is communicated within 50 days from the request,
the period being suspended for as long as the procedure waits on the applicant (complements, conference). -/
def decisionDeadlineDays (suspendedDays : Nat) : Nat := 50 + suspendedDays

/-- Grounds of refusal of the licence request. -/
structure RefusalGrounds where
  unfavourableDIAorNonConformity : Bool
  licenceAmbientalRefused : Bool
  safetyReportNotApprovedOrLocationOpinionUnfavourable : Bool
  ghgTitleRefused : Bool
  waterUseTitleRefused : Bool
  effluentPlanRefused : Bool
  airEmissionTitleRefused : Bool
  emissionLimitsCannotBeMet : Bool
  nonConformityWithRules : Bool

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 4 (vigor 2024-03-27). The licence request is refused when at least one of the nine
listed situations occurs. -/
def mustRefuse (g : RefusalGrounds) : Bool :=
  g.unfavourableDIAorNonConformity || g.licenceAmbientalRefused || g.safetyReportNotApprovedOrLocationOpinionUnfavourable ||
  g.ghgTitleRefused || g.waterUseTitleRefused || g.effluentPlanRefused || g.airEmissionTitleRefused ||
  g.emissionLimitsCannotBeMet || g.nonConformityWithRules

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 6 (vigor 2024-03-27). The communicated conditions are valid for three years from the
communication. -/
def projectDecisionValidUntil (communication : Date) : Date := addYears communication 3

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 6 (vigor 2024-03-27). The validity can be extended on request when the reason is not
attributable to the applicant. -/
def mayExtendValidity (requested attributableToApplicant : Bool) : Bool := requested && !attributableToApplicant

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 7 (vigor 2024-03-27). After the 50 days (as extended) without a decision, the applicant may
notify the entity; if it does not pronounce within eight days of receipt, a favourable decision is deemed made. -/
def tacitProjectApproval (deadlineExpired notified : Bool) (daysSinceNotificationReceived : Nat) (pronounced : Bool) : Bool :=
  deadlineExpired && notified && decide (8 < daysSinceNotificationReceived) && !pronounced

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 8 (vigor 2024-03-27). An act authorizing a waste treatment project is null unless a
favourable decision, or the tacit approval of n.º 7, was obtained first. -/
def authorizingActNull (favourableDecision tacitApproval : Bool) : Bool := !(favourableDecision || tacitApproval)

/-- Any single ground is enough to refuse. -/
theorem one_ground_suffices (g : RefusalGrounds) (h : g.waterUseTitleRefused = true) : mustRefuse g = true := by
  simp [mustRefuse, h]

/-- Without a pronouncement the tacit approval needs the ninth day after notification: on day 8 it has not arisen. -/
theorem tacit_needs_day_nine :
    tacitProjectApproval true true 8 false = false ∧ tacitProjectApproval true true 9 false = true := by decide

/-- A tacitly approved project cannot be null for lack of a decision. -/
theorem tacit_approval_not_null : authorizingActNull false true = false := by decide

/-! ### Art. 73: vistoria prévia ao início da exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 1 (vigor 1900-01-01). The vistoria must take place within 30 days of the operator's
request. -/
def vistoriaDeadline (request : Date) : Date := Date.addDays request 30

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 2 (vigor 1900-01-01). The vistoria is notified to the operator and entities at least
10 days ahead. -/
def vistoriaNoticeOk (communicated vistoria : Date) : Bool := daysBefore communicated vistoria 10

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 4 (vigor 1900-01-01). The inspection report states conformity with the rules, the
approved project and the decision conditions (a), the non-conformities to correct (b), the position on complaints (c)
and the proposed or final decision (d). -/
def reportComplete (conformityStated nonConformitiesIdentified complaintsPosition decisionProposed : Bool) : Bool :=
  conformityStated && nonConformitiesIdentified && complaintsPosition && decisionProposed

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 5 e 6 (vigor 1900-01-01). A correction period may be fixed once, when correction is
possible within a reasonable time; provisional operation may then be authorized. -/
def mayFixCorrectionPeriod (alreadyFixed correctableInReasonableTime : Bool) : Bool := !alreadyFixed && correctableInReasonableTime

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 8 (vigor 1900-01-01). The inspection report is made available on the LUA module by the
fifth day after the vistoria. -/
def reportAvailabilityDeadline (vistoria : Date) : Date := Date.addDays vistoria 5

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 9 e 11 (vigor 1900-01-01). If the vistoria is not held within 30 days of the request,
conformity with the original project is deemed; but where the installation licence was issued before final decisions
and opinions, only when the missing ones have been given favourably; never for soil remediation operations. -/
def tacitConformity (soilRemediation : Bool) (daysSinceRequest : Nat) (held : Bool) (licenceBeforeFinalDecisions missingDecisionsFavourable : Bool) : Bool :=
  !soilRemediation && !held && decide (30 < daysSinceRequest) && (!licenceBeforeFinalDecisions || missingDecisionsFavourable)

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 10 (vigor 2024-03-27). If the vistoria is not held within the 30 days for a reason not
attributable to the operator, the entity refunds at once the part of the fee that is its own revenue. -/
def feeRefundDue (daysSinceRequest : Nat) (held attributableToOperator : Bool) : Bool :=
  decide (30 < daysSinceRequest) && !held && !attributableToOperator

/-- Tacit conformity does not depend on who caused the delay, while the refund does: an operator who delays the
vistoria by his own fault still obtains the tacit conformity of n.º 9, but not the refund of n.º 10. -/
theorem tacit_ignores_fault_refund_does_not :
    tacitConformity false 31 false false false = true ∧ feeRefundDue 31 false true = false := by decide

/-- Soil remediation is never tacitly approved by this mechanism. -/
theorem remediation_excluded (d : Nat) (h b m : Bool) : tacitConformity true d h b m = false := by
  simp [tacitConformity]

/-! ### Art. 74: licença de exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 1 (vigor 1900-01-01). With a favourable report the licence is issued within 10 days of
the vistoria. -/
def licenceIssueDeadline (vistoria : Date) : Date := Date.addDays vistoria 10

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 2 e 3 (vigor 1900-01-01). After a tacit approval the entity issues a certificate of
the lapse of time, and replaces it by the licence within 30 days of the certificate. -/
def certificateReplacementDeadline (certificate : Date) : Date := Date.addDays certificate 30

/-- Grounds of refusal of the exploitation licence. -/
structure LicenceRefusal where
  nonConformityWithLaw : Bool
  nonConformityWithProjectConditions : Bool
  reportGivesItSufficientWeight : Bool
  correctionsNotMet : Bool
  licenceAmbientalRefused : Bool
  ghgTitleMissingOrRefused : Bool
  waterUseTitleMissingOrRefused : Bool
  airEmissionTitleMissingOrRefused : Bool

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 4 (vigor 1900-01-01). The licence request is refused for non-conformity with the law,
or with the project conditions when the report gives that non-conformity sufficient weight, failure to carry out the
corrections, or refusal or absence of the environmental licence and of the greenhouse gas, water use and air emission
titles. -/
def licenceRefused (r : LicenceRefusal) : Bool :=
  r.nonConformityWithLaw || (r.nonConformityWithProjectConditions && r.reportGivesItSufficientWeight) || r.correctionsNotMet ||
  r.licenceAmbientalRefused || r.ghgTitleMissingOrRefused || r.waterUseTitleMissingOrRefused || r.airEmissionTitleMissingOrRefused

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 6 (vigor 1900-01-01). The operator may begin operating once it holds the licence or a
tacit approval, after notifying the entity at least five days ahead. -/
def mayStartOperating (hasLicenceOrTacit : Bool) (notice start : Date) : Bool := hasLicenceOrTacit && daysBefore notice start 5

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 7 (vigor 1900-01-01). Without a decision within the periods of n.os 1 and 3 the applicant
may notify the entity; silence for eight days after receipt amounts to issuing the licence. -/
def tacitLicence (deadlineExpired notified : Bool) (daysSinceNotificationReceived : Nat) (pronounced : Bool) : Bool :=
  deadlineExpired && notified && decide (8 < daysSinceNotificationReceived) && !pronounced

/-- A project-condition mismatch that the report does not weigh heavily is not a ground of refusal. -/
theorem light_mismatch_not_refused (r : LicenceRefusal) (h1 : r.nonConformityWithLaw = false) (h2 : r.reportGivesItSufficientWeight = false)
    (h3 : r.correctionsNotMet = false) (h4 : r.licenceAmbientalRefused = false) (h5 : r.ghgTitleMissingOrRefused = false)
    (h6 : r.waterUseTitleMissingOrRefused = false) (h7 : r.airEmissionTitleMissingOrRefused = false) :
    licenceRefused r = false := by
  simp [licenceRefused, h1, h2, h3, h4, h5, h6, h7]

/-- Both tacit mechanisms (art. 71 n.º 7 and art. 74 n.º 7) use the same eight-day rule. -/
theorem same_tacit_rule (a b : Bool) (n : Nat) (p : Bool) : tacitLicence a b n p = tacitProjectApproval a b n p := rfl

/-! ### Art. 75: procedimento de licenciamento simplificado -/

/-- Documents of the simplified licensing request. -/
structure SimplifiedFile where
  luaForm : Bool
  responsibilityDeclaration : Bool
  pressureEquipmentAuthorizationApplicable : Bool
  pressureEquipmentAuthorization : Bool
  urbanOperationInvolved : Bool
  useLicenceOrTacitCertificate : Bool
  liabilityInsurancePolicy : Bool

/-- Source: DL 102-D/2020 [anexo] art. 75 n.º 1 (vigor 2026-11-01). The request is complete with the LUA form (a), the declaration of
responsibility (c), the pressure equipment or other authorization where applicable (d), the use licence or tacit
certificate where an urban operation is involved (e) and the liability insurance policy (f). -/
def fileComplete (s : SimplifiedFile) : Bool :=
  s.luaForm && s.responsibilityDeclaration && (!s.pressureEquipmentAuthorizationApplicable || s.pressureEquipmentAuthorization) &&
  (!s.urbanOperationInvolved || s.useLicenceOrTacitCertificate) && s.liabilityInsurancePolicy

/-- Source: DL 102-D/2020 [anexo] art. 75 n.º 3 (vigor 2026-11-01). The entity checks completeness within 20 days of receipt. -/
def simplifiedCheckDue (receipt : Date) : Date := Date.addDays receipt 20

/-- Source: DL 102-D/2020 [anexo] art. 75 n.º 4 (vigor 2026-11-01). If the operator does not supply the requested elements within 60
days the procedure is extinguished. -/
def procedureExtinguished (requested : Bool) (suppliedDay : Option Nat) (elapsed : Nat) : Bool :=
  requested && (match suppliedDay with
    | some d => decide (60 < d)
    | none => decide (60 < elapsed))

/-- Same facts, different outcome: a timely but deficient answer gets the request rejected under the general
procedure (art. 69 n.º 5) but does not extinguish the simplified procedure (art. 75 n.º 4). -/
theorem deficient_answer_regimes_differ :
    rejectedOutright false true (some 30) false 100 = true ∧ procedureExtinguished true (some 30) 100 = false := by decide

/-! ### Art. 77: operação de remediação de solos -/

/-- Source: DL 102-D/2020 [anexo] art. 77 n.º 1 e 6 (vigor 2024-03-27). The request for simplified licensing of soil remediation is
accompanied by identification data, contamination assessment with risk analysis and remediation objectives, and a detailed
description with timetable and monitoring plan; the requirements do not apply to environmental damage cases. -/
def remediationRequestComplete (environmentalDamageCase identification assessment description : Bool) : Bool :=
  environmentalDamageCase || (identification && assessment && description)

/-- Source: DL 102-D/2020 [anexo] art. 77 n.º 2 e 3 (vigor 2024-03-27). The ARR may consult other public entities, which have 15 days;
the operation needs a licence and at least one conformity vistoria. -/
def consultationDeadline (request : Date) : Date := Date.addDays request 15

/-- Source: DL 102-D/2020 [anexo] art. 77 n.º 3 (vigor 2024-03-27). A remediation licence is complete only if at least one conformity
vistoria was held. -/
def remediationLicenceComplete (conformityVistorias : Nat) : Bool := decide (1 ≤ conformityVistorias)

/-- Environmental damage cases are outside the document requirements. -/
theorem damage_case_exempt (a b c : Bool) : remediationRequestComplete true a b c = true := by simp [remediationRequestComplete]

/-! ### Art. 79: alteração do estabelecimento ou instalação -/

/-- Kind of change to a licensed installation. -/
inductive ChangeKind | substantial | communication | nonSubstantialWithUrbanWorks | other
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 1 (vigor 2026-11-01). Area or annual quantity exceeding the value at licence issue by more
than 30 % (strictly), cumulatively with earlier changes. Compares `10 * current > 13 * original`. -/
def exceeds30 (original current : Nat) : Bool := decide (13 * original < 10 * current)

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 1 a) a d) (vigor 2026-11-01). A change is substantial if it introduces or modifies a
treatment or recovery or disposal process (a), brings waste with new LER codes needing a different process (b), or the
cumulative area (c) or yearly quantity (d) exceeds the licence value by more than 30 %. -/
def substantial (newProcess newLerNeedingProcessChange : Bool) (area0 area quantity0 quantity : Nat) : Bool :=
  newProcess || newLerNeedingProcessChange || exceeds30 area0 area || exceeds30 quantity0 quantity

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 5 e 6 (vigor 2026-11-01). Changes below the thresholds: new LER codes without process
change, an area increase without urban operations, or a quantity increase are communicated on the LUA module with a
declaration of responsibility; a non-substantial change with urban operations is presented with the works authorizations. -/
def classifyChange (newProcess newLerNeedingProcessChange newLerCodes urbanOperations : Bool) (area0 area quantity0 quantity : Nat) : ChangeKind :=
  if substantial newProcess newLerNeedingProcessChange area0 area quantity0 quantity then .substantial
  else if urbanOperations then .nonSubstantialWithUrbanWorks
  else if newLerCodes || decide (area0 < area) || decide (quantity0 < quantity) then .communication
  else .other

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 5 (vigor 2026-11-01). The entity records the communicated change in the TUA within 10 days. -/
def annotationDeadline (communicated : Date) : Date := Date.addDays communicated 10

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 6 (vigor 2026-11-01). For a non-substantial change with urban operations the description and
works authorizations are presented at least 10 days before the start. -/
def urbanChangeNoticeOk (presented start : Date) : Bool := daysBefore presented start 10

/-- Exactly 30 % more is not substantial; one more unit is. -/
theorem thirty_percent_cliff : exceeds30 100 130 = false ∧ exceeds30 100 131 = true := by decide

/-- Two successive 20 % increases are each below the threshold but, accumulated against the area at licence issue, the
second one is substantial (144 against 100). -/
theorem cumulative_effect :
    exceeds30 100 120 = false ∧ exceeds30 100 144 = true := by decide

/-- A change that exceeds the area threshold is substantial whatever else is true. -/
theorem area_over_30_is_substantial (a b c : Bool) (a0 a1 q0 q1 : Nat) (h : exceeds30 a0 a1 = true) :
    classifyChange a b c true a0 a1 q0 q1 = .substantial := by
  simp [classifyChange, substantial, h]

/-! ### Art. 80: transmissão da licença de exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 4 (vigor 1900-01-01). The transfer is refused when an element of n.os 2 or 3 is missing or a
ground of refusal of a licensing request applies to the transferee. -/
def transferRefused (elementMissing refusalGroundAppliesToTransferee : Bool) : Bool := elementMissing || refusalGroundAppliesToTransferee

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 5 (vigor 1900-01-01). The entity decides within 15 days; no decision means tacit approval. -/
def transferTacitlyApproved (decided : Bool) (daysSinceRequest : Nat) : Bool := !decided && decide (15 < daysSinceRequest)

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The licence passes to a transferee who carries out the treatment as
licensed, who is subrogated in rights and duties for the rest of the term. -/
def transferPermitted (transfereeActsAsLicensed : Bool) (refused : Bool) : Bool := transfereeActsAsLicensed && !refused

/-- Silence after 15 days approves the transfer even if an element is missing: the refusal of n.º 4 must come in time. -/
theorem silence_beats_missing_elements :
    transferTacitlyApproved false 16 = true ∧ transferRefused true false = true := by decide

/-! ### Art. 82: suspensão e cessação da atividade -/

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 1 (vigor 2024-03-27). Suspension and restart are communicated within five days. -/
def suspensionReportDeadline (event : Date) : Date := Date.addDays event 5

/-- Consequence of a period of inactivity. -/
inductive InactivityEffect | nothing | conformityVistoriaBeforeRestart | licenceLapses
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 2, 3 e 11 (vigor 2024-03-27). Inactivity of more than one year and less than three requires a
conformity vistoria before restarting; three years or more makes the licence lapse, unless obligations of the operator
subsist after closure. -/
def inactivityEffect (start restart : Date) (obligationsSubsist : Bool) : InactivityEffect :=
  if addYears start 3 ≤ restart then (if obligationsSubsist then .nothing else .licenceLapses)
  else if addYears start 1 < restart then .conformityVistoriaBeforeRestart
  else .nothing

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 5 e 6 (vigor 2024-03-27). On a renunciation request the entity may ask for information
within 30 days and decides within 90 days. -/
def renunciationInfoDeadline (request : Date) : Date := Date.addDays request 30

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 6 e 7 (vigor 2024-03-27). Silence after 90 days approves the renunciation, unless the
period is suspended for failure to comply with conditions imposed after a vistoria. -/
def renunciationTacit (decided suspendedForNonCompliance : Bool) (daysSinceRequest : Nat) : Bool :=
  !decided && !suspendedForNonCompliance && decide (90 < daysSinceRequest)

/-- A month has at most 31 days. -/
theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Exactly one year of inactivity requires nothing. -/
theorem one_year_needs_nothing (s : Date) (o : Bool) :
    inactivityEffect s (addYears s 1) o = .nothing := by
  have h1 : ¬ (addYears s 3 ≤ addYears s 1) := by
    have := daysInMonth_le (s.y + 3) s.m
    have := daysInMonth_le (s.y + 1) s.m
    have := Nat.min_le_right s.d (Date.daysInMonth (s.y + 3) s.m)
    have := Nat.min_le_left s.d (Date.daysInMonth (s.y + 1) s.m)
    show ¬ ((addYears s 3).key ≤ (addYears s 1).key)
    simp only [addYears, Date.key]
    omega
  have h2 : ¬ (addYears s 1 < addYears s 1) := Nat.lt_irrefl _
  simp only [inactivityEffect, h1, h2]
  simp

/-- Concrete cliffs: one year and a day needs a vistoria, three years lapses the licence, unless obligations subsist. -/
theorem inactivity_examples :
    inactivityEffect ⟨2024, 1, 1⟩ ⟨2025, 1, 2⟩ false = .conformityVistoriaBeforeRestart ∧
    inactivityEffect ⟨2024, 1, 1⟩ ⟨2027, 1, 1⟩ false = .licenceLapses ∧
    inactivityEffect ⟨2024, 1, 1⟩ ⟨2027, 1, 1⟩ true = .nothing ∧
    inactivityEffect ⟨2024, 1, 1⟩ ⟨2026, 12, 31⟩ false = .conformityVistoriaBeforeRestart := by decide

/-! ### Art. 85: outros regimes jurídicos de licenciamento -/

/-- Source: DL 102-D/2020 [anexo] art. 85 a) (vigor 1900-01-01). The project approval decision or binding opinion is valid for three
years from issue, extendable by equal periods when the delay is not attributable to the proponent. -/
def validityUnderOtherRegimes (issue : Date) (extensions : Nat) : Date := addYears issue (3 * (1 + extensions))

/-- Source: DL 102-D/2020 [anexo] art. 85 c) (vigor 1900-01-01). Where the other licensing regime says nothing on the prior vistoria, the
applicant requests it at least 30 days before the planned start of operation. -/
def vistoriaRequestOk (regimeHasOwnRule : Bool) (request plannedStart : Date) : Bool :=
  regimeHasOwnRule || daysBefore request plannedStart 30

/-- The validity of art. 85 a) matches art. 71 n.º 6 for the first period. -/
theorem validity_agrees_with_art71 (d : Date) : validityUnderOtherRegimes d 0 = projectDecisionValidUntil d := by
  simp [validityUnderOtherRegimes, projectDecisionValidUntil]

/-! ### Art. 86-A: licenciamento de produção de energia -/

/-- Source: DL 102-D/2020 [anexo] art. 86-A n.º 2 (vigor 2026-11-01). The binding opinion is given on the LUA platform within 40 days or the
procedure goes on and is decided without it. -/
def bindingOpinionDeadline (request : Date) : Date := Date.addDays request 40

/-- Source: DL 102-D/2020 [anexo] art. 86-A n.º 1 e 2 (vigor 2026-11-01). Energy-sector titles suffice for the energy recovery of waste (outside the
excluded regime) once the binding opinion has been issued or the 40 days have passed without it (read so, because n.º 2
lets the procedure continue). -/
def energyTitlesSuffice (titlesIssued opinionIssued : Bool) (daysSinceRequest : Nat) (excludedRegime : Bool) : Bool :=
  titlesIssued && (opinionIssued || decide (40 < daysSinceRequest)) && !excludedRegime

/-- The 40th day still waits for the opinion, the 41st does not. -/
theorem day_forty_cliff :
    energyTitlesSuffice true false 40 false = false ∧ energyTitlesSuffice true false 41 false = true := by decide

end Law.Acts.DL_102_D_2020.P002
