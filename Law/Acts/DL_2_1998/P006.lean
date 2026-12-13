import Law.Common

/-!
# DL 2/1998 (Código da Estrada anexo, versão original), Título VI, Capítulo III: execução de decisões, impedimento, apreensões, remoção

## Articles formalized
157 (cumprimento da decisão), 160 (impedimento de conduzir), 167 (apreensão de cartas e licenças), 168 (apreensão do livrete),
169 (apreensão de veículos), 170 (estacionamento abusivo), 171 (notificação), 172 (remoção), 173 (presunção de abandono),
175 (hipoteca).

## Modelling choices and readings
* Time is counted in whole days (`Nat`) from an arbitrary origin, or in hours where the statute speaks of hours. "No prazo de
  N dias a contar de" is read as: the last day in time is the starting day plus N (inclusive). The statute does not say whether
  the starting day is itself counted.
* Amounts in escudos (`50000$00`) are plain integers in escudos; they are not converted to euros or cents.
* Facts left to judgment ("evidente perigo", "sinais exteriores evidentes de abandono", "risco de deterioração") are `Bool` inputs.
* Art. 157: "decisão definitiva" is an input day. Arts. 160 n.º 1 / 167: the notification day and the exam result are inputs.
* Art. 160 n.º 2: 0,5 g/l is encoded as 500 mg/l (integer thousandths of g/l).
* Art. 167 n.º 2 b): the five days to justify the absence are counted from the date of the exam (the statute names no start).
* Art. 167 n.º 3: the 20 days run from the notification; "sob pena de desobediência" is the consequence of not delivering within them.
* Art. 169 n.º 2: the 90 days are read as held for strictly more than 90 days, and forfeiture requires the owner's negligence.
* Art. 170: limbs a) and b) are read as "at least" 30 days / 10 days; limbs c), d), e) as "mais de" (strictly more).
  The 30 days of d) (vehicles in parks destined to them) are read as strictly more than 30 days.
* Art. 172 n.º 1 c): the cases of n.º 2 are "deemed" evident danger. Alínea c) still requires immobilisation by accident or
  breakdown; whether n.º 2 also reaches vehicles parked voluntarily is a reading, and we follow the text of n.º 1 c) literally
  (accident or breakdown required) while allowing an input for danger outside the list.
* Art. 173: the starting day of the period is an input (receipt, or affixing under the following article, which is not in this batch).
* Art. 175: the period of the following article's owner term is an input (`ownerPeriodEnd`, `lastPeriodEnd`) because that
  article (174) is not in this batch.

## Findings
None.

## Left out
Art. 157 n.º 1 payment methods ("regulamento"), art. 172 n.º 6 (fees set by regulation), art. 168 n.º 2 (documents returned together)
are encoded only as simple facts where a decision is involved.
-/

namespace Law.Acts.DL_2_1998.P006

open Law

/-! ### Art. 157: cumprimento da decisão -/

/-- Source: DL 2/1998 [anexo] art. 157 n.º 1 (vigor 1900-01-01). Last day to pay the coima: 15 days after the decision became definitive. -/
def coimaDeadline (definitiveDay : Nat) : Nat := definitiveDay + 15

/-- Source: DL 2/1998 [anexo] art. 157 n.º 1 (vigor 1900-01-01). The coima is paid in time iff paid on or before the deadline. -/
def coimaPaidInTime (definitiveDay payDay : Nat) : Bool := decide (payDay ≤ coimaDeadline definitiveDay)

/-- Source: DL 2/1998 [anexo] art. 157 n.º 2 (vigor 1900-01-01). With inibição de conduzir, the licence must be handed in within the same 15 days. -/
def licenceDeliveredInTime (definitiveDay deliveryDay : Nat) (inhibition : Bool) : Bool :=
  !inhibition || decide (deliveryDay ≤ coimaDeadline definitiveDay)

/-- The licence-delivery deadline of n.º 2 is exactly the coima deadline of n.º 1. -/
theorem licence_deadline_is_coima_deadline (d x : Nat) :
    licenceDeliveredInTime d x true = coimaPaidInTime d x := by
  simp [licenceDeliveredInTime, coimaPaidInTime]

/-- Without an inibição the delivery duty is vacuous. -/
theorem no_inhibition_no_duty (d x : Nat) : licenceDeliveredInTime d x false = true := by
  simp [licenceDeliveredInTime]

/-! ### Art. 160: impedimento de conduzir -/

/-- Facts for the 12-hour impediment. -/
structure Impediment where
  /-- Result of the exam of art. 159 n.º 1 was positive. -/
  examPositive : Bool
  /-- Hours elapsed since the driver was notified. -/
  hoursSinceNotice : Nat
  /-- Before the 12 hours ended, a counter-test or new exam requested by the driver showed no alcohol influence. -/
  clearedByRetest : Bool

/-- Source: DL 2/1998 [anexo] art. 160 n.º 1 (vigor 1998-01-31). Driver is barred from driving for 12 hours after notification of a positive exam, unless cleared by counter-test or new exam. -/
def impeded (p : Impediment) : Bool :=
  p.examPositive && decide (p.hoursSinceNotice < 12) && !p.clearedByRetest

/-- Source: DL 2/1998 [anexo] art. 160 n.º 2 (vigor 1998-01-31). Whoever is about to start driving with a blood alcohol of at least 0,5 g/l (500 mg/l here) is barred as in n.º 1. -/
def barredAtStart (bacMgPerL : Nat) : Bool := decide (500 ≤ bacMgPerL)

/-- Consequences of driving while impeded. -/
inductive Offence
  | none
  | desobedienciaQualificada
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 160 n.º 3 (vigor 1998-01-31). Driving despite the impediment is punished as desobediência qualificada. -/
def drivingWhileImpeded (impededNow driving : Bool) : Offence :=
  if impededNow && driving then Offence.desobedienciaQualificada else Offence.none

/-- The impediment lasts less than 12 hours exactly: at hour 12 it is over. -/
theorem impediment_ends_at_12 (b c : Bool) :
    impeded ⟨b, 12, c⟩ = false := by simp [impeded]

/-- A negative exam never impedes. -/
theorem negative_no_impediment (h : Nat) (c : Bool) : impeded ⟨false, h, c⟩ = false := by
  simp [impeded]

/-- A retest clearing the driver ends the impediment at any hour. -/
theorem retest_clears (h : Nat) : impeded ⟨true, h, true⟩ = false := by simp [impeded]

/-! ### Art. 167: apreensão de cartas e licenças -/

/-- Facts about a driver's licence situation. -/
structure LicenceCase where
  /-- A cassação, proibição or inibição de conduzir is to be complied with (n.º 1). -/
  sanctionToServe : Bool
  /-- An exam under art. 129 n.os 1 to 3 showed technical incapacity or physical/mental/psychological unfitness (n.º 2 a). -/
  examShowsUnfit : Bool
  /-- The driver did not appear at an exam of n.º 2 a) or art. 148 n.º 3. -/
  missedExam : Bool
  /-- Days after the exam within which the absence was justified, if it was. -/
  justifiedAfterDays : Option Nat
  /-- The licence expired under art. 130 n.º 1 (n.º 2 c). -/
  expired : Bool

/-- Absence justified within five days (n.º 2 b exception). -/
def absenceJustified (c : LicenceCase) : Bool :=
  match c.justifiedAfterDays with
  | some d => decide (d ≤ 5)
  | none => false

/-- Source: DL 2/1998 [anexo] art. 167 n.º 1 (vigor 1900-01-01). Licences are to be seized to serve cassação, proibição or inibição. -/
def mustSeizeForSanction (c : LicenceCase) : Bool := c.sanctionToServe

/-- Source: DL 2/1998 [anexo] art. 167 n.º 2 (vigor 1900-01-01). The competent entity must also seize when the exam shows unfitness, an unjustified absence (not justified within 5 days), or expiry. -/
def mustSeizeOther (c : LicenceCase) : Bool :=
  c.examShowsUnfit || (c.missedExam && !absenceJustified c) || c.expired

/-- Seizure is required under n.os 1 or 2. -/
def mustSeize (c : LicenceCase) : Bool := mustSeizeForSanction c || mustSeizeOther c

/-- Source: DL 2/1998 [anexo] art. 167 n.º 3 (vigor 1900-01-01). After notification the driver has 20 days to deliver the licence, otherwise commits desobediência. -/
def deliveryOverdue (notifyDay today : Nat) (delivered : Bool) : Bool :=
  !delivered && decide (notifyDay + 20 < today)

/-- Source: DL 2/1998 [anexo] art. 167 n.º 4 (vigor 1900-01-01). If not delivered under n.º 3 the entity may order seizure by the traffic authority, besides the desobediência. -/
def mayOrderForcedSeizure (notifyDay today : Nat) (delivered : Bool) : Bool :=
  deliveryOverdue notifyDay today delivered

/-- Justifying an absence late (after day 5) does not avoid seizure. -/
theorem late_justification_does_not_help (d : Nat) (h : 5 < d) :
    mustSeizeOther ⟨false, false, true, some d, false⟩ = true := by
  simp [mustSeizeOther, absenceJustified]; omega

/-- Justifying within 5 days does avoid the seizure of n.º 2 b). -/
theorem timely_justification_helps (d : Nat) (h : d ≤ 5) :
    mustSeizeOther ⟨false, false, true, some d, false⟩ = false := by
  simp [mustSeizeOther, absenceJustified]; omega

/-- Delivery on the 20th day is in time; the 21st is overdue. -/
theorem delivery_boundary (n : Nat) :
    deliveryOverdue n (n + 20) false = false ∧ deliveryOverdue n (n + 21) false = true := by
  simp [deliveryOverdue]

/-! ### Art. 168: apreensão do livrete -/

/-- The grounds a) to h) of n.º 1 for seizing a livrete. -/
structure LivreteGrounds where
  forgeryDoubt : Bool          -- a
  mismatch : Bool              -- b (already net of the registered-replacement-engine / larger-tyre exception)
  illegible : Bool             -- c
  destroyedByAccident : Bool   -- d
  vehicleSeized : Bool         -- e
  unsafeInTraffic : Bool       -- f
  unsafeOnInspection : Bool    -- g (or public transport without enough comfort)
  seizureUnderArt152n3 : Bool  -- h

/-- Source: DL 2/1998 [anexo] art. 168 n.º 1 (vigor 1900-01-01). The livrete is seized when any of grounds a) to h) holds. -/
def livreteSeized (g : LivreteGrounds) : Bool :=
  g.forgeryDoubt || g.mismatch || g.illegible || g.destroyedByAccident || g.vehicleSeized ||
  g.unsafeInTraffic || g.unsafeOnInspection || g.seizureUnderArt152n3

/-- Source: DL 2/1998 [anexo] art. 168 n.º 3 (vigor 1900-01-01). In cases a), c), g) a substitution guia valid for the stated term and conditions is issued. -/
def substitutionGuiaRequired (g : LivreteGrounds) : Bool :=
  g.forgeryDoubt || g.illegible || g.unsafeOnInspection

/-- Source: DL 2/1998 [anexo] art. 168 n.º 4 (vigor 1900-01-01). In cases b), e), f) the guia is valid only for the route to the vehicle's destination. -/
def destinationOnlyGuiaRequired (g : LivreteGrounds) : Bool :=
  g.mismatch || g.vehicleSeized || g.unsafeInTraffic

/-- Source: DL 2/1998 [anexo] art. 168 n.º 5 (vigor 1900-01-01). A further guia valid for the repairs needed to regularise the vehicle and for its presentation at inspection. -/
def repairGuiaAllowed (g : LivreteGrounds) : Bool := livreteSeized g

/-- Vehicle kinds for the coima of n.º 6. -/
inductive VehicleKind
  | automovel | motociclo | reboque | otherMotor | nonMotor
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 168 n.º 6 (vigor 1900-01-01). Coima (escudos, min, max) for driving with a seized livrete: 50000$00-250000$00 for automóvel, motociclo or reboque; 30000$00-150000$00 for another motor vehicle; none stated for non-motor vehicles. -/
def livreteCoimaFrame : VehicleKind → Option (Nat × Nat)
  | .automovel | .motociclo | .reboque => some (50000, 250000)
  | .otherMotor => some (30000, 150000)
  | .nonMotor => none

/-- Source: DL 2/1998 [anexo] art. 168 n.º 6 (vigor 1900-01-01). A coima amount (escudos) is within the frame for the kind. -/
def livreteCoimaOk (k : VehicleKind) (amount : Nat) : Bool :=
  match livreteCoimaFrame k with
  | some (lo, hi) => decide (lo ≤ amount ∧ amount ≤ hi)
  | none => false

/-- Grounds d) and h) trigger neither the substitution guia of n.º 3 nor the destination guia of n.º 4:
only the repair/inspection guia of n.º 5 is then available. -/
theorem d_and_h_get_no_n3_n4_guia :
    substitutionGuiaRequired ⟨false, false, false, true, false, false, false, true⟩ = false ∧
    destinationOnlyGuiaRequired ⟨false, false, false, true, false, false, false, true⟩ = false ∧
    livreteSeized ⟨false, false, false, true, false, false, false, true⟩ = true := by decide

/-- The grounds of n.º 3 and n.º 4 are disjoint: no single ground triggers both kinds of guia. -/
theorem guia_grounds_disjoint (g : LivreteGrounds)
    (h3 : substitutionGuiaRequired g = true) (h4 : destinationOnlyGuiaRequired g = true) :
    (g.forgeryDoubt || g.illegible || g.unsafeOnInspection) = true ∧
    (g.mismatch || g.vehicleSeized || g.unsafeInTraffic) = true := ⟨h3, h4⟩

/-- Every coima frame for motor vehicles is nonempty, and the "other motor" frame is strictly below the automóvel frame. -/
theorem livrete_frames_ordered :
    livreteCoimaFrame .otherMotor = some (30000, 150000) ∧
    livreteCoimaFrame .automovel = some (50000, 250000) ∧ 30000 < 50000 ∧ 150000 < 250000 := by
  simp [livreteCoimaFrame]

/-- A non-motor vehicle is not covered by n.º 6: no amount is within any frame. -/
theorem nonmotor_no_coima (a : Nat) : livreteCoimaOk .nonMotor a = false := by
  simp [livreteCoimaOk, livreteCoimaFrame]

/-! ### Art. 169: apreensão de veículos -/

/-- Grounds a) to f) of n.º 1. -/
structure VehicleGrounds where
  wrongPlates : Bool        -- a
  noPlates : Bool           -- b (net of the cases allowed by law)
  invalidPlates : Bool      -- c
  livreteSeizedNoGuia : Bool -- d (livrete seized and not replaced by a guia under art. 168)
  ownershipUnregistered : Bool -- e
  noInsurance : Bool        -- f

/-- Source: DL 2/1998 [anexo] art. 169 n.º 1 (vigor 1900-01-01). The vehicle is seized when any ground a) to f) holds. -/
def vehicleSeized (g : VehicleGrounds) : Bool :=
  g.wrongPlates || g.noPlates || g.invalidPlates || g.livreteSeizedNoGuia || g.ownershipUnregistered || g.noInsurance

/-- Source: DL 2/1998 [anexo] art. 169 n.º 2 (vigor 1900-01-01). A seized vehicle cannot stay seized more than 90 days through the owner's negligence in regularising; otherwise it is forfeited to the State. -/
def forfeitedToState (heldDays : Nat) (ownerNegligent : Bool) : Bool :=
  decide (90 < heldDays) && ownerNegligent

/-- Source: DL 2/1998 [anexo] art. 169 n.º 3 (vigor 1900-01-01). For grounds a) and b), the vehicle goes to the competent judicial authority when criminal proceedings have been brought. -/
def toJudicialAuthority (g : VehicleGrounds) (criminalProceedings : Bool) : Bool :=
  (g.wrongPlates || g.noPlates) && criminalProceedings

/-- Source: DL 2/1998 [anexo] art. 169 n.º 4 (vigor 1900-01-01). For grounds c) to f) the owner may be named fiel depositário. -/
def ownerMayBeDepositary (g : VehicleGrounds) : Bool :=
  g.invalidPlates || g.livreteSeizedNoGuia || g.ownershipUnregistered || g.noInsurance

/-- Facts for the accident hold on ground f). -/
structure AccidentHold where
  /-- Seizure is on ground f) (no insurance) and an accident occurred. -/
  groundFAccident : Bool
  /-- The indemnities arising from the accident have been paid. -/
  indemnitiesPaid : Bool
  /-- The Fundo de Garantia Automóvel paid them under its own legislation (n.º 6). -/
  paidByFGA : Bool
  /-- The amount of the indemnities has not been determined. -/
  amountUndetermined : Bool
  /-- Caução posted (cents). -/
  bond : Cents
  /-- Minimum amount of compulsory insurance (cents), a parameter. -/
  minInsurance : Cents

/-- Source: DL 2/1998 [anexo] art. 169 n.º 5 e n.º 6 (vigor 1900-01-01). After an accident, seizure under f) lasts until the indemnities are paid (including by the FGA) or, if undetermined, until a bond at least the minimum insurance is posted. -/
def holdEnded (a : AccidentHold) : Bool :=
  !a.groundFAccident || a.indemnitiesPaid || a.paidByFGA ||
  (a.amountUndetermined && decide (a.minInsurance ≤ a.bond))

/-- Source: DL 2/1998 [anexo] art. 169 n.º 7 (vigor 1900-01-01). Roles liable for the seizure expenses: owner, usufructuary, buyer with retention of title, financial lessee. -/
inductive Liable
  | owner | usufructuary | buyerWithRetention | financialLessee | other
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 169 n.º 7 (vigor 1900-01-01). Whether the role answers for seizure expenses. -/
def answersForSeizureExpenses : Liable → Bool
  | .other => false
  | _ => true

/-- A bond below the minimum insurance never ends an accident hold on its own. -/
theorem small_bond_keeps_hold (b m : Cents) (h : b < m) :
    holdEnded ⟨true, false, false, true, b, m⟩ = false := by
  simp [holdEnded]; omega

/-- Payment by the FGA ends the hold even if nobody else paid. -/
theorem fga_ends_hold (u : Bool) (b m : Cents) : holdEnded ⟨true, false, true, u, b, m⟩ = true := by
  simp [holdEnded]

/-- Grounds a) and b) (judicial route) and grounds c) to f) (depositary route) are disjoint. -/
theorem judicial_and_depositary_disjoint (g : VehicleGrounds) (c : Bool)
    (_h : toJudicialAuthority g c = true) (h' : ownerMayBeDepositary g = true)
    (hc : g.invalidPlates = false) (hd : g.livreteSeizedNoGuia = false)
    (he : g.ownershipUnregistered = false) (hf : g.noInsurance = false) : False := by
  simp [ownerMayBeDepositary, hc, hd, he, hf] at h'

/-- The 90 days are a hard threshold: held exactly 90 days is not forfeited. -/
theorem forfeiture_cliff : forfeitedToState 90 true = false ∧ forfeitedToState 91 true = true := by decide

/-! ### Art. 170: estacionamento abusivo -/

/-- Source: DL 2/1998 [anexo] art. 170 n.º 1 a) (vigor 1900-01-01). Parked uninterruptedly 30 days in a free park or zone. -/
def abusiveFree (freeOfCharge : Bool) (continuousHours : Nat) : Bool :=
  freeOfCharge && decide (30 * 24 ≤ continuousHours)

/-- Source: DL 2/1998 [anexo] art. 170 n.º 1 b) (vigor 1900-01-01). In a park, fees for 10 days of use unpaid. -/
def abusiveUnpaid (inPark : Bool) (unpaidFeeDays : Nat) : Bool :=
  inPark && decide (10 ≤ unpaidFeeDays)

/-- Source: DL 2/1998 [anexo] art. 170 n.º 1 c) (vigor 1900-01-01). In a place with a specially limited stay, remaining more than 48 hours beyond the limit. -/
def abusiveOverLimit (timeLimitedPlace : Bool) (hoursBeyondLimit : Nat) : Bool :=
  timeLimitedPlace && decide (48 < hoursBeyondLimit)

/-- Source: DL 2/1998 [anexo] art. 170 n.º 1 d) (vigor 1900-01-01). Trailers, semi-trailers and advertising vehicles remaining in the same place more than 48 hours, or more than 30 days if in parks destined to them. -/
def abusiveTrailerOrAd (trailerOrAd inDestinedPark : Bool) (hoursSamePlace : Nat) : Bool :=
  trailerOrAd && (if inDestinedPark then decide (30 * 24 < hoursSamePlace) else decide (48 < hoursSamePlace))

/-- Source: DL 2/1998 [anexo] art. 170 n.º 1 e) (vigor 1900-01-01). More than 48 hours for vehicles with evident signs of abandonment or of being unable to move safely under their own power. -/
def abusiveAbandoned (signsOfAbandonOrImmobile : Bool) (hours : Nat) : Bool :=
  signsOfAbandonOrImmobile && decide (48 < hours)

/-- Source: DL 2/1998 [anexo] art. 170 n.º 2 (vigor 1900-01-01). For c) and d) the time counts at the same place even if the vehicle is moved and returns: total hours are the sum over the periods there. -/
def accumulatedHours (periods : List Nat) : Nat := periods.foldl (· + ·) 0

/-- A vehicle in a destined park is abusive under d) only after 30 days; outside it after 48 hours. -/
theorem destined_park_more_lenient (h : Nat) (hp : abusiveTrailerOrAd true true h = true) :
    abusiveTrailerOrAd true false h = true := by
  simp [abusiveTrailerOrAd] at *; omega

/-- Limb d) (outside parks) is monotone in time. -/
theorem trailer_monotone (inP : Bool) (h h' : Nat) (hh : h ≤ h') :
    abusiveTrailerOrAd true inP h = true → abusiveTrailerOrAd true inP h' = true := by
  cases inP <;> simp [abusiveTrailerOrAd] <;> omega

/-- A trailer in a destined park for exactly 30 days is not yet abusive under d), while a) already catches a vehicle
in a fee-free park at 30 days: the two limbs differ at that boundary. -/
theorem d_30_days_boundary :
    abusiveTrailerOrAd true true (30 * 24) = false ∧ abusiveFree true (30 * 24) = true := by decide

/-- Splitting the stay by moving away and returning does not reduce the counted time (n.º 2). -/
theorem moving_does_not_reset (a b : Nat) : accumulatedHours [a, b] = a + b := by
  simp [accumulatedHours]

/-! ### Art. 171: notificação por estacionamento abusivo -/

/-- The notification of the owner. -/
structure AbusiveNotice where
  /-- Sent by registered letter with acknowledgement of receipt. -/
  registeredWithAck : Bool
  /-- Sent to the domicile in the registry. -/
  toRegistryAddress : Bool
  /-- Hours allowed to remove the vehicle. -/
  hoursToRemove : Nat
  /-- The vehicle shows evident signs of being unable to move safely on its own. -/
  evidentlyImmobile : Bool
  /-- Notice states that the vehicle cannot park on the public road until repaired. -/
  statesNoParkingUntilRepaired : Bool

/-- Source: DL 2/1998 [anexo] art. 171 n.º 1 e n.º 2 (vigor 1900-01-01). Notice is compliant: registered letter with acknowledgement, to the registry address, at most 48 hours to remove; and, if evidently immobile, it also states the no-parking-until-repaired rule. -/
def noticeCompliant (n : AbusiveNotice) : Bool :=
  n.registeredWithAck && n.toRegistryAddress && decide (n.hoursToRemove ≤ 48) &&
  (!n.evidentlyImmobile || n.statesNoParkingUntilRepaired)

/-- An immobile vehicle's notice without the no-parking statement is never compliant. -/
theorem immobile_needs_statement (n : AbusiveNotice) (h : n.evidentlyImmobile = true)
    (h' : n.statesNoParkingUntilRepaired = false) : noticeCompliant n = false := by
  simp [noticeCompliant, h, h']

/-! ### Art. 172: remoção -/

/-- The cases of n.º 2 a) to m) of evident danger or serious disturbance. -/
inductive DangerSpot
  | publicTransportLane       -- a
  | publicTransportStop       -- b
  | pedestrianCrossing        -- c
  | onPavementBlockingPeds    -- d
  | carriagewayAwayFromEdge   -- e
  | accessToProperty          -- f
  | reservedParking           -- g
  | blockingTrafficLanes      -- h
  | secondRow                 -- i
  | blockingOtherVehicles     -- j
  | nightOutsideTownNoSignal  -- l
  | motorwayCarriageway       -- m
  deriving DecidableEq, Repr

/-- Facts for removal. -/
structure RemovalCase where
  /-- Parked abusively under art. 170 and not removed as required by law. -/
  abusiveNotRemoved : Bool
  /-- Stopped by accident or breakdown on the verge of a motorway or equivalent road. -/
  motorwayVergeAfterAccident : Bool
  /-- Stopped by accident or breakdown. -/
  stoppedByAccidentOrBreakdown : Bool
  /-- Spots of n.º 2 in which the vehicle is. -/
  spots : List DangerSpot
  /-- Evident danger or serious disturbance in some other way (judgment). -/
  otherEvidentDanger : Bool
  /-- At night outside localities, the breakdown immobilisation is properly signalled (exception to l). -/
  signalledBreakdown : Bool

/-- Source: DL 2/1998 [anexo] art. 172 n.º 2 (vigor 1900-01-01). Spots deemed evident danger; for l) the exception of a duly signalled breakdown applies. -/
def dangerSpotCounts (c : RemovalCase) : DangerSpot → Bool
  | .nightOutsideTownNoSignal => !c.signalledBreakdown
  | _ => true

/-- Source: DL 2/1998 [anexo] art. 172 n.º 1 c) e n.º 2 (vigor 1900-01-01). Evident danger or serious disturbance: some spot of n.º 2 applies, or another such danger. -/
def evidentDanger (c : RemovalCase) : Bool :=
  c.spots.any (dangerSpotCounts c) || c.otherEvidentDanger

/-- Source: DL 2/1998 [anexo] art. 172 n.º 1 (vigor 1900-01-01). A vehicle may be removed if abusive and not removed, on a motorway verge after accident or breakdown, or after accident or breakdown in evident danger. -/
def mayRemove (c : RemovalCase) : Bool :=
  c.abusiveNotRemoved || c.motorwayVergeAfterAccident ||
  (c.stoppedByAccidentOrBreakdown && evidentDanger c)

/-- Source: DL 2/1998 [anexo] art. 172 n.º 3 (vigor 1900-01-01). Only in the case of n.º 1 a) may the authorities block the vehicle pending removal. -/
def mayBlock (c : RemovalCase) : Bool := c.abusiveNotRemoved

/-- Source: DL 2/1998 [anexo] art. 172 n.º 4 (vigor 1900-01-01). Coima frame (escudos, min, max) for anyone other than the competent authorities who unblocks: 40000$00 to 200000$00. -/
def unblockCoimaFrame : Nat × Nat := (40000, 200000)

/-- Source: DL 2/1998 [anexo] art. 172 n.º 4 (vigor 1900-01-01). The coima applies to unblocking by anyone other than the competent authorities. -/
def unblockSanctioned (byCompetentAuthority : Bool) : Bool := !byCompetentAuthority

/-- Source: DL 2/1998 [anexo] art. 172 n.º 5 (vigor 1900-01-01). Owner, usufructuary, buyer with retention and financial lessee answer for removal expenses (with right of recourse against the driver). -/
def answersForRemovalExpenses : Liable → Bool
  | .other => false
  | _ => true

/-- Source: DL 2/1998 [anexo] art. 172 n.º 7 (vigor 1900-01-01). Removal and deposit fees (set by regulation) are not due when the legal provisions were wrongly applied. -/
def removalFeeDue (wronglyApplied : Bool) : Bool := !wronglyApplied

/-- Blocking is only available where abusive-parking removal is: any blockable case is removable. -/
theorem block_implies_remove (c : RemovalCase) (h : mayBlock c = true) : mayRemove c = true := by
  simp [mayBlock] at h; simp [mayRemove, h]

/-- A vehicle on a motorway carriageway (m) after a breakdown may be removed, whether or not it is signalled. -/
theorem motorway_breakdown_removable (c : RemovalCase) (hb : c.stoppedByAccidentOrBreakdown = true)
    (hm : DangerSpot.motorwayCarriageway ∈ c.spots) : mayRemove c = true := by
  simp [mayRemove, evidentDanger, hb]
  right; left; exact ⟨_, hm, by simp [dangerSpotCounts]⟩

/-- A voluntarily parked vehicle (no accident or breakdown, not abusive) in a spot of n.º 2 is not removable by n.º 1 as written. -/
theorem voluntary_parking_in_listed_spot_not_removable (c : RemovalCase)
    (h1 : c.abusiveNotRemoved = false) (h2 : c.motorwayVergeAfterAccident = false)
    (h3 : c.stoppedByAccidentOrBreakdown = false) : mayRemove c = false := by
  simp [mayRemove, h1, h2, h3]

/-- Fees are never due when the law was wrongly applied. -/
theorem wrong_application_no_fee : removalFeeDue true = false := by decide

/-! ### Art. 173: presunção de abandono -/

/-- Source: DL 2/1998 [anexo] art. 173 n.º 1 e n.º 2 (vigor 1900-01-01). Days the owner has to collect a removed vehicle: 45, reduced to 30 if deterioration is foreseeable so that the auction price would not cover removal and deposit costs. -/
def collectionDays (deteriorationRisk : Bool) : Nat := if deteriorationRisk then 30 else 45

/-- Source: DL 2/1998 [anexo] art. 173 n.º 3 (vigor 1900-01-01). Last day to collect; the period counts from receipt of the notification or its affixing (`startDay`). -/
def collectionDeadline (startDay : Nat) (deteriorationRisk : Bool) : Nat :=
  startDay + collectionDays deteriorationRisk

/-- Source: DL 2/1998 [anexo] art. 173 n.º 4 e n.º 5 (vigor 1900-01-01). Abandoned if not claimed within the period, or immediately if the owner expressly so wishes; then acquired by occupation by the State or local authorities. -/
def deemedAbandoned (startDay today : Nat) (deteriorationRisk claimed expressWill : Bool) : Bool :=
  expressWill || (!claimed && decide (collectionDeadline startDay deteriorationRisk < today))

/-- The shortened period is strictly shorter than the normal one. -/
theorem reduced_period_shorter : collectionDays true < collectionDays false := by decide

/-- With deterioration risk, abandonment occurs 15 days sooner than otherwise. -/
theorem abandonment_15_days_sooner (s t : Nat) (h : collectionDeadline s false < t)
    (h' : t ≤ collectionDeadline s true + 15) :
    deemedAbandoned s t true false false = true := by
  simp [deemedAbandoned, collectionDeadline, collectionDays] at *; omega

/-- Express will makes the vehicle abandoned at once, regardless of day or claim. -/
theorem express_will_immediate (s t : Nat) (r c : Bool) : deemedAbandoned s t r c true = true := by
  simp [deemedAbandoned]

/-- A claimed vehicle is never deemed abandoned (absent express will). -/
theorem claimed_not_abandoned (s t : Nat) (r : Bool) : deemedAbandoned s t r true false = false := by
  simp [deemedAbandoned]

/-! ### Art. 175: hipoteca -/

/-- Source: DL 2/1998 [anexo] art. 175 n.º 2 (vigor 1900-01-01). The notice to the creditor must state how the owner was notified and the date the owner's period ends. -/
def creditorNoticeCompliant (statesOwnerNotice statesEndDate : Bool) : Bool := statesOwnerNotice && statesEndDate

/-- Source: DL 2/1998 [anexo] art. 175 n.º 4 (vigor 1900-01-01). Last day for the mortgagee to request custody: 20 days after notification, or the end of the owner's period if that is later. -/
def custodyRequestDeadline (creditorNoticeDay ownerPeriodEnd : Nat) : Nat :=
  max (creditorNoticeDay + 20) ownerPeriodEnd

/-- Source: DL 2/1998 [anexo] art. 175 n.º 3 e n.º 4 (vigor 1900-01-01). The request for custody as fiel depositário is in time. -/
def custodyRequestInTime (creditorNoticeDay ownerPeriodEnd requestDay : Nat) : Bool :=
  decide (requestDay ≤ custodyRequestDeadline creditorNoticeDay ownerPeriodEnd)

/-- Source: DL 2/1998 [anexo] art. 175 n.º 5 (vigor 1900-01-01). Last day to pay the removal and deposit expenses: 8 days after the end of the last of the periods of the preceding article. -/
def expensesPaymentDeadline (lastPeriodEnd : Nat) : Nat := lastPeriodEnd + 8

/-- Source: DL 2/1998 [anexo] art. 175 n.º 5 (vigor 1900-01-01). The vehicle is delivered to the mortgagee as soon as all removal and deposit expenses are paid (the paying deadline is separate). -/
def deliverToMortgagee (requestedInTime expensesPaid : Bool) : Bool := requestedInTime && expensesPaid

/-- Source: DL 2/1998 [anexo] art. 175 n.º 5 (vigor 1900-01-01). Payment within the 8 days. -/
def expensesPaidInTime (lastPeriodEnd payDay : Nat) : Bool := decide (payDay ≤ expensesPaymentDeadline lastPeriodEnd)

/-- Source: DL 2/1998 [anexo] art. 175 n.º 6 (vigor 1900-01-01). The mortgagee may demand from the owner the removal/deposit expenses it paid plus its own as depositary (cents). -/
def mortgageeClaim (removalAndDeposit depositaryExpenses : Cents) : Cents := removalAndDeposit + depositaryExpenses

/-- The request window never closes before either the 20 days or the owner's period. -/
theorem custody_deadline_bounds (n e : Nat) :
    n + 20 ≤ custodyRequestDeadline n e ∧ e ≤ custodyRequestDeadline n e := by
  simp [custodyRequestDeadline]; omega

/-- Where the owner's period ends within 20 days of the notice, the 20 days govern; otherwise the owner's period. -/
theorem custody_deadline_cases (n e : Nat) :
    (e ≤ n + 20 → custodyRequestDeadline n e = n + 20) ∧ (n + 20 ≤ e → custodyRequestDeadline n e = e) := by
  simp [custodyRequestDeadline]; omega

/-- The mortgagee's claim is at least each of its two components when both are non-negative. -/
theorem claim_ge (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) : a ≤ mortgageeClaim a b ∧ b ≤ mortgageeClaim a b := by
  unfold mortgageeClaim; omega

end Law.Acts.DL_2_1998.P006
