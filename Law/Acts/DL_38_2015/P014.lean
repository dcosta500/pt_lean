import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting

/-!
# DL 38/2015 (maritime spatial planning, title regime): tender, transfer, alteration, extinction,
# prior information, TUEM, report, abusive use, coimas, transitional and final rules

## Articles formalized (all DL 38/2015 [decreto], vigor 1900-01-01)
* 64 public tender for private-use titles: ≥ 30-day proposal period, admission (on time and complete),
  30-day jury report, 30-day homologation, automatic award when proposals ≤ titles (n.º 3).
* 68 transmission of titles: only after effective use (n.º 1), except by death (n.º 3); 30-day
  communications (n.ºs 1–3); 3-day information of the other entities (n.º 6).
* 70 alteration at the holder's request: only without change of use; decision within 90 days.
* 72 extinction: term (n.º 1), causes of n.º 2 (18 / 24 / 6 months), cancellation after hearing and
  abusive use if the holder continues (n.º 3), natural/environmental causes when relocation or
  reduction is impossible (n.º 4), caducidade with the extinction of the legal person (n.º 5).
* 74 prior information: one-time suspension of the 30-day decision period (n.ºs 3, 7), binding
  regional negative opinion (n.º 4), unfavourable vs. favourable outcome (n.ºs 5–6).
* 79 TUEM component A: base value × area/volume, exemptions (n.º 2), pro-rata for ≤ 1 year with a
  one-month floor (n.º 3).
* 82, 83, 84 liquidation and payment of the TUEM: end of January / end of February of the following
  year for titles ≥ 1 year, prior to issue for titles < 1 year, the 10 € technical exemption,
  semestral advance payments (June, December, settlement in January), late interest.
* 86 TUEM revenue: 75 % / 25 %, and 50 % of the entity's share earmarked.
* 88 three-yearly report to the Assembleia; public discussion ≥ 30 days.
* 91 abusive use: vacate within ≤ 20 days, extendable once by an equal period; 20 days to pay the
  replacement costs voluntarily, otherwise fiscal execution.
* 93 coimas: grave and muito grave frames, negligence halving, attempt, accessory interdiction ≤ 2 years.
* 95 coima proceeds: 40 % / 60 %.
* 100 while the balcão único is not working: 3-day communication to DGRM, 5-day forwarding.
* 104 reference situation until the plano de situação (6 months from publication).
* 108 n.º 1 regulations due within 60 days of publication; 109 entry into force 60 days after publication.

## Modelling choices and readings
* Periods given in days are plain day offsets on abstract day numbers (`Nat`); the act does not say whether
  CPA business-day counting applies, so it is left out. Months (art. 72, 93 n.º 6) are counted as whole
  elapsed months. Dates of arts. 104, 108, 109 are calendar dates from the publication date 2015-03-12
  (DB header): `Date.addDays` (start day excluded) and CC-style `Law.Prazos.addMonths`.
* Judgment facts ("requisitos legalmente exigidos", "complexidade da intervenção", "constrangimentos",
  "maior conveniência") are `Bool` inputs.
* Money in cents (`Nat`, as in `Law.Coimas`). Revenue shares use milli-percent (`Rate`), exact.
* 64 n.º 3 counts the proposals *received* (as the text says), not the admitted ones.
* 72 n.º 2: "não início ... no prazo de 18 meses" is read as: a cause once 18 full months have elapsed
  since issue without start; "durante 24 meses" / "durante seis meses" as ≥ 24 / ≥ 6 months.
* 74 n.º 4: a negative regional opinion is binding; it is read as forcing the unfavourable outcome.
* 79 n.º 3: the pro-rata is in whole months of the title's maximum occupation period; the result is
  kept exact in twelfths of the annual amount (no rounding stated).
* 93 n.º 4: "especialmente atenuada" is read through RGCO art. 18 n.º 3 (`Law.Coimas.attenAllows`).

## Findings
* `controlShareTransfer_unsanctioned`: depends on the reading. Art. 68 n.º 2 says that «A
  transmissão de participações sociais que assegurem o domínio de sociedade detentora do título deve
  ser comunicada», and names no person bound to do it. Art. 93 n.º 1 b) punishes the failure to
  communicate «da transmissão do título de utilização do espaço marítimo nacional, em violação do
  disposto no artigo 68.º», without distinguishing its numbers.
  - only the transmission of the title is punished, and a change of control is not one: the duty of
    n.º 2 has no coima, while those of n.ºs 1 and 3 do;
  - the reference to the whole of art. 68 covers every communication that it requires, n.º 2
    included. No defect.

## Notes (not findings)
* 64 n.º 3 disapplies n.º 2 c) (jury report) but not d) (homologation "do relatório do júri"); in the
  automatic case there is simply nothing to homologate.
* 68 n.º 6 counts from "a comunicação do adquirente referida nos n.os 1 a 3", though under n.º 3 the
  communicant is the cabeça-de-casal; harmless.
* 79 n.º 2 b) "bem como à prevenção" is a drafting slip (read: infrastructures for prevention/combat).
* 104: n.º 1 ends the POEM reference on *approval* of the plan, n.º 2 ends the regional reference on
  its *publication* (`refSituation`); in the approval–publication window both n.º 1 (the plan) and
  n.º 2 (regional plans) apply to the adjacent zones, n.º 2 read as special.
* 108 n.º 1's 60-day deadline for the regulations falls on the very day the act enters into force
  (art. 109): `regulations_due_on_entry_into_force`.

## Left out
* 64 n.º 4–5 (subsidiary CCP, award to the selected bidder), 70 n.ºs 2–3, 5, 74 n.º 2 (contents of
  the request), 84 n.º 4, 86 n.º 2 a)–c) (the purposes), 88 n.º 2, 91 n.º 4, 100 n.ºs 1, 5, 104 n.ºs
  3–4, 108 n.º 2: procedural or organisational.
-/

namespace Law.Acts.DL_38_2015.P014

open Law
open Law.Coimas (Who Cul rgcoMaxNat rgcoMaxLeg rgcoNegMaxNat rgcoNegMaxLeg attenAllows)

/-! ## Art. 64 — public tender -/

/-- Source: DL 38/2015 [decreto] art. 64 n.º 2 a) (vigor 1900-01-01). The proposal period fixed in the
despacho must not be shorter than 30 days. -/
def proposalPeriodValid (days : Nat) : Bool := 30 ≤ days

/-- Source: DL 38/2015 [decreto] art. 64 n.º 2 b) (vigor 1900-01-01). A proposal is admitted only if
received within the period and containing the elements required by the despacho. -/
def proposalAdmitted (deadlineDay receivedDay : Nat) (hasRequiredElements : Bool) : Bool :=
  decide (receivedDay ≤ deadlineDay) && hasRequiredElements

/-- Source: DL 38/2015 [decreto] art. 64 n.º 2 c) (vigor 1900-01-01). The jury report is due 30 days
after the end of the proposal period. -/
def juryReportDue (proposalEnd : Nat) : Nat := proposalEnd + 30

/-- Source: DL 38/2015 [decreto] art. 64 n.º 2 d) (vigor 1900-01-01). Homologation within at most 30
days (counted from the report). -/
def homologationDue (reportDay : Nat) : Nat := reportDay + 30

inductive TenderPath where
  | automaticAward   -- n.º 3: titles awarded automatically
  | noAward          -- n.º 3: legal requirements not met
  | juryRanking      -- n.º 2 c)–d)
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 64 n.º 3 (vigor 1900-01-01). With proposals received ≤ titles
on offer the jury ranking is skipped and titles are awarded automatically, unless the legal
requirements are not met. -/
def tenderPath (received titles : Nat) (requirementsMet : Bool) : TenderPath :=
  if received ≤ titles then (if requirementsMet then .automaticAward else .noAward) else .juryRanking

/-- On the jury path, if report and homologation keep their deadlines, the whole post-deadline phase
ends at most 60 days after the proposal period closes. -/
theorem jury_phase_le_60 (e r h : Nat) (hr : r ≤ juryReportDue e) (hh : h ≤ homologationDue r) :
    h ≤ e + 60 := by
  unfold juryReportDue homologationDue at *; omega

/-- The jury is needed exactly when there is real competition (more proposals than titles). -/
theorem jury_iff_competition (n t : Nat) (b : Bool) :
    tenderPath n t b = .juryRanking ↔ t < n := by
  unfold tenderPath; split <;> (try split) <;> simp_all <;> omega

/-! ## Art. 68 — transmission of titles -/

inductive TransferKind where
  | interVivos      -- n.º 1: transmission of the title
  | controlShares   -- n.º 2: transfer of controlling shareholdings
  | death           -- n.º 3: death of the holder
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 68 n.ºs 1, 3 (vigor 1900-01-01). The title is transmissible only
after the effective realisation of the use; on death it passes under general law regardless. -/
def transmissible (k : TransferKind) (useEffective : Bool) : Bool :=
  match k with
  | .death => true
  | _ => useEffective

/-- Source: DL 38/2015 [decreto] art. 68 n.ºs 1, 2, 3 (vigor 1900-01-01). Every kind of transfer must be
communicated within 30 days of its occurrence (of the death, for n.º 3). -/
def communicationDue (_k : TransferKind) (occurrence : Nat) : Nat := occurrence + 30

/-- Who must communicate: acquirer (n.º 1), cabeça-de-casal (n.º 3), unspecified (n.º 2). -/
inductive Communicant where
  | acquirer | cabecaDeCasal | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 68 n.ºs 1, 2, 3 (vigor 1900-01-01). The person bound to communicate. -/
def communicant : TransferKind → Communicant
  | .interVivos => .acquirer
  | .controlShares => .unspecified
  | .death => .cabecaDeCasal

/-- Source: DL 38/2015 [decreto] art. 68 n.º 6 (vigor 1900-01-01). The competent entity informs the
other entities within 3 days of the communication. -/
def othersInformedDue (communicationDay : Nat) : Nat := communicationDay + 3

/-- With timely communication, the other entities learn of a transfer within 33 days of it. -/
theorem others_informed_within_33 (k : TransferKind) (o c i : Nat)
    (hc : c ≤ communicationDue k o) (hi : i ≤ othersInformedDue c) : i ≤ o + 33 := by
  unfold communicationDue othersInformedDue at *; omega

/-! ## Art. 70 — alteration at the holder's request -/

/-- Source: DL 38/2015 [decreto] art. 70 n.º 1 (vigor 1900-01-01). An alteration may be requested only if
it does not change the use or activity. -/
def alterationAdmissible (changesUse : Bool) : Bool := !changesUse

/-- Source: DL 38/2015 [decreto] art. 70 n.º 4 (vigor 1900-01-01). Final decision within 90 days of the
request. -/
def alterationDecisionDue (filed : Nat) : Nat := filed + 90

/-! ## Art. 72 — extinction -/

structure TitleState where
  termReached : Bool              -- n.º 1
  conditionsUnmet : Bool          -- n.º 2 a)
  started : Bool
  monthsSinceIssue : Nat          -- n.º 2 b), first limb
  monthsUnused : Nat              -- n.º 2 b), second limb
  monthsUnpaid : Nat              -- n.º 2 c)
  divergentUse : Bool             -- n.º 2 d)
  guaranteeOrInsuranceLapsed : Bool  -- n.º 2 e)
  naturalOrEnvironmentalRisk : Bool  -- n.º 4
  relocationOrReductionPossible : Bool  -- n.º 4 (arts. 28, 69)
  holderLegalPersonExtinct : Bool  -- n.º 5
  deriving Repr

/-- Source: DL 38/2015 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Causes of total or partial
extinction: unmet conditions, no start within 18 months of issue or 24 months of non-use, 6 months of
unpaid fees, divergent use, lapsed guarantee/insurance. -/
def n2Cause (s : TitleState) : Bool :=
  s.conditionsUnmet || (!s.started && decide (18 ≤ s.monthsSinceIssue)) ||
  (s.started && decide (24 ≤ s.monthsUnused)) || decide (6 ≤ s.monthsUnpaid) ||
  s.divergentUse || s.guaranteeOrInsuranceLapsed

/-- Source: DL 38/2015 [decreto] art. 72 n.º 4 (vigor 1900-01-01). Natural or environmental causes
extinguish the right only when relocation or reduction of the title is not possible. -/
def n4Cause (s : TitleState) : Bool := s.naturalOrEnvironmentalRisk && !s.relocationOrReductionPossible

inductive ExtOutcome where
  | inForce
  | extinctByLaw            -- n.º 1 (term) or n.º 5 (caducidade)
  | cancellableAfterHearing -- n.ºs 2–4: decision after audiência de interessados
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 72 n.ºs 1, 3, 5 (vigor 1900-01-01). Term and extinction of the legal
person end the right by law; the other causes need a reasoned cancellation after a hearing. -/
def extOutcome (s : TitleState) : ExtOutcome :=
  if s.termReached || s.holderLegalPersonExtinct then .extinctByLaw
  else if n2Cause s || n4Cause s then .cancellableAfterHearing
  else .inForce

/-- Source: DL 38/2015 [decreto] art. 72 n.º 3 (vigor 1900-01-01). Once the cancellation is notified,
continued use of the space is abusive. -/
def abusiveAfterCancellation (cancellationNotified continuesUse : Bool) : Bool :=
  cancellationNotified && continuesUse

/-- If relocation or reduction is possible, natural/environmental risk alone never extinguishes. -/
theorem n4_needs_no_relocation (s : TitleState) (h : s.relocationOrReductionPossible = true) :
    n4Cause s = false := by simp [n4Cause, h]

/-! ## Art. 74 — prior information -/

/-- Source: DL 38/2015 [decreto] art. 74 n.º 3 (vigor 1900-01-01). DGRM may request complementary
information only once. -/
def requestsAdmissible (n : Nat) : Bool := n ≤ 1

/-- Source: DL 38/2015 [decreto] art. 74 n.ºs 3, 7 (vigor 1900-01-01). Decision within 30 days of
receipt, the period being suspended while the (single) request for information is pending. -/
def pipDecisionDue (receipt suspendedDays : Nat) : Nat := receipt + 30 + suspendedDays

inductive PipResult where
  | unfavourable   -- n.º 5, definitive
  | favourable     -- n.º 6: notification of the procedure and limitations
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 74 n.ºs 4, 5, 6 (vigor 1900-01-01). Constraints, or (in zones
adjacent to the archipelagos) a negative regional opinion, which is binding, lead to the unfavourable
opinion; otherwise the interested party is told the procedure to follow. -/
def pipResult (constraints adjacentToArchipelago regionalNegative : Bool) : PipResult :=
  if constraints || (adjacentToArchipelago && regionalNegative) then .unfavourable else .favourable

/-! ## Art. 79 — TUEM component A -/

/-- Source: DL 38/2015 [decreto] art. 79 n.ºs 1, 2 (vigor 1900-01-01). Annual component A = base value
× area (m²) or volume (m³); exempt for occupations under the EEZ regime and for State maritime
signalling/safety and pollution-prevention infrastructure. -/
def componentAAnnual (eezRegime stateSafetyInfra : Bool) (baseCentsPerUnit units : Nat) : Nat :=
  if eezRegime || stateSafetyInfra then 0 else baseCentsPerUnit * units

/-- Source: DL 38/2015 [decreto] art. 79 n.º 3 (vigor 1900-01-01). For occupations of ≤ 1 year,
component A is due pro rata of the maximum period (whole months, floor of one month), in twelfths of
the annual amount. -/
def componentAShortTwelfths (annual months : Nat) : Nat := annual * max months 1

/-- No cliff at one year: a 12-month occupation pays exactly the annual amount. -/
theorem componentA_twelve_months (a : Nat) : componentAShortTwelfths a 12 = 12 * a := by
  unfold componentAShortTwelfths; simp [Nat.mul_comm]

/-- The one-month floor: any occupation under a month pays one twelfth. -/
theorem componentA_floor (a : Nat) : componentAShortTwelfths a 0 = componentAShortTwelfths a 1 := by
  simp [componentAShortTwelfths]

/-! ## Arts. 82–84 — liquidation and payment -/

/-- When liquidation/payment must happen. -/
inductive Timing where
  | byDate (d : Date)
  | beforeTitleIssue
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 82 n.ºs 2, 3 (vigor 1900-01-01). Titles valid ≥ 1 year: liquidation
by the end of January of the year after the tax year; < 1 year: before the title is issued. -/
def liquidationTiming (validAtLeastOneYear : Bool) (taxYear : Nat) : Timing :=
  if validAtLeastOneYear then .byDate ⟨taxYear + 1, 1, 31⟩ else .beforeTitleIssue

/-- Source: DL 38/2015 [decreto] art. 84 n.ºs 1, 3 (vigor 1900-01-01). Titles valid ≥ 1 year: payment by
the end of February of the following year; < 1 year: before the title is issued. -/
def paymentTiming (validAtLeastOneYear : Bool) (taxYear : Nat) : Timing :=
  if validAtLeastOneYear then .byDate ⟨taxYear + 1, 2, Date.daysInMonth (taxYear + 1) 2⟩
  else .beforeTitleIssue

/-- Source: DL 38/2015 [decreto] art. 83 (vigor 1900-01-01). No liquidation when the total is below 10 €,
except where liquidation precedes the issue of the title (art. 82 n.º 3). -/
def isLiquidated (validAtLeastOneYear : Bool) (totalCents : Nat) : Bool :=
  !validAtLeastOneYear || decide (1000 ≤ totalCents)

/-- Source: DL 38/2015 [decreto] art. 84 n.º 2 (vigor 1900-01-01). Authorised advance payment: two
semestral instalments (June, December of the tax year) and settlement in January of the next year,
as (year, month) pairs. -/
def advanceSchedule (taxYear : Nat) : List (Nat × Nat) := [(taxYear, 6), (taxYear, 12), (taxYear + 1, 1)]

/-- Source: DL 38/2015 [decreto] art. 84 n.º 5 (vigor 1900-01-01). Late payment bears default interest
at the legal rate (a parameter). -/
def lateInterestDue (deadline paid : Date) : Bool := decide (deadline < paid)

/-- For every tax year, the liquidation deadline precedes the payment deadline. -/
theorem liquidation_before_payment (y : Nat) :
    (⟨y + 1, 1, 31⟩ : Date) < ⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩ := by
  show (y + 1) * 10000 + 1 * 100 + 31 < (y + 1) * 10000 + 2 * 100 + Date.daysInMonth (y + 1) 2
  omega

/-- Short titles are always liquidated: the 10 € exemption never applies to them. -/
theorem short_titles_always_liquidated (c : Nat) : isLiquidated false c = true := rfl

/-- The advance-payment settlement month is the month of the art. 82 n.º 2 liquidation deadline. -/
theorem settlement_in_liquidation_month (y : Nat) :
    (advanceSchedule y).getLast? = some (y + 1, 1) ∧
    liquidationTiming true y = .byDate ⟨y + 1, 1, 31⟩ := ⟨rfl, rfl⟩

/-! ## Art. 86 — allocation of TUEM revenue (milli-percent) -/

/-- Source: DL 38/2015 [decreto] art. 86 n.º 1 a) (vigor 1900-01-01). 75 % to the competent entity. -/
def tuemEntityRate : Rate := 75000
/-- Source: DL 38/2015 [decreto] art. 86 n.º 1 b) (vigor 1900-01-01). 25 % to the State / Regions. -/
def tuemStateRate : Rate := 25000
/-- Source: DL 38/2015 [decreto] art. 86 n.º 2 (vigor 1900-01-01). 50 % of the entity's share is earmarked. -/
def tuemEarmarkOfEntity : Rate := 50000

/-- The earmarked part is 37,5 % of total TUEM revenue (exact, in 10⁻⁵ units of the total). -/
theorem earmarked_share (t : Cents) :
    scaled t tuemEntityRate * tuemEarmarkOfEntity = scaled t 37500 * 100000 ∧
    tuemEntityRate + tuemStateRate = 100000 := by
  unfold scaled tuemEntityRate tuemEarmarkOfEntity tuemStateRate
  constructor
  · rw [Int.mul_assoc, Int.mul_assoc]; rfl
  · rfl

/-! ## Art. 88 — report -/

/-- Source: DL 38/2015 [decreto] art. 88 n.º 1 (vigor 1900-01-01). The report is submitted every three
years. -/
def nextReportYear (lastReportYear : Nat) : Nat := lastReportYear + 3

/-- Source: DL 38/2015 [decreto] art. 88 n.º 3 (vigor 1900-01-01). Public discussion of not less than
30 days. -/
def discussionPeriodValid (days : Nat) : Bool := 30 ≤ days

/-! ## Art. 91 — abusive use -/

/-- Source: DL 38/2015 [decreto] art. 91 n.º 1 (vigor 1900-01-01). The period to vacate/demolish is at
most 20 days; it may be extended once by an equal period if the complexity justifies it. -/
def vacatePeriod (fixed : Nat) (complexityJustifies extended : Bool) : Option Nat :=
  if fixed ≤ 20 then
    (if extended then (if complexityJustifies then some (2 * fixed) else none) else some fixed)
  else none

/-- Source: DL 38/2015 [decreto] art. 91 n.º 3 (vigor 1900-01-01). Replacement costs not paid within 20
days of notification are collected in fiscal execution. -/
def fiscalExecution (notified : Nat) (paidOn : Option Nat) : Bool :=
  match paidOn with
  | some p => decide (notified + 20 < p)
  | none => true

/-- Whatever the extension, the total period to vacate never exceeds 40 days. -/
theorem vacate_le_40 (f : Nat) (c e : Bool) (p : Nat) (h : vacatePeriod f c e = some p) : p ≤ 40 := by
  unfold vacatePeriod at h
  split at h
  · split at h
    · split at h
      · cases h; omega
      · cases h
    · cases h; omega
  · cases h

/-! ## Art. 93 — contra-ordenações (cents) -/

inductive Severity where
  | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Offence where
  | insuranceProofNotShown   -- n.º 1 a) (art. 67)
  | transferNotCommunicated  -- n.º 1 b) (art. 68)
  | accessRefused            -- n.º 1 c) (art. 90)
  | noValidInsurance         -- n.º 2 a) (art. 67)
  | abusiveUse               -- n.º 2 b) (art. 91)
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 93 n.ºs 1, 2 (vigor 1900-01-01). Classification of the offences. -/
def severity : Offence → Severity
  | .insuranceProofNotShown | .transferNotCommunicated | .accessRefused => .grave
  | .noValidInsurance | .abusiveUse => .muitoGrave

/-- Source: DL 38/2015 [decreto] art. 93 n.ºs 1, 2 (vigor 1900-01-01). Frames for dolo: grave 1 000–2 000 €
(natural) / 5 000–15 000 € (legal); muito grave 2 000–3 700 € / 8 000–44 000 €. -/
def frameDolo : Severity → Who → Nat × Nat
  | .grave, .singular => (100000, 200000)
  | .grave, .coletiva => (500000, 1500000)
  | .muitoGrave, .singular => (200000, 370000)
  | .muitoGrave, .coletiva => (800000, 4400000)

/-- Source: DL 38/2015 [decreto] art. 93 n.º 3 (vigor 1900-01-01). Negligence halves both limits. -/
def frame (s : Severity) (w : Who) (c : Cul) : Nat × Nat :=
  let f := frameDolo s w
  match c with
  | .dolo => f
  | .neg => (f.1 / 2, f.2 / 2)

/-- Source: DL 38/2015 [decreto] art. 93 n.º 4 (vigor 1900-01-01). Attempt: the frame of the consummated
offence, specially attenuated (RGCO art. 18 n.º 3: both limits halved). -/
def attemptAllows (s : Severity) (w : Who) (c : Cul) (amount : Nat) : Prop :=
  attenAllows (frame s w c).1 (frame s w c).2 amount

/-- Source: DL 38/2015 [decreto] art. 93 n.ºs 5, 6 (vigor 1900-01-01). Accessory interdiction, at most two
years (24 months) from the final decision. -/
def accessoryAdmissible (months : Nat) : Bool := months ≤ 24

/-- **Finding** (with art. 68 n.º 2): the communication duty for transfers of controlling shareholdings
falls outside art. 93 n.º 1 b), which punishes only non-communication of the transmission of the
title (n.º 1, and n.º 3 on death). -/
def art93_1b_covers : TransferKind → Bool
  | .interVivos => true
  | .death => true
  | .controlShares => false

/-- Finding that depends on the reading: if art. 93 n.º 1 b) punishes only the transmission of the
title, the duty to communicate a change of control (art. 68 n.º 2) has no coima. No defect if its
reference to art. 68 covers n.º 2. -/
theorem controlShareTransfer_unsanctioned :
    communicationDue .controlShares 0 = 30 ∧ art93_1b_covers .controlShares = false ∧
    communicant .controlShares = .unspecified := ⟨rfl, rfl, rfl⟩

/-- All frames (dolo and negligence) are within the RGCO art. 17 general maxima. -/
theorem frames_within_rgco :
    ∀ s : Severity, ∀ w : Who,
      (frame s w .dolo).2 ≤ (match w with | .singular => rgcoMaxNat | .coletiva => rgcoMaxLeg) ∧
      (frame s w .neg).2 ≤ (match w with | .singular => rgcoNegMaxNat | .coletiva => rgcoNegMaxLeg) := by
  intro s w; cases s <;> cases w <;> decide

/-- Grave and muito grave frames overlap for legal persons on 8 000–15 000 € (dolo), while for natural
persons they share only the 2 000 € point. -/
theorem grave_muitoGrave_overlap (x : Nat) :
    ((frame .grave .coletiva .dolo).1 ≤ x ∧ x ≤ (frame .grave .coletiva .dolo).2 ∧
      (frame .muitoGrave .coletiva .dolo).1 ≤ x ∧ x ≤ (frame .muitoGrave .coletiva .dolo).2 ↔
      800000 ≤ x ∧ x ≤ 1500000) ∧
    ((frame .grave .singular .dolo).1 ≤ x ∧ x ≤ (frame .grave .singular .dolo).2 ∧
      (frame .muitoGrave .singular .dolo).1 ≤ x ∧ x ≤ (frame .muitoGrave .singular .dolo).2 ↔
      x = 200000) := by
  simp only [frame, frameDolo]; omega

/-- Continued use after a notified cancellation (art. 72 n.º 3) is abusive use, a muito grave offence. -/
theorem continued_use_muito_grave :
    abusiveAfterCancellation true true = true ∧ severity .abusiveUse = .muitoGrave := ⟨rfl, rfl⟩

/-! ## Art. 95 — coima proceeds -/

/-- Source: DL 38/2015 [decreto] art. 95 n.º 2 (vigor 1900-01-01). 40 % to the competent entity, 60 % to
the State / Regions (milli-percent). -/
def coimaSplit : Rate × Rate := (40000, 60000)

theorem coimaSplit_total : coimaSplit.1 + coimaSplit.2 = 100000 := rfl

/-! ## Art. 100 — balcão único not working -/

/-- Source: DL 38/2015 [decreto] art. 100 n.º 3 (vigor 1900-01-01). While the balcão único is not working,
regional services communicate the entry of requests to DGRM within 3 days of receipt. -/
def regionalCommunicationDue (bueWorking : Bool) (receipt : Nat) : Option Nat :=
  if bueWorking then none else some (receipt + 3)

/-- Source: DL 38/2015 [decreto] art. 100 n.º 4 (vigor 1900-01-01). The receiving entity forwards the
requests to the competent entities within 5 days. -/
def forwardingDue (bueWorking : Bool) (receipt : Nat) : Option Nat :=
  if bueWorking then none else some (receipt + 5)

/-! ## Arts. 104, 108, 109 — transitional and final dates -/

/-- Publication date of DL 38/2015 (DB header: Diário da República n.º 50/2015, 2015-03-12). -/
def publication : Date := ⟨2015, 3, 12⟩

/-- Source: DL 38/2015 [decreto] art. 104 n.º 1 (vigor 1900-01-01). The plano de situação should be
approved within at most six months of publication. -/
def planDeadline : Date := Law.Prazos.addMonths publication 6

inductive RefSituation where
  | planoSituacao | poem | regionalPlans
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 104 n.ºs 1, 2 (vigor 1900-01-01). Until approval of the plano de
situação the POEM is the reference; in zones adjacent to the archipelagos the regional plans approved
before entry into force are the reference until the plan's publication. -/
def refSituation (planApproved planPublished adjacentZone regionalPlanExists : Bool) : RefSituation :=
  if adjacentZone && regionalPlanExists && !planPublished then .regionalPlans
  else if planApproved then .planoSituacao else .poem

/-- Source: DL 38/2015 [decreto] art. 108 n.º 1 (vigor 1900-01-01). The regulations are due within 60 days
of publication. -/
def regulationsDue : Date := publication.addDays 60

/-- Source: DL 38/2015 [decreto] art. 109 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem regulations_due_on_entry_into_force :
    regulationsDue = ⟨2015, 5, 11⟩ ∧ entryIntoForce = ⟨2015, 5, 11⟩ ∧ planDeadline = ⟨2015, 9, 12⟩ := by
  decide +kernel

end Law.Acts.DL_38_2015.P014
