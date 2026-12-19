import Law.Common

/-!
# DL 168/1994 — Bases of the Lusoponte concession (Vasco da Gama bridge), batch 014

Annex I of Decreto-Lei n.º 168/94: works on the existing (25 de Abril) bridge, inspection and entry into service
of the new crossing, tolls and their annual update, non-payment fines, operation / maintenance manuals,
subcontracts, guarantees, insurance, supervision, contractual fines, buy-back (resgate), rescission, financial
rebalancing and dispute resolution.

## Articles formalized (all, [anexo])
Bases XLVII (48-hour lane-closure notice), XLVIII (inspection request ≥ 15 days ahead, ≤ 7 working days,
indispensable works), XLIX (entry into service by 1998-03-31, 60-day finishing works, 1-year as-built plans,
reception act), L (fourth lane in the year after AADT ≥ 52 000), LII (toll rules: existing ≤ new, class-1
privilege, class 4 / class 1 ≤ 5, non-collection, south-north only), LIII (update formula, deadlines, rounding to
10$00), LVI (non-payment fine 20× class 1 … 20× class 4, 60/40 split), LVIII and LXVII (manuals, tacit approval),
LXIX (subcontracts), LXXVII (caução reductions, guarantee duration, 10-working-day replenishment), LXXIX
(insurance), LXXXI (supervisory competence), LXXXVI (contractual fines and delay bands), LXXXIX (resgate),
XCI (rescission grounds and procedure), XCVI (financial rebalancing), C and CI (expert and arbitral phases).

## Modelling choices and readings
* Money in centavos of escudo (`Cents`, 1$00 = 100); `esc` converts escudos. Ratios (DSCR, LLCR) in thousandths,
  rates in milli-percent (`Law.Common`).
* Working-day periods are counted by the caller (a `Nat` of working days elapsed); calendar dates use `Date`.
* "Interrompe o prazo" (Bases LVIII n.º 2, LXVII n.º 2, LXIX n.º 2) read as restarting the full period from the
  interrupting request (`tacitApprovalDay`); requests are given sorted, relative to submission.
* Base LIII: the update factor is kept exact as a fraction; the result is rounded once, after IVA, to the nearest
  multiple of 10$00 (n.º 6). Ties are not settled by the text: rounded half up. FX values in centavos per DM, so
  FX₀ = 9093 (90$93 = 1 DM). The IVA rate is an input.
* Base LXXVII a): the 3/4-term adjustment to 1 % of last year's gross revenue is applied whenever 3/4 of the
  projected term has elapsed (reception will by then have occurred); fractions of the projected term are inputs.
* Base LXXXVI n.º 3: fines per day of delay in bands; the 1 500 000 000$00 cap is on the total. n.º 6 (IPC update
  of the bounds) is a multiplicative input not modelled; base 1994 values are encoded.
* Base LXXXIX n.º 1 "notificação … com a antecedência mínima de um ano a partir do momento em que … tenham
  decorrido pelo menos quatro quintos": main reading = notice may only be sent once 4/5 has elapsed
  (`resgateOk`); alternative = only the buy-back's effect must fall after 4/5 (`resgateOkAlt`). The main reading
  is strictly stricter (`resgate_main_implies_alt`, `resgate_readings_differ`). The indemnity (n.º 4) is the
  amount bringing the shareholders' NPV to zero: `-npvBefore`; the text does not deal with a positive NPV
  (which would give a negative amount).
* Judgment calls ("justificada urgência", "significativo", "razoabilidade", gravity) are Bool inputs.

## Notes (not findings)
* Base LIII n.º 6 rounding vs Base LII n.º 5 (class 4 / class 1 ≤ 5): if the base tariffs sit at ratio 5, the
  mandatory rounding to 10$00 can push the charged ratio above 5 (`rounding_can_breach_ratio_cap`). The base
  table (LII n.º 3) is missing from the DB and n.º 6 allows "outra forma que venha a ser acordada", so this is
  only latent. Base LII n.º 2 (existing ≤ new) is preserved by the update since rounding is monotone
  (`update_preserves_order`).
* Base LXXXVI n.º 3: the sum of band minima over 90 days is 1 387 500 000$00, under the cap
  (`min_schedule_within_cap`), so cap and minima are compatible; band maxima hit the cap on day 35
  (`max_schedule_hits_cap_day35`). The bands end on day 90 and Base XCI j) opens rescission from day 91: no gap
  or overlap (`bands_and_rescission_partition`).
* Base LXXVII n.º 2 cites "multas contratuais aplicadas nos termos do n.º 3 da base LXXXVI" (delay fines only),
  while Base LXXXVI n.º 4 lets the caução pay any unpaid contractual fine; the broader rule governs, nothing lost.
* Base XCVI n.º 1 b) cites "base LXXXXVII" (non-standard numeral, presumably XCVII); Base CI n.º 7-8 "do base C".
  Drafting slips.
* Base LVI n.º 1: min ≤ max follows from the class ordering of LII n.º 3, and max ≤ 5 × min from LII n.º 5
  (`fine_bounds_ordered`, `fine_max_le_five_min`).
* Base XCVI n.º 4 b) gives the LLCR minimum only "quando calculado com uma base relativa a 1998".

## Findings
None.

## Left out
Bases XLVII n.º 1-4 (reserved rights, no condition), LII n.º 3 (table missing: "ver tabela no documento
original"), LII n.º 6-7 (rates fixed by contract / concedente), LVI n.º 2-4 and 6 (detection devices, approval,
competence, DL 17/91), LXXIX's coverage content beyond the stated amounts, XCI n.º 6 (general law indemnity),
CI n.º 11 (seat, language, ICC rules).
-/

namespace Law.Acts.DL_168_1994.P014

open Law

/-- Escudos to centavos. -/
def esc (x : Int) : Cents := x * 100

/-- One calendar year later, same day and month. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- One calendar month-count later, same day (no end-of-month normalisation). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Tacit approval with interruption: start at day 0 (submission); each request (days since submission, sorted)
made while the current period is running restarts it; approval falls `period` days after the last start. -/
def tacitApprovalDay (period : Nat) (requests : List Nat) : Nat :=
  requests.foldl (fun start r => if start ≤ r ∧ r < start + period then r else start) 0 + period

/-! ### Base XLVII — works on the existing bridge -/

/-- Source: DL 168/1994 [anexo] art. Base XLVII n.º 5 (vigor 1900-01-01). Lane restrictions for the reinforcement works (n.º 4) need written notice ≥ 48 h in advance, save justified urgency. -/
def closureNoticeOk (justifiedUrgency writtenNotice : Bool) (hoursInAdvance : Nat) : Bool :=
  justifiedUrgency || (writtenNotice && hoursInAdvance ≥ 48)

/-! ### Base XLVIII — inspection of the new crossing -/

/-- Indispensable works for entry into service (Base XLVIII n.º 3). -/
inductive Work
  | structures | paving | markings | lighting | fencing | safetyEquipment | environmentalMonitoring
  | drainage | noiseProtection | worksNeedingVehiclesOnLanes
  deriving DecidableEq, Repr

def Work.all : List Work :=
  [.structures, .paving, .markings, .lighting, .fencing, .safetyEquipment, .environmentalMonitoring,
   .drainage, .noiseProtection, .worksNeedingVehiclesOnLanes]

/-- Source: DL 168/1994 [anexo] art. Base XLVIII n.º 1 (vigor 1900-01-01). The inspection may be requested only after every indispensable work (n.º 3) and the reception tests are complete. -/
def readyToRequest (done : Work → Bool) (testsDone : Bool) : Bool :=
  Work.all.all done && testsDone

/-- Source: DL 168/1994 [anexo] art. Base XLVIII n.º 2 (vigor 1900-01-01). Request ≥ 15 days before the intended start, with a favourable unreserved opinion of the works supervisors. -/
def requestOk (daysBeforeStart : Nat) (favourableOpinion : Bool) : Bool :=
  daysBeforeStart ≥ 15 && favourableOpinion

/-- Source: DL 168/1994 [anexo] art. Base XLVIII n.º 1 (vigor 1900-01-01). The joint inspection lasts at most seven working days. -/
def inspectionDurationOk (workingDays : Nat) : Bool := workingDays ≤ 7

/-! ### Base XLIX — entry into service -/

/-- Source: DL 168/1994 [anexo] art. Base XLIX n.º 1 (vigor 1900-01-01). Deadline: 24:00 of 31 March 1998. -/
def entryDeadline : Date := ⟨1998, 3, 31⟩

/-- Days of delay of an entry into service on `d` (0 if on time). -/
def delayDays (d : Date) : Nat := d.toDays - entryDeadline.toDays

/-- Source: DL 168/1994 [anexo] art. Base XLIX n.º 2 (vigor 1900-01-01). Entry needs MOPTC authorisation by homologating a favourable inspection report; finishing works within 60 days of opening. -/
def entryAuthorised (homologated favourableGattel : Bool) : Bool := homologated && favourableGattel

def finishingOnTime (daysAfterOpening : Nat) : Bool := daysAfterOpening ≤ 60

/-- Source: DL 168/1994 [anexo] art. Base XLIX n.º 3 (vigor 1900-01-01). Operation and toll collection start on the entry date. -/
def tollsMayBeCollected (entry today : Date) : Bool := decide (entry ≤ today)

/-- Source: DL 168/1994 [anexo] art. Base XLIX n.º 4 (vigor 1900-01-01). As-built plans due within one year of the favourable report. -/
def asBuiltOnTime (report delivery : Date) : Bool := decide (delivery ≤ addYears report 1)

/-- Source: DL 168/1994 [anexo] art. Base XLIX n.º 5 (vigor 1900-01-01). Reception act: the homologated report, or, when finishing works were needed, the later report declaring the works receivable. -/
def receptionAct (homologation : Date) (finishingReport : Option Date) : Date :=
  finishingReport.getD homologation

/-! ### Base L — fourth lane -/

/-- Source: DL 168/1994 [anexo] art. Base L (vigor 1900-01-01). Four lanes per direction by the year after the first year with annual average daily traffic ≥ 52 000. -/
def fourLaneDeadline (aadt : List (Nat × Nat)) : Option Nat :=
  (aadt.find? (fun p => p.2 ≥ 52000)).map (fun p => p.1 + 1)

/-! ### Base LII — tolls -/

structure Vehicle where
  passengerOrMixedLight : Bool
  axles : Nat
  grossKg : Nat
  seats : Nat
  heightCm : Nat          -- measured vertically over the first axle
  fourWheelDrive : Bool   -- permanent or engageable
  automaticPayment : Bool

/-- Source: DL 168/1994 [anexo] art. Base LII n.º 4 (vigor 2005-02-18). Light passenger / mixed vehicles, 2 axles, 2300 < weight ≤ 3500 kg, ≥ 5 seats, 1,10 m ≤ height < 1,3 m, no 4WD, pay class 1 with automatic payment. -/
def payClass1 (v : Vehicle) : Bool :=
  v.passengerOrMixedLight && v.axles = 2 && 2300 < v.grossKg && v.grossKg ≤ 3500 && v.seats ≥ 5 &&
  110 ≤ v.heightCm && v.heightCm < 130 && !v.fourWheelDrive && v.automaticPayment

/-- Source: DL 168/1994 [anexo] art. Base LII n.º 2 (vigor 2005-02-18). Toll on the existing crossing never above the new one; n.º 5: class 4 at most 5 × class 1. -/
def tollsConsistent (existing new_ class1 class4 : Cents) : Bool :=
  existing ≤ new_ && class4 ≤ 5 * class1

inductive Direction | southNorth | northSouth deriving DecidableEq

/-- Source: DL 168/1994 [anexo] art. Base LII n.º 9 (vigor 2005-02-18). Tolls only south-north; n.º 1 right and duty to collect; n.º 8 non-collection only with prior authorisation, manifest urgency or traffic-authority order. -/
def mustCollect (dir : Direction) (authorisedNotToCollect urgency trafficOrder : Bool) : Bool :=
  dir = .southNorth && !(authorisedNotToCollect || urgency || trafficOrder)

/-! ### Base LIII — annual update -/

structure Indices where
  ipcPrev : Int   -- IPC at 30 September of year i-1
  ipc0 : Int      -- IPC at 31 December 1992
  ipdPrev : Int   -- OECD German CPI, 30 September of year i-1
  ipd0 : Int      -- same, 31 December 1992
  fxPrev : Int    -- mean DM/escudo rate, 15-29 November of year i-1 (centavos per DM)
  d : Int         -- D as defined in n.º 2 (centavos per DM)

/-- Source: DL 168/1994 [anexo] art. Base LIII n.º 2 (vigor 1900-01-01). FX₀: 90$93 = 1 DM. -/
def fx0 : Int := 9093

/-- Source: DL 168/1994 [anexo] art. Base LIII n.º 2 (vigor 1900-01-01). Weights in thousandths: a = 0,85 and b = 0,15 for i ≤ 18 (to 2010), then a = 1, b = 0; i = year − 1992. -/
def weightA (i : Nat) : Int := if i ≤ 18 then 850 else 1000
def weightB (i : Nat) : Int := if i ≤ 18 then 150 else 0

/-- Numerator and denominator of F_i. -/
def factorNum (i : Nat) (x : Indices) : Int :=
  weightA i * x.ipcPrev * fx0 * x.ipd0 + weightB i * (x.fxPrev + x.d) * x.ipdPrev * x.ipc0
def factorDen (x : Indices) : Int := 1000 * x.ipc0 * fx0 * x.ipd0

/-- Nearest multiple of 10$00 (1000 centavos) of `num / den` (den > 0), ties up. -/
def round10esc (num den : Int) : Cents := (2 * num + 1000 * den) / (2000 * den) * 1000

/-- Source: DL 168/1994 [anexo] art. Base LIII n.º 6 (vigor 1900-01-01). Charged toll: T₀ × F_i (n.º 2), plus IVA, rounded to the nearest 10$00. -/
def updatedToll (i : Nat) (x : Indices) (t0 : Cents) (iva : Rate) : Cents :=
  round10esc (t0 * factorNum i x * (100000 + iva)) (factorDen x * 100000)

/-- Source: DL 168/1994 [anexo] art. Base LIII n.º 4 (vigor 1900-01-01). Proposed tolls communicated by 7 December; n.º 5: concedente objects within 15 days of receipt; n.º 1: update in January. -/
def proposalOnTime (sent : Date) (year : Nat) : Bool := decide (sent ≤ ⟨year, 12, 7⟩)

def objectionOnTime (received objection : Date) : Bool := decide (objection.toDays ≤ received.toDays + 15)

/-- From 2011 (i > 18) the update depends on the Portuguese CPI only. -/
theorem factor_ipc_only_after_2010 (i : Nat) (h : 18 < i) (x y : Indices)
    (h1 : x.ipcPrev = y.ipcPrev) (h2 : x.ipd0 = y.ipd0) :
    factorNum i x = factorNum i y := by
  have : ¬ i ≤ 18 := by omega
  simp [factorNum, weightA, weightB, this, h1, h2]

/-- A proposal received on 7 December leaves the 15-day objection window ending 22 December, before the January
update. -/
theorem objection_window_before_january (y : Nat) :
    (Date.mk y 12 7).toDays + 15 < (Date.mk (y + 1) 1 1).toDays := by
  simp [Date.toDays] <;> omega

theorem round10esc_mono {a b den : Int} (hd : 0 < den) (h : a ≤ b) : round10esc a den ≤ round10esc b den := by
  unfold round10esc
  have hq : (2 * a + 1000 * den) / (2000 * den) ≤ (2 * b + 1000 * den) / (2000 * den) :=
    Int.ediv_le_ediv (by omega) (by omega)
  exact Int.mul_le_mul_of_nonneg_right hq (by decide)

/-- Base LII n.º 2 survives the update: if the base toll of the existing crossing is not above the new one, the
charged tolls keep that order (rounding is monotone). -/
theorem update_preserves_order (i : Nat) (x : Indices) (iva : Rate) (e n : Cents)
    (hf : 0 ≤ factorNum i x) (hiva : -100000 ≤ iva) (hden : 0 < factorDen x) (h : e ≤ n) :
    updatedToll i x e iva ≤ updatedToll i x n iva := by
  unfold updatedToll
  apply round10esc_mono (by omega)
  have h1 : e * factorNum i x ≤ n * factorNum i x := Int.mul_le_mul_of_nonneg_right h hf
  exact Int.mul_le_mul_of_nonneg_right h1 (by unfold Rate at hiva; omega)

/-- Base indices (F = 1). -/
def baseIdx : Indices := ⟨100, 100, 100, 100, 9093, 0⟩

/-- Note: base tolls at exactly ratio 5 (88$89 and 444$45 net), with an illustrative 17 % IVA, are charged
100$00 and 520$00: ratio 5,2 > 5 (Base LII n.º 5). -/
theorem rounding_can_breach_ratio_cap :
    updatedToll 2 baseIdx (esc 8889 / 100) 17000 = esc 100 ∧
    updatedToll 2 baseIdx (5 * (esc 8889 / 100)) 17000 = esc 520 ∧
    tollsConsistent 0 0 (updatedToll 2 baseIdx (esc 8889 / 100) 17000)
      (updatedToll 2 baseIdx (5 * (esc 8889 / 100)) 17000) = false := by
  decide

/-! ### Base LVI — non-payment -/

/-- Source: DL 168/1994 [anexo] art. Base LVI n.º 1 (vigor 1900-01-01). Fine frame for non-payment or tampered payment: 20 × class-1 toll to 20 × class-4 toll. -/
def nonPaymentFineFrame (class1 class4 : Cents) : Cents × Cents := (20 * class1, 20 * class4)

/-- Source: DL 168/1994 [anexo] art. Base LVI n.º 5 (vigor 1900-01-01). Fines collected: 60 % concedente, 40 % concessionária (exact, 10⁻⁵ centavo). -/
def fineSplit (amount : Cents) : Int × Int := (scaled amount 60000, scaled amount 40000)

theorem fine_bounds_ordered (c1 c4 : Cents) (h : c1 ≤ c4) :
    (nonPaymentFineFrame c1 c4).1 ≤ (nonPaymentFineFrame c1 c4).2 := by
  simp only [nonPaymentFineFrame, Cents] at *; omega

theorem fine_max_le_five_min (c1 c4 : Cents) (h : tollsConsistent 0 0 c1 c4 = true) :
    (nonPaymentFineFrame c1 c4).2 ≤ 5 * (nonPaymentFineFrame c1 c4).1 := by
  simp [tollsConsistent, nonPaymentFineFrame, Cents] at *; omega

/-! ### Bases LVIII and LXVII — manuals -/

/-- Source: DL 168/1994 [anexo] art. Base LVIII n.º 1 (vigor 1900-01-01). Operation manual due by 1 October 1995; n.º 2 tacit approval 60 days after submission, interrupted by change requests. -/
def operationManualOnTime (submitted : Date) : Bool := decide (submitted ≤ ⟨1995, 10, 1⟩)

def operationManualApprovalDay (requests : List Nat) : Nat := tacitApprovalDay 60 requests

/-- Source: DL 168/1994 [anexo] art. Base LVIII n.º 3 (vigor 1900-01-01). Relevant changes need authorisation, tacit if not refused within 20 working days; n.º 4 no advertising. -/
def manualChangeAuthorised (express refused : Bool) (workingDaysElapsed : Nat) : Bool :=
  express || (!refused && workingDaysElapsed > 20)

def advertisingAllowed : Bool := false

/-- Source: DL 168/1994 [anexo] art. Base LXVII n.º 1 (vigor 1900-01-01). Maintenance manual due by 1 October 1995; n.º 2 same 60-day tacit approval; n.º 3 same 20-working-day tacit authorisation of changes. -/
def maintenanceManualOnTime (submitted : Date) : Bool := decide (submitted ≤ ⟨1995, 10, 1⟩)

def maintenanceManualApprovalDay (requests : List Nat) : Nat := tacitApprovalDay 60 requests

def maintenanceChangeAuthorised (express refused : Bool) (workingDaysElapsed : Nat) : Bool :=
  manualChangeAuthorised express refused workingDaysElapsed

/-- A change request after day 60 comes too late to stop tacit approval. -/
theorem late_request_ignored (r : Nat) (h : 60 ≤ r) : operationManualApprovalDay [r] = 60 := by
  simp [operationManualApprovalDay, tacitApprovalDay]; omega

/-! ### Base LXIX — subcontracts -/

inductive Subcontract | designBuild | operationMaintenance | financing deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base LXIX n.º 1 (vigor 1900-01-01). Replacing, modifying or terminating these subcontracts (or contracting on their matter) without prior approval is null; n.º 2-3 approval tacit after 30 working days from a complete request, interrupted by clarification requests. -/
def subcontractActValid (approvedExpressly : Bool) (clarifications : List Nat) (wdSinceRequest : Nat) : Bool :=
  approvedExpressly || decide (wdSinceRequest ≥ tacitApprovalDay 30 clarifications)

/-- Source: DL 168/1994 [anexo] art. Base LXIX n.º 5 (vigor 1900-01-01). At the end of the concession all subcontracts cease except financing contracts. -/
def survivesConcessionEnd (s : Subcontract) : Bool := s = .financing

/-! ### Base LXXVII — guarantees -/

/-- Source: DL 168/1994 [anexo] art. Base LXXVII n.º 1 a) (vigor 1900-01-01). Caução (10⁻⁵ centavo): full until reception, −40 % after reception, and from 3/4 of the projected term always 1 % of last year's gross revenue. -/
def caucaoRequired (c0 : Cents) (receptionDone : Bool) (elapsed term : Nat) (prevGrossRevenue : Cents) : Int :=
  if 4 * elapsed ≥ 3 * term then scaled prevGrossRevenue 1000
  else if receptionDone then scaled c0 60000
  else scaled c0 100000

/-- Source: DL 168/1994 [anexo] art. Base LXXVII n.º 1 c) (vigor 1900-01-01). Performance guarantee in force until 10 years after the reception act. -/
def performanceGuaranteeInForce (reception today : Date) : Bool := decide (today ≤ addYears reception 10)

/-- Source: DL 168/1994 [anexo] art. Base LXXVII n.º 3 (vigor 1900-01-01). After a draw on the caução, full replenishment within 10 working days (failure: Base XCI l)). -/
def caucaoReplenishedInTime (workingDays : Nat) : Bool := workingDays ≤ 10

/-! ### Base LXXIX — insurance -/

/-- Source: DL 168/1994 [anexo] art. Base LXXIX c) (vigor 1900-01-01). Civil-liability cover ≥ 10 000 000 000$00 per claim; a) material-damage cover equal to new replacement cost (existing crossing only from its transfer). -/
def insuranceOk (rcLimit sumInsured replacementCost : Cents) (isExistingCrossing transferred : Bool) : Bool :=
  rcLimit ≥ esc 10000000000 && (isExistingCrossing && !transferred || sumInsured = replacementCost)

/-! ### Base LXXXI — supervision -/

inductive Aspect | economicFinancial | other deriving DecidableEq
inductive Supervisor | ministroFinancas | moptc | igf | gattel deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base LXXXI n.º 1 (vigor 1900-01-01). Finance minister for economic-financial aspects, MOPTC otherwise; n.º 2 during construction IGF and GATTEL respectively. -/
def supervisor (construction : Bool) : Aspect → Supervisor
  | .economicFinancial => if construction then .igf else .ministroFinancas
  | .other => if construction then .gattel else .moptc

/-- Source: DL 168/1994 [anexo] art. Base LXXXI n.º 3 (vigor 1900-01-01). Premises for GATTEL by 31 July 1995; n.º 5 reasonable tests at the concessionária's cost. -/
def premisesOnTime (d : Date) : Bool := decide (d ≤ ⟨1995, 7, 31⟩)

def testCostOnConcessionaria (requestedReasonably : Bool) : Bool := requestedReasonably

/-! ### Base LXXXVI — contractual fines -/

/-- Source: DL 168/1994 [anexo] art. Base LXXXVI n.º 1 (vigor 1900-01-01). General contractual fine 1 000 000$00 to 100 000 000$00 by gravity; n.º 2 per day when the breach is a delay. -/
def generalFineOk (fine : Cents) : Bool := esc 1000000 ≤ fine && fine ≤ esc 100000000

/-- Source: DL 168/1994 [anexo] art. Base LXXXVI n.º 3 (vigor 1900-01-01). Per-day fine bands for delay `k` (1-based) of entry into service. -/
def delayBand (k : Nat) : Option (Cents × Cents) :=
  if 1 ≤ k ∧ k ≤ 15 then some (esc 10000000, esc 30000000)
  else if 16 ≤ k ∧ k ≤ 30 then some (esc 12500000, esc 50000000)
  else if 31 ≤ k ∧ k ≤ 60 then some (esc 15000000, esc 70000000)
  else if 61 ≤ k ∧ k ≤ 90 then some (esc 20000000, esc 100000000)
  else none

/-- Source: DL 168/1994 [anexo] art. Base LXXXVI n.º 3 (vigor 1900-01-01). Overall cap on delay fines: 1 500 000 000$00. -/
def delayFineCap : Cents := esc 1500000000

/-- A schedule of daily delay fines (day 1 first) is lawful if each lies in its band and the total within the cap. -/
def delayScheduleOk (fines : List Cents) : Bool :=
  (fines.zipIdx 1).all (fun (f, k) => match delayBand k with
    | some (lo, hi) => lo ≤ f && f ≤ hi
    | none => false) && fines.foldl (· + ·) 0 ≤ delayFineCap

def bandMin (k : Nat) : Cents := ((delayBand k).map (·.1)).getD 0
def bandMax (k : Nat) : Cents := ((delayBand k).map (·.2)).getD 0

/-- Source: DL 168/1994 [anexo] art. Base LXXXVI n.º 4 (vigor 1900-01-01). Fines unpaid 10 working days after being fixed may be paid from the caução. -/
def mayDrawCaucao (paid : Bool) (wdSinceFixed : Nat) : Bool := !paid && wdSinceFixed > 10

theorem min_schedule_within_cap :
    ((List.range 90).map (fun j => bandMin (j + 1))).foldl (· + ·) 0 = esc 1387500000 ∧
    delayScheduleOk ((List.range 90).map (fun j => bandMin (j + 1))) = true := by
  decide +kernel

theorem max_schedule_hits_cap_day35 :
    ((List.range 34).map (fun j => bandMax (j + 1))).foldl (· + ·) 0 ≤ delayFineCap ∧
    delayFineCap < ((List.range 35).map (fun j => bandMax (j + 1))).foldl (· + ·) 0 := by
  decide +kernel

/-! ### Base LXXXIX — buy-back -/

/-- Source: DL 168/1994 [anexo] art. Base LXXXIX n.º 1 (vigor 1900-01-01). Main reading: notice only once 4/5 of the projected term has elapsed, buy-back effective ≥ 1 year after notice. -/
def resgateOk (publicInterest : Bool) (elapsedAtNotice elapsedAtEffect term : Nat) (notice effect : Date) : Bool :=
  publicInterest && decide (5 * elapsedAtNotice ≥ 4 * term) && decide (addYears notice 1 ≤ effect) &&
  decide (elapsedAtNotice ≤ elapsedAtEffect)

/-- Alternative reading: only the effect must fall after 4/5, with ≥ 1 year notice. -/
def resgateOkAlt (publicInterest : Bool) (elapsedAtNotice elapsedAtEffect term : Nat) (notice effect : Date) : Bool :=
  publicInterest && decide (5 * elapsedAtEffect ≥ 4 * term) && decide (addYears notice 1 ≤ effect) &&
  decide (elapsedAtNotice ≤ elapsedAtEffect)

/-- Source: DL 168/1994 [anexo] art. Base LXXXIX n.º 4 (vigor 1900-01-01). Indemnity: the amount bringing the shareholders' NPV (at the last projected IRR) to zero; n.º 2 concedente takes over subcontracts. -/
def resgateIndemnity (npvBefore : Cents) : Cents := -npvBefore

theorem resgate_main_implies_alt (p : Bool) (a b t : Nat) (n e : Date) :
    resgateOk p a b t n e = true → resgateOkAlt p a b t n e = true := by
  simp only [resgateOk, resgateOkAlt, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨⟨hp, h1⟩, h2⟩, h3⟩
  exact ⟨⟨⟨hp, by omega⟩, h2⟩, h3⟩

theorem resgate_readings_differ :
    resgateOk true 70 80 100 ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ = false ∧
    resgateOkAlt true 70 80 100 ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ = true := by decide

/-! ### Base XCI — rescission -/

/-- Grounds of Base XCI n.º 1 a)-p) (no k)). -/
inductive Ground
  | objectDeviation | dissolution | insolvency | interruption | noResumptionAfterSequestration
  | lossOfControl | unauthorisedEncumbrance | unauthorisedTransfer | unauthorisedContractChange
  | entryDelay | caucaoNotReplenished | wrongTolls | refusalToMaintain | obstruction | courtNoncompliance
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XCI n.º 1 j) (vigor 1994-06-30). Delay of entry into service over 90 days; l) caução not replenished per Base LXXVII n.º 3. -/
def entryDelayGround (delay : Nat) : Bool := delay > 90

def caucaoGround (wdSinceDraw : Nat) (replenished : Bool) : Bool := !replenished && !caucaoReplenishedInTime wdSinceDraw

/-- Source: DL 168/1994 [anexo] art. Base XCI n.º 2 (vigor 1994-06-30). Rescission (n.º 3) for a grave breach: if curable, only after notice to cure, the fixed period lapsed and the breach not cured; effective on communication (n.º 4). -/
def mayRescind (graveBreach curable notified periodLapsed cured : Bool) : Bool :=
  graveBreach && (!curable || (notified && periodLapsed && !cured))

/-- Source: DL 168/1994 [anexo] art. Base XCI n.º 5 (vigor 1994-06-30). In substantiated urgency the concedente may sequester at once, keeping the cure procedure. -/
def maySequester (rescissionGroundExists urgency : Bool) : Bool := rescissionGroundExists && urgency

/-- Every day of delay is either fined per Base LXXXVI n.º 3 or a rescission ground under Base XCI j), never both. -/
theorem bands_and_rescission_partition (k : Nat) (hk : 1 ≤ k) :
    ((delayBand k).isSome = true) ≠ (entryDelayGround k = true) := by
  unfold delayBand entryDelayGround
  by_cases h1 : 1 ≤ k ∧ k ≤ 15 <;> by_cases h2 : 16 ≤ k ∧ k ≤ 30 <;> by_cases h3 : 31 ≤ k ∧ k ≤ 60 <;>
    by_cases h4 : 61 ≤ k ∧ k ≤ 90 <;> simp [h1, h2, h3, h4] <;> omega

/-! ### Base XCVI — financial rebalancing -/

inductive Event
  | unilateralModification (significant : Bool)
  | forceMajeure (ledToRescission : Bool)
  | fxShock (substantial : Bool)
  | specificLaw (significant portuguese : Bool)
  | generalLaw
  | expressProvision
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 1 (vigor 1900-01-01). Events giving a right to rebalancing; n.º 2 general (incl. tax) law excluded. -/
def eligibleEvent : Event → Bool
  | .unilateralModification s => s
  | .forceMajeure r => !r
  | .fxShock s => s
  | .specificLaw s _ => s
  | .generalLaw => false
  | .expressProvision => true

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 4 a) (vigor 1900-01-01). Minimum annual debt-service cover ratio (thousandths): 1998 (2nd half) 1,13, 1999 1,19, other years 1,25; b) LLCR 1,69 (1998 base); c) NPV ≥ 0 at 11,43 %. -/
def adscrMin (year : Nat) : Nat := if year = 1998 then 1130 else if year = 1999 then 1190 else 1250
def llcrMin1998 : Nat := 1690
def npvDiscountRate : Rate := 11430

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 6 (vigor 1900-01-01). Rebalancing only if some ADSCR or the LLCR drops by more than 0,01, or the shareholders' IRR by more than 0,1 %. -/
def materialImpact (maxAdscrDrop llcrDrop : Nat) (irrDrop : Rate) : Bool :=
  maxAdscrDrop > 10 || llcrDrop > 10 || irrDrop > 100

structure Restored where
  adscr : Bool
  llcr : Bool
  npv : Bool

def mustIncludeAdscr (construction : Bool) : Event → Bool
  | .unilateralModification _ => !construction
  | .specificLaw _ pt => !construction && pt
  | _ => false

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 3 (vigor 1900-01-01). Two of the three key criteria are restored; n.º 5 the ADSCR must be one of them after construction for events a) and Portuguese d). -/
def restorationOk (construction : Bool) (e : Event) (r : Restored) : Bool :=
  [r.adscr, r.llcr, r.npv].count true = 2 && (!mustIncludeAdscr construction e || r.adscr)

inductive Modality | extension | tollIncrease | directCompensation | combination deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 8 (vigor 1900-01-01). During construction, events a), e) and Portuguese d) are rebalanced only by direct compensation; otherwise n.º 7 the concedente chooses. -/
def modalityAllowed (construction : Bool) (e : Event) (m : Modality) : Bool :=
  let forced := construction && match e with
    | .unilateralModification _ | .expressProvision => true
    | .specificLaw _ pt => pt
    | _ => false
  !forced || m = .directCompensation

/-- Source: DL 168/1994 [anexo] art. Base XCVI n.º 10 (vigor 1900-01-01). The concessionária must notify the event within 30 days of its occurrence. -/
def rebalancingRight (e : Event) (daysToNotify maxAdscrDrop llcrDrop : Nat) (irrDrop : Rate) : Bool :=
  eligibleEvent e && daysToNotify ≤ 30 && materialImpact maxAdscrDrop llcrDrop irrDrop

/-- Cliff of n.º 6: a drop of exactly 0,01 in every ratio and 0,1 % in IRR gives no right; one more thousandth does. -/
theorem impact_threshold_strict :
    materialImpact 10 10 100 = false ∧ materialImpact 11 0 0 = true := by decide

/-! ### Bases C and CI — dispute resolution -/

/-- Source: DL 168/1994 [anexo] art. Base C n.º 3 (vigor 1900-01-01). Defence within 10 working days; n.º 5 opinion within 10 working days of the defence (or of the end of its period), unless the parties agree a specific period. -/
def defenceOnTime (wd : Nat) : Bool := wd ≤ 10

def opinionOnTime (agreedPeriod : Option Nat) (wdSinceDefence : Nat) : Bool :=
  wdSinceDefence ≤ agreedPeriod.getD 10

/-- Source: DL 168/1994 [anexo] art. Base CI n.º 3 (vigor 1900-01-01). The expert opinion becomes final if no party submits to arbitration within 20 working days of its communication (n.º 1). -/
def opinionFinal (wdSinceCommunicated : Nat) (submitted : Bool) : Bool :=
  !submitted && wdSinceCommunicated > 20

/-- Source: DL 168/1994 [anexo] art. Base CI n.º 7 (vigor 1900-01-01). Direct arbitration when no opinion issued within the Base C n.º 5 period. -/
def mayGoDirectToArbitration (opinionIssuedOnTime : Bool) : Bool := !opinionIssuedOnTime

/-- Source: DL 168/1994 [anexo] art. Base CI n.º 2 (vigor 1900-01-01). No one who acted as expert may be arbitrator. -/
def arbitratorEligible (wasExpert : Bool) : Bool := !wasExpert

/-- Source: DL 168/1994 [anexo] art. Base CI n.º 4 (vigor 1900-01-01). Respondent appoints its arbitrator within 20 working days; n.º 5 third arbitrator within 10 working days, else ICC rules. -/
def thirdArbitratorByIcc (wdSinceRespondentAppointment : Nat) (appointed : Bool) : Bool :=
  !appointed && wdSinceRespondentAppointment > 10

def respondentOnTime (wd : Nat) : Bool := wd ≤ 20

/-- Source: DL 168/1994 [anexo] art. Base CI n.º 10 (vigor 1900-01-01). Award within six months of constitution; n.º 9 no appeal except where the concessionária rescinded. -/
def awardOnTime (constituted award : Date) : Bool := decide (award ≤ addMonths constituted 6)

def appealAllowed (rescissionByConcessionaria : Bool) : Bool := rescissionByConcessionaria

end Law.Acts.DL_168_1994.P014
