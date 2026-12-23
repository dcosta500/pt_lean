import Law.Common
import Law.Prazos.Counting

/-!
# DL 182/2026 — emissions trading for buildings, road transport and other sectors (CELE 2), batch 007

Decreto-Lei n.º 182/2026, DR n.º 176/2026, Série I de 2026-09-10 (publication date from the DB header).

## Articles formalized ([decreto])
6 (AT list of candidate regulated entities: 30 days after publication, quarterly updates),
8 (application for the emission permit: fee first, 10-day completeness check, 10-day reply, liminar /
final rejection, 30-day decision suspended during the request, new entrants 4 months ahead),
10 (changes: which lead to an update and by which procedure; non-significant changes by 31 December),
12 (auction revenue: 1 % for CELE running costs, then the Social Climate Plan share, rest to decarbonisation;
carry-over; IGCP fee from the 1 % share), 13 (who may hold and transfer allowances; surrender from 2029 by
31 May of the verified emissions of the previous year, minus captured-and-stored / permanently bound CO2),
15 (annual verified report by 30 April from 2026; cost pass-through report 2028–2030; low-emitter flag),
17 (estimation of emissions when the report is missing or not satisfactory; 30-day periods for AT and entity),
19 (100 € per tCO2e not surrendered, indexed; make-good surrender next year; 90-day payment; 60/40 split),
24 (postponement if the Commission declares exceptionally high energy prices by 15 July 2026),
30 (transitional: application within 30 days of entry into force; simplified monitoring 2025 → entry into force).

## Modelling choices and readings
* Money in cents (`Law.Common`); tonnes of CO2e as `Nat`.
* The act does not say how its day periods are counted. Date-based periods take a counting function
  `add : Date → Nat → Date` as a parameter; `continuous` (plain calendar days) and `cpaAdd` (CPA art. 87 via
  `Law.Prazos.cpaEnd` on the national calendar) are provided. Art. 8 is modelled in counted days from the
  payment of the fee, whatever the counting regime.
* Art. 8 n.º 8: the suspension runs from the request for elements until the reply is received or the 10-day
  reply period (n.º 5) lapses, so it lasts `min reply 10` counted days.
* Art. 12 n.º 3 a): the 1 % is taken as `net / 100` (floor; rounding not stated); b) takes what the Social
  Climate Plan share needs out of the rest (an input); c) receives the remainder ("quando não utilizadas para os
  fins referidos nas alíneas anteriores").
* Art. 13 n.º 2 b): transfers between the Union and a third country with a mutual-recognition agreement are
  allowed in both directions.
* Art. 15 n.º 4 "a partir de 1 de janeiro de 2028 e até 2030": reports due in 2028, 2029 and 2030 (inclusive).
* Art. 19 n.º 4: the indexed per-tonne amount is an input (`perTonne`); `basePerTonne` = 100,00 €. The 60/40
  split takes the 60 % by floor and gives the remainder to the ApC, so the parts always add up.
* Art. 30 n.º 2 "entre 1 de janeiro de 2025 e a data de entrada em vigor": read as [2025-01-01, entry); the
  entry-into-force date is a parameter (the act's text in the DB has no entry-into-force article).
* Judgment calls (whether a deficiency is curable, whether non-conformities subsist, whether an EU
  low-emitter condition is met, whether the Commission published a declaration) are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `first_report_deadline_precedes_act`, `first_report_overdue_at_entry`,
  `estimate_triggered_for_all_2026`: depends on the reading. Art. 15 n.º 3 says that «A partir de
  2026, as entidades regulamentadas devem enviar à ApC, I. P., até 30 de abril de cada ano, o
  relatório de emissões anual», on the previous calendar year, «sob pena de aplicação das sanções
  previstas no presente decreto-lei»; under art. 17 n.º 1 the ApC estimates the emissions «Se até 30
  de abril não ocorrer a entrega». The act was published on 10 September 2026. Art. 30 n.º 2 allows
  a simplified methodology «No período compreendido entre 1 de janeiro de 2025 e a data de entrada
  em vigor», for art. 15 n.ºs 1 and 3, but does not expressly postpone the delivery. The database
  has no provision on the entry into force.
  - the first deadline is 30 April 2026, for the 2025 emissions: it was over before the act existed,
    every regulated entity is late when the act enters into force, and the estimate is triggered for
    all of them;
  - the first deadline is the first one after the entry into force, 30 April 2027, because the
    sanctions do not apply retroactively and «A partir de 2026» can refer to the emissions of 2026.
    No defect.

## Notes (not findings)
* Art. 24 is idle: without postponement, art. 13 n.º 4 and art. 19 n.º 1 already start in 2029, so the first
  surrender is on 31 May 2029 for 2028 emissions — exactly what art. 24 postpones to (`postponement_idle`).
  The trigger date (15 July 2026) also precedes publication.
* Art. 15 n.º 4: the 2028 cost pass-through report concerns 2027, before any surrender obligation exists
  (`cost_report_before_surrender`); harmless (the percentage is just zero or anticipatory).
* Art. 8: the 30-day decision period starts only when the fee is paid, and n.º 3 sets no deadline for the
  ApC to bill it, so the 4-month lead of n.º 9 does not by itself guarantee a decision before the activity starts;
  with payment on filing it does (`new_entrant_decided_in_time`, continuous counting).
* Art. 12 n.º 6: if the IGCP fee exceeds the 1 % share the article does not say how the difference is funded
  (`igcpCovered` is only a check).
* Art. 30 n.º 2 cites Regulamento de Execução (UE) 2018/2066 «de 19 de outubro de 2018»; everywhere else it is
  «19 de dezembro de 2018». Drafting slip.

## Left out
Art. 6 n.º 3 (cooperation, organisational), art. 8 n.º 1–2 (contents of the application form), art. 12 n.º 2,
art. 13 n.º 3 and 7 (references to EU regulations), art. 15 n.º 1–2, 6 (monitoring methodology; double-counting
documentation), art. 17 n.º 2 (estimation method: quantity released for consumption), art. 19 n.º 3, 5, 7
(publicity, liquidation note, coercive collection under the CPPT).
-/

namespace Law.Acts.DL_182_2026.P007
open Law Law.Prazos

/-- Publication date of DL 182/2026 (DR n.º 176/2026, Série I de 2026-09-10, DB header). -/
def publication : Date := ⟨2026, 9, 10⟩

/-- Plain calendar-day counting (one reading of the act's periods). -/
def continuous (t : Date) (n : Nat) : Date := Date.addDays t n

/-- CPA art. 87 counting on the national calendar (the other reading). -/
def cpaAdd (t : Date) (n : Nat) : Date := Date.ofDays (cpaEnd pt false t.toDays n)

/-! ## Art. 6 — AT list of candidate regulated entities -/

/-- Source: DL 182/2026 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The AT sends the ApC the list (reference
year 2025) within 30 days after publication of the decree-law. -/
def atListDeadline (add : Date → Nat → Date) : Date := add publication 30

/-- Source: DL 182/2026 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The list is updated quarterly: the `k`-th
update is due three months after the previous one, i.e. `3k` months after the first list. -/
def atListUpdateDue (firstList : Date) (k : Nat) : Date := addMonths firstList (3 * k)

/-! ## Art. 8 — application for the emission permit -/

/-- Facts of one application, in counted days. -/
structure Application where
  /-- n.º 4: the application is duly instructed. -/
  complete : Bool
  /-- n.º 4 b): the deficiency can be corrected (judgment). -/
  curable : Bool
  /-- n.º 5: counted days after the request at which the reply arrives (`none`: no reply). -/
  reply : Option Nat
  /-- n.º 6: no non-conformity subsists after the reply (judgment). -/
  conformAfterReply : Bool

inductive Outcome | liminarRejection | rejection | finalDecision
  deriving DecidableEq, Repr

/-- Source: DL 182/2026 [decreto] art. 8 n.ºs 4, 5, 6 (vigor 1900-01-01). After the fee is paid: a complete
application goes to the final decision; an incurable deficiency is rejected liminarly (4 b)); otherwise
elements are requested (4 a)) and no reply within 10 days means liminar rejection (5); after a reply,
subsisting non-conformities mean rejection (6). -/
def outcome (a : Application) : Outcome :=
  if a.complete then .finalDecision
  else if !a.curable then .liminarRejection
  else match a.reply with
    | none => .liminarRejection
    | some d => if 10 < d then .liminarRejection
                else if a.conformAfterReply then .finalDecision else .rejection

/-- Source: DL 182/2026 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The completeness check is due 10 days
after payment of the fee (counted days; `payDay` is the payment day). -/
def checkDeadline (payDay : Nat) : Nat := payDay + 10

/-- Source: DL 182/2026 [decreto] art. 8 n.ºs 5, 8 (vigor 1900-01-01). Suspension of the decision period:
from the request until the reply, or until the 10-day reply period lapses. -/
def suspension (requested : Bool) (reply : Option Nat) : Nat :=
  if requested then (match reply with | some d => min d 10 | none => 10) else 0

/-- Source: DL 182/2026 [decreto] art. 8 n.ºs 7, 8 (vigor 1900-01-01). Final decision within 30 days,
counted from payment of the art. 27 fee and suspended during the request for elements. -/
def decisionDeadline (payDay : Nat) (requested : Bool) (reply : Option Nat) : Nat :=
  payDay + 30 + suspension requested reply

/-- The decision is due between 30 and 40 counted days after payment, whatever happens. -/
theorem decision_bounds (p : Nat) (r : Bool) (o : Option Nat) :
    p + 30 ≤ decisionDeadline p r o ∧ decisionDeadline p r o ≤ p + 40 := by
  unfold decisionDeadline suspension
  cases r <;> cases o <;> simp <;> omega

/-- An application can reach the final decision only if complete, or curable and answered within 10 days
with no subsisting non-conformity. -/
theorem final_iff (a : Application) : outcome a = .finalDecision ↔
    (a.complete = true ∨ (a.curable = true ∧ ∃ d, a.reply = some d ∧ d ≤ 10 ∧ a.conformAfterReply = true)) := by
  rcases a with ⟨c, cu, r, cf⟩
  cases c <;> cases cu <;> cases r <;> cases cf <;> simp [outcome]
  all_goals (split <;> simp)

/-- Source: DL 182/2026 [decreto] art. 8 n.º 9 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Entities newly covered by annex I apply at least four months
before starting to release fuels for consumption. -/
def newEntrantTimely (filing start : Date) : Bool := decide (filing ≤ mesesAntes start 4)

/-- Request on 31 October for a start on 28 February: the last day was 28 October. -/
example : newEntrantTimely ⟨2026, 10, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- With the fee paid on filing, a timely new entrant (in 2027) has its decision due before it starts,
under continuous counting: 40 days < 4 months. -/
theorem new_entrant_decided_in_time : ∀ m < 12, ∀ d < 28,
    (continuous ⟨2027, m + 1, d + 1⟩ 40) < addMonths ⟨2027, m + 1, d + 1⟩ 4 := by decide

/-! ## Art. 10 — changes to the activity or fuels -/

inductive Change
  | significant     -- n.º 2 a): significant change to the monitoring plan (art. 75.º-B n.º 3 Reg. 2018/2066)
  | identity        -- n.º 2 b): name and/or NIPC
  | nonSignificant  -- n.º 2 c): non-significant change to the monitoring plan
  | other
  deriving DecidableEq, Repr

inductive Procedure | article8 | ownPlanAmendment | none
  deriving DecidableEq, Repr

/-- Source: DL 182/2026 [decreto] art. 10 n.ºs 2, 3, 4 (vigor 1900-01-01). a) and b) follow the art. 8
procedure; c) is handled by the entity amending its monitoring plan; other changes do not update the permit. -/
def procedure : Change → Procedure
  | .significant | .identity => .article8
  | .nonSignificant => .ownPlanAmendment
  | .other => .none

/-- Source: DL 182/2026 [decreto] art. 10 n.ºs 1, 2 (vigor 1900-01-01). The entity informs the ApC of the
foreseen changes that lead to an update of the permit (all those listed in n.º 2). -/
def mustInform (c : Change) : Bool := procedure c != .none

/-- Source: DL 182/2026 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Non-significant changes are communicated
as they occur, at the latest by 31 December of the year they refer to. -/
def nonSignificantTimely (year : Nat) (communicated : Date) : Bool :=
  decide (communicated ≤ ⟨year, 12, 31⟩)

/-! ## Art. 12 — auction revenue -/

structure Allocation where
  cele : Cents     -- a) 1 %
  social : Cents   -- b) Social Climate Plan national share
  decarb : Cents   -- c) remainder
  deriving Repr

/-- Source: DL 182/2026 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Revenue net of EU own resources goes to
the Fundo Ambiental: a) 1 % for CELE running costs, b) the Social Climate Plan share (`socialNeed`, out of
what is left), c) the rest to decarbonisation of buildings, road transport and other sectors. -/
def allocate (gross euOwn socialNeed : Cents) : Allocation :=
  let net := gross - euOwn
  let a := net / 100
  let b := max 0 (min socialNeed (net - a))
  ⟨a, b, net - a - b⟩

/-- The three uses exhaust the net revenue and none is negative. -/
theorem allocate_total (g e s : Cents) (h : e ≤ g) :
    let x := allocate g e s
    x.cele + x.social + x.decarb = g - e ∧ 0 ≤ x.cele ∧ 0 ≤ x.social ∧ 0 ≤ x.decarb := by
  simp only [allocate]
  unfold Cents at *
  refine ⟨by omega, by omega, by omega, by omega⟩

/-- Source: DL 182/2026 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Unused amounts carry over and add to
the amounts available for the same uses the following year. -/
def availableNext (unused newAlloc : Cents) : Cents := unused + newAlloc

/-- Source: DL 182/2026 [decreto] art. 12 n.ºs 5, 6 (vigor 1900-01-01). The 1 % share is ApC own revenue
and bears the IGCP auctioneer fee; true when the fee fits in it. -/
def igcpCovered (gross euOwn igcpFee : Cents) : Bool := decide (igcpFee ≤ (allocate gross euOwn 0).cele)

/-! ## Art. 13 — holding, transfer, surrender and cancellation of allowances -/

inductive Party | union | thirdWithAgreement | thirdOther
  deriving DecidableEq, Repr

/-- Source: DL 182/2026 [decreto] art. 13 n.ºs 1, 2 (vigor 1900-01-01). Anyone may hold allowances;
transfers within the Union, or between the Union and third countries with a mutual-recognition agreement. -/
def transferAllowed : Party → Party → Bool
  | .union, .union | .union, .thirdWithAgreement | .thirdWithAgreement, .union => true
  | _, _ => false

/-- Source: DL 182/2026 [decreto] art. 13 n.º 4 (vigor 1900-01-01). From 1 January 2029 a surrender is due
in year `y` (for the emissions of `y − 1`). -/
def surrenderApplies (y : Nat) : Bool := 2029 ≤ y

/-- Source: DL 182/2026 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Surrender deadline: 31 May. -/
def surrenderDeadline (y : Nat) : Date := ⟨y, 5, 31⟩

/-- Source: DL 182/2026 [decreto] art. 13 n.ºs 4, 5 (vigor 1900-01-01). Allowances due: verified emissions
of the previous year, minus emissions captured and permanently stored (DL 60/2012) (a) or permanently
chemically bound in a product (b). -/
def surrenderDue (verified stored bound : Nat) : Nat := verified - stored - bound

/-! ## Art. 24 — postponement -/

/-- Source: DL 182/2026 [decreto] art. 24 (vigor 1900-01-01). Triggered if the Commission publishes, by
15 July 2026, a situation of exceptionally high energy prices. -/
def postponementTriggered (published : Option Date) : Bool :=
  match published with | some d => decide (d ≤ ⟨2026, 7, 15⟩) | none => false

/-- Source: DL 182/2026 [decreto] art. 24 (vigor 1900-01-01). If triggered, art. 13 n.º 4 and art. 19 take
effect on 31 May 2029, for 2028 emissions; otherwise art. 13 n.º 4 / 19 n.º 1 apply from 2029. -/
def obligationInYear (triggered : Bool) (y : Nat) : Bool :=
  if triggered then decide (⟨2029, 5, 31⟩ ≤ surrenderDeadline y) else surrenderApplies y

/-- Art. 24 changes nothing: the postponed start coincides with the normal one. -/
theorem postponement_idle (t : Bool) (y : Nat) : obligationInYear t y = obligationInYear false y := by
  cases t
  · rfl
  · simp only [obligationInYear, surrenderApplies, surrenderDeadline, if_true]
    show decide ((⟨2029, 5, 31⟩ : Date).key ≤ (⟨y, 5, 31⟩ : Date).key) = decide (2029 ≤ y)
    simp only [Date.key]; by_cases h : 2029 ≤ y <;> simp [h] <;> omega

/-! ## Art. 15 — monitoring and reporting -/

/-- Source: DL 182/2026 [decreto] art. 15 n.º 3 (vigor 1900-01-01). From 2026, the verified annual report
on the previous year's emissions is due every year. -/
def reportRequired (y : Nat) : Bool := 2026 ≤ y

/-- Source: DL 182/2026 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Report deadline: 30 April. -/
def reportDeadline (y : Nat) : Date := ⟨y, 4, 30⟩

/-- Source: DL 182/2026 [decreto] art. 15 n.º 4 (vigor 1900-01-01). From 1 January 2028 until 2030, by
30 April, the average share of surrender costs passed on to consumers in the previous year. -/
def costReportRequired (y : Nat) : Bool := 2028 ≤ y && y ≤ 2030

/-- Source: DL 182/2026 [decreto] art. 15 n.º 5 (vigor 1900-01-01). Entities meeting a condition of art.
75.º-N n.º 1 of Reg. 2018/2066 are low emitters and may use simplified monitoring. -/
def lowEmitter (meetsArt75N : Bool) : Bool := meetsArt75N

/-- Finding that depends on the reading: if «A partir de 2026» (art. 15 n.º 3) includes the deadline
of 30 April 2026, the first report (2025 emissions) is due before the act was published. No defect
if the first deadline is 30 April 2027. -/
theorem first_report_deadline_precedes_act :
    reportRequired 2026 = true ∧ reportDeadline 2026 < publication := by decide

/-- On the same reading, at any entry-into-force date (not before publication) the first deadline is
already past. -/
theorem first_report_overdue_at_entry (e : Date) (h : publication ≤ e) : reportDeadline 2026 < e := by
  have h' : publication.key ≤ e.key := h
  show (reportDeadline 2026).key < e.key
  simp only [publication, reportDeadline, Date.key] at *; omega

/-- Note: the first cost pass-through report (2028, on 2027) precedes any surrender obligation. -/
theorem cost_report_before_surrender :
    costReportRequired 2028 = true ∧ surrenderApplies 2027 = false ∧ surrenderApplies 2028 = false := by
  decide

/-! ## Art. 17 — estimation of emissions -/

/-- Source: DL 182/2026 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The ApC estimates the emissions (the
estimate counts as verified emissions) if the report due in year `y` was not delivered by 30 April or the
verifier did not find it satisfactory. -/
def estimateTriggered (y : Nat) (delivered : Option Date) (satisfactory : Bool) : Bool :=
  match delivered with
  | none => true
  | some d => !(decide (d ≤ reportDeadline y)) || !satisfactory

/-- Source: DL 182/2026 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The AT answers the ApC request within
30 days. -/
def atInfoDeadline (add : Date → Nat → Date) (request : Date) : Date := add request 30

/-- Source: DL 182/2026 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Within 30 days of the notification of
the estimate the entity may submit a new estimate based on a verified report. -/
def newEstimateTimely (add : Date → Nat → Date) (notified submitted : Date) : Bool :=
  decide (submitted ≤ add notified 30)

/-- On the same reading (with art. 17 n.º 1), any report delivered once the act exists (on or after
publication) is late, so in 2026 the estimate is triggered for every regulated entity. -/
theorem estimate_triggered_for_all_2026 (o : Option Date) (s : Bool)
    (h : ∀ d, o = some d → publication ≤ d) : estimateTriggered 2026 o s = true := by
  cases o with
  | none => rfl
  | some d =>
    have h1 := first_report_overdue_at_entry d (h d rfl)
    have h2 : ¬ d.key ≤ (reportDeadline 2026).key := by
      have : (reportDeadline 2026).key < d.key := h1
      omega
    simp only [estimateTriggered]
    have : decide (d ≤ reportDeadline 2026) = false := decide_eq_false h2
    simp [this]

/-! ## Art. 19 — excess emissions penalty -/

/-- Source: DL 182/2026 [decreto] art. 19 n.º 1 (vigor 1900-01-01). 100,00 € per tonne of CO2e not
surrendered (before the n.º 4 indexation). -/
def basePerTonne : Cents := 10000

/-- Source: DL 182/2026 [decreto] art. 19 n.ºs 1, 4 (vigor 1900-01-01). From 2029, an entity that by 31 May
has not surrendered allowances for the verified (art. 15 n.º 3) or estimated (art. 17) emissions of the
previous year pays `perTonne` (100 € indexed to the European CPI) per tonne not covered. -/
def penalty (perTonne : Cents) (y due surrendered : Nat) : Cents :=
  if surrenderApplies y then perTonne * ((due - surrendered : Nat) : Int) else 0

/-- Source: DL 182/2026 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Paying the penalty does not discharge the
excess: next year the entity surrenders its due plus the excess. -/
def nextYearSurrender (dueNext due surrendered : Nat) : Nat := dueNext + (due - surrendered)

/-- Source: DL 182/2026 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Payment within 90 days of the issue of
the liquidation note; afterwards default interest at the legal rate. -/
def lateInterestDue (add : Date → Nat → Date) (noteIssued paid : Date) : Bool :=
  decide (add noteIssued 90 < paid)

/-- Source: DL 182/2026 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Proceeds: 60 % Fundo Ambiental,
40 % ApC. -/
def penaltySplit (p : Cents) : Cents × Cents := (p * 60 / 100, p - p * 60 / 100)

theorem split_total (p : Cents) : (penaltySplit p).1 + (penaltySplit p).2 = p := by
  simp only [penaltySplit]; unfold Cents at *; omega

/-- No penalty iff the due allowances were surrendered (for a positive per-tonne amount, from 2029). -/
theorem penalty_zero_iff (k : Cents) (hk : 0 < k) (y due s : Nat) (hy : 2029 ≤ y) :
    penalty k y due s = 0 ↔ due ≤ s := by
  have : surrenderApplies y = true := by simp [surrenderApplies, hy]
  simp only [penalty, this, if_true]
  unfold Cents at *
  constructor
  · intro h
    rcases Int.mul_eq_zero.mp h with h | h
    · omega
    · omega
  · intro h; have : due - s = 0 := by omega
    simp [this]

/-- The penalty grows with the shortfall. -/
theorem penalty_mono (k : Cents) (hk : 0 ≤ k) (y due s s' : Nat) (h : s ≤ s') :
    penalty k y due s' ≤ penalty k y due s := by
  unfold penalty
  split
  · exact Int.mul_le_mul_of_nonneg_left (by omega) hk
  · exact Int.le_refl 0

/-! ## Art. 30 — transitional rule -/

/-- Source: DL 182/2026 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Entities already carrying out the annex I
activity apply for the permit within 30 days after entry into force. -/
def transitionalTimely (add : Date → Nat → Date) (entry applied : Date) : Bool :=
  decide (applied ≤ add entry 30)

/-- Source: DL 182/2026 [decreto] art. 30 n.º 2 (vigor 1900-01-01). For the period from 1 January 2025 to
entry into force, an entity under n.º 1 that applied in time may use simplified monitoring (art. 15 n.ºs 1, 3). -/
def simplifiedMonitoring (add : Date → Nat → Date) (covered : Bool) (entry applied day : Date) : Bool :=
  covered && transitionalTimely add entry applied && decide (⟨2025, 1, 1⟩ ≤ day) && decide (day < entry)

end Law.Acts.DL_182_2026.P007
