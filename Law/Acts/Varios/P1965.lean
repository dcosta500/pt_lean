import Law.Common

/-!
# Varios batch 1965: Portaria 254-A/2016, Portaria 298/2016, Portaria 33/2019, Portaria 183/2020,
# Portaria 75-B/2021, Portaria 164-A/2022

## Articles formalized
* Portaria 254-A/2016 (PDR 2020 support to producer organisations / multiproduct producer groups):
  art. 5 (beneficiary eligibility, wine-sector merger test with the 20 % turnover floor and 3-month window, tax
  regularity checkable until the first payment request), art. 6 (plan of 3-5 years for OPs, 3 years for multiproduct
  APs, 1-3 years when more than two years passed since recognition), art. 9 (annual cap: min(100 000 €, 10/9/8/7/6 %
  of VPC)), art. 12 (45 / 60 / 5 working-day deadlines, missing documents as ground for non-approval), art. 13
  (30 working days for acceptance, caducity unless justified), art. 14 (start within 6 months of acceptance,
  extension), art. 15 (advance up to 20 % with 100 % guarantee, last payment request deadline, closure-year limit).
* Portaria 298/2016 (paid policing services): art. 3 (10 working days' notice, 5 working-day decision, refusal for
  missing documents), art. 4 (4-hour minimum, schedule choice, fractions with 15-minute tolerance, 6-8 h as two
  periods, animal preparation hours), art. 6 (Table A / Table B by event type, 2 € admin fee per element for
  Table A), art. 7 (payment 3 working days before, 5th working day for regular services, 30-day settlement, 24-hour
  cancellation, non-payment means no service).
* Portaria 33/2019 art. 7 (suspension of decision deadlines, extinction for non-payment avoided by paying double within
  10 days, desertion after six months), art. 14 (transitional regime by request date).
* Portaria 183/2020 art. 2 (PLA course addressees), art. 6 (group size 15-20 unless authorised), art. 12 (working
  group of up to two representatives per entity, 10-day nomination deadline).
* Portaria 75-B/2021 (Garantir Cultura, companies): art. 2 (PME thresholds, completion within 9 months), art. 8
  (project eligibility: area, 9-month execution, 5 000 € minimum), art. 9 (expenses from 2021-01-01, 500 € accountant
  cap), art. 11 (10 / 20 / 3 working-day deadlines, selection until 2021-12-31, 30-day acceptance), art. 12 (75 % / 90 %
  rate, 50k / 75k / 100k caps), art. 13 (50 % + 45 % + 5 % tranches, 30 working-day final request), art. 14
  (prohibited acts during the support period and 60 working days after the final request).
* Portaria 164-A/2022 art. 2 (reduced ISP rates for petrol and diesel, mainland).

## Modelling choices and readings
* Working-day deadlines are modelled as counts of working days elapsed since the trigger (the calendar is outside the
  text); calendar-day deadlines use `Date.addDays`; month deadlines use `addMonths` / `subMonths` (same day number,
  clamped to month end).
* Money in cents, rates in milli-percent (`Law.Common`). Judgment-laden conditions ("coerência técnica",
  "casos excecionais", "motivo justificado") are `Bool` inputs.
* Portaria 254-A/2016 art. 5 n.º 1 b) iv) "até três meses antes": read as "within the three months before" the
  recognition request. Art. 6 n.º 3 ("reconhecimento como organização de produtores") is read as applying to OPs only.
  Art. 15 n.º 4 "se esta for superior": the later of the two deadlines. Art. 15 n.º 6 (closure year) is read as an
  additional, non-extendable limit (n.º 5 extends only "o prazo estabelecido no número anterior").
* Portaria 298/2016 art. 4: durations in minutes. A started fraction is charged in full (the
  15-minute tolerance of n.º 5 supports that reading). The tolerance applies to the first fraction
  after the initial 4 hours (n.º 5 "do final das 4 horas"); for services over 8 hours (n.º 3 c)) the
  fractions after the last whole 4-hour period are counted without tolerance. Animal preparation
  time (n.º 8) is added to the duration before billing. Prices of Tables A and B are taken from
  Anexo II (read from the DB) to evaluate the finding.
* Portaria 75-B/2021 art. 13: the 45 % and 5 % tranches are read as percentages of the incentive computed on the
  actually incurred expenses ("incentivo apurado"), the 50 % advance as a percentage of the approved incentive.
* Portaria 164-A/2022 art. 2: the pre-reduction rate (rate + reduction) is derived arithmetically only; it is not
  checked against Portaria 301-A/2018 (not read).

## Findings
* Portaria 298/2016 art. 4 n.º 3 b) / c) (depends on the reading): between 6 and 8 hours the service
  is billed as two 4-hour periods (the fractions roll into a period), but above 8 hours the text
  bills «períodos de 4 horas, acrescidos do custo das frações que vão além desses períodos», with no
  rolling of fractions into a further period.
  - If a started fraction is charged in full, a service of 11 h 30 costs more than a service of 12
    h, because in Anexo II four hourly fractions cost more than one 4-hour period (e.g. Table A,
    Oficial, weekday: 4 × 15,84 € > 60,51 €): `longer_service_cheaper_tableA_oficial`, general form
    `eleven_and_half_hours_dearer_than_twelve`; every cell of both tables:
    `longer_service_dearer_everywhere`.
  - If only complete fractions of 60 minutes (n.º 4) are charged, there are at most three beyond the
    last period, which cost less than a period in every cell, and the defect disappears. It also
    disappears if this step of the table is a choice of the portaria: no two rules contradict each
    other.
  - `billed` and `cost` encode the first reading; no definition encodes the second.

## Notes
* Portaria 298/2016 art. 4 n.º 4 (fractions start "imediatamente após a duração mínima") and n.º 5 (the first starts
  "após 15 minutos") pull in different directions; n.º 5 is read as a counting tolerance.
* Portaria 298/2016 art. 4: the 6 h / 6 h 01 cliff (one period plus two fractions vs two periods) is intended by
  n.º 3 b) (`six_hour_cliff`).
* Portaria 33/2019 art. 14 n.º 1 says "após 1 de janeiro de 2019" and n.º 3 "até 31 de dezembro de 2018"; a request on
  1 January 2019 is covered by n.º 2 ("entre 1 de janeiro de 2019"), so no gap arises: drafting slip only.
* Portaria 254-A/2016 art. 5 n.º 1 b) ii): the 20 % turnover floor caps a qualifying merger at five entities
  (`merger_at_most_five`).
* Portaria 75-B/2021 art. 12: for the same eligible expenses above 66 666,67 € a small company gets more than a
  micro-company (`small_beats_micro_example`), because the micro cap is lower; this is a design choice, not a finding.
* Portaria 75-B/2021 art. 13: if the incentive computed on actual expenses falls below half the approved incentive,
  the 50 % advance exceeds the entitlement; the article only provides recovery in the n.º 5 cases (left to the general
  regime, not modelled).

## Left out
Content lists of the action plan (254-A/2016 art. 6 n.º 2), the eligible-expense typology of 75-B/2021 art. 9 a)-e)
(kept as a category flag), Anexos I, III, IV of Portaria 298/2016 ("ver documento original"), the logistic support of
art. 6 n.º 5, the debt certificate of art. 7 n.º 7 (reference to DL 191/99).
-/

namespace Law.Acts.Varios.P1965

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def laterOf (a b : Date) : Date := if a ≤ b then b else a
def earlierOf (a b : Date) : Date := if a ≤ b then a else b

/-! # Portaria 254-A/2016 -/

namespace P254A_2016

/-- A legal person taking part in the merger (art. 5 n.º 1 b)). -/
structure MergingEntity where
  previouslyRecognized : Bool
  turnover : Nat           -- cents
  deriving Repr

/-- Source: Portaria 254-A/2016 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Wine-sector merger test: two or more
entities, none previously recognised, each with at least 20 % of total turnover, merger by creation or incorporation,
merger within the three months before the recognition request. -/
def mergerOk (es : List MergingEntity) (creationOrIncorporation : Bool) (mergerDate request : Date) : Bool :=
  let total := (es.map (·.turnover)).foldr (· + ·) 0
  decide (2 ≤ es.length)
    && es.all (fun e => !e.previouslyRecognized)
    && es.all (fun e => decide (100 * e.turnover ≥ 20 * total))
    && creationOrIncorporation
    && decide (subMonths request 3 ≤ mergerDate) && decide (mergerDate ≤ request)

structure Applicant where
  isPME : Bool
  wineSector : Bool
  merger : List MergingEntity
  creationOrIncorporation : Bool
  mergerDate : Date
  recognitionRequest : Date
  ownFundingMeans : Bool
  /-- tax and social-security situation regular at the application date -/
  taxRegularAtApplication : Bool
  /-- … or by the first payment request (n.º 2) -/
  taxRegularByFirstPaymentRequest : Bool
  feaderFeagaRegular : Bool
  guaranteeToIFAP : Bool
  convictedFeaderFeaga : Bool

/-- Source: Portaria 254-A/2016 [decreto] art. 5 (vigor 1900-01-01). Beneficiary eligibility (n.º 1 a)-f)), with the
tax condition d) assessable until the first payment request (n.º 2). The DL 159/2014 art. 13 criteria are a separate
input. -/
def eligible (a : Applicant) (dl159Criteria : Bool) : Bool :=
  dl159Criteria && a.isPME
    && (!a.wineSector || mergerOk a.merger a.creationOrIncorporation a.mergerDate a.recognitionRequest)
    && a.ownFundingMeans
    && (a.taxRegularAtApplication || a.taxRegularByFirstPaymentRequest)
    && (a.feaderFeagaRegular || a.guaranteeToIFAP)
    && !a.convictedFeaderFeaga

theorem sum_bound (l : List Nat) (c : Nat) (h : ∀ x ∈ l, c ≤ 5 * x) :
    l.length * c ≤ 5 * l.foldr (· + ·) 0 := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    have := ih (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, List.foldr_cons, Nat.succ_mul]
    omega

/-- The 20 % floor of art. 5 n.º 1 b) ii) means at most five entities can merge (when total turnover is positive). -/
theorem merger_at_most_five (es : List MergingEntity) (c : Bool) (d r : Date)
    (h : mergerOk es c d r = true) (hpos : 0 < (es.map (·.turnover)).foldr (· + ·) 0) :
    es.length ≤ 5 := by
  simp only [mergerOk, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨_h1, _h2⟩, h3⟩, _h4⟩, _h5⟩, _h6⟩ := h
  generalize hT : (es.map (·.turnover)).foldr (· + ·) 0 = T at h3 hpos
  have key := sum_bound (es.map (·.turnover)) (20 * T / 20) (by
    intro x hx
    simp only [List.mem_map] at hx
    obtain ⟨e, he, rfl⟩ := hx
    have := h3 e he
    omega)
  rw [List.length_map, hT] at key
  have : 20 * T / 20 = T := by omega
  rw [this] at key
  exact Nat.le_of_mul_le_mul_right key hpos

inductive Kind | organisation | multiproductGroup
  deriving DecidableEq, Repr

/-- Source: Portaria 254-A/2016 [decreto] art. 6 n.º 1 b), n.º 3 (vigor 2021-12-23). Allowed plan durations in years:
3-5 for OPs, 3 for multiproduct groups; 1-3 for OPs when more than two years passed between recognition and
application. -/
def durationOk (k : Kind) (recognition application : Date) (years : Nat) : Bool :=
  match k with
  | .organisation =>
    if addMonths recognition 24 < application then decide (1 ≤ years ∧ years ≤ 3)
    else decide (3 ≤ years ∧ years ≤ 5)
  | .multiproductGroup => years == 3

/-- Source: Portaria 254-A/2016 [decreto] art. 6 n.º 1 (vigor 2021-12-23). Operation eligibility: objectives of
art. 2, plan approved by the general meeting starting after the application, allowed duration, coherence. -/
def operationEligible (k : Kind) (recognition application planStart : Date) (years : Nat)
    (fitsObjectives approvedByAG coherent : Bool) : Bool :=
  fitsObjectives && approvedByAG && decide (application < planStart)
    && durationOk k recognition application years && coherent

/-- Under n.º 3 the only duration allowed both before and after the two-year mark is three years. -/
theorem op_duration_overlap (r a a' : Date) (y : Nat) (hlate : addMonths r 24 < a) (hearly : ¬ addMonths r 24 < a') :
    (durationOk .organisation r a y && durationOk .organisation r a' y) = true ↔ y = 3 := by
  simp only [durationOk, hlate, hearly, if_true, if_false, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Source: Portaria 254-A/2016 [decreto] art. 9 n.º 2 b) (vigor 2021-12-23). VPC percentage by plan year. -/
def vpcRate : Nat → Rate
  | 1 => 10000 | 2 => 9000 | 3 => 8000 | 4 => 7000 | 5 => 6000 | _ => 0

/-- Source: Portaria 254-A/2016 [decreto] art. 9 n.º 2 (vigor 2021-12-23). Annual maximum non-repayable grant:
min(100 000 €, rate × VPC), exact in units of 10⁻⁵ cent. -/
def maxAnnualAid (year : Nat) (vpc : Cents) : Int :=
  min (10000000 * 100000) (vpc * vpcRate year)

/-- Degressive: for the same VPC the cap never rises from one plan year to the next. -/
theorem aid_degressive (y : Nat) (vpc : Cents) (hv : 0 ≤ vpc) (hy : 1 ≤ y) :
    maxAnnualAid (y + 1) vpc ≤ maxAnnualAid y vpc := by
  unfold maxAnnualAid
  have : vpcRate (y + 1) ≤ vpcRate y := by
    obtain _|_|_|_|_|_|n := y
    all_goals first | omega | decide | simp [vpcRate]
  have := Int.mul_le_mul_of_nonneg_left this hv
  omega

/-- In year 1 the 100 000 € ceiling binds exactly when VPC exceeds 1 000 000 €. -/
theorem year1_ceiling_binds (vpc : Cents) :
    maxAnnualAid 1 vpc = 10000000 * 100000 ↔ 100000000 ≤ vpc := by
  unfold maxAnnualAid; rw [show vpcRate 1 = 10000 from rfl, Int.min_def]; simp only [Cents] at *; split <;> omega

/-- Source: Portaria 254-A/2016 [decreto] art. 12 n.º 2, 3, 6 (vigor 1900-01-01). Procedure: opinion within 45
working days and decision within 60 working days of the application deadline, communication within 5 working days of
the decision; missing documents or no answer are a ground for non-approval. -/
structure Art12 where
  wdToOpinion : Nat
  wdToDecision : Nat
  wdDecisionToCommunication : Nat

def Art12.timely (p : Art12) : Bool :=
  p.wdToOpinion ≤ 45 && p.wdToDecision ≤ 60 && p.wdDecisionToCommunication ≤ 5

/-- Source: Portaria 254-A/2016 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Non-delivery of requested documents or no
answer allows non-approval. -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 254-A/2016 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Approval lapses if the acceptance term is
not submitted within 30 working days, unless a justified reason not imputable to the beneficiary is accepted. -/
def approvalLapses (wdToAcceptance : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted && match wdToAcceptance with
    | none => true
    | some n => decide (30 < n)

/-- Source: Portaria 254-A/2016 [decreto] art. 14 (vigor 1900-01-01). Physical execution starts within six months of
the authenticated acceptance and ends by the plan deadline, unless the manager authorised an extension. -/
def executionOk (acceptance start finish planEnd : Date) (extended : Bool) : Bool :=
  extended || (decide (start ≤ addMonths acceptance 6) && decide (finish ≤ planEnd))

/-- Source: Portaria 254-A/2016 [decreto] art. 15 n.º 2 (vigor 2025-06-18). Advance of at most 20 % of approved public
expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100 ≤ approvedPublic * 20) && decide (advance ≤ guarantee)

/-- Source: Portaria 254-A/2016 [decreto] art. 15 n.º 4, 6 (vigor 2025-06-18). Deadline for the last payment request:
the later of conclusion + 90 days and VPC communication + 30 days; in the PDR 2020 closure year, also no later than
three months before the closure date. -/
def lastRequestDeadline (conclusion vpcComm : Date) (closure : Option Date) : Date :=
  let base := laterOf (conclusion.addDays 90) (vpcComm.addDays 30)
  match closure with
  | none => base
  | some c => earlierOf base (subMonths c 3)

/-- Source: Portaria 254-A/2016 [decreto] art. 15 n.º 3-6 (vigor 2025-06-18). The last request is timely if submitted
by the deadline (n.º 4), or IFAP authorised an extension (n.º 5, not for the closure-year limit of n.º 6). -/
def lastRequestTimely (conclusion vpcComm submitted : Date) (closure : Option Date) (ifapExtension : Bool) : Bool :=
  match closure with
  | none => ifapExtension || decide (submitted ≤ lastRequestDeadline conclusion vpcComm none)
  | some c => decide (submitted ≤ subMonths c 3)
      && (ifapExtension || decide (submitted ≤ lastRequestDeadline conclusion vpcComm none))

example : lastRequestDeadline ⟨2025, 3, 1⟩ ⟨2025, 5, 15⟩ none = ⟨2025, 6, 14⟩ := by decide

end P254A_2016

/-! # Portaria 298/2016 -/

namespace P298_2016

/-- Source: Portaria 298/2016 [decreto] art. 3 n.º 2, 3, 4, 6 (vigor 2026-02-25). Request at least 10 working days
before the start (shorter in exceptional cases accepted by the force), decision within 5 working days of entry,
refusal if documentary proof was not produced in time. -/
def requestOk (wdNotice : Nat) (exceptionalAccepted : Bool) : Bool :=
  decide (10 ≤ wdNotice) || exceptionalAccepted

def decisionTimely (wdFromEntry : Nat) : Bool := wdFromEntry ≤ 5

def refusalGround (proofInTime : Bool) : Bool := !proofInTime

/-- Source: Portaria 298/2016 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Fractions after the first 4 hours: 60-minute
fractions, the first counting only after a 15-minute tolerance; a started fraction is charged. -/
def fracsWithTolerance (r : Nat) : Nat := if r ≤ 15 then 0 else (r - 15 + 59) / 60

/-- Started 60-minute fractions without tolerance (n.º 3 c), n.º 4). -/
def fracs (r : Nat) : Nat := (r + 59) / 60

/-- Source: Portaria 298/2016 [decreto] art. 4 n.º 8 (vigor 1900-01-01). One extra hour for dogs, two for horses. -/
def effectiveMinutes (minutes : Nat) (dogs horses : Bool) : Nat :=
  minutes + (if dogs then 60 else 0) + (if horses then 120 else 0)

/-- Source: Portaria 298/2016 [decreto] art. 4 n.º 1, 3, 4, 5 (vigor 1900-01-01). Billed (4-hour periods, hourly
fractions) for a service of `d` minutes: minimum 4 h; 4-6 h one period plus fractions; 6-8 h two periods; over 8 h
whole 4-hour periods plus the fractions beyond them. -/
def billed (d : Nat) : Nat × Nat :=
  if d ≤ 240 then (1, 0)
  else if d ≤ 360 then (1, fracsWithTolerance (d - 240))
  else if d ≤ 480 then (2, 0)
  else (d / 240, fracs (d % 240))

/-- Cost per element given the period price `P` and the hourly price `F`. -/
def cost (P F : Cents) (d : Nat) : Cents := (billed d).1 * P + (billed d).2 * F

inductive Sched | day | night
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2016 [decreto] art. 4 n.º 2 (vigor 1900-01-01). When the 4-hour minimum spans both schedules,
the schedule with the longer time applies; equal time is billed at the 20h-8h rate. -/
def scheduleFor (dayMin nightMin : Nat) : Sched := if nightMin < dayMin then .day else .night

/-- The 6 h / 6 h 01 cliff of n.º 3 b): one period plus two fractions vs two periods. -/
theorem six_hour_cliff (P F : Cents) : cost P F 360 = P + 2 * F ∧ cost P F 361 = 2 * P := by
  simp [cost, billed, fracsWithTolerance]

/-- Finding (depends on the reading): if a started fraction is charged in full, whenever four hourly
fractions cost more than one period an 11 h 30 service costs more than a 12 h one (n.º 3 c) does not
roll fractions into a period, unlike n.º 3 b)). If only complete fractions are charged, or the step
is a choice of the portaria, there is no defect. -/
theorem eleven_and_half_hours_dearer_than_twelve (P F : Cents) (h : P < 4 * F) :
    cost P F 720 < cost P F 690 := by
  have h1 : billed 720 = (3, 0) := by decide
  have h2 : billed 690 = (2, 4) := by decide
  simp only [cost, h1, h2]; simp only [Cents] at *; omega

inductive Table | A | B
  deriving DecidableEq, Repr

inductive Cat | oficial | sargentoChefe | agente
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2016 [anexo2] art. TABELA A (vigor 2026-02-25). Source: Portaria 298/2016 [anexo2] art.
TABELA B (vigor 2026-02-25). (4-hour period, additional hour) per element, in cents; agents in coordination functions
are billed as Sargento/Chefe. -/
def prices : Table → Cat → Sched → Cents × Cents
  | .A, .oficial, .day => (6051, 1584)       | .A, .oficial, .night => (8596, 2203)
  | .A, .sargentoChefe, .day => (5434, 1448) | .A, .sargentoChefe, .night => (7703, 2067)
  | .A, .agente, .day => (5160, 1311)        | .A, .agente, .night => (7427, 1931)
  | .B, .oficial, .day => (5160, 1584)       | .B, .oficial, .night => (7634, 1999)
  | .B, .sargentoChefe, .day => (4127, 1311) | .B, .sargentoChefe, .night => (6121, 1722)
  | .B, .agente, .day => (3646, 1036)        | .B, .agente, .night => (5434, 1448)

/-- Concrete instance of the finding, in the same reading: Table A, Oficial, weekday 8h-20h: 11 h 30
costs 184,38 €, 12 h costs 181,53 €. -/
theorem longer_service_cheaper_tableA_oficial :
    cost (prices .A .oficial .day).1 (prices .A .oficial .day).2 690 = 18438 ∧
    cost (prices .A .oficial .day).1 (prices .A .oficial .day).2 720 = 18153 := by decide

/-- In every cell of Tables A and B four hourly fractions cost more than one 4-hour period, so the
finding, in the same reading, applies to every category, schedule and table. -/
theorem four_fractions_exceed_period :
    ∀ t c s, (prices t c s).1 < 4 * (prices t c s).2 := by
  intro t c s; cases t <;> cases c <;> cases s <;> decide

/-- The finding, in the same reading, for every cell of Tables A and B. -/
theorem longer_service_dearer_everywhere (t : Table) (c : Cat) (s : Sched) :
    cost (prices t c s).1 (prices t c s).2 720 < cost (prices t c s).1 (prices t c s).2 690 :=
  eleven_and_half_hours_dearer_than_twelve _ _ (four_fractions_exceed_period t c s)

/-- Event types of art. 6 n.º 1 a)-g) (Table A) and n.º 2 a)-b) (Table B). -/
inductive Event
  | culturalSocial | proSenior | seniorWithProClubs | privateOrOffCalendar | internationalSenior
  | openToPublic | multiDayRoad
  | dl216SubsidisedSpectacle | nonProfessional
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2016 [decreto] art. 6 n.º 1, 2 (vigor 1900-01-01). Table applicable to each event type. -/
def tableFor : Event → Table
  | .dl216SubsidisedSpectacle | .nonProfessional => .B
  | _ => .A

/-- Source: Portaria 298/2016 [decreto] art. 6 n.º 3, 6, 7 (vigor 1900-01-01). Total for `n` elements: per-element
service cost, plus 2 € per element under Table A, plus the Anexo III / IV amounts (inputs). -/
def total (e : Event) (n : Nat) (perElement : Cents) (annexIII annexIV : Cents) : Cents :=
  n * perElement + (if tableFor e = .A then n * 200 else 0) + annexIII + annexIV

/-- Source: Portaria 298/2016 [decreto] art. 7 n.º 1, 2, 6 (vigor 1900-01-01). Service is provided only if paid at least
3 working days before the start (regular services: by the 5th working day of the month). -/
def provided (regular : Bool) (wdBeforeStart : Int) (paymentWorkingDayOfMonth : Nat) : Bool :=
  if regular then decide (paymentWorkingDayOfMonth ≤ 5) else decide (3 ≤ wdBeforeStart)

/-- Source: Portaria 298/2016 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Settlement within 30 days of conclusion. -/
def settlementDeadline (conclusion : Date) : Date := conclusion.addDays 30

/-- Source: Portaria 298/2016 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A cancelled service is still charged unless
cancelled at least 24 hours ahead or for force majeure / fortuitous event. -/
def chargedOnCancellation (hoursAhead : Nat) (forceMajeure : Bool) : Bool :=
  decide (hoursAhead < 24) && !forceMajeure

end P298_2016

/-! # Portaria 33/2019 -/

namespace P33_2019

/-- Source: Portaria 33/2019 [decreto] art. 7 n.º 1 (vigor 2020-02-15). Days counted towards the decision deadline:
elapsed days minus the suspension periods a)-c). -/
def countedDays (elapsed suspended : Nat) : Nat := elapsed - suspended

/-- Source: Portaria 33/2019 [decreto] art. 7 n.º 2, 3 (vigor 2020-02-15). The procedure is extinguished for
non-payment, unless double the missing amount is paid within 10 days after the payment deadline. -/
def extinguished (paidOnTime : Bool) (latePayment : Option (Nat × Cents)) (missing : Cents) : Bool :=
  !paidOnTime && match latePayment with
    | none => true
    | some (daysAfter, amount) => !(decide (daysAfter ≤ 10) && decide (2 * missing ≤ amount))

/-- Source: Portaria 33/2019 [decreto] art. 7 n.º 4 (vigor 2020-02-15). Declared deserted when fees are paid and the
procedure is stalled for more than six months for a cause imputable to the applicant. -/
def deserted (feesRegular imputable : Bool) (stalledSince today : Date) : Bool :=
  feesRegular && imputable && decide (addMonths stalledSince 6 < today)

theorem paying_single_late_does_not_save (m : Cents) (hm : 0 < m) :
    extinguished false (some (5, m)) m = true := by
  have : ¬ (2 * m ≤ m) := by simp only [Cents] at *; omega
  simp [extinguished, this]

/-- Entry into force: day after publication (2019-01-25, DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2019, 1, 25⟩ 1

inductive Regime | previous | newCountFromEntry | new
  deriving DecidableEq, Repr

/-- Source: Portaria 33/2019 [decreto] art. 14 (vigor 1900-01-01). Regime by request date: until 2018-12-31 the previous
regime; from 2019-01-01 until entry into force the new regime with deadlines counted from entry into force; later
requests the new regime. -/
def regime (request : Date) : Regime :=
  if request ≤ ⟨2018, 12, 31⟩ then .previous
  else if request < entryIntoForce then .newCountFromEntry
  else .new

example : entryIntoForce = ⟨2019, 1, 26⟩ := by decide
example : regime ⟨2019, 1, 1⟩ = .newCountFromEntry := by decide

end P33_2019

/-! # Portaria 183/2020 -/

namespace P183_2020

structure Candidate where
  age : Nat
  nativePortuguese : Bool
  hasPortugueseCompetences : Bool
  residenceTitle : Bool
  /-- one of the documents of n.º 2 a)-c) -/
  alternativeDocument : Bool
  /-- short-stay seasonal-work, temporary-stay or residence visa (n.º 3) -/
  qualifyingVisa : Bool

/-- Source: Portaria 183/2020 [decreto] art. 2 (vigor 2022-07-22). PLA addressee: 16 or older, non-native or without
QECRL competences, and holding a residence title, one of the n.º 2 documents, or a n.º 3 visa. -/
def addressee (c : Candidate) : Bool :=
  decide (16 ≤ c.age) && (!c.nativePortuguese || !c.hasPortugueseCompetences)
    && (c.residenceTitle || c.alternativeDocument || c.qualifyingVisa)

/-- Source: Portaria 183/2020 [decreto] art. 6 n.º 2, 3 (vigor 1900-01-01). Group of 15 to 20 trainees, unless the
competent service authorised otherwise. -/
def groupOk (n : Nat) (authorised : Bool) : Bool := decide (15 ≤ n ∧ n ≤ 20) || authorised

/-- Source: Portaria 183/2020 [decreto] art. 12 n.º 3, 4 (vigor 2022-07-22). Working group: at most two representatives
for each of the four entities (max 8), nominated within 10 days of publication (2020-08-05, DB header). -/
def workingGroupOk (reps : Fin 4 → Nat) : Bool :=
  decide (reps 0 ≤ 2) && decide (reps 1 ≤ 2) && decide (reps 2 ≤ 2) && decide (reps 3 ≤ 2)

def nominationDeadline : Date := Date.addDays ⟨2020, 8, 5⟩ 10

theorem working_group_at_most_eight (reps : Fin 4 → Nat) (h : workingGroupOk reps = true) :
    reps 0 + reps 1 + reps 2 + reps 3 ≤ 8 := by
  simp only [workingGroupOk, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

end P183_2020

/-! # Portaria 75-B/2021 -/

namespace P75B_2021

/-- Source: Portaria 75-B/2021 [anexo] art. 2 c) (vigor 1900-01-01). PME: fewer than 250 employees and turnover
≤ 50 M€ or balance sheet ≤ 43 M€. -/
def isPME (employees : Nat) (turnover balance : Cents) : Bool :=
  decide (employees < 250) && (decide (turnover ≤ 5000000000) || decide (balance ≤ 4300000000))

/-- Source: Portaria 75-B/2021 [anexo] art. 2 f) (vigor 1900-01-01). Completion date (last invoice) within 9 months of
notification of the decision. -/
def completionOk (notification lastInvoice : Date) : Bool := decide (lastInvoice ≤ addMonths notification 9)

inductive Area | performing | visual | crossDisciplinary | cinema | museology | book | other
  deriving DecidableEq, Repr

/-- Source: Portaria 75-B/2021 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Project eligibility: cultural creation or
programming for the public, at least one listed area, execution within 9 months of the favourable decision, minimum
expenditure 5 000 €, legal compliance. -/
def projectEligible (cultural : Bool) (areas : List Area) (notification endDate : Date) (expenditure : Cents)
    (compliant : Bool) : Bool :=
  cultural && areas.any (· != .other) && decide (endDate ≤ addMonths notification 9)
    && decide (500000 ≤ expenditure) && compliant

/-- Source: Portaria 75-B/2021 [anexo] art. 9 (vigor 1900-01-01). Eligible amount of one expense: only if incurred from
2021-01-01; accountant / auditor validation capped at 500 €. -/
def eligibleExpense (date : Date) (accountantFee : Bool) (amount : Cents) : Cents :=
  if date < ⟨2021, 1, 1⟩ then 0 else if accountantFee then min amount 50000 else amount

/-- Source: Portaria 75-B/2021 [anexo] art. 11 n.º 1, 2, 4, 6 (vigor 1900-01-01). Opinion within 10 working days of
application; selection until 2021-12-31; decision proposal within 20 working days (minus clarification time) and
notified within 3 working days; approval lapses without acceptance within 30 days of notification unless justified. -/
def opinionTimely (wd : Nat) : Bool := wd ≤ 10
def selectionTimely (d : Date) : Bool := decide (d ≤ ⟨2021, 12, 31⟩)
def decisionTimely (wdFromApplication wdClarification wdToNotify : Nat) : Bool :=
  decide (wdFromApplication - wdClarification ≤ 20) && decide (wdToNotify ≤ 3)
def approvalLapses (notification : Date) (acceptance : Option Date) (justified : Bool) : Bool :=
  !justified && match acceptance with
    | none => true
    | some a => decide (notification.addDays 30 < a)

inductive Size | micro | small | medium
  deriving DecidableEq, Repr

/-- Source: Portaria 75-B/2021 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Incentive rate: 90 % micro, 75 % other PME. -/
def rate : Size → Rate | .micro => 90000 | _ => 75000

/-- Source: Portaria 75-B/2021 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Caps: 50 000 / 75 000 / 100 000 €. -/
def cap : Size → Cents | .micro => 5000000 | .small => 7500000 | .medium => 10000000

/-- Source: Portaria 75-B/2021 [anexo] art. 12 (vigor 1900-01-01). Non-repayable incentive, in units of 10⁻⁵ cent:
min(rate × eligible, cap). -/
def incentive (s : Size) (eligible : Cents) : Int := min (eligible * rate s) (cap s * 100000)

/-- Micro cap binds above 55 555,56 € of eligible expenses. -/
theorem micro_cap_binds (e : Cents) : incentive .micro e = 5000000 * 100000 ↔ 5555556 ≤ e := by
  unfold incentive; rw [show rate .micro = 90000 from rfl, show cap .micro = 5000000 from rfl, Int.min_def]; simp only [Cents, Rate] at *; split <;> omega

/-- For 100 000 € of eligible expenses a small company gets 75 000 €, a micro-company 50 000 €. -/
theorem small_beats_micro_example :
    incentive .micro 10000000 < incentive .small 10000000 := by decide

/-- Source: Portaria 75-B/2021 [anexo] art. 13 n.º 3, 4, 5 (vigor 2023-03-15). Tranches (×100, in units of 10⁻⁵
cent × 100): 50 % of approved incentive after acceptance, 45 % of the incentive on actual expenses after the final
request (within 30 working days of completion unless extended), the last 5 % after the IGAC opinion. -/
def tranches (approved actual : Int) : Int × Int × Int := (50 * approved, 45 * actual, 5 * actual)

def finalRequestTimely (wdAfterCompletion : Nat) (extended : Bool) : Bool := decide (wdAfterCompletion ≤ 30) || extended

theorem tranches_full_when_actual_eq_approved (a : Int) :
    let t := tranches a a; t.1 + t.2.1 + t.2.2 = 100 * a := by
  simp [tranches]; omega

/-- Source: Portaria 75-B/2021 [anexo] art. 14 (vigor 1900-01-01). Forbidden acts (collective / extinction /
inadaptation dismissals or their procedures, cessation of activity, distribution of profits) between submission and 60
working days after the final payment request; dates as working-day indices. -/
def breach (submission finalRequest actDay : Nat) (forbiddenAct : Bool) : Bool :=
  forbiddenAct && decide (submission ≤ actDay) && decide (actDay ≤ finalRequest + 60)

end P75B_2021

/-! # Portaria 164-A/2022 -/

namespace P164A_2022

/-- Source: Portaria 164-A/2022 [corpo] art. 2 n.º 1 (vigor 1900-01-01). ISP on unleaded petrol (NC 2710 11 41 to
2710 11 49), mainland: 316,06 € per 1000 l after a reduction of 210,58 €. -/
def petrolRate : Cents := 31606
def petrolReduction : Cents := 21058

/-- Source: Portaria 164-A/2022 [corpo] art. 2 n.º 2 (vigor 1900-01-01). ISP on diesel (NC 2710 19 41 to 2710 19 49),
mainland: 162,80 € per 1000 l after a reduction of 180,35 €. -/
def dieselRate : Cents := 16280
def dieselReduction : Cents := 18035

/-- Implied pre-reduction rates (arithmetic only): 526,64 € and 343,15 € per 1000 l. Diesel's reduction exceeds its
remaining rate (more than half of the tax removed), petrol's does not. -/
theorem implied_bases :
    petrolRate + petrolReduction = 52664 ∧ dieselRate + dieselReduction = 34315 ∧
    dieselRate < dieselReduction ∧ petrolReduction < petrolRate := by decide

end P164A_2022

end Law.Acts.Varios.P1965
