import Law.Common

/-!
# DL 564/1999 (career of the técnicos de diagnóstico e terapêutica), batch 014:
# end of the competition procedure (homologation, notification, appointment, appeals), working time,
# horário acrescido, special coordination

## Validity
DL 111/2017 art. 22 n.º 1 revoked DL 564/1999 from 2017-09-01 (art. 23). This module formalizes the
text before the revocation.
* Art. 22 n.º 2 keeps the old regime «até à regulação das matérias» that need regulation, among them
  the recruitment procedure, the working time and the pay, that is, the articles of chapters V and
  VI here. The DB has no act that regulates the recruitment or the working time of the new career.
* The designations of coordinators «efetuadas ou a efetuar» under DL 564/1999, that is, made or
  still to be made, last until the end of their term, with no renewal (art. 21).

## Articles formalized
Art. 61, 62, 63, 65, 66, 68, 71 (competition procedure, Capítulo V); art. 74, 75, 76 (working time, Capítulo VI);
art. 82 (special coordination, Capítulo VII).
Triaged (`superseded`): art. 83 (two-year transitional period) and art. 89 (120-day deadline for regulations),
both counted from the entry into force, which art. 91 sets on the day after publication (published 1999-12-21).

## Modelling choices and readings
* "dias úteis" are counted with `addWorkingDays`: weekdays (Mon–Fri) that are not holidays; the holiday calendar
  is a parameter `hol`. A period of `n` working days counted from `t` ends on the `n`-th working day after `t`.
  Where the text gives no starting point (art. 61 n.ºs 1 and 2, art. 63 n.º 3 counts from the notification), the
  caller supplies it.
* Art. 61 n.º 1: the homologating body is the head of the service, or the minister when the head is a jury member.
  Art. 65 n.º 2 gives a hierarchical appeal only against a homologation "feita pelo órgão dirigente máximo"; so when
  the minister homologates there is no hierarchical appeal (`homologation_appeal_iff_head`), and the waiting period
  of art. 63 n.º 2 is then empty (`art63_no_wait_when_minister_homologates`). This is the natural consequence of
  the minister being the top of the hierarchy, not a finding.
* Art. 62 n.º 1: a) is triggered by the number of *admitted* candidates (< 100), b) by the number of candidates
  (≥ 100). With ≥ 100 candidates but < 100 admitted both a) and b) apply (`art62_ab_overlap`). Since c) (posting)
  applies in every case anyway, art. 66 always offers more than one starting point ("consoante o caso"); the
  overlap adds no new ambiguity, so it is recorded as a note. Art. 66 is encoded as the start date for the means
  actually used; which one governs when several were used is left to the caller.
* Art. 66 a): the "dilação de três dias do correio" is read as three calendar days added to the registration date,
  after which the working-day period runs.
* Art. 68: the decision period is 15 working days from the remittance of the file; silence is tacit rejection and
  ends the suspensive effect.
* Art. 71: the one-year period is counted as the same calendar date one year later (29 February → 28 February).
* Art. 74 n.º 4: part-time counts "proporcionalmente": service time is weighted by hours/35, kept as an exact
  fraction (numerator, denominator).
* Art. 75 n.º 1 reads "quarenta de duas horas" (typo for "quarenta e duas", as n.º 2 of art. 74 confirms).
  n.º 3: the 30 % cap is on the number of TDT posts in the quadro; n.º 4 lets a ministerial despacho exceed it.
  n.º 6: 37 % of base pay, exact in 10⁻⁵ cent (`Law.scaled`), due only with effective (or equivalent) work.
  n.º 10: "idade superior a 55 anos" is strictly > 55; "redução de uma hora em cada ano" is read as one hour per
  completed year since the reduction was granted, floor 35 hours.
* Art. 76 n.º 4: a four-week shift schedule is 28 daily hour counts starting on a Monday; a day with 0 hours is a
  rest day. Average weekly duration is checked against the applicable weekly regime.
* Art. 82: n.º 1 picks the highest category not below técnico de 1.ª classe (category = rank, a parameter gives the
  rank of 1.ª classe); n.º 2 breaks ties by the factors a)–f) in that order. Whether n.º 2 ranks *all* eligible
  technicians (category ≥ 1.ª classe) or only those of the highest category is not stated; we adopt the latter
  (category first) and show that the two readings can pick different persons (`art82_readings_differ`).
  n.º 4: 10 % of the index-100 value of the career (a parameter, in cents).

## Findings
None.

## Left out
Art. 61 n.º 4 and 62 n.º 2 (content of the list and of the notification, nothing to decide beyond the inputs);
art. 75 n.ºs 1, 2 (who proposes) and the selection criteria of n.º 3; art. 76 n.º 3 "modalidades de horário
previstas na lei geral"; art. 82 n.º 3 exception for art. 29 n.º 4 (outside this batch) is a `Bool` input.
-/

namespace Law.Acts.DL_564_1999.P014

open Law

/-! ## Working days -/

/-- A working day: Monday–Friday and not a holiday (`hol` is the holiday calendar). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := Date.weekday d < 5 && !hol d

/-- Day number reached after `k` more working days, starting after day number `cur` (with fuel). -/
def addWorkingDaysAux (hol : Date → Bool) : Nat → Nat → Nat → Nat
  | 0, cur, _ => cur
  | _ + 1, cur, 0 => cur
  | fuel + 1, cur, k + 1 =>
    if isWorkingDay hol (Date.ofDays (cur + 1)) then addWorkingDaysAux hol fuel (cur + 1) k
    else addWorkingDaysAux hol fuel (cur + 1) (k + 1)

/-- The `n`-th working day after `t` (the last day of a period of `n` dias úteis counted from `t`). -/
def addWorkingDays (hol : Date → Bool) (t : Date) (n : Nat) : Date :=
  Date.ofDays (addWorkingDaysAux hol (7 * n + 400) t.toDays n)

/-- An act done on `x` respects a period of `n` working days counted from `t`. -/
def withinWorkingDays (hol : Date → Bool) (t : Date) (n : Nat) (x : Date) : Bool :=
  decide (x ≤ addWorkingDays hol t n)

/-- No holidays (for examples). -/
def noHolidays : Date → Bool := fun _ => false

-- 2026-12-14 is a Monday: 8 working days later is Thursday 2026-12-24.
example : addWorkingDays noHolidays ⟨2026, 12, 14⟩ 8 = ⟨2026, 12, 24⟩ := by decide +kernel

/-! ## Art. 61 — homologation -/

/-- Who homologates the final list. -/
inductive Homologator where
  | head      -- órgão dirigente máximo do estabelecimento ou serviço
  | minister  -- ministro da tutela
  deriving DecidableEq, Repr

/-- Kind of competition. -/
inductive ConcursoKind where
  | ingresso | limitado | misto
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 61 n.º 1 (vigor 1900-01-01). The head homologates, or the minister when the head is a jury member. -/
def homologator (headIsJuryMember : Bool) : Homologator :=
  if headIsJuryMember then .minister else .head

/-- Source: DL 564/1999 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Submission for homologation within 5 working days. -/
def submissionDeadlineWD : Nat := 5

/-- Source: DL 564/1999 [decreto] art. 61 n.º 2 (vigor 1900-01-01). Homologation within at most 10 working days. -/
def homologationDeadlineWD : Nat := 10

/-- Source: DL 564/1999 [decreto] art. 61 n.ºs 1 e 2 (vigor 1900-01-01). Both stages on time; `listDate` and `submitted` are the starting points the caller supplies. -/
def art61OnTime (hol : Date → Bool) (listDate submitted homologated : Date) : Bool :=
  withinWorkingDays hol listDate submissionDeadlineWD submitted &&
  withinWorkingDays hol submitted homologationDeadlineWD homologated

/-- Source: DL 564/1999 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Number of final lists: two in a mixed competition (one per quota), else one. -/
def numberOfFinalLists : ConcursoKind → Nat
  | .misto => 2
  | _ => 1

/-- Source: DL 564/1999 [decreto] art. 61 n.º 4 (vigor 1900-01-01). The lists may be notified only once the acta is homologated. -/
def mayNotifyList (homologated : Bool) : Bool := homologated

/-! ## Art. 62 — notification of the final list -/

/-- Means of notifying the final list. -/
structure Notification where
  registeredLetter : Bool   -- a) ofício registado com cópia
  drNotice : Bool           -- b) aviso no DR, 2.ª série
  posting : Bool            -- c) afixação no serviço
  copyToAbsent : Bool       -- n.º 3: copy to justifiably absent candidates
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 62 n.ºs 1, 3 e 4 (vigor 1900-01-01). Required means: open competition by admitted/total counts; limited only posting plus copy to absentees; mixed per origin of candidates (`externalAdmitted`, `externalTotal` for the open part, `hasInternal` for the limited part). -/
def requiredNotification (kind : ConcursoKind) (admitted total : Nat)
    (externalAdmitted externalTotal : Nat) (hasInternal : Bool) : Notification :=
  match kind with
  | .ingresso => ⟨decide (admitted < 100), decide (100 ≤ total), true, false⟩
  | .limitado => ⟨false, false, true, true⟩
  | .misto =>
    ⟨decide (0 < externalAdmitted ∧ externalAdmitted < 100), decide (100 ≤ externalTotal), true, hasInternal⟩

/-- Source: DL 564/1999 [decreto] art. 62 n.º 5 (vigor 1900-01-01). Personal notification is permitted when all candidates are in the service. -/
def personalNotificationAllowed (allCandidatesInService : Bool) : Bool := allCandidatesInService

/-- Art. 62 n.º 1 a) and b): with ≥ 100 candidates but < 100 admitted, both a registered letter and a DR notice are required. -/
theorem art62_ab_overlap (admitted total : Nat) (h1 : admitted < 100) (h2 : 100 ≤ total) :
    (requiredNotification .ingresso admitted total 0 0 false).registeredLetter = true ∧
    (requiredNotification .ingresso admitted total 0 0 false).drNotice = true := by
  simp [requiredNotification, h1, h2]

/-- Art. 62 n.º 1: some individual means (letter or DR notice) is always required in an open competition. -/
theorem art62_open_always_letter_or_dr (admitted total : Nat) (h : admitted ≤ total) :
    (requiredNotification .ingresso admitted total 0 0 false).registeredLetter = true ∨
    (requiredNotification .ingresso admitted total 0 0 false).drNotice = true := by
  simp [requiredNotification]; omega

/-! ## Art. 65 — hierarchical appeal -/

/-- What is appealed. -/
inductive Appealed where
  | exclusion
  | homologation (homologatedBy : Homologator)
  deriving DecidableEq, Repr

/-- A hierarchical appeal: addressee, period in working days, suspensive effect. -/
structure Appeal where
  toMinister : Bool
  periodWD : Nat
  suspensive : Bool
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 65 n.ºs 1 e 2 (vigor 1900-01-01). Exclusion: 8 working days to the head (to the minister if the head is on the jury); homologation by the head: 10 working days to the minister, suspensive; homologation by the minister: no hierarchical appeal. -/
def hierarchicalAppeal (headIsJuryMember : Bool) : Appealed → Option Appeal
  | .exclusion => some ⟨headIsJuryMember, 8, false⟩
  | .homologation .head => some ⟨true, 10, true⟩
  | .homologation .minister => none

/-- Source: DL 564/1999 [decreto] art. 65 n.º 3 (vigor 1900-01-01). No reclamação in the competition procedure. -/
def reclamacaoAllowed : Bool := false

/-- Art. 61 n.º 1 + 65 n.º 2: the homologation is open to hierarchical appeal iff the head (not on the jury) homologated. -/
theorem homologation_appeal_iff_head (j : Bool) :
    (hierarchicalAppeal j (.homologation (homologator j))).isSome = !j := by
  cases j <;> rfl

/-! ## Art. 66 — start of the appeal period -/

/-- How the decision reached the candidate. -/
inductive Means where
  | registeredLetter (registration : Date)
  | drNotice (publication : Date)
  | posting (posted : Date)
  | personal (notified : Date)
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 66 (vigor 1900-01-01). Start of the appeal period: registration + 3 days of postal dilação; DR publication; posting; personal notification. -/
def appealStart : Means → Date
  | .registeredLetter r => r.addDays 3
  | .drNotice p => p
  | .posting p => p
  | .personal n => n

/-- Source: DL 564/1999 [decreto] art. 65 e art. 66 (vigor 1900-01-01). Last day to lodge the appeal (none if no hierarchical appeal lies). -/
def appealDeadline (hol : Date → Bool) (headIsJuryMember : Bool) (what : Appealed) (m : Means) : Option Date :=
  (hierarchicalAppeal headIsJuryMember what).map fun a => addWorkingDays hol (appealStart m) a.periodWD

/-! ## Art. 68 — decision on the appeal -/

/-- Source: DL 564/1999 [decreto] art. 68 (vigor 1900-01-01). Decision period: 15 working days from remittance of the file. -/
def appealDecisionWD : Nat := 15

/-- Outcome of an appeal at date `today`. -/
inductive AppealState where
  | pending | decided | tacitlyRejected
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 68 (vigor 1900-01-01). Without an express decision within 15 working days of remittance, the appeal is tacitly rejected and the suspensive effect ends. -/
def appealState (hol : Date → Bool) (remitted today : Date) (decidedOn : Option Date) : AppealState :=
  match decidedOn with
  | some d => if d ≤ today then .decided else
      if today ≤ addWorkingDays hol remitted appealDecisionWD then .pending else .tacitlyRejected
  | none => if today ≤ addWorkingDays hol remitted appealDecisionWD then .pending else .tacitlyRejected

/-- Source: DL 564/1999 [decreto] art. 68 (vigor 1900-01-01). The suspensive effect lasts only while the appeal is pending. -/
def suspensiveEffectActive (s : AppealState) : Bool := s == .pending

/-! ## Art. 63 — appointment -/

/-- Source: DL 564/1999 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Appointments follow the order of the final list: the appointees are a prefix of the list of approved candidates. -/
def appointmentOrderOk {α : Type} [DecidableEq α] (ranking appointees : List α) : Bool :=
  appointees.isPrefixOf ranking

/-- Source: DL 564/1999 [decreto] art. 63 n.º 2 (vigor 1900-01-01). No appointment before the homologation-appeal period expires or, if an appeal was lodged, before its express or tacit decision. `appealDeadlineDate = none` means no hierarchical appeal lies. -/
def mayAppoint (today : Date) (appealDeadlineDate : Option Date) (appealLodged : Bool)
    (state : AppealState) : Bool :=
  match appealDeadlineDate with
  | none => true
  | some dl =>
    if appealLodged then state != .pending else decide (dl < today)

/-- Art. 61 + 63 n.º 2 + 65 n.º 2: when the head sits on the jury the minister homologates and appointments need not wait. -/
theorem art63_no_wait_when_minister_homologates (hol : Date → Bool) (m : Means) (today : Date)
    (lodged : Bool) (s : AppealState) :
    mayAppoint today (appealDeadline hol true (.homologation (homologator true)) m) lodged s = true := by
  rfl

/-- Source: DL 564/1999 [decreto] art. 63 n.ºs 3 e 4 (vigor 1900-01-01). Period to deliver appointment documents: 10 working days, extendable up to 15 in exceptional cases where the delay is not imputable to the candidate. -/
def documentsPeriodWD (exceptional notImputable extensionGranted : Bool) : Nat :=
  if exceptional && notImputable && extensionGranted then 15 else 10

/-- Source: DL 564/1999 [decreto] art. 63 n.ºs 3 a 5 (vigor 1900-01-01). Documents are on time if delivered, or posted by registered mail (registration date counts), by the last day. -/
def documentsOnTime (hol : Date → Bool) (notified : Date) (exceptional notImputable extensionGranted : Bool)
    (delivered : Date) (postedRegistered : Option Date) : Bool :=
  let last := addWorkingDays hol notified (documentsPeriodWD exceptional notImputable extensionGranted)
  match postedRegistered with
  | some r => decide (r ≤ last)
  | none => decide (delivered ≤ last)

theorem documentsPeriod_bounds (a b c : Bool) :
    10 ≤ documentsPeriodWD a b c ∧ documentsPeriodWD a b c ≤ 15 := by
  cases a <;> cases b <;> cases c <;> decide

/-- Art. 63 n.º 4: the extension cannot be used when the delay is imputable to the candidate. -/
theorem documentsPeriod_imputable (a c : Bool) : documentsPeriodWD a false c = 10 := by
  cases a <;> cases c <;> rfl

/-! ## Art. 71 — documents -/

/-- Same calendar date `k` years later (29 February → 28 February in a common year). -/
def addYears (d : Date) (k : Nat) : Date :=
  ⟨d.y + k, d.m, min d.d (Date.daysInMonth (d.y + k) d.m)⟩

/-- Source: DL 564/1999 [decreto] art. 71 n.ºs 1 e 2 (vigor 1900-01-01). The documents are destroyed if restitution is not asked within one year after the competition's validity ends; with a contentious appeal, neither destruction nor restitution before the judgment is executed. -/
def mustDestroy (today validityEnd : Date) (restitutionRequested : Option Date)
    (contentiousAppeal judgmentExecuted : Bool) : Bool :=
  let last := addYears validityEnd 1
  let requestedInTime := match restitutionRequested with
    | some r => decide (r ≤ last)
    | none => false
  decide (last < today) && !requestedInTime && (!contentiousAppeal || judgmentExecuted)

/-- Source: DL 564/1999 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Restitution is possible, if requested in time, only when no contentious appeal is pending execution. -/
def mayRestitute (contentiousAppeal judgmentExecuted : Bool) : Bool :=
  !contentiousAppeal || judgmentExecuted

theorem art71_no_destruction_before_execution (t v : Date) (r : Option Date) :
    mustDestroy t v r true false = false := by
  simp [mustDestroy]

/-! ## Art. 74 — working regimes -/

/-- Working regime of a TDT. -/
inductive Regime where
  | normal                  -- 35 h
  | acrescido               -- 42 h
  | parcial20 | parcial24   -- tempo parcial
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 74 n.ºs 1 a 3 (vigor 1900-01-01). Weekly hours of each regime. -/
def weeklyHours : Regime → Nat
  | .normal => 35
  | .acrescido => 42
  | .parcial20 => 20
  | .parcial24 => 24

/-- Source: DL 564/1999 [decreto] art. 74 n.ºs 2 e 3 (vigor 1900-01-01). Conditions to adopt a regime: acrescido needs service need and the technician's consent; part-time an exceptional case-by-case despacho of the head. -/
def regimeAllowed (r : Regime) (serviceNeed consent despachoHead : Bool) : Bool :=
  match r with
  | .normal => true
  | .acrescido => serviceNeed && consent
  | .parcial20 | .parcial24 => despachoHead

/-- Source: DL 564/1999 [decreto] art. 74 n.º 4 (vigor 1900-01-01). Part-time work counts proportionally to weekly hours: weight as the fraction (hours, 35). -/
def serviceWeight (r : Regime) : Nat × Nat :=
  match r with
  | .parcial20 | .parcial24 => (weeklyHours r, 35)
  | _ => (1, 1)

/-- Source: DL 564/1999 [decreto] art. 74 n.º 4 (vigor 1900-01-01). Service days credited for `days` of work, rounded down. -/
def creditedDays (r : Regime) (days : Nat) : Nat :=
  days * (serviceWeight r).1 / (serviceWeight r).2

example : creditedDays .parcial20 350 = 200 := by decide

/-! ## Art. 75 — horário acrescido -/

/-- Source: DL 564/1999 [decreto] art. 75 n.ºs 3 e 4 (vigor 2006-01-01). Number of posts in horário acrescido within the 30 % cap of TDT posts in the quadro, unless exceeded by an exceptional ministerial despacho. -/
def acrescidoCapOk (inAcrescido quadroPosts : Nat) (exceptionalDespacho : Bool) : Bool :=
  exceptionalDespacho || decide (inAcrescido * 100 ≤ 30 * quadroPosts)

/-- Source: DL 564/1999 [decreto] art. 75 n.ºs 3 e 5 (vigor 2006-01-01). Assignment requires ministerial despacho and the technician's written consent. -/
def acrescidoAssignmentOk (ministerialDespacho writtenConsent capOk : Bool) : Bool :=
  ministerialDespacho && writtenConsent && capOk

/-- Source: DL 564/1999 [decreto] art. 75 n.º 6 (vigor 2006-01-01). Pay supplement: 37 % of base pay (in 10⁻⁵ cent), only for effective or equivalent work; it counts for holiday and Christmas subsidies. -/
def acrescidoSupplement (basePay : Cents) (effectiveWork : Bool) : Int :=
  if effectiveWork then scaled basePay 37000 else 0

/-- Who ends the regime. -/
inductive Cessation where
  | byHead (deficientPerformance changedSituation needGone : Bool)
  | byTechnician (exceptionalAnticipation : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 75 n.ºs 8 e 9 (vigor 2006-01-01). Minimum notice in days: head 60 days on one of the grounds a)–c) (none = not allowed); technician 90 days, or less if anticipation is authorised. -/
def cessationNotice : Cessation → Option Nat
  | .byHead a b c => if a || b || c then some 60 else none
  | .byTechnician ant => if ant then some 0 else some 90

/-- Source: DL 564/1999 [decreto] art. 75 n.º 10 (vigor 2006-01-01). Entitlement to the hour-a-year reduction: age > 55, at least 5 years uninterrupted in horário acrescido, and a request. -/
def reductionEligible (age yearsUninterrupted : Nat) (requested : Bool) : Bool :=
  decide (55 < age) && decide (5 ≤ yearsUninterrupted) && requested

/-- Source: DL 564/1999 [decreto] art. 75 n.º 10 (vigor 2006-01-01). Weekly hours after `k` years of reduction: one hour less per year, down to 35. -/
def reducedHours (k : Nat) : Nat := max 35 (42 - k)

theorem reducedHours_floor (k : Nat) : 35 ≤ reducedHours k := by
  unfold reducedHours; omega

theorem reducedHours_reaches_35 (k : Nat) : reducedHours k = 35 ↔ 7 ≤ k := by
  unfold reducedHours; omega

/-- n.º 10 at age 56 with 5 years qualifies; at exactly 55 it does not ("superior a"). -/
example : reductionEligible 56 5 true = true ∧ reductionEligible 55 30 true = false := by decide

/-! ## Art. 76 — organisation of work -/

/-- Source: DL 564/1999 [decreto] art. 76 n.ºs 1 e 2 (vigor 1900-01-01). Five-day week, seven-hour normal day. -/
def daysPerWeek : Nat := 5
/-- Source: DL 564/1999 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Normal daily period of work. -/
def dailyHours : Nat := 7

/-- Art. 74 n.º 1 and 76 n.ºs 1, 2 agree: 5 days of 7 hours make the 35-hour normal regime. -/
theorem art74_76_consistent : daysPerWeek * dailyHours = weeklyHours .normal := by decide

/-- Source: DL 564/1999 [decreto] art. 76 n.º 3 (vigor 1900-01-01). Normal work in the emergency service at most 12 hours a week. -/
def urgencyHoursOk (urgencyHoursWeek : Nat) : Bool := decide (urgencyHoursWeek ≤ 12)

/-- Source: DL 564/1999 [decreto] art. 76 n.º 4 (vigor 1900-01-01). A four-week shift schedule (28 daily hour counts from a Monday): total within 4 × the weekly regime, and one week with Saturday and Sunday off. -/
def shiftScheduleOk (r : Regime) (h : Fin 28 → Nat) : Bool :=
  decide ((List.finRange 28).foldl (fun s i => s + h i) 0 ≤ 4 * weeklyHours r) &&
  (List.range 4).any fun w =>
    decide (h ⟨(7 * w + 5) % 28, Nat.mod_lt _ (by decide)⟩ = 0) &&
    decide (h ⟨(7 * w + 6) % 28, Nat.mod_lt _ (by decide)⟩ = 0)

/-- Seven-hour weekdays and free weekends satisfy n.º 4 for the normal regime. -/
example : shiftScheduleOk .normal (fun i => if i.val % 7 < 5 then 7 else 0) = true := by decide

/-- Twelve-hour shifts, three a week Mon/Wed/Fri: 144 h ≤ 4 × 42, but fail 4 × 35 = 140. -/
example : shiftScheduleOk .normal (fun i => if i.val % 7 = 0 ∨ i.val % 7 = 2 ∨ i.val % 7 = 4 then 12 else 0)
    = false ∧
    shiftScheduleOk .acrescido (fun i => if i.val % 7 = 0 ∨ i.val % 7 = 2 ∨ i.val % 7 = 4 then 12 else 0)
    = true := by decide

/-! ## Art. 82 — special coordination -/

/-- A technician considered for special coordination. Seniorities in days. -/
structure Tech where
  category : Nat           -- rank in the career, higher = more senior category
  cese : Bool              -- a) CESE em Ensino e Administração or equivalent
  complementar : Bool      -- b) curso complementar de Ensino e Administração
  score : Nat              -- c) final score in the competition for the current category
  senCategory : Nat        -- d)
  senCareer : Nat          -- e)
  senService : Nat         -- f)
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Key of the factors a)–f), compared lexicographically (higher wins). -/
def factorKey (t : Tech) : List Nat :=
  [if t.cese then 1 else 0, if t.complementar then 1 else 0, t.score, t.senCategory, t.senCareer, t.senService]

/-- Lexicographic `a > b` on equal-length lists. -/
def lexGt : List Nat → List Nat → Bool
  | x :: xs, y :: ys => decide (y < x) || (x == y && lexGt xs ys)
  | _, _ => false

/-- Best of a list under a strict preference (first wins on ties). -/
def pickBest (better : Tech → Tech → Bool) : List Tech → Option Tech
  | [] => none
  | t :: ts => match pickBest better ts with
    | none => some t
    | some b => if better b t then some b else some t

/-- Source: DL 564/1999 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Eligible: category not below técnico de 1.ª classe (`rank1a` is its rank). -/
def eligible (rank1a : Nat) (t : Tech) : Bool := decide (rank1a ≤ t.category)

/-- Source: DL 564/1999 [decreto] art. 82 n.ºs 1 e 2 (vigor 1900-01-01). Adopted reading: highest category first, then factors a)–f). -/
def designate (rank1a : Nat) (ts : List Tech) : Option Tech :=
  pickBest (fun a b => decide (b.category < a.category) ||
    (a.category == b.category && lexGt (factorKey a) (factorKey b))) (ts.filter (eligible rank1a))

/-- Alternative reading: factors a)–f) over all eligible technicians, ignoring category. -/
def designateFactorsOnly (rank1a : Nat) (ts : List Tech) : Option Tech :=
  pickBest (fun a b => lexGt (factorKey a) (factorKey b)) (ts.filter (eligible rank1a))

/-- Art. 82 n.ºs 1–2: the two readings can designate different technicians (a higher-category one without the
CESE vs a 1.ª classe one with it). -/
theorem art82_readings_differ :
    let hi : Tech := ⟨3, false, false, 15, 100, 100, 100⟩
    let lo : Tech := ⟨2, true, false, 14, 100, 100, 100⟩
    designate 2 [hi, lo] = some hi ∧ designateFactorsOnly 2 [hi, lo] = some lo := by
  decide

/-- Source: DL 564/1999 [decreto] art. 82 n.º 3 (vigor 1900-01-01). Term: two years, renewable by confirmation of the head, unless art. 29 n.º 4 applies, and only while no technician meets art. 11 or should be designated under art. 82. -/
def termYears : Nat := 2

/-- Source: DL 564/1999 [decreto] art. 82 n.º 3 (vigor 1900-01-01). Renewal allowed. -/
def renewalAllowed (headConfirms art29n4Applies qualifiedUnderArt11Exists betterUnder82Exists : Bool) : Bool :=
  headConfirms && !art29n4Applies && !qualifiedUnderArt11Exists && !betterUnder82Exists

/-- Source: DL 564/1999 [decreto] art. 82 n.º 4 (vigor 1900-01-01). Supplement while in office: 10 % of the career's index-100 value (in 10⁻⁵ cent). -/
def coordinatorSupplement (index100Value : Cents) (inOffice : Bool) : Int :=
  if inOffice then scaled index100Value 10000 else 0

end Law.Acts.DL_564_1999.P014
