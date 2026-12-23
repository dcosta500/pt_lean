import Law.Common
import Law.Prazos.Counting

/-!
# Lei 74/2013 (Tribunal Arbitral do Desporto, anexo) — arts. 58, 59, 68, 77

## Articles formalized
* art. 58 — deadline for the final arbitral decision (15 days from the close of the debate, unless the parties
  agree otherwise, extendable by the TAD president), casting vote of the presiding arbitrator, the "urgent"
  mode in which the operative part is communicated first (effects run from that communication, the appeal period
  from the communication of the reasoning).
* art. 59 — appeal to the câmara de recurso: admissibility conditions (10 days, with allegation and an express
  waiver by both parties), and the chain of 3/3/3/10/15-day steps.
* art. 68 — appointment of the mediator (15 days for agreement, otherwise designation by the TAD president).
* art. 77 — arbitration fee: 95 % when every pleading is filed electronically, 10 days to pay the final account.

## Modelling choices and readings
* General rule, [anexo] art. 39:
  - n.º 1: «Todos os prazos fixados nesta lei são contínuos, não se suspendendo aos sábados,
    domingos e feriados, nem em férias judiciais»;
  - n.º 2: «A contagem do prazo inicia-se no dia útil seguinte àquele em que se considere recebida a
    citação ou a notificação», so that working day is day 1 (`fimAposNotificacao`);
  - n.º 4: an end on a day on which the court is closed moves to the first day on which it is open.
* 59 n.ºs 1 and 4, 68 n.º 2 and 77 n.º 5 run from a notification or communication. 58 n.º 1 and 59
  n.º 5 run from another event (the close of the debate, the allegations joined to the file, the end
  of a period), to which n.º 2 does not apply: they start on the next day (`fimAposFacto`).
* Days are `Nat` day numbers. `C.opn` stands for the days on which the TAD is open. The constants of
  59 (3, 10 and 15 days) are running days.
* Art. 58 n.º 1 "salvo prazo diferente acordado pelas partes" is an `Option Nat`; the n.º 3 extension is a
  number of extra days granted (0 if none). Whether the "prazo limite estabelecido no n.º 1" of n.º 4 includes an
  agreed term or an n.º 3 extension is not said; `reasoningDeadline` takes the effective n.º 1 term (agreed or
  15 days) plus any extension, and the narrower reading (bare 15 days) is `reasoningDeadlineStrict`.
* Art. 58 n.º 2: the size of the colégio is not stated here; votes are a list of `Bool` (true = in favour) with the
  president's vote counted separately, and the president decides ties.
* Art. 59 n.º 1: the starting event of the 10-day period is not stated in the article; it is an input day
  (`startDay`). Art. 58 n.º 4 says that, in the urgent mode, the period for "eventual recurso" only starts at the
  communication of the reasoning; `appealPeriodStart` encodes that.
* Art. 77 n.º 2: fee in cents, 95 % computed exactly in units of 1/100 cent (no rounding stated).

## Notes (not findings)
* Art. 77 n.º 5 reads "no prazo no prazo de 10 dias" — a duplicated word, no effect on the rule.
* Art. 77 n.º 1 (value of the cause per the CPTA), n.º 3 (who pays, by bank transfer), n.º 4 (final costs fixed in
  the award), n.º 6 (party costs paid directly by the losing party) and art. 68 n.º 3 (mediator's independence
  declaration) are procedural duties without a computable condition; they are recorded as `Bool` inputs only where
  they condition something.

## Findings
None.

## Left out
Art. 77 n.ºs 1, 4 and 6 (see the notes).
-/

namespace Law.Acts.Lei_74_2013.P014

open Law
open Law.Prazos (Cal addC pt roll roll_mono)

/-! ## Art. 39 — counting of periods -/

/-- Source: Lei 74/2013 [anexo] art. 39 n.ºs 1, 2 and 4 (vigor 1900-01-01). Last day of a period of
`dias` days that runs from a citation or notification received on day `recebida`. -/
def fimAposNotificacao (C : Cal) (recebida dias : Nat) : Nat :=
  roll C.opn (addC C.biz recebida 1 + (dias - 1))

/-- Source: Lei 74/2013 [anexo] art. 39 n.ºs 1 and 4 (vigor 1900-01-01). Last day of a period of
`dias` days that runs from another event. -/
def fimAposFacto (C : Cal) (facto dias : Nat) : Nat := roll C.opn (facto + dias)

/-! ## Art. 58 — decision deadline, casting vote, urgent mode -/

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Default term for the final decision: 15 days
from the close of the debate. -/
def defaultDecisionDays : Nat := 15

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Effective term: the one agreed by the parties
if any, otherwise 15 days. -/
def decisionTerm (agreed : Option Nat) : Nat := agreed.getD defaultDecisionDays

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 3 (vigor 1900-01-01). The TAD president may extend the n.º 1 term,
only on a reasoned request of the colégio and after hearing the parties; otherwise the extension is void. -/
def extensionGranted (reasonedRequestByColegio partiesHeard : Bool) (extraDays : Nat) : Nat :=
  if reasonedRequestByColegio && partiesHeard then extraDays else 0

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 1 and art. 39 (vigor 1900-01-01). Last day for the final
decision, counted from the close of the debate (with any n.º 3 extension). -/
def decisionDeadline (C : Cal) (debateClosed : Nat) (agreed : Option Nat) (extension : Nat) : Nat :=
  fimAposFacto C debateClosed (decisionTerm agreed + extension)

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Outcome of a vote: majority of all arbitrators;
on a tie the presiding arbitrator's vote decides (voto de qualidade). -/
def colegioDecides (presidentVote : Bool) (others : List Bool) : Bool :=
  let yes := (others.filter id).length + (if presidentVote then 1 else 0)
  let no := (others.filter (! ·)).length + (if presidentVote then 0 else 1)
  if yes > no then true else if no > yes then false else presidentVote

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 and art. 39 (vigor 1900-01-01). In the urgent mode the
reasoning must be communicated by the n.º 1 deadline (broad reading: effective term plus any
extension). -/
def reasoningDeadline (C : Cal) (debateClosed : Nat) (agreed : Option Nat) (extension : Nat) :
    Nat :=
  decisionDeadline C debateClosed agreed extension

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 and art. 39 (vigor 1900-01-01). Narrow reading: the
bare 15-day term of n.º 1. -/
def reasoningDeadlineStrict (C : Cal) (debateClosed : Nat) : Nat :=
  fimAposFacto C debateClosed defaultDecisionDays

/-- Communication days of an arbitral decision. In the urgent mode the operative part (`dispositiveDay`) is
communicated before the reasoning (`reasoningDay`); otherwise both are the same day. -/
structure Communication where
  urgent : Bool
  dispositiveDay : Nat
  reasoningDay : Nat

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 (vigor 1900-01-01). The urgent mode requires special urgency and
can only be used after the debate is closed. -/
def urgentModeAllowed (specialUrgency : Bool) (debateClosed dispositiveDay : Nat) : Bool :=
  specialUrgency && decide (debateClosed ≤ dispositiveDay)

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 (vigor 1900-01-01). The decision produces effects from the
communication to the parties (of the operative part, in the urgent mode). -/
def effectsStart (c : Communication) : Nat := if c.urgent then c.dispositiveDay else c.reasoningDay

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 (vigor 1900-01-01). The period for any appeal or challenge only
starts at the communication of the reasoning. -/
def appealPeriodStart (c : Communication) : Nat := c.reasoningDay

/-- Source: Lei 74/2013 [anexo] art. 58 n.º 4 (vigor 1900-01-01). The urgent mode is compliant when the operative
part precedes (or coincides with) the reasoning and the reasoning meets its deadline. -/
def urgentCompliant (c : Communication) (deadline : Nat) : Bool :=
  decide (c.dispositiveDay ≤ c.reasoningDay) && decide (c.reasoningDay ≤ deadline)

/-- The agreed term overrides the default in both directions (shorter or longer). -/
theorem decisionTerm_agreed (k : Nat) : decisionTerm (some k) = k := rfl

/-- Without the colégio's reasoned request and the hearing of the parties, no extension is possible. -/
theorem no_extension_without_conditions (a b : Bool) (k : Nat) (h : ¬ (a = true ∧ b = true)) :
    extensionGranted a b k = 0 := by
  cases a <;> cases b <;> simp_all [extensionGranted]

/-- The president is never outvoted on a tie, and a unanimous colégio decides as voted. -/
theorem president_breaks_tie (p : Bool) :
    colegioDecides p [true, false] = p ∧ colegioDecides p [] = p := by
  cases p <;> decide

/-- Two arbitrators agreeing against the president win (the casting vote only operates on ties). -/
theorem casting_vote_only_on_tie : colegioDecides true [false, false] = false := by decide

/-- In a compliant urgent decision, the appeal period never starts before the decision produces effects:
there is a window `[effects, appeal start)` where the decision binds but the appeal clock has not run. -/
theorem urgent_effects_before_appeal (c : Communication) (d : Nat) (h : urgentCompliant c d = true) :
    effectsStart c ≤ appealPeriodStart c := by
  simp [urgentCompliant, effectsStart, appealPeriodStart] at *
  split <;> omega

/-- The two readings of n.º 4 coincide when the agreed term and the extension add up to 15 days. -/
theorem reasoning_readings_agree (C : Cal) (t e : Nat) (agreed : Option Nat)
    (h : decisionTerm agreed + e = 15) :
    reasoningDeadline C t agreed e = reasoningDeadlineStrict C t := by
  simp only [reasoningDeadline, reasoningDeadlineStrict, decisionDeadline, defaultDecisionDays, h]

/-- They can also coincide with another term: after a debate closed on Saturday 7 March 2026, 14
days end on a Saturday and 15 on a Sunday, and both move to Monday 23 (art. 39 n.º 4). -/
example : reasoningDeadline pt (Date.toDays ⟨2026, 3, 7⟩) (some 14) 0 = Date.toDays ⟨2026, 3, 23⟩ ∧
    reasoningDeadlineStrict pt (Date.toDays ⟨2026, 3, 7⟩) = Date.toDays ⟨2026, 3, 23⟩ := by
  decide +kernel

/-! ## Art. 59 — appeal to the câmara de recurso -/

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Term to lodge the appeal: 10 days. -/
def appealLodgeDays : Nat := 10

/-- An appeal to the câmara de recurso as lodged. -/
structure Appeal where
  startDay : Nat
  filedDay : Nat
  withAllegation : Bool
  waiverByAppellant : Bool
  waiverByRespondent : Bool

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 1 and art. 39 (vigor 1900-01-01). The appeal is regular
when lodged within 10 days of the notification received on `startDay`,
with the allegation and the express waiver of both parties of an appeal from the decision to be given. -/
def appealRegular (C : Cal) (a : Appeal) : Bool :=
  decide (a.startDay ≤ a.filedDay) &&
  decide (a.filedDay ≤ fimAposNotificacao C a.startDay appealLodgeDays) &&
  a.withAllegation && a.waiverByAppellant && a.waiverByRespondent

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 2 (vigor 1900-01-01). The TAD president rules on admissibility,
continuation and effect within 3 days of receipt. -/
def presidentRulingDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Complaint against non-admission, non-continuation
or the effect fixed: 3 days to lodge, 3 days for the conference of three judges to decide. -/
def complaintDays : Nat := 3
/-- Source: Lei 74/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Conference of three judges drawn by lot decides the complaint in 3 days. -/
def conferenceDays : Nat := 3
/-- Source: Lei 74/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). The conference has three judges of the câmara de recurso. -/
def conferenceSize : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). A complaint lies against a ruling that does not
admit, does not let the appeal proceed, or fixes its effect (so also against an admission, as to the effect). -/
def complaintAvailable (admitted proceeds effectFixed : Bool) : Bool :=
  !admitted || !proceeds || effectFixed

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Rapporteur designated by lot within 3 days;
he must not have sat on the n.º 3 conference. Respondents then have 10 days to answer. -/
def rapporteurDays : Nat := 3
/-- Source: Lei 74/2013 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Respondents' term to file their allegations. -/
def respondentDays : Nat := 10
/-- Source: Lei 74/2013 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Eligibility of a judge as rapporteur. -/
def rapporteurEligible (judge : Nat) (conference : List Nat) : Bool := !(conference.contains judge)

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 5 and art. 39 (vigor 1900-01-01). The appeal is decided
within 15 days of the respondents' allegations or of the end of their 10-day term, whichever comes
first. -/
def appealDecisionDeadline (C : Cal) (notifiedDay : Nat) (answerFiled : Option Nat) : Nat :=
  let trigger := match answerFiled with
    | some d => min d (fimAposNotificacao C notifiedDay respondentDays)
    | none => fimAposNotificacao C notifiedDay respondentDays
  fimAposFacto C trigger 15

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Sum of the terms of the
uncontested chain from receipt to decision: 3 (ruling) + 3 (rapporteur) + 10 (answers) + 15
(decision). In running days; the notifications and the transfers of art. 39 n.ºs 2 and 4 may add
others. -/
def maxChainNoComplaint : Nat := presidentRulingDays + rapporteurDays + respondentDays + 15

/-- Source: Lei 74/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). The same sum with a complaint on
the effect. -/
def maxChainWithComplaint : Nat := maxChainNoComplaint + complaintDays + conferenceDays

/-- Missing either party's waiver makes the appeal irregular, whatever the timing. -/
theorem waiver_of_both_required (C : Cal) (a : Appeal)
    (h : a.waiverByRespondent = false ∨ a.waiverByAppellant = false) :
    appealRegular C a = false := by
  rcases h with h | h <;> simp [appealRegular, h]

theorem late_appeal (C : Cal) (a : Appeal)
    (h : fimAposNotificacao C a.startDay 10 < a.filedDay) : appealRegular C a = false := by
  have h' : ¬ a.filedDay ≤ fimAposNotificacao C a.startDay 10 := by omega
  simp [appealRegular, appealLodgeDays, h']

/-- After a notification received on Friday 6 March 2026 the first day is Monday 9, and the appeal
is in time until Wednesday 18, the twelfth day after the notification. -/
example : fimAposNotificacao pt (Date.toDays ⟨2026, 3, 6⟩) 10 = Date.toDays ⟨2026, 3, 18⟩ ∧
    Date.toDays ⟨2026, 3, 18⟩ = Date.toDays ⟨2026, 3, 6⟩ + 12 := by
  decide +kernel

/-- An early answer brings the decision deadline forward; it can never push it past 15 days after
the end of the respondents' 10 days. -/
theorem appeal_decision_bound (C : Cal) (n : Nat) (ans : Option Nat) :
    appealDecisionDeadline C n ans ≤ fimAposFacto C (fimAposNotificacao C n 10) 15 := by
  cases ans with
  | none => exact Nat.le_refl _
  | some d =>
    refine roll_mono C.opn (Nat.add_le_add_right ?_ 15)
    exact Nat.min_le_right _ _

/-- Sums of the terms: 31 days without complaint, 37 with one. -/
theorem chain_lengths : maxChainNoComplaint = 31 ∧ maxChainWithComplaint = 37 := by decide

/-! ## Art. 68 — mediator -/

/-- Source: Lei 74/2013 [anexo] art. 68 n.º 2 (vigor 1900-01-01). Parties have 15 days (from the communication of
the list, n.º 1) to choose the mediator by agreement. -/
def mediatorChoiceDays : Nat := 15

/-- Who appoints the mediator. -/
inductive MediatorAppointedBy | parties | tadPresident
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 68 n.º 2 and art. 39 (vigor 1900-01-01). The mediator is the
one agreed within 15 days of the communication of the list; failing agreement in time, the TAD
president designates. -/
def mediatorAppointment (C : Cal) (listCommunicated : Nat) (agreementDay : Option Nat) :
    MediatorAppointedBy :=
  match agreementDay with
  | some d =>
    if listCommunicated ≤ d ∧ d ≤ fimAposNotificacao C listCommunicated mediatorChoiceDays then
      .parties
    else .tadPresident
  | none => .tadPresident

/-- Source: Lei 74/2013 [anexo] art. 68 n.º 3 (vigor 1900-01-01). The chosen or appointed mediator may act only
after declaring independence and disclosing circumstances that could compromise it. -/
def mediatorMayAct (independenceDeclared disclosureMade : Bool) : Bool := independenceDeclared && disclosureMade

/-- An agreement reached after the end of the 15 days does not bind: the president designates. -/
theorem late_agreement_president (C : Cal) (t d : Nat) (h : fimAposNotificacao C t 15 < d) :
    mediatorAppointment C t (some d) = .tadPresident := by
  have h' : ¬ d ≤ fimAposNotificacao C t 15 := by omega
  simp [mediatorAppointment, mediatorChoiceDays, h']

/-! ## Art. 77 — arbitration fee -/

/-- Source: Lei 74/2013 [anexo] art. 77 n.º 2 (vigor 1900-01-01). Fee due, in units of 1/100 cent: 95 % of the fee
when the party files every pleading electronically, else 100 %. -/
def feeDue (fee : Cents) (allElectronic : Bool) : Int :=
  if allElectronic then fee * 95 else fee * 100

/-- Source: Lei 74/2013 [anexo] art. 77 n.º 5 and art. 39 (vigor 1900-01-01). The balance of the
final account is due within 10 days of its notification (sent after notification of the
decision). -/
def finalAccountDeadline (C : Cal) (accountNotified : Nat) : Nat :=
  fimAposNotificacao C accountNotified 10

/-- Source: Lei 74/2013 [anexo] art. 77 n.º 5 (vigor 1900-01-01). Amount still owed under the final account: what
exceeds the fee already paid (nothing if the fee covers it). -/
def finalAccountBalance (finalCosts feePaid : Cents) : Cents := max 0 (finalCosts - feePaid)

/-- Source: Lei 74/2013 [anexo] art. 77 n.º 3 (vigor 1900-01-01). The fee is paid with the filing of the initial
request, the defence, or the counter-interested party's submission, by each party and counter-interested party. -/
def feePaidOnFiling (filed paidWithFiling : Bool) : Bool := !filed || paidWithFiling

/-- Electronic filing never costs more, and saves exactly 5 % of a non-negative fee. -/
theorem electronic_saves (fee : Cents) (h : 0 ≤ fee) :
    feeDue fee true ≤ feeDue fee false ∧ feeDue fee false - feeDue fee true = fee * 5 := by
  unfold Cents at *; simp [feeDue]; omega

/-- The final account never asks for money when the prepaid fee already covers the final costs. -/
theorem no_balance_when_covered (c p : Cents) (h : c ≤ p) : finalAccountBalance c p = 0 := by
  unfold Cents at *; simp [finalAccountBalance]; omega

end Law.Acts.Lei_74_2013.P014
