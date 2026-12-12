import Law.Prazos.Counting

/-!
# Código de Processo Penal — enforcement of fines, probation, community work, driving bans and internment; order of payments

## Articles formalized (`DL 78/1987 [corpo]`)
* 491-A: payment of a fine to the police or to the prison, the sum still due after detention, and its remittance.
* 494: the social reintegration plan (probation) and the 30-day term to draw it up or complete it.
* 496: community work: the plan (30 days) and the placement (three months).
* 500: driving ban: surrender of the licence in 10 days, seizure, retention and return, foreign licences.
* 502: to whom the Ministério Público sends the sentence applying a custodial security measure, and by when.
* 504: re-examination of an internment not yet started: expert report in 30 days, inquiries, hearing.
* 511: order in which the proceeds of execution are paid out.

## Modelling choices and readings
* Days are day numbers (`Law.Date.toDays`). Periods in days are counted by the rules of civil procedure, to which art. 104
  n.º 1 refers (`Law.Prazos.cpcEnd`): start day excluded, suspended in judicial holidays, end moved to a day the courts are
  open. The flag `runs` is true in the cases of art. 104 n.º 2, where the period runs during judicial holidays. Applying
  this to the police, the prison and the reinsertion services is a reading: art. 104 speaks of "actos processuais". The
  three months of art. 496 n.º 3 concern a placement outside the proceedings and follow the Civil Code (art. 279 c), e)).
* Where the text does not say when a period starts (494 n.º 3, 496 n.ºs 2 and 3), the start day is an input.
* 491-A n.º 3, "por cada dia ou fracção": detention is measured in minutes; each 24 hours, and any remainder, counts as one
  day. Paying only part of the fine (Código Penal art. 49 n.º 2) is not covered by this article and is not modelled.
* 500 n.º 5 extends only n.ºs 2 and 3 to foreign licences, so n.º 4 (retention) is taken not to apply to them. Código Penal
  art. 69 n.ºs 3 to 7 now covers part of the same ground. "Pelo período de tempo que durar a proibição" is read as "until
  the ban ends"; the reading "for as long as the ban lasts, counted from surrender" is compared with it.
* 511: amounts in cents. Claims are totals per class. The text orders a proportional split only inside the 4th class;
  nothing is assumed about the split inside the others.
* "Grave inconveniente", favourable conditions, interest of an inquiry, viability of a seizure and uselessness of a hearing
  for health reasons are `Bool` inputs.

## Findings
None. Two readings are compared: `retention_readings` (500 n.º 4) and `first_review_readings` (502 n.º 2 with Código Penal
art. 93 n.º 3).

## Left out
Art. 478 (triaged). The text attaches no consequence to a late remittance, plan, placement, dispatch or expert report; none is
invented.
-/

namespace Law.Acts.DL_78_1987.P005

open Law Law.Prazos

/-- Last day of a period of `n` days that starts on event day `s`, by the rules of civil procedure (art. 104 n.º 1 of the
Código de Processo Penal); `runs`: the period runs in judicial holidays (art. 104 n.º 2). -/
def term (C : Cal) (runs : Bool) (s n : Nat) : Nat := cpcEnd C runs s n

/-! ## Art. 491-A — payment of the fine to other bodies -/

/-- A convict facing subsidiary prison for an unpaid fine. -/
structure Payer where
  /-- wants to pay the fine ("pretenda pagar a multa") -/
  wantsToPay : Bool
  /-- "no momento da detenção para cumprimento da prisão subsidiária" -/
  atArrest : Bool
  /-- cannot pay in court "sem grave inconveniente" -/
  courtInconvenient : Bool
  /-- "quando o tribunal se encontre encerrado" -/
  courtClosed : Bool
  /-- is in a prison -/
  inPrison : Bool

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 1 (vigor 2010-04-10). Payment to the police: at the moment of arrest to serve
subsidiary prison, when the convict wants to pay but cannot do so in court without serious inconvenience. -/
def mayPayPolice (p : Payer) : Bool := p.wantsToPay && p.atArrest && p.courtInconvenient

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 2 (vigor 2010-04-10). Payment at the prison where the convict is: outside the
case of n.º 1, or when the court is closed. -/
def mayPayPrison (p : Payer) : Bool := p.wantsToPay && p.inPrison && (!mayPayPolice p || p.courtClosed)

/-- The two bodies, other than the court, that may take the payment. -/
inductive Collector | police | prison
  deriving DecidableEq

/-- How the payment is receipted. -/
inductive Receipt | onWarrantTriplicate | plain
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 491-A n.ºs 1 e 2 (vigor 2010-04-10). The police give a receipt "aposto no triplicado do
mandado"; the prison gives a receipt, with no form prescribed. -/
def receiptOf : Collector → Receipt
  | .police => .onWarrantTriplicate
  | .prison => .plain

/-- A convict in prison who wants to pay always has one of the two bodies to pay to. -/
theorem in_prison_can_always_pay (p : Payer) (hw : p.wantsToPay = true) (hp : p.inPrison = true) :
    (mayPayPolice p || mayPayPrison p) = true := by
  simp only [mayPayPrison, hw, hp]; cases mayPayPolice p <;> simp

/-- What n.º 3 requires the warrant to state, in cents. -/
structure Warrant where
  /-- amount of the fine -/
  fine : Option Nat
  /-- sum to deduct for each day or fraction of a day of detention -/
  perDay : Option Nat

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 3 (vigor 2010-04-10). The warrant must state both the amount of the fine and the
sum to deduct for each day or fraction in which the person was detained. -/
def Warrant.complete (w : Warrant) : Bool := w.fine.isSome && w.perDay.isSome

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 3 (vigor 2010-04-10). Days to deduct after `minutes` of detention: "por cada dia
ou fracção", so an incomplete day counts as one. -/
def daysOrFraction (minutes : Nat) : Nat := (minutes + 1439) / 1440

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 3 (vigor 2010-04-10). Sum to pay: the fine less the deduction for detention, never
below zero. `none` when the warrant lacks one of the two statements. -/
def amountDue (w : Warrant) (minutes : Nat) : Option Nat :=
  match w.fine, w.perDay with
  | some f, some d => some (f - d * daysOrFraction minutes)
  | _, _ => none

/-- The first minute of detention already earns the deduction of a whole day, and no more is earned until 24 hours pass. -/
theorem first_day_flat (m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 1440) : daysOrFraction m = 1 := by
  unfold daysOrFraction; omega

/-- Source: DL 78/1987 [corpo] art. 491-A n.º 4 (vigor 2010-04-10). "Nos 10 dias imediatos", the police or the prison sends or
delivers the sum received to the convicting court; `received` is the day of payment. -/
def remittanceDue (C : Cal) (runs : Bool) (received : Nat) : Nat := term C runs received 10

/-! ## Art. 494 — social reintegration plan -/

/-- The plan in the decision that suspends the prison sentence with probation. -/
inductive PlanInDecision | missing | toBeCompleted | full
  deriving DecidableEq

inductive PlanTask | drawUp | redraw
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 494 n.ºs 1 e 3 (vigor 2010-04-10). The decision suspending the sentence with probation must
contain the plan, which the court requests from the reinsertion services. When it does not, or the plan must be
completed, those services draw it up or redraw it. Without probation there is no plan. -/
def planTask (probation : Bool) (p : PlanInDecision) : Option PlanTask :=
  if probation then
    match p with
    | .missing => some .drawUp
    | .toBeCompleted => some .redraw
    | .full => none
  else none

/-- Source: DL 78/1987 [corpo] art. 494 n.º 2 (vigor 2010-04-10). The decision suspending the sentence with probation is
communicated to the reinsertion services once it is final ("uma vez transitada em julgado"). -/
def communicatedToServices (probation isFinal : Bool) : Bool := probation && isFinal

/-- Source: DL 78/1987 [corpo] art. 494 n.º 3 (vigor 2010-04-10). Last day for the services to draw up or redraw the plan: 30
days. The text does not say from when; `start` is that day (for instance the communication of n.º 2). -/
def planDue (C : Cal) (runs : Bool) (start : Nat) : Nat := term C runs start 30

/-- A plan drawn up or redrawn by the services under n.º 3. -/
structure ServicePlan where
  /-- "ouvido o condenado" -/
  convictHeard : Bool
  /-- day on which it was finished -/
  finished : Nat
  /-- submitted to the court for approval ("submetem-no à homologação do tribunal") -/
  submitted : Bool

/-- Source: DL 78/1987 [corpo] art. 494 n.º 3 (vigor 2010-04-10). The services did what n.º 3 asks: convict heard, plan finished
within the 30 days, and submitted to the court for approval. -/
def servicePlanRegular (C : Cal) (runs : Bool) (start : Nat) (p : ServicePlan) : Bool :=
  p.convictHeard && decide (p.finished ≤ planDue C runs start) && p.submitted

/-! ## Art. 496 — community work -/

/-- Source: DL 78/1987 [corpo] art. 496 n.ºs 1 e 2 (vigor 2007-09-15). If the court decides to apply community work it requests an
execution plan from the reinsertion services, which draw it up in 30 days. The text does not name the start day;
`requested` is the day of the request. `none`: community work is not applied, so no plan is requested. -/
def workPlanDue (C : Cal) (runs courtApplies : Bool) (requested : Nat) : Option Nat :=
  if courtApplies then some (term C runs requested 30) else none

inductive WorkNotified | reinsertionServices | hostEntity
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 496 n.º 3 (vigor 2007-09-15). Once final, the conviction is communicated to the reinsertion
services and to the entity for which the work is to be done. -/
def workNotified (isFinal : Bool) : List WorkNotified :=
  if isFinal then [.reinsertionServices, .hostEntity] else []

/-- Source: DL 78/1987 [corpo] art. 496 n.º 3 (vigor 2007-09-15). Last day for the reinsertion services to place the convict in the
job: "no prazo máximo de três meses". The text leaves open whether it runs from the day the conviction became final or
from its communication to the services; `start` is the day chosen. Months end on the corresponding day, and an end on a
Sunday or holiday moves on. -/
def placementDue (C : Cal) (start : Date) : Nat := roll (ccOpen C) (addMonths start 3).toDays

/-! ## Art. 500 — driving ban -/

/-- Source: DL 78/1987 [corpo] art. 500 n.º 1 (vigor 1999-01-01). A decision is communicated to the Direcção-Geral de Viação when it
orders a ban on driving motor vehicles. -/
def communicatedToDGV (ordersDrivingBan : Bool) : Bool := ordersDrivingBan

/-- Where the licence may be handed in (n.º 2). A police station sends it on to the court's secretaria. -/
inductive Place | secretaria | policeStation
  deriving DecidableEq

/-- What happened to the licence of the person banned. -/
structure Licence where
  /-- already seized in the proceedings -/
  alreadySeized : Bool
  /-- where and on which day the convict handed it in, if at all -/
  handedIn : Option (Place × Nat)

/-- Source: DL 78/1987 [corpo] art. 500 n.º 2 (vigor 1999-01-01). Last day to hand in the licence: 10 days from the day the sentence
became final (`final`). -/
def surrenderDue (C : Cal) (runs : Bool) (final : Nat) : Nat := term C runs final 10

/-- Source: DL 78/1987 [corpo] art. 500 n.ºs 2 e 5 (vigor 1999-01-01). The convict complied: the licence was already seized in the
proceedings, or was handed in at the court's secretaria or at any police station by the last day. The same holds for a
licence issued abroad. -/
def complied (C : Cal) (runs : Bool) (final : Nat) (l : Licence) : Bool :=
  l.alreadySeized ||
    match l.handedIn with
    | some (_, d) => decide (d ≤ surrenderDue C runs final)
    | none => false

/-- The licence is in official hands on day `today`. -/
def Licence.held (l : Licence) (today : Nat) : Bool :=
  l.alreadySeized || match l.handedIn with | some (_, d) => decide (d ≤ today) | none => false

/-- Source: DL 78/1987 [corpo] art. 500 n.ºs 3 e 5 (vigor 1999-01-01). The court orders the seizure of the licence, national or
foreign, when the period has ended without compliance. A licence handed in late is already held, so there is nothing left
to seize. -/
def seizureOrdered (C : Cal) (runs : Bool) (final today : Nat) (l : Licence) : Bool :=
  decide (surrenderDue C runs final < today) && !complied C runs final l && !l.held today

/-- What the secretaria does with the licence, or instead of holding it. -/
inductive Handling
  /-- n.º 4: kept in the secretaria while the ban lasts -/
  | retained
  /-- n.º 6, first sentence: sent to the Direcção-Geral de Viação for the ban to be noted on it -/
  | sentForAnnotation
  /-- n.º 6, second sentence: decision communicated, through the Direcção-Geral de Viação, to the competent body of the
  issuing country -/
  | issuingCountryTold
  /-- national licence that cannot be seized: the article has no rule -/
  | noRule
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 500 n.ºs 4 a 6 (vigor 1999-01-01). `obtained`: the licence was handed in or seized, or can be; false
means that seizure is not viable. -/
def handling (foreignLicence obtained : Bool) : Handling :=
  match foreignLicence, obtained with
  | false, true => .retained
  | false, false => .noRule
  | true, true => .sentForAnnotation
  | true, false => .issuingCountryTold

/-- Source: DL 78/1987 [corpo] art. 500 n.º 4 (vigor 1999-01-01). A national licence held since day `heldFrom` stays in the secretaria
while the ban lasts, `lastDay` being the last day of the ban. -/
def retainedOn (heldFrom lastDay today : Nat) : Bool := decide (heldFrom ≤ today) && decide (today ≤ lastDay)

/-- Source: DL 78/1987 [corpo] art. 500 n.º 4 (vigor 1999-01-01). After that period the licence is returned to its holder. -/
def returned (lastDay today : Nat) : Bool := decide (lastDay < today)

/-- Other reading of "pelo período de tempo que durar a proibição": a stay as long as the ban, counted from surrender. Last day of
retention for a ban that took effect on `final` and whose last day is `lastDay`. -/
def lastRetentionDayB (final heldFrom lastDay : Nat) : Nat := heldFrom + (lastDay - final)

/-- The ban takes effect when the decision becomes final (Código Penal art. 69 n.º 2), but the licence can be handed in up to 10
days later. On the second reading of n.º 4 the licence is then still held after the ban has ended, by exactly the delay in
handing it in; the two readings agree only if it is held from the first day. -/
theorem retention_readings (final heldFrom lastDay : Nat) (h1 : final ≤ heldFrom) (h2 : final ≤ lastDay) :
    lastRetentionDayB final heldFrom lastDay = lastDay + (heldFrom - final) ∧
    (lastRetentionDayB final heldFrom lastDay = lastDay ↔ heldFrom = final) := by
  unfold lastRetentionDayB; omega

/-! ## Art. 502 — communication of the sentence -/

inductive Recipient
  | tribunalExecucaoPenas | prisonServices | reinsertionServices | hostInstitution
  deriving DecidableEq

/-- A decision applying a security measure. -/
structure Measure where
  /-- the measure deprives of liberty ("medida de segurança privativa da liberdade") -/
  custodial : Bool
  /-- the measure is internment ("medida de segurança de internamento") -/
  internment : Bool
  /-- day on which the decision became final, if it did -/
  final : Option Nat
  /-- an appeal was lodged against it -/
  appealed : Bool
  /-- the defendant is deprived of liberty -/
  detained : Bool

/-- Source: DL 78/1987 [corpo] art. 502 n.º 1 (vigor 1995-12-03). Once a sentence applying a custodial security measure is final, the
Ministério Público sends a copy to four recipients within five days. Result: the recipients and the last day. -/
def dispatchFinal (C : Cal) (runs : Bool) (m : Measure) : Option (List Recipient × Nat) :=
  match m.custodial, m.final with
  | true, some t =>
      some ([.tribunalExecucaoPenas, .prisonServices, .reinsertionServices, .hostInstitution], term C runs t 5)
  | _, _ => none

/-- Source: DL 78/1987 [corpo] art. 502 n.º 3 (vigor 1995-12-03). On appeal against a decision applying internment, the defendant being
deprived of liberty, the Ministério Público sends a copy to the prison services, stating that an appeal was lodged. The
text sets no deadline. -/
def dispatchOnAppeal (m : Measure) : List Recipient :=
  if m.internment && m.appealed && m.detained then [.prisonServices] else []

/-- Source: DL 78/1987 [corpo] art. 502 n.º 2 (vigor 1995-12-03). The date the Ministério Público must state: the one calculated for
Código Penal art. 93 n.ºs 2 e 3, under which review is compulsory one year after the start of internment or the decision
that maintained it (`since`). Later changes are communicated too, that is, the date is recomputed from the new `since`. -/
def compulsoryReview (since : Date) : Date := addMonths since 12

/-- Source: DL 78/1987 [corpo] art. 502 n.º 2 (vigor 1995-12-03). Second reading of the date to state for the first review: because
Código Penal art. 93 n.º 3 reserves the minimum internment of art. 91 n.º 2 (three years, when `minimumApplies`), that
review waits for the end of the minimum. -/
def firstReviewAfterMinimum (minimumApplies : Bool) (start : Date) : Date :=
  if minimumApplies then addMonths start 36 else compulsoryReview start

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- The two readings give different first dates exactly when the three-year minimum applies; the second is then later. The choice
matters because art. 91 n.º 2 allows earlier release if compatible with legal order and social peace, which a review
after one year could establish. -/
theorem first_review_readings (minimumApplies : Bool) (start : Date) :
    compulsoryReview start < firstReviewAfterMinimum minimumApplies start ↔ minimumApplies = true := by
  cases minimumApplies
  · simp [firstReviewAfterMinimum]
    show ¬ (_ < _)
    exact Nat.lt_irrefl _
  · simp only [firstReviewAfterMinimum, if_true, iff_true]
    show Date.key _ < Date.key _
    have e1 : (start.m - 1 + 12) / 12 = (start.m - 1) / 12 + 1 := by omega
    have e2 : (start.m - 1 + 36) / 12 = (start.m - 1) / 12 + 3 := by omega
    have e3 : (start.m - 1 + 36) % 12 = (start.m - 1 + 12) % 12 := by omega
    have h := daysInMonth_le (start.y + ((start.m - 1) / 12 + 1)) ((start.m - 1 + 12) % 12 + 1)
    simp only [compulsoryReview, addMonths, Date.key, e1, e2, e3]
    omega

/-! ## Art. 504 — re-examination of the internment -/

/-- Source: DL 78/1987 [corpo] art. 504 n.º 1 (vigor 2010-04-10). When the re-examination "previsto no artigo 96.º do Código Penal" is
due: execution of the internment has not started and one year or more has passed since the decision that ordered it. -/
def reexaminationDue (decision today : Date) (executionStarted : Bool) : Bool :=
  !executionStarted && decide (addMonths decision 12 ≤ today)

/-- Source: DL 78/1987 [corpo] art. 504 n.º 1 a) (vigor 2010-04-10). The court orders a psychiatric or personality examination; the
report must reach it within 30 days, counted here from the order. `none`: no re-examination is due. -/
def expertReportDue (C : Cal) (runs due : Bool) (ordered : Nat) : Option Nat :=
  if due then some (term C runs ordered 30) else none

/-- Who prompts an inquiry. -/
inductive Initiative | court | ministerioPublico | internee | defender | other
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 504 n.º 1 b) (vigor 2010-04-10). In a re-examination the court orders, of its own motion or at the
request of the Ministério Público, the internee or the defender, the inquiries that appear of interest for the decision.
A request by anyone else does not count as one. -/
def inquiryOrdered (due ofInterest : Bool) (i : Initiative) : Bool := due && ofInterest && i != .other

/-- Source: DL 78/1987 [corpo] art. 504 n.º 2 (vigor 2010-04-10). The magistrate may (need not) request a social report when, after
assessing the psychiatric examination, conditions are found to be favourable. -/
def maySeekSocialReport (examinationAssessed favourable : Bool) : Bool := examinationAssessed && favourable

/-- Who was heard in the re-examination. -/
structure Hearing where
  ministerioPublico : Bool
  defender : Bool
  convict : Bool
  /-- the convict's state of health makes hearing them useless or unviable -/
  healthPreventsHearing : Bool

/-- Source: DL 78/1987 [corpo] art. 504 n.º 3 (vigor 2010-04-10). The Ministério Público, the defender and the convict are heard; only
the convict's presence may be dispensed with, and only for reasons of health. -/
def hearingRegular (h : Hearing) : Bool :=
  h.ministerioPublico && h.defender && (h.convict || h.healthPreventsHearing)

/-! ## Art. 511 — order of payments -/

/-- Claims on the proceeds, in cents: the total of each class, in the order of the article. -/
structure Claims where
  /-- 1.º "As multas penais e as coimas" -/
  fines : Nat
  /-- 2.º "A taxa de justiça" -/
  courtFee : Nat
  /-- 3.º charges settled in favour of the State and of the Instituto de Gestão Financeira e das Infra-Estruturas da Justiça -/
  stateCharges : Nat
  /-- 4.º "Os restantes encargos, proporcionalmente": each remaining charge -/
  otherCharges : List Nat
  /-- 5.º "As indemnizações" -/
  compensation : Nat
  /-- 6.º "A perda de bens ou do respetivo valor" -/
  forfeiture : Nat

inductive Rank | fines | courtFee | stateCharges | otherCharges | compensation | forfeiture
  deriving DecidableEq

/-- Total claimed in a class. -/
def Claims.claimed (c : Claims) : Rank → Nat
  | .fines => c.fines
  | .courtFee => c.courtFee
  | .stateCharges => c.stateCharges
  | .otherCharges => c.otherCharges.sum
  | .compensation => c.compensation
  | .forfeiture => c.forfeiture

/-- Source: DL 78/1987 [corpo] art. 511 (vigor 2026-09-01). What must be paid before a class: everything claimed in the classes listed
above it. -/
def Claims.ahead (c : Claims) : Rank → Nat
  | .fines => 0
  | .courtFee => c.fines
  | .stateCharges => c.fines + c.courtFee
  | .otherCharges => c.fines + c.courtFee + c.stateCharges
  | .compensation => c.fines + c.courtFee + c.stateCharges + c.otherCharges.sum
  | .forfeiture => c.fines + c.courtFee + c.stateCharges + c.otherCharges.sum + c.compensation

/-- Source: DL 78/1987 [corpo] art. 511 (vigor 2026-09-01). Paid to a class out of the proceeds: what is left after the classes above
it, up to its claims. -/
def paid (proceeds : Nat) (c : Claims) (r : Rank) : Nat := min (c.claimed r) (proceeds - c.ahead r)

/-- Source: DL 78/1987 [corpo] art. 511 4.º (vigor 2026-09-01). Share of one remaining charge `x`, "proporcionalmente", multiplied by the
total of the remaining charges (so that it is exact; the text gives no rounding): `x` times what the class receives. -/
def otherChargeShare (proceeds : Nat) (c : Claims) (x : Nat) : Nat := x * paid proceeds c .otherCharges

/-- The payments add up to the proceeds, or to all the claims if the proceeds exceed them. -/
theorem paid_total (p : Nat) (c : Claims) :
    paid p c .fines + paid p c .courtFee + paid p c .stateCharges + paid p c .otherCharges + paid p c .compensation
      + paid p c .forfeiture = min p (c.ahead .forfeiture + c.forfeiture) := by
  simp only [paid, Claims.claimed, Claims.ahead]; omega

/-- The proportional shares of the remaining charges exactly use up what the class receives. -/
theorem shares_total (p : Nat) (c : Claims) :
    (c.otherCharges.map (otherChargeShare p c)).sum = c.otherCharges.sum * paid p c .otherCharges := by
  have h : ∀ (k : Nat) (l : List Nat), (l.map (fun x => x * k)).sum = l.sum * k := by
    intro k l
    induction l with
    | nil => simp
    | cons a t ih => simp [ih, Nat.add_mul]
  exact h _ _

/-- The victims receive something exactly when the proceeds exceed all fines, coimas, court fees and charges; they are paid in full
only if the proceeds also cover the whole compensation. Forfeiture ranks after them and never reduces what they get. -/
theorem compensation_paid (p : Nat) (c : Claims) (h : 0 < c.compensation) :
    (0 < paid p c .compensation ↔ c.ahead .compensation < p) ∧
    (paid p c .compensation = c.compensation ↔ c.ahead .compensation + c.compensation ≤ p) := by
  simp only [paid, Claims.claimed]; omega

end Law.Acts.DL_78_1987.P005
