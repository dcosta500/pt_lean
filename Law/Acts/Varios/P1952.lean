import Law.Common

/-!
# Varios batch 1952: Lei 79/1998, Lei 25/2009, Lei 76/2019, LO 3/2020, Portaria 129/1980, Portaria 1085-A/2004

## Validity
Lei 88/2017 art. 49 revoked Lei 25/2009, from 2017-08-22 (art. 50), «no que respeita à execução
das decisões de apreensão de elementos de prova». The DB still prints its articles as in force and
does not mark this. Lei 25/2009 stays in force for the seizure of property with a view to its
confiscation. It also still governs the recognition and execution of decisions to seize evidence
«emitidas por outros Estados membros e recebidas antes da entrada em vigor da presente lei» (Lei
88/2017 art. 46 n.º 2), that is, before 2017-08-22. For decisions to seize evidence received from
that date on, this module formalizes the text before the revocation.

## Articles formalized
* Lei 79/1998 [corpo] 32: entry into force 90 days after publication (1998-11-24), chapter II only from the
  Regional Budget for 2000.
* Lei 25/2009 [decreto] 3, 7, 12, 15, 20: EU freezing orders — list of 32 offences recognised without
  double-criminality control (if punishable in the issuing State with a maximum ≥ 3 years), double-criminality
  and seizure-permitted conditions otherwise (with the art. 8 n.º 4 tax/customs proviso); complementary requests
  and the keep-the-goods instruction; recognition and the 24-hour communication; appeals (10-day reply, no
  suspensive effect, grounds appeal only when Portugal issued); entry into force 30 days after publication.
* Lei 76/2019 [corpo] 2, 10, 11: definitions (single-use plastic tableware list, the 10-events-a-year threshold
  for «outros locais», biodegradable material); transitional periods of 1, 2 and 3 years and the coima start
  date 2022-07-01; evaluation report one year after the end of each period.
* LO 3/2020 [corpo] 4, 9, 10: early-vote registration window (10th to end of 7th day before the election) and
  requirements, 48-hour quarantine, pickup the day before and delivery to the polling stations by 7:00.
* Portaria 129/1980 [corpo] 3, 9, 27, 70, 96, 97: slaughterhouse user registration (cancellation, lapse after one
  year of non-use or missing annual proof), animal entry hours, slaughter schedule, salting times, entry bans
  (≤ 60 days; 61 days–1 year, ≥ 121 days for «pena maior»; discount), 15-day suspensive appeal.
* Portaria 1085-A/2004 [decreto] 3, 4, 11, 13: legal-aid income and asset documents (10 % shareholding trigger),
  periodicity of instalments (0,5 UC thresholds), suspension of instalments (> 4 × initial fee or > 2 UC).

## Triaged
* Lei 76/2019 [corpo] 9 (reference-only: RJCE distribution), LO 3/2020 [corpo] 10-B (superseded: 2022 elections).

## Modelling choices and readings
* Day periods use `Date.toDays`; "N dias após a publicação" = publication + N days (publication dates are the DR
  dates in the DB header). Years are added keeping month and day.
* Times of day are minutes since midnight; LO 3/2020 times are hours relative to 00:00 of election day.
* Lei 76/2019 art. 10: the text does not say when the periods start; the start is an input, instantiated with the
  entry into force of art. 12 (day after publication on 2019-09-02).
* Portaria 129/1980 art. 96 n.º 2: «um ano» = 365 days. Weekdays: 0 = Monday … 6 = Sunday (`Date.weekday`).
* Portaria 1085-A/2004 art. 11: «≥ 0,5 UC» is `2·p ≥ UC` in cents (exact). Judgment words («sempre que possível»,
  «mediante justificação», «quando as circunstâncias o justifiquem») are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Lei 76/2019: with periods counted from 2019-09-03, the retail period (3 years) ends after 2022-07-01, when art. 7
  starts to apply (`coima_start_inside_retail_period`). Art. 7 sanctions violations of art. 3, which do not exist
  while the adaptation period runs, so nothing changes; recorded as a drafting point.
* LO 3/2020: confinement decreed up to the 8th day before (art. 3 n.º 2 a), read from the DB) always leaves at least
  the 7th day to register (`late_confinement_can_register`).
* Portaria 129/1980 art. 9: the 13–16h extension (n.º 2) excludes only Sundays and holidays, so it is available on
  Friday and Saturday, when normal entry (Sunday–Thursday) is not (`extension_on_friday`). Every normal entry day is
  followed by a Monday–Friday slaughter day (`entry_day_followed_by_weekday`).
* Lei 25/2009 art. 3 n.º 3 has no art. 8 n.º 4 proviso (only n.º 2 has); it concerns whether seizure is permitted,
  not punishability, so the omission has no effect. Art. 7 n.º 5 repeats the art. 3 n.º 1 test for requests a).
* Portaria 1085-A/2004 art. 13: a process with an initial fee below 0,5 UC reaches the suspension threshold earlier
  than one with no initial fee (2 UC) — a cliff the text chose (`suspension_cliff`).

## Left out
Lei 25/2009 art. 12 n.º 1-2, 4-5 (competence, procedure), LO 3/2020 art. 4 n.º 2, 4, 7-8
(logistics), Portaria 129/1980 art. 3 n.º 2-3, 5-9 and art. 70 n.º 1 (venue, contents, salting
method).
-/

namespace Law.Acts.Varios.P1952

open Law

/-- Add `k` years keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Lei 79/1998 art. 32 -/

/-- Publication date of Lei 79/1998 (DR n.º 272/1998, 1998-11-24, header shown by the DB). -/
def lei79_1998_publication : Date := ⟨1998, 11, 24⟩

/-- Source: Lei 79/1998 [corpo] art. 32 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def lei79_1998_inForce : Date := Date.addDays lei79_1998_publication 90

/-- Source: Lei 79/1998 [corpo] art. 32 (vigor 1900-01-01). Whether a provision of chapter `ch` applies to the
Regional Budget of year `budgetYear` on day `today`: chapter II only from the 2000 budget. -/
def lei79_1998_applies (ch : Nat) (budgetYear : Nat) (today : Date) : Bool :=
  decide (lei79_1998_inForce ≤ today) && (ch != 2 || 2000 ≤ budgetYear)

theorem lei79_1998_inForce_date : lei79_1998_inForce = ⟨1999, 2, 22⟩ := by decide +kernel

theorem lei79_1998_chII_not_for_1999_budget (d : Date) : lei79_1998_applies 2 1999 d = false := by
  simp [lei79_1998_applies]

/-! ## Lei 25/2009 — freezing orders -/

/-- Source: Lei 25/2009 [decreto] art. 3 n.º 1 (vigor 2009-07-05). The 32 listed offences a) to ai). -/
inductive ListedOffence
  | criminalAssociation | terrorism | humanTrafficking | childSexualExploitation | drugTrafficking
  | armsTrafficking | corruption | subsidyFraud | moneyLaundering | counterfeitingCurrency | cybercrime
  | environmentalCrime | facilitatingIllegalImmigration | homicideGrievousInjury | organTrafficking
  | kidnapping | racismXenophobia | robbery | culturalGoodsTrafficking | swindling | extortion
  | counterfeitingProducts | forgeryAdminDocs | forgeryPaymentMeans | hormoneTrafficking | nuclearTrafficking
  | stolenVehicleTrafficking | rape | arson | iccCrimes | hijacking | sabotage
  deriving DecidableEq, Repr

/-- A freezing order as received for execution in Portugal. -/
structure FreezingOrder where
  /-- the offence, if it is one of the list -/
  listed : Option ListedOffence
  /-- maximum custodial penalty in the issuing State, in months -/
  maxPenaltyMonths : Nat
  /-- facts punishable under Portuguese law (whatever their qualification) -/
  punishableInPT : Bool
  /-- Portuguese law permits seizure in proceedings for these facts -/
  seizurePermittedInPT : Bool
  /-- seizure for subsequent confiscation -/
  forConfiscation : Bool
  /-- tax, customs or exchange matter where the only gap is that PT law lacks the same type of tax/regulation -/
  taxCustomsTypeGap : Bool

/-- Source: Lei 25/2009 [decreto] art. 3 n.º 1 (vigor 2009-07-05). No double-criminality control: listed offence
punishable in the issuing State with a maximum of at least three years. -/
def noDoubleCriminality (o : FreezingOrder) : Bool := o.listed.isSome && 36 ≤ o.maxPenaltyMonths

/-- Source: Lei 25/2009 [decreto] art. 8 n.º 4 (vigor 1900-01-01). In tax/customs/exchange matters, execution
cannot be refused under n.º 2 because PT law lacks the same type of tax or regulation. -/
def taxProviso (o : FreezingOrder) : Bool := o.taxCustomsTypeGap

/-- Source: Lei 25/2009 [decreto] art. 3 n.º 2 e 3 (vigor 2009-07-05). Recognition is admissible: always under
n.º 1; otherwise the facts must be punishable in PT (save art. 8 n.º 4) and, for confiscation, PT law must permit
seizure for them. -/
def recognitionAdmissible (o : FreezingOrder) : Bool :=
  noDoubleCriminality o ||
    ((o.punishableInPT || taxProviso o) && (!o.forConfiscation || o.seizurePermittedInPT))

theorem listed_three_years_always_admissible (o : FreezingOrder) (h : o.listed.isSome)
    (hp : 36 ≤ o.maxPenaltyMonths) : recognitionAdmissible o = true := by
  simp [recognitionAdmissible, noDoubleCriminality, h, hp]

theorem listed_below_three_years_needs_pt (o : FreezingOrder) (hp : o.maxPenaltyMonths < 36)
    (h1 : o.punishableInPT = false) (h2 : o.taxCustomsTypeGap = false) : recognitionAdmissible o = false := by
  have : ¬ 36 ≤ o.maxPenaltyMonths := by omega
  simp [recognitionAdmissible, noDoubleCriminality, taxProviso, this, h1, h2]

/-- Source: Lei 25/2009 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The complementary request accompanying the order. -/
inductive Complementary
  | transferEvidence      -- a)
  | executeConfiscation   -- b)
  | decideAndExecute      -- c)
  deriving DecidableEq, Repr

/-- Source: Lei 25/2009 [decreto] art. 7 n.º 1 a 3 (vigor 1900-01-01). The transmission is complete if it carries
one of the requests or, when none can be joined yet, the instruction to keep the goods with an estimated date. -/
def transmissionComplete (req : Option Complementary) (keepInstruction estimatedDate : Bool) : Bool :=
  req.isSome || (keepInstruction && estimatedDate)

/-- Source: Lei 25/2009 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A refusal of a request for transfer of evidence
on the ground of lack of double criminality is barred for listed offences with maximum ≥ 3 years. -/
def doubleCriminalityRefusalBarred (o : FreezingOrder) (req : Complementary) : Bool :=
  req == .transferEvidence && noDoubleCriminality o

theorem art7_bar_matches_art3 (o : FreezingOrder) :
    doubleCriminalityRefusalBarred o .transferEvidence = noDoubleCriminality o := by
  simp [doubleCriminalityRefusalBarred]

/-- Source: Lei 25/2009 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Recognition without further formality when the
request conforms and no refusal ground (sections I–II) applies. -/
def recogniseOrder (conforms refusalGround : Bool) : Bool := conforms && !refusalGround

/-- Source: Lei 25/2009 [decreto] art. 12 n.º 6 (vigor 1900-01-01). The resolution is communicated immediately,
within 24 hours of receipt whenever possible (hours since receipt). -/
def communicationOk (hoursSinceReceipt : Nat) (possibleIn24h immediate : Bool) : Bool :=
  if possibleIn24h then hoursSinceReceipt ≤ 24 else immediate

/-- Source: Lei 25/2009 [decreto] art. 15 n.º 3 e 4 (vigor 1900-01-01). The issuing authority has 10 days from
notification to reply; the case goes to court on the reply or when the 10 days end (day numbers). -/
def remitToCourtDay (notified : Nat) (reply : Option Nat) : Nat :=
  match reply with
  | some r => if r ≤ notified + 10 then r else notified + 10
  | none => notified + 10

theorem remit_by_day_10 (n : Nat) (r : Option Nat) : remitToCourtDay n r ≤ n + 10 := by
  cases r <;> simp [remitToCourtDay] <;> split <;> omega

/-- Source: Lei 25/2009 [decreto] art. 15 n.º 6 e 7 (vigor 1900-01-01). An appeal on the substantive grounds of
the order is admissible in PT only if Portugal is the issuing State; no appeal has suspensive effect. -/
def appealAdmissible (onGrounds portugalIssued : Bool) : Bool := !onGrounds || portugalIssued

/-- Source: Lei 25/2009 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Suspensive effect of any appeal. -/
def appealSuspensive (_onGrounds : Bool) : Bool := false

/-- Publication date of Lei 25/2009 (DR n.º 109/2009, 2009-06-05, header shown by the DB). -/
def lei25_2009_publication : Date := ⟨2009, 6, 5⟩

/-- Source: Lei 25/2009 [decreto] art. 20 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei25_2009_inForce : Date := Date.addDays lei25_2009_publication 30

/-- Matches the vigor date the DB gives art. 3 (2009-07-05). -/
theorem lei25_2009_inForce_date : lei25_2009_inForce = ⟨2009, 7, 5⟩ := by decide +kernel

/-! ## Lei 76/2019 — single-use plastic tableware -/

/-- Source: Lei 76/2019 [corpo] art. 2 e) (vigor 2021-11-01). Items of single-use plastic tableware. -/
inductive TablewareItem
  | cutlery | plates | straws | stirrers | epsFoodContainer | epsDrinkContainer | epsCup
  deriving DecidableEq, Repr

/-- Source: Lei 76/2019 [corpo] art. 2 e) e k) (vigor 2021-11-01). A single-use plastic product (not designed for
multiple trips) of item `i` is «louça de plástico de utilização única», straws excepted when within the scope of
DL 145/2009. -/
def isSingleUsePlasticTableware (i : TablewareItem) (plastic multiTrip strawUnderDL145 : Bool) : Bool :=
  plastic && !multiTrip && (i != .straws || !strawUnderDL145)

/-- Source: Lei 76/2019 [corpo] art. 2 g) (vigor 2021-11-01). Biodegradable material: 100 % biological and
renewable origin (milli-percent), compostable, and not a bioplastic or biodegradable plastic. -/
def isBiodegradableMaterial (bioShare : Rate) (compostable bioplasticOrBioPlastic : Bool) : Bool :=
  decide (bioShare = 100000) && compostable && !bioplasticOrBioPlastic

/-- Source: Lei 76/2019 [corpo] art. 2 i) (vigor 2021-11-01). «Outros locais»: catering/banquets regularly
carried out, i.e. at least 10 events a year at the place. -/
def isOtherPlace (eventsPerYear : Nat) : Bool := 10 ≤ eventsPerYear

/-- Source: Lei 76/2019 [corpo] art. 12 (vigor 1900-01-01). Entry into force the day after publication
(DR n.º 167/2019, 2019-09-02). -/
def lei76_2019_inForce : Date := Date.addDays ⟨2019, 9, 2⟩ 1

/-- Source: Lei 76/2019 [corpo] art. 10 n.º 1 a 3 (vigor 2021-11-01). Kind of provider. -/
inductive Provider
  | restaurant           -- n.º 1
  | nonSedentaryOrTransport  -- n.º 2
  | retail               -- n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 76/2019 [corpo] art. 10 n.º 1 a 3 (vigor 2021-11-01). Adaptation period in years. -/
def adaptationYears : Provider → Nat
  | .restaurant => 1
  | .nonSedentaryOrTransport => 2
  | .retail => 3

/-- Source: Lei 76/2019 [corpo] art. 10 n.º 1 a 3 (vigor 2021-11-01). End of the adaptation period from `start`. -/
def adaptationEnd (start : Date) (p : Provider) : Date := addYears start (adaptationYears p)

/-- Source: Lei 76/2019 [corpo] art. 10 n.º 4 (vigor 2021-11-01). Art. 7 (coimas) applies from 2022-07-01. -/
def coimaStart : Date := ⟨2022, 7, 1⟩

/-- Source: Lei 76/2019 [corpo] art. 10 (vigor 2021-11-01). A breach on `d` is sanctionable only after the
adaptation period and from the coima start date. -/
def sanctionable (start : Date) (p : Provider) (d : Date) : Bool :=
  decide (adaptationEnd start p ≤ d) && decide (coimaStart ≤ d)

theorem coima_start_inside_retail_period :
    coimaStart < adaptationEnd lei76_2019_inForce .retail ∧
    adaptationEnd lei76_2019_inForce .nonSedentaryOrTransport < coimaStart := by decide

/-- Source: Lei 76/2019 [corpo] art. 11 (vigor 1900-01-01). Deadline for sending the evaluation report to the AR:
one year after the end of each transitional period. -/
def reportDeadline (start : Date) (p : Provider) : Date := addYears (adaptationEnd start p) 1

/-! ## LO 3/2020 — early vote for confined voters -/

/-- Source: LO 3/2020 [corpo] art. 4 n.º 1 (vigor 2021-06-05). Registration from the 10th to the end of the 7th
day before the election (`daysBefore` = election day minus registration day). -/
def registrationWindow (daysBefore : Nat) : Bool := 7 ≤ daysBefore && daysBefore ≤ 10

/-- Source: LO 3/2020 [corpo] art. 3 n.º 2 a) (vigor 2021-06-05). Confinement decreed by the 8th day before. -/
def confinementInTime (decreedDaysBefore : Nat) : Bool := 8 ≤ decreedDaysBefore

theorem late_confinement_can_register (k : Nat) (h : confinementInTime k = true) :
    ∃ r, r ≤ k ∧ registrationWindow r = true := ⟨7, by simp [confinementInTime] at h; omega, by decide⟩

/-- Source: LO 3/2020 [corpo] art. 4 n.º 3 e 5 (vigor 2021-06-05). Elements of the request (e-mail only if
possible, so not required). -/
structure EarlyVoteRequest where
  fullName : Bool
  birthDate : Bool
  idDocument : Bool
  /-- confinement address (n.º 3) or institution name and address (n.º 5), within the voter's concelho -/
  addressInConcelho : Bool
  phone : Bool

/-- Source: LO 3/2020 [corpo] art. 4 n.º 3 e 5 (vigor 2021-06-05). Voter category of art. 3 n.º 1. -/
inductive VoterCase
  | confined      -- art. 3 n.º 1 a)
  | residential   -- art. 3 n.º 1 b)
  deriving DecidableEq, Repr

/-- Source: LO 3/2020 [corpo] art. 4 n.º 1, 3, 5 e 6 (vigor 2021-06-05). The early vote can be exercised only if
every requirement holds: window, regular registration, (confined) name in the DGS/DRS registry, complete request. -/
def earlyVoteAllowed (c : VoterCase) (daysBefore : Nat) (registered inHealthRegistry : Bool)
    (r : EarlyVoteRequest) : Bool :=
  registrationWindow daysBefore && registered && (c != .confined || inHealthRegistry) &&
    r.fullName && r.birthDate && r.idDocument && r.addressInConcelho && r.phone

/-- Source: LO 3/2020 [corpo] art. 9 n.º 3 (vigor 2021-06-05). Quarantine of the envelopes, in hours. -/
def quarantineHours : Int := 48

/-- Source: LO 3/2020 [corpo] art. 10 n.º 1 (vigor 2021-06-05). Pickup at the court happens on the day before the
election (hours relative to 00:00 of election day). -/
def pickupOnDayBefore (t : Int) : Bool := -24 ≤ t && t < 0

/-- Source: LO 3/2020 [corpo] art. 10 n.º 2 (vigor 2021-06-05). Delivery to the polling-station presidents by 7:00
of election day. -/
def deliveryInTime (t : Int) : Bool := t ≤ 7

/-- Source: LO 3/2020 [corpo] art. 9 n.º 3 e art. 10 n.º 1 (vigor 2021-06-05). If the quarantine must be complete
at pickup, collection must happen more than 48 hours before election day starts. -/
theorem collection_before_day_minus_two (collect pickup : Int) (hp : pickupOnDayBefore pickup = true)
    (hq : collect + quarantineHours ≤ pickup) : collect < -48 := by
  simp [pickupOnDayBefore, quarantineHours] at hp hq; omega

/-! ## Portaria 129/1980 — slaughterhouse rules -/

/-- Source: Portaria 129/1980 [corpo] art. 3 n.º 4, 7 e 8 (vigor 1900-01-01). A user registration remains valid:
not cancelled at the user's request, not unused for a year, and (for traders/industrials) annual proof made. -/
def registrationValid (cancelledByUser : Bool) (daysWithoutUse : Nat) (isTrader annualProof : Bool) : Bool :=
  !cancelledByUser && daysWithoutUse < 365 && (!isTrader || annualProof)

/-- Source: Portaria 129/1980 [corpo] art. 9 n.º 1 a 6 (vigor 1900-01-01). Species of animal. -/
inductive Species | pig | equine | other deriving DecidableEq, Repr

/-- Source: Portaria 129/1980 [corpo] art. 9 n.º 1 a 4 (vigor 1900-01-01). Entry admissible at minute `t` on
weekday `wd` (0 = Monday): normal 8–10h Sunday–Thursday; justified and paid 13–16h except Sundays/holidays and not
pigs or equines; never with an unemancipated minor; animals unshod, identified, with documents. Different hours
approved under n.º 5–6 are an input. -/
def entryAllowed (wd t : Nat) (holiday justified paid : Bool) (s : Species) (minorDriver docsOk : Bool)
    (specialSchedule : Bool) : Bool :=
  let normal := (wd == 6 || wd ≤ 3) && 480 ≤ t && t ≤ 600
  let extension := justified && paid && !holiday && wd != 6 && s == .other && 780 ≤ t && t ≤ 960
  !minorDriver && docsOk && (normal || extension || specialSchedule)

theorem extension_on_friday :
    entryAllowed 4 800 false true true .other false true false = true ∧
    entryAllowed 4 500 false true true .other false true false = false := by decide

/-- Source: Portaria 129/1980 [corpo] art. 27 (vigor 1900-01-01). Slaughter on business days starting between
7 and 9h; on weekends/holidays only when justified. -/
def slaughterStartOk (wd start : Nat) (holiday justified : Bool) : Bool :=
  420 ≤ start && start ≤ 540 && ((wd ≤ 4 && !holiday) || justified)

theorem entry_day_followed_by_weekday (wd : Nat) (h : wd ≤ 6) (he : wd == 6 || wd ≤ 3) :
    (wd + 1) % 7 ≤ 4 := by
  simp at he; omega

/-- Source: Portaria 129/1980 [corpo] art. 70 n.º 2 (vigor 1900-01-01). Salting time in hours is compliant: at least
15 days, except sheep pelts, which at most 48 hours. -/
def saltingOk (sheepPelt : Bool) (hours : Nat) : Bool :=
  if sheepPelt then hours ≤ 48 else 360 ≤ hours

/-- Source: Portaria 129/1980 [corpo] art. 95 (vigor 1900-01-01). Ground of the entry ban: 1) disturbance or
disrespect; 2) final conviction for a crime against the staff. -/
inductive BanGround | disturbance | conviction deriving DecidableEq, Repr

/-- Source: Portaria 129/1980 [corpo] art. 96 n.º 1, 2 e 5 (vigor 1900-01-01). Admissible ban length in days:
ground 1) at most 60; ground 2) 61 to 365, at least 121 if the sentence is a «pena maior»; never without prior
hearing (deemed made if no answer within 10 days of notification). -/
def banLengthOk (g : BanGround) (penaMaior heard : Bool) (days : Nat) : Bool :=
  heard && match g with
    | .disturbance => days ≤ 60
    | .conviction => (if penaMaior then 121 else 61) ≤ days && days ≤ 365

/-- Source: Portaria 129/1980 [corpo] art. 96 n.º 4 (vigor 1900-01-01). Ban still to serve under ground 2) after
discounting the ground 1) ban already served. -/
def remainingBan (convictionBan servedBan : Nat) : Nat := convictionBan - servedBan

theorem discount_leaves_at_least_one_day (b s : Nat) (h1 : banLengthOk .conviction false true b = true)
    (h2 : banLengthOk .disturbance false true s = true) : 1 ≤ remainingBan b s := by
  simp [banLengthOk] at h1 h2; unfold remainingBan; omega

/-- Source: Portaria 129/1980 [corpo] art. 97 (vigor 1900-01-01). Appeal to the JNPP board within 15 days of the
ban notification, always with suspensive effect: the ban is enforceable on `today` only if no timely appeal. -/
def banEnforceable (notified today : Nat) (appealDay : Option Nat) : Bool :=
  match appealDay with
  | some a => !(notified ≤ a && a ≤ notified + 15 && a ≤ today)
  | none => true

/-! ## Portaria 1085-A/2004 — legal aid -/

/-- Source: Portaria 1085-A/2004 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Status of the applicant or household
member. -/
inductive WorkStatus | employee | selfEmployed | foreignBenefit | unemployedNoBenefit | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1085-A/2004 [decreto] art. 3 n.º 1 e 2 (vigor 1900-01-01). Income documents required per
person: last IRS return (and assessment, or tax-office certificate) plus the status documents. -/
def incomeDocs : WorkStatus → List String
  | .employee => ["IRS", "payslips 6 months"]
  | .selfEmployed => ["IRS", "VAT returns 2 quarters + payment proof", "receipts 6 months"]
  | .foreignBenefit => ["IRS", "foreign benefit value"]
  | .unemployedNoBenefit => ["IRS", "job-centre registration"]
  | .other => ["IRS"]

/-- Source: Portaria 1085-A/2004 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The art. 14 documents on a company are
required if the person sits on its management body or holds ≥ 10 % of its capital (milli-percent). -/
def companyDocsRequired (inManagement : Bool) (share : Rate) : Bool := inManagement || decide (10000 ≤ share)

/-- Source: Portaria 1085-A/2004 [decreto] art. 11 (vigor 1900-01-01). Liquidation period of the instalment. -/
inductive Period | monthly | quarterly | semiannual | annual deriving DecidableEq, Repr

/-- Months per period. -/
def Period.months : Period → Nat
  | .monthly => 1 | .quarterly => 3 | .semiannual => 6 | .annual => 12

/-- Source: Portaria 1085-A/2004 [decreto] art. 11 n.º 2 a 4 (vigor 1900-01-01). Monthly if the instalment `p`
is ≥ 0,5 UC; else quarterly if 3p ≥ 0,5 UC; else semiannual if 6p ≥ 0,5 UC; else annual (cents). -/
def period (p uc : Nat) : Period :=
  if uc ≤ 2 * p then .monthly
  else if uc ≤ 2 * (3 * p) then .quarterly
  else if uc ≤ 2 * (6 * p) then .semiannual
  else .annual

/-- Source: Portaria 1085-A/2004 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Amount liquidated per period. -/
def amountPerPeriod (p uc : Nat) : Nat := p * (period p uc).months

/-- Except in the annual case, each liquidation reaches 0,5 UC. -/
theorem liquidation_reaches_half_uc (p uc : Nat) (h : period p uc ≠ .annual) : uc ≤ 2 * amountPerPeriod p uc := by
  unfold amountPerPeriod period at *
  by_cases h1 : uc ≤ 2 * p
  · simp [h1, Period.months]
  · by_cases h2 : uc ≤ 2 * (3 * p)
    · simp [h1, h2, Period.months]; omega
    · by_cases h3 : uc ≤ 2 * (6 * p)
      · simp [h1, h2, h3, Period.months]; omega
      · simp [h1, h2, h3] at h

/-- A larger instalment never gets a longer period. -/
theorem period_monotone (p q uc : Nat) (h : p ≤ q) : (period q uc).months ≤ (period p uc).months := by
  unfold period
  repeat' split
  all_goals (simp only [Period.months]; omega)

/-- Source: Portaria 1085-A/2004 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The beneficiary may suspend payment
when the instalments paid exceed four times the initial court fee or, if none is due, 2 UC (cents). -/
def maySuspend (paid : Nat) (initialFee : Option Nat) (uc : Nat) : Bool :=
  match initialFee with
  | some f => 4 * f < paid
  | none => 2 * uc < paid

/-- Source: Portaria 1085-A/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). After suspension, sums due on the
final account may be paid in instalments of the same amount as before. -/
def postSuspensionInstalment (previousInstalment : Nat) : Nat := previousInstalment

theorem suspension_cliff (uc f : Nat) (hf : 2 * f < uc) :
    maySuspend (4 * f + 1) (some f) uc = true ∧ maySuspend (4 * f + 1) none uc = false := by
  simp [maySuspend]; omega

end Law.Acts.Varios.P1952
