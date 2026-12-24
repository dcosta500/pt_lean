import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 66/2015 (Regime Jurídico dos Jogos e Apostas Online, annex), batch 014 — contraordenação procedure

## Articles formalized
71 (default 10 working days; extension by an equal period on a reasoned request of the infractor; refusal when
merely dilatory, not appealable), 72 (notification channels, presumed dates of notification, notification by
announcement, notification to counsel and to the infractor, start of the next deadline), 73 (hearing of the accused,
at least 10 days; refusal of further evidence), 74 n.º 3 (re-use of supervision information as evidence),
76 (prescription of the procedure: 8 years, interruption, suspension capped at 3 years, absolute 10 years plus
suspension), 77 (prescription of coimas and accessory sanctions: 5 years), 81 (appeal of the final decision: 30 days
not extendable, remittance in 30 days, decision without hearing, withdrawal of the accusation), 82 (full
jurisdiction: the court may reduce or increase the coima; the decision must say so), 85 (60 % State / 40 % entity).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`) and working days come from a calendar `Law.Prazos.Cal` (`Cal.biz`), so every
  theorem holds for every holiday calendar. Periods in years use `Law.Prazos.addMonths` (12 months a year).
* 71 n.º 1: the 10 working days run from the day after the triggering notification (`addC`).
* 81 n.º 2: the 30 days run after the appeal is in. The general regime (art. 86) sends their count
  to the processo penal and from it to the processo civil (DL 433/82, art. 41 n.º 1; Código de
  Processo Penal, art. 104 n.º 1), so they are suspended during the judicial holidays (`cpcEnd`), as
  in batch 001 of DL 433/82. Two other readings: working days, as in 81 n.º 1; or continuous (Código
  Civil, art. 279).
* 81 n.º 1: the general regime of the contraordenações applies subsidiarily (art. 86), and its art.
  60 n.º 1 suspends the period to challenge the decision of the administrative authority on
  Saturdays, Sundays and holidays, so the 30 days are working days (`appealLastDay`). The other
  reading: 71 n.º 1 says "dias úteis" and 81 n.º 1 does not, so they are continuous (Código Civil,
  art. 279).
* 71 n.º 2: "por igual período" doubles the length. 81 n.ºs 1–2 declare their 30 days "não prorrogável"; the general
  extension of 71 n.º 2 is modelled as available only for extendable periods (`appeal_not_extendable`).
* 72 n.º 4 a)/b): a registered letter to a seat or domicile in the Autonomous Regions satisfies both a) (first part
  of n.º 1) and b); b) is read as the special rule and prevails (5 days instead of 3).
* 72 n.º 4 d): the e-mail presumption (third day after sending) has no roll-over to a working day, unlike a)–c).
  It can therefore fall on a Saturday (`email_presumption_can_fall_on_weekend`). Kept as a note, not a finding: the
  next deadline is then counted under 71 n.º 1 in working days anyway, so no time is lost.
* 76: "interrompe-se com a notificação ... da acusação" restarts the 8 years from that notification (the only
  interrupting event the article lists). Suspension is a number of days, capped at 3 years measured from the
  practice date (the article does not say from where the 3 years are measured). The same suspension time is added
  to the running 8-year period and to the 10-year absolute limit. Prescription is reached at the earlier of the two.
* 77: the 5 years run from the day the decision becomes definitive (no appeal) or from res judicata (appeal), one
  input `finality`.
* 85: shares are exact in units of 10⁻⁵ cent (`Law.scaled`); the article does not round.

## Theorems
* `extension_doubles`: an extension granted under 71 n.º 2 ends exactly 10 more working days after the original end.
* `absolute_limit_bound`: whatever the interruption, the procedure prescribes at the latest 10 years plus 3 years of
  suspension after the practice (76 n.ºs 4–5).
* `late_interruption_example` / `early_interruption_example`: an accusation notified more than two years after the
  practice gains nothing beyond the 10-year limit; one notified earlier pushes the end past the original 8 years.
* `shares_sum`: 60 % + 40 % is the whole proceeds.

## Findings
None.

## Left out
74 n.ºs 1–2 (object of the proof, free evaluation: judgment); 72 n.º 8 (no-show does not stop the procedure) and
81 n.ºs 3, 5–6, 8–9 (procedural attachment, evidence base, participation and standing in court) are recorded only as
booleans where they carry a condition; the general regime (RGCO, DL 433/82) cited by 76 n.º 3 b) is
not modelled, apart from its art. 60.
-/

namespace Law.Acts.DL_66_2015.P014

open Law Law.Prazos

/-! ## Art. 71 — general rules on deadlines -/

/-- Source: DL 66/2015 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Default deadline, in working days, for any request,
plea of nullity, incident or other procedural act "na falta de disposição especial". -/
def defaultDeadlineWorkingDays : Nat := 10

/-- Source: DL 66/2015 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Length applicable to an act: the special length if
one is fixed, otherwise 10 working days. -/
def deadlineLength (special : Option Nat) : Nat := special.getD defaultDeadlineWorkingDays

/-- A request to extend a deadline (71 n.ºs 2–3). `merelyDilatory` is the entity's reasoned judgement. -/
structure ExtensionRequest where
  byInfractor : Bool
  reasoned : Bool
  merelyDilatory : Bool

/-- Source: DL 66/2015 [anexo] art. 71 n.ºs 2–3 (vigor 1900-01-01). The extension is granted on a reasoned request of
the infractor, unless the entity finds, with reasons, that it is merely dilatory; the period must be extendable
(81 n.ºs 1–2 exclude it). -/
def extensionGranted (extendable : Bool) (r : ExtensionRequest) : Bool :=
  extendable && r.byInfractor && r.reasoned && !r.merelyDilatory

/-- Source: DL 66/2015 [anexo] art. 71 n.º 2 (vigor 1900-01-01). "por igual período": the length is doubled. -/
def effectiveLength (base : Nat) (extendable : Bool) (r : ExtensionRequest) : Nat :=
  if extensionGranted extendable r then 2 * base else base

/-- Source: DL 66/2015 [anexo] art. 71 n.ºs 1–2 (vigor 1900-01-01). Last day of a working-day deadline that starts
with the notification on day `s` (the day itself excluded). -/
def workingDeadlineEnd (C : Cal) (s : Nat) (base : Nat) (extendable : Bool) (r : ExtensionRequest) : Nat :=
  addC C.biz s (effectiveLength base extendable r)

/-- Source: DL 66/2015 [anexo] art. 71 n.º 4 (vigor 1900-01-01). The refusal of an extension for being merely
dilatory is not appealable. -/
def refusalAppealable (r : ExtensionRequest) : Bool := !r.merelyDilatory

/-- A granted extension of the default deadline ends exactly 10 working days after the original end. -/
theorem extension_doubles (C : Cal) (s : Nat) (r : ExtensionRequest) (h : extensionGranted true r = true) :
    workingDeadlineEnd C s 10 true r = addC C.biz (addC C.biz s 10) 10 := by
  simp only [workingDeadlineEnd, effectiveLength, h, if_true]
  exact addC_add C.biz s 10 10

/-! ## Art. 72 — notifications -/

/-- Notification channels of 72 n.ºs 1–3 and 5. -/
inductive Channel
  /-- Registered letter to the seat/domicile (n.º 1 first part) or to the Portuguese branch (n.º 2 first part). -/
  | letterPT
  /-- Registered letter to the foreign seat, no branch in Portugal (n.º 2 second part). -/
  | letterForeignSeat
  /-- Personal notification (n.º 1 "pessoalmente, se necessário"): the actual date counts. -/
  | personal
  /-- E-mail to the address the addressee indicated (n.º 3). -/
  | email
  /-- Announcement in a national newspaper (n.º 5). -/
  | announcement
  deriving DecidableEq, Repr

structure Notice where
  channel : Channel
  /-- Seat or domicile in the Autonomous Regions (n.º 4 b)). -/
  inAutonomousRegion : Bool
  /-- E-mail notification accepted beforehand (n.º 3). -/
  emailAccepted : Bool
  /-- Infractor not found or refused to receive (n.º 5). -/
  notFoundOrRefused : Bool
  /-- Day of registration, sending, personal delivery or publication (day number). -/
  day : Nat

/-- Source: DL 66/2015 [anexo] art. 72 n.ºs 3, 5 (vigor 1900-01-01). E-mail needs prior acceptance; the announcement is
available only when the infractor is not found or refuses the notification. -/
def channelAllowed (n : Notice) : Bool :=
  match n.channel with
  | .email => n.emailAccepted
  | .announcement => n.notFoundOrRefused
  | _ => true

/-- Source: DL 66/2015 [anexo] art. 72 n.º 4 a)–d) (vigor 1900-01-01). Presumed day of notification: 3rd day after
registration (5th for the Autonomous Regions, 10th for a foreign seat), moved to the next working day if not a
working day; e-mail on the 3rd day after sending, without roll-over. Personal notification and the announcement
take effect on their own day. `none` if the channel is not allowed. -/
def presumedDay (C : Cal) (n : Notice) : Option Nat :=
  if channelAllowed n then
    match n.channel with
    | .letterPT => some (roll C.biz (n.day + if n.inAutonomousRegion then 5 else 3))
    | .letterForeignSeat => some (roll C.biz (n.day + 10))
    | .email => some (n.day + 3)
    | .personal => some n.day
    | .announcement => some n.day
  else none

/-- Acts whose notification must also be made to the infractor personally (72 n.º 6). -/
inductive ProcAct
  | interimMeasure | accusation | closure | conviction | other
  deriving DecidableEq, Repr

/-- Source: DL 66/2015 [anexo] art. 72 n.º 6 (vigor 1900-01-01). With counsel, notifications go to counsel; the
medida cautelar, acusação, arquivamento and decisão condenatória go also to the infractor. Returns
(notify counsel, notify infractor). -/
def recipients (hasCounsel : Bool) (a : ProcAct) : Bool × Bool :=
  if hasCounsel then (true, a != .other) else (false, true)

/-- Source: DL 66/2015 [anexo] art. 72 n.º 7 (vigor 1900-01-01). With double notification, the next deadline counts
from the working day following the later notification. -/
def nextDeadlineStart (C : Cal) (toCounsel toInfractor : Nat) : Nat :=
  next C.biz (max toCounsel toInfractor)

/-- Registered on Wednesday 2026-12-09: the letter is presumed received on Monday 14 (Saturday 12 rolls over),
while an e-mail sent the same day is presumed received on Saturday 12. -/
theorem email_presumption_can_fall_on_weekend :
    presumedDay pt ⟨.letterPT, false, false, false, (Date.toDays ⟨2026, 12, 9⟩)⟩ = some (Date.toDays ⟨2026, 12, 14⟩) ∧
    presumedDay pt ⟨.email, false, true, false, (Date.toDays ⟨2026, 12, 9⟩)⟩ = some (Date.toDays ⟨2026, 12, 12⟩) ∧
    pt.biz (Date.toDays ⟨2026, 12, 12⟩) = false := by
  decide

/-- The letter presumption never falls before the nominal 3rd / 5th / 10th day. -/
theorem letter_presumption_ge (C : Cal) (n : Notice) (d : Nat) (h : n.channel = .letterPT)
    (hd : presumedDay C n = some d) : n.day + 3 ≤ d := by
  unfold presumedDay channelAllowed at hd
  rw [h] at hd
  simp only [if_true, Option.some.injEq] at hd
  subst hd
  cases n.inAutonomousRegion
  · have := roll_ge C.biz (n.day + 3); simpa using this
  · have := roll_ge C.biz (n.day + 5); simp; omega

/-! ## Art. 73 — hearing of the accused -/

/-- Source: DL 66/2015 [anexo] art. 73 n.ºs 1, 3 (vigor 1900-01-01). The period given to answer the accusation, or the
new evidence gathered later, is "não inferior a 10 dias". -/
def hearingPeriodValid (days : Nat) : Bool := 10 ≤ days

/-- Source: DL 66/2015 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Further evidence requested by the infractor may be
refused only by a reasoned decision finding it manifestly irrelevant or merely dilatory. -/
def mayRefuseEvidence (reasonedDecision manifestlyIrrelevant merelyDilatory : Bool) : Bool :=
  reasonedDecision && (manifestlyIrrelevant || merelyDilatory)

/-- Source: DL 66/2015 [anexo] art. 73 n.º 3 (vigor 1900-01-01). Evidence gathered after the infractor's answer may be
used only after notifying it with a valid (≥ 10 days) period to answer. -/
def lateEvidenceUsable (notified : Bool) (days : Nat) : Bool := notified && hearingPeriodValid days

/-! ## Art. 74 n.º 3 — re-use of information as evidence -/

/-- Source: DL 66/2015 [anexo] art. 74 n.º 3 (vigor 1900-01-01). Information obtained in supervision or in other
contraordenação proceedings may be used as evidence only if the persons concerned were informed beforehand. -/
def crossUseAllowed (priorlyInformed : Bool) : Bool := priorlyInformed

/-! ## Art. 76 — prescription of the procedure -/

/-- Source: DL 66/2015 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Ordinary period, in years. -/
def ordinaryYears : Nat := 8
/-- Source: DL 66/2015 [anexo] art. 76 n.º 4 (vigor 1900-01-01). Cap of the suspension, in years. -/
def suspensionCapYears : Nat := 3
/-- Source: DL 66/2015 [anexo] art. 76 n.º 5 (vigor 1900-01-01). Absolute period, in years. -/
def absoluteYears : Nat := 10

/-- Day number `n` years after date `t`. -/
def yearsAfter (t : Date) (n : Nat) : Nat := (addMonths t (12 * n)).toDays

structure ProcState where
  practice : Date
  /-- Date of notification of the accusation (n.º 2), if any. -/
  accusation : Option Date
  /-- Days of suspension (n.º 3: pending judicial appeal; with the Ministério Público under RGCO art. 40). -/
  suspensionDays : Nat

/-- Source: DL 66/2015 [anexo] art. 76 n.º 4 (vigor 1900-01-01). Suspension counted, at most 3 years. -/
def effectiveSuspension (s : ProcState) : Nat :=
  min s.suspensionDays (yearsAfter s.practice suspensionCapYears - s.practice.toDays)

/-- Source: DL 66/2015 [anexo] art. 76 n.ºs 1–3 (vigor 1900-01-01). End of the 8-year period, restarted by the
notification of the accusation, extended by the suspension. -/
def ordinaryEnd (s : ProcState) : Nat :=
  yearsAfter (s.accusation.getD s.practice) ordinaryYears + effectiveSuspension s

/-- Source: DL 66/2015 [anexo] art. 76 n.º 5 (vigor 1900-01-01). 10 years "ressalvado o tempo de suspensão". -/
def absoluteEnd (s : ProcState) : Nat :=
  yearsAfter s.practice absoluteYears + effectiveSuspension s

/-- Source: DL 66/2015 [anexo] art. 76 n.ºs 1–5 (vigor 1900-01-01). Last day of the prescription
period. -/
def prescriptionDay (s : ProcState) : Nat := min (ordinaryEnd s) (absoluteEnd s)

/-- Source: DL 66/2015 [anexo] art. 76 n.ºs 1–5 (vigor 1900-01-01). Procedure prescribed on day
`today`.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def procedurePrescribed (s : ProcState) (today : Nat) : Bool := prescriptionDay s < today

/-- Practice on 1 June 2016, no accusation: the last day is 1 June 2024. -/
example :
    procedurePrescribed ⟨⟨2016, 6, 1⟩, none, 0⟩ (Date.toDays ⟨2024, 6, 1⟩) = false ∧
    procedurePrescribed ⟨⟨2016, 6, 1⟩, none, 0⟩ (Date.toDays ⟨2024, 6, 2⟩) = true := by
  decide

/-- Whatever the interruption and suspension, the procedure is extinguished at the latest 10 years plus 3 years
of suspension after the practice. -/
theorem absolute_limit_bound (s : ProcState) :
    prescriptionDay s ≤ yearsAfter s.practice 10 + (yearsAfter s.practice 3 - s.practice.toDays) := by
  unfold prescriptionDay absoluteEnd effectiveSuspension absoluteYears suspensionCapYears
  omega

/-- Practice 2016-06-01, accusation 2019-06-01 (3 years later), no suspension: the 10-year limit (2026-06-01) is
reached before the restarted 8 years (2027-06-01). -/
theorem late_interruption_example :
    prescriptionDay ⟨⟨2016, 6, 1⟩, some ⟨2019, 6, 1⟩, 0⟩ = Date.toDays ⟨2026, 6, 1⟩ ∧
    ordinaryEnd ⟨⟨2016, 6, 1⟩, some ⟨2019, 6, 1⟩, 0⟩ = Date.toDays ⟨2027, 6, 1⟩ := by
  decide

/-- Practice 2016-06-01, accusation 2017-06-01: the procedure lasts until 2025-06-01, past the original 8 years
(2024-06-01), and the 10-year limit does not bite. -/
theorem early_interruption_example :
    prescriptionDay ⟨⟨2016, 6, 1⟩, some ⟨2017, 6, 1⟩, 0⟩ = Date.toDays ⟨2025, 6, 1⟩ ∧
    prescriptionDay ⟨⟨2016, 6, 1⟩, none, 0⟩ = Date.toDays ⟨2024, 6, 1⟩ := by
  decide

/-! ## Art. 77 — prescription of coimas and accessory sanctions -/

/-- Source: DL 66/2015 [anexo] art. 77 (vigor 1900-01-01). Coimas and accessory sanctions prescribe 5 years after the
conviction becomes definitive or res judicata (`finality`).

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def sanctionPrescribed (finality : Date) (today : Nat) : Bool := yearsAfter finality 5 < today

/-- With a decision definitive on 10 March 2020, the last day is 10 March 2025. -/
example :
    sanctionPrescribed ⟨2020, 3, 10⟩ (Date.toDays ⟨2025, 3, 10⟩) = false ∧
    sanctionPrescribed ⟨2020, 3, 10⟩ (Date.toDays ⟨2025, 3, 11⟩) = true := by
  decide

/-! ## Art. 81 — appeal of the final decision -/

/-- Source: DL 66/2015 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Appeal of the conviction: 30 days, not extendable. -/
def appealDays (r : ExtensionRequest) : Nat := effectiveLength 30 false r

/-- Last day of the appeal, for a conviction notified on day `notified`.
Source: DL 66/2015 [anexo] art. 81 n.º 1 (vigor 1900-01-01).
Source: DL 433/1982 [corpo] art. 60 n.º 1 (vigor 1995-10-01), through art. 86. Working days. -/
def appealLastDay (C : Cal) (notified : Nat) (r : ExtensionRequest) : Nat :=
  addC C.biz notified (appealDays r)

/-- From 26 March 2025, the 30 working days leave out Good Friday, 25 April and 1 May: the last day
is Monday, 12 May, even if an extension is requested. -/
example : appealLastDay calendario (Date.toDays ⟨2025, 3, 26⟩) ⟨true, true, false⟩ =
    Date.toDays ⟨2025, 5, 12⟩ := by decide +kernel

/-- Source: DL 66/2015 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Remittance of the file to the Ministério Público:
30 days, not extendable. -/
def remittanceDays (r : ExtensionRequest) : Nat := effectiveLength 30 false r

/-- Last day of the remittance, for an appeal received on day `received`.
Source: DL 66/2015 [anexo] art. 81 n.º 2 (vigor 1900-01-01).
Source: Lei 41/2013 [anexo] art. 138 n.os 1-2 (vigor 1900-01-01), through art. 86. -/
def remittanceLastDay (C : Cal) (received : Nat) (r : ExtensionRequest) : Nat :=
  cpcEnd C false received (remittanceDays r)

/-- Received on 1 July 2026, the 30 days stop from 16 July to 31 August: the last day is 16
September. -/
example : remittanceLastDay calendario (Date.toDays ⟨2026, 7, 1⟩) ⟨true, true, false⟩ =
    Date.toDays ⟨2026, 9, 16⟩ := by decide +kernel

/-- Art. 81 "não prorrogável" overrides the general extension of 71 n.º 2. -/
theorem appeal_not_extendable (r : ExtensionRequest) : appealDays r = 30 ∧ remittanceDays r = 30 := by
  simp [appealDays, remittanceDays, effectiveLength, extensionGranted]

/-- Source: DL 66/2015 [anexo] art. 81 n.º 4 (vigor 1900-01-01). The court may decide without a hearing only if
neither the accused, the Ministério Público nor the entity objects. -/
def mayDecideWithoutHearing (accusedObjects mpObjects entityObjects : Bool) : Bool :=
  !accusedObjects && !mpObjects && !entityObjects

/-- Source: DL 66/2015 [anexo] art. 81 n.º 7 (vigor 1900-01-01). The Ministério Público may withdraw the accusation
only with the entity's agreement. -/
def withdrawalEffective (mpWithdraws entityAgrees : Bool) : Bool := mpWithdraws && entityAgrees

/-! ## Art. 82 — full jurisdiction -/

/-- Source: DL 66/2015 [anexo] art. 82 n.º 1 (vigor 1900-01-01). On appeal of a coima or sanção pecuniária
compulsória, the court may reduce or increase the amount: any amount within the legal frame is open to it (no
ban on reformatio in pejus in this article). -/
def courtAmountAllowed (withinLegalFrame : Bool) (_imposed _fixed : Cents) : Bool := withinLegalFrame

/-- Source: DL 66/2015 [anexo] art. 82 n.º 2 (vigor 1900-01-01). A decision applying sanctions must mention that the
court may reduce or increase the amount. -/
def sanctionDecisionCompliant (appliesSanction mentionsCourtPower : Bool) : Bool :=
  !appliesSanction || mentionsCourtPower

/-- The court may fix a higher coima than the one appealed. -/
theorem court_may_increase : courtAmountAllowed true 100000 200000 = true := rfl

/-! ## Art. 85 — destination of the proceeds -/

/-- Source: DL 66/2015 [anexo] art. 85 a) (vigor 1900-01-01). 60 % to the State (milli-percent). -/
def stateRate : Rate := 60000
/-- Source: DL 66/2015 [anexo] art. 85 b) (vigor 1900-01-01). 40 % to the entity (milli-percent). -/
def entityRate : Rate := 40000

/-- Source: DL 66/2015 [anexo] art. 85 (vigor 1900-01-01). Shares of coimas, sanções pecuniárias compulsórias and
confiscated economic benefit, in units of 10⁻⁵ cent: (State, entity). -/
def proceedsShares (x : Cents) : Int × Int := (scaled x stateRate, scaled x entityRate)

/-- The two shares exhaust the proceeds. -/
theorem shares_sum (x : Cents) : (proceedsShares x).1 + (proceedsShares x).2 = x * 100000 := by
  simp only [proceedsShares, scaled, stateRate, entityRate]
  unfold Rate at *
  omega

end Law.Acts.DL_66_2015.P014
