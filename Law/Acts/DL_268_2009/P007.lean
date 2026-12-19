import Law.Common

/-!
# DL 268/2009 (recintos itinerantes e improvisados): installation, inspections, licences, transitional rules

## Articles formalized
* 6 (autorização da instalação, itinerant venues): 3-day decision after the fee is paid, authorization or refusal
  listing the non-conformities, vistoria (if deemed necessary) stated in the authorization and done at the latest by
  delivery of the licence.
* 10 (inspecções): initial, annual and seasonal inspections, shorter intervals set by the last inspector,
  extraordinary inspections, dispensation of the annual inspection in a year with an extraordinary one, who requests
  them, the 3-day deadline after assembly (unless otherwise agreed).
* 11 (certificados): certificate iff conformity, otherwise report and re-inspection after correction, 3-day delivery.
* 13 (licença de funcionamento, itinerant): 3 days after delivery of the certificate, the extra condition when only the
  old certificate came with the request, partial licence, validity and single renewal.
* 16 (aprovação, improvised venues): 5-day decision, approval is the licence, vistoria or certificate/termo, validity
  and single renewal.
* 26 (transitional choice of candidate inspection bodies): only within one year of entry into force and only while no
  accredited body exists.
* 30 (entrada em vigor): 30 days after publication (DR of 2009-09-29), i.e. 2009-10-29.

## Modelling choices and readings
* Deadlines are kept as day offsets (`Nat`) from their trigger; whether the "dias" are business or calendar days is
  not said in these articles and is not decided here (the 30 days of art. 30 are counted as calendar days, as for
  the entry into force of acts).
* Judgment facts ("considere necessária a realização de vistoria", "por razões de segurança", conformity with the
  technical standards, "susceptíveis de afectar a integridade") are `Bool` inputs.
* 10 n.º 1: "inspecções periódicas anuais" is read as one per calendar year (n.º 2 and n.º 5 count by "ano civil").
* 10 n.º 5 dispenses only "a inspecção anual prevista nos n.os 1 e 2": a shorter interval set under n.º 3 and the
  first inspection of n.º 1 are not dispensed (`extraordinary_does_not_dispense_shorter_interval`).
* 13 n.º 4 / 16 n.º 5: total operating period with the single renewal is at most twice the requested period
  (`licence_total_le_double`).

## Notes (not findings)
* 6 n.º 2 refers to the "licença de funcionamento prevista no artigo 12.º"; the licence is regulated in art. 13
  (art. 12 is the termo de responsabilidade). The vistoria deadline is unaffected: it is the licence delivery.
* 13 n.º 1 refers to "o certificado de inspecção referido no n.º 3 do artigo 10.º"; art. 10 n.º 3 is about shorter
  inspection intervals and mentions no certificate, the certificate being that of art. 11 n.º 1. The rule (3 days
  after the certificate is delivered) is unaffected.
* 10 n.º 2 (seasonal: inspection before the first "instalação e entrada em funcionamento") and n.º 7 (inspection
  within 3 days after "montagem") are compatible: the inspection follows assembly but precedes operation.
* Itinerant (art. 6) gets a 3-day decision and improvised (art. 16) a 5-day one (`improvised_decision_longer`).

## Left out
* Art. 22 (competence of ASAE, distribution of coima proceeds under the RJCE): triaged `organisational`.
* Art. 26 n.º 2 (publication on the IPAC website) has nothing to compute.
-/

namespace Law.Acts.DL_268_2009.P007

open Law

/-! ## Art. 6: authorization of installation (itinerant venues) -/

/-- Source: DL 268/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Days to communicate the decision, counted from payment of the fee. -/
def itinerantDecisionDays : Nat := 3

/-- Outcome communicated to the promoter (art. 6 n.º 1 a)-b)); a refusal lists the unmet provisions. -/
inductive InstallDecision where
  | authorized (vistoria : Bool)
  | refused (nonConformities : List String)
  deriving Repr

/-- Source: DL 268/2009 [decreto] art. 6 n.º 1-2 (vigor 1900-01-01). The decision: no analysis before the fee is paid;
authorization iff conformity, with the vistoria recorded in it when the licensing body deems it necessary; otherwise
refusal identifying the non-conformities. -/
def itinerantDecision (feePaid conforms vistoriaNeeded : Bool) (nonConf : List String) :
    Option InstallDecision :=
  if !feePaid then none
  else if conforms then some (.authorized vistoriaNeeded)
  else some (.refused nonConf)

/-- Source: DL 268/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The decision is on time iff communicated within 3 days of payment. -/
def itinerantDecisionOnTime (paidDay communicatedDay : Nat) : Bool :=
  paidDay ≤ communicatedDay && communicatedDay ≤ paidDay + itinerantDecisionDays

/-- Source: DL 268/2009 [decreto] art. 6 n.º 2 (vigor 1900-01-01). A vistoria, when required, must be done at the latest by delivery of the licence. -/
def vistoriaOnTime (vistoriaDay licenceDeliveryDay : Nat) : Bool :=
  vistoriaDay ≤ licenceDeliveryDay

theorem no_decision_without_fee (c v : Bool) (l : List String) :
    itinerantDecision false c v l = none := rfl

/-! ## Art. 10: inspections of amusement equipment -/

/-- Facts about one piece of equipment in one calendar year. -/
structure EquipYear where
  firstInstallation : Bool    -- n.º 1: first installation and entry into operation this year
  seasonal : Bool             -- n.º 2
  operatesThisYear : Bool
  shorterIntervalDue : Bool   -- n.º 3: interval set by the last inspecting body has elapsed
  integrityEvent : Bool       -- n.º 4: repair/modification affecting integrity or unknown breakdown
  deriving Repr

/-- Source: DL 268/2009 [decreto] art. 10 n.º 4 (vigor 1900-01-01). An extraordinary inspection is required. -/
def extraordinaryRequired (e : EquipYear) : Bool := e.integrityEvent

/-- Source: DL 268/2009 [decreto] art. 10 n.º 1, 2, 5 (vigor 1900-01-01). The annual (or, for seasonal equipment, the
pre-first-installation) inspection is required in this calendar year, unless an extraordinary inspection takes place
this year (n.º 5). The year of first installation is covered by the initial inspection. -/
def annualRequired (e : EquipYear) : Bool :=
  e.operatesThisYear && !e.firstInstallation && !extraordinaryRequired e

/-- Source: DL 268/2009 [decreto] art. 10 n.º 1, 3 (vigor 1900-01-01). Inspections that are never dispensed by n.º 5:
the initial inspection and a shorter interval set for safety reasons. -/
def nonDispensableRequired (e : EquipYear) : Bool :=
  e.firstInstallation || e.shorterIntervalDue

/-- Some inspection is required this year (n.º 1-5). -/
def inspectionRequired (e : EquipYear) : Bool :=
  nonDispensableRequired e || annualRequired e || extraordinaryRequired e

/-- Source: DL 268/2009 [decreto] art. 10 n.º 2 (vigor 1900-01-01). For seasonal equipment the yearly inspection must
precede the first installation and entry into operation in that calendar year. -/
def seasonalTimingOk (e : EquipYear) (inspectionDay firstOperationDay : Nat) : Bool :=
  !e.seasonal || inspectionDay ≤ firstOperationDay

/-- Who may request (n.º 6): the owner, lessee or concessionaire ("administrador do equipamento"). -/
inductive Requester where
  | owner | lessee | concessionaire | other
  deriving DecidableEq, Repr

/-- Source: DL 268/2009 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Inspections under n.º 1-4 are requested by the equipment administrator. -/
def validRequester : Requester → Bool
  | .other => false
  | _ => true

/-- Source: DL 268/2009 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Default deadline: 3 days after assembly. -/
def inspectionDaysAfterAssembly : Nat := 3

/-- Source: DL 268/2009 [decreto] art. 10 n.º 7-8 (vigor 1900-01-01). The inspection is on time iff done within 3
days after assembly, or within a contractually agreed period. Subcontracting under n.º 8 does not change the
deadline nor the price quoted to the administrator. -/
def inspectionOnTime (assemblyDay inspectionDay : Nat) (contractDays : Option Nat) : Bool :=
  assemblyDay ≤ inspectionDay &&
    inspectionDay ≤ assemblyDay + contractDays.getD inspectionDaysAfterAssembly

/-- n.º 5 never removes the inspection owed under n.º 3. -/
theorem extraordinary_does_not_dispense_shorter_interval (e : EquipYear)
    (h : e.shorterIntervalDue = true) : inspectionRequired e = true := by
  simp [inspectionRequired, nonDispensableRequired, h]

/-- In a year with an integrity event the annual inspection is dispensed, but an inspection is still required. -/
theorem integrity_event_replaces_annual (e : EquipYear) (h : e.integrityEvent = true) :
    annualRequired e = false ∧ inspectionRequired e = true := by
  simp [annualRequired, inspectionRequired, extraordinaryRequired, h]

/-- Every operating year has at least one inspection. -/
theorem operating_year_inspected (e : EquipYear) (h : e.operatesThisYear = true) :
    inspectionRequired e = true := by
  cases e with
  | mk f s o sh i =>
    simp at h; subst h
    cases f <;> cases sh <;> cases i <;>
      simp [inspectionRequired, nonDispensableRequired, annualRequired, extraordinaryRequired]

/-! ## Art. 11: inspection certificates and reports -/

inductive InspectionOutput where
  | certificate
  | report (deficiencies : List String)
  deriving Repr

/-- Source: DL 268/2009 [decreto] art. 11 n.º 1-2 (vigor 1900-01-01). Certificate iff the equipment conforms with the
technical and safety standards of art. 9; otherwise a report listing the deficiencies, with a new inspection after
correction by the administrator. -/
def inspectionOutput (conforms : Bool) (defs : List String) : InspectionOutput :=
  if conforms then .certificate else .report defs

/-- Source: DL 268/2009 [decreto] art. 11 n.º 2 (vigor 1900-01-01). A new inspection is due only after a report and once the deficiencies are corrected. -/
def reinspectionDue (o : InspectionOutput) (corrected : Bool) : Bool :=
  match o with
  | .certificate => false
  | .report _ => corrected

/-- Source: DL 268/2009 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Certificate or report delivered within 3 days after the inspection. -/
def certificateDeliveryDays : Nat := 3

/-- Source: DL 268/2009 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Breach of the duty to hold and show the last certificate when asked. -/
def showDutyBreached (asked holdsAndShowsLast : Bool) : Bool := asked && !holdsAndShowsLast

/-! ## Art. 13: operating licence (itinerant venues) -/

/-- Source: DL 268/2009 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The mayor issues the licence within 3 days after the applicant delivers the inspection certificate. -/
def licenceDaysAfterCertificate : Nat := 3

/-- Source: DL 268/2009 [decreto] art. 13 n.º 1-2 (vigor 1900-01-01). The licence may be issued only after delivery of
the certificate; when only the last (earlier) certificate came with the request (art. 5 n.º 3 e)), only after a termo
de responsabilidade or a new certificate of art. 11 n.º 1 is delivered. -/
def licenceIssuable (certificateDelivered onlyOldCertWithRequest termoOrNewCertDelivered : Bool) : Bool :=
  if onlyOldCertWithRequest then termoOrNewCertDelivered else certificateDelivered

/-- Source: DL 268/2009 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Latest day for issuing the licence. -/
def licenceDeadline (deliveryDay : Nat) : Nat := deliveryDay + licenceDaysAfterCertificate

/-- Source: DL 268/2009 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Partial licence: only equipment found conforming may operate. -/
def mayOperate (licensed conforming : Bool) : Bool := licensed && conforming

/-- Source: DL 268/2009 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The licence is partial iff some but not all equipment conforms. -/
def licencePartial (conf : List Bool) : Bool := conf.any id && !conf.all id

/-- Source: DL 268/2009 [decreto] art. 13 n.º 4 (vigor 1900-01-01) and art. 16 n.º 5 (vigor 1900-01-01). Licence valid
for the requested event period; at most one renewal, for the same period. Returns the total operating period. -/
def licenceTotalPeriod (requested renewals : Nat) : Option Nat :=
  if renewals ≤ 1 then some (requested * (1 + renewals)) else none

theorem licence_total_le_double (p r t : Nat) (h : licenceTotalPeriod p r = some t) : t ≤ 2 * p := by
  unfold licenceTotalPeriod at h
  split at h
  · cases h
    have : r = 0 ∨ r = 1 := by omega
    rcases this with rfl | rfl <;> simp <;> omega
  · cases h

theorem second_renewal_refused (p r : Nat) (h : 2 ≤ r) : licenceTotalPeriod p r = none := by
  simp [licenceTotalPeriod]; omega

/-- Worst-case chain for an itinerant venue, from assembly: inspection (art. 10 n.º 7, default), certificate
(art. 11 n.º 3), then — counted from the applicant's delivery — the licence (art. 13 n.º 1). -/
theorem itinerant_chain (assembly inspection certDelivered delivery licence : Nat)
    (h1 : inspectionOnTime assembly inspection none = true)
    (h2 : certDelivered ≤ inspection + certificateDeliveryDays)
    (h3 : delivery = certDelivered)
    (h4 : licence ≤ licenceDeadline delivery) : licence ≤ assembly + 9 := by
  simp [inspectionOnTime, inspectionDaysAfterAssembly, Option.getD] at h1
  simp [licenceDeadline, licenceDaysAfterCertificate] at h4
  simp [certificateDeliveryDays] at h2
  omega

/-! ## Art. 16: approval (improvised venues) -/

/-- Source: DL 268/2009 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Days to communicate the decision, counted from payment of the fee. -/
def improvisedDecisionDays : Nat := 5

/-- Source: DL 268/2009 [decreto] art. 16 n.º 1-4 (vigor 1900-01-01). Decision for improvised venues: none before the
fee is paid; approval iff conformity (and the approval itself is the operating licence, n.º 2), recording a vistoria
if deemed necessary (n.º 3); where amusement equipment is installed the body may instead ask for the certificate or
termo de responsabilidade (n.º 4). Returns `(approved = licensed, vistoria, certificateInstead)`. -/
def improvisedDecision (feePaid conforms vistoriaNeeded hasEquipment askCertInstead : Bool) :
    Option (Bool × Bool × Bool) :=
  if !feePaid then none
  else if conforms then
    let instead := hasEquipment && askCertInstead && vistoriaNeeded
    some (true, vistoriaNeeded && !instead, instead)
  else some (false, false, false)

/-- Source: DL 268/2009 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The decision is on time iff communicated within 5 days of payment. -/
def improvisedDecisionOnTime (paidDay communicatedDay : Nat) : Bool :=
  paidDay ≤ communicatedDay && communicatedDay ≤ paidDay + improvisedDecisionDays

theorem improvised_decision_longer (p c : Nat) (h : itinerantDecisionOnTime p c = true) :
    improvisedDecisionOnTime p c = true := by
  simp [itinerantDecisionOnTime, improvisedDecisionOnTime, itinerantDecisionDays,
    improvisedDecisionDays] at *
  omega

/-- The substitution of n.º 4 is available only where there is amusement equipment. -/
theorem cert_instead_needs_equipment (c v a : Bool) :
    improvisedDecision true c v false a = some (c, c && v, false) := by
  cases c <;> cases v <;> simp [improvisedDecision]

/-! ## Art. 30 and 26: entry into force and transitional choice -/

/-- Source: DL 268/2009 [decreto] art. 30 (vigor 1900-01-01). Publication date (DR n.º 189/2009 of 2009-09-29) plus 30 days. -/
def publication : Date := ⟨2009, 9, 29⟩

/-- Source: DL 268/2009 [decreto] art. 30 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2009, 10, 29⟩ := by decide +kernel

/-- Source: DL 268/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). IPAC may invite candidate bodies only within one
year of entry into force (read as up to the day before the anniversary) and only while no accredited inspection body
under art. 7 exists. -/
def ipacMayInvite (d : Date) (accreditedBodyExists : Bool) : Bool :=
  !accreditedBodyExists && decide (entryIntoForce ≤ d) && decide (d < { entryIntoForce with y := entryIntoForce.y + 1 })

/-- The transitional power is spent: it is unavailable at the DB snapshot whatever the facts. -/
theorem ipac_power_spent (b : Bool) : ipacMayInvite snapshot b = false := by
  cases b <;> decide +kernel

end Law.Acts.DL_268_2009.P007
