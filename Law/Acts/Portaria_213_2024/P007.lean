import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 213/2024 — support to producer organisations (PEPAC): eligibility, support, procedure

## Articles formalized (all text from `data/dre.sqlite3`)
* art. 5 — beneficiary eligibility (n.º 1 a)–d), n.º 2 a)–h), viticulture merger conditions n.º 3 a)–d),
  moment of verification n.ºs 4–5): `Applicant`, `eligibleAtSubmission`, `vitiMergerOk`, `checkMoment`.
* art. 6 — operation eligibility (action plan of 3–5 years, approved in general assembly, starting after
  submission, elements a)–e)): `ActionPlan`, `operationEligible`.
* art. 8 — non-repayable grant, flat rate 10/9/8/7/6 % of the VPC in plan years 1–5, capped at
  100 000 € per year and beneficiary: `rateYear`, `aidYear`, `aidTotal`.
* art. 11 — opinion within 45 working days, decision within 60 working days of the application
  deadline, communication within 5 working days of the decision: `opinionDeadline`, `decisionDeadline`,
  `communicationDeadline`.
* art. 12 — 30 working days to submit the acceptance term, else the approval lapses unless a justified
  reason not imputable to the beneficiary is accepted: `acceptanceDeadline`, `approvalLapses`.
* art. 13 — beneficiary obligations: document retention (3 years or longer legal period), annual report
  by 28 February, final report within 90 calendar days, extensions (n.º 5), revocation grounds
  (n.ºs 6–7): `retentionYears`, `annualReportDeadline`, `finalReportDeadline`, `revocationGround`.
* art. 16 — payment requests: annual, after the VPC is communicated (n.º 2); last request within 90
  calendar days of delivery of the final report, extendable (n.ºs 3–4); in the PEPAC closure year, at
  the latest six months before the closure date (n.º 5): `lastRequestDeadline`, `closureCutoff`.
* art. 17 — payment-request opinion within 45 working days of submission: `paymentOpinionDeadline`.
* art. 20 n.ºs 3–4 — declared vs validated amount: above a 10 % difference, reduction in proportion plus
  an additional reduction equal to the difference, total reductions capped at full recovery:
  `payable`, `payableR2`.

## Modelling choices
* Working days ("dias úteis") use `Law.Prazos.addC C.biz` for an arbitrary holiday calendar `C`;
  "dias seguidos" are plain day numbers (`Date.toDays`). Days are counted from the day after the trigger.
* Judgment facts (situação regularizada, "motivo justificado", "casos excecionais") are `Bool` inputs.
* Money in cents (`Cents`), rates in milli-percent (`Rate`); `aidYear` is exact, in 10⁻⁵ cent.
* art. 5 n.º 3 d) "A fusão tenha ocorrido até três meses antes da apresentação do pedido de
  reconhecimento" is read as "within the three months preceding the request" (`mergerWithin3m`); the
  other reading ("at least three months before") is `mergerAtLeast3m`; `merger_readings_disjoint`
  shows they share only the boundary day.
* art. 20 n.º 3 "diferença … superior a 10 %" does not say 10 % of what: R1 of the validated amount
  (`payable`), R2 of the declared amount (`payableR2`); `payable_readings_differ`. The amounts are the
  support claimed vs validated; anexo ii (other reductions) is not in this batch.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Theorems
* `viti_at_most_five`: art. 5 n.º 3 b) (each merged entity ≥ 20 % of the OP turnover) limits a
  qualifying viticulture merger to at most 5 entities.
* `check_moments_partition`: n.ºs 4 and 5 of art. 5 assign every condition of n.ºs 1–3 to exactly one
  verification moment (n.º 1 b) deferred to the first payment request, n.º 2 g) to the decision).
* `rate_strict_anti`, `aid_le_cap`, `aidTotal_le`, `cap_binds_year1`, `plan_years_have_rate`:
  the rate falls every year; at most 100 000 € per year and 500 000 € over a plan; in year 1 the cap
  binds exactly from a VPC of 1 000 000 €; every plan year allowed by art. 6 has a positive art. 8 rate.
* `opinion_before_decision`, `communication_latest`: art. 11 deadlines are ordered for every calendar
  and the latest communication is 65 working days after the application deadline.
* `last_request_within_180`: without extensions, the last payment request is due at most 180 calendar
  days after the end of the action plan (art. 13 n.º 2 e) + art. 16 n.º 3).
* `payable_cliff`, `payable_zero`, `payable_nonneg`: art. 20 n.º 3 has a cliff — declaring one cent
  more than 110 % of the validated amount `10k` cuts the payment from `10k` to `9k − 1`; at ≥ 200 % it
  is zero; n.º 4 keeps it non-negative.

## Findings
* `closure_literal_gap` (depends on the reading): art. 16 n.º 5 «No ano do encerramento do PEPAC, o
  último pedido de pagamento deve ser submetido até seis meses antes da respetiva data de
  encerramento».
  - If the opening words limit the rule to requests submitted in the calendar year of the closure
    (`closureOkLiteral`), when the closure date falls before June the six-month cut-off lies in the
    previous year, so a last request submitted in the previous year after the cut-off (e.g. 31
    December) escapes the rule, while one on 1 January of the closure year is barred.
  - If they are only introductory, the last request is always due six months before the closure,
    whatever the year (`closureOkPurposive`), and the defect disappears.

## Notes / left out
* art. 5 n.º 4 lists n.º 1 a), c), d) and n.º 2 a)–f), h) and n.º 3; n.º 5 covers exactly the two
  omitted conditions (n.º 1 b), n.º 2 g)) — consistent, see `check_moments_partition`.
* art. 13 n.º 1 a)–c), e)–j), n.º 2 a)–c), n.º 4 are behavioural obligations kept as `Bool` inputs.
* art. 13 n.º 7 refers to "n.º 3 … do mesmo artigo" meaning art. 16 n.º 3 (with its n.º 4 extension):
  formalized that way in `revocationGround`.
* art. 17 n.ºs 2–5, art. 11 n.ºs 1–2, 4–5, art. 16 n.º 1 and art. 20 n.ºs 1–2 are procedural or refer to
  other acts (DL 12/2023, Reg. (UE) 2021/2116, Portaria 54-L/2023, anexo ii) and are not encoded beyond
  the inputs. The VPC itself (art. 8 n.º 4: Portaria 298/2019 art. 7 / Portaria 123/2021 art. 7) is a
  parameter. The PEPAC closure date is a parameter.
-/

namespace Law.Acts.Portaria_213_2024.P007

open Law Law.Prazos

theorem dle (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem dlt (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## Art. 5 — beneficiary eligibility -/

/-- Inputs for art. 5 (judgment facts as `Bool`). -/
structure Applicant where
  legallyConstituted : Bool          -- n.º 1 a)
  taxSocialRegular : Bool            -- n.º 1 b)
  repaymentsRegularOrGuarantee : Bool -- n.º 1 c)
  sameApplicationPending : Bool      -- n.º 1 d) pending or favourably decided
  withdrew : Bool                    -- n.º 1 d) exception
  recognitionDate : Date             -- n.º 2 a)
  recognitionSuspended : Bool        -- n.º 2 b)
  equivalentPDR2020 : Bool           -- n.º 2 c)
  criminalConviction : Bool          -- n.º 2 d)
  isSME : Bool                       -- n.º 2 e)
  ownFunding : Bool                  -- n.º 2 f)
  subjectToRCBE : Bool               -- n.º 2 g)
  rcbeUpToDate : Bool                -- n.º 2 g)
  yearsActivity : Nat                -- n.º 2 h)
  positiveNetEquity : Bool           -- n.º 2 h)

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 1 a)–d) (vigor 2026-08-01). General conditions;
d) excludes a pending or favourably decided identical application unless withdrawn. -/
def cond1a (a : Applicant) : Bool := a.legallyConstituted
def cond1b (a : Applicant) : Bool := a.taxSocialRegular
def cond1c (a : Applicant) : Bool := a.repaymentsRegularOrGuarantee
def cond1d (a : Applicant) : Bool := !a.sameApplicationPending || a.withdrew

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 2 a)–h) (vigor 2026-08-01). Recognised after
31 Aug 2021; not suspended; no PDR2020 equivalent; no conviction; SME; own funding; RCBE when subject;
positive net equity only for applicants with three or more years of activity. -/
def cond2a (a : Applicant) : Bool := decide (Date.mk 2021 8 31 < a.recognitionDate)
def cond2b (a : Applicant) : Bool := !a.recognitionSuspended
def cond2c (a : Applicant) : Bool := !a.equivalentPDR2020
def cond2d (a : Applicant) : Bool := !a.criminalConviction
def cond2e (a : Applicant) : Bool := a.isSME
def cond2f (a : Applicant) : Bool := a.ownFunding
def cond2g (a : Applicant) : Bool := !a.subjectToRCBE || a.rcbeUpToDate
def cond2h (a : Applicant) : Bool := decide (a.yearsActivity < 3) || a.positiveNetEquity

/-- Viticulture merger inputs (art. 5 n.º 3): turnover of each merged legal person (cents), turnover
of the recognised OP, previous recognitions, form of the merger, dates. -/
structure Merger where
  turnovers : List Nat
  opTurnover : Nat
  anyPreviouslyRecognised : Bool
  newOrIncorporation : Bool
  mergerDate : Date
  requestDate : Date

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 3 d) (vigor 2026-08-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Merger within the three months preceding the
request. -/
def mergerWithin3m (m : Merger) : Bool :=
  decide (mesesAntes m.requestDate 3 ≤ m.mergerDate) && decide (m.mergerDate ≤ m.requestDate)

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 3 d) (vigor 2026-08-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. The other reading: merger at least three months
before the request. -/
def mergerAtLeast3m (m : Merger) : Bool := decide (m.mergerDate ≤ mesesAntes m.requestDate 3)

/-- Request of 31 May: a merger of 28 February is in time, and one of the 27th is not. -/
example :
    let fusao := fun d : Date => Merger.mk [] 0 false true d ⟨2026, 5, 31⟩
    mergerWithin3m (fusao ⟨2026, 2, 28⟩) = true ∧
    mergerWithin3m (fusao ⟨2026, 2, 27⟩) = false := by decide

/-- In the other reading, for a request of 28 February the last day of the merger is 28 November. -/
example :
    let fusao := fun d : Date => Merger.mk [] 0 false true d ⟨2026, 2, 28⟩
    mergerAtLeast3m (fusao ⟨2025, 11, 28⟩) = true ∧
    mergerAtLeast3m (fusao ⟨2025, 11, 30⟩) = false := by decide

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 3 a)–d) (vigor 2026-08-01). Viticulture: merger of
two or more legal persons, none previously recognised, each ≥ 20 % of the OP turnover, new person or
incorporation, merger "até três meses antes" of the recognition request. -/
def vitiMergerOk (m : Merger) : Bool :=
  decide (2 ≤ m.turnovers.length) && !m.anyPreviouslyRecognised &&
  m.turnovers.all (fun v => decide (5 * v ≥ m.opTurnover)) &&
  m.newOrIncorporation && mergerWithin3m m

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 4 (vigor 2026-08-01). Conditions to be met at
submission: n.º 1 a), c), d), n.º 2 a)–f), h) and, for viticulture, n.º 3. -/
def eligibleAtSubmission (a : Applicant) (viti : Bool) (m : Merger) : Bool :=
  cond1a a && cond1c a && cond1d a && cond2a a && cond2b a && cond2c a && cond2d a &&
  cond2e a && cond2f a && cond2h a && (!viti || vitiMergerOk m)

/-- Conditions of art. 5 and the moment at which each must be met. -/
inductive Cond | c1a | c1b | c1c | c1d | c2a | c2b | c2c | c2d | c2e | c2f | c2g | c2h | c3
  deriving DecidableEq, Repr
inductive Moment | submission | firstPaymentRequest | decision
  deriving DecidableEq, Repr

def Cond.all : List Cond := [.c1a, .c1b, .c1c, .c1d, .c2a, .c2b, .c2c, .c2d, .c2e, .c2f, .c2g, .c2h, .c3]

/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 4 (vigor 2026-08-01). The list of conditions to be
met at submission. -/
def listedN4 : List Cond := [.c1a, .c1c, .c1d, .c2a, .c2b, .c2c, .c2d, .c2e, .c2f, .c2h, .c3]
/-- Source: Portaria 213/2024 [decreto] art. 5 n.º 5 (vigor 2026-08-01). n.º 1 b) may be verified up
to the first payment request, n.º 2 g) up to the decision. -/
def listedN5 : List (Cond × Moment) := [(.c1b, .firstPaymentRequest), (.c2g, .decision)]

/-- Moments assigned by n.ºs 4 and 5 to a condition. -/
def checkMoment (c : Cond) : List Moment :=
  (if c ∈ listedN4 then [Moment.submission] else []) ++
  (listedN5.filter (fun p => p.1 == c)).map Prod.snd

/-- n.ºs 4–5 assign every condition exactly one moment. -/
theorem check_moments_partition : ∀ c ∈ Cond.all, (checkMoment c).length = 1 := by decide

/-- Art. 5 n.º 3 b): each merged entity has ≥ 20 % of the OP turnover, so at most five can merge
(given the merged turnovers do not exceed the OP turnover and it is positive). -/
theorem viti_at_most_five (vs : List Nat) (T : Nat) (hT : 0 < T) (hsum : vs.sum ≤ T)
    (hall : ∀ v ∈ vs, 5 * v ≥ T) : vs.length ≤ 5 := by
  have key : ∀ (l : List Nat), (∀ v ∈ l, 5 * v ≥ T) → l.length * T ≤ 5 * l.sum := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons x xs ih =>
      intro h
      have hx := h x (List.mem_cons_self ..)
      have := ih (fun v hv => h v (List.mem_cons_of_mem _ hv))
      simp only [List.length_cons, List.sum_cons]
      rw [Nat.succ_mul]; omega
  have h1 := key vs hall
  have h2 : vs.length * T ≤ 5 * T := Nat.le_trans h1 (by omega)
  exact Nat.le_of_mul_le_mul_right h2 hT

/-- The two readings of n.º 3 d) overlap only when the merger is on the last day three months before
the request. -/
theorem merger_readings_disjoint (m : Merger) (h1 : mergerWithin3m m = true)
    (h2 : mergerAtLeast3m m = true) : m.mergerDate.key = (mesesAntes m.requestDate 3).key := by
  simp only [mergerWithin3m, mergerAtLeast3m, Bool.and_eq_true, decide_eq_true_eq, dle] at h1 h2
  omega

/-! ## Art. 6 — operation eligibility -/

structure ActionPlan where
  approvedGA : Bool
  startDay : Nat          -- `Date.toDays`
  durationYears : Nat
  hasCharacterisation : Bool   -- a)
  hasObjectives : Bool         -- b)
  hasActivities : Bool         -- c)
  hasRecipients : Bool         -- d) (when an activity does not benefit all members)
  hasCosts : Bool              -- e)
  fitsArt2Objectives : Bool

/-- Source: Portaria 213/2024 [decreto] art. 6 (vigor 1900-01-01). Operation eligible if it fits art. 2,
and at submission presents a plan approved in general assembly, starting after submission, lasting
3 to 5 years, with elements a)–e). -/
def operationEligible (p : ActionPlan) (submissionDay : Nat) : Bool :=
  p.fitsArt2Objectives && p.approvedGA && decide (submissionDay < p.startDay) &&
  decide (3 ≤ p.durationYears) && decide (p.durationYears ≤ 5) &&
  p.hasCharacterisation && p.hasObjectives && p.hasActivities && p.hasRecipients && p.hasCosts

/-! ## Art. 8 — form, level and limits -/

/-- Source: Portaria 213/2024 [decreto] art. 8 n.º 2 a)–e) (vigor 1900-01-01). Flat rate of the VPC by
plan year (milli-percent): 10, 9, 8, 7, 6 %; none outside years 1–5. -/
def rateYear : Nat → Rate
  | 1 => 10000 | 2 => 9000 | 3 => 8000 | 4 => 7000 | 5 => 6000 | _ => 0

/-- Source: Portaria 213/2024 [decreto] art. 8 n.º 3 (vigor 1900-01-01). At most 100 000 € per year and
beneficiary (cents). -/
def annualCap : Cents := 10000000

/-- Source: Portaria 213/2024 [decreto] art. 8 n.ºs 1–3 (vigor 1900-01-01). Annual non-repayable grant
for plan year `k` with VPC `vpc` (cents), in 10⁻⁵ cent: min(rate·VPC, cap). -/
def aidYear (vpc : Cents) (k : Nat) : Int := min (scaled vpc (rateYear k)) (annualCap * 100000)

/-- Total over a plan, `vpcs` the VPC of years 1, 2, … -/
def aidTotal : List Cents → Nat → Int
  | [], _ => 0
  | v :: vs, k => aidYear v k + aidTotal vs (k + 1)

theorem rate_strict_anti : ∀ k, 1 ≤ k → k < 5 → rateYear (k + 1) < rateYear k := by
  intro k h1 h2
  match k, h1, h2 with
  | 1, _, _ => decide | 2, _, _ => decide | 3, _, _ => decide | 4, _, _ => decide

theorem aid_le_cap (vpc : Cents) (k : Nat) : aidYear vpc k ≤ annualCap * 100000 := by
  unfold aidYear; omega

theorem aidTotal_le (vs : List Cents) (k : Nat) : aidTotal vs k ≤ vs.length * (annualCap * 100000) := by
  induction vs generalizing k with
  | nil => simp [aidTotal]
  | cons v vs ih =>
    have h1 := aid_le_cap v k
    have h2 := ih (k + 1)
    simp only [aidTotal, List.length_cons]
    rw [Int.natCast_succ, Int.add_mul, Int.one_mul]; omega

/-- With an art. 6 plan (≤ 5 years) the total grant is at most 500 000 €. -/
theorem aidTotal_plan_le (vs : List Cents) (h : vs.length ≤ 5) :
    aidTotal vs 1 ≤ 50000000 * 100000 := by
  have := aidTotal_le vs 1
  unfold annualCap at this
  have : (vs.length : Int) ≤ 5 := by omega
  omega

/-- In year 1 the cap binds exactly from a VPC of 1 000 000 €. -/
theorem cap_binds_year1 (vpc : Cents) :
    aidYear vpc 1 = annualCap * 100000 ↔ 100000000 ≤ vpc := by
  unfold aidYear scaled annualCap
  rw [show rateYear 1 = 10000 from rfl]
  unfold Cents at *
  constructor <;> intro h <;> omega

/-- Every plan year allowed by art. 6 (3–5 years) has a positive art. 8 rate. -/
theorem plan_years_have_rate (p : ActionPlan) (s : Nat) (h : operationEligible p s = true) :
    ∀ k, 1 ≤ k → k ≤ p.durationYears → 0 < rateYear k := by
  simp [operationEligible] at h
  intro k h1 h2
  have : k ≤ 5 := by omega
  match k, h1, this with
  | 1, _, _ => decide | 2, _, _ => decide | 3, _, _ => decide | 4, _, _ => decide | 5, _, _ => decide

/-! ## Art. 11 — analysis and decision -/

/-- Source: Portaria 213/2024 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Opinion within 45 working days
of the application deadline `d`. -/
def opinionDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 45
/-- Source: Portaria 213/2024 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Decision within 60 working days
of the application deadline. -/
def decisionDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 60
/-- Source: Portaria 213/2024 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Communication within 5 working
days of the decision date. -/
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

theorem opinion_before_decision (C : Cal) (d : Nat) : opinionDeadline C d < decisionDeadline C d :=
  addC_strict _ _ (by decide)

theorem communication_latest (C : Cal) (d : Nat) :
    communicationDeadline C (decisionDeadline C d) = addC C.biz d 65 := by
  unfold communicationDeadline decisionDeadline; rw [← addC_add]

/-! ## Art. 12 — acceptance term -/

/-- Source: Portaria 213/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). 30 working days from the
notification that the acceptance term is available. -/
def acceptanceDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 30

/-- Source: Portaria 213/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The approval lapses if the term
is not submitted in time, unless a justified reason not imputable to the beneficiary is accepted by the
managing authority. `submitted = none`: never submitted. -/
def approvalLapses (C : Cal) (notified : Nat) (submitted : Option Nat)
    (justified notImputable acceptedByAG : Bool) : Bool :=
  let late := match submitted with
    | none => true
    | some s => decide (acceptanceDeadline C notified < s)
  late && !(justified && notImputable && acceptedByAG)

/-! ## Art. 13 — obligations -/

/-- Source: Portaria 213/2024 [decreto] art. 13 n.º 1 d) (vigor 2026-09-09). Documents kept 3 years from
closure, or the longer period of other applicable legislation (`otherYears`, 0 if none). -/
def retentionYears (otherYears : Nat) : Nat := max 3 otherYears

/-- Retention end date from the relevant closure date. -/
def retentionEnd (closure : Date) (otherYears : Nat) : Date := addMonths closure (12 * retentionYears otherYears)

/-- Source: Portaria 213/2024 [decreto] art. 13 n.º 2 d), n.º 5 (vigor 2026-09-09). Annual progress
report on year `y`, due 28 February of `y+1` (extendable by authorisation, `extDays`). -/
def annualReportDeadline (y extDays : Nat) : Nat :=
  (Date.mk (y + 1) 2 28).toDays + extDays

/-- Source: Portaria 213/2024 [decreto] art. 13 n.º 2 e), n.º 5 (vigor 2026-09-09). Final report within
90 calendar days of the end of the action plan, plus any authorised extension. -/
def finalReportDeadline (planEnd extDays : Nat) : Nat := planEnd + 90 + extDays

/-- Source: Portaria 213/2024 [decreto] art. 13 n.ºs 6–7 (vigor 2026-09-09); art. 16 n.ºs 3–4
(vigor 1900-01-01). Grounds that may lead to revocation of the approval: final report not delivered
by its (possibly extended) deadline; last payment request not submitted within art. 16 n.º 3 as
possibly extended under its n.º 4. -/
def revocationGround (planEnd reportExt : Nat) (reportDay : Option Nat)
    (lastRequestExt : Nat) (lastRequestDay : Option Nat) : Bool :=
  match reportDay with
  | none => true
  | some r =>
    decide (finalReportDeadline planEnd reportExt < r) ||
    match lastRequestDay with
    | none => true
    | some q => decide (r + 90 + lastRequestExt < q)

/-! ## Art. 16 — payment requests -/

/-- Source: Portaria 213/2024 [decreto] art. 16 n.º 2 (vigor 1900-01-01). One payment request per year,
admissible only after the previous year's VPC has been communicated to IFAP. -/
def paymentRequestAdmissible (vpcPrevYearCommunicated requestAlreadyThisYear : Bool) : Bool :=
  vpcPrevYearCommunicated && !requestAlreadyThisYear

/-- Source: Portaria 213/2024 [decreto] art. 16 n.ºs 3–4 (vigor 1900-01-01). Last payment request within
90 calendar days of delivery of the final report, plus any IFAP extension. -/
def lastRequestDeadline (reportDay extDays : Nat) : Nat := reportDay + 90 + extDays

/-- Six months before a date (end-of-month clamped). -/
def sixMonthsBefore (t : Date) : Date :=
  if 6 < t.m then ⟨t.y, t.m - 6, min t.d (Date.daysInMonth t.y (t.m - 6))⟩
  else ⟨t.y - 1, t.m + 6, min t.d (Date.daysInMonth (t.y - 1) (t.m + 6))⟩

/-- Source: Portaria 213/2024 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Literal reading: a request
submitted in the closure year must be submitted by six months before the closure date. -/
def closureOkLiteral (closure s : Date) : Bool :=
  decide (s.y ≠ closure.y) || decide (s ≤ sixMonthsBefore closure)
/-- Purposive reading: the last request is always due six months before the closure date. -/
def closureCutoff (closure : Date) : Date := sixMonthsBefore closure
def closureOkPurposive (closure s : Date) : Bool := decide (s ≤ closureCutoff closure)

/-- Finding (depends on the reading): if n.º 5 covers only requests submitted in the closure year
and the closure falls in January–May, a request on 31 December of the previous year (after the
cut-off) is allowed while one on 1 January of the closure year is not. If the cut-off applies in any
year (`closureOkPurposive`), both are barred. -/
theorem closure_literal_gap (c : Date) (hy : 1 ≤ c.y) (hm : c.m < 6) :
    let s : Date := ⟨c.y - 1, 12, 31⟩
    closureOkLiteral c s = true ∧ closureOkPurposive c s = false ∧
    closureCutoff c < s ∧ closureOkLiteral c ⟨c.y, 1, 1⟩ = false := by
  have h6 : ¬ 6 < c.m := by omega
  have hd : Date.daysInMonth (c.y - 1) (c.m + 6) ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  have hmin : min c.d (Date.daysInMonth (c.y - 1) (c.m + 6)) ≤ 31 := by omega
  simp only [closureOkLiteral, closureOkPurposive, closureCutoff, sixMonthsBefore, if_neg h6,
    Bool.or_eq_true, decide_eq_true_eq, decide_eq_false_iff_not, dle, dlt, Date.key, ne_eq]
  refine ⟨Or.inl (by omega), by omega, by omega, ?_⟩
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Decidable.not_not]
  exact ⟨trivial, by omega⟩

/-- Without extensions and with timely delivery of the final report, the last payment request is due
at most 180 calendar days after the end of the action plan. -/
theorem last_request_within_180 (planEnd r : Nat) (hr : r ≤ finalReportDeadline planEnd 0) :
    lastRequestDeadline r 0 ≤ planEnd + 180 := by
  unfold lastRequestDeadline finalReportDeadline at *; omega

/-! ## Art. 17 — payment-request opinion -/

/-- Source: Portaria 213/2024 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Opinion within 45 working days
of the submission of the payment request. -/
def paymentOpinionDeadline (C : Cal) (submitted : Nat) : Nat := addC C.biz submitted 45

/-! ## Art. 20 — reductions -/

/-- Source: Portaria 213/2024 [decreto] art. 20 n.ºs 3–4 (vigor 1900-01-01). Reading R1 (10 % of the
validated amount): if declared − validated > 10 % of validated, pay validated minus the difference;
total reductions never exceed the full support (payment ≥ 0). -/
def payable (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > validated then max 0 (validated - (declared - validated))
  else validated

/-- Reading R2 of art. 20 n.º 3: 10 % of the declared amount. -/
def payableR2 (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > declared then max 0 (validated - (declared - validated))
  else validated

theorem payable_nonneg (d v : Int) (hv : 0 ≤ v) : 0 ≤ payable d v := by
  unfold payable; unfold Cents at *; split <;> omega

theorem payable_le (d v : Int) (hv : 0 ≤ v) : payable d v ≤ v := by
  unfold payable; unfold Cents at *; split <;> omega

/-- Cliff: declaring one cent above 110 % of the validated `10k` drops the payment by `k + 1`. -/
theorem payable_cliff (k : Int) (hk : 1 ≤ k) :
    payable (11 * k) (10 * k) = 10 * k ∧ payable (11 * k + 1) (10 * k) = 9 * k - 1 := by
  unfold payable; unfold Cents at *; constructor <;> split <;> omega

theorem payable_zero (d v : Int) (hv : 0 < v) (h : 2 * v ≤ d) : payable d v = 0 := by
  unfold payable; unfold Cents at *; split <;> omega

theorem payable_readings_differ : payable 110500 100000 = 89500 ∧ payableR2 110500 100000 = 100000 := by
  decide

end Law.Acts.Portaria_213_2024.P007
