import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 248-A/99 (bases of the concession of motorways, anexo), batch 021

## Articles formalized
Anexo: Base LXXV (contractual fines and late-payment interest), Base LXXVI (force majeure), Base LXXVII (redemption,
"resgate"), Base XXXIII-A (major pavement repairs: cost allocation and deadlines), Base LXXXIV (financial rebalancing),
Base LXXXVII (arbitration; the DB row also carries the text headed LXXXVIII, pre-litigation phase), Base LXXXIX
(arbitral tribunal: deadlines).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Euribor, IPC, holidays, the concession term (base IX, not in
  this batch) and the Caso Base figures are parameters.
* The periods of the bases «contam-se em dias ou meses seguidos de calendário, salvo quando
  contenham a indicação de dias úteis, caso em que apenas se contam os dias em que os serviços da
  Administração Pública se encontrem abertos ao público em Lisboa» (base LXXXVI-A). Business days
  are Monday to Friday, minus the list `hol`, a parameter. It must hold every weekday on which
  those services are closed: the national holidays, the municipal holiday of Lisboa and the days
  of "tolerância de ponto".
* The base does not say what happens to an end in calendar days or months on a closed day, so CC
  arts. 279 e) and 296 apply, as in `P019`: the end of a period for an act moves off a Sunday or a
  holiday (`fimPrazo`; bases LXXXIV n.º 10, LXXXVII pre-litigation n.º 4 and LXXXIX n.º 9). Other
  reading: base LXXXVI-A is the whole rule, and no end moves. The times that must pass before a
  party may act (LXXVII n.ºs 1 and 7, LXXXIV n.º 4, the 30 days without a Comissão) do not move.
  The periods of base XXXIII-A are numbers of days without dates, so a moved end is not seen: the
  tacit approval of n.º 34 comes too early if the last day is a Sunday or a holiday.
* LXXV n.º 2: on delay in opening a Lanço, the n.º 1 fine is applied per day: each daily fine lies between the n.º 1
  minimum and the tier cap of c) for that day; the total is capped by b). The daily caps rise with the delay and all
  lie inside the n.º 1 frame (`dailyCap_mono`, `dailyCap_within_frame`); the sum of the maximum daily fines first
  reaches the global cap on day 126 (`globalCap_reached_day126`).
* LXXV n.º 3: payment is due within 10 business days of the fixing; from the next business day the Concedente may draw
  on the caução. n.º 6: interest runs from the day after the due date to payment, at Euribor 3m + 2 pp; the text does
  not give the day-count basis (parameter) nor rounding (floor).
* LXXV n.º 4 (annual IPC update) is not modelled: the IPC series is outside the DB.
* LXXVI: n.º 2 events are read as satisfying n.º 1 when they directly affect the concession ("nomeadamente"); n.º 3
  removes natural events within the approved projects' limits. n.º 6 removes every n.º 2 event (e.g. fire) from the
  insurable-risk regime of n.º 5 even though they are typically insurable (`listed_events_never_insurance_regime`);
  this is an explicit choice of the text, not a finding. Rebalancing under n.º 5 b) covers only losses above the full
  policy indemnity, franchise ignored.
* LXXVII n.º 1: two readings of "Nos últimos cinco anos": (A) only the redemption must fall in the last five years;
  (B) the notification too, which shrinks the window to the last four years. They differ (`resgate_readings_differ`).
  Either way a notification later than one year before the end makes redemption impossible
  (`late_notification_blocks_resgate`). n.os 4-6: the n.º 6 ceiling is applied to the n.º 4 amount and the n.º 5
  deduction to the payments; the other order never pays less (`capThenDeduct_le_deductThenCap`).
* XXXIII-A n.º 3: b) and c) (ii) are exact complements on the same accumulated area, so exactly one party bears the
  execution cost (`gpr_exactly_one_payer`); c) (i) is subsumed by c) (ii) (`gpr_ci_subsumed`). n.os 7/10 measure the
  accumulated area "desde a última Campanha" while n.º 3 uses "num período de quatro anos". Campaigns are four years
  apart (n.º 9), so if the four-year period means the campaign cycle the tests coincide; if it is a rolling window the
  two can assign the cost differently (`gpr_window_readings_differ`). Recorded as an ambiguity, not a finding.
* XXXIII-A deadlines: from receipt of the campaign report to the Concedente's opinion the longest chain is 165 days for
  a nota técnica and 270 days for a projeto de execução (`gpr_chain_nota`, `gpr_chain_projeto`); n.º 34 makes silence
  past a Concedente deadline a tacit approval.
* LXXXIV n.º 5: "0,01 pontos percentuais" is applied to the coverage ratios as well; a ratio is read as a percentage
  (2,00 = 200 %), so ratios and IRR are both in milli-percent and the threshold is 10. n.º 6 minima 2,00 / 2,50 are
  compared with the affected-year ratios. n.º 8: during design/construction only direct compensation is available.
* LXXXVII n.º 3 is encoded literally: a later determination binds pending arbitration if the first of the sequent
  determinations was communicated before the submission date. The pre-litigation text in the same DB row: decision
  within 30 days; the claimant may go to arbitration if that lapses or if the Comissão is not constituted for more
  than 30 days after the communication.
* LXXXIX n.º 9: six months from constitution, extendable by at most 12 months (18 months in all).

## DB artefacts (notes, not findings)
* LXXV n.º 2 shows a stray second "e)" repeating c) v) after the revoked d) and e).
* LXXXIX shows n.º 8 twice (old and new wording, same rule).
* The Base XXXIII-A row also carries the text of Base LV-A (lane closures); LV-A has its own DB row and is not
  formalized here. The Base LXXXVII row carries the LXXXVIII pre-litigation text, which has no row of its own and is
  formalized here under the LXXXVII citation.

## Findings
None.

## Left out
LXXV n.os 4, 5; LXXVI n.os 8, 9; LXXVII n.os 2, 3; XXXIII-A n.os 1, 2, 4, 6, 16, 17, 20-22, 26-33 (procedural duties
without a decidable condition); LXXXIV n.os 3, 9, 11, 12; LXXXVII n.os 1, 2, 4, 5; LXXXIX n.os 1, 6-8, 10, 11.
-/

namespace Law.Acts.DL_248_A_1999.P021

open Law
open Law.Prazos (pt ccOpen roll)

/-! ## Calendar helpers -/

/-- Last day of a period for an act: a Sunday or a holiday passes to the next open day.

Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def fimPrazo (d : Date) : Date := Date.ofDays (roll (ccOpen pt) d.toDays)

/-- Add `k` months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Subtract `k` years, clamping 29 February. -/
def subYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, min t.d (Date.daysInMonth (t.y - k) t.m)⟩

/-- Source: DL 248-A/1999 [anexo] art. Base LXXXVI-A (vigor 1900-01-01). `hol`: the weekdays on
which the public services are closed in Lisboa, the municipal holiday and "tolerância de ponto"
included. -/
def isBusinessDay (hol : List Date) (t : Date) : Bool := t.weekday < 5 && !(hol.contains t)

/-- Next business day after `t` (searching at most `fuel` days). -/
def nextBusinessDay (hol : List Date) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | n + 1 => let u := t.addDays 1; if isBusinessDay hol u then u else nextBusinessDay hol u n

def addBusinessDays (hol : List Date) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addBusinessDays hol (nextBusinessDay hol t 60) k

/-! ## Base LXXV — contractual fines -/

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 1 (vigor 2015-06-19). Minimum contractual fine, 4 987,98 €. -/
def minFine : Cents := 498798

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 1 (vigor 2015-06-19). Maximum contractual fine, 99 759,58 €. -/
def maxFine : Cents := 9975958

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 1 (vigor 2015-06-19). A fine is due only for a breach imputable to the
Concessionária (of the contract or of lawful determinations) and lies in the frame; the amount within it follows the
gravity (judgment). -/
def fineValid (imputable : Bool) (f : Cents) : Prop := imputable = true ∧ minFine ≤ f ∧ f ≤ maxFine

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 2 c) i) to v) (vigor 2015-06-19). Cap on the fine for day `d`
(1-based) of delay in opening a Lanço. -/
def dailyCap (d : Nat) : Cents :=
  if d ≤ 30 then 1496394
  else if d ≤ 60 then 2493990
  else if d ≤ 90 then 4987979
  else if d ≤ 120 then 6234974
  else 7481968

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 2 b) (vigor 2015-06-19). Global cap on delay fines, 4 987 978,98 €. -/
def globalCap : Cents := 498797898

/-- Sum of the maximum daily fines over the first `n` days of delay. -/
def cumCap : Nat → Cents
  | 0 => 0
  | n + 1 => cumCap n + dailyCap (n + 1)

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 2 a) b) c) (vigor 2015-06-19). A list of daily fines (day 1 first) is
lawful iff each lies between the n.º 1 minimum and that day's cap, and the total does not exceed the global cap. -/
def delayFinesValid (fines : List Cents) : Prop :=
  (∀ i (h : i < fines.length), minFine ≤ fines[i] ∧ fines[i] ≤ dailyCap (i + 1)) ∧
  fines.foldl (· + ·) 0 ≤ globalCap

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 2 (vigor 2015-06-19). Maximum total delay fines for `n` days. -/
def maxDelayFines (n : Nat) : Cents := min (cumCap n) globalCap

theorem dailyCap_mono (a b : Nat) (h : a ≤ b) : dailyCap a ≤ dailyCap b := by
  unfold dailyCap
  repeat' split
  all_goals first | decide | omega

/-- Every daily cap lies inside the n.º 1 frame, so each day's range is non-empty and n.º 2 never exceeds n.º 1. -/
theorem dailyCap_within_frame (d : Nat) : minFine ≤ dailyCap d ∧ dailyCap d ≤ maxFine := by
  unfold dailyCap minFine maxFine
  repeat' split
  all_goals decide

/-- The maximum daily fines reach the global cap only on day 126 of delay. -/
theorem globalCap_reached_day126 : cumCap 125 < globalCap ∧ globalCap ≤ cumCap 126 := by
  decide +kernel

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 3 (vigor 2015-06-19). Last business day for paying a fine fixed on
`fixed`. -/
def fineDueDate (hol : List Date) (fixed : Date) : Date := addBusinessDays hol fixed 10

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 3 (vigor 2015-06-19). The Concedente may draw on the caução (base
LXVIII) once the fine is unpaid after the 10 business days. -/
def mayUseCaucao (hol : List Date) (fixed today : Date) (paid : Bool) : Bool :=
  !paid && decide ((fineDueDate hol fixed).toDays < today.toDays)

/-- Source: DL 248-A/1999 [anexo] Base LXXV n.º 6 (vigor 2015-06-19). Late-payment interest owed to EP on amounts due
under base LXV-D: daily at 3-month Euribor + 2 pp, from the day after the due date until payment; `basis` = days per
year (not stated), floor rounding. -/
def lateInterest (amount : Cents) (euribor3m : Rate) (due paid : Date) (basis : Nat) : Cents :=
  amount * (euribor3m + 2000) * ((paid.toDays - due.toDays : Nat) : Int) / (100000 * (basis : Int))

/-! ## Base LXXVI — force majeure -/

structure Event where
  unforeseeable : Bool
  irresistible : Bool
  external : Bool
  independentOfWill : Bool
  /-- one of the events listed in n.º 2 (war, riot, epidemic, fire, flood, earthquake, …) -/
  listedN2 : Bool
  directlyAffects : Bool
  /-- natural event whose impact must be borne by the motorways within the approved projects' limits (n.º 3) -/
  naturalWithinProjectLimits : Bool
  /-- natural event foreseen in the approved projects whose impact exceeds them (n.º 6) -/
  naturalExceedingProject : Bool
  /-- insurable in EU markets by commercially acceptable policies since at least six months before (n.º 5) -/
  insurableSixMonthsBefore : Bool

/-- Source: DL 248-A/1999 [anexo] Base LXXVI n.os 1 to 3 (vigor 1900-01-01). Qualification as force majeure. -/
def isForceMajeure (e : Event) : Bool :=
  ((e.unforeseeable && e.irresistible && e.external && e.independentOfWill) || (e.listedN2 && e.directlyAffects))
    && !e.naturalWithinProjectLimits

/-- Source: DL 248-A/1999 [anexo] Base LXXVI n.os 5, 6 (vigor 1900-01-01). Insurable-risk regime, whether or not a
policy was taken out. -/
def insuranceRegime (e : Event) : Bool :=
  isForceMajeure e && e.insurableSixMonthsBefore && !e.listedN2 && !e.naturalExceedingProject

inductive FMOutcome | rebalance | resolution
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] Base LXXVI n.os 4, 5 c), 7 (vigor 1900-01-01). Outcome of a force-majeure event
absent party agreement otherwise: resolution if performance is definitively impossible or rebalancing is excessively
onerous for the Concedente (both judged after any policy indemnity in the insurable regime), else rebalancing. Disputes
go to the dispute-resolution process (n.º 7). -/
def fmOutcome (definitiveImpossibility excessivelyOnerous : Bool) : FMOutcome :=
  if definitiveImpossibility || excessivelyOnerous then .resolution else .rebalance

/-- Source: DL 248-A/1999 [anexo] Base LXXVI n.os 4, 5 b) (vigor 1900-01-01). Losses eligible for rebalancing: all of
them, or in the insurable regime only the excess over the full policy indemnity (franchise ignored). -/
def rebalanceableLoss (e : Event) (loss policyIndemnity : Cents) : Cents :=
  if insuranceRegime e then max 0 (loss - policyIndemnity) else loss

theorem listed_events_never_insurance_regime (e : Event) (h : e.listedN2 = true) : insuranceRegime e = false := by
  simp [insuranceRegime, h]

theorem within_project_limits_not_fm (e : Event) (h : e.naturalWithinProjectLimits = true) :
    isForceMajeure e = false := by
  simp [isForceMajeure, h]

/-! ## Base LXXVII — redemption -/

/-- Source: DL 248-A/1999 [anexo] Base LXXVII n.º 1 (vigor 2010-05-06). Reading A: redemption in the last five years of
the concession, justified by public interest, at least one year after notification. -/
def canRedeemA (publicInterest : Bool) (concessionEnd notif r : Date) : Prop :=
  publicInterest = true ∧ subYears concessionEnd 5 ≤ r ∧ r ≤ concessionEnd ∧ addYears notif 1 ≤ r

/-- Source: DL 248-A/1999 [anexo] Base LXXVII n.º 1 (vigor 2010-05-06). Reading B: the notification must also fall in
the last five years. -/
def canRedeemB (publicInterest : Bool) (concessionEnd notif r : Date) : Prop :=
  canRedeemA publicInterest concessionEnd notif r ∧ subYears concessionEnd 5 ≤ notif

instance (p : Bool) (e n r : Date) : Decidable (canRedeemA p e n r) := by unfold canRedeemA; infer_instance
instance (p : Bool) (e n r : Date) : Decidable (canRedeemB p e n r) := by unfold canRedeemB; infer_instance

theorem resgate_readings_differ :
    canRedeemA true ⟨2030, 12, 31⟩ ⟨2025, 6, 1⟩ ⟨2026, 6, 1⟩ ∧
    ¬ canRedeemB true ⟨2030, 12, 31⟩ ⟨2025, 6, 1⟩ ⟨2026, 6, 1⟩ := by decide

theorem late_notification_blocks_resgate (p : Bool) (e n r : Date) (h : e < addYears n 1) :
    ¬ canRedeemA p e n r := by
  rintro ⟨_, _, h2, h3⟩
  change e.key < (addYears n 1).key at h
  change r.key ≤ e.key at h2
  change (addYears n 1).key ≤ r.key at h3
  omega

/-- Source: DL 248-A/1999 [anexo] Base LXXVII n.os 4 to 6 (vigor 2010-05-06). Redemption indemnity: for each year up to
the end, the Caso Base reimbursements, remunerations and shareholder cash flows not yet paid, each capped by what would
be expected had the concession continued (n.º 6); less overdue unpaid obligations of the Concessionária (n.º 5). Each
pair is (Caso Base unpaid amount, expected amount). -/
def resgateIndemnity (years : List (Cents × Cents)) (overdue : Cents) : Cents :=
  years.foldl (fun acc p => acc + min p.1 p.2) 0 - overdue

/-- One-year amounts under the two orders of n.º 5 and n.º 6. -/
def capThenDeduct (s cap d : Cents) : Cents := min s cap - d
def deductThenCap (s cap d : Cents) : Cents := min (s - d) cap

theorem capThenDeduct_le_deductThenCap (s cap d : Cents) (hd : 0 ≤ d) :
    capThenDeduct s cap d ≤ deductThenCap s cap d := by
  unfold capThenDeduct deductThenCap
  unfold Cents at *
  simp only [Int.min_def]; split <;> split <;> omega

example : capThenDeduct 100 80 30 = 50 ∧ deductThenCap 100 80 30 = 70 := by decide

/-- Source: DL 248-A/1999 [anexo] Base LXXVII n.º 7 (vigor 2010-05-06). Either party may go to dispute resolution once
90 days have run from the notification of intent without agreement on the indemnity. -/
def resgateDisputeAllowed (notif today : Date) (agreed : Bool) : Bool :=
  !agreed && decide (notif.toDays + 90 ≤ today.toDays)

/-! ## Base XXXIII-A — major pavement repairs -/

inductive Payer | concessionaria | concedente
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 3 b), c) (vigor 2015-06-19). Who bears the execution cost of a
major pavement repair: the Concessionária while the area to repair plus the area already repaired at its expense in the
four-year period for that group of sub-sections does not exceed the annexed maximum, else the Concedente. Monitoring,
design and supervision (a) are always the Concessionária's. -/
def gprPayer (area priorArea maxArea : Nat) : Payer :=
  if area + priorArea ≤ maxArea then .concessionaria else .concedente

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 3 c) (vigor 2015-06-19). Concedente's grounds, as written:
(i) after a campaign the needed area alone exceeds the maximum; (ii) accumulated area exceeds it. -/
def gprConcedenteGround (afterCampaign : Bool) (area priorArea maxArea : Nat) : Bool :=
  (afterCampaign && decide (area > maxArea)) || decide (area + priorArea > maxArea)

theorem gpr_exactly_one_payer (afterCampaign : Bool) (area prior mx : Nat) :
    (gprPayer area prior mx = .concedente) ↔ gprConcedenteGround afterCampaign area prior mx = true := by
  unfold gprPayer gprConcedenteGround
  by_cases h : area + prior ≤ mx
  · simp [h]; omega
  · simp [h]; omega

theorem gpr_ci_subsumed (area prior mx : Nat) (h : area > mx) : area + prior > mx := by omega

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.os 7, 8, 10, 11 (vigor 2015-06-19). Test of n.os 7/10: area
accumulated at the Concessionária's expense since the last campaign. -/
def gprPayerSinceCampaign (area sinceCampaign maxArea : Nat) : Payer := gprPayer area sinceCampaign maxArea

/-- With a rolling four-year window that also counts repairs before the last campaign, the two tests can disagree. -/
theorem gpr_window_readings_differ :
    gprPayer 50 60 100 = .concedente ∧ gprPayerSinceCampaign 50 0 100 = .concessionaria := by decide

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 9 (vigor 2015-06-19). Date of the `k`-th pavement-monitoring
campaign (k = 0 is the first, at the annexed date), at four-year intervals. -/
def campaignDate (first : Date) (k : Nat) : Date := addYears first (4 * k)

inductive GprDoc | notaTecnica | projetoExecucao
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 12 (vigor 2015-06-19). Days for the Concessionária to analyse the
campaign report and notify the Concedente. -/
def gprAnalysisDays : Nat := 30

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 13 (vigor 2015-06-19). Days from the notification to deliver the
nota técnica or the projeto de execução. -/
def gprDraftDays : GprDoc → Nat
  | .notaTecnica => 90
  | .projetoExecucao => 150

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 14 (vigor 2015-06-19). Days for the Concedente's opinion. -/
def gprOpinionDays : GprDoc → Nat
  | .notaTecnica => 45
  | .projetoExecucao => 90

/-- Longest chain from report receipt to the Concedente's opinion (n.os 12-14). -/
def gprChain (d : GprDoc) : Nat := gprAnalysisDays + gprDraftDays d + gprOpinionDays d

theorem gpr_chain_nota : gprChain .notaTecnica = 165 := rfl
theorem gpr_chain_projeto : gprChain .projetoExecucao = 270 := rfl

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.os 5, 15, 18, 19, 23, 24, 25 (vigor 2015-06-19). Other deadlines:
Concedente on monitoring entities 30 days (n.º 5); Concessionária on an unfavourable opinion 15 days (n.º 15);
contracting period set by the Concedente, never under 90 days (n.º 18); agreement on value 30 days (n.º 19); procedure
documents 15 days and Concedente's review 15 days (n.º 23); evaluation report 30 days (n.º 24); new base price by the
Comissão de Peritos 7 days (n.º 25). -/
structure GprDeadlines where
  entityApproval : Nat := 30
  replyToOpinion : Nat := 15
  minContracting : Nat := 90
  valueAgreement : Nat := 30
  procDocs : Nat := 15
  procDocsReview : Nat := 15
  evaluationReport : Nat := 30
  newBasePrice : Nat := 7

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 18 (vigor 2015-06-19). The contracting period fixed by the
Concedente is lawful only if at least 90 days. -/
def contractingPeriodValid (days : Nat) : Bool := decide (90 ≤ days)

/-- Source: DL 248-A/1999 [anexo] Base XXXIII-A n.º 34 (vigor 2015-06-19). A Concedente approval is deemed granted when
not refused within its deadline after the request. -/
def gprApproved (explicitApproval refused : Bool) (daysSinceRequest deadline : Nat) : Bool :=
  explicitApproval || (!refused && decide (deadline < daysSinceRequest))

/-! ## Base LXXXIV — financial rebalancing -/

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.os 1, 2 (vigor 2015-06-19). Grounds for rebalancing: a) significant
cost increase or revenue loss directly from a unilateral modification; b) force majeure not leading to resolution under
Base LXXVI n.º 7; c) specific (not general, incl. tax and environmental) legislative change with significant direct
impact; d) other cases expressly provided. -/
def rebalanceRight (unilateralModSignificant : Bool) (fm : Option FMOutcome) (specificLawSignificant generalLaw : Bool)
    (expresslyProvided : Bool) : Bool :=
  unilateralModSignificant || fm == some .rebalance || (specificLawSignificant && !generalLaw) || expresslyProvided

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.º 5 (vigor 2015-06-19). Rebalancing threshold: 0,01 pp, in
milli-percent. -/
def rebalanceThreshold : Rate := 10

/-- Per affected year: Caso Base and actual values (milli-percent; ratio 2,00 = 200 000). -/
structure YearMetrics where
  adscrBase : Rate
  adscr : Rate
  llcrBase : Rate
  llcr : Rate
  irrBase : Rate
  irr : Rate

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.º 5 (vigor 2015-06-19). Rebalancing takes place only if some annual
ADSCR, LLCR or shareholder IRR falls by more than 0,01 pp. -/
def rebalanceTriggered (ys : List YearMetrics) : Bool :=
  ys.any fun y => decide (y.adscrBase - y.adscr > rebalanceThreshold) || decide (y.llcrBase - y.llcr > rebalanceThreshold)
    || decide (y.irrBase - y.irr > rebalanceThreshold)

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.º 6 (vigor 2015-06-19). Restoration may be limited to the ADSCR 2,00 and
LLCR 2,50 minima when the affected-year ratios are at or above them, provided the IRR is fully restored and
subordinated debt service and dividends are assured as in the Caso Base. -/
def limitedRestorationAllowed (ys : List YearMetrics) (irrRestored subDebtAndDividends : Bool) : Bool :=
  ys.all (fun y => decide (200000 ≤ y.adscr) && decide (250000 ≤ y.llcr)) && irrRestored && subDebtAndDividends

inductive KeyCriterion | adscr | llcr | irr
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.os 3, 4 (vigor 2015-06-19). Without agreement 30 days after notice of
negotiations, rebalancing restores two distinct key criteria chosen by the Concessionária. -/
def fallbackApplies (negotiationNotice today : Date) (agreed : Bool) : Bool :=
  !agreed && decide (negotiationNotice.toDays + 30 ≤ today.toDays)

def validCriteriaChoice (a b : KeyCriterion) : Bool := a != b

inductive Modality | directCompensation | termExtension | combination
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.os 7, 8 (vigor 2015-06-19). Modality: during design and construction
always direct compensation; otherwise the agreed or arbitrated one (b to d; a revoked). -/
def modality (constructionPhase : Bool) (chosen : Modality) : Modality :=
  if constructionPhase then .directCompensation else chosen

theorem construction_no_extension (m : Modality) : modality true m ≠ .termExtension := by
  simp [modality]

/-- Source: DL 248-A/1999 [anexo] Base LXXXIV n.º 10 (vigor 2015-06-19). The event must be notified within 30 days of
its occurrence. -/
def rebalanceNoticeTimely (event notice : Date) : Bool :=
  decide (notice ≤ fimPrazo (event.addDays 30))

/-- Event of 1 May 2026: day 30 is Sunday, 31 May. -/
example : rebalanceNoticeTimely ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ = true ∧
    rebalanceNoticeTimely ⟨2026, 5, 1⟩ ⟨2026, 6, 2⟩ = false := by decide +kernel

/-! ## Base LXXXVII — arbitration (and the pre-litigation text in the same DB row) -/

/-- Source: DL 248-A/1999 [anexo] Base LXXXVII n.os 2, 3 (vigor 2015-06-19). A Concedente determination on the matter
must be complied with during arbitration if communicated before submission, or if it is a sequent determination and
the first sequent determination was communicated before submission (literal reading). -/
def determinationBinding (communicated firstSequent submission : Date) (sequent : Bool) : Bool :=
  if sequent then decide (firstSequent < submission) else decide (communicated < submission)

/-- Source: DL 248-A/1999 [anexo] Base LXXXVII (DB row text, pre-litigation n.os 4, 5) (vigor 2015-06-19). The
claimant may start arbitration without the pre-litigation phase if the Comissão de Peritos has not notified its
decision within 30 days of the reply (or reply deadline), or was not constituted at the communication and remains so
for more than 30 days. -/
def mayBypassPreLitigation (replyOrDeadline today : Date) (decisionNotified : Bool)
    (constitutedAtCommunication : Bool) (communication : Date) (constitutedBy : Option Date) : Bool :=
  (!decisionNotified && decide (fimPrazo (replyOrDeadline.addDays 30) < today)) ||
  (!constitutedAtCommunication &&
    match constitutedBy with
    | none => decide (communication.toDays + 30 < today.toDays)
    | some c => decide (communication.toDays + 30 < c.toDays) && decide (communication.toDays + 30 < today.toDays))

/-- Source: DL 248-A/1999 [anexo] Base LXXXVII (DB row text, pre-litigation n.º 6) (vigor 2015-06-19). A non-claimant
that filed no defence in time is bound by the Comissão's decision and may not take it to the arbitral tribunal. -/
def mayChallengeDecision (isClaimant defenceInTime : Bool) : Bool := isClaimant || defenceInTime

/-! ## Base LXXXIX — arbitral tribunal -/

/-- Source: DL 248-A/1999 [anexo] Base LXXXIX n.º 4 (vigor 2015-06-19). Respondent's deadline to name its arbitrator
and file its defence: 20 business days from receipt of the request. -/
def respondentDeadline (hol : List Date) (receipt : Date) : Date := addBusinessDays hol receipt 20

/-- Source: DL 248-A/1999 [anexo] Base LXXXIX n.º 5 (vigor 2015-06-19). Deadline for the two arbitrators to name the
third: 10 business days from the second designation; afterwards the Bastonário da Ordem dos Advogados designates. -/
def thirdArbitratorDeadline (hol : List Date) (secondDesignation : Date) : Date :=
  addBusinessDays hol secondDesignation 10

def bastonarioDesignates (hol : List Date) (secondDesignation today : Date) (named : Bool) : Bool :=
  !named && decide ((thirdArbitratorDeadline hol secondDesignation).toDays < today.toDays)

/-- Source: DL 248-A/1999 [anexo] Base LXXXIX n.º 9 (vigor 2015-06-19). Decision deadline: six months from
constitution, extendable by the tribunal by at most 12 months. -/
def awardDeadline (constitution : Date) (extensionMonths : Nat) : Date :=
  fimPrazo (addMonths constitution (6 + min extensionMonths 12))

end Law.Acts.DL_248_A_1999.P021
