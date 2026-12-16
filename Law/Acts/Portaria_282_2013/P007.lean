import Law.Common

/-!
# Portaria 282/2013 (processo executivo): filing, citação edital, penhora de saldos, depósito, agente de execução, honorários

## Articles formalized
* arts. 2, 3 (electronic and paper filing of the requerimento executivo: payment reference, 10-day payment term, filing date
  = payment date, invalidation of the reference, exemption after a PEPEX procedure extinguished less than 30 days before),
* art. 11 (citação edital: announcement within 5 working days after the edital, defence term counted from publication),
* art. 15 (consultation of databases while in the lista pública de execuções, 5-year limit, 5-day term),
* art. 18 (penhora de depósitos bancários: when the bank / the agent is deemed notified, same-day execution, 2 working days
  to answer, 5 days for the agent, validity of penhora communications),
* art. 22 (leilão eletrónico: 5 days' notice), art. 30 (price of the depósito público: 0,0075 UC per m2/m3 per day,
  3-month provision, opposition, legal-aid restriction), art. 34 (periodic auction: highest bid, acceptance conditions,
  24 hours, 2 working days, 5 days),
* arts. 36, 38, 39, 40 (designation, non-acceptance, substitution and destituição of the agente de execução: 5-day terms,
  random designation, suspension above 10 days),
* art. 42 (information to the exequente in paper cases: 5-day terms), art. 44 n.º 6 (registration of external acts by the
  2nd working day, else no reimbursement), art. 46 (10-day reclamação),
* art. 49 (amounts in UC), art. 50 (fees: 0,75 UC on early desistance, extra acts, 1 UC coercive delivery, additional
  remuneration floor and halving, no additional remuneration on full payment in the opposition term, 0,75 UC to a delegate),
* art. 51 (when fees are paid, 1 UC on frustrated delivery), art. 53 (75 per mil of 1 UC to the caixa de compensações),
* art. 54 (travel compensation: 50 km < round trip < 400 km, C = [(D x 2) - 50] x V).

## Modelling choices and readings
* Days are day numbers (as `Date.toDays`). A term of `n` days after day `s` ends on day `s + n` inclusive. Rolling a term
  that ends on a non-working day over to the next working day is not modelled. Working days are weekdays that are not
  holidays; holidays are a parameter `hol`. "No prazo de 5 dias após" is read as "at most 5 days after".
* Money: the UC value in cents is a parameter (art. 49 n.º 2 points to another act). UC fractions are in ten-thousandths of
  a UC (`TenThUC`), so 0,0075 UC = 75 and 0,75 UC = 7500; amounts are in 10⁻⁴ cent (`Amt`) to stay exact.
* Arts. 2 n.º 4 and 3 n.º 4: the payment reference is issued when the exequente has no apoio judiciário "na modalidade de
  atribuição de agente de execução"; the n.º 8 art. 749 CPC retribution is read as added to that payment, not as a
  separate trigger.
* Art. 2 n.º 6 / art. 3 n.º 7: invalidation after the 10 days is discretionary ("pode"), so a late payment of a reference
  that was not invalidated still files the requerimento on the payment date (`art2_late_payment_without_invalidation`).
  Art. 3 n.º 6 says "após o pagamento", art. 2 n.º 5 "na data desse pagamento"; both are read as the payment day.
* Art. 2 n.º 10 (transitional manual path to the PEPEX platform) is folded into n.º 9: either way no payment is due.
* Art. 15: the 5-year limit is read as counted from the inclusion in the list.
* Art. 18 n.ºs 5, 9, 11: a communication received on a non-working day counts on the next working day; if it cannot be
  technically processed for a cause not imputable to the addressee, on the first working day it can be processed.
  `art18_agent_term_can_end_before_notification`: n.º 10 counts the agent's 5 days from the *receção*, not from the
  notification of n.º 9, so under the n.º 9 exception the term can end before the agent is deemed notified. This turns
  on reading "receção" in n.º 10 literally; n.º 15 keeps the balances blocked meanwhile, so it is recorded as a note.
* Art. 34 n.º 8: if the agent gives no answer within the 24 hours, the text gives no outcome (`SaleOutcome.silent`).
* Art. 36 n.º 4 gives the exequente 5 days to name a substitute after a non-acceptance; art. 38 n.º 5 (substitute after
  substitution by the exequente) and arts. 39 n.º 4 / 40 n.º 3 (substitute declines) lead straight to random designation.
  The specific rules are read as prevailing.
* Art. 50 n.ºs 10-11: n.º 10 compares the anexo VIII value (before n.º 11) with 1 UC. Literally (`additionalLiteral`)
  the result is not monotone in the anexo VIII value (`art50_literal_not_monotone`); the other reading applies the floor
  to the value after n.º 11 (`additionalFloorLast`). The anexo VIII table itself is not in this batch: its value is an input.
* Art. 54: the eligibility test uses the round trip (2D) and the formula subtracts 50 from it, so every eligible trip gets
  a positive compensation (`art54_eligible_pos`); at a 400 km round trip it drops from 348 V (398 km) to 0 (`art54_cliff`).
  N.º 1 b) measures from "o tribunal", n.º 2 from "o tribunal da comarca do agente de execução"; one distance input is used.

## Findings
None.

## Notes (not findings)
* Art. 53 n.º 2 cites "alínea a) do n.º 1 do artigo 47.º" for the fase 1 payment; art. 47 n.º 1 a) defines fase 1 and
  n.º 2 a) the payment. Harmless.
* Art. 11 n.º 5 lists n.º 3 a) to h) for the announcement, leaving out i) (the reference to the announcement itself).

## Left out
Art. 2 n.ºs 1, 3, 7, 8; art. 3 n.ºs 3, 5, 8; art. 11 n.ºs 1-3, 6; art. 18 n.ºs 1-4, 8, 13, 16-21; art. 30 n.ºs 3-4;
art. 34 n.ºs 1-4; art. 36 n.ºs 1, 3, 5; art. 38 n.ºs 1-2, 4, 7; art. 39 n.ºs 3, 5; art. 42 n.ºs 1, 3; art. 44 n.ºs 1-5, 7;
art. 50 n.ºs 1, 5-9, 13, 15-16 (anexos VII and VIII are not in this batch; the proportional split is left to judgment);
art. 53 n.º 3; art. 54 n.º 3 (V is fixed by the Câmara: a parameter).
-/

namespace Law.Acts.Portaria_282_2013.P007

open Law

/-! ## Helpers: working days and units -/

/-- Day number `d` is a working day: Monday-Friday (`Date.weekday` convention) and not a holiday. -/
def isWorkingDay (hol : Nat → Bool) (d : Nat) : Bool := (d + 2) % 7 < 5 && !hol d

def nextWorkingDayAux (hol : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | f + 1, d => if isWorkingDay hol d then d else nextWorkingDayAux hol f (d + 1)

/-- First working day on or after `d` (searching at most 400 days). -/
def nextWorkingDay (hol : Nat → Bool) (d : Nat) : Nat := nextWorkingDayAux hol 400 d

theorem nextWorkingDayAux_ge (hol : Nat → Bool) (f d : Nat) : d ≤ nextWorkingDayAux hol f d := by
  induction f generalizing d with
  | zero => simp [nextWorkingDayAux]
  | succ f ih =>
    simp only [nextWorkingDayAux]
    split
    · exact Nat.le_refl d
    · exact Nat.le_trans (Nat.le_succ d) (ih (d + 1))

theorem nextWorkingDay_ge (hol : Nat → Bool) (d : Nat) : d ≤ nextWorkingDay hol d :=
  nextWorkingDayAux_ge hol 400 d

/-- The `k`-th working day after day `d`. -/
def addWorkingDays (hol : Nat → Bool) (d : Nat) : Nat → Nat
  | 0 => d
  | k + 1 => nextWorkingDay hol (addWorkingDays hol d k + 1)

/-- A fraction of a UC in ten-thousandths of a UC (0,0075 UC = 75). -/
abbrev TenThUC := Nat

/-- Money in 10⁻⁴ cent (exact for UC fractions). -/
abbrev Amt := Int

/-- Source: Portaria 282/2013 [decreto] art. 49 n.º 1 (vigor 1900-01-01). Amounts of the portaria are in UC: `x`
ten-thousandths of a UC worth `uc` cents, in 10⁻⁴ cent. -/
def ucAmt (uc : Cents) (x : TenThUC) : Amt := uc * x

/-- Cents to `Amt`. -/
def centsAmt (c : Cents) : Amt := c * 10000

/-! ## Arts. 2 and 3: filing of the requerimento executivo -/

/-- Data of one requerimento executivo. Days are day numbers. -/
structure Filing where
  /-- day of electronic submission (art. 2) or of the notification for payment (art. 3 n.º 4) -/
  start : Nat
  /-- apoio judiciário na modalidade de atribuição de agente de execução -/
  legalAidAgent : Bool
  /-- n.º 9: conversion of a procedimento extrajudicial pré-executivo, with its extinction day -/
  pepexExtinguished : Option Nat
  /-- day the reference was paid, if ever -/
  paidOn : Option Nat
  /-- day the reference was invalidated by the system, if ever -/
  invalidatedOn : Option Nat

/-- Source: Portaria 282/2013 [decreto] art. 2 n.º 9 (vigor 2015-11-01). No payment reference when the execution converts a
PEPEX procedure extinguished less than 30 days before (n.º 10: same result through the PEPEX platform). -/
def pepexExempt (f : Filing) : Bool :=
  match f.pepexExtinguished with
  | some e => decide (e ≤ f.start ∧ f.start < e + 30)
  | none => false

/-- Source: Portaria 282/2013 [decreto] art. 2 n.º 4 (vigor 2015-11-01). A payment reference is issued unless the
exequente has apoio judiciário for the agent, or the n.º 9 exemption applies. -/
def paymentDue (f : Filing) : Bool := !f.legalAidAgent && !pepexExempt f

/-- Source: Portaria 282/2013 [decreto] art. 2 n.º 6 (vigor 2015-11-01). Invalidation is allowed only once the 10 days of
n.º 5 are over without payment. -/
def invalidationLawful (f : Filing) (day : Nat) : Bool := decide (f.start + 10 < day)

/-- Source: Portaria 282/2013 [decreto] art. 2 n.º 5 (vigor 2015-11-01). Filing day: the submission day if no payment is
due; otherwise the payment day, provided the reference had not been invalidated before (n.º 6). `none`: not filed. -/
def filedOn (f : Filing) : Option Nat :=
  if !paymentDue f then some f.start
  else match f.paidOn with
    | none => none
    | some p =>
      match f.invalidatedOn with
      | some i => if p < i then some p else none
      | none => some p

/-- Source: Portaria 282/2013 [decreto] art. 2 n.º 5 (vigor 2015-11-01). Payment made within the 10-day term. -/
def paidInTime (f : Filing) : Bool :=
  match f.paidOn with
  | some p => decide (f.start ≤ p ∧ p ≤ f.start + 10)
  | none => false

/-- Source: Portaria 282/2013 [decreto] art. 3 n.º 1 (vigor 2015-11-01). Paper filing is allowed when the party has no
mandatário judicial, or has one with justo impedimento. -/
def paperFilingAllowed (hasLawyer justoImpedimento : Bool) : Bool := !hasLawyer || justoImpedimento

/-- Source: Portaria 282/2013 [decreto] art. 3 n.º 6 (vigor 2015-11-01). Paper filing: when payment is due (n.º 4) the
requerimento counts as filed on payment; n.º 7 invalidation and n.º 9 (art. 2 n.º 9) apply as in art. 2. -/
def paperFiledOn (f : Filing) : Option Nat := filedOn f

/-- Source: Portaria 282/2013 [decreto] art. 3 n.º 4 (vigor 2015-11-01). Paper filing: payment within 10 days of the
notification by the secretaria. -/
def paperPaidInTime (f : Filing) : Bool := paidInTime f

theorem art2_filing_is_payment_day (f : Filing) (p : Nat) (hdue : paymentDue f = true) (hp : f.paidOn = some p)
    (hinv : f.invalidatedOn = none) : filedOn f = some p := by
  simp [filedOn, hdue, hp, hinv]

/-- After invalidation, paying is no longer possible and the requerimento is never filed. -/
theorem art2_invalidated_never_filed (f : Filing) (i : Nat) (hdue : paymentDue f = true)
    (hinv : f.invalidatedOn = some i) (hlate : ∀ p, f.paidOn = some p → i ≤ p) : filedOn f = none := by
  unfold filedOn
  simp only [hdue, Bool.not_true, Bool.false_eq_true, if_false]
  cases hp : f.paidOn with
  | none => rfl
  | some p =>
    have := hlate p hp
    simp [hinv]; omega

/-- Invalidation is discretionary: a late payment of a reference never invalidated still files the requerimento. -/
theorem art2_late_payment_without_invalidation :
    let f : Filing := ⟨0, false, none, some 15, none⟩
    paidInTime f = false ∧ filedOn f = some 15 := by decide

/-- The PEPEX exemption ends abruptly: extinguished 29 days before, no payment; 30 days before, payment due. -/
theorem art2_pepex_cliff :
    paymentDue ⟨29, false, some 0, none, none⟩ = false ∧ paymentDue ⟨30, false, some 0, none, none⟩ = true := by decide

/-! ## Art. 11: citação edital -/

/-- Source: Portaria 282/2013 [decreto] art. 11 n.º 4 (vigor 2018-09-30). The electronic announcement must be published
at most 5 working days after the edital is posted. -/
def announcementInTime (hol : Nat → Bool) (posted published : Nat) : Bool :=
  decide (posted ≤ published ∧ published ≤ addWorkingDays hol posted 5)

/-- Source: Portaria 282/2013 [decreto] art. 11 n.º 7 (vigor 2018-09-30). The defence term is counted from the publication
of the announcement (not from the posting): last day of a term of `days` days. -/
def defenceTermEnd (published days : Nat) : Nat := published + days

/-! ## Art. 15: consultation while on the lista pública de execuções -/

/-- Source: Portaria 282/2013 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The exequente may ask for the database
consultation from inclusion until exclusion by payment or the 5-year limit (counted from inclusion). -/
def consultationAvailable (included : Date) (paid : Bool) (today : Date) : Bool :=
  decide (included ≤ today) && !paid && decide (today < ⟨included.y + 5, included.m, included.d⟩)

/-- Source: Portaria 282/2013 [decreto] art. 15 n.º 2 a) (vigor 1900-01-01). The consultation is made within 5 days. -/
def consultationInTime (requested done : Nat) : Bool := decide (requested ≤ done ∧ done ≤ requested + 5)

/-! ## Art. 18: penhora de depósitos bancários -/

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Day the addressee is deemed notified: the
reception day if a working day, else the next working day; if the communication cannot be processed for a cause not
imputable to the addressee, the first working day it can be processed (`processableFrom`). Same rule in n.ºs 9 and 11. -/
def deemedNotified (hol : Nat → Bool) (received : Nat) (processableFrom : Option Nat) : Nat :=
  match processableFrom with
  | some t => nextWorkingDay hol (max t received)
  | none => nextWorkingDay hol received

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 9 (vigor 1900-01-01). The agent is deemed notified of the bank's
communications by the same rule as the bank (n.º 5). -/
def agentNotified (hol : Nat → Bool) (received : Nat) (processableFrom : Option Nat) : Nat :=
  deemedNotified hol received processableFrom

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 6 (vigor 1900-01-01). The bank must execute the blocking on the day it
is deemed notified (by 23:59). -/
def blockingInTime (notified executed : Nat) : Bool := executed == notified

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 7 (vigor 1900-01-01). The bank answers within 2 working days after
notification. -/
def bankAnswerInTime (hol : Nat → Bool) (notified answered : Nat) : Bool :=
  decide (notified ≤ answered ∧ answered ≤ addWorkingDays hol notified 2)

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 10 (vigor 1900-01-01). Last day for the agent to say what to seize and
what to unblock: 5 days after *reception* of the bank's communication. -/
def agentDeadline (received : Nat) : Nat := received + 5

/-- Source: Portaria 282/2013 [decreto] art. 18 n.º 12 (vigor 1900-01-01). A penhora communication is valid if sent by the
end of the 5th day after reception of the bank's n.º 7 communication, whenever the bank is deemed notified. -/
def penhoraCommValid (received sent : Nat) : Bool := decide (sent ≤ received + 5)

/-- Under the n.º 9 exception the agent can be deemed notified after his n.º 10 term has ended. -/
theorem art18_agent_term_can_end_before_notification (hol : Nat → Bool) (r t : Nat) (h : r + 5 < t) :
    agentDeadline r < agentNotified hol r (some t) := by
  show r + 5 < nextWorkingDay hol (max t r)
  have := nextWorkingDay_ge hol (max t r)
  have : t ≤ max t r := Nat.le_max_left t r
  omega

/-! ## Art. 22: leilão eletrónico -/

/-- Source: Portaria 282/2013 [decreto] art. 22 (vigor 1900-01-01). Opening and closing of the auction are published at
least 5 days before it starts. -/
def auctionNoticeOk (published opening : Nat) : Bool := decide (published + 5 ≤ opening)

/-! ## Art. 30: depósito público -/

/-- Source: Portaria 282/2013 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Price of the depósito público: 0,0075 UC per m2
or m3 per day of use. -/
def depositPrice (uc : Cents) (size days : Nat) : Amt := ucAmt uc 75 * size * days

/-- Source: Portaria 282/2013 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Provision: three months of deposit
(`daysInThreeMonths` is the number of days of the three calendar months concerned), reinforced if exceeded. -/
def depositProvision (uc : Cents) (size daysInThreeMonths : Nat) : Amt := depositPrice uc size daysInThreeMonths

/-- Source: Portaria 282/2013 [decreto] art. 30 n.º 6 (vigor 1900-01-01). Removal to the depósito público after the
prices were communicated: blocked if exequente or executado opposes indicating another suitable depositary; n.º 7: with
legal aid or exemption from costs, only when necessary. -/
def removalAllowed (pricesCommunicated opposedWithAlternative aidOrExempt necessary : Bool) : Bool :=
  pricesCommunicated && !opposedWithAlternative && (!aidOrExempt || necessary)

theorem art30_price_additive (uc : Cents) (s a b : Nat) :
    depositPrice uc s (a + b) = depositPrice uc s a + depositPrice uc s b := by
  unfold depositPrice ucAmt; push_cast; rw [Int.mul_add]

/-! ## Art. 34: venda periódica em leilão -/

/-- Source: Portaria 282/2013 [decreto] art. 34 n.º 5 (vigor 1900-01-01). The good goes to the highest bid (amount). -/
def highestBid : List Nat → Option Nat
  | [] => none
  | b :: bs => some ((highestBid bs).elim b (max b))

/-- Outcome of a periodic-auction sale. `silent`: the text gives no outcome. -/
inductive SaleOutcome where
  | definitive
  | notAccepted
  | silent
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2013 [decreto] art. 34 n.º 7 (vigor 1900-01-01). With the agent absent: a sale within his
acceptance conditions is definitive; otherwise (n.ºs 8-9) it needs his agreement within 24 hours (`reply` = hours after the
communication and agreement); no reply in time: no outcome stated. -/
def saleOutcome (agentPresentAgrees : Option Bool) (meetsConditions : Bool) (reply : Option (Nat × Bool)) : SaleOutcome :=
  match agentPresentAgrees with
  | some true => .definitive
  | some false => .notAccepted
  | none =>
    if meetsConditions then .definitive
    else match reply with
      | some (h, ok) => if h ≤ 24 then (if ok then .definitive else .notAccepted) else .silent
      | none => .silent

/-- Source: Portaria 282/2013 [decreto] art. 34 n.º 9 (vigor 1900-01-01). The depositary hands the price to the agent at
most 2 working days after the sale becomes definitive (also n.º 7). -/
def priceHandedInTime (hol : Nat → Bool) (definitiveDay handed : Nat) : Bool :=
  decide (handed ≤ addWorkingDays hol definitiveDay 2)

/-- Source: Portaria 282/2013 [decreto] art. 34 n.º 10 (vigor 1900-01-01). Goods paid for are delivered within 5 days of
the communication of the agent's agreement to the depositary. -/
def goodsDeliveredInTime (agreementCommunicated delivered : Nat) : Bool :=
  decide (delivered ≤ agreementCommunicated + 5)

theorem art34_late_reply_silent (h : Nat) (ok : Bool) (hh : 24 < h) :
    saleOutcome none false (some (h, ok)) = .silent := by
  have : ¬ h ≤ 24 := by omega
  simp [saleOutcome, this]

/-! ## Arts. 36, 38, 39, 40: designation and substitution of the agente de execução -/

/-- Who designates the (substitute) agent. -/
inductive Designation where
  | byExequente
  | random
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2013 [decreto] art. 36 n.º 2 (vigor 1900-01-01). The agent may decline within 5 days of the
notification of his designation. -/
def declineInTime (notified declined : Nat) : Bool := decide (notified ≤ declined ∧ declined ≤ notified + 5)

/-- Source: Portaria 282/2013 [decreto] art. 36 n.º 4 (vigor 1900-01-01). After a non-acceptance, the exequente has 5
days to name a substitute; otherwise random automatic designation. Same 5-day rule in art. 39 n.º 4 (from reception of
the notification by the court) and art. 40 n.º 3 (from the notification by the CEE). -/
def substituteAfter (start : Nat) (exequenteNames : Option Nat) : Designation :=
  match exequenteNames with
  | some d => if start ≤ d ∧ d ≤ start + 5 then .byExequente else .random
  | none => .random

/-- Source: Portaria 282/2013 [decreto] art. 38 n.º 3 (vigor 1900-01-01). On substitution by the exequente the substitute
is named with the substitution, else random at once; n.º 5: if the substitute declines, random at once. -/
def substituteOnReplacement (namedWithReplacement substituteDeclined : Bool) : Designation :=
  if namedWithReplacement && !substituteDeclined then .byExequente else .random

/-- Source: Portaria 282/2013 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Death, incapacity, cessation or CEE penalty:
the exequente names a substitute within 5 days of reception of the notification by the court; if not, or if the substitute
declines (art. 36), random designation. Art. 40 n.º 3 (destituição) has the same structure. -/
def substituteAfterRemoval (start : Nat) (exequenteNames : Option Nat) (substituteDeclined : Bool) : Designation :=
  if substituteDeclined then .random else substituteAfter start exequenteNames

/-- CEE penalty applied to an agent. -/
inductive Penalty where
  | suspension (days : Nat)
  | expulsion
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2013 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The CEE notifies court and exequente when it
applies a suspension of more than 10 days or expulsion. -/
def ceeMustNotify : Penalty → Bool
  | .suspension d => decide (10 < d)
  | .expulsion => true
  | .other => false

/-- Source: Portaria 282/2013 [decreto] art. 38 n.º 6 (vigor 1900-01-01). The replaced agent hands the elements and the
nota discriminativa within 5 days of the substitute's request (also art. 40 n.º 5 for a destituted agent). -/
def handoverInTime (requested delivered : Nat) : Bool := decide (delivered ≤ requested + 5)

/-- Who hands over the elements to the substitute. -/
inductive Deliverer where
  | replacedAgent
  | camara
  | cee
  deriving DecidableEq, Repr

/-- Why the agent is replaced. -/
inductive ReplacementCause where
  | byExequente
  | deathIncapacityCessation
  | ceePenalty
  | destitution
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2013 [decreto] art. 39 n.º 6 (vigor 1900-01-01). Who delivers the elements: the Câmara (n.º 1
cases), the CEE (n.º 2 cases); art. 38 n.º 6 the replaced agent; art. 40 n.º 5 the destituted agent within 5 days of the
request, else the CEE. -/
def deliverer (c : ReplacementCause) (destitutedAgentDeliveredInTime : Bool) : Deliverer :=
  match c with
  | .byExequente => .replacedAgent
  | .deathIncapacityCessation => .camara
  | .ceePenalty => .cee
  | .destitution => if destitutedAgentDeliveredInTime then .replacedAgent else .cee

/-- A suspension of exactly 10 days triggers no notification under art. 39 n.º 2; 11 days does. -/
theorem art39_suspension_threshold :
    ceeMustNotify (.suspension 10) = false ∧ ceeMustNotify (.suspension 11) = true := by decide

/-- Art. 38 n.º 5 gives no 5-day window to the exequente, unlike art. 36 n.º 4. -/
theorem art38_vs_art36 (s : Nat) :
    substituteOnReplacement true true = .random ∧ substituteAfter s (some s) = .byExequente := by
  simp [substituteOnReplacement, substituteAfter]

/-! ## Art. 42: information to the exequente (paper cases) -/

/-- Source: Portaria 282/2013 [decreto] art. 42 n.º 2 a) (vigor 1900-01-01). Results of the prior diligences and the reason
for a frustrated penhora are notified within 5 days of the last information, or 5 days after a request. -/
def info42aInTime (trigger sent : Nat) : Bool := decide (trigger ≤ sent ∧ sent ≤ trigger + 5)

/-- Source: Portaria 282/2013 [decreto] art. 42 n.º 2 b) (vigor 1900-01-01). Other diligences: on request, within 5 days of
its reception. -/
def info42bInTime (requested sent : Nat) : Bool := info42aInTime requested sent

/-! ## Arts. 44 and 46 -/

/-- Source: Portaria 282/2013 [decreto] art. 44 n.º 6 (vigor 1900-01-01). Expenses of an act done outside the system are
reimbursable only if it is registered by the end of the 2nd working day after the act. -/
def expensesReimbursable (hol : Nat → Bool) (actDay registered : Nat) : Bool :=
  decide (registered ≤ addWorkingDays hol actDay 2)

/-- Source: Portaria 282/2013 [decreto] art. 46 (vigor 1900-01-01). Reclamação of the nota de honorários within 10 days
of its notification. -/
def reclamacaoInTime (notified filed : Nat) : Bool := decide (notified ≤ filed ∧ filed ≤ notified + 10)

/-! ## Art. 50: fees of the agente de execução -/

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 2 (vigor 1900-01-01). Pagamento de quantia certa without prior citação,
no seizable assets or insolvent executado, desistance within 10 days of the notification of the results: only 0,75 UC is
due. `none`: the rule does not apply. -/
def earlyDesistanceFee (quantiaCerta priorCitation noAssetsOrInsolvent : Bool) (notified desisted : Option Nat) :
    Option TenThUC :=
  match notified, desisted with
  | some n, some d =>
    if quantiaCerta && !priorCitation && noAssetsOrInsolvent && decide (n ≤ d ∧ d ≤ n + 10) then some 7500 else none
  | _, _ => none

/-- Acts beyond the limits of points 1 and 2 of anexo VII (n.º 3). -/
structure ExtraActs where
  /-- a) citação or notification in the form of citação by post, effectively done -/
  postalCitations : Nat
  /-- b) postal notification or electronic citação -/
  postalNotifications : Nat
  /-- c) external act carried out -/
  externalDone : Nat
  /-- d) external act frustrated -/
  externalFrustrated : Nat

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Fees for acts beyond the anexo VII limits:
0,25 / 0,05 / 0,5 / 0,25 UC each. -/
def extraActsFee (e : ExtraActs) : TenThUC :=
  2500 * e.postalCitations + 500 * e.postalNotifications + 5000 * e.externalDone + 2500 * e.externalFrustrated

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 4 (vigor 1900-01-01). Coercive delivery to the acquirer: 1 UC, paid by
the acquirer (who may claim it back from the executado). -/
def coerciveDeliveryFee : TenThUC := 10000

/-- Inputs of the additional remuneration (n.ºs 9-12), money in `Amt`. -/
structure Additional where
  /-- value under anexo VIII (not in this batch) -/
  annex : Amt
  /-- part of that value relating to goods with a real guarantee prior to the execution (n.º 11) -/
  annexSecured : Amt
  /-- n.º 10: penhora of movables followed by citação recovered or guaranteed all the claims -/
  movablesFullRecovery : Bool
  /-- n.º 12: prior citação and full payment by the end of the opposition term -/
  paidInOppositionTerm : Bool

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 11 (vigor 1900-01-01). The anexo VIII value is halved on the part
recovered over goods under a prior real guarantee (floor at 10⁻⁴ cent). -/
def halved (a : Additional) : Amt := a.annex - a.annexSecured / 2

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 10 (vigor 1900-01-01). Literal reading: the 1 UC floor applies when the
anexo VIII value (before n.º 11) is below 1 UC; n.º 12: nothing on full payment in the opposition term. -/
def additionalLiteral (uc : Cents) (a : Additional) : Amt :=
  if a.paidInOppositionTerm then 0
  else if a.movablesFullRecovery && decide (a.annex < ucAmt uc 10000) then ucAmt uc 10000
  else halved a

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 12 (vigor 1900-01-01). Alternative reading: the 1 UC floor of n.º 10
applies to the value after the n.º 11 halving; no additional remuneration on full payment in the opposition term. -/
def additionalFloorLast (uc : Cents) (a : Additional) : Amt :=
  if a.paidInOppositionTerm then 0
  else if a.movablesFullRecovery then max (ucAmt uc 10000) (halved a)
  else halved a

/-- Source: Portaria 282/2013 [decreto] art. 50 n.º 14 (vigor 1900-01-01). Delegation of a specific act: the delegating
agent pays the delegate 0,75 UC per external act, unless agreed otherwise. -/
def delegateFee (agreed : Option TenThUC) (externalActs : Nat) : TenThUC :=
  agreed.getD (7500 * externalActs)

/-- Literal reading: with the whole value secured, an anexo VIII value of 0,9 UC yields 1 UC but 1,5 UC yields 0,75 UC. -/
theorem art50_literal_not_monotone :
    let uc : Cents := 10200
    additionalLiteral uc ⟨ucAmt uc 9000, ucAmt uc 9000, true, false⟩ = ucAmt uc 10000 ∧
    additionalLiteral uc ⟨ucAmt uc 15000, ucAmt uc 15000, true, false⟩ = ucAmt uc 7500 := by decide

/-- Under the floor-last reading the n.º 10 case never gets less than 1 UC. -/
theorem art50_floorLast_floor (uc : Cents) (a : Additional) (h1 : a.movablesFullRecovery = true)
    (h2 : a.paidInOppositionTerm = false) : ucAmt uc 10000 ≤ additionalFloorLast uc a := by
  simp only [additionalFloorLast, h1, h2]
  exact Int.le_max_left _ _

/-- The two readings agree when nothing is secured. -/
theorem art50_readings_agree_unsecured (uc : Cents) (a : Additional) (h : a.annexSecured = 0) :
    additionalLiteral uc a = additionalFloorLast uc a := by
  unfold additionalLiteral additionalFloorLast halved
  rw [h]
  by_cases hp : a.paidInOppositionTerm <;> by_cases hm : a.movablesFullRecovery <;> simp [hp, hm]
  by_cases hl : a.annex < ucAmt uc 10000
  · simp only [hl, if_true]
    exact (Int.max_eq_left (Int.le_of_lt hl)).symm
  · simp only [hl, if_false]
    exact (Int.max_eq_right (Int.not_lt.mp hl)).symm

/-! ## Arts. 51 and 53 -/

/-- Kind of execution. -/
inductive ExecKind where
  | quantiaCerta
  | entregaCoisa
  | prestacaoFacto
  deriving DecidableEq, Repr

/-- When fees fall due. -/
inductive PayMoment where
  | endOrInstalmentAgreement
  | beforeDelivery
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2013 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Fees are paid at the end of the process or on an
instalment agreement (n.º 1); for delivery of a thing or performance of a fact, just before the delivery/performance. -/
def payMoment : ExecKind → PayMoment
  | .quantiaCerta => .endOrInstalmentAgreement
  | _ => .beforeDelivery

/-- Source: Portaria 282/2013 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Delivery or performance not achieved for a cause
not imputable to the agent: only 1 UC, on top of the initial provision. -/
def frustratedDeliveryTotal (uc : Cents) (provision : Amt) : Amt := provision + ucAmt uc 10000

/-- Source: Portaria 282/2013 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Levy for the caixa de compensações: 75 per mil of
1 UC (0,075 UC); n.º 2: deducted from the fase 1 payment to the agent. -/
def compensationLevy (uc : Cents) : Amt := ucAmt uc 750

/-- Source: Portaria 282/2013 [decreto] art. 53 n.º 2 (vigor 1900-01-01). What the agent keeps of the fase 1 payment. -/
def phase1Net (uc : Cents) (phase1Paid : Cents) : Amt := centsAmt phase1Paid - compensationLevy uc

/-! ## Art. 54: travel compensation -/

/-- Source: Portaria 282/2013 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Compensation from the caixa: the exequente does
not bear travel under art. 52 n.º 3, the agent was designated by the secretaria, and the round trip (2D, shortest route,
whole km) is over 50 km and under 400 km. -/
def travelEligible (exequenteNotLiable designatedBySecretaria : Bool) (d : Nat) : Bool :=
  exequenteNotLiable && designatedBySecretaria && decide (50 < 2 * d ∧ 2 * d < 400)

/-- Source: Portaria 282/2013 [decreto] art. 54 n.º 2 (vigor 1900-01-01). C = [(D x 2) - 50] x V, V the value per km
(n.º 3, a parameter); 0 when not eligible. -/
def travelCompensation (exequenteNotLiable designatedBySecretaria : Bool) (d : Nat) (v : Cents) : Cents :=
  if travelEligible exequenteNotLiable designatedBySecretaria d then ((2 * d : Nat) - 50 : Int) * v else 0

theorem art54_eligible_pos (a b : Bool) (d : Nat) (v : Cents) (hv : 0 < v) (h : travelEligible a b d = true) :
    0 < travelCompensation a b d v := by
  simp only [travelCompensation, h, if_true]
  simp [travelEligible] at h
  have : (0 : Int) < ((2 * d : Nat) : Int) - 50 := by omega
  exact Int.mul_pos this hv

/-- Cliff: a round trip of 398 km gives 348 V, one of 400 km gives nothing. -/
theorem art54_cliff (v : Cents) :
    travelCompensation true true 199 v = 348 * v ∧ travelCompensation true true 200 v = 0 := by
  simp [travelCompensation, travelEligible]

end Law.Acts.Portaria_282_2013.P007
