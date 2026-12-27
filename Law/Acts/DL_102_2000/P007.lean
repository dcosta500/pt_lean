import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 102/2000 (Estatuto da Inspecção-Geral do Trabalho), articles 9, 11, 14, 15, 16, 19, 22, 25

## Articles formalized
* 9 (verbetes): two verbetes accompany every auto de notícia / inquérito prévio sent to court; they are returned to
  the IGT within 10 days of the act they concern.
* 11 (poderes): n.º 1 a) inspection at any hour without prior notice, subject to the criminal-procedure rules on home
  search; n.º 3 the auto and notification to regularize when there are indications of a dismissal on the listed
  grounds; n.º 4 the participation to the Ministério Público within five days after the period set in the auto.
* 14 (notificação do infractor): notification within 10 days of the confirmation of the auto, deemed made on the 3rd
  day after registration (n.º 4), and made in the person of whoever represents the offender at the time (n.º 3).
* 15 (pagamento voluntário): 15 days to pay, proof within the five following days, the extra condition of n.º 5,
  and the outcome of n.ºs 4 and 6 (accessory sanction only / procedure continues / remission to the MP in 10 days).
* 16 (depósito de quantias em dívida): same 15 + 5 days (via 15 n.ºs 1-3), delivery to the worker within 30 days of
  the deposit, two-year prescription from the worker's notification with reversion to the IGFSS, and the
  consequences of non-deposit (n.ºs 4-5).
* 19 (falta de comparecimento): sanction incurred when no justification is given within five working days after
  the missed appearance.
* 22 (incompatibilidades): the n.º 2 prohibitions, the kinship impediment of a), and the n.º 3 exception.
* 25 (comunicação de início de actividade): communication before start, changes within 30 days, violation is a
  contra-ordenação leve.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). The statute does not say which counting regime applies to the calendar-day
  periods (10, 15, 5, 30 days), so they are added continuously; art. 19's "cinco dias úteis" uses `Cal.biz` of
  `Law.Prazos` for an arbitrary calendar.
* 16 n.º 6: the two years end on the corresponding day, and an end on a Sunday or holiday passes to
  the next working day (Código Civil, artigos 279 e) and 296, `passaFim`). The other reading: a
  prescription is a duration, and its end does not pass.
* Judgment facts (indications of an unlawful dismissal, whether documents "ainda tiverem efeito útil", whether an
  activity "possa afectar a sua independência", authorization for teaching) are `Bool` inputs.
* 11 n.º 3 refers to Código do Trabalho art. 381 a), c), d) and arts. 382-384; those provisions were not read and
  are modelled as an abstract enumeration of grounds. The period "concedido no auto" (n.º 4) is not fixed by the
  statute and is a parameter.
* 15 n.º 6: the 10-day period is read as attaching only to the remission to the MP (contravenção branch) and as
  running from the end of the proof period of n.º 3 (the statute does not name the start).
* 19: the sanction itself is that of CPP art. 116 n.º 1, not read here; only whether it is incurred is computed.
* 22 n.º 2 e): "salvo as que sejam representativas dos seus interesses profissionais, ou fundações" can be read with
  "fundações" inside the prohibition (A: administration of foundations forbidden) or inside the exception (B);
  `foundation_readings_differ` shows they differ exactly for foundations. Reading A is used by default.
* 22 n.º 2 a): kinship degree in the straight line is unbounded; in the collateral line up to the 3rd degree.

## Findings
None.

## Notes
* Art. 9 and 14-16 still name the "Inspecção-Geral do Trabalho"; art. 11 n.º 4 (vigor 2023-05-01) names the
  Autoridade para as Condições do Trabalho. Drafting relic, no effect on the rules.
* `latest_mp_remission` bounds the whole chain from confirmation of the auto to the remission to the MP: 43 days.

## Left out
The list of powers in 11 n.º 1 b)-m) and n.º 2 (organisational, no decidable condition), the place of payment
(15 n.º 2, 7), the agents of notification (14 n.º 2), and 22 n.º 1 (remission to the general regime).
-/

namespace Law.Acts.DL_102_2000.P007

open Law Law.Prazos

/-! ## Article 9 -/

/-- Source: DL 102/2000 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Number of verbetes accompanying an auto de notícia
or inquérito prévio: two if it is sent to court (one on distribution, one on the result), none otherwise. -/
def verbetes (sentToCourt : Bool) : Nat := if sentToCourt then 2 else 0

/-- Source: DL 102/2000 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day to return a completed verbete to the IGT:
10 days from the date of the act it concerns. -/
def verbeteReturnDeadline (actDay : Nat) : Nat := actDay + 10

/-! ## Article 11 -/

/-- Source: DL 102/2000 [corpo] art. 11 n.º 1 a) (vigor 2023-05-01). An inspection visit is allowed at any hour and
without notice; only where it amounts to a home search must the criminal-procedure requirements (`cppSearchOk`) be
met. Hour and notice are deliberately not inputs. -/
def visitAllowed (isHomeSearch cppSearchOk : Bool) : Bool := !isHomeSearch || cppSearchOk

/-- Grounds of dismissal listed in art. 11 n.º 3 (CT 381 a), c), d), 382, 383, 384), and any other ground. -/
inductive DismissalGround | ct381a | ct381c | ct381d | ct382 | ct383 | ct384 | other
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 11 n.º 3 (vigor 2023-05-01). The inspector must draw up an auto and notify the
employer to regularize when there are indications of a dismissal on one of the listed grounds. -/
def mustDrawAuto (indications : Bool) (g : DismissalGround) : Bool :=
  indications && g != .other

/-- Source: DL 102/2000 [corpo] art. 11 n.º 4 (vigor 2023-05-01). If, at the end of the period set in the auto
(`autoDay + periodInAuto`), the situation is not regularized, the ACT sends a participation to the MP within five
days. Returns the last day for the participation, or `none` if no participation is due. -/
def mpParticipationDeadline (autoDay periodInAuto : Nat) (regularized : Bool) : Option Nat :=
  if regularized then none else some (autoDay + periodInAuto + 5)

/-! ## Article 14 -/

/-- Source: DL 102/2000 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Last day for the IGT to notify the offender: 10
days from the confirmation of the auto de notícia. -/
def notifyDeadline (confirmDay : Nat) : Nat := confirmDay + 10

/-- Source: DL 102/2000 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The postal notification is deemed made on the 3rd
day after registration. -/
def deemedNotified (registrationDay : Nat) : Nat := registrationDay + 3

/-- Source: DL 102/2000 [corpo] art. 14 n.º 3 (vigor 1900-01-01). A notification delivered to someone who represents
the offender at the time counts as made to the offender, even without a sufficient title of representation. -/
def notifiedInPerson (toOffender toActualRepresentative _hasFormalTitle : Bool) : Bool :=
  toOffender || toActualRepresentative

/-! ## Article 15 -/

/-- Source: DL 102/2000 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Last day for voluntary payment: 15 days from the
notification. -/
def payDeadline (notifDay : Nat) : Nat := notifDay + 15

/-- Source: DL 102/2000 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Last day to prove payment by returning the guias:
five days after the end of the payment period. -/
def proofDeadline (notifDay : Nat) : Nat := payDeadline notifDay + 5

/-- Facts of a voluntary-payment case. -/
structure PayCase where
  notifDay : Nat
  /-- day of payment, if any -/
  paidOn : Option Nat
  /-- day the guias were returned, if any -/
  proofOn : Option Nat
  /-- infraction is failure to deliver documents / omit mandatory communications (n.º 5) -/
  documentaryInfraction : Bool
  /-- those documents / communications still have useful effect -/
  stillUseful : Bool
  /-- day the omitted duty was fulfilled, if any -/
  dutyDoneOn : Option Nat
  /-- the case is a contravenção (not a contra-ordenação) -/
  contravencao : Bool

/-- `x` is some day not later than `d`. -/
def onOrBefore : Option Nat → Nat → Bool
  | some x, d => decide (x ≤ d)
  | none, _ => false

/-- Source: DL 102/2000 [corpo] art. 15 n.ºs 1, 3 e 5 (vigor 1900-01-01). Voluntary payment is satisfied: paid within
15 days, proof within the five following days, and, for a documentary infraction whose documents still have useful
effect, the duty fulfilled within the same period. -/
def paymentSatisfied (c : PayCase) : Bool :=
  onOrBefore c.paidOn (payDeadline c.notifDay) &&
  onOrBefore c.proofOn (proofDeadline c.notifDay) &&
  (!(c.documentaryInfraction && c.stillUseful) || onOrBefore c.dutyDoneOn (payDeadline c.notifDay))

/-- What happens after the voluntary-payment period. -/
inductive Next
  | accessoryOnly          -- n.º 4: only the decision on an accessory sanction remains
  | procedureContinues     -- n.º 6: the contra-ordenação procedure goes on
  | toMP (lastDay : Nat)        -- n.º 6: contravenção sent to the Ministério Público by that day
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 15 n.ºs 4 e 6 (vigor 1900-01-01). Outcome: accessory sanction only if payment
is satisfied; otherwise the procedure continues or, for a contravenção, the case goes to the MP within 10 days
(counted from the end of the proof period). -/
def afterPayment (c : PayCase) : Next :=
  if paymentSatisfied c then .accessoryOnly
  else if c.contravencao then .toMP (proofDeadline c.notifDay + 10)
  else .procedureContinues

/-- Paying in time does not suffice for a documentary infraction with still-useful documents: without the duty
fulfilled, the procedure continues (n.º 5 cliff). -/
theorem paid_but_duty_missing (n : Nat) (pd pr : Nat) (hpd : pd ≤ n + 15) (hpr : pr ≤ n + 20) :
    afterPayment ⟨n, some pd, some pr, true, true, none, false⟩ = .procedureContinues ∧
    afterPayment ⟨n, some pd, some pr, true, false, none, false⟩ = .accessoryOnly := by
  simp [afterPayment, paymentSatisfied, onOrBefore, payDeadline, proofDeadline]
  omega

/-- Paying on time without returning the guias in time is not a satisfied payment (n.º 3 burden of proof). -/
theorem no_proof_not_satisfied (c : PayCase) (h : c.proofOn = none) : paymentSatisfied c = false := by
  simp [paymentSatisfied, h, onOrBefore]

/-- Whole chain from confirmation of the auto (14 n.º 1, n.º 4; 15 n.ºs 1, 3, 6): if the IGT registers the
notification within its 10 days, a contravenção reaches the MP at the latest 43 days after confirmation. -/
theorem latest_mp_remission (confirm reg : Nat) (hreg : reg ≤ notifyDeadline confirm) (c : PayCase)
    (hn : c.notifDay = deemedNotified reg) (hc : c.contravencao = true) (hs : paymentSatisfied c = false) :
    ∃ d, afterPayment c = .toMP d ∧ d ≤ confirm + 43 := by
  refine ⟨proofDeadline c.notifDay + 10, by simp [afterPayment, hs, hc], ?_⟩
  simp only [proofDeadline, payDeadline, hn, deemedNotified]
  simp only [notifyDeadline] at hreg
  omega

/-! ## Article 16 -/

/-- Source: DL 102/2000 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Deposit of the amounts owed to workers and social
security: by applying 15 n.ºs 1 and 3, 15 days from the notification, proof within the five following days. -/
def depositOk (notifDay : Nat) (depositOn proofOn : Option Nat) : Bool :=
  onOrBefore depositOn (payDeadline notifDay) && onOrBefore proofOn (proofDeadline notifDay)

/-- Source: DL 102/2000 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Last day to hand the deposited amounts to the
worker (cheque against receipt, stamp-duty free): 30 days after the deposit. -/
def deliveryDeadline (depositDay : Nat) : Nat := depositDay + 30

/-- Source: DL 102/2000 [corpo] art. 16 n.º 6 (vigor 1900-01-01). The right to the deposited amounts
is time-barred two years after the worker's notification, the end passed from a Sunday or holiday;
the amounts revert to the Instituto de Gestão Financeira da Segurança Social.

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day, or of the next working day. -/
def prescribed (workerNotified today : Date) : Bool :=
  decide (passaFim (addMonths workerNotified 24) < today)

/-- Notified on 10 March 2023, the worker has until 10 March 2025. -/
example :
    prescribed ⟨2023, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    prescribed ⟨2023, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-- 9 March 2025 is a Sunday: the worker still has Monday the 10th. -/
example : [10, 11].map (fun d => prescribed ⟨2023, 3, 9⟩ ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Consequence of the deposit stage. -/
inductive DepositNext
  | deliverToWorker (lastDay : Nat)  -- n.º 3
  | toCourtTitle                -- n.ºs 4-5: sent to court, worker told the apuramento is título executivo
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 16 n.ºs 3, 4 e 5 (vigor 1900-01-01). If the deposit is made, delivery to the
worker within 30 days; otherwise the case goes to court and the apuramento is an enforceable title. -/
def afterDeposit (depositOn : Option Nat) : DepositNext :=
  match depositOn with
  | some d => .deliverToWorker (deliveryDeadline d)
  | none => .toCourtTitle

/-! ## Article 19 -/

/-- Source: DL 102/2000 [corpo] art. 19 (vigor 1900-01-01). Last day to justify a missed appearance: five working
days (calendar `C`) after the day of the missed appearance. -/
def justifyDeadline (C : Cal) (missedDay : Nat) : Nat := addC C.biz missedDay 5

/-- Source: DL 102/2000 [corpo] art. 19 (vigor 1900-01-01). The sanction of CPP art. 116 n.º 1 is incurred by a
person duly notified who did not appear and gave no justification within the five working days. -/
def sanctionIncurred (C : Cal) (notified appeared : Bool) (missedDay : Nat) (justifiedOn : Option Nat) : Bool :=
  notified && !appeared && !onOrBefore justifiedOn (justifyDeadline C missedDay)

/-- On a calendar without holidays, a missed appearance on a weekday leaves exactly one week to justify. -/
theorem justify_one_week (x : Nat) (hx : bizW x = true) :
    justifyDeadline ⟨fun _ => false, fun _ => false, fun _ => false⟩ x = x + 7 := by
  have : (Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩) = bizW := by
    funext n; simp [Cal.biz, bizW]
  simp only [justifyDeadline, this]
  exact bizW_five x hx

/-! ## Article 22 -/

/-- Kinship line. -/
inductive Line | straight | collateral
  deriving DecidableEq, Repr

/-- Relation of an interested party to the inspector. -/
inductive Relation
  | spouse
  | kin (l : Line) (degree : Nat)   -- parentes ou afins
  | none
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 22 n.º 2 a) (vigor 1900-01-01). Impediment to intervene in an inspection
process: the spouse, kin by blood or marriage in the straight line (any degree) or up to the 3rd collateral degree. -/
def impeded : Relation → Bool
  | .spouse => true
  | .kin .straight _ => true
  | .kin .collateral g => decide (g ≤ 3)
  | .none => false

/-- Kinds of outside activity in art. 22 n.º 2 b)-e) and n.º 3. -/
inductive Activity
  | commerce | profession | forOthers          -- b), c), d)
  | adminProfAssociation | adminAssociation | adminFoundation  -- e)
  | teachingOrTraining                         -- n.º 3
  | otherAffectingIndependence | harmless
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 22 n.ºs 2 e 3 (vigor 1900-01-01). Whether an inspector (or director with
inspection competence) may carry out an activity. `foundationsForbidden` selects reading A (true) or B (false) of
n.º 2 e); teaching or training is allowed only if duly authorized. -/
def activityAllowed (foundationsForbidden : Bool) (authorized : Bool) : Activity → Bool
  | .commerce | .profession | .forOthers | .adminAssociation => false
  | .adminProfAssociation => true
  | .adminFoundation => !foundationsForbidden
  | .teachingOrTraining => authorized
  | .otherAffectingIndependence => false
  | .harmless => true

/-- The two readings of 22 n.º 2 e) differ exactly on the administration of foundations. -/
theorem foundation_readings_differ (au : Bool) (a : Activity) :
    activityAllowed true au a ≠ activityAllowed false au a ↔ a = .adminFoundation := by
  cases a <;> simp [activityAllowed]

/-- A 4th-degree collateral relative (e.g. a first cousin) does not impede; a grandparent always does. -/
theorem cousin_not_impeded : impeded (.kin .collateral 4) = false ∧ impeded (.kin .straight 2) = true := by decide

/-! ## Article 25 -/

/-- Source: DL 102/2000 [corpo] art. 25 n.ºs 1, 2 e 3 (vigor 1900-01-01). Contra-ordenação leve if the start of
activity was not communicated before it began, or a change in the communicated elements was not communicated within
30 days. `changes` lists (change day, communication day if any). -/
def startCommViolation (startDay : Nat) (commDay : Option Nat) (changes : List (Nat × Option Nat)) : Bool :=
  !(match commDay with | some c => decide (c < startDay) | none => false) ||
  changes.any (fun (ch, cd) => !onOrBefore cd (ch + 30))

/-- Severity class of the violation (n.º 3). -/
inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 102/2000 [corpo] art. 25 n.º 3 (vigor 1900-01-01). The violation of n.ºs 1-2 is a contra-ordenação
leve. -/
def startCommSeverity : Severity := .leve

end Law.Acts.DL_102_2000.P007
