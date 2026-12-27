import Law.Common

/-!
# DL 310/1982 — Carreiras médicas (1982), batch 007

## Articles formalized
All [corpo]: 7, 9, 18, 20, 21, 22, 24, 31, 32, 36, 37, 40, 41, 42.

## Modelling choices and readings
* Periods of service or practice are whole months and the days beyond them (`Nat`), and the caller
  adds up the periods. «Pelo menos N anos» is `≥ 12·N` months and «menos de N anos» `< 12·N`;
  «mais de N anos» (arts. 21 n.º 3, 36 n.º 2, 40) is more than `12·N` months from one day on, so a
  practice of a year with interruptions is added up too. Art. 22 n.º 3 «5 anos completos» uses
  completed years.
* Weekly working time is in hours, the daily schedule of art. 32 n.º 11 in minutes from midnight.
* Judgment facts and acts of other bodies (aproveitamento, «currículo ... idóneo», «fundamentação técnica ou
  deontológica», authorisations, «outros preceitos legais aplicáveis») are `Bool` inputs.
* Art. 9 n.º 8: dedicação exclusiva is read as an overlay on tempo completo prolongado (only TCP doctors of the
  quadro may take it), so its weekly hours are the TCP 45.
* Art. 7 n.º 5 vs n.ºs 13–14: the necessary condition «frequência, com aproveitamento, do internato geral» is
  read as also met by a recognised equivalence (n.º 13) or by a ministerial dispensation plus the final exam
  (n.º 14), the specific provisions prevailing.
* Art. 36: preference criteria are an ordered list applied lexicographically.
* Art. 37 n.º 2 b): the rule for university hospitals (art. 7 of DL 172/81) is not read here; it is an input.
* Art. 40 n.º 10: «durante o prazo de 1 ano a contar da data da publicação» (published 1982-08-03) is read with an
  inclusive end on 1983-08-03.
* Art. 42: «no prazo de 90 dias» names no trigger; it is counted from a start date given as a parameter.
* Art. 40 n.º 1 c), d) and n.º 5 b) transfer doctors to «delegado de saúde», which is not one of the public-health
  grades listed in art. 18 n.º 1 as printed in the DB; the module keeps it as a separate transition target.

## Findings
* Art. 40 n.º 8 a) to c) (transition into the clínica geral career) uses «menos de 10 anos», «mais
  de 10 anos e menos de 20 anos» and «mais de 20 anos»: a doctor with exactly 10 or exactly 20
  years, to the day, falls in no alínea (`art40_8_gap_at_10_years`, `art40_8_gap_at_20_years`).
  Art. 40 n.º 5 a) and b) («menos de 10 anos», «mais de 10 anos») has the same gap at exactly 10
  years only (`art40_5_gap_at_10_years`). The periods are read as exact durations: a day more is
  already more. No other number of art. 40 gives those values to an alínea; n.º 10 imports the
  same «módulos de tempo» for outside candidates. These are transitional rules of 1982, already
  spent.

## Notes (not findings)
* Art. 32: in every regime of n.ºs 2 and 3 with programmed hours exactly 3 weekly hours are unprogrammed, as n.º 5
  says (`art32_unprogrammed_is_three`). The two-period daily schedule of n.º 11 caps a non-surgical day at
  11 hours (`art32_daily_cap`), which still fits 45 h in five days.
* Art. 32 n.º 6 (part-time 20/24 h) and n.º 13 (tarefa contracts for non-quadro doctors under 20 h) never overlap
  in hours (`art32_parttime_vs_tarefa_disjoint`).
* Art. 21 n.º 3 requires a reciclagem of art. 22 n.º 3; any clínico geral with «mais de 5 anos» already has a
  6-month dispensa entitlement (`art21_candidate_has_reciclagem_entitlement`).
* Art. 40 n.º 5 b) and c) overlap for an ultramar doctor with more than 20 years, the course and the titles
  (`art40_5_b_c_overlap`); art. 40 n.º 11 c) and d) overlap for specialists (d) is the more specific).
* Art. 40 n.º 1 d) is garbled in the DB («que nesta carreira transitam para delegados de ou de Saúde Pública»);
  by parallel with b) it is read as «que não possuam o curso de Medicina Sanitária ou de Saúde Pública».

## Left out
Art. 7 n.ºs 2–4, 6–7, 9, 11, 16; art. 20 n.ºs 1–2, 4–7 (profile and duties); art. 22 n.ºs 1–2,
4–5; art. 40 n.ºs 3, 9, 13–14 and the reference in n.º 11 a) to art. 33 and in n.º 12 to art. 10
(not read); art. 41 n.º 2 only fixes when the art. 33 n.º 1 term starts (art. 33 not read).
-/

namespace Law.Acts.DL_310_1982.P007
open Law

/-- More than `limit` months, for a time given as whole months and the days beyond them. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-! ## Art. 7 — training -/

/-- Source: DL 310/1982 [corpo] art. 7 n.º 1 (vigor 1986-01-25). The licenciatura in Medicine is necessary and sufficient to apply to the internato geral, other legal precepts being met. -/
def mayApplyInternatoGeral (licenciaturaMedicina otherLegalRequirements : Bool) : Bool :=
  licenciaturaMedicina && otherLegalRequirements

/-- Source: DL 310/1982 [corpo] art. 7 n.ºs 5, 13, 14 (vigor 1986-01-25). The internato geral requirement is met by attendance with success, by a recognised equivalence, or by a ministerial dispensation from attendance plus the final exams. -/
def internatoGeralRequirementMet (attendedWithSuccess equivalenceRecognised dispensedByMinister
    passedFinalExams : Bool) : Bool :=
  attendedWithSuccess || equivalenceRecognised || (dispensedByMinister && passedFinalExams)

/-- Source: DL 310/1982 [corpo] art. 7 n.º 5 (vigor 1986-01-25). The internato geral requirement is necessary (not sufficient) to apply to the internato complementar. -/
def mayApplyInternatoComplementar (internatoGeralMet otherConditions : Bool) : Bool :=
  internatoGeralMet && otherConditions

/-- Source: DL 310/1982 [corpo] art. 7 n.º 14 (vigor 1986-01-25). A dispensation from attendance never dispenses from the final exams. -/
theorem dispensation_still_needs_exam (d : Bool) :
    internatoGeralRequirementMet false false d false = false := by
  cases d <;> rfl

/-- Source: DL 310/1982 [corpo] art. 7 n.º 8 (vigor 1986-01-25). The internato geral creates no public-service bond; the monthly subsidy amount is fixed by despacho (parameter). -/
structure InternatoGeralStatus where
  publicServiceBond : Bool := false
  monthlySubsidy : Cents

/-- Source: DL 310/1982 [corpo] art. 7 n.º 10 (vigor 1986-01-25). Ciclos de estudos especiais may be attended by career doctors under unpaid service commission. -/
def mayAttendCicloEspecialEmComissao (integradoEmCarreira : Bool) : Bool := integradoEmCarreira

/-- Source: DL 310/1982 [corpo] art. 7 n.º 12 (vigor 1986-01-25). Authorised attendance of a training process keeps the doctor's career rights: the career position after training is the one held before. -/
def careerPositionAfterTraining {α : Type} (authorised : Bool) (before afterIfUnauthorised : α) : α :=
  if authorised then before else afterIfUnauthorised

/-- Source: DL 310/1982 [corpo] art. 7 n.º 15 (vigor 1986-01-25). Days per year of unpaid service commission for refresher courses and seminars, for doctors of all careers. -/
def refresherDaysPerYear : Nat := 15

/-- Source: DL 310/1982 [corpo] art. 7 n.º 15 (vigor 1986-01-25). A request for refresher days in a year is within the guarantee. -/
def refresherRequestCovered (daysAlreadyUsedThisYear daysRequested : Nat) : Bool :=
  daysAlreadyUsedThisYear + daysRequested ≤ refresherDaysPerYear

/-! ## Art. 9 — working regimes -/

inductive Regime where
  | tempoCompleto
  | tempoCompletoProlongado
  | dedicacaoExclusiva
  | tempoParcial
  | disponibilidadePermanente
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 9 n.ºs 2, 3, 6, 8 (vigor 1900-01-01). Weekly hours: TC 36, TCP 45, DE (only on TCP) 45, DP (under TC) 36; part-time hours are authorised case by case (parameter). -/
def weeklyHours (partTimeHours : Nat) : Regime → Nat
  | .tempoCompleto => 36
  | .tempoCompletoProlongado => 45
  | .dedicacaoExclusiva => 45
  | .tempoParcial => partTimeHours
  | .disponibilidadePermanente => 36

/-- Source: DL 310/1982 [corpo] art. 9 n.º 7 (vigor 1900-01-01). Tempo completo is the general regime. -/
def generalRegime : Regime := .tempoCompleto

/-- Source: DL 310/1982 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Part-time doctors may not hold any leadership post. -/
def mayHoldChefia (r : Regime) : Bool := r != .tempoParcial

/-- Source: DL 310/1982 [corpo] art. 9 n.º 8 (vigor 1900-01-01). Only quadro doctors working in tempo completo prolongado may take dedicação exclusiva. -/
def mayTakeDedicacaoExclusiva (inQuadro : Bool) (current : Regime) : Bool :=
  inQuadro && current == .tempoCompletoProlongado

/-- Source: DL 310/1982 [corpo] art. 9 n.º 9 (vigor 1900-01-01). Weekly hours of TCP beyond TC, counted for all legal purposes including retirement. -/
def tcpExcessCounted : Nat := weeklyHours 0 .tempoCompletoProlongado - weeklyHours 0 .tempoCompleto

/-- Source: DL 310/1982 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Under dedicação exclusiva, another professional activity is allowed only if authorised by this decree or by special legislation. -/
def otherActivityAllowed (r : Regime) (authorisedByLaw : Bool) : Bool :=
  r != .dedicacaoExclusiva || authorisedByLaw

/-! ## Art. 18 — public-health career grades -/

inductive SPGrade where
  | assistente | assistentePrincipal | chefeServico
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 18 n.ºs 2–4 (vigor 1900-01-01). Access to each public-health grade: assistente by passing the internato complementar; assistente principal by documentary concurso with ≥ 5 years as assistente; chefe de serviço by concurso with exams, ≥ 5 years as assistente principal and the specialisation course. -/
def spMayAccess (target : SPGrade) (current : Option SPGrade) (monthsInGrade : Nat)
    (passedInternatoComplementar passedSpecialisationCourse : Bool) : Bool :=
  match target with
  | .assistente => passedInternatoComplementar
  | .assistentePrincipal => current == some .assistente && decide (monthsInGrade ≥ 12 * 5)
  | .chefeServico => current == some .assistentePrincipal && decide (monthsInGrade ≥ 12 * 5) &&
      passedSpecialisationCourse

/-- Source: DL 310/1982 [corpo] art. 18 n.ºs 3–4 (vigor 1900-01-01). Months from assistente to chefe de serviço when each step is taken as early as possible. -/
def spMinMonthsToChefe : Nat := 12 * 5 + 12 * 5

/-! ## Art. 20 — general practitioner: lists of patients -/

/-- Source: DL 310/1982 [corpo] art. 20 n.º 3 a) (vigor 1900-01-01). Minimum size of a general practitioner's named list. -/
def minListSize : Nat := 1500

/-- Source: DL 310/1982 [corpo] art. 20 n.º 3 a) (vigor 1900-01-01). A list complies if it has at least 1500 users. -/
def listComplies (users : Nat) : Bool := users ≥ minListSize

/-- Source: DL 310/1982 [corpo] art. 20 n.º 3 b) (vigor 1900-01-01). Registration follows the user's free choice, regardless of residence. -/
def mayRegister (userChooses : Bool) (_residesInArea : Bool) : Bool := userChooses

/-- Source: DL 310/1982 [corpo] art. 20 n.º 3 c) (vigor 1900-01-01). A doctor's refusal to register a patient is valid only with technical or deontological grounds and notice of at least 30 days to the patient and to the ARS president. -/
def refusalValid (technicalOrDeontologicalGround : Bool) (noticeDays : Nat)
    (noticeToPatient noticeToARSPresident : Bool) : Bool :=
  technicalOrDeontologicalGround && decide (noticeDays ≥ 30) && noticeToPatient && noticeToARSPresident

/-- Source: DL 310/1982 [corpo] art. 20 n.º 3 d) (vigor 1900-01-01). A user's list transfer requires a written request lodged at the health centre. -/
def transferValid (writtenRequest lodgedAtHealthCentre : Bool) : Bool :=
  writtenRequest && lodgedAtHealthCentre

/-! ## Art. 21 and 22 — general practice career -/

inductive CGGrade where
  | clinicaGeral | assistente | consultor
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Cumulative months of reciclagem leave: up to 6 months per 5 completed years. -/
def reciclagemEntitlementMonths (completedYears : Nat) : Nat := 6 * (completedYears / 5)

/-- Source: DL 310/1982 [corpo] art. 22 n.º 3 (vigor 1900-01-01). A reciclagem plan is valid if within the entitlement, with at least 4 months in hospital institutions and the agreement of the regional administration. -/
def reciclagemPlanValid (completedYears monthsAlreadyUsed monthsRequested hospitalMonths : Nat)
    (arsAgreement : Bool) : Bool :=
  decide (monthsAlreadyUsed + monthsRequested ≤ reciclagemEntitlementMonths completedYears) &&
  decide (4 ≤ hospitalMonths) && decide (hospitalMonths ≤ monthsRequested) && arsAgreement

/-- Source: DL 310/1982 [corpo] art. 21 n.ºs 2–4 (vigor 1900-01-01). Clínica geral by passing the
internato geral; the assistente internato is open to its interns and to clínicos gerais with more
than 5 years of service and a reciclagem (art. 22 n.º 3); consultor by concurso with exams, ≥ 5
years as assistente and ≥ 10 in general practice. `daysService`: days beyond the whole months. -/
def cgMayAccess (target : CGGrade) (current : Option CGGrade) (isInterno : Bool)
    (monthsService daysService monthsInGrade monthsInClinicaGeral reciclagensCompleted : Nat)
    (passedInternatoGeral : Bool) : Bool :=
  match target with
  | .clinicaGeral => passedInternatoGeral
  | .assistente => isInterno ||
      (current == some .clinicaGeral && moreThanMonths (12 * 5) monthsService daysService &&
        decide (reciclagensCompleted ≥ 1))
  | .consultor => current == some .assistente && decide (monthsInGrade ≥ 12 * 5) &&
      decide (monthsInClinicaGeral ≥ 12 * 10)

/-- A clínico geral with more than 5 years of service has at least 5 completed years and so a
6-month reciclagem entitlement (art. 22 n.º 3): the reciclagem of art. 21 n.º 3 is reachable. -/
theorem art21_candidate_has_reciclagem_entitlement (years : Nat) (h : 5 ≤ years) :
    reciclagemEntitlementMonths years ≥ 6 := by
  unfold reciclagemEntitlementMonths
  have : years / 5 ≥ 1 := (Nat.le_div_iff_mul_le (by decide)).mpr (by omega)
  omega

/-- A clínico geral with a reciclagem: not with 5 years of service to the day, yes with twenty days
more. -/
example : cgMayAccess .assistente (some .clinicaGeral) false 60 0 0 0 1 false = false ∧
    cgMayAccess .assistente (some .clinicaGeral) false 60 20 0 0 1 false = true := by
  decide +kernel

/-- A minimum reciclagem (4 hospital months) fits in the first 6-month entitlement. -/
theorem first_reciclagem_feasible : reciclagemPlanValid 5 0 4 4 true = true := by decide

/-! ## Art. 24 — hospital career -/

inductive HospGrade where
  | assistente | chefeServico
  deriving DecidableEq, Repr

/-- Rank of hospital grades (higher is more senior). -/
def HospGrade.rank : HospGrade → Nat
  | .assistente => 0
  | .chefeServico => 1

/-- Source: DL 310/1982 [corpo] art. 24 n.ºs 2–3 (vigor 1900-01-01). Assistente hospitalar requires the internato complementar and a compulsory ciclo de estudos especiais; chefe de serviço requires concurso with exams and ≥ 5 years as assistente. -/
def hospMayAccess (target : HospGrade) (current : Option HospGrade) (monthsInGrade : Nat)
    (passedInternatoComplementar passedCicloObrigatorio : Bool) : Bool :=
  match target with
  | .assistente => passedInternatoComplementar && passedCicloObrigatorio
  | .chefeServico => current == some .assistente && decide (monthsInGrade ≥ 12 * 5)

/-! ## Art. 31 — working regime, general practice -/

/-- Source: DL 310/1982 [corpo] art. 31 n.ºs 2–4 (vigor 1900-01-01). Regime of a general-practice quadro doctor: TCP if on emergency rotas; otherwise TC, or TCP on a justified request. -/
def cgRegime (onEmergencyRota requestedTCPJustified : Bool) : Regime :=
  if onEmergencyRota then .tempoCompletoProlongado
  else if requestedTCPJustified then .tempoCompletoProlongado else .tempoCompleto

/-- Source: DL 310/1982 [corpo] art. 31 n.º 2 a)–c) (vigor 1900-01-01). A TCP week of a GP on emergency rotas: consultation ≤ 20 h, 12 h of emergency (or public health), the rest for other activities, totalling 45 h. -/
def cgEmergencyWeekValid (consultation emergencyOrPublicHealth other : Nat) : Bool :=
  decide (consultation ≤ 20) && decide (emergencyOrPublicHealth = 12) &&
  decide (consultation + emergencyOrPublicHealth + other = weeklyHours 0 .tempoCompletoProlongado)

/-- In a valid GP emergency week at least 13 hours go to case study, other clinical and public-health work. -/
theorem cg_other_hours_at_least_13 (c e o : Nat) (h : cgEmergencyWeekValid c e o = true) : o ≥ 13 := by
  simp [cgEmergencyWeekValid, weeklyHours] at h
  omega

/-! ## Art. 32 — working regime, hospital career -/

/-- A hospital weekly schedule: emergency hours, programmed hours (Monday–Friday), unprogrammed hours. -/
structure HospWeek where
  emergency : Nat
  programmed : Nat
  unprogrammed : Nat
  deriving Repr

def HospWeek.total (w : HospWeek) : Nat := w.emergency + w.programmed + w.unprogrammed

/-- Source: DL 310/1982 [corpo] art. 32 n.º 2 a), b) and n.º 3 (vigor 1900-01-01). The week fixed by the statute: with emergency, TCP = 12 + 30 programmed of the other 33, TC = 12 + 21 programmed of the other 24; without emergency, TC = 33 programmed of 36. (TCP without emergency: schedule set by the service, `none`.) -/
def hospStandardWeek (emergencyRota : Bool) : Regime → Option HospWeek
  | .tempoCompletoProlongado => if emergencyRota then some ⟨12, 30, 3⟩ else none
  | .tempoCompleto => if emergencyRota then some ⟨12, 21, 3⟩ else some ⟨0, 33, 3⟩
  | _ => none

/-- Every standard week totals the regime's weekly hours (45 or 36). -/
theorem hospStandardWeek_totals (e : Bool) (r : Regime) (w : HospWeek)
    (h : hospStandardWeek e r = some w) : w.total = weeklyHours 0 r := by
  cases e <;> cases r <;> simp [hospStandardWeek] at h <;> subst h <;> rfl

/-- Source: DL 310/1982 [corpo] art. 32 n.º 5 (vigor 1900-01-01). In every regime of n.ºs 2–3 with programmed hours, exactly 3 weekly hours are unprogrammed. -/
theorem art32_unprogrammed_is_three (e : Bool) (r : Regime) (w : HospWeek)
    (h : hospStandardWeek e r = some w) : w.unprogrammed = 3 := by
  cases e <;> cases r <;> simp [hospStandardWeek] at h <;> subst h <;> rfl

/-- Source: DL 310/1982 [corpo] art. 32 n.º 2 b) and n.º 12 (vigor 1900-01-01). Overtime hours: beyond 45 under TCP; none allowed under TC with emergency rotas (`none` = not allowed). -/
def hospOvertime (r : Regime) (emergencyRota : Bool) (hoursWorked : Nat) : Option Nat :=
  match r with
  | .tempoCompletoProlongado => some (hoursWorked - 45)
  | .tempoCompleto => if emergencyRota then (if hoursWorked ≤ 36 then some 0 else none) else some 0
  | _ => some 0

/-- Source: DL 310/1982 [corpo] art. 32 n.º 6 (vigor 1900-01-01). Part-time for hospital quadro doctors: on request, proposal of the services and authorisation of the medical direction, with 20 or 24 weekly hours. -/
def hospPartTimeValid (requested servicesProposal directionAuthorised : Bool) (hours : Nat) : Bool :=
  requested && servicesProposal && directionAuthorised && (hours == 20 || hours == 24)

/-- Source: DL 310/1982 [corpo] art. 32 n.º 13 (vigor 1900-01-01). Tarefa/avença contracts only with non-quadro doctors needed for special tasks and working under 20 weekly hours. -/
def tarefaContractAllowed (inQuadro neededForSpecialTask : Bool) (weeklyHoursWorked : Nat) : Bool :=
  !inQuadro && neededForSpecialTask && decide (weeklyHoursWorked < 20)

/-- No weekly load is both a valid hospital part-time load and a valid tarefa load. -/
theorem art32_parttime_vs_tarefa_disjoint (h : Nat) (a b c q s : Bool)
    (hp : hospPartTimeValid a b c h = true) : tarefaContractAllowed q s h = false := by
  simp [hospPartTimeValid, tarefaContractAllowed] at *
  intro _ _
  omega

/-- A working day: either two periods (start₁, end₁, start₂, end₂) or one continuous period, in minutes from midnight. -/
inductive Day where
  | split (s1 e1 s2 e2 : Nat)
  | continuous (s e : Nat)

/-- Source: DL 310/1982 [corpo] art. 32 n.º 11 (vigor 1900-01-01). Daily schedule: two periods of at least 2 h each with at least 1 h interval, within 08:00–20:00; a continuous day only for surgical teams. -/
def dayValid (surgicalTeam : Bool) : Day → Bool
  | .split s1 e1 s2 e2 => decide (480 ≤ s1) && decide (s1 + 120 ≤ e1) && decide (e1 + 60 ≤ s2) &&
      decide (s2 + 120 ≤ e2) && decide (e2 ≤ 1200)
  | .continuous s e => surgicalTeam && decide (480 ≤ s) && decide (s ≤ e) && decide (e ≤ 1200)

def Day.minutes : Day → Nat
  | .split s1 e1 s2 e2 => (e1 - s1) + (e2 - s2)
  | .continuous s e => e - s

/-- A valid day of a non-surgical doctor has at most 11 hours of work. -/
theorem art32_daily_cap (d : Day) (h : dayValid false d = true) : d.minutes ≤ 660 := by
  cases d with
  | split s1 e1 s2 e2 => simp [dayValid, Day.minutes] at *; omega
  | continuous s e => simp [dayValid] at h

/-- 45 hours fit in five valid non-surgical days of 9 hours. -/
theorem art32_tcp_fits_week : dayValid false (.split 480 780 840 1080) = true ∧
    5 * (Day.split 480 780 840 1080).minutes = 45 * 60 := by decide

/-- Source: DL 310/1982 [corpo] art. 32 n.ºs 4, 14, 15 (vigor 1900-01-01). Options open to a hospital quadro doctor: after leaving emergency work (imposed or by age) one of the n.º 3 regimes; disponibilidade permanente on proposal and authorisation; private practice in TC/TCP under protocol. -/
def mayLeaveToNo3Regime (stoppedEmergency : Bool) (target : Regime) : Bool :=
  stoppedEmergency && (target == .tempoCompleto || target == .tempoCompletoProlongado)

/-- Source: DL 310/1982 [corpo] art. 32 n.º 14 (vigor 1900-01-01). Disponibilidade permanente applies to a quadro doctor on proposal of the medical direction and authorisation of the conselho de gerência, while the cause lasts. -/
def disponibilidadePermanenteApplies (inQuadro proposal authorisation causePersists : Bool) : Bool :=
  inQuadro && proposal && authorisation && causePersists

/-- Source: DL 310/1982 [corpo] art. 32 n.º 15 (vigor 1900-01-01). Use of hospital equipment for private patients: quadro doctor in TC or TCP with a protocol. -/
def privateUseAllowed (inQuadro : Bool) (r : Regime) (protocol : Bool) : Bool :=
  inQuadro && (r == .tempoCompleto || r == .tempoCompletoProlongado) && protocol

/-- Source: DL 310/1982 [corpo] art. 32 n.º 10 (vigor 1900-01-01). Work under n.ºs 2–3 may be spread over several official establishments if it is provided for in only one quadro. -/
def multiSiteAllowed (quadrosProvidingWork : Nat) : Bool := quadrosProvidingWork == 1

/-! ## Art. 36 — placement preferences in general practice -/

inductive CGCriterion where
  | graduationOrInternatoScore
  | residenceOrPracticeInConcelho
  | otherCurriculum
  | finalInternatoExam
  | sameARSAsInternato
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 36 n.º 2 I, II (vigor 1900-01-01). Ordered preference criteria for placing clínicos gerais: concelhos of group D (quadro III) put the grade first, other vacancies put residence/practice first. -/
def clinicoGeralCriteria (groupDConcelho : Bool) : List CGCriterion :=
  if groupDConcelho then [.graduationOrInternatoScore, .residenceOrPracticeInConcelho, .otherCurriculum]
  else [.residenceOrPracticeInConcelho, .graduationOrInternatoScore, .otherCurriculum]

/-- Source: DL 310/1982 [corpo] art. 36 n.º 2 b) and II a) (vigor 1900-01-01). Met by electoral
registration in the concelho or by clinical practice there for more than one year, confirmed by the
ARS (`daysPracticeInConcelho`: days beyond the whole months). -/
def residenceCriterionMet (registeredVoterInConcelho : Bool)
    (monthsPracticeInConcelho daysPracticeInConcelho : Nat) (confirmedByARS : Bool) : Bool :=
  registeredVoterInConcelho ||
    (moreThanMonths 12 monthsPracticeInConcelho daysPracticeInConcelho && confirmedByARS)

/-- A year of practice to the day does not meet the criterion; a year and twenty days does. -/
example : residenceCriterionMet false 12 0 true = false ∧
    residenceCriterionMet false 12 20 true = true := by
  decide +kernel

/-- Source: DL 310/1982 [corpo] art. 36 n.º 3 (vigor 1900-01-01). Ordered preference criteria for placing assistentes de clínica geral. -/
def assistenteCGCriteria : List CGCriterion := [.finalInternatoExam, .sameARSAsInternato, .otherCurriculum]

/-- Lexicographic comparison of two candidates scored on an ordered list of criteria (higher wins). -/
def prefers (crit : List CGCriterion) (a b : CGCriterion → Nat) : Bool :=
  match crit with
  | [] => false
  | c :: cs => if a c > b c then true else if a c < b c then false else prefers cs a b

/-- The same two candidates can rank in opposite order in a group-D concelho and elsewhere. -/
theorem art36_order_flips :
    let a : CGCriterion → Nat := fun c => if c == .graduationOrInternatoScore then 2 else 0
    let b : CGCriterion → Nat := fun c => if c == .residenceOrPracticeInConcelho then 1 else 0
    prefers (clinicoGeralCriteria true) a b = true ∧ prefers (clinicoGeralCriteria false) b a = true := by
  decide

/-! ## Art. 37 — hospital posts -/

/-- Source: DL 310/1982 [corpo] art. 37 n.º 2 a), c) (vigor 1900-01-01). Doctors of the service eligible to direct it: those with the highest hospital grade; if more than one, management chooses among them. (Outside university hospitals.) -/
def directorEligible (staff : List HospGrade) (g : HospGrade) : Bool :=
  staff.any (· == g) && staff.all (fun h => h.rank ≤ g.rank)

/-- Source: DL 310/1982 [corpo] art. 37 n.º 2 a)–c) (vigor 1900-01-01). How the director de serviço is designated: university hospitals follow art. 7 of DL 172/81 (input); a single eligible doctor takes the post; several are chosen by management on proposal of the medical direction. -/
inductive DirectorRoute where
  | universityRule
  | automatic
  | nominatedAmongEligible
  | noneEligible
  deriving DecidableEq, Repr

def directorRoute (universityHospital : Bool) (eligibleCount : Nat) : DirectorRoute :=
  if universityHospital then .universityRule
  else if eligibleCount = 0 then .noneEligible
  else if eligibleCount = 1 then .automatic else .nominatedAmongEligible

/-- Source: DL 310/1982 [corpo] art. 37 n.º 2 d) and n.º 3 b) (vigor 1900-01-01). Service commission of directors de serviço and de departamento, in years (renewable). -/
def directorCommissionYears : Nat := 3

/-- Source: DL 310/1982 [corpo] art. 37 n.º 3 c) (vigor 1900-01-01). Only a director or chefe de serviço working in one of the department's services may be appointed director de departamento. -/
def departmentDirectorEligible (isDirectorOrChefeServico worksInIntegratedService : Bool) : Bool :=
  isDirectorOrChefeServico && worksInIntegratedService

/-- In a service with a chefe de serviço, no assistente is eligible to direct it. -/
theorem assistente_not_director_if_chefe (staff : List HospGrade) (h : .chefeServico ∈ staff) :
    directorEligible staff .assistente = false := by
  simp [directorEligible, List.any_eq_true, List.all_eq_false]
  intro _
  exact ⟨.chefeServico, h, by decide⟩

/-! ## Art. 40 — transition rules -/

inductive Target where
  | assistenteSP | delegadoSaude | chefeServicoSP
  | clinicoGeral | assistenteCG | consultorCG
  | assistenteHosp | chefeServicoHosp
  deriving DecidableEq, Repr

inductive OldSPPost where
  | subdelegadoOrMTS2      -- subdelegado de saúde / médico técnico superior de 2.ª classe
  | delegadoOrMTS1         -- delegado de saúde 1.ª/2.ª / médico técnico superior de 1.ª classe
  | directorOrMTSPrincipal -- director de saúde / médico técnico superior principal
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 40 n.º 1 a)–e) (vigor 1900-01-01). Transition of public-health career doctors (those without the course only if they wish to stay). -/
def art40_1 (post : OldSPPost) (hasCourse wantsToStay : Bool) : Option Target :=
  match post with
  | .subdelegadoOrMTS2 => if hasCourse || wantsToStay then some .assistenteSP else none
  | .delegadoOrMTS1 => if hasCourse || wantsToStay then some .delegadoSaude else none
  | .directorOrMTSPrincipal => some .chefeServicoSP

/-- Source: DL 310/1982 [corpo] art. 40 n.º 1 b), d) (vigor 1900-01-01). Doctors transferred without the course may apply to the next grade only after finishing the first course and with ≥ 8 years in the category (b) or ≥ 13 years in the career (d). -/
def art40_1_mayApplyNext (post : OldSPPost) (hadCourseAtTransition courseConcluded : Bool)
    (monthsCounted : Nat) : Bool :=
  if hadCourseAtTransition then true
  else match post with
    | .subdelegadoOrMTS2 => courseConcluded && decide (monthsCounted ≥ 12 * 8)
    | .delegadoOrMTS1 => courseConcluded && decide (monthsCounted ≥ 12 * 13)
    | .directorOrMTSPrincipal => true

/-- Source: DL 310/1982 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Doctors of n.º 1 b), d) may head a health centre only if its quadro has no assistente de clínica geral. -/
def mayHeadHealthCentre (transferredWithoutCourse assistenteCGInQuadro : Bool) : Bool :=
  !transferredWithoutCourse || !assistenteCGInQuadro

/-- Source: DL 310/1982 [corpo] art. 40 n.º 5 a)–c) (vigor 1900-01-01). Former ultramar doctors, on
request: with the course, < 10 years → assistente SP, > 10 years → delegado; > 20 years with
director/inspector title, or ≥ 2 years director of Macau health services → chefe de serviço SP.
`daysService`: days beyond the whole months. -/
def ultramarTransition40n5 (monthsService daysService : Nat)
    (hasCourse titleDirectorOrInspector : Bool) (monthsDirectorMacau : Nat) : List Target :=
  (if hasCourse && decide (monthsService < 12 * 10) then [.assistenteSP] else []) ++
  (if hasCourse && moreThanMonths (12 * 10) monthsService daysService then [.delegadoSaude]
    else []) ++
  (if (moreThanMonths (12 * 20) monthsService daysService && titleDirectorOrInspector) ||
      decide (monthsDirectorMacau ≥ 24)
    then [.chefeServicoSP] else [])

/-- Source: DL 310/1982 [corpo] art. 40 n.º 6 (vigor 1900-01-01). Doctors with more than 10 years of
exercise and the course hold the assistente de saúde pública grade (`daysExercise`: days beyond the
whole months). -/
def assistenteSaudePublica40n6 (monthsExercise daysExercise : Nat) (hasCourse : Bool) : Bool :=
  hasCourse && moreThanMonths (12 * 10) monthsExercise daysExercise

/-- Source: DL 310/1982 [corpo] art. 40 n.º 8 a)–c) and n.º 10 (vigor 1900-01-01). Transition (or
outside candidacy) into general practice by compatible exercise: < 10 years → clínico geral; > 10
and < 20 → assistente; > 20 → consultor. `daysExercise`: days beyond the whole months. -/
def clinicaGeralTransition40n8 (monthsExercise daysExercise : Nat) : Option Target :=
  if monthsExercise < 12 * 10 then some .clinicoGeral
  else if moreThanMonths (12 * 10) monthsExercise daysExercise ∧ monthsExercise < 12 * 20 then
    some .assistenteCG
  else if moreThanMonths (12 * 20) monthsExercise daysExercise then some .consultorCG
  else none

/-- Finding: exactly 10 years of exercise, to the day, matches no alínea of art. 40 n.º 8. -/
theorem art40_8_gap_at_10_years : clinicaGeralTransition40n8 (12 * 10) 0 = none := by decide

/-- Finding: exactly 20 years of exercise, to the day, matches no alínea of art. 40 n.º 8. -/
theorem art40_8_gap_at_20_years : clinicaGeralTransition40n8 (12 * 20) 0 = none := by decide

/-- The only gaps of art. 40 n.º 8 are exactly 10 and exactly 20 years, to the day. -/
theorem art40_8_gaps_exact (m d : Nat) :
    clinicaGeralTransition40n8 m d = none ↔ (m = 120 ∨ m = 240) ∧ d = 0 := by
  unfold clinicaGeralTransition40n8 moreThanMonths
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  repeat' split
  all_goals simp
  all_goals omega

/-- Ten or twenty years and twenty days are more than ten or twenty years: no gap. -/
example : clinicaGeralTransition40n8 120 20 = some .assistenteCG ∧
    clinicaGeralTransition40n8 240 20 = some .consultorCG ∧
    assistenteSaudePublica40n6 120 0 true = false ∧ assistenteSaudePublica40n6 120 20 true = true ∧
    ultramarTransition40n5 120 20 true false 0 = [.delegadoSaude] ∧
    ultramarTransition40n5 240 20 true true 0 = [.delegadoSaude, .chefeServicoSP] := by
  decide +kernel

/-- Finding: an ultramar doctor with the course and exactly 10 years, to the day (no title), gets no
transition under art. 40 n.º 5. -/
theorem art40_5_gap_at_10_years : ultramarTransition40n5 (12 * 10) 0 true false 0 = [] := by decide

/-- Art. 40 n.º 5 b) and c) both apply to a doctor with more than 20 years, the course and a
director title. -/
theorem art40_5_b_c_overlap :
    ultramarTransition40n5 (12 * 21) 0 true true 0 = [.delegadoSaude, .chefeServicoSP] := by decide

/-- Source: DL 310/1982 [corpo] art. 40 n.º 7 (vigor 1900-01-01). Interns of the general-practice internato begun in 1981 may become clínicos gerais, keeping their locality and counting seniority from the internato start. -/
def art40_7_mayTransit (internatoStartYear : Nat) : Bool := internatoStartYear == 1981

inductive OldHospPost where
  | concludedSpecialtyInternato | graduado | especialista | chefeClinica
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 40 n.º 11 a)–d), g) (vigor 1900-01-01). Hospital-career transition: concluded specialty internato, graduados, especialistas → assistente hospitalar; especialistas with ≥ 14 valores in a chefe de clínica concurso without a vacancy → chefe de serviço grade; chefes de clínica → chefe de serviço. -/
def art40_11 (post : OldHospPost) (chefeClinicaScore : Option Nat) (gotVacancy : Bool) : Target :=
  match post with
  | .especialista =>
      match chefeClinicaScore with
      | some s => if s ≥ 14 && !gotVacancy then .chefeServicoHosp else .assistenteHosp
      | none => .assistenteHosp
  | .chefeClinica => .chefeServicoHosp
  | _ => .assistenteHosp

/-- Source: DL 310/1982 [corpo] art. 40 n.º 11 e) (vigor 1900-01-01). Especialistas with 3 completed years in the category at entry into force may apply at once to chefe de serviço. -/
def art40_11e_mayApply (monthsInCategoryAtEntry : Nat) : Bool := monthsInCategoryAtEntry ≥ 12 * 3

/-- Source: DL 310/1982 [corpo] art. 40 n.º 11 f) (vigor 1900-01-01). The preserved validity of concursos lasts until 3 years after publication or posting of the final results. -/
def art40_11f_prerogativeActive (resultsPublished today : Date) : Bool :=
  decide (today < ⟨resultsPublished.y + 3, resultsPublished.m, resultsPublished.d⟩)

/-- Source: DL 310/1982 [corpo] art. 40 n.º 10 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 177/1982, Série I). -/
def publicationDate : Date := ⟨1982, 8, 3⟩

/-- Source: DL 310/1982 [corpo] art. 40 n.º 10 (vigor 1900-01-01). Outside GPs may apply to general-practice vacancies within 1 year of publication. -/
def art40_10_windowOpen (d : Date) : Bool :=
  decide (publicationDate ≤ d) && decide (d ≤ ⟨publicationDate.y + 1, publicationDate.m, publicationDate.d⟩)

/-- The art. 40 n.º 10 window closed long before the DB snapshot. -/
theorem art40_10_spent : art40_10_windowOpen snapshot = false := by decide

/-! ## Art. 41 — career swaps -/

inductive SwapCase where
  | subdelegadoToCG | assistenteCGToSP | delegadoNoCourseToCG
  deriving DecidableEq, Repr

/-- Outcome of a career swap: complete the missing part of the internato, or move directly to a post. -/
inductive SwapOutcome where
  | completeMissingInternato
  | moveTo (t : Target)
  deriving DecidableEq, Repr

/-- Source: DL 310/1982 [corpo] art. 41 n.º 1 a)–c) (vigor 1900-01-01). Career swaps: subdelegados to GP and assistentes de clínica geral to public health may request the missing part of the internato; delegados without the course move to assistente de clínica geral. -/
def art41_1 : SwapCase → SwapOutcome
  | .subdelegadoToCG => .completeMissingInternato
  | .assistenteCGToSP => .completeMissingInternato
  | .delegadoNoCourseToCG => .moveTo .assistenteCG

/-- Source: DL 310/1982 [corpo] art. 41 n.º 2 (vigor 1900-01-01). The 1-year term of art. 33 n.º 1 starts only at the start of that year's internatos complementares of policlínicos. -/
def art41_2_termStart (internatosComplementaresStart : Date) : Date := internatosComplementaresStart

/-! ## Art. 42 — adaptation of staff tables -/

/-- Source: DL 310/1982 [corpo] art. 42 (vigor 1900-01-01). Deadline (days) for adapting the staff tables of the health services to the decree. -/
def adaptationDays : Nat := 90

/-- Source: DL 310/1982 [corpo] art. 42 (vigor 1900-01-01). Last day for adapting the staff tables, counted from a start date (parameter; the article names none). -/
def adaptationDeadline (start : Date) : Date := start.addDays adaptationDays

end Law.Acts.DL_310_1982.P007
