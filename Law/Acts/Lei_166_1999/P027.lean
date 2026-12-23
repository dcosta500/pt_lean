import Law.Common
import Law.Prazos.Counting

/-!
# Lei 166/1999 (Lei Tutelar Educativa), batch 027 — execution of tutelary measures

## Articles formalized (all in the anexo)
* art. 132 (one dossier per minor; it follows transfers; access may be restricted by the judge; mandatory
  destruction five years after the young person turns 21).
* art. 134 (who may appeal against execution decisions imposing restrictions beyond the judgment; written, to the
  execution court, final; suspensive effect at the court's discretion; decided within 5 days of receipt).
* art. 136 (grounds for review, n.º 1 a)–g); mandatory review of internamento, n.º 2 a)–c)).
* art. 137 (who may start a review; oficiosa review obligatory after one year, after six months for internamento in
  regime semiaberto / fechado; requested review at any time, internamento only after three months; hearings;
  notification list).
* art. 140 (admoestação executed immediately on renunciation of appeal, otherwise within 8 days of trânsito;
  who must / may be present).
* art. 142 (copy to the reinsertion services within 3 days; projecto educativo pessoal within one month).
* art. 150 (copy within 3 days; centre defined and court informed within 5 days of receipt; final fixing within 3
  days of the court's communication).
* art. 151 (notification; presentation by the parents for regime aberto / semiaberto; mandado de condução for
  regime fechado or failed presentation; 30-day rule for a new centre).
* art. 154 (quarterly reports for measures of 6 months to 1 year, half-yearly above 1 year; final report 15 days
  before cessation, replacing the periodic report of that period; copy to the preventive-detention judge).
* art. 155 (unauthorised absence interrupts execution and does not count; communication immediate for regime
  fechado, within 24 hours otherwise).
* art. 156 (appeal via the director, forwarded within 2 days; art. 134 n.º 2 applies).
* art. 158 (director informs the court at least 15 days before cessation; cessation only by written court decision;
  check for pending internamento decisions).
* art. 158-A (supervisão intensiva: 3 months to 1 year and at most half of the measure; extinction or
  internamento at the end).
* art. 158-B (post-internamento follow-up when no supervisão intensiva; director informs at least 3 months before).
* art. 164 (projecto educativo pessoal within 30 days of admission; sent for homologation within 45 days).
* art. 166 (night rest of at least eight consecutive hours).
* art. 171 n.ºs 2, 3 q) (rights not lost unless the court expressly suspends or restricts them; a mother may keep
  children under 3).
* art. 183 (isolamento cautelar at most 24 consecutive hours; interrupted if harmful).
* arts. 194–197 (disciplinary measures and their caps, general and per class of infraction).
* arts. 202, 203 (prescription of infractions and of disciplinary measures: 30 / 60 / 90 days; interruption).

## Triaged
None.

## Modelling choices and readings
* Procedural periods in days or hours are day / hour numbers (`Nat`). "Within N days of x" is `x ≤ y ≤ x + N`.
* Periods in months use `addMonths` on `Date`, clamping the day to the end of the month (the statute does not say how
  a missing day is handled). Measure durations (arts. 154, 158-A) are whole months.
* Art. 132 n.º 5: the 21st birthday is the same month/day 21 years after birth; destruction is due from the same
  month/day 26 years after birth (lexicographic `Date` order, so 29 February needs no special case).
* Art. 142 n.º 2: the one-month period is read as running from the services' receipt of the copy (the text gives no
  start).
* Arts. 194–197: caps mixing days, weeks and months are `Span`s; one is "certainly not longer" than another when its
  longest possible length (31-day months) is at most the other's shortest (28-day months).
* Art. 203 n.º 2 says the notification "interrompe" the prescription, which "retomará o decurso" if execution stops
  for 30 days. Two readings are kept: `Resume.continue` (the days run before the notification still count) and
  `Resume.restart` (a fresh period from the stop); `art203_readings_differ` gives a case where they differ.
* Art. 202 n.º 2: the interruption restarts the period from the communication, if made before expiry.
* Judgment calls ("excessivamente onerosa", "desajustada", "conveniente", "interesse do menor", "prejudicial para a
  saúde") are `Bool` inputs. Cross-referenced situations (arts. 25, 27, 145) are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* Art. 18 (read in this session) fixes the internamento at 6 months to 2 years (3 years in the case of n.º 3). With
  that range, art. 154 n.º 2 always gives a periodicity (`art154_total_on_legal_durations`) and art. 158-A always
  leaves a non-empty supervisão intensiva window (`art158A_window_nonempty`); for a measure under 6 months the
  window would be empty (`art158A_window_empty_below_6`).
* Art. 194 allows up to two months for suspension / non-attribution of pocket money and loss of leave, but no class
  in arts. 195–197 allows more than one month (`art194_two_month_caps_unreachable`). The caps of arts. 195–197 are
  all within art. 194 (`art195_197_within_art194`). Dead but harmless.
* Art. 197 (muito graves) does not list suspension of pocket money, which art. 196 a) allows for graves; the harsher
  non-attribution of pocket money is available (`art197_omits_pocket_suspension`). Art. 196 c) gives the same cap
  for pecúlio (one week) as art. 195 d). Otherwise each cap is non-decreasing with severity
  (`art195_196_monotone`, `art196_197_monotone`).
* Art. 158-A: the paragraph beginning "A supervisão intensiva é executada" has no "5 -" label in the DB text (DB
  artefact; it is n.º 5).
* Art. 154 n.º 4 and art. 158 n.º 1 both require the director to inform the court 15 days before cessation (the same
  act satisfies both). Art. 158-B n.º 2 requires 3 months' notice to the reinsertion services.
* Art. 136 n.º 1 g) "com mais de 16 anos" is strict: a crime at exactly 16 is not a ground (`art136_g_strict`).
* Art. 203 n.º 2: if the execution stops for a cause imputable to the minor, the prescription never resumes.

## Findings
None.

## Left out
Art. 132 n.º 4 (who may access: "entidades e pessoas previstas na lei"), art. 142 n.º 3, art. 150 n.º 2 criteria,
art. 155 n.ºs 4, 5, art. 158-A n.ºs 1, 7, 8, 12, art. 158-B n.ºs 3, 4, art. 164 n.º 2 content, art. 171 n.ºs 1, 3
a)–p) (rights without a decidable condition), art. 183 n.ºs 1, 4 (time "tido em conta", no formula), art. 194 n.º 2.
-/

namespace Law.Acts.Lei_166_1999.P027

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helper -/

/-- Add `k` calendar months to a date, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 132 — dossier individual -/

/-- Source: Lei 166/1999 [anexo] art. 132 n.º 2 (vigor 1900-01-01). Exactly one dossier per minor; n.º 3: it
follows the minor on transfer (the dossier is keyed by the minor, not the centre). -/
def art132_dossierCountOk (dossiersForMinor : Nat) : Bool := dossiersForMinor == 1

/-- Source: Lei 166/1999 [anexo] art. 132 n.º 4 (vigor 1900-01-01). Access: only persons the law provides for,
and the judge may restrict it where the intimacy of the minor or others is at stake. -/
def art132_access (legallyEntitled intimacyAtStake judgeRestricted : Bool) : Bool :=
  legallyEntitled && !(intimacyAtStake && judgeRestricted)

/-- Source: Lei 166/1999 [anexo] art. 132 n.º 5 (vigor 1900-01-01). Date from which destruction is mandatory:
five years after the young person turns 21. -/
def art132_destructionDate (birth : Date) : Date := addYears (addYears birth 21) 5

/-- Source: Lei 166/1999 [anexo] art. 132 n.º 5 (vigor 1900-01-01). Destruction is mandatory on `today`. -/
def art132_mustDestroy (birth today : Date) : Bool := decide (art132_destructionDate birth ≤ today)

/-- Destruction falls exactly on the 26th birthday. -/
theorem art132_at_26 (b : Date) : art132_destructionDate b = addYears b 26 := by
  simp [art132_destructionDate, addYears, Nat.add_assoc]

/-! ## Arts. 134 and 156 — appeals during execution -/

inductive Appellant | minor | parent | legalRep | deFactoGuardian | defender | other
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 134 n.º 1 (vigor 1900-01-01). Standing and object: the listed persons may
appeal any execution decision imposing restrictions beyond those of the judicial decision. -/
def art134_admissible (who : Appellant) (restrictionBeyondJudgment : Bool) : Bool :=
  who != .other && restrictionBeyondJudgment

/-- Source: Lei 166/1999 [anexo] art. 134 n.º 3 (vigor 1900-01-01). Suspensive effect may be fixed only for
decisions liable to alter the execution conditions substantially. -/
def art134_suspensiveAllowed (substantialChange courtFixes : Bool) : Bool := substantialChange && courtFixes

/-- Source: Lei 166/1999 [anexo] art. 134 n.º 4 (vigor 1900-01-01). Latest decision day: 5 days from receipt
(n.º 2: by the execution court, in writing, final). -/
def art134_decisionBy (receipt : Nat) : Nat := receipt + 5

/-- Source: Lei 166/1999 [anexo] art. 156 n.º 1 (vigor 1900-01-01). Appeal lodged with the director: forwarded
to the court within 2 days (n.º 2: art. 134 n.º 2 applies). -/
def art156_forwardBy (lodged : Nat) : Nat := lodged + 2

/-- Via the director, the appeal is decided at most 7 days after lodging, 2 more than a direct appeal. -/
theorem art156_via_director_bound (lodged receipt : Nat) (h : receipt ≤ art156_forwardBy lodged) :
    art134_decisionBy receipt ≤ lodged + 7 := by
  simp [art134_decisionBy, art156_forwardBy] at *; omega

/-! ## Art. 136 — grounds for review -/

/-- Source: Lei 166/1999 [anexo] art. 136 n.º 1 (vigor 1900-01-01). The measure is reviewed when any of a)–g)
holds; g) needs the minor to be over 16 when committing a criminal offence. -/
def art136_reviewGround (impossibleNotImputable excessivelyOnerous unsuitable unnecessaryProgress
    selfFrustrated grossOrPersistentBreach committedCrime : Bool) (ageAtCrime : Nat) : Bool :=
  impossibleNotImputable || excessivelyOnerous || unsuitable || unnecessaryProgress || selfFrustrated ||
    grossOrPersistentBreach || (committedCrime && decide (16 < ageAtCrime))

/-- Source: Lei 166/1999 [anexo] art. 136 n.º 2 (vigor 1900-01-01). Mandatory review of internamento: a) art. 25
execution, b) preventive detention of a young person over 16 serving internamento, c) acquittal in art. 27 n.º 6. -/
def art136_mandatoryInternamentoReview (art25Case preventiveDetention : Bool) (age : Nat)
    (art27n6Acquitted : Bool) : Bool :=
  art25Case || (preventiveDetention && decide (16 < age)) || art27n6Acquitted

/-- Ground g) is strict: a crime committed at exactly 16 is not by itself a ground. -/
theorem art136_g_strict :
    art136_reviewGround false false false false false false true 16 = false ∧
    art136_reviewGround false false false false false false true 17 = true := by decide

/-! ## Art. 137 — modalities and periodicity of review -/

inductive MeasureKind | internamentoAberto | internamentoSemiaberto | internamentoFechado | other
  deriving DecidableEq, Repr

def MeasureKind.isInternamento : MeasureKind → Bool
  | .other => false
  | _ => true

/-- Source: Lei 166/1999 [anexo] art. 137 n.ºs 2, 4 (vigor 2015-02-14). Months after the start / previous review
by which oficiosa review is obligatory: 6 for internamento semiaberto or fechado, 12 otherwise. -/
def art137_mandatoryMonths : MeasureKind → Nat
  | .internamentoSemiaberto | .internamentoFechado => 6
  | _ => 12

/-- Source: Lei 166/1999 [anexo] art. 137 n.ºs 2, 4 (vigor 2015-02-14). Date by which oficiosa review is due;
`last` is the start of execution, the previous review, or (n.º 2 c) the date the mandado de condução was served. -/
def art137_reviewDue (k : MeasureKind) (last : Date) : Date := addMonths last (art137_mandatoryMonths k)

/-- Source: Lei 166/1999 [anexo] art. 137 n.ºs 5, 6 (vigor 2015-02-14). A requested review may be held at any
time, except internamento: only from three months after the start or the last review decision. -/
def art137_requestAllowed (k : MeasureKind) (last today : Date) : Bool :=
  !k.isInternamento || decide (addMonths last 3 ≤ today)

inductive Hearer | mp | minor | executingEntity | reinsertionServices
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 137 n.ºs 7, 8 (vigor 2015-02-14). Who the judge must hear: on request, the
MP, the minor and the executing entity; in an art. 136 n.º 2 review, the MP, the minor and the reinsertion
services; otherwise the minor only if the judge finds it convenient. -/
def art137_mustHear (onRequest art136n2 judgeFindsConvenient : Bool) : Hearer → Bool
  | .mp => onRequest || art136n2
  | .minor => onRequest || art136n2 || judgeFindsConvenient
  | .executingEntity => onRequest
  | .reinsertionServices => art136n2

/-- For internamento, a requested review can come three months before the obligatory oficiosa review in regime
semiaberto / fechado, and nine months before it in regime aberto. -/
theorem art137_request_window :
    art137_mandatoryMonths .internamentoFechado - 3 = 3 ∧
    art137_mandatoryMonths .internamentoAberto - 3 = 9 := by decide

/-! ## Art. 140 — admoestação -/

/-- Source: Lei 166/1999 [anexo] art. 140 n.º 1 (vigor 1900-01-01). Execution day: immediately (the decision day)
if the appeal is renounced, otherwise within 8 days of trânsito em julgado. -/
def art140_executionOk (renounced : Bool) (decisionDay transitDay execDay : Nat) : Bool :=
  if renounced then execDay == decisionDay
  else decide (transitDay ≤ execDay ∧ execDay ≤ transitDay + 8)

/-- Source: Lei 166/1999 [anexo] art. 140 n.ºs 2, 3 (vigor 1900-01-01). Presence: defender and MP required;
parents / legal representative / guardian may attend unless the minor's interest opposes it. -/
def art140_presenceOk (defenderPresent mpPresent parentsPresent interestOpposes : Bool) : Bool :=
  defenderPresent && mpPresent && !(parentsPresent && interestOpposes)

/-! ## Art. 142 — acompanhamento educativo -/

/-- Source: Lei 166/1999 [anexo] art. 142 n.º 1 (vigor 1900-01-01). The court remits the copy within 3 days of
trânsito em julgado. -/
def art142_copyOnTime (transit sent : Nat) : Bool := decide (transit ≤ sent ∧ sent ≤ transit + 3)

/-- Source: Lei 166/1999 [anexo] art. 142 n.º 2 (vigor 1900-01-01). The projecto educativo pessoal reaches the
court for homologation within one month (read from the services' receipt of the copy). -/
def art142_projectOnTime (receipt sent : Date) : Bool := decide (sent ≤ addMonths receipt 1)

/-! ## Art. 150 — choice of the centro educativo -/

/-- Source: Lei 166/1999 [anexo] art. 150 n.º 1 (vigor 1900-01-01). Copy to the reinsertion services within 3 days
of trânsito. -/
def art150_copyBy (transit : Nat) : Nat := transit + 3

/-- Source: Lei 166/1999 [anexo] art. 150 n.ºs 3, 4 (vigor 1900-01-01). The services inform the court (centre
defined, or availability date / alternative centre) within 5 days of receiving the documents. -/
def art150_informBy (receipt : Nat) : Nat := receipt + 5

/-- Source: Lei 166/1999 [anexo] art. 150 n.º 5 (vigor 1900-01-01). After the court's communication, the services
fix the centre and inform the date and time of admission within 3 days. -/
def art150_fixBy (courtCommunication : Nat) : Nat := courtCommunication + 3

/-- If the copy arrives the day it is sent, the court hears about the centre at most 8 days after trânsito. -/
theorem art150_chain (transit sent : Nat) (h : sent ≤ art150_copyBy transit) :
    art150_informBy sent ≤ transit + 8 := by
  simp [art150_informBy, art150_copyBy] at *; omega

/-! ## Art. 151 — presentation at the centre -/

inductive Regime | aberto | semiaberto | fechado
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 151 n.º 2 (vigor 1900-01-01). Parents / representative / guardian are
notified to present the minor in regime aberto or semiaberto. -/
def art151_parentsPresent (r : Regime) : Bool := r != .fechado

/-- Source: Lei 166/1999 [anexo] art. 151 n.º 3 (vigor 1900-01-01). Mandado de condução by the police: regime
fechado, or presentation impossible / failed for a cause imputable to the minor or the parents. -/
def art151_mandado (r : Regime) (presentationFailedImputable : Bool) : Bool :=
  r == .fechado || presentationFailedImputable

/-- Source: Lei 166/1999 [anexo] art. 151 n.ºs 6, 7 (vigor 1900-01-01). If the minor has not entered within 30 days
of the art. 150 n.º 5 communication and the place cannot stay reserved, a new centre is fixed and the judge issues
a mandado de condução. -/
def art151_newCentre (communication today : Nat) (entered placeReservable : Bool) : Bool :=
  !entered && decide (communication + 30 < today) && !placeReservable

/-! ## Art. 154 — execution reports -/

/-- Source: Lei 166/1999 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Report period in months by measure duration
in months: quarterly for 6 to 12 months, half-yearly above 12; none set below 6. -/
def art154_reportPeriod (durationMonths : Nat) : Option Nat :=
  if durationMonths < 6 then none else if durationMonths ≤ 12 then some 3 else some 6

/-- Source: Lei 166/1999 [anexo] art. 154 n.º 4 (vigor 1900-01-01). The final report is sent at least 15 days
before cessation (day numbers). -/
def art154_finalReportOnTime (sent cessation : Nat) : Bool := decide (sent + 15 ≤ cessation)

/-- Source: Lei 166/1999 [anexo] art. 154 n.º 4 (vigor 1900-01-01). The periodic report due in the same quarter /
semester as the final report is replaced by it. -/
def art154_periodicStillDue (sameperiodAsFinal : Bool) : Bool := !sameperiodAsFinal

/-- Source: Lei 166/1999 [anexo] art. 154 n.º 5 (vigor 1900-01-01). Reports also go to the preventive-detention
judge in the art. 27 n.º 5 case. -/
def art154_copyToDetentionJudge (art27n5Case : Bool) : Bool := art27n5Case

/-- Source: Lei 166/1999 [anexo] art. 18 n.ºs 1-3 (vigor 2015-02-14). Legal internamento durations: 6 months to 2
years, up to 3 years in regime fechado in the n.º 3 cases. -/
def art18_legalDuration (r : Regime) (n3Case : Bool) (months : Nat) : Bool :=
  decide (6 ≤ months) && decide (months ≤ (if r == .fechado && n3Case then 36 else 24))

/-- Every legal internamento duration gets a report periodicity. -/
theorem art154_total_on_legal_durations (r : Regime) (n3 : Bool) (d : Nat)
    (h : art18_legalDuration r n3 d = true) : (art154_reportPeriod d).isSome := by
  simp [art18_legalDuration] at h
  simp only [art154_reportPeriod]
  split
  · omega
  · split <;> rfl

/-! ## Art. 155 — unauthorised absence -/

/-- Source: Lei 166/1999 [anexo] art. 155 n.º 2 (vigor 2015-02-14). Absence time does not count: the end of the
measure moves by the days of absence. -/
def art155_endDay (start durationDays absenceDays : Nat) : Nat := start + durationDays + absenceDays

/-- Source: Lei 166/1999 [anexo] art. 155 n.º 3 (vigor 2015-02-14). Hours after knowledge within which the director
communicates the absence: immediately (0) for regime fechado, 24 hours otherwise. -/
def art155_commHours : Regime → Nat
  | .fechado => 0
  | _ => 24

/-- Source: Lei 166/1999 [anexo] art. 155 n.º 6 (vigor 2015-02-14). N.ºs 1, 3, 4, 5 (not the interruption rule of
n.º 2) also apply to the art. 145 b)–e) placements (cautelar guard, perícia, detention). -/
def art155_interruptionApplies (tutelaryInternamento : Bool) : Bool := tutelaryInternamento

/-! ## Art. 158 — cessation -/

/-- Source: Lei 166/1999 [anexo] art. 158 n.ºs 1-3 (vigor 1900-01-01). Release is lawful only if the director
informed the court at least 15 days ahead, a written court decision was communicated, and no pending internamento
decision exists (if one exists, n.º 4: the services ask the court for guidance). -/
def art158_releaseOk (informedDay cessationDay : Nat) (writtenCourtDecision pendingOther : Bool) : Bool :=
  decide (informedDay + 15 ≤ cessationDay) && writtenCourtDecision && !pendingOther

/-! ## Art. 158-A — supervisão intensiva -/

/-- Source: Lei 166/1999 [anexo] art. 158-A n.ºs 3, 4 (vigor 2015-02-14). Admissible supervision length (months):
3 to 12 months and at most half of the measure. -/
def art158A_lengthOk (measureMonths supMonths : Nat) : Bool :=
  decide (3 ≤ supMonths) && decide (supMonths ≤ 12) && decide (2 * supMonths ≤ measureMonths)

/-- Source: Lei 166/1999 [anexo] art. 158-A n.º 2 (vigor 2015-02-14). The decision needs a prior opinion of the
reinsertion services (n.º 1: by judicial decision). -/
def art158A_decisionOk (opinionGiven lengthOk : Bool) : Bool := opinionGiven && lengthOk

inductive SupOutcome | extinguished | internamentoForRemainder | continues
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 158-A n.ºs 10, 11 (vigor 2015-02-14). Grave or repeated breach: internamento
for the remainder; at the end with obligations met: extinction and archiving. -/
def art158A_outcome (periodEnded obligationsMet graveOrRepeatedBreach : Bool) : SupOutcome :=
  if graveOrRepeatedBreach then .internamentoForRemainder
  else if periodEnded && obligationsMet then .extinguished
  else .continues

/-- Source: Lei 166/1999 [anexo] art. 158-A n.º 9 (vigor 2015-02-14). Evaluation reports are quarterly (months). -/
def art158A_reportPeriodMonths : Nat := 3

/-- For every legal duration (art. 18) there is an admissible supervision length (3 months). -/
theorem art158A_window_nonempty (r : Regime) (n3 : Bool) (d : Nat)
    (h : art18_legalDuration r n3 d = true) : art158A_lengthOk d 3 = true := by
  simp [art18_legalDuration] at h
  simp [art158A_lengthOk]; omega

/-- Below 6 months no supervision length is admissible. -/
theorem art158A_window_empty_below_6 (d s : Nat) (h : d < 6) : art158A_lengthOk d s = false := by
  simp [art158A_lengthOk]; omega

/-- The 1-year cap binds only for measures of at least 24 months. -/
theorem art158A_year_needs_24 (d : Nat) : art158A_lengthOk d 12 = true ↔ 24 ≤ d := by
  simp [art158A_lengthOk]

/-! ## Art. 158-B — post-internamento follow-up -/

/-- Source: Lei 166/1999 [anexo] art. 158-B n.ºs 1, 2 (vigor 2015-02-14); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Follow-up applies when no supervisão intensiva was ordered;
the director informs the services at least 3 months before cessation. -/
def art158BNoticeOk (supervisionOrdered : Bool) (noticeDate cessation : Date) : Bool :=
  supervisionOrdered || decide (noticeDate ≤ mesesAntes cessation 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : art158BNoticeOk false ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## Art. 164 — projecto educativo pessoal -/

/-- Source: Lei 166/1999 [anexo] art. 164 n.ºs 1, 3 (vigor 1900-01-01). Drawn up within 30 days of admission and
sent to the court for homologation within 45 days of admission. -/
def art164_onTime (admission drawnUp sentToCourt : Nat) : Bool :=
  decide (drawnUp ≤ admission + 30) && decide (sentToCourt ≤ admission + 45) && decide (drawnUp ≤ sentToCourt)

/-! ## Art. 166 — night rest -/

/-- Source: Lei 166/1999 [anexo] art. 166 (vigor 1900-01-01). The schedule must give at least eight consecutive
hours of night rest (in minutes). -/
def art166_scheduleOk (nightRestMinutes : Nat) : Bool := decide (8 * 60 ≤ nightRestMinutes)

/-! ## Art. 171 — rights -/

/-- Source: Lei 166/1999 [anexo] art. 171 n.º 2 (vigor 1900-01-01). A right is kept unless the court expressly
suspends or restricts it to protect the minor. -/
def art171_rightKept (courtExpresslyRestricts forMinorsProtection : Bool) : Bool :=
  !(courtExpresslyRestricts && forMinorsProtection)

/-- Source: Lei 166/1999 [anexo] art. 171 n.º 3 q) (vigor 1900-01-01). A mother may keep her children under 3. -/
def art171_childWithMother (isMother : Bool) (childAgeYears : Nat) : Bool := isMother && decide (childAgeYears < 3)

/-! ## Art. 183 — isolamento cautelar -/

/-- Source: Lei 166/1999 [anexo] art. 183 n.ºs 2, 3 (vigor 1900-01-01). Isolation may continue only below 24
consecutive hours and while not found harmful to the minor's health. -/
def art183_mayContinue (hoursElapsed : Nat) (foundHarmful : Bool) : Bool :=
  decide (hoursElapsed < 24) && !foundHarmful

/-! ## Arts. 194–197 — disciplinary measures -/

/-- A cap: days or calendar months (a week is 7 days). -/
inductive Span | days (n : Nat) | months (n : Nat)
  deriving DecidableEq, Repr

def Span.minDays : Span → Nat | .days n => n | .months n => 28 * n
def Span.maxDays : Span → Nat | .days n => n | .months n => 31 * n
/-- `a` is certainly not longer than `b`, whatever the month lengths. -/
def Span.surelyLe : Span → Span → Bool
  | .months a, .months b => decide (a ≤ b)
  | a, b => decide (a.maxDays ≤ b.minDays)

inductive DMeasure
  | reprimand | pocketSuspension | pocketWithheld | peculioSuspension
  | someActivities | allActivities | leaveLoss | companionsSuspension
  deriving DecidableEq, Repr

def DMeasure.all : List DMeasure :=
  [.reprimand, .pocketSuspension, .pocketWithheld, .peculioSuspension, .someActivities, .allActivities,
   .leaveLoss, .companionsSuspension]

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 194 n.º 1 (vigor 1900-01-01). General list of disciplinary measures and their
caps (repreensão has no duration: cap 0 days). -/
def art194_cap : DMeasure → Option Span
  | .reprimand => some (.days 0)
  | .pocketSuspension => some (.months 2)
  | .pocketWithheld => some (.months 2)
  | .peculioSuspension => some (.months 1)
  | .someActivities => some (.months 1)
  | .allActivities => some (.months 1)
  | .leaveLoss => some (.months 2)
  | .companionsSuspension => some (.days 7)

/-- Source: Lei 166/1999 [anexo] art. 195 (vigor 1900-01-01). Measures for infracções leves (`none` = not
available). -/
def art195_cap : DMeasure → Option Span
  | .reprimand => some (.days 0)
  | .pocketSuspension => some (.days 7)
  | .pocketWithheld => some (.days 7)
  | .peculioSuspension => some (.days 7)
  | .someActivities => some (.days 3)
  | _ => none

/-- Source: Lei 166/1999 [anexo] art. 196 (vigor 1900-01-01). Measures for infracções graves. -/
def art196_cap : DMeasure → Option Span
  | .reprimand => none
  | .pocketSuspension => some (.months 1)
  | .pocketWithheld => some (.days 15)
  | .peculioSuspension => some (.days 7)
  | .someActivities => some (.days 15)
  | .allActivities => some (.days 7)
  | .leaveLoss => some (.days 15)
  | .companionsSuspension => some (.days 3)

/-- Source: Lei 166/1999 [anexo] art. 197 (vigor 1900-01-01). Measures for infracções muito graves. -/
def art197_cap : DMeasure → Option Span
  | .reprimand => none
  | .pocketSuspension => none
  | .pocketWithheld => some (.months 1)
  | .peculioSuspension => some (.days 15)
  | .someActivities => some (.months 1)
  | .allActivities => some (.months 1)
  | .leaveLoss => some (.months 1)
  | .companionsSuspension => some (.days 7)

def capFor : Severity → DMeasure → Option Span
  | .leve => art195_cap | .grave => art196_cap | .muitoGrave => art197_cap

/-- A measure of `len` (a `Span`) is lawful for an infraction of severity `s`. -/
def disciplinaryOk (s : Severity) (m : DMeasure) (len : Span) : Bool :=
  match capFor s m with
  | some c => len.surelyLe c
  | none => false

/-- `a` within `b` (both present). -/
def capWithin (a b : Option Span) : Bool :=
  match a, b with
  | none, _ => true
  | some x, some y => x.surelyLe y
  | some _, none => false

theorem art195_197_within_art194 :
    [Severity.leve, .grave, .muitoGrave].all (fun s => DMeasure.all.all (fun m => capWithin (capFor s m)
      (art194_cap m))) = true := by decide

/-- The two-month caps of art. 194 are never reached: every class caps those measures at one month. -/
theorem art194_two_month_caps_unreachable :
    [Severity.leve, .grave, .muitoGrave].all (fun s =>
      [DMeasure.pocketSuspension, .pocketWithheld, .leaveLoss].all (fun m =>
        capWithin (capFor s m) (some (.months 1)))) = true := by decide

/-- Severity monotonicity leve → grave for measures available in both (pecúlio stays at one week). -/
theorem art195_196_monotone :
    DMeasure.all.all (fun m => match art195_cap m, art196_cap m with
      | some a, some b => a.surelyLe b | _, _ => true) = true := by decide

theorem art196_197_monotone :
    DMeasure.all.all (fun m => match art196_cap m, art197_cap m with
      | some a, some b => a.surelyLe b | _, _ => true) = true := by decide

/-- Art. 197 has no suspension of pocket money, which art. 196 a) allows up to a month. -/
theorem art197_omits_pocket_suspension :
    disciplinaryOk .grave .pocketSuspension (.days 20) = true ∧
    disciplinaryOk .muitoGrave .pocketSuspension (.days 20) = false ∧
    disciplinaryOk .muitoGrave .pocketWithheld (.days 20) = true := by decide

/-! ## Arts. 202, 203 — prescription -/

/-- Source: Lei 166/1999 [anexo] art. 202 n.º 1 (vigor 1900-01-01). Prescription period of infractions, in days. -/
def art202_days : Severity → Nat | .leve => 30 | .grave => 60 | .muitoGrave => 90

/-- Source: Lei 166/1999 [anexo] art. 202 n.ºs 1, 2 (vigor 1900-01-01). The infraction has prescribed on `today`;
a communication of the start of proceedings before expiry restarts the period. -/
def art202_prescribed (s : Severity) (committed : Nat) (communication : Option Nat) (today : Nat) : Bool :=
  let start := match communication with
    | some c => if c ≤ committed + art202_days s then c else committed
    | none => committed
  decide (start + art202_days s < today)

/-- Source: Lei 166/1999 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Prescription period of disciplinary measures,
in days counted from the day after the decision. -/
def art203_days : Severity → Nat := art202_days

inductive Resume | continue | restart
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 203 n.ºs 1, 2 (vigor 1900-01-01). Measure prescribed on `today`. The
notification of the start of execution stops the period; it runs again only if execution then stops for 30 days
for a cause not imputable to the minor (from day `stop + 30`). `Resume` picks the reading of "retomará". -/
def art203_prescribed (rd : Resume) (s : Severity) (decision : Nat) (notification : Option Nat)
    (stopNotImputable : Option Nat) (today : Nat) : Bool :=
  let N := art203_days s
  match notification with
  | none => decide (decision + N < today)
  | some n =>
    if decision + N < n then decide (decision + N < today)  -- prescribed before the notification
    else match stopNotImputable with
      | none => false
      | some st =>
        let r := st + 30
        match rd with
        | .continue => decide (r + (N - (n - decision)) < today)
        | .restart => decide (r + N < today)

theorem prescription_increasing :
    art202_days .leve < art202_days .grave ∧ art202_days .grave < art202_days .muitoGrave := by decide

/-- The two readings of "retomará o decurso" differ: decision day 0, notification on day 50, execution stopped on
day 60 (period resumes on day 90): on day 110 a grave measure has prescribed under `continue` (10 days left), not
under `restart`. -/
theorem art203_readings_differ :
    art203_prescribed .continue .grave 0 (some 50) (some 60) 110 = true ∧
    art203_prescribed .restart .grave 0 (some 50) (some 60) 110 = false := by decide

/-- Without a non-imputable stop, a notified measure never prescribes. -/
theorem art203_no_stop_never (rd : Resume) (s : Severity) (d n t : Nat) (h : ¬ d + art203_days s < n) :
    art203_prescribed rd s d (some n) none t = false := by
  simp [art203_prescribed, h]

end Law.Acts.Lei_166_1999.P027
