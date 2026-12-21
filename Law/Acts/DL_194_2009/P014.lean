import Law.Common
import Law.Prazos.Counting

/-!
# DL 194/2009 — municipal water, wastewater and waste services: user relations, coimas, transitional rules
# (batch 014)

## Articles formalized (all [corpo])
63 (right to contract, 5 business days to start supply, monthly listing, 30 days for the other gestoras'
information, ban on refusing a new user for a previous occupant's debts), 64 (denúncia, 15-day reading,
liability), 66 (metering: replacement window ≤ 2 h, who pays, horizontal property), 67 (monthly billing,
real reading ≥ 2×/year and ≤ 8 months apart, third-visit notice, caducidade, consumption estimate,
50 % transfer to the multimunicipal / intermunicipal gestora), 68 (suspension of the payment period,
22 business days to answer), 69 (connection obligation and exceptions, 30-day works notice, authorised
connections), 70 (inspection grounds, 8-day / 2-hour notice), 72 (coima frames, negligence halves),
75 (index and risk-free rate: latest published value), 78 (5-year phase-out, transfer on 2024-01-01 against
net book value), 80 (application in time).

## Modelling choices and readings
* Days are `Date.toDays` numbers; business days ("dias úteis") use `Law.Prazos.addC` over a calendar
  `Cal` (`Cal.biz`: Mon–Fri, not a holiday). Plain "dias" (art. 63 n.º 5, 64 n.º 2, 69 n.º 8, 70 n.º 2)
  are counted as calendar days: the act does not say otherwise.
* Art. 64 n.º 2: the 15 days have no stated trigger; read as running from the written communication.
* Art. 67 n.º 2 is checked on a list of reading months (month index `12·year + month`), under both a
  calendar-year and a rolling-12-month reading of "duas vezes por ano".
* Art. 67 n.º 6: whether the meter-installation reading counts as one of "as duas últimas leituras reais"
  decides whether a user with exactly one later reading is covered (`estimate_gap_strict`); with it counted
  the two alíneas are exhaustive (`estimate_total_inclusive`). Not a finding (the inclusive reading is natural).
* Art. 67 n.º 12: "50 %" of each collected invoice, halved with floor on odd cents (the statute does not round).
  n.º 14 caps the transfer at what is still owed; n.ºs 15–16 keep the residual liability.
* Coimas (art. 72) in cents; negligence halves both bounds (n.º 4); all bounds are even, so halving is exact.
* Judgment inputs (força maior, "manifesto" evasion, "casos excepcionais", "motivo imputável") are `Bool`s.

## FINDINGS
* `n12_literal_empty`: art. 67 n.º 12 fixes the 50 % share "relativamente a cada um dos serviços
  referidos no n.º 9", but n.º 9 was revoked by DL 69/2023 art. 54 b) (which left n.º 12 untouched).
  Read literally, the set of services the share applies to is empty. The module models that literal
  reading but does not take it as the law's consequence: n.ºs 13–20 keep presupposing the value
  «apurado nos termos do número anterior». What stands is the reference to a revoked number.
* `art80n3_literal_wrong_info`: art. 80 n.º 3 orders the gestoras to send users without a written
  contract «a informação referida no n.º 4 daquele artigo» (art. 63). Only the wrong reference is
  claimed: art. 63 n.º 4 is the «listagem mensal dos novos utilizadores», sent to the other
  gestoras. That the users are to get that listing, or that no duty to give them the contract
  conditions remains, is not claimed: the information that art. 63 gives to the users, «por
  escrito», is that of n.º 3.

## Notes (not findings)
* Art. 72 n.º 1 m) punishes refusal "em violação do disposto no n.º 6 do artigo 63.º"; the refusal ban is
  n.º 7 (n.º 6 is about transfer of the contractual position). Harmless: 72 n.º 1 e) punishes, with the same
  frame, any refusal where the service is available under art. 59, and art. 63 n.º 1 only gives a right to
  contract when the service is available (`refusal_still_sanctioned`).
* Art. 72 n.º 1 applies only to legal persons (`n1_no_natural`); n.º 3 has one frame for everybody.
* Art. 64: a reading missed within 15 days for a reason *not* imputable to the user leaves the effect
  date unregulated (`denuncia_silent_case`).
* Art. 80 n.º 1 / 72: for municipal gestoras in direct or delegated management, chapter VII (arts. 63–70)
  applied from 2010-01-01 but chapter VIII (coimas, art. 72) only from 2011-08-20 (`unsanctioned_window`);
  spent.
* Art. 78 n.º 1 deadline expired on 2015-01-01; n.º 3 transfer took effect on 2024-01-01.

## Left out
Art. 63 n.ºs 3, 6, 8, 66 n.ºs 1–2, 5–6, 8, 10, 67 n.ºs 8, 17, 19–21, 68 n.ºs 2, 4, 69 n.ºs 4–7, 70 n.º 3
(qualitative duties, procedure, competence). Art. 75 index arithmetic (no formula given).
-/

namespace Law.Acts.DL_194_2009.P014

open Law Law.Prazos

/-! ## Art. 63 — contracts -/

/-- Source: DL 194/2009 [corpo] art. 63 n.º 1 (vigor 1900-01-01). A user may ask to contract iff they hold a
valid title to occupy the property and the service is available. -/
def mayRequestContract (validTitle available : Bool) : Bool := validTitle && available

/-- Source: DL 194/2009 [corpo] art. 63 n.º 2 (vigor 1900-01-01). Last day to start supply: 5 business days
after receipt of the request (receipt day excluded). -/
def supplyDeadline (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 5

/-- Source: DL 194/2009 [corpo] art. 63 n.º 2 (vigor 1900-01-01). Supply started late, unless força maior. -/
def supplyLate (C : Cal) (receipt start : Nat) (forceMajeure : Bool) : Bool :=
  !forceMajeure && decide (supplyDeadline C receipt < start)

/-- Source: DL 194/2009 [corpo] art. 63 n.º 4 (vigor 1900-01-01). Monthly listing duty of the water gestora
when it is not responsible for wastewater and waste. -/
def listingDuty (waterGestoraRunsOthers : Bool) : Bool := !waterGestoraRunsOthers

/-- Source: DL 194/2009 [corpo] art. 63 n.º 4 (vigor 1900-01-01). Other services count as contracted from the
start of water supply unless they had an autonomous contract (then from that contract). -/
def otherServicesFrom (waterStart : Nat) (autonomousContract : Option Nat) : Nat :=
  autonomousContract.getD waterStart

/-- Source: DL 194/2009 [corpo] art. 63 n.º 5 (vigor 1900-01-01). Last day for the wastewater / waste gestoras
to send users the n.º 3 information: 30 days after the n.º 4 communication, unless agreed to be given at
signature. -/
def otherInfoDeadline (communication : Nat) : Nat := communication + 30

/-- Source: DL 194/2009 [corpo] art. 63 n.º 7 (vigor 1900-01-01). A refusal based on debts of a previous
occupant under a different contract is lawful only when the change of holder manifestly aims at not paying. -/
def priorDebtRefusalLawful (manifestEvasion : Bool) : Bool := manifestEvasion

/-! ## Art. 64 — denúncia -/

structure Denuncia where
  written : Bool
  vacating : Bool
  /-- day of the written communication -/
  notice : Nat
  /-- day the meter was read, if it was -/
  reading : Option Nat
  /-- reading impossible within 15 days for a reason imputable to the user -/
  userFault : Bool

/-- Source: DL 194/2009 [corpo] art. 64 n.º 1 (vigor 1900-01-01). Denúncia at any time for vacating, in writing. -/
def Denuncia.valid (d : Denuncia) : Bool := d.written && d.vacating

/-- Source: DL 194/2009 [corpo] art. 64 n.ºs 2–3 (vigor 1900-01-01). Day the denúncia takes effect: the reading
day if within 15 days; after that the user stays liable until the reading if the delay is imputable to them;
`none` = no effect yet / not regulated. -/
def Denuncia.effect (d : Denuncia) : Option Nat :=
  if !d.valid then none else
  match d.reading with
  | some r => if r ≤ d.notice + 15 then some r else if d.userFault then some r else none
  | none => none

theorem denuncia_silent_case :
    ∃ d : Denuncia, d.valid = true ∧ d.userFault = false ∧ d.reading.isSome ∧ d.effect = none :=
  ⟨⟨true, true, 0, some 20, false⟩, rfl, rfl, rfl, rfl⟩

/-! ## Art. 66 — metering instruments -/

/-- Source: DL 194/2009 [corpo] art. 66 n.º 7 (vigor 1900-01-01). The announced replacement period must not
exceed two hours. -/
def replacementWindowOk (minutes : Nat) : Bool := minutes ≤ 120

/-- Source: DL 194/2009 [corpo] art. 66 n.º 9 (vigor 1900-01-01). The gestora pays replacement / repair when
due to an anomaly not imputable to the user. -/
def gestoraPaysReplacement (anomaly imputableToUser : Bool) : Bool := anomaly && !imputableToUser

/-- Source: DL 194/2009 [corpo] art. 66 n.º 3 (vigor 1900-01-01). Extra cost of totalizer meters (installed at
the gestora's option) cannot be charged to the owners. -/
def chargeableToOwners (totalizer : Bool) (extraCost : Cents) : Cents := if totalizer then 0 else extraCost

/-! ## Art. 67 — reading, estimation, billing, transfers -/

/-- Source: DL 194/2009 [corpo] art. 67 n.º 1 (vigor 2023-08-22). Billing period in months (alternatives only
at the user's option). -/
def billingPeriodMonths : Nat := 1

/-- Consecutive gaps of a sorted list of reading months. -/
def gaps : List Nat → List Nat
  | a :: b :: t => (b - a) :: gaps (b :: t)
  | _ => []

/-- Source: DL 194/2009 [corpo] art. 67 n.º 2 (vigor 2023-08-22). At most 8 months between consecutive real
readings. -/
def gapOk (rs : List Nat) : Bool := (gaps rs).all (· ≤ 8)

/-- Source: DL 194/2009 [corpo] art. 67 n.º 2 (vigor 2023-08-22). At least two real readings in calendar year
`y` (months `12y … 12y+11`). -/
def twiceInYear (rs : List Nat) (y : Nat) : Bool := decide (2 ≤ (rs.filter (fun m => m / 12 == y)).length)

/-- Rolling reading of "duas vezes por ano": at least two readings in months `[t, t+12)`. -/
def twiceInWindow (rs : List Nat) (t : Nat) : Bool :=
  decide (2 ≤ (rs.filter (fun m => t ≤ m && m < t + 12)).length)

/-- The 8-month rule and the twice-a-year rule are independent under either reading of "por ano". -/
theorem reading_rules_independent :
    (gapOk [11, 19, 27] = true ∧ twiceInYear [11, 19, 27] 1 = false ∧ twiceInWindow [11, 19, 27] 12 = false) ∧
    (gapOk [0, 1, 12, 13] = false ∧ twiceInYear [0, 1, 12, 13] 0 = true ∧ twiceInYear [0, 1, 12, 13] 1 = true) := by
  decide

/-- Source: DL 194/2009 [corpo] art. 67 n.º 4 (vigor 2023-08-22). After two failed accesses due to the user's
unavailability the gestora must send a registered notice of a third visit with a window of ≤ 2 h. -/
def thirdVisitNoticeOk (failedByUser : Nat) (registered : Bool) (windowMinutes : Nat) (warnsSuspension : Bool) :
    Bool := decide (2 ≤ failedByUser) && registered && decide (windowMinutes ≤ 120) && warnsSuspension

/-- Source: DL 194/2009 [corpo] art. 67 n.º 5 (vigor 2023-08-22). The caducidade of debts for real consumption
does not run while reading is impossible for reasons imputable to the user. -/
def caducidadeRuns (readingBlockedByUser : Bool) : Bool := !readingBlockedByUser

inductive Estimate | lastTwoReadings | similarUsers
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 67 n.ºs 6–7 (vigor 2023-08-22). Estimation method when there is no
reading: a) average between the last two real readings; b) average of similar users in the municipality
last year, if no reading since installation; nothing if telemetry ensures the same effect (n.º 7).
`n` = real readings since installation; `countInstall` = the installation reading counts as a real one. -/
def estimateMethod (telemetry countInstall : Bool) (n : Nat) : Option Estimate :=
  if telemetry then none
  else if n = 0 then some .similarUsers
  else if n + (if countInstall then 1 else 0) ≥ 2 then some .lastTwoReadings
  else none

theorem estimate_gap_strict : estimateMethod false false 1 = none := rfl

theorem estimate_total_inclusive (n : Nat) : (estimateMethod false true n).isSome := by
  unfold estimateMethod; by_cases h : n = 0 <;> simp [h] <;> omega

/-- Source: DL 194/2009 [corpo] art. 67 n.º 6 a) (vigor 2023-08-22). Estimated volume for `days` days from two
real readings `v1` at day `t1` and `v2` at day `t2` (same unit as the readings; floor). -/
def estimateA (v1 t1 v2 t2 days : Nat) : Nat := (v2 - v1) * days / (t2 - t1)

/-- Services of the n.º 9 referred to by art. 67 n.º 12: n.º 9 is revoked (DL 69/2023 art. 54 b)), so the
consolidated text identifies none. -/
inductive Service | water | wastewater | waste
  deriving DecidableEq, Repr

def servicesReferredInN9 : List Service := []

/-- Source: DL 194/2009 [corpo] art. 67 n.º 12 (vigor 2023-08-22). Share (milli-percent) of each collected
invoice owed to the multimunicipal / intermunicipal gestora, literal reading of the reference to n.º 9. -/
def shareLiteral (s : Service) : Option Rate := if s ∈ servicesReferredInN9 then some 50000 else none

theorem n12_literal_empty (s : Service) : shareLiteral s = none := by
  cases s <;> rfl

/-- Source: DL 194/2009 [corpo] art. 67 n.ºs 12, 14 (vigor 2023-08-22). Amount (cents) to transfer for a
service the share applies to: 50 % of what was collected, but nothing beyond what is still owed (n.º 14). -/
def transferDue (collected owed alreadyPaid : Nat) : Nat := min (collected / 2) (owed - alreadyPaid)

/-- Source: DL 194/2009 [corpo] art. 67 n.ºs 15–16 (vigor 2023-08-22). The municipal gestora's residual debt
after the transfer: the transfer extinguishes only the amount transferred; unpaid invoices do not discharge it. -/
def residualDebt (collected owed alreadyPaid : Nat) : Nat :=
  owed - alreadyPaid - transferDue collected owed alreadyPaid

/-- Source: DL 194/2009 [corpo] art. 67 n.º 13 (vigor 2023-08-22). Transfer deadline: last day of the month of
collection. -/
def transferDeadline (collection : Date) : Date :=
  ⟨collection.y, collection.m, Date.daysInMonth collection.y collection.m⟩

theorem transfer_le_half (c o p : Nat) : transferDue c o p ≤ c / 2 := Nat.min_le_left _ _

theorem transfer_le_outstanding (c o p : Nat) : transferDue c o p ≤ o - p := Nat.min_le_right _ _

theorem residual_conserves (c o p : Nat) : transferDue c o p + residualDebt c o p = o - p := by
  unfold residualDebt; have := transfer_le_outstanding c o p; omega

/-- n.º 16: nothing collected, nothing transferred, the whole debt remains. -/
theorem nonpayment_keeps_liability (o p : Nat) : residualDebt 0 o p = o - p := by
  simp [residualDebt, transferDue]

/-! ## Art. 68 — complaints -/

/-- Source: DL 194/2009 [corpo] art. 68 n.º 1 (vigor 1900-01-01). A written complaint of metering error
suspends the payment period iff the user asks for the extraordinary meter check after being told the fee. -/
def paymentSuspended (writtenComplaint meteringError requestedCheck informedOfFee : Bool) : Bool :=
  writtenComplaint && meteringError && requestedCheck && informedOfFee

/-- Source: DL 194/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Last day to answer a written complaint:
22 business days, or a shorter legal / contractual period. -/
def complaintAnswerDeadline (C : Cal) (receipt : Nat) (shorter : Option Nat) : Nat :=
  addC C.biz receipt (min 22 (shorter.getD 22))

/-! ## Art. 69 — connection of buildings -/

/-- Source: DL 194/2009 [corpo] art. 69 n.ºs 1–3 (vigor 1900-01-01). A building must be connected to the public
system iff it has access to the service, has no duly licensed own system (n.º 3) and no simplified solution was
accepted by the gestora (n.º 2). -/
def mustConnect (hasAccess ownLicensedSystem simplifiedAccepted : Bool) : Bool :=
  hasAccess && !ownLicensedSystem && !simplifiedAccepted

/-- Source: DL 194/2009 [corpo] art. 69 n.º 8 (vigor 1900-01-01). Owners notified of the connection works at
least 30 days in advance. -/
def worksNoticeOk (notice worksStart : Nat) : Bool := decide (notice + 30 ≤ worksStart)

/-- Source: DL 194/2009 [corpo] art. 69 n.º 9 (vigor 1900-01-01). A connection (or change) is lawful iff done
by the gestora or authorised by it. -/
def connectionLawful (byGestora authorised : Bool) : Bool := byGestora || authorised

/-! ## Art. 70 — inspection -/

/-- Source: DL 194/2009 [corpo] art. 70 n.ºs 1–2 (vigor 1900-01-01). The owner must grant access iff there is a
ground (complaint, contamination / pollution risk, suspected fraud) and a registered (or equivalent) notice at
least 8 days before, with a window of at most 2 hours. -/
def accessDuty (complaint contamination fraud registered : Bool) (notice inspection windowMinutes : Nat) : Bool :=
  (complaint || contamination || fraud) && registered && decide (notice + 8 ≤ inspection) &&
    decide (windowMinutes ≤ 120)

/-! ## Art. 72 — coimas -/

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Paragraph of art. 72 under which the act falls. -/
inductive Offence | n1 | n2 | n3
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 72 n.ºs 1–4 (vigor 2023-08-22). Coima frame in cents: n.º 1 10 000–500 000 €
(legal persons only); n.º 2 1 500–3 740 € (natural) / 7 500–44 890 € (legal); n.º 3 200 000–2 500 000 €;
negligence halves both limits (n.º 4). -/
def frame : Offence → Person → (negligent : Bool) → Option Frame
  | o, p, neg =>
    let base : Option Frame := match o, p with
      | .n1, .coletiva => some ⟨1000000, 50000000⟩
      | .n1, .singular => none
      | .n2, .singular => some ⟨150000, 374000⟩
      | .n2, .coletiva => some ⟨750000, 4489000⟩
      | .n3, _ => some ⟨20000000, 250000000⟩
    if neg then base.map (fun f => ⟨f.lo / 2, f.hi / 2⟩) else base

theorem n1_no_natural (neg : Bool) : frame .n1 .singular neg = none := by cases neg <;> rfl

/-- Halving is exact (all bounds are even) and every frame stays non-empty. -/
theorem neg_frames_exact (o : Offence) (p : Person) :
    ∀ f ∈ frame o p false, ∃ g ∈ frame o p true, 2 * g.lo = f.lo ∧ 2 * g.hi = f.hi ∧ g.lo ≤ g.hi := by
  cases o <;> cases p <;> decide

/-- Art. 63 paragraphs that prohibit refusing a contract (only n.º 7). -/
def art63ProhibitsRefusal (n : Nat) : Bool := n == 7

/-- Source: DL 194/2009 [corpo] art. 72 n.º 1 e), m) (vigor 2023-08-22). A refusal to contract is a n.º 1
offence under e) when the service is available (art. 59), or under m) as worded ("em violação do disposto no
n.º 6 do artigo 63.º"). -/
def refusalSanctioned (available : Bool) (violatedParagraph : Nat) : Bool :=
  available || (violatedParagraph == 6 && art63ProhibitsRefusal violatedParagraph)

/-- m) as worded catches nothing, but every refusal of a contract the user had a right to (art. 63 n.º 1
requires availability) is still caught by e). -/
theorem refusal_still_sanctioned (title available : Bool) (n : Nat)
    (h : mayRequestContract title available = true) : refusalSanctioned available n = true := by
  cases title <;> cases available <;> simp_all [mayRequestContract, refusalSanctioned]

/-! ## Art. 75 — reference rates -/

/-- Source: DL 194/2009 [corpo] art. 75 n.ºs 1–2 (vigor 1900-01-01). The value to use (HICP variation or
10-year OT yield, milli-percent) is the most recent one published by Banco de Portugal by day `asOf`;
publications are `(day, value)`. -/
def latestPublished (pubs : List (Nat × Rate)) (asOf : Nat) : Option Rate :=
  (pubs.foldl (fun acc p => if p.1 ≤ asOf then
      match acc with
      | some q => if q.1 ≤ p.1 then some p else some q
      | none => some p
    else acc) none).map (·.2)

/-! ## Art. 78 — parishes and user associations -/

/-- Source: DL 194/2009 [corpo] art. 81 (vigor 1900-01-01). Entry into force: 1 January 2010. -/
def entryIntoForce : Date := ⟨2010, 1, 1⟩

/-- Source: DL 194/2009 [corpo] art. 78 n.º 1 (vigor 2023-08-22). Deadline for municipalities to end service by
parishes / user associations: five years from entry into force. -/
def phaseOutDeadline : Date := addMonths entryIntoForce 60

/-- Source: DL 194/2009 [corpo] art. 78 n.º 3 (vigor 2023-08-22). Infrastructure not transferred by the
deadline passes to the gestora designated by the municipality from this date. -/
def forcedTransferDate : Date := ⟨2024, 1, 1⟩

/-- Source: DL 194/2009 [corpo] art. 78 n.ºs 2–3 (vigor 2023-08-22). Indemnity (cents) owed on the forced
transfer: the net book value; nothing if the service was transferred in time. -/
def transferIndemnity (transferredInTime : Bool) (netBookValue : Cents) : Cents :=
  if transferredInTime then 0 else netBookValue

/-- Source: DL 194/2009 [corpo] art. 78 n.º 2 (vigor 2023-08-22). Until regularisation, parishes and user
associations must apply the municipal tariff. -/
def tariffCompliant (applied municipal : Cents) : Bool := applied == municipal

theorem phaseOut_dates : phaseOutDeadline = ⟨2015, 1, 1⟩ ∧ phaseOutDeadline < forcedTransferDate := by
  decide

/-! ## Art. 80 — application in time -/

/-- Publication date (DR n.º 161/2009, série I, 2009-08-20, as given in the DB header of the act). -/
def publication : Date := ⟨2009, 8, 20⟩

/-- Source: DL 194/2009 [corpo] art. 80 n.º 1 (vigor 2023-08-22). Date from which a provision applies to
municipal gestoras in direct or delegated management: entry into force for chapter VII and sector-information
rules, two years after publication otherwise. -/
def appliesToMunicipalFrom (chapterVIIorInfo : Bool) : Date :=
  if chapterVIIorInfo then entryIntoForce else addMonths publication 24

/-- Source: DL 194/2009 [corpo] art. 80 n.º 2 (vigor 2023-08-22). Deadline to adapt concessions and service
regulations: three years after publication. -/
def adaptationDeadline : Date := addMonths publication 36

/-- Source: DL 194/2009 [corpo] art. 80 n.º 4 (vigor 2023-08-22). The act does not apply to concession / partner
selection procedures under way at entry into force in which proposals had been submitted. -/
def procedureCovered (underWayAtEntry proposalsSubmitted : Bool) : Bool :=
  !(underWayAtEntry && proposalsSubmitted)

/-- Source: DL 194/2009 [corpo] art. 80 n.º 5 (vigor 2023-08-22). Existing gestoras implement the art. 8 n.º 5
systems within three years of entry into force. -/
def systemsDeadline : Date := addMonths entryIntoForce 36

/-- Source: DL 194/2009 [corpo] art. 80 n.º 3 (vigor 2023-08-22). What each art. 63 paragraph refers to, and the
information art. 80 n.º 3 tells gestoras to send users without a written contract ("referida no n.º 4"). -/
inductive Art63Info | contractConditions | newUsersListing | other
  deriving DecidableEq, Repr

def art63Info : Nat → Art63Info
  | 3 => .contractConditions
  | 4 => .newUsersListing
  | _ => .other

def art80n3Info : Art63Info := art63Info 4

/-- Finding (wrong reference only): n.º 4 of art. 63 is the listing for the other gestoras; the
information for the users is that of n.º 3. -/
theorem art80n3_literal_wrong_info :
    art80n3Info = .newUsersListing ∧ art80n3Info ≠ .contractConditions := by decide

/-- Chapter VII duties (art. 63–70) bound municipal gestoras about 19 months before the chapter VIII coimas. -/
theorem unsanctioned_window :
    appliesToMunicipalFrom true = ⟨2010, 1, 1⟩ ∧ appliesToMunicipalFrom false = ⟨2011, 8, 20⟩ ∧
    adaptationDeadline = ⟨2012, 8, 20⟩ ∧ systemsDeadline = ⟨2013, 1, 1⟩ := by decide

end Law.Acts.DL_194_2009.P014
