import Law.Common

/-!
# Decreto-Lei n.º 130-A/2001 (comissões para a dissuasão da toxicodependência) — batch 007

Articles formalized (context `corpo`): 3, 5, 9, 11, 13, 14, 18, 19, 23, 29, 30, 33, 37, 40.
Nothing triaged (`results/triage/DL_130_A_2001_007.jsonl` is empty).

## Modelling choices and readings
* Periods in hours (art. 9 n.º 2 "trinta e seis horas", art. 11 n.º 1 and 5 "setenta e duas horas", art. 14 n.º 4
  "vinte e quatro horas") take the elapsed hours since the trigger as input; the deadline hour itself counts.
* Periods in days take the elapsed days since the trigger as input (`Nat`). The statute does not say whether days
  are calendar or working days nor how they are counted; we read them as continuous days, last day included.
* Art. 3 n.º 1: "três anos, contados da data do efetivo início de funções" is `addYears start 3` (same day and
  month; last day of month if it does not exist). N.º 2: renewal "por idênticos períodos" has no limit on renewals.
* Art. 5 n.º 2: the renunciation takes effect when the 30-day period from its written communication ends
  (`addDays communication 30`), regardless of when the replacement is completed. N.º 3: a member appointed in
  replacement gets a full three-year term, not the remainder of the predecessor's term (as the text says).
* Art. 11 n.º 4: whether a date moved by the commission must still fall within the 72 hours of n.º 1 is not said;
  the 72-hour check is applied only to the date fixed by the police (`presentationWithinDeadline`).
* Art. 13 n.º 3: the president's "prazo razoável" is an input `p` with `p ≤ 15`; n.º 5 "Esgotado o prazo" means
  more than `p` days have elapsed.
* Art. 14 n.º 9 and 10: exceptional, reasoned cases are a `Bool` input that lifts both limits (n.º 10 refers to the
  "parte final do n.º 9"). The 35-day limit counts from an unstated start; it is an elapsed-days input.
  `art14_suspensions_can_exceed_35` shows that the 30-day diagnostic limit plus the two 3-day suspensions of
  art. 18 n.º 3 and 19 n.º 3, if run one after the other, exceed 35 days; nothing makes them cumulative, so this is
  recorded as a note, not a finding.
* Art. 23 n.º 2 and art. 37 n.º 1: periodic reporting "de três em três meses" / "Trimestralmente" is checked as: the
  gap between consecutive reports is at most 3 months (`monthsBetween ≤ 3`, month granularity).
* Art. 30 n.º 3: conversion of an unpaid coima into community service: unpaid 10 days after trânsito em julgado,
  promoted within 5 days of the police communication, and accepted by the person ("poderá": discretionary, so an
  input). N.º 4: the hours fixed must not collide with work, school or training (`Bool` input).
* Art. 33 n.º 2 a): at least five days and at least forty hours per week.
* Art. 40 n.º 2: for a minor, interdito or inabilitado the "ou" is read as substitution: only the parent or legal
  representative may apply, not the incapable person. N.º 3: 10-day issuing period.

## Findings
None.

## Left out
Art. 9 n.º 1 and 3 (content of the auto, safeguarding evidence), art. 11 n.º 2, 3, 6, art. 13 n.º 1 and 6,
art. 14 n.º 1 to 3, 5, 7, 8, 11, art. 18 n.º 1 and 2, art. 19 n.º 1, 2, 5, art. 23 n.º 1 (choice of public or private
unit, costs), art. 29 n.º 2 (content of a suspension decision under Lei 30/2000), art. 30 n.º 1 and 2, art. 33 n.º 1,
2 b) and 3, art. 37 n.º 2, art. 40 n.º 1: descriptive, organisational or references with no decidable condition.
-/

namespace Law.Acts.DL_130_A_2001.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Whole months from `a` to `b` by calendar month (day of month ignored). -/
def monthsBetween (a b : Date) : Int :=
  ((b.y : Int) * 12 + b.m) - ((a.y : Int) * 12 + a.m)

/-! ## Art. 3 — Term of office -/

/-- Source: DL 130-A/2001 [corpo] art. 3 n.º 1 (vigor 2023-11-01). Term of a commission member: three years counted
from the effective start of functions. -/
def termYears : Nat := 3

/-- Source: DL 130-A/2001 [corpo] art. 3 n.º 1 (vigor 2023-11-01). End date of a term (or of a renewed term
started at `start`). -/
def termEnd (start : Date) : Date := addYears start termYears

/-- Source: DL 130-A/2001 [corpo] art. 3 n.º 2 (vigor 2023-11-01). End of the term after `k` renewals "por idênticos
períodos" (no cap on renewals): each renewal adds three years. -/
def termEndAfterRenewals (start : Date) (k : Nat) : Date := addYears start (termYears * (k + 1))

theorem termEnd_after_start (s : Date) (hd : s.d ≤ 31) : s < termEnd s := by
  show s.key < (termEnd s).key
  simp only [Date.key, termEnd, addYears, termYears]
  omega

/-! ## Art. 5 — Early cessation -/

/-- Grounds of art. 5 n.º 1 a) to f). -/
inductive CessationGround
  | deathOrPermanentIncapacity   -- a)
  | renunciation                 -- b)
  | judicialOrMPAppointment      -- c)
  | electedDeputyOrCabinet       -- d)
  | governmentAppointment        -- e)
  | disciplinaryOrCriminalDismissal  -- f) demissão / aposentação compulsiva
  deriving DecidableEq, Repr

/-- Source: DL 130-A/2001 [corpo] art. 5 n.º 1 (vigor 2023-11-01). Office ends before the art. 3 n.º 1 term when any
listed ground occurs (`f` only when imposed in disciplinary or criminal proceedings, built into the constructor). -/
def ceasesEarly (grounds : List CessationGround) : Bool := !grounds.isEmpty

/-- Source: DL 130-A/2001 [corpo] art. 5 n.º 2 (vigor 2023-11-01). The renunciation needs no acceptance; it is
communicated in writing to the health minister and takes effect when the 30-day replacement period ends. -/
def renunciationPeriodDays : Nat := 30

/-- Source: DL 130-A/2001 [corpo] art. 5 n.º 2 (vigor 2023-11-01). Date the renunciation produces effects. -/
def renunciationEffective (communication : Date) : Date := communication.addDays renunciationPeriodDays

/-- Source: DL 130-A/2001 [corpo] art. 5 n.º 2 (vigor 2023-11-01). The renunciation is valid iff communicated in
writing; acceptance is irrelevant. -/
def renunciationValid (writtenCommunication _accepted : Bool) : Bool := writtenCommunication

/-- Source: DL 130-A/2001 [corpo] art. 5 n.º 3 (vigor 2023-11-01). A member appointed in replacement serves a full
art. 3 n.º 1 term from their own start, not the predecessor's remainder. -/
def replacementTermEnd (replacementStart : Date) : Date := termEnd replacementStart

theorem renunciation_not_acceptance_dependent (w a b : Bool) :
    renunciationValid w a = renunciationValid w b := rfl

/-! ## Art. 9 — Police report -/

/-- Source: DL 130-A/2001 [corpo] art. 9 n.º 2 (vigor 2011-12-01). The signed auto must reach the commission within
36 hours of the occurrence. -/
def autoReceivedInTime (hoursSinceOccurrence : Nat) (signed : Bool) : Bool :=
  signed && hoursSinceOccurrence ≤ 36

/-- Source: DL 130-A/2001 [corpo] art. 9 n.º 4 (vigor 2011-12-01). Detention for identification is permitted only
when the suspect cannot be identified, or their domicile known, at the place and time of the act. -/
def detentionPermitted (identifiedOnSpot domicileKnownOnSpot : Bool) : Bool :=
  !(identifiedOnSpot && domicileKnownOnSpot)

/-- Source: DL 130-A/2001 [corpo] art. 9 n.º 5 (vigor 2011-12-01). A person so detained may phone a relative and a
lawyer of their choice. -/
def phoneRightApplies (detainedUnderN4 : Bool) : Bool := detainedUnderN4

/-! ## Art. 11 — Notification to appear -/

/-- Source: DL 130-A/2001 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The presentation fixed by the police must occur
no later than 72 hours after the occurrence. -/
def presentationWithinDeadline (hoursAfterOccurrence : Nat) : Bool := hoursAfterOccurrence ≤ 72

/-- Source: DL 130-A/2001 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The commission may move the date only on agenda
difficulty and if the suspect or representative can still be notified in time. -/
def commissionMayReschedule (autoReceived agendaDifficulty notifiableInTime : Bool) : Bool :=
  autoReceived && agendaDifficulty && notifiableInTime

/-- Source: DL 130-A/2001 [corpo] art. 11 n.º 5 (vigor 1900-01-01). A copy of the auto also goes to the commission of
a provisional domicile in another commission's area where the suspect stays more than 72 hours. -/
def copyToProvisionalCommission (provisionalInOtherArea : Bool) (stayHours : Nat) : Bool :=
  provisionalInOtherArea && stayHours > 72

/-- Source: DL 130-A/2001 [corpo] art. 11 n.º 7 (vigor 1900-01-01). After internment, the guia sets presentation for
the first working day after discharge (`isWorkingDay` given by the caller, searched up to `bound` days). -/
def presentationAfterDischarge (isWorkingDay : Date → Bool) (discharge : Date) (bound : Nat) : Option Date :=
  ((List.range bound).map (fun k => discharge.addDays (k + 1))).find? isWorkingDay

theorem presentationAfterDischarge_after (w : Date → Bool) (t : Date) (b : Nat) (r : Date)
    (h : presentationAfterDischarge w t b = some r) : w r = true := by
  unfold presentationAfterDischarge at h
  exact List.find?_some h

/-! ## Art. 13 — Hearing, non-appearance -/

/-- Source: DL 130-A/2001 [corpo] art. 13 n.º 3 (vigor 1900-01-01). After 30 minutes' suspension, the president may
set a reasonable period for appearance not exceeding 15 days. -/
def appearancePeriodValid (p : Nat) : Bool := p ≤ 15

/-- Source: DL 130-A/2001 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Diligências start only after a 30-minute wait. -/
def diligencesMayStart (minutesLate : Nat) (absent : Bool) : Bool := absent && minutesLate ≥ 30

/-- Source: DL 130-A/2001 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Once the n.º 3 period is exhausted, the commission
may dispense with the in-person hearing (defence must still be offered). -/
def mayDispenseInPersonHearing (p daysElapsed : Nat) (stillAbsent : Bool) : Bool :=
  appearancePeriodValid p && stillAbsent && daysElapsed > p

/-- Source: DL 130-A/2001 [corpo] art. 13 n.º 4 (vigor 1900-01-01). The hearing cannot be adjourned on the ground
that no defender has been appointed or constituted. -/
def adjournmentGroundAdmissible (groundIsLackOfDefender : Bool) : Bool := !groundIsLackOfDefender

theorem dispense_never_before_day_16 (p d : Nat) (a : Bool)
    (h : mayDispenseInPersonHearing p d a = true) (hd : d ≤ 15) : p < 15 := by
  simp [mayDispenseInPersonHearing, appearancePeriodValid] at h
  omega

/-! ## Art. 14 — Conduct of the hearing -/

/-- Source: DL 130-A/2001 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The original file goes to the competent commission
within 24 hours. -/
def fileTransferredInTime (hours : Nat) : Bool := hours ≤ 24

/-- Outcome for a suspect found to be under 16 (art. 14 n.º 6). -/
structure MinorOutcome where
  healthSupport : Bool
  registerOffence : Bool
  statisticalCommunication : Bool
  deriving DecidableEq, Repr

/-- Source: DL 130-A/2001 [corpo] art. 14 n.º 6 (vigor 1900-01-01). Under 16: public-health support if the
representative agrees in writing; never registered as contra-ordenação; communicated for statistics only. -/
def minorOutcome (age : Nat) (writtenConsent : Bool) : Option MinorOutcome :=
  if age < 16 then some ⟨writtenConsent, false, true⟩ else none

/-- Source: DL 130-A/2001 [corpo] art. 14 n.º 9 (vigor 1900-01-01). Diagnosis and examinations within 30 days, except
exceptional reasoned cases. -/
def diagnosisInTime (days : Nat) (exceptionalReasoned : Bool) : Bool := exceptionalReasoned || days ≤ 30

/-- Source: DL 130-A/2001 [corpo] art. 14 n.º 10 (vigor 1900-01-01). The hearing may not exceed 35 days, except in
the case of the final part of n.º 9. -/
def hearingInTime (days : Nat) (exceptionalReasoned : Bool) : Bool := exceptionalReasoned || days ≤ 35

theorem minor_never_registered (a : Nat) (c : Bool) (o : MinorOutcome)
    (h : minorOutcome a c = some o) : o.registerOffence = false := by
  unfold minorOutcome at h; split at h <;> simp_all; cases h; rfl

/-- Note (not a finding): sequential maximal diagnostics (art. 14 n.º 9) and the two 3-day suspensions
(art. 18 n.º 3, art. 19 n.º 3) would exceed the 35-day limit of art. 14 n.º 10. -/
theorem art14_suspensions_can_exceed_35 :
    diagnosisInTime 30 false = true ∧ hearingInTime (30 + 3 + 3) false = false := by decide

/-! ## Art. 18 and 19 — Officer's statement, therapist -/

/-- Source: DL 130-A/2001 [corpo] art. 18 n.º 3 (vigor 1900-01-01). A suspension to obtain the officer's statement
may not exceed three days. -/
def officerSuspensionValid (days : Nat) : Bool := days ≤ 3

/-- Source: DL 130-A/2001 [corpo] art. 19 n.º 3 (vigor 1900-01-01). If the therapist is absent at the hearing, the
suspect gets three days to consult the file and respond. -/
def therapistAbsenceDays : Nat := 3

/-- Source: DL 130-A/2001 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The right to therapist participation is precluded
if, at the date set, neither the therapist appears nor a written statement is presented. -/
def therapistParticipationPrecluded (therapistPresent writtenStatement : Bool) : Bool :=
  !therapistPresent && !writtenStatement

/-! ## Art. 23 and 37 — Periodic information -/

/-- Source: DL 130-A/2001 [corpo] art. 23 n.º 2 (vigor 1900-01-01). The treating unit reports to the commission every
three months: consecutive reports at most 3 months apart. -/
def treatmentReportsRegular : List Date → Bool
  | a :: b :: rest => decide (monthsBetween a b ≤ 3) && treatmentReportsRegular (b :: rest)
  | _ => true

/-- Source: DL 130-A/2001 [corpo] art. 37 n.º 1 (vigor 2023-11-01). Each commission sends ICAD the maps of coimas
quarterly: consecutive sendings at most 3 months apart. -/
def coimaMapsQuarterly (sendings : List Date) : Bool := treatmentReportsRegular sendings

/-! ## Art. 29 and 30 — Decision and enforcement -/

/-- Source: DL 130-A/2001 [corpo] art. 29 n.º 1 (vigor 1900-01-01). A conviction is sent to the central register
within five days of becoming final. -/
def convictionCommunicatedInTime (daysAfterFinal : Nat) : Bool := daysAfterFinal ≤ 5

/-- Source: DL 130-A/2001 [corpo] art. 30 n.º 3 (vigor 2023-11-01). The president may convert an unpaid coima into
unpaid community service: coima unpaid after 10 days from trânsito, conversion within 5 days of the police notice,
accepted by the person. -/
def conversionAllowed (isCoima : Bool) (daysSinceFinalUnpaid : Nat) (paid : Bool)
    (daysSincePoliceNotice : Nat) (accepted : Bool) : Bool :=
  isCoima && !paid && daysSinceFinalUnpaid > 10 && daysSincePoliceNotice ≤ 5 && accepted

/-- Source: DL 130-A/2001 [corpo] art. 30 n.º 4 (vigor 2023-11-01). The conversion order fixes the hours, which must
not collide with work, school or training timetables. -/
def conversionOrderValid (hours : Nat) (collides : Bool) : Bool := hours > 0 && !collides

theorem no_conversion_without_acceptance (c : Bool) (d : Nat) (p : Bool) (n : Nat) :
    conversionAllowed c d p n false = false := by
  simp [conversionAllowed]

/-! ## Art. 33 — Opening hours -/

/-- Source: DL 130-A/2001 [corpo] art. 33 n.º 2 a) (vigor 2023-11-01). The commission must work at least five days
and forty hours a week. -/
def scheduleValid (daysPerWeek hoursPerWeek : Nat) : Bool := daysPerWeek ≥ 5 && hoursPerWeek ≥ 40

/-! ## Art. 40 — Certificates -/

inductive Applicant
  | presentedPerson (minorOrIncapable : Bool)
  | parentOrLegalRepresentative (ofMinorOrIncapable : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 130-A/2001 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Entitled: the person presented to the commission;
for a minor, interdito or inabilitado, the holders of parental power or legal representatives. -/
def mayRequestCertificate : Applicant → Bool
  | .presentedPerson incapable => !incapable
  | .parentOrLegalRepresentative of => of
  | .other => false

/-- Source: DL 130-A/2001 [corpo] art. 40 n.º 3 (vigor 1900-01-01). Certificates are issued within 10 days. -/
def certificateInTime (days : Nat) : Bool := days ≤ 10

end Law.Acts.DL_130_A_2001.P007
