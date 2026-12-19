import Law.Common

/-!
# Portaria 1166/2001 (Regulamento de apoio financeiro à produção de documentários), batch 007

## Articles formalized
* Art. 6 n.ºs 2 to 5 (ceilings on the support: full support below the first ceiling, co-financed track, cap on the
  producer's self-financing counted as external financing).
* Art. 9 (minimum application period: 20 working days).
* Art. 11 n.ºs 1 to 3 (regularisation of applications, rejection, complaint).
* Art. 12 n.ºs 1 to 4 (non-admission for unfulfilled prior obligations, 10-working-day cure, complaint).
* Art. 14 n.ºs 1 to 5 (jury deadline, 0-10 scores, weighted final score for producer / director applications,
  tie-break).
* Art. 15 n.ºs 2 and 4 (decision deadline, appeal deadline).
* Art. 16 n.ºs 1 to 4 (director applications: producer and documents within 30 working days, lapse, re-ranking).
* Art. 18 n.ºs 1 and 2 (3-month deadline for the production agreement, required documents).
* Art. 19 n.ºs 1 f), 3, 5 to 8 (delivery within 24 months, instalment plan: at most 5 % on signing, last at least 10 %,
  payment conditions, final accounts within 4 months, no public exhibition before the copies are delivered).
* Art. 23 (false declarations: exclusion; repayment with legal interest plus 50 % indemnity).

## Modelling choices and readings
* All periods in "dias úteis" are measured on a working-day axis: an event is a `Nat` = its working-day index, counted
  by the caller (holidays are outside the text). "No prazo de k dias úteis a contar de t" = on or before `t + k`.
* Art. 6: the ceilings set yearly by despacho (n.º 2) and the co-financed ceilings set by the Minister (n.º 4) are
  inputs (`Limits`: absolute value and percentage of total cost). "O primeiro dos limites" (n.º 3) is read as the
  absolute-value ceiling (listed first in n.º 2). n.º 3 grants full support (100 % of budgeted cost) when the cost does
  not exceed it. A project above it that is co-financed gets the n.º 4 ceilings; one above it that is not co-financed
  is read as subject to the general n.º 2 ceilings (the text does not exclude it). Ceilings are returned exactly in
  10⁻⁵ cent. n.º 5: the producer's cash self-financing counts towards external financing only up to 10 % of the total
  budgeted cost; self-financing in own equipment counts without cap ("sem prejuízo").
* Art. 14: scores are read as whole numbers 0..10. The final score is kept in hundredths:
  producer `60a + 25b + 15c`, director `70a + 30b` (= 100 × CF). n.º 5 tie-break: higher score on criterion a).
* Art. 16 n.º 4: the ranking is a list; removing the lapsed candidate's position shifts the next one up (`eraseIdx`).
* Art. 18 n.º 1 / art. 19 f), n.º 7: months are added keeping the day of month, or the last day of the target month.
* Art. 19: the plan is (amount on signing, intermediate instalments, last instalment). n.º 3 "montante máximo
  correspondente a 5 %" and n.º 6 "valor mínimo correspondente a 10 %" are checked exactly in cents. The payment
  conditions of n.º 5 (plan complied with, accounts showing good use) are `Bool` judgment inputs.
* Art. 23 n.º 2: legal interest ("taxa legal", a parameter in milli-percent per year) is simple interest per instalment,
  `amount × rate × days / 365`, floored in 10⁻⁵ cent (the text gives no day-count or compounding). "50 % daquele
  montante" is read as 50 % of the total received (the nearest antecedent "montante total já recebido"); the alternative
  reading (50 % of received + interest) is also defined and `indemnity_readings_differ` shows they differ exactly when
  some interest has accrued.

## Notes (not findings)
* Art. 6 n.º 3 "salvo o disposto no número seguinte" is redundant: n.º 4 only covers costs above the n.º 3 ceiling.
* Art. 6: support is not monotone in the budgeted cost: just above the absolute ceiling a non-co-financed project drops
  from full support to the percentage ceiling (`support_cliff_above_cap`). This is the design of the scheme.
* Art. 12 n.º 2 speaks of "notificação dos motivos da rejeição" for what n.º 1 calls non-admission; read as the same
  notification.
* Art. 14 n.º 5: the tie-break on criterion a) does not settle every tie (`tie_break_incomplete`: equal final score and
  equal a) with different b), c)); the text gives no further rule. n.º 3 b): the director formula omits criterion c),
  consistent with art. 10 n.º 3 exempting director applications from the producer's CV.
* Art. 18 n.º 2 a) cites "alínea i) do artigo 10.º" for what is art. 10 n.º 2 i); a drafting slip with no effect.
* Art. 19: a valid plan with positive total needs at least two instalments (`single_instalment_impossible`).

## Findings
None.

## Left out
Art. 6 n.º 1 (global amount fixed by despacho), art. 12 n.ºs 5, 6, art. 14 n.ºs 6 to 8, art. 15 n.ºs 1, 3 (procedure,
publicity, minutes: no decidable condition), art. 19 n.ºs 1 a) to e), 2, 4 (contents of the agreement; the second
instalment "no início da rodagem" is a trigger, not an amount).
-/

namespace Law.Acts.Portaria_1166_2001.P007

open Law

/-! ### Calendar helper -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Art. 6 — limits of the support -/

/-- Ceilings fixed by despacho: absolute value (cents) and percentage of the total cost (milli-percent). -/
structure Limits where
  absCap : Cents
  pctCap : Rate

/-- Source: Portaria 1166/2001 [anexo] art. 6 n.º 3 (vigor 2003-08-21). Full support when the budgeted cost does not exceed the first (absolute) ceiling. -/
def fullSupport (general : Limits) (cost : Cents) : Bool :=
  decide (cost ≤ general.absCap)

/-- Source: Portaria 1166/2001 [anexo] art. 6 n.º 4 (vigor 2003-08-21). Ceiling on support (10⁻⁵ cent): full cost under the absolute ceiling, the Minister's co-financed ceilings above it, the general n.º 2 ceilings otherwise. -/
def supportCeiling (general coFin : Limits) (cost : Cents) (coFinanced : Bool) : Int :=
  if fullSupport general cost then cost * 100000
  else if coFinanced then min (coFin.absCap * 100000) (cost * coFin.pctCap)
  else min (general.absCap * 100000) (cost * general.pctCap)

/-- Source: Portaria 1166/2001 [anexo] art. 6 n.º 5 (vigor 2003-08-21). External financing (10⁻⁵ cent): third parties, own equipment, and the producer's cash self-financing capped at 10 % of the total budgeted cost. -/
def externalFinancing (cost thirdParty selfCash ownEquipment : Cents) : Int :=
  thirdParty * 100000 + ownEquipment * 100000 + min (selfCash * 100000) (cost * 10000)

/-- Self-financing in cash above 10 % of cost adds nothing to the counted external financing. -/
theorem selfCash_capped (cost tp eq s₁ s₂ : Cents) (h₁ : 10 * s₁ ≥ cost) (h₂ : s₂ ≥ s₁) :
    externalFinancing cost tp s₁ eq = externalFinancing cost tp s₂ eq := by
  unfold externalFinancing; unfold Cents at *; omega

/-- Cliff: at the ceiling a project gets full support; one cent above, a non-co-financed project falls to the
percentage ceiling whenever that is below the absolute ceiling. -/
theorem support_cliff_above_cap (g c : Limits) (h : (g.absCap + 1) * g.pctCap < g.absCap * 100000) :
    supportCeiling g c (g.absCap + 1) false < supportCeiling g c g.absCap false := by
  have hn : fullSupport g (g.absCap + 1) = false := by simp [fullSupport]; unfold Cents at *; omega
  have hy : fullSupport g g.absCap = true := by simp [fullSupport]
  simp only [supportCeiling, hn, hy, if_true, Bool.false_eq_true, if_false]
  have := Int.min_le_right (g.absCap * 100000) ((g.absCap + 1) * g.pctCap)
  unfold Cents Rate at *
  omega

/-! ### Art. 9 — application period -/

/-- Source: Portaria 1166/2001 [anexo] art. 9 (vigor 1900-01-01). The application period (working days from publication of the notice) is lawful iff at least 20 working days. -/
def applicationPeriodOk (workingDays : Nat) : Bool := decide (20 ≤ workingDays)

/-! ### Art. 11 — regularisation -/

/-- Source: Portaria 1166/2001 [anexo] art. 11 n.º 1 (vigor 1900-01-01). ICAM's check and notification is due within 15 working days of the end of the application period. -/
def checkDeadline (applicationEnd : Nat) : Nat := applicationEnd + 15

/-- Source: Portaria 1166/2001 [anexo] art. 11 n.º 2 (vigor 1900-01-01). An application stands iff it was complete, or the omissions were supplied within 5 working days of ICAM's notification; otherwise it is rejected. -/
def regularised (complete : Bool) (notified supplied : Option Nat) : Bool :=
  complete ||
    match notified, supplied with
    | some n, some s => decide (s ≤ n + 5)
    | _, _ => false

/-- Source: Portaria 1166/2001 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Complaint against rejection: in time iff filed within 5 working days; the direction must decide within 5 working days. -/
def rejectionComplaint (rejectionNotified filed : Nat) : Bool × Nat :=
  (decide (filed ≤ rejectionNotified + 5), filed + 5)

/-! ### Art. 12 — admission -/

/-- Source: Portaria 1166/2001 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Admitted iff prior obligations to ICAM were met, or met within 10 working days of the notification of the grounds; otherwise rejected (n.º 4). -/
def admitted (obligationsMet : Bool) (notified : Nat) (curedAt : Option Nat) : Bool :=
  obligationsMet ||
    match curedAt with
    | some c => decide (c ≤ notified + 10)
    | none => false

/-- Source: Portaria 1166/2001 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Complaint against non-admission: in time iff within 5 working days; the direction must decide within 5 working days. -/
def nonAdmissionComplaint (notified filed : Nat) : Bool × Nat :=
  (decide (filed ≤ notified + 5), filed + 5)

/-! ### Art. 14 — scoring and ranking -/

inductive Applicant where
  | producer
  | director
  deriving DecidableEq, Repr

structure Scores where
  a : Nat
  b : Nat
  c : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 1166/2001 [anexo] art. 14 n.º 2 (vigor 2003-08-21). Each criterion is scored 0..10. -/
def scoresValid (s : Scores) : Bool := decide (s.a ≤ 10 ∧ s.b ≤ 10 ∧ s.c ≤ 10)

/-- Source: Portaria 1166/2001 [anexo] art. 14 n.º 3 (vigor 2003-08-21). Final score ×100: producer (6a + 2,5b + 1,5c)/10, director (7a + 3b)/10. -/
def finalScore100 : Applicant → Scores → Nat
  | .producer, s => 60 * s.a + 25 * s.b + 15 * s.c
  | .director, s => 70 * s.a + 30 * s.b

/-- Source: Portaria 1166/2001 [anexo] art. 14 n.º 1 (vigor 2003-08-21). The jury must assess within 30 working days. -/
def juryInTime (start finish : Nat) : Bool := decide (finish ≤ start + 30)

/-- Source: Portaria 1166/2001 [anexo] art. 14 n.º 5 (vigor 2003-08-21). `p` ranks strictly above `q`: higher final score, or equal score and higher score on criterion a). -/
def ranksAbove (tp : Applicant) (p : Scores) (tq : Applicant) (q : Scores) : Bool :=
  decide (finalScore100 tq q < finalScore100 tp p) ||
    (decide (finalScore100 tp p = finalScore100 tq q) && decide (q.a < p.a))

/-- Both formulas range over 0..10 (×100): the maximum is the same for producers and directors. -/
theorem finalScore_le (t : Applicant) (s : Scores) (h : scoresValid s = true) :
    finalScore100 t s ≤ 1000 := by
  simp [scoresValid] at h
  cases t <;> simp [finalScore100] <;> omega

/-- Monotone in every criterion. -/
theorem finalScore_mono (t : Applicant) (s s' : Scores) (ha : s.a ≤ s'.a) (hb : s.b ≤ s'.b) (hc : s.c ≤ s'.c) :
    finalScore100 t s ≤ finalScore100 t s' := by
  cases t <;> simp [finalScore100] <;> omega

/-- The n.º 5 tie-break leaves ties: two producer projects with the same final score and the same a) score. -/
theorem tie_break_incomplete :
    let p : Scores := ⟨5, 3, 0⟩
    let q : Scores := ⟨5, 0, 5⟩
    scoresValid p ∧ scoresValid q ∧ p ≠ q ∧
      ranksAbove .producer p .producer q = false ∧ ranksAbove .producer q .producer p = false := by
  decide

/-! ### Art. 15 — decision and appeal -/

/-- Source: Portaria 1166/2001 [anexo] art. 15 n.º 2 (vigor 2003-08-21). ICAM decides within 10 working days of the jury's proposal. -/
def decisionDeadline (proposal : Nat) : Nat := proposal + 10

/-- Source: Portaria 1166/2001 [anexo] art. 15 n.º 4 (vigor 2003-08-21). Appeal to the Minister in time iff within 5 working days of receipt of the notification. -/
def appealInTime (received filed : Nat) : Bool := decide (filed ≤ received + 5)

/-! ### Art. 16 — conditions for director projects -/

/-- Source: Portaria 1166/2001 [anexo] art. 16 n.º 3 (vigor 2003-08-21). The award stands unless a director project fails to indicate a registered producer, or to deliver art. 10 n.º 2 a), c), o) documents, within 30 working days of notification. -/
def awardStands (by_ : Applicant) (notified : Nat) (producerIndicated docsDelivered : Option Nat) : Bool :=
  match by_ with
  | .producer => true
  | .director =>
    match producerIndicated, docsDelivered with
    | some p, some d => decide (p ≤ notified + 30 ∧ d ≤ notified + 30)
    | _, _ => false

/-- Source: Portaria 1166/2001 [anexo] art. 16 n.º 4 (vigor 2003-08-21). Ranking after a lapse at position `i`: the next candidate moves into the vacated position. -/
def rerank {α : Type} (ranking : List α) (i : Nat) : List α := ranking.eraseIdx i

/-- The candidate immediately below takes the lapsed candidate's position; those above keep theirs. -/
theorem rerank_shift {α : Type} (l : List α) (i j : Nat) :
    (rerank l i)[j]? = if j < i then l[j]? else l[j + 1]? := by
  simp [rerank, List.getElem?_eraseIdx]

/-! ### Art. 18 — production agreement -/

/-- Source: Portaria 1166/2001 [anexo] art. 18 n.º 1 (vigor 2003-08-21). The production agreement must be signed within three months of the art. 15 n.º 3 notification. -/
def agreementDeadline (notified : Date) : Date := addMonths notified 3

/-- Documents of art. 18 n.º 2 a) to f). -/
structure AgreementDocs where
  contracts : Bool
  budget : Bool
  financing : Bool
  workPlan : Bool
  crew : Bool
  instalmentPlan : Bool

/-- Source: Portaria 1166/2001 [anexo] art. 18 n.º 2 (vigor 2003-08-21). Ready to sign iff art. 16 n.ºs 1-2 were complied with and all six documents a) to f) are presented. -/
def readyToSign (art16Complied : Bool) (d : AgreementDocs) : Bool :=
  art16Complied && d.contracts && d.budget && d.financing && d.workPlan && d.crew && d.instalmentPlan

/-! ### Art. 19 — agreement contents and instalments -/

/-- Source: Portaria 1166/2001 [anexo] art. 19 n.º 1 f) (vigor 2003-08-21). Latest delivery date of the synchronised / broadcast copy: 24 months after signing. -/
def deliveryDeadline (signed : Date) : Date := addMonths signed 24

/-- Source: Portaria 1166/2001 [anexo] art. 19 n.º 7 (vigor 2003-08-21). Final accounts (certified by a TOC) due within four months of delivery of the copy. -/
def accountsDeadline (delivered : Date) : Date := addMonths delivered 4

structure Plan where
  onSigning : Cents
  middle : List Cents
  last : Cents

def Plan.total (p : Plan) : Cents := p.onSigning + p.middle.sum + p.last

/-- Source: Portaria 1166/2001 [anexo] art. 19 n.º 6 (vigor 2003-08-21). Valid plan for award `total`: amounts non-negative and add up to it, at most 5 % on signing (n.º 3), last at least 10 % (n.º 6). -/
def planValid (total : Cents) (p : Plan) : Prop :=
  0 ≤ p.onSigning ∧ 0 ≤ p.last ∧ p.total = total ∧ 20 * p.onSigning ≤ total ∧ total ≤ 10 * p.last

/-- Source: Portaria 1166/2001 [anexo] art. 19 n.º 5 (vigor 2003-08-21). An instalment is payable iff the work plan is complied with and accounts show good use of amounts already paid; the last one also needs the two copies (n.º 6). -/
def instalmentPayable (isLast : Bool) (workPlanComplied accountsShowGoodUse : Bool) (copiesDelivered : Nat) : Bool :=
  workPlanComplied && accountsShowGoodUse && (!isLast || decide (2 ≤ copiesDelivered))

/-- Source: Portaria 1166/2001 [anexo] art. 19 n.º 8 (vigor 2003-08-21). Public exhibition is allowed only after the two copies of n.º 6 are delivered to ICAM. -/
def exhibitionAllowed (copiesDelivered : Nat) : Bool := decide (2 ≤ copiesDelivered)

/-- Everything paid between signing and the last instalment is at most 90 % of the award. -/
theorem middle_le_90 (total : Cents) (p : Plan) (h : planValid total p) :
    10 * (total - p.onSigning - p.last) ≤ 9 * total := by
  unfold planValid at h; unfold Cents at *; omega

/-- A single payment cannot be both "on signing" (≤ 5 %) and "last" (≥ 10 %) for a positive award. -/
theorem single_instalment_impossible (total x : Cents) (hpos : 0 < total) :
    ¬ (20 * x ≤ total ∧ total ≤ 10 * x) := by
  unfold Cents at *; omega

/-! ### Art. 23 — false declarations -/

/-- Source: Portaria 1166/2001 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Immediate exclusion for false declarations or failure to give the required clarifications. -/
def excluded (falseDeclarations refusedClarifications : Bool) : Bool :=
  falseDeclarations || refusedClarifications

/-- One instalment received and days elapsed since its receipt. -/
structure Receipt where
  amount : Cents
  days : Nat

/-- Simple legal interest on one instalment (10⁻⁵ cent), annual `rate` in milli-percent. -/
def interest (rate : Rate) (r : Receipt) : Int := r.amount * rate * r.days / 365

def received (rs : List Receipt) : Cents := (rs.map (·.amount)).sum

def totalInterest (rate : Rate) (rs : List Receipt) : Int := (rs.map (interest rate)).sum

/-- Source: Portaria 1166/2001 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Amount due (10⁻⁵ cent) when falsity is found after some instalment: total received + legal interest from each receipt + 50 % of the total received. -/
def amountDue (rate : Rate) (rs : List Receipt) : Int :=
  received rs * 100000 + totalInterest rate rs + received rs * 50000

/-- Alternative reading: the 50 % indemnity is on received + interest. -/
def amountDueAlt (rate : Rate) (rs : List Receipt) : Int :=
  received rs * 100000 + totalInterest rate rs + (received rs * 100000 + totalInterest rate rs) / 2

/-- With non-negative interest, at least 150 % of what was received is due. -/
theorem amountDue_ge (rate : Rate) (rs : List Receipt) (h : 0 ≤ totalInterest rate rs) :
    received rs * 150000 ≤ amountDue rate rs := by
  unfold amountDue; unfold Cents at *; omega

/-- The two readings differ by half the interest (up to the floor of the halving); they coincide when no interest has
accrued and the alternative is strictly larger once at least 2 units of interest accrue. -/
theorem indemnity_readings_differ (rate : Rate) (rs : List Receipt) :
    (totalInterest rate rs = 0 → amountDueAlt rate rs = amountDue rate rs) ∧
    (2 ≤ totalInterest rate rs → amountDue rate rs < amountDueAlt rate rs) := by
  unfold amountDueAlt amountDue; unfold Cents at *
  constructor <;> intro h <;> omega

end Law.Acts.Portaria_1166_2001.P007
