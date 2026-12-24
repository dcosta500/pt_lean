import Law.Common
import Law.Prazos.Counting

/-!
# DL 254/2012 (airport concession, licensing and airport fees), batch 013

## Articles formalized
* art. 2 v), w), y), z): transfer passenger (18 h, 24 h in the Azores; flight-number / aircraft combinations,
  destination not the origin), direct-transit passenger, 25 % representativity of user associations, traffic unit
  (one passenger or 100 kg of cargo, direct transit excluded).
* art. 7-A: abusive parking (more than 90 days beyond the authorised period, 60 days for an aircraft visibly unable
  to leave by its own means; or a fee corresponding to 30 days of use being due).
* art. 7-B: 60-day removal deadline counted from reception of the notification or the last day of a 3-day
  announcement; 10-day duty to report encumbrances.
* art. 7-E: abandonment (deadline missed after the legal steps, or express declaration of the owner); 30-day
  reclamation period.
* art. 11: competitive procedures; direct award without consultation (n.º 3) and reasoned direct award (n.º 4,
  including spaces of at most 50 m²).
* art. 14: licence terms (5 years initial, 90-day request for extension, 20-year global cap, 40-year initial term for
  significant investments, extensions bounded by the concession, express authorisation).
* art. 19: transfer and encumbrance only with prior written authorisation, otherwise void; revocation of a licence
  transmitted on death (undivided estate for more than 120 days, or requirements not shown within 30 days).
* art. 21: 15-day option to renounce or continue after a reduction or relocation of the licensed area.
* art. 26: landing and take-off fee per started tonne of MTOW (1 lb = 0,4536 kg), minimum per operation, exemptions
  of n.º 4 (with the 24-hour late proof in declared emergencies), at least 50 % reduction for local training /
  test flights unless in a declared congestion period of a coordinated airport.
* art. 27: parking fee exemption up to 48 h for the operations of art. 26 n.º 4 a) to c) away from base; surcharge
  per started 15 minutes counted from 10 minutes after the scheduled removal, order given at least 20 minutes ahead.
* art. 29: passenger service fee exemptions and who is charged.
* art. 30: opening fee: request at least three hours ahead, exemptions.
* art. 34: document periodicity not below seven days for continued-service billing.
* art. 40: removal of vehicles parked for at least 30 days; retention until full payment.
* art. 43: payment period of at least 20 days from the invoice; occupancy fees due on the 1st of the previous month
  and payable by its 8th; aircraft fees before departure unless a special regime.
* art. 48, 49: security fee exemptions, who is charged, two per-passenger components.
* art. 55: classification of security-fee infringements (amount owed, delay of traffic forms, delay in sending to
  ANAC, defective forms).
* art. 63: classification of PRM-assistance infringements (very serious / serious / light).
* art. 65: economic regulation above 5 million passengers per year, INAC extension, six-month notice.

Triaged: art. 62 (organisational).

## Modelling choices and readings
* Days, hours and minutes are `Nat`; dates use `Law.Date`. Money is `Cents`, reductions are `Rate`
  (milli-percent, 50 % = 50000).
* Judgment conditions ("breve escala", "sinais exteriores evidentes", "motivos de especificidade técnica",
  "fundamentadamente", "poder de mercado", ...) are `Bool` inputs.
* Art. 7-A n.º 1 b) "seja devida uma taxa correspondente a 30 dias de utilização" is read as: the parking fee owed
  (and unpaid) covers at least 30 days of uninterrupted parking; it is an input count of days.
* Art. 26 n.º 3: mass in pounds is converted exactly (decigrams: 1 lb = 4536 dg) and then rounded up to the tonne.
  The minimum per operation and the unit rate are parameters fixed by the airport manager.
* Art. 26 n.º 6 "podem não beneficiar de qualquer redução": during a declared (and INAC-approved) congestion period
  the 50 % floor of n.º 5 does not bind; the reduction is then any value from 0.
* Art. 27 n.º 4: without an order given at least 20 minutes ahead, no surcharge is due (reading; the text only states
  the order requirement).
* Art. 43 n.º 3 "vencem-se no 1.º dia do mês anterior àquele a que respeitam e são pagas até ao 8.º dia desse mês":
  "desse mês" is read as the previous month (the month of the due date).
* Art. 55 n.º 2 c) / 3 c) count working days; the count is an input.

## Counting of periods
* General rule, art. 81: «Os prazos fixados no presente decreto-lei contam-se em dias seguidos ou em
  meses seguidos de calendário, conforme o caso.» So no day is skipped, weekend or holiday.
* Art. 81 does not say whether the day of the event counts, nor what happens when the end falls on
  a day on which the service is closed. The CPA (DL 4/2015 [anexo]) is read as filling both: it
  governs whoever acts «no exercício de poderes públicos» (art. 2 n.º 1) and special procedures
  «subsidiariamente» (n.º 5). By art. 87 b) the day of the event is not counted; by f) the end
  moves to the next working day. The alternative is the Código Civil (DL 47344/1966 [anexo]), art.
  279 b) and e), by art. 296: the day of the event is not counted either, but e) moves only an end
  on a Sunday or a holiday, and not on a Saturday. For the payment of 43 n.º 3, n.º 6 sends the
  collection to the «legislação tributária em vigor», and CPPT (DL 433/1999 [anexo]) art. 20 n.º 1
  also moves an end on a day on which the service is closed.
* The transfer (`fimPrazo`) applies to the acts before the airport manager: arts. 7-B n.º 5 (10
  days), 19 n.º 2 (30 days), 21 n.º 1 (15 days) and 43 n.º 3 (payment by the 8th).
* It does not apply where nobody has to act before a service: the 60 days to remove the aircraft
  (7-B), the time parked (7-A, 40 n.º 3), the 120 days of the undivided estate (19 n.º 2) and the
  licence terms (14). They end on the last day counted, even a Sunday or a holiday.
* Nor to the notices counted back from an event (14 n.º 1, 65 n.º 4), nor to the 20 days of 43 n.º
  2, a minimum for the period that the manager sets.
* `abandonmentComplaintDays` (7-E n.º 4) is a number of consecutive days; no deadline is computed.
* The hours of arts. 26 and 27 are counted as hours: art. 81 speaks only of days and months.

## Theorems
* `transfer_transit_disjoint`, `connection_kind_exhaustive`: art. 2 v) and w) never overlap, and every aircraft /
  flight-number combination falls under one of them (time, destination and "breve escala" aside).
* `abusive_parking_monotone`, `abusive_n2_earlier`: the 60-day rule of 7-A n.º 2 catches every case of the 90-day
  rule; `abandonment_not_before_deadline`: abandonment under 7-E n.º 1 needs at least 60 days after notification.
* `mtow_tonnes_monotone`, `mtow_cliff`: rounding up per tonne; one more kilogram can cost one full tonne.
* `training_reduction_floor`: outside declared congestion, a training flight pays at most half the base fee.
* `surcharge_monotone`, `surcharge_grace`: surcharge never decreases with time and is zero within 10 minutes.
* `art55_amount_partition`, `art55_forms_partition`, `art55_anac_partition`: the three classifications of art. 55
  are total and without overlap (2 500 € is light, 10 000 € very serious).
* `forced_return_pax_fee_vs_security`: a passenger on a forced return is exempt from the passenger fee but not from
  the security fee (different exemption lists, art. 29 n.º 3 d) vs art. 48 n.º 4; not a finding).
* `econ_reg_threshold_cliff`: exactly 5 000 000 passengers is not automatically regulated.

## Findings
None.

## Notes (not findings)
* Art. 7-A n.º 1 b) may catch an aircraft long before a): any aircraft owing 30 days of parking fees is abusively
  parked, whatever its authorised period. This is a policy choice, not an inconsistency.
* Art. 2 j) and art. 62 still name the INAC, I. P., while art. 55 (2025 wording) names the ANAC.
* Art. 21 n.º 2 refers to "n.º 3 do artigo anterior" (art. 20, not in this batch) for the indemnity; kept as a
  reference.
* Art. 29 n.º 3 e) exempts passengers of the flights of art. 26 n.º 5 (training / test flights) from the passenger
  fee entirely, while the landing fee is only reduced.

## Left out
Art. 2 other alíneas (pure definitions); art. 7-E n.os 3, 5 to 7 (procedure after abandonment); art. 11 n.º 5
(supplementary CCP); art. 26 n.º 1, art. 27 n.os 1, 3, 5 (descriptions); art. 29 n.os 1, 5, 6; art. 30 n.os 3, 4;
art. 34 n.º 3 (revocation ground, qualitative); art. 40 n.os 1, 2; art. 43 n.os 1, 5, 6; art. 48 n.os 1, 2; art. 55
n.º 4; the coima amounts of DL 10/2004 (outside the batch, not read).
-/

namespace Law.Acts.DL_254_2012.P013

open Law
open Law.Prazos (Cal roll pt)

/-! ## Art. 81 — counting of periods -/

/-- Source: DL 254/2012 [corpo] art. 81 (vigor 1900-01-01): «contam-se em dias seguidos»; the day of
the event and the transfer of the end follow DL 4/2015 [anexo] art. 87 b) and f) (vigor 1900-01-01).
Last day of a period of `dias` days for an act before a service. -/
def fimPrazo (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-! ## Art. 2 — definitions with a decidable content -/

/-- How the onward leg relates to the arriving leg. -/
structure Connection where
  sameAircraft : Bool
  sameFlightNumber : Bool
  /-- the change of aircraft was due to technical problems -/
  technicalChange : Bool
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 2 v) (vigor 2013-08-05). Maximum connection time for a transfer passenger, in
minutes: 18 hours, or 24 hours at the airports of the Azores. -/
def transferMaxMinutes (azores : Bool) : Nat := if azores then 24 * 60 else 18 * 60

/-- Source: DL 254/2012 [corpo] art. 2 v) (vigor 2013-08-05). Aircraft / flight-number combination of a transfer:
same or other aircraft with a different flight number, or other aircraft with the same flight number unless the
change was technical. -/
def transferCombination (c : Connection) : Bool :=
  !c.sameFlightNumber || (!c.sameAircraft && !c.technicalChange)

/-- Source: DL 254/2012 [corpo] art. 2 v) (vigor 2013-08-05). Transfer passenger: combination of v), departure
within the maximum connection time, destination not the airport of origin. -/
def isTransferPassenger (c : Connection) (azores : Bool) (connectionMinutes : Nat)
    (destinationIsOrigin : Bool) : Bool :=
  transferCombination c && decide (connectionMinutes ≤ transferMaxMinutes azores) && !destinationIsOrigin

/-- Source: DL 254/2012 [corpo] art. 2 w) (vigor 2013-08-05). Direct-transit combination: same aircraft and same
flight number, or other aircraft with the same flight number after a technical change. -/
def transitCombination (c : Connection) : Bool :=
  c.sameFlightNumber && (c.sameAircraft || c.technicalChange)

/-- Source: DL 254/2012 [corpo] art. 2 w) (vigor 2013-08-05). Direct-transit passenger ("após uma breve escala" is
a judgment input). -/
def isDirectTransit (c : Connection) (briefStop : Bool) : Bool := transitCombination c && briefStop

theorem transfer_transit_disjoint (c : Connection) :
    ¬ (transferCombination c = true ∧ transitCombination c = true) := by
  cases c with
  | mk a n t => cases a <;> cases n <;> cases t <;> decide

theorem connection_kind_exhaustive (c : Connection) :
    transferCombination c = true ∨ transitCombination c = true := by
  cases c with
  | mk a n t => cases a <;> cases n <;> cases t <;> decide

/-- Source: DL 254/2012 [corpo] art. 2 y) (vigor 2013-08-05). An association of users is representative when its
members together account for at least 25 % of the annual traffic of the airport. -/
def representativeAssociation (membersTraffic annualTraffic : Nat) : Bool :=
  decide (annualTraffic ≤ 4 * membersTraffic)

/-- Source: DL 254/2012 [corpo] art. 2 z) (vigor 2013-08-05). Traffic units, times 100 to stay exact: each
embarked or disembarked passenger (direct transit excluded) is one unit, each 100 kg of cargo embarked or
disembarked is one unit. -/
def trafficUnitsX100 (paxEmbarked paxDisembarked directTransit cargoKgEmb cargoKgDis : Nat) : Nat :=
  100 * (paxEmbarked + paxDisembarked - directTransit) + cargoKgEmb + cargoKgDis

/-! ## Arts. 7-A, 7-B, 7-E — abusively parked and abandoned aircraft -/

/-- Source: DL 254/2012 [corpo] art. 7-A n.º 1 a) (vigor 2025-04-30). Days beyond the authorised period after which
an uninterruptedly parked aircraft is abusively parked: more than 90 days, reduced to 60 by n.º 2 when it visibly
cannot be removed safely by its own means. -/
def abusiveThresholdDays (cannotLeaveByOwnMeans : Bool) : Nat := if cannotLeaveByOwnMeans then 60 else 90

/-- Source: DL 254/2012 [corpo] art. 7-A n.º 1 (vigor 2025-04-30). Abusive parking: uninterrupted parking and either
more than the threshold of a) / n.º 2 beyond the authorised period, or (b) a fee due corresponding to 30 days of
use. -/
def abusivelyParked (uninterrupted cannotLeaveByOwnMeans : Bool) (daysBeyondAuthorised feeDaysOwed : Nat) : Bool :=
  uninterrupted &&
    (decide (daysBeyondAuthorised > abusiveThresholdDays cannotLeaveByOwnMeans) || decide (30 ≤ feeDaysOwed))

theorem abusive_n2_earlier (u : Bool) (d f : Nat) :
    abusivelyParked u false d f = true → abusivelyParked u true d f = true := by
  unfold abusivelyParked abusiveThresholdDays
  cases u <;> simp <;> omega

theorem abusive_parking_monotone (u c : Bool) (d d' f : Nat) (h : d ≤ d') :
    abusivelyParked u c d f = true → abusivelyParked u c d' f = true := by
  unfold abusivelyParked
  cases u <;> simp <;> omega

/-- Source: DL 254/2012 [corpo] art. 7-B n.º 1 (vigor 2025-04-30). Maximum period, in days, for removing the
aircraft after notification (or announcement). -/
def removalPeriodDays : Nat := 60

/-- Source: DL 254/2012 [corpo] art. 7-B n.º 2 (vigor 2025-04-30). When no address can be obtained, the announcement
runs for three consecutive days in the two national newspapers of largest circulation (or of the country of
residence / permanent establishment). -/
def announcementDays : Nat := 3

/-- Source: DL 254/2012 [corpo] art. 7-B n.º 3 (vigor 2025-04-30). Start of the 60-day period: reception of the
notification, or the last day of the announcement (day index of its first day + 2). -/
def removalPeriodStart (notified : Bool) (receptionDay firstAnnouncementDay : Nat) : Nat :=
  if notified then receptionDay else firstAnnouncementDay + (announcementDays - 1)

/-- Source: DL 254/2012 [corpo] art. 7-B n.º 1 (vigor 2025-04-30). Last day for removing the aircraft. -/
def removalDeadline (notified : Bool) (receptionDay firstAnnouncementDay : Nat) : Nat :=
  removalPeriodStart notified receptionDay firstAnnouncementDay + removalPeriodDays

/-- Source: DL 254/2012 [corpo] art. 7-B n.º 5 (vigor 2025-04-30) and art. 81 (vigor 1900-01-01). A
notified owner of an aircraft subject to a mortgage, retention of title, attachment or equivalent
must report it to the manager, identifying the creditors, within 10 days of the notification.

«no prazo de 10 dias a contar da notificação»: the notification fixes the end of the period. The
manager already knows what the owner reported before it, so an earlier report also complies. -/
def encumbranceReportInTime (C : Cal) (ownerNotified encumbered : Bool)
    (notificationDay reportDay : Nat) : Bool :=
  !(ownerNotified && encumbered) || decide (reportDay ≤ fimPrazo C notificationDay 10)

/-- Source: DL 254/2012 [corpo] art. 7-E n.º 1 (vigor 2025-04-30). Abandonment: the legal steps were complied with
and the abusively parked aircraft was not removed by the deadline of 7-B; or (n.º 2) the owner expressly declares
it abandoned. -/
def consideredAbandoned (legalStepsDone abusive removed ownerDeclares : Bool) (today deadline : Nat) : Bool :=
  (legalStepsDone && abusive && !removed && decide (today > deadline)) || ownerDeclares

/-- Source: DL 254/2012 [corpo] art. 7-E n.º 4 (vigor 2025-04-30). Period, in days, to complain against the
decision of the airport manager declaring the aircraft abandoned. -/
def abandonmentComplaintDays : Nat := 30

theorem abandonment_not_before_deadline (notified ls ab rm : Bool) (r a today : Nat)
    (h : consideredAbandoned ls ab rm false today (removalDeadline notified r a) = true) :
    today > removalPeriodStart notified r a + 60 := by
  unfold consideredAbandoned removalDeadline removalPeriodDays at h
  simp at h
  exact h.2

/-! ## Art. 11 — selection procedures -/

/-- Selection procedures. -/
inductive Procedure
  | concursoPublico | concursoLimitado | negociacao | ajusteDiretoComConsulta | ajusteDiretoSemConsulta
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The competitive selection procedures. -/
def competitive : Procedure → Bool
  | .ajusteDiretoSemConsulta => false
  | _ => true

/-- Purpose of the licensed space, for art. 11 n.º 3. -/
inductive Purpose
  | aircraftPassengerSupport   -- n.º 3 a)
  | groundHandling             -- n.º 3 b)
  | publicService              -- n.º 3 c)
  | publicInterest             -- n.º 3 d)
  | advertising                -- n.º 3 e)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Purposes for which the licence is awarded by
direct award without consultation. -/
def directAwardWithoutConsultation : Purpose → Bool
  | .other => false
  | _ => true

/-- Grounds of art. 11 n.º 4. -/
structure N4Grounds where
  /-- a) previous procedure deserted / no admissible bid, initial conditions not substantially changed -/
  failedPrevious : Bool
  /-- b) technical specificity, exclusive rights, or imperious urgency not imputable to the manager -/
  specificOrUrgent : Bool
  /-- c) complementary / extension of the holder's licensed activity, or several licensees inconvenient -/
  complementary : Bool
  /-- d) vending machines and similar -/
  vending : Bool
  /-- area in m² of the space to be licensed (e) -/
  areaM2 : Nat

/-- Source: DL 254/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Reasoned direct award (with or without
consultation) is open when one of a) to e) holds, e) being a space of at most 50 m². -/
def reasonedDirectAward (g : N4Grounds) (reasoned : Bool) : Bool :=
  reasoned && (g.failedPrevious || g.specificOrUrgent || g.complementary || g.vending || decide (g.areaM2 ≤ 50))

/-- Source: DL 254/2012 [corpo] art. 11 n.º 1 (vigor 1900-01-01). A procedure is lawful when competitive, or a
direct award without consultation covered by n.º 3 or n.º 4. -/
def procedureLawful (p : Procedure) (purpose : Purpose) (g : N4Grounds) (reasoned : Bool) : Bool :=
  competitive p || directAwardWithoutConsultation purpose || reasonedDirectAward g reasoned

/-! ## Art. 14 — licence terms -/

/-- Source: DL 254/2012 [corpo] art. 14 n.os 1 and 3 (vigor 1900-01-01). Maximum initial term in years: 5, or 40
for licences involving significant investments whose amortisation needs more than 5 years. -/
def maxInitialYears (significantInvestment : Bool) (amortisationYears : Nat) : Nat :=
  if significantInvestment && decide (amortisationYears > 5) then 40 else 5

/-- Source: DL 254/2012 [corpo] art. 14 n.os 1 and 5 (vigor 1900-01-01). An extension is admissible when requested
at least 90 days before the end of the current period and expressly authorised by the manager. -/
def extensionAdmissible (requestDay periodEndDay : Nat) (expresslyAuthorised : Bool) : Bool :=
  decide (requestDay + 90 ≤ periodEndDay) && expresslyAuthorised

/-- Source: DL 254/2012 [corpo] art. 14 n.os 2 and 4 (vigor 1900-01-01). Global term cap in years: 20, or, for the
significant-investment licences of n.º 3, the remaining concession period. -/
def globalCapYears (significantInvestment : Bool) (amortisationYears concessionYearsLeft : Nat) : Nat :=
  if significantInvestment && decide (amortisationYears > 5) then concessionYearsLeft else 20

/-- Source: DL 254/2012 [corpo] art. 14 (vigor 1900-01-01). A licence plan (initial term and extensions) is
admissible when the initial term respects n.º 1 / n.º 3 and the total respects n.º 2 / n.º 4. -/
def licencePlanOk (si : Bool) (amort concLeft initial : Nat) (extensions : List Nat) : Bool :=
  decide (initial ≤ maxInitialYears si amort) &&
    decide (initial + extensions.foldl (· + ·) 0 ≤ globalCapYears si amort concLeft)

/-! ## Arts. 19, 21 -/

/-- Source: DL 254/2012 [corpo] art. 19 n.os 1, 3 and 5 (vigor 1900-01-01). A transfer or encumbrance is valid only
with prior written authorisation (possibly given in the licence itself, n.º 4); otherwise it is void. -/
def transferValid (priorWrittenAuthorisation : Bool) : Bool := priorWrittenAuthorisation

/-- Source: DL 254/2012 [corpo] art. 19 n.º 2 and art. 81 (vigor 1900-01-01). A licence of a natural
person transmitted on death may be revoked if the estate stays undivided for more than 120 days, or
if within 30 days of the day on which the successor is known (`knownDay`) that person does not show
the requirements to the manager. -/
def deathTransferRevocable (C : Cal) (daysUndivided knownDay today : Nat)
    (requirementsShown : Bool) : Bool :=
  decide (daysUndivided > 120) ||
    (decide (fimPrazo C knownDay 30 < today) && !requirementsShown)

/-- Source: DL 254/2012 [corpo] art. 21 n.º 1 and art. 81 (vigor 1900-01-01). After a reduction or
relocation of the licensed area, the holder may renounce within 15 days of the manager's
communication. -/
def renunciationInTime (C : Cal) (communicationDay renunciationDay : Nat) : Bool :=
  decide (communicationDay ≤ renunciationDay ∧ renunciationDay ≤ fimPrazo C communicationDay 15)

/-! ## Art. 26 — landing and take-off fee -/

/-- Source: DL 254/2012 [corpo] art. 26 n.º 3 (vigor 1900-01-01). MTOW in kilograms rounded up to the tonne. -/
def tonnesFromKg (kg : Nat) : Nat := (kg + 999) / 1000

/-- Source: DL 254/2012 [corpo] art. 26 n.º 3 (vigor 1900-01-01). MTOW in pounds (1 lb = 0,4536 kg = 4536 dg)
rounded up to the tonne (10 000 000 dg). -/
def tonnesFromLb (lb : Nat) : Nat := (lb * 4536 + 9999999) / 10000000

theorem mtow_tonnes_monotone (a b : Nat) (h : a ≤ b) : tonnesFromKg a ≤ tonnesFromKg b := by
  unfold tonnesFromKg; omega

theorem mtow_cliff : tonnesFromKg 70000 = 70 ∧ tonnesFromKg 70001 = 71 := by decide

/-- Exemption grounds of art. 26 n.º 4. -/
structure LandingExemption where
  /-- a) heads of State / Government / ministers on official travel indicated in the flight plan, or reciprocity
  confirmed by the MNE -/
  stateOrReciprocity : Bool
  /-- b) military or other aircraft on unpaid official military mission or special agreements, confirmed -/
  military : Bool
  /-- c) search and rescue, rescue, medical emergency, internal security, civil protection, humanitarian -/
  emergencyMission : Bool
  /-- c) proof presented; in a declared emergency it may come up to 24 h after the flight -/
  proofHoursAfterFlight : Option Nat
  declaredEmergency : Bool
  /-- d) forced return (technical, weather, force majeure), proven, no other airport used -/
  forcedReturnNoOtherAirport : Bool

/-- Source: DL 254/2012 [corpo] art. 26 n.º 4 c) (vigor 1900-01-01). The mission proof is in time: before the flight
(`some 0`), or up to 24 h after it in a declared emergency. -/
def missionProofInTime (e : LandingExemption) : Bool :=
  match e.proofHoursAfterFlight with
  | none => false
  | some h => decide (h = 0) || (e.declaredEmergency && decide (h ≤ 24))

/-- Source: DL 254/2012 [corpo] art. 26 n.º 4 (vigor 1900-01-01). The operation is exempt from the landing and
take-off fee. -/
def landingExempt (e : LandingExemption) : Bool :=
  e.stateOrReciprocity || e.military || (e.emergencyMission && missionProofInTime e) ||
    e.forcedReturnNoOtherAirport

/-- Source: DL 254/2012 [corpo] art. 26 n.os 5 and 6 (vigor 1900-01-01). Minimum reduction (milli-percent) for local
test, material-testing, instruction, training or exam flights: at least 50 %, unless the flight takes place in a
coordinated airport during a congestion period declared with prior INAC approval. -/
def minTrainingReduction (trainingFlight congestionDeclared : Bool) : Rate :=
  if trainingFlight && !congestionDeclared then 50000 else 0

/-- Source: DL 254/2012 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Fee per operation, in cents: tonnes × unit rate,
not below the minimum per operation, minus the reduction applied by the manager (milli-percent, at least the floor
of n.º 5, at most 100 %), zero when exempt. Result in units of 10⁻⁵ cent. -/
def landingFee (exempt : Bool) (tonnes : Nat) (unitRate minimum : Cents) (reduction : Rate) : Int :=
  if exempt then 0
  else
    let base := max (tonnes * unitRate) minimum
    base * (100000 - reduction)

/-- Source: DL 254/2012 [corpo] art. 26 n.º 5 (vigor 1900-01-01). The reduction chosen is admissible. -/
def reductionAdmissible (training congestion : Bool) (reduction : Rate) : Bool :=
  decide (minTrainingReduction training congestion ≤ reduction ∧ reduction ≤ 100000)

theorem training_reduction_floor (t : Nat) (u m : Cents) (r : Rate) (hm : 0 ≤ m)
    (h : reductionAdmissible true false r = true) :
    2 * landingFee false t u m r ≤ max (t * u) m * 100000 := by
  unfold reductionAdmissible minTrainingReduction at h
  simp at h
  unfold Cents Rate at *
  unfold landingFee
  simp only [Bool.false_eq_true, if_false]
  have hb : 0 ≤ max ((t : Int) * u) m := by omega
  have : (100000 : Int) - r ≤ 50000 := by omega
  have h2 : max ((t:Int) * u) m * (100000 - r) ≤ max ((t:Int) * u) m * 50000 :=
    Int.mul_le_mul_of_nonneg_left this hb
  omega

/-! ## Art. 27 — aircraft parking -/

/-- Source: DL 254/2012 [corpo] art. 27 n.º 6 (vigor 1900-01-01). Chargeable parking hours: the operations of art. 26
n.º 4 a) to c) are exempt for up to 48 hours after landing when the airport is not their base. -/
def chargeableParkingHours (stateMilitaryOrMission isBase : Bool) (hoursParked : Nat) : Nat :=
  if stateMilitaryOrMission && !isBase then hoursParked - 48 else hoursParked

/-- Source: DL 254/2012 [corpo] art. 27 n.º 4 (vigor 1900-01-01). Number of surcharge periods: one per started
15-minute period, counted from 10 minutes after the scheduled removal time; due only if the removal order was given
at least 20 minutes before the scheduled time (all times in minutes). -/
def surchargePeriods (orderTime scheduledTime actualRemoval : Nat) : Nat :=
  if orderTime + 20 ≤ scheduledTime then
    (actualRemoval - (scheduledTime + 10) + 14) / 15
  else 0

theorem surcharge_grace (o s a : Nat) (h : a ≤ s + 10) : surchargePeriods o s a = 0 := by
  unfold surchargePeriods; split <;> omega

theorem surcharge_monotone (o s a a' : Nat) (h : a ≤ a') :
    surchargePeriods o s a ≤ surchargePeriods o s a' := by
  unfold surchargePeriods; split <;> omega

/-! ## Arts. 29, 48, 49 — passenger and security fees -/

/-- Passenger attributes relevant to the exemptions. -/
structure Pax where
  ageYears : Nat
  directTransit : Bool
  /-- transfer at an Azores / Madeira airport subject to the fee, final destination another island of the same
  Region -/
  interIslandTransfer : Bool
  /-- forced return for technical, weather or similar reasons -/
  forcedReturn : Bool
  /-- on an aircraft of art. 26 n.º 4 a), b), c) or n.º 5 -/
  art26Aircraft : Bool
  /-- on an official mission aboard an aircraft in private service of the Portuguese State or of a foreign State
  under reciprocity -/
  officialStateMission : Bool

/-- Source: DL 254/2012 [corpo] art. 29 n.º 3 (vigor 2025-04-30). Exemption from the passenger service fee. -/
def paxFeeExempt (p : Pax) : Bool :=
  decide (p.ageYears < 2) || p.directTransit || p.interIslandTransfer || p.forcedReturn || p.art26Aircraft

/-- Who is charged a fee (art. 29 n.º 2, art. 48 n.º 3). -/
inductive Payer | carrier | aircraftOperator deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 29 n.º 2 (vigor 2025-04-30). The passenger fee is charged to the carrier on
commercial flights (which may pass it on) and to the aircraft operator on non-commercial flights. -/
def paxFeePayer (commercial : Bool) : Payer := if commercial then .carrier else .aircraftOperator

/-- Source: DL 254/2012 [corpo] art. 48 n.º 4 (vigor 2025-04-30). Exemption from the security fee. -/
def securityFeeExempt (p : Pax) : Bool :=
  decide (p.ageYears < 2) || p.directTransit || p.interIslandTransfer || p.officialStateMission

/-- Source: DL 254/2012 [corpo] art. 48 n.º 3 (vigor 2025-04-30). The security fee is charged to the carrier on
commercial flights and to the aircraft operator on non-commercial flights. -/
def securityFeePayer (commercial : Bool) : Payer := if commercial then .carrier else .aircraftOperator

/-- Source: DL 254/2012 [corpo] art. 49 a) (vigor 1900-01-01). Security fee per embarked passenger: component a)
(INAC and security forces) plus component b) (airport manager, including 100 % hold-baggage screening), each
possibly depending on the destination; zero for exempt passengers (art. 48 n.º 4). -/
def securityFeeFor {D : Type} (compA compB : D → Cents) (dest : D) (p : Pax) : Cents :=
  if securityFeeExempt p then 0 else compA dest + compB dest

theorem forced_return_pax_fee_vs_security :
    ∃ p : Pax, paxFeeExempt p = true ∧ securityFeeExempt p = false :=
  ⟨⟨30, false, false, true, false, false⟩, by decide, by decide⟩

/-! ## Art. 30 — opening fee -/

/-- Source: DL 254/2012 [corpo] art. 30 n.º 2 (vigor 1900-01-01). The opening outside hours must be requested at
least three hours ahead (times in minutes). -/
def openingRequestInTime (requestTime operationTime : Nat) : Bool := decide (requestTime + 180 ≤ operationTime)

/-- Source: DL 254/2012 [corpo] art. 30 n.º 5 (vigor 1900-01-01). Exemption from the opening fee: search and rescue,
or urgent and non-postponable internal-security / civil-protection or humanitarian missions, duly proven. -/
def openingFeeExempt (searchRescue urgentSecurityOrCivilProtection urgentHumanitarian proven : Bool) : Bool :=
  proven && (searchRescue || urgentSecurityOrCivilProtection || urgentHumanitarian)

/-! ## Arts. 34, 40, 43 -/

/-- Source: DL 254/2012 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The periodicity fixed by the manager for sending
ground-handling documents may not be below seven days in regular billing for continued service. -/
def periodicityLawful (continuedServiceBilling : Bool) (periodDays : Nat) : Bool :=
  !continuedServiceBilling || decide (7 ≤ periodDays)

/-- Source: DL 254/2012 [corpo] art. 40 n.º 3 (vigor 1900-01-01). The manager may order the removal of a vehicle
parked for at least 30 days. -/
def vehicleRemovable (daysParked : Nat) : Bool := decide (30 ≤ daysParked)

/-- Source: DL 254/2012 [corpo] art. 40 n.º 4 (vigor 1900-01-01). The vehicle may be retained until full payment of
the amounts owed. -/
def vehicleRetainable (owed paid : Cents) : Bool := decide (paid < owed)

/-- Source: DL 254/2012 [corpo] art. 43 n.º 2 (vigor 1900-01-01). The payment period set by the manager may not be
shorter than 20 days from the invoice issue date. -/
def paymentDeadlineLawful (issue deadline : Date) : Bool := decide (issue.toDays + 20 ≤ deadline.toDays)

/-- The month before `(y, m)`. -/
def prevMonth (y m : Nat) : Nat × Nat := if m ≤ 1 then (y - 1, 12) else (y, m - 1)

/-- Source: DL 254/2012 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Occupancy fees for month `(y, m)` fall due on the
1st day of the previous month. -/
def occupancyDue (y m : Nat) : Date := ⟨(prevMonth y m).1, (prevMonth y m).2, 1⟩

/-- Source: DL 254/2012 [corpo] art. 43 n.º 3 (vigor 1900-01-01), «até ao 8.º dia desse mês», and
DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). Last day to pay: the 8th of the previous month, or
the next working day when the manager's service is closed on the 8th. -/
def occupancyPayBy (C : Cal) (y m : Nat) : Date :=
  Date.ofDays (roll C.opn (Date.toDays ⟨(prevMonth y m).1, (prevMonth y m).2, 8⟩))

/-- 8 December is a holiday, so the fees of January may be paid until the 9th (a Tuesday in 2025).
-/
theorem occupancy_january :
    occupancyDue 2026 1 = ⟨2025, 12, 1⟩ ∧ occupancyPayBy pt 2026 1 = ⟨2025, 12, 9⟩ := by
  decide +kernel

/-- Source: DL 254/2012 [corpo] art. 43 n.º 4 (vigor 1900-01-01). Fees for use of the airport by aircraft are
collected before departure, unless a special collection regime has been fixed. -/
def aircraftFeesInTime (specialRegime paidBeforeDeparture : Bool) : Bool := specialRegime || paidBeforeDeparture

/-! ## Art. 55 — security-fee infringements -/

/-- Gravity of an aeronautical infringement. -/
inductive Gravity | muitoGrave | grave | leve deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 55 n.º 1 (vigor 2025-04-30). Failure to hand over the security-fee proceeds in
time, by amount owed (cents): very serious from 10 000 € (n.º 1), serious above 2 500 € and below 10 000 €
(n.º 2 a)), light up to 2 500 € (n.º 3 a)). -/
def proceedsGravity (owed : Cents) : Option Gravity :=
  if owed ≥ 1000000 then some .muitoGrave
  else if owed > 250000 ∧ owed < 1000000 then some .grave
  else if owed ≤ 250000 then some .leve
  else none

theorem art55_amount_partition (owed : Cents) : (proceedsGravity owed).isSome = true := by
  unfold proceedsGravity
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · unfold Cents at *; omega

theorem art55_amount_edges :
    proceedsGravity 250000 = some .leve ∧ proceedsGravity 250001 = some .grave ∧
      proceedsGravity 999999 = some .grave ∧ proceedsGravity 1000000 = some .muitoGrave := by decide

/-- Source: DL 254/2012 [corpo] art. 55 n.º 2 b) (vigor 2025-04-30). Late return of the traffic form by carriers /
operators (delay in hours beyond the legal deadline, positive): serious from 24 hours, light below (n.º 3 b)). -/
def formDelayGravity (delayHours : Nat) : Gravity := if delayHours ≥ 24 then .grave else .leve

/-- Source: DL 254/2012 [corpo] art. 55 n.º 2 c) (vigor 2025-04-30). Late sending of the traffic form to the ANAC
by the airport manager (positive delay in working days): serious above four working days, light up to four
(n.º 3 c)). -/
def anacDelayGravity (delayWorkingDays : Nat) : Option Gravity :=
  if delayWorkingDays = 0 then none
  else if delayWorkingDays > 4 then some .grave else some .leve

/-- Source: DL 254/2012 [corpo] art. 55 n.º 2 d) (vigor 2025-04-30). Returning traffic forms without correct and
complete information, or without authentication and signature, is serious. -/
def defectiveFormGravity : Gravity := .grave

theorem art55_forms_partition (h : Nat) :
    (formDelayGravity h = .grave ↔ 24 ≤ h) ∧ (formDelayGravity h = .leve ↔ h < 24) := by
  unfold formDelayGravity; split <;> simp <;> omega

theorem art55_anac_partition (d : Nat) (h : 0 < d) :
    (anacDelayGravity d = some .grave ↔ 4 < d) ∧ (anacDelayGravity d = some .leve ↔ d ≤ 4) := by
  unfold anacDelayGravity
  have : d ≠ 0 := by omega
  simp [this]

/-! ## Art. 63 — PRM-assistance infringements -/

/-- Infringements listed in art. 63 (by número and alínea). -/
inductive PrmInfringement
  | n1 (alinea : Fin 20)  -- n.º 1 a) to t)
  | n2 (alinea : Fin 4)   -- n.º 2 a) to d)
  | n3 (alinea : Fin 2)   -- n.º 3 a), b)
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 63 (vigor 1900-01-01). Gravity of the PRM-assistance infringements: n.º 1
(a) to t), e.g. refusal of booking or boarding, assistance below quality standards, lack of training) very serious;
n.º 2 (5-day written reasons, arrival / departure points, 36-hour notice, cost information) serious; n.º 3
(identification of points, publication of quality standards) light. -/
def prmGravity : PrmInfringement → Gravity
  | .n1 _ => .muitoGrave
  | .n2 _ => .grave
  | .n3 _ => .leve

/-! ## Art. 65 — economic regulation -/

/-- Source: DL 254/2012 [corpo] art. 65 n.os 1 to 3 (vigor 1900-01-01). Subject to economic regulation: an airport or
aerodrome open to commercial traffic (or an airport network) with more than 5 million passengers a year, or one
that INAC, by reasoned exceptional decision, finds to have market power over its users. -/
def economicallyRegulated (openToCommercial : Bool) (annualPax : Nat) (inacDecisionMarketPower : Bool) : Bool :=
  openToCommercial && (decide (annualPax > 5000000) || inacDecisionMarketPower)

/-- Source: DL 254/2012 [corpo] art. 65 n.º 4 (vigor 1900-01-01). An INAC decision under n.º 3 must be communicated
at least six months before the entry into force of the resulting fees (months as an index). -/
def inacNoticeInTime (communicationMonth feesEntryMonth : Nat) : Bool :=
  decide (communicationMonth + 6 ≤ feesEntryMonth)

theorem econ_reg_threshold_cliff :
    economicallyRegulated true 5000000 false = false ∧ economicallyRegulated true 5000001 false = true := by
  decide

end Law.Acts.DL_254_2012.P013
