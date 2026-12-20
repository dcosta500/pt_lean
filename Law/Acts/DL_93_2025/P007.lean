import Law.Common

/-!
# DL 93/2025 (regime jurídico da mobilidade elétrica), batch 007

## Articles formalized
* [corpo] 2: the decidable parts of the definitions: «ponto de carregamento» (l), with the exclusion of devices
  ≤ 3,7 kW whose main purpose is not EV charging), «embarcações elétricas» (r), > 12 passengers or container ships,
  battery-powered) and «veículos elétricos» (s), the listed categories, non-peripheral electric converter,
  rechargeable storage, external charging, road use, no rails).
* [corpo] 10: 10-year OPC licence counted from emission (n.º 1, n.º 8), renewable for an equal period on a request
  ≥ 30 days in advance; 30-day decision period from receipt; tacit approval (n.º 4) and the conditions to start under
  it (n.º 5); automatic lapse if no point is installed within 12 months for reasons imputable to the OPC (n.º 7).
* [corpo] 11: comunicação prévia: immediate start once correctly instructed, fee paid and other conditions met;
  12-month no-installation lapse and 10-year lapse, both counted from payment of the fee.
* [corpo] 16: inspection before exploitation, five-yearly periodic inspection, five-year certificate, ENSE's power to
  close temporarily (missing certificate) and definitively (90 days without the certificate).
* [corpo] 18 n.º 4: designation of the EADME by 31 December 2026.
* [corpo] 20: reservation to OPC except non-public points (n.º 1), domain licence for public points on public domain
  (n.º 2), 90-day decision period in low-density municipalities (n.º 3), domain licence period equal to the OPC
  licence period (n.º 4), condition of reserving space for other OPC (n.º 5-6).
* [corpo] 23: ≥ 30-day prior written notice when common parts are used; the closed list of five opposition grounds,
  ground a) requiring installation of a shared point within 90 days; decision within 30 days, majority of the total
  value of the building for the administration; communication to absentees within 15 days; reasons when negative.
* [corpo] 27: claims cover (occurrence during the policy, claimed ≤ 3 years after), start of cover, annual proof by
  31 January, CPI update of minimum capitals, opposability of cessation to the injured party (n.º 7), insurer notice
  to DGEG ≤ 10 days (n.º 9), suspension, resumption and 90-day licence lapse (n.º 10-12).
* [corpo] 34, 35: coima frames (light / grave, natural / legal person) and halving for negligence.
* [corpo] 38: split of coima proceeds 15 / 15 / 10 / 60 %.
* [corpo] 43: 120-day deadline for regulations from entry into force (entry-into-force date is a parameter: the DB
  text of DL 93/2025 has no entry-into-force article).
* [corpo] 44: the 31 December 2027 transitional deadlines, the default "remain integrated" (n.º 2), the itemisation of
  the tariff when passed on (n.º 4), and the 1 January 2027 start of payment-means obligations for existing ≥ 50 kW
  points (n.º 6).

## Modelling choices and readings
* Day periods are calendar days via `Date.addDays`; year and month periods add to the year field (`addYears`), so a
  29 February start gives a 29 February end key, compared by `Date.key` only.
* Judgment facts (imputable to the OPC, "risco comprovado", "dificultar a circulação", "mesmos serviços") are Bool
  inputs.
* 10 n.º 3-4: tacit approval is formed when no decision has been notified by the end of the 30th day after receipt.
* 23 n.º 4: "maioria simples do valor total do prédio" is encoded in two readings: (A) votes in favour above half of
  the total value; (B) votes in favour above votes against (simple majority of those voting).
  `opposition_majority_readings_differ` gives a case where they differ. The model uses (A) by default.
* 27 n.º 3: the CPI update is exact in units of 10⁻⁵ cent (`Law.scaled`); the statute does not round.
* 27 n.º 12 says "a licença ... caduca": an OPC acting under comunicação prévia has no licence. Read literally, after
  the 90 days it is not lapsed but stays barred until it presents proof (`cp_operator_not_lapsed_after_90_days`);
  the other reading (n.º 11 resumption only for proof presented within the 90 days) is `resumeAllowedStrict`.
  Art. 11 n.º 5 (DGEG may order cessation) mitigates this, so it is recorded as a note, not a finding.

## Notes (not findings)
* Art. 11 n.º 1 and n.º 4/6 and art. 27 n.º 5 refer to the fee of art. 39 n.º 1 for the comunicação prévia; art. 39
  n.º 1 (read in this session) describes that fee as "devida pela emissão da licença". The cross-reference is read as
  the fee to be paid by autoliquidação under art. 11 n.º 3; it changes no rule.
* Art. 44 n.º 1 points to the platform of art. 5 n.º 4 of DL 39/2010, which art. 45 of this DL (read in this session)
  revokes; the reference is read as identifying the existing platform manager.
* The preamble speaks of a transitional regime "até 31 de dezembro de 2026", while art. 44 (vigor 2026-08-01) uses
  31 December 2027 throughout; the operative text is used.
* Art. 23 n.º 1 grants the right to "qualquer condómino", while n.º 3 a) speaks of "condómino, arrendatário ou ocupante
  legal"; only the condómino case is modelled.
* Art. 23: the 15-day communication to absentees (n.º 5) may end up to 45 days after the notice, i.e. after the
  earliest installation date of n.º 2 (`absentee_notice_can_follow_installation`).

## Findings
* `insurer_compliant_but_resolution_not_opposable`: depends on the reading. By art. 27 n.º 9 the
  insurer «deve informar a DGEG, no prazo máximo de 10 dias», but the resolution is «apenas oponível
  a terceiros após receção dessa informação pela entidade gestora de informação da rede de pontos de
  carregamento», an entity that this act does not define.
  - that entity is not the DGEG: nobody is obliged to inform it, and an insurer that fully complies
    never makes the resolution opposable to third parties;
  - it is the DGEG: «dessa informação» is the one just given to it, and n.º 10 speaks of «a
    comunicação referida no número anterior» as a single one. No defect.

## Left out
* Art. 2 definitions without a decidable element (a-k, m-q); art. 10 n.º 2, 6 (contents of the request / licence);
  art. 18 n.º 1-3 (data duties without thresholds); art. 20 n.º 7-8 (signage, Código da Estrada sanctions);
  art. 23 n.º 6-7 (referral); art. 27 n.º 1 (Civil Code qualification), n.º 6, 8 (cover of intentional acts, franchise
  not opposable); art. 34 n.º 2 (referral to DL 156/2005); art. 44 n.º 3, 5, 7 (deadline encoded once, as
  `transitionEnd`).
-/

namespace Law.Acts.DL_93_2025.P007

open Law

/-- Add whole years to a date (same month and day). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 2 — definitions -/

/-- A device that can transfer electricity to an electric vehicle. Power in watts. -/
structure Device where
  powerW : Nat
  canChargeEV : Bool
  mainPurposeEVCharging : Bool
  deriving Repr

/-- Source: DL 93/2025 [corpo] art. 2 l) (vigor 1900-01-01). «Ponto de carregamento»: able to charge an EV, excluding
devices ≤ 3,7 kW whose main purpose is not EV charging. -/
def isChargingPoint (d : Device) : Bool :=
  d.canChargeEV && !(d.powerW ≤ 3700 && !d.mainPurposeEVCharging)

/-- Above 3,7 kW the main purpose is irrelevant. -/
theorem above_threshold_purpose_irrelevant (d : Device) (h : d.powerW > 3700) :
    isChargingPoint d = d.canChargeEV := by
  unfold isChargingPoint
  have : decide (d.powerW ≤ 3700) = false := by simp; omega
  simp [this]

/-- A vessel. -/
structure Vessel where
  passengers : Nat
  containerShip : Bool
  batteryChargedFromElectricity : Bool
  deriving Repr

/-- Source: DL 93/2025 [corpo] art. 2 r) (vigor 1900-01-01). «Embarcações elétricas»: ships carrying more than 12
passengers, or container ships, equipped with batteries charged with electricity. -/
def isElectricVessel (v : Vessel) : Bool :=
  (decide (v.passengers > 12) || v.containerShip) && v.batteryChargedFromElectricity

/-- Exactly 12 passengers is not enough (strict "mais de 12"). -/
theorem twelve_passengers_not_electric_vessel :
    isElectricVessel ⟨12, false, true⟩ = false ∧ isElectricVessel ⟨13, false, true⟩ = true := by decide

inductive VehicleCategory
  | automovel | motociclo | ciclomotor | triciclo | quadriciclo | other
  deriving DecidableEq, Repr

structure Vehicle where
  category : VehicleCategory
  nonPeripheralElectricConverter : Bool
  rechargeableStorage : Bool
  externallyChargeable : Bool
  intendedForPublicRoads : Bool
  onRails : Bool
  deriving Repr

/-- Source: DL 93/2025 [corpo] art. 2 s) (vigor 1900-01-01). «Veículos elétricos»: listed categories (light or heavy),
at least one non-peripheral electric converter, rechargeable storage, externally chargeable (plug-in hybrids
included), intended for public roads, not on rails. -/
def isElectricVehicle (v : Vehicle) : Bool :=
  v.category != .other && v.nonPeripheralElectricConverter && v.rechargeableStorage &&
    v.externallyChargeable && v.intendedForPublicRoads && !v.onRails

/-! ## Art. 10 — OPC licence -/

/-- Source: DL 93/2025 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Licence term in years (renewable once for an equal
period). -/
def licenceYears : Nat := 10

/-- Source: DL 93/2025 [corpo] art. 10 n.º 8 (vigor 1900-01-01). The 10-year term runs from the date of emission. -/
def licenceExpiry (emission : Date) : Date := addYears emission licenceYears

/-- Source: DL 93/2025 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Renewal request at least 30 days before expiry; the
renewal is for an equal period (10 years). -/
def renewalRequestTimely (request expiry : Date) : Bool :=
  request.toDays + 30 ≤ expiry.toDays

/-- Source: DL 93/2025 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Expiry after renewal: one further equal period. -/
def renewedExpiry (emission : Date) : Date := addYears emission (2 * licenceYears)

/-- Source: DL 93/2025 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Last day for DGEG's decision: 30 days from receipt. -/
def decisionDeadline (receipt : Date) : Date := receipt.addDays 30

/-- Source: DL 93/2025 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Tacit approval: no decision notified by the end of
the 30-day period. -/
def tacitApproval (receipt today : Date) (decisionNotified : Bool) : Bool :=
  !decisionNotified && decide ((decisionDeadline receipt).toDays < today.toDays)

/-- Source: DL 93/2025 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Start/continue under tacit approval: written
information to DGEG, fee of art. 39 n.º 1 paid, insurance (art. 27) and EIIEL inspection (art. 16) in place. -/
def mayOperateUnderTacit (tacit informedDGEG feePaid insured inspected : Bool) : Bool :=
  tacit && informedDGEG && feePaid && insured && inspected

/-- Source: DL 93/2025 [corpo] art. 10 n.º 7 (vigor 1900-01-01). Automatic lapse: no point installed within 12 months
of emission for a reason imputable to the OPC. -/
def licenceLapsedNoInstall (emission today : Date) (anyInstalled imputableToOPC : Bool) : Bool :=
  !anyInstalled && imputableToOPC && decide ((addYears emission 1).key < today.key)

/-- A notified decision always excludes tacit approval; silence after the period always yields it. -/
theorem tacit_iff (receipt today : Date) (n : Bool) :
    tacitApproval receipt today n = true ↔
      (n = false ∧ (decisionDeadline receipt).toDays < today.toDays) := by
  unfold tacitApproval; cases n <;> simp

/-! ## Art. 11 — comunicação prévia -/

/-- Source: DL 93/2025 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Immediate start: correctly instructed communication
(insurance proof and portaria elements, n.º 2), fee paid, other legal conditions met. -/
def mayStartUnderCP (correctlyInstructed feePaid otherConditions : Bool) : Bool :=
  correctlyInstructed && feePaid && otherConditions

/-- Source: DL 93/2025 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Lapse when no point is installed within 12 months of
payment of the fee, for a reason imputable to the OPC. -/
def cpLapsedNoInstall (feePayment today : Date) (anyInstalled imputableToOPC : Bool) : Bool :=
  !anyInstalled && imputableToOPC && decide ((addYears feePayment 1).key < today.key)

/-- Source: DL 93/2025 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Effects lapse automatically 10 years after payment of
the fee. -/
def cpEffectsEnd (feePayment : Date) : Date := addYears feePayment 10

/-- Source: DL 93/2025 [corpo] art. 11 n.º 5 (vigor 1900-01-01). DGEG must order closure / cessation when legal or
regulatory rules were not complied with (successive control, at any time). -/
def dgegMustAct (rulesBreached necessary : Bool) : Bool := rulesBreached && necessary

/-- Licence and comunicação prévia have the same 10-year span, but from different triggers (emission vs. fee). -/
theorem same_span_different_trigger (d : Date) : licenceExpiry d = cpEffectsEnd d := rfl

/-! ## Art. 16 — inspections -/

/-- Source: DL 93/2025 [corpo] art. 16 n.º 4 (vigor 1900-01-01). The conformity certificate is valid five years. -/
def certificateExpiry (issue : Date) : Date := addYears issue 5

/-- Source: DL 93/2025 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Next periodic (five-yearly) inspection due date. -/
def nextInspectionDue (lastInspection : Date) : Date := addYears lastInspection 5

/-- Source: DL 93/2025 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Exploitation requires the EIIEL inspection after
installation. -/
def mayExploit (installed inspected : Bool) : Bool := installed && inspected

/-- ENSE powers over a point without certificate. -/
structure EnsePowers where
  mayCloseTemporarily : Bool
  mayCloseDefinitively : Bool
  deriving DecidableEq, Repr

/-- Source: DL 93/2025 [corpo] art. 16 n.º 6-7 (vigor 1900-01-01). Missing certificate: temporary closure; definitive
closure possible once 90 days have passed after the temporary closure without the certificate. -/
def ensePowers (certificatePresented : Bool) (tempClosure : Option Date) (today : Date) : EnsePowers :=
  if certificatePresented then ⟨false, false⟩
  else
    match tempClosure with
    | none => ⟨true, false⟩
    | some c => ⟨true, decide (c.toDays + 90 < today.toDays)⟩

/-- The certificate validity and the inspection cycle coincide: a point inspected on time is never uncertified. -/
theorem certificate_matches_cycle (d : Date) : certificateExpiry d = nextInspectionDue d := rfl

/-- Definitive closure is never available without a prior temporary closure. -/
theorem no_definitive_without_temporary (p : Bool) (t : Date) :
    (ensePowers p none t).mayCloseDefinitively = false := by
  cases p <;> rfl

/-! ## Art. 18 n.º 4 — EADME designation -/

/-- Source: DL 93/2025 [corpo] art. 18 n.º 4 (vigor 1900-01-01). The EADME is designated by despacho by 31 December
2026 (possibly by competitive procedure). -/
def eadmeDesignationTimely (d : Date) : Bool := decide (d ≤ (⟨2026, 12, 31⟩ : Date))

/-! ## Art. 20 — installation of public points -/

/-- Source: DL 93/2025 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Installation / exploitation reserved to OPC, except
points not accessible to the public. -/
def mayInstall (isOPC publiclyAccessible : Bool) : Bool := isOPC || !publiclyAccessible

/-- Source: DL 93/2025 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Public points on the public domain need a licence of
private use of the public domain. -/
def needsDomainLicence (publiclyAccessible onPublicDomain : Bool) : Bool :=
  publiclyAccessible && onPublicDomain

/-- Source: DL 93/2025 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Low-density municipalities decide within 90 days of
the request. -/
def lowDensityDecisionDeadline (entry : Date) : Date := entry.addDays 90

/-- Source: DL 93/2025 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Domain licence period equals the lapse period of the
OPC licence (10 years, art. 10 n.º 1). -/
def domainLicenceYears : Nat := licenceYears

/-- Source: DL 93/2025 [corpo] art. 20 n.º 5-6 (vigor 1900-01-01). Service-area / parking concessionaires may have
charging included in their title only if they reserve space, by tender, for other OPC. -/
def concessionAmendmentAllowed (isConcessionaire reservesSpaceForOtherOPC : Bool) : Bool :=
  isConcessionaire && reservesSpaceForOtherOPC

/-! ## Art. 23 — existing buildings -/

/-- Source: DL 93/2025 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Works in common parts need written notice at least
30 days before the intended installation date. -/
def noticeTimely (usesCommonPart : Bool) (notice installation : Date) : Bool :=
  !usesCommonPart || decide (notice.toDays + 30 ≤ installation.toDays)

/-- The five opposition grounds of n.º 3. -/
structure OppositionGrounds where
  /-- a) the administration commits to installing a shared point with the same service... -/
  sharedPointPromised : Bool
  /-- date when that shared point was actually installed, if it was -/
  sharedPointInstalledOn : Option Date
  /-- b) a shared point already exists with the same services, technology and needs -/
  sharedPointExists : Bool
  /-- c) proven risk, technical opinion delivered -/
  provenRiskWithOpinion : Bool
  /-- d) hinders circulation on common access ways -/
  hindersCirculation : Bool
  /-- e) accessibility rules not maintained -/
  accessibilityBreached : Bool

/-- Source: DL 93/2025 [corpo] art. 23 n.º 3 (vigor 1900-01-01). A ground holds; ground a) only if the shared point is
installed within 90 days of the communication. -/
def groundHolds (g : OppositionGrounds) (notice : Date) : Bool :=
  (g.sharedPointPromised &&
      match g.sharedPointInstalledOn with
      | some d => decide (d.toDays ≤ notice.toDays + 90)
      | none => false) ||
    g.sharedPointExists || g.provenRiskWithOpinion || g.hindersCirculation || g.accessibilityBreached

/-- Source: DL 93/2025 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Reading (A): votes in favour above half of the total
value of the building (permilagem). -/
def majorityOfTotalValue (votesFor totalValue : Nat) : Bool := decide (2 * votesFor > totalValue)

/-- Source: DL 93/2025 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Reading (B): more value in favour than against. -/
def simpleMajorityOfVoters (votesFor votesAgainst : Nat) : Bool := decide (votesFor > votesAgainst)

/-- Source: DL 93/2025 [corpo] art. 23 n.º 3-4 (vigor 1900-01-01). Valid opposition by the condominium administration
(reading A): a ground, a decision within 30 days of the notice, majority of the total value. -/
def validAdminOpposition (g : OppositionGrounds) (notice decision : Date)
    (votesFor totalValue : Nat) : Bool :=
  groundHolds g notice && decide (decision.toDays ≤ notice.toDays + 30) &&
    majorityOfTotalValue votesFor totalValue

/-- Source: DL 93/2025 [corpo] art. 23 n.º 3-4 (vigor 1900-01-01). Valid opposition by the owner (no majority). -/
def validOwnerOpposition (g : OppositionGrounds) (notice decision : Date) : Bool :=
  groundHolds g notice && decide (decision.toDays ≤ notice.toDays + 30)

/-- Source: DL 93/2025 [corpo] art. 23 n.º 5 (vigor 1900-01-01). Minuted decision communicated to absentees within 15
days of the deliberation; reasons required when negative. -/
def decisionFormallyValid (minuted : Bool) (deliberation communication : Date)
    (negative reasoned : Bool) : Bool :=
  minuted && decide (communication.toDays ≤ deliberation.toDays + 15) && (!negative || reasoned)

/-- Without any ground there is no valid opposition, whatever the vote. -/
theorem no_ground_no_opposition (g : OppositionGrounds) (n d : Date) (v t : Nat)
    (h : groundHolds g n = false) : validAdminOpposition g n d v t = false := by
  simp [validAdminOpposition, h]

/-- The two readings of «maioria simples do valor total do prédio» differ: 300‰ for, 100‰ against, 600‰ absent. -/
theorem opposition_majority_readings_differ :
    majorityOfTotalValue 300 1000 = false ∧ simpleMajorityOfVoters 300 100 = true := by decide

/-- The absentee communication may come up to 45 days after the notice, while the condómino may install from day 30. -/
theorem absentee_notice_can_follow_installation :
    let notice : Date := ⟨2026, 1, 1⟩
    let deliberation := notice.addDays 30
    let communication := deliberation.addDays 15
    let installation := notice.addDays 30
    noticeTimely true notice installation = true ∧
      decisionFormallyValid true deliberation communication true true = true ∧
      installation.toDays < communication.toDays := by decide

/-! ## Art. 27 — civil liability and insurance -/

/-- Source: DL 93/2025 [corpo] art. 27 n.º 4 (vigor 1900-01-01). A claim is covered if the event occurred during the
policy and was claimed up to three years after it occurred. -/
def claimCovered (policyStart policyEnd occurrence claim : Date) : Bool :=
  decide (policyStart.key ≤ occurrence.key) && decide (occurrence.key ≤ policyEnd.key) &&
    decide (occurrence.key ≤ claim.key) && decide (claim.key ≤ (addYears occurrence 3).key)

/-- Source: DL 93/2025 [corpo] art. 27 n.º 5 (vigor 1900-01-01). Cover must start with the licence or, under
comunicação prévia, with payment of the fee; proof to DGEG by 31 January of each year. -/
def proofOfPolicyTimely (year : Nat) (proof : Date) : Bool := decide (proof.key ≤ (⟨year, 1, 31⟩ : Date).key)

/-- Source: DL 93/2025 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Minimum capitals updated each 31 January by the
CPI without housing of the previous year (exact, units of 10⁻⁵ cent). -/
def updatedCapitalScaled (previous : Cents) (cpi : Rate) : Int :=
  previous * 100000 + scaled previous cpi

/-- Source: DL 93/2025 [corpo] art. 27 n.º 7 (vigor 1900-01-01). Cessation or reduction of the contract is opposable
to the injured party only if communicated to the policyholder before the accident. -/
def cessationOpposableToInjured (communicated : Option Date) (accident : Date) : Bool :=
  match communicated with
  | some c => decide (c.toDays < accident.toDays)
  | none => false

/-- Who has received the resolution notice. -/
inductive Recipient
  | dgeg
  | entidadeGestoraInformacao
  deriving DecidableEq, Repr

/-- Source: DL 93/2025 [corpo] art. 27 n.º 9 (vigor 1900-01-01). The insurer's duty: inform DGEG within 10 days of
the resolution taking effect. -/
def insurerCompliant (effect : Date) (notices : List (Recipient × Date)) : Bool :=
  notices.any fun (r, d) => r == .dgeg && decide (d.toDays ≤ effect.toDays + 10)

/-- Source: DL 93/2025 [corpo] art. 27 n.º 9 (vigor 1900-01-01). Opposability to third parties: only after receipt by
the «entidade gestora de informação da rede de pontos de carregamento». -/
def resolutionOpposable (notices : List (Recipient × Date)) (today : Date) : Bool :=
  notices.any fun (r, d) => r == .entidadeGestoraInformacao && decide (d.toDays ≤ today.toDays)

/-- Finding that depends on the reading: if the entity that art. 27 n.º 9 names last is not the
DGEG, notifying the DGEG on time never makes the resolution opposable. No defect if the two are the
same. -/
theorem insurer_compliant_but_resolution_not_opposable (effect today : Date) :
    insurerCompliant effect [(.dgeg, effect)] = true ∧
      resolutionOpposable [(.dgeg, effect)] today = false := by
  simp [insurerCompliant, resolutionOpposable]

/-- Operating status after DGEG receives the resolution notice. -/
inductive OpStatus
  | barred
  | resumed
  | licenceLapsed
  deriving DecidableEq, Repr

/-- Source: DL 93/2025 [corpo] art. 27 n.º 10-12 (vigor 1900-01-01). After receipt of the notice the OPC is barred
until it proves a new policy; it resumes on sending the proof; with no proof within 90 days the licence lapses
(literal: only for a licence holder). -/
def statusAfterNotice (hasLicence : Bool) (receipt today : Date) (proof : Option Date) : OpStatus :=
  match proof with
  | some p =>
      if p.toDays ≤ today.toDays then
        if p.toDays ≤ receipt.toDays + 90 then .resumed
        else if hasLicence then .licenceLapsed else .resumed
      else if hasLicence && receipt.toDays + 90 < today.toDays then .licenceLapsed else .barred
  | none => if hasLicence && receipt.toDays + 90 < today.toDays then .licenceLapsed else .barred

/-- Source: DL 93/2025 [corpo] art. 27 n.º 11 (vigor 1900-01-01). Strict reading: resumption only with proof sent
within the 90 days of n.º 10. -/
def resumeAllowedStrict (receipt proof : Date) : Bool := decide (proof.toDays ≤ receipt.toDays + 90)

/-- Note: an OPC under comunicação prévia is never lapsed by n.º 12 and can resume after the 90 days on the literal
reading, but not on the strict reading of n.º 11. -/
theorem cp_operator_not_lapsed_after_90_days :
    let r : Date := ⟨2027, 3, 1⟩
    statusAfterNotice false r (r.addDays 200) (some (r.addDays 150)) = .resumed ∧
      statusAfterNotice true r (r.addDays 200) (some (r.addDays 150)) = .licenceLapsed ∧
      resumeAllowedStrict r (r.addDays 150) = false := by decide

/-! ## Art. 34, 35 — coimas -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

inductive Severity | leve | grave
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 93/2025 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Light infractions: € 100–1 000 (natural), € 1 500–15 000
(legal person). -/
def frameLeve : Person → Frame
  | .singular => ⟨10000, 100000⟩
  | .coletiva => ⟨150000, 1500000⟩

/-- Source: DL 93/2025 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Grave infractions: € 300–3 000 (natural), € 4 000–40 000
(legal person). -/
def frameGrave : Person → Frame
  | .singular => ⟨30000, 300000⟩
  | .coletiva => ⟨400000, 4000000⟩

/-- Source: DL 93/2025 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Negligence halves both limits; same rule in art. 35
n.º 2. -/
def coimaFrame (s : Severity) (p : Person) (negligent : Bool) : Frame :=
  let f := match s with | .leve => frameLeve p | .grave => frameGrave p
  if negligent then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: DL 93/2025 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Negligence in grave infractions: limits halved. -/
def graveNegligentFrame (p : Person) : Frame := coimaFrame .grave p true

/-- Grave frames dominate light frames in both bounds, for every person and culpability. -/
theorem grave_dominates_leve (p : Person) (n : Bool) :
    (coimaFrame .leve p n).min ≤ (coimaFrame .grave p n).min ∧
      (coimaFrame .leve p n).max ≤ (coimaFrame .grave p n).max := by
  cases p <;> cases n <;> decide

/-- Every frame is non-empty. -/
theorem frames_nonempty (s : Severity) (p : Person) (n : Bool) :
    (coimaFrame s p n).min ≤ (coimaFrame s p n).max := by
  cases s <;> cases p <;> cases n <;> decide

/-! ## Art. 38 — distribution of proceeds -/

/-- Recipients of coima proceeds. -/
inductive ProceedsRecipient | autuante | instrucao | fundoTransportes | estado
  deriving DecidableEq, Repr

/-- Source: DL 93/2025 [corpo] art. 38 (vigor 1900-01-01). Shares in milli-percent: 15 / 15 / 10 / 60 %. -/
def proceedsShare : ProceedsRecipient → Rate
  | .autuante => 15000
  | .instrucao => 15000
  | .fundoTransportes => 10000
  | .estado => 60000

/-- The shares exhaust the proceeds. -/
theorem shares_sum_to_100 :
    proceedsShare .autuante + proceedsShare .instrucao + proceedsShare .fundoTransportes +
      proceedsShare .estado = 100000 := by decide

/-! ## Art. 43 — regulations -/

/-- Source: DL 93/2025 [corpo] art. 43 (vigor 1900-01-01). Regulations are approved within 120 days of entry into force
(the date is a parameter), except the EADME designation of art. 18 n.º 4. -/
def regulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-! ## Art. 44 — transitional provisions -/

/-- Source: DL 93/2025 [corpo] art. 44 n.º 1 (vigor 2026-08-01). End of the transitional period (also n.º 2-5, 7). -/
def transitionEnd : Date := ⟨2027, 12, 31⟩

/-- Source: DL 93/2025 [corpo] art. 44 n.º 2 (vigor 2026-08-01). Existing points stay integrated in the platform
unless the OPC communicates disintegration by 31 December 2027. -/
def remainsIntegrated (disintegrationRequest : Option Date) : Bool :=
  match disintegrationRequest with
  | some d => !decide (d.key ≤ transitionEnd.key)
  | none => true

/-- Source: DL 93/2025 [corpo] art. 44 n.º 4 (vigor 2026-08-01). The platform tariff, if passed on to the UVE, must be
itemised on the invoice. -/
def invoiceCompliant (tariffPassedOn itemised : Bool) : Bool := !tariffPassedOn || itemised

/-- Source: DL 93/2025 [corpo] art. 44 n.º 6 (vigor 2026-08-01). Payment-means obligations for existing public points
≥ 50 kW apply from 1 January 2027 (`false` = deferred by n.º 6; `true` = not deferred by this provision). -/
def paymentMeansObligationApplies (powerKW : Nat) (existingAtEntry : Bool) (today : Date) : Bool :=
  if existingAtEntry && powerKW ≥ 50 then decide ((⟨2027, 1, 1⟩ : Date).key ≤ today.key) else true

/-- Source: DL 93/2025 [corpo] art. 44 n.º 5 (vigor 2026-08-01). Registered DL 39/2010 retailers may convert to OPC /
mobility service provider by communication to DGEG until 31 December 2027. -/
def retailerConversionTimely (communication : Date) : Bool := decide (communication.key ≤ transitionEnd.key)

/-- Silence keeps a point integrated; a late request does too. -/
theorem silence_or_late_keeps_integrated :
    remainsIntegrated none = true ∧ remainsIntegrated (some ⟨2028, 1, 1⟩) = true ∧
      remainsIntegrated (some ⟨2027, 12, 31⟩) = false := by decide

/-- The n.º 6 deferral starts exactly at 50 kW: a 49 kW existing point is not deferred by it, a 50 kW one is. -/
theorem fifty_kw_cliff :
    paymentMeansObligationApplies 49 true ⟨2026, 9, 1⟩ = true ∧
      paymentMeansObligationApplies 50 true ⟨2026, 9, 1⟩ = false := by decide

end Law.Acts.DL_93_2025.P007
