import Law.Common
import Law.Prazos.Counting

/-!
# DLR 29/2011/A (Azores waste regime): transfers, transport, landfill operation, licensing procedure

## Articles formalized
56 (maritime transfers), 58 (financial guarantee for waste transfers), 60 (road transport), 63 (waste-processing
centres: operator duties and yearly dates), 65 (waste not admissible in landfill), 69 (admission to landfill),
73 (landfill monitoring), 74 (interruption), 75 (closure and post-closure), 77 (what needs a licence),
78 (dispensation and prior communication), 81 (industrial licensing replaced by an opinion), 86 (landfill licence
applicant requirements), 87 (conformity of the application), 88 (technical evaluation, consultation),
89 (project approval and installation authorisation), 90 (vistoria), 91 (final decision, alvará, content),
92 (landfill financial guarantee), 93 (reduction/cancellation of that guarantee), 95 (provisional licence),
96 (simplified licensing), 99 (validity and caducity), 100 (renewal).

## Modelling choices and readings
* Time spans counted in days are calendar days (the text never says "dias úteis"); they are `Nat` day numbers
  (e.g. `Date.toDays`) so that the deadline arithmetic is decidable by `omega`. Calendar-year spans ("um ano",
  "dois anos", "cinco anos") use `addYears`, which keeps month and day (29 February is not special-cased).
* Storage «por período superior a um ano» (arts. 77 n.º 5 b) and 96 n.º 1 a), b)) is counted
  between its two dates (`addMonths`, Código Civil art. 279 c)): over one year is an end after the
  corresponding day, and «não superior a um ano» is the negation.
* Facts left to judgment (an operation "susceptível de produzir efeitos nocivos e significativos", "relevante interesse
  público", "capacidade técnica adequada", "ambientalmente adequadas") are `Bool` inputs.
* Values from other acts (DLR 30/2010/A deadlines and thresholds, art. 4 definition iiii, annexes) are parameters.
* Art. 58 n.º 3: `Q` is given in thousandths of a tonne and `1,4` as `14/10`, so the exact result is in units of
  10⁻⁴ cent (`guaranteeFormulaE4`). The statute says the amount "é calculado por aplicação da fórmula": an amount is
  taken as sufficient when it is at least the formula value (`guaranteeAmountSufficient`).
* Art. 58 n.º 5: refused "no prazo máximo de 10 dias" = refused on day ≤ 10 after presentation.
* Art. 56 al. d): "nos termos definidos na alínea anterior" is read as the same sample conditions as al. c)
  (kept at least three months, identified, sealed, authenticated).
* Art. 78 n.º 4: "decorrido o prazo de 15 dias" is read as at least 15 days elapsed since the submission.
* Art. 95 n.º 1: read as (pontual or urgente) and (não permanente or resíduos fora da normal actividade) and
  public interest recognised (n.º 4).
* Art. 100 n.º 4: "a contar da data de apresentação do requerimento ou da data da realização da vistoria": the
  period runs from the later of the two, since approval depends on the vistoria (n.º 3).
* Art. 91 n.º 3: for landfills the 10 days run from the later of the guarantee and the insurance.
* Art. 87 n.º 2: the statute gives no action when a correctable non-conformity remains after the single request for
  complements; `nonConformityAction` returns `none` there.

## Findings
* `simplified_subdeadlines_exceed_total` (art. 96 n.º 1, 5, 7, 8): depends on the reading. N.º 1 has
  the licence «analisado e decidido no prazo de 25 dias pela entidade licenciadora», and the
  intermediate maximum periods are 10 days for the conformity, 20 days for the opinions and 5 days
  for the final decision.
  - the 25 days are the whole procedure: when entities are consulted and every period is used to the
    end, they add up to 35 days, and the only suspension is the 30 days of n.º 3, which is for
    missing elements and not for the consultation;
  - the 25 days are only the time «pela entidade licenciadora», so the 20 days of the consulted
    entities are outside them. What is left is 10 + 5 = 15 days, as without consultation
    (`simplified_without_consultation_fits`). No defect.
  In both readings there is no excess if the intermediate periods, which are maxima, are not used
  up.

## Observation, not claimed as a finding
`renewal_after_lapse_can_be_late` (arts. 99 n.º 2 c), 3 and 100 n.º 1): for a licence of one year or little more the
120-day renewal deadline precedes the caducity under al. c); whether the 120 days apply after a lapse is not said.

## Left out
Art. 56-96 provisions that only assign competence to give notice or publish a model (art. 91 n.º 7, art. 88 n.º 1, 4).
Articles 58 n.º 7 reference to art. 6 of Regulamento (CE) 1013/2006 (release) is not modelled.
-/

namespace Law.Acts.DLR_29_2011_A.P002

open Law

/-- A date `n` calendar years later (same month and day). -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Art. 56 — maritime transfers -/

/-- Facts about a transfer of waste by sea. -/
structure MaritimeTransfer where
  /-- the ship's nautical diary records the dates of entry/exit in national waters of member or third States and of delivery -/
  diaryRecordsDates : Bool
  /-- the cargo plan records location, type, packaging and quantity of the waste -/
  cargoPlanRecords : Bool
  /-- the waste is carried in bulk -/
  bulk : Bool
  /-- months the samples are kept on board -/
  samplesKeptMonths : Nat
  /-- samples are identified, sealed and authenticated by the loader and the notifier -/
  samplesIdentifiedSealedAuthenticated : Bool
  /-- cargo damage involving spillage of packaged waste occurred -/
  packagedSpillDamage : Bool
  /-- samples were taken after that damage -/
  damageSamplesTaken : Bool
  /-- written record of the occurrence with a summary characterisation of the incident -/
  damageWrittenRecord : Bool

/-- Source: DLR 29/2011/A [decreto] art. 56 (vigor 1900-01-01). Requirements a)-d) for maritime waste transfers: diary
entry, cargo plan, three months' sealed samples on board for bulk cargo, and samples plus written record after spillage
damage (samples under the same conditions as al. c). -/
def MaritimeTransfer.compliant (t : MaritimeTransfer) : Bool :=
  let samplesOk := 3 ≤ t.samplesKeptMonths && t.samplesIdentifiedSealedAuthenticated
  t.diaryRecordsDates && t.cargoPlanRecords && (!t.bulk || samplesOk) &&
    (!t.packagedSpillDamage || (t.damageSamplesTaken && samplesOk && t.damageWrittenRecord))

/-- Bulk waste with samples kept less than three months is never compliant. -/
theorem maritime_bulk_short_samples (t : MaritimeTransfer) (h : t.bulk = true) (h2 : t.samplesKeptMonths < 3) :
    t.compliant = false := by
  unfold MaritimeTransfer.compliant
  have : ¬ (3 ≤ t.samplesKeptMonths) := by omega
  simp [h, this]

/-! ## Art. 58 — financial guarantee for transfers -/

/-- What the guarantee covers. -/
structure GuaranteeCoverage where
  transport : Bool
  /-- recovery or disposal, including intermediate operations -/
  recoveryOrDisposal : Bool
  /-- days of storage covered -/
  storageDays : Nat

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 1 (vigor 1900-01-01). The guarantee must cover transport, recovery or
disposal (with intermediate operations) and storage during 90 days. -/
def GuaranteeCoverage.adequate (c : GuaranteeCoverage) : Bool :=
  c.transport && c.recoveryOrDisposal && 90 ≤ c.storageDays

/-- Forms of guarantee named in n.º 2. -/
inductive GuaranteeForm
  | caucao
  | bankGuarantee
  | fundOrInsuranceCertificate
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 2 (vigor 1900-01-01). Constituted by the notifier and presented to the
environmental authority, in any of the three forms provided it meets every purpose of n.º 1. -/
def guaranteeConstitutedValidly (byNotifier presentedToAuthority : Bool) (_form : GuaranteeForm)
    (c : GuaranteeCoverage) : Bool :=
  byNotifier && presentedToAuthority && c.adequate

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 3 (vigor 1900-01-01). `GF = (T+E+A) × Q × Ns × 1,4`, with costs in
cents per tonne, `qMilliT` in thousandths of a tonne; result in units of 10⁻⁴ cent. -/
def guaranteeFormulaE4 (T E A : Nat) (qMilliT ns : Nat) : Nat := (T + E + A) * qMilliT * ns * 14

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 3 (vigor 1900-01-01). An amount (in cents) is sufficient when it reaches
the formula value. -/
def guaranteeAmountSufficient (amountCents : Nat) (T E A qMilliT ns : Nat) : Bool :=
  guaranteeFormulaE4 T E A qMilliT ns ≤ amountCents * 10000

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 4 (vigor 1900-01-01). The notifier attaches an explanatory note of the
calculation when presenting the guarantee: presentation is complete only with it. -/
def guaranteePresentationComplete (explanatoryNoteAttached : Bool) : Bool := explanatoryNoteAttached

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 5 (vigor 1900-01-01). Deemed sufficient and lawfully constituted unless
the authority refused it for insufficiency on a day ≤ 10 after presentation (`refusedOnDay`). -/
def guaranteeDeemedSufficient (refusedOnDay : Option Nat) : Bool :=
  match refusedOnDay with
  | none => true
  | some d => 10 < d

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 6 (vigor 1900-01-01). Effective from the notification or, with express
authorisation, from a later moment that is at the latest the start of the notified transfer (day numbers). -/
def guaranteeEffectiveDayOk (notification start eff : Nat) (expresslyAuthorised : Bool) : Bool :=
  eff == notification || (expresslyAuthorised && notification ≤ eff && eff ≤ start)

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 7 (vigor 1900-01-01). Last day on which the guarantee must be paid out
after the authority's interpellation: five days. -/
def guaranteePayoutDeadline (interpellationDay : Nat) : Nat := interpellationDay + 5

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 7 (vigor 1900-01-01). Required nature of the guarantee: used only for the
n.º 1 costs, autonomous, unconditional, irrevocable. -/
def guaranteeTermsOk (exclusivelyForN1Costs autonomous unconditional irrevocable : Bool) : Bool :=
  exclusivelyForN1Costs && autonomous && unconditional && irrevocable

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 8 (vigor 1900-01-01). The notifier must constitute the guarantee unless
the transfer is an import or transit from another member state and he proves, by a declaration of that State's authority,
that an adequate guarantee was already constituted. -/
def mustConstituteGuarantee (importOrTransitFromMemberState declarationProvesGuarantee : Bool) : Bool :=
  !(importOrTransitFromMemberState && declarationProvesGuarantee)

/-- The formula is monotone in the tonnage. -/
theorem guarantee_mono_quantity (T E A q q' ns : Nat) (h : q ≤ q') :
    guaranteeFormulaE4 T E A q ns ≤ guaranteeFormulaE4 T E A q' ns := by
  unfold guaranteeFormulaE4
  exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ h))

/-- The formula is monotone in the number of simultaneous transfers. -/
theorem guarantee_mono_transfers (T E A q ns ns' : Nat) (h : ns ≤ ns') :
    guaranteeFormulaE4 T E A q ns ≤ guaranteeFormulaE4 T E A q ns' := by
  unfold guaranteeFormulaE4
  exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ h)

/-- A guarantee on day 10 is the last day on which a refusal prevents the deemed sufficiency; day 11 is too late. -/
theorem guarantee_refusal_cliff :
    guaranteeDeemedSufficient (some 10) = false ∧ guaranteeDeemedSufficient (some 11) = true := by decide

/-! ## Art. 60 — road transport -/

/-- Physical state of the waste. -/
inductive WasteState
  | liquidOrPasty
  | solid
  deriving DecidableEq, Repr

/-- How solid waste is carried. -/
inductive SolidCarriage
  | packaged
  | bulkClosedBody
  | bulkOpenCovered
  | bulkOpenUncovered
  deriving DecidableEq, Repr

/-- Facts about one road shipment of waste. -/
structure RoadShipment where
  state : WasteState
  /-- watertight packaging (liquid or pasty) -/
  watertightPackaging : Bool
  /-- filling rate in milli-percent of the available volume (98 % = 98000) -/
  fillRate : Rate
  solidCarriage : SolidCarriage
  /-- all items stowed and braced so they cannot move against each other or the walls -/
  loadSecured : Bool
  /-- a spill occurred in loading, en route or unloading -/
  spill : Bool
  /-- the contaminated area was cleaned immediately -/
  spillCleanedImmediately : Bool
  /-- vehicle carries absorbent products suitable for containing a spill -/
  absorbentProducts : Bool
  /-- hazardous hospital waste -/
  hazardousHospital : Bool
  closedBodyRefrigerated : Bool
  cleanWithRecordedHygienisationPlan : Bool
  exclusivelyForHospitalWaste : Bool
  /-- the carrier made sure the recipient is authorised to receive the waste -/
  recipientAuthorisationChecked : Bool
  /-- the recipient signed the guia on receipt -/
  recipientSignedGuia : Bool
  /-- years the recipient keeps his copy -/
  recipientKeepsCopyYears : Nat

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 1 (vigor 1900-01-01). Minimum requirements a)-e): liquid or pasty waste in
watertight packaging filled to at most 98 %; solid waste packaged, in a closed body or covered; secured load; immediate
cleaning of spills; absorbents on vehicles for liquid or pasty waste. -/
def RoadShipment.n1Ok (s : RoadShipment) : Bool :=
  let liquid := decide (s.state = WasteState.liquidOrPasty)
  let solidOk := match s.solidCarriage with
    | .packaged | .bulkClosedBody | .bulkOpenCovered => true
    | .bulkOpenUncovered => false
  (!liquid || (s.watertightPackaging && s.fillRate ≤ 98000)) &&
  (liquid || solidOk) &&
  s.loadSecured &&
  (!s.spill || s.spillCleanedImmediately) &&
  (!liquid || s.absorbentProducts)

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 2 (vigor 1900-01-01). Additionally, hazardous hospital waste needs a
closed refrigerated body, a clean vehicle with a recorded hygienisation plan, and exclusive use. -/
def RoadShipment.n2Ok (s : RoadShipment) : Bool :=
  !s.hazardousHospital ||
    (s.closedBodyRefrigerated && s.cleanWithRecordedHygienisationPlan && s.exclusivelyForHospitalWaste)

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 3 (vigor 1900-01-01). In all cases the carrier checks that the recipient
is authorised; the recipient signs the guia and keeps a copy for at least four years. -/
def RoadShipment.n3Ok (s : RoadShipment) : Bool :=
  s.recipientAuthorisationChecked && s.recipientSignedGuia && 4 ≤ s.recipientKeepsCopyYears

/-- Source: DLR 29/2011/A [decreto] art. 60 (vigor 1900-01-01). All three numbers hold. -/
def RoadShipment.compliant (s : RoadShipment) : Bool := s.n1Ok && s.n2Ok && s.n3Ok

/-- A 98,001 % filling of liquid waste breaks n.º 1 a); exactly 98 % does not. -/
theorem fill_rate_limit (s : RoadShipment) (h : s.state = .liquidOrPasty) (h2 : 98000 < s.fillRate) :
    s.n1Ok = false := by
  unfold RoadShipment.n1Ok
  have : ¬ (s.fillRate ≤ 98000) := Int.not_le.mpr h2
  simp [h, this]

/-! ## Art. 63 — waste processing centres -/

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 2 e) (vigor 1900-01-01). Last day for sending the activity and accounts
report of calendar year `y`: 31 May of the following year. -/
def activityReportDue (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 2 f) (vigor 1900-01-01). Last day for presenting the activity plan and
budget for the following year: end of the 3rd quarter, 30 September of year `y`. -/
def activityPlanDue (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Facts about the operator's duties. -/
structure ProcessingCentreOperator where
  operationPlan : Bool
  controlAndRecordProcedure : Bool
  pollutantCharacterisationPlan : Bool
  maintenancePlanAndInventory : Bool
  /-- date the report for year `y` was sent -/
  reportSent : Date
  /-- date the plan for year `y+1` was presented -/
  planPresented : Date

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 2 (vigor 1900-01-01). The operator elaborated and implemented the four
plans a)-d) and met the two dates e) and f) for year `y`. -/
def ProcessingCentreOperator.compliant (o : ProcessingCentreOperator) (y : Nat) : Bool :=
  o.operationPlan && o.controlAndRecordProcedure && o.pollutantCharacterisationPlan && o.maintenancePlanAndInventory &&
    decide (o.reportSent ≤ activityReportDue y) && decide (o.planPresented ≤ activityPlanDue y)

/-! ## Art. 65 — waste not admissible in landfill -/

/-- Facts about a waste for landfill. -/
structure LandfillWaste where
  liquidOrPastyLowViscosity : Bool
  /-- under the European Waste List and landfill conditions: explosive, corrosive, oxidising, highly flammable or flammable -/
  explosiveCorrosiveOxidisingOrFlammable : Bool
  hazardousHospital : Bool
  usedTyre : Bool
  /-- tyre used as a protection element in landfills -/
  tyreUsedAsProtection : Bool
  /-- outer diameter in millimetres -/
  tyreDiameterMm : Nat
  /-- proven absence of an adequate recovery solution -/
  provenNoRecoverySolution : Bool

/-- Source: DLR 29/2011/A [decreto] art. 65 n.º 1 (vigor 1900-01-01). The waste may not be landfilled: liquid/pasty low
viscosity, explosive/corrosive/oxidising/flammable, hazardous hospital waste, or used tyres (except as protection elements
or with outer diameter above 1400 mm and proven absence of a recovery solution). -/
def LandfillWaste.prohibited (w : LandfillWaste) : Bool :=
  w.liquidOrPastyLowViscosity || w.explosiveCorrosiveOxidisingOrFlammable || w.hazardousHospital ||
    (w.usedTyre && !(w.tyreUsedAsProtection || (1400 < w.tyreDiameterMm && w.provenNoRecoverySolution)))

/-- Source: DLR 29/2011/A [decreto] art. 65 n.º 2 (vigor 1900-01-01). Diluting or mixing waste for the sole purpose of
meeting landfill admission criteria is forbidden. -/
def dilutionForbidden (solePurposeIsMeetingCriteria : Bool) : Bool := solePurposeIsMeetingCriteria

/-- A used tyre of exactly 1400 mm is prohibited even with proof of no recovery solution (the exception needs more than
1400 mm). -/
theorem tyre_1400_cliff (w : LandfillWaste) (h1 : w.usedTyre = true) (h2 : w.tyreUsedAsProtection = false)
    (h3 : w.tyreDiameterMm = 1400) (h4 : w.liquidOrPastyLowViscosity = false)
    (h5 : w.explosiveCorrosiveOxidisingOrFlammable = false) (h6 : w.hazardousHospital = false) :
    w.prohibited = true := by
  simp [LandfillWaste.prohibited, h1, h2, h3, h4, h5, h6]

/-! ## Art. 69 — admission to landfill -/

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 1 (vigor 1900-01-01). Construction and demolition waste may be landfilled
only after sorting and fragmentation under art. 51. -/
def cdwDepositAllowed (isCdw sortedAndFragmented : Bool) : Bool := !isCdw || sortedAndFragmented

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 3 (vigor 1900-01-01). The acceptance certificate may not be valid for more
than one year from issue. -/
def acceptanceCertificateValidityOk (issue expiry : Date) : Bool := decide (expiry ≤ addYears issue 1)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 3, 6 (vigor 1900-01-01). A certificate is valid on `day` if issued by then
and not expired. -/
def acceptanceCertificateValidOn (issue expiry day : Date) : Bool := decide (issue ≤ day) && decide (day ≤ expiry)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 2 b) (vigor 1900-01-01). Conformity verification by the producer at the latest
one year after basic characterisation and repeated at least yearly: `prev` is the previous verification (or the basic
characterisation), `checks` the later verifications in order, `today` the date up to which the chain must hold. -/
def verificationsOnTime (prev : Date) : List Date → Date → Bool
  | [], today => decide (today ≤ addYears prev 1)
  | c :: cs, today => decide (c ≤ addYears prev 1) && verificationsOnTime c cs today

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 2 (vigor 1900-01-01). All three verification levels: basic characterisation,
timely conformity verifications, and on-site check. -/
def admissionLevelsDone (basicCharacterisation onSiteCheck : Bool) (basicDate : Date) (checks : List Date)
    (today : Date) : Bool :=
  basicCharacterisation && onSiteCheck && verificationsOnTime basicDate checks today

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 5 (vigor 1900-01-01). Samples kept at least one month and analysis results
at least one year (months). -/
def sampleRetentionOk (sampleMonths resultMonths : Nat) : Bool := 1 ≤ sampleMonths && 12 ≤ resultMonths

/-- Facts at reception of a load. -/
structure Reception where
  /-- the waste conforms to the accompanying documentation -/
  matchesDocumentation : Bool
  /-- a valid acceptance certificate exists -/
  validCertificate : Bool
  /-- landfill reserved for the operator's exclusive use and registered as such -/
  exclusiveUseRegistered : Bool
  /-- nature, classification and packaging conform to law and to the licence conditions -/
  natureAndPackagingConform : Bool
  /-- the licence's maximum capacity has been reached -/
  capacityReached : Bool

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 6 (vigor 1900-01-01). The waste is not admitted when it does not match its
documentation or there is no valid acceptance certificate. -/
def Reception.admissible (r : Reception) : Bool := r.matchesDocumentation && r.validCertificate

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 7 (vigor 1900-01-01). Notification of the licensing entity and inspection
services within 24 hours of a refusal under n.º 6. -/
def refusalNotificationOnTime (hoursAfterRefusal : Nat) : Bool := hoursAfterRefusal ≤ 24

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 8, 9 (vigor 1900-01-01). The operator may not refuse conforming waste
(unless the landfill is registered for exclusive use); at the licensed capacity reception is suspended. -/
def Reception.operatorMayRefuse (r : Reception) : Bool :=
  r.exclusiveUseRegistered || !r.natureAndPackagingConform || r.capacityReached

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 9 (vigor 1900-01-01). Reception must be suspended once the licensed maximum
capacity is reached. -/
def Reception.mustSuspend (r : Reception) : Bool := r.capacityReached

/-- Reading check: n.º 8 and n.º 9 do not collide, because a load beyond the licensed capacity is not "em conformidade
com as condições do alvará"; once capacity is reached the operator may refuse. -/
theorem capacity_reached_allows_refusal (r : Reception) (h : r.capacityReached = true) :
    r.operatorMayRefuse = true ∧ r.mustSuspend = true := by
  simp [Reception.operatorMayRefuse, Reception.mustSuspend, h]

/-- A load that conforms to documentation, has a valid certificate, conforms to the licence, with spare capacity, in a
non-exclusive landfill, is both admissible and cannot be refused. -/
theorem conforming_load_must_be_taken (r : Reception) (h1 : r.matchesDocumentation = true)
    (h2 : r.validCertificate = true) (h3 : r.exclusiveUseRegistered = false) (h4 : r.natureAndPackagingConform = true)
    (h5 : r.capacityReached = false) : r.admissible = true ∧ r.operatorMayRefuse = false := by
  simp [Reception.admissible, Reception.operatorMayRefuse, h1, h2, h3, h4, h5]

/-- A certificate valid for exactly one year passes the validity limit; one day more fails. -/
theorem certificate_validity_cliff :
    acceptanceCertificateValidityOk ⟨2025, 3, 10⟩ ⟨2026, 3, 10⟩ = true ∧
    acceptanceCertificateValidityOk ⟨2025, 3, 10⟩ ⟨2026, 3, 11⟩ = false := by decide

/-! ## Art. 73 — monitoring in the exploitation phase -/

/-- Source: DLR 29/2011/A [decreto] art. 73 n.º 1 c), 2 (vigor 1900-01-01). Notification to the licensing entity and
inspection services within 48 hours after verifying significant negative effects; any occurrence, anomaly or accident
liable to affect water resources must be communicated within the same 48 hours. -/
def monitoringNotificationOnTime (hoursAfterVerification : Nat) : Bool := hoursAfterVerification ≤ 48

/-- Source: DLR 29/2011/A [decreto] art. 73 n.º 1 a), b), d), e) (vigor 1900-01-01). The operator in the exploitation phase
runs the licence's monitoring programme, adopts best available techniques, carries out corrective measures and has the
admission and monitoring analyses made by accredited laboratories. -/
def exploitationDutiesMet (monitoringProgrammeExecuted bestTechniques correctiveMeasuresExecuted
    accreditedLabs : Bool) : Bool :=
  monitoringProgrammeExecuted && bestTechniques && correctiveMeasuresExecuted && accreditedLabs

/-! ## Art. 74 — interruption of operation -/

/-- Source: DLR 29/2011/A [decreto] art. 74 n.º 1 (vigor 1900-01-01). The interruption, with reasons, is communicated to the
licensing entity within three days. -/
def interruptionCommunicationOnTime (daysAfterInterruption : Nat) (reasonsGiven : Bool) : Bool :=
  daysAfterInterruption ≤ 3 && reasonsGiven

/-- Source: DLR 29/2011/A [decreto] art. 74 n.º 2 (vigor 1900-01-01). An interruption of six months or more is forbidden
unless requested and previously authorised by the environmental authority. -/
def interruptionLawful (months : Nat) (requested authorisedBefore : Bool) : Bool :=
  months < 6 || (requested && authorisedBefore)

/-- Interruptions below six months need no authorisation; from six months on they always do. -/
theorem interruption_threshold (m : Nat) :
    (m < 6 → interruptionLawful m false false = true) ∧ (6 ≤ m → interruptionLawful m false false = false) := by
  constructor
  · intro h; simp [interruptionLawful, h]
  · intro h; have : ¬ m < 6 := by omega
    simp [interruptionLawful, this]

/-! ## Art. 75 — closure and post-closure -/

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 1, 5 (vigor 1900-01-01). Closure (of the landfill or of a cell) may start
only: a) when the licence's conditions are met and the authority was informed; b) with the authority's authorisation on the
operator's request; c) by reasoned decision of the authority. -/
def mayStartClosure (conditionsMetAndInformed authorisedOnRequest reasonedDecision : Bool) : Bool :=
  conditionsMetAndInformed || authorisedOnRequest || reasonedDecision

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 2 (vigor 1900-01-01). Definitively closed only after an approval decision
following a final site inspection and analysis of the operator's reports. -/
def definitivelyClosed (approvalDecision finalInspectionDone reportsAnalysed : Bool) : Bool :=
  approvalDecision && finalInspectionDone && reportsAnalysed

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 3 a), 4 (vigor 1900-01-01). After definitive closure maintenance and
control (annex VIII part B) are owed for the period fixed in the licence; the approval of closure does not release the
operator from the licence conditions. -/
def postClosureMaintenanceOwed (definitivelyClosed : Bool) (yearsSinceClosure licencePeriodYears : Nat) : Bool :=
  definitivelyClosed && yearsSinceClosure < licencePeriodYears

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 3 c), 6 (vigor 1900-01-01). Notification of significant negative effects
found in post-closure control within 48 hours (the same duty as art. 73 n.º 2 applies in closure phase). -/
def postClosureNotificationOnTime (hoursAfterVerification : Nat) : Bool := hoursAfterVerification ≤ 48

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 3 b), d) (vigor 1900-01-01). Post-closure duties: best available
techniques and compliance with corrective measures imposed after a notification. -/
def postClosureDutiesMet (bestTechniques correctiveMeasuresComplied : Bool) : Bool :=
  bestTechniques && correctiveMeasuresComplied

/-! ## Art. 77 — operations subject to licensing -/

/-- Storage from `start` to `finish` lasts over one year. -/
def storedOverOneYear (start finish : Date) : Bool :=
  decide (Law.Prazos.addMonths start 12 < finish)

/-- Facts about a waste management operation. -/
structure Operation where
  /-- waste treatment in the sense of art. 4 n.º 1 iiii) (including hospital waste treatment) -/
  isTreatment : Bool
  /-- subject to a concession contract regime -/
  underConcession : Bool
  soilDecontamination : Bool
  agriculturalRecovery : Bool
  /-- carried out in mobile installations -/
  mobile : Bool
  collectionOrTransport : Bool
  /-- storage at the place of production -/
  storageAtProductionSite : Bool
  /-- first day of that storage -/
  storageStart : Date
  /-- last day of that storage -/
  storageEnd : Date
  biomassEnergyRecovery : Bool
  greenComposting : Bool

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 5 (vigor 1900-01-01). Not subject to licensing under this diploma:
collection and transport; storage of at most one year at the production site; energy recovery of biomass; green
composting. -/
def Operation.excludedFromLicensing (o : Operation) : Bool :=
  o.collectionOrTransport ||
    (o.storageAtProductionSite && !storedOverOneYear o.storageStart o.storageEnd) ||
    o.biomassEnergyRecovery || o.greenComposting

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 1, 4, 5 (vigor 1900-01-01). Licensing is required for treatment not under
a concession, for soil decontamination, for agricultural recovery and for operations in mobile installations, unless n.º 5
excludes it. -/
def Operation.requiresLicence (o : Operation) : Bool :=
  !o.excludedFromLicensing &&
    ((o.isTreatment && !o.underConcession) || o.soilDecontamination || o.agriculturalRecovery || o.mobile)

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 3 (vigor 1900-01-01). A change, modification or extension triggers a new
licensing procedure when it is liable to have significant harmful effects, or reaches by itself the thresholds of annexes
i, ii, iii of DLR 30/2010/A, or (if the project had not gone through the EIA/licensing procedure) reaches them cumulatively
with what exists. -/
def changeNeedsNewProcedure (liableToHarmfulEffects reachesThresholdAlone hadEiaProcedure
    reachesThresholdCumulatively : Bool) : Bool :=
  liableToHarmfulEffects || reachesThresholdAlone || (!hadEiaProcedure && reachesThresholdCumulatively)

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 2 (vigor 1900-01-01). The licence of a landfill operation covers design,
construction, exploitation, closure and post-closure: the phases the landfill licence must cover. -/
def landfillLicencePhases : List String :=
  ["concepção", "construção", "exploração", "encerramento", "pós-encerramento"]

/-- Storage at the production site of at most one year is excluded from licensing; over one year it
is not excluded by n.º 5 (and falls under the simplified licence of art. 96 n.º 1 a)). -/
theorem storage_site_cliff (o : Operation) (h : o.storageAtProductionSite = true) (h2 : o.collectionOrTransport = false)
    (h3 : o.biomassEnergyRecovery = false) (h4 : o.greenComposting = false) :
    (storedOverOneYear o.storageStart o.storageEnd = false → o.excludedFromLicensing = true) ∧
    (storedOverOneYear o.storageStart o.storageEnd = true → o.excludedFromLicensing = false) := by
  constructor
  · intro hm
    simp [Operation.excludedFromLicensing, h, hm]
  · intro hm
    simp [Operation.excludedFromLicensing, hm, h2, h3, h4]

/-! ## Art. 78 — dispensation from licensing and prior communication -/

/-- Operations of art. 78 n.º 1 and their conditions. -/
structure Dispensable where
  /-- a) storage of CDW at the works during execution -/
  cdwStorageAtWorks : Bool
  /-- b) sorting and fragmentation of CDW at the works -/
  cdwSortingAtWorks : Bool
  /-- c) recycling reincorporating CDW into the original production process -/
  cdwRecyclingOriginProcess : Bool
  /-- d) tests to assess prospectively incorporating CDW in a production process -/
  cdwIncorporationTests : Bool
  /-- e) use of CDW in works -/
  cdwUseInWorks : Bool
  /-- f) use of non-hazardous soils/rocks from construction for landscape recovery of mines/quarries or landfill covering,
  as provided in art. 49 -/
  soilRockReuseArt49 : Bool
  /-- g) recovery of non-hazardous waste by the producer -/
  nonHazardousRecovery : Bool
  /-- g) done at the production site or another installation of the same producer on the same island -/
  atSiteOrSameProducerSameIsland : Bool

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 1 (vigor 1900-01-01). Operations a)-g) are dispensed from licensing; g)
requires non-hazardous recovery by the producer at the site or at another installation of the same producer on the same
island. -/
def Dispensable.dispensed (d : Dispensable) : Bool :=
  d.cdwStorageAtWorks || d.cdwSortingAtWorks || d.cdwRecyclingOriginProcess || d.cdwIncorporationTests ||
    d.cdwUseInWorks || d.soilRockReuseArt49 || (d.nonHazardousRecovery && d.atSiteOrSameProducerSameIsland)

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 2, 3 (vigor 1900-01-01). Disposal of non-hazardous waste by its producer
at the place of production is dispensed from licensing only when a portaria has adopted norms for that operation type and
fixed the types and quantities covered, the operation is within them, it endangers neither health nor environment, and
prior communication is made. -/
def disposalDispensed (nonHazardous byProducerOnSite portariaNormsAdopted withinPortariaTypesAndQuantities
    safeForHealthAndEnvironment priorCommunicationMade : Bool) : Bool :=
  nonHazardous && byProducerOnSite && portariaNormsAdopted && withinPortariaTypesAndQuantities &&
    safeForHealthAndEnvironment && priorCommunicationMade

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 4 (vigor 1900-01-01). Operations may start once 15 days have elapsed since
the submission of the communication (read as at least 15 days), without prejudice to a liminary rejection. -/
def mayStartAfterCommunication (daysSinceSubmission : Nat) (rejectedLiminarily : Bool) : Bool :=
  15 ≤ daysSinceSubmission && !rejectedLiminarily

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 5 (vigor 1900-01-01). Within 10 days of receipt the authority rejects
liminarily when the requirements of n.º 2 and 3 are not met: the day on which such a rejection must have been issued. -/
def liminaryRejectionDeadline (receiptDay : Nat) : Nat := receiptDay + 10

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 6, 7 (vigor 1900-01-01). Exceptional dispensation, by order of the head of
the authority at the request of judicial, police, inspection or other competent public bodies, for non-hazardous disposal
operations and for reasons of public order or health; the decision fixes terms and conditions. -/
def exceptionalDispensationValid (requestedByPublicBody publicOrderOrHealthGrounds nonHazardousDisposal
    orderFixesTerms : Bool) : Bool :=
  requestedByPublicBody && publicOrderOrHealthGrounds && nonHazardousDisposal && orderFixesTerms

/-- The 10-day liminary-rejection window closes before the 15-day waiting period ends: a timely rejection always comes
before the operator may start. -/
theorem rejection_before_start (receipt : Nat) (since : Nat) (h : receipt + 15 ≤ receipt + since) :
    liminaryRejectionDeadline receipt < receipt + since := by
  unfold liminaryRejectionDeadline; omega

/-! ## Art. 81 — integration with industrial licensing -/

/-- Source: DLR 29/2011/A [decreto] art. 81 (vigor 1900-01-01). When the operation also needs industrial licensing under DLR
14/88/A, that licence is replaced by a binding opinion of the environmental authority, to be issued within 30 days of the
request: the last day for it. -/
def industrialOpinionDeadline (requestDay : Nat) : Nat := requestDay + 30

/-- Source: DLR 29/2011/A [decreto] art. 81 (vigor 1900-01-01). Whether the industrial licence is substituted by the opinion. -/
def industrialLicenceReplacedByOpinion (alsoNeedsIndustrialLicence : Bool) : Bool := alsoNeedsIndustrialLicence

/-! ## Art. 86 — requirements for a landfill licence -/

/-- Landfill classes of art. 86 n.º 1 b). -/
inductive LandfillClass
  | inert
  | nonHazardous
  | hazardous
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 86 n.º 1 b) (vigor 1900-01-01). Minimum paid-up share capital, in cents: 50 000 €
for inert landfills, 200 000 € for non-hazardous or hazardous landfills. -/
def minShareCapital : LandfillClass → Cents
  | .inert => 5000000
  | .nonHazardous => 20000000
  | .hazardous => 20000000

/-- Facts about an applicant for a landfill licence. -/
structure Applicant where
  legallyConstitutedWithCompatibleObject : Bool
  shareCapital : Cents
  capitalFullySubscribedAndPaid : Bool
  ownFunds : Cents
  globalInvestment : Cents
  /-- adequate technical capacity (experience, technology, qualified staff): a judgment input -/
  adequateTechnicalCapacity : Bool
  /-- economic structure and financial resources guaranteeing the works and management: a judgment input -/
  adequateEconomicStructure : Bool
  /-- multimunicipal or municipal waste management system entity -/
  managementSystemEntity : Bool
  /-- landfill within the applicant's establishment for exclusive deposit of waste from the same producer -/
  captiveLandfill : Bool

/-- Source: DLR 29/2011/A [decreto] art. 86 n.º 2 (vigor 1900-01-01). Exempt from n.º 1: management-system entities and
operators of captive landfills inside their establishment for waste of the same producer. -/
def Applicant.exempt (a : Applicant) : Bool := a.managementSystemEntity || a.captiveLandfill

/-- Source: DLR 29/2011/A [decreto] art. 86 n.º 1 (vigor 1900-01-01). All requirements a)-e), cumulatively (own funds at
least 20 % of the global investment), for the landfill class; the exempt applicants of n.º 2 need none. -/
def Applicant.eligible (a : Applicant) (cls : LandfillClass) : Bool :=
  a.exempt ||
    (a.legallyConstitutedWithCompatibleObject &&
      (minShareCapital cls ≤ a.shareCapital && a.capitalFullySubscribedAndPaid) &&
      (20000 * a.globalInvestment ≤ a.ownFunds * 100000) &&
      a.adequateTechnicalCapacity && a.adequateEconomicStructure)

/-- The capital requirement never decreases from inert to the other classes. -/
theorem min_capital_inert_lowest (c : LandfillClass) : minShareCapital .inert ≤ minShareCapital c := by
  cases c <;> decide

/-- Non-hazardous and hazardous landfills have the same capital floor (the text does not distinguish them). -/
theorem min_capital_nonhaz_eq_haz : minShareCapital .nonHazardous = minShareCapital .hazardous := rfl

/-- A non-exempt applicant whose own funds are below 20 % of the investment is never eligible. -/
theorem low_own_funds_ineligible (a : Applicant) (cls : LandfillClass) (h : a.exempt = false)
    (h2 : a.ownFunds * 100000 < 20000 * a.globalInvestment) : a.eligible cls = false := by
  have : ¬ (20000 * a.globalInvestment ≤ a.ownFunds * 100000) := Int.not_le.mpr h2
  simp [Applicant.eligible, h, this]

/-! ## Art. 87 — conformity of the application -/

/-- Outcome of the check of a non-conforming application (n.º 2). -/
inductive ConformityAction
  | proceed
  | requestComplements
  | rejectOutright
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 1, 2 (vigor 1900-01-01). A conforming application proceeds; a
non-conforming one is rejected outright with extinction of the procedure when the defect cannot be cured, otherwise the
entity asks for complements, once only. After that single request the text gives no action (`none`). -/
def nonConformityAction (conforming correctable alreadyAskedOnce : Bool) : Option ConformityAction :=
  if conforming then some .proceed
  else if !correctable then some .rejectOutright
  else if !alreadyAskedOnce then some .requestComplements
  else none

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 2 a) (vigor 1900-01-01). Failure to supply the complements in the fixed time
ends in rejection. -/
def rejectedForNoComplements (suppliedInTime : Bool) : Bool := !suppliedInTime

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 3, 4 (vigor 1900-01-01). Last day to notify the applicant of conformity:
10 days from receipt of the request or of the added elements, or, for projects under the EIA regime of DLR 30/2010/A, the
period for the conformity declaration there (art. 37 n.º 3 or art. 59 n.º 2, passed in as `eiaDeclarationDays`). -/
def conformityNoticeDeadline (receiptDay : Nat) (eiaDeclarationDays : Option Nat) : Nat :=
  receiptDay + eiaDeclarationDays.getD 10

/-- A request can be asked to be complemented only once: after one request, a correctable defect has no prescribed action. -/
theorem second_complement_gap : nonConformityAction false true true = none := by simp [nonConformityAction]

/-! ## Art. 88 — technical evaluation -/

/-- A consulted entity's position. -/
inductive Opinion
  | favourable
  | unfavourable
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 88 n.º 5 (vigor 1900-01-01). Consulted entities pronounce within 20 days of receiving
the file; silence is a favourable opinion. Returns the effective opinion once more than 20 days have elapsed; `none`
means the period is still running. -/
def effectiveOpinion (given : Option Opinion) (daysSinceReceipt : Nat) : Option Opinion :=
  match given with
  | some o => some o
  | none => if 20 < daysSinceReceipt then some .favourable else none

/-- Source: DLR 29/2011/A [decreto] art. 88 n.º 3 (vigor 1900-01-01). Hospital waste operations need the binding opinion of
the regional health department (human or animal health according to the origin). -/
def bindingHealthOpinionRequired (hospitalWaste : Bool) : Bool := hospitalWaste

/-- Source: DLR 29/2011/A [decreto] art. 88 n.º 2 (vigor 1900-01-01). Technical evaluation: conformity with the applicable
law, management plans and technical norms of arts. 31 ff. -/
def technicalEvaluationPositive (conformsToLaw conformsToPlans conformsToTechnicalNorms : Bool) : Bool :=
  conformsToLaw && conformsToPlans && conformsToTechnicalNorms

/-- Silence after 20 days can never turn into an unfavourable opinion. -/
theorem silence_never_unfavourable (d : Nat) : effectiveOpinion none d ≠ some .unfavourable := by
  unfold effectiveOpinion
  by_cases h : 20 < d <;> simp [h]

/-! ## Art. 89 — project approval and installation authorisation -/

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 1 (vigor 1900-01-01). Last day for notifying the decision on project
approval: 20 days from the end of the period for receiving opinions. -/
def approvalDecisionDeadline (opinionsEndDay : Nat) : Nat := opinionsEndDay + 20

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 3, 4 (vigor 1900-01-01). Last day of validity of the approval notification:
two years from notification, one more year if extended. -/
def approvalValidUntil (notification : Date) (extended : Bool) : Date :=
  addYears notification (if extended then 3 else 2)

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 4 (vigor 1900-01-01). An extension (by one year) may be granted on a request
made up to 40 days before the lapse date and based on a reason not attributable to the applicant. -/
def extensionAdmissible (lapseDay requestDay : Nat) (reasonNotImputable : Bool) : Bool :=
  requestDay + 40 ≤ lapseDay && reasonNotImputable

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 5 (vigor 1900-01-01). If the vistoria is not requested within the validity
period (after any extension) the procedure is extinguished and the file archived. -/
def procedureExtinguishedForNoVistoria (vistoriaRequest : Option Date) (validUntil : Date) : Bool :=
  match vistoriaRequest with
  | none => true
  | some r => decide (validUntil < r)

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 2 (vigor 1900-01-01). When the procedure runs together with environmental
impact assessment and licensing, the installation authorisation is part of the environmental licence. -/
def authorisationIntegratedInEnvLicence (simultaneousWithEia : Bool) : Bool := simultaneousWithEia

/-- An extension request filed 39 days or less before the lapse is never admissible. -/
theorem late_extension_inadmissible (lapse req : Nat) (b : Bool) (h : lapse < req + 40) :
    extensionAdmissible lapse req b = false := by
  have : ¬ (req + 40 ≤ lapse) := by omega
  simp [extensionAdmissible, this]

/-! ## Art. 90 — vistoria -/

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 1 (vigor 1900-01-01). The vistoria must be requested electronically, with
proof of payment of the fee, at least 40 days before the planned start of the operation. -/
def vistoriaRequestInTime (requestDay plannedStartDay : Nat) (electronicForm feeProof : Bool) : Bool :=
  requestDay + 40 ≤ plannedStartDay && electronicForm && feeProof

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 2 (vigor 1900-01-01). When conditions were imposed in the approval, the
request comes with proof of their fulfilment. -/
def vistoriaRequestComplete (conditionsImposed proofOfFulfilment : Bool) : Bool := !conditionsImposed || proofOfFulfilment

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 4 (vigor 1900-01-01). The vistoria takes place within 30 days of the request;
the applicant is notified at least 10 days ahead. -/
def vistoriaDeadline (requestDay : Nat) : Nat := requestDay + 30

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 4 (vigor 1900-01-01). Notification at least 10 days before the vistoria. -/
def vistoriaNoticeOk (noticeDay vistoriaDay : Nat) : Bool := noticeDay + 10 ≤ vistoriaDay

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 6 (vigor 1900-01-01). On non-conformity or unmet conditions the authority
notifies the applicant within 5 days of the vistoria; corrections within 180 days, and a new vistoria must be requested
before then. Returns (last day of notification, last day for correction and for the request of a new vistoria). -/
def correctionDeadlines (vistoriaDay notificationDay : Nat) : Nat × Nat :=
  (vistoriaDay + 5, notificationDay + 180)

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 7 (vigor 1900-01-01). If the vistoria is not held within the n.º 4 period, the
installation or equipment is deemed to conform to the project. -/
def vistoriaConformityDeemed (requestDay : Nat) (heldOnDay : Option Nat) (today : Nat) : Bool :=
  match heldOnDay with
  | some _ => false
  | none => vistoriaDeadline requestDay < today

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 5 (vigor 1900-01-01). The vistoria report states conformity of the project
and fulfilment of the conditions; it is favourable (art. 91 n.º 1) when both hold. -/
def vistoriaReportFavourable (projectConforms conditionsMet : Bool) : Bool := projectConforms && conditionsMet

/-- A vistoria requested in time falls (or is deemed) before the planned start of the operation. -/
theorem vistoria_before_planned_start (req start : Nat) (e f : Bool) (h : vistoriaRequestInTime req start e f = true) :
    vistoriaDeadline req < start := by
  simp [vistoriaRequestInTime, vistoriaDeadline] at *; omega

/-! ## Art. 91 — final decision and licence -/

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 2, 3 (vigor 1900-01-01). Last day for the final decision and issuing the
alvará: 10 days from the vistoria, or, for a landfill, from the later of the guarantee (art. 92) and the civil-liability
insurance. -/
def alvaraDeadline (vistoriaDay : Nat) (landfill : Bool) (guaranteeDay insuranceDay : Nat) : Nat :=
  if landfill then max guaranteeDay insuranceDay + 10 else vistoriaDay + 10

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 1 (vigor 1900-01-01). The licence is granted if the vistoria report is
favourable to the start of operation. -/
def licenceGranted (vistoriaFavourable : Bool) : Bool := vistoriaFavourable

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 4 (vigor 1900-01-01). The alvará states: holder, technical managers,
location, installations and equipment, operation types, LER type/origin/maximum quantity, technical norms, method, safety
measures, monitoring, closure and post-closure provisions, validity and possible renewal. -/
structure AlvaraContent where
  holder : Bool
  technicalManagers : Bool
  location : Bool
  installationsAndEquipment : Bool
  operationTypes : Bool
  wasteTypeOriginMaxQuantity : Bool
  technicalNorms : Bool
  method : Bool
  safetyMeasures : Bool
  monitoring : Bool
  closureProvisions : Bool
  validityAndRenewal : Bool

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 4 (vigor 1900-01-01). All the items a)-l) are present. -/
def AlvaraContent.complete (a : AlvaraContent) : Bool :=
  a.holder && a.technicalManagers && a.location && a.installationsAndEquipment && a.operationTypes &&
    a.wasteTypeOriginMaxQuantity && a.technicalNorms && a.method && a.safetyMeasures && a.monitoring &&
    a.closureProvisions && a.validityAndRenewal

/-- Extra items of a landfill alvará (n.º 5 a)-f)). -/
structure LandfillAlvaraContent where
  classification : Bool
  maxCapacity : Bool
  exploitationAndEmergencyConditions : Bool
  wasteCharacterisationForArt201Fee : Bool
  annualReportObligation : Bool
  /-- post-closure period in years -/
  postClosureYears : Nat
  cls : LandfillClass

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 f) (vigor 1900-01-01). Minimum post-closure maintenance and control
period: 5 years for inert landfills, 30 years for the other classes. -/
def minPostClosureYears : LandfillClass → Nat
  | .inert => 5
  | .nonHazardous => 30
  | .hazardous => 30

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 (vigor 1900-01-01). A landfill alvará also states a)-e) and a
post-closure period not below the class minimum of f). -/
def LandfillAlvaraContent.complete (a : LandfillAlvaraContent) : Bool :=
  a.classification && a.maxCapacity && a.exploitationAndEmergencyConditions && a.wasteCharacterisationForArt201Fee &&
    a.annualReportObligation && minPostClosureYears a.cls ≤ a.postClosureYears

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 e) (vigor 1900-01-01). The annual activity report of a landfill is due
by 15 April of the year following the one it covers. -/
def landfillAnnualReportDue (y : Nat) : Date := ⟨y + 1, 4, 15⟩

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 6 (vigor 1900-01-01). A licence covering incineration or co-incineration with
energy recovery must make a high level of energy efficiency a condition. -/
def incinerationLicenceCompliant (coversIncinerationWithRecovery highEfficiencyConditionSet : Bool) : Bool :=
  !coversIncinerationWithRecovery || highEfficiencyConditionSet

/-- Hazardous and non-hazardous landfills share the 30-year floor, which is six times the inert floor. -/
theorem post_closure_floor (c : LandfillClass) : 5 ≤ minPostClosureYears c ∧ (c ≠ .inert → minPostClosureYears c = 30) := by
  cases c <;> simp [minPostClosureYears]

/-! ## Art. 92 — financial guarantee for landfills -/

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 1 (vigor 1900-01-01). Last day to provide the guarantee: 15 days after the last
vistoria. -/
def landfillGuaranteeDeadline (lastVistoriaDay : Nat) : Nat := lastVistoriaDay + 15

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 2 (vigor 1900-01-01). Minimum guarantee: 10 % of the landfill's global
investment (cents). -/
def minLandfillGuarantee (globalInvestment : Cents) : Cents := globalInvestment / 10

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 2 (vigor 1900-01-01). The amount reaches 10 % of the investment (exact, no
rounding). -/
def landfillGuaranteeAmountOk (amount globalInvestment : Cents) : Bool := 10 * amount ≥ globalInvestment

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 3 (vigor 1900-01-01). The guarantee is contracted with a financial
institution authorised in the EU or EEA; autonomous, unconditional, irrevocable, payable on first demand; liquidated within
three days. -/
def landfillGuaranteeTermsOk (institutionInEuOrEea autonomous unconditional irrevocable onFirstDemand : Bool)
    (daysToPay : Nat) : Bool :=
  institutionInEuOrEea && autonomous && unconditional && irrevocable && onFirstDemand && daysToPay ≤ 3

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 4, 5 (vigor 1900-01-01). After execution of the guarantee the operator must
renew it or constitute a new one; the guarantee stays in force until cancelled in writing by the licensing entity. -/
def guaranteeMustBeReplenished (executedTotalOrPartially : Bool) : Bool := executedTotalOrPartially

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 6 (vigor 1900-01-01). Concessionaires of multimunicipal waste systems that gave
a guarantee under their concession contract are dispensed if it is amended to meet all the requirements above. -/
def guaranteeRequired (multimunicipalConcessionaire contractGuaranteeGiven amendedToMeetRequirements : Bool) : Bool :=
  !(multimunicipalConcessionaire && contractGuaranteeGiven && amendedToMeetRequirements)

/-- The floor is the exact tenth, rounded down; the Bool check never accepts less than a tenth. -/
theorem guarantee_amount_ok_iff (a i : Cents) : landfillGuaranteeAmountOk a i = true ↔ i ≤ 10 * a := by
  simp [landfillGuaranteeAmountOk]

/-! ## Art. 93 — change of the guarantee -/

/-- The four changes the operator may request. -/
inductive GuaranteeChange
  | reduceTo75
  | reduceTo50
  | reduceTo15
  | cancel
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 1 (vigor 1900-01-01). Percentage of the initial value kept after the change. -/
def GuaranteeChange.percent : GuaranteeChange → Int
  | .reduceTo75 => 75
  | .reduceTo50 => 50
  | .reduceTo15 => 15
  | .cancel => 0

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 1 (vigor 1900-01-01). When the operator may request each change: 75 % after
two years of exploitation; 50 % after five; 15 % once closure and landscape recovery are done; cancellation after the
minimum post-closure period fixed in the licence. -/
def GuaranteeChange.requestable (c : GuaranteeChange) (yearsExploiting : Nat) (closureAndRecoveryDone postClosureMinElapsed : Bool) :
    Bool :=
  match c with
  | .reduceTo75 => 2 ≤ yearsExploiting
  | .reduceTo50 => 5 ≤ yearsExploiting
  | .reduceTo15 => closureAndRecoveryDone
  | .cancel => postClosureMinElapsed

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 1 (vigor 1900-01-01). Reduced amount, in cents, of an initial guarantee. -/
def GuaranteeChange.newAmount (c : GuaranteeChange) (initial : Int) : Int := initial * c.percent / 100

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 2, 3 (vigor 1900-01-01). The change depends on a prior vistoria carried out
within 30 days of receiving the request; the decision is notified within the next 15 days. Returns (vistoria deadline,
notification deadline given the vistoria day). -/
def changeDeadlines (requestDay vistoriaDay : Nat) : Nat × Nat := (requestDay + 30, vistoriaDay + 15)

/-- The changes are ordered: each one leaves no more than the previous one. -/
theorem changes_decreasing (initial : Int) (h : 0 ≤ initial) :
    GuaranteeChange.newAmount .cancel initial ≤ GuaranteeChange.newAmount .reduceTo15 initial ∧
    GuaranteeChange.newAmount .reduceTo15 initial ≤ GuaranteeChange.newAmount .reduceTo50 initial ∧
    GuaranteeChange.newAmount .reduceTo50 initial ≤ GuaranteeChange.newAmount .reduceTo75 initial ∧
    GuaranteeChange.newAmount .reduceTo75 initial ≤ initial := by
  simp only [GuaranteeChange.newAmount, GuaranteeChange.percent]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- A guarantee initially set at the minimum 10 % of the investment drops, after the reduction to 15 %, to below that
minimum (about 1,5 % of the investment): art. 92 n.º 2's floor does not apply to the reduced value. -/
theorem reduced_below_initial_floor (inv : Int) (h : 0 < inv) :
    GuaranteeChange.newAmount .reduceTo15 (minLandfillGuarantee inv) < minLandfillGuarantee inv ∨ minLandfillGuarantee inv = 0 := by
  simp only [GuaranteeChange.newAmount, GuaranteeChange.percent, minLandfillGuarantee]
  by_cases h0 : inv / 10 = 0
  · exact Or.inr h0
  · left; omega

/-! ## Art. 95 — provisional licence -/

/-- Facts about a request for a provisional licence. -/
structure ProvisionalRequest where
  /-- situation is punctual or urgent -/
  punctualOrUrgent : Bool
  nonPermanent : Bool
  /-- waste does not result from the normal productive activity -/
  wasteOutsideNormalActivity : Bool
  /-- need to avoid the risk or occurrence of serious damage to public health, safety of people or property, or environment -/
  avoidsSeriousDamage : Bool
  /-- urgent order of the competent regional government member recognising the public interest -/
  recognisedByOrder : Bool
  /-- day the order came, relative to the request (days) -/
  orderDay : Nat
  /-- description of operations, with type and quantity of waste and technical-norm measures, and facts supporting the
  public interest -/
  requestInstructed : Bool

/-- Source: DLR 29/2011/A [decreto] art. 95 n.º 1, 3, 4 (vigor 1900-01-01). A provisional licence (skipping the ordinary
steps) may be issued for punctual or urgent situations, non-permanent or outside the normal activity, whose immediate pursuit
is of relevant public interest: that is, it avoids serious damage and is recognised by an order within five days of the
request, on an instructed request. -/
def ProvisionalRequest.eligible (r : ProvisionalRequest) : Bool :=
  r.punctualOrUrgent && (r.nonPermanent || r.wasteOutsideNormalActivity) && r.avoidsSeriousDamage &&
    r.recognisedByOrder && r.orderDay ≤ 5 && r.requestInstructed

/-- Source: DLR 29/2011/A [decreto] art. 95 n.º 5 (vigor 1900-01-01). Validity: the strictly necessary time, never beyond
one year, and not extendable. -/
def provisionalValidityOk (start endDate necessaryEnd : Date) : Bool :=
  decide (endDate ≤ addYears start 1) && decide (endDate ≤ necessaryEnd)

/-- The order deadline of five days: an order on day 6 or later never makes the request eligible. -/
theorem provisional_late_order (r : ProvisionalRequest) (h : 5 < r.orderDay) : r.eligible = false := by
  have : ¬ r.orderDay ≤ 5 := by omega
  simp [ProvisionalRequest.eligible, this]

/-! ## Art. 96 — simplified licensing -/

/-- Facts about an operation for the simplified procedure. -/
structure SimplifiedOp where
  storage : Bool
  atProductionSite : Bool
  /-- in a place analogous to the production site and belonging to the same entity -/
  analogousPlaceSameEntity : Bool
  /-- first day of the storage -/
  storageStart : Date
  /-- last day of the storage -/
  storageEnd : Date
  sorting : Bool
  /-- reception centre integrated in a specific-flow or municipal waste system -/
  receptionCentre : Bool
  mechanicalTreatment : Bool
  nonHazardous : Bool
  recovery : Bool
  experimentalResearch : Bool
  nonEnergyRecovery : Bool
  /-- inert, concrete and bituminous waste -/
  inertConcreteBituminous : Bool
  /-- technical specifications respected -/
  technicalSpecsRespected : Bool

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 1 (vigor 1900-01-01). Operations a)-g) needing a simplified-procedure licence. -/
def SimplifiedOp.simplified (o : SimplifiedOp) : Bool :=
  (o.storage && o.atProductionSite && o.technicalSpecsRespected &&
    storedOverOneYear o.storageStart o.storageEnd) ||
  (o.storage && o.analogousPlaceSameEntity && o.technicalSpecsRespected &&
    !storedOverOneYear o.storageStart o.storageEnd) ||
  (o.storage && o.sorting && o.receptionCentre) ||
  (o.storage && o.sorting && o.mechanicalTreatment && o.nonHazardous) ||
  (o.recovery && o.experimentalResearch) ||
  (o.recovery && o.nonEnergyRecovery && o.nonHazardous && o.atProductionSite) ||
  (o.recovery && o.inertConcreteBituminous)

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 2 (vigor 1900-01-01). The request has a descriptive report of the operations,
waste types and quantities, and the environmental and public-health measures. -/
def simplifiedRequestInstructed (descriptiveMemoir : Bool) : Bool := descriptiveMemoir

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 1, 3 (vigor 1900-01-01). Last day for the decision: 25 days from the request,
suspended 30 days from the notification when complements are requested (once only). `suspended` tells whether they were. -/
def simplifiedDeadline (requestDay : Nat) (suspended : Bool) : Nat := requestDay + 25 + (if suspended then 30 else 0)

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 4 (vigor 1900-01-01). The request is rejected when the requested elements
are not supplied, or supplied deficiently or insufficiently. -/
def simplifiedRejectedForComplements (supplied sufficient : Bool) : Bool := !(supplied && sufficient)

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 5 (vigor 1900-01-01). Decision on conformity with the law and technical
norms within 10 days of the request or of the complements. -/
def conformityDecisionDeadline (receiptDay : Nat) : Nat := receiptDay + 10

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 7 (vigor 1900-01-01). Consulted entities give their opinion within 20 days of
receiving the request. -/
def consultationDeadline (requestDay : Nat) : Nat := requestDay + 20

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 8 (vigor 1900-01-01). Final decision and alvará within five days of the
deferral (no consultation) or of receiving the opinions or the lapse of their period. -/
def finalDecisionDeadline (referenceDay : Nat) : Nat := referenceDay + 5

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 1, 5, 6, 7, 8 (vigor 1900-01-01). Latest day of the final decision when
following the sub-deadlines in full from a request on `r` (with consultation, or without). -/
def latestFinalDecisionDay (r : Nat) (consultation : Bool) : Nat :=
  let deferral := conformityDecisionDeadline r
  finalDecisionDeadline (if consultation then consultationDeadline deferral else deferral)

/-- Without consultation the sub-deadlines (10 + 5) fit inside the 25-day total. They are also what
is left to the licensing entity when the 25 days do not include the time of the consulted ones. -/
theorem simplified_without_consultation_fits (r : Nat) :
    latestFinalDecisionDay r false ≤ simplifiedDeadline r false := by
  simp [latestFinalDecisionDay, conformityDecisionDeadline, finalDecisionDeadline, simplifiedDeadline]

/-- Finding that depends on the reading: with consultation and every period used to the end, the
sub-deadlines (10 + 20 + 5 = 35 days) exceed the 25 days of n.º 1, which only the 30-day suspension
of n.º 3 extends. No defect if the 25 days are only the time «pela entidade licenciadora», without
the 20 days of the consulted entities. -/
theorem simplified_subdeadlines_exceed_total (r : Nat) :
    simplifiedDeadline r false < latestFinalDecisionDay r true := by
  simp [latestFinalDecisionDay, conformityDecisionDeadline, consultationDeadline, finalDecisionDeadline,
    simplifiedDeadline]

/-- Storage at the production site, with the specifications respected and no other ground: exactly
one of "excluded from licensing" (art. 77 n.º 5 b)) and "simplified licence" (art. 96 n.º 1 a))
holds, whatever its dates, so there is no gap or overlap. -/
theorem production_site_storage_partition (start finish : Date) :
    ({ isTreatment := false, underConcession := false, soilDecontamination := false,
       agriculturalRecovery := false, mobile := false, collectionOrTransport := false,
       storageAtProductionSite := true, storageStart := start, storageEnd := finish,
       biomassEnergyRecovery := false, greenComposting := false } :
          Operation).excludedFromLicensing ≠
    ({ storage := true, atProductionSite := true, analogousPlaceSameEntity := false,
       storageStart := start, storageEnd := finish, sorting := false, receptionCentre := false,
       mechanicalTreatment := false, nonHazardous := false, recovery := false,
       experimentalResearch := false, nonEnergyRecovery := false,
       inertConcreteBituminous := false, technicalSpecsRespected := true } :
          SimplifiedOp).simplified := by
  simp [Operation.excludedFromLicensing, SimplifiedOp.simplified]

/-- From 2 March 2026: one year to the day needs no simplified licence; twenty days more does. -/
example : storedOverOneYear ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = false ∧
    storedOverOneYear ⟨2026, 3, 2⟩ ⟨2027, 3, 22⟩ = true := by
  decide +kernel

/-! ## Art. 99 — validity of the licence -/

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 1 (vigor 1900-01-01). The licence is valid for the period it fixes, not more
than five years, except a provisional licence (art. 95). -/
def licenceValidityOk (issue validUntil : Date) (provisional : Bool) : Bool :=
  provisional || decide (validUntil ≤ addYears issue 5)

/-- Facts for the caducity of a licence on a given day. -/
structure LicenceStatus where
  /-- the validity term has passed without renewal -/
  termPassedWithoutRenewal : Bool
  /-- holder extinct or declared insolvent -/
  holderExtinctOrInsolvent : Bool
  issued : Date
  /-- date the operation started, if it did -/
  started : Option Date
  /-- date from which operations have been suspended, if they are -/
  suspendedSince : Option Date

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 2 (vigor 1900-01-01). The licence lapses at the end of its term without
renewal, on extinction or insolvency of the holder, if the operation is not started within one year of issue, or if
operations are suspended for more than a year. -/
def LicenceStatus.lapsed (s : LicenceStatus) (today : Date) : Bool :=
  s.termPassedWithoutRenewal || s.holderExtinctOrInsolvent ||
  (s.started.isNone && decide (addYears s.issued 1 < today)) ||
  (match s.suspendedSince with
    | none => false
    | some d => decide (addYears d 1 < today))

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 3 (vigor 1900-01-01). In the cases of al. c) and d) renewal must be requested
under art. 100. -/
def renewalRequiredAfterLapse (notStartedInYear suspendedOverYear : Bool) : Bool := notStartedInYear || suspendedOverYear

/-! ## Art. 100 — renewal -/

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 1 (vigor 1900-01-01). The renewal request is filed by the holder up to 120
days before the term of the licence in force, with the declaration that the operation will be as licensed and proof of
fee payment. -/
def renewalRequestInTime (requestDay termDay : Nat) (declaration feeProof : Bool) : Bool :=
  requestDay + 120 ≤ termDay && declaration && feeProof

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 2 (vigor 1900-01-01). Documents of the earlier request that remain valid
need not be filed again. -/
def renewalDocsToFile (earlierDocs : List String) (stillValid : String → Bool) : List String := earlierDocs.filter (fun d => !stillValid d)

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 3, 4 (vigor 1900-01-01). Approval depends on a vistoria (art. 90, adapted);
the decision is due within 30 days of the request or of the vistoria (read as the later of the two). -/
def renewalDecisionDeadline (requestDay vistoriaDay : Nat) : Nat := max requestDay vistoriaDay + 30

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 5 (vigor 1900-01-01). The terms of the renewal are noted on the alvará. -/
def renewalNotedOnAlvara (noted : Bool) : Bool := noted

/-- Observation (not claimed as a finding): a licence whose term lies no more than 120 days after the caducity under
art. 99 n.º 2 c) leaves no time to file the renewal required by n.º 3 under the 120-day rule of art. 100 n.º 1. -/
theorem renewal_after_lapse_can_be_late (issue term : Nat) (h : term ≤ issue + 365 + 120) :
    ∀ lapseDay, issue + 365 < lapseDay → term < lapseDay + 120 := by
  intro l hl; omega

end Law.Acts.DLR_29_2011_A.P002
