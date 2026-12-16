import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 188/2016 (PDR 2020 support for hunting zones and inland aquatic habitats), batch 007

## Articles formalized
* 10 and 17 (beneficiary obligations, Cap. II and III): the five-year activity / asset lock counted from acceptance
  of the support, extended to the conclusion of the operation if later (g, h); the asset lock may be lifted only by
  prior authorisation of the managing authority (h); proof of start of physical execution by a non-advance payment
  request within the start deadline, extendable by the gestor (m and n.º 2); 17 l) document retention (three years
  from the closure, or a longer national / State-aid period). The other alíneas (a–f, i–k) are judgment facts, kept
  as one `Bool` input each in `obligationsMet`.
* 11 and 18 (form, level, limits): non-repayable grant; level from annex II (art. 11, a parameter) or 75 % (art. 18);
  two applications per hunting zone (11 n.º 3) / one per beneficiary (18 n.º 3); eligible cost capped at 75 000 €
  with proportional reduction of each expense (n.ºs 4–5); de minimis ceiling 200 000 € per beneficiary over three
  consecutive fiscal years (n.º 6).
* 21 (analysis and decision): opinion within 45 business days, decision within 60 business days, both counted from
  the application deadline; communication within 5 business days of the decision; missing documents ground refusal.
* 23 (acceptance): 30 business days to submit the acceptance term, or the approval lapses, unless a justified reason
  not attributable to the beneficiary is accepted.
* 24 (execution): start within 6 months and conclusion within 24 months of the submission of the acceptance term,
  each extendable by the gestor.
* 25 (payment requests): only bank-traceable payments; advance of at most 20 % of the approved public expenditure
  against a guarantee of 100 % of the advance; up to five payment requests besides the advance; last request within
  90 days of conclusion (extendable by IFAP), or it is refused.
* 29 n.ºs 3–5, 7 (sanctions): total repayment for false information (mandatory) or ineligibility (discretionary);
  25 % reduction of payments for an unmet mandatory selection criterion; possible revocation for not proving the
  start of execution in time.

## Modelling choices and readings
* Money in cents as `Nat` (all amounts here are non-negative), rates in milli-percent (1 % = 1000).
* Business days (arts. 21, 23) use `Law.Prazos.addC` over a holiday calendar `Cal`; days are `Date.toDays` numbers.
  The "90 dias" of 25 n.º 6 are read as continuous days (no "úteis", unlike arts. 21 and 23); `lastRequestDeadline`.
* Months and years (arts. 10/17 g–h, 24) use `Law.Prazos.addMonths` (CC 279 c)), five years = 60 months.
* "Data de aceitação da concessão do apoio" (10/17 g–h) is identified with the submission of the acceptance term
  (art. 23 n.º 1), from which art. 24 counts.
* 10/17 m) "no prazo definido para o efeito" is read as the start deadline of art. 24 n.º 1 (6 months), possibly
  extended (10/17 n.º 2 or 24 n.º 2): `startDeadline` with an `extendedTo` input.
* 11/18 n.º 5: each expense becomes `e · 75 000 € / total` (floor in cents); the statute does not say how to round.
* 29 n.º 3 and 7 say "suscetível de determinar": the consequence is a discretionary power (an input), whereas n.º 4
  and 5 say "determina" (mandatory).

## Theorems
* `lock_end_is_five_years_unless_extended`: if the operation ends within the 24 months of art. 24 n.º 1, the
  "até à data da conclusão da operação, se esta ultrapassar os cinco anos" branch of 10/17 g–h never applies; it is
  reachable only through an extension under art. 24 n.º 2 (`lock_extends_with_late_conclusion`).
* `reduced_sum_le_cap`, `reduced_le`: the proportional reduction never exceeds the cap nor raises an expense.
* `support18_max`, `support18_alone_within_deminimis`, `deminimis_can_bind_18`: the Cap. III support is at most
  56 250 €, so it can breach the de minimis ceiling only with more than 143 750 € of prior aid.
* `comm_within_65`, `opinion_before_decision`: the decision is communicated at the latest 65 business days after
  the application deadline; the opinion deadline always precedes the decision deadline.
* `advance_guarantee`: guarantee = advance ≤ 20 % of the approved public expenditure.
* `reduction_25`: the 29 n.º 5 reduction keeps exactly 75 % of the payments.

## Findings
None.

## Notes (not findings)
* Art. 10 n.º 1 l) and m) are identical in the DB text («Comprovar o início da execução física da operação…»);
  art. 17 has the document-retention obligation in l). Art. 10 thus lacks the retention alínea; art. 29 n.º 7 cites
  only alínea m), so nothing turns on the duplicate.
* The gestor's power to extend the start deadline appears both in 10/17 n.º 2 and 24 n.º 2 (redundant).
* 18 n.º 2: 75 % of at most 75 000 € is always below the 200 000 € ceiling of n.º 6 by itself.

## Left out
Annex II (support levels of Cap. II) is "ver documento original" in the DB: the level is a parameter `level11`.
Annex IV (graduated reductions of 29 n.º 2) and the EU regulations of 29 n.ºs 1 and 6 are not encoded. Art. 21 n.ºs
4–5 (selection by the technical secretariat, prior hearing) are procedure without a decidable condition beyond the
deadlines; art. 25 n.ºs 1–2 (electronic submission) are procedure.
-/

namespace Law.Acts.Portaria_188_2016.P007

open Law Law.Prazos

/-! ## Articles 10 and 17 — beneficiary obligations -/

/-- Source: Portaria 188/2016 [decreto] art. 10 n.º 1 g), h) (vigor 2018-11-27). End of the activity / asset lock:
five years from acceptance of the support, or the conclusion of the operation if it goes beyond five years. -/
def lockEnd (acceptance conclusion : Date) : Date :=
  let five := addMonths acceptance 60
  if five < conclusion then conclusion else five

/-- Source: Portaria 188/2016 [decreto] art. 17 n.º 1 g), h) (vigor 2018-11-27). Same lock in Cap. III. -/
def lockEnd17 (acceptance conclusion : Date) : Date := lockEnd acceptance conclusion

/-- Source: Portaria 188/2016 [decreto] art. 10 n.º 1 h) (vigor 2018-11-27). Leasing or selling the co-financed
equipment or installations is allowed only after the lock or with prior authorisation of the managing authority.
Art. 17 n.º 1 h) is identical. -/
def disposalAllowed (acceptance conclusion disposal : Date) (priorAuthorisation : Bool) : Bool :=
  decide (lockEnd acceptance conclusion ≤ disposal) || priorAuthorisation

/-- Source: Portaria 188/2016 [decreto] art. 10 n.º 1 g) (vigor 2018-11-27). Activity and legal conditions must be
kept until the end of the lock, "quando aplicável". Art. 17 n.º 1 g) is identical. -/
def activityKeptOk (applicable : Bool) (acceptance conclusion ceased : Date) : Bool :=
  !applicable || decide (lockEnd acceptance conclusion ≤ ceased)

/-- A payment request: submission date and whether it is the advance (art. 25 n.º 4). -/
structure PaymentRequest where
  date : Date
  advance : Bool

/-- Source: Portaria 188/2016 [decreto] art. 10 n.º 1 m) e n.º 2 (vigor 2018-11-27). The start of physical
execution is proved by a payment request other than the advance submitted by the deadline (`deadline`, possibly
extended by the gestor). Art. 17 n.º 1 m) and n.º 2 are identical. -/
def startProven (deadline : Date) (reqs : List PaymentRequest) : Bool :=
  reqs.any fun r => !r.advance && decide (r.date ≤ deadline)

/-- An advance alone never proves the start of execution. -/
theorem advance_never_proves (d t : Date) : startProven d [⟨t, true⟩] = false := by
  simp [startProven]

/-- Source: Portaria 188/2016 [decreto] art. 17 n.º 1 l) (vigor 2018-11-27). Documents must be kept for three years
from the closure (of the operation's closing phase), or for a longer period fixed by national or State-aid law. -/
def retentionEnd (closure : Date) (otherPeriodEnd : Option Date) : Date :=
  let three := addMonths closure 36
  match otherPeriodEnd with
  | some o => if three < o then o else three
  | none => three

/-- Source: Portaria 188/2016 [decreto] art. 10 n.º 1 a)-f), i)-k) (vigor 2018-11-27). Judgment obligations (in
addition to DL 159/2014 art. 24), one flag each: execution as approved, sectoral law, public procurement, publicity,
tax and social-security status (checked at each payment request), accounting, single bank account (unless
justified), organised file, access for control. Art. 17 n.º 1 has the same list (plus l), retention). -/
def obligationsMet (a b c d e f i j k : Bool) : Bool := a && b && c && d && e && f && i && j && k

/-! ## Articles 11 and 18 — form, level and limits -/

/-- Source: Portaria 188/2016 [decreto] art. 11 n.º 4 (vigor 2023-07-29). Cap on the total eligible cost: 75 000 €
(in cents). Art. 18 n.º 4 (vigor 2018-03-30) sets the same cap. -/
def costCap : Nat := 7500000

/-- Source: Portaria 188/2016 [decreto] art. 11 n.º 5 (vigor 2023-07-29). Above the cap each proposed expense is
reduced proportionally (floor in cents) so that the cap is met. Art. 18 n.º 5 is identical. -/
def reduceExpense (total e : Nat) : Nat :=
  if total ≤ costCap then e else e * costCap / total

def reduceAll (es : List Nat) : List Nat := es.map (reduceExpense es.sum)

theorem reduced_le (total e : Nat) : reduceExpense total e ≤ e := by
  unfold reduceExpense
  split
  · exact Nat.le_refl _
  · rename_i h
    have hle : e * costCap ≤ total * e := by
      rw [Nat.mul_comm total]; exact Nat.mul_le_mul_left e (by omega)
    exact Nat.div_le_of_le_mul hle

private theorem sum_div_mul_le (l : List Nat) (c T : Nat) :
    (l.map (fun e => e * c / T)).sum * T ≤ l.sum * c := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 : x * c / T * T ≤ x * c := Nat.div_mul_le_self _ _
    rw [Nat.add_mul, Nat.add_mul]
    exact Nat.add_le_add h1 ih

/-- The reduced expenses never add up to more than the cap (and never to more than the original total). -/
theorem reduced_sum_le_cap (es : List Nat) : (reduceAll es).sum ≤ max es.sum costCap ∧
    (es.sum > costCap → (reduceAll es).sum ≤ costCap) := by
  unfold reduceAll reduceExpense
  by_cases h : es.sum ≤ costCap
  · simp only [h, if_true, List.map_id']
    constructor
    · exact Nat.le_trans (Nat.le_refl _) (Nat.le_max_left _ _)
    · intro h'; omega
  · simp only [h, if_false]
    have hT : 0 < es.sum := by unfold costCap at h; omega
    have key := sum_div_mul_le es costCap es.sum
    have hle : (es.map (fun e => e * costCap / es.sum)).sum ≤ costCap := by
      have : (es.map (fun e => e * costCap / es.sum)).sum * es.sum ≤ costCap * es.sum := by
        rw [Nat.mul_comm costCap]; exact key
      exact Nat.le_of_mul_le_mul_right this hT
    exact ⟨Nat.le_trans hle (Nat.le_max_right _ _), fun _ => hle⟩

/-- Source: Portaria 188/2016 [decreto] art. 11 n.º 1, 2 e 4 (vigor 2023-07-29). Non-repayable grant: the annex II
level (`level11`, milli-percent; annex II is not in the DB text) applied to the capped eligible cost, in units of
10⁻⁵ cent. -/
def support11 (level11 eligible : Nat) : Nat := min eligible costCap * level11

/-- Source: Portaria 188/2016 [decreto] art. 18 n.º 1, 2 e 4 (vigor 2018-03-30). Non-repayable grant of 75 % of the
capped eligible cost, in units of 10⁻⁵ cent. -/
def support18 (eligible : Nat) : Nat := min eligible costCap * 75000

/-- Source: Portaria 188/2016 [decreto] art. 11 n.º 3 (vigor 2023-07-29). At most two applications per hunting zone
(alone or in a partnership) in the programming period. -/
def applicationAllowed11 (previousForZone : Nat) : Bool := decide (previousForZone < 2)

/-- Source: Portaria 188/2016 [decreto] art. 18 n.º 3 (vigor 2018-03-30). One application per beneficiary for the
period of PDR 2020. -/
def applicationAllowed18 (previousByBeneficiary : Nat) : Bool := decide (previousByBeneficiary = 0)

/-- Source: Portaria 188/2016 [decreto] art. 11 n.º 6 (vigor 2023-07-29). Cumulation with other de minimis aid under
Reg. (UE) 1407/2013 is allowed if the total over three consecutive fiscal years does not exceed 200 000 € per
beneficiary (cents). Art. 18 n.º 6 (vigor 2018-03-30) sets the same ceiling. -/
def deMinimisCeiling : Nat := 20000000
def deMinimisOk (priorThreeYears thisAid : Nat) : Bool :=
  decide (priorThreeYears + thisAid ≤ deMinimisCeiling)

/-- Cap. III support is at most 56 250 € (in units of 10⁻⁵ cent: 5 625 000 cents × 100 000). -/
theorem support18_max (e : Nat) : support18 e ≤ 5625000 * 100000 ∧ support18 costCap = 5625000 * 100000 := by
  unfold support18 costCap
  constructor
  · have : min e 7500000 ≤ 7500000 := Nat.min_le_right _ _
    omega
  · decide

/-- With no prior de minimis aid, the Cap. III grant alone always respects the ceiling. -/
theorem support18_alone_within_deminimis (e : Nat) : deMinimisOk 0 (support18 e / 100000) = true := by
  have h := (support18_max e).1
  unfold deMinimisOk deMinimisCeiling
  simp only [decide_eq_true_eq]
  omega

/-- The ceiling binds for the maximal Cap. III grant exactly when prior aid exceeds 143 750 €. -/
theorem deminimis_can_bind_18 (p : Nat) :
    deMinimisOk p (support18 costCap / 100000) = false ↔ 14375000 < p := by
  unfold deMinimisOk deMinimisCeiling support18 costCap
  simp only [decide_eq_false_iff_not]
  omega

/-! ## Article 21 — analysis and decision -/

/-- Source: Portaria 188/2016 [decreto] art. 21 n.º 3 (vigor 2018-03-30). The opinion is issued within 45 business
days of the application deadline. -/
def opinionDeadline (C : Cal) (applicationDeadline : Nat) : Nat := addC C.biz applicationDeadline 45

/-- Source: Portaria 188/2016 [decreto] art. 21 n.º 6 (vigor 2018-03-30). Decision within 60 business days of the
application deadline; communication within 5 business days of its issue. -/
def decisionDeadline (C : Cal) (applicationDeadline : Nat) : Nat := addC C.biz applicationDeadline 60
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

/-- Source: Portaria 188/2016 [decreto] art. 21 n.º 2 (vigor 2018-03-30). Failure to deliver requested documents or
to reply is a ground for not approving the application (a power: `refuse` is the managing authority's choice). -/
def mayRefuseForMissingDocs (requested delivered : Bool) : Bool := requested && !delivered

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict _ _ (by decide)

/-- A decision taken in time is communicated at the latest 65 business days after the application deadline. -/
theorem comm_within_65 (C : Cal) (s d : Nat) (h : d ≤ decisionDeadline C s) :
    communicationDeadline C d ≤ addC C.biz s 65 := by
  unfold communicationDeadline decisionDeadline at *
  rw [show 65 = 60 + 5 from rfl, addC_add]
  exact addC_mono_s _ h 5

/-! ## Article 23 — acceptance term -/

/-- Source: Portaria 188/2016 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance
term is submitted within 30 business days (of the notification of the decision), save a justified reason not
attributable to the beneficiary and accepted by the managing authority. -/
def approvalLapses (C : Cal) (notified : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submitted with
    | some s => decide (addC C.biz notified 30 < s)
    | none => true

/-! ## Article 24 — execution periods -/

/-- Source: Portaria 188/2016 [decreto] art. 24 n.º 1 e 2 (vigor 1900-01-01). Start within 6 months of the
authenticated submission of the acceptance term, unless extended by the gestor (`extendedTo`). -/
def startDeadline (acceptance : Date) (extendedTo : Option Date) : Date :=
  extendedTo.getD (addMonths acceptance 6)

/-- Source: Portaria 188/2016 [decreto] art. 24 n.º 1 e 2 (vigor 1900-01-01). Conclusion within 24 months, unless
extended by the gestor. -/
def conclusionDeadline (acceptance : Date) (extendedTo : Option Date) : Date :=
  extendedTo.getD (addMonths acceptance 24)

private theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

private theorem key_24_lt_60 (a : Date) : (addMonths a 24).key < (addMonths a 60).key := by
  simp only [addMonths, Date.key]
  have h1 := Nat.min_le_right a.d (Date.daysInMonth (a.y + (a.m - 1 + 24) / 12) ((a.m - 1 + 24) % 12 + 1))
  have h2 := dim_le (a.y + (a.m - 1 + 24) / 12) ((a.m - 1 + 24) % 12 + 1)
  omega

/-- If the operation concludes within the original 24 months, the lock of 10/17 g)–h) ends exactly five years after
acceptance: the "conclusion beyond five years" branch needs an extension under art. 24 n.º 2. -/
theorem lock_end_is_five_years_unless_extended (a c : Date) (h : c ≤ conclusionDeadline a none) :
    lockEnd a c = addMonths a 60 := by
  unfold lockEnd
  have hk := key_24_lt_60 a
  have hc : c.key ≤ (addMonths a 24).key := h
  have : ¬ (addMonths a 60 < c) := by
    show ¬ ((addMonths a 60).key < c.key); omega
  simp [this]

/-- With an extended conclusion beyond five years, the lock follows the conclusion. -/
theorem lock_extends_with_late_conclusion :
    lockEnd ⟨2017, 3, 1⟩ ⟨2022, 6, 30⟩ = ⟨2022, 6, 30⟩ := by decide

/-! ## Article 25 — payment requests -/

/-- Source: Portaria 188/2016 [decreto] art. 25 n.º 3 (vigor 2025-05-27). Only expenses paid by bank transfer,
direct debit or cheque, shown by a bank statement, are accepted. -/
inductive PaymentMethod | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr
def expenseAccepted (m : PaymentMethod) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 188/2016 [decreto] art. 25 n.º 4 (vigor 2025-05-27). An advance may be requested up to 20 % of
the approved public expenditure, against a guarantee to IFAP of 100 % of the advance (cents). -/
def advanceOk (approvedPublic advance guarantee : Nat) : Bool :=
  decide (advance * 100 ≤ approvedPublic * 20) && decide (advance ≤ guarantee)

theorem advance_guarantee (p a g : Nat) (h : advanceOk p a g = true) : a * 5 ≤ p ∧ a ≤ g := by
  simp [advanceOk] at h; omega

/-- Source: Portaria 188/2016 [decreto] art. 25 n.º 5 (vigor 2025-05-27). Up to five payment requests per approved
application, not counting the advance. -/
def requestCountOk (reqs : List PaymentRequest) : Bool :=
  decide ((reqs.filter (fun r => !r.advance)).length ≤ 5) && decide ((reqs.filter (·.advance)).length ≤ 1)

/-- Source: Portaria 188/2016 [decreto] art. 25 n.º 6 e 7 (vigor 2025-05-27). The last payment request must be
submitted within 90 days of conclusion of the operation (continuous days), unless IFAP extends the period;
otherwise it is refused. Days are `Date.toDays` numbers. -/
def lastRequestDeadline (conclusion : Nat) (extendedTo : Option Nat) : Nat := extendedTo.getD (conclusion + 90)
def lastRequestRefused (conclusion submitted : Nat) (extendedTo : Option Nat) : Bool :=
  decide (lastRequestDeadline conclusion extendedTo < submitted)

/-! ## Article 29 — reductions and exclusions -/

/-- Grounds of art. 29 n.ºs 3, 4, 5 and 7. -/
inductive Ground
  | ineligible          -- n.º 3
  | falseInformation    -- n.º 4
  | selectionCriterion  -- n.º 5 (at the last payment request)
  | lateStart           -- n.º 7
  deriving DecidableEq, Repr

inductive Consequence
  | none
  | repayAll            -- devolução da totalidade dos apoios recebidos
  | excludeAndRepayAll  -- exclusão / anulação administrativa e devolução
  | reduce25            -- redução dos pagamentos em 25 %, incluindo a majoração
  | revoke              -- revogação do apoio
  deriving DecidableEq, Repr

/-- Source: Portaria 188/2016 [decreto] art. 29 n.º 3, 4, 5 e 7 (vigor 2018-11-27). Consequence of each ground:
n.ºs 4 and 5 are mandatory ("determina"); n.ºs 3 and 7 only make the consequence possible ("suscetível de
determinar"), so they depend on the authority's decision `exercised`. -/
def consequence (g : Ground) (exercised : Bool) : Consequence :=
  match g with
  | .falseInformation => .excludeAndRepayAll
  | .selectionCriterion => .reduce25
  | .ineligible => if exercised then .repayAll else .none
  | .lateStart => if exercised then .revoke else .none

/-- Source: Portaria 188/2016 [decreto] art. 29 n.º 5 (vigor 2018-11-27). Payments (made or due, including any
bonus) after the 25 % reduction, in units of 10⁻⁵ cent. -/
def afterReduction25 (payments : Nat) : Nat := payments * (100000 - 25000)

theorem reduction_25 (p : Nat) : afterReduction25 p * 4 = p * 100000 * 3 := by
  unfold afterReduction25; omega

/-- Source: Portaria 188/2016 [decreto] art. 29 n.º 7 (vigor 2018-11-27). Revocation is possible when the start of
execution is not proved by the (possibly extended) deadline of 10/17 m) and n.º 2. -/
def revocationPossible (deadline : Date) (reqs : List PaymentRequest) : Bool := !startProven deadline reqs

end Law.Acts.Portaria_188_2016.P007
