import Law.Common
import Law.Prazos.Counting

/-!
# DL 29/2024 (dispositivos médicos, execução do Regulamento (UE) 2017/745), batch 007

## Articles formalized
* 28.º: distributor obligations (n.º 1 a)–h)), the extension to the first onerous alienation in national territory
  of devices for direct supply to the public (n.º 2), five-year record keeping and the minimum record content
  (n.º 1 d), n.º 3), the return / destroy rule with its exception (n.º 1 g)).
* 30.º: designation and extension requests (n.ºs 2-3, as a procedural condition) and the reassessment request due at
  least one year before the end of each five-year period from (re)certification (n.º 4).
* 41.º: technical documentation kept 10 years after start of use, 15 years for implantable devices.
* 44.º: every listed contraordenação is grave (n.º 2); attempt punishable with halved limits (n.º 3); arts. 28.º
  and 30.º breaches mapped to alíneas l), cc) and y).
* 45.º: coima frames by reference to the RJCE (n.º 1), negligence halves both limits (n.º 2), the duty survives the
  coima (n.º 3), voluntary payment at the minimum (n.º 4).
* 46.º: accessory sanctions, conditioned on gravity and culpa, b)–d) at most two years.
* 48.º: proceeds of coimas split 40 % INFARMED / 60 % State.
* 52.º: transitional rules: notification regime of DL 145/2009 per role until EUDAMED is operational (n.ºs 1-2),
  90-day period for section IV activities (n.º 3), safety corrective action report at least two days before the
  proposed start, except serious threat (n.º 4), provisions of DL 145/2009 kept in force (n.ºs 5-6).
* 54.º: entry into force on the day after publication (5 April 2024, from the DB header) and effects 90 days after
  publication.

## Read from outside the batch (DB, this session)
* RJCE (annex to DL 9/2021, embedded in the DB fragment `DL 9/2021 [decreto] art. 167`): art. 13 n.º 3 (attempt),
  8 n.º 2 (negligence), 18 b) (grave frames), 19 n.ºs 1 and 3 (size classes, default média), 28 n.º 2 (two-year
  accessory maximum), 47 n.º 2 (voluntary payment: 20 % off the intentional minimum), 76 (split of proceeds),
  78 n.º 1 (sectoral regimes prevail).

## Modelling choices and readings
* Money in cents. Periods in years / months use `Law.Prazos.addMonths`; «90 dias após a publicação» is
  `Date.addDays publication 90` (publication day excluded) = 2024-07-04.
* 28.º n.º 1 d): «durante um período de cinco anos» gives no trigger; read as five years from each transaction.
* 30.º n.º 4: the last day to file is one year before the end of the five-year period, read as
  `addMonths lastCertification 48`.
* 41.º: «após início de utilização» is the trigger (a date input).
* 44.º n.º 3 / RJCE 13 n.º 3 and 45.º n.º 2 / RJCE 8 n.º 2 say the same thing twice; each halving is applied once.
  An attempt presupposes intent (RJCE 13 n.º 1 «que decidiu cometer»), so modality is one of: consummated with
  intent, consummated by negligence, attempt.
* Facts the statute leaves to judgment (good distribution practice met, «gravidade da infração e a culpa do agente o
  justifique», «ameaça grave para a saúde pública», EUDAMED operational) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* 52.º n.º 3 grants section IV activities an «período transitório excecional, até ao máximo de 90 dias após a
  publicação»; art. 54.º already defers all effects to 90 days after publication, so the exceptional period ends on
  the very day the decree starts producing effects and adds no time (`section4_transition_adds_nothing`).
  Harmless (it removes no rule), so noted.
* 45.º n.º 4 (payment «pelo seu valor mínimo») differs from RJCE 47 n.º 2 (20 % off the intentional minimum):
  higher for intent, lower for negligence (`voluntary_payment_readings_differ`). RJCE 78 n.º 1 makes the sectoral
  rule prevail, so this is not an inconsistency; the DL rule is the one encoded (`voluntaryPayment`).
* 48.º (40/60) departs from RJCE 76 (60/10/10/20) but, when INFARMED is the autuante, instrutora and decisora entity,
  both give exactly the same split (`proceeds_match_rjce_when_infarmed_does_all`).
* 46.º b)–d) caps (two years) equal RJCE 28 n.º 2's; 46.º does not say from when, RJCE 28 n.º 2 counts from the
  definitive decision; that start is used.
* 41.º itself is not listed in 44.º n.º 2; its breach may fall under e) (art. 10.º of the Regulation), which is not in
  the DB, so no gap is claimed.
* 30.º n.º 4 for a certification on 29 February: `addMonths` gives 29 Feb four years later, while one year before
  the five-year term (28 Feb) would be 28 Feb; one day, noted only.

## Left out
* RJCE aggravation / attenuation (arts. 22-23), concurso and prescription; 30.º n.º 5 (inspection powers,
  organisational); the content of the good-distribution-practice rules (art. 27.º, Portaria 256/2016).
-/

namespace Law.Acts.DL_29_2024.P007

open Law Law.Prazos

/-! ## Publication and art. 54.º -/

/-- Publication date (Diário da República n.º 68/2024, Série I de 2024-04-05), from the DB header. -/
def publication : Date := ⟨2024, 4, 5⟩

/-- Source: DL 29/2024 [corpo] art. 54 (vigor 1900-01-01). Enters into force on the day after publication. -/
def entryIntoForce : Date := Date.addDays publication 1

/-- Source: DL 29/2024 [corpo] art. 54 (vigor 1900-01-01). Produces effects 90 days after publication. -/
def effectsFrom : Date := Date.addDays publication 90

/-- Source: DL 29/2024 [corpo] art. 54 (vigor 1900-01-01). The decree's rules apply to a fact on date `d`. -/
def producesEffects (d : Date) : Bool := decide (effectsFrom ≤ d)

theorem effects_dates : entryIntoForce = ⟨2024, 4, 6⟩ ∧ effectsFrom = ⟨2024, 7, 4⟩ := by decide +kernel

/-! ## Art. 28.º — distributor obligations -/

/-- Who is bound by art. 28.º. -/
structure Operator where
  /-- exercises the activity of distribution of devices (n.º 1) -/
  distributes : Bool
  /-- makes the first onerous alienation in national territory (n.º 2) -/
  firstOnerousAlienationPT : Bool
  /-- of devices intended for direct supply to the public (n.º 2) -/
  forDirectSupplyToPublic : Bool
  deriving Repr

/-- Source: DL 29/2024 [corpo] art. 28 n.ºs 1-2 (vigor 2026-01-12). Distributors, and entities making the first
onerous alienation in Portugal of devices for direct supply to the public, are bound by n.º 1. -/
def boundByArt28 (o : Operator) : Bool :=
  o.distributes || (o.firstOnerousAlienationPT && o.forDirectSupplyToPublic)

/-- A transaction record (n.º 3). -/
structure TxRecord where
  hasDate : Bool
  /-- designation, serial number or lot code and other identification -/
  hasProductId : Bool
  hasQuantity : Bool
  /-- name / seat or residence of supplier and recipient -/
  hasPartiesId : Bool
  deriving Repr

/-- Source: DL 29/2024 [corpo] art. 28 n.º 3 (vigor 2026-01-12). Minimum content of the n.º 1 d) records. -/
def recordComplete (r : TxRecord) : Bool :=
  r.hasDate && r.hasProductId && r.hasQuantity && r.hasPartiesId

/-- Source: DL 29/2024 [corpo] art. 28 n.º 1 d) (vigor 2026-01-12). Records of each transaction are kept for five
years (read: from the transaction). -/
def recordKeptUntil (txDate : Date) : Date := addMonths txDate 60

/-- Source: DL 29/2024 [corpo] art. 28 n.º 1 d) (vigor 2026-01-12). A record may be discarded only after five
years. -/
def mayDiscardRecord (txDate today : Date) : Bool := decide (recordKeptUntil txDate < today)

/-- What happens to a device not fit to be distributed (n.º 1 g)). -/
inductive UnfitDisposal | returned | destroyed | otherLegitimateUse | keptOrDistributed
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 28 n.º 1 g) (vigor 2026-01-12). Unfit devices are returned to the manufacturer
or supplier or destroyed, unless usable for another legitimate purpose with the nonconformity legibly and
indelibly shown on the packaging or label. -/
def unfitDisposalOk (d : UnfitDisposal) (nonconformityMarked : Bool) : Bool :=
  match d with
  | .returned | .destroyed => true
  | .otherLegitimateUse => nonconformityMarked
  | .keptOrDistributed => false

/-- Conduct of a bound operator. -/
structure DistributorConduct where
  /-- a) good distribution practice of art. 27.º -/
  goodDistributionPractice : Bool
  /-- b) i)-iv) list, manufacturer data, labelling / leaflet and updates sent electronically to INFARMED -/
  notifiedInfarmed : Bool
  /-- c) the b) information immediately available -/
  infoImmediatelyAvailable : Bool
  /-- d) + n.º 3: records of all transactions, each complete and kept for five years -/
  records : List TxRecord
  recordsKeptFiveYears : Bool
  /-- e) distributes only devices fit to be placed on the market -/
  onlyCompliantDevices : Bool
  /-- f) distributed a device whose withdrawal was ordered or decided -/
  distributedWithdrawn : Bool
  /-- g) disposal of each unfit device, with the nonconformity marking flag -/
  unfitDisposals : List (UnfitDisposal × Bool)
  /-- h) vigilance obligations of section viii of chapter ii -/
  vigilanceMet : Bool
  deriving Repr

/-- Source: DL 29/2024 [corpo] art. 28 n.º 1 a)-h), n.º 3 (vigor 2026-01-12). Compliance of a bound operator. -/
def art28Compliant (c : DistributorConduct) : Bool :=
  c.goodDistributionPractice && c.notifiedInfarmed && c.infoImmediatelyAvailable &&
  c.records.all recordComplete && c.recordsKeptFiveYears && c.onlyCompliantDevices &&
  !c.distributedWithdrawn && c.unfitDisposals.all (fun p => unfitDisposalOk p.1 p.2) && c.vigilanceMet

/-- Distributing a withdrawn device is never compliant, whatever else is done. -/
theorem withdrawn_never_compliant (c : DistributorConduct) (h : c.distributedWithdrawn = true) :
    art28Compliant c = false := by
  simp [art28Compliant, h]

/-! ## Art. 30.º — notified bodies -/

/-- Source: DL 29/2024 [corpo] art. 30 n.º 4 (vigor 2026-01-12). End of the current five-year period, counted from
the certification or the last recertification. -/
def periodEnd (lastCertification : Date) : Date := addMonths lastCertification 60

/-- Source: DL 29/2024 [corpo] art. 30 n.º 4 (vigor 2026-01-12). Last day to file the reassessment request: at least
one year before the end of the five-year period. -/
def reassessmentDeadline (lastCertification : Date) : Date := addMonths lastCertification 48

/-- Source: DL 29/2024 [corpo] art. 30 n.ºs 2-4 (vigor 2026-01-12). Designation (n.º 2) and extension (n.º 3)
requests: electronic submission to INFARMED as set by deliberation; reassessment (n.º 4): timely if filed by the
deadline. -/
inductive NBRequest | designation | extension | reassessment (lastCertification filed : Date)

/-- Source: DL 29/2024 [corpo] art. 30 n.ºs 2-4 (vigor 2026-01-12). Whether a request is properly made. -/
def requestOk (r : NBRequest) (electronicPerDeliberation : Bool) : Bool :=
  match r with
  | .designation | .extension => electronicPerDeliberation
  | .reassessment c f => decide (f ≤ reassessmentDeadline c)

/-- For an ordinary date the reassessment deadline is exactly one year before the end of the period. -/
example : reassessmentDeadline ⟨2025, 3, 10⟩ = ⟨2029, 3, 10⟩ ∧ periodEnd ⟨2025, 3, 10⟩ = ⟨2030, 3, 10⟩ := by
  decide

/-! ## Art. 41.º — keeping the technical documentation -/

/-- Source: DL 29/2024 [corpo] art. 41 n.ºs 1-2 (vigor 1900-01-01). Retention period in years: 10, or 15 for
implantable devices. -/
def docRetentionYears (implantable : Bool) : Nat := if implantable then 15 else 10

/-- Source: DL 29/2024 [corpo] art. 41 n.ºs 1-2 (vigor 1900-01-01). Documentation kept and available until this
date, counted from the start of use of the device. -/
def docKeptUntil (startOfUse : Date) (implantable : Bool) : Date :=
  addMonths startOfUse (12 * docRetentionYears implantable)

/-! ## Arts. 44.º-45.º — contraordenações and coimas -/

/-- RJCE gravity classes. -/
inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The alíneas a) to gg) of art. 44.º n.º 2. -/
inductive Alinea
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w | x | y | z
  | aa | bb | cc | dd | ee | ff | gg
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 44 n.º 2 (vigor 1900-01-01). Every listed fact is a grave contraordenação. -/
def gravity (_ : Alinea) : Gravity := .grave

/-- Source: DL 29/2024 [corpo] art. 44 n.º 2 l), y), cc) (vigor 1900-01-01). Breaches of arts. 28.º (distributor
obligations of arts. 26.º-29.º, l); vigilance of 28.º h), also cc)) and 30.º (notified bodies, y)). -/
inductive Breach | art28Other | art28Vigilance | art30
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 44 n.º 2 l), y), cc) (vigor 1900-01-01). Alíneas covering each breach. -/
def alineasFor : Breach → List Alinea
  | .art28Other => [.l]
  | .art28Vigilance => [.l, .cc]
  | .art30 => [.y]

/-- Every breach of arts. 28.º and 30.º is caught by some alínea, and all of them are grave, so the overlap of l)
and cc) for vigilance changes nothing. -/
theorem breaches_caught_and_grave (b : Breach) :
    alineasFor b ≠ [] ∧ ∀ al ∈ alineasFor b, gravity al = .grave := by
  cases b <;> simp [alineasFor, gravity]

/-- Agent for the RJCE frames. -/
inductive Agent | natural | collective (employees : Option Nat)
  deriving Repr

inductive Size | singular | micro | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), embedded RJCE art. 19 n.ºs 1 and 3: micro < 10,
small 10-49, medium 50-249, large ≥ 250 workers; size undeterminable → medium. -/
def sizeOf : Agent → Size
  | .natural => .singular
  | .collective none => .medium
  | .collective (some n) => if n < 10 then .micro else if n < 50 then .small else if n < 250 then .medium else .large

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), embedded RJCE art. 18 b): grave frames in cents. -/
def graveFrame : Size → Cents × Cents
  | .singular => (65000, 150000)
  | .micro => (170000, 300000)
  | .small => (400000, 800000)
  | .medium => (800000, 1600000)
  | .large => (1200000, 2400000)

/-- Modality of the act. -/
inductive Modality | intent | negligence | attempt
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 45 n.ºs 1-2 (vigor 1900-01-01). Coima frame (min, max) in cents: RJCE grave frame;
negligence halves both limits. Attempt (art. 44 n.º 3) also halves. Exact halves (all frame values are even). -/
def frame (a : Agent) (m : Modality) : Cents × Cents :=
  match m with
  | .intent => graveFrame (sizeOf a)
  | .negligence | .attempt => ((graveFrame (sizeOf a)).1 / 2, (graveFrame (sizeOf a)).2 / 2)

/-- Source: DL 29/2024 [corpo] art. 44 n.º 3 (vigor 1900-01-01). The attempt is punishable, limits halved. -/
def attemptPunishable : Bool := true

/-- Source: DL 29/2024 [corpo] art. 45 n.ºs 1-2 (vigor 1900-01-01). A coima is lawful iff inside the frame. -/
def coimaLawful (a : Agent) (m : Modality) (x : Cents) : Bool :=
  decide ((frame a m).1 ≤ x ∧ x ≤ (frame a m).2)

/-- Source: DL 29/2024 [corpo] art. 45 n.º 4 (vigor 1900-01-01). Voluntary payment at the minimum of the applicable
frame. -/
def voluntaryPayment (a : Agent) (m : Modality) : Cents := (frame a m).1

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), embedded RJCE art. 47 n.º 2: voluntary payment is the
intentional minimum reduced by 20 %. -/
def rjceVoluntaryPayment (a : Agent) : Cents := (graveFrame (sizeOf a)).1 * 80 / 100

/-- Source: DL 29/2024 [corpo] art. 45 n.º 3 (vigor 1900-01-01). For an omission, the duty must still be fulfilled
after the coima, if still possible. -/
def dutyStillOwed (omission stillPossible : Bool) : Bool := omission && stillPossible

/-- Frames are well formed and every halved frame stays non-empty. -/
theorem frames_nonempty (a : Agent) (m : Modality) : (frame a m).1 ≤ (frame a m).2 := by
  unfold frame; generalize sizeOf a = s; cases s <;> cases m <;> decide

/-- Halved frames overlap the intentional ones only partially: for every size the negligent maximum is below the
intentional maximum and the negligent minimum below the intentional minimum. -/
theorem negligence_strictly_lower (s : Size) :
    (graveFrame s).1 / 2 < (graveFrame s).1 ∧ (graveFrame s).2 / 2 < (graveFrame s).2 := by
  cases s <;> decide

/-- 45.º n.º 4 and RJCE 47 n.º 2 differ in both directions: with intent the DL amount is higher (1,25 ×), with
negligence it is lower (0,5 vs 0,8 of the intentional minimum). -/
theorem voluntary_payment_readings_differ (a : Agent) :
    rjceVoluntaryPayment a < voluntaryPayment a .intent ∧
    voluntaryPayment a .negligence < rjceVoluntaryPayment a := by
  unfold rjceVoluntaryPayment voluntaryPayment frame; generalize sizeOf a = s; cases s <;> decide

/-! ## Art. 46.º — accessory sanctions -/

inductive Accessory | forfeiture | activityBan | publicTenderBan | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 46 (vigor 1900-01-01). Maximum duration in months (b)-d): two years; a)
forfeiture has none). -/
def accessoryMaxMonths : Accessory → Option Nat
  | .forfeiture => none
  | .activityBan | .publicTenderBan | .licenceSuspension => some 24

/-- Source: DL 29/2024 [corpo] art. 46 (vigor 1900-01-01). An accessory sanction may be imposed, besides the coima,
when gravity and culpa justify it, within the maximum duration. -/
def accessoryLawful (justified : Bool) (s : Accessory) (months : Nat) : Bool :=
  justified && match accessoryMaxMonths s with
    | none => true
    | some mx => decide (months ≤ mx)

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), embedded RJCE art. 28 n.º 2: sanctions c)-i) last at
most two years from the definitive decision. -/
def rjceAccessoryMaxMonths : Nat := 24

/-- Source: DL 29/2024 [corpo] art. 46 (vigor 1900-01-01). End of a timed accessory sanction, counted (RJCE 28 n.º 2)
from the definitive decision. -/
def accessoryEnds (definitiveDecision : Date) (months : Nat) : Date := addMonths definitiveDecision months

/-- Every lawful timed sanction under art. 46.º also respects the RJCE 28 n.º 2 cap. -/
theorem accessory_within_rjce (s : Accessory) (m : Nat) (h : accessoryLawful true s m = true)
    (ht : s ≠ .forfeiture) : m ≤ rjceAccessoryMaxMonths := by
  cases s <;> simp_all [accessoryLawful, accessoryMaxMonths, rjceAccessoryMaxMonths]

/-! ## Art. 48.º — proceeds of coimas -/

/-- Source: DL 29/2024 [corpo] art. 48 (vigor 1900-01-01). Shares in milli-percent: INFARMED 40 %, State 60 %. -/
def infarmedShare : Rate := 40000
/-- Source: DL 29/2024 [corpo] art. 48 (vigor 1900-01-01). State share, 60 %. -/
def stateShare : Rate := 60000

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), embedded RJCE art. 76: State 60 %, autuante 10 %,
instrutora 10 %, decisora 20 % (milli-percent). -/
def rjceShares : Rate × Rate × Rate × Rate := (60000, 10000, 10000, 20000)

/-- The 48.º shares exhaust the proceeds exactly, for every coima. -/
theorem proceeds_exhausted (c : Cents) : scaled c infarmedShare + scaled c stateShare = scaled c 100000 := by
  simp only [scaled, infarmedShare, stateShare]; omega

/-- If INFARMED is autuante, instrutora and decisora, RJCE 76 gives it 40 % and the State 60 %: the same split. -/
theorem proceeds_match_rjce_when_infarmed_does_all :
    rjceShares.2.1 + rjceShares.2.2.1 + rjceShares.2.2.2 = infarmedShare ∧ rjceShares.1 = stateShare := by
  decide

/-! ## Art. 52.º — transitional rules -/

inductive Role | manufacturerOrMandatary | distributor | wholesaleDistributor
  deriving DecidableEq, Repr

/-- Provisions applied transitionally. -/
inductive Provision
  | dl145_arts9_10_11_n1235   -- DL 145/2009 arts. 9.º, 10.º, 11.º n.ºs 1, 2, 3, 5
  | dl145_art41_n1b           -- DL 145/2009 art. 41.º n.º 1 b)
  | portaria256_2016          -- Portaria 256/2016, with adaptations
  deriving DecidableEq, Repr

/-- Source: DL 29/2024 [corpo] art. 52 n.ºs 1-2 (vigor 1900-01-01). Until EUDAMED is implemented and operational,
the national notification and registration regime applied to each role. -/
def transitionalProvisions (eudamedOperational : Bool) : Role → List Provision
  | .manufacturerOrMandatary => if eudamedOperational then [] else [.dl145_arts9_10_11_n1235]
  | .distributor => if eudamedOperational then [] else [.dl145_art41_n1b]
  | .wholesaleDistributor => if eudamedOperational then [] else [.dl145_art41_n1b, .portaria256_2016]

/-- Source: DL 29/2024 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Section IV activities have until 90 days after
publication to adopt the measures needed. -/
def section4TransitionEnd : Date := Date.addDays publication 90

/-- Source: DL 29/2024 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Section IV obligations are enforceable on `d`. -/
def section4Enforceable (d : Date) : Bool := decide (section4TransitionEnd ≤ d)

/-- The «período transitório excecional» ends exactly when the decree starts producing effects (art. 54.º): it gives
section IV activities no time beyond the general deferral. -/
theorem section4_transition_adds_nothing (d : Date) : section4Enforceable d = producesEffects d := rfl

/-- Source: DL 29/2024 [corpo] art. 52 n.º 4 (vigor 1900-01-01). Until the Commission implementing act, the safety
corrective action report and safety notice are submitted at least two days before the proposed start, except in
cases of serious threat to public health. -/
def fscaSubmissionTimely (seriousThreat : Bool) (submitted proposedStart : Date) : Bool :=
  seriousThreat || decide (submitted.toDays + 2 ≤ proposedStart.toDays)

/-- Source: DL 29/2024 [corpo] art. 52 n.ºs 5-6 (vigor 1900-01-01). DL 145/2009 chapter xiii, art. 61 n.º 1 mm)-nn)
and art. 62 (advertising) stay in force until a new advertising act; arts. 66-68 (in vitro) until the act executing
Regulation (UE) 2017/746. -/
def dl145Kept (advertisingProvision : Bool) (newAdvertisingAct ivdExecutionAct : Bool) : Bool :=
  if advertisingProvision then !newAdvertisingAct else !ivdExecutionAct

end Law.Acts.DL_29_2024.P007
