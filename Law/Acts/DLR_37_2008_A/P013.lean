import Law.Common

/-!
# DLR 37/2008/A (decreto), batch 013: licensing of municipal activities (arts. 4 to 41) and tourada à corda
(arts. 43 to 53)

## Articles formalized
* art. 4 (validity and non-transferability of licences), art. 18 and 21 (identification cards of the vendor and of the
  arrumador): one-year licence for chapters II, V, VI, IX; five-year card that never extends the licence.
* art. 9 (duties of the guarda-nocturno): the nine duties, with the five working days notice of i).
* art. 16 (jogo ambulante): age 16, hours 7 to 24.
* art. 20 (arrumador): age 18, licensed zones.
* art. 25, 26, 27, 28, 29 (festivities, noisy activities, filing periods, sports events, sensitive buildings).
* art. 32 (ticket agencies: request contents and 15 working days), art. 34 (surcharge caps 10 % / 20 %, 100 m).
* art. 35 (fogueiras and queimas: distances, licensed traditional fires, safety rules, 48 h notice).
* art. 41 (contra-ordenações and coima frames, failure to show the licence, doubling for legal persons).
* art. 43 (definitions: ganadeiro, toiro de corda, gueixo puro, the kinds of taurine events, firework categories).
* art. 46 (classification and exclusion of traditional touradas), art. 47 (tourada after sunset), art. 49 (season and
  start hours), art. 52 (residents' opposition), art. 53 (number of bulls, duration of the tourada and of each lide).

## Modelling choices and readings
* Money is `Cents`; `euro n` = n euros. Times of day are minutes after midnight (`hm h m`); an end time after midnight
  of the same evening is written above 1440.
* Periods "em dias úteis" take the count of working days as an input (no holiday calendar). Periods in "dias seguidos"
  use `Date.toDays`.
* Art. 4 n.º 1, 18 n.º 2, 21 n.º 2: a validity of one (five) year(s) from the issue runs up to the day before the
  anniversary (`Date` order is by key, so a 29 February issue ends on 28 February). The activity of chapters V and VI
  needs both licence and card (`mayExerciseWithCard`); the card's five years never extend the licence.
* Art. 16 n.º 2 and 26: "antes das 7 e depois das 24 horas", "das 0 às 9 horas", "entre as 9 e as 22 horas" are read
  with inclusive bounds at 7:00, 9:00 and 22:00.
* Art. 25 n.º 3: "As actividades referidas no número anterior" are the official festivities of n.º 2; the communication
  is at least five calendar days before the event.
* Art. 41 n.º 4 doubles only "as molduras das coimas previstas no n.º 2"; the n.º 3 frame for failure to show a licence
  stays 70 to 200 euros for a legal person (`exhibition_frame_not_doubled`). Art. 41 n.º 5 (tentativa, negligência) is a
  flag; any reduction comes from the RGCO via art. 40 and is not modelled.
* Art. 27 n.º 3: breaking the requirements stated in a chapter VIII licence counts as having no licence, so it falls
  under art. 41 n.º 1 a) (`effectivelyLicensed`).
* Art. 43 n): "machos (até dois anos de idade)" is read as at most 24 completed months; "três anos" (d, g) as 36 months.
* Art. 46 n.º 3: "não se realizem mais do que uma vez em cada dez anos" is read literally: exclusion is possible when the
  tourada was held at most once in the last ten years, force majeure excepted.
* Art. 52 n.º 4: the opposition can block the tourada when the votes are more than 50 % of the inhabited houses on the
  course (exactly half does not). "pode efetivamente considerar força de causa" is read as making the opposition
  effective at that threshold.
* Art. 53 n.º 1: "só podem ser corridos quatro toiros", with art. 43 g) ("são corridos quatro"), read as exactly four.

## Notes (not findings)
* Art. 46 n.º 4 refers to "o lapso de tempo referido na alínea d) do n.º 1"; n.º 1 has no alíneas. The period is the
  fifteen years of n.º 2 c), which is how it is modelled.
* Art. 32 n.º 2 refers to "o requerimento mencionado no artigo anterior"; the requerimento is in n.º 1 of art. 32
  itself (art. 31 is about carnival amusements). Harmless.
* Art. 41 n.º 1 b) leaves the duties of art. 9 d) (annual course) and h) (February proof of social security) without a
  coima (`guard_duties_d_h_unsanctioned`); that is a choice of the text, not a gap in it.
* Art. 41 n.º 2 e) repeats the frame of b) (30 to 170 euros) for i).
* Art. 46: the classification needs 15 years with at most three missed editions (n.º 2 c, n.º 4) but exclusion needs
  at most one edition in ten years (n.º 3), so a tourada held only twice in ten years cannot be excluded
  (`exclusion_lax_vs_classification`).
* Art. 53: four lides at the maximum of 30 minutes take 120 minutes, under the three-hour cap, so n.º 2 binds only
  through the breaks (`lides_fit_in_cap`). The latest day start (18:30) plus the cap ends at 21:30, or 22:30 on Graciosa,
  São Jorge and Pico (`latest_day_end`).

## Findings
None.

## Left out
Art. 20 n.º 2 and 3 (register book, renewal by averbamento) and art. 27 n.º 2 / art. 29 n.º 3 (contents of the
licence) only as notes. The limits of art. 15 n.º 5 of the Regulamento Geral do Ruído (art. 26 n.º 3 b, art. 29 n.º 1 c)
are a Boolean input. Arts. 38 and 40 are in the triage file.
-/

namespace Law.Acts.DLR_37_2008_A.P013

open Law

/-- Euros as cents. -/
def euro (n : Int) : Cents := n * 100

/-- Minutes after midnight. -/
def hm (h m : Nat) : Nat := h * 60 + m

/-- Calendar days from `a` to `b` (0 if `b` is not after `a`). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-! ## Art. 4, 18, 21: validity of licences and cards -/

/-- Source: DLR 37/2008/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). The activities of chapters II, V, VI and IX have a
one-year licence counted from the issue of the alvará. -/
def annualChapter (chapter : Nat) : Bool := chapter == 2 || chapter == 5 || chapter == 6 || chapter == 9

/-- The date `n` years after `t` (same month and day). -/
def plusYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: DLR 37/2008/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). Validity of a one-year licence on date `t`: from the
issue of the alvará up to the day before its anniversary. -/
def annualLicenceValid (issue t : Date) : Bool := decide (issue ≤ t ∧ t < plusYears issue 1)

/-- Source: DLR 37/2008/A [decreto] art. 4 n.º 2 (vigor 1900-01-01). The other licences last as long as the activity
stated in the alvará (`activityStart`, `activityEnd` inclusive). -/
def otherLicenceValid (activityStart activityEnd t : Date) : Bool := decide (activityStart ≤ t ∧ t ≤ activityEnd)

/-- Source: DLR 37/2008/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). Licence validity by chapter: annual for chapters II,
V, VI, IX; the stated duration of the activity otherwise (n.º 2). -/
def licenceValid (chapter : Nat) (issue activityStart activityEnd t : Date) : Bool :=
  if annualChapter chapter then annualLicenceValid issue t else otherLicenceValid activityStart activityEnd t

/-- Source: DLR 37/2008/A [decreto] art. 4 n.º 3 (vigor 1900-01-01). Licences are not transferable: only the licensee may
use one. -/
def licenceUsableBy (licensee user : Nat) : Bool := licensee == user

/-- Source: DLR 37/2008/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). The vendor's identification card (n.º 1: photo, model
approved by the câmara) is valid five years. The same rule is art. 21 n.º 2 for the arrumador. -/
def cardValid (cardIssue t : Date) : Bool := decide (cardIssue ≤ t ∧ t < plusYears cardIssue 5)

/-- Source: DLR 37/2008/A [decreto] art. 21 n.º 2 (vigor 1900-01-01). For the vendor (chapter V) and the arrumador
(chapter VI) the five-year card is "sem prejuízo da validade da licença" of art. 4 n.º 1: both must be valid. -/
def mayExerciseWithCard (hasCard : Bool) (licenceIssue cardIssue t : Date) : Bool :=
  hasCard && annualLicenceValid licenceIssue t && cardValid cardIssue t

/-- The card never extends the licence. -/
theorem card_never_extends_licence (c : Bool) (li ci t : Date) :
    mayExerciseWithCard c li ci t = true → annualLicenceValid li t = true := by
  unfold mayExerciseWithCard; cases annualLicenceValid li t <;> simp

/-- A card issued with the licence is still valid after the licence has expired. -/
theorem card_outlives_licence :
    cardValid ⟨2024, 1, 10⟩ ⟨2025, 6, 1⟩ = true ∧ annualLicenceValid ⟨2024, 1, 10⟩ ⟨2025, 6, 1⟩ = false ∧
      mayExerciseWithCard true ⟨2024, 1, 10⟩ ⟨2024, 1, 10⟩ ⟨2025, 6, 1⟩ = false := by decide

/-! ## Art. 9: duties of the guarda-nocturno -/

/-- The duties listed in art. 9, by alínea. -/
inductive GuardDuty | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Facts of one period of service. -/
structure GuardConduct where
  punctualAtStationStartAndEnd : Bool
  stayedInAreaAndReachable : Bool
  gaveRequestedAssistance : Bool
  attendedAnnualCourse : Bool
  woreUniformAndBadge : Bool
  courteous : Bool
  respectfulAndHelpful : Bool
  provedSocialSecurityInFebruary : Bool
  absent : Bool
  seriousReasonForAbsence : Bool
  substitutionPossibleInAdvance : Bool
  /-- working days between the substitution request and the absence -/
  substitutionRequestWorkingDays : Nat

/-- Source: DLR 37/2008/A [decreto] art. 9 i) (vigor 1900-01-01). No absence without a serious reason; when possible the
substitution is asked five working days in advance. -/
def absenceDutyMet (g : GuardConduct) : Bool :=
  !g.absent || (g.seriousReasonForAbsence &&
    (!g.substitutionPossibleInAdvance || decide (5 ≤ g.substitutionRequestWorkingDays)))

/-- Source: DLR 37/2008/A [decreto] art. 9 (vigor 1900-01-01). Whether the guarda-nocturno met duty a) to i). -/
def guardDutyMet (g : GuardConduct) : GuardDuty → Bool
  | .a => g.punctualAtStationStartAndEnd
  | .b => g.stayedInAreaAndReachable
  | .c => g.gaveRequestedAssistance
  | .d => g.attendedAnnualCourse
  | .e => g.woreUniformAndBadge
  | .f => g.courteous
  | .g => g.respectfulAndHelpful
  | .h => g.provedSocialSecurityInFebruary
  | .i => absenceDutyMet g

/-! ## Art. 16: jogo ambulante -/

/-- Source: DLR 37/2008/A [decreto] art. 16 n.º 1 (vigor 1900-01-01). The licensee may not let anyone under 16 play. -/
def mayLetPlay (ageYears : Nat) : Bool := decide (16 ≤ ageYears)

/-- Source: DLR 37/2008/A [decreto] art. 16 n.º 2 (vigor 1900-01-01). No play before 7:00 or after 24:00 (time of day
in minutes, `< 1440`). -/
def playHourAllowed (minuteOfDay : Nat) : Bool := decide (hm 7 0 ≤ minuteOfDay ∧ minuteOfDay < 1440)

/-! ## Art. 20: arrumador de automóveis -/

/-- Source: DLR 37/2008/A [decreto] art. 20 n.º 1 (vigor 1900-01-01). Only persons over 18 may apply for the licence. -/
def mayApplyArrumador (ageYears : Nat) : Bool := decide (18 ≤ ageYears)

/-- Source: DLR 37/2008/A [decreto] art. 20 n.º 4 (vigor 1900-01-01). The activity is licensed for the zones stated on the
identification card of art. 21. -/
def arrumadorZoneOk (cardZones : List Nat) (zone : Nat) : Bool := cardZones.contains zone

/-! ## Art. 25 to 29: festivities and noisy activities (chapter VIII) -/

/-- Source: DLR 37/2008/A [decreto] art. 25 n.º 1 (vigor 1900-01-01). Open-air festivities, sports events and other
public amusements in public places need a licence, unless held in a venue already licensed for it, or (n.º 2) promoted
by official, civil or military entities. -/
def festivityNeedsLicence (inPublicOpenAirPlace inLicensedVenue officialPromoter : Bool) : Bool :=
  inPublicOpenAirPlace && !inLicensedVenue && !officialPromoter

/-- Source: DLR 37/2008/A [decreto] art. 25 n.º 3 (vigor 1900-01-01). Exempt official festivities are communicated to the
president of the câmara at least five calendar days in advance. -/
def officialCommunicationOnTime (communication event : Date) : Bool :=
  decide (communication.toDays + 5 ≤ event.toDays)

/-- Source: DLR 37/2008/A [decreto] art. 26 n.º 1 (vigor 1900-01-01). Musical groups may not perform in public places of
urban settlements from 0:00 to 9:00. -/
def bandPerformanceBanned (urbanPublicPlace : Bool) (minuteOfDay : Nat) : Bool :=
  urbanPublicPlace && decide (minuteOfDay < hm 9 0)

/-- Source: DLR 37/2008/A [decreto] art. 26 n.º 2 (vigor 1900-01-01). Loudspeakers and sound devices projecting into
public places only between 9:00 and 22:00, with the authorisation of art. 29 n.º 1, and (n.º 3) only on traditional
feasts, open-air shows or similar justified cases, keeping the RGR limits when licensed for more than a month. -/
def soundDeviceAllowed (minuteOfDay : Nat) (authorised traditionalOrSimilarOccasion licenceOverOneMonth
    rgrLimitsMet : Bool) : Bool :=
  decide (hm 9 0 ≤ minuteOfDay ∧ minuteOfDay ≤ hm 22 0) && authorised && traditionalOrSimilarOccasion &&
    (!licenceOverOneMonth || rgrLimitsMet)

/-- Source: DLR 37/2008/A [decreto] art. 27 n.º 1 (vigor 1900-01-01). Chapter VIII licences are requested at least 15
working days in advance. -/
def chapterVIIIRequestOnTime (workingDaysBefore : Nat) : Bool := decide (15 ≤ workingDaysBefore)

/-- Source: DLR 37/2008/A [decreto] art. 27 n.º 3 (vigor 1900-01-01). Breaking the requirements stated in the licence
equals having no licence. -/
def effectivelyLicensed (hasLicence breaksLicenceRequirements : Bool) : Bool :=
  hasLicence && !breaksLicenceRequirements

/-- Source: DLR 37/2008/A [decreto] art. 28 (vigor 1900-01-01). Road sports events: requested 30 calendar days ahead
(one municipality) or 60 (more than one), and subject to the favourable opinion of the competent entities. -/
def sportsEventRequestOk (municipalities : Nat) (request event : Date) (favourableOpinion : Bool) : Bool :=
  decide (request.toDays + (if municipalities ≤ 1 then 30 else 60) ≤ event.toDays) && favourableOpinion

/-- Source: DLR 37/2008/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Festivities, amusements and noisy shows near housing,
schools in their hours, hospitals or similar, hotels and lodgings: only with exceptional circumstances, a special noise
licence from the president, and the RGR limits when licensed for more than a month; and (n.º 2) never as a continuous
activity near hospitals or schools in their hours. -/
def nearSensitiveAllowed (nearSensitive nearHospitalOrSchoolInHours continuous exceptional specialNoiseLicence
    licenceOverOneMonth rgrLimitsMet : Bool) : Bool :=
  !(continuous && nearHospitalOrSchoolInHours) &&
    (!nearSensitive || (exceptional && specialNoiseLicence && (!licenceOverOneMonth || rgrLimitsMet)))

/-- N.º 2 overrides n.º 1: a continuous noisy activity next to a hospital is never allowed. -/
theorem continuous_near_hospital_banned (e s o r : Bool) :
    nearSensitiveAllowed true true true e s o r = false := by
  simp [nearSensitiveAllowed]

/-! ## Art. 32 and 34: ticket agencies (chapter IX) -/

/-- Source: DLR 37/2008/A [decreto] art. 32 (vigor 1900-01-01). The request (n.º 1: name, address, NIF, location, identity
document; of the managers for a company, n.º 3) carries the criminal record on the first request or when demanded
(n.º 2 a), the owner's consent when the establishment is not the applicant's (n.º 2 b), and is filed at least 15 working
days ahead (n.º 4). -/
def ticketAgencyRequestOk (identificationComplete firstRequestOrDemanded criminalRecord establishmentOwnedByApplicant
    ownerConsent : Bool) (workingDaysBefore : Nat) : Bool :=
  identificationComplete && (!firstRequestOrDemanded || criminalRecord) &&
    (establishmentOwnedByApplicant || ownerConsent) && decide (15 ≤ workingDaysBefore)

/-- Source: DLR 37/2008/A [decreto] art. 34 a) (vigor 1900-01-01). The agency's charge on top of the ticket price may not
exceed 10 % of the price, or 20 % with home delivery (b). -/
def surchargeAllowed (price surcharge : Cents) (homeDelivery : Bool) : Bool :=
  decide (surcharge * 100 ≤ price * (if homeDelivery then 20 else 10))

/-- Source: DLR 37/2008/A [decreto] art. 34 c) (vigor 1900-01-01). No advertising of the services within 100 m of the box
offices, and (d) no refusal to sell a ticket held. -/
def agencyConductOk (advertisingDistanceFromBoxOffice : Option Nat) (refusedTicketHeld : Bool) : Bool :=
  (match advertisingDistanceFromBoxOffice with
   | none => true
   | some dist => decide (100 ≤ dist)) && !refusedTicketHeld

/-- Charging 15 % is lawful exactly when the ticket is delivered at home. -/
theorem fifteen_percent_needs_delivery (hd : Bool) :
    surchargeAllowed (euro 20) (euro 3) hd = hd := by cases hd <;> decide

/-! ## Art. 35: fogueiras and queimas -/

/-- Source: DLR 37/2008/A [decreto] art. 35 n.º 1 (vigor 1900-01-01). Fires are forbidden in streets and public places of
settlements, under 30 m from buildings, under 300 m from woods, crops, straw or flammable deposits, and whenever fire
risk is foreseeable (n.º 2); the president may license the traditional Christmas and santos populares fires (n.º 3). -/
def fogueiraAllowed (inPublicPlaceOfSettlement : Bool) (metresToBuilding metresToWoodsOrFlammable : Nat)
    (fireRiskForeseeable licensedTraditional : Bool) : Bool :=
  licensedTraditional ||
    (!inPublicPlaceOfSettlement && decide (30 ≤ metresToBuilding ∧ 300 ≤ metresToWoodsOrFlammable) &&
      !fireRiskForeseeable)

/-- Source: DLR 37/2008/A [decreto] art. 35 n.º 4 (vigor 1900-01-01). Small burnings of pruning and garden waste are
allowed with the needed care against spread, if there is no fire risk and no risk of damage to others' crops or goods. -/
def queimaAllowed (smallScale vegetalPruningOrGardenWaste careAgainstSpread fireRisk damageRisk : Bool) : Bool :=
  smallScale && vegetalPruningOrGardenWaste && careAgainstSpread && !fireRisk && !damageRisk

/-- Source: DLR 37/2008/A [decreto] art. 35 n.º 5 (vigor 1900-01-01). Safety rules during the burning: water and tools
on site, no excessive quantities at once, the site sprinkled with water at the end. -/
def queimaSafetyMet (firstInterventionMeans noExcessiveQuantity sprinkledAtEnd : Bool) : Bool :=
  firstInterventionMeans && noExcessiveQuantity && sprinkledAtEnd

/-- Source: DLR 37/2008/A [decreto] art. 35 n.º 6 (vigor 1900-01-01). No municipal licence; a prior communication to the
local fire brigade at least 48 hours ahead, stating place, day and hour. -/
def queimaCommunicationMet (hoursAhead : Nat) (statesPlaceDayHour : Bool) : Bool :=
  decide (48 ≤ hoursAhead) && statesPlaceDayHour

/-! ## Art. 41: contra-ordenações and coimas -/

/-- A coima frame, both bounds inclusive, in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.double (f : Frame) : Frame := ⟨2 * f.lo, 2 * f.hi⟩

/-- The offences of art. 41 n.º 1, by alínea. -/
inductive Offence
  | unlicensed          -- a) chapters II to XI without licence
  | guardDuty           -- b) art. 9 a, b, c, e, f, g, i
  | foodVending         -- c) art. 13
  | jogoAmbulante       -- d) art. 16
  | lotteryVending      -- e) art. 19
  | arrumador           -- f) art. 22
  | ticketAgency        -- g) art. 33 n.º 4, art. 34
  | carnivalObjects     -- h) art. 31
  | queima              -- i) art. 35 n.º 5 and 6
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 1 b) (vigor 1900-01-01). Only the duties of art. 9 a), b), c), e), f), g)
and i) are contra-ordenações. -/
def guardDutySanctioned : GuardDuty → Bool
  | .d | .h => false
  | _ => true

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 1 b) (vigor 1900-01-01). A breach of a sanctioned art. 9 duty. -/
def guardOffence (g : GuardConduct) (k : GuardDuty) : Bool := guardDutySanctioned k && !guardDutyMet g k

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 2 (vigor 1900-01-01). Frames for a natural person: a) 150-500, b) c) e)
f) g) 30-170, d) 100-200, h) 100-200, i) 30-170 euros. -/
def frameNatural : Offence → Frame
  | .unlicensed => ⟨euro 150, euro 500⟩
  | .guardDuty | .foodVending | .lotteryVending | .arrumador | .ticketAgency => ⟨euro 30, euro 170⟩
  | .jogoAmbulante => ⟨euro 100, euro 200⟩
  | .carnivalObjects => ⟨euro 100, euro 200⟩
  | .queima => ⟨euro 30, euro 170⟩

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 4 (vigor 1900-01-01). For a legal person the n.º 2 frames are doubled. -/
def frame (o : Offence) (legalPerson : Bool) : Frame :=
  if legalPerson then (frameNatural o).double else frameNatural o

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 3 (vigor 1900-01-01). Failure to show a licence: 70 to 200 euros, unless
temporarily unavailable for an acceptable reason and shown, or the unavailability justified, within 48 hours. Not
doubled by n.º 4. Returns `none` when there is no offence. -/
def exhibitionFrame (shown temporarilyUnavailableForReason : Bool) (hoursToPresentOrJustify : Option Nat) :
    Option Frame :=
  if shown then none
  else if temporarilyUnavailableForReason &&
      (match hoursToPresentOrJustify with | some h => decide (h ≤ 48) | none => false) then none
  else some ⟨euro 70, euro 200⟩

/-- Source: DLR 37/2008/A [decreto] art. 41 n.º 5 (vigor 1900-01-01). Attempt and negligence are punishable. -/
def attemptOrNegligencePunishable : Bool := true

/-- Art. 9 d) and h) carry no coima: a guard breaching only those commits no art. 41 offence. -/
theorem guard_duties_d_h_unsanctioned (g : GuardConduct) :
    guardOffence g .d = false ∧ guardOffence g .h = false := by
  simp [guardOffence, guardDutySanctioned]

/-- The failure-to-show frame does not depend on who the offender is, while the n.º 2 frames double. -/
theorem exhibition_frame_not_doubled :
    exhibitionFrame false false none = some ⟨euro 70, euro 200⟩ ∧
      frame .unlicensed true = ⟨euro 300, euro 1000⟩ := by decide

/-- Every frame is well formed. -/
theorem frames_wellformed (o : Offence) (lp : Bool) : (frame o lp).lo ≤ (frame o lp).hi := by
  cases o <;> cases lp <;> decide

/-! ## Art. 43: definitions (chapter XIII) -/

/-- Source: DLR 37/2008/A [decreto] art. 43 b) (vigor 2023-05-12). A ganadeiro breeds gado bravo and owns 15 or more vacas
de ventre (bravo females that calved at least once, with a birth notified to the identification database). -/
def isGanadeiro (breedsGadoBravo : Bool) (vacasDeVentre : Nat) : Bool := breedsGadoBravo && decide (15 ≤ vacasDeVentre)

/-- A bovine, for the definitions of art. 43. -/
structure Bovine where
  /-- registered in the herd book or zootechnical register of the raça brava (a) -/
  bravo : Bool
  male : Bool
  entire : Bool
  ageMonths : Nat
  runOnFirstRope : Bool
  embolado : Bool

/-- Source: DLR 37/2008/A [decreto] art. 43 c) (vigor 2023-05-12). Toiro de corda: entire bravo male already run on the
first rope. -/
def isToiroDeCorda (b : Bovine) : Bool := b.bravo && b.male && b.entire && b.runOnFirstRope

/-- Source: DLR 37/2008/A [decreto] art. 43 d) (vigor 2023-05-12). Gueixo puro: entire bravo male of at least three years
not yet run on the first rope. -/
def isGueixoPuro (b : Bovine) : Bool :=
  b.bravo && b.male && b.entire && decide (36 ≤ b.ageMonths) && !b.runOnFirstRope

/-- Source: DLR 37/2008/A [decreto] art. 43 g) (vigor 2023-05-12). Tourada à corda: four bravo males of at least three
years, embolados. -/
def isTouradaACorda (bs : List Bovine) : Bool :=
  bs.length == 4 && bs.all (fun b => b.bravo && b.male && decide (36 ≤ b.ageMonths) && b.embolado)

/-- Source: DLR 37/2008/A [decreto] art. 43 i) (vigor 2023-05-12). Largada: six bravo males, embolados, loose in a fenced
area. -/
def isLargada (bs : List Bovine) (looseInFencedArea : Bool) : Bool :=
  looseInFencedArea && bs.length == 6 && bs.all (fun b => b.bravo && b.male && b.embolado)

/-- Source: DLR 37/2008/A [decreto] art. 43 j) (vigor 2023-05-12). Entrada de gado bravo: four or more loose bravo males
(with other bravo-type bovines) through fenced streets up to the cages. -/
def isEntradaDeGadoBravo (bravoMalesLoose : Nat) (fencedRoute : Bool) : Bool :=
  fencedRoute && decide (4 ≤ bravoMalesLoose)

/-- Source: DLR 37/2008/A [decreto] art. 43 n) (vigor 2023-05-12). Variedade taurina popular: four to six bravo bovines,
males up to two years or females, embolados, in a suitable venue. -/
def isVariedadeTaurinaPopular (bs : List Bovine) (suitableVenue : Bool) : Bool :=
  suitableVenue && decide (4 ≤ bs.length ∧ bs.length ≤ 6) &&
    bs.all (fun b => b.bravo && b.embolado && (!b.male || decide (b.ageMonths ≤ 24)))

/-- Firework categories of art. 43 r). -/
inductive FireworkCategory | F1 | F2 | F3
  deriving DecidableEq, Repr

/-- Where fireworks may be used. -/
inductive UseArea | confinedIncludingIndoorResidential | outdoorConfined | largeOpenOutdoor
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 43 r) (vigor 2023-05-12). Intended use area of each category: F1 confined areas
(including inside homes, very low risk), F2 confined outdoor areas (low risk), F3 large open outdoor areas (medium risk). -/
def categoryArea : FireworkCategory → UseArea
  | .F1 => .confinedIncludingIndoorResidential
  | .F2 => .outdoorConfined
  | .F3 => .largeOpenOutdoor

/-- Source: DLR 37/2008/A [decreto] art. 43 s) (vigor 2023-05-12). The substitute sound signal is used only when the
pyrotechnic article cannot be used for legal reasons or proven force majeure. -/
def substituteSignalPermitted (legalImpediment provenForceMajeure : Bool) : Bool := legalImpediment || provenForceMajeure

/-- A bull is never both a toiro de corda and a gueixo puro. -/
theorem toiro_gueixo_disjoint (b : Bovine) : !(isToiroDeCorda b && isGueixoPuro b) = true := by
  unfold isToiroDeCorda isGueixoPuro; cases b.runOnFirstRope <;> simp

/-- No male can run in both a variedade (≤ 24 months) and a tourada à corda (≥ 36 months). -/
theorem variedade_male_not_tourada (b : Bovine) (hm : b.male = true) :
    !((b.bravo && b.embolado && (!b.male || decide (b.ageMonths ≤ 24))) &&
      (b.bravo && b.male && decide (36 ≤ b.ageMonths) && b.embolado)) = true := by
  rw [hm]
  by_cases h : b.ageMonths ≤ 24
  · have : ¬ 36 ≤ b.ageMonths := by omega
    simp [h, this]
  · simp [h]

/-! ## Art. 46: traditional touradas -/

/-- Source: DLR 37/2008/A [decreto] art. 46 n.º 2 (vigor 2018-05-12). A tourada à corda may be classed as traditional if
tied to a festivity of the parish, organised only by entities whose profit, if any, goes to that festivity, and held for at
least fifteen years; with (n.º 4) written proof for the last 10 years and at least registered testimony for the rest, and
at most three missed editions not due to force majeure. -/
def mayBeClassedTraditional (tiedToParishFestivity exclusiveNonprofitOrganisers : Bool) (yearsHeld : Nat)
    (writtenProofLast10 testimonyForRest : Bool) (missedNotForceMajeure : Nat) : Bool :=
  tiedToParishFestivity && exclusiveNonprofitOrganisers && decide (15 ≤ yearsHeld) &&
    writtenProofLast10 && (decide (yearsHeld ≤ 10) || testimonyForRest) && decide (missedNotForceMajeure ≤ 3)

/-- Source: DLR 37/2008/A [decreto] art. 46 n.º 3 (vigor 2018-05-12). A traditional tourada held no more than once in ten
years may be excluded (by the municipal assembly, or the Government Council for those in Resolução 38/2017), save force
majeure. -/
def mayBeExcluded (timesHeldInLast10Years : Nat) (forceMajeure : Bool) : Bool :=
  decide (timesHeldInLast10Years ≤ 1) && !forceMajeure

/-- Held twice in ten years (eight missed editions, far beyond the three tolerated for classification), a traditional
tourada still cannot be excluded. -/
theorem exclusion_lax_vs_classification :
    mayBeExcluded 2 false = false ∧ mayBeClassedTraditional true true 15 true true 8 = false := by decide

/-! ## Art. 47, 49, 53: hours and duration -/

/-- Source: DLR 37/2008/A [decreto] art. 47 n.º 1 (vigor 2018-05-12). A tourada à corda after sunset may be licensed when
the lighting is satisfactory, the course is at most 450 m, it ends by 24:00, and it is on a Friday, Saturday or eve of a
holiday (`Date.weekday`: 4 = Friday, 5 = Saturday). -/
def nightTouradaLicensable (lightingSatisfactory : Bool) (courseMetres endMinute : Nat) (day : Date)
    (eveOfHoliday : Bool) : Bool :=
  lightingSatisfactory && decide (courseMetres ≤ 450) && decide (endMinute ≤ 1440) &&
    (day.weekday == 4 || day.weekday == 5 || eveOfHoliday)

/-- Source: DLR 37/2008/A [decreto] art. 47 n.º 2 (vigor 2018-05-12). After sunset no taurine event on private land, even
if open to the public. -/
def privateLandAfterSunsetBanned (afterSunset onPrivateLand : Bool) : Bool := afterSunset && onPrivateLand

/-- Source: DLR 37/2008/A [decreto] art. 49 n.º 1 (vigor 2018-05-12). Touradas à corda take place from 1 May to 15
October. -/
def inSeason (d : Date) : Bool := decide (5 ≤ d.m ∧ (d.m < 10 ∨ (d.m = 10 ∧ d.d ≤ 15)))

/-- Source: DLR 37/2008/A [decreto] art. 49 n.º 2 (vigor 2018-05-12). Start window set by the câmara: 16:00 to 18:30
from 1 May to 31 August, 16:00 to 18:00 from 1 September to 15 October; not applicable to a licensed night tourada
(art. 47 n.º 1) nor (n.º 4) to the variedade taurina popular, whose hours need the president's authorisation (n.º 5). -/
def startAllowed (d : Date) (startMinute : Nat) (nightLicence variedade presidentAuthorised : Bool) : Bool :=
  if variedade then presidentAuthorised
  else inSeason d && (nightLicence ||
    decide (hm 16 0 ≤ startMinute ∧ startMinute ≤ (if d.m ≤ 8 then hm 18 30 else hm 18 0)))

/-- Source: DLR 37/2008/A [decreto] art. 53 n.º 4 (vigor 2018-05-12). Maximum duration in minutes: three hours (n.º 2),
four hours on Graciosa, São Jorge and Pico. -/
def maxDuration (graciosaSaoJorgeOrPico : Bool) : Nat := if graciosaSaoJorgeOrPico then 240 else 180

/-- Source: DLR 37/2008/A [decreto] art. 53 n.º 1 (vigor 2018-05-12). Four bulls; total duration within the cap of n.º 2
and 4; each lide 15 to 30 minutes save causes not attributable to the ganadeiro (n.º 3). The variedade taurina popular
is not bound by n.º 2 and 3 (art. 49 n.º 4). -/
def touradaRunOk (bulls durationMinutes : Nat) (lides : List Nat) (graciosaSaoJorgeOrPico notAttributableToGanadeiro
    variedade : Bool) : Bool :=
  variedade ||
    (bulls == 4 && decide (durationMinutes ≤ maxDuration graciosaSaoJorgeOrPico) &&
      (notAttributableToGanadeiro || lides.all (fun l => decide (15 ≤ l ∧ l ≤ 30))))

/-- Four lides at the maximum of 30 minutes fit under the shortest cap. -/
theorem lides_fit_in_cap : 4 * 30 ≤ maxDuration false ∧ 4 * 15 ≤ 4 * 30 := by decide

/-- The latest day start plus the cap ends at 21:30, or 22:30 on Graciosa, São Jorge and Pico: well before the 24:00 of
art. 47 n.º 1 c). -/
theorem latest_day_end :
    hm 18 30 + maxDuration false = hm 21 30 ∧ hm 18 30 + maxDuration true = hm 22 30 := by decide

/-! ## Art. 52: residents' opposition -/

/-- Source: DLR 37/2008/A [decreto] art. 52 n.º 1 (vigor 2018-05-12). Residents on the course of a non-traditional tourada
oppose it in writing to the president at least seven working days before; one vote per house (a), each with the
residence certificate (b). It can stop the tourada when the votes exceed 50 % of the inhabited houses on the course
(n.º 4); not for traditional touradas (n.º 5). -/
def oppositionBlocks (traditional : Bool) (workingDaysBefore validVotes inhabitedHouses : Nat) : Bool :=
  !traditional && decide (7 ≤ workingDaysBefore) && decide (inhabitedHouses < 2 * validVotes)

/-- Exactly half of the houses is not enough; one more vote is. -/
theorem opposition_half_not_enough (n : Nat) :
    oppositionBlocks false 7 n (2 * n) = false ∧ oppositionBlocks false 7 (n + 1) (2 * n) = true := by
  unfold oppositionBlocks; constructor <;> simp <;> omega

end Law.Acts.DLR_37_2008_A.P013
