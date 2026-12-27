import Law.Common
import Law.Prazos.Auxiliares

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
* The diploma has no counting rule of its own. The periods of the licensing procedure are in
  working days (CPA, art. 87 b), c), f): `Law.Prazos.fimDiasUteis`), and an act is on time up to
  the last one. The other reading of «no prazo de N dias» is calendar days.
* The payment of art. 44 n.º 8, the report of art. 45 n.os 3 and 5 b) and the communication of art.
  82 n.º 1 are in calendar days, and the end passes from a Sunday or holiday to the next working
  day (Código Civil, arts. 279 e) and 296). The other reading of art. 82 n.º 1 counts working days,
  because it is made to the licensing entity: from 2 March 2026, the 9th instead of the 7th.
* Notices given ahead (art. 65 n.os 2 and 3, art. 73 n.º 2, art. 74 n.º 6, art. 79 n.º 6, art. 85
  c)) are in calendar days and do not pass; the other reading counts working days.
* Durations and validities (art. 65 n.º 1, art. 71 n.º 6, art. 82, art. 85 a)) do not pass.
* The calendar has the national holidays only, not the regional or municipal ones.
* Silence and failures count only after the last day. An opinion, decision or vistoria dated after
  `today` does not exist yet, and a late one does not undo what the silence produced.
* Tacit approvals follow the diploma: silence up to the last day. The CPA reading, under which a
  notification sent on the next working day is still in time (art. 130 n.º 2), is the other one.
* Suspensions: the day the request that suspends a period is received does not count (art. 70
  n.º 5, «suspende-se na data em que é recebida»), nor does the day the answer arrives. For art. 71
  n.º 3 the input is the number of working days pending on the applicant, counted the same way.
* Months and years use `Law.Prazos.addMonths` (day clamped to the end of a shorter month).
* Facts that the statute leaves to the authority or to an outside act (a risk of negative effects, a reasonable
  correction period, an annex formula, the conditions of art. 62 n.º 1 as grounds) are Bool inputs.
* Art. 36 n.º 2: "até <data>" is read as: the municipality is compliant when the fraction is
  operational by that day or when that day has not yet passed; there is no deadline for the
  unlisted fractions.
* Art. 36 n.º 2 and art. 45 n.os 7 and 8: the dates are when a service that goes on must be
  running, not a day for one act, so they do not pass, like an entry into force. The other reading
  passes 31 December 2023 to 2 January 2024, and 1 January 2025 to 2 January 2025.
* Art. 42 d): «nos termos definidos na alínea anterior» includes the three months aboard of alínea
  c). The other reading takes only the identification, seal and authentication.
* Art. 43 n.º 2: «concordância desta entidade» is read as that of the Autoridade Marítima Nacional,
  the last one named; the binding opinion has no rule on silence.
* Art. 59 n.º 6: both alíneas need general rules approved under art. 66 that cover the operation
  (an input).
* Art. 36 n.º 11: when the ANR sets no maximum contaminant percentage, any percentage is accepted (no limit exists).
* Art. 44 n.º 3: the amount is fixed by the formula in annex VII which is not part of the batch text; the module only
  requires the guarantee to cover the sum of the four cost heads of n.º 1, and keeps the n.º 6 presumption separately.
* Art. 61 n.º 3 d): the qualifier "com solos e rochas não contaminados, provenientes de obras de escavação ..." is read
  as qualifying the last excluded item (recuperação de áreas de atividade extrativa), not the whole recovery.
  «Sem licenciamento ou autorização» is read as qualifying the area: only the recovery of an area
  without either leaves the simplified list. The other reading ties it to the recovery operation.
* Art. 61 n.º 5: "no prazo de seis meses antes do término" has two readings, given as two predicates:
  (A) at least six months before expiry, (B) within the last six months before expiry.
* Art. 64 n.º 3: the cap of three conformity vistorias is read as applying to the purpose of alínea a) only.
* Art. 73 n.º 2: the ten-day advance is read as the notice of the vistoria to operator and entities.
* Art. 73 n.º 11: art. 73 does not apply to soil remediation (an input of n.os 1, 9 and 10).
* Art. 75 n.º 4: the 60 days run from the notification of the request, as in art. 69 n.º 5.
* Art. 79 n.º 5: the "abaixo dos limiares" qualifier is read as applying to both the area (c) and the quantity (d) increases.
* Art. 79 n.º 5: «a sua eliminação» is read as the removal of LER codes; the other reading is the
  disposal of the waste with new codes.
* Art. 79 n.º 6: «no prazo de 10 dias antes do seu início» is read as at least ten days before (as
  reading (A) of art. 61 n.º 5); the other reading is within the ten days before.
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
Art. 71 n.º 5 (the project decision may precede the LA, TURH and TEGEE decisions or a binding
opinion, and the licence then waits for them) and art. 79 n.º 4 (a change of the environmental
officer is communicated before the officer starts) state an order of acts, with no period or amount;
art. 79 n.º 7 sends the vistoria of a changed installation to art. 73. None of the three is
modelled.
The suspension of art. 82 n.º 7 once lifted is not modelled.
-/

namespace Law.Acts.DL_102_D_2020.P002

open Law
open Law.Prazos (addMonths mesesAntes passaFim calendario emFalta fimDoPrazo fimDiasUteis
  uteisEntre)

/-! ### Date helpers (not statute text) -/

/-- `a` is at least `n` days before `b`. -/
def daysBefore (a b : Date) (n : Nat) : Bool := decide (Date.addDays a n ≤ b)

/-- An act dated after the last day counts, for the failure, as no act. -/
theorem emFalta_of_late (limit today day : Date) (h : limit < day) :
    emFalta limit today (some day) = emFalta limit today none := by
  have : ¬ day ≤ limit := Nat.not_le.mpr h
  simp [emFalta, this]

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

/-- Source: DL 102-D/2020 [anexo] art. 42 c) e d) (vigor 1900-01-01). Samples kept aboard at least
three months, identified, sealed and authenticated. -/
def samplesKept (t : SeaTransfer) : Bool :=
  decide (3 ≤ t.monthsSamplesKeptOnBoard) && t.samplesIdentifiedSealedAuthenticated

/-- Source: DL 102-D/2020 [anexo] art. 42 (vigor 1900-01-01). The ship's log records entries, exits and delivery dates (a),
the cargo plan records location, type, packaging and quantity (b), bulk cargo samples are kept aboard at least three
months, identified, sealed and authenticated (c), and spills of packaged waste lead to sealed samples and a written record (d). -/
def seaCompliant (t : SeaTransfer) : Bool :=
  t.logEntriesRecorded && t.cargoPlanRecorded && (!t.bulk || samplesKept t) &&
  (!t.packagedSpillDamage || (t.spillSamplesTaken && samplesKept t && t.spillWrittenRecord))

/-- A compliant bulk transfer kept samples for at least three months. -/
theorem sea_bulk_needs_three_months (t : SeaTransfer) (h : seaCompliant t = true) (hb : t.bulk = true) :
    3 ≤ t.monthsSamplesKeptOnBoard := by
  simp [seaCompliant, samplesKept, hb] at h
  exact h.1.2.1

/-- A spill of packaged waste whose sealed samples did not stay aboard three months. -/
example : seaCompliant ⟨true, true, false, 0, true, true, true, true⟩ = false ∧
    seaCompliant ⟨true, true, false, 3, true, true, true, true⟩ = true := by decide

/-! ### Art. 43: transferências a partir de portos portugueses -/

/-- Source: DL 102-D/2020 [anexo] art. 43 n.º 1 e 2 (vigor 1900-01-01). The ANR authorizes a transfer for disposal at sea from
a Portuguese port only if it previously licensed the operation and the binding opinion of the maritime resources
directorate (DGRM) is favourable; the opinion of the maritime authority is non-binding. -/
def mayAuthorizeAtSea (licensedBeforehand dgrmFavourable : Bool) : Bool := licensedBeforehand && dgrmFavourable

/-- Source: DL 102-D/2020 [anexo] art. 43 n.º 2 (vigor 1900-01-01). The sense of an opinion on
`today` when silence after the last day `limit` counts as favourable; none without an opinion while
the period runs or is suspended (`limit` unknown). -/
def opinionByDay (limit : Option Date) (today : Date) (opinion : Option (Date × Bool)) :
    Option Bool :=
  if limit.any (fun last => emFalta last today (opinion.map Prod.fst)) then some true
  else (opinion.filter fun answer => decide (answer.1 ≤ today)).map Prod.snd

/-- Source: DL 102-D/2020 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Position of the Autoridade
Marítima Nacional, asked on `request`, as known on `today`: 10 working days to answer. -/
def amnPosition (request today : Date) (answer : Option (Date × Bool)) : Option Bool :=
  opinionByDay (some (fimDiasUteis request 10)) today answer

/-- An unfavourable non-binding opinion of the maritime authority does not stop the authorization. -/
theorem amn_not_binding (dgrm : Bool) : mayAuthorizeAtSea true dgrm = dgrm := by
  simp [mayAuthorizeAtSea]

/-- Nothing follows from silence until the last day has passed. -/
theorem no_silence_before_end (limit today : Date) (h : ¬ limit < today) :
    opinionByDay (some limit) today none = none := by
  simp [opinionByDay, emFalta, h, Option.filter]

/-- Silence or a late opinion counts as favourable once the last day has passed. -/
theorem silence_is_favourable (limit today : Date) (opinion : Option (Date × Bool))
    (hend : limit < today) (hlate : ∀ answer ∈ opinion, limit < answer.1) :
    opinionByDay (some limit) today opinion = some true := by
  cases opinion with
  | none => simp [opinionByDay, emFalta, hend]
  | some answer =>
    have : ¬ answer.1 ≤ limit := Nat.not_le.mpr (hlate answer rfl)
    simp [opinionByDay, emFalta, hend, this]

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
def liquidationDeadline (call : Date) : Date := fimDoPrazo call 5

/-- A call of 6 January 2026: the fifth day is Sunday the 11th. -/
example : liquidationDeadline ⟨2026, 1, 6⟩ = ⟨2026, 1, 12⟩ := by decide +kernel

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
def reportDeadline (dataYear : Nat) : Date := passaFim ⟨dataYear + 1, 1, 15⟩

/-- 15 January 2023 is a Sunday. -/
example : reportDeadline 2022 = ⟨2023, 1, 16⟩ := by decide +kernel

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
theorem report_cliff : reportOnTime 2024 ⟨2025, 1, 15⟩ = true ∧
    reportOnTime 2024 ⟨2025, 1, 16⟩ = false := by decide +kernel

/-! ### Art. 59: sujeição a licenciamento -/

/-- Facts about a waste treatment activity relevant to the licensing exemptions. -/
structure Activity where
  recovery : Bool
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
  /-- General rules approved under art. 66 provide for this operation. -/
  coveredByGeneralRules : Bool

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 6 (vigor 2026-11-01). Recovery, and disposal of
non-hazardous waste by its producer on the production site, are exempt when general rules approved
under art. 66 provide for it. -/
def exemptByRules6 (a : Activity) : Bool :=
  (a.recovery || a.disposalByProducerOnSiteNonHazardous) && a.coveredByGeneralRules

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
  !a.negativeEffectsOrNeedsValidation &&
    (exemptByRules6 a || exemptByLaw7 a || exemptExperimental8 a)

/-- Source: DL 102-D/2020 [anexo] art. 59 n.º 1 e 4 (vigor 2026-11-01). Waste treatment is licensed unless exempt. -/
def needsLicence (a : Activity) : Bool := !exempt a

/-- Recovery and on-site disposal are exempt only with approved general rules. -/
example :
    let plain : Activity :=
      ⟨false, false, false, false, 0, false, false, false, false, 0, false, false⟩
    needsLicence { plain with recovery := true, coveredByGeneralRules := true } = false ∧
    needsLicence { plain with recovery := true } = true ∧
    needsLicence { plain with disposalByProducerOnSiteNonHazardous := true } = true := by decide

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
  extractiveAreaLicensedOrAuthorised : Bool

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 2 a) a c) (vigor 2026-11-01). Covered by the environmental impact, industrial emissions
or major accident regimes. -/
def inGeneralRegimes (f : Facility) : Bool := f.underRJAIA || f.underIndustrialEmissions || f.underMajorAccidents

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 3 (vigor 2026-11-01). Operations named for the
simplified procedure: soil remediation; energy recovery outside chapter IV and not exempt; punctual
or non-productive treatment; experimental recovery up to one year, two if extended; non-hazardous
recovery, but not organic, agricultural or of an unlicensed extractive area with clean soils. -/
def inSimplifiedList (f : Facility) : Bool :=
  f.soilRemediation ||
  (f.energyRecoveryOutsideIEDChapterIV && !f.energyExemptUnderArt59n7b) ||
  f.punctualOrNonProductive ||
  (f.experimentalRecovery && (decide (f.experimentalMonths ≤ 12) || (decide (f.experimentalMonths ≤ 24) && f.extensionGranted))) ||
  (f.nonHazardousRecovery && !f.organicRecovery && !f.agriculturalRecovery &&
    !(f.extractiveAreaRecoveryWithCleanExcavationMaterial && !f.extractiveAreaLicensedOrAuthorised))

/-- Source: DL 102-D/2020 [anexo] art. 61 n.º 2 e 3 (vigor 2026-11-01). Procedure of one installation: general if it is in any of
the regimes of n.º 2 a) to c) (read to prevail where the simplified list also applies), or if it is in none of the
simplified categories (n.º 2 d, "todos os demais"); simplified otherwise. -/
def procedure (f : Facility) : Procedure :=
  if inGeneralRegimes f then .general else if inSimplifiedList f then .simplified else .general

/-- With a licence or authorisation, the extractive-area recovery stays in the simplified list. -/
example :
    let area : Facility := ⟨false, false, false, false, false, false, false, false, 0, false,
      true, false, false, true, false⟩
    procedure area = .general ∧
    procedure { area with extractiveAreaLicensedOrAuthorised := true } = .simplified := by decide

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
  ⟨⟨true, false, false, false, false, false, true, false, 0, false, false, false, false, false,
      false⟩,
    by decide, by decide, by decide⟩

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
vistoria or within the next five working days. -/
def reportSubmittedOnTime (lastDay submitted : Date) : Bool :=
  decide (submitted ≤ fimDiasUteis lastDay 5)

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
  addMonths b2 84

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
def completenessCheckDue (request : Date) : Date := fimDiasUteis request 20

/-- Source: DL 102-D/2020 [anexo] art. 69 n.º 2 (vigor 1900-01-01). A request for complementary elements is allowed only if none
was made before. -/
def mayRequestComplement (alreadyRequested : Bool) : Bool := !alreadyRequested

/-- Source: DL 102-D/2020 [anexo] art. 69 n.º 3 e 5 (vigor 1900-01-01). Outright rejection, as known
on `today`: the non-conformity cannot be remedied, or the elements notified on `notified` are
missing after 60 working days, or were supplied deficiently. -/
def rejectedOutright (irremediable sufficient : Bool) (today : Date)
    (notified supplied : Option Date) : Bool :=
  irremediable || (notified.filter fun sent => decide (sent ≤ today)).any fun sent =>
    emFalta (fimDiasUteis sent 60) today supplied ||
      (!sufficient && supplied.any fun day => decide (day ≤ today))

/-- Notified on 2 March 2026, the 60th working day is 27 May: sufficient elements supplied then save
the request, and on the next day it is rejected. -/
theorem day_60_cliff :
    rejectedOutright false true ⟨2026, 6, 1⟩ (some ⟨2026, 3, 2⟩) (some ⟨2026, 5, 27⟩) = false ∧
    rejectedOutright false true ⟨2026, 6, 1⟩ (some ⟨2026, 3, 2⟩) (some ⟨2026, 5, 28⟩) = true := by
  decide +kernel

/-! ### Art. 70: entidades públicas consultadas -/

/-- The request of n.º 3: the day the licensing entity receives it, and the day the consulted entity
receives the elements asked for, or the refusal. -/
structure Clarification where
  requestedOn : Date
  resumedOn : Option Date

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 3 (vigor 2024-03-27). The entity may ask for omissions
to be remedied once, if the request reaches the licensing entity by the ninth day of the period. -/
def completionRequestValid (receipt : Date) (alreadyAsked : Bool) (requestedOn : Date) : Bool :=
  !alreadyAsked && decide (requestedOn ≤ fimDiasUteis receipt 9)

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 2, 3 e 5 (vigor 2024-03-27). Last day for the opinion,
30 working days after `receipt`, as known on `today`: none while a valid request suspends it. -/
def opinionDeadline (receipt today : Date) (request : Option Clarification) : Option Date :=
  match request.filter fun ask => decide (ask.requestedOn ≤ today) &&
      completionRequestValid receipt false ask.requestedOn with
  | none => some (fimDiasUteis receipt 30)
  | some ask =>
    (ask.resumedOn.filter fun back => decide (back ≤ today)).map fun back =>
      fimDiasUteis back (30 - uteisEntre calendario.biz receipt.toDays (ask.requestedOn.toDays - 1))

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 6 (vigor 2024-03-27). Sense of the opinion on `today`:
if it is not notified to the licensing entity within the period it counts as favourable. -/
def effectiveOpinion (receipt today : Date) (request : Option Clarification)
    (notified : Option (Date × Bool)) : Option Bool :=
  opinionByDay (opinionDeadline receipt today request) today notified

/-- Source: DL 102-D/2020 [anexo] art. 70 n.º 7 (vigor 2024-03-27). No opinion is required when the request is accompanied by an
opinion, authorization or title of the same entity whose factual and legal bases are still valid and unchanged. -/
def opinionNotRequired (accompaniedBySameEntityAct stillValidAndUnchanged : Bool) : Bool :=
  accompaniedBySameEntityAct && stillValidAndUnchanged

/-- A request received after the ninth day suspends nothing. -/
theorem late_request_suspends_nothing (receipt today : Date) (ask : Clarification)
    (h : fimDiasUteis receipt 9 < ask.requestedOn) :
    opinionDeadline receipt today (some ask) = some (fimDiasUteis receipt 30) := by
  have invalid : completionRequestValid receipt false ask.requestedOn = false := by
    have late : ¬ ask.requestedOn ≤ fimDiasUteis receipt 9 := Nat.not_le.mpr h
    unfold completionRequestValid
    rw [decide_eq_false late]
    rfl
  unfold opinionDeadline
  simp [Option.filter, invalid]

/-- From Monday, 2 March 2026, the ninth working day is 13 March: a request received then is valid,
and one on Monday the 16th is not. -/
theorem day_nine_cliff :
    completionRequestValid ⟨2026, 3, 2⟩ false ⟨2026, 3, 13⟩ = true ∧
    completionRequestValid ⟨2026, 3, 2⟩ false ⟨2026, 3, 16⟩ = false := by decide +kernel

/-- The 30th working day after 2 March 2026 is 14 April. A request of 13 March leaves 22 days when
the elements arrive on 4 May, and until then there is no opinion. -/
example :
    let ask : Clarification := ⟨⟨2026, 3, 13⟩, some ⟨2026, 5, 4⟩⟩
    opinionDeadline ⟨2026, 3, 2⟩ ⟨2026, 5, 4⟩ (some ask) = some ⟨2026, 6, 3⟩ ∧
    effectiveOpinion ⟨2026, 3, 2⟩ ⟨2026, 5, 3⟩ (some ask) none = none ∧
    effectiveOpinion ⟨2026, 3, 2⟩ ⟨2026, 3, 3⟩ none none = none ∧
    effectiveOpinion ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ none none = some true := by decide +kernel

/-! ### Art. 71: decisão de aprovação de projeto -/

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 2 e 3 (vigor 2024-03-27). Last day to communicate the
decision: 50 working days from the request, plus the `suspendedDays`, the working days within the
period on which the procedure waited on the applicant. -/
def decisionDeadline (request : Date) (suspendedDays : Nat) : Date :=
  fimDiasUteis request (50 + suspendedDays)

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
def projectDecisionValidUntil (communication : Date) : Date := addMonths communication 36

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 6 (vigor 2024-03-27). The validity can be extended on request when the reason is not
attributable to the applicant. -/
def mayExtendValidity (requested attributableToApplicant : Bool) : Bool := requested && !attributableToApplicant

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 7 (vigor 2024-03-27). With no decision by `limit`, the
applicant may then notify the entity; if it has not pronounced by the eighth working day after
receipt (`notified`), a favourable decision is deemed made. -/
def tacitProjectApproval (limit today : Date) (notified decision : Option Date) : Bool :=
  notified.any fun notice =>
    decide (limit < notice) && emFalta (fimDiasUteis notice 8) today decision

/-- Source: DL 102-D/2020 [anexo] art. 71 n.º 8 (vigor 2024-03-27). An act authorizing a waste treatment project is null unless a
favourable decision, or the tacit approval of n.º 7, was obtained first. -/
def authorizingActNull (favourableDecision tacitApproval : Bool) : Bool := !(favourableDecision || tacitApproval)

/-- Any single ground is enough to refuse. -/
theorem one_ground_suffices (g : RefusalGrounds) (h : g.waterUseTitleRefused = true) : mustRefuse g = true := by
  simp [mustRefuse, h]

/-- Notified on 2 March 2026, after the last day of n.º 2: the eighth working day is 12 March, and
the approval arises on the 13th. -/
theorem tacit_needs_day_nine :
    tacitProjectApproval ⟨2026, 2, 27⟩ ⟨2026, 3, 12⟩ (some ⟨2026, 3, 2⟩) none = false ∧
    tacitProjectApproval ⟨2026, 2, 27⟩ ⟨2026, 3, 13⟩ (some ⟨2026, 3, 2⟩) none = true := by
  decide +kernel

/-- A decision given after the eighth day does not undo the tacit approval. -/
theorem late_decision_keeps_tacit (limit today notice day : Date)
    (h : fimDiasUteis notice 8 < day) :
    tacitProjectApproval limit today (some notice) (some day) =
      tacitProjectApproval limit today (some notice) none := by
  simp only [tacitProjectApproval, Option.any_some]
  rw [emFalta_of_late _ _ _ h]

/-- A tacitly approved project cannot be null for lack of a decision. -/
theorem tacit_approval_not_null : authorizingActNull false true = false := by decide

/-! ### Art. 73: vistoria prévia ao início da exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 1 e 11 (vigor 1900-01-01). Last day for the vistoria,
30 working days from the operator's request, dated by the proof of payment of the vistoria fee (art.
72 n.º 3); none for soil remediation, to which art. 73 does not apply. -/
def vistoriaDeadline (soilRemediation : Bool) (request : Date) : Option Date :=
  if soilRemediation then none else some (fimDiasUteis request 30)

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 1 (vigor 1900-01-01). On `today` the last day has
passed and no vistoria was held by it. -/
def vistoriaMissed (soilRemediation : Bool) (request today : Date) (held : Option Date) : Bool :=
  (vistoriaDeadline soilRemediation request).any fun last => emFalta last today held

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
def reportAvailabilityDeadline (vistoria : Date) : Date := fimDiasUteis vistoria 5

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 9 e 11 (vigor 1900-01-01). A missed vistoria amounts
to conformity with the original project; where the installation licence was issued before final
decisions and opinions, only when the missing ones have been given favourably. -/
def tacitConformity (soilRemediation licenceBeforeFinalDecisions missingDecisionsFavourable : Bool)
    (request today : Date) (held : Option Date) : Bool :=
  vistoriaMissed soilRemediation request today held &&
    (!licenceBeforeFinalDecisions || missingDecisionsFavourable)

/-- Source: DL 102-D/2020 [anexo] art. 73 n.º 10 e 11 (vigor 1900-01-01). If the vistoria is missed
for a reason not attributable to the operator, the entity refunds at once the part of the fee that
is its own revenue. -/
def feeRefundDue (soilRemediation attributableToOperator : Bool) (request today : Date)
    (held : Option Date) : Bool :=
  vistoriaMissed soilRemediation request today held && !attributableToOperator

/-- Tacit conformity does not depend on who caused the delay, while the refund does: an operator who
delays the vistoria by his own fault still obtains the tacit conformity of n.º 9, but not the refund
of n.º 10. -/
theorem tacit_ignores_fault_refund_does_not :
    tacitConformity false false false ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ none = true ∧
    feeRefundDue false true ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ none = false := by decide +kernel

/-- Soil remediation has neither the tacit conformity nor the refund. -/
theorem remediation_excluded (before favourable fault : Bool) (request today : Date)
    (held : Option Date) :
    tacitConformity true before favourable request today held = false ∧
      feeRefundDue true fault request today held = false := by
  simp [tacitConformity, feeRefundDue, vistoriaMissed, vistoriaDeadline]

/-- A vistoria held after the last day changes neither the tacit conformity nor the refund. -/
theorem late_vistoria_changes_nothing (soil : Bool) (request today day : Date)
    (h : ∀ last, vistoriaDeadline soil request = some last → last < day) :
    vistoriaMissed soil request today (some day) = vistoriaMissed soil request today none := by
  unfold vistoriaMissed
  cases found : vistoriaDeadline soil request with
  | none => rfl
  | some last => exact emFalta_of_late last today day (h last found)

/-! ### Art. 74: licença de exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 1 (vigor 1900-01-01). With a favourable report the licence is issued within 10 days of
the vistoria. -/
def licenceIssueDeadline (vistoria : Date) : Date := fimDiasUteis vistoria 10

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 2 e 3 (vigor 1900-01-01). After a tacit approval the entity issues a certificate of
the lapse of time, and replaces it by the licence within 30 days of the certificate. -/
def certificateReplacementDeadline (certificate : Date) : Date := fimDiasUteis certificate 30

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

/-- Source: DL 102-D/2020 [anexo] art. 74 n.º 7 (vigor 1900-01-01). With no decision by `limit`, the
end of the period of n.º 1 or n.º 3, the applicant may then notify the entity; silence for eight
working days after receipt amounts to issuing the licence, as in art. 71 n.º 7. -/
def tacitLicence (limit today : Date) (notified decision : Option Date) : Bool :=
  tacitProjectApproval limit today notified decision

/-- A project-condition mismatch that the report does not weigh heavily is not a ground of refusal. -/
theorem light_mismatch_not_refused (r : LicenceRefusal) (h1 : r.nonConformityWithLaw = false) (h2 : r.reportGivesItSufficientWeight = false)
    (h3 : r.correctionsNotMet = false) (h4 : r.licenceAmbientalRefused = false) (h5 : r.ghgTitleMissingOrRefused = false)
    (h6 : r.waterUseTitleMissingOrRefused = false) (h7 : r.airEmissionTitleMissingOrRefused = false) :
    licenceRefused r = false := by
  simp [licenceRefused, h1, h2, h3, h4, h5, h6, h7]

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
def simplifiedCheckDue (receipt : Date) : Date := fimDiasUteis receipt 20

/-- Source: DL 102-D/2020 [anexo] art. 75 n.º 4 (vigor 2026-11-01). The procedure is extinguished
when the elements notified on `notified` are still missing after 60 working days. -/
def procedureExtinguished (today : Date) (notified supplied : Option Date) : Bool :=
  notified.any fun sent => emFalta (fimDiasUteis sent 60) today supplied

/-- Same facts, different outcome: a timely but deficient answer gets the request rejected under the
general procedure (art. 69 n.º 5) but does not extinguish the simplified one (art. 75 n.º 4). -/
theorem deficient_answer_regimes_differ :
    rejectedOutright false false ⟨2026, 6, 1⟩ (some ⟨2026, 3, 2⟩) (some ⟨2026, 3, 9⟩) = true ∧
    procedureExtinguished ⟨2026, 6, 1⟩ (some ⟨2026, 3, 2⟩) (some ⟨2026, 3, 9⟩) = false := by
  decide +kernel

/-! ### Art. 77: operação de remediação de solos -/

/-- Source: DL 102-D/2020 [anexo] art. 77 n.º 1 e 6 (vigor 2024-03-27). The request for simplified licensing of soil remediation is
accompanied by identification data, contamination assessment with risk analysis and remediation objectives, and a detailed
description with timetable and monitoring plan; the requirements do not apply to environmental damage cases. -/
def remediationRequestComplete (environmentalDamageCase identification assessment description : Bool) : Bool :=
  environmentalDamageCase || (identification && assessment && description)

/-- Source: DL 102-D/2020 [anexo] art. 77 n.º 2 (vigor 2024-03-27). The ARR may consult other public
entities, which have 15 working days. -/
def consultationDeadline (request : Date) : Date := fimDiasUteis request 15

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
change or removed ones, an area increase without urban operations, or a quantity increase are
communicated on the LUA module with a declaration of responsibility; a non-substantial change with
urban operations is presented with the works authorizations. -/
def classifyChange
    (newProcess newLerNeedingProcessChange newLerCodes removedLerCodes urbanOperations : Bool)
    (area0 area quantity0 quantity : Nat) : ChangeKind :=
  if substantial newProcess newLerNeedingProcessChange area0 area quantity0 quantity then .substantial
  else if urbanOperations then .nonSubstantialWithUrbanWorks
  else if newLerCodes || removedLerCodes || decide (area0 < area) || decide (quantity0 < quantity)
    then .communication
  else .other

/-- Removing LER codes, and nothing else, is communicated. -/
example : classifyChange false false false true false 100 100 50 50 = .communication := by decide

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 5 (vigor 2026-11-01). The entity records the communicated change in the TUA within 10 days. -/
def annotationDeadline (communicated : Date) : Date := fimDiasUteis communicated 10

/-- Source: DL 102-D/2020 [anexo] art. 79 n.º 6 (vigor 2026-11-01). For a non-substantial change with urban operations the description and
works authorizations are presented at least 10 days before the start (the other reading: within the
10 days before it). -/
def urbanChangeNoticeOk (presented start : Date) : Bool := daysBefore presented start 10

/-- Exactly 30 % more is not substantial; one more unit is. -/
theorem thirty_percent_cliff : exceeds30 100 130 = false ∧ exceeds30 100 131 = true := by decide

/-- Two successive 20 % increases are each below the threshold but, accumulated against the area at licence issue, the
second one is substantial (144 against 100). -/
theorem cumulative_effect :
    exceeds30 100 120 = false ∧ exceeds30 100 144 = true := by decide

/-- A change that exceeds the area threshold is substantial whatever else is true. -/
theorem area_over_30_is_substantial (a b c d : Bool) (a0 a1 q0 q1 : Nat)
    (h : exceeds30 a0 a1 = true) : classifyChange a b c d true a0 a1 q0 q1 = .substantial := by
  simp [classifyChange, substantial, h]

/-! ### Art. 80: transmissão da licença de exploração -/

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 4 (vigor 1900-01-01). The transfer is refused when an element of n.os 2 or 3 is missing or a
ground of refusal of a licensing request applies to the transferee. -/
def transferRefused (elementMissing refusalGroundAppliesToTransferee : Bool) : Bool := elementMissing || refusalGroundAppliesToTransferee

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 5 (vigor 1900-01-01). The entity decides within 15
working days of the request; no decision by then means tacit approval. -/
def transferTacitlyApproved (request today : Date) (decision : Option Date) : Bool :=
  emFalta (fimDiasUteis request 15) today decision

/-- Source: DL 102-D/2020 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The licence passes to a transferee who carries out the treatment as
licensed, who is subrogated in rights and duties for the rest of the term. -/
def transferPermitted (transfereeActsAsLicensed : Bool) (refused : Bool) : Bool := transfereeActsAsLicensed && !refused

/-- Silence past the 15th working day approves the transfer even if an element is missing: the
refusal of n.º 4 must come in time. A decision of 10 April is too late. -/
theorem silence_beats_missing_elements :
    transferTacitlyApproved ⟨2026, 3, 2⟩ ⟨2026, 3, 23⟩ none = false ∧
    transferTacitlyApproved ⟨2026, 3, 2⟩ ⟨2026, 3, 24⟩ none = true ∧
    transferTacitlyApproved ⟨2026, 3, 2⟩ ⟨2026, 4, 10⟩ (some ⟨2026, 4, 10⟩) = true ∧
    transferRefused true false = true := by decide +kernel

/-! ### Art. 82: suspensão e cessação da atividade -/

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 1 (vigor 2024-03-27). Suspension and restart are
communicated within five days of their date. -/
def suspensionReportDeadline (event : Date) : Date := fimDoPrazo event 5

/-- The fifth day after 2 March 2026 is a Saturday, which does not pass; after the 3rd, a Sunday. -/
example : suspensionReportDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 7⟩ ∧
    suspensionReportDeadline ⟨2026, 3, 3⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Consequence of a period of inactivity. -/
inductive InactivityEffect | nothing | conformityVistoriaBeforeRestart | licenceLapses
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 2, 3 e 11 (vigor 2024-03-27). Inactivity of more than one year and less than three requires a
conformity vistoria before restarting; three years or more makes the licence lapse, unless obligations of the operator
subsist after closure. -/
def inactivityEffect (start restart : Date) (obligationsSubsist : Bool) : InactivityEffect :=
  if addMonths start 36 ≤ restart then (if obligationsSubsist then .nothing else .licenceLapses)
  else if addMonths start 12 < restart then .conformityVistoriaBeforeRestart
  else .nothing

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 5 (vigor 2024-03-27). On a renunciation request the
entity may ask for information within 30 working days. -/
def renunciationInfoDeadline (request : Date) : Date := fimDiasUteis request 30

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 6 (vigor 2024-03-27). The entity decides on the
renunciation within 90 working days. -/
def renunciationDeadline (request : Date) : Date := fimDiasUteis request 90

/-- Source: DL 102-D/2020 [anexo] art. 82 n.º 6 e 7 (vigor 2024-03-27). No decision by the last day
approves the renunciation, unless the period was suspended within it (`suspendedOn`, still in force)
for failure to comply with conditions imposed after a vistoria. -/
def renunciationTacit (request today : Date) (suspendedOn decision : Option Date) : Bool :=
  !(suspendedOn.any fun day => decide (day ≤ renunciationDeadline request)) &&
    emFalta (renunciationDeadline request) today decision

/-- A month has at most 31 days. -/
theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Exactly one year of inactivity requires nothing. -/
theorem one_year_needs_nothing (s : Date) (o : Bool) :
    inactivityEffect s (addMonths s 12) o = .nothing := by
  have h1 : ¬ (addMonths s 36 ≤ addMonths s 12) := by
    have := daysInMonth_le (s.y + (s.m - 1 + 12) / 12) ((s.m - 1 + 12) % 12 + 1)
    show ¬ ((addMonths s 36).key ≤ (addMonths s 12).key)
    simp only [addMonths, Date.key]
    omega
  have h2 : ¬ (addMonths s 12 < addMonths s 12) := Nat.lt_irrefl _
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
def validityUnderOtherRegimes (issue : Date) (extensions : Nat) : Date :=
  addMonths issue (36 * (1 + extensions))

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
def bindingOpinionDeadline (request : Date) : Date := fimDiasUteis request 40

/-- Source: DL 102-D/2020 [anexo] art. 86-A n.º 1 e 2 (vigor 2026-11-01). Energy-sector titles
suffice for the energy recovery of waste (outside the excluded regime) once the binding opinion is
issued or its 40 working days have passed without it (read so, as n.º 2 lets the procedure go
on). -/
def energyTitlesSuffice (titlesIssued excludedRegime : Bool) (request today : Date)
    (opinion : Option Date) : Bool :=
  titlesIssued && !excludedRegime &&
    (opinion.any (fun day => decide (day ≤ today)) ||
      decide (bindingOpinionDeadline request < today))

/-- From 2 March 2026 the 40th working day, 28 April, still waits for the opinion. -/
theorem day_forty_cliff :
    energyTitlesSuffice true false ⟨2026, 3, 2⟩ ⟨2026, 4, 28⟩ none = false ∧
    energyTitlesSuffice true false ⟨2026, 3, 2⟩ ⟨2026, 4, 29⟩ none = true := by decide +kernel

/-! ### The periods of the procedure counted from Monday, 2 March 2026 -/

/-- Working days: 5, 8, 10, 15, 20, 30, 40, 50 and 90 of them. -/
example :
    let start : Date := ⟨2026, 3, 2⟩
    [reportAvailabilityDeadline start,
      licenceIssueDeadline start, annotationDeadline start, consultationDeadline start,
      completenessCheckDue start, simplifiedCheckDue start, certificateReplacementDeadline start,
      renunciationInfoDeadline start, bindingOpinionDeadline start, decisionDeadline start 0,
      renunciationDeadline start] =
    [⟨2026, 3, 9⟩, ⟨2026, 3, 16⟩, ⟨2026, 3, 16⟩, ⟨2026, 3, 23⟩, ⟨2026, 3, 30⟩,
      ⟨2026, 3, 30⟩, ⟨2026, 4, 14⟩, ⟨2026, 4, 14⟩, ⟨2026, 4, 28⟩, ⟨2026, 5, 13⟩,
      ⟨2026, 7, 10⟩] ∧
    vistoriaDeadline false start = some ⟨2026, 4, 14⟩ ∧
    opinionDeadline start start none = some ⟨2026, 4, 14⟩ ∧
    -- a vistoria on the 40th working day does not take the refund away
    feeRefundDue false false start ⟨2026, 4, 28⟩ (some ⟨2026, 4, 28⟩) = true ∧
    procedureExtinguished ⟨2026, 5, 27⟩ (some start) none = false ∧
    procedureExtinguished ⟨2026, 5, 28⟩ (some start) none = true ∧
    reportSubmittedOnTime start ⟨2026, 3, 9⟩ = true ∧
    reportSubmittedOnTime start ⟨2026, 3, 10⟩ = false ∧
    amnPosition start ⟨2026, 3, 16⟩ none = none ∧
    amnPosition start ⟨2026, 3, 17⟩ none = some true := by decide +kernel

end Law.Acts.DL_102_D_2020.P002
