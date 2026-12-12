import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# CISV (annex to Lei 22-A/2007), arts. 29 to 57: refund on export, suspension regimes, exemptions

## Articles formalized
29 (refund on dispatch or export); 30, 31, 32, 34, 35, 36, 37, 38 (temporary admission); 42, 43, 44
(export plates); 45, 46, 47, 48, 49, 50 (general rules of the exemptions); 52, 53, 54, 55, 56, 57 (social
bodies, taxis and rental cars, disabled persons).

## Modelling choices
* Money is in cents. Where a percentage applies, the result is kept exact in hundredths of a cent (said at each
  definition). The tax itself, and the tax under the general regime, are parameters.
* A period of days, months or years runs from the day after the event and includes its last day (Código Civil
  279.º b), c)); dates are compared by day number. Working days use any calendar `biz : Nat → Bool`, counted with
  `Law.Prazos.addC`. The transfer of a deadline that ends on a non-working day is not modelled.
* Facts left to judgment or proof ("força maior", "elevada dificuldade", "estritamente necessário") are inputs.
* CO₂ figures are whole g/km. A vehicle may have an NEDC figure, a WLTP figure or both. Arts. 52, 53 n.º 5 and 54
  ask for one "ou" the other below its limit; art. 53 n.º 1 asks that neither be above it. See `co2_wordings_differ`.
* 30.º n.º 1 "em cada período de 12 meses" is read as any 12 months, and six interpolated months as the number of
  days of six months counted from the start of that window.
* 47.º forbids renting the exempt car for 12 months, but 53.º exempts cars *for* rental with or without driver, and its
  n.º 5 c) regulates rentals "no período de ónus". We let 53.º prevail (`rentalUnder53`).
* 45.º n.º 4 recognises one vehicle per beneficiary also under 62.º, whose n.º 1 grants two to a married official. We
  read 62.º as the special rule (one of the two is registered in the spouse's name).
* 49.º n.º 1 sends to 50.º a death whose heir does not qualify. 50.º speaks of transfers after the 12 months of
  47.º; for a death within them we apply the same proportional formula, because 49.º refers to it without limit.
* 50.º does not say when the five (or four) years start. We count from the national plate, as 47.º and 48.º do.
* 55.º n.º 1 d) says "de 95%"; we read at least 95 %.
* 52.º n.º 1: the ONGPD status is read as required of the cooperatives and associations, not of the IPSS.

## Findings
* `mover_cannot_drive_before_moving`: 43.º gives the export plate to a person who is still to leave Portugal
  ("transferência iminente", within 90 days), but 44.º n.º 2 lets only non-residents drive the vehicle. Until the
  move, neither the holder nor resident relatives may drive it. Reading: the applicant is resident until the move.
* `concomitant_filing_conflict`: 45.º n.º 2 b) wants the exemption request "antes de apresentado o pedido de
  introdução no consumo"; 52.º n.º 2 and 56.º n.º 1 accept one "anterior ou concomitante". A request filed together
  with it is late under one rule and in time under the other. 52.º and 56.º may prevail as special rules.
* `readings37_differ`: 37.º n.º 2 "no prazo de quatro e oito dias, respectivamente" follows two pairs (residents or
  non-residents; dispatch or export). The readings differ for a resident who exports and a non-resident who dispatches.

## Tensions that the text can resolve (not findings)
* `plate42_outlives_44`: 44.º n.º 2 lets a vehicle with an export plate stay at most 90 days, while 42.º gives test
  vehicles such a plate for one year, renewable. 42.º n.º 3 speaks of "o prazo máximo de permanência dos veículos a que
  se refere o n.º 1", so 42.º sets its own period and prevails as the special rule.
* `after_four_years_tax_rises`: the scale of 35.º n.º 8 and 36.º n.º 6 ends after the 4th year (25 %). The natural
  reading is that no tax is due afterwards. If 33.º applied instead (general rules for used cars), the tax would rise.

## Left out
30.º n.os 8 and 9 (proof of residence; reference to customs law); 31.º n.º 4 (contents of the notice) and the reservation
for international conventions; 35.º n.º 3 and 36.º n.os 2, 4 and 8 as to plates, certificates, registration in
the Protocol services and the adaptation to agencies; 42.º n.º 3 (duty, without a deadline, to request one of the discharges
of 32.º when the period ends); the lists of documents of 53.º n.os 4 and 7 beyond one input.
-/

namespace Law.Acts.Lei_22_A_2007.P002
open Law Law.Date
open Law.LGT.Deadlines (addYears toDays_addYears_gap)
open Law.Prazos (addC addMonths six_months_span)

/-- `d` is not later than `limit` (by day number). -/
def onOrBefore (d limit : Date) : Bool := decide (d.toDays ≤ limit.toDays)

/-- `d` is at most `n` days after `start`. Days before `start` also satisfy it. -/
def withinDays (start d : Date) (n : Nat) : Bool := decide (d.toDays ≤ start.toDays + n)

/-- `d` is not later than the `n`-th working day after `start`. -/
def withinWorkingDays (biz : Nat → Bool) (start d : Date) (n : Nat) : Bool :=
  decide (d.toDays ≤ addC biz start.toDays n)

/-! ## 1. Refund on dispatch or export: 29 -/

/-- Source: Lei 22-A/2007 [anexo] art. 29 n.º 2 (vigor 2013-01-01). Percentage refunded, by the time from the national
definitive plate to the *request* for refund: 75 % up to one year, 50 % up to two, 25 % up to three, then nothing. -/
def refundPct (plate request : Date) : Nat :=
  if onOrBefore request (addYears plate 1) then 75
  else if onOrBefore request (addYears plate 2) then 50
  else if onOrBefore request (addYears plate 3) then 25
  else 0

/-- Facts of a refund request. -/
structure RefundRequest where
  plate : Date
  /-- Date of dispatch or export. -/
  departure : Date
  request : Date
  /-- Tax already collected, in cents. -/
  taxPaid : Cents
  plateCancelled : Bool
  nationalPurchaseInvoice : Bool
  commercialPurpose : Bool
  saleInvoice : Bool
  isExport : Bool
  /-- Copy of the dispatch declaration. -/
  dispatchDeclaration : Bool
  /-- Copy of the single administrative document with the exit authorisation endorsed. -/
  exportDocumentWithExit : Bool
  /-- Tax debts to the State in enforced collection. -/
  debtsInEnforcement : Bool
  /-- Those debts are under complaint, challenge, appeal or opposition, or paid in instalments with a guarantee. -/
  debtsContestedOrSecured : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 29 n.º 3 (vigor 2013-01-01). Documents: cancelled plate, national purchase
invoice, sale invoice for commercial purposes, and the dispatch declaration or the export document with exit. -/
def refundDocuments (r : RefundRequest) : Bool :=
  r.plateCancelled && r.nationalPurchaseInvoice && (!r.commercialPurpose || r.saleInvoice) &&
  (if r.isExport then r.exportDocumentWithExit else r.dispatchDeclaration)

/-- Source: Lei 22-A/2007 [anexo] art. 29 n.os 1, 4 and 5 (vigor 2013-01-01). Refund in hundredths of a cent: due if
the documents are complete, the request comes within one year of departure and there are no enforced tax debts
(unless contested or secured); amounts under 30 € are not refunded. -/
def refund (r : RefundRequest) : Int :=
  let value := r.taxPaid * refundPct r.plate r.request
  if refundDocuments r && onOrBefore r.request (addYears r.departure 1) &&
      (!r.debtsInEnforcement || r.debtsContestedOrSecured) && decide (300000 ≤ value)
  then value else 0

/-- A later request never raises the percentage, whatever the date of departure. -/
theorem refundPct_antitone (plate r r' : Date) (h : r.toDays ≤ r'.toDays) :
    refundPct plate r' ≤ refundPct plate r := by
  simp only [refundPct, onOrBefore, decide_eq_true_eq]
  repeat' split
  all_goals omega

/-- The year given by n.º 4 to file does not preserve the band: a car that leaves in its third year, with a request
within a year of leaving but after the third anniversary of the plate, gets nothing instead of 25 %. -/
theorem refund_lost_by_timely_request :
    refundPct ⟨2023, 1, 10⟩ ⟨2025, 12, 20⟩ = 25 ∧ refundPct ⟨2023, 1, 10⟩ ⟨2026, 6, 1⟩ = 0 ∧
    onOrBefore ⟨2026, 6, 1⟩ (addYears ⟨2025, 12, 20⟩ 1) = true := by decide

/-! ## 2. Temporary admission: 30, 31, 32 -/

/-- Days of the stays `(in, out)` that fall between day numbers `lo` and `hi` (day of entry not counted). -/
def daysInside (stays : List (Date × Date)) (lo hi : Nat) : Nat :=
  (stays.map fun s => min s.2.toDays hi - max s.1.toDays lo).sum

/-- In every window of `window` months that opens with a stay, the stays add up to at most the days of `cap` months
counted from the opening. Only windows that open with a stay are tested: among windows of equal length, the fullest one
does. -/
def capInWindow (cap window : Nat) (stays : List (Date × Date)) : Bool :=
  stays.all fun s => decide
    (daysInside stays s.1.toDays (addMonths s.1 window).toDays ≤ (addMonths s.1 cap).toDays - s.1.toDays)

/-- Facts on the residence of an individual. -/
structure Ties where
  /-- Days of normal residence in Portugal in the calendar year. -/
  daysInPortugal : Nat
  personalInPortugal : Bool
  hasProfessionalTies : Bool
  professionalInPortugal : Bool
  /-- For a person without professional ties: personal ties that show close relations with the place of living. -/
  closeRelations : Bool
  /-- The ties lie in different places and the person therefore lives alternately in two or more Member States. -/
  alternatesBetweenStates : Bool
  /-- Returns regularly to the place of the personal ties. -/
  returnsRegularly : Bool

inductive Person
  | individual (t : Ties)
  | legal (seatInPortugal permanentEstablishmentInPortugal : Bool)

/-- Source: Lei 22-A/2007 [anexo] art. 30 n.os 6 and 7 (vigor 2010-04-29). Resident: an individual with normal
residence in Portugal for at least 185 days per calendar year owing to personal and professional ties (or only
personal ones showing close relations, without a profession); one who works elsewhere and alternates between Member
States resides where the personal ties are, if returning there regularly; a legal person with its seat or a permanent establishment here. -/
def isResident : Person → Bool
  | .legal seat est => seat || est
  | .individual t =>
    (decide (185 ≤ t.daysInPortugal) && t.personalInPortugal &&
      (if t.hasProfessionalTies then t.professionalInPortugal else t.closeRelations)) ||
    (t.hasProfessionalTies && !t.professionalInPortugal && t.personalInPortugal &&
      t.alternatesBetweenStates && t.returnsRegularly)

/-- Source: Lei 22-A/2007 [anexo] art. 30 n.º 1 (vigor 2010-04-29). Temporary admission with suspension of the tax:
definitive plate of another Member State, registered in the name of a non-resident, brought in by the owner or lawful
holder for private use, for at most six months, consecutive or not, in each 12 months. -/
def temporaryAdmission (definitivePlateOtherState registeredToResident broughtByOwnerOrHolder privateUse : Bool)
    (stays : List (Date × Date)) : Bool :=
  definitivePlateOtherState && !registeredToResident && broughtByOwnerOrHolder && privateUse &&
  capInWindow 6 12 stays

/-- Facts on who drives a car under temporary admission. -/
structure Driver where
  /-- Owner, spouse or partner, first-degree ascendant or descendant of the owner, or lawful holder. -/
  ownerFamilyOrHolder : Bool
  resident : Bool
  forceMajeureOrBreakdown : Bool
  professionalDriverContract : Bool
  carriesDefinitiveTitles : Bool
  /-- Accredited employee of a rental company, authorised to drive. -/
  authorisedRentalEmployee : Bool
  lightVehicle : Bool
  /-- On the way back to the State of registration. -/
  returnTrip : Bool
  /-- Prior authorisation of the customs office. -/
  customsAuthorisation : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 30 n.os 2, 3, 4 and 5 (vigor 2010-04-29). Who may drive: the non-resident
owner, close family or lawful holder; others in force majeure, breakdown or under a professional driving contract, with
the vehicle's definitive titles; rental staff authorised to return a light car. A resident always needs prior
customs authorisation. -/
def mayDrive30 (d : Driver) : Bool :=
  ((d.ownerFamilyOrHolder && !d.resident) ||
   ((d.forceMajeureOrBreakdown || d.professionalDriverContract) && d.carriesDefinitiveTitles) ||
   (d.authorisedRentalEmployee && d.lightVehicle && d.returnTrip)) &&
  (!d.resident || d.customsAuthorisation)

/-- A single stay within the limit: it is enough to leave by the day six months after entry. -/
theorem single_stay_ok (a b : Date) (h : b.toDays ≤ (addMonths a 6).toDays) :
    capInWindow 6 12 [(a, b)] = true := by
  simp only [capInWindow, daysInside, List.all_cons, List.all_nil, List.map_cons, List.map_nil, List.sum_cons,
    List.sum_nil, Bool.and_true, decide_eq_true_eq]
  omega

/-- Six months (181 to 184 days) never reach the 185 days of n.º 6, so one stay that uses the whole period of n.º 1
does not by its length make the visitor a resident. -/
theorem six_months_below_residence (a b : Date) (hv : a.valid = true) (hy : 1 ≤ a.y)
    (h : b.toDays ≤ (addMonths a 6).toDays) : b.toDays - a.toDays < 185 := by
  have := six_months_span a hv hy
  omega

/-- Facts on a vehicle with a provisional plate of another Member State. -/
structure Provisional where
  entry : Date
  /-- Last day on which the plate is valid. -/
  plateExpiry : Date
  admittedAndDrivenByOwnerOrHolder : Bool
  resident : Bool
  /-- Requested the circulation permit (guia de circulação) at customs. -/
  permitRequested : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 31 n.os 1 and 2 (vigor 2012-01-01). Provisional plates: admission for at most 90
days from entry, only while the plate is valid, if a non-resident owner or holder brings and drives the vehicle and
requests a circulation permit. -/
def provisionalAllowed (p : Provisional) (d : Date) : Bool :=
  withinDays p.entry d 90 && onOrBefore d p.plateExpiry &&
  p.admittedAndDrivenByOwnerOrHolder && !p.resident && p.permitRequested

/-- Source: Lei 22-A/2007 [anexo] art. 31 n.º 2 (vigor 2012-01-01). Circulating after the plate expired counts as
illegal release for consumption. -/
def provisionalIllegalRelease (p : Provisional) (d : Date) : Bool := !onOrBefore d p.plateExpiry

inductive AfterNotice | permitIssued | seizureAndInfractionReport
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 31 n.º 3 (vigor 2012-01-01). The owner or holder of a vehicle found in breach is
notified to go to customs within two working days to obtain the permit, on pain of seizure and report of the infraction. -/
def afterNotice31 (biz : Nat → Bool) (notified : Date) (attended : Option Date) : AfterNotice :=
  match attended with
  | some d => if withinWorkingDays biz notified d 2 then .permitIssued else .seizureAndInfractionReport
  | none => .seizureAndInfractionReport

/-- Events that may end temporary admission or importation. -/
inductive Discharge
  | releaseForConsumption
  | dispatchOrExport
  | abandonmentToState (freeOfCharges : Bool)
  | destruction (underCustomsControl accidentBreakdownOrCrime provenToCustoms forScrap : Bool)
  | expiry (codeSetsTerm termElapsed : Bool)

/-- Source: Lei 22-A/2007 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Whether the event ends the regime. Abandonment must
be free of charges; destruction must be under customs control or come from a proven accident, serious breakdown or
crime with the vehicle meant for scrap; expiry needs a term set by the Code. The condition of d) is read as attached to the second case only. -/
def endsRegime : Discharge → Bool
  | .releaseForConsumption => true
  | .dispatchOrExport => true
  | .abandonmentToState free => free
  | .destruction control event proven scrap => control || (event && proven && scrap)
  | .expiry set elapsed => set && elapsed

/-- Source: Lei 22-A/2007 [anexo] art. 32 n.º 2 (vigor 1900-01-01). A vehicle found in infraction leaves only under
customs control and after the liability for the contra-ordenação is settled. -/
def infringingVehicleMayLeave (foundInInfraction underCustomsControl liabilitySettled : Bool) : Bool :=
  !foundInInfraction || (underCustomsControl && liabilitySettled)

/-- Source: Lei 22-A/2007 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Dispatch or export of a vehicle admitted under 36.º
needs a request; without a decision it is tacitly granted once 90 days have passed. Export also requires the single
administrative document. `decision` is the express decision, if one was taken before tacit approval. -/
def diplomaticVehicleMayLeave (requested : Option Date) (decision : Option Bool) (d : Date)
    (isExport singleDocument : Bool) : Bool :=
  (match requested, decision with
   | none, _ => false
   | some _, some granted => granted
   | some r, none => !withinDays r d 90) && (!isExport || singleDocument)

/-! ## 3. Missions, study and cross-border work: 34 -/

/-- Source: Lei 22-A/2007 [anexo] art. 34 n.os 1 and 3 (vigor 2008-09-01). Persons in Portugal for a mission of limited
duration, an internship or study, who keep residence and personal ties in another Member State, with a vehicle in the
normal series of another Member State: regime until the purpose is concluded, if requested with documents within 30 days of entry. -/
def missionRegime (normalSeriesOtherState limitedMissionInternshipOrStudy keepsResidenceAndTies documents : Bool)
    (entry request conclusion d : Date) : Bool :=
  normalSeriesOtherState && limitedMissionInternshipOrStudy && keepsResidenceAndTies && documents &&
  withinDays entry request 30 && onOrBefore d conclusion

/-- Contents of the declaration of a cross-border worker. -/
structure CrossBorderDeclaration where
  nameIdResidenceTaxNumber : Bool
  workplace : Bool
  isEmployee : Bool
  employerIdentified : Bool
  vehicleMakeModelPlate : Bool
  /-- Sent by registered post or delivered by hand. -/
  registeredOrDelivered : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 34 n.os 2 and 4 (vigor 2008-09-01). Cross-border workers: residence in Spain with
the household (if any), regular commuting to a workplace in Portugal, and a complete declaration to customs. -/
def crossBorderRegime (residesInSpain hasHousehold householdInSpain commutesRegularly : Bool)
    (c : CrossBorderDeclaration) : Bool :=
  residesInSpain && (!hasHousehold || householdInSpain) && commutesRegularly &&
  c.nameIdResidenceTaxNumber && c.workplace && (!c.isEmployee || c.employerIdentified) &&
  c.vehicleMakeModelPlate && c.registeredOrDelivered

/-- Source: Lei 22-A/2007 [anexo] art. 34 n.º 5 (vigor 2008-09-01). Last day (number) for customs to send the circulation
permit: the 8th working day after it receives the declaration. -/
def permitDeadline34 (biz : Nat → Bool) (received : Date) : Nat := addC biz received.toDays 8

inductive RoadCheck
  | mayProceed
  /-- The document must be presented at the customs office of the workplace by this day number; no seizure. -/
  | presentBy (day : Nat)
  /-- Copy of the declaration shown although the permit was already issued: no rule of 34.º. -/
  | notRegulated
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 34 n.os 6, 7 and 8 (vigor 2008-09-01). Roadside check of a cross-border worker:
the permit suffices; until it is issued, so does a copy of the declaration with proof of delivery or posting; with
neither, 10 working days to present it, without seizure or immobilisation of the vehicle (liability for the
contra-ordenação remains). -/
def roadCheck34 (biz : Nat → Bool) (check : Date) (showsPermit showsCopyWithProof permitIssued : Bool) : RoadCheck :=
  if showsPermit then .mayProceed
  else if showsCopyWithProof then (if permitIssued then .notRegulated else .mayProceed)
  else .presentBy (addC biz check.toDays 10)

/-! ## 4. EU officials and diplomatic missions: 35, 36 -/

/-- Source: Lei 22-A/2007 [anexo] art. 35 n.os 1, 2 and 7 (vigor 2022-06-28). Officials and agents of the European
Communities, or staff of intergovernmental organisations established here, who take up residence for professional reasons:
one car or motorcycle for personal use, bought in the State of last residence, in that of nationality or in Portugal,
while they hold office, on a documented request filed within one year of taking office. -/
def officialRegime (euOfficialOrIntergovernmentalStaff residenceForWork personalUse : Bool)
    (boughtInLastResidence boughtInStateOfNationality boughtInPortugal documents : Bool) (vehicles : Nat)
    (officeStart request : Date) (officeEnd : Option Date) (d : Date) : Bool :=
  euOfficialOrIntergovernmentalStaff && residenceForWork && personalUse &&
  (boughtInLastResidence || boughtInStateOfNationality || boughtInPortugal) && documents &&
  decide (vehicles ≤ 1) && onOrBefore request (addYears officeStart 1) &&
  (match officeEnd with | some e => onOrBefore d e | none => true)

/-- Source: Lei 22-A/2007 [anexo] art. 35 n.os 3 and 4 (vigor 2022-06-28). Who may drive: the beneficiary, the spouse or
partner, and direct ascendants and descendants living in the same household (read as a condition on the relatives in
line); others only if the director-general authorises them, for force majeure, a special situation or a contract as driver. -/
def mayDrive35 (beneficiary spouseOrPartner directLine sameHousehold : Bool)
    (forceMajeureOrSpecial driverContract authorised : Bool) : Bool :=
  beneficiary || spouseOrPartner || (directLine && sameHousehold) ||
  ((forceMajeureOrSpecial || driverContract) && authorised)

/-- Source: Lei 22-A/2007 [anexo] art. 35 n.os 5 and 6 (vigor 2022-06-28). Replacement of the vehicle, with suspension of
the tax: four years after the first privileged registration certificate, or earlier if the vehicle was regularised
under 33.º. An official already resident when taking office gets access four years after that start.
`boughtInMemberState`: the new vehicle comes from the national market or that of another Member State. -/
def mayReplace35 (residentAtStart regularisedUnder33 boughtInMemberState : Bool)
    (officeStart firstCertificate d : Date) : Bool :=
  boughtInMemberState &&
  (if residentAtStart then !onOrBefore d (addYears officeStart 4)
   else !onOrBefore d (addYears firstCertificate 4) || regularisedUnder33)

/-- Source: Lei 22-A/2007 [anexo] art. 35 n.º 6 (vigor 2022-06-28). An official already resident in Portugal when taking
office may use a registration certificate, from the start, for the car or motorcycle he or she owns. -/
def mayUseCertificate35 (official residentAtStart ownsVehicle : Bool) : Bool := official && residentAtStart && ownsVehicle

/-- Percentage of the tax by year since the vehicle entered Portugal; `none` after the fourth year. -/
def scalePct (entry d : Date) : Option Nat :=
  if onOrBefore d (addYears entry 1) then some 100
  else if onOrBefore d (addYears entry 2) then some 75
  else if onOrBefore d (addYears entry 3) then some 50
  else if onOrBefore d (addYears entry 4) then some 25
  else none

/-- Source: Lei 22-A/2007 [anexo] art. 35 n.º 8 (vigor 2022-06-28); art. 36 n.º 6 (vigor 2024-01-01). Tax, in hundredths
of a cent, when the vehicle is released for consumption before four years have passed: 100, 75, 50 or 25 % of the tax by
year since entry, or the tax of the general regime (`general`, same unit) if lower. `none` once the four years have
passed: the two paragraphs do not say what is then due. -/
def earlyReleaseTax (tax : Cents) (general : Int) (entry d : Date) : Option Int :=
  (scalePct entry d).map fun p => min (tax * p) general

/-- Percentage of the tax left by table D of 11.º n.º 1 (vigor 2025-01-01) for a used car, `years` being the completed
or current year of use (1 = up to one year, 11 or more = over 10 years). -/
def usedCarPct (years : Nat) : Nat :=
  match years with
  | 0 | 1 => 90 | 2 => 80 | 3 => 72 | 4 => 65 | 5 => 57 | 6 => 48 | 7 => 40 | 8 => 35 | 9 => 30 | 10 => 25 | _ => 20

/-- What follows if, after four years, 33.º sent the vehicle to the rules for used cars. The natural reading is instead
that the scale ends at zero, and then there is no rise. In the 4th year at most
25 % of the tax is due. After it, table D would take more than 25 % from any car in its first 9 years of use, for
every amount of tax; only a car over 10 years old pays less. A car new on entry is then in its 5th year and pays 57 %. -/
theorem after_four_years_tax_rises (years : Nat) (tax general : Int) (ht : 0 < tax) :
    (years ≤ 9 → min (tax * 25) general < tax * usedCarPct years) ∧
    (years = 10 → tax * usedCarPct years = tax * 25) ∧
    (11 ≤ years → tax * usedCarPct years < tax * 25) ∧ usedCarPct 5 = 57 := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_, rfl⟩
  · have : years = 0 ∨ years = 1 ∨ years = 2 ∨ years = 3 ∨ years = 4 ∨ years = 5 ∨ years = 6 ∨ years = 7 ∨
      years = 8 ∨ years = 9 := by omega
    rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> simp only [usedCarPct] <;> omega
  · subst h; rfl
  · have : usedCarPct years = 20 := by
      unfold usedCarPct
      split <;> first | omega | rfl
    rw [this]; omega

/-- Holders entitled under 36.º n.º 1 a) to e). -/
inductive Holder36
  /-- a) mission or consulate, with the maximum set by the Ministry of Foreign Affairs. -/
  | mission (ministryMaximum : Nat)
  | headOfMission
  /-- c) other officials on the diplomatic list; `family`: married, in a de facto union or with dependent family. -/
  | diplomaticStaff (family : Bool)
  | careerConsul (family : Bool)
  | administrativeOrTechnical (permanentResidentInPortugal : Bool)

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.º 1 (vigor 2024-01-01). Maximum number of cars or motorcycles under the
regime, subject to reciprocity: the ministry's number for a mission, three for its head, one (two with family) for
diplomatic staff and career consuls, one for administrative or technical staff not permanently resident here. -/
def maxVehicles36 (reciprocity : Bool) (h : Holder36) : Nat :=
  if !reciprocity then 0 else
  match h with
  | .mission n => n
  | .headOfMission => 3
  | .diplomaticStaff family | .careerConsul family => if family then 2 else 1
  | .administrativeOrTechnical permanent => if permanent then 0 else 1

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.os 2 and 3 (vigor 2024-01-01). Deadlines: acquisition, admission or
importation within one year of the person's arrival, and a documented request within six months of `entry`. n.º 3
does not say whose "entrada em território nacional" counts, so `entry` is an input. -/
def deadlines36 (arrival acquired entry request : Date) (documents : Bool) : Bool :=
  onOrBefore acquired (addYears arrival 1) && onOrBefore request (addMonths entry 6) && documents

/-- If `entry` in n.º 3 were the person's arrival, a vehicle acquired more than six months after it could never be
requested in time, although n.º 2 allows a year. Counting from the vehicle's entry avoids this. -/
theorem deadlines36_person_reading (arrival acquired request : Date) (documents : Bool)
    (h1 : (addMonths arrival 6).toDays < acquired.toDays) (h2 : acquired.toDays ≤ request.toDays) :
    deadlines36 arrival acquired arrival request documents = false := by
  have : ¬ request.toDays ≤ (addMonths arrival 6).toDays := by omega
  simp [deadlines36, onOrBefore, this]

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.º 5 (vigor 2024-01-01). When a person of b) to e) leaves office in Portugal
without a transfer of the vehicle to another entitled holder, its registration is cancelled. -/
def registrationCancelled36 (h : Holder36) (leftOffice transferredToEntitled : Bool) : Bool :=
  match h with
  | .mission _ => false
  | _ => leftOffice && !transferredToEntitled

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.os 2 and 5 (vigor 2024-01-01). The vehicle is in the regime while it stays in
the effective service of the entitled entities and its registration is not cancelled. -/
def staysInRegime36 (h : Holder36) (inEffectiveService leftOffice transferredToEntitled : Bool) : Bool :=
  inEffectiveService && !registrationCancelled36 h leftOffice transferredToEntitled

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.º 7 (vigor 2024-01-01). Replacement, with suspension, of a vehicle whose
regime was discharged under 32.º: once only, within six months (read as counted from the discharge), by a vehicle bought
in Portugal or another Member State; for a mission or consulate "não há limites" (read as none of number, time or origin). -/
def mayReplace36 (h : Holder36) (earlierReplacements : Nat) (boughtInMemberState : Bool)
    (discharge replacement : Date) : Bool :=
  match h with
  | .mission _ => true
  | _ => boughtInMemberState && decide (earlierReplacements = 0) && onOrBefore replacement (addMonths discharge 6)

/-- Source: Lei 22-A/2007 [anexo] art. 36 n.º 9 (vigor 2024-01-01). Agency staff already resident in Portugal when taking
office follow 35.º n.º 6: a certificate for the vehicle they own (`mayUseCertificate35`) and access to replacement four
years after that start. -/
def agencyResidentStaffMayReplace (boughtInMemberState : Bool) (officeStart d : Date) : Bool :=
  mayReplace35 true false boughtInMemberState officeStart officeStart d

/-! ## 5. Rental cars, exhibitions: 37, 38 -/

/-- Source: Lei 22-A/2007 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Temporary admission of rental cars in the normal
series of a Member State, of a rental company regularly formed in the EU, in performance of its contracts, if the
customer is neither established nor resident in Portugal. -/
def rentalAdmission (euRentalCompany normalSeries performingContract customerEstablishedOrResident : Bool) : Bool :=
  euRentalCompany && normalSeries && performingContract && !customerEstablishedOrResident

/-- The two pairs that "respectivamente" may follow in 37.º n.º 2. -/
inductive Reading37 | byCustomer | byDestination
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Days to take the re-rented car out of Portugal, "quatro
e oito dias, respectivamente": by customer, 4 for residents and 8 for non-residents; by destination, 4 for dispatch
to a Member State and 8 for export. -/
def exitDays (r : Reading37) (customerResident isExport : Bool) : Nat :=
  match r with
  | .byCustomer => if customerResident then 4 else 8
  | .byDestination => if isExport then 8 else 4

/-- Source: Lei 22-A/2007 [anexo] art. 37 n.º 2 (vigor 1900-01-01). A car that is in Portugal when its contract ends may be
rented again, to residents or not, within five days, to be dispatched or exported within `exitDays` (read as
counted from the new rental). -/
def reRentalAllowed (r : Reading37) (contractEnd reRental exit : Date) (customerResident isExport : Bool) : Bool :=
  withinDays contractEnd reRental 5 && withinDays reRental exit (exitDays r customerResident isExport)

/-- Source: Lei 22-A/2007 [anexo] art. 37 n.º 3 (vigor 1900-01-01). In the same five days an employee of the rental
company, even a resident, may drive the car to return it to the country where the contract began. -/
def employeeMayReturn (contractEnd d : Date) (employee returningToOrigin : Bool) : Bool :=
  employee && returningToOrigin && withinDays contractEnd d 5

/-- Consequences of a breach of 37.º n.os 1 to 3. -/
structure Breach37 where
  illegalRelease : Bool
  immediateSeizure : Bool
  companyAndUserJointlyLiable : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 37 n.º 4 (vigor 1900-01-01). A breach of the preceding paragraphs is illegal release
for consumption, with immediate seizure and joint liability of the company and the user. -/
def breach37 (rulesObserved : Bool) : Breach37 := ⟨!rulesObserved, !rulesObserved, !rulesObserved⟩

/-- **Finding.** The two readings of "respectivamente" differ exactly for a resident who exports and for a non-resident
who dispatches to a Member State. With an exit on days 5 to 8, one reading gives a lawful trip and the other a seizure. -/
theorem readings37_differ (customerResident isExport : Bool) :
    exitDays .byCustomer customerResident isExport ≠ exitDays .byDestination customerResident isExport ↔
    customerResident = isExport := by
  cases customerResident <;> cases isExport <;> decide

/-- Source: Lei 22-A/2007 [anexo] art. 38 (vigor 1900-01-01). Vehicles only for fairs, exhibitions, presentations, races,
training, tests or demonstrations: admission for at most 90 days (from entry), on a documented request made before
entry or within 10 days after it, under the tax responsibility of the organiser or of the owner. -/
def exhibitionRegime (exclusiveEventUse documents organiserOrOwnerResponsible : Bool) (entry request d : Date) : Bool :=
  exclusiveEventUse && documents && organiserOrOwnerResponsible &&
  withinDays entry request 10 && withinDays entry d 90

/-! ## 6. Export plates: 42, 43, 44 -/

/-- A manufacturer that asks for export plates for test vehicles. -/
structure TestFleet where
  lightCarsMadeInPortugal : Bool
  /-- Durability tests in real traffic, or other tests. -/
  forTests : Bool
  researchDepartmentInPortugal : Bool
  /-- Gross turnover on the national market in the previous year, in cents. -/
  turnoverPreviousYear : Cents
  /-- Vehicles strictly necessary for the tests. -/
  necessary : Nat
  /-- Vehicles in this situation at the moment. -/
  vehicles : Nat

/-- Source: Lei 22-A/2007 [anexo] art. 42 n.os 1 and 2 (vigor 1900-01-01). Export plates for test vehicles: light cars
made in Portugal, a company with a research department here and a gross national turnover above 300 000 000 € in the
previous year, no more vehicles than strictly necessary and never over 50 at a time. -/
def testPlatesAllowed (f : TestFleet) : Bool :=
  f.lightCarsMadeInPortugal && f.forTests && f.researchDepartmentInPortugal &&
  decide (30000000000 < f.turnoverPreviousYear) && decide (f.vehicles ≤ f.necessary) && decide (f.vehicles ≤ 50)

/-- Source: Lei 22-A/2007 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Last day of the plate: one year, renewable once. -/
def testPlateEnd (granted : Date) (renewed : Bool) : Date := addYears granted (if renewed then 2 else 1)

/-- Source: Lei 22-A/2007 [anexo] art. 42 n.º 2 a), b) (vigor 1900-01-01). Conditions of circulation, whose absence is
illegal release for consumption: permanent "VEÍCULO DE ENSAIO" lettering on the sides and rear, not smaller than the
plate, and a driver who is an accredited employee of the company or an employee of the contracted testing company. -/
def testCirculationLawful (lettering accreditedEmployee contractedTesterEmployee : Bool) : Bool :=
  lettering && (accreditedEmployee || contractedTesterEmployee)

/-- Source: Lei 22-A/2007 [anexo] art. 43 (vigor 1900-01-01). Export plate on transfer of residence from Portugal: the
imminent transfer must be proven (contract of employment, residence request, lease or other suitable means) and must take
place within 90 days of the issue of the customs circulation document. -/
def moverPlateAllowed (leavesPortugal transferProven : Bool) (documentIssued transfer : Date) : Bool :=
  leavesPortugal && transferProven && withinDays documentIssued transfer 90

/-- Who drives a vehicle with an export plate. -/
inductive ExportPlateDriver
  | holder
  | spouseOrPartner
  | firstDegreeRelative
  /-- The holder is a legal person and the driver is duly authorised. -/
  | authorisedByLegalPerson
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 44 (vigor 1900-01-01). A vehicle with an export plate may circulate within the
validity of the plate stated in the customs document and may stay in Portugal at most 90 days (read as from the plate),
driven by the holder, spouse or partner, first-degree relatives or, for a legal person, an authorised driver, none of
them resident or established in Portugal. Test vehicles follow 42.º instead (see `plate42_outlives_44`). -/
def exportPlateCirculation (plate validUntil d : Date) (driver : ExportPlateDriver) (residentOrEstablished : Bool) : Bool :=
  onOrBefore d validUntil && withinDays plate d 90 && driver != .other && !residentOrEstablished

/-- Why 42.º must be read as a special rule: its plate is valid for at least 362 days whatever the grant date, but 44.º
n.º 2, if applied to it, would allow no circulation after day 90, whoever drives. 42.º n.º 3 treats the plate's own
period as the "prazo máximo de permanência". -/
theorem plate42_outlives_44 (granted : Date) (hy : 1 ≤ granted.y) (hd : granted.d ≤ daysInMonth granted.y granted.m) :
    granted.toDays + 362 ≤ (testPlateEnd granted false).toDays ∧
    ∀ d driver res, granted.toDays + 90 < d.toDays →
      exportPlateCirculation granted (testPlateEnd granted false) d driver res = false := by
  constructor
  · have h := toDays_addYears_gap granted 0 1 hy
    have e : addYears granted 0 = granted := by
      simp [addYears, Nat.min_eq_left hd]
    rw [e] at h
    simp only [testPlateEnd, Bool.false_eq_true, if_false]
    simpa using h
  · intro d driver res h
    have : ¬ d.toDays ≤ granted.toDays + 90 := by omega
    simp [exportPlateCirculation, withinDays, this]

/-- **Finding.** A person entitled to the plate under 43.º who moves on `transfer` is resident before that day, so
44.º n.º 2 bars them from driving the vehicle on every earlier day, in any of the capacities it lists. -/
theorem mover_cannot_drive_before_moving (plate validUntil transfer d : Date) (driver : ExportPlateDriver)
    (h : d.toDays < transfer.toDays) :
    exportPlateCirculation plate validUntil d driver (decide (d.toDays < transfer.toDays)) = false := by
  simp [exportPlateCirculation, h]

/-! ## 7. General rules of the exemptions: 45 to 50 -/

/-- Exemptions of chapter VI, by article. -/
inductive Exemption | e51 | e52 | e53 | e54 | e57A | e58 | e62 | e63
  deriving DecidableEq, Repr

/-- Time of the exemption request relative to the request for release for consumption. -/
inductive Filing | before | together | after
  deriving DecidableEq, Repr

/-- Two readings of 45.º n.º 2 b) "Antes de apresentado o pedido de introdução no consumo ou pago o imposto pelo operador
registado": before whichever comes first, or, through a registered operator, until payment. -/
inductive Reading45 | whicheverFirst | operatorUntilPayment
  deriving DecidableEq, Repr

/-- Facts on the time of an exemption request. -/
structure ExemptionRequest where
  request : Date
  /-- Transfer of residence (58.º) or end of office (62.º, 63.º). -/
  trigger : Date
  filing : Filing
  viaRegisteredOperator : Bool
  /-- The registered operator had already paid the tax. -/
  taxPaid : Bool
  /-- Date of the plate, when a transformation of the vehicle is what gives rise to the tax. -/
  transformationPlate : Option Date

/-- Source: Lei 22-A/2007 [anexo] art. 45 n.º 2 (vigor 2024-01-01). Time to request recognition: 12 months from the transfer
of residence (58.º); six months from the end of office (62.º, 63.º); in the other cases before the request for release
for consumption or payment by the registered operator, or within 30 days of the plate when a taxable transformation occurs. -/
def requestInTime45 (rd : Reading45) (e : Exemption) (r : ExemptionRequest) : Bool :=
  match e with
  | .e58 => onOrBefore r.request (addMonths r.trigger 12)
  | .e62 | .e63 => onOrBefore r.request (addMonths r.trigger 6)
  | _ =>
    (match r.transformationPlate with | some p => withinDays p r.request 30 | none => false) ||
    (match rd with
     | .whicheverFirst => r.filing == .before && !(r.viaRegisteredOperator && r.taxPaid)
     | .operatorUntilPayment => if r.viaRegisteredOperator then !r.taxPaid else r.filing == .before)

/-- Source: Lei 22-A/2007 [anexo] art. 45 n.º 3 (vigor 2024-01-01). Leased vehicles qualify: financial leasing if the
vehicle's documents identify the lessee; operational leasing with a contract made with the beneficiary, shown on request. -/
def leaseAccepted (financial lesseeInDocuments operationalContractWithBeneficiary shownOnRequest : Bool) : Bool :=
  if financial then lesseeInDocuments else operationalContractWithBeneficiary && shownOnRequest

/-- Source: Lei 22-A/2007 [anexo] art. 45 n.os 4 and 5 (vigor 2024-01-01). Vehicles per recognition: one per beneficiary under
58.º, 62.º and 63.º, one per household under 57.º-A; `none` = no limit here. `marriedOfficial62`: the case of 62.º n.º 1 in
which that article itself grants two vehicles; we let it prevail. -/
def vehicleLimit45 (e : Exemption) (marriedOfficial62 : Bool) : Option Nat :=
  match e with
  | .e62 => some (if marriedOfficial62 then 2 else 1)
  | .e58 | .e63 | .e57A => some 1
  | _ => none

/-- Source: Lei 22-A/2007 [anexo] art. 45 n.º 6 (vigor 2024-01-01). After a refusal the applicant has 30 days from the
notification to declare the destination of the vehicle; otherwise there is illegal release for consumption. -/
def illegalAfterRefusal (notified : Date) (declared : Option Date) (d : Date) : Bool :=
  !withinDays notified d 30 && !(match declared with | some x => withinDays notified x 30 | none => false)

/-- Source: Lei 22-A/2007 [anexo] art. 45 n.º 7 (vigor 2024-01-01). A recognised exemption lapses unless the beneficiary
files the DAV for the plate within six months of the notification. -/
def exemptionLapsed (notified : Date) (davFiled : Option Date) (d : Date) : Bool :=
  !onOrBefore d (addMonths notified 6) &&
  !(match davFiled with | some x => onOrBefore x (addMonths notified 6) | none => false)

/-- Source: Lei 22-A/2007 [anexo] art. 46 (vigor 1900-01-01). Circulation of the exempt vehicle. Before the decision: if
customs authorises it and the driver is the owner, the spouse or partner, or a first-degree relative of the same
household (read as a condition on the relatives). After recognition and before the registration certificate: for 60 days from the national plate, with the request for
release for consumption showing the plate. -/
def exemptVehicleMayCirculate (recognised customsAuthorised ownerOrSpouse firstDegreeSameHousehold : Bool)
    (plate : Option Date) (carriesRequestWithPlate : Bool) (d : Date) : Bool :=
  if recognised then
    (match plate with | some p => withinDays p d 60 | none => false) && carriesRequestWithPlate
  else customsAuthorised && (ownerOrSpouse || firstDegreeSameHousehold)

/-- What the beneficiary does with the exempt car. -/
inductive Disposal
  | keepsUsing
  | sellsOrGives
  /-- Rents it out; `rentalUnder53`: the exemption is that of 53.º, granted for rental with or without driver. -/
  | rentsOut (rentalUnder53 : Bool)
  | lends
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 47 n.º 1 (vigor 2018-01-01). For 12 months from the national plate the beneficiary
may not sell, give, rent out or lend the exempt car; a breach makes the whole tax due, besides criminal or
contra-ordenação liability. Rental in the activity for which 53.º grants the exemption is taken as allowed. -/
def breach47 (act : Disposal) (plate d : Date) : Bool :=
  onOrBefore d (addMonths plate 12) &&
  (match act with
   | .keepsUsing => false
   | .sellsOrGives | .lends => true
   | .rentsOut under53 => !under53)

/-- Source: Lei 22-A/2007 [anexo] art. 47 n.º 3 (vigor 2018-01-01). In a sale to a person who meets all the conditions of
the exemption, registration depends on the buyer first proving them to customs, except in cases of transfer of
residence (58.º). -/
def registrationNeedsProof47 (e : Exemption) (buyerQualifies : Bool) : Bool := e != .e58 && buyerQualifies

/-- Source: Lei 22-A/2007 [anexo] art. 47 n.º 3 (vigor 2018-01-01). Whether this paragraph lets the sale be registered. It
bars only an unproven sale that it covers; other bars (n.º 1, 50.º n.º 4) are separate. -/
def registrable47 (e : Exemption) (buyerQualifies provenToCustoms : Bool) : Bool :=
  !registrationNeedsProof47 e buyerQualifies || provenToCustoms

/-- Facts for a new exemption before five years, for a beneficiary under 54.º. -/
structure EarlyRenewal where
  plateCancelled : Bool
  /-- a) accident with irreparable damage. -/
  accidentIrreparable : Bool
  /-- b) theft or robbery reported to the police. -/
  theftReported : Bool
  /-- Day of the theft. -/
  theftDate : Date
  /-- Not found and returned within six months. -/
  notReturned : Bool
  /-- c) the car no longer suits the person, owing to a proven worsening of the disability. -/
  unsuitableByWorsening : Bool
  adaptationPossible : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Cases in which a beneficiary under 54.º gets a new
exemption before five years: a) accident with irreparable damage and cancelled plate; b) reported theft, car not found
and returned within six months (read as from the theft), plate cancelled; c) car made unsuitable by a worse disability and impossible to adapt. -/
def earlyRenewal (x : EarlyRenewal) (d : Date) : Bool :=
  (x.accidentIrreparable && x.plateCancelled) ||
  (x.theftReported && x.notReturned && !onOrBefore d (addMonths x.theftDate 6) && x.plateCancelled) ||
  (x.unsuitableByWorsening && !x.adaptationPossible)

/-- Source: Lei 22-A/2007 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Years between exemptions of one beneficiary, from the
national plate of the earlier car: 10 under 58.º, 62.º and 63.º, no limit under 51.º to 53.º, five otherwise (also for
exemptions in separate legislation, which `Exemption` does not list). -/
def yearsBetween (e : Exemption) : Option Nat :=
  match e with
  | .e51 | .e52 | .e53 => none
  | .e58 | .e62 | .e63 => some 10
  | .e54 | .e57A => some 5

/-- Source: Lei 22-A/2007 [anexo] art. 48 n.os 1 and 2 (vigor 1900-01-01). Whether a new exemption `e` may be recognised on
`d`, given the plate date of the car of the previous one and, under 54.º, an exceptional case. -/
def newExemptionAllowed (e : Exemption) (previousPlate : Option Date) (early : Option EarlyRenewal) (d : Date) : Bool :=
  match yearsBetween e, previousPlate with
  | none, _ | _, none => true
  | some n, some p =>
    !onOrBefore d (addYears p n) ||
    (e == .e54 && (match early with | some x => earlyRenewal x d | none => false))

/-- Source: Lei 22-A/2007 [anexo] art. 48 n.º 3 (vigor 1900-01-01). A stolen car recovered by the police after the new
exemption of n.º 2 b) is taxed under 50.º. -/
def recoveredCarTaxed (newExemptionForTheft recoveredByPolice : Bool) : Bool := newExemptionForTheft && recoveredByPolice

/-- Source: Lei 22-A/2007 [anexo] art. 50 n.os 1 and 3 (vigor 2024-01-01). Years of the residual tax burden: four for the
taxis of 53.º n.os 1 to 3, five for the rest; transfer-of-residence vehicles (58.º) are outside it. `taxiExemption` is
true for 53.º n.os 1 to 3 and false for the rental cars of n.os 5 and 6. -/
def burdenYears (e : Exemption) (taxiExemption : Bool) : Option Nat :=
  match e with
  | .e58 => none
  | .e53 => some (if taxiExemption then 4 else 5)
  | _ => some 5

/-- Source: Lei 22-A/2007 [anexo] art. 50 n.º 1 (vigor 2024-01-01). Days still missing on `d` to complete the burden of `n`
years, and its total days. The residual tax is the exempted tax, at the rates in force when the exemption was granted,
times missing / total. -/
def missingDays (plate d : Date) (n : Nat) : Nat := (addYears plate n).toDays - d.toDays

/-- Total days of the burden of `n` years. -/
def burdenDays (plate : Date) (n : Nat) : Nat := (addYears plate n).toDays - plate.toDays

/-- An amount kept as an exact fraction of cents. -/
structure Fraction where
  num : Int
  den : Nat
  deriving DecidableEq, Repr

/-- The proportional amount of 50.º n.º 1, and nothing when no burden applies. -/
def proportionalTax (tax : Cents) (burden : Option Nat) (plate d : Date) : Fraction :=
  match burden with
  | some n => ⟨tax * missingDays plate d n, burdenDays plate n⟩
  | none => ⟨0, 1⟩

/-- Source: Lei 22-A/2007 [anexo] art. 50 n.º 1 (vigor 2024-01-01); art. 47 n.º 1 (vigor 2018-01-01). Tax on a sale or gift in
life: the whole tax within 12 months of the plate; later, nothing if the new owner meets the conditions, and otherwise
the share of the missing time. `tax` is the exempted tax at the rates of the date of the benefit. That the transfer comes
from the end of the beneficiary's activity does not matter. -/
def taxOnTransfer (tax : Cents) (e : Exemption) (taxiExemption buyerQualifies : Bool) (plate d : Date) : Fraction :=
  if breach47 .sellsOrGives plate d then ⟨tax, 1⟩
  else if buyerQualifies then ⟨0, 1⟩
  else proportionalTax tax (burdenYears e taxiExemption) plate d

/-- Source: Lei 22-A/2007 [anexo] art. 50 n.º 2 (vigor 2024-01-01). A lessee under financial or operational leasing who returns
the vehicle to the lessor before the burden ends owes the same proportional tax; lessee and lessor are jointly liable. -/
def taxOnLeaseReturn (tax : Cents) (e : Exemption) (taxiExemption : Bool) (plate d : Date) : Fraction :=
  proportionalTax tax (burdenYears e taxiExemption) plate d

/-- Source: Lei 22-A/2007 [anexo] art. 50 n.º 4 (vigor 2024-01-01). A transfer is void while the 12-month bar or the residual
burden still affects the vehicle, unless the tax has been paid. -/
def transferVoid (e : Exemption) (taxiExemption taxSettled : Bool) (plate d : Date) : Bool :=
  (onOrBefore d (addMonths plate 12) ||
    (match burdenYears e taxiExemption with | some n => onOrBefore d (addYears plate n) | none => false)) && !taxSettled

/-- Source: Lei 22-A/2007 [anexo] art. 49 n.os 1 and 2 (vigor 2014-01-01). On death the exemption passes to an heir who
meets its conditions, not checked for vehicles specially adapted to persons in wheelchairs; otherwise the proportional tax
of 50.º is due. -/
def taxOnDeath (tax : Cents) (e : Exemption) (taxiExemption heirQualifies adaptedForWheelchair : Bool)
    (plate death : Date) : Fraction :=
  if heirQualifies || adaptedForWheelchair then ⟨0, 1⟩
  else proportionalTax tax (burdenYears e taxiExemption) plate death

/-- Last day of the third calendar month after the month of `t`. -/
def endOfThirdMonth (t : Date) : Date :=
  let k := t.m - 1 + 3
  ⟨t.y + k / 12, k % 12 + 1, daysInMonth (t.y + k / 12) (k % 12 + 1)⟩

/-- Source: Lei 22-A/2007 [anexo] art. 49 n.º 3 (vigor 2014-01-01). The tax obligation arises on the day of death. The heir or
legatee, through the head of the estate, must regularise the vehicle within 20 working days from the end of the 3rd
month after the death (read as a calendar month), on pain of contra-ordenação proceedings. Result: last day number. -/
def regularisationDeadline (biz : Nat → Bool) (death : Date) : Nat := addC biz (endOfThirdMonth death).toDays 20

/-- Reading "final do 3.º mês" as three months counted from the death never gives a later deadline than the calendar month. -/
theorem regularisation_readings (biz : Nat → Bool) (death : Date) :
    addC biz (addMonths death 3).toDays 20 ≤ regularisationDeadline biz death := by
  apply Law.Prazos.addC_mono_s
  simp only [addMonths, endOfThirdMonth, toDays]
  have := Nat.min_le_right death.d
    (daysInMonth (death.y + (death.m - 1 + 3) / 12) ((death.m - 1 + 3) % 12 + 1))
  omega

/-- Time of the request under 52.º n.º 2 and 56.º n.º 1, "anterior ou concomitante" to the request for release for
consumption. -/
def inTime52and56 (f : Filing) : Bool := f != .after

/-- **Finding.** A request filed together with the one for release for consumption, not through a registered operator and
without a transformation, is late under 45.º n.º 2 b) on both readings. 52.º n.º 2 and 56.º n.º 1 accept it. -/
theorem concomitant_filing_conflict (rd : Reading45) (e : Exemption) (he : e = .e52 ∨ e = .e54) (r : ExemptionRequest)
    (h1 : r.filing = .together) (h2 : r.viaRegisteredOperator = false) (h3 : r.transformationPlate = none) :
    requestInTime45 rd e r = false ∧ inTime52and56 r.filing = true := by
  rcases he with rfl | rfl <;> cases rd <;> simp [requestInTime45, inTime52and56, h1, h2, h3]

/-- Under 54.º the residual burden on the old car and the wait for a new exemption end on the same day. -/
theorem burden_and_wait_end_together (p d : Date) :
    newExemptionAllowed .e54 (some p) none d = true ↔ missingDays p d 5 = 0 ∧ (addYears p 5).toDays ≠ d.toDays := by
  simp [newExemptionAllowed, yearsBetween, onOrBefore, missingDays]
  omega

/-! ## 8. Social bodies, taxis, rental cars: 52, 53 -/

/-- Measured CO₂ emissions in g/km. -/
structure Co2 where
  nedc : Option Nat
  wltp : Option Nat

/-- "NEDC até n ou WLTP até w": one measured value within its limit is enough. -/
def eitherUpTo (c : Co2) (n w : Nat) : Bool :=
  (match c.nedc with | some x => decide (x ≤ n) | none => false) ||
  (match c.wltp with | some x => decide (x ≤ w) | none => false)

/-- "Não tenham níveis NEDC superiores a n ou WLTP superiores a w", confirmed by the certificate: some value is
measured and none is above its limit. -/
def noneAbove (c : Co2) (n w : Nat) : Bool :=
  (c.nedc.isSome || c.wltp.isSome) &&
  (match c.nedc with | some x => decide (x ≤ n) | none => true) &&
  (match c.wltp with | some x => decide (x ≤ w) | none => true)

/-- The positive and the negative wording differ only for a vehicle with both values, one within its limit and the
other above it. -/
theorem co2_wordings_differ (c : Co2) (n w : Nat) :
    eitherUpTo c n w ≠ noneAbove c n w ↔
    ∃ x y, c.nedc = some x ∧ c.wltp = some y ∧ ((x ≤ n ∧ w < y) ∨ (n < x ∧ y ≤ w)) := by
  obtain ⟨a, b⟩ := c
  cases a <;> cases b <;> simp [eitherUpTo, noneAbove]
  rename_i x y
  by_cases h1 : x ≤ n <;> by_cases h2 : y ≤ w <;> simp [h1, h2] <;> omega

/-- Entities of 52.º. -/
inductive Entity52
  | ipss
  /-- Cooperative or association of and for disabled persons, with or without the ONGPD status. -/
  | disabilityCooperativeOrAssociation (ongpdStatus : Bool)
  /-- Non-profit sports association or federation, only for adapted vehicles (n.º 4). -/
  | nonProfitSports (adaptedVehicle : Bool)

/-- Source: Lei 22-A/2007 [anexo] art. 52 n.os 1 and 4 (vigor 2026-01-01). Full exemption of new vehicles of nine seats,
driver included, for the collective transport of users in activities of public interest, suited to the nature and aims of
the entity, with CO₂ up to 180 g/km NEDC or 207 g/km WLTP, bought by an IPSS, a cooperative or association of and for
disabled persons with ONGPD status, or, if adapted, a non-profit sports association or federation. -/
def exempt52 (entity : Entity52) (isNew collectiveTransportOfUsers publicInterest suitable : Bool) (seats : Nat)
    (c : Co2) : Bool :=
  (match entity with
   | .ipss => true
   | .disabilityCooperativeOrAssociation ongpd => ongpd
   | .nonProfitSports adapted => adapted) &&
  isNew && collectiveTransportOfUsers && publicInterest && suitable && decide (seats = 9) && eitherUpTo c 180 207

/-- Source: Lei 22-A/2007 [anexo] art. 52 n.º 2 (vigor 2026-01-01). Recognition: a request filed before, or together with, the
request for release for consumption, with updated proof of the legal status and proof of purchase. -/
def recognised52 (f : Filing) (statusProof purchaseProof : Bool) : Bool := inTime52and56 f && statusProof && purchaseProof

/-- Source: Lei 22-A/2007 [anexo] art. 52 n.º 3 (vigor 2026-01-01). Without permanent lettering that identifies the entity on
the sides and rear, not smaller than the plate, there is illegal release for consumption. -/
def illegal52 (permanentLettering sidesAndRear notSmallerThanPlate : Bool) : Bool :=
  !(permanentLettering && sidesAndRear && notSmallerThanPlate)

/-- Propulsion types distinguished by 53.º n.º 2. -/
inductive Propulsion
  | naturalGasOnly
  | electricOnly
  /-- Electric or solar energy together with petrol or diesel. -/
  | hybrid
  | other
  deriving DecidableEq, Repr

/-- A taxi ("táxi", letter A or letter T). -/
structure Taxi where
  lightPassengerOrMixed : Bool
  /-- Meant for rental with driver: taxi, letter A, letter T. -/
  rentalWithDriver : Bool
  firstPlate : Date
  propulsion : Propulsion
  co2 : Co2
  /-- Adapted to disabled persons, with the characteristics set by regulation for taxis. -/
  adaptedPerRegulation : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.os 1, 2 and 3 (vigor 2020-04-01). Percentage of the tax exempted for taxis and cars
of letters A and T with up to four years from the first plate on `d`: 70 % if CO₂ is not above 160 g/km NEDC or 184 g/km
WLTP; 100 % if they also run only on natural gas or electricity or are hybrid; 100 %, whatever the CO₂, if adapted to
disabled persons as regulated. The age limit is read as applying to adapted cars too. -/
def taxiExemptionPct (t : Taxi) (d : Date) : Nat :=
  if t.lightPassengerOrMixed && t.rentalWithDriver && onOrBefore d (addYears t.firstPlate 4) then
    if t.adaptedPerRegulation then 100
    else if noneAbove t.co2 160 184 then (if t.propulsion = .other then 70 else 100)
    else 0
  else 0

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.º 4 (vigor 2020-04-01). Recognition for taxis: a request filed before, or together
with, the DAV, with the licence to operate, the taxi licence and proof of the company form (`documents`). `f` is
relative to the DAV. -/
def recognisedTaxi (f : Filing) (documents : Bool) : Bool := f != .after && documents

/-- A company and a car for rental without driver. -/
structure RentalCar where
  isNew : Bool
  lightPassengerOrMixed : Bool
  /-- Covered by 8.º or by 9.º n.os 1 and 2 (intermediate and reduced rates). -/
  underArt8Or9n1n2 : Bool
  /-- Motor home of 9.º n.º 3. -/
  motorHome : Bool
  co2 : Co2
  /-- b) licensed only for car rental. -/
  exclusiveRentalLicence : Bool
  /-- c) rentals or assignments of the car: customer number, first and last day. -/
  rentals : List (Nat × Date × Date)
  /-- c) rented or assigned, during the burden, to a legally or economically related person. -/
  rentedToRelated : Bool
  /-- d) written contracts, and a document on board naming the customer, residence and period. -/
  contractsAndDocument : Bool
  adaptedForDisabled : Bool
  lightPassenger : Bool
  /-- Adapted cars in the company's fleet, this one included, and the size of the fleet. -/
  adaptedInFleet : Nat
  fleet : Nat

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.º 5 b), c), d) (vigor 2020-04-01). Conditions of the rental company: exclusive
licence; no more than three months with the same customer in 12 consecutive months; no rental to related persons during
the burden; contracts and a document on board. -/
def rentalConditions (r : RentalCar) : Bool :=
  r.exclusiveRentalLicence && !r.rentedToRelated && r.contractsAndDocument &&
  (r.rentals.map (·.1)).all fun k => capInWindow 3 12 ((r.rentals.filter fun x => x.1 == k).map (·.2))

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.º 5 (vigor 2020-04-01). Percentage of the tax exempted on new cars for rental
without driver: 40 % for light passenger or mixed cars outside 8.º and 9.º n.os 1 and 2, with CO₂ up to 120 g/km NEDC or
138 WLTP, and for motor homes with CO₂ up to 165 NEDC or 190 WLTP, under the conditions of b), c) and d). -/
def rentalExemptionPct (r : RentalCar) : Nat :=
  if r.isNew && rentalConditions r &&
      (if r.motorHome then eitherUpTo r.co2 165 190
       else r.lightPassengerOrMixed && !r.underArt8Or9n1n2 && eitherUpTo r.co2 120 138)
  then 40 else 0

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.º 6 (vigor 2020-04-01). Light passenger rental cars adapted to disabled persons get
the exemption of 54.º, if b), c) and d) of n.º 5 are met and adapted cars are at most 10 % of the fleet. -/
def adaptedRentalGets54 (r : RentalCar) : Bool :=
  r.lightPassenger && r.adaptedForDisabled && rentalConditions r && decide (10 * r.adaptedInFleet ≤ r.fleet)

/-- Source: Lei 22-A/2007 [anexo] art. 53 n.º 7 (vigor 2020-04-01). Status of beneficiary company: prior registration with
customs, with the licence to operate and proof of the company form (`documents`); the reduction for each vehicle is then
requested on its own form before, or together with, the DAV. `f` is relative to the DAV. -/
def recognisedRental (registeredBefore documents ownForm : Bool) (f : Filing) : Bool :=
  registeredBefore && documents && ownForm && f != .after

/-- The 10 % limit of n.º 6 shuts out small companies: with fewer than 10 cars no adapted car can qualify. -/
theorem small_fleet_excluded (r : RentalCar) (h1 : 1 ≤ r.adaptedInFleet) (h2 : r.fleet < 10) :
    adaptedRentalGets54 r = false := by
  have : ¬ 10 * r.adaptedInFleet ≤ r.fleet := by omega
  simp [adaptedRentalGets54, this]

/-! ## 9. Disabled persons: 54 to 57 -/

/-- Findings on the disability of a person. Degrees are percentages of the Tabela Nacional de Incapacidades in force
when the medical board fixes them (55.º n.º 2). -/
structure Disability where
  /-- Permanent functional limitation from changes in body structure or functions (motor). -/
  motorPermanent : Bool
  motorDegree : Nat
  /-- Lower limbs: great difficulty in moving on public roads without help or aids. -/
  lowerLimbDifficulty : Bool
  /-- Upper limbs: great difficulty in access to or use of ordinary public transport. -/
  upperLimbDifficulty : Bool
  /-- One or more deficiencies besides the motor one. -/
  otherDeficiencies : Bool
  overallDegree : Nat
  /-- The overall degree implies marked difficulty in moving or in using public transport. -/
  markedDifficulty : Bool
  provenUnableToDrive : Bool
  /-- Permanent disability, motor or other, with movement only by wheelchair. -/
  onlyByWheelchair : Bool
  permanent : Bool
  /-- Permanent alteration of vision, in per cent. -/
  visualDegree : Nat
  /-- Disabled member of the Armed Forces under DL 43/76. -/
  armedForces : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 55 n.º 1 a) (vigor 1900-01-01). Motor disability: permanent limitation of at least 60 %
with great difficulty in moving (lower limbs) or in using ordinary public transport (upper limbs). -/
def motorDisabled (x : Disability) : Bool :=
  x.motorPermanent && decide (60 ≤ x.motorDegree) && (x.lowerLimbDifficulty || x.upperLimbDifficulty)

/-- Source: Lei 22-A/2007 [anexo] art. 55 n.º 1 b) (vigor 1900-01-01). Profound multiple disability: motor disability under a)
plus other deficiencies, total degree of at least 90 % with marked difficulty, and proven inability to drive. -/
def multiDisabled (x : Disability) : Bool :=
  motorDisabled x && x.otherDeficiencies && decide (90 ≤ x.overallDegree) && x.markedDifficulty && x.provenUnableToDrive

/-- Source: Lei 22-A/2007 [anexo] art. 55 n.º 1 c) (vigor 1900-01-01). Wheelchair user: permanent disability of any origin, at
least 60 %, moving only by wheelchair. -/
def wheelchairUser (x : Disability) : Bool := x.permanent && decide (60 ≤ x.overallDegree) && x.onlyByWheelchair

/-- Source: Lei 22-A/2007 [anexo] art. 55 n.º 1 d) (vigor 1900-01-01). Visual disability: permanent alteration "de 95%", read
as at least 95 %. -/
def visuallyDisabled (x : Disability) : Bool := decide (95 ≤ x.visualDegree)

/-- Source: Lei 22-A/2007 [anexo] art. 55 n.º 1 e) (vigor 1900-01-01). Disabled member of the Armed Forces: recognised under DL
43/76, with at least 60 %, whatever its nature. -/
def armedForcesDisabled (x : Disability) : Bool := x.armedForces && decide (60 ≤ x.overallDegree)

/-- Categories b) to e) of 55.º n.º 1. -/
def categoriesBtoE (x : Disability) : Bool :=
  multiDisabled x || wheelchairUser x || visuallyDisabled x || armedForcesDisabled x

/-- Source: Lei 22-A/2007 [anexo] art. 54 n.º 1 (vigor 2020-04-01). Persons entitled: motor disability from the age of 18, for
the person's own use; the other four categories at any age. `forPersonsUse`: the vehicle is for the use of that person. -/
def entitled54 (x : Disability) (age : Nat) (forPersonsUse : Bool) : Bool :=
  forPersonsUse && ((motorDisabled x && decide (18 ≤ age)) || categoriesBtoE x)

/-- The vehicle to be bought under 54.º. -/
structure Vehicle54 where
  co2 : Co2
  /-- Specially adapted to carry persons who move by wheelchair, as 55.º defines them. -/
  wheelchairAdapted : Bool
  /-- The declaration of disability requires an automatic gearbox. -/
  automaticRequired : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 54 n.os 2 and 4 (vigor 2020-04-01). CO₂ condition: up to 160 g/km NEDC or 184 WLTP; up to
180 or 207 if the declaration of disability requires an automatic gearbox; no limit for wheelchair-adapted vehicles. -/
def emissionsOk54 (v : Vehicle54) : Bool :=
  v.wheelchairAdapted || (if v.automaticRequired then eitherUpTo v.co2 180 207 else eitherUpTo v.co2 160 184)

/-- Source: Lei 22-A/2007 [anexo] art. 54 n.º 2 (vigor 2020-04-01). Tax left to pay, in cents: the exemption covers at most
7 800 €, and nothing if the CO₂ condition fails. n.º 4 lifts only the CO₂ limit, so the cap also binds adapted vehicles. -/
def taxDue54 (entitled : Bool) (v : Vehicle54) (tax : Cents) : Cents :=
  if entitled && emissionsOk54 v then tax - min tax 780000 else tax

/-- Whoever qualifies saves the tax up to 7 800 €; one gram over the CO₂ limit loses exactly that. -/
theorem saving54 (v : Vehicle54) (tax : Cents) (ht : 0 ≤ tax) :
    0 ≤ taxDue54 true v tax ∧ tax - taxDue54 true v tax = if emissionsOk54 v then min tax 780000 else 0 := by
  have key : ∀ t : Int, 0 ≤ t → 0 ≤ t - min t 780000 ∧ t - (t - min t 780000) = min t 780000 := by
    intro t h; omega
  unfold taxDue54
  cases emissionsOk54 v
  · exact ⟨ht, Int.sub_self tax⟩
  · exact key tax ht

/-- Source: Lei 22-A/2007 [anexo] art. 56 n.º 6 (vigor 2017-01-01). No driving licence is asked of persons with motor
disability of at least 80 %, nor of those in b) to e) of 55.º n.º 1. -/
def licenceWaived (x : Disability) : Bool := (motorDisabled x && decide (80 ≤ x.motorDegree)) || categoriesBtoE x

/-- Source: Lei 22-A/2007 [anexo] art. 54 n.º 3 (vigor 2020-04-01). Conditional exemption for an applicant who meets every
condition but the licence, only because no adapted car exists for learning and examination, with a guarantee of ISV and IVA. -/
def conditionalExemption (entitled hasLicence waived noAdaptedCarToLearn guaranteeIsvAndIva : Bool) : Bool :=
  entitled && !hasLicence && !waived && noAdaptedCarToLearn && guaranteeIsvAndIva

/-- Source: Lei 22-A/2007 [anexo] art. 54 n.º 3 (vigor 2020-04-01). The guarantee is called if the licence is not proven within
one year (read as counted from the conditional exemption). -/
def guaranteeCalled (granted : Date) (licenceProven : Option Date) (d : Date) : Bool :=
  !onOrBefore d (addYears granted 1) &&
  !(match licenceProven with | some x => onOrBefore x (addYears granted 1) | none => false)

/-- Only one group ever needs a driving licence, and so the conditional route of 54.º n.º 3: adults with motor disability
from 60 % to 79 % who fit no other category. -/
theorem licence_needed_only (x : Disability) (age : Nat) (own : Bool) (h1 : entitled54 x age own = true)
    (h2 : licenceWaived x = false) :
    motorDisabled x = true ∧ 18 ≤ age ∧ 60 ≤ x.motorDegree ∧ x.motorDegree < 80 ∧ categoriesBtoE x = false := by
  cases hc : categoriesBtoE x
  · cases hm : motorDisabled x
    · simp [entitled54, hc, hm] at h1
    · simp [entitled54, licenceWaived, hc, hm] at h1 h2
      have hd : 60 ≤ x.motorDegree := by
        simp [motorDisabled] at hm; exact hm.1.2
      exact ⟨rfl, h1.2, hd, h2, rfl⟩
  · simp [licenceWaived, hc] at h2

/-- The file of an application under 56.º. -/
structure Application56 where
  filing : Filing
  request : Date
  /-- Issue of the declaration of permanent disability (DL 202/96, or of the GNR, PSP or Armed Forces). -/
  declarationIssued : Date
  /-- Permanent disability not subject to reassessment: the certificate is valid for life (n.º 5). -/
  definitive : Bool
  /-- a) and b): nature and degree of the disability. -/
  statesNatureAndDegree : Bool
  /-- c) great difficulty in moving or in using public transport. -/
  statesDifficulty : Bool
  unableToDrive : Bool
  /-- d) inability to drive, if it exists. -/
  statesInability : Bool
  hasLicence : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 56 n.os 1 and 5 (vigor 2017-01-01). Complete application: filed before, or together with,
the request for release for consumption; licence unless waived; declaration of disability issued less than five years
before (no limit if definitive), with the contents of a) to d). -/
def applicationComplete (a : Application56) (x : Disability) : Bool :=
  inTime52and56 a.filing && (a.hasLicence || licenceWaived x) &&
  (a.definitive || decide (a.request.toDays < (addYears a.declarationIssued 5).toDays)) &&
  a.statesNatureAndDegree && a.statesDifficulty && (!a.unableToDrive || a.statesInability)

inductive Decision56 | recognise | recogniseConditionally | awaitBoard | refuse
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 56 n.os 2 and 3 (vigor 2017-01-01). With founded doubts on the degree, customs may send the
person to a medical board; the benefit is then recognised conditionally if the tax is guaranteed until the result.
`boardConfirms` is the result, if known. -/
def decision56 (complete foundedDoubts sentToBoard taxGuaranteed : Bool) (boardConfirms : Option Bool) : Decision56 :=
  if !complete then .refuse
  else if foundedDoubts && sentToBoard then
    match boardConfirms with
    | some true => .recognise
    | some false => .refuse
    | none => if taxGuaranteed then .recogniseConditionally else .awaitBoard
  else .recognise

/-- Source: Lei 22-A/2007 [anexo] art. 56 n.º 4 (vigor 2017-01-01). Until the right to assess the tax lapses (`caducity`), new and
relevant information lets customs call the person to a new board; refusal without good reason is illegal release for consumption. -/
def illegalByRefusingBoard (caducity called : Date) (newRelevantInformation refused goodReason : Bool) : Bool :=
  onOrBefore called caducity && newRelevantInformation && refused && !goodReason

/-- A person other than the beneficiary who drives the car. -/
inductive Driver57
  /-- Spouse living in the same household, or de facto partner. -/
  | spouseOrPartner
  /-- Ascendant or descendant. `firstDegreeSameHousehold`: of the first degree and living with the beneficiary, as n.º 1
  b) asks. `disabledWithDeclaration`: has a motor disability, or is treated as such, with the declaration of 56.º n.º 1. -/
  | relative (firstDegreeSameHousehold disabledWithDeclaration : Bool)
  /-- A third person designated by the beneficiary; `position` is 1 for the first, 2 for the second and so on. -/
  | designated (position : Nat)
  | other

/-- A trip in the car without or with the beneficiary. -/
structure Trip where
  beneficiaryOnBoard : Bool
  /-- Distance from the usual residence, in metres. -/
  fromHome : Nat
  /-- Distance from a secondary residence accepted by prior authorisation of the tax administration, if any. -/
  fromAuthorisedSecondHome : Option Nat
  /-- n.º 3: exceptional authorisation with a circulation permit for this route and time. -/
  exceptionalPermit : Bool

/-- Source: Lei 22-A/2007 [anexo] art. 57 n.º 2 (vigor 2013-01-01). Beneficiaries who need not be on board within 60 km of home:
profound multiple disability, motor disability of at least 80 % or, "não a tendo", moving in a wheelchair (read as motor
disability below 80 %), and visual disability. -/
def presenceWaivedPerson (x : Disability) (movesInWheelchair : Bool) : Bool :=
  multiDisabled x || (motorDisabled x && (decide (80 ≤ x.motorDegree) || movesInWheelchair)) || visuallyDisabled x

/-- Source: Lei 22-A/2007 [anexo] art. 57 n.os 2 and 3 (vigor 2013-01-01). Whether the trip respects the presence rule: the
beneficiary is on board, or is exempt from it and the trip stays within 60 km of the usual or the authorised secondary
residence, or an exceptional permit covers it. The permit is read as available to those exempt under n.º 2, since
n.º 3 extends the distance "referida no número anterior". -/
def presenceRuleMet (x : Disability) (movesInWheelchair : Bool) (t : Trip) : Bool :=
  t.beneficiaryOnBoard ||
  (presenceWaivedPerson x movesInWheelchair &&
    (decide (t.fromHome ≤ 60000) ||
     (match t.fromAuthorisedSecondHome with | some m => decide (m ≤ 60000) | none => false) ||
     t.exceptionalPermit))

/-- Source: Lei 22-A/2007 [anexo] art. 57 n.os 1 and 4 (vigor 2013-01-01). Who else may drive, once the request to customs is made:
the spouse or partner without any authorisation; first-degree relatives of the household and at most two designated third
persons, with prior authorisation and under the presence rule; ascendants and descendants who are themselves disabled,
authorised and carrying proof, without restriction (n.º 4 asks neither first degree nor common household). "Até ao máximo de dois" is read as limiting the third persons, not the relatives. -/
def mayDrive57 (requested authorised carriesAuthorisation : Bool) (who : Driver57) (x : Disability)
    (movesInWheelchair : Bool) (t : Trip) : Bool :=
  requested &&
  (match who with
   | .spouseOrPartner => true
   | .relative near disabled =>
     authorised && ((disabled && carriesAuthorisation) || (near && presenceRuleMet x movesInWheelchair t))
   | .designated n => authorised && decide (1 ≤ n ∧ n ≤ 2) && presenceRuleMet x movesInWheelchair t
   | .other => false)

/-- A disabled member of the Armed Forces without motor or visual disability in the sense of 55.º needs no licence (56.º
n.º 6), yet is not among those of 57.º n.º 2: third persons may drive the car only with the beneficiary on board, at any
distance (with n.º 3 read as in `presenceRuleMet`). -/
theorem armed_forces_presence (x : Disability) (w : Bool) (t : Trip) (n : Nat) (a c : Bool)
    (h : armedForcesDisabled x = true) (hm : motorDisabled x = false) (hv : visuallyDisabled x = false)
    (ht : t.beneficiaryOnBoard = false) :
    licenceWaived x = true ∧ mayDrive57 true a c (.designated n) x w t = false := by
  constructor
  · simp [licenceWaived, categoriesBtoE, h]
  · simp [mayDrive57, presenceRuleMet, presenceWaivedPerson, multiDisabled, hm, hv, ht]

end Law.Acts.Lei_22_A_2007.P002
