import Law.Common
import Law.Prazos.Counting

/-!
# Lei Orgânica 2/2009 (Regulamento de Disciplina Militar), batch 001

## Articles formalized
* art. 2 (decreto): entry into force 30 days after publication; favourable application of the old RDM to pending cases.
* anexo art. 27 (licença por mérito), 28 (dispensa de serviço), 29 (comportamento exemplar).
* anexo art. 33, 34, 35 (duration bounds of proibição de saída, suspensão de serviço, prisão disciplinar; place and
  interruption of the proibição de saída).
* anexo art. 40 (aggravating circumstances, with reincidência, acumulação and premeditação computed).
* anexo art. 47, 48 (effects of suspensão de serviço and prisão disciplinar), 52 (counting the time of a penalty).
* anexo art. 55 (prescription of the disciplinary procedure), 56 (prescription of penalties),
  59 (annulment for good conduct), 62 (recording of punishments).
* anexo art. 76 (secrecy of the process), 85 (queixa), 89 (despacho liminar), 91 (escusa e suspeição do instrutor),
  93 (start and end of the instruction), 97 (end of instruction), 98 (accusation), 99 (defence).

## Modelling choices and readings
* Dates are `Law.Date`; "meses" are calendar months clamped to the last day of the month, "anos" are 12 months.
* Periods of the annex in days: the period «suspende-se nos sábados, domingos e feriados» (anexo
  art. 82 b)) and an end on a closed day moves to the next working day (c)). In the short
  deadlines the days since the trigger come already counted that way from the caller, and the act
  is in time while they are `≤` the limit. The instruction of art. 93 is computed from day numbers
  (`fimPrazo`).
* Durations of penalties, leaves and windows (arts. 27, 28, 33 to 35, 52) are plain days, not
  periods.
* Statute lists of penalties come from art. 30 (not in this batch): five ordinary penalties by increasing gravity plus
  the three that apply only to some categories; the three extra ones are ranked above prisão disciplinar.
* Art. 2 n.º 1: "30 dias após a sua publicação" is read as publication date plus 30 days.
* Art. 28 n.º 2: "no máximo de três vezes, em cada período de 30 dias" is read as a sliding window: no run of
  30 consecutive days may contain more than three dispensas de escala.
* Art. 40 n.º 2: the literal reading is used: an infraction is recidivist if committed before six months have elapsed
  over the end of the previous penalty (so it also covers an infraction committed while that penalty is still being
  served, which overlaps with the circumstance of alínea f).
* Art. 52 n.º 1: the penalty starting on day `s` with `n` days ends on day `s + n` (at the hour the guard parade is relieved).
* Art. 55 is a prescription, so its ends do not pass to a working day, not even that of the six
  months of n.º 3. The six months of art. 129 n.º 2 (batch 002) are a period for an act, and their
  end does.
* Art. 55: interruption restarts the whole period (the text says only "interrompe-se"); the criminal-law period of
  n.º 2 is subject to the same interruptions and suspensions; suspension intervals supplied by the caller must be
  disjoint. A suspension of alínea a) counts only if the process ends up establishing infractions of which the
  militar is responsible, one of alínea b) only if it is decided that the facts are not a military crime.
* Art. 59: "punido ... decorridos os prazos" is read as: no other punishment (disciplinary or criminal) imposed
  within the period counted from the start of execution.
* Art. 62 n.º 2: "e mais graves" is read as: penalties more serious than proibição de saída.
* Art. 93 n.º 2: "não devendo exceder, em regra, 90 dias" has two readings (the extension alone, or the whole
  instruction); both are defined and compared (`ext_total_reading_stricter`). "Em regra" is not modelled.
* Art. 99 n.º 2: "até ao limite de 30 dias" is read as a limit on the total defence period, not on the extra time;
  an over-long grant is ineffective (the basic 10 days stay), not truncated.
* Open-textured facts (excepcional zelo, imperiosa necessidade de serviço, suspeita razoável, lesão de direitos) are
  `Bool` inputs.

## Findings
None.

## Left out
Art. 13 (dever de autoridade) is triaged as open-textured. Art. 40 n.º 1 g) (maior posto ou antiguidade) is a `Bool`.
Art. 62 n.º 3 (form of the recording), art. 33 n.º 3 beyond the place, the content of the decisions in art. 89 beyond
reasoning and notification, art. 98 n.º 2's merging of processes beyond the single accusation.
-/

namespace Law.Acts.LO_2_2009.P001

open Law
open Law.Prazos (cpaEnd pt)

/-! ## Helpers -/

/-- Last day of a period of `n` days that starts with an event on `inicio`: Saturdays, Sundays and
holidays are not counted, and an end on a day the service is closed moves to the next working day.

Source: LO 2/2009 [anexo] art. 82 a), b) e c) (vigor 1900-01-01). -/
def fimPrazo (inicio n : Nat) : Nat := cpaEnd pt false inicio n

/-- Add calendar months, clamping the day to the last day of the resulting month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add calendar years (12 months each). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- The penalties of art. 30, ordinary ones in increasing gravity, then those reserved to some categories. -/
inductive Penalty
  | repreensao
  | repreensaoAgravada
  | proibicaoSaida
  | suspensaoServico
  | prisaoDisciplinar
  | reformaCompulsiva
  | separacaoServico
  | cessacaoCompulsiva
  deriving DecidableEq, Repr

/-- Gravity rank used for comparisons (art. 30 n.º 1 order; the n.º 2 and 3 penalties placed above). -/
def Penalty.rank : Penalty → Nat
  | .repreensao => 1
  | .repreensaoAgravada => 2
  | .proibicaoSaida => 3
  | .suspensaoServico => 4
  | .prisaoDisciplinar => 5
  | .reformaCompulsiva => 6
  | .separacaoServico => 7
  | .cessacaoCompulsiva => 8

/-! ## Art. 2 (decreto) -/

/-- Source: LO 2/2009 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The law enters into force 30 days after its publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 30

/-- Source: LO 2/2009 [decreto] art. 2 n.º 2 (vigor 1900-01-01). For a process in course, the old Regulamento de Disciplina Militar (DL 142/77) still applies when it is more favourable; otherwise the new regime applies. -/
def oldRegulationApplies (processInCourse oldMoreFavourable : Bool) : Bool :=
  processInCourse && oldMoreFavourable

/-- Source: LO 2/2009 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The law is in force on `d` if `d` is not before the entry date. -/
def inForce (publication d : Date) : Bool := entryIntoForce publication ≤ d

/-- A process opened before the entry into force and favoured by the old regulation is governed by it; nothing else is. -/
theorem old_regulation_only_pending (c f : Bool) (h : oldRegulationApplies c f = true) : c = true := by
  unfold oldRegulationApplies at h
  simpa using (Bool.and_eq_true_iff.mp h).1

/-! ## Art. 27 -/

/-- Source: LO 2/2009 [anexo] art. 27 n.º 1 (vigor 1900-01-01). A licença por mérito rewards militares who showed exceptional zeal or acts of recognised relevance. -/
def meritLeaveEligible (exceptionalZeal recognisedRelevantActs : Bool) : Bool :=
  exceptionalZeal || recognisedRelevantActs

/-- Source: LO 2/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). The licença por mérito is at most 30 days, with no loss of vencimento. -/
def meritLeaveLengthOk (days : Nat) : Bool := days ≤ 30

/-- Source: LO 2/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). The licença por mérito is not deducted from military service time for any purpose. -/
def meritLeaveDeductedFromServiceTime : Bool := false

/-- Source: LO 2/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Last day on which the licença por mérito can be enjoyed: one year from the day it was granted. -/
def meritLeaveEnjoymentDeadline (granted : Date) : Date := addYears granted 1

/-- Source: LO 2/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Enjoyment on `d` is in time if it is within a year of the grant. -/
def meritLeaveInTime (granted d : Date) : Bool := d ≤ meritLeaveEnjoymentDeadline granted

/-- Source: LO 2/2009 [anexo] art. 27 n.º 3 (vigor 1900-01-01). The licença may be interrupted, for imperious service need, by the entities competent to grant it. -/
def meritLeaveMayBeInterrupted (imperiousServiceNeed isCompetentToGrant : Bool) : Bool :=
  imperiousServiceNeed && isCompetentToGrant

/-! ## Art. 28 -/

/-- Source: LO 2/2009 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Dispensa de serviço: granted to praças whose conduct deserves it, for at most 24 hours. -/
def dispensaValid (isPraca conductDeserves : Bool) (hours : Nat) : Bool :=
  isPraca && conductDeserves && hours ≤ 24

/-- Number of the given days lying in `[s, s + 30)`. -/
def countInWindow (days : List Nat) (s : Nat) : Nat :=
  (days.filter (fun d => s ≤ d && d < s + 30)).length

/-- Source: LO 2/2009 [anexo] art. 28 n.º 2 (vigor 1900-01-01). A new dispensa de serviço de escala on day `d` is allowed only if no 30-day window containing `d` would then hold more than three dispensas (sliding-window reading). -/
def escalaDispensaAllowed (previous : List Nat) (d : Nat) : Bool :=
  (List.range (d + 1)).all fun s => !(d < s + 30) || decide (countInWindow previous s + 1 ≤ 3)

/-- With dispensas on days 0, 1, 2, a fourth on day 29 is refused but one on day 30 is allowed. -/
theorem escala_fourth_refused : escalaDispensaAllowed [0, 1, 2] 29 = false ∧
    escalaDispensaAllowed [0, 1, 2] 30 = true := by
  decide

/-! ## Art. 29 -/

/-- Source: LO 2/2009 [anexo] art. 29 (vigor 1900-01-01). Comportamento exemplar: five years of effective service completed, no disciplinary punishment suffered and nothing in the criminal record. -/
def exemplaryConduct (yearsEffectiveService : Nat) (anyDisciplinaryPunishment criminalRecordEntry : Bool) : Bool :=
  5 ≤ yearsEffectiveService && !anyDisciplinaryPunishment && !criminalRecordEntry

/-! ## Art. 33, 34, 35 -/

/-- Source: LO 2/2009 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Proibição de saída lasts at most 20 days (no lower bound is stated). -/
def proibicaoSaidaLengthOk (days : Nat) : Bool := days ≤ 20

/-- Where the proibição de saída is served. -/
inductive ExecutionPlace
  | ownBarracksOrShip
  | fixedPlace
  | establishmentWhereForceStays
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Place of the proibição de saída: n.º 3 on the march the establishment where the force stays; n.º 2 if the militar's functions are unsuited to continued presence, a place fixed for him; otherwise (n.º 1) the barracks or ship. -/
def proibicaoSaidaPlace (onMarch functionsUnsuited : Bool) : ExecutionPlace :=
  if onMarch then .establishmentWhereForceStays
  else if functionsUnsuited then .fixedPlace
  else .ownBarracksOrShip

/-- Source: LO 2/2009 [anexo] art. 33 n.º 4 (vigor 1900-01-01). In the Navy the proibição de saída is interrupted while sailing: a day runs only if not (Navy and sailing). -/
def proibicaoSaidaRuns (navy sailing : Bool) : Bool := !(navy && sailing)

/-- Source: LO 2/2009 [anexo] art. 34 (vigor 1900-01-01). Suspensão de serviço is fixed between five and 90 days. -/
def suspensaoLengthOk (days : Nat) : Bool := 5 ≤ days && days ≤ 90

/-- Source: LO 2/2009 [anexo] art. 35 (vigor 1900-01-01). Prisão disciplinar lasts from one to 30 days. -/
def prisaoLengthOk (days : Nat) : Bool := 1 ≤ days && days ≤ 30

/-! ## Art. 40 -/

/-- Source: LO 2/2009 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Reincidência: the infraction is committed before six months have elapsed over the day the previous penalty ended (literal reading). -/
def recidivism (offence : Date) (previousPenaltyEnd : Option Date) : Bool :=
  match previousPenaltyEnd with
  | some e => offence < addMonths e 6
  | none => false

/-- Source: LO 2/2009 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Acumulação: two or more infractions on the same occasion, or one committed before an earlier one was punished (`none` = earlier infraction not yet punished, `some p` = punished on `p`). -/
def accumulation (sameOccasion : Bool) (offence : Date) (earlier : List (Option Date)) : Bool :=
  sameOccasion || earlier.any fun p =>
    match p with
    | none => true
    | some pd => offence < pd

/-- Source: LO 2/2009 [anexo] art. 40 n.º 4 (vigor 1900-01-01). Premeditação: the design was formed at least 24 hours before the infraction. -/
def premeditation (hoursBeforeInfraction : Nat) : Bool := 24 ≤ hoursBeforeInfraction

/-- The facts of art. 40 n.º 1 that are not computed from dates. -/
structure Facts40 where
  wartimeOrEmergencyOrOperations : Bool
  foreignTerritory : Bool
  damagesPrestigeOfForcesArmadas : Bool
  inServiceOrDueToServiceOrBeforeOthers : Bool
  concertWithOthers : Bool
  duringDisciplinaryPenalty : Bool
  higherRankOrSeniority : Bool
  recidivism : Bool
  accumulation : Bool
  premeditation : Bool

/-- Source: LO 2/2009 [anexo] art. 40 n.º 1 (vigor 1900-01-01). The infraction has at least one of the listed aggravating circumstances (a to j). -/
def hasAggravatingCircumstance (f : Facts40) : Bool :=
  f.wartimeOrEmergencyOrOperations || f.foreignTerritory || f.damagesPrestigeOfForcesArmadas
    || f.inServiceOrDueToServiceOrBeforeOthers || f.concertWithOthers || f.duringDisciplinaryPenalty
    || f.higherRankOrSeniority || f.recidivism || f.accumulation || f.premeditation

/-- The window of reincidência is half-open: an infraction exactly six months after the end is no longer recidivist. -/
theorem recidivism_boundary :
    recidivism ⟨2024, 1, 15⟩ (some ⟨2023, 7, 15⟩) = false ∧
    recidivism ⟨2024, 1, 14⟩ (some ⟨2023, 7, 15⟩) = true := by
  decide

/-! ## Art. 47, 48 -/

/-- Share of the vencimento lost during execution: two thirds (integer division, the text gives no rounding). -/
def lostTwoThirds (salary : Int) : Int := (2 * salary) / 3

/-- Effects of a penalty on the militar. -/
structure PenaltyEffects where
  transferPossible : Bool
  lostEffectiveServiceDays : Nat
  lostSupplementsAndSubsidies : Bool
  lostSalary : Cents
  barredFromPromotion : Bool
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 47 (vigor 1900-01-01). Effects of suspensão de serviço of `days` days on a militar earning `salary` at the date of execution: transfer possible, equal loss of effective service, loss of suplementos, subsídios and two thirds of the vencimento, no promotion during execution. -/
def suspensaoEffects (days : Nat) (salary : Cents) : PenaltyEffects :=
  { transferPossible := true, lostEffectiveServiceDays := days, lostSupplementsAndSubsidies := true,
    lostSalary := lostTwoThirds salary, barredFromPromotion := true }

/-- Source: LO 2/2009 [anexo] art. 48 (vigor 1900-01-01). Effects of prisão disciplinar of `days` days on a militar earning `salary` at the date of execution: transfer possible (art. 46), equal loss of effective service, loss of suplementos, subsídios and two thirds of the vencimento, no promotion during execution. -/
def prisaoEffects (days : Nat) (salary : Cents) : PenaltyEffects :=
  { transferPossible := true, lostEffectiveServiceDays := days, lostSupplementsAndSubsidies := true,
    lostSalary := lostTwoThirds salary, barredFromPromotion := true }

/-- The lost two thirds never exceed the salary, and the part kept is at least a third (up to rounding). -/
theorem lostTwoThirds_bounds (s : Int) (h : 0 ≤ s) :
    0 ≤ lostTwoThirds s ∧ lostTwoThirds s ≤ s ∧ 3 * lostTwoThirds s ≤ 2 * s ∧ 2 * s < 3 * lostTwoThirds s + 3 := by
  simp only [lostTwoThirds]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- The two penalties have the same effects for equal length and salary (arts. 47 and 48 differ only in wording). -/
theorem suspensao_prisao_same_effects (d : Nat) (s : Cents) : suspensaoEffects d s = prisaoEffects d s := rfl

/-! ## Art. 52 -/

/-- Source: LO 2/2009 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Length of a penalty in days: each month counts as 30 days. -/
def penaltyDays (months days : Nat) : Nat := 30 * months + days

/-- Source: LO 2/2009 [anexo] art. 52 n.º 1 (vigor 1900-01-01). The penalty ends on the start day plus its length, at the hour the guard parade is relieved. -/
def penaltyEndDay (start : Date) (months days : Nat) : Date := start.addDays (penaltyDays months days)

/-- Source: LO 2/2009 [anexo] art. 52 n.º 2 (vigor 1900-01-01). A day in hospital or infirmary for illness counts towards the penalty unless there is simulation. -/
def hospitalDayCounts (forIllness simulation : Bool) : Bool := forIllness && !simulation

/-! ## Art. 55 -/

/-- Kind of interrupting act (art. 55 n.º 5). -/
inductive InterruptionKind
  | instrutoryAct
  | accusationNotified
  deriving DecidableEq

/-- An act that may interrupt the prescription. -/
structure Interruption where
  date : Date
  kind : InterruptionKind
  affectsCourseOfProcess : Bool

/-- Source: LO 2/2009 [anexo] art. 55 n.º 5 (vigor 1900-01-01). An act interrupts if it is an instrutory act affecting the course of the process, or the notification of the accusation. -/
def Interruption.counts (i : Interruption) : Bool :=
  match i.kind with
  | .instrutoryAct => i.affectsCourseOfProcess
  | .accusationNotified => true

/-- Kind of suspending event (art. 55 n.º 6). -/
inductive SuspensionKind
  | inquiryOrDisciplinaryProcess
  | militaryCrimeProcess
  deriving DecidableEq

/-- A period during which a process stands. `outcomeConfirms`: for the first kind, that infractions of which the militar is responsible are established; for the second, that the facts are decided not to be a military crime. -/
structure Suspension where
  start : Date
  stop : Date
  kind : SuspensionKind
  outcomeConfirms : Bool

/-- Source: LO 2/2009 [anexo] art. 55 n.º 6 (vigor 1900-01-01). A process suspends the period only when its outcome is the one the text requires. -/
def Suspension.counts (s : Suspension) : Bool := s.outcomeConfirms

/-- Source: LO 2/2009 [anexo] art. 55 n.º 1 e 2 (vigor 1900-01-01). Years of the prescription period: three, or the criminal period when the infraction is also a crime and that period is longer than three years. -/
def prescriptionYears (criminalYears : Option Nat) : Nat :=
  match criminalYears with
  | some c => if 3 < c then c else 3
  | none => 3

/-- Source: LO 2/2009 [anexo] art. 55 n.º 5 (vigor 1900-01-01). The period restarts at the latest counting interruption on or before `eval`, else at the infraction. -/
def prescriptionStart (infraction eval : Date) (is : List Interruption) : Date :=
  (is.filter fun i => i.counts && i.date ≤ eval).foldl
    (fun acc i => if acc < i.date then i.date else acc) infraction

/-- Days of counting suspensions lying after `start`. -/
def suspendedDays (start : Date) (ss : List Suspension) : Nat :=
  (ss.filter Suspension.counts).foldl
    (fun acc s => acc + (s.stop.toDays - max s.start.toDays start.toDays)) 0

/-- Source: LO 2/2009 [anexo] art. 55 n.º 1 a 6 (vigor 1900-01-01). The procedure is prescribed on `eval` when more than the period (three years, or the longer criminal period), counted from the last interruption and extended by the suspension days, has passed. -/
def procedurePrescribedByTime (infraction : Date) (criminalYears : Option Nat) (is : List Interruption)
    (ss : List Suspension) (eval : Date) : Bool :=
  let start := prescriptionStart infraction eval is
  (addYears start (prescriptionYears criminalYears)).addDays (suspendedDays start ss) < eval

/-- Source: LO 2/2009 [anexo] art. 55 n.º 3 e 4 (vigor 1900-01-01). The procedure also prescribes if, once the competent entity knew of the fault, it was not opened within six months (still not opened on `eval`, or opened later); not so when the entity learned of it by having taken part in the infraction or contributed to it or to its concealment. -/
def procedurePrescribedByInaction (knowledge opened : Option Date) (entityParticipatedOrContributed : Bool)
    (eval : Date) : Bool :=
  if entityParticipatedOrContributed then false
  else
    match knowledge with
    | none => false
    | some k =>
      match opened with
      | none => addMonths k 6 < eval
      | some o => addMonths k 6 < o

/-- Source: LO 2/2009 [anexo] art. 55 n.º 1 a 6 (vigor 1900-01-01). The disciplinary procedure is prescribed by time or by inaction. -/
def procedurePrescribed (infraction : Date) (criminalYears : Option Nat) (is : List Interruption)
    (ss : List Suspension) (knowledge opened : Option Date) (entityParticipatedOrContributed : Bool)
    (eval : Date) : Bool :=
  procedurePrescribedByTime infraction criminalYears is ss eval
    || procedurePrescribedByInaction knowledge opened entityParticipatedOrContributed eval

/-- The period is never shorter than three years, whatever the criminal period. -/
theorem prescriptionYears_ge_three (c : Option Nat) : 3 ≤ prescriptionYears c := by
  unfold prescriptionYears
  split
  · split <;> omega
  · omega

/-- The criminal period is used exactly when it exceeds three years. -/
theorem prescriptionYears_criminal (c : Nat) (h : 3 < c) : prescriptionYears (some c) = c := by
  simp [prescriptionYears, h]

/-- The six-month rule never applies when the entity itself took part (n.º 4). -/
theorem inaction_excluded (k o : Option Date) (e : Date) :
    procedurePrescribedByInaction k o true e = false := by
  simp [procedurePrescribedByInaction]

/-- The six-month rule needs knowledge by the competent entity. -/
theorem inaction_needs_knowledge (o : Option Date) (b : Bool) (e : Date) :
    procedurePrescribedByInaction none o b e = false := by
  cases b <;> simp [procedurePrescribedByInaction]

/-- A mere three years suffice for a plain infraction: with no interruption and no suspension it is prescribed
the day after the third anniversary, not on it. -/
theorem prescription_three_year_boundary :
    procedurePrescribedByTime ⟨2020, 3, 10⟩ none [] [] ⟨2023, 3, 10⟩ = false ∧
    procedurePrescribedByTime ⟨2020, 3, 10⟩ none [] [] ⟨2023, 3, 11⟩ = true := by
  decide

/-! ## Art. 56 -/

/-- Source: LO 2/2009 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Prescription period of each penalty, in months: five years (60) for prisão disciplinar, suspensão, reforma compulsiva, separação and cessação compulsiva; three years (36) for proibição de saída; six months for repreensão and repreensão agravada. -/
def penaltyPrescriptionMonths : Penalty → Nat
  | .prisaoDisciplinar | .suspensaoServico | .reformaCompulsiva | .separacaoServico | .cessacaoCompulsiva => 60
  | .proibicaoSaida => 36
  | .repreensao | .repreensaoAgravada => 6

/-- Source: LO 2/2009 [anexo] art. 56 n.º 2 (vigor 1900-01-01). The period starts the day the punitive decision becomes hierarchically unappealable, or, when it was challenged in court, the day the court decision becomes final. -/
def penaltyPrescriptionStart (unappealableOn : Date) (courtFinalOn : Option Date) : Date :=
  match courtFinalOn with
  | some j => j
  | none => unappealableOn

/-- Source: LO 2/2009 [anexo] art. 56 n.º 1 e 4 (vigor 1900-01-01). The penalty is prescribed on `eval` when its period, extended by the days in which execution could not begin or continue, has passed. -/
def penaltyPrescribed (p : Penalty) (start : Date) (suspendedDays : Nat) (eval : Date) : Bool :=
  (addMonths start (penaltyPrescriptionMonths p)).addDays suspendedDays < eval

/-- Source: LO 2/2009 [anexo] art. 56 n.º 3 (vigor 1900-01-01). Prescription extinguishes the effects of the penalty not yet produced: they still apply only while not prescribed. -/
def pendingEffectsStillApply (p : Penalty) (start : Date) (suspendedDays : Nat) (eval : Date) : Bool :=
  !penaltyPrescribed p start suspendedDays eval

/-! ## Art. 59 -/

/-- Source: LO 2/2009 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Months after the start of execution at which the penalty is annulled: 60 for prisão disciplinar and suspensão, 36 for proibição de saída, 12 for the two repreensões; the other penalties are not covered. -/
def annulmentMonths : Penalty → Option Nat
  | .prisaoDisciplinar | .suspensaoServico => some 60
  | .proibicaoSaida => some 36
  | .repreensao | .repreensaoAgravada => some 12
  | _ => none

/-- Source: LO 2/2009 [anexo] art. 59 n.º 1 e 2 (vigor 1900-01-01). The penalty is annulled on `eval` if the militar was decorated, for acts after the penalty, with one of the listed honours (n.º 2), or if the period has run from the start of execution without another punishment (disciplinary or criminal, given by imposition date) in between (n.º 1). -/
def penaltyAnnulled (p : Penalty) (startOfExecution : Date) (otherPunishments : List Date)
    (decoratedForLaterActs : Bool) (eval : Date) : Bool :=
  match annulmentMonths p with
  | none => false
  | some m =>
    decoratedForLaterActs ||
      (addMonths startOfExecution m ≤ eval &&
        !(otherPunishments.any fun d => startOfExecution < d && d ≤ addMonths startOfExecution m))

/-- Penalties of art. 30 n.º 2 and 3 are never annulled by this article. -/
theorem severe_penalties_not_annulled (st : Date) (os : List Date) (b : Bool) (e : Date) :
    penaltyAnnulled .reformaCompulsiva st os b e = false ∧ penaltyAnnulled .separacaoServico st os b e = false ∧
    penaltyAnnulled .cessacaoCompulsiva st os b e = false := by
  simp [penaltyAnnulled, annulmentMonths]

/-! ## Art. 62 -/

/-- Source: LO 2/2009 [anexo] art. 62 n.º 1 e 2 (vigor 1900-01-01). A punishment is recorded, except one applied up to the day of the oath of allegiance, unless it is a proibição de saída of more than 10 consecutive days or a more serious penalty. -/
def punishmentRecorded (p : Penalty) (days : Nat) (appliedUpToOath : Bool) : Bool :=
  !appliedUpToOath || (decide (p = .proibicaoSaida) && 10 < days) || decide (Penalty.proibicaoSaida.rank < p.rank)

/-- Source: LO 2/2009 [anexo] art. 62 n.º 2 (vigor 1900-01-01). A penalty not recorded produces no future effects. -/
def futureEffects (p : Penalty) (days : Nat) (appliedUpToOath : Bool) : Bool :=
  punishmentRecorded p days appliedUpToOath

/-- A proibição de saída of exactly 10 days applied before the oath is not recorded; of 11 days it is. -/
theorem oath_ten_day_cliff :
    punishmentRecorded .proibicaoSaida 10 true = false ∧ punishmentRecorded .proibicaoSaida 11 true = true := by
  decide

/-! ## Art. 76 -/

/-- Source: LO 2/2009 [anexo] art. 76 n.º 1 (vigor 1900-01-01). The process is secret until the accusation is notified. -/
def processSecret (accusationNotified : Bool) : Bool := !accusationNotified

/-- Source: LO 2/2009 [anexo] art. 76 n.º 2 (vigor 1900-01-01). After the accusation, the arguido and his defender may consult the process or obtain certidões on written request to the instrutor. -/
def mayConsultProcess (accusationNotified isArguidoOrDefender writtenRequestToInstrutor : Bool) : Bool :=
  accusationNotified && isArguidoOrDefender && writtenRequestToInstrutor

/-- Source: LO 2/2009 [anexo] art. 76 n.º 3 (vigor 1900-01-01). A certidão is issued only for the defence of legitimate interests, and the request must state its purpose. -/
def certidaoMayBeIssued (legitimateInterest requestStatesPurpose : Bool) : Bool :=
  legitimateInterest && requestStatesPurpose

/-- Source: LO 2/2009 [anexo] art. 76 n.º 4 (vigor 1900-01-01). A refusal of the certidão is valid if reasoned and communicated within seven days. -/
def certidaoRefusalValid (reasoned : Bool) (daysToCommunicate : Nat) : Bool :=
  reasoned && daysToCommunicate ≤ 7

/-! ## Art. 85 -/

/-- Source: LO 2/2009 [anexo] art. 85 n.º 1 (vigor 1900-01-01). The right of queixa against a superior exists when his act violates a military duty and injures the inferior's rights. -/
def rightOfQueixa (actViolatesMilitaryDuty injuresRights : Bool) : Bool :=
  actViolatesMilitaryDuty && injuresRights

/-- Source: LO 2/2009 [anexo] art. 85 n.º 2 e 3 (vigor 1900-01-01). A queixa is regular if singular, in writing, filed within five days of the fact, addressed to the accused's hierarchical superior, and preceded by communication to the accused superior; no authorisation is needed. -/
def queixaRegular (singular inWriting : Bool) (daysSinceFact : Nat) (addressedToHierarchicalSuperior communicatedFirst : Bool) : Bool :=
  singular && inWriting && daysSinceFact ≤ 5 && addressedToHierarchicalSuperior && communicatedFirst

/-- Source: LO 2/2009 [anexo] art. 85 n.º 4 (vigor 1900-01-01). A hierarchical appeal to the competent chief of staff from the decision on the queixa is in time within five days of notification. -/
def queixaAppealInTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 5

/-! ## Art. 89 -/

/-- The three possible despachos liminares. -/
inductive LiminarDespacho
  | openDisciplinaryProcess
  | openInquiry
  | archive
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 89 n.º 2 (vigor 1900-01-01). An archiving despacho is valid only if reasoned and notified in writing to the participant or complainant; other despachos have no such requirement stated. -/
def despachoValid (d : LiminarDespacho) (reasoned notifiedInWritingToParticipant : Bool) : Bool :=
  match d with
  | .archive => reasoned && notifiedInWritingToParticipant
  | _ => true

/-- Source: LO 2/2009 [anexo] art. 89 n.º 2 (vigor 1900-01-01). Hierarchical appeal to the competent chief of staff lies only from an archiving despacho and is in time within five days of notification. -/
def liminarAppealInTime (d : LiminarDespacho) (daysSinceNotification : Nat) : Bool :=
  decide (d = .archive) && daysSinceNotification ≤ 5

/-! ## Art. 91 -/

/-- Kinship between the instrutor and a relevant person. -/
inductive Kinship
  | directLine
  | collateral (degree : Nat)

/-- Source: LO 2/2009 [anexo] art. 91 n.º 1 b) (vigor 1900-01-01). Relevant kinship: direct line, or collateral up to the 3rd degree. -/
def Kinship.relevant : Kinship → Bool
  | .directLine => true
  | .collateral n => n ≤ 3

/-- The grounds listed in art. 91 n.º 1. Kinship lists hold the kinship of the instrutor to each person concerned. -/
structure Facts91 where
  directlyOrIndirectlyAffectedByInfraction : Bool
  kinToArguidoParticipanteOrOffended : List Kinship
  kinToPersonsLivingInEconomiaComumWithThem : List Kinship
  pendingCourtCaseWithArguidoOrParticipante : Bool
  creditorOrDebtorOfArguidoOrParticipante : Bool
  creditorOrDebtorOfRelevantRelativeOfThem : Bool
  graveEnmityOrIntimacy : Bool

/-- Source: LO 2/2009 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Some listed ground (a to e) holds. -/
def listedGround (f : Facts91) : Bool :=
  f.directlyOrIndirectlyAffectedByInfraction
    || f.kinToArguidoParticipanteOrOffended.any Kinship.relevant
    || f.kinToPersonsLivingInEconomiaComumWithThem.any Kinship.relevant
    || f.pendingCourtCaseWithArguidoOrParticipante
    || f.creditorOrDebtorOfArguidoOrParticipante || f.creditorOrDebtorOfRelevantRelativeOfThem
    || f.graveEnmityOrIntimacy

/-- Source: LO 2/2009 [anexo] art. 91 n.º 1 (vigor 1900-01-01). The instrutor must ask to be dispensed when a circumstance gives reasonable ground to suspect his impartiality; the listed grounds are such circumstances. -/
def instrutorMustRequestDispensation (f : Facts91) (otherReasonableDoubt : Bool) : Bool :=
  otherReasonableDoubt || listedGround f

/-- Source: LO 2/2009 [anexo] art. 91 n.º 2 (vigor 1900-01-01). The arguido may oppose suspicion of the instrutor on the same grounds. -/
def arguidoMayOpposeSuspicion (f : Facts91) (otherReasonableDoubt : Bool) : Bool :=
  instrutorMustRequestDispensation f otherReasonableDoubt

/-- Source: LO 2/2009 [anexo] art. 91 n.º 3 (vigor 1900-01-01). The entity that named the instrutor decides by reasoned despacho within five days. -/
def suspicionDecisionValid (reasoned : Bool) (daysToDecide : Nat) : Bool :=
  reasoned && daysToDecide ≤ 5

/-- Relatives in direct line or up to the 3rd collateral degree count; a 4th-degree cousin does not. -/
theorem kinship_degree_cut :
    (Kinship.collateral 3).relevant = true ∧ (Kinship.collateral 4).relevant = false := by decide

/-! ## Art. 93 -/

/-- Last day on which the instruction must begin: five days after the instrutor is notified of the
despacho naming him.

Source: LO 2/2009 [anexo] art. 93 n.º 1 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c)
(vigor 1900-01-01). -/
def instructionStartDeadline (notifiedDay : Nat) : Nat := fimPrazo notifiedDay 5

/-- Last day of the instruction: 30 days after it began.

Source: LO 2/2009 [anexo] art. 93 n.º 1 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c)
(vigor 1900-01-01). -/
def instructionBasicEnd (startDay : Nat) : Nat := fimPrazo startDay 30

/-- Source: LO 2/2009 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Extension: the length in days, whether exceptional circumstances prevented conclusion, whether the instrutor reported with justification to the chief who named him. -/
structure InstructionExtension where
  days : Nat
  exceptionalCircumstances : Bool
  reportedWithJustification : Bool

/-- Source: LO 2/2009 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Reading A of the cap: the extension itself should not exceed 90 days. -/
def extensionWithinCapA (e : InstructionExtension) : Bool := e.days ≤ 90

/-- Source: LO 2/2009 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Reading B of the cap: the whole instruction (30 days plus extension) should not exceed 90 days. -/
def extensionWithinCapB (e : InstructionExtension) : Bool := 30 + e.days ≤ 90

/-- Source: LO 2/2009 [anexo] art. 93 n.º 2 (vigor 1900-01-01). The extension is available when circumstances were exceptional and the instrutor reported with justification. -/
def extensionAvailable (e : InstructionExtension) : Bool :=
  e.exceptionalCircumstances && e.reportedWithJustification

/-- Last day of the instruction given an extension (when available) and the chosen reading of the
cap; "em regra" is not modelled, so an extension beyond the cap is treated as ineffective.

Source: LO 2/2009 [anexo] art. 93 n.º 2 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c)
(vigor 1900-01-01). -/
def instructionEnd (cap : InstructionExtension → Bool) (startDay : Nat)
    (e : Option InstructionExtension) : Nat :=
  match e with
  | some x =>
      if extensionAvailable x && cap x then fimPrazo startDay (30 + x.days)
      else instructionBasicEnd startDay
  | none => instructionBasicEnd startDay

/-- Instrutor notified on Thursday 5 March 2026: the instruction starts by 12 March (five days in
a row would end on 10 March), and if it starts on 12 March it ends on 24 April. -/
theorem instruction_example :
    instructionStartDeadline (Date.toDays ⟨2026, 3, 5⟩) = Date.toDays ⟨2026, 3, 12⟩ ∧
      instructionBasicEnd (Date.toDays ⟨2026, 3, 12⟩) = Date.toDays ⟨2026, 4, 24⟩ := by
  decide +kernel

/-- Source: LO 2/2009 [anexo] art. 93 n.º 3 (vigor 1900-01-01). The extension decision must be notified to the arguido. -/
def extensionDecisionCompliant (notifiedToArguido : Bool) : Bool := notifiedToArguido

/-- Reading B is stricter than reading A. They differ exactly for extensions of 61 to 90 days. -/
theorem ext_total_reading_stricter (e : InstructionExtension) :
    extensionWithinCapB e = true → extensionWithinCapA e = true := by
  simp [extensionWithinCapB, extensionWithinCapA]; omega

/-- The two readings differ on an extension of 75 days. -/
theorem ext_readings_differ (c1 c2 : Bool) :
    extensionWithinCapA ⟨75, c1, c2⟩ = true ∧ extensionWithinCapB ⟨75, c1, c2⟩ = false := by
  simp [extensionWithinCapA, extensionWithinCapB]

/-! ## Art. 97 -/

/-- What the instrutor does when the instruction ends. -/
inductive Closing
  | proposeArchiving
  | accuse
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 97 n.º 1 e 2 (vigor 1900-01-01). If the facts are not a disciplinary infraction, the arguido did not commit them, or the responsibility is extinct, the instrutor proposes archiving; otherwise he accuses. -/
def closing (notInfraction notCommittedByArguido responsibilityExtinct : Bool) : Closing :=
  if notInfraction || notCommittedByArguido || responsibilityExtinct then .proposeArchiving else .accuse

/-- Source: LO 2/2009 [anexo] art. 97 n.º 1 e 2 (vigor 1900-01-01). The report or the accusation is in time within five days of the end of the instruction. -/
def closingInTime (daysSinceEndOfInstruction : Nat) : Bool := daysSinceEndOfInstruction ≤ 5

/-- People to whom the decision on the archiving proposal must be notified. -/
inductive Recipient
  | arguido
  | participante
  | queixoso
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 97 n.º 3 (vigor 1900-01-01). The decision on the archiving proposal is notified to the arguido, the participante and the queixoso. -/
def archivingDecisionRecipients : List Recipient := [.arguido, .participante, .queixoso]

/-! ## Art. 98 -/

/-- Content of an accusation. -/
structure AccusationContent where
  identifiesArguido : Bool
  statesFacts : Bool
  statesTimeModePlace : Bool
  statesDutiesAndNormsInfringed : Bool
  statesDefenceDeadline : Bool

/-- Source: LO 2/2009 [anexo] art. 98 n.º 1 (vigor 1900-01-01). An accusation must contain all five required elements. -/
def accusationComplete (a : AccusationContent) : Bool :=
  a.identifiesArguido && a.statesFacts && a.statesTimeModePlace && a.statesDutiesAndNormsInfringed
    && a.statesDefenceDeadline

/-- Source: LO 2/2009 [anexo] art. 98 n.º 2 (vigor 1900-01-01). When processes are joined, a single accusation is made. -/
def accusationCount (processesJoined : Bool) (processes : Nat) : Nat :=
  if processesJoined then 1 else processes

/-- Ways of notifying the accusation. -/
inductive NotificationMeans
  | personal
  | registeredLetterWithReceipt
  | noticeInDiarioDaRepublica
  deriving DecidableEq, Repr

/-- Source: LO 2/2009 [anexo] art. 98 n.º 3 e 4 (vigor 1900-01-01). Personal notification if possible; else registered letter with receipt to the residence; if neither is possible (e.g. whereabouts unknown), notice in the 2.ª série of the Diário da República. -/
def notificationMeans (personalPossible letterPossible : Bool) : NotificationMeans :=
  if personalPossible then .personal
  else if letterPossible then .registeredLetterWithReceipt
  else .noticeInDiarioDaRepublica

/-- Source: LO 2/2009 [anexo] art. 98 n.º 3 (vigor 1900-01-01). The accusation is notified within five days (counted from the accusation). -/
def accusationNotifiedInTime (days : Nat) : Bool := days ≤ 5

/-- Source: LO 2/2009 [anexo] art. 98 n.º 5 (vigor 1900-01-01). The notice must only say that a disciplinary process is pending and give the defence deadline. -/
def noticeContentOk (mentionsPendingProcess indicatesDeadline containsAnythingElse : Bool) : Bool :=
  mentionsPendingProcess && indicatesDeadline && !containsAnythingElse

/-- Personal notification is preferred whenever possible, and the notice is the last resort only. -/
theorem notice_only_if_nothing_else (p l : Bool) :
    notificationMeans p l = .noticeInDiarioDaRepublica → p = false ∧ l = false := by
  cases p <;> cases l <;> simp [notificationMeans]

/-! ## Art. 99 -/

/-- Source: LO 2/2009 [anexo] art. 99 n.º 1 a 3 (vigor 1900-01-01). Defence period in days: 45 from publication of the notice if the arguido is absent in unknown whereabouts; else 10 from the notification, which the instrutor may raise up to a limit of 30 in complex cases (many infractions or arguidos, or art. 93 n.º 2 extension used); a grant that is not above 10 or exceeds 30 is ineffective. -/
def defencePeriod (absentUnknownWhereabouts complex : Bool) (granted : Option Nat) : Nat :=
  if absentUnknownWhereabouts then 45
  else
    match granted with
    | some g => if complex && 10 < g && g ≤ 30 then g else 10
    | none => 10

/-- Source: LO 2/2009 [anexo] art. 99 n.º 1 e 3 (vigor 1900-01-01). The defence, in writing, is in time if filed within the period counted from notification (or from publication of the notice). -/
def defenceInTime (inWriting : Bool) (daysSinceTrigger period : Nat) : Bool :=
  inWriting && daysSinceTrigger ≤ period

/-- The defence period is always between 10 and 45 days. -/
theorem defencePeriod_bounds (a c : Bool) (g : Option Nat) :
    10 ≤ defencePeriod a c g ∧ defencePeriod a c g ≤ 45 := by
  unfold defencePeriod
  split
  · omega
  · split
    · split
      · rename_i hh; simp at hh; omega
      · omega
    · omega

/-- Outside the absent-party case the defence period never exceeds 30 days. -/
theorem defencePeriod_present_le_30 (c : Bool) (g : Option Nat) : defencePeriod false c g ≤ 30 := by
  unfold defencePeriod
  simp only [Bool.false_eq_true, if_false]
  split
  · split
    · rename_i h; simp at h; omega
    · omega
  · omega

end Law.Acts.LO_2_2009.P001
