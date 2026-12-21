import Law.Common

/-!
# Varios 2008: DL 45/2015 (federation names), DL 83/2015 (Douro waterway to APDL), DL 37/2016 (TESV lifeboat
career), DL 36/2018 (power supply to precarious housing), DL 113/2019 (protection of animals at slaughter) and
DL 174-B/2019 (CP / EMEF merger)

## Articles formalized
* DL 45/2015 art. 11 (coima split 60/15/15/5/5), art. 13 (90-day cure period, then remedies of federation / IPDJ).
* DL 83/2015 art. 3 (six-month identification deadline; presumption of public domain, n.º 6), art. 6 (14 seats;
  ordinary yearly meeting; extraordinary meeting on the president's initiative or at the request of a majority),
  art. 7 (60-day deadline for the cedência operation; the n.º 2 criteria are judgment inputs), art. 10 (one year),
  art. 12 (180 days).
* DL 37/2016 art. 7 (admission requirements, age 18-35 at the end of the application period, preferences),
  art. 8 (180-day probation, three-year minimum stay, earlier exit only on request with indemnity), art. 9
  (promotion: ten years in the category, «adequado», promotion course), art. 10 (final grade = mean of course and
  curricular grades; two unjustified withdrawals/exclusions bar a new course for three years), art. 24
  (remuneração mensal efetiva = base + 14,5 % of base + 31,04 EUR; repositioning rules n.º 1-3), art. 25 (90 days).
* DL 36/2018 art. 5 n.º 4 (communication to the ORD once 30 days have passed), art. 6 (ORD answers within 30
  days), art. 8 (request contents, adult beneficiaries, <= 6,9 kVA per dwelling or shared delivery points, costs on
  the residents), art. 9 (one-year provisional connection, renewable; causes of cessation), art. 12 (adult holder,
  <= 6,9 kVA, 60 days, holder change only at the municipality's request), art. 19 (eight-year sunset).
* DL 113/2019 art. 7 (coima frames by type of agent, halved for attempt / negligence; slaughter-volume threshold of
  al. e)), art. 8 (accessory sanctions, b)-f) at most two years from the final decision), art. 10 (split 10/30/60),
  art. 13 (adaptation deadline 2019-12-08).
* DL 174-B/2019 art. 7 (creditor opposition: prior credit, request at least 15 days before publication left
  unanswered, 30 days; bondholders 60 days; opposition does not suspend the merger; preference of the credit).

## Modelling choices and readings
* Dates are `Law.Date`; entry-into-force and publication dates are parameters (not stated in the batch articles).
  «N dias» counts calendar days with `Date.addDays`; months and years use local `addMonths` / `addYears` that keep
  the day of the month and clamp it to the month's length (29 Feb + 1 year -> 28 Feb). A deadline «no prazo de N»
  is met by an act on or before `start + N`.
* Money in cents, rates in milli-percent (`Law.Common`). The remuneração mensal efetiva of DL 37/2016 art. 24 n.º 4
  is kept exact in units of 10^-5 cent (no rounding: the text gives none).
* Power in tenths of kVA (6,9 kVA = 69).
* DL 37/2016 art. 7 n.º 1 b): «máxima de 35 anos completos» read as completed age <= 35 at the end of the
  application period. The preferences of n.º 2 are given no order among themselves (the text gives none); al. e)
  «Ter menor idade» is a comparison between candidates.
* DL 37/2016 art. 10 n.º 4: the three years run from the second withdrawal / exclusion; only unjustified ones or
  ones imputable to the candidate count.
* DL 45/2015 art. 13 n.º 2: remedies are available once the 90 days have run out («Decorrido o prazo») and the
  entity, without UPD status, is still in breach (judgment input).
* DL 36/2018 art. 9: renewals by the municipality are counted; the text sets no limit on their number.

## Notes (not findings)
* DL 174-B/2019 art. 7 n.º 1 requires the creditor's request at least 15 days before the publication of the very
  decree-law that triggers the opposition right; it is encoded literally.
* DL 36/2018 art. 19 (eight-year sunset) does not say what happens to connections still running at that date.
* DL 113/2019 art. 13 is a spent deadline (2019-12-08) but is encoded because art. 7 sanctions transitional rules.
* DL 37/2016 art. 24 n.º 3 is a special case of n.º 2 (a created position below the first one); both are encoded
  as one outcome with a flag.

## Findings
* DL 113/2019 art. 7 n.º 1 i) punishes «O não cumprimento das normas transitórias previstas no
  artigo 14.º», but art. 14 is the «Norma revogatória»; the transitional rules are in art. 13
  («Disposições transitórias»), whose number no coima ground cites
  (`no_ground_cites_transitional_article`, `ground_i_cites_revocation_article`). Only the number is
  wrong: ground i) names the rules it punishes, and art. 14 itself speaks of the «disposições
  transitórias estabelecidas no artigo anterior», so breaching the duty of art. 13 (to keep
  complying with annexes B and D of DL 28/96 and to adapt the slaughterhouse) is punished under i).
  The DB records a rectification of art. 14, by the Declaração de Retificação 42/2019, and none of
  art. 7; it does not have the text of the declaração.

## Left out
Purely organisational content: DL 83/2015 art. 3 n.º 1-2, 4-5, 7 (transfer of assets, title for registration),
art. 6 n.º 2, 4, 6 (competences, unpaid members, observers); DL 37/2016 art. 7 n.º 3-5, art. 10 n.º 2-3, 5
(procedures fixed by portaria / despacho); DL 36/2018 art. 5 n.º 1-3, 5-6 (who identifies, content).
-/

namespace Law.Acts.Varios.P2008

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day and clamping to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (same day; 29 Feb clamps to 28 Feb). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- An act on `act` meets a deadline ending on `deadline` (inclusive). -/
def onTime (act deadline : Date) : Bool := decide (act ≤ deadline)

/-! ## Coima splits (DL 45/2015 art. 11, DL 113/2019 art. 10) -/

/-- Recipients of the coimas of DL 45/2015. -/
inductive Rec45 | estado | fiscalizadora | instrutora | ipdj | federacao
  deriving DecidableEq, Repr

/-- Source: DL 45/2015 [corpo] art. 11 (vigor 1900-01-01). Share of the coima product for each recipient, in
milli-percent: 60 % State, 15 % inspecting entity, 15 % instructing entity, 5 % IPDJ, 5 % the federation. -/
def share45 : Rec45 → Rate
  | .estado => 60000 | .fiscalizadora => 15000 | .instrutora => 15000 | .ipdj => 5000 | .federacao => 5000

theorem share45_total :
    share45 .estado + share45 .fiscalizadora + share45 .instrutora + share45 .ipdj + share45 .federacao
      = 100000 := by decide

/-- Recipients of the coimas of DL 113/2019. -/
inductive Rec113 | autuante | dgav | estado
  deriving DecidableEq, Repr

/-- Source: DL 113/2019 [corpo] art. 10 (vigor 1900-01-01). Share of the coima product: 10 % to the entity that
drew up the auto, 30 % to the DGAV, 60 % to the State. -/
def share113 : Rec113 → Rate
  | .autuante => 10000 | .dgav => 30000 | .estado => 60000

theorem share113_total : share113 .autuante + share113 .dgav + share113 .estado = 100000 := by decide

/-! ## DL 45/2015 art. 13 -/

/-- Source: DL 45/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). End of the 90-day period, counted from the moment
the entity without UPD status is in breach, to change its object, name or marks. -/
def cureDeadline (breachStart : Date) : Date := breachStart.addDays 90

/-- Source: DL 45/2015 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The interested federation or the IPDJ may go to
court, ask for loss of the name (RNPC) or act under the CPI once the 90 days have run out, against an entity
without UPD status that is still in breach. -/
def remediesAvailable (hasUPD stillInBreach : Bool) (breachStart today : Date) : Bool :=
  !hasUPD && stillInBreach && decide (cureDeadline breachStart < today)

theorem no_remedy_within_period (hasUPD b : Bool) (s t : Date) (h : t ≤ cureDeadline s) :
    remediesAvailable hasUPD b s t = false := by
  unfold remediesAvailable
  have : ¬ (cureDeadline s < t) := by
    unfold LE.le LT.lt Date.instLE Date.instLT at *; simp at *; omega
  simp [this]

/-! ## DL 83/2015 -/

/-- Source: DL 83/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The assets of n.º 1-2 are identified by despacho
within six months of the entry into force. -/
def identificationDeadline (entry : Date) : Date := addMonths entry 6

/-- Source: DL 83/2015 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Land inside the jurisdiction areas of art. 5
that is not municipal nor owned by another public or private entity is presumed to be State public domain
assigned to APDL. -/
def presumedPublicDomainAPDL (inJurisdiction municipal ownedByOther : Bool) : Bool :=
  inJurisdiction && !municipal && !ownedByOther

/-- Seats of the Conselho da Navegabilidade do Douro. -/
inductive Seat
  | apdlPresident | ccdrNorte | apa | dgrm | capitania | turismo | municipios | ren | edp | associacoes
  | concessionarios | operadores | maritimoTuristicas | pesca
  deriving DecidableEq, Repr

/-- Source: DL 83/2015 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Composition, al. a) to n). -/
def seats : List Seat :=
  [.apdlPresident, .ccdrNorte, .apa, .dgrm, .capitania, .turismo, .municipios, .ren, .edp, .associacoes,
   .concessionarios, .operadores, .maritimoTuristicas, .pesca]

theorem seats_count : seats.length = 14 := by decide

/-- Source: DL 83/2015 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Ordinary meetings: once a year. -/
def ordinaryMeetingsPerYear : Nat := 1

/-- Source: DL 83/2015 [decreto] art. 6 n.º 5 (vigor 1900-01-01). An extraordinary meeting is called by the
president on his own initiative or at the request of a majority of the members. -/
def extraordinaryMeeting (presidentInitiative : Bool) (requesters : Nat) : Bool :=
  presidentInitiative || decide (2 * requesters > seats.length)

theorem eight_requesters_suffice : extraordinaryMeeting false 8 = true := by decide
theorem seven_requesters_do_not : extraordinaryMeeting false 7 = false := by decide

/-- Source: DL 83/2015 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The APDL board carries out the cedência operation
of n.º 2 within 60 days of the entry into force. -/
def cedenciaDeadline (entry : Date) : Date := entry.addDays 60

/-- Source: DL 83/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). An IPTM worker may work at APDL only under a
public-interest cedência agreement (LTFP art. 241); economic viability, APDL's balance and staff needs are weighed
(judgment inputs). -/
def cedenciaPossible (agreement weighedFavourably : Bool) : Bool := agreement && weighedFavourably

/-- Source: DL 83/2015 [decreto] art. 10 (vigor 1900-01-01). Despacho approving the valuation within one year of the
entry into force. -/
def valuationDeadline (entry : Date) : Date := addYears entry 1

/-- Source: DL 83/2015 [decreto] art. 12 (vigor 1900-01-01). APDL reorganises the integrated IPTM services within
180 days of the entry into force. -/
def reorganisationDeadline (entry : Date) : Date := entry.addDays 180

/-! ## DL 37/2016 (TESV career) -/

/-- A candidate for admission to the TESV career. -/
structure Candidate where
  portuguese : Bool
  nationalityDispensed : Bool
  speaksPortuguese : Bool
  ageAtDeadline : Nat          -- completed years at the end of the application period
  grade12 : Bool
  notInhibited : Bool
  fit : Bool                   -- robustez física e perfil psíquico (judgment)
  vaccinated : Bool
  deriving Repr

/-- Source: DL 37/2016 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Cumulative admission requirements: nationality
(or dispensation with command of Portuguese), age 18 to 35 completed years at the end of the application period,
12.º ano, no inhibition, fitness, compulsory vaccinations. -/
def eligible (c : Candidate) : Bool :=
  (c.portuguese || (c.nationalityDispensed && c.speaksPortuguese)) &&
  decide (18 ≤ c.ageAtDeadline) && decide (c.ageAtDeadline ≤ 35) &&
  c.grade12 && c.notInhibited && c.fit && c.vaccinated

theorem age_window (c : Candidate) (h : eligible c = true) : 18 ≤ c.ageAtDeadline ∧ c.ageAtDeadline ≤ 35 := by
  unfold eligible at h; simp at h; omega

/-- Preference criteria of a candidate. -/
structure Preferences where
  militaryService : Bool
  lifeguard : Bool
  maritimeQualification : Bool
  english : Bool
  deriving Repr

/-- Source: DL 37/2016 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Number of the flag preferences a) to d) held; the
text gives no order among them. -/
def preferenceCount (p : Preferences) : Nat :=
  [p.militaryService, p.lifeguard, p.maritimeQualification, p.english].countP id

/-- Source: DL 37/2016 [decreto] art. 7 n.º 2 e) (vigor 1900-01-01). Preference for the younger candidate. -/
def youngerPreferred (a b : Candidate) : Bool := decide (a.ageAtDeadline < b.ageAtDeadline)

/-- Source: DL 37/2016 [decreto] art. 8 n.º 3 (vigor 1900-01-01). End of the 180-day probation period. -/
def probationEnd (entry : Date) : Date := entry.addDays 180

/-- Source: DL 37/2016 [decreto] art. 8 n.º 4 (vigor 1900-01-01). After entry a TESV must stay three years; an
earlier exit needs the worker's request and the indemnity fixed by despacho of the AAMN. -/
def mayLeave (entry today : Date) (requested indemnityFixed : Bool) : Bool :=
  decide (addYears entry 3 ≤ today) || (requested && indemnityFixed)

/-- Categories of the TESV career. -/
inductive Category | marinheiro | sotaPatrao | patrao
  deriving DecidableEq, Repr

/-- Source: DL 37/2016 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Eligibility for the next category: ten years in
the category below, «adequado» appraisal, success in the promotion course. -/
def promotable (from_ : Category) (yearsInCategory : Nat) (adequado coursePassed : Bool) : Option Category :=
  match from_ with
  | .marinheiro => if 10 ≤ yearsInCategory && adequado && coursePassed then some .sotaPatrao else none
  | .sotaPatrao => if 10 ≤ yearsInCategory && adequado && coursePassed then some .patrao else none
  | .patrao => none

theorem promotion_needs_ten_years (c c' : Category) (y : Nat) (a p : Bool)
    (h : promotable c y a p = some c') : 10 ≤ y := by
  cases c <;> simp [promotable] at h <;> omega

/-- Source: DL 37/2016 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Final grade = arithmetic mean of the course grade
and the curricular appraisal; kept as the sum (twice the mean) to avoid rounding, which ranks identically. -/
def finalGradeTimesTwo (course curricular : Nat) : Nat := course + curricular

/-- Source: DL 37/2016 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Two unjustified (or imputable) withdrawals or
exclusions bar admission to a new promotion course for the three years after the second. -/
def barredFromCourse (countedWithdrawals : Nat) (secondWithdrawal today : Date) : Bool :=
  decide (2 ≤ countedWithdrawals) && decide (today < addYears secondWithdrawal 3)

/-- Source: DL 37/2016 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Remuneração mensal efetiva = base pay + the
supplement of 14,5 % of base pay plus 31,04 EUR; exact, in units of 10^-5 cent. -/
def effectivePay (base : Cents) : Int := base * 100000 + scaled base 14500 + 3104 * 100000

theorem effectivePay_gt_base (base : Cents) (h : 0 ≤ base) : effectivePay base > base * 100000 := by
  unfold effectivePay scaled; simp only [Cents] at *
  have : 0 ≤ base * 14500 := Int.mul_nonneg h (by decide)
  omega

/-- Outcome of the repositioning. -/
inductive Reposition
  | existing (idx : Nat)                 -- n.º 1: identical level
  | created (belowFirst : Bool)          -- n.º 2 (and n.º 3 when below the first position)
  deriving DecidableEq, Repr

/-- Source: DL 37/2016 [decreto] art. 24 n.º 1-3 (vigor 1900-01-01). Repositioning on transition: the position whose
level equals the effective pay; failing identity, an automatically created position at the effective pay, below the
first position when the effective pay is lower than it. `levels` lists the category's levels in cents. -/
def reposition (levels : List Cents) (base : Cents) : Reposition :=
  let pay := effectivePay base
  match levels.findIdx? (fun l => l * 100000 == pay) with
  | some i => .existing i
  | none =>
    match levels.head? with
    | some first => .created (decide (pay < first * 100000))
    | none => .created false

/-- Source: DL 37/2016 [decreto] art. 25 (vigor 1900-01-01). Regulation within 90 days of the entry into force. -/
def regulationDeadline (entry : Date) : Date := entry.addDays 90

/-! ## DL 36/2018 (precarious housing) -/

/-- Source: DL 36/2018 [corpo] art. 5 n.º 4 (vigor 2023-05-30). The câmara communicates the precarious-housing
cores to the ORD once 30 days have passed since the identification. -/
def earliestCommunication (identification : Date) : Date := identification.addDays 30

/-- Source: DL 36/2018 [corpo] art. 6 (vigor 1900-01-01). The ORD tells the municipality the necessary
infrastructure within 30 days of receiving the elements. -/
def ordAnswerDeadline (reception : Date) : Date := reception.addDays 30

/-- Source: DL 36/2018 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Maximum contracted power per dwelling: 6,9 kVA
(tenths of kVA). -/
def maxPowerTenthsKVA : Nat := 69

/-- A connection request (art. 8 n.º 2). -/
structure ConnRequest where
  dwellingsIdentified : Bool
  beneficiaryAges : List Nat
  technicianStatements : Bool
  durationStated : Bool
  deriving Repr

/-- Source: DL 36/2018 [corpo] art. 8 n.º 1-2 (vigor 1900-01-01). A request by the residents is complete with the
dwellings, their adult beneficiaries, the technicians' statements and the planned duration. -/
def requestComplete (r : ConnRequest) : Bool :=
  r.dwellingsIdentified && !r.beneficiaryAges.isEmpty && r.beneficiaryAges.all (· ≥ 18) &&
  r.technicianStatements && r.durationStated

/-- How the core is connected. -/
inductive ConnMode | perDwelling (powerTenths : Nat) | sharedDeliveryPoints
  deriving DecidableEq, Repr

/-- Source: DL 36/2018 [corpo] art. 8 n.º 3-4 (vigor 1900-01-01). One contract per dwelling at <= 6,9 kVA where
possible; shared delivery points only when the core's layout does not allow it, on a reasoned ORD proposal. -/
def connModeValid (layoutAllowsIndividual ordReasonedProposal : Bool) : ConnMode → Bool
  | .perDwelling p => layoutAllowsIndividual && decide (p ≤ maxPowerTenthsKVA)
  | .sharedDeliveryPoints => !layoutAllowsIndividual && ordReasonedProposal

/-- Source: DL 36/2018 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Connection costs fall on the requesting residents,
less any municipal support. -/
def residentsCost (cost municipalSupport : Cents) : Cents := max 0 (cost - municipalSupport)

/-- Causes ending a connection. -/
structure Cessation where
  vacated : Bool
  regularised : Bool
  rehoused : Bool
  ordReasonedBreach : Bool
  deriving Repr

/-- Source: DL 36/2018 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). A provisional connection lasts at most one year,
renewable by the municipality for equal periods, and ends earlier on vacancy, regularisation, rehousing or a reasoned
ORD decision for breach. -/
def connectionActive (start today : Date) (renewals : Nat) (c : Cessation) : Bool :=
  decide (start ≤ today) && decide (today < addYears start (1 + renewals)) &&
  !(c.vacated || c.regularised || c.rehoused || c.ordReasonedBreach)

/-- Source: DL 36/2018 [corpo] art. 12 n.º 1-2 (vigor 1900-01-01). The supply contract: an adult resident of the
dwelling with the last-resort supplier, power <= 6,9 kVA, within 60 days of the municipality's notice. -/
def supplyContractValid (holderAge powerTenths : Nat) (lastResortSupplier : Bool)
    (notice signed : Date) : Bool :=
  decide (18 ≤ holderAge) && decide (powerTenths ≤ maxPowerTenthsKVA) && lastResortSupplier &&
  onTime signed (notice.addDays 60)

/-- Source: DL 36/2018 [corpo] art. 12 n.º 4 (vigor 1900-01-01). The holder changes only at the municipality's
request. -/
def holderChangeAllowed (municipalityRequest : Bool) : Bool := municipalityRequest

/-- Source: DL 36/2018 [corpo] art. 19 (vigor 2023-05-30). The decree-law is in force for eight years from its entry
into force (a parameter). -/
def dl36InForce (entry today : Date) : Bool := decide (entry ≤ today) && decide (today < addYears entry 8)

/-! ## DL 113/2019 (slaughter) -/

/-- Type of agent. -/
inductive Agent | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 113/2019 [corpo] art. 7 n.º 1-2 (vigor 1900-01-01). Coima frame (min, max) in cents: 250-3 740 EUR
for natural persons, 500-44 890 EUR for legal persons; both limits halved for attempt or negligence. -/
def frame113 (a : Agent) (reduced : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match a with
    | .singular => (25000, 374000)
    | .coletiva => (50000, 4489000)
  if reduced then (lo / 2, hi / 2) else (lo, hi)

theorem frame113_halving_exact (a : Agent) :
    2 * (frame113 a true).1 = (frame113 a false).1 ∧ 2 * (frame113 a true).2 = (frame113 a false).2 := by
  cases a <;> decide

theorem frame113_nonempty (a : Agent) (r : Bool) : (frame113 a r).1 ≤ (frame113 a r).2 := by
  cases a <;> cases r <;> decide

/-- Source: DL 113/2019 [corpo] art. 7 n.º 1 e) (vigor 1900-01-01). Al. e) (Regulamento art. 17 n.º 1-5) applies to
slaughterhouses killing 1 000 or more livestock units of mammals or 150 000 or more birds or rabbits a year. -/
def largeSlaughterhouse (mammalUnits birdsRabbits : Nat) : Bool :=
  decide (1000 ≤ mammalUnits) || decide (150000 ≤ birdsRabbits)

/-- Grounds a) to i) of art. 7 n.º 1. -/
inductive Ground | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DL 113/2019 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Article of this decree-law cited by each ground
(g, h: art. 3; i: «normas transitórias previstas no artigo 14.º»); the others cite the Regulamento. -/
def citesOwnArticle : Ground → Option Nat
  | .g => some 3 | .h => some 3 | .i => some 14 | _ => none

def allGrounds : List Ground := [.a, .b, .c, .d, .e, .f, .g, .h, .i]

/-- Source: DL 113/2019 [corpo] art. 13 (vigor 1900-01-01). Number of the article holding the transitional rules. -/
def transitionalArticle : Nat := 13

/-- Source: DL 113/2019 [corpo] art. 14 (vigor 2019-08-20). Number of the revocation article (revokes DL 28/96
«sem prejuízo das disposições transitórias estabelecidas no artigo anterior»); it holds no transitional rule. -/
def revocationArticle : Nat := 14

/-- Finding: no ground cites art. 13, which holds the transitional rules, by its number. This is
about the number alone: ground i) punishes «normas transitórias», and those are the ones of
art. 13. -/
theorem no_ground_cites_transitional_article :
    ∀ gr ∈ allGrounds, citesOwnArticle gr ≠ some transitionalArticle := by decide

/-- Finding: ground i) cites art. 14, the revocation article, where it means art. 13. -/
theorem ground_i_cites_revocation_article : citesOwnArticle .i = some revocationArticle := rfl

/-- Accessory sanctions of art. 8 n.º 1. -/
inductive Accessory | perda | interdicao | subsidio | feiras | concursos | encerramento
  deriving DecidableEq, Repr

/-- Source: DL 113/2019 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Accessory sanctions b) to f) last at most two years
from the date the decision becomes final; a) (loss of goods) has no duration. -/
def accessoryEnd (s : Accessory) (final : Date) : Option Date :=
  match s with
  | .perda => none
  | _ => some (addYears final 2)

/-- Source: DL 113/2019 [corpo] art. 13 (vigor 1900-01-01). Slaughterhouses approved under DL 28/96 and benefiting
from Regulamento art. 29 must adapt layout, construction and equipment by 2019-12-08. -/
def adaptationDeadline : Date := ⟨2019, 12, 8⟩

def adaptedInTime (coveredByTransition : Bool) (adapted : Date) : Bool :=
  !coveredByTransition || onTime adapted adaptationDeadline

/-! ## DL 174-B/2019 art. 7 -/

/-- Source: DL 174-B/2019 [decreto] art. 7 n.º 1-2 (vigor 1900-01-01). A creditor may oppose the merger in court if
the credit predates the publication, payment or a guarantee was asked of CP or EMEF at least 15 days before the
publication and not met, the ground is prejudice, and the action is filed within 30 days of publication. -/
def creditorMayOppose (publication creditDate request filing : Date) (requestMet prejudice : Bool) : Bool :=
  decide (creditDate < publication) && decide (request.addDays 15 ≤ publication) && !requestMet &&
  prejudice && onTime filing (publication.addDays 30)

/-- Source: DL 174-B/2019 [decreto] art. 7 n.º 3 (vigor 1900-01-01). CP bondholders may oppose on the ground of
prejudice within 60 days of publication. -/
def bondholderMayOppose (publication filing : Date) (prejudice : Bool) : Bool :=
  prejudice && onTime filing (publication.addDays 60)

/-- Source: DL 174-B/2019 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Opposition never suspends the merger. -/
def mergerSuspended (_oppositionFiled : Bool) : Bool := false

/-- Source: DL 174-B/2019 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A credit recognised by the judgment ranks ahead
of credits of the same nature created after the merger. -/
def ranksAhead (recognisedByJudgment sameNature createdAfterMerger : Bool) : Bool :=
  recognisedByJudgment && sameNature && createdAfterMerger

end Law.Acts.Varios.P2008
