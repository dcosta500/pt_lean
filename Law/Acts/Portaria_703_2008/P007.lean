import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 703/2008 — Disciplinary regulation of volunteer firefighters (anexo), batch 007

## Articles formalized (all, [anexo])
4 (prescription of the right to open proceedings: 3 years / 3 months from the commander's knowledge;
prescription of the proceedings: 1 year without notified final decision), 8 (scale of penalties, 10–180 day
suspension, publication within 10 working days, trainees: only advertência, exclusion from the traineeship),
15 (suspension frames 10–60 / 61–180 days), 17 (special mitigating circumstances, > 10 years of service),
19 (special aggravating circumstances, premeditação ≥ 24 h, reincidência within one year, acumulação),
21 (suspension of execution 1–3 years, suspension of registration of repreensão, caducidade),
22 (prescription of penalties 6 months / 1 / 2 / 5 years), 23 (when a written process is required;
5-day written defence), 26 (instruction: start ≤ 10 days, end ≤ 45 days from effective start unless extended),
27 (effects from the day after notification or 15 days after the aviso), 28 (appeal: 15 working days,
60-day decision, suspensive effect; ANPC appeal within the CPA art. 168 n.º 2 period, a parameter).

## Modelling choices and readings
* Periods in years/months are counted with a local `addMonths` (same day, clamped to the month
  end); a period is "decorrido" on the days after the end date, because it lasts until 24:00 of
  the corresponding day (Código Civil, art. 279 c)). The periods in days of arts. 23 n.º 4
  and 26 end on `periodEnd` (see art. 29 below). On the 15 days of art. 27 an effect starts, so they
  do not move. Arts. 8 n.º 2 and 28 n.ºs 1 and 4 take the number of days elapsed as an input, in
  working days for art. 8 n.º 2 and for the 15 days of art. 28 n.º 1; the 60 days of the council's
  decision are only a number.
* Art. 15 n.º 2–3 list conduct "nomeadamente": which frame applies is a judgment input (`SuspensionGravity`).
* Art. 17 / 19 n.º 1 lists are open ("nomeadamente") in art. 17: an `other` Bool input is kept; art. 19 n.º 1 is
  closed. Judgment items (zeal, "serviços relevantes", "vontade determinada") are Bool inputs.
* Art. 21 n.º 1 "não inferior a um ano nem superior a três" encoded as 12–36 months.
* Art. 29 gives the rules on counting: the day of the event does not count, the period «corre
  continuadamente, incluindo-se sábados, domingos e feriados», and an end on a day «em que os
  serviços administrativos estejam encerrados» moves to the first working day, so also from a
  Saturday (`periodEnd`, with the national calendar). The five days of art. 23 n.º 4 are counted
  so. N.º 2 excludes Saturdays, Sundays and holidays only for «a resposta à nota de culpa», and the
  defence of art. 23 n.º 4 comes «sem dependência de processo escrito» (art. 23 n.º 2).
* Art. 28 n.º 4: the CPA art. 168 n.º 2 period was not read; it is the parameter `cpaPeriodDays`.

## Notes (not findings)
* Art. 22 gives no prescription period for advertência (art. 8 n.º 1 a)); `pena_prescription_monotone`
  shows the other four periods grow with severity and align with the art. 15 frames
  (`prescription_matches_frames`).
* A suspension of execution (art. 21 n.º 1, up to 3 years from notification) can outlast the prescription
  period of the suspended penalty (art. 22 b)/c), 1–2 years from inimpugnability): `exec_suspension_outlasts`.
  Whether a penalty whose suspension "caduca" in year 3 can still be executed is not settled by these articles;
  noted, not claimed as a finding (the general disciplinary regime referred to elsewhere may settle it).
* Art. 23 n.º 4 says "Para os efeitos do disposto no n.º 3" for the 5-day written defence, though the defence
  right is in n.º 2 (n.º 3 is the auto of diligences for repreensão); read as applying to n.º 2–3.
* Art. 8 n.º 4: a trainee can be excluded after a single infraction deserving more than advertência (b)), but
  needs two advertências under a) (`trainee_single_serious_infraction_excludes`). Intended asymmetry.

## Findings
None.

## Left out
Art. 4 n.º 3 and 5 (they apply art. 6 n.º 3–5 and 7–8 of the Estatuto Disciplinar, not read: suspension /
interruption of prescription not modelled), registration and communication addressees of art. 8 n.º 2,
art. 26 n.º 3 (information duty), art. 28 n.º 5 (contentious review, general terms).
-/

namespace Law.Acts.Portaria_703_2008.P007

open Law
open Law.Prazos (pt roll)

/-- Same day `n` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- A period of `n` months counted from `start` has elapsed by `now`: its last day is over.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def monthsElapsed (start now : Date) (n : Nat) : Bool := decide (addMonths start n < now)

/-! ## Art. 4 — prescription of disciplinary proceedings -/

/-- Source: Portaria 703/2008 [anexo] art. 4 n.º 1 (vigor 2014-02-08). The right to open proceedings
prescribes 3 years after the fault; or (n.º 2) when the commander knew of the fault and did not open
proceedings within 3 months. -/
def rightToProceedPrescribed (faultDate : Date) (commanderKnew : Option Date) (opened : Option Date)
    (now : Date) : Bool :=
  let n1 := monthsElapsed faultDate now 36 && (match opened with
    | some o => decide (addMonths faultDate 36 < o)
    | none => true)
  let n2 := match commanderKnew with
    | none => false
    | some k => monthsElapsed k now 3 && (match opened with
        | some o => decide (addMonths k 3 < o)
        | none => true)
  n1 || n2

/-- Source: Portaria 703/2008 [anexo] art. 4 n.º 4 (vigor 2014-02-08). The proceedings prescribe one year
after being opened if the accused has not been notified of the final decision within that year. -/
def proceedingsPrescribed (opened : Date) (finalNotified : Option Date) (now : Date) : Bool :=
  monthsElapsed opened now 12 && (match finalNotified with
    | some f => decide (addMonths opened 12 < f)
    | none => true)

/-- Knowledge by the commander shortens, never lengthens, the window (n.º 2 is an additional ground). -/
theorem knowledge_only_adds (f : Date) (k : Option Date) (o : Option Date) (now : Date) :
    rightToProceedPrescribed f none o now = true → rightToProceedPrescribed f k o now = true := by
  simp [rightToProceedPrescribed]; intro h1 h2; simp [h1, h2]

/-- Fault on 10 January 2024, known on the 15th: the last day to open proceedings is 15 April
2024. Without that knowledge, it is 10 January 2027. -/
example :
    let conhecida : Option Date := some ⟨2024, 1, 15⟩
    rightToProceedPrescribed ⟨2024, 1, 10⟩ conhecida none ⟨2024, 4, 15⟩ = false ∧
    rightToProceedPrescribed ⟨2024, 1, 10⟩ conhecida none ⟨2024, 4, 16⟩ = true ∧
    rightToProceedPrescribed ⟨2024, 1, 10⟩ conhecida (some ⟨2024, 4, 15⟩) ⟨2025, 1, 1⟩ = false ∧
    rightToProceedPrescribed ⟨2024, 1, 10⟩ conhecida (some ⟨2024, 4, 16⟩) ⟨2025, 1, 1⟩ = true ∧
    rightToProceedPrescribed ⟨2024, 1, 10⟩ none none ⟨2027, 1, 10⟩ = false ∧
    rightToProceedPrescribed ⟨2024, 1, 10⟩ none none ⟨2027, 1, 11⟩ = true := by
  decide

/-- Proceedings opened on 10 March 2024: the final decision can be notified until 10 March 2025. -/
example :
    proceedingsPrescribed ⟨2024, 3, 10⟩ none ⟨2025, 3, 10⟩ = false ∧
    proceedingsPrescribed ⟨2024, 3, 10⟩ none ⟨2025, 3, 11⟩ = true ∧
    proceedingsPrescribed ⟨2024, 3, 10⟩ (some ⟨2025, 3, 10⟩) ⟨2025, 6, 1⟩ = false := by
  decide

/-! ## Art. 8 — scale of penalties -/

inductive Pena | advertencia | repreensao | suspensao (days : Nat) | demissao
  deriving DecidableEq, Repr

/-- Source: Portaria 703/2008 [anexo] art. 8 n.º 1 (vigor 2014-02-08). Admissible penalties; suspension
from 10 to 180 days. -/
def Pena.admissible : Pena → Bool
  | .suspensao d => decide (10 ≤ d ∧ d ≤ 180)
  | _ => true

/-- Severity rank of the scale of art. 8 n.º 1 (a) to d)). -/
def Pena.rank : Pena → Nat
  | .advertencia => 0 | .repreensao => 1 | .suspensao _ => 2 | .demissao => 3

/-- Source: Portaria 703/2008 [anexo] art. 8 n.º 2 (vigor 2014-02-08). Penalties b) to d) must be published,
registered and communicated within 10 working days (input: working days elapsed). -/
def needsPublication (p : Pena) : Bool := decide (1 ≤ p.rank)

def publicationOnTime (p : Pena) (workingDaysElapsed : Nat) : Bool :=
  !needsPublication p || decide (workingDaysElapsed ≤ 10)

/-- Source: Portaria 703/2008 [anexo] art. 8 n.º 3 (vigor 2014-02-08). Trainees (bombeiro voluntário and
oficial bombeiro careers) can only receive advertência. -/
def applicableToTrainee (p : Pena) : Bool := p == .advertencia

/-- Source: Portaria 703/2008 [anexo] art. 8 n.º 4 (vigor 2014-02-08). The commander may exclude a trainee
(a) after more than one advertência or (b) when the infraction would deserve a penalty above advertência;
exclusion bars a new traineeship for one year (12 months). -/
def traineeExclusionAllowed (advertenciasApplied : Nat) (deservedPena : Pena) : Bool :=
  decide (advertenciasApplied > 1) || decide (deservedPena.rank > 0)

def newTraineeshipBarMonths : Nat := 12

theorem trainee_single_serious_infraction_excludes :
    traineeExclusionAllowed 0 (.suspensao 10) = true ∧ traineeExclusionAllowed 1 .advertencia = false := by
  decide

/-! ## Art. 15 — suspension frames -/

inductive SuspensionGravity | moderate | grave
  deriving DecidableEq, Repr

/-- Source: Portaria 703/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). 10–60 days for the n.º 2 conduct;
(n.º 3) 61–180 days for the n.º 3 conduct (gravity is a judgment input). -/
def suspensionFrame : SuspensionGravity → Nat × Nat
  | .moderate => (10, 60)
  | .grave => (61, 180)

def inFrame (g : SuspensionGravity) (d : Nat) : Bool :=
  decide ((suspensionFrame g).1 ≤ d ∧ d ≤ (suspensionFrame g).2)

/-- The two frames of art. 15 partition exactly the 10–180 range of art. 8 n.º 1 c). -/
theorem suspension_frames_partition (d : Nat) :
    (Pena.suspensao d).admissible = (inFrame .moderate d || inFrame .grave d) ∧
    ¬ (inFrame .moderate d = true ∧ inFrame .grave d = true) := by
  simp only [Pena.admissible, inFrame, suspensionFrame]
  constructor
  · by_cases h1 : 10 ≤ d <;> by_cases h2 : d ≤ 60 <;> by_cases h3 : 61 ≤ d <;> by_cases h4 : d ≤ 180 <;>
      simp [h1, h2, h3, h4] <;> omega
  · simp; omega

/-! ## Art. 17 / 19 — circumstances -/

/-- Source: Portaria 703/2008 [anexo] art. 17 (vigor 1900-01-01). Special mitigating circumstances (open
list): more than 10 years of service with exemplary zeal, spontaneous confession, relevant services,
provocation, well-meant obedience to an undue order, or another circumstance. -/
def specialMitigation (yearsService : Nat) (exemplaryZeal confession relevantServices provocation
    wellMeantObedience other : Bool) : Bool :=
  (decide (yearsService > 10) && exemplaryZeal) || confession || relevantServices || provocation ||
    wellMeantObedience || other

/-- Source: Portaria 703/2008 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Premeditação: design formed at least
24 hours before the infraction. -/
def premeditacao (hoursBefore : Nat) : Bool := decide (24 ≤ hoursBefore)

/-- Source: Portaria 703/2008 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Reincidência: infraction committed
before one year has passed since the end of serving the earlier penalty. -/
def reincidencia (priorPenaEnded infraction : Date) : Bool :=
  decide (priorPenaEnded ≤ infraction) && decide (infraction < addMonths priorPenaEnded 12)

/-- Source: Portaria 703/2008 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Acumulação: two or more infractions on
the same occasion, or one committed before the earlier one was punished. -/
def acumulacao (sameOccasion : Bool) (laterInfraction : Date) (earlierPunished : Option Date) : Bool :=
  sameOccasion || (match earlierPunished with
    | none => true
    | some p => decide (laterInfraction < p))

/-- Source: Portaria 703/2008 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Special aggravating circumstances
a)–g): intent to harm, foreseeable harm produced, premeditação, conluio, during a penalty or suspended
execution, reincidência, acumulação. -/
def specialAggravation (intentToHarm foreseeableHarm : Bool) (hoursBefore : Nat) (conluio
    duringPenaOrSuspension isReincidencia isAcumulacao : Bool) : Bool :=
  intentToHarm || foreseeableHarm || premeditacao hoursBefore || conluio || duringPenaOrSuspension ||
    isReincidencia || isAcumulacao

example : reincidencia ⟨2024, 3, 1⟩ ⟨2025, 2, 28⟩ = true ∧ reincidencia ⟨2024, 3, 1⟩ ⟨2025, 3, 1⟩ = false := by
  decide

/-! ## Art. 21 — suspension of execution -/

/-- Source: Portaria 703/2008 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Only the suspension penalty may have
its execution suspended, for 12 to 36 months from notification (weighing is a judgment input); (n.º 2) for
repreensão only the registration may be suspended. -/
def executionSuspensionValid (p : Pena) (months : Nat) (weighedFavourably : Bool) : Bool :=
  match p with
  | .suspensao _ => weighedFavourably && decide (12 ≤ months ∧ months ≤ 36)
  | _ => false

def registrationSuspensionAllowed (p : Pena) (weighedFavourably : Bool) : Bool :=
  p == .repreensao && weighedFavourably

/-- Source: Portaria 703/2008 [anexo] art. 21 n.º 3 (vigor 1900-01-01). The suspension lapses if the
firefighter is punished again in disciplinary proceedings during the suspension period. -/
def executionSuspensionLapses (notified : Date) (months : Nat) (newConviction : Option Date) : Bool :=
  match newConviction with
  | none => false
  | some c => decide (notified ≤ c) && decide (c < addMonths notified months)

/-! ## Art. 22 — prescription of penalties -/

/-- Source: Portaria 703/2008 [anexo] art. 22 (vigor 2014-02-08). Prescription period in months from the date
the decision became unchallengeable: 6 (repreensão), 12 (suspension up to 60 days), 24 (61–180 days),
60 (demissão); none stated for advertência. -/
def penaPrescriptionMonths : Pena → Option Nat
  | .advertencia => none
  | .repreensao => some 6
  | .suspensao d => if d ≤ 60 then some 12 else some 24
  | .demissao => some 60

def penaPrescribed (p : Pena) (unchallengeable now : Date) : Bool :=
  match penaPrescriptionMonths p with
  | none => false
  | some n => monthsElapsed unchallengeable now n

/-- The six months of a repreensão unchallengeable since 10 March 2024 end on 10 September. -/
example :
    penaPrescribed .repreensao ⟨2024, 3, 10⟩ ⟨2024, 9, 10⟩ = false ∧
    penaPrescribed .repreensao ⟨2024, 3, 10⟩ ⟨2024, 9, 11⟩ = true := by
  decide

/-- Prescription periods grow with severity across admissible penalties. -/
theorem pena_prescription_monotone (p q : Pena) (m n : Nat)
    (hp : penaPrescriptionMonths p = some m) (hq : penaPrescriptionMonths q = some n)
    (hpq : p.rank < q.rank) : m < n := by
  cases p <;> cases q <;> simp [Pena.rank, penaPrescriptionMonths] at * <;>
    (try split at hp) <;> (try split at hq) <;> simp_all <;> omega

/-- The art. 22 b)/c) bands coincide with the art. 15 frames. -/
theorem prescription_matches_frames (d : Nat) :
    (inFrame .moderate d = true → penaPrescriptionMonths (.suspensao d) = some 12) ∧
    (inFrame .grave d = true → penaPrescriptionMonths (.suspensao d) = some 24) := by
  simp only [inFrame, suspensionFrame, penaPrescriptionMonths]
  constructor <;> intro h <;> simp at h <;> split <;> simp <;> omega

/-- A maximal execution suspension (36 months) outlasts the prescription period of any suspension penalty. -/
theorem exec_suspension_outlasts (d : Nat) (n : Nat) (h : penaPrescriptionMonths (.suspensao d) = some n) :
    executionSuspensionValid (.suspensao d) 36 true = true ∧ n < 36 := by
  simp [penaPrescriptionMonths, executionSuspensionValid] at *; split at h <;> simp at h <;> omega

/-! ## Art. 23 — written process -/

/-- Source: Portaria 703/2008 [anexo] art. 23 n.º 1 (vigor 2014-02-08). Suspension and demissão always require
disciplinary proceedings; (n.º 2) advertência and repreensão do not, but require hearing and defence. -/
def requiresProcess (p : Pena) : Bool := decide (2 ≤ p.rank)

/-- Source: Portaria 703/2008 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Last day (as a day number)
of a period of `n` days counted from `day`: an end on a day on which the services are closed moves
to the first working day. -/
def periodEnd (day n : Nat) : Nat := roll pt.opn (day + n)

/-- Written defence within at most five running days. The article does not say from which day they
run: `start` is the day on which the accused is called to the defence.

Source: Portaria 703/2008 [anexo] arts. 23 n.º 4 (vigor 2014-02-08), 29 n.º 1 (vigor 1900-01-01). -/
def writtenDefenceOnTime (start submitted : Date) : Bool :=
  decide (submitted.toDays ≤ periodEnd start.toDays 5)

/-- From Monday 16 March 2026 the five days end on Saturday and pass to Monday 23; from Tuesday 17,
they end on Sunday and pass to the same day. -/
example :
    writtenDefenceOnTime ⟨2026, 3, 16⟩ ⟨2026, 3, 23⟩ = true ∧
    writtenDefenceOnTime ⟨2026, 3, 16⟩ ⟨2026, 3, 24⟩ = false ∧
    writtenDefenceOnTime ⟨2026, 3, 17⟩ ⟨2026, 3, 24⟩ = false := by decide +kernel

/-- Source: Portaria 703/2008 [anexo] art. 23 n.º 3 (vigor 2014-02-08). For repreensão, an auto of
diligences is drawn up at the accused's request, before two witnesses named by the accused. -/
def autoRequired (p : Pena) (accusedRequested : Bool) : Bool := p == .repreensao && accusedRequested

def autoWitnesses : Nat := 2

/-! ## Art. 26 — instruction -/

/-- Source: Portaria 703/2008 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Instruction must start within 10 days
of the instructor's notification. -/
def instructionStartDeadline (instructorNotified : Date) : Date :=
  Date.ofDays (periodEnd instructorNotified.toDays 10)

/-- Source: Portaria 703/2008 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Instruction ends within 45 days of its
effective start, unless (n.º 1) the commander extends it on a reasoned proposal in cases of exceptional
complexity (`none` = no fixed deadline). -/
def instructionEndDeadline (effectiveStart : Date) (proposal exceptionalComplexity commanderOrder : Bool) :
    Option Date :=
  if proposal && exceptionalComplexity && commanderOrder then none
  else some (Date.ofDays (periodEnd effectiveStart.toDays 45))

theorem extension_needs_all (s : Date) (a b c : Bool) :
    instructionEndDeadline s a b c = none ↔ (a = true ∧ b = true ∧ c = true) := by
  cases a <;> cases b <;> cases c <;> simp [instructionEndDeadline]

/-- Notified on 11 March 2026: the 10 days end on Saturday, the 21st, and pass to Monday. Started on
16 April: the 45 days end on Sunday, 31 May, and pass to 1 June. -/
example :
    instructionStartDeadline ⟨2026, 3, 11⟩ = ⟨2026, 3, 23⟩ ∧
    instructionEndDeadline ⟨2026, 4, 16⟩ false false false = some ⟨2026, 6, 1⟩ := by
  decide +kernel

/-! ## Art. 27 — effects of penalties -/

/-- Source: Portaria 703/2008 [anexo] art. 27 (vigor 1900-01-01). The penalty takes effect the day after
notification or, if notification is impossible, 15 days after publication of the aviso. -/
def penaEffectiveFrom (notified : Option Date) (avisoPublished : Date) : Date :=
  match notified with
  | some n => n.addDays 1
  | none => avisoPublished.addDays 15

/-! ## Art. 28 — appeals -/

/-- Source: Portaria 703/2008 [anexo] art. 28 n.º 1 (vigor 2014-02-08). Appeal from the commander of a corps
held by an association to the disciplinary council within 15 working days of notification (n.º 2);
the council decides within 60 days; (n.º 3) the appeal has suspensive effect. -/
def appealOnTime (workingDaysSinceNotification : Nat) : Bool := decide (workingDaysSinceNotification ≤ 15)

def councilDecisionDays : Nat := 60

def appealSuspensive : Bool := true

/-- Source: Portaria 703/2008 [anexo] art. 28 n.º 4 (vigor 2014-02-08). Optional appeal from the district
operational commander to the ANPC president within the CPA art. 168 n.º 2 period (parameter). -/
def anpcAppealOnTime (cpaPeriodDays daysSinceNotification : Nat) : Bool :=
  decide (daysSinceNotification ≤ cpaPeriodDays)

end Law.Acts.Portaria_703_2008.P007
