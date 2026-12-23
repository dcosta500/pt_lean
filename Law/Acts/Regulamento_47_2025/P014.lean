import Law.Common

/-!
# Regulamento 47/2025 (Moita: atribuição e gestão de habitação em regime de arrendamento apoiado), batch 014

## Articles formalized
* [decreto] 33: tenants' obligations; the permitted-absence rule of n.º 1 b) (6 months, or up to 2 years for the
  four listed reasons) and the semestral proof of n.º 2 c).
* [decreto] 36: works imputable to the tenant: municipal substitute works after the notified deadline, cost =
  budget + administrative cost, payment within 30 business days, then debt certificate / tax execution.
* [decreto] 46: when the Município is not obliged to repair (misuse, eviction proceedings, arrears above three
  months), and the n.º 4 exceptional take-over.
* [decreto] 51: admissible transmission of the tenancy title, the n.º 3 succession order, the 30-business-day proof
  deadline, and the co-titularity bar of n.º 7.
* [decreto] 53: transmission on death (eligible survivors, priority, other-house exclusion, 3-month communication).
* [decreto] 56: transfer at the tenant's request (grounds, refusals, two-year bar after refusing offers).
* [decreto] 57: transfer at municipal initiative (grounds, notice contents, >= 90 business days, no overcrowding,
  refusal / silence as eviction ground).
* [decreto] 63: renúncia (handing back; non-use: three attempts >= 2 weeks apart, 30-business-day notice, no
  utilities; cessation six months after the first attempt; 60 business days for goods).
* [decreto] 64: resolution grounds (the computable ones: arrears >= 3 months, non-use > 6 months subject to
  art. 33 n.º 1 b), stay of a non-member > 1 month; the rest as judgment inputs).
* [decreto] 65: resolution procedure (>= 90 business days to vacate, no lapse when the cause is cured, eviction,
  simultaneous execution, goods abandoned after 60 business days).
* [decreto] 67: administrative eviction (trigger, indemnity equal to the rent until possession, 60 business days).
* [decreto] 68: occupation without title (>= 5 business days to vacate, then immediate eviction).
* [decreto] 69: two-year bar on access to supported housing.
* [decreto] 79: entry into force five days after publication (DR 2025-01-09), i.e. 2025-01-14.

## Modelling choices and readings
* Periods in months are computed on calendar dates with `addMonths` (same day k months later, clamped to the last
  day of the month). "superior a N meses" is strict: the end date is after `addMonths start N`.
* Periods in business days ("dias úteis") are taken as already-counted naturals (the holiday
  calendar is outside the text). Art. 72: «À contagem dos prazos previstos no presente Regulamento
  são aplicáveis as regras constantes do artigo 87.º do Código do Procedimento Administrativo»,
  which leaves out Saturdays, Sundays and holidays. Calendar-day spans (two weeks between
  attempts) use `Date.toDays`.
* Art. 46 n.º 2 «rendas ou dívidas em atraso de valor superior a três meses» is read as an amount: arrears above
  three times the monthly rent. Art. 64 a) «mora ... por período igual ou superior a três meses» is a duration.
* Judgment facts ("fundamentada", "gravidade", "adequada", "situação sociofamiliar") are `Bool` inputs.
* Art. 69 does not say from when the two years run; the start date is an input (`barStart`).
* Facts from Lei 81/2014 (arts. 24, 26, 35) were read from the DB in this session and are defined locally.

## Findings
None.

## Notes (not findings)
* `renuncia_despite_permitted_absence`, `art64b_excuses_same_absence`: art. 33 n.º 1 b) lets the
  household be absent up to two years for the four listed reasons (e.g. «Detenção em estabelecimento
  prisional»), and art. 64 b) keeps that exception for resolution («sem prejuízo disposto na alínea
  b) do n.º 1 do artigo 33.º»). Art. 63 n.º 3 copies Lei 81/2014 art. 26 n.º 2 but drops its opening
  «Sem prejuízo do disposto na alínea b) do artigo 24.º», so on its own words a lawful 10-month
  prison absence meets every non-use condition of the renúncia. This is not a finding: Lei 81/2014,
  of higher rank, excepts the permitted absences (arts. 24 n.º 2 and 26 n.º 2), and art. 63 n.º 1 b)
  refers to that regime («nos termos previstos no n.º 1 do artigo 26.º da Lei n.º 81/2014»). Only
  the exception is missing from the text of the regulation.
* At exactly three months of arrears worth exactly three rents, art. 64 a) gives a resolution ground but art. 46
  n.º 2 does not yet free the Município from repairs (`three_months_resolution_but_repairs_due`). Different
  consequences, not a contradiction.
* Art. 33 n.º 1 b) ii) drops Lei 81/2014 art. 24 n.º 2 b) «em ambos os casos por tempo determinado».
* Art. 63 n.ºs 3 b) and 2/5 use 30 / 60 "dias úteis" where Lei 81/2014 art. 26 uses 30 / 60 days; art. 68 n.º 4
  gives >= 5 business days where Lei 81/2014 art. 35 n.º 2 requires >= 3 (`art68_respects_lei_floor`). More
  protective, compatible.
* Art. 51 n.º 3 a) requires a união de facto of more than one year; art. 53 n.º 1 b) more than two years
  (transmission on death). Different contexts.
* Art. 51 n.º 2 c) (absence > 1 year) can apply to an absence that art. 33 n.º 1 b) permits (up to 2 years);
  transmission there is discretionary («poderá autorizar-se»).
* Art. 36 n.º 1 cites «números 1 e 2 do artigo anterior» and art. 40 n.º 5 (not in this batch): the trigger is
  an input.

## Left out
The non-computable obligations of art. 33 (conservation, prudent use, etc.), CPA notification forms
(art. 57 n.º 6 a), 65 n.º 2, 67 n.º 3), competence rules (51 n.º 1 decision-maker, 65 n.º 1, 67 n.º 2, 68 n.º 2-3).
-/

namespace Law.Acts.Regulamento_47_2025.P014

open Law

/-- Calendar helper: same day `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `b` is more than `k` months after `a`. -/
def exceedsMonths (a b : Date) (k : Nat) : Bool := decide ((addMonths a k).key < b.key)

/-! ## Art. 33 — tenants' obligations -/

/-- Source: Regulamento 47/2025 [decreto] art. 33 n.º 1 b) (vigor 1900-01-01). The four reasons for which the
absence may last up to two years. -/
inductive AbsenceReason
  | none
  | disease            -- i) doença regressiva e incapacitante
  | workAbroad         -- ii) trabalho no estrangeiro / comissão de serviço
  | prison             -- iii) detenção em estabelecimento prisional
  | disabilityCare     -- iv) apoio continuado a pessoa com incapacidade >= 60 %
  deriving DecidableEq, Repr

/-- Source: Regulamento 47/2025 [decreto] art. 33 n.º 1 b) iv) (vigor 1900-01-01). The cared-for person must have
an incapacity of at least 60 %; `incapacityPct` is that degree. -/
def reasonQualifies (r : AbsenceReason) (incapacityPct : Nat) : Bool :=
  match r with
  | .none => false
  | .disabilityCare => decide (60 ≤ incapacityPct)
  | _ => true

/-- Source: Regulamento 47/2025 [decreto] art. 33 n.º 1 b) (vigor 1900-01-01). A continuous absence from `start`
to `stop` respects the obligation: at most six months, or at most two years for a qualifying reason. -/
def absencePermitted (start stop : Date) (r : AbsenceReason) (incapacityPct : Nat) : Bool :=
  !exceedsMonths start stop 6 || (reasonQualifies r incapacityPct && !exceedsMonths start stop 24)

/-- Source: Regulamento 47/2025 [decreto] art. 33 n.º 2 c) (vigor 1900-01-01). Proof of payment of water,
electricity (and telecom, if any) is delivered every semester: the obligation is met if the number of proofs
delivered covers the elapsed semesters. -/
def utilityProofsUpToDate (monthsOfContract proofsDelivered : Nat) : Bool :=
  decide (monthsOfContract / 6 ≤ proofsDelivered)

/-- Without a qualifying reason, six months is the ceiling, whatever the length. -/
theorem no_reason_six_month_cap (a b : Date) (p : Nat) :
    absencePermitted a b .none p = !exceedsMonths a b 6 := by
  simp [absencePermitted, reasonQualifies]

/-- Care for a person below 60 % incapacity does not extend the period. -/
theorem care_below_60_not_extended (a b : Date) (p : Nat) (h : p < 60) :
    absencePermitted a b .disabilityCare p = !exceedsMonths a b 6 := by
  have : decide (60 ≤ p) = false := by simp; omega
  simp [absencePermitted, reasonQualifies, this]

/-! ## Art. 36 — works imputable to the tenant -/

/-- Source: Regulamento 47/2025 [decreto] art. 36 n.º 2 (vigor 1900-01-01). After the notified deadline
(business days) without the works, the Município may carry them out at the tenant's expense, after prior formal
communication of date and cost. -/
def municipalityMayDoWorks (notifiedDeadline bdaysSinceNotice : Nat) (worksDone priorCommunication : Bool) :
    Bool :=
  !worksDone && decide (notifiedDeadline < bdaysSinceNotice) && priorCommunication

/-- Source: Regulamento 47/2025 [decreto] art. 36 n.º 2 (vigor 1900-01-01). The budgeted cost includes the
administrative cost. -/
def worksCost (budget adminCost : Cents) : Cents := budget + adminCost

/-- Source: Regulamento 47/2025 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Payment deadline after completion. -/
def paymentDeadlineBdays : Nat := 30

/-- Source: Regulamento 47/2025 [decreto] art. 36 n.º 4 (vigor 1900-01-01). Unpaid after the 30 business days:
debt certificate and tax execution. -/
def debtCertificateDue (bdaysSincePaymentNotice : Nat) (paid : Bool) : Bool :=
  !paid && decide (paymentDeadlineBdays < bdaysSincePaymentNotice)

/-! ## Art. 46 — exclusion of works -/

/-- Source: Regulamento 47/2025 [decreto] art. 46 n.ºs 1-3 (vigor 1900-01-01). The Município is relieved of
repairs when they stem from misuse / negligence (n.º 1), or the tenant is in eviction proceedings or has arrears
above three months of rent (n.º 2). -/
def repairsExcluded (misuse inEviction : Bool) (arrears monthlyRent : Cents) : Bool :=
  misuse || inEviction || decide (3 * monthlyRent < arrears)

/-- Source: Regulamento 47/2025 [decreto] art. 46 n.º 4 (vigor 1900-01-01). In excluded cases the Câmara may
still take over the repairs if the household demonstrably cannot bear them, or safety / salubrity / hygiene of the
building or of third parties' homes is at stake. Result: `true` = the Município must repair, otherwise the tenant
bears them (n.º 3) unless the Câmara chooses the n.º 4 take-over (`mayTakeOver`). -/
def municipalityMustRepair (misuse inEviction : Bool) (arrears monthlyRent : Cents) : Bool :=
  !repairsExcluded misuse inEviction arrears monthlyRent

/-- Source: Regulamento 47/2025 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Discretionary take-over. -/
def mayTakeOver (householdCannotBear safetyOrHygiene : Bool) : Bool := householdCannotBear || safetyOrHygiene

/-! ## Art. 51 — transmission of the title -/

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Grounds for transmission. -/
inductive TransGround
  | divorceOrSeparation                         -- a)
  | death                                       -- b)
  | absenceOrIncapacity (definitive : Bool) (absenceStart now : Date) (incapacityProven : Bool)  -- c)
  | other (justified positiveOpinion : Bool)    -- d)

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Whether the ground is met. -/
def groundMet : TransGround → Bool
  | .divorceOrSeparation => true
  | .death => true
  | .absenceOrIncapacity defin s n inc => defin || exceedsMonths s n 12 || inc
  | .other j o => j && o

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.ºs 1, 2, 6, 7 (vigor 1900-01-01). Transmission is admissible
only by law or by express written authorisation, on an admitted ground, with proof filed within 30 business days
of the fact, and never while a co-titular survives except in the n.º 3 situations (ground c)). -/
def transmissionAdmissible (g : TransGround) (byLaw writtenAuthorisation : Bool)
    (bdaysProofAfterFact : Nat) (coTitularSurvives : Bool) : Bool :=
  let isC := match g with | .absenceOrIncapacity .. => true | _ => false
  (byLaw || writtenAuthorisation) && groundMet g && decide (bdaysProofAfterFact ≤ 30)
    && (!coTitularSurvives || isC)

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.º 3 (vigor 1900-01-01). A candidate beneficiary in the
ground c) case. -/
structure Art51Candidate where
  spouseResident : Bool
  unionStart : Option Date        -- união de facto with the original tenant, since
  isChild : Bool
  age : Nat
  closestRelativeSupporting : Bool  -- parente mais próximo que suceda no encargo e sustento da família
  residenceStart : Option Date

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Rank in the succession order
(0 = a), 1 = b), 2 = c)); `none` = not a beneficiary. -/
def art51Rank (c : Art51Candidate) (now : Date) : Option Nat :=
  let unionOk := match c.unionStart with | some s => exceedsMonths s now 12 | none => false
  let resOk := match c.residenceStart with | some s => decide ((addMonths s 12).key ≤ now.key) | none => false
  if c.spouseResident || unionOk then some 0
  else if c.isChild then some 1
  else if c.closestRelativeSupporting && resOk then some 2
  else none

/-- Source: Regulamento 47/2025 [decreto] art. 51 n.º 3 b) (vigor 1900-01-01). `a` precedes `b`: lower rank, or
both children and `a` older. -/
def art51Precedes (a b : Art51Candidate) (now : Date) : Bool :=
  match art51Rank a now, art51Rank b now with
  | some ra, some rb => decide (ra < rb) || (ra == 1 && rb == 1 && decide (b.age < a.age))
  | some _, none => true
  | _, _ => false

/-- Under co-titularity, transmission on divorce or death is barred while a co-titular survives. -/
theorem cotitular_blocks_death (byLaw auth : Bool) (d : Nat) :
    transmissionAdmissible .death byLaw auth d true = false := by
  simp [transmissionAdmissible]

/-- Proof filed after 30 business days defeats every ground. -/
theorem late_proof_defeats (g : TransGround) (l a : Bool) (d : Nat) (c : Bool) (h : 30 < d) :
    transmissionAdmissible g l a d c = false := by
  have : decide (d ≤ 30) = false := by simp; omega
  simp [transmissionAdmissible, this]

/-! ## Art. 53 — transmission on death -/

/-- Source: Regulamento 47/2025 [decreto] art. 53 n.º 1 (vigor 1900-01-01). A survivor of the original tenant. -/
structure Survivor where
  spouseResident : Bool
  unionStart : Option Date          -- união de facto since
  commonEconomyStart : Option Date  -- economia comum since
  residenceStart : Option Date      -- residence in the locado since
  kinshipDegree : Option Nat        -- parente ou afim, degree (smaller = closer)
  age : Nat
  otherAdequateHouse : Bool         -- n.º 3: own or rented, adequate, immediately usable, Moita or bordering

/-- Source: Regulamento 47/2025 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Survivor categories that keep the
contract alive: resident spouse; união de facto > 2 years with residence > 1 year; economia comum > 2 years with
residence > 1 year. -/
def survivorQualifies (s : Survivor) (death : Date) : Bool :=
  let res := match s.residenceStart with | some r => exceedsMonths r death 12 | none => false
  let uf := match s.unionStart with | some u => exceedsMonths u death 24 | none => false
  let ec := match s.commonEconomyStart with | some e => exceedsMonths e death 24 | none => false
  s.spouseResident || (uf && res) || (ec && res)

/-- Source: Regulamento 47/2025 [decreto] art. 53 n.ºs 3, 5 (vigor 1900-01-01). The right exists unless the
survivor has another adequate house at the date of death, and it is communicated within three months of the
death. -/
def transmitsOnDeath (s : Survivor) (death communication : Date) : Bool :=
  survivorQualifies s death && !s.otherAdequateHouse
    && decide (communication.key ≤ (addMonths death 3).key)

/-- Source: Regulamento 47/2025 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Priority key: spouse or união de
facto first, then the closest relative or affine, then the eldest of the remaining persons in economia comum. -/
def deathPriority (s : Survivor) : Nat × Nat × Nat :=
  let cls := if s.spouseResident || s.unionStart.isSome then 0
             else if s.kinshipDegree.isSome then 1 else 2
  (cls, s.kinshipDegree.getD 0, 1000 - s.age)

/-- Source: Regulamento 47/2025 [decreto] art. 53 n.º 2 (vigor 1900-01-01). `a` takes before `b`. -/
def deathPrecedes (a b : Survivor) : Bool :=
  let (c1, k1, o1) := deathPriority a
  let (c2, k2, o2) := deathPriority b
  decide (c1 < c2) || (c1 == c2 && (decide (k1 < k2) || (k1 == k2 && decide (o1 < o2))))

/-- Another adequate house defeats the right whatever the category and timing. -/
theorem other_house_defeats (s : Survivor) (d c : Date) (h : s.otherAdequateHouse = true) :
    transmitsOnDeath s d c = false := by
  simp [transmitsOnDeath, h]

/-- A resident spouse precedes anyone who is neither spouse nor in união de facto. -/
theorem spouse_first (a b : Survivor) (ha : a.spouseResident = true) (hb1 : b.spouseResident = false)
    (hb2 : b.unionStart = none) : deathPrecedes a b = true := by
  simp [deathPrecedes, deathPriority, ha, hb1, hb2]
  split <;> simp

/-! ## Art. 56 — transfer at the tenant's request -/

/-- Source: Regulamento 47/2025 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Grounds. -/
structure TransferRequest where
  healthOrMobility : Bool         -- a)
  severeFamilySituation : Bool    -- b) (may be filed by any interested person, to protect the victim)
  typologyOrDegradation : Bool    -- c) (degradation not imputable to the tenant)
  cannotPayRent : Bool            -- d)
  newRentLower : Bool             -- d) the transfer could lower the rent
  newHomeOvercrowded : Bool       -- d) never overcrowding
  writtenAndDocumented : Bool     -- n.º 2
  badConservationByNeglect : Bool -- n.º 3 a)
  paysRecovery : Bool             -- n.º 3 a) exception
  rentArrears : Bool              -- n.º 3 b)
  planBreach : Bool               -- n.º 3 b)
  refusedOfferedHomes : Bool      -- n.º 4

/-- Source: Regulamento 47/2025 [decreto] art. 56 n.ºs 1-4 (vigor 1900-01-01). The request can be granted (the
decision stays discretionary: "pode autorizar"). -/
def transferMayBeGranted (r : TransferRequest) : Bool :=
  let ground := r.healthOrMobility || r.severeFamilySituation || r.typologyOrDegradation
    || (r.cannotPayRent && r.newRentLower && !r.newHomeOvercrowded)
  ground && r.writtenAndDocumented
    && !(r.badConservationByNeglect && !r.paysRecovery)
    && !r.rentArrears && !r.planBreach && !r.refusedOfferedHomes

/-- Source: Regulamento 47/2025 [decreto] art. 56 n.º 4 (vigor 1900-01-01). After refusing the offered homes, an
identical request is not considered within two years of the decision. -/
def identicalRequestConsidered (refusalDecision newRequest : Date) : Bool :=
  decide ((addMonths refusalDecision 24).key ≤ newRequest.key)

/-- Any rent arrears bar the transfer, whatever the ground. -/
theorem arrears_bar_transfer (r : TransferRequest) (h : r.rentArrears = true) :
    transferMayBeGranted r = false := by
  simp [transferMayBeGranted, h]

/-! ## Art. 57 — transfer at municipal initiative -/

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Grounds a)-e). -/
def municipalTransferGround (emergency safetyOrWorks typology badConservation urbanOperation : Bool) : Bool :=
  emergency || safetyOrWorks || typology || badConservation || urbanOperation

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.º 6 (vigor 1900-01-01). The communication's contents: written
(registered letter or personal contact), sent to the locado, new address, duty to vacate, a deadline of at least
90 business days, and the consequence of non-compliance. -/
def transferNoticeValid (written toLocado newAddress vacateDuty consequence : Bool) (deadlineBdays : Nat) : Bool :=
  written && toLocado && newAddress && vacateDuty && consequence && decide (90 ≤ deadlineBdays)

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.ºs 2, 4, 5 (vigor 1900-01-01). The transfer is lawful if it
has a ground (or a provisional requalification, n.º 2) and the new home is not overcrowded; definitive transfers
need a new contract, provisional ones a temporary agreement. -/
inductive TransferKind | definitive | provisional
  deriving DecidableEq

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). -/
def municipalTransferLawful (ground provisionalRequalification : Bool) (k : TransferKind)
    (overcrowded : Bool) : Bool :=
  (ground || (k == .provisional && provisionalRequalification)) && !overcrowded

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.º 2 (vigor 1900-01-01). Return after provisional
requalification is guaranteed unless the household objects. -/
def returnGuaranteed (householdObjects : Bool) : Bool := !householdObjects

/-- Source: Regulamento 47/2025 [decreto] art. 57 n.º 7 (vigor 1900-01-01). Refusal or no answer to a valid
communication grounds eviction. -/
def transferEvictionGround (noticeValid refusedOrSilent : Bool) : Bool := noticeValid && refusedOrSilent

/-- Overcrowding defeats any municipal transfer. -/
theorem overcrowding_defeats (g p : Bool) (k : TransferKind) :
    municipalTransferLawful g p k true = false := by
  simp [municipalTransferLawful]

/-! ## Art. 63 — renúncia -/

/-- Source: Regulamento 47/2025 [decreto] art. 63 n.º 3 a) (vigor 1900-01-01). At least three failed delivery
attempts, each at least two weeks after the previous, all within the six months from the first. -/
def attemptsOk : List Date → Bool
  | [] => false
  | first :: rest =>
    let rec gaps : Date → List Date → Bool
      | _, [] => true
      | p, x :: xs => decide (p.toDays + 14 ≤ x.toDays) && decide (x.key ≤ (addMonths first 6).key) && gaps x xs
    decide (2 ≤ rest.length) && gaps first rest

/-- Source: Regulamento 47/2025 [decreto] art. 63 n.ºs 1 b), 3 (vigor 1900-01-01). Non-use: the attempts, a door
notice posted at least 30 business days, and utility records showing no contracts or consumption, with the
household not using the home throughout the six months from the first attempt. -/
def nonUseRenuncia (attempts : List Date) (noticeBdays : Nat) (noUtilities : Bool)
    (absentFrom absentUntil : Date) : Bool :=
  match attempts with
  | [] => false
  | first :: _ =>
    attemptsOk attempts && decide (30 ≤ noticeBdays) && noUtilities
      && decide (absentFrom.key ≤ first.key) && exceedsMonths first absentUntil 6

/-- Source: Regulamento 47/2025 [decreto] art. 63 n.º 5 (vigor 1900-01-01). The contract ceases six months after
the first attempt. -/
def renunciaCessation (firstAttempt : Date) : Date := addMonths firstAttempt 6

/-- Source: Regulamento 47/2025 [decreto] art. 63 n.º 4 c) (vigor 1900-01-01). The notice must give at least 30
days, after the six months, to vacate voluntarily. -/
def voluntaryVacatePeriodOk (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: Regulamento 47/2025 [decreto] art. 63 n.ºs 2, 5 (vigor 1900-01-01). Movable goods are considered
abandoned once 60 business days have passed (after the hand-back or the taking of possession) unclaimed. -/
def goodsAbandoned63 (bdaysSincePossession : Nat) (claimed : Bool) : Bool :=
  !claimed && decide (60 ≤ bdaysSincePossession)

/-- Two attempts are never enough. -/
theorem two_attempts_insufficient (a b : Date) : attemptsOk [a, b] = false := by
  simp [attemptsOk]

/-! ## Art. 64 — resolution grounds -/

/-- Source: Regulamento 47/2025 [decreto] art. 64 (vigor 1900-01-01). Facts relevant to resolution. -/
structure ResolutionFacts where
  arrearsStart : Option Date         -- a) mora since
  repeatedPlanBreach : Bool          -- a)
  absenceStart : Option Date         -- b) non-use since
  absenceReason : AbsenceReason      -- b) art. 33 n.º 1 b) exceptions
  incapacityPct : Nat
  nonMemberStayStart : Option Date   -- i) person outside the household staying since
  nonMemberAuthorised : Bool         -- i)
  otherGround : Bool                 -- c)-h), j)-r): judgment grounds

/-- Source: Regulamento 47/2025 [decreto] art. 64 a), b), i) (vigor 1900-01-01). A listed resolution ground is
present (gravity making the tenancy inexigible is presumed for the listed cases, "designadamente"). Arrears
of three months or more; non-use over six months unless permitted by art. 33 n.º 1 b); stay of a non-member for
more than one month without authorisation. -/
def resolutionGround (f : ResolutionFacts) (now : Date) : Bool :=
  let a := match f.arrearsStart with
    | some s => decide ((addMonths s 3).key ≤ now.key) | none => false
  let b := match f.absenceStart with
    | some s => !absencePermitted s now f.absenceReason f.incapacityPct | none => false
  let i := match f.nonMemberStayStart with
    | some s => exceedsMonths s now 1 && !f.nonMemberAuthorised | none => false
  a || f.repeatedPlanBreach || b || i || f.otherGround

/-! ## The art. 63 / art. 33 / art. 64 interaction (note, not a finding) -/

/-- A prison absence from 2025-03-01 to 2026-01-01 (10 months) is permitted by art. 33 n.º 1 b) iii). -/
theorem prison_absence_permitted : absencePermitted ⟨2025, 3, 1⟩ ⟨2026, 1, 1⟩ .prison 0 = true := by decide

/-- The same absence satisfies every non-use condition of art. 63 taken alone (attempts on 10 March,
24 March and 7 April 2025, 30-business-day notice, no utilities), which would end the contract by
renúncia on 2025-09-10. Not a finding, because Lei 81/2014 arts. 24 n.º 2 and 26 n.º 2 except the
permitted absences. -/
theorem renuncia_despite_permitted_absence :
    absencePermitted ⟨2025, 3, 1⟩ ⟨2026, 1, 1⟩ .prison 0 = true ∧
    nonUseRenuncia [⟨2025, 3, 10⟩, ⟨2025, 3, 24⟩, ⟨2025, 4, 7⟩] 30 true ⟨2025, 3, 1⟩ ⟨2026, 1, 1⟩ = true ∧
    renunciaCessation ⟨2025, 3, 10⟩ = ⟨2025, 9, 10⟩ := by
  decide

/-- Art. 64 b), by contrast, gives no resolution ground for that absence. -/
theorem art64b_excuses_same_absence :
    resolutionGround (ResolutionFacts.mk none false (some ⟨2025, 3, 1⟩) .prison 0 none false false)
      ⟨2026, 1, 1⟩ = false := by
  decide

/-- Three months of arrears worth exactly three rents: resolution ground (art. 64 a)) while the Município must
still repair (art. 46 n.º 2 needs more than three months). -/
theorem three_months_resolution_but_repairs_due :
    resolutionGround (ResolutionFacts.mk (some ⟨2025, 1, 1⟩) false none .none 0 none false false)
      ⟨2025, 4, 1⟩ = true ∧
    municipalityMustRepair false false 30000 10000 = true := by
  decide

/-! ## Art. 65 — resolution procedure -/

/-- Source: Regulamento 47/2025 [decreto] art. 65 n.º 4 (vigor 1900-01-01). The vacate deadline fixed by the
Município is at least 90 business days from notification of the final decision. -/
def vacateDeadlineValid (deadlineBdays : Nat) : Bool := decide (90 ≤ deadlineBdays)

/-- Source: Regulamento 47/2025 [decreto] art. 65 n.º 4 (vigor 1900-01-01). The right to resolve does not lapse
when the tenant ends the cause: the decision stands irrespective of `causeCured`. -/
def resolutionStands (decided : Bool) (_causeCured : Bool) : Bool := decided

/-- Source: Regulamento 47/2025 [decreto] art. 65 n.ºs 5, 6 (vigor 1900-01-01). Eviction may be ordered when the
contract was resolved, the (valid) deadline passed and the home was not handed back; for unpaid rent, the
execution decision must be taken together with the eviction decision. -/
def evictionMayBeOrdered65 (resolved delivered : Bool) (deadlineBdays bdaysSinceNotice : Nat) : Bool :=
  resolved && !delivered && vacateDeadlineValid deadlineBdays && decide (deadlineBdays < bdaysSinceNotice)

/-- Source: Regulamento 47/2025 [decreto] art. 65 n.º 6 (vigor 1900-01-01). -/
def executionDecisionInStep (evictionForNonPayment evictionDecided executionDecided : Bool) : Bool :=
  !(evictionForNonPayment && evictionDecided) || executionDecided

/-- Source: Regulamento 47/2025 [decreto] art. 65 n.º 7 (vigor 1900-01-01). Goods left after possession are
abandoned to the Município if unclaimed for 60 business days. -/
def goodsAbandoned65 (bdaysSincePossession : Nat) (claimed : Bool) : Bool :=
  !claimed && decide (60 ≤ bdaysSincePossession)

/-- No eviction before 90 business days from the final decision. -/
theorem no_eviction_before_90 (r d : Bool) (dl n : Nat) (h : n ≤ 90) :
    evictionMayBeOrdered65 r d dl n = false := by
  simp only [evictionMayBeOrdered65, vacateDeadlineValid]
  by_cases h1 : 90 ≤ dl
  · have : decide (dl < n) = false := by simp; omega
    simp [this]
  · have : decide (90 ≤ dl) = false := by simp; omega
    simp [this]

/-! ## Art. 67 — administrative eviction -/

/-- Source: Regulamento 47/2025 [decreto] art. 67 n.º 1 (vigor 1900-01-01). Administrative eviction may be
ordered once the contract has ceased and the home was not handed back within the fixed deadline. -/
def adminEvictionMayBeOrdered (ceased delivered : Bool) (deadlineDays daysElapsed : Nat) : Bool :=
  ceased && !delivered && decide (deadlineDays < daysElapsed)

/-- Source: Regulamento 47/2025 [decreto] art. 67 n.º 5 (vigor 1900-01-01). Until effective possession, an amount
equal to the rent may be charged per rent period as indemnity. -/
def holdOverIndemnity (rent : Cents) (periodsUntilPossession : Nat) : Cents := rent * periodsUntilPossession

/-- Source: Regulamento 47/2025 [decreto] art. 67 n.º 6 (vigor 1900-01-01). Unless otherwise agreed, removed goods
are abandoned to the Município after 60 business days unclaimed. -/
def goodsAbandoned67 (agreedOtherwise claimed : Bool) (bdays : Nat) : Bool :=
  !agreedOtherwise && !claimed && decide (60 ≤ bdays)

/-! ## Art. 68 — occupation without title -/

/-- Source: Regulamento 47/2025 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Occupation without contract,
attribution or authorisation document is without title. -/
def withoutTitle (hasContract hasAttribution hasAuthorisation : Bool) : Bool :=
  !hasContract && !hasAttribution && !hasAuthorisation

/-- Source: Regulamento 47/2025 [decreto] art. 68 n.ºs 4, 5 (vigor 1900-01-01). The occupant has at least 5
business days from notification; if not vacated by the fixed deadline, immediate eviction follows. -/
def occupantEvictable (titleless vacated : Bool) (deadlineBdays bdaysSinceNotice : Nat) : Bool :=
  titleless && !vacated && decide (5 ≤ deadlineBdays) && decide (deadlineBdays < bdaysSinceNotice)

/-- Source: Lei 81/2014 [decreto] art. 35 n.º 2 (vigor 2016-09-01). Statutory floor for the vacate deadline of a
titleless occupant: not less than three business days. -/
def lei81TitlelessFloorBdays : Nat := 3

/-- The regulation's 5-business-day floor respects the statutory 3-day floor. -/
theorem art68_respects_lei_floor (dl : Nat) (h : 5 ≤ dl) : lei81TitlelessFloorBdays ≤ dl := by
  unfold lei81TitlelessFloorBdays; omega

/-! ## Art. 69 — sanctions -/

/-- Source: Regulamento 47/2025 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Fraud / false declarations / wilful
omission (a), or ceding the home to third parties (b), bar access to supported housing for two years from
`barStart`. -/
def barredFromAccess (fraud cededHome : Bool) (barStart now : Date) : Bool :=
  (fraud || cededHome) && decide (now.key < (addMonths barStart 24).key)

/-! ## Art. 79 — entry into force -/

/-- Source: Regulamento 47/2025 [decreto] art. 79 (vigor 1900-01-01). Publication date (DR n.º 6/2025, Série II,
2025-01-09). -/
def publication : Date := ⟨2025, 1, 9⟩

/-- Source: Regulamento 47/2025 [decreto] art. 79 (vigor 1900-01-01). In force five days after publication. -/
def entryIntoForce : Date := Date.addDays publication 5

theorem entryIntoForce_eq : entryIntoForce = ⟨2025, 1, 14⟩ := by decide +kernel

end Law.Acts.Regulamento_47_2025.P014
