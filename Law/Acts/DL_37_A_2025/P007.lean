import Law.Common

/-!
# DL 37-A/2025 (subsídio social de mobilidade, SSM), batch 007

## Articles formalized
* [decreto] 1: covered origin/destination pairs (RAA–RAM, RA–continente, n.º 2), interisland sea legs only when
  combined with a covered air link (n.º 3), connecting itineraries with layovers of at most 24 h (n.º 4), single
  ticket or separate tickets only when every connection point is in an autonomous region (n.º 5).
* [decreto] 2: eligible cost (b): economy class, sum of the included components, optional extras excluded);
  students (f), residents (g) with habitual residence (i) of 183 days, six months' residence or family membership,
  and the four classes of «residentes equiparados» (h).
* [decreto] 5: who may submit (n.º 1, 7, 8), submission window from ticket issue to 90 days after the (return)
  flight (n.º 2), cancellation choice (n.º 4), no tax/social-security regularity condition (n.º 6), invoice suffices
  at submission (n.º 9), proof of payment within 30 days of the attribution (n.º 10).
* [decreto] 12: quarterly report to the IGF within 30 days after each quarter.
* [decreto] 14: change notifications at least 24 hours before they take effect (n.º 2).
* [decreto] 15: grounds for return (n.º 1), tax irregularity excluded (n.º 5), bar on future SSM until
  regularisation, 30-day regularisation period, then definitive default and AT coercive collection (n.º 3, 4),
  who must return when an intermediary was paid (n.º 6).
* [decreto] 18: the coima frames for «leves» and «graves» by agent and culpa.
* [decreto] 22: evaluation in the first three months of each year; the decided value applies from April.
* [decreto] 23: transition period to 30 June 2026 (extendable), followed by one year of parallel channels (n.º 3, 5).
* [decreto] 25: entry into force 10 days after publication (2025-03-24); art. 2 g) effective from 2024-11-01.

## Modelling choices and readings
* Money in cents; times in minutes (art. 1 n.º 4) or hours (art. 14) since an arbitrary epoch.
* An itinerary is one direction of travel (a list of legs); a round trip is two itineraries. The art. 5 n.º 2
  window runs from the last flight of the ticket (the return flight for RT).
* Art. 1 n.º 3: a sea leg is an interisland leg within one region and is covered only if the itinerary contains an
  air leg (the itinerary's endpoints must still be a covered n.º 2 pair).
* Art. 1 n.º 5: «bilhetes separados» accepted when the connection point between two legs on different tickets is in
  an autonomous region; the 24 h rule applies in both cases.
* Art. 2 g): i) and ii) read as alternatives, each under the chapeau's habitual-residence and fiscal-domicile
  requirements. Habitual residence (i)) is the input "days resided in the region per calendar year" ≥ 183.
  Membership of the IRS household (art. 13 CIRS) and the facts in h) are `Bool` inputs.
* Art. 15 n.º 3: the 30 days run from the notification (`Date.addDays`); afterwards the default is definitive
  (n.º 4); the bar on SSM lasts until regularisation in both phases.
* Art. 18: which offences are «leves» or «graves» is fixed outside this batch; the severity is an input.
  Art. 18 n.º 1 b) gives one frame for micro, small and medium enterprises.
* Art. 23: the end of the transition is 2026-06-30 unless a joint dispatch extends it (`Option Date` parameter);
  the parallel period is one year after it (same calendar day, 29 Feb clamped).
* Art. 25 n.º 1: "10 dias após a sua publicação" read as publication date + 10.

## Findings
* none.

## Notes (not findings)
* Art. 2 contains two alíneas d) (the payment-service entity of the "anterior modelo" and the one "nos termos do
  artigo 20.º"); art. 23 n.º 1 and n.º 5 point to "alínea d) do artigo 2.º" without saying which. Both describe the
  payment-service entity; looks like an amendment artefact.
* Art. 2 i) defines habitual residence as 183 days "em cada ano civil", while g) i) asks for six months. Someone who
  moved on 2025-09-01 has six months on 2026-03-01 but fewer than 183 days in either calendar year
  (`six_months_without_183_days_in_either_year`). Read as a description of the habit, so not a finding.
* Art. 2 f) ii) covers studies "fora das regiões autónomas" (also abroad), but art. 1 n.º 2 only covers national
  links, so only the national leg can carry the subsidy.
* Art. 1 n.º 2 does not cover air links within one region (e.g. between Azorean islands)
  (`intra_region_air_not_covered`); n.º 1 also speaks only of continent–regions and between the regions.
* Art. 5 n.º 9 forbids requiring a receipt "como condição de acesso e pagamento" and n.º 10 requires it within 30
  days after the attribution; read consistently (the receipt is a post-payment duty). n.º 10 states no sanction;
  failure is treated as a violation under art. 15 n.º 1 b) (reading).
* Art. 18: the dolo frame of «graves» for microempresas tops out at 2 000 €, the same as the dolo frame of «leves»
  for micro/small/medium enterprises (`grave_micro_dolo_max_eq_leve`); graves are never below leves
  (`grave_dominates_leve`).
* Art. 25 n.º 2 makes art. 2 g) retroactive to 2024-11-01, before publication (`art25_g_retroactive`).
* Art. 23 n.º 1 ties the transition to the platform's full operation and n.º 3 to a date; the date is used here,
  with n.º 4 covering functionalities still missing.
* Left out: art. 9 (triaged: optional credit mechanism, organisational); art. 5 n.º 3, 5 and art. 15 n.º 2, art. 22
  n.º 3, 4 (procedure, no decidable condition beyond what is encoded).
-/

namespace Law.Acts.DL_37_A_2025.P007

open Law

/-! ## Art. 1 — scope: routes and itineraries -/

inductive Region | azores | madeira | mainland | abroad
  deriving DecidableEq, Repr

def Region.isRA : Region → Bool
  | .azores | .madeira => true
  | _ => false

inductive Mode | air | sea
  deriving DecidableEq, Repr

structure Leg where
  origin : Region
  dest : Region
  mode : Mode
  /-- scheduled departure, minutes since an epoch -/
  dep : Nat
  /-- scheduled arrival, minutes since an epoch -/
  arr : Nat
  /-- ticket number (identifier) -/
  ticket : Nat
  deriving Repr

/-- Source: DL 37-A/2025 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Covered final origin/destination pairs:
RAA–RAM either way, or one region and the continent either way. -/
def odCovered (o d : Region) : Bool :=
  (o == .azores && d == .madeira) || (o == .madeira && d == .azores) ||
  (o.isRA && d == .mainland) || (o == .mainland && d.isRA)

/-- Source: DL 37-A/2025 [decreto] art. 1 n.º 3 (vigor 1900-01-01). A sea leg must be interisland (within one
region); the air legs must be national links. -/
def legAdmissible (l : Leg) : Bool :=
  match l.mode with
  | .sea => l.origin == l.dest && l.origin.isRA
  | .air => l.origin != .abroad && l.dest != .abroad && l.origin != l.dest

/-- Maximum layover, minutes (24 h). -/
def maxLayoverMin : Nat := 24 * 60

/-- Source: DL 37-A/2025 [decreto] art. 1 n.º 4 e n.º 5 (vigor 1900-01-01). Each connection: same point, layover
(scheduled departure − scheduled arrival) at most 24 h, and same ticket unless the connection point is in a region. -/
def connectionsOk : List Leg → Bool
  | a :: b :: rest =>
      a.dest == b.origin && a.arr ≤ b.dep && b.dep - a.arr ≤ maxLayoverMin &&
      (a.ticket == b.ticket || a.dest.isRA) && connectionsOk (b :: rest)
  | _ => true

/-- Source: DL 37-A/2025 [decreto] art. 1 n.º 2, n.º 3, n.º 4 e n.º 5 (vigor 1900-01-01). An itinerary is covered by
the SSM: covered endpoints, admissible legs, at least one air leg, and valid connections. -/
def itineraryCovered (it : List Leg) : Bool :=
  match it.head?, it.getLast? with
  | some f, some l =>
      odCovered f.origin l.dest && it.all legAdmissible && it.any (·.mode == .air) && connectionsOk it
  | _, _ => false

theorem intra_region_air_not_covered (r : Region) : odCovered r r = false := by
  cases r <;> decide

/-- Azores → Lisbon → Madeira. -/
def viaLisbon (t1 t2 : Nat) (layover : Nat) : List Leg :=
  [⟨.azores, .mainland, .air, 0, 120, t1⟩, ⟨.mainland, .madeira, .air, 120 + layover, 220 + layover, t2⟩]

/-- Separate tickets through the continent are not covered, although the same trip on one ticket is. -/
theorem separate_tickets_via_mainland :
    itineraryCovered (viaLisbon 1 1 600) = true ∧ itineraryCovered (viaLisbon 1 2 600) = false := by
  decide

/-- The 24 h limit is inclusive: exactly 24 h passes, one minute more fails. -/
theorem layover_cliff :
    itineraryCovered (viaLisbon 1 1 1440) = true ∧ itineraryCovered (viaLisbon 1 1 1441) = false := by
  decide

/-- A sea leg alone (Pico → Faial) is not covered. -/
theorem sea_leg_alone_not_covered :
    itineraryCovered [⟨.azores, .azores, .sea, 0, 30, 1⟩] = false := by decide

/-! ## Art. 2 — eligible cost and beneficiaries -/

structure TicketPrice where
  economy : Bool
  airFare : Cents
  seaFareAndTaxes : Cents
  airportTaxes : Cents
  fuelCharge : Cents
  issueFee : Cents
  legalCharges : Cents
  /-- optional products and services (ii)–viii) and optional hold baggage) -/
  optionalExtras : Cents

/-- Source: DL 37-A/2025 [decreto] art. 2 b) (vigor 2026-01-07). Eligible cost: sum of the fare, sea fare and its
taxes, airport taxes, fuel charge, issue fee and legal charges, excluding optional extras; nothing outside economy. -/
def eligibleCost (p : TicketPrice) : Option Cents :=
  if p.economy then
    some (p.airFare + p.seaFareAndTaxes + p.airportTaxes + p.fuelCharge + p.issueFee + p.legalCharges)
  else none

theorem extras_do_not_count (p : TicketPrice) (x : Cents) :
    eligibleCost { p with optionalExtras := x } = eligibleCost p := rfl

/-- Six months later, day clamped to the end of the month. -/
def sixMonthsAfter (t : Date) : Date :=
  let (y, m) := if t.m + 6 > 12 then (t.y + 1, t.m - 6) else (t.y, t.m + 6)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 37-A/2025 [decreto] art. 2 i) (vigor 2026-01-07). Habitual residence: at least 183 days per calendar year. -/
def habitualResidence (daysPerYear : Nat) : Bool := 183 ≤ daysPerYear

structure Person where
  daysPerYearInRA : Nat
  fiscalDomicileRA : Bool
  residenceStart : Date
  /-- member of the IRS household (art. 13 CIRS) of a person meeting g) i) -/
  householdOfResident : Bool
  -- h)
  regionalGovService : Bool
  publicWorkerDeployedToRA : Bool
  eeaWorkerOrManagerInRA : Bool
  age : Nat
  parentHabitualResidentInRA : Bool
  -- f)
  enrolled : Bool
  studiesInRA : Bool
  lastResidenceOutsideRA : Bool

/-- Source: DL 37-A/2025 [decreto] art. 2 g) (vigor 2026-01-07). Resident on the travel date: habitual residence and
fiscal domicile in a region, and six months' residence (i) or household of such a resident (ii). -/
def isResident (p : Person) (travel : Date) : Bool :=
  habitualResidence p.daysPerYearInRA && p.fiscalDomicileRA &&
  (decide (sixMonthsAfter p.residenceStart ≤ travel) || p.householdOfResident)

/-- Source: DL 37-A/2025 [decreto] art. 2 h) (vigor 2026-01-07). «Residentes equiparados»: regional government
service, deployed public workers, EEA/agreement nationals working or managing in a region, minors without fiscal
residence in the regions with a parent habitually resident there. -/
def isEquiparado (p : Person) : Bool :=
  p.regionalGovService || p.publicWorkerDeployedToRA || p.eeaWorkerOrManagerInRA ||
  (p.age < 18 && !p.fiscalDomicileRA && p.parentHabitualResidentInRA)

/-- Source: DL 37-A/2025 [decreto] art. 2 f) (vigor 2026-01-07). Students: studying in a region with last residence
outside it (i), or studying outside the regions with fiscal domicile in one (ii). -/
def isStudent (p : Person) : Bool :=
  p.enrolled && ((p.studiesInRA && p.lastResidenceOutsideRA) || (!p.studiesInRA && p.fiscalDomicileRA))

/-- Source: DL 37-A/2025 [decreto] art. 1 n.º 1 (vigor 1900-01-01). Beneficiaries: residents, equiparados, students. -/
def isBeneficiary (p : Person) (travel : Date) : Bool :=
  isResident p travel || isEquiparado p || isStudent p

/-- Six months reached on 2026-03-01 by someone who moved on 2025-09-01, with fewer than 183 days in 2025
(122) and in 2026 (59). -/
theorem six_months_without_183_days_in_either_year :
    sixMonthsAfter ⟨2025, 9, 1⟩ = ⟨2026, 3, 1⟩ ∧
    (Date.toDays ⟨2026, 1, 1⟩ - Date.toDays ⟨2025, 9, 1⟩) < 183 ∧
    (Date.toDays ⟨2026, 3, 1⟩ - Date.toDays ⟨2026, 1, 1⟩) < 183 := by decide +kernel

/-! ## Art. 5 — submission and payment -/

inductive Submitter
  | beneficiary
  | intermediary (expressAuthorisation : Bool)
  /-- the entity for which the beneficiary travels, or an intermediary on behalf of its clients -/
  | travelEntity (invoiceInEntityNameWithBeneficiaryId : Bool)

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 1 e n.º 8 (vigor 2026-06-06). Who may submit the request. -/
def submitterOk : Submitter → Bool
  | .beneficiary => true
  | .intermediary a => a
  | .travelEntity i => i

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 2 (vigor 2026-06-06). Window: from the ticket issue day to 90 days
after the flight (the return flight for a round trip). -/
def submissionInWindow (issue lastFlight request : Date) : Bool :=
  decide (issue ≤ request) && decide (request ≤ lastFlight.addDays 90)

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 10 (vigor 2026-06-06). Deadline for the receipt: 30 days after the attribution. -/
def receiptDeadline (attribution : Date) : Date := attribution.addDays 30

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 9 (vigor 2026-06-06). Documents required at submission: the invoice
(or equivalent) suffices; a receipt cannot be required. `taxRegular` is ignored (n.º 6). -/
def submissionDocsOk (hasInvoiceOrEquivalent _hasReceipt _taxRegular : Bool) : Bool := hasInvoiceOrEquivalent

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 1, n.º 2, n.º 6 e n.º 9 (vigor 2026-06-06). A request is admissible. -/
def requestAdmissible (s : Submitter) (issue lastFlight request : Date)
    (invoice receipt taxRegular : Bool) : Bool :=
  submitterOk s && submissionInWindow issue lastFlight request && submissionDocsOk invoice receipt taxRegular

theorem request_independent_of_tax_and_receipt (s : Submitter) (i f r : Date) (inv a b c d : Bool) :
    requestAdmissible s i f r inv a b = requestAdmissible s i f r inv c d := rfl

inductive CancellationChoice | reroute | refund
  deriving DecidableEq

/-- Source: DL 37-A/2025 [decreto] art. 5 n.º 4 (vigor 2026-06-06). After a carrier cancellation, the subsidy must
be returned only if the passenger opts for the refund. -/
def mustReturnAfterCancellation : CancellationChoice → Bool
  | .reroute => false
  | .refund => true

/-! ## Art. 12, 14, 22 — reporting and review -/

/-- Last day of quarter `q` (1–4) of year `y`. -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩ | 2 => ⟨y, 6, 30⟩ | 3 => ⟨y, 9, 30⟩ | _ => ⟨y, 12, 31⟩

/-- Source: DL 37-A/2025 [decreto] art. 12 (vigor 1900-01-01). Report to the IGF within the 30 days after each quarter. -/
def igfReportDeadline (y q : Nat) : Date := (quarterEnd y q).addDays 30

theorem q4_report_due_jan_30 : igfReportDeadline 2025 4 = ⟨2026, 1, 30⟩ := by decide +kernel

/-- Source: DL 37-A/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Carriers notify ANAC/AMT of a change at least
24 hours before it takes effect (hours since an epoch). -/
def changeNoticeTimely (noticeHour effectHour : Nat) : Bool := noticeHour + 24 ≤ effectHour

/-- Source: DL 37-A/2025 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The evaluation for year `y` is made in its
first three months. -/
def evaluationTimely (y : Nat) (evalDate : Date) : Bool := evalDate.y == y && evalDate.m ≤ 3

/-- Source: DL 37-A/2025 [decreto] art. 22 n.º 1 e n.º 2 (vigor 1900-01-01). The yearly review whose value applies
on a date: values apply from the start of April. -/
def reviewYearApplicable (d : Date) : Nat := if 4 ≤ d.m then d.y else d.y - 1

theorem timely_evaluation_precedes_application (y : Nat) (e d : Date)
    (he : evaluationTimely y e = true) (hd : reviewYearApplicable d = y) (hed : e.d ≤ 31) (hy : 1 ≤ d.y) :
    e < d := by
  simp [evaluationTimely, reviewYearApplicable] at he hd
  show e.y * 10000 + e.m * 100 + e.d < d.y * 10000 + d.m * 100 + d.d
  obtain ⟨rfl, hem⟩ := he
  split at hd <;> omega

/-! ## Art. 15 — return of the subsidy -/

structure ReturnGrounds where
  forgery : Bool
  violation : Bool
  tripNotMade : Bool
  /-- irregular tax / social-security situation: never a ground (n.º 5) -/
  taxIrregular : Bool

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 1 e n.º 5 (vigor 2026-06-06). The subsidy must be returned on forgery,
violation of the decree-law or trip not made; tax irregularity is not a ground. -/
def mustReturn (g : ReturnGrounds) : Bool := g.forgery || g.violation || g.tripNotMade

theorem tax_irregularity_never_triggers_return (g : ReturnGrounds) :
    mustReturn { g with taxIrregular := true } = mustReturn { g with taxIrregular := false } := rfl

inductive Obligor | beneficiary | intermediary
  deriving DecidableEq

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 6 (vigor 2026-06-06). Who must return: the authorised intermediary
when it filed the request and received the payment, otherwise the beneficiary. -/
def returnObligor (filedByIntermediary paidToIntermediary : Bool) : Obligor :=
  if filedByIntermediary && paidToIntermediary then .intermediary else .beneficiary

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 3 (vigor 2026-06-06). Deadline to regularise: 30 days after notification. -/
def regularisationDeadline (notified : Date) : Date := notified.addDays 30

inductive DefaultStatus | none | pending | definitive
  deriving DecidableEq, Repr

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 3 e n.º 4 (vigor 2026-06-06). Status of an unpaid return on a date:
pending within the 30 days, definitive (AT coercive collection) afterwards. -/
def defaultStatus (owes regularised : Bool) (notified today : Date) : DefaultStatus :=
  if !owes || regularised then .none
  else if today ≤ regularisationDeadline notified then .pending else .definitive

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 3 (vigor 2026-06-06). Barred from SSM (future trips and trips
already made) while a due return is not regularised. -/
def barredFromSSM (owes regularised : Bool) : Bool := owes && !regularised

/-- Source: DL 37-A/2025 [decreto] art. 15 n.º 4 (vigor 2026-06-06). AT promotes coercive collection only once the
default is definitive. -/
def coerciveCollection (owes regularised : Bool) (notified today : Date) : Bool :=
  defaultStatus owes regularised notified today == .definitive

theorem collection_implies_barred (o r : Bool) (n t : Date) (h : coerciveCollection o r n t = true) :
    barredFromSSM o r = true := by
  cases o <;> cases r <;> simp_all [coerciveCollection, defaultStatus, barredFromSSM]

/-! ## Art. 18 — coimas -/

inductive Severity | leve | grave
  deriving DecidableEq, Repr
inductive Agent | singular | micro | small | medium | large
  deriving DecidableEq, Repr
inductive Culpa | negligence | dolo
  deriving DecidableEq, Repr

/-- Source: DL 37-A/2025 [decreto] art. 18 n.º 1 e n.º 2 (vigor 1900-01-01). Coima frame (min, max) in cents. -/
def coimaFrame : Severity → Agent → Culpa → Cents × Cents
  | .leve, .singular, .negligence => (15000, 30000)
  | .leve, .singular, .dolo => (30000, 100000)
  | .leve, .large, .negligence => (50000, 150000)
  | .leve, .large, .dolo => (100000, 300000)
  | .leve, _, .negligence => (35000, 70000)
  | .leve, _, .dolo => (50000, 200000)
  | .grave, .singular, .negligence => (25000, 50000)
  | .grave, .singular, .dolo => (50000, 150000)
  | .grave, .micro, .negligence => (40000, 100000)
  | .grave, .micro, .dolo => (80000, 200000)
  | .grave, .small, .negligence => (100000, 200000)
  | .grave, .small, .dolo => (250000, 400000)
  | .grave, .medium, .negligence => (150000, 250000)
  | .grave, .medium, .dolo => (300000, 500000)
  | .grave, .large, .negligence => (200000, 500000)
  | .grave, .large, .dolo => (500000, 1000000)

def coimaInFrame (s : Severity) (a : Agent) (c : Culpa) (x : Cents) : Bool :=
  decide ((coimaFrame s a c).1 ≤ x) && decide (x ≤ (coimaFrame s a c).2)

theorem frames_nonempty (s : Severity) (a : Agent) (c : Culpa) :
    (coimaFrame s a c).1 < (coimaFrame s a c).2 := by
  cases s <;> cases a <;> cases c <;> decide

theorem grave_dominates_leve (a : Agent) (c : Culpa) :
    (coimaFrame .leve a c).1 ≤ (coimaFrame .grave a c).1 ∧
    (coimaFrame .leve a c).2 ≤ (coimaFrame .grave a c).2 := by
  cases a <;> cases c <;> decide

theorem dolo_dominates_negligence (s : Severity) (a : Agent) :
    (coimaFrame s a .negligence).1 < (coimaFrame s a .dolo).1 ∧
    (coimaFrame s a .negligence).2 < (coimaFrame s a .dolo).2 := by
  cases s <;> cases a <;> decide

def Agent.rank : Agent → Nat
  | .singular => 0 | .micro => 1 | .small => 2 | .medium => 3 | .large => 4

/-- Frames never decrease with the size of the agent. -/
theorem frames_monotone_in_size (s : Severity) (c : Culpa) (a b : Agent) (h : a.rank ≤ b.rank) :
    (coimaFrame s a c).1 ≤ (coimaFrame s b c).1 ∧ (coimaFrame s a c).2 ≤ (coimaFrame s b c).2 := by
  cases s <;> cases c <;> cases a <;> cases b <;> simp_all [Agent.rank] <;> decide

theorem grave_micro_dolo_max_eq_leve :
    (coimaFrame .grave .micro .dolo).2 = (coimaFrame .leve .micro .dolo).2 := rfl

/-! ## Art. 23 — transitional regime -/

inductive Channel | transitional | parallel | platformOnly
  deriving DecidableEq, Repr

/-- Source: DL 37-A/2025 [decreto] art. 23 n.º 3 (vigor 2026-06-06). End of the transition: 30 June 2026 unless
extended by joint dispatch. -/
def transitionEnd (extension : Option Date) : Date := extension.getD ⟨2026, 6, 30⟩

def addOneYear (t : Date) : Date := ⟨t.y + 1, t.m, min t.d (Date.daysInMonth (t.y + 1) t.m)⟩

/-- Source: DL 37-A/2025 [decreto] art. 23 n.º 1, n.º 3 e n.º 5 (vigor 2026-06-06). Processing regime on a date:
payment-service entity as managing entity during the transition; then, for one more year, platform and that entity
in parallel at the beneficiary's option; then the platform. -/
def channelOn (extension : Option Date) (d : Date) : Channel :=
  let e := transitionEnd extension
  if d ≤ e then .transitional else if d ≤ addOneYear e then .parallel else .platformOnly

theorem channels_without_extension :
    channelOn none ⟨2026, 6, 30⟩ = .transitional ∧ channelOn none ⟨2026, 12, 15⟩ = .parallel ∧
    channelOn none ⟨2027, 6, 30⟩ = .parallel ∧ channelOn none ⟨2027, 7, 1⟩ = .platformOnly := by decide

/-! ## Art. 25 — entry into force -/

def publication : Date := ⟨2025, 3, 24⟩

/-- Source: DL 37-A/2025 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Entry into force 10 days after publication. -/
def entryIntoForce : Date := publication.addDays 10

/-- Source: DL 37-A/2025 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Art. 2 g) produces effects from 1 November 2024. -/
def art2gEffectiveFrom : Date := ⟨2024, 11, 1⟩

/-- Source: DL 37-A/2025 [decreto] art. 25 n.º 1 e n.º 2 (vigor 1900-01-01). Is a given provision effective on a date. -/
def effectiveOn (isArt2g : Bool) (d : Date) : Bool :=
  if isArt2g then decide (art2gEffectiveFrom ≤ d) else decide (entryIntoForce ≤ d)

theorem art25_g_retroactive :
    entryIntoForce = ⟨2025, 4, 3⟩ ∧ art2gEffectiveFrom < publication := by decide +kernel

end Law.Acts.DL_37_A_2025.P007
