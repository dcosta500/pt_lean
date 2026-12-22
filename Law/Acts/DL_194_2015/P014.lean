import Law.Common

/-!
# DL 194/2015 [anexo] — technical systems of commerce and services buildings (arts. 41, 44, 47, 49, 54)

## Articles formalized
* art. 41 — new buildings: documentation, installer, reception (> 25 kW), maintenance plan, TIM follow-up,
  written proof, changes, and the n.º 9 exemptions (< 250 kW at licence date; inactive with systems deactivated).
* art. 44 — ventilation in major interventions: art. 40 requirements, alternative solutions with the
  fresh-air flow floor reduced by 30 %, GES change-recording duties.
* art. 47 — existing commerce/services buildings: efficiency requirements only on intervention; periodic energy
  assessment every 8 years (GES) or 10 years (non-GES within art. 3 n.º 3 b), after an SCE certificate);
  exemptions; record retention of at least 8 years.
* art. 49 — existing buildings: maintenance plan, TIM follow-up, written contract, changes, n.º 5 exemptions.
* art. 54 — revocation of DL 78/2006, 79/2006, 80/2006, with listed provisions revoked only when the
  replacing diploma enters into force.

## Modelling choices and readings
* Thermal power is in **watts** (`Nat`), so 25 kW = 25 000 W and 250 kW = 250 000 W; the thresholds are a
  structure (`PowerThresholds`) because arts. 41 n.º 10 and 49 n.º 6 let a portaria update them.
* Art. 41 n.º 9 a) measures power "à data da emissão da respetiva licença de utilização", n.º 4 "instalada
  ou prevista": a single input `powerW` is used for both.
* Judgment facts (inviability recognised by the SCE managing entity, justification, indoor-air quality not
  compromised) are `Bool` inputs.
* GES (art. 2 ff)) and art. 3 n.º 3 b) are defined locally with their own `Source:` lines.

## Findings
None.

## Notes (not findings)
* This anexo republishes DL 118/2013 (decreto art. 7), which DL 101-D/2020 art. 45 a) revoked («O
  Decreto-Lei n.º 118/2013, de 20 de agosto, na sua redação atual»), with effect from «1 de julho
  de 2021» (art. 46 n.º 2). The DB still prints the anexo as in force.
* `Art41.tim_without_written_proof` and `Art49.tim_without_written_contract` were listed as a
  finding and are withdrawn, because the regime is revoked. In the republished text, the
  exemptions of art. 41 n.º 9 a) and art. 49 n.º 5 a) keep the duty to have a TIM (art. 41 n.º 6
  a), art. 49 n.º 2 a)) for buildings of 25 to 250 kW, but not the written document that proves it
  (art. 41 n.º 7, art. 49 n.º 3).
* `Art49.existing_plan_but_new_exempt`: art. 49 n.º 5 exempts existing buildings only from n.os 2 to 4, so the
  maintenance plan of n.º 1 binds every existing building, while art. 41 n.º 9 exempts new buildings < 250 kW
  from the plan (n.º 5). Policy asymmetry, recorded as a note.
* Art. 41 n.º 6 speaks of "edifícios novos" (not only commerce/services), unlike n.os 5 and 8; modelled literally.
* Art. 44 n.º 3 opens "Nas situações descritas no número anterior" (n.º 2) but its a) refers to n.º 1; harmless.
* Art. 47 n.º 5 refers to "n.os 1 e 4 do mesmo número" (art. 3 n.º 3 has only alíneas); read as art. 3
  n.os 1 and 4; the certificate is modelled as a `Bool` input.
* Art. 54 n.º 2 h)–j) defer the revocation of a portaria and two despachos that n.º 1 does not list; they are
  modelled as falling only when the replacing diploma is in force. Art. 54 n.º 2 c) is ambiguous
  ("Artigos 14.º a 17.º ... previstas e punidas nos termos das alíneas c), d), e) e f)"): both readings are
  given and `Art54.readings_differ` shows where they part.

## Left out
The content of arts. 37, 40, 43 and the portarias/DGEG procedures they refer to.
-/

namespace Law.Acts.DL_194_2015.P014

/-- Power thresholds of arts. 41 n.os 4, 9 and 49 n.º 5, in watts (updatable by portaria). -/
structure PowerThresholds where
  low : Nat   -- 25 kW
  high : Nat  -- 250 kW

/-- Source: DL 194/2015 [anexo] art. 41 n.º 4 (vigor 1900-01-01). Reception threshold 25 kW and exemption
threshold 250 kW (n.º 9 a)), in watts. -/
def statutory : PowerThresholds := ⟨25000, 250000⟩

/-! ## Art. 41 — new buildings -/
namespace Art41

structure NewBuilding where
  commerceServices : Bool
  installsClimatisation : Bool
  /-- nominal thermal power for climatisation, installed or planned, at licence date (W) -/
  powerW : Nat
  /-- in operation at the SCE assessment date -/
  inOperation : Bool
  systemsDeactivated : Bool
  /-- other qualified technicians are required by other legislation (n.º 6 b)) -/
  otherTechRequired : Bool

variable (t : PowerThresholds := statutory)

/-- Source: DL 194/2015 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Manufacturer/installer must hand over
Portuguese technical documentation and ensure identification plates: new commerce/services buildings. -/
def documentationDuty (b : NewBuilding) : Bool := b.commerceServices

/-- Source: DL 194/2015 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Climatisation in new commerce/services
buildings must be installed by a team including a TIM linked to an IMPIC-qualified firm, and registered. -/
def qualifiedInstallerDuty (b : NewBuilding) : Bool := b.commerceServices && b.installsClimatisation

/-- Source: DL 194/2015 [anexo] art. 41 n.º 4 (vigor 1900-01-01). Reception of the installations when the
installed or planned climatisation power exceeds 25 kW (any new building). -/
def receptionRequired (b : NewBuilding) : Bool := decide (b.powerW > t.low)

/-- Source: DL 194/2015 [anexo] art. 41 n.º 9 a) (vigor 1900-01-01). Exemption: power below 250 kW at licence. -/
def exemptA (b : NewBuilding) : Bool := decide (b.powerW < t.high)

/-- Source: DL 194/2015 [anexo] art. 41 n.º 9 b) (vigor 1900-01-01). Exemption: not in operation and technical
systems deactivated at the SCE assessment date. -/
def exemptB (b : NewBuilding) : Bool := !b.inOperation && b.systemsDeactivated

def exempt (b : NewBuilding) : Bool := exemptA t b || exemptB b

/-- Source: DL 194/2015 [anexo] art. 41 n.º 5 (vigor 1900-01-01). Maintenance plan (premises at design, plan
drawn up by a TIM before entry into operation) for new commerce/services buildings not exempted by n.º 9. -/
def maintenancePlanRequired (b : NewBuilding) : Bool := b.commerceServices && !exempt t b

/-- Source: DL 194/2015 [anexo] art. 41 n.º 6 a) (vigor 1900-01-01). TIM follow-up during operation of new
buildings; under n.º 9 a) it survives for installations above 25 kW; n.º 9 b) removes it. -/
def timRequired (b : NewBuilding) : Bool :=
  !exemptB b && (!exemptA t b || decide (b.powerW > t.low))

inductive Responsible | tim | otherTechnician deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 41 n.º 6 b) (vigor 1900-01-01). When other legislation requires other
qualified technicians, their action and responsibility prevail over the TIM's. -/
def prevailing (b : NewBuilding) : Responsible :=
  if b.otherTechRequired then .otherTechnician else .tim

/-- Source: DL 194/2015 [anexo] art. 41 n.º 7 (vigor 1900-01-01). Written document proving the TIM's engagement;
exempted, with the rest of n.os 5–8, by n.º 9. -/
def writtenProofRequired (b : NewBuilding) : Bool := timRequired t b && !exempt t b

/-- Source: DL 194/2015 [anexo] art. 41 n.º 8 (vigor 1900-01-01). Changes to technical systems must meet
art. 37 n.º 1, be recorded in the occurrence book / documentation, and be followed by the TIM. -/
def changeDutiesApply (commerceServices isNew : Bool) (b : NewBuilding) : Bool :=
  commerceServices && (!isNew || !exempt t b)

/-- Reception (n.º 4) and the surviving TIM duty (n.º 9 a)) use the same 25 kW line. -/
theorem reception_iff_tim_when_exemptA (b : NewBuilding)
    (ha : exemptA statutory b = true) (hb : exemptB b = false) :
    receptionRequired statutory b = timRequired statutory b := by
  simp [timRequired, receptionRequired, ha, hb]

/-- In the republished text, between 25 kW and 250 kW a building in operation needs a TIM but no
written proof of it. The regime is revoked: see the notes. -/
theorem tim_without_written_proof (b : NewBuilding)
    (h1 : 25000 < b.powerW) (h2 : b.powerW < 250000) (hop : b.inOperation = true) :
    timRequired statutory b = true ∧ writtenProofRequired statutory b = false := by
  simp [timRequired, writtenProofRequired, exempt, exemptA, exemptB, statutory, hop, h1, h2]

/-- At or above 250 kW every n.º 5–8 duty applies to an operating commerce/services building. -/
theorem large_building_full_duties (b : NewBuilding) (hc : b.commerceServices = true)
    (h : 250000 ≤ b.powerW) (hop : b.inOperation = true) :
    maintenancePlanRequired statutory b = true ∧ timRequired statutory b = true ∧
    writtenProofRequired statutory b = true := by
  have : ¬ b.powerW < 250000 := by omega
  simp [maintenancePlanRequired, timRequired, writtenProofRequired, exempt, exemptA, exemptB,
    statutory, hc, hop, this]

end Art41

/-! ## Art. 44 — ventilation in interventions -/
namespace Art44

/-- Source: DL 194/2015 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Major intervention on the ventilation system
of a commerce/services building: the art. 40 new-building requirements apply in the intervened spaces. -/
def art40Applies (commerceServices majorIntervention onVentilation : Bool) : Bool :=
  commerceServices && majorIntervention && onVentilation

/-- Source: DL 194/2015 [anexo] art. 44 n.º 3 b) (vigor 1900-01-01). Fresh-air flow `q` meets the floor when it
is at least 70 % (a 30 % reduction) of the value `v` from the chosen method (same units, e.g. m3/h). -/
def reducedFlowOk (q v : Nat) : Bool := decide (100 * q ≥ 70 * v)

structure Alternative where
  inviabilityRecognised : Bool    -- technical/functional/economic, recognised by the SCE managing entity
  excludedRequirement : Bool      -- requirement of art. 33 n.º 3 c) (outside the derogation)
  justified : Bool                -- a)
  flowDelivered : Nat
  flowMethodValue : Nat
  iaqNotCompromised : Bool        -- b) "desde que não comprometa uma boa qualidade do ar interior"
  limitationsInCertificate : Bool -- c)

/-- Source: DL 194/2015 [anexo] art. 44 n.º 3 (vigor 1900-01-01). The project author may adopt alternative
solutions only under recognised inviability, outside art. 33 n.º 3 c), with conditions a)–c). -/
def alternativeAllowed (a : Alternative) : Bool :=
  a.inviabilityRecognised && !a.excludedRequirement && a.justified &&
  reducedFlowOk a.flowDelivered a.flowMethodValue && a.iaqNotCompromised && a.limitationsInCertificate

/-- Source: DL 194/2015 [anexo] art. 44 n.º 4 (vigor 1900-01-01). For a GES under intervention, changes must be
recorded and followed by the building's TIM (who updates the maintenance plan). -/
def gesChangesCompliant (ges recorded timFollowed : Bool) : Bool := !ges || (recorded && timFollowed)

/-- The reduced floor is never stricter than the full method value, and is satisfied by 70 % exactly. -/
theorem full_flow_ok (v : Nat) : reducedFlowOk v v = true := by
  simp [reducedFlowOk]; omega

theorem seventy_percent_ok (v : Nat) : reducedFlowOk (7 * v / 10 + (if 7 * v % 10 = 0 then 0 else 1)) v = true := by
  simp only [reducedFlowOk, decide_eq_true_eq]; split <;> omega

end Art44

/-! ## Art. 47 — existing buildings: periodic energy assessment -/
namespace Art47

/-- Source: DL 194/2015 [anexo] art. 2 ff) (vigor 1900-01-01). GES: useful floor area (excluding complementary
spaces) of at least 1000 m2, or 500 m2 for shopping centres, hyper/supermarkets and indoor pools. -/
def isGES (areaM2 : Nat) (specialType : Bool) : Bool :=
  decide (areaM2 ≥ (if specialType then 500 else 1000))

/-- Source: DL 194/2015 [anexo] art. 3 n.º 3 b) (vigor 1900-01-01). Publicly owned, with area occupied by a
public entity and frequently visited by the public above 500 m2, or above 250 m2 from 2015-07-01. -/
def inArt3n3b (publicOwned : Bool) (publicAreaM2 : Nat) (d : Law.Date) : Bool :=
  publicOwned && decide (publicAreaM2 > (if (⟨2015, 7, 1⟩ : Law.Date) ≤ d then 250 else 500))

structure Existing where
  areaM2 : Nat
  specialType : Bool
  publicOwned : Bool
  publicAreaM2 : Nat
  inOperation : Bool
  systemsDeactivated : Bool
  sceCertificateIssued : Bool

/-- Source: DL 194/2015 [anexo] art. 47 n.º 1 (vigor 2015-11-26). Existing commerce/services buildings face
technical-system efficiency requirements only when under intervention (art. 43). -/
def efficiencyRequirementsApply (underIntervention : Bool) : Bool := underIntervention

/-- Source: DL 194/2015 [anexo] art. 47 n.º 3 (vigor 2015-11-26). No periodic assessment: PES outside art. 3
n.º 3 b), and buildings not in operation with deactivated systems at the SCE assessment date. -/
def exemptFromAssessment (b : Existing) (d : Law.Date) : Bool :=
  (!isGES b.areaM2 b.specialType && !inArt3n3b b.publicOwned b.publicAreaM2 d) ||
  (!b.inOperation && b.systemsDeactivated)

/-- Source: DL 194/2015 [anexo] art. 47 n.º 4 (vigor 2015-11-26). GES: assessment every 8 years.
Source: DL 194/2015 [anexo] art. 47 n.º 5 (vigor 2015-11-26). Non-GES within art. 3 n.º 3 b), after an SCE
certificate: every 10 years. `none` = no periodic assessment due. -/
def periodYears (b : Existing) (d : Law.Date) : Option Nat :=
  if exemptFromAssessment b d then none
  else if isGES b.areaM2 b.specialType then some 8
  else if b.sceCertificateIssued then some 10
  else none

/-- Source: DL 194/2015 [anexo] art. 47 n.º 4 b) (vigor 2015-11-26). Supporting information of the assessment
report must remain available for at least 8 years. -/
def retentionOk (yearsKept : Nat) : Bool := decide (yearsKept ≥ 8)

/-- Larger buildings (GES) are assessed more often than public non-GES buildings. -/
theorem ges_more_frequent (b c : Existing) (d : Law.Date) (n m : Nat)
    (hb : periodYears b d = some n) (hc : periodYears c d = some m)
    (gb : isGES b.areaM2 b.specialType = true) (gc : isGES c.areaM2 c.specialType = false) : n < m := by
  unfold periodYears at hb hc
  split at hb <;> split at hc <;> simp_all <;> (try obtain ⟨_, rfl⟩ := hc) <;> omega

/-- Records kept for the minimum period last until the next GES assessment is due. -/
theorem retention_covers_ges_period (k : Nat) (h : retentionOk k = true) : k ≥ 8 := by
  simpa [retentionOk] using h

/-- The art. 3 n.º 3 b) area line drops from 500 to 250 m2 on 2015-07-01: a 300 m2 public building is in on
that day and out the day before. -/
theorem threshold_cliff :
    inArt3n3b true 300 ⟨2015, 7, 1⟩ = true ∧ inArt3n3b true 300 ⟨2015, 6, 30⟩ = false := by decide

end Art47

/-! ## Art. 49 — existing buildings: maintenance and TIM -/
namespace Art49

structure ExistingBuilding where
  powerW : Nat
  inOperation : Bool
  systemsDeactivated : Bool

/-- Source: DL 194/2015 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Every existing commerce/services building must
have an updated maintenance plan (not covered by the n.º 5 exemption). -/
def maintenancePlanRequired (_ : ExistingBuilding) : Bool := true

/-- Source: DL 194/2015 [anexo] art. 49 n.º 5 (vigor 1900-01-01). Exemption from n.os 2–4: power below 250 kW
(a)), or not in operation with deactivated systems (b)). -/
def exemptA (t : PowerThresholds) (b : ExistingBuilding) : Bool := decide (b.powerW < t.high)
def exemptB (b : ExistingBuilding) : Bool := !b.inOperation && b.systemsDeactivated

/-- Source: DL 194/2015 [anexo] art. 49 n.º 2 (vigor 1900-01-01). TIM follow-up during operation (other required
technicians prevail, b)); survives the n.º 5 a) exemption above 25 kW. -/
def timRequired (t : PowerThresholds) (b : ExistingBuilding) : Bool :=
  !exemptB b && (!exemptA t b || decide (b.powerW > t.low))

/-- Source: DL 194/2015 [anexo] art. 49 n.º 3 (vigor 1900-01-01). Written contract for the TIM's follow-up.
Source: DL 194/2015 [anexo] art. 49 n.º 4 (vigor 1900-01-01). Change duties (art. 37 n.º 1, art. 41 n.os 1–3,
recording, TIM follow-up) — both exempted by n.º 5. -/
def contractAndChangeDuties (t : PowerThresholds) (b : ExistingBuilding) : Bool :=
  !exemptA t b && !exemptB b

/-- In the republished text, an operating existing building of 25–250 kW needs a TIM but no
written contract. The regime is revoked: see the notes. -/
theorem tim_without_written_contract (b : ExistingBuilding)
    (h1 : 25000 < b.powerW) (h2 : b.powerW < 250000) (hop : b.inOperation = true) :
    timRequired statutory b = true ∧ contractAndChangeDuties statutory b = false := by
  simp [timRequired, contractAndChangeDuties, exemptA, exemptB, statutory, hop, h1, h2]

/-- Note: an existing 100 kW building needs a maintenance plan; a new one of the same power does not. -/
theorem existing_plan_but_new_exempt :
    maintenancePlanRequired ⟨100000, true, false⟩ = true ∧
    Art41.maintenancePlanRequired statutory ⟨true, true, 100000, true, false, false⟩ = false := by
  decide

end Art49

/-! ## Art. 54 — revocations -/
namespace Art54

inductive Provision
  | dl78 (art para alinea : Nat)    -- alinea 0 = none; a) = 1, …
  | dl79 (art : Nat)
  | dl79Annex (n : Nat)             -- roman numeral as Nat (X = 10)
  | dl80 (art para : Nat)
  | portaria835_2007
  | despacho10250_2008Annexes
  | despacho14076_2010
  deriving DecidableEq, Repr

/-- Source: DL 194/2015 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Provisions whose revocation takes effect
only when a diploma regulating the same matter enters into force. Reading of c) limited to the parts it names
(art. 14 n.º 1 c)–f), art. 15 n.os 1, 3, 4, arts. 16–17). -/
def deferredNarrow : Provision → Bool
  | .dl78 a p l => a == 7 || a == 12 || a == 16 || a == 17 ||
      (a == 14 && p == 1 && 3 ≤ l && l ≤ 6) || (a == 15 && (p == 1 || p == 3 || p == 4))
  | .dl79 a => a == 21 || a == 22
  | .dl79Annex n => n == 10
  | .dl80 a p => a == 13 || (a == 18 && p == 1)
  | _ => true

/-- Reading of art. 54 n.º 2 c) in which arts. 14–17 of DL 78/2006 are deferred as a whole. -/
def deferredWide : Provision → Bool
  | .dl78 a _ _ => a == 7 || a == 12 || (14 ≤ a && a ≤ 17)
  | p => deferredNarrow p

/-- Source: DL 194/2015 [anexo] art. 54 n.º 1 (vigor 1900-01-01). DL 78/2006, 79/2006 and 80/2006 are revoked;
deferred provisions (n.º 2) fall only once their replacement is in force. -/
def revoked (deferred : Provision → Bool) (actInForce : Bool) (replaced : Provision → Bool)
    (p : Provision) : Bool :=
  actInForce && (!deferred p || replaced p)

/-- The two readings of n.º 2 c) part on, e.g., DL 78/2006 art. 14 n.º 1 a): revoked at once only under the
narrow reading. -/
theorem readings_differ :
    revoked deferredNarrow true (fun _ => false) (.dl78 14 1 1) = true ∧
    revoked deferredWide true (fun _ => false) (.dl78 14 1 1) = false := by decide

/-- Whatever the reading, a non-listed provision of the three DLs falls with the act's entry into force. -/
theorem nonlisted_revoked (r : Provision → Bool) : revoked deferredWide true r (.dl79 1) = true := by
  simp [revoked, deferredWide, deferredNarrow]

end Art54

end Law.Acts.DL_194_2015.P014
