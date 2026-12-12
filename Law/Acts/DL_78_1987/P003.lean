import Law.Prazos.Counting

/-!
# Código de Processo Penal — summons, trial hearing, deliberation, summary and abbreviated forms, request for forfeiture

## Articles formalized (`DL 78/1987 [corpo]`)
* 273, 293: warrant to appear in the inquiry and in the instruction: contents, three days' notice, urgency.
* 314, 316, 317: papers sent to the other judges, late changes to the list of witnesses, notification and compensation.
* 328: continuity of the hearing: interruption, grounds and 30-day limit of an adjournment.
* 335: notice by edict and declaration of contumacy.
* 338, 349, 352, 359, 360, 364: preliminary questions, witnesses under 16, removal of the defendant, substantial change of the
  facts, closing arguments, recording and transcription.
* 365, 369, 370: voting, how votes on the sanction are added up, social report.
* 382, 383, 384, 389: summary procedure; 391-B: accusation in the abbreviated procedure; 394: request in the "sumaríssimo".
* 398-C, 398-E: request for forfeiture and the affected person's defence.

## Modelling choices and readings
* Days are day numbers (`Law.Date.toDays`). Periods for procedural acts are counted by the rules of civil procedure, to which
  art. 104 n.º 1 refers (`Law.Prazos.cpcEnd`): start day excluded, suspended in judicial holidays, end moved to a day the
  courts are open. `runs = true` in the cases of art. 104 n.º 2 (with 103 n.º 2 a) to e)), where the period runs in judicial
  holidays; it is fixed to `true` for summary and abbreviated procedures (103 n.º 2 d)) and minors (103 n.º 2 b)).
  Limits on the date of an act ("até 20 dias após a detenção", "três dias antes") are plain day distances, not extended.
* Where the text does not say when a period starts (370 n.º 2, 398-C n.º 3, 384 n.º 2) the start is an input.
* 328 n.º 7: days of judicial holidays are never counted, even with a detained defendant, since n.º 7 makes no exception.
* 335 n.º 1 ("apresentar contestação ou apresentar-se em juízo"): either act avoids the declaration; n.º 2 mentions only the
  second. `contumacy_readings` compares the two.
* 359 n.º 3: if nobody was admitted as assistente, only the Ministério Público and the defendant have to agree.
* 360 n.º 4 says "suspensão das delegações" in the DB; the same sentence in Lei 59/1998 [anexo] art. 360 reads "alegações",
  which is the sense used here.
* 365 n.º 4 says only that voting starts with the least senior judge; the others are taken to follow by seniority.
* 369 n.º 3: "maioria" is more than half of the votes; sanctions are ranked by a severity number.
* 389 n.º 6: the 30 minutes may be for each speaker or shared; `summary_time_readings` compares them.
* 316 n.º 1 refers to 283 n.ºs 7 and 9. Only n.º 7 deals with exceeding the number of witnesses (n.º 9 is about indicating
  evidence article by article in cases of exceptional complexity, which n.º 7 also names), so n.º 7 is used as the case for exceeding it.
* 283 n.º 7: "o limite do número de testemunhas previsto na subalínea i)" is read as covering both numbers there (20 in all, 5 on character).
* 382 n.º 1: the 48 hours are counted from the detention, as in 387 n.º 1; the text does not name the start.
* Judgements such as "indispensável", "necessário", "razões para crer", "autonomizáveis" are `Bool` inputs.

## Findings
* `complex_contest_outlasts_hearing`: in a case of exceptional complexity, the affected person's period to answer an alteration
  of the request for forfeiture made on the last day allowed (398-C n.º 4) ends at least 10 days after the date set for the
  hearing, because art. 107 n.º 6 doubles the 20 days of 398-E n.º 1 to 40 and leaves the 30 days of 398-C n.º 4 unchanged. It depends on the date
  set not being moved. Neither 398-A to 398-Q nor 311-B to 313 says what happens to the hearing then. The harm is limited: failing to answer
  admits nothing (398-E n.º 2) and the court weighs all the evidence (398-E n.º 1).

## Left out
Nothing is triaged. Rules of other articles that are only cited (280 to 282, 283 n.ºs 5 and 6, 143, 101, 371) are inputs or are named in
the docstrings. The text attaches no consequence to a late social report, transcription or accusation; none is invented.
-/

namespace Law.Acts.DL_78_1987.P003

open Law Law.Prazos

/-- Last day of a period of `n` days that starts on event day `s`, by the rules of civil procedure (art. 104 n.º 1 of the
Código de Processo Penal); `runs`: the period runs in judicial holidays (art. 104 n.º 2). -/
def term (C : Cal) (runs : Bool) (s n : Nat) : Nat := cpcEnd C runs s n

/-! ## Arts. 273 and 293 — warrant to appear -/

/-- What a "mandado de comparência" states. -/
structure Warrant where
  /-- "identificação da pessoa" -/
  person : Bool
  /-- "indicação do dia" -/
  day : Bool
  /-- "do local" -/
  place : Bool
  /-- "e da hora" -/
  hour : Bool
  /-- "menção das sanções em que incorre no caso de falta injustificada" -/
  sanctions : Bool

def Warrant.complete (w : Warrant) : Bool := w.person && w.day && w.place && w.hour && w.sanctions

/-- Who issues the warrant. -/
inductive Issuer | publicProsecutor | delegatedPolice | judge
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 273 n.º 1 (vigor 2007-09-15). In the inquiry, whenever a person's presence must be secured, the
Ministério Público, or the criminal police authority to which the step was delegated, issues a complete warrant. -/
def inquiryWarrantValid (presenceNeeded : Bool) (i : Issuer) (w : Warrant) : Bool :=
  presenceNeeded && (i == .publicProsecutor || i == .delegatedPolice) && w.complete

/-- Source: DL 78/1987 [corpo] art. 293 n.º 1 (vigor 1900-01-01). In the instruction, whenever a person's presence must be secured,
the judge issues a warrant with the same contents. -/
def instructionWarrantValid (presenceNeeded : Bool) (i : Issuer) (w : Warrant) : Bool :=
  presenceNeeded && i == .judge && w.complete

/-- Source: DL 78/1987 [corpo] art. 273 n.º 2 (vigor 2007-09-15); DL 78/1987 [corpo] art. 293 n.º 2 (vigor 1900-01-01).
Notice of at least three days before the act; in a duly reasoned urgency it is enough that the person has the time needed to
appear (`timeToAppear`). -/
def noticeOk (notified act : Nat) (reasonedUrgency timeToAppear : Bool) : Bool :=
  decide (notified + 3 ≤ act) || (reasonedUrgency && decide (notified ≤ act) && timeToAppear)

/-- The person summoned in the inquiry. -/
inductive Summoned | assistente | complainantWhoMayBecomeAssistente | defendant | other
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 273 n.º 3 (vigor 2007-09-15). The lawyer must be told of the step, to attend if they wish, when the
warrant concerns the assistente, or a complainant entitled to become one, who is represented by a lawyer. -/
def lawyerInformed (p : Summoned) (hasLawyer : Bool) : Bool :=
  (p == .assistente || p == .complainantWhoMayBecomeAssistente) && hasLawyer

/-- Measures that the judge may take after an absence. -/
structure AbsenceMeasures where
  /-- detention for the time the step needs -/
  detention : Bool
  /-- payment of the expenses caused -/
  expenses : Bool
  /-- preventive detention -/
  preventiveDetention : Bool
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 273 n.º 4 (vigor 2007-09-15). Art. 116 n.º 2 applies: after an unjustified absence of a person
regularly notified, the judge may order detention for the step and payment of the expenses and, for the defendant only,
preventive detention if legally admissible. -/
def absenceMeasures (regularlyNotified unjustified : Bool) (p : Summoned) (preventiveAdmissible : Bool) : AbsenceMeasures :=
  let a := regularlyNotified && unjustified
  ⟨a, a, a && p == .defendant && preventiveAdmissible⟩

/-! ## Art. 314 — communication to the other judges -/

/-- What the other judges of the court receive. -/
inductive ToJudges | copies | fileForExamination (days : Nat)
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 314 n.ºs 1 a 3 (vigor 1900-01-01). The order setting the hearing is always sent at once, by copy, to
the judges of the court. With it, or as soon as possible, go copies of the accusation, defence and other papers of n.º 2; but where necessary
(special complexity, preliminary question) the president may, on their own motion or at another judge's request, have the file
itself passed to them for up to eight days, and then the copies of n.º 2 are not sent. -/
def sendingLawful (necessary : Bool) : ToJudges → Bool
  | .copies => true
  | .fileForExamination d => necessary && decide (d ≤ 8)

/-- Source: DL 78/1987 [corpo] art. 314 n.º 3 (vigor 1900-01-01). "Nesse caso, não é feita remessa dos documentos". -/
def copiesSent : ToJudges → Bool
  | .copies => true
  | .fileForExamination _ => false

/-! ## Art. 316 — changes to the list of witnesses -/

/-- The list of witnesses after the change. -/
structure Roster where
  /-- all witnesses -/
  total : Nat
  /-- those who speak only to the matters of art. 128 n.º 2 (personality, character, previous conduct) -/
  characterOnly : Nat

/-- Limits of art. 283 n.º 3 e) i): 20 witnesses, at most 5 of them on the matters of art. 128 n.º 2. Art. 283 n.º 7 allows more on a
request reasoned by the need to discover the truth (`needShown`). Not an article of this batch; used by 316, 398-C and 398-E. -/
def rosterOk (r : Roster) (needShown : Bool) : Bool :=
  (decide (r.total ≤ 20) && decide (r.characterOnly ≤ 5)) || needShown

/-- Who may change a list. -/
inductive Party | publicProsecutor | assistente | defendant | civilParty | affectedPerson | other
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 316 n.º 1 (vigor 2026-09-01). A party may change the list of witnesses, even asking to go beyond the
legal number in the cases of art. 283, provided that the change can be communicated to the others (`communicated`, the day on
which that is possible) up to three days before the date set for the hearing. -/
def rosterChangeOk (p : Party) (r : Roster) (needShown : Bool) (communicated hearing : Nat) : Bool :=
  p != .other && rosterOk r needShown && decide (communicated + 3 ≤ hearing)

/-- Source: DL 78/1987 [corpo] art. 316 n.º 2 (vigor 2026-09-01). Once the list is filed, new witnesses from outside the comarca are
admitted only if whoever offers them undertakes to bring them to the hearing. -/
def newWitnessOk (outsideComarca undertakesToBring : Bool) : Bool := !outsideComarca || undertakesToBring

/-- Source: DL 78/1987 [corpo] art. 316 n.º 3 (vigor 2026-09-01). Experts and technical consultants follow the same rules; art. 283
n.º 3 e) iii) sets no maximum number for them, so only the date and the comarca matter. -/
def expertChangeOk (p : Party) (communicated hearing : Nat) (outsideComarca undertakesToBring : Bool) : Bool :=
  p != .other && decide (communicated + 3 ≤ hearing) && newWitnessOk outsideComarca undertakesToBring

/-! ## Art. 317 — notification and compensation -/

inductive Called | witness | expert | officialExpert | consultant
  deriving DecidableEq

/-- How a person called to the hearing is notified by the court. -/
inductive Notice | none | toAppear | dayAndHourOnly
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 317 n.º 1 (vigor 1900-01-01). The court notifies those whom the party did not undertake to bring. Experts
of official establishments, laboratories or services are heard by teleconference from their workplace when technically possible, and
are then told only the day and hour. -/
def noticeFor (c : Called) (partyBrings teleconferencePossible : Bool) : Notice :=
  if partyBrings then .none
  else if c == .officialExpert && teleconferencePossible then .dayAndHourOnly
  else .toAppear

/-- A person summoned to the hearing by the court under n.º 1 (n.º 2: "as pessoas referidas no número anterior"; n.º 4: "convocados"), for compensation;
not one whom a party undertook to bring. Amounts in cents. -/
structure Attendee where
  /-- criminal police body or public administration worker -/
  publicServant : Bool
  /-- "convocadas em razão do exercício das suas funções" -/
  calledByFunction : Bool
  /-- daily allowances due in the case -/
  dailyAllowance : Nat
  /-- travel allowance due in the case -/
  travel : Nat
  /-- "subsídio de marcha" due in the case -/
  mileage : Nat
  /-- asked for compensation -/
  requested : Bool
  /-- came to the hearing -/
  appeared : Bool
  /-- amount given by the tables approved by the Ministry of Justice -/
  table : Nat

inductive Payee | service | person
  deriving DecidableEq

/-- An award. N.ºs 5 and 6: neither the decision nor its amount can be appealed, and the sum counts as costs of the case. -/
structure Award where
  amount : Nat
  payee : Payee
  appealable : Bool := false
  costsOfCase : Bool := true
  deriving DecidableEq

/-- The case of n.º 2: servants called because of their functions. -/
def Attendee.official (a : Attendee) : Bool := a.publicServant && a.calledByFunction

/-- Source: DL 78/1987 [corpo] art. 317 n.ºs 2, 4, 5 e 6 (vigor 1900-01-01). For servants called because of their functions the judge awards,
without any request, the allowances due, which go to their service. Otherwise the judge may (`judgeGrants`), at the request of a
person who came to the hearing, award them an amount from the tables. -/
def compensation (a : Attendee) (judgeGrants : Bool) : Option Award :=
  if a.official then some { amount := a.dailyAllowance + a.travel + a.mileage, payee := .service }
  else if a.requested && a.appeared && judgeGrants then some { amount := a.table, payee := .person }
  else none

/-- Source: DL 78/1987 [corpo] art. 317 n.º 3 (vigor 1900-01-01). Last day for the services to send the court the information needed: five
days after the hearing. -/
def serviceInformationDue (C : Cal) (runs : Bool) (hearing : Nat) : Nat := term C runs hearing 5

/-- Source: DL 78/1987 [corpo] art. 317 n.º 7 (vigor 1900-01-01). The registry takes every step needed to find and notify these persons; it may
ask other bodies for help only when indispensable. -/
def mayAskOtherBodies (indispensable : Bool) : Bool := indispensable

/-! ## Art. 328 — continuity of the hearing -/

/-- Source: DL 78/1987 [corpo] art. 328 n.º 2 (vigor 2015-05-14). A hearing not finished on the day it started continues on the working day
immediately after. `runs`: hearings may be held in judicial holidays (art. 103 n.º 2); otherwise those days are skipped. -/
def nextSession (C : Cal) (runs : Bool) (day : Nat) : Nat := next (fun d => C.biz d && (runs || !C.fer d)) day

/-- Circumstances in which an adjournment is considered. -/
structure Obstacle where
  /-- a simple interruption is enough to remove the obstacle -/
  interruptionEnough : Bool
  /-- a person is missing or prevented, cannot be replaced at once, and their presence is indispensable by law or order -/
  indispensableMissing : Bool
  /-- other persons are present who can be examined or heard -/
  othersPresent : Bool
  /-- absolutely necessary evidence that arose later and is unavailable now -/
  laterEvidence : Bool
  /-- a preliminary or incidental question essential to the decision, making it highly inconvenient to go on -/
  essentialQuestion : Bool
  /-- a social report or information under art. 370 n.º 1 is needed -/
  socialReport : Bool
  /-- another case of adjournment provided in the Code -/
  otherCase : Bool

/-- Source: DL 78/1987 [corpo] art. 328 n.º 3 (vigor 2015-05-14). Adjournment is admissible in the other cases of the Code and, when a simple
interruption is not enough, on the grounds a) to d). Ground a) falls away when other persons are present: they are heard, even out
of the order of art. 341. -/
def adjournable (o : Obstacle) : Bool :=
  o.otherCase || (!o.interruptionEnough &&
    ((o.indispensableMissing && !o.othersPresent) || o.laterEvidence || o.essentialQuestion || o.socialReport))

/-- Source: DL 78/1987 [corpo] art. 328 n.º 5 (vigor 2015-05-14). Interruption and adjournment always depend on a reasoned order of the
president, notified to all the parties to the proceedings. -/
def orderValid (byPresident reasoned notifiedToAll : Bool) : Bool := byPresident && reasoned && notifiedToAll

/-- Source: DL 78/1987 [corpo] art. 328 n.º 4 (vigor 2015-05-14). The hearing resumes after the last act done: with `done` the acts practised and
`planned` all the acts in order, what remains. -/
def remaining {α : Type} (planned : List α) (done : Nat) : List α := planned.drop done

/-- Source: DL 78/1987 [corpo] art. 328 n.º 8 (vigor 2015-05-14). The public announcement in the hearing of the day and hour to go on is
notification of those who must be considered present. -/
def notifiedByAnnouncement (announcedDayAndHour consideredPresent : Bool) : Bool := announcedDayAndHour && consideredPresent

/-- Number of days `d` with `s < d ≤ s + k` that count. -/
def countedIn (p : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => countedIn p s k + (if p (s + (k + 1)) then 1 else 0)

/-- Source: DL 78/1987 [corpo] art. 328 n.º 7 (vigor 2015-05-14). Days of adjournment that count: not the judicial holidays, nor days on which,
for a reason foreign to the court, the file waits for evidence or a judgment, or (on appeal) the trial is partly
annulled (`waiting`). -/
def adjournmentDays (C : Cal) (waiting : Nat → Bool) (adjourned resumed : Nat) : Nat :=
  countedIn (fun d => !C.fer d && !waiting d) adjourned (resumed - adjourned)

/-- Why the hearing was not resumed in 30 days. -/
inductive LateCause
  | courtImpediment
  /-- retained defence counsel, kept by other urgent court service already set and with priority -/
  | retainedCounselUrgentService
  | other
  deriving DecidableEq

inductive Adjournment | inTime | reasonMustBeRecorded | overLimit
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 328 n.º 6 (vigor 2015-05-14). An adjournment cannot exceed 30 days. If the hearing cannot be resumed by then because of
an impediment of the court or of retained counsel in urgent service with priority, the reason must be recorded in the minutes,
identifying the other step and case. No other cause is provided for, and no consequence is stated for exceeding the limit. -/
def adjournmentStatus (C : Cal) (waiting : Nat → Bool) (adjourned resumed : Nat) (cause : LateCause) : Adjournment :=
  if adjournmentDays C waiting adjourned resumed ≤ 30 then .inTime
  else if cause = .other then .overLimit
  else .reasonMustBeRecorded

theorem countedIn_le (p : Nat → Bool) (s k : Nat) : countedIn p s k ≤ k := by
  induction k with
  | zero => simp [countedIn]
  | succ k ih => simp only [countedIn]; split <;> omega

/-- A hearing resumed within 30 calendar days is always in time. The converse fails: see `summer_adjournment`. -/
theorem thirty_calendar_days_safe (C : Cal) (w : Nat → Bool) (a r : Nat) (c : LateCause) (h : r ≤ a + 30) :
    adjournmentStatus C w a r c = .inTime := by
  have h1 := countedIn_le (fun d => !C.fer d && !w d) a (r - a)
  unfold adjournmentStatus adjournmentDays
  rw [if_pos (by omega)]

/-- Because judicial holidays do not count, a hearing adjourned on 15 July 2027 may resume on 30 September, 77 days later, and
still be within the 30 days; one day more is too late. -/
theorem summer_adjournment :
    adjournmentStatus pt (fun _ => false) (Date.toDays ⟨2027, 7, 15⟩) (Date.toDays ⟨2027, 9, 30⟩) .other = .inTime ∧
    adjournmentStatus pt (fun _ => false) (Date.toDays ⟨2027, 7, 15⟩) (Date.toDays ⟨2027, 10, 1⟩) .other = .overLimit := by
  decide +kernel

/-! ## Art. 335 — contumacy -/

/-- The situation of a defendant who cannot be reached. -/
structure Unreachable where
  /-- the case is one of art. 334 n.ºs 1 and 2 (hearing in absence) -/
  hearingInAbsenceCase : Bool
  /-- the steps needed for the notification were taken -/
  stepsTaken : Bool
  /-- the order to file a defence (311-A) could not be notified -/
  defenceOrderNotNotified : Bool
  /-- the order setting the hearing (313 n.º 1) could not be notified -/
  hearingOrderNotNotified : Bool
  /-- detention or preventive detention (116 n.º 2, 254), or following an escape, could not be carried out -/
  detentionNotExecuted : Bool

/-- Source: DL 78/1987 [corpo] art. 335 n.º 1 (vigor 2026-09-01). Outside the cases of art. 334 n.ºs 1 and 2, the defendant is notified by
edict when, after the necessary steps, the orders cannot be notified or the detention cannot be executed. By n.º 6 the same applies to
a legal person, by the edict of art. 113 n.º 17. -/
def edictAllowed (u : Unreachable) : Bool :=
  !u.hearingInAbsenceCase && u.stepsTaken &&
    (u.defenceOrderNotNotified || u.hearingOrderNotNotified || u.detentionNotExecuted)

/-- What the edict states. -/
structure Edict where
  defendantIdentified : Bool
  crime : Bool
  provisions : Bool
  /-- warning that failing to appear in the period leads to the declaration -/
  warning : Bool
  /-- period set, in days -/
  days : Nat

/-- Source: DL 78/1987 [corpo] art. 335 n.ºs 1 e 2 (vigor 2026-09-01). Contents of the edict and maximum period: up to 30 days. -/
def Edict.valid (e : Edict) : Bool :=
  e.defendantIdentified && e.crime && e.provisions && e.warning && decide (e.days ≤ 30)

/-- Source: DL 78/1987 [corpo] art. 335 n.ºs 1 e 3 (vigor 2026-09-01). The president declares contumacy on day `day` when a valid edict, notified
on day `notified`, was allowed, its period has ended, and the defendant neither filed a defence nor appeared. -/
def contumacy (C : Cal) (runs : Bool) (u : Unreachable) (e : Edict) (notified day : Nat) (filedDefence appeared : Bool) : Bool :=
  edictAllowed u && e.valid && decide (term C runs notified e.days < day) && !(filedDefence || appeared)

/-- Source: DL 78/1987 [corpo] art. 335 n.º 2 (vigor 2026-09-01). The rule as the edict announces it: "não se apresentando no prazo assinado, será
declarado contumaz", with no mention of filing a defence. -/
def contumacyAsAnnounced (C : Cal) (runs : Bool) (u : Unreachable) (e : Edict) (notified day : Nat) (appeared : Bool) : Bool :=
  edictAllowed u && e.valid && decide (term C runs notified e.days < day) && !appeared

/-- N.º 1 and the warning of n.º 2 differ exactly for the defendant who files a defence without appearing: n.º 1 spares them, the
edict says they will be declared contumacious. -/
theorem contumacy_readings (C : Cal) (runs : Bool) (u : Unreachable) (e : Edict) (n d : Nat) (f a : Bool) :
    contumacy C runs u e n d f a ≠ contumacyAsAnnounced C runs u e n d a ↔
      contumacyAsAnnounced C runs u e n d a = true ∧ f = true := by
  unfold contumacy contumacyAsAnnounced
  generalize (edictAllowed u && e.valid && decide (term C runs n e.days < d)) = b
  cases b <;> cases f <;> cases a <;> simp

/-- Source: DL 78/1987 [corpo] art. 335 n.º 3 (vigor 2026-09-01). After the declaration (day `declared`) later steps are suspended until the
defendant appears or is detained (`ended`); urgent acts of art. 320 are still done. -/
def actBlocked (declared : Nat) (ended : Option Nat) (urgent : Bool) (day : Nat) : Bool :=
  !urgent && decide (declared ≤ day) && (match ended with | none => true | some e => decide (day < e))

/-- Source: DL 78/1987 [corpo] art. 335 n.º 4 (vigor 2026-09-01). Of connected cases (each marked with whether contumacy was declared in it), the
ones that go on together and the ones separated. -/
def splitConnected {α : Type} (cases_ : List (α × Bool)) : List α × List α :=
  ((cases_.filter (fun c => !c.2)).map (·.1), (cases_.filter (·.2)).map (·.1))

/-! ## Art. 338 — preliminary questions -/

/-- Source: DL 78/1987 [corpo] art. 338 n.º 1 (vigor 1999-01-01). The court decides nullities and other preliminary or incidental questions that may
prevent a decision on the merits, not yet decided, which it can assess at once. -/
def decidesNow (mayPreventMerits alreadyDecided canAssessAtOnce : Bool) : Bool :=
  mayPreventMerits && !alreadyDecided && canAssessAtOnce

/-- Source: DL 78/1987 [corpo] art. 338 n.º 2 (vigor 1999-01-01). The discussion lasts only the time strictly necessary and, as a rule, not more than
one hour; `exception`: the case departs from the rule ("em regra"). -/
def discussionOk (minutes strictlyNecessary : Nat) (exception : Bool) : Bool :=
  decide (minutes ≤ strictlyNecessary) && (decide (minutes ≤ 60) || exception)

/-- Source: DL 78/1987 [corpo] art. 338 n.º 2 (vigor 1999-01-01). The decision may be oral, and is then transcribed in the minutes. -/
def decisionFormOk (oral transcribedInMinutes : Bool) : Bool := !oral || transcribedInMinutes

/-! ## Art. 349 — witnesses under 16 -/

inductive Questioner | president | otherJudge | juror | publicProsecutor | defenceCounsel | assistenteLawyer | civilPartyLawyer
  deriving DecidableEq

/-- How a person may put questions to a witness under 16. -/
inductive Questioning | directly | throughPresidentAfterwards
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 349 (vigor 1900-01-01). Only the president examines a witness under 16; when that ends, the others may ask the
president to put further questions. `none` for a witness of 16 or more, whom this article does not cover. -/
def minorWitness (age : Nat) (q : Questioner) : Option Questioning :=
  if age < 16 then some (if q = .president then .directly else .throughPresidentAfterwards) else none

/-! ## Art. 352 — removal of the defendant -/

/-- The statement about to be given. -/
structure Statement where
  /-- reasons to believe that the defendant's presence would keep the declarant from telling the truth -/
  inhibitsTruth : Bool
  /-- age of the declarant -/
  age : Nat
  /-- reasons to believe that being heard before the defendant could seriously harm the declarant -/
  harmsDeclarant : Bool
  /-- an expert is to be heard -/
  expert : Bool
  /-- reason to believe that hearing the expert before the defendant could seriously harm the defendant's physical or
  psychological integrity -/
  harmsDefendant : Bool

inductive Ground | a | b | c
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 352 n.º 1 (vigor 1900-01-01). When each ground for removing the defendant during the statement is met. -/
def groundMet (s : Statement) : Ground → Bool
  | .a => s.inhibitsTruth
  | .b => decide (s.age < 16) && s.harmsDeclarant
  | .c => s.expert && s.harmsDefendant

/-- Source: DL 78/1987 [corpo] art. 352 n.º 1 (vigor 1900-01-01). The court orders the removal when any ground is met. -/
def removed (s : Statement) : Bool := groundMet s .a || groundMet s .b || groundMet s .c

/-- Source: DL 78/1987 [corpo] art. 352 n.º 2 (vigor 1900-01-01). On returning, the defendant is told in summary what happened, under pain of
nullity (art. 332 n.º 7), except when removed on ground c). -/
def toldOnReturn (g : Ground) : Bool := g != .c

/-- From the 16th birthday, serious harm to the declarant alone is no ground for removal. -/
theorem harm_alone_from_16 (s : Statement) (h16 : 16 ≤ s.age) (ha : s.inhibitsTruth = false) (hc : s.expert = false) :
    removed s = false := by
  have : ¬ s.age < 16 := by omega
  simp [removed, groundMet, ha, hc, this]

/-! ## Art. 359 — substantial change of the facts -/

/-- A substantial change of the facts described in the accusation or "pronúncia". -/
structure Change where
  /-- the new facts can be separated from the object of the case -/
  severable : Bool
  prosecutorAgrees : Bool
  defendantAgrees : Bool
  /-- `none`: the case has no assistente -/
  assistenteAgrees : Option Bool
  /-- the new facts would make the court lack competence -/
  causesIncompetence : Bool

inductive ChangeOutcome
  /-- the trial goes on for the new facts -/
  | trialContinuesOnNewFacts
  /-- not considered here; the communication counts as a complaint for new proceedings -/
  | newProceedings
  /-- not considered here, and the communication does not count as a complaint -/
  | disregarded
  deriving DecidableEq

def Change.agreed (c : Change) : Bool := c.prosecutorAgrees && c.defendantAgrees && c.assistenteAgrees.getD true

/-- Source: DL 78/1987 [corpo] art. 359 n.ºs 1 a 3 (vigor 1900-01-01). The new facts cannot be used to convict in the pending case, which is not
extinguished; their communication to the Ministério Público counts as a complaint if they are severable. Exception: the
Ministério Público, defendant and assistente agree to continue on the new facts and the court remains competent. -/
def changeOutcome (c : Change) : ChangeOutcome :=
  if c.agreed && !c.causesIncompetence then .trialContinuesOnNewFacts
  else if c.severable then .newProceedings
  else .disregarded

/-- Source: DL 78/1987 [corpo] art. 359 n.º 4 (vigor 1900-01-01). When the trial continues on the new facts and the defendant asks for time to prepare
the defence, the president grants it, up to ten days (the hearing is adjourned if necessary). Whether a grant is lawful: -/
def preparationTimeOk (c : Change) (requested : Bool) (granted : Option Nat) : Bool :=
  match granted with
  | some d => changeOutcome c == .trialContinuesOnNewFacts && requested && decide (d ≤ 10)
  | none => !(changeOutcome c == .trialContinuesOnNewFacts && requested)

/-- Facts that cannot be separated reach a court only by agreement: without it, they are used neither in this case nor as a
complaint for another. -/
theorem unseverable_without_agreement (c : Change) (h1 : c.severable = false) :
    changeOutcome c = .disregarded ↔ (c.agreed = false ∨ c.causesIncompetence = true) := by
  unfold changeOutcome
  cases c.agreed <;> cases c.causesIncompetence <;> simp [h1]

/-! ## Art. 360 — closing arguments -/

inductive Speaker | publicProsecutor | assistente | civilParty | defender
  deriving DecidableEq

/-- Position in which each speaks. -/
def Speaker.rank : Speaker → Nat
  | .publicProsecutor => 0 | .assistente => 1 | .civilParty => 2 | .defender => 3

/-- Source: DL 78/1987 [corpo] art. 360 n.º 1 (vigor 1900-01-01). After the evidence the president gives the floor in turn to the Ministério Público, the
lawyers of the assistente and of the civil parties, and the defender. -/
def argumentOrderOk (l : List Speaker) : Prop := l.Pairwise (fun x y => x.rank ≤ y.rank)

/-- One of the persons who speak: the role, and a number to tell apart several persons in it (two civil parties, two defenders). -/
abbrev Intervener := Speaker × Nat

/-- Source: DL 78/1987 [corpo] art. 360 n.º 2 (vigor 1900-01-01). Each may reply once; if the defender asks for the floor, they must speak last, under
pain of nullity (with several defenders, the last to speak must be one of them). -/
def repliesOk (replies : List Intervener) (defenderAsks : Bool) : Bool :=
  decide (replies.Pairwise (· ≠ ·)) && (!defenderAsks || replies.getLast?.map (·.1) == some .defender)

/-- Source: DL 78/1987 [corpo] art. 360 n.º 2 (vigor 1900-01-01). A reply keeps to what is strictly necessary to refute contrary arguments that were
not discussed before. -/
def replyContentOk (strictlyNecessaryToRefute previouslyDiscussed : Bool) : Bool :=
  strictlyNecessaryToRefute && !previouslyDiscussed

/-- Source: DL 78/1987 [corpo] art. 360 n.º 3 (vigor 1900-01-01). Time for each speaker, in minutes: one hour for the argument, twenty for the
reply. -/
def maxMinutes (reply : Bool) : Nat := if reply then 20 else 60

/-- Source: DL 78/1987 [corpo] art. 360 n.º 3 (vigor 1900-01-01). Beyond that time the president may let a speaker go on who asks for it
with reasons based on the complexity of the case. -/
def timeOk (reply : Bool) (minutes : Nat) (reasonedRequestOnComplexity presidentAllows : Bool) : Bool :=
  decide (minutes ≤ maxMinutes reply) || (reasonedRequestOnComplexity && presidentAllows)

/-- Source: DL 78/1987 [corpo] art. 360 n.º 4 (vigor 1900-01-01). In exceptional cases the court may by order suspend the arguments to take evidence that
arose later, when indispensable to a good decision; the order sets the time granted (`timeSet`). -/
def suspensionOk (exceptional laterEvidence indispensable : Bool) (timeSet : Option Nat) : Bool :=
  exceptional && laterEvidence && indispensable && timeSet.isSome

/-! ## Art. 364 — recording and transcription -/

/-- What is said in the hearing. -/
inductive Utterance
  | statement | information | clarification | request | promotion | reply | order | decision | closingArgument
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 364 n.ºs 1 e 2 (vigor 2022-03-21). The hearing is null unless everything said in it (`said`: each item with whether it was
recorded) is on an audio or audiovisual record. -/
def hearingNull (said : List (Utterance × Bool)) : Bool := said.any (fun u => !u.2)

/-- Source: DL 78/1987 [corpo] art. 364 n.º 1 (vigor 2022-03-21). The minutes state the start and the end of each act. -/
def minutesOk (acts : List (Option Nat × Option Nat)) : Bool := acts.all (fun a => a.1.isSome && a.2.isSome)

/-- Source: DL 78/1987 [corpo] art. 364 n.º 4 (vigor 2022-03-21). The registry transcribes the requests and replies, orders and decisions that the judge
determines, by an order that cannot be appealed; nothing else and nothing without that order. -/
def transcribed (u : Utterance) (judgeOrders : Bool) : Bool :=
  judgeOrders && (u == .request || u == .reply || u == .order || u == .decision)

/-- Source: DL 78/1987 [corpo] art. 364 n.º 5 (vigor 2022-03-21). Transcription is made in five days from the act
(n.º 6 adds the rules of art. 101 on how records are made and kept). -/
def transcriptionDue (C : Cal) (runs : Bool) (act : Nat) : Nat := term C runs act 5

/-- Source: DL 78/1987 [corpo] art. 364 n.º 5 (vigor 2022-03-21). A party may object that the transcription does not match within five days from notification
that it was added to the file. -/
def objectionTimely (C : Cal) (runs : Bool) (notified objected : Nat) : Bool := decide (objected ≤ term C runs notified 5)

/-! ## Art. 365 — deliberation and voting -/

/-- Source: DL 78/1987 [corpo] art. 365 n.º 1 (vigor 1900-01-01). Deliberation follows the close of the discussion, unless an order declares that absolutely
impossible. -/
def deliberationTimingOk (followsAtOnce impossibilityDeclaredByOrder : Bool) : Bool :=
  followsAtOnce || impossibilityDeclaredByOrder

/-- A member of the court. -/
inductive Voter
  /-- age, in any unit -/
  | juror (age : Nat)
  /-- length of service, in any unit -/
  | judge (seniority : Nat)
  | president
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 365 n.º 4 (vigor 1900-01-01). Whether the first may vote before the second: jurors first, by rising age; then the judges,
starting with the least senior; the president last. -/
def votesBefore : Voter → Voter → Bool
  | .juror a, .juror b => decide (a ≤ b)
  | .juror _, _ => true
  | .judge s, .judge t => decide (s ≤ t)
  | .judge _, .president => true
  | _, _ => false

/-- Source: DL 78/1987 [corpo] art. 365 n.º 4 (vigor 1900-01-01). A lawful order of voting. -/
def votingOrderOk (l : List Voter) : Bool := decide (l.Pairwise (fun x y => votesBefore x y = true))

/-- Source: DL 78/1987 [corpo] art. 365 n.ºs 2, 3 e 5 (vigor 1900-01-01). All judges and jurors vote on each question with reasons and none may abstain: `votes`
has one entry per member, `none` for an abstention, which makes the vote invalid. The question is carried by a majority. -/
def carried (votes : List (Option Bool)) : Option Bool :=
  if votes.all (·.isSome) then some (decide (votes.length < 2 * votes.count (some true))) else none

/-- With no abstention allowed, a court with an odd number of members never ties on a yes/no question: either side has a
majority. -/
theorem odd_court_decides (yes no : Nat) (h : (yes + no) % 2 = 1) :
    (yes + no < 2 * yes ∧ ¬ yes + no < 2 * no) ∨ (yes + no < 2 * no ∧ ¬ yes + no < 2 * yes) := by omega

/-! ## Art. 369 — the sanction -/

/-- Source: DL 78/1987 [corpo] art. 369 n.ºs 1 e 2 (vigor 1900-01-01). When the vote of art. 365 leads to a penalty or security measure, the president reads
the papers on previous convictions, personality and the social report, and asks whether further evidence is needed; the court then
votes on the sanction at once, or after that evidence if it is needed. Whether the vote on the sanction may be taken: -/
def sanctionVoteOpen (sanctionDue papersRead furtherEvidenceNeeded furtherEvidenceTaken : Bool) : Bool :=
  sanctionDue && papersRead && (!furtherEvidenceNeeded || furtherEvidenceTaken)

/-- Votes by sanction: (severity, votes), from the most to the least severe. -/
abbrev Tally := List (Nat × Nat)

def votesOf : Tally → Nat
  | [] => 0
  | (_, v) :: t => v + votesOf t

/-- Adds to the votes for the more severe sanction those for the next less severe one, until more than half of `total`. -/
def accumulate (total : Nat) : Nat → Tally → Option Nat
  | _, [] => none
  | acc, (s, v) :: t => if total < 2 * (acc + v) then some s else accumulate total (acc + v) t

/-- The sanction that has more than half of the votes by itself. -/
def outright (t : Tally) : Option Nat := (t.find? (fun x => decide (votesOf t < 2 * x.2))).map (·.1)

/-- Source: DL 78/1987 [corpo] art. 369 n.º 3 (vigor 1900-01-01). With more than two opinions, votes for the more severe sanction are added to those for the
next less severe until there is a majority; with one or two opinions the ordinary majority (365 n.º 5) decides. -/
def sanctionDecided (t : Tally) : Option Nat := if 2 < t.length then accumulate (votesOf t) 0 t else outright t

/-- What the addition of votes yields: the sanction `s` such that votes for something more severe are at most half, and with those
for `s` they are more than half. It is the median vote. -/
theorem accumulate_is_median (total acc : Nat) (t : Tally) (s : Nat) (h0 : 2 * acc ≤ total)
    (h : accumulate total acc t = some s) :
    ∃ t1 v t2, t = t1 ++ (s, v) :: t2 ∧ 2 * (acc + votesOf t1) ≤ total ∧ total < 2 * (acc + votesOf t1 + v) := by
  induction t generalizing acc with
  | nil => simp [accumulate] at h
  | cons x t ih =>
    obtain ⟨s', v⟩ := x
    simp only [accumulate] at h
    split at h
    · rename_i hc
      injection h with h; subst h
      exact ⟨[], v, t, rfl, by simpa [votesOf] using h0, by simpa [votesOf] using hc⟩
    · rename_i hc
      obtain ⟨t1, v', t2, e, a, b⟩ := ih (acc + v) (by omega) h
      refine ⟨(s', v) :: t1, v', t2, by simp [e], ?_, ?_⟩ <;> simp only [votesOf] <;> omega

/-- The addition always ends in a decision once somebody has voted. -/
theorem accumulate_decides (total acc : Nat) (t : Tally) (h : total < 2 * (acc + votesOf t)) (h0 : 2 * acc ≤ total) :
    (accumulate total acc t).isSome = true := by
  induction t generalizing acc with
  | nil => simp [votesOf] at h; omega
  | cons x t ih =>
    obtain ⟨s', v⟩ := x
    simp only [accumulate]
    split
    · rfl
    · exact ih (acc + v) (by simp only [votesOf] at h; omega) (by omega)

/-- Three judges with three different opinions: the middle one is applied. -/
theorem three_opinions_middle (a b c : Nat) : sanctionDecided [(a, 1), (b, 1), (c, 1)] = some b := by
  simp [sanctionDecided, accumulate, votesOf]

/-- The sanction with the most votes may lose: in a jury court of seven, 2 votes for 10 years, 2 for 8 and 3 for 5 give 8 years. -/
theorem most_voted_may_lose : sanctionDecided [(10, 2), (8, 2), (5, 3)] = some 8 := by decide

/-- The limit to "mais de duas opiniões" makes no difference with two opinions, unless they tie. -/
theorem two_opinions_same (a b x y : Nat) (h : x ≠ y) :
    sanctionDecided [(a, x), (b, y)] = accumulate (x + y) 0 [(a, x), (b, y)] := by
  by_cases h1 : y < x
  · have a1 : x + y < 2 * x := by omega
    simp [sanctionDecided, outright, accumulate, votesOf, List.find?, a1]
  · have a1 : ¬ x + y < 2 * x := by omega
    have a2 : x + y < 2 * y := by omega
    have a3 : x + y < 2 * (x + y) := by omega
    simp [sanctionDecided, outright, accumulate, votesOf, List.find?, a1, a2, a3]

/-! ## Art. 370 — social report -/

/-- Source: DL 78/1987 [corpo] art. 370 n.º 1 (vigor 2019-05-23). At any point of the trial the court may ask for a social report or information, or for an update if
the file already has one, once it finds it necessary, in view of evidence produced in the hearing, to fix the sanction. -/
def mayRequestReport (duringTrial necessaryOnEvidence : Bool) : Bool := duringTrial && necessaryOnEvidence

/-- Source: DL 78/1987 [corpo] art. 370 n.º 2 (vigor 2019-05-23). For a minor defendant whose report or information is not in the file, it must be added in
30 days, unless dispensed with reasons in view of the case and compatibly with the minor's best interests. The text does not say from
when (`start`). The period runs in judicial holidays (103 n.º 2 b)). -/
def minorReportDue (C : Cal) (start : Nat) (minor inFile reasonedDispensation bestInterests : Bool) : Option Nat :=
  if minor && !inFile && !(reasonedDispensation && bestInterests) then some (term C true start 30) else none

/-- Source: DL 78/1987 [corpo] art. 370 n.º 3 (vigor 2019-05-23). The services may send the report or its update without being asked, when their follow-up of
the defendant makes it advisable. -/
def mayVolunteerReport (advisable : Bool) : Bool := advisable

/-- Source: DL 78/1987 [corpo] art. 370 n.ºs 4 e 5 (vigor 2019-05-23). The report is read in the hearing only on request, under art. 371; by art. 355 it counts
as evidence only if produced or examined in the hearing, or if its reading there is allowed. Pairs: (may be read, may be relied on). -/
def reportUse (readingRequested examinedInHearing : Bool) : Bool × Bool :=
  (readingRequested, examinedInHearing || readingRequested)

/-! ## Arts. 382 to 384 — summary procedure -/

/-- Source: DL 78/1987 [corpo] art. 382 n.º 1 (vigor 2026-09-01). The authority that detained or received the person presents them to the Ministério Público of
the competent court at once or as soon as possible (`possible`, hours needed), never beyond 48 hours from the detention. The
Ministério Público sees to the appointment of a defender. -/
def presentationOk (hours possible : Nat) : Bool := decide (hours ≤ possible) && decide (hours ≤ 48)

/-- What the Ministério Público does with a person presented for summary trial. -/
inductive Route
  /-- present to the trial court at once or as soon as possible (after a summary interview if thought convenient) -/
  | toTrial
  /-- archive or suspend under art. 384 -/
  | archiveOrSuspend
  /-- later trial, n.ºs 3 to 5; `steps`: the order for the missing evidence of n.º 4 is given -/
  | laterTrial (steps : Bool)
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 382 n.ºs 2 a 4 (vigor 2026-09-01). The Ministério Público presents the defendant to the trial court at once, except when
the conditions of art. 384 n.º 1 are met, the defendant used the right to time for the defence (n.º 3), or there are
reasons to believe that the hearing cannot start in the periods of art. 387 n.ºs 1 and 2 a), when it orders the missing steps (n.º 4). -/
def route (archiveOrSuspendCase defenceTime cannotStartInTime : Bool) : Route :=
  if archiveOrSuspendCase then .archiveOrSuspend
  else if cannotStartInTime then .laterTrial true
  else if defenceTime then .laterTrial false
  else .toTrial

/-- Source: DL 78/1987 [corpo] art. 382 n.ºs 3 e 4 (vigor 2026-09-01). When the trial is later, what may happen to the detainee in the meantime. -/
inductive Meanwhile
  /-- interviewed by the Ministério Público (art. 143), detention validated and released, with identity and residence terms if needed -/
  | interviewAndRelease (identityTerms : Bool)
  /-- brought to the instruction judge for a coercive or property-guarantee measure -/
  | toInstructionJudge
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 382 n.ºs 3 e 4 (vigor 2026-09-01). The two options exist only on the later-trial route. -/
def meanwhileOk : Route → Meanwhile → Bool
  | .laterTrial _, _ => true
  | _, _ => false

/-- Source: DL 78/1987 [corpo] art. 382 n.º 5 (vigor 2026-09-01). On the later-trial route, the defendant and witnesses are summoned to a date after the period the
defendant asked for, or the one needed for the evidence (`ends`: last day of each that applies), and not beyond 20 days after
the detention. -/
def laterTrialDateOk (detained : Nat) (ends : List Nat) (date : Nat) : Bool :=
  ends.all (fun e => decide (e < date)) && decide (date ≤ detained + 20)

/-- Source: DL 78/1987 [corpo] art. 382 n.º 6 (vigor 2026-09-01). A defendant not in preventive detention is summoned with the warning that the trial will take place
even in their absence, represented by the defender for all legal purposes. -/
def mustWarn (inPreventiveDetention : Bool) : Bool := !inPreventiveDetention

/-- Source: DL 78/1987 [corpo] art. 383 n.º 1 (vigor 2013-03-23). At the detention, the witnesses present, up to seven, and the victim are notified orally, to appear
before the Ministério Público. Whether notifying `notified` of `present` witnesses, and the victim, complies: -/
def oralNoticeOk (present notified : Nat) (victimNotified : Bool) : Bool := decide (notified = min present 7) && victimNotified

/-- Source: DL 78/1987 [corpo] art. 383 n.º 2 (vigor 2013-03-23). The defendant is told, in the same act, of the right to a period of up to 15 days to present the
defence, to be claimed before the Ministério Público, and to up to seven witnesses (those present are notified orally). -/
def defenceRequestOk (days witnesses : Nat) (toldProsecutor : Bool) : Bool :=
  decide (days ≤ 15) && decide (witnesses ≤ 7) && (days = 0 || toldProsecutor)

/-- A date for the later trial exists exactly when every waiting period ends before the 20th day after the detention. -/
theorem later_date_exists_iff (d : Nat) (ends : List Nat) :
    (∃ x, laterTrialDateOk d ends x = true) ↔ ∀ e ∈ ends, e < d + 20 := by
  simp only [laterTrialDateOk, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨x, h1, h2⟩ e he
    have := h1 e he; omega
  · intro h; exact ⟨d + 20, h, Nat.le_refl _⟩

/-- The longest defence period of art. 383 (15 days), counted from the detention, always leaves a date within art. 382 n.º 5. -/
theorem defence_period_fits (d n w : Nat) (b : Bool) (h : defenceRequestOk n w b = true) :
    ∃ x, laterTrialDateOk d [d + n] x = true := by
  rw [later_date_exists_iff]
  simp [defenceRequestOk] at h
  intro e he; simp at he; omega

inductive Closing | archive | provisionalSuspension
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 384 n.º 1 (vigor 2013-03-23). When the conditions of art. 280 or 281 are met, the Ministério Público, on its own motion or at the
request of the defendant or assistente, archives or provisionally suspends the case respectively, with the instruction judge's agreement. -/
def closing (conditions280 conditions281 judgeAgrees : Bool) : Closing → Bool
  | .archive => conditions280 && judgeAgrees
  | .provisionalSuspension => conditions281 && judgeAgrees

/-- Source: DL 78/1987 [corpo] art. 384 n.º 2 (vigor 2013-03-23). The instruction judge rules on the proposal in at most 48 hours (hour numbers; the start is taken to
be the proposal). Meanwhile the Ministério Público may interview the defendant (art. 143) to validate the detention and release them. -/
def judgeRuledInTime (proposed ruled : Nat) : Bool := decide (ruled ≤ proposed + 48)

/-- Source: DL 78/1987 [corpo] art. 384 n.º 3 (vigor 2013-03-23). If the judge does not agree, n.ºs 5 and 6 of art. 382 apply (date after the periods that apply, up to 20
days after the detention); but a defendant who did not use the right to time for the defence is summoned to appear within 15 days after
the detention. -/
def dateAfterRefusalOk (detained : Nat) (usedDefenceTime : Bool) (ends : List Nat) (date : Nat) : Bool :=
  if usedDefenceTime then laterTrialDateOk detained ends date else decide (date ≤ detained + 15)

/-- Why a provisional suspension failed (art. 282 n.º 4), with the day that starts the period. -/
inductive SuspensionFailure
  /-- breach of the injunctions and rules of conduct: day it was ascertained -/
  | breach (ascertained : Nat)
  /-- crime of the same nature committed during the suspension: day of the conviction -/
  | conviction (day : Nat)

/-- Source: DL 78/1987 [corpo] art. 384 n.º 4 (vigor 2013-03-23). After a failed suspension, last day for the Ministério Público to accuse for trial in the abbreviated
procedure: 90 days from the ascertainment of the breach or from the conviction. -/
def accusationAfterSuspension (C : Cal) : SuspensionFailure → Nat
  | .breach d => term C true d 90
  | .conviction d => term C true d 90

/-! ## Art. 389 — course of the summary trial -/

/-- What is put forward as the charge. -/
structure SummaryCharge where
  accusationPresented : Bool
  /-- the detaining authority's report is read out -/
  reportRead : Bool
  /-- the facts in the report are sufficient -/
  reportSufficient : Bool
  /-- an order of the Ministério Público completes the facts -/
  completedByOrder : Bool
  /-- that order was made before the presentation for trial -/
  orderBeforePresentation : Bool
  /-- that order is also read in the hearing -/
  orderRead : Bool

/-- Source: DL 78/1987 [corpo] art. 389 n.ºs 1 e 2 (vigor 2016-03-01). The accusation may be replaced by reading the report of the detaining authority; if its facts are
insufficient, they may be completed by an order of the Ministério Público made before the presentation for trial and also read. -/
def chargeOk (c : SummaryCharge) : Bool :=
  c.accusationPresented ||
    (c.reportRead && (c.reportSufficient || (c.completedByOrder && c.orderBeforePresentation && c.orderRead)))

/-- Evidence indicated in the application of n.º 3. -/
inductive IndicatedEvidence
  | witnessesToBring
  | attached
  /-- to be attached later: is the body in charge of the examination or asked for the document named? -/
  | toBeAttached (bodyNamed : Bool)
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 389 n.º 3 (vigor 2016-03-01). When it found further steps necessary and does not present an accusation, the Ministério Público must file an
application indicating the witnesses to bring or the other evidence attached or to be attached, naming in this last case the body
in charge of it. `application`: what was filed. -/
def evidenceApplicationOk (stepsNeeded accusationPresented : Bool) (application : Option (List IndicatedEvidence)) : Bool :=
  !(stepsNeeded && !accusationPresented) ||
    (match application with
     | none => false
     | some l => !l.isEmpty && l.all (fun e => e != .toBeAttached false))

/-- Source: DL 78/1987 [corpo] art. 389 n.º 4 (vigor 2016-03-01). Accusation, defence, claim for damages and its answer, when made orally, are documented in the minutes under arts.
363 and 364. -/
def oralPleadingOk (oral documentedInMinutes : Bool) : Bool := !oral || documentedInMinutes

/-- Source: DL 78/1987 [corpo] art. 389 n.º 5 (vigor 2016-03-01). The introductory statements of art. 339 are needed only where accusation and defence were not presented. -/
def introductoryStatementReplaced (accusationPresented defencePresented : Bool) : Bool := accusationPresented && defencePresented

/-- Source: DL 78/1987 [corpo] art. 389 n.º 6 (vigor 2016-03-01). Once the evidence is taken, each speaker has the floor only once, so there is no reply.
`l`: the turns taken, each with its minutes. -/
def oneTurnEach (l : List (Intervener × Nat)) : Bool := decide ((l.map (·.1)).Pairwise (· ≠ ·))

/-- Source: DL 78/1987 [corpo] art. 389 n.º 6 (vigor 2016-03-01). Closing arguments, each with its minutes: one turn each, "pelo prazo máximo de 30 minutos".
Reading A: 30 minutes for each speaker. -/
def summaryArgumentsA (l : List (Intervener × Nat)) : Bool := oneTurnEach l && l.all (fun x => decide (x.2 ≤ 30))

def totalMinutes : List (Intervener × Nat) → Nat
  | [] => 0
  | (_, m) :: t => m + totalMinutes t

/-- Source: DL 78/1987 [corpo] art. 389 n.º 6 (vigor 2016-03-01). Reading B: the 30 minutes are shared by all the speakers, who still have one turn each. -/
def summaryArgumentsB (l : List (Intervener × Nat)) : Bool := oneTurnEach l && decide (totalMinutes l ≤ 30)

/-- Reading B is the stricter one. They differ exactly when reading A is met but the speakers together exceed 30 minutes. Art. 360 n.º 3 says "para cada um
dos intervenientes"; art. 389 n.º 6 does not. -/
theorem summary_time_readings (l : List (Intervener × Nat)) :
    (summaryArgumentsB l = true → summaryArgumentsA l = true) ∧
    (summaryArgumentsA l ≠ summaryArgumentsB l ↔ summaryArgumentsA l = true ∧ 30 < totalMinutes l) := by
  have key : ∀ l : List (Intervener × Nat), ∀ x ∈ l, x.2 ≤ totalMinutes l := by
    intro l
    induction l with
    | nil => simp
    | cons y t ih =>
      intro x hx
      simp only [totalMinutes]
      rcases List.mem_cons.mp hx with rfl | h
      · omega
      · have := ih x h; omega
  have h1 : summaryArgumentsB l = true → summaryArgumentsA l = true := by
    simp only [summaryArgumentsA, summaryArgumentsB, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true]
    rintro ⟨h0, h⟩
    exact ⟨h0, fun x hx => by have := key l x hx; omega⟩
  refine ⟨h1, ?_⟩
  by_cases hb : totalMinutes l ≤ 30
  · have hAB : summaryArgumentsA l = true → summaryArgumentsB l = true := by
      simp only [summaryArgumentsA, summaryArgumentsB, Bool.and_eq_true, decide_eq_true_eq]
      exact fun h => ⟨h.1, hb⟩
    constructor
    · intro hne
      exact absurd (Bool.eq_iff_iff.mpr ⟨hAB, h1⟩) hne
    · intro h; omega
  · have hB : summaryArgumentsB l = false := by simp [summaryArgumentsB, hb]
    rw [hB]
    constructor
    · intro h; exact ⟨by simpa using h, by omega⟩
    · intro h; simp [h.1]

/-! ## Art. 391-B — accusation in the abbreviated procedure -/

/-- How an element of the accusation is given. -/
inductive Element | missing | stated | byReference
  deriving DecidableEq

/-- The elements of art. 283 n.º 3 now in force (f to h are revoked); c) matters only when there are such circumstances. -/
structure AccusationText where
  identification : Element
  facts : Element
  /-- circumstances for special mitigation or exemption from penalty exist -/
  mitigationExists : Bool
  mitigation : Element
  provisions : Element
  evidence : Element
  dateAndSignature : Element

/-- Source: DL 78/1987 [corpo] art. 391-B n.º 1 (vigor 2026-09-01). The accusation has the elements of art. 283 n.º 3. Only the identification of the defendant and the
narration of the facts may be given, in whole or in part, by reference to the report or the complaint. -/
def AccusationText.valid (a : AccusationText) : Bool :=
  a.identification != .missing && a.facts != .missing && (!a.mitigationExists || a.mitigation == .stated) &&
    a.provisions == .stated && a.evidence == .stated && a.dateAndSignature == .stated

/-- Kind of crime by what the proceedings depend on. -/
inductive CrimeKind | publicCrime | onComplaint | onPrivateAccusation
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 391-B n.º 2 (vigor 2026-09-01). Last day to accuse: 90 days from learning of the crime (art. 241) for a public crime, from the complaint in the
other cases; after a failed provisional suspension (`failed`), the 90 days of art. 384 n.º 4. The period runs in judicial holidays (103 n.º 2 d)). -/
def abbreviatedAccusationDue (C : Cal) (k : CrimeKind) (learned complaint : Nat) (failed : Option SuspensionFailure) : Nat :=
  match failed with
  | some f => accusationAfterSuspension C f
  | none => term C true (if k = .publicCrime then learned else complaint) 90

/-- Source: DL 78/1987 [corpo] art. 391-B n.º 3 (vigor 2026-09-01). When the proceedings depend on a private accusation, the Ministério Público accuses only after that accusation was made
under art. 285 (`privateAccusation`: its day). -/
def prosecutorMayAccuse (k : CrimeKind) (privateAccusation : Option Nat) (day : Nat) : Bool :=
  k != .onPrivateAccusation || (match privateAccusation with | none => false | some p => decide (p ≤ day))

/-- Source: DL 78/1987 [corpo] art. 391-B n.º 4 (vigor 2026-09-01). Provisions also applied, "correspondentemente", in the abbreviated procedure: arts. 280 to 282 (archiving,
suspension) and 283 n.ºs 5 and 6 (communication of the accusation). Pairs (article, n.º), n.º 0 for the whole article. -/
def appliedToAbbreviated : List (Nat × Nat) := [(280, 0), (281, 0), (282, 0), (283, 5), (283, 6)]

/-! ## Art. 394 — request in the "sumaríssimo" procedure -/

/-- The request of the Ministério Público. -/
structure PenaltyRequest where
  written : Bool
  defendantIdentified : Bool
  /-- the facts are described "por artigos" -/
  factsByArticles : Bool
  provisionsViolated : Bool
  evidence : Bool
  /-- summary of why a prison sentence should not be applied in the case -/
  reasonsAgainstPrison : Bool
  /-- the sanctions actually proposed -/
  sanctionsProposed : Bool
  /-- exact amount of reparation, in cents -/
  reparation : Option Nat

/-- Source: DL 78/1987 [corpo] art. 394 n.ºs 1 e 2 (vigor 2026-09-01). What the written request must contain. The exact reparation is required only when art. 82-A (reparation to
the victim) is to be applied. -/
def PenaltyRequest.complete (r : PenaltyRequest) (reparationApplies : Bool) : Bool :=
  r.written && r.defendantIdentified && r.factsByArticles && r.provisionsViolated && r.evidence && r.reasonsAgainstPrison &&
    r.sanctionsProposed && (!reparationApplies || r.reparation.isSome)

/-! ## Arts. 398-C and 398-E — request for forfeiture -/

/-- The request for forfeiture. -/
structure ForfeitureRequest where
  affectedIdentified : Bool
  /-- statement that the affected persons could not be identified -/
  statesNotIdentifiable : Bool
  goodsOrValue : Bool
  /-- summary of the facts (may refer to the accusation) -/
  facts : Element
  /-- indication of the evidence (may refer to the accusation) -/
  evidence : Element
  provisions : Bool

/-- Source: DL 78/1987 [corpo] art. 398-C n.º 2 (vigor 1900-01-01). Contents of the request for forfeiture. -/
def ForfeitureRequest.complete (r : ForfeitureRequest) : Bool :=
  (r.affectedIdentified || r.statesNotIdentifiable) && r.goodsOrValue && r.facts != .missing && r.evidence != .missing && r.provisions

/-- How the inquiry ended for the Ministério Público. -/
inductive InquiryEnd
  /-- it accused, on this day -/
  | accused (day : Nat)
  /-- it archived, but a "despacho de pronúncia" followed; day that starts the period (the text does not name it) -/
  | archivedThenIndicted (start : Nat)

/-- Source: DL 78/1987 [corpo] art. 398-C n.ºs 1 e 3 (vigor 1900-01-01). The request is made with the accusation; if the inquiry was archived but the defendant is later sent to trial, in 20 days.
Art. 107 n.º 6 doubles that period in cases of exceptional complexity (`complex`). -/
def forfeitureRequestDue (C : Cal) (runs complex : Bool) : InquiryEnd → Nat
  | .accused d => d
  | .archivedThenIndicted s => term C runs s (if complex then 40 else 20)

/-- Source: DL 78/1987 [corpo] art. 398-C n.º 4 (vigor 1900-01-01). The request may be altered up to the 30th day before the date set for the first trial hearing, if it became
known later that the goods or the value were wrong. -/
def alterationOk (knownLater : Bool) (altered hearing : Nat) : Bool := knownLater && decide (altered + 30 ≤ hearing)

/-- Source: DL 78/1987 [corpo] art. 398-C n.º 5 (vigor 1900-01-01); DL 78/1987 [corpo] art. 398-E n.º 4 (vigor 1900-01-01). The lists of witnesses follow art. 283 n.º 3 e) and n.º 7:
20 witnesses, 5 of them on character, more only if the need is shown. -/
def forfeitureRosterOk (r : Roster) (needShown : Bool) : Bool := rosterOk r needShown

/-- Last day to answer for one person notified on day `s`. -/
def answerTerm (C : Cal) (runs complex : Bool) (s : Nat) : Nat := term C runs s (if complex then 40 else 20)

/-- Source: DL 78/1987 [corpo] art. 398-E n.º 1 (vigor 1900-01-01). Last day for the affected person to answer, with the list of witnesses: 20 days from notification of the request or of its
alteration, doubled by art. 107 n.º 6 in cases of exceptional complexity. By art. 113 n.º 14, if several persons were notified on different days
(`first :: others`), all may answer until the last of their periods ends. -/
def answerDue (C : Cal) (runs complex : Bool) (first : Nat) (others : List Nat) : Nat :=
  (others.map (answerTerm C runs complex)).foldl max (answerTerm C runs complex first)

/-- What an answer to the request leads to. -/
structure AnswerEffect where
  /-- the facts are taken as admitted -/
  deemedAdmitted : Bool
  /-- the court still weighs all the evidence in the case -/
  evidenceWeighed : Bool
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-E n.ºs 1 e 2 (vigor 1900-01-01). The answer needs no special form and failing to answer admits nothing; in either case the court considers all the
evidence produced. -/
def effectOfAnswer (_answered : Bool) : AnswerEffect := ⟨false, true⟩

/-- Source: DL 78/1987 [corpo] art. 398-E n.º 3 (vigor 1900-01-01). With the list of witnesses the affected person may name experts and technical consultants to be notified, and any other evidence
they find suited to the defence. -/
def otherEvidenceTimely (withWitnessList : Bool) : Bool := withWitnessList

theorem foldl_max_ge (l : List Nat) (a : Nat) : a ≤ l.foldl max a := by
  induction l generalizing a with
  | nil => simp
  | cons x t ih => exact Nat.le_trans (Nat.le_max_left a x) (ih (max a x))

theorem answerDue_ge (C : Cal) (runs complex : Bool) (s : Nat) (o : List Nat) :
    s + (if complex then 40 else 20) ≤ answerDue C runs complex s o :=
  Nat.le_trans (cpc_ge C runs s _) (foldl_max_ge _ _)

/-- **Finding.** With exceptional complexity, an alteration made on the last day allowed by 398-C n.º 4 (the 30th before the hearing) can be answered until at least 10
days after the date set for the hearing, whatever the calendar and however quickly it is notified. -/
theorem complex_contest_outlasts_hearing (C : Cal) (runs : Bool) (altered hearing notified : Nat) (others : List Nat)
    (hLast : altered + 30 = hearing) (hNotified : altered ≤ notified) :
    alterationOk true altered hearing = true ∧ hearing + 10 ≤ answerDue C runs true notified others := by
  have h := answerDue_ge C runs true notified others
  simp at h
  refine ⟨by simp [alterationOk]; omega, by omega⟩

/-- With exceptional complexity the answer can be complete before the hearing only if the alteration came more than 40 days before it. -/
theorem complex_safe_alteration (C : Cal) (runs : Bool) (altered hearing notified : Nat) (others : List Nat)
    (hNotified : altered ≤ notified) (h : answerDue C runs true notified others < hearing) : altered + 40 < hearing := by
  have h1 := answerDue_ge C runs true notified others
  simp at h1; omega

/-- Without complexity the clash appears through the judicial holidays: alteration notified on 12 July 2027, 57 days before a hearing on 7
September, can be answered until 17 September. -/
theorem summer_contest_outlasts_hearing :
    alterationOk true (Date.toDays ⟨2027, 7, 12⟩) (Date.toDays ⟨2027, 9, 7⟩) = true ∧
    answerDue pt false false (Date.toDays ⟨2027, 7, 12⟩) [] = Date.toDays ⟨2027, 9, 17⟩ := by
  decide +kernel

/-- Art. 313 n.º 1 lets the date of the hearing be notified 20 days before it. If that is done less than 30 days before, no alteration is possible
any more when the Ministério Público learns the date. -/
theorem alteration_closed_when_date_notified (dateNotified hearing altered : Nat) (h2 : hearing < dateNotified + 30)
    (hAfter : dateNotified ≤ altered) : alterationOk true altered hearing = false := by
  simp [alterationOk]; omega

end Law.Acts.DL_78_1987.P003
