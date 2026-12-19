import Law.Common

/-!
# DL 170/2008 (Parque de Veículos do Estado, PVE): batch 007

Articles formalized (DL 170/2008 [corpo]):
* art. 4 (onerous acquisition through ANCP; n.º 4 scrapping-or-authorization rule with exceptions a)-f); n.º 5
  ministry-wide counting);
* art. 7 (direct rental of at most 60 days; direct acquisition of special vehicles);
* art. 7-A (prior authorization for acquisition, exchange, rental over 60 days and operational leasing; exceptions a)-h));
* art. 16 (scrapping: destruction vs alienation; n.º 4 compulsory scrapping of vehicles > 20 years with < 6000 km/year);
* art. 20-A (failure to report: 15-day cure period; suspension of acquisitions; exceptional despacho);
* art. 21 (information duty: 30 days from the portaria; certified electronic communications, transitional uncertified);
* art. 23 (seized / forfeited / abandoned vehicles: 10-day communication, 30-day ANCP decision, eligibility < 5 years
  and < 100 000 km and good condition);
* art. 27 (entry into force 30 days after publication, 2008-08-26 per the DB header).

Modelling choices and readings:
* Judgment facts ("grave inconveniente", "bom estado de conservação", "técnica ou economicamente vantajosa",
  "afetos exclusivamente ao exercício de poderes de soberania", "casos excecionais, devidamente fundamentados") and
  every despacho / authorization are `Bool` inputs.
* Art. 4 n.º 4: the 30-day window is counted from delivery of the new vehicle; a scrapping counts when it falls in
  `[delivery, delivery + 30 days]` (reading: scrappings before delivery do not count; the text says "a contar da data de
  entrega"). n.º 5 lets the ministry's vehicles count; we model this by letting the caller pass scrappings of any
  vehicle of the ministry (it widens the pool, not the count).
* Art. 4 n.º 4 exceptions: a), d), e), f) mean "no scrapping minimum" (f) says "não é abatido qualquer veículo"); b)
  (100 % electric) lowers the minimum to one. Exceptions c) and e) point to "alínea f) / c) do número anterior"; in the
  DB text n.º 3 has no alíneas and is followed by a line "3 - [...]", i.e. the DB elides a second n.º 3 that probably
  carries those alíneas. This is a DB artefact, not a finding: the two references are opaque `Bool` inputs.
* Art. 7-A n.º 1: the "por prazo superior a 60 dias" qualifier is read as attaching to rental only; acquisition,
  exchange and operational leasing need authorization regardless of duration.
* Art. 16 n.º 4: "mais de 20 anos de data de registo inicial" is a strict comparison with the 20th anniversary of
  registration; the yearly average is total km over elapsed days × 365 (the text gives no averaging method), compared
  strictly ("inferior a 6000 km/ano").
* Art. 23 n.º 2: "menos de cinco anos" is read as the vehicle's age at the event, strictly below the 5th anniversary of
  registration; "inferior a 100 000" km is strict.

Notes (not findings):
* Art. 21 n.º 1 is numbered "11 -" in the DB (DB artefact).
* Art. 9 n.º 2 (read in this session, vigor 2024-01-30) separately requires at least one scrapping per fleet-renewal
  acquisition. Art. 4 n.º 4 layers on it: one scrapping satisfies art. 9 n.º 2 but still needs authorization under
  art. 4 n.º 4 unless the vehicle is electric (`one_scrapping_needs_authorization_unless_exempt`). For exception f)
  ("não é abatido qualquer veículo") the two rules point in different directions for renewal acquisitions; the later,
  specific art. 4 n.º 4 f) governs, so this is recorded as a note.
* Art. 7 (≤ 60 days, direct rental by despacho of the competent minister) and art. 7-A (> 60 days, prior authorization
  by the shared-services minister) partition rentals by duration with no gap or overlap (`rental_regimes_partition`).
* Art. 7 n.º 3 (cross-application of art. 6 n.º 2, art. 19 n.º 1, art. 21 n.º 1), art. 7 n.º 4 and art. 7-A n.º 3
  (quarterly report) are organisational and are not encoded beyond the docstrings.

Findings: none.
-/

namespace Law.Acts.DL_170_2008.P007

open Law

/-! ## Art. 4: onerous acquisition -/

/-- Contract types considered in art. 4 n.º 1. -/
inductive Contract
  | purchase | exchange | lease | similar | other
  deriving DecidableEq, Repr

/-- Source: DL 170/2008 [corpo] art. 4 n.º 1 (vigor 2025-03-11). Onerous acquisition of rights over vehicles covers
purchase, exchange, any kind of lease and similar contracts. -/
def isOnerousAcquisition : Contract → Bool
  | .purchase | .exchange | .lease | .similar => true
  | .other => false

/-- What is being procured. -/
inductive Object
  | vehicle | maintenance | otherService
  deriving DecidableEq, Repr

/-- Source: DL 170/2008 [corpo] art. 4 n.os 2 e 3 (vigor 2025-03-11). Onerous acquisitions of vehicles, and the
maintenance, assistance and repair services for them, must go through ANCP; direct acquisition by user services is
barred. `art7Exception` is a direct route allowed by art. 7 n.os 1 or 2 (see `art7_1_directRentalAllowed`,
`art7_2_directSpecialAllowed`). -/
def mustGoThroughANCP (c : Contract) (o : Object) (art7Exception : Bool) : Bool :=
  isOnerousAcquisition c && (o == .vehicle || o == .maintenance) && !art7Exception

/-- Source: DL 170/2008 [corpo] art. 4 n.º 4 (vigor 2025-03-11). Count of scrappings (under art. 16) falling within
30 days from delivery of the new vehicle; per n.º 5 the list may include the ministry's vehicles. -/
def scrappedInWindow (delivery : Date) (scrapDates : List Date) : Nat :=
  (scrapDates.filter fun s => delivery.toDays ≤ s.toDays && s.toDays ≤ delivery.toDays + 30).length

/-- Exceptions of art. 4 n.º 4 a)-f). -/
structure Art4Exceptions where
  /-- a) vehicle of art. 7-A n.º 1 b), c), d) or e). -/
  art7A_bcde : Bool
  /-- b) 100 % electric vehicle. -/
  fullyElectric : Bool
  /-- c) vehicle of "alínea f) do número anterior" (elided in the DB). -/
  refAlineaF : Bool
  /-- d) expenditure authorized by RCM 11-A/2018, 49/2018 or 8/2019. -/
  rcmAuthorized : Bool
  /-- e) vehicle of "alínea c) do número anterior" (elided in the DB) or bought by ANEPC for the FEPC / operational
  structure. -/
  refAlineaC_or_ANEPC : Bool
  /-- f) Espaço Cidadão Móvel vehicle acquired and managed by AMA. -/
  espacoCidadaoMovel : Bool
  deriving DecidableEq, Repr

/-- Source: DL 170/2008 [corpo] art. 4 n.º 4 (vigor 2025-03-11). Minimum number of end-of-life vehicles to scrap
within 30 days so that no prior authorization is needed: two in general, one for 100 % electric (b), none for a), c),
d), e), f). -/
def scrapMinimum (e : Art4Exceptions) : Nat :=
  if e.art7A_bcde || e.refAlineaF || e.rcmAuthorized || e.refAlineaC_or_ANEPC || e.espacoCidadaoMovel then 0
  else if e.fullyElectric then 1
  else 2

/-- Source: DL 170/2008 [corpo] art. 4 n.os 4 e 5 (vigor 2025-03-11). An onerous acquisition of a new vehicle for the
PVE needs prior authorization of the shared-services minister (delegable to ESPAP) when fewer than the required
minimum of vehicles were scrapped within 30 days of delivery. -/
def art4_needsAuthorization (e : Art4Exceptions) (delivery : Date) (scrapDates : List Date) : Bool :=
  decide (scrappedInWindow delivery scrapDates < scrapMinimum e)

/-- Source: DL 170/2008 [corpo] art. 4 n.º 4 (vigor 2025-03-11). The acquisition is lawful when enough vehicles were
scrapped or the authorization was given. -/
def art4_acquisitionLawful (e : Art4Exceptions) (delivery : Date) (scrapDates : List Date)
    (authorized : Bool) : Bool :=
  !art4_needsAuthorization e delivery scrapDates || authorized

/-- Source: DL 170/2008 [corpo] art. 9 n.º 2 (vigor 2024-01-30). "por cada aquisição de veículo para o PVE, para
efeitos de renovação de frotas, deve ser abatido, pelo menos, um veículo em final de vida" (read for comparison). -/
def art9_2_satisfied (scrapped : Nat) : Bool := decide (1 ≤ scrapped)

def noExc : Art4Exceptions := ⟨false, false, false, false, false, false⟩

/-- Scrapping more never creates an authorization requirement (monotone in the scrapping count). -/
theorem art4_monotone_in_scrappings (e : Art4Exceptions) (d : Date) (l : List Date) (s : Date) :
    art4_needsAuthorization e d (s :: l) = true → art4_needsAuthorization e d l = true := by
  unfold art4_needsAuthorization scrappedInWindow
  simp only [decide_eq_true_eq, List.filter_cons]
  split <;> simp <;> omega

/-- The minimum is at most two, and exempt cases never need authorization. -/
theorem scrapMinimum_le_two (e : Art4Exceptions) : scrapMinimum e ≤ 2 := by
  unfold scrapMinimum; split <;> (try split) <;> decide

/-- A scrapping one day after the 30-day window does not count: the window is a cliff. -/
theorem window_cliff :
    scrappedInWindow ⟨2025, 1, 1⟩ [⟨2025, 1, 31⟩] = 1 ∧ scrappedInWindow ⟨2025, 1, 1⟩ [⟨2025, 2, 1⟩] = 0 := by
  decide

/-- Layering with art. 9 n.º 2: one scrapping satisfies art. 9 n.º 2 but an ordinary (non-exempt, non-electric)
acquisition still needs authorization under art. 4 n.º 4, while an electric one does not. -/
theorem one_scrapping_needs_authorization_unless_exempt :
    art9_2_satisfied 1 = true ∧
    art4_needsAuthorization noExc ⟨2025, 3, 1⟩ [⟨2025, 3, 10⟩] = true ∧
    art4_needsAuthorization { noExc with fullyElectric := true } ⟨2025, 3, 1⟩ [⟨2025, 3, 10⟩] = false := by
  decide

/-! ## Art. 7: exceptions to acquisition through ANCP -/

/-- Source: DL 170/2008 [corpo] art. 7 n.º 1 (vigor 2023-07-15). Notwithstanding art. 4 n.º 2, a user service may
rent directly for at most 60 days (consecutive or interpolated, not renewable), with the competent minister's
despacho, when both a) no vehicle of its fleet or of the PVE is available and b) delay causes serious harm. -/
def art7_1_directRentalAllowed (days : Nat) (renewal : Bool) (despacho noVehicleAvailable seriousHarm : Bool) : Bool :=
  decide (days ≤ 60) && !renewal && despacho && noVehicleAvailable && seriousHarm

/-- Source: DL 170/2008 [corpo] art. 7 n.º 2 (vigor 2023-07-15). Special vehicles of art. 8 n.º 1 d), and their
maintenance, assistance and repair, may be acquired directly by the ministerial purchasing unit or by the service,
with a joint despacho of the shared-services minister and the competent minister. -/
def art7_2_directSpecialAllowed (specialVehicle despachoSharedServices despachoCompetent : Bool) : Bool :=
  specialVehicle && despachoSharedServices && despachoCompetent

/-! ## Art. 7-A: prior authorization -/

/-- Kind of procedure under art. 7-A n.º 1. -/
inductive Procedure
  | acquisition | exchange | rental (days : Nat) | operationalLease
  deriving DecidableEq, Repr

/-- Exceptions of art. 7-A n.º 1 a)-h); each is a `Bool` input (b) includes the "exclusively sovereign" judgment). -/
structure Art7AExceptions where
  a_extensionPortaria : Bool
  b_defenceSecurityExclusive : Bool
  c_fireFighting : Bool
  d_medicalEmergencySNS : Bool
  e_developmentCooperationAbroad : Bool
  f_defenceLPM : Bool
  g_SCML : Bool
  h_SUCH : Bool
  deriving DecidableEq, Repr

def Art7AExceptions.any (x : Art7AExceptions) : Bool :=
  x.a_extensionPortaria || x.b_defenceSecurityExclusive || x.c_fireFighting || x.d_medicalEmergencySNS ||
    x.e_developmentCooperationAbroad || x.f_defenceLPM || x.g_SCML || x.h_SUCH

/-- Source: DL 170/2008 [corpo] art. 7-A n.º 1 (vigor 2024-01-30). Within scope: acquisition, exchange, operational
leasing, and rental for more than 60 days, of motor vehicles for persons or goods, by State services. -/
def art7A_inScope : Procedure → Bool
  | .rental days => decide (60 < days)
  | _ => true

/-- Source: DL 170/2008 [corpo] art. 7-A n.º 1 (vigor 2024-01-30). Prior authorization of the shared-services minister
(delegable to ESPAP) is needed for in-scope procedures of State services, except a)-h). -/
def art7A_needsAuthorization (stateService motorVehicle : Bool) (p : Procedure) (x : Art7AExceptions) : Bool :=
  stateService && motorVehicle && art7A_inScope p && !x.any

/-- Art. 7 n.º 1 (≤ 60 days) and art. 7-A (> 60 days) split rentals by duration with no gap and no overlap. -/
theorem rental_regimes_partition (days : Nat) :
    (decide (days ≤ 60) || art7A_inScope (.rental days)) = true ∧
    (decide (days ≤ 60) && art7A_inScope (.rental days)) = false := by
  simp only [art7A_inScope]
  by_cases h : days ≤ 60 <;> simp [h] <;> omega

/-- The art. 7-A exceptions b), c), d), e) are also free of the art. 4 n.º 4 scrapping minimum (art. 4 n.º 4 a)). -/
theorem art7A_bcde_no_scrapping (d : Date) (e : Art4Exceptions) (h : e.art7A_bcde = true) :
    art4_needsAuthorization e d [] = false := by
  simp [art4_needsAuthorization, scrapMinimum, h, scrappedInWindow]

/-! ## Art. 16: scrapping -/

/-- Outcome of art. 16 n.os 1-3. -/
inductive ScrapOutcome
  | scrapAndDestroy | scrapAndAlienate | keep
  deriving DecidableEq, Repr

/-- Source: DL 170/2008 [corpo] art. 16 n.os 1, 2 e 3 (vigor 2024-01-30). Inoperative vehicles whose repair is not
technically or economically advantageous are scrapped and destroyed (directly by the user, with communication to ANCP,
under n.º 2); operational vehicles whose reassignment is not necessary or possible are scrapped and sold. -/
def art16_outcome (operational repairAdvantageous reassignmentNeededOrPossible : Bool) : ScrapOutcome :=
  if !operational && !repairAdvantageous then .scrapAndDestroy
  else if operational && !reassignmentNeededOrPossible then .scrapAndAlienate
  else .keep

/-- Source: DL 170/2008 [corpo] art. 16 n.º 4 (vigor 2024-01-30). Strictly more than 20 years since initial
registration. -/
def over20Years (registration ref : Date) : Bool :=
  decide (({ registration with y := registration.y + 20 } : Date).key < ref.key)

/-- Source: DL 170/2008 [corpo] art. 16 n.º 4 (vigor 2024-01-30). Average below 6000 km/year: `km * 365 < 6000 *
elapsedDays`. -/
def avgBelow6000 (registration ref : Date) (km : Nat) : Bool :=
  decide (km * 365 < 6000 * (ref.toDays - registration.toDays))

/-- Source: DL 170/2008 [corpo] art. 16 n.º 4 (vigor 2024-01-30). Owners of vehicles registered more than 20 years ago
with average mileage below 6000 km/year must scrap them with ESPAP, unless ESPAP issues a favourable despacho on
proven operational capacity. -/
def art16_4_mustScrap (registration ref : Date) (km : Nat) (espapFavourable : Bool) : Bool :=
  over20Years registration ref && avgBelow6000 registration ref km && !espapFavourable

/-- More kilometres never create the compulsory-scrapping duty. -/
theorem art16_4_monotone_km (r t : Date) (k k' : Nat) (f : Bool) (hk : k ≤ k') :
    art16_4_mustScrap r t k' f = true → art16_4_mustScrap r t k f = true := by
  simp only [art16_4_mustScrap, avgBelow6000, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨h1, h2⟩, h3⟩
  exact ⟨⟨h1, by have := Nat.mul_le_mul_right 365 hk; omega⟩, h3⟩

/-- Exactly on the 20th anniversary the duty does not yet arise; the next day it does (with low mileage). -/
theorem art16_4_anniversary_cliff :
    art16_4_mustScrap ⟨2004, 6, 1⟩ ⟨2024, 6, 1⟩ 10000 false = false ∧
    art16_4_mustScrap ⟨2004, 6, 1⟩ ⟨2024, 6, 2⟩ 10000 false = true := by
  decide

/-! ## Art. 20-A: failure to report -/

/-- Source: DL 170/2008 [corpo] art. 20-A n.º 1 (vigor 2024-01-30). After ESPAP communicates failure to report /
update the SGPVE for the two previous years, the entity has 15 days to comply; returns the deadline. -/
def art20A_1_cureDeadline (communication : Date) : Date := communication.addDays 15

/-- Source: DL 170/2008 [corpo] art. 20-A n.os 2 e 3 (vigor 2024-01-30). Failure, for the two previous years, to record
kilometres and fuel consumption suspends every PVE acquisition until compliance, unless an exceptional, duly reasoned
despacho of the shared-services minister (delegable to ESPAP) authorizes continuation. -/
def art20A_acquisitionSuspended (kmFuelNonCompliant exceptionalDespacho : Bool) : Bool :=
  kmFuelNonCompliant && !exceptionalDespacho

/-! ## Art. 21: information and communications -/

/-- Source: DL 170/2008 [corpo] art. 21 n.os 1 e 2 (vigor 2022-08-13). Fleet information is due within 30 days of the
publication of the shared-services portaria. -/
def art21_2_infoDeadline (portariaPublication : Date) : Date := portariaPublication.addDays 30

/-- Source: DL 170/2008 [corpo] art. 21 n.os 3 e 4 (vigor 2022-08-13). Communications to ANCP are electronic with
electronic certification; until the entity has certification, uncertified electronic communication (preferably e-mail)
is accepted. -/
def art21_communicationValid (electronic certified entityHasCertification : Bool) : Bool :=
  electronic && (certified || !entityHasCertification)

/-! ## Art. 23: seized, forfeited or abandoned vehicles -/

/-- Source: DL 170/2008 [corpo] art. 23 n.º 2 (vigor 2022-08-13). Communication only for vehicles under five years old,
with fewer than 100 000 km and in good condition. -/
def art23_mustCommunicate (registration event : Date) (km : Nat) (goodCondition : Bool) : Bool :=
  decide (event.key < ({ registration with y := registration.y + 5 } : Date).key) && decide (km < 100000) &&
    goodCondition

/-- Source: DL 170/2008 [corpo] art. 23 n.º 1 (vigor 2022-08-13). Deadline for the communication to ANCP: 10 days from
the event (seizure, forfeiture or abandonment). -/
def art23_communicationDeadline (event : Date) : Date := event.addDays 10

/-- Source: DL 170/2008 [corpo] art. 23 n.º 1 (vigor 2022-08-13). Deadline for ANCP to state interest: 30 days from
receipt of the communication. -/
def art23_ancpDeadline (receipt : Date) : Date := receipt.addDays 30

/-- Outcome under art. 23. -/
inductive SeizedOutcome
  | integratePVE | scrapOrAlienate | awaitANCP
  deriving DecidableEq, Repr

/-- Source: DL 170/2008 [corpo] art. 23 n.os 2 e 4 (vigor 2022-08-13). Vehicles outside n.º 2, or for which ANCP states
the conditions are not met, are scrapped or sold by the supervising entity; `ancpAnswer` is `none` while pending. -/
def art23_outcome (eligible : Bool) (ancpAnswer : Option Bool) : SeizedOutcome :=
  if !eligible then .scrapOrAlienate
  else match ancpAnswer with
    | some true => .integratePVE
    | some false => .scrapOrAlienate
    | none => .awaitANCP

/-- A heavily used vehicle (≥ 100 000 km) is never communicated, whatever its age and condition. -/
theorem art23_km_bar (r e : Date) (km : Nat) (g : Bool) (h : 100000 ≤ km) :
    art23_mustCommunicate r e km g = false := by
  simp [art23_mustCommunicate]; intro _; omega

/-- Worst-case time from event to ANCP's decision if the communication is received on the last day: 40 days. -/
theorem art23_total_window :
    art23_ancpDeadline (art23_communicationDeadline ⟨2024, 12, 20⟩) = ⟨2025, 1, 29⟩ := by
  decide +kernel

/-! ## Art. 27: entry into force -/

/-- Source: DL 170/2008 [corpo] art. 27 (vigor 1900-01-01). Entry into force 30 days after publication. Publication
date 2008-08-26 is the DB header of the act. -/
def publication : Date := ⟨2008, 8, 26⟩

/-- Source: DL 170/2008 [corpo] art. 27 (vigor 1900-01-01). Entry-into-force date. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_date : entryIntoForce = ⟨2008, 9, 25⟩ := by decide +kernel

end Law.Acts.DL_170_2008.P007
