import Law.Common

/-!
# DL 3/2001, batch 007: public road passenger transport (licensing, access requirements, coimas)

## Articles formalized
* art. 2 (definitions): bus (more than nine seats including the driver), national / international / cabotage,
  public vs private transport (the cumulative conditions of alínea f)), long-term lease (more than one year).
* art. 3 (licensing): who may be licensed, alvará (national) vs licença comunitária (international), validity at
  most five years, renewal conditional on the access requirements.
* art. 5 (idoneidade): the nine impediments of n.º 2, the two-year threshold of d), the interdiction condition of
  f) h) i); n.º 3 (managers barred for the same period as the suspension).
* art. 7 (professional capacity certificate): exam route, five-year experience route plus control exam, exam
  dispensation per subject for graduates, recognition of other EU certificates.
* art. 8 (financial capacity): 100 000 € share capital to start, capital and reserves of 5 000 € per licensed
  vehicle during operation.
* art. 9 (duty to communicate): 30 days from the change.
* art. 10 (supervening lack of requirements): one year to remedy, otherwise the licence lapses.
* art. 17 (private transport certificate): validity at most five years.
* arts. 23–30 (coima frames), art. 31 (accessory suspension: three qualifying infractions within one year, at
  most one year), art. 32 (non-established offenders: deposit of the maximum, voluntary payment at the minimum,
  deadline to the end of the first working day), art. 34 (20 / 20 / 60 split of the proceeds).
* art. 41 (revocations; Portaria 959/87 kept until 2002-12-31 for passengers in goods vehicles), art. 42 (entry into
  force 30 days after publication on 2001-01-10, i.e. 2001-02-09).

## Modelling choices and readings
* Money in cents (`Nat`). Periods "de N dias" are day counts on an abstract day index; "um ano" uses
  `oneYearAfter` (same day and month of the next year; a 29 February start is not treated specially).
* Art. 2 n.º 2 "período superior a um ano" is taken in whole months (> 12).
* Art. 5 n.º 2 d) "pena não inferior a 2 anos" is read in months (≥ 24).
* Art. 29: when the document is proven to exist before the end of the contestation period, only the n.º 2 frame
  (75–375 €) applies; otherwise the frame of the underlying infraction, which is an input.
* Art. 31 n.º 1: "três das infracções ... durante o prazo de um ano a contar da data da primeira decisão
  condenatória" admits two readings: (A) the first convicted infraction plus two more committed within the year
  after its decision; (B) three infractions all committed within that year (the first, committed before its own
  decision, then does not count, so four in all are needed). Both are defined; `art31_readings_differ`. The
  start date (decision or voluntary payment) is an input.
* Art. 32 n.º 4: the first working day after the infraction is an input (no holiday calendar).

## Findings
None.

## Notes (not findings)
* Every frame of arts. 23–30 has maximum exactly five times the minimum (`frames_ratio_five`), so under art. 32 the
  deposit of a non-established offender is five times the voluntary payment (`deposit_five_times_payment`).
* Art. 23 natural-person maximum (3 750 €) exceeds the RGCO default of 3 740,98 € (DL 433/1982 art. 17 n.º 1, which
  yields "se o contrário não resultar de lei") by 9,02 € (`art23_nat_above_rgco_default`). The DL is a lei in that
  sense; not a finding.
* Incorrectly filled itinerary sheets: 250–1 250 € for national occasional services (art. 26 n.º 2), 500–2 500 € for
  international (art. 27 f), art. 28 b)) (`itinerary_sheet_international_double`). A policy choice.
* Art. 31 n.º 1 counts art. 27 b) and d) but not c) (regular services without authorisation, 1 250–6 250 €), whose
  frame is at least that of every counted infraction (`art31_excludes_heavier_27c`); nor arts. 23, 28. A choice
  of the text.
* Art. 8 n.º 2: the 100 000 € start capital equals the per-vehicle requirement at 20 vehicles
  (`capital_breakeven_20`).
* Art. 3 n.º 2 licenses only companies, so the natural-person frame of art. 23 applies only to unlicensed operators.

## Left out
* Art. 22 (competences): triaged as organisational. Art. 7 n.º 2 (exam regulation by portaria), art. 3 n.º 4 and
  art. 31 n.º 3 (registration, deposit of documents) carry no decidable condition beyond what is modelled.
-/

namespace Law.Acts.DL_3_2001.P007
open Law

/-! ## Common helpers -/

/-- Same day and month one year later (used for every "prazo de um ano"). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-! ## Art. 2 — definitions -/

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 a) (vigor 1900-01-01). A bus: built or adapted for passengers with
more than nine seats including the driver. -/
def isAutocarro (passengerVehicle : Bool) (seatsInclDriver : Nat) : Bool :=
  passengerVehicle && decide (9 < seatsInclDriver)

inductive Scope | national | international | outsideScope
  deriving DecidableEq, Repr

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 b) c) (vigor 1900-01-01). National: whole route in Portugal;
international: crosses borders and runs partly in Portugal. -/
def scope (wholeRouteInPT partlyInPT crossesBorder : Bool) : Scope :=
  if wholeRouteInPT then .national
  else if crossesBorder && partlyInPT then .international
  else .outsideScope

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 d) (vigor 1900-01-01). Cabotage: national transport by a carrier not
established in Portugal. -/
def isCabotage (s : Scope) (establishedInPT : Bool) : Bool :=
  s == .national && !establishedInPT

/-- Source: DL 3/2001 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Long-term lease: period above one year
(months). -/
def isLongTermLease (months : Nat) : Bool := decide (12 < months)

inductive Holding | owned | financialLease | lease (months : Nat) | other

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 f) (vigor 1900-01-01). Vehicle held in a way admitted for private
transport: owned, financial lease, or long-term lease. -/
def holdingAdmitted : Holding → Bool
  | .owned => true
  | .financialLease => true
  | .lease m => isLongTermLease m
  | .other => false

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 f) (vigor 1900-01-01). Private (own-account) transport: no profit
or commercial aim, merely ancillary, vehicle admitted holding, driven by staff or (natural person) by the person
itself. -/
def isPrivateTransport (nonProfit ancillary : Bool) (h : Holding)
    (drivenByStaff drivenBySelf isNaturalPerson : Bool) : Bool :=
  nonProfit && ancillary && holdingAdmitted h && (drivenByStaff || (isNaturalPerson && drivenBySelf))

/-- Source: DL 3/2001 [decreto] art. 2 n.º 1 e) (vigor 1900-01-01). Public transport: offered to the public or to
categories of users and not private under alínea f). -/
def isPublicTransport (offered nonProfit ancillary : Bool) (h : Holding)
    (drivenByStaff drivenBySelf isNaturalPerson : Bool) : Bool :=
  offered && !isPrivateTransport nonProfit ancillary h drivenByStaff drivenBySelf isNaturalPerson

/-- A lease of exactly twelve months does not qualify (strict "superior"). -/
theorem lease_twelve_months_not_long : holdingAdmitted (.lease 12) = false := by decide

/-- Public and private are exclusive. -/
theorem public_private_exclusive (o n a : Bool) (h : Holding) (s f p : Bool) :
    ¬ (isPublicTransport o n a h s f p = true ∧ isPrivateTransport n a h s f p = true) := by
  unfold isPublicTransport; cases isPrivateTransport n a h s f p <;> simp

/-! ## Art. 3 — licensing -/

inductive Entity | commercialCompany | cooperative | publicCompany | naturalPerson | other
  deriving DecidableEq, Repr

/-- Source: DL 3/2001 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Only commercial companies, cooperatives and
public (or public-capital) companies meeting the access requirements may be licensed. -/
def mayBeLicensed (e : Entity) (meetsRequirements : Bool) : Bool :=
  meetsRequirements && (e == .commercialCompany || e == .cooperative || e == .publicCompany)

inductive Title | alvara | licencaComunitaria
  deriving DecidableEq, Repr

/-- Source: DL 3/2001 [decreto] art. 3 n.º 3 (vigor 1900-01-01). National: alvará; international: licença
comunitária. -/
def titleFor : Scope → Option Title
  | .national => some .alvara
  | .international => some .licencaComunitaria
  | .outsideScope => none

/-- Source: DL 3/2001 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Validity not above five years; renewal only if the
access requirements still hold. -/
def licenceValidityOk (years : Nat) : Bool := decide (years ≤ 5)

/-- Source: DL 3/2001 [decreto] art. 3 n.º 1 n.º 3 (vigor 1900-01-01). Public passenger transport is lawful only
under a licence title of the right kind, valid, issued for at most five years; renewal (a new term) only on proof
that the access requirements still hold. -/
def mayOperatePublic (s : Scope) (held : Option Title) (issuedYears : Nat) (expired : Bool) : Bool :=
  held.isSome && held == titleFor s && licenceValidityOk issuedYears && !expired

def mayRenew (stillMeetsRequirements : Bool) : Bool := stillMeetsRequirements

theorem natural_person_never_licensed (r : Bool) : mayBeLicensed .naturalPerson r = false := by
  cases r <;> rfl

/-! ## Art. 5 — idoneidade -/

/-- The impediments of art. 5 n.º 2 (each a final conviction, except a)). -/
structure Record where
  tradeBan : Bool                      -- a)
  drugsLaunderingFraud : Bool          -- b)
  bankruptcyMisappropriation : Bool    -- c)
  propertyCrimeMonths : Option Nat     -- d) sentence length, if convicted
  corruption : Bool                    -- e)
  professionalInterdiction : Bool      -- f)
  drivingTimeWithInterdiction : Bool   -- h) (only counts with interdiction)
  labourEnvWithInterdiction : Bool     -- i) (only counts with interdiction)
  unfairCompetition : Bool             -- g)

/-- Source: DL 3/2001 [decreto] art. 5 n.º 2 d) (vigor 1900-01-01). Property crime counts only with a sentence of
at least two years. -/
def propertyImpediment : Option Nat → Bool
  | some months => decide (24 ≤ months)
  | none => false

/-- Source: DL 3/2001 [decreto] art. 5 n.º 1 n.º 2 (vigor 1900-01-01). Idóneo iff none of the impediments a)–i)
applies (to the directors / managers). -/
def idoneo (r : Record) : Bool :=
  !(r.tradeBan || r.drugsLaunderingFraud || r.bankruptcyMisappropriation ||
    propertyImpediment r.propertyCrimeMonths || r.corruption || r.professionalInterdiction ||
    r.unfairCompetition || r.drivingTimeWithInterdiction || r.labourEnvWithInterdiction)

/-- Source: DL 3/2001 [decreto] art. 5 n.º 3 (vigor 1900-01-01). A manager responsible for transport and in office
when the infractions were committed is barred elsewhere for the same period as the suspension (days). -/
def managerBarDays (responsibleForTransport inOfficeAtInfraction : Bool) (suspensionDays : Nat) : Nat :=
  if responsibleForTransport && inOfficeAtInfraction then suspensionDays else 0

/-- A property-crime sentence of 23 months does not impede; 24 does. -/
theorem property_threshold :
    propertyImpediment (some 23) = false ∧ propertyImpediment (some 24) = true := by decide

/-! ## Art. 7 — professional capacity -/

/-- Source: DL 3/2001 [decreto] art. 7 n.º 1 a) b) n.º 4 (vigor 1900-01-01). Certificate: passed the anexo I exam,
or at least five years as manager of a passenger transport undertaking plus the specific control exam; or an EU
certificate attested by its authority (recognised). -/
def capacityCertified (passedExam : Bool) (managerYears : Nat) (passedControlExam : Bool)
    (euCertificateAttested : Bool) : Bool :=
  passedExam || (decide (5 ≤ managerYears) && passedControlExam) || euCertificateAttested

/-- Source: DL 3/2001 [decreto] art. 7 n.º 3 (vigor 1900-01-01). A graduate whose course implies good knowledge of
a subject may be dispensed from the exam in that subject (a discretionary "podem"). -/
def mayBeDispensed (graduateCoveringSubject : Bool) : Bool := graduateCoveringSubject

/-! ## Art. 8 — financial capacity (cents) -/

/-- Source: DL 3/2001 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Minimum share capital to start: 100 000 €. -/
def minStartCapital : Nat := 10000000

/-- Source: DL 3/2001 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Capital and reserves per licensed vehicle (owned,
financial or long-term lease): 5 000 €. -/
def perVehicle : Nat := 500000

/-- Source: DL 3/2001 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Start condition. -/
def startOk (shareCapital : Nat) : Bool := decide (minStartCapital ≤ shareCapital)

/-- Source: DL 3/2001 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Running condition: capital and reserves not below
5 000 € per vehicle. -/
def runningOk (capitalAndReserves vehicles : Nat) : Bool := decide (perVehicle * vehicles ≤ capitalAndReserves)

theorem capital_breakeven_20 : perVehicle * 20 = minStartCapital := by decide

/-- Keeping at least the start capital in capital and reserves covers up to 20 vehicles, but not 21. -/
theorem start_capital_covers_20 (c v : Nat) (hc : minStartCapital ≤ c) (hv : v ≤ 20) :
    runningOk c v = true := by
  unfold runningOk perVehicle minStartCapital at *; simp; omega

theorem start_capital_not_21 : runningOk minStartCapital 21 = false := by decide

/-! ## Art. 9 / 10 — communication and supervening lack of requirements -/

/-- Source: DL 3/2001 [decreto] art. 9 n.º 1 n.º 2 (vigor 1900-01-01). Changes to the articles, management, seat,
or the departure of the person holding professional capacity: communicate within 30 days of the event. -/
def communicationInTime (eventDay commDay : Nat) : Bool := decide (commDay ≤ eventDay + 30)

/-- Source: DL 3/2001 [decreto] art. 10 n.º 2 n.º 3 (vigor 1900-01-01). A supervening lack must be remedied within
one year of its occurrence; otherwise the licence / alvará lapses. -/
def licenceLapses (lackSince : Date) (remediedOn : Option Date) (today : Date) : Bool :=
  match remediedOn with
  | some r => decide (oneYearAfter lackSince < r) && decide (oneYearAfter lackSince < today)
  | none => decide (oneYearAfter lackSince < today)

/-- Remedying within the year always saves the licence. -/
theorem remedy_in_time_saves (s r t : Date) (h : r ≤ oneYearAfter s) :
    licenceLapses s (some r) t = false := by
  unfold licenceLapses
  have : ¬ oneYearAfter s < r := by
    unfold LE.le LT.lt Date.instLE Date.instLT at *; simp at *; omega
  simp [this]

/-! ## Art. 17 — private transport certificate -/

/-- Source: DL 3/2001 [decreto] art. 17 (vigor 1900-01-01). National private transport needs a DGTT certificate
valid for at most five years. -/
def privateCertificateOk (hasCertificate : Bool) (validityYears : Nat) : Bool :=
  hasCertificate && decide (validityYears ≤ 5)

/-! ## Arts. 23–30 — coima frames (cents) -/

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def Frame.allows (f : Frame) (c : Nat) : Bool := decide (f.lo ≤ c ∧ c ≤ f.hi)

inductive Offence
  | a23 (legalPerson : Bool)  -- unlicensed public transport
  | a24n1 | a24n2 | a24n3 | a24n4
  | a25n1 | a25n2
  | a26n1 | a26n2
  | a27a | a27b | a27c | a27d | a27e | a27f | a27g
  | a28a | a28b | a28c
  | a29n2
  | a30
  deriving DecidableEq, Repr

/-- Source: DL 3/2001 [decreto] art. 23 (vigor 1900-01-01). Unlicensed: 750–3 750 € (natural), 5 000–25 000 €
(legal person).
Source: DL 3/2001 [decreto] art. 24 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). No vehicle licence 500–2 500;
vehicle requirements 375–1 875; no dístico 250–1 250; private transport without certificate 250–1 250.
Source: DL 3/2001 [decreto] art. 25 n.º 1 n.º 2 (vigor 1900-01-01). Specialised regular services without contract
750–3 750; missing contract element 375–1 875.
Source: DL 3/2001 [decreto] art. 26 n.º 1 n.º 2 (vigor 1900-01-01). Occasional service without itinerary sheet
500–2 500; incorrectly filled 250–1 250.
Source: DL 3/2001 [decreto] art. 27 (vigor 1900-01-01). International: a) 500–2 500, b) 1 250–6 250,
c) 1 250–6 250, d) 1 000–5 000, e) 750–3 750, f) 500–2 500, g) 100–500.
Source: DL 3/2001 [decreto] art. 28 (vigor 1900-01-01). Third countries: a) 1 250–6 250, b) 500–2 500,
c) 1 250–6 250.
Source: DL 3/2001 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Mere non-presentation of documents 75–375.
Source: DL 3/2001 [decreto] art. 30 (vigor 1900-01-01). Breach of the art. 9 duty to communicate 125–625. -/
def frame : Offence → Frame
  | .a23 false => ⟨75000, 375000⟩
  | .a23 true  => ⟨500000, 2500000⟩
  | .a24n1 => ⟨50000, 250000⟩
  | .a24n2 => ⟨37500, 187500⟩
  | .a24n3 => ⟨25000, 125000⟩
  | .a24n4 => ⟨25000, 125000⟩
  | .a25n1 => ⟨75000, 375000⟩
  | .a25n2 => ⟨37500, 187500⟩
  | .a26n1 => ⟨50000, 250000⟩
  | .a26n2 => ⟨25000, 125000⟩
  | .a27a => ⟨50000, 250000⟩
  | .a27b => ⟨125000, 625000⟩
  | .a27c => ⟨125000, 625000⟩
  | .a27d => ⟨100000, 500000⟩
  | .a27e => ⟨75000, 375000⟩
  | .a27f => ⟨50000, 250000⟩
  | .a27g => ⟨10000, 50000⟩
  | .a28a => ⟨125000, 625000⟩
  | .a28b => ⟨50000, 250000⟩
  | .a28c => ⟨125000, 625000⟩
  | .a29n2 => ⟨7500, 37500⟩
  | .a30 => ⟨12500, 62500⟩

def allOffences : List Offence :=
  [.a23 false, .a23 true, .a24n1, .a24n2, .a24n3, .a24n4, .a25n1, .a25n2, .a26n1, .a26n2,
   .a27a, .a27b, .a27c, .a27d, .a27e, .a27f, .a27g, .a28a, .a28b, .a28c, .a29n2, .a30]

theorem allOffences_complete (o : Offence) : o ∈ allOffences := by
  cases o with
  | a23 b => cases b <;> decide
  | _ => decide

/-- Every frame has maximum exactly five times its minimum. -/
theorem frames_ratio_five (o : Offence) : (frame o).hi = 5 * (frame o).lo := by
  cases o with
  | a23 b => cases b <;> decide
  | _ => decide

/-- Source: DL 3/2001 [decreto] art. 29 n.º 1 n.º 2 (vigor 1900-01-01). Failure to show the art. 19 documents:
if their existence is proven by the end of the contestation period, only the mere-non-presentation frame
(75–375 €); otherwise the frame of the underlying infraction. -/
def nonPresentationFrame (provenBeforeContestationEnd : Bool) (underlying : Frame) : Frame :=
  if provenBeforeContestationEnd then frame .a29n2 else underlying

/-- RGCO default natural-person maximum, for comparison.
Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). "o máximo de (euro) 3740,98" (unless the law says
otherwise). -/
def rgcoMaxNat : Nat := 374098

theorem art23_nat_above_rgco_default : (frame (.a23 false)).hi = rgcoMaxNat + 902 := by decide

theorem itinerary_sheet_international_double :
    (frame .a27f).lo = 2 * (frame .a26n2).lo ∧ (frame .a28b) = frame .a27f := by decide

/-! ## Art. 31 — accessory suspension -/

/-- Source: DL 3/2001 [decreto] art. 31 n.º 1 (vigor 1900-01-01). The infractions that count towards suspension:
arts. 24 n.os 1–2, 25 n.º 1, 26 n.º 1, 27 b) and d). -/
def countsForSuspension : Offence → Bool
  | .a24n1 | .a24n2 | .a25n1 | .a26n1 | .a27b | .a27d => true
  | _ => false

theorem art31_excludes_heavier_27c :
    countsForSuspension .a27c = false ∧
    ∀ o ∈ allOffences, countsForSuspension o = true → (frame o).hi ≤ (frame .a27c).hi := by decide

/-- A qualifying infraction with the day it was committed. -/
structure Infraction where
  offence : Offence
  committed : Date

def inWindow (start : Date) (d : Date) : Bool := decide (start ≤ d) && decide (d ≤ oneYearAfter start)

/-- Source: DL 3/2001 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Reading A: the first convicted infraction plus
two further qualifying infractions committed within one year of the start date (final decision or voluntary
payment). -/
def suspensionAllowedA (first : Infraction) (start : Date) (later : List Infraction) : Bool :=
  countsForSuspension first.offence &&
  decide (2 ≤ (later.filter (fun i => countsForSuspension i.offence && inWindow start i.committed)).length)

/-- Source: DL 3/2001 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Reading B (literal): three qualifying
infractions committed within the year from the start date. -/
def suspensionAllowedB (start : Date) (all : List Infraction) : Bool :=
  decide (3 ≤ (all.filter (fun i => countsForSuspension i.offence && inWindow start i.committed)).length)

/-- Source: DL 3/2001 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The suspension lasts at most one year. -/
def suspensionEndOk (start finish : Date) : Bool := decide (finish ≤ oneYearAfter start)

/-- The readings differ: first infraction (committed before its decision) plus two in the year satisfies A
but not B. -/
theorem art31_readings_differ :
    let first : Infraction := ⟨.a24n1, ⟨2002, 1, 10⟩⟩
    let start : Date := ⟨2002, 3, 1⟩
    let l : List Infraction := [⟨.a25n1, ⟨2002, 5, 1⟩⟩, ⟨.a27d, ⟨2002, 9, 1⟩⟩]
    suspensionAllowedA first start l = true ∧ suspensionAllowedB start (first :: l) = false := by
  decide

/-! ## Art. 32 — offenders not established in Portugal -/

/-- Source: DL 3/2001 [decreto] art. 32 n.º 1 n.º 3 (vigor 1900-01-01). Without voluntary payment, a deposit equal
to the maximum of the frame, made when the infraction is recorded. -/
def deposit (o : Offence) : Nat := (frame o).hi

/-- Source: DL 3/2001 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Voluntary payment at the minimum of the frame. -/
def voluntaryPayment (o : Offence) : Nat := (frame o).lo

/-- Source: DL 3/2001 [decreto] art. 32 n.º 4 (vigor 1900-01-01). If unable to pay or deposit on the spot but
declaring the intention, the deadline is the end of the first working day after the infraction (input); the
documents are seized and substitute guides issued until then. -/
def payOrDepositInTime (onSpot declaredIntention : Bool) (firstWorkingDayAfter payDay : Nat) : Bool :=
  onSpot || (declaredIntention && decide (payDay ≤ firstWorkingDayAfter))

theorem deposit_five_times_payment (o : Offence) : deposit o = 5 * voluntaryPayment o :=
  frames_ratio_five o

/-! ## Art. 34 — proceeds of coimas (milli-percent) -/

/-- Source: DL 3/2001 [decreto] art. 34 (vigor 1900-01-01). 20 % DGTT, 20 % enforcing entity, 60 % State. -/
def shareDGTT : Rate := 20000
/-- Source: DL 3/2001 [decreto] art. 34 (vigor 1900-01-01). Enforcing entity's share, 20 %. -/
def shareEnforcer : Rate := 20000
/-- Source: DL 3/2001 [decreto] art. 34 (vigor 1900-01-01). State's share, 60 %. -/
def shareState : Rate := 60000

theorem shares_sum_100 : shareDGTT + shareEnforcer + shareState = 100000 := by decide

/-! ## Art. 41 / 42 — revocation, transitional rule, entry into force -/

/-- Source: DL 3/2001 [decreto] art. 41 n.º 1 c) n.º 2 (vigor 2002-04-16). Portaria 959/87 is revoked, except that
the part on passengers in goods vehicles stays in force until 31 December 2002. -/
def portaria959Applies (passengersInGoodsVehicles : Bool) (d : Date) : Bool :=
  passengersInGoodsVehicles && decide (d ≤ (⟨2002, 12, 31⟩ : Date))

/-- Publication of DL 3/2001 (Diário da República n.º 8/2001, Série I-A de 2001-01-10). -/
def publication : Date := ⟨2001, 1, 10⟩

/-- Source: DL 3/2001 [decreto] art. 42 (vigor 1900-01-01). In force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_date : entryIntoForce = ⟨2001, 2, 9⟩ := by decide +kernel

end Law.Acts.DL_3_2001.P007
