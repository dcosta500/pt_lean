import Law.Common

/-!
# DL 61/2013 (troca de informações em matéria fiscal), batch 003

## Formalized (ctx `decreto`)
arts. 4-R, 5, 6, 6-A, 6-F.

## Modelling choices and readings
* Months: `addMonths` adds calendar months and clamps the day to the last day of the target month (art. 279 CC style);
  `addMonths_mono` shows that a longer period never ends earlier. "A contar da data da receção" is read as: the
  period ends on `addMonths receipt n`.
* Dias úteis (art. 5 n.º 7): the business-day calendar is an input (`isBD : Nat → Bool` on day numbers
  `Law.Date.toDays`); `addBD` counts forward and is only meaningful when 7 business days occur within the fuel given.
* Art. 5 n.º 8-10: the answer period is 3 months, or 2 months when the information is already available; n.º 9 lets
  the two authorities agree another date (input); n.º 10: the periods restart only if the requesting authority was
  notified of the gaps within one month of receipt (a reading: the text says "caso em que"), and the anchor is then the
  date of receipt of the additional information (the period "starts running the following day", the same convention
  as "a contar da data da receção").
* Art. 6: only the rules with a decidable content are encoded: the list of income types (n.º 1) and the duty
  (n.º 1, 2), the two reporting deadlines (n.º 7), the cross-border ruling scope (n.º 10-11, 25, 26), the fields
  withheld from the Commission (n.º 13), the 7-day acknowledgment (n.º 14), NIF (n.º 19), minimum number of income types
  to be reported (n.º 20-21), the fiat-currency rule (n.º 30-32) and the Pillar Two disclosure approach (n.º 33-34).
  n.º 11 "exceda 1 500 000 €" is strict and "após 1 de janeiro de 2026" excludes 2026-01-01 itself. The n.º 26
  carve-out ("não obstante ... alínea b)") is applied only to the residence limb b), not to the amount limb a).
  n.º 25: the amount of a series of operations counts each asset once (identical (asset, value) pairs are one asset).
  n.º 34 is applied to a jurisdiction that would receive under n.º 33 c) i) with a zero UTPR share, and a UPE
  jurisdiction (n.º 33 d)) still receives everything.
* Art. 6-A n.º 2: for third-country bilateral or multilateral APAs the text covers "instrument forbids disclosure"
  (excluded) and "instrument allows disclosure and the third country consents" (spontaneous); it says nothing about
  "allows but no consent" (`third_country_gap`). This mirrors the directive and is not reported as a finding.

## Findings
None.

## Left out
Art. 4-R n.º 1 a), b), e) (pure definitions needing external concepts) except g) and h); art. 5 n.º 2, 5 (relevance,
"as if on own initiative"); art. 6 n.º 3-6, 8, 9, 12, 15-18, 22-24, 27-29 (lists of data items and
cross-references), art. 6 n.º 31 only as a conjunction of Bool inputs; art. 6-F "sem demora injustificada" has no
number and is not modelled as a date.
-/

namespace Law.Acts.DL_61_2013.P003

open Law (Cents)

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the length of the target month. -/
def addMonths (t : Law.Date) (k : Nat) : Law.Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Law.Date.daysInMonth y m)⟩

theorem dim_le (y m : Nat) : Law.Date.daysInMonth y m ≤ 31 := by
  unfold Law.Date.daysInMonth
  split <;> (try split) <;> omega

/-- A longer number of months never gives an earlier date. -/
theorem addMonths_mono (t : Law.Date) {a b : Nat} (h : a ≤ b) :
    (addMonths t a).key ≤ (addMonths t b).key := by
  have h1 := dim_le ((t.y * 12 + (t.m - 1) + a) / 12) ((t.y * 12 + (t.m - 1) + a) % 12 + 1)
  have h2 := dim_le ((t.y * 12 + (t.m - 1) + b) / 12) ((t.y * 12 + (t.m - 1) + b) % 12 + 1)
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · exact Nat.le_refl _
  · simp only [addMonths, Law.Date.key]
    omega

/-- Count `n` business days forward from day number `t` (`isBD` says which day numbers are dias úteis); `fuel` bounds the
search. -/
def addBD (isBD : Nat → Bool) : Nat → Nat → Nat → Nat
  | 0, _, t => t
  | f + 1, n, t => if n = 0 then t else addBD isBD f (if isBD (t + 1) then n - 1 else n) (t + 1)

theorem addBD_allBD : ∀ (f n t : Nat), n ≤ f → addBD (fun _ => true) f n t = t + n := by
  intro f
  induction f with
  | zero => intro n t h; simp [addBD]; omega
  | succ f ih =>
    intro n t h
    by_cases hn : n = 0
    · simp [addBD, hn]
    · simp [addBD, hn]
      rw [ih (n - 1) (t + 1) (by omega)]
      omega

theorem addBD_ge (isBD : Nat → Bool) : ∀ (f n t : Nat), t ≤ addBD isBD f n t := by
  intro f
  induction f with
  | zero => intro n t; simp [addBD]
  | succ f ih =>
    intro n t
    simp only [addBD]
    split
    · exact Nat.le_refl _
    · have := ih (if isBD (t + 1) then n - 1 else n) (t + 1)
      omega

/-! ## Art. 4.º-R — Outras definições (criptoativos) -/

/-- A holding in an entity: direct plus indirect share of voting rights and of value, in milli-percent. -/
structure Holding where
  votes : Law.Rate
  value : Law.Rate

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 c) (vigor 2026-06-08). One entity controls another when it holds, directly or
indirectly, more than 50 % of the voting rights and of the value (both read as required). -/
def controls (h : Holding) : Bool := decide (h.votes > 50000) && decide (h.value > 50000)

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 c) (vigor 2026-06-08). Two entities are related when one controls the other or both
are under common control. -/
def relatedEntities (aOverB bOverA : Holding) (commonController : Bool) : Bool :=
  controls aOverB || controls bOverA || commonController

/-- Exactly 50 % of votes and value is not control (strict "mais de 50 %"). -/
theorem not_control_at_fifty : controls ⟨50000, 50000⟩ = false := by decide

/-- Majority of votes alone does not make entities related: value must also exceed 50 %. -/
theorem votes_only_not_control : controls ⟨60000, 50000⟩ = false := by decide

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 d) and n.º 2 (vigor 2026-06-08). Number of branches of a reporting provider given
the jurisdiction of each of its units/activities/offices (all units in one jurisdiction are a single branch). -/
def branchCount (unitJurisdictions : List String) : Nat := unitJurisdictions.eraseDups.length

theorem branchCount_same_jurisdiction : branchCount ["PT", "PT", "PT"] = 1 := by decide

theorem branchCount_two : branchCount ["PT", "ES", "PT"] = 2 := by decide

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 d) (vigor 2026-06-08). A unit is a branch if treated as such under the
jurisdiction's regulatory regime or separately regulated under its law. -/
def isBranch (treatedAsBranch separatelyRegulated : Bool) : Bool := treatedAsBranch || separatelyRegulated

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 f) (vigor 2026-06-08). A non-EU jurisdiction is qualified when it has a qualifying
competent-authority agreement in force with every Member State that it lists as a reportable jurisdiction in its published
list. It is vacuously qualified if it lists no Member State. -/
def qualifiedNonEU (memberStates : List String) (listedAsReportable hasQualifyingAgreement : String → Bool) : Bool :=
  memberStates.all fun s => !listedAsReportable s || hasQualifyingAgreement s

theorem qualified_vacuous (ms : List String) (agr : String → Bool) :
    qualifiedNonEU ms (fun _ => false) agr = true := by
  simp [qualifiedNonEU]

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 g) (vigor 2026-06-08). The NIF is the tax identification number, or its
functional equivalent when there is none. -/
def nifValue (tin functionalEquivalent : Option String) : Option String := tin.orElse fun _ => functionalEquivalent

/-- Source: DL 61/2013 [decreto] art. 4-R n.º 1 h) (vigor 2026-06-08). An identification service is an electronic process
made available free of charge by a Member State or the Union to the reporting provider. -/
def isIdentificationService (electronic freeOfCharge providedByMSOrUnion : Bool) : Bool :=
  electronic && freeOfCharge && providedByMSOrUnion

/-! ## Art. 5.º — Troca de informações a pedido -/

/-- Source: DL 61/2013 [decreto] art. 5 n.º 1 (vigor 2023-07-27). Exchange on request needs a prior request from the competent
authority of another Member State. -/
def isExchangeOnRequest (priorRequestFromOtherMemberState : Bool) : Bool := priorRequestFromOtherMemberState

/-- Source: DL 61/2013 [decreto] art. 5 n.º 3 (vigor 2023-07-27). The national authority must carry out the necessary
administrative inquiries when it does not hold the requested information. -/
def mustMakeInquiries (holdsInformation : Bool) : Bool := !holdsInformation

/-- Outcome of a reasoned request for administrative inquiries. -/
inductive InquiryOutcome | carryOut | refuseAndInformImmediately
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 5 n.º 4 (vigor 2023-07-27). A reasoned request for administrative inquiries is carried
out only if considered necessary; otherwise the requesting authority is informed at once of the reasons. -/
def inquiryOutcome (consideredNecessary : Bool) : InquiryOutcome :=
  if consideredNecessary then .carryOut else .refuseAndInformImmediately

/-- Source: DL 61/2013 [decreto] art. 5 n.º 6 (vigor 2023-07-27). Original documents may be sent when expressly requested,
unless the law does not allow it. -/
def maySendOriginals (expresslyRequested lawForbids : Bool) : Bool := expresslyRequested && !lawForbids

/-- Source: DL 61/2013 [decreto] art. 5 n.º 7 (vigor 2023-07-27). Last day for the acknowledgment of receipt: seven dias úteis
after receipt (`isBD` is the business-day calendar on day numbers). -/
def ackDue (isBD : Nat → Bool) (receipt : Law.Date) : Law.Date :=
  Law.Date.ofDays (addBD isBD 100 7 receipt.toDays)

/-- Source: DL 61/2013 [decreto] art. 5 n.º 7 (vigor 2023-07-27). The acknowledgment is on time if sent by `ackDue`. -/
def ackOnTime (isBD : Nat → Bool) (receipt sent : Law.Date) : Bool := decide (sent ≤ ackDue isBD receipt)

/-- Seven business days after day `t`, when every day is a business day, is exactly `t + 7`. -/
theorem ack_all_business_days (t : Nat) : addBD (fun _ => true) 100 7 t = t + 7 :=
  addBD_allBD 100 7 t (by omega)

/-- Source: DL 61/2013 [decreto] art. 5 n.º 10 (vigor 2023-07-27). Anchor of the answer periods. `gap = some (notifiedOn,
additionalReceivedOn)` is the notification of gaps to the requesting authority and the receipt of what it supplied. The
restart applies only if the notification was within one month of receipt; otherwise the period runs from the original
receipt. -/
def anchor (receipt : Law.Date) (gap : Option (Law.Date × Law.Date)) : Law.Date :=
  match gap with
  | some (notifiedOn, additional) => if notifiedOn ≤ addMonths receipt 1 then additional else receipt
  | none => receipt

/-- Source: DL 61/2013 [decreto] art. 5 n.º 8 (vigor 2023-07-27). Number of months allowed: two if the information is already
available, three otherwise. -/
def answerMonths (alreadyAvailable : Bool) : Nat := if alreadyAvailable then 2 else 3

/-- Source: DL 61/2013 [decreto] art. 5 n.º 8, 9 and 10 (vigor 2023-07-27). Last day to transmit the information: the date
agreed between the authorities (n.º 9) if any, else the anchor plus two or three months. -/
def answerDue (receipt : Law.Date) (alreadyAvailable : Bool) (gap : Option (Law.Date × Law.Date))
    (agreed : Option Law.Date) : Law.Date :=
  match agreed with
  | some d => d
  | none => addMonths (anchor receipt gap) (answerMonths alreadyAvailable)

/-- Source: DL 61/2013 [decreto] art. 5 n.º 8 (vigor 2023-07-27). Information already available is due no later than other
information. -/
theorem available_not_later (receipt : Law.Date) :
    (answerDue receipt true none none).key ≤ (answerDue receipt false none none).key := by
  simp only [answerDue, anchor, answerMonths]
  exact addMonths_mono receipt (by decide)

/-- Source: DL 61/2013 [decreto] art. 5 n.º 11 (vigor 2023-07-27). Latest day to tell the requesting authority that the answer
is not possible within the n.º 8 periods (reasons and expected date), counted from receipt of the request. -/
def delayNoticeDue (receipt : Law.Date) : Law.Date := addMonths receipt 3

/-- Source: DL 61/2013 [decreto] art. 5 n.º 11 (vigor 2023-07-27). The expected date of reply may not exceed six months from
receipt of the request. -/
def expectedDateOk (receipt expected : Law.Date) : Bool := decide (expected ≤ addMonths receipt 6)

/-- Source: DL 61/2013 [decreto] art. 5 n.º 12 (vigor 2023-07-27). Latest day to communicate the reasons of impossibility or
refusal (art. 13): one month from receipt. -/
def refusalNoticeDue (receipt : Law.Date) : Law.Date := addMonths receipt 1

/-- The n.º 12 notice (1 month) is never later than the n.º 11 notice or any n.º 8 deadline without restart or agreement. -/
theorem refusal_notice_first (receipt : Law.Date) (av : Bool) :
    (refusalNoticeDue receipt).key ≤ (answerDue receipt av none none).key ∧
    (refusalNoticeDue receipt).key ≤ (delayNoticeDue receipt).key := by
  refine ⟨?_, ?_⟩
  · simp only [refusalNoticeDue, answerDue, anchor, answerMonths]
    cases av <;> simp <;> exact addMonths_mono receipt (by decide)
  · exact addMonths_mono receipt (by decide)

/-- Without restart or agreement, a request for information not yet available has its n.º 8 deadline on the same day the
n.º 11 delay notice is due. -/
theorem delay_notice_equals_deadline (receipt : Law.Date) :
    delayNoticeDue receipt = answerDue receipt false none none := rfl

/-- Source: DL 61/2013 [decreto] art. 5 n.º 13 (vigor 2023-07-27). The national authority, as requesting authority, may ask
other Member States only after exhausting internal sources of information. -/
def mayRequestFromOtherMemberState (internalSourcesExhausted : Bool) : Bool := internalSourcesExhausted

/-! ## Art. 6.º — Troca obrigatória e automática de informações -/

/-- Types of income and capital in art. 6 n.º 1 a)-g). -/
inductive IncomeType
  | employment | directorFees | lifeInsurance | pensions | immovableProperty | intellectualProperty
  | nonCustodyDividends
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 6 n.º 2 (vigor 2026-06-08). Information is "disponível" if it is in the records and
databases and obtainable by the AT's collection and processing procedures. -/
def isAvailable (inRecordsOrDatabases obtainableByAT : Bool) : Bool := inRecordsOrDatabases && obtainableByAT

/-- Source: DL 61/2013 [decreto] art. 6 n.º 1 (vigor 2026-06-08). The AT must send the available information on a resident of
another Member State for the listed income types. -/
def mustSendIncomeInfo (residentInOtherMemberState available : Bool) : Bool := residentInOtherMemberState && available

/-- Source: DL 61/2013 [decreto] art. 6 n.º 7 a) (vigor 2026-06-08). Latest date for the exchange of the n.º 1 income and
capital information: six months after the end of the taxation period in which it became available. -/
def incomeInfoDue (periodEnd : Law.Date) : Law.Date := addMonths periodEnd 6

/-- Source: DL 61/2013 [decreto] art. 6 n.º 7 b) (vigor 2026-06-08). Latest date for the financial-institution information
of n.º 3 to 5: nine months after the end of the calendar year it relates to. -/
def financialInfoDue (year : Nat) : Law.Date := addMonths ⟨year, 12, 31⟩ 9

theorem financialInfoDue_eq (year : Nat) : financialInfoDue year = ⟨year + 1, 9, 30⟩ := by
  have h1 : (year * 12 + (12 - 1) + 9) / 12 = year + 1 := by omega
  have h2 : (year * 12 + (12 - 1) + 9) % 12 + 1 = 9 := by omega
  simp [financialInfoDue, addMonths, h1, h2, Law.Date.daysInMonth]

/-- Source: DL 61/2013 [decreto] art. 6 n.º 7 (vigor 2026-06-08). For a calendar-year taxation period the financial
information deadline is three months after the income information deadline of the same period. -/
theorem financial_after_income (periodEnd : Law.Date) :
    (incomeInfoDue periodEnd).key ≤ (addMonths periodEnd 9).key :=
  addMonths_mono periodEnd (by decide)

/-- Fields of the cross-border ruling information (art. 6 n.º 12 a)-l). -/
inductive RulingField | a | b | c | d | e | f | g | h | i | j | k | l
  deriving DecidableEq, Repr

def allRulingFields : List RulingField := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l]

/-- Source: DL 61/2013 [decreto] art. 6 n.º 13 (vigor 2026-06-08). The fields a), b), h) and k) are not sent to the Commission. -/
def sentToCommission (fld : RulingField) : Bool :=
  match fld with
  | .a | .b | .h | .k => false
  | _ => true

theorem commission_receives_eight : (allRulingFields.filter sentToCommission).length = 8 := by decide

/-- Source: DL 61/2013 [decreto] art. 6 n.º 14 (vigor 2026-06-08). Latest day to acknowledge receipt, until the central
directory is operational, when Portugal is an identified Member State: seven days after receipt. -/
def ackN14Due (receipt : Law.Date) : Law.Date := receipt.addDays 7

/-- Source: DL 61/2013 [decreto] art. 6 n.º 14 (vigor 2026-06-08). The acknowledgment duty exists only while the central
directory is not operational. -/
def ackN14Required (directoryOperational portugalIdentified : Bool) : Bool := !directoryOperational && portugalIdentified

/-- A cross-border tax ruling or advance pricing agreement, for art. 6 n.º 10-11, 25 and 26. -/
structure Ruling where
  individualsOnly : Bool
  /-- date of issue, amendment or renewal -/
  date : Law.Date
  /-- amount of the transaction(s), converted to euro cents; `none` if not stated -/
  amount : Option Cents
  determinesResidence : Bool
  /-- n.º 26: concerns withholding on non-residents' employment income, board remuneration or pensions -/
  withholdingOfNonResidents : Bool

/-- 1 500 000 € in cents. -/
def amountThreshold : Cents := 150000000

/-- Source: DL 61/2013 [decreto] art. 6 n.º 25 (vigor 2026-06-08). The amount of a series of operations on different
assets is the total underlying value; an asset traded several times counts once (items are `(asset, value)`). -/
def seriesAmount (items : List (Nat × Cents)) : Cents := (items.eraseDups.map (·.2)).foldl (· + ·) 0

theorem seriesAmount_example : seriesAmount [(1, 100), (2, 50), (1, 100)] = 150 := by decide

/-- Source: DL 61/2013 [decreto] art. 6 n.º 11 a) (vigor 2026-06-08). The amount exceeds 1 500 000 € (strictly), when
mentioned. -/
def amountExceeds (r : Ruling) : Bool :=
  match r.amount with
  | some v => decide (v > amountThreshold)
  | none => false

/-- Source: DL 61/2013 [decreto] art. 6 n.º 11 b) and n.º 26 (vigor 2026-06-08). The ruling determines tax residence in the
issuing Member State, except for the withholding rulings of n.º 26. -/
def residenceLimb (r : Ruling) : Bool := r.determinesResidence && !r.withholdingOfNonResidents

/-- Source: DL 61/2013 [decreto] art. 6 n.º 10, 11, 25 and 26 (vigor 2026-06-08). A ruling is reportable unless it concerns
only natural persons; those are reportable only if issued, amended or renewed after 2026-01-01 and the amount limb a) or
the residence limb b) holds. -/
def reportable (r : Ruling) : Bool :=
  !r.individualsOnly || (decide ((⟨2026, 1, 1⟩ : Law.Date) < r.date) && (amountExceeds r || residenceLimb r))

/-- An individuals-only ruling dated on or before 2026-01-01 is never reportable, whatever the amount. -/
theorem old_individual_ruling_not_reportable (r : Ruling) (h1 : r.individualsOnly = true)
    (h2 : r.date ≤ (⟨2026, 1, 1⟩ : Law.Date)) : reportable r = false := by
  have : ¬ ((⟨2026, 1, 1⟩ : Law.Date) < r.date) := by
    intro h
    exact absurd (Nat.lt_of_lt_of_le h h2) (Nat.lt_irrefl _)
  simp [reportable, h1, this]

/-- A ruling that is not individuals-only is always reportable (subject to art. 6-A). -/
theorem entity_ruling_reportable (r : Ruling) (h : r.individualsOnly = false) : reportable r = true := by
  simp [reportable, h]

/-- n.º 26: a post-2026 individuals-only withholding ruling on non-residents, with amount at most 1 500 000 €, is not
reportable even if it determines residence. -/
theorem withholding_carveout (r : Ruling) (h1 : r.individualsOnly = true) (h2 : r.withholdingOfNonResidents = true)
    (h3 : amountExceeds r = false) : reportable r = false := by
  simp [reportable, h1, residenceLimb, h2, h3]

/-- Exactly 1 500 000 € is not "exceeding": no reporting by the amount limb. -/
theorem amount_cliff :
    amountExceeds ⟨true, ⟨2026, 6, 1⟩, some 150000000, false, false⟩ = false ∧
    amountExceeds ⟨true, ⟨2026, 6, 1⟩, some 150000001, false, false⟩ = true := by decide

/-- 2026-01-01 itself is outside "após 1 de janeiro de 2026"; 2026-01-02 is inside. -/
theorem date_cliff :
    reportable ⟨true, ⟨2026, 1, 1⟩, some 999999999, true, false⟩ = false ∧
    reportable ⟨true, ⟨2026, 1, 2⟩, some 999999999, true, false⟩ = true := by decide

/-- Source: DL 61/2013 [decreto] art. 6 n.º 19 (vigor 2026-06-08). For taxation periods beginning on or after 2024-01-01 the
AT must seek to include the NIF issued by the Member State of residence. -/
def shouldIncludeResidenceNIF (periodStart : Law.Date) : Bool := decide ((⟨2023, 12, 31⟩ : Law.Date) < periodStart)

/-- Source: DL 61/2013 [decreto] art. 6 n.º 20 and 21 (vigor 2026-06-08). Minimum number of the n.º 1 income and capital
types for which the AT must report information on residents of other Member States, for a taxation period beginning on
`periodStart`: five from 2026-01-01, four from 2025-01-01, otherwise two. -/
def minTypesReported (periodStart : Law.Date) : Nat :=
  if (⟨2026, 1, 1⟩ : Law.Date) ≤ periodStart then 5
  else if (⟨2025, 1, 1⟩ : Law.Date) ≤ periodStart then 4
  else 2

/-- The minimum number of reported types never decreases with the start of the period, and never exceeds the seven types. -/
theorem minTypes_mono (a b : Law.Date) (h : a ≤ b) : minTypesReported a ≤ minTypesReported b := by
  have e1 : ∀ x : Law.Date, ((⟨2026, 1, 1⟩ : Law.Date) ≤ x) ↔ 20260101 ≤ x.key := fun x => Iff.rfl
  have e2 : ∀ x : Law.Date, ((⟨2025, 1, 1⟩ : Law.Date) ≤ x) ↔ 20250101 ≤ x.key := fun x => Iff.rfl
  have h' : a.key ≤ b.key := h
  unfold minTypesReported
  simp only [e1, e2]
  repeat' split
  all_goals omega

theorem minTypes_le_seven (a : Law.Date) : minTypesReported a ≤ 7 := by
  unfold minTypesReported; split <;> (try split) <;> omega

/-- Source: DL 61/2013 [decreto] art. 6 n.º 30 (vigor 2026-06-08). Fiat amounts (n.º 28 c) ii) and iii)) are reported in the
currency in which they were paid or received; if several currencies were used, in a single currency chosen by the
provider (converted at each transaction, consistently). `used` lists the currencies of the transactions. -/
def fiatReportingOk (used : List String) (reported : String) : Bool :=
  match used.eraseDups with
  | [c] => reported == c
  | _ => true

/-- Source: DL 61/2013 [decreto] art. 6 n.º 31 and 32 (vigor 2026-06-08). Fair market value is determined and reported in a
single fiat currency, valued at the time of each transaction, reasonably and consistently; the currency is identified. -/
def fairValueReportingOk (singleCurrency valuedAtTransaction reasonable consistent currencyIdentified : Bool) : Bool :=
  singleCurrency && valuedAtTransaction && reasonable && consistent && currencyIdentified

/-- Scope of the general section of the top-up tax information return (n.º 33 a), b)). -/
inductive GeneralSection | none | exceptSummary14 | full
  deriving DecidableEq, Repr

/-- Which jurisdictional sections are sent (n.º 33 c), d) and n.º 34). -/
inductive JurisdictionalSections | none | relevant | utprExtractOnly | all
  deriving DecidableEq, Repr

/-- The position of a receiving jurisdiction. -/
structure Recipient where
  /-- n.º 33 a): application jurisdiction where the UPE or a constituent entity is located -/
  hostsUPEOrConstituent : Bool
  /-- n.º 33 b) i), ii), iii): only a QDMTT jurisdiction with a constituent entity, a joint venture, or a stateless entity -/
  qdmttConstituent : Bool
  qdmttJointVenture : Bool
  qdmttStateless : Bool
  /-- n.º 33 c) i): top-up of the jurisdiction may give rise to top-up tax under the qualified IIR or UTPR -/
  topUpMayArise : Bool
  /-- n.º 33 c) ii): QDMTT covers a constituent entity or joint venture -/
  qdmttCovers : Bool
  /-- n.º 34: the jurisdiction's UTPR percentage is zero -/
  utprShareZero : Bool
  /-- n.º 33 d): the UPE is located there -/
  upeJurisdiction : Bool

/-- Source: DL 61/2013 [decreto] art. 6 n.º 33 a) and b) (vigor 2026-06-08). General section: in full to a jurisdiction hosting the
UPE or a constituent entity, except section 1.4 to the QDMTT-only jurisdictions in b). -/
def generalSection (r : Recipient) : GeneralSection :=
  if r.hostsUPEOrConstituent then .full
  else if r.qdmttConstituent || r.qdmttJointVenture || r.qdmttStateless then .exceptSummary14
  else .none

/-- Source: DL 61/2013 [decreto] art. 6 n.º 33 c), d) and n.º 34 (vigor 2026-06-08). Jurisdictional sections: all to the UPE
jurisdiction; the relevant ones to c) i)/ii) jurisdictions, but only the UTPR-allocation extract to a c) i) jurisdiction
whose UTPR share is zero. -/
def jurisdictionalSections (r : Recipient) : JurisdictionalSections :=
  if r.upeJurisdiction then .all
  else if r.topUpMayArise && r.utprShareZero then .utprExtractOnly
  else if r.topUpMayArise || r.qdmttCovers then .relevant
  else .none

theorem upe_gets_everything (r : Recipient) (h1 : r.upeJurisdiction = true) (h2 : r.hostsUPEOrConstituent = true) :
    generalSection r = .full ∧ jurisdictionalSections r = .all := by
  simp [generalSection, jurisdictionalSections, h1, h2]

/-- A zero-UTPR jurisdiction (not the UPE one) receives only the extract, even though it falls under n.º 33 c) i). -/
theorem zero_utpr_extract (r : Recipient) (h1 : r.upeJurisdiction = false) (h2 : r.topUpMayArise = true)
    (h3 : r.utprShareZero = true) : jurisdictionalSections r = .utprExtractOnly := by
  simp [jurisdictionalSections, h1, h2, h3]

/-! ## Art. 6.º-A — Decisões e acordos transfronteiriços -/

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 1 (vigor 2023-07-27). Scope in time of the n.º 10 exchange: rulings issued, amended or
renewed from 2012-01-01 to 2016-12-31, except those from 2012-2013 that were no longer valid on 2014-01-01; and all from
2017-01-01. -/
def inScopeInTime (issued : Law.Date) (validOn20140101 : Bool) : Bool :=
  (decide ((⟨2012, 1, 1⟩ : Law.Date) ≤ issued) && decide (issued ≤ ⟨2016, 12, 31⟩)
    && (decide (⟨2013, 12, 31⟩ < issued) || validOn20140101))
  || decide ((⟨2017, 1, 1⟩ : Law.Date) ≤ issued)

theorem old_ruling_expired_out : inScopeInTime ⟨2013, 6, 1⟩ false = false := by decide
theorem old_ruling_valid_in : inScopeInTime ⟨2013, 6, 1⟩ true = true := by decide
theorem pre_2012_out : inScopeInTime ⟨2011, 12, 31⟩ true = false := by decide
theorem all_from_2017_in (d : Law.Date) (h : (⟨2017, 1, 1⟩ : Law.Date) ≤ d) (v : Bool) : inScopeInTime d v = true := by
  simp [inScopeInTime, h]

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 2 a) (vigor 2023-07-27). A bilateral or multilateral APA with third countries is
excluded from the automatic exchange if the international instrument does not allow disclosure to third parties. -/
def excludedFromAutomatic (instrumentAllowsDisclosure : Bool) : Bool := !instrumentAllowsDisclosure

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 2 b) (vigor 2023-07-27). Such an APA falls under spontaneous exchange (art. 7) if
the instrument allows disclosure and the third-country authority authorises it. -/
def spontaneousExchange (instrumentAllowsDisclosure thirdCountryAuthorises : Bool) : Bool :=
  instrumentAllowsDisclosure && thirdCountryAuthorises

/-- The text leaves one case unregulated: disclosure allowed by the instrument but not authorised by the third country is
neither excluded (a) nor spontaneous (b). -/
theorem third_country_gap :
    excludedFromAutomatic true = false ∧ spontaneousExchange true false = false := by decide

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 3 (vigor 2023-07-27). In the n.º 2 a) case the AT sends automatically the art. 6
n.º 12 information identified in the request that led to the APA. -/
def mustSendRequestInfo (instrumentAllowsDisclosure : Bool) : Bool := excludedFromAutomatic instrumentAllowsDisclosure

/-- End of the semester of the calendar year in which the ruling was issued (first semester ends 30 June). -/
def semesterEnd (issued : Law.Date) : Law.Date := if issued.m ≤ 6 then ⟨issued.y, 6, 30⟩ else ⟨issued.y, 12, 31⟩

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 4 a) (vigor 2023-07-27). Communication of rulings under n.º 1 a) is due by 2018-01-01. -/
def dueOldRulings : Law.Date := ⟨2018, 1, 1⟩

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 4 b) (vigor 2023-07-27). Rulings under n.º 1 b): immediately, and at the latest
three months after the end of the semester in which they were issued, amended or renewed. -/
def dueNewRulings (issued : Law.Date) : Law.Date := addMonths (semesterEnd issued) 3

theorem due_first_semester (y m d : Nat) (h : m ≤ 6) : dueNewRulings ⟨y, m, d⟩ = ⟨y, 9, 30⟩ := by
  have h1 : (y * 12 + (6 - 1) + 3) / 12 = y := by omega
  have h2 : (y * 12 + (6 - 1) + 3) % 12 + 1 = 9 := by omega
  simp [dueNewRulings, semesterEnd, h, addMonths, h1, h2, Law.Date.daysInMonth]

theorem due_second_semester (y m d : Nat) (h : ¬ m ≤ 6) : dueNewRulings ⟨y, m, d⟩ = ⟨y + 1, 3, 31⟩ := by
  have h1 : (y * 12 + (12 - 1) + 3) / 12 = y + 1 := by omega
  have h2 : (y * 12 + (12 - 1) + 3) % 12 + 1 = 3 := by omega
  simp [dueNewRulings, semesterEnd, h, addMonths, h1, h2, Law.Date.daysInMonth]

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 5 (vigor 2023-07-27). The central directory must be developed by 2017-12-31. -/
def directoryDeadline : Law.Date := ⟨2017, 12, 31⟩

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 6 (vigor 2023-07-27). Access to the directory: all Member State authorities see
every field; the Commission only the fields not withheld by art. 6 n.º 13. -/
def directoryAccess (isCommission : Bool) (fld : RulingField) : Bool := !isCommission || sentToCommission fld

/-- Source: DL 61/2013 [decreto] art. 6-A n.º 7 (vigor 2023-07-27). Until the directory is operational the automatic exchange
follows art. 19 (`true`); afterwards it is through the directory (`false`). -/
def exchangeViaArt19 (directoryOperational : Bool) : Bool := !directoryOperational

/-! ## Art. 6.º-F — Declarações de informação sobre o imposto complementar -/

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 1 (vigor 2026-06-08). The AT may notify the other authority of manifest errors if it
has reason to believe the return received from an EU Member State or a jurisdiction with a qualifying agreement needs
correcting. -/
def mayNotifyErrors (reasonToBelieveManifestErrors receivedFromEUOrQualified : Bool) : Bool :=
  reasonToBelieveManifestErrors && receivedFromEUOrQualified

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 2 (vigor 2026-06-08). On receiving an equivalent notification and agreeing, the AT
must take the available measures against the UPE or designated filing entity in Portugal to obtain a corrected return. -/
def mustObtainCorrection (receivedNotification agrees : Bool) : Bool := receivedNotification && agrees

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 3 (vigor 2026-06-08). A corrected return received is forwarded at once to all
jurisdictions that got the original under n.º 33 and 34 of art. 6. -/
def mustForwardCorrected (correctedReturnReceived : Bool) : Bool := correctedReturnReceived

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 4 (vigor 2026-06-08). If it receives a notification and disagrees, the AT must
reply in writing with reasons. -/
def mustReplyDisagreement (receivedNotification agrees : Bool) : Bool := receivedNotification && !agrees

/-- On every received notification exactly one of the duties of n.º 2 and n.º 4 applies. -/
theorem notification_dichotomy (agrees : Bool) :
    mustObtainCorrection true agrees ≠ mustReplyDisagreement true agrees := by
  cases agrees <;> decide

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 5 (vigor 2026-06-08). The AT must notify the other authority that a return was not
received when it was informed (art. 45 n.º 1 a) RIMG) that it would be filed abroad under a qualifying agreement and the
art. 20 deadline has passed without receipt. `today` and `deadline` are dates. -/
def mustNotifyMissing (informedFiledAbroad qualifyingAgreement received : Bool) (today deadline : Law.Date) : Bool :=
  informedFiledAbroad && qualifyingAgreement && !received && decide (deadline < today)

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 6 (vigor 2026-06-08). Latest day to tell the notifying authority the reason for
the delay and the planned date: one month after receipt of the notification. -/
def replyDelayDue (notificationReceived : Law.Date) : Law.Date := addMonths notificationReceived 1

/-- Source: DL 61/2013 [decreto] art. 6-F n.º 7 (vigor 2026-06-08). The planned date of the exchange is deemed fixed at the
latest three months after receipt of the notification. -/
def plannedExchangeCap (notificationReceived : Law.Date) : Law.Date := addMonths notificationReceived 3

theorem reply_before_cap (d : Law.Date) : (replyDelayDue d).key ≤ (plannedExchangeCap d).key :=
  addMonths_mono d (by decide)

end Law.Acts.DL_61_2013.P003
