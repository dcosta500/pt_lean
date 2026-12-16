import Law.Common

/-!
# Lei n.º 110/91 (Estatuto da APMD / OMD, médicos dentistas), batch 014

## Formalized (ctx `anexo`)
arts. 87, 88, 90, 92, 96, 98.

## Modelling choices and readings
* Day periods (arts. 87, 88 n.º 2, 92 n.º 3, 96 n.º 1) are counted on an abstract day index (`Nat`), continuously,
  from the triggering event: the statute does not say whether they are working days, and that is not decided here.
  A period of `k` days starting at day `t` is met by an act done on a day `≤ t + k`.
* Art. 87: the 30 days run from receipt of the defesa, or from receipt of the alegações "quando a elas haja lugar";
  the trigger is chosen by a `Option` input (the alegações day when there are alegações). Whether the report ends
  with the relator's own parecer is left to him ("se ele assim o entender") and is a free `Bool`, not decided.
* Art. 88: votes are counted among the members of the conselho deontológico e de disciplina other than the relator
  (n.º 4: no deliberative power); the relator's vote counts only on a tie (voto de qualidade). The composition of the
  council is not in the batch, so the number of voters is an input. N.º 2 "levado a vista, por cinco dias, a quem o
  requerer" does not say whether several requesters have the vista in turn or together: both readings are given
  (`vistaEndSuccessive`, `vistaEndJoint`) and `vista_readings_differ` shows they differ as soon as two members ask.
* Art. 88 combined with art. 93 n.º 2 (read from the DB, outside the batch): expulsion needs unanimity; with the
  relator excluded from the vote, `expulsion_never_by_casting_vote` shows the casting vote can never carry an
  expulsion. Not a finding, just a consequence worth recording.
* Art. 90: "no prazo de um ano a contar do termo da instrução" is the same calendar day of the following year,
  compared by `Date` order (a 29 February start thus ends, in effect, on 28 February).
* Art. 92: penalties are an ordered enumeration (a)–e)). Suspension is measured in months (≤ 60, "cinco anos").
  Multa bounds: 3 and 20 times the annual quota "à data do acórdão" (an input in cents). The 15-day payment period
  has no stated starting point; it is an input day (`payStart`).
* Art. 96: n.º 1 notification is due when quotas are owed "relativas ao período de um ano" (read: at least 12 months
  of quotas in arrears) or another regulatory debt is overdue "há mais de seis meses" (strictly more than 6 months).
  Execution may be instituted only if the debt is not paid within 30 days of notification. N.º 3 extends the same
  notification to an unpaid disciplinary multa; combined with art. 92 n.º 3, `multa_execution_earliest` gives the
  earliest day execution may start.
* Art. 98: the reserve fund receives 20 % of the annual balance; a negative or zero balance yields nothing (the text
  takes a share of a "saldo", read as a positive surplus). Amounts in `scaled` units (cents × milli-percent).
* Note (not a finding): art. 98 n.º 2 still names the "APMD" while arts. 89 and 95 (same consolidated text) speak of
  the "OMD"; a name not updated in the consolidation, harmless.

## Findings
None.

## Left out
Art. 87: content of the report. Art. 88 n.º 1: signing of the acórdão (formal). Art. 96 n.º 2 and n.º 3 second part:
what counts as executive title (recorded as a `Bool` only, no computation). Art. 98 n.º 1 "representado em dinheiro,
depositado" (form of holding).
-/

namespace Law.Acts.Lei_110_1991.P014

open Law

/-! ## Art. 87.º — Relatório -/

/-- Source: Lei 110/1991 [anexo] art. 87 (vigor 1999-01-09). Start of the relator's period: receipt of the alegações when
there are alegações, otherwise receipt of the defesa. -/
def reportStart (defesaReceived : Nat) (alegacoesReceived : Option Nat) : Nat :=
  match alegacoesReceived with
  | some a => a
  | none => defesaReceived

/-- Source: Lei 110/1991 [anexo] art. 87 (vigor 1999-01-09). The report on all the evidence is on time if done within 30
days of `reportStart`. -/
def reportOnTime (defesaReceived : Nat) (alegacoesReceived : Option Nat) (reportDay : Nat) : Bool :=
  reportDay ≤ reportStart defesaReceived alegacoesReceived + 30

/-! ## Art. 88.º — Acórdão -/

/-- Source: Lei 110/1991 [anexo] art. 88 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Next step of the judgment: vote if every
member considers himself ready, otherwise the case goes to vista and comes back to session. -/
inductive JudgmentStep
  | vote
  | vistaThenSession
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 88 n.º 1 n.º 2 (vigor 1900-01-01). Vote only if all members are habilitados. -/
def judgmentStep (allReady : Bool) : JudgmentStep :=
  if allReady then .vote else .vistaThenSession

/-- Source: Lei 110/1991 [anexo] art. 88 n.º 2 n.º 3 (vigor 1900-01-01). Reading A: each of the `n` requesters has the
case for five days in turn; the case returns to session at the end. -/
def vistaEndSuccessive (start n : Nat) : Nat := start + 5 * n

/-- Source: Lei 110/1991 [anexo] art. 88 n.º 2 n.º 3 (vigor 1900-01-01). Reading B: one five-day vista shared by all
requesters. -/
def vistaEndJoint (start : Nat) : Nat := start + 5

theorem vista_readings_differ (start n : Nat) (h : 2 ≤ n) :
    vistaEndJoint start < vistaEndSuccessive start n := by
  unfold vistaEndJoint vistaEndSuccessive; omega

theorem vista_readings_agree_single (start : Nat) :
    vistaEndJoint start = vistaEndSuccessive start 1 := rfl

/-- Source: Lei 110/1991 [anexo] art. 88 n.º 4 (vigor 1900-01-01). Outcome of the deliberation: `forV`/`against` are the
votes of the members other than the relator; the relator's vote decides only a tie. `true` = the proposal carries. -/
def deliberation (forV against : Nat) (relatorFor : Bool) : Bool :=
  if forV = against then relatorFor else decide (forV > against)

/-- The relator's vote matters exactly on a tie. -/
theorem relator_matters_iff_tie (forV against : Nat) :
    deliberation forV against true ≠ deliberation forV against false ↔ forV = against := by
  unfold deliberation
  by_cases h : forV = against <;> simp [h]

/-- With an odd number of voting members (relator excluded) and everyone voting, the casting vote is never used. -/
theorem odd_voters_no_casting (forV against : Nat) (h : (forV + against) % 2 = 1) (b : Bool) :
    deliberation forV against b = decide (forV > against) := by
  unfold deliberation
  have : forV ≠ against := by omega
  simp [this]

/-- Source: Lei 110/1991 [anexo] art. 93 n.º 2 (vigor 1999-01-09). Expulsion only for an infraction that gravely affects
professional dignity and prestige, by unanimous decision (here: of the voting members, relator excluded per art. 88
n.º 4). -/
def expulsionAllowed (graveInfraction : Bool) (forV against : Nat) : Bool :=
  graveInfraction && against == 0 && forV > 0

/-- The relator's casting vote can never carry an expulsion: a tie with at least one voter is not unanimous. -/
theorem expulsion_never_by_casting_vote (g : Bool) (forV against : Nat) (htie : forV = against) :
    expulsionAllowed g forV against = false := by
  unfold expulsionAllowed
  cases g <;> simp <;> omega

/-! ## Art. 90.º — Prazo para julgamento -/

/-- Source: Lei 110/1991 [anexo] art. 90 (vigor 1900-01-01). The case must be presented for judgment within one year of
the end of the instrução (same calendar day of the following year, inclusive). -/
def judgmentDeadline (endInstrucao : Date) : Date :=
  ⟨endInstrucao.y + 1, endInstrucao.m, endInstrucao.d⟩

/-- Source: Lei 110/1991 [anexo] art. 90 (vigor 1900-01-01). Presentation on time. -/
def judgmentOnTime (endInstrucao presented : Date) : Bool :=
  decide (presented ≤ judgmentDeadline endInstrucao)

theorem judgment_same_day_on_time (t : Date) : judgmentOnTime t t = true := by
  unfold judgmentOnTime judgmentDeadline
  simp only [decide_eq_true_eq]
  show t.key ≤ (Date.key ⟨t.y + 1, t.m, t.d⟩)
  unfold Date.key; simp only; omega

/-! ## Art. 92.º — Penas disciplinares -/

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 1 (vigor 2003-09-06). The disciplinary penalties, in the order listed. -/
inductive Penalty
  | advertencia
  | censura
  | multa
  | suspensao (months : Nat)
  | expulsao
  deriving DecidableEq, Repr

/-- Rank in the list of art. 92 n.º 1 (a) = 1 … e) = 5). -/
def Penalty.rank : Penalty → Nat
  | .advertencia => 1
  | .censura => 2
  | .multa => 3
  | .suspensao _ => 4
  | .expulsao => 5

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 2 (vigor 2003-09-06). Suspension cannot exceed five years (60 months);
the other penalties have no duration. -/
def penaltyValid : Penalty → Bool
  | .suspensao m => m ≤ 60
  | _ => true

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 3 (vigor 2003-09-06). Minimum multa: 3 × annual quota at the date of the
acórdão. -/
def multaMin (annualQuota : Cents) : Cents := 3 * annualQuota

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 3 (vigor 2003-09-06). Maximum multa: 20 × annual quota at the date of the
acórdão. -/
def multaMax (annualQuota : Cents) : Cents := 20 * annualQuota

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 3 (vigor 2003-09-06). A multa amount within the legal frame. -/
def multaInFrame (annualQuota amount : Cents) : Bool :=
  decide (multaMin annualQuota ≤ amount ∧ amount ≤ multaMax annualQuota)

/-- Source: Lei 110/1991 [anexo] art. 92 n.º 3 (vigor 2003-09-06). Multa paid within 15 days of `payStart`. -/
def multaPaidOnTime (payStart payDay : Nat) : Bool := payDay ≤ payStart + 15

/-- The frame is non-empty exactly when the annual quota is non-negative. -/
theorem multa_frame_nonempty_iff (q : Cents) : (∃ a, multaInFrame q a = true) ↔ 0 ≤ q := by
  unfold multaInFrame multaMin multaMax
  constructor
  · rintro ⟨a, h⟩
    simp only [decide_eq_true_eq] at h
    unfold Cents at *; omega
  · intro h
    exact ⟨3 * q, by simp only [decide_eq_true_eq]; unfold Cents at *; omega⟩

/-- With a zero quota (e.g. a member exempt from quotas) the only admissible multa is zero. -/
theorem multa_zero_quota (a : Cents) : multaInFrame 0 a = true ↔ a = 0 := by
  unfold multaInFrame multaMin multaMax
  simp only [decide_eq_true_eq]; unfold Cents at *; omega

/-- The frame scales with the quota: a higher quota raises both bounds. -/
theorem multa_bounds_monotone (q q' : Cents) (h : q ≤ q') :
    multaMin q ≤ multaMin q' ∧ multaMax q ≤ multaMax q' := by
  unfold multaMin multaMax; unfold Cents at *; omega

/-! ## Art. 96.º — Títulos executivos -/

/-- Source: Lei 110/1991 [anexo] art. 96 n.º 1 (vigor 2003-09-06). The treasurer must notify when a year of quotas is
owed or another regulatory debt has been overdue for more than six months. -/
def mustNotify (monthsQuotaArrears otherDebtOverdueMonths : Nat) : Bool :=
  12 ≤ monthsQuotaArrears || 6 < otherDebtOverdueMonths

/-- Source: Lei 110/1991 [anexo] art. 96 n.º 1 n.º 3 (vigor 2003-09-06). Execution may be instituted after notification
(for quotas/debts under n.º 1, or an unpaid disciplinary multa under n.º 3) if the debt is not paid within 30 days. -/
def executionAllowed (notified : Bool) (notifiedDay : Nat) (paidDay : Option Nat) (today : Nat) : Bool :=
  notified && notifiedDay + 30 < today &&
    match paidDay with
    | some p => decide (notifiedDay + 30 < p)
    | none => true

/-- Source: Lei 110/1991 [anexo] art. 96 n.º 2 n.º 3 (vigor 2003-09-06). Executive title: the receipts of the quotas or
debts (n.º 2) or, for a multa, the certificate of the president of the conselho deontológico e de disciplina (n.º 3). -/
def hasExecutiveTitle (isMulta receipts presidentCertificate : Bool) : Bool :=
  if isMulta then presidentCertificate else receipts

/-- Six months overdue exactly does not trigger notification for other debts ("há mais de seis meses"). -/
theorem six_months_not_enough : mustNotify 0 6 = false := rfl

/-- Arts. 92 n.º 3 + 96 n.º 3: the notification for an unpaid multa can only come after the 15-day payment period, so
execution starts no earlier than day `payStart + 15 + 30 + 2`. -/
theorem multa_execution_earliest (payStart notifiedDay today : Nat) (paid : Option Nat)
    (hunpaid : notifiedDay > payStart + 15)
    (h : executionAllowed true notifiedDay paid today = true) :
    payStart + 47 ≤ today := by
  unfold executionAllowed at h
  simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Payment within the 30 days always bars execution. -/
theorem paid_in_time_bars_execution (n p today : Nat) (hp : p ≤ n + 30) :
    executionAllowed true n (some p) today = false := by
  unfold executionAllowed
  simp only [Bool.true_and, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; omega

/-! ## Art. 98.º — Fundo de reserva -/

/-- Source: Lei 110/1991 [anexo] art. 98 n.º 1 (vigor 2003-09-06). Reserve-fund rate: 20 % (milli-percent). -/
def reserveRate : Rate := 20000

/-- Source: Lei 110/1991 [anexo] art. 98 n.º 1 (vigor 2003-09-06). Allocation to the reserve fund from the annual
balance of the accounts (in `scaled` units); nothing when the balance is not positive. -/
def reserveAllocation (annualBalance : Cents) : Int :=
  if annualBalance ≤ 0 then 0 else scaled annualBalance reserveRate

/-- Source: Lei 110/1991 [anexo] art. 98 n.º 2 (vigor 2003-09-06). The fund may only meet extraordinary expenses. -/
def reserveUseAllowed (extraordinaryExpense : Bool) : Bool := extraordinaryExpense

theorem reserve_nonneg (b : Cents) : 0 ≤ reserveAllocation b := by
  unfold reserveAllocation scaled reserveRate
  split <;> unfold Cents at * <;> omega

/-- The allocation never exceeds the balance itself (in `scaled` units, 100 % = 100 000). -/
theorem reserve_le_balance (b : Cents) (h : 0 < b) : reserveAllocation b ≤ b * 100000 := by
  unfold reserveAllocation scaled reserveRate
  split <;> unfold Cents at * <;> omega

theorem reserve_monotone (b b' : Cents) (h : b ≤ b') : reserveAllocation b ≤ reserveAllocation b' := by
  unfold reserveAllocation scaled reserveRate
  split <;> split <;> unfold Cents at * <;> omega

end Law.Acts.Lei_110_1991.P014
