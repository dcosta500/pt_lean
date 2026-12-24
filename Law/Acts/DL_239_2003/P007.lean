import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 239/2003 — national road carriage of goods contract, batch 007

## Articles formalized ([decreto])
4-A (transport price: mandatory fuel reference price mentions, > 5 % fuel revision trigger for single and
multiple operations, imperative character, 30-day payment term after invoice), 12 (acceptance: reserves at
acceptance for apparent defects, 8 days for non-apparent ones, presumption of good condition),
13 (impossibility of performance: instructions, conservation, sale of perishables, cost reimbursement,
presumption that return is impossible at ≥ 30 % depreciation), 14 (right of retention: notice within 3 days of
the scheduled delivery date, action within 20 days of the notice), 19 (delay and deemed total loss),
23-A (waiting time: 2-hour maximum, start of the count, scheduling notice 24 / 48 / 72 hours),
23-B (waiting-time compensation, 10-hour cap and +25 % beyond, one-year limitation), 23-C (loading and
unloading: who performs it, non-driver qualified worker, driver exceptions, port-terminal priority after 2 hours),
23-G (contraordenações: coima frame for art. 4-A and gravity classes for art. 23-C), 23-I (40 / 60 split of the
coimas), 24 (one-year limitation and its start), 27 (entry into force 60 days after publication).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* [anexo] "Tabela": the hourly compensation table referred to by art. 23-B n.os 4 to 7 is shown only as
  "(ver documento original)". The hourly amount is therefore an input (`hourly`).
* Publication date 2003-10-04 is taken from the act's own DB header (Diário da República n.º 230/2003).

## Modelling choices and readings
* Days are `Nat` day numbers (any epoch, e.g. `Date.toDays`). "Dentro de k dias a contar de t" is the
  closed window ending on day t + k (start day excluded from the count). In `retentionValid` they
  are those of `Date.toDays`, because the ends pass.
* Art. 14 n.º 3: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The three days of n.º 2, for a notice out of court,
  pass only from a Sunday or holiday. The other reading: the application may be filed during the
  judicial holidays, so they are not equated to Sundays.
* Fuel prices are integers in any fixed unit (e.g. 1/1000 € per litre). "Alteração de amplitude superior a
  5 %" is read as |mean − p₀| > 5 % of p₀, where p₀ is the first term named in art. 4-A n.º 5 (the price of the
  day before the contract / operation); the mean is compared exactly (no division).
* Waiting times are in minutes; compensation is billed per "hora ou fração" (ceiling) after deducting the
  2 hours. Art. 23-B n.º 5 / 7 ("acrescidos de 25 % até ao final") has two readings: (A) once the paralysis
  exceeds 10 hours every hour is paid at 125 %; (B) the first 10 hours at 100 %, only the later hours at
  125 %. Both are encoded; the 10-hour threshold is read, like n.º 4, as excluding the 2 waiting hours.
* Matters left to judgment (whether a defect is apparent, "medidas mais adequadas", "facilidades razoáveis",
  exceptional situations of art. 23-A n.º 6, "motivo de força maior") are Bool inputs.
* Art. 4-A n.º 1 is an open list of price factors ("pelo menos"); it is recorded as a structure of required
  factors and is not otherwise decidable.

## Findings
* Arts. 19 n.º 2 and 24 n.º 2: with an agreed delivery term, total loss is deemed only when the
  goods are not delivered «nos sete dias seguintes ao termo do prazo convencionado», but the
  one-year limitation for total loss always runs from the «30.º dia posterior à aceitação da
  mercadoria». For any agreed term over 23 days the limitation starts before the loss is deemed
  (`prescription_starts_before_loss_deemed`). DL 57/2021, which amended art. 24 according to the DB
  note, is not in the DB.

## Notes (not findings)
* `prescription_expires_before_loss_deemed` is not a finding: by the letter of art. 24 n.º 2 alone,
  with an agreed term of 390 days or more the year would end before the loss is deemed. The general
  rule of the Código Civil, art. 306 n.º 1, «O prazo da prescrição começa a correr quando o direito
  puder ser exercido», supports the reading in which the claim is not barred before it exists.
* Art. 4-A n.º 7 reads "salvo se prazo superior não resultar de disposição contratual": taken literally the
  30-day term would apply only when the contract sets a longer one. The evident meaning (30 days unless the
  contract sets a longer term) is encoded as `paymentDue`; the literal text is `paymentDueLiteral`, and the
  two never coincide (`payment_readings_differ`). Since art. 23-G n.º 1
  punishes breach of n.º 7, the slip matters for the coima, but the literal reading is self-defeating.
* Art. 19: without an agreed term, delay starts after day 7 and total loss after day 15 (8 days later); with an
  agreed term, total loss comes 7 days after the term (`loss_gap_asymmetry`). Harmless asymmetry.
* Art. 23-B n.º 4 grants compensation for the first 10 hours only for a cause "respeitante ao expedidor ou ao
  destinatário", n.º 5 beyond 10 hours for any cause "não imputável ao transportador"; under reading (B) a
  cause attributable to no one gives compensation only after the 10th hour (`no_one_at_fault_first_hours_unpaid`).
  Reading (A) has a cliff at 10 hours (`readingA_cliff`).
* Art. 4-A n.os 8 and 9 are revoked.

## Left out
Art. 23-G n.os 2 to 4 refer to the gravity scale of the Código do Trabalho (n.º 6); the amounts are
not in the batch and are not encoded. N.º 4 (arts. 23-D and 23-E) is outside the batch.
-/

namespace Law.Acts.DL_239_2003.P007

open Law
open Law.Prazos (calendario ccEnd ccEndJuizo roll_mono)

/-! ## Art. 4-A — transport price -/

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 1 (vigor 2021-09-11). Factors the price must at least be
based on (open list). -/
structure PriceFactors where
  carrierService : Bool
  loadingTime : Bool
  transportTime : Bool
  fuelReference : Bool

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 1 (vigor 2021-09-11). All minimum factors are taken into
account. -/
def priceFactorsOk (f : PriceFactors) : Bool :=
  f.carrierService && f.loadingTime && f.transportTime && f.fuelReference

/-- Documentary data relevant to art. 4-A n.os 2 to 4. -/
structure PriceDocs where
  writtenContract : Bool
  contractStatesFuelRef : Bool
  contractStatesFuelType : Bool
  guideStatesFuelRef : Bool
  invoiceStatesFuelCost : Bool
  /-- fuel reference taken from the DGEG average public price of the preceding days -/
  refFromDGEG : Bool

/-- Source: DL 239/2003 [decreto] art. 4-A n.os 2 3 4 (vigor 2021-09-11). Written contract: it must state
the fuel reference price and fuel type; no written contract: the DGEG reference applies, the transport guide
states it and the invoice states the effective fuel cost. -/
def priceDocsOk (d : PriceDocs) : Bool :=
  if d.writtenContract then d.contractStatesFuelRef && d.contractStatesFuelType
  else d.refFromDGEG && d.guideStatesFuelRef && d.invoiceStatesFuelCost

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 6 (vigor 2021-09-11). N.os 2 to 5 are imperative: a
contractual waiver has no effect, so compliance is judged on the statutory rule whatever the contract says. -/
def priceDocsOkUnderContract (d : PriceDocs) (_waiverClause : Bool) : Bool := priceDocsOk d

/-- The 5 % trigger: `100 · |sum − n·p₀| > 5 · n · p₀`, i.e. |mean − p₀| > 5 % of p₀ (n = number of
prices in the averaging period, `sum` their total). -/
def changeAbove5 (p0 : Int) (prices : List Int) : Bool :=
  let n : Int := prices.length
  let s : Int := prices.sum
  decide (n > 0) && decide (100 * (s - n * p0).natAbs > 5 * n * p0)

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 5 a) (vigor 2021-09-11). Single operation: compare the
reference price of the day before the contract (`fuel day₀`) with the mean over the days from the day before
the contract to the day before the operation. -/
def reviseSingle (fuel : Nat → Int) (contractDay opDay : Nat) : Bool :=
  let first := contractDay - 1
  let last := opDay - 1
  changeAbove5 (fuel first) ((List.range (last + 1 - first)).map (fun i => fuel (first + i)))

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 5 b) (vigor 2021-09-11). Several operations: the anchor is
the day before the last earlier operation that triggered an update, or, if none (or first operation), the day
before the contract; compare the reference price of the day before the current operation with the mean over
the period from the anchor to that day. -/
def anchorDay (contractDay : Nat) (lastUpdatingOp : Option Nat) : Nat :=
  match lastUpdatingOp with
  | some d => d - 1
  | none => contractDay - 1

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 5 b) (vigor 2021-09-11). Revision trigger for one operation
of a multi-operation contract. -/
def reviseMulti (fuel : Nat → Int) (contractDay : Nat) (lastUpdatingOp : Option Nat) (opDay : Nat) : Bool :=
  let a := anchorDay contractDay lastUpdatingOp
  let cur := opDay - 1
  changeAbove5 (fuel cur) ((List.range (cur + 1 - a)).map (fun i => fuel (a + i)))

/-- A mean exactly 5 % above the base does not trigger the revision ("superior a"); just above it does. -/
theorem exactly_five_percent_no_revision :
    changeAbove5 100 [100, 110] = false ∧ changeAbove5 100 [100, 111] = true := by decide

/-- Source: DL 239/2003 [decreto] art. 4-A n.º 7 (vigor 2021-09-11). Payment due within 30 days of the
invoice, unless the contract sets a longer term (evident reading). -/
def paymentDue (invoiceDay : Nat) (contractTerm : Option Nat) : Nat :=
  match contractTerm with
  | some t => if t > 30 then invoiceDay + t else invoiceDay + 30
  | none => invoiceDay + 30

/-- Literal reading of "salvo se prazo superior não resultar de disposição contratual": the 30-day
maximum applies only where a longer contractual term exists; otherwise there is no statutory maximum
(`none`). Kept only to show the drafting slip. -/
def paymentDueLiteral (invoiceDay : Nat) (contractTerm : Option Nat) : Option Nat :=
  match contractTerm with
  | some t => if t > 30 then some (invoiceDay + 30) else none
  | none => none

theorem payment_readings_differ (i : Nat) (c : Option Nat) :
    paymentDueLiteral i c ≠ some (paymentDue i c) := by
  cases c with
  | none => simp [paymentDueLiteral]
  | some t =>
    by_cases h : t > 30
    · simp [paymentDueLiteral, paymentDue, h]; omega
    · simp [paymentDueLiteral, h]

/-! ## Art. 12 — acceptance by the consignee -/

/-- Source: DL 239/2003 [decreto] art. 12 n.os 2 3 (vigor 1900-01-01). Reserves are in time: apparent
defect (or packaging defect) — at the moment of acceptance; non-apparent defect — written, reasoned and
communicated within 8 days from acceptance. -/
def reservesInTime (apparent : Bool) (acceptDay : Nat) (reserveDay : Option Nat)
    (writtenReasoned : Bool) : Bool :=
  match reserveDay with
  | none => false
  | some r => if apparent then r == acceptDay else writtenReasoned && acceptDay ≤ r && r ≤ acceptDay + 8

/-- Source: DL 239/2003 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Rebuttable presumption that the goods
were in good condition when the consignee neither checked them jointly with the carrier nor made timely
reserves. -/
def presumedGoodCondition (jointCheck : Bool) (apparent : Bool) (acceptDay : Nat)
    (reserveDay : Option Nat) (writtenReasoned : Bool) : Bool :=
  !jointCheck && !reservesInTime apparent acceptDay reserveDay writtenReasoned

/-- A reserve on an apparent defect made the day after acceptance is late, while the same reserve on a
non-apparent defect is in time. -/
theorem apparent_reserve_must_be_immediate (a : Nat) :
    reservesInTime true a (some (a + 1)) true = false ∧
    reservesInTime false a (some (a + 1)) true = true := by
  simp [reservesInTime]

/-! ## Art. 13 — impossibility of performance -/

/-- Source: DL 239/2003 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Return to the shipper is presumed
impossible when the time it needs could depreciate the goods by at least 30 % of their value (declared value,
or the value computed under art. 23 — an input here). -/
def returnPresumedImpossible (value depreciation : Cents) : Bool :=
  decide (100 * depreciation ≥ 30 * value)

/-- Source: DL 239/2003 [decreto] art. 13 n.os 1 2 3 (vigor 1900-01-01). What the carrier must / may do when
performance is impossible on the agreed terms. -/
inductive ImpossibilityStep
  | askInstructions      -- n.º 1 (shipper, or consignee if so agreed)
  | conserve             -- n.º 2: no timely instructions and return impossible
  | returnGoods          -- return to the shipper remains possible
  | maySell              -- n.º 3: perishables
  deriving DecidableEq, Repr

/-- Source: DL 239/2003 [decreto] art. 13 n.os 1 2 3 (vigor 1900-01-01). Next step: ask for instructions;
if none arrive in time and return is impossible, conserve (and, for perishables, the carrier may sell, the
proceeds going to the shipper). -/
def impossibilityStep (instructionsInTime returnPossible perishable : Bool) : ImpossibilityStep :=
  if instructionsInTime then .askInstructions
  else if returnPossible then .returnGoods
  else if perishable then .maySell
  else .conserve

/-- Source: DL 239/2003 [decreto] art. 13 n.º 4 (vigor 1900-01-01). The carrier is reimbursed the costs of
instructions, return, conservation or sale, unless they result from the carrier's own fault. -/
def reimbursable (cost : Cents) (carrierFault : Bool) : Cents :=
  if carrierFault then 0 else cost

theorem depreciation_threshold (v : Cents) :
    returnPresumedImpossible v (3 * v / 10 + 1) = true := by
  unfold returnPresumedImpossible Cents at *
  simp; omega

/-! ## Art. 14 — right of retention -/

/-- Source: DL 239/2003 [decreto] art. 14 n.os 1 2 3 (vigor 1900-01-01). Retention is validly exercised for
due transport credits when the consignee and the shipper (if different persons) are notified within the
3 days following the scheduled delivery date, and the action is brought within 20 days of the notice. -/
def retentionValid (creditDue : Bool) (scheduledDelivery : Nat) (notifiedConsignee : Option Nat)
    (sameParty : Bool) (notifiedShipper : Option Nat) (actionDay : Option Nat) : Bool :=
  let inWin (d : Option Nat) := match d with
    | some n => decide (n ≤ ccEnd calendario scheduledDelivery 3)
    | none => false
  let lastNotice := match notifiedConsignee, notifiedShipper with
    | some a, some b => if sameParty then a else max a b
    | some a, none => a
    | none, some b => b
    | none, none => 0
  creditDue && inWin notifiedConsignee && (sameParty || inWin notifiedShipper) &&
    (match actionDay with
     | some x => decide (x ≤ ccEndJuizo calendario lastNotice 20)
     | none => false)

/-- Notice of 7 July 2025: the twenty days end on the 27th, in the judicial holidays, and the last
day is 1 September. Delivery due on Thursday, 3 July 2025: the last day for the notice is Monday the
7th. -/
example : [(⟨2025, 9, 1⟩ : Date), ⟨2025, 9, 2⟩].map (fun d => retentionValid true
      (Date.toDays ⟨2025, 7, 4⟩) (some (Date.toDays ⟨2025, 7, 7⟩)) true none (some d.toDays)) =
      [true, false] ∧
    [(⟨2025, 7, 7⟩ : Date), ⟨2025, 7, 8⟩].map (fun d => retentionValid true
      (Date.toDays ⟨2025, 7, 3⟩) (some d.toDays) true none (some d.toDays)) = [true, false] := by
  decide +kernel

/-- The latest possible day for the action: twenty days after the last day for the notice, passed.
-/
theorem retention_action_latest (s c x : Nat)
    (h : retentionValid true s (some c) true none (some x) = true) :
    x ≤ ccEndJuizo calendario (ccEnd calendario s 3) 20 := by
  simp [retentionValid] at h
  exact Nat.le_trans h.2 (roll_mono _ (Nat.add_le_add_right h.1 _))

/-! ## Art. 19 — delay and total loss -/

/-- Source: DL 239/2003 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Delivery due: the agreed term, or 7 days
after the carrier's acceptance of the goods. -/
def dueDay (acceptDay : Nat) (agreed : Option Nat) : Nat :=
  match agreed with
  | some d => d
  | none => acceptDay + 7

/-- Source: DL 239/2003 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Total loss is deemed when the goods are
not delivered within 7 days after the agreed term or, without a term, within 15 days of acceptance; this is
the first day on which the loss is deemed. -/
def lossDeemedDay (acceptDay : Nat) (agreed : Option Nat) : Nat :=
  match agreed with
  | some d => d + 7 + 1
  | none => acceptDay + 15 + 1

inductive DeliveryStatus | onTime | delayed | totalLoss
  deriving DecidableEq, Repr

/-- Source: DL 239/2003 [decreto] art. 19 n.os 1 2 (vigor 1900-01-01). Status given the delivery day
(`none` = not delivered), observed on day `today`. -/
def deliveryStatus (acceptDay : Nat) (agreed : Option Nat) (delivered : Option Nat) (today : Nat) :
    DeliveryStatus :=
  match delivered with
  | some d =>
    if d ≥ lossDeemedDay acceptDay agreed then .totalLoss
    else if d > dueDay acceptDay agreed then .delayed else .onTime
  | none =>
    if today ≥ lossDeemedDay acceptDay agreed then .totalLoss
    else if today > dueDay acceptDay agreed then .delayed else .onTime

/-- First day of deemed loss minus last on-time day: 9 without a term (8 days of mere delay), 8 with an
agreed term (7 days of mere delay). -/
theorem loss_gap_asymmetry (a t : Nat) :
    lossDeemedDay a none - dueDay a none = 9 ∧ lossDeemedDay a (some t) - dueDay a (some t) = 8 := by
  simp [lossDeemedDay, dueDay]; omega

/-! ## Art. 24 — limitation -/

/-- How the carriage ended, for art. 24 n.º 2. -/
inductive Outcome
  | delivered (day : Nat)
  | returned (day : Nat)
  | totalLoss

/-- Source: DL 239/2003 [decreto] art. 24 n.º 2 (vigor 1900-01-01). The one-year period runs from delivery
to the consignee, from return to the shipper or, in case of total loss, from the 30th day after acceptance. -/
def prescriptionStart (acceptDay : Nat) : Outcome → Nat
  | .delivered d => d
  | .returned d => d
  | .totalLoss => acceptDay + 30

/-- Source: DL 239/2003 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Claim time-barred on `day` (one year,
given as a number of days `yearLen` ∈ {365, 366} for the year concerned). -/
def timeBarred (acceptDay : Nat) (o : Outcome) (yearLen day : Nat) : Bool :=
  day > prescriptionStart acceptDay o + yearLen

/-- Finding: with an agreed term over 23 days the limitation for total loss starts before the loss is
deemed under art. 19 n.º 2. -/
theorem prescription_starts_before_loss_deemed (a t : Nat) (h : t > a + 23) :
    prescriptionStart a .totalLoss < lossDeemedDay a (some t) := by
  simp [prescriptionStart, lossDeemedDay]; omega

/-- Not a finding: by the letter of art. 24 n.º 2 alone, for either year length, with an agreed term
of 390 days or more the year ends before the loss is deemed. Código Civil art. 306 n.º 1 supports
the opposite result (see the header). -/
theorem prescription_expires_before_loss_deemed (a t yl : Nat) (h : t ≥ a + 390) (hy : yl ≤ 366) :
    timeBarred a .totalLoss yl (lossDeemedDay a (some t)) = true := by
  simp [timeBarred, prescriptionStart, lossDeemedDay]; omega

/-- Without an agreed term the order is coherent: loss deemed on day 16, limitation from day 30. -/
theorem no_term_coherent (a : Nat) :
    lossDeemedDay a none < prescriptionStart a .totalLoss := by
  simp [lossDeemedDay, prescriptionStart]

/-! ## Art. 23-A — waiting time -/

/-- Source: DL 239/2003 [decreto] art. 23-A n.º 2 (vigor 1900-01-01). Maximum waiting time per loading or
unloading operation, initial plus final waiting, in minutes. -/
def maxWaitMinutes : Nat := 120

/-- Source: DL 239/2003 [decreto] art. 23-A n.os 2 3 7 (vigor 1900-01-01). Minute from which waiting is
counted: the agreed / scheduled time; without one, the vehicle's registration in the system (except deliveries
to shops: `none`); if the driver arrives early or while the site is closed and the client had told the
carrier the opening hours, only from the new scheduled time. -/
def waitStart (scheduled : Option Nat) (registration : Nat) (shopDelivery : Bool)
    (hoursInformed earlyOrClosed : Bool) (newSchedule : Option Nat) : Option Nat :=
  if hoursInformed && earlyOrClosed then newSchedule
  else match scheduled with
    | some t => some t
    | none => if shopDelivery then none else some registration

/-- Source: DL 239/2003 [decreto] art. 23-A n.º 4 (vigor 1900-01-01). Waiting time
counted (minutes): from the start to the end of waiting, excluding the loading time itself unless the parties
agreed otherwise. -/
def waitingMinutes (start endWait loadingMinutes : Nat) (loadingIncluded : Bool) : Nat :=
  let raw := endWait - start
  if loadingIncluded then raw else raw - loadingMinutes

/-- Source: DL 239/2003 [decreto] art. 23-A n.º 8 (vigor 1900-01-01) and art. 23-B n.os 3 8 (vigor 1900-01-01).
The 2-hour maximum applies unless an existing contract provides otherwise, the goods are perishables that can
be scheduled at under 24 hours, or the site is a factory installation where origin and destination are port
terminals, or a solid-bulk or multipurpose terminal. -/
def maxWaitApplies (existingContrary perishableShort portFactory bulkTerminal : Bool) : Bool :=
  !existingContrary && !perishableShort && !portFactory && !bulkTerminal

inductive Route | national | portugalSpain | otherInternational
  deriving DecidableEq, Repr

/-- Source: DL 239/2003 [decreto] art. 23-A n.º 5 (vigor 1900-01-01). Required scheduling notice in hours:
24 national, 48 Portugal–Spain, 72 other international. -/
def noticeHours : Route → Nat
  | .national => 24
  | .portugalSpain => 48
  | .otherInternational => 72

/-- Source: DL 239/2003 [decreto] art. 23-A n.os 5 6 (vigor 1900-01-01). Scheduling is in time if made with
the required notice; for dangerous goods on national or Portugal–Spain routes, scheduling on the preceding
working day suffices; exceptional situations (rupture, urgent or technical interventions, safety) excuse
the notice. -/
def schedulingOk (r : Route) (dangerous : Bool) (noticeGiven : Nat) (onPrecedingWorkingDay : Bool)
    (exceptional : Bool) : Bool :=
  exceptional || noticeGiven ≥ noticeHours r ||
    (dangerous && r != .otherInternational && onPrecedingWorkingDay)

theorem notice_increasing :
    noticeHours .national < noticeHours .portugalSpain ∧
    noticeHours .portugalSpain < noticeHours .otherInternational := by decide

/-! ## Art. 23-B — waiting-time compensation -/

/-- Hours or fractions beyond the 2 waiting hours (ceiling). -/
def billedHours (waitMin : Nat) : Nat := (waitMin - 120 + 59) / 60

/-- Source: DL 239/2003 [decreto] art. 23-B n.º 4 (vigor 1900-01-01). Up to 10 hours: table amount per hour
or fraction beyond the 2 waiting hours, capped at 10 hours, for a cause relating to the shipper or the
consignee. -/
def compUpTo10 (hourly : Cents) (waitMin : Nat) : Cents := hourly * (min (billedHours waitMin) 10 : Nat)

/-- Source: DL 239/2003 [decreto] art. 23-B n.os 4 5 6 7 (vigor 1900-01-01). Reading (A): once the paralysis
exceeds 10 hours (beyond the 2), every hour or fraction is paid at the table amount + 25 % (in 1/100 cent:
amounts × 100). Applies symmetrically to the carrier's own delay (n.os 6 7). -/
def compReadingA (hourly : Cents) (waitMin : Nat) (shipperSide notCarrierSide : Bool) : Int :=
  let h := billedHours waitMin
  if h > 10 then (if notCarrierSide then hourly * h * 125 else 0)
  else if shipperSide then hourly * h * 100 else 0

/-- Source: DL 239/2003 [decreto] art. 23-B n.os 4 5 6 7 (vigor 1900-01-01). Reading (B): the first 10 hours
at the table amount (n.º 4, cause relating to shipper / consignee), the later hours at + 25 % (n.º 5, cause not
imputable to the carrier). Amounts × 100. -/
def compReadingB (hourly : Cents) (waitMin : Nat) (shipperSide notCarrierSide : Bool) : Int :=
  let h := billedHours waitMin
  (if shipperSide then hourly * (min h 10 : Nat) * 100 else 0) +
  (if notCarrierSide then hourly * (h - 10 : Nat) * 125 else 0)

/-- Reading (A) has a cliff: from 10 to 11 billed hours the amount jumps from 1000·r to 1375·r
(+375 hundredths of the hourly amount instead of +125). -/
theorem readingA_cliff (r : Cents) :
    compReadingA r (120 + 600) true true = r * 10 * 100 ∧
    compReadingA r (120 + 660) true true = r * 11 * 125 := by
  simp [compReadingA, billedHours]

/-- The two readings coincide up to 10 hours and differ beyond (for a positive hourly amount). -/
theorem readings_differ_beyond_10 (r : Cents) (hr : 0 < r) (w : Nat) (hw : billedHours w > 10) :
    compReadingB r w true true < compReadingA r w true true := by
  obtain ⟨k, hk⟩ : ∃ k, billedHours w = 11 + k := ⟨billedHours w - 11, by omega⟩
  have hm : min (11 + k) 10 = 10 := by omega
  have hs : 11 + k - 10 = k + 1 := by omega
  simp only [compReadingA, compReadingB, hk, hm, hs, if_true, show 11 + k > 10 by omega]
  unfold Cents at *
  push_cast
  simp only [Int.mul_add, Int.add_mul]
  omega

/-- Under reading (B), a cause imputable to no one (not the carrier, nor the shipper / consignee) yields
nothing for the first 10 hours. -/
theorem no_one_at_fault_first_hours_unpaid (r : Cents) (w : Nat) (hw : billedHours w ≤ 10) :
    compReadingB r w false true = 0 := by
  have h0 : billedHours w - 10 = 0 := by omega
  simp [compReadingB, h0]

/-- Source: DL 239/2003 [decreto] art. 23-B n.º 9 (vigor 1900-01-01). The compensation claim prescribes one
year after the loading or unloading operation (`yearLen` days). -/
def waitClaimBarred (opDay yearLen day : Nat) : Bool := day > opDay + yearLen

/-! ## Art. 23-C — loading and unloading -/

inductive Party | shipper | consignee | carrier
  deriving DecidableEq, Repr

/-- Source: DL 239/2003 [decreto] art. 23-C n.os 1 3 6 (vigor 1900-01-01). Who performs (and bears damage
from) loading / unloading: the shipper for loading, the consignee for unloading, the carrier if an express
contractual clause makes it responsible. -/
def performer (isLoading carrierByContract : Bool) : Party :=
  if carrierByContract then .carrier else if isLoading then .shipper else .consignee

/-- Data of one loading / unloading operation. -/
structure Operation where
  byDriver : Bool
  qualifiedNonDriver : Bool
  /-- CCT allows the driver: distribution to shops, removals, door-to-door (n.º 4 a)) -/
  cctDistribution : Bool
  /-- CCT allows the driver: fuels, bulk, car transporters, with training and equipment (n.º 4 b)) -/
  cctSpecialised : Bool
  shopUnloading : Bool
  otherPersonPresent : Bool
  outsideHours : Bool
  representativesPresent : Bool
  meansProvided : Bool

/-- Source: DL 239/2003 [decreto] art. 23-C n.os 1 2 3 4 (vigor 1900-01-01). Who handles the goods: a
qualified non-driver worker, or the driver within the CCT cases. -/
def workerOk (o : Operation) : Bool :=
  if o.byDriver then o.cctDistribution || o.cctSpecialised else o.qualifiedNonDriver

/-- Source: DL 239/2003 [decreto] art. 23-C n.os 5 7 10 (vigor 1900-01-01). Shop unloading by the driver needs
another person present; when the driver loads, the shipper / consignee provides the means; outside opening
hours representatives must accompany. -/
def conditionsOk (o : Operation) : Bool :=
  (!(o.byDriver && o.shopUnloading) || o.otherPersonPresent) &&
  (!o.byDriver || o.meansProvided) &&
  (!o.outsideHours || o.representativesPresent)

/-- Source: DL 239/2003 [decreto] art. 23-C n.º 11 (vigor 1900-01-01). Port container terminal: priority
unloading when the pre-announced reception waits more than 2 hours (meal hours excluded) for a reason not
attributable to the carrier or its client, save force majeure. -/
def terminalPriority (announced : Bool) (waitMin mealMin : Nat) (carrierOrClientCause forceMajeure : Bool) :
    Bool :=
  announced && decide (waitMin - mealMin > 120) && !carrierOrClientCause && !forceMajeure

/-! ## Art. 23-G — contraordenações -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 239/2003 [decreto] art. 23-G n.º 1 (vigor 1900-01-01). Coima for breach of art. 4-A n.os 2
to 5 and 7 (very serious): € 1 250 – 3 740 (natural person) or € 5 000 – 15 000 (legal person), in cents. -/
def coima4A (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (500000, 1500000) else (125000, 374000)

/-- Source: DL 239/2003 [decreto] art. 23-G n.os 2 3 (vigor 1900-01-01). Gravity of a breach of art. 23-C
n.º k: n.os 1 to 3 very serious, n.os 5, 7, 8 and 10 serious; other numbers are not punished here. -/
def gravity23C (k : Nat) : Option Gravity :=
  if 1 ≤ k ∧ k ≤ 3 then some .muitoGrave
  else if k = 5 ∨ k = 7 ∨ k = 8 ∨ k = 10 then some .grave
  else none

/-- Source: DL 239/2003 [decreto] art. 23-G n.º 1 (vigor 1900-01-01). Breach of art. 4-A n.º k is punished:
n.os 2 to 5 and 7 (n.º 1, the price factors, and n.º 6 are not). -/
def punished4A (k : Nat) : Bool := (2 ≤ k && k ≤ 5) || k == 7

/-- The legal-person frame lies entirely above the natural-person frame. -/
theorem coima_frames_disjoint : (coima4A false).2 < (coima4A true).1 := by decide

/-- Art. 23-C n.º 4 (driver exceptions), 6, 9 and 11 carry no coima under art. 23-G. -/
theorem unpunished_23C : gravity23C 4 = none ∧ gravity23C 6 = none ∧ gravity23C 9 = none ∧
    gravity23C 11 = none := by decide

/-! ## Art. 23-I — distribution of the coimas -/

/-- Source: DL 239/2003 [decreto] art. 23-I (vigor 1900-01-01). Shares in milli-percent: 40 % to the
authority that issued the notice (IMT or ACT), 60 % to the State. -/
def shareAuthority : Rate := 40000
/-- Source: DL 239/2003 [decreto] art. 23-I (vigor 1900-01-01). State share, 60 %. -/
def shareState : Rate := 60000

theorem shares_complete : shareAuthority + shareState = 100000 := by decide

/-! ## Art. 27 — entry into force -/

/-- Publication date (DR n.º 230/2003, Série I-A, 2003-10-04). -/
def publication : Date := ⟨2003, 10, 4⟩

/-- Source: DL 239/2003 [decreto] art. 27 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entry_into_force_date : entryIntoForce = ⟨2003, 12, 3⟩ := by decide +kernel

end Law.Acts.DL_239_2003.P007
