import Law.Common

/-!
# DL n.º 448/79 (Estatuto da Carreira Docente Universitária), batch 013

## Formalized (ctx `corpo`)
arts. 5, 14, 15, 18, 19, 25, 30, 31, 32, 33, 40, 41, 50, 51, 62-A, 70, 71, 72, 74, 74-A, 74-B, 74-C, 77, 77-A.

## Modelling choices and readings
* Durations of contracts are in whole months (`Nat`); "quatro anos" = 48 months, "cinco anos" = 60, "um ano" = 12.
  Day periods (90 days, 2 years) are counted on `Law.Date` via `toDays`/year shift.
* "Maioria absoluta dos membros ... em exercício efectivo" / "maioria dos membros em efectividade de funções":
  `members < 2 * votes`, the base being the members in office (not those present).
* Art. 5 n.º 3: the "cinco anos de efectivo serviço como docente universitário" is inclusive (≥ 60 months); "as condições
  de serviço o permitam" is a `Bool` input.
* Art. 15 n.º 4: "exceder um terço" is checked per category as `3 * invited ≤ career`; the ministerial higher limit is an
  optional fraction (num/den), used only when it is higher than one third.
* Art. 18 n.º 1: "até 31 de Março de cada ano" is read as a date ≤ 31 March of the year of the application.
* Art. 19: the probation is one year (12 months) unless preceded by an indefinite contract in the university or
  polytechnic career or the research career; then none. The cessation decision is valid only on a majority proposal
  (higher and equal-category members not in probation) and must be notified ≥ 90 days before the end of probation.
  The article sets no consequence for late notification (unlike art. 25 n.º 4): note, not a finding; `notifiedOnTime`
  only records the duty.
* Art. 25: notice is measured in whole months; the indemnity of n.º 4 is `monthly base pay × months of notice missing`
  (out of six), due only if the relation ceases. The six-month supplementary period of n.º 2 is waivable; the text
  "após um período suplementar de seis meses" is read as counted from the decision (`relationEndMonth`).
* Arts. 30–33: only the dedicação exclusiva / tempo integral regimes carry the 48-month cap. Art. 30 n.º 2 repeats "ou em
  dedicação exclusiva" (a drafting slip with no effect: note). Art. 32 n.º 2: tempo parcial ≥ 60 % (60000 m%) is
  restricted like the full regimes; `art32_cliff` shows the cliff at 60 %.
* Arts. 40/41: "titulares do grau de doutor há mais de cinco anos" is strict: the 5th anniversary of the doctorate
  must fall strictly before the reference date (29 February maps to a non-existent 29 February; ignored).
* Art. 50: quorum is `3 * present ≥ 2 * vogais` and `present < 2 * externalPresent`; no abstentions; the president
  votes when from the area, and has the casting vote on a tie (`juryOutcome`).
* Art. 51: decision date ≤ application deadline + 90 consecutive days.
* Art. 62-A: the "30 dias úteis" are an input count of working days between the last publication and the deadline
  (holidays are not modelled); the concurso is null (n.º 3) unless all four channels are used with ≥ 30 working days.
* Art. 70 n.º 3: closed list of remunerations compatible with exclusive dedication, with the conditions of f), i), j)
  (and n.º 4 for j). n.º 2: the refund is (DE pay − TI pay) × months received in breach.
* Art. 71: classes 6–9 h/week (n.º 1), assistance to students "em regra" half the class time (default only), monitors
  ≤ 6 h, accumulation ≤ 6 h. Time is in minutes. Art. 6 and art. 69 (referred to) are not modelled.
* Art. 72: class minutes after 20:00 count 1.5 (exact in half-minutes: `2*day + 3*night`).
* Art. 74 n.º 5/7: exact `Law.scaled` amounts (10⁻⁵ cent); the reference salaries are parameters.
* Art. 74-A: regulation compliance on the two decidable principles i) (≤ 3 years) and j) (≥ 4 positions); the other
  principles are `Bool` inputs.
* Art. 74-B n.º 1 is a necessary condition. Art. 25 n.º 1 keeps the auxiliar's contract unless a cessation decision is
  taken; read with art. 74-B n.º 1 a), a negative evaluation without a cessation decision gives opposite answers
  (`auxiliar_readings_differ`). The articles can be reconciled by reading 74-B as feeding the art. 25 decision, so this is
  a note, not a finding.
* Art. 77: entitlement after a full sexénio (12 months) or, alternatively, a partial leave of 6 months after a triénio;
  sabbatical time is excluded from the count (n.º 3). The report is due within 2 years of the end of the leave.
* Art. 77-A: two readings of whether "por período continuado igual ou superior a três anos" also qualifies "funções de
  direcção" (`directionLiteralWide` vs `directionNeedsThreeYears`); `art77A_readings_differ`. Note only.

## Findings
* Art. 74-C n.ºs 2 and 4: depends on the reading. The regulation «deve prever a obrigatoriedade de
  alteração do posicionamento remuneratório» after six consecutive years of the top mention (n.º 4).
  A despacho fixes every year «O montante máximo dos encargos financeiros que em cada ano pode ser
  afectado à alteração do posicionamento remuneratório», as a percentage of the payroll (n.º 2). The
  text gives no priority between them.
  - The cap of n.º 2 covers the mandatory changes, whatever they cost: when it is below their cost,
    the two numbers cannot both be complied with (`art74C_mandatory_vs_cap`).
  - The despacho has to count the mandatory changes when it fixes the amount: the cap is never below
    their cost. No defect. No theorem encodes this reading.

## Left out
Descriptive duties of art. 5 n.º 1–2, art. 14 n.º 1 / 15 n.º 1 (recognised competence: judgment), art. 50 n.º 3–7
(procedure, minutes, written appraisal), art. 62-A n.º 2, 4, 5 (content of publication), art. 74-A a)–h), l)–o) as
inputs only, art. 74-B n.º 3 (refers to the general regime), art. 77 n.º 5 (discretionary dispensation).
-/

namespace Law.Acts.DL_448_1979.P013

open Law

/-- Absolute majority of a base: more than half. -/
def absMajority (votes base : Nat) : Bool := base < 2 * votes

/-! ## Art. 5.º — Funções -/

/-- Source: DL 448/1979 [corpo] art. 5 n.º 3 (vigor 2009-09-01). A professor auxiliar may be given the service of an
associate professor only with ≥ 5 years (60 months) of effective university teaching service and if service allows. -/
def auxiliarMayDoAssociateService (monthsEffectiveService : Nat) (serviceAllows : Bool) : Bool :=
  60 ≤ monthsEffectiveService && serviceAllows

/-! ## Arts. 14.º and 15.º — Convite -/

/-- Source: DL 448/1979 [corpo] art. 14 n.º 2 (vigor 2009-09-01). Invitation of a visiting professor: report signed by at
least two professors of the field, approved by absolute majority of the scientific council members in office, who had
the curriculum beforehand. -/
def visitingInvitationValid (signers councilInOffice votesFor : Nat) (curriculumProvided : Bool) : Bool :=
  2 ≤ signers && absMajority votesFor councilInOffice && curriculumProvided

/-- Source: DL 448/1979 [corpo] art. 15 n.º 2 (vigor 2009-09-01). Same requirements for invited professors. -/
def invitedInvitationValid (signers councilInOffice votesFor : Nat) (curriculumProvided : Bool) : Bool :=
  visitingInvitationValid signers councilInOffice votesFor curriculumProvided

/-- Source: DL 448/1979 [corpo] art. 15 n.º 4 (vigor 2009-09-01). In each category, invited plus visiting professors may
not exceed one third of the career professors, unless a ministerial despacho fixes a higher fraction `num/den`. -/
def invitedWithinCap (invitedAndVisiting career : Nat) (ministerial : Option (Nat × Nat)) : Bool :=
  match ministerial with
  | some (num, den) =>
      -- only a higher limit displaces the one-third rule
      if den * 1 > 3 * num then 3 * invitedAndVisiting ≤ career
      else invitedAndVisiting * den ≤ career * num
  | none => 3 * invitedAndVisiting ≤ career

/-- With no career professors in a category, no invited or visiting professor may be engaged absent a despacho. -/
theorem no_career_no_invited (n : Nat) (h : invitedWithinCap n 0 none = true) : n = 0 := by
  simp [invitedWithinCap] at h; omega

/-! ## Art. 18.º — Candidatura espontânea -/

/-- Source: DL 448/1979 [corpo] art. 18 n.º 1 (vigor 2009-09-01). An application is on time if presented by 31 March of
the year. -/
def spontaneousApplicationOnTime (presented : Date) : Bool :=
  decide (presented ≤ ⟨presented.y, 3, 31⟩)

/-- Source: DL 448/1979 [corpo] art. 18 n.º 3 (vigor 2009-09-01). The candidate must be heard in writing when the
council's proposed solution differs from the one requested. -/
def mustHearCandidate (proposedCategory requestedCategory : Option Nat) : Bool :=
  proposedCategory != requestedCategory

/-! ## Art. 19.º — Catedráticos e associados -/

/-- Source: DL 448/1979 [corpo] art. 19 n.º 2 (vigor 2010-05-14). Probation in months: one year unless preceded by an
indefinite contract as career professor (university or polytechnic) or career researcher. -/
def art19ProbationMonths (precededByIndefinite : Bool) : Nat :=
  if precededByIndefinite then 0 else 12

/-- Source: DL 448/1979 [corpo] art. 19 n.º 3 (vigor 2010-05-14). After probation the contract becomes tenure unless the
top organ decides cessation on a reasoned proposal approved by majority of the eligible members in office (higher and
equal category, not in probation) of the scientific organ. Returns `true` when tenure follows. -/
def art19Tenure (cessationDecided : Bool) (eligibleMembers votesForProposal : Nat) : Bool :=
  !(cessationDecided && absMajority votesForProposal eligibleMembers)

/-- Source: DL 448/1979 [corpo] art. 19 n.º 4 (vigor 2010-05-14). The cessation decision is notified at least 90 days
before the end of probation. -/
def art19NotifiedOnTime (notified probationEnd : Date) : Bool :=
  notified.toDays + 90 ≤ probationEnd.toDays

/-- Source: DL 448/1979 [corpo] art. 19 n.º 5 (vigor 2010-05-14). On cessation, the professor returns to the previous
legal situation only if it was constituted and consolidated by indefinite term. -/
def art19ReturnsToPrevious (ceased previousIndefiniteConsolidated : Bool) : Bool :=
  ceased && previousIndefiniteConsolidated

/-! ## Art. 25.º — Professores auxiliares -/

/-- Source: DL 448/1979 [corpo] art. 25 n.º 1 (vigor 2010-05-14). Probation of five years (60 months); the contract is
kept unless the top organ decides cessation on a majority proposal. Returns `true` when the contract is kept. -/
def art25Kept (cessationDecided : Bool) (eligibleMembers votesForProposal : Nat) : Bool :=
  !(cessationDecided && absMajority votesForProposal eligibleMembers)

/-- Source: DL 448/1979 [corpo] art. 25 n.º 1 (vigor 2010-05-14). Probation length in months. -/
def art25ProbationMonths : Nat := 60

/-- Source: DL 448/1979 [corpo] art. 25 n.º 2 (vigor 2010-05-14). Month (counted from the decision) in which the relation
ends after a cessation decision: six supplementary months, unless the teacher waives them. -/
def art25RelationEndMonth (decisionMonth : Nat) (waived : Bool) : Nat :=
  if waived then decisionMonth else decisionMonth + 6

/-- Source: DL 448/1979 [corpo] art. 25 n.º 3 (vigor 2010-05-14). Required notice: six months before the end of
probation. -/
def art25NoticeOnTime (noticeMonths : Nat) : Bool := 6 ≤ noticeMonths

/-- Source: DL 448/1979 [corpo] art. 25 n.º 4 (vigor 2010-05-14). Indemnity for late notice: base pay for the months of
notice missing, due only when the relation ceases. -/
def art25Indemnity (monthlyBase : Cents) (noticeMonths : Nat) (ceased : Bool) : Cents :=
  if ceased then monthlyBase * ((6 - noticeMonths : Nat) : Int) else 0

theorem art25_indemnity_zero_iff_on_time (b : Cents) (hb : 0 < b) (n : Nat) :
    art25Indemnity b n true = 0 ↔ art25NoticeOnTime n = true := by
  unfold Cents at *
  simp only [art25Indemnity, art25NoticeOnTime, if_true, decide_eq_true_eq]
  constructor
  · intro h
    rcases Int.mul_eq_zero.mp h with h | h
    · omega
    · omega
  · intro h
    have : (6 - n : Nat) = 0 := by omega
    simp [this]

theorem art25_indemnity_le_six_months (b : Cents) (hb : 0 ≤ b) (n : Nat) (c : Bool) :
    art25Indemnity b n c ≤ 6 * b := by
  unfold Cents at *
  unfold art25Indemnity
  split
  · have h1 : ((6 - n : Nat) : Int) ≤ 6 := by omega
    have h2 : 0 ≤ ((6 - n : Nat) : Int) := by omega
    calc b * ((6 - n : Nat) : Int) ≤ b * 6 := Int.mul_le_mul_of_nonneg_left h1 hb
      _ = 6 * b := Int.mul_comm _ _
  · omega

/-! ## Arts. 30.º–33.º — Contratos a termo -/

/-- Contract regime. Part-time percentage in milli-percent. -/
inductive Regime
  | exclusive
  | fullTime
  | partTime (pct : Rate)
  deriving DecidableEq

def Regime.isFull : Regime → Bool
  | .exclusive | .fullTime => true
  | .partTime _ => false

/-- Source: DL 448/1979 [corpo] art. 30 n.º 2 (vigor 2009-09-01). Visiting professors in DE or full time: total duration
with renewals ≤ 4 years. -/
def visitingDurationOk (r : Regime) (months : Nat) : Bool := !r.isFull || months ≤ 48

/-- Source: DL 448/1979 [corpo] art. 31 n.º 1 (vigor 2009-09-01). Invited professors: part time, unless the exception of
n.º 2 is used under the regulation. Source: DL 448/1979 [corpo] art. 31 n.º 2 (vigor 2009-09-01). In DE or full time,
contract plus renewals ≤ 4 years. -/
def invitedContractOk (r : Regime) (exceptionalUnderRegulation : Bool) (months : Nat) : Bool :=
  match r with
  | .partTime _ => true
  | _ => exceptionalUnderRegulation && months ≤ 48

/-- Source: DL 448/1979 [corpo] art. 32 n.º 2 (vigor 2009-09-01). Assistentes convidados in DE, full time or part time
≥ 60 % only after a career competition was deserted or not all places filled. -/
def assistantNeedsDesertedCompetition (r : Regime) : Bool :=
  match r with
  | .partTime p => decide (60000 ≤ p)
  | _ => true

/-- Source: DL 448/1979 [corpo] art. 32 n.º 3 (vigor 2009-09-01). Assistentes convidados: full-regime contract with renewals
≤ 4 years and no new full-regime contract between the same institution and person. Source: DL 448/1979 [corpo] art. 32
n.º 2 (vigor 2009-09-01). Combined admissibility. -/
def assistantContractOk (r : Regime) (competitionDesertedOrUnfilled priorFullContractSamePair : Bool)
    (months : Nat) : Bool :=
  (!assistantNeedsDesertedCompetition r || competitionDesertedOrUnfilled) &&
  (!r.isFull || (months ≤ 48 && !priorFullContractSamePair))

/-- Cliff at 60 %: 59.999 % part-time needs no deserted competition, 60 % does. -/
theorem art32_cliff :
    assistantContractOk (.partTime 59999) false false 1 = true ∧
    assistantContractOk (.partTime 60000) false false 1 = false := by decide

/-- Source: DL 448/1979 [corpo] art. 33 n.º 2 (vigor 2009-09-01). Leitores in DE or full time: ≤ 4 years with renewals. -/
def lectorDurationOk (r : Regime) (months : Nat) : Bool := !r.isFull || months ≤ 48

/-! ## Arts. 40.º and 41.º — Opositores -/

/-- Strictly more than `n` years have elapsed between `since` and `now` (anniversary strictly before `now`). -/
def moreThanYears (n : Nat) (since now : Date) : Bool := decide (({ since with y := since.y + n } : Date) < now)

/-- Source: DL 448/1979 [corpo] art. 40 (vigor 2009-09-01). Candidates for catedrático: doctor for more than five years and
holder of the title of agregado. -/
def catedraticoEligible (doctorate : Date) (agregado : Bool) (ref : Date) : Bool :=
  moreThanYears 5 doctorate ref && agregado

/-- Source: DL 448/1979 [corpo] art. 41 (vigor 2009-09-01). Candidates for associado: doctor for more than five years. -/
def associadoEligible (doctorate : Date) (ref : Date) : Bool := moreThanYears 5 doctorate ref

theorem catedratico_implies_associado (d r : Date) (a : Bool) :
    catedraticoEligible d a r = true → associadoEligible d r = true := by
  simp [catedraticoEligible, associadoEligible]; intro h _; exact h

/-- Exactly five years is not enough. -/
example : associadoEligible ⟨2020, 6, 1⟩ ⟨2025, 6, 1⟩ = false ∧
    associadoEligible ⟨2020, 6, 1⟩ ⟨2025, 6, 2⟩ = true := by decide

/-! ## Art. 50.º — Júris -/

/-- Source: DL 448/1979 [corpo] art. 50 n.º 1 c) (vigor 2009-09-01). Quorum: at least two thirds of the vogais present and
a majority of those present external. -/
def juryQuorum (vogais present externalPresent : Nat) : Bool :=
  2 * vogais ≤ 3 * present && present < 2 * externalPresent && externalPresent ≤ present && present ≤ vogais

/-- Source: DL 448/1979 [corpo] art. 50 n.º 2 (vigor 2009-09-01). The president votes when from the area of the
competition, and on a tie (casting vote). Votes are nominal, no abstentions (n.º 1 b)). Returns the approval. -/
def juryOutcome (vogaisFor vogaisAgainst : Nat) (presidentInArea presidentFor : Bool) : Bool :=
  let pf := if presidentInArea && presidentFor then 1 else 0
  let pa := if presidentInArea && !presidentFor then 1 else 0
  let f := vogaisFor + pf
  let a := vogaisAgainst + pa
  if f = a then presidentFor else decide (a < f)

/-- A jury with no external vogal present can never deliberate. -/
theorem no_external_no_quorum (v p : Nat) : juryQuorum v p 0 = false := by
  simp [juryQuorum]

/-- With the president outside the area, a tie among vogais is decided by the president. -/
theorem tie_decided_by_president (n : Nat) (b : Bool) : juryOutcome n n false b = b := by
  simp [juryOutcome]

/-! ## Art. 51.º — Prazo de decisão -/

/-- Source: DL 448/1979 [corpo] art. 51 n.º 1 (vigor 2009-09-01). The jury's final decision within 90 consecutive days of
the application deadline. -/
def juryDecisionOnTime (applicationDeadline decision : Date) : Bool :=
  decision.toDays ≤ applicationDeadline.toDays + 90

/-! ## Art. 62.º-A — Transparência -/

/-- Channels of art. 62-A n.º 1 a)–d). -/
structure Publication where
  dr2 : Bool
  bep : Bool
  fctPtEn : Bool
  heiSitePtEn : Bool

/-- Source: DL 448/1979 [corpo] art. 62-A n.º 1 (vigor 2009-09-01). Publication in all four channels at least 30 working days
before the application deadline. Source: DL 448/1979 [corpo] art. 62-A n.º 3 (vigor 2009-09-01). Otherwise the
concurso is null. Returns `true` when the concurso is valid. -/
def concursoValid (p : Publication) (workingDaysBeforeDeadline : Nat) : Bool :=
  p.dr2 && p.bep && p.fctPtEn && p.heiSitePtEn && 30 ≤ workingDaysBeforeDeadline

/-! ## Art. 70.º — Dedicação exclusiva -/

/-- Kinds of remuneration in art. 70 n.º 3, with their conditions. -/
inductive Income
  | authorRights | conferences | perDiem | travel | ownInstitutionOrgans
  | externalConsultative (priorConsent onlyAttendanceFees : Bool)
  | externalJuries
  | officialStudies
  | teachingElsewhere (publicHEI priorAuthorisation : Bool) (weeklyServiceHours extraHours : Nat)
  | institutionContract (institutionResponsibility paidFromContract perRegulation recognisedLevel
      noStableRelation : Bool)
  | other

/-- Source: DL 448/1979 [corpo] art. 70 n.º 3 (vigor 2009-09-01). Remunerations that do not breach exclusive dedication.
Source: DL 448/1979 [corpo] art. 70 n.º 4 (vigor 2009-09-01). Extra conditions for alínea j). -/
def compatibleWithExclusive : Income → Bool
  | .authorRights | .conferences | .perDiem | .travel | .ownInstitutionOrgans
  | .externalJuries | .officialStudies => true
  | .externalConsultative c f => c && f
  | .teachingElsewhere pub auth service extra => pub && auth && 35 ≤ service && extra ≤ 4
  | .institutionContract r p reg lvl ns => r && p && reg && lvl && ns
  | .other => false

/-- Source: DL 448/1979 [corpo] art. 70 n.º 2 (vigor 2009-09-01). Refund on breach: the difference between DE and full-time
pay for each month received. -/
def exclusiveRefund (dePay fullTimePay : Cents) (monthsReceived : Nat) : Cents :=
  (dePay - fullTimePay) * monthsReceived

/-- Teaching elsewhere beyond 4 extra hours breaks exclusivity regardless of authorisation. -/
theorem five_extra_hours_breach (s : Nat) :
    compatibleWithExclusive (.teachingElsewhere true true s 5) = false := by
  simp [compatibleWithExclusive]

/-! ## Art. 71.º — Serviço docente -/

/-- Source: DL 448/1979 [corpo] art. 71 n.º 1 (vigor 2009-09-01). Weekly class hours fixed for a full-time teacher must be
between 6 and 9. -/
def classHoursFixingOk (hours : Nat) : Bool := 6 ≤ hours && hours ≤ 9

/-- Source: DL 448/1979 [corpo] art. 71 n.º 3 (vigor 2009-09-01). Default assistance-to-students time ("em regra"): half
the class time (minutes). -/
def defaultAssistanceMinutes (classMinutes : Nat) : Nat := classMinutes / 2

/-- Source: DL 448/1979 [corpo] art. 71 n.º 4 (vigor 2009-09-01). Monitors serve at most six hours a week. -/
def monitorHoursOk (hours : Nat) : Bool := hours ≤ 6

/-- Source: DL 448/1979 [corpo] art. 71 n.º 7 (vigor 2009-09-01). Accumulation of functions limited to six class hours a
week. -/
def accumulationHoursOk (hours : Nat) : Bool := hours ≤ 6

/-! ## Art. 72.º — Serviço nocturno -/

/-- Source: DL 448/1979 [corpo] art. 72 n.º 1 (vigor 1900-01-01). Minutes of a class `[start, finish)` (minutes of the day)
after 20:00. -/
def nightMinutes (start finish : Nat) : Nat := finish - max start 1200

/-- Source: DL 448/1979 [corpo] art. 72 n.º 2 (vigor 1900-01-01). Daytime-equivalent class time, in half-minutes: each
night hour counts one and a half. -/
def equivalentHalfMinutes (start finish : Nat) : Nat :=
  let total := finish - start
  let night := min (nightMinutes start finish) total
  2 * (total - night) + 3 * night

/-- Three night hours (20:00–23:00) count as four and a half daytime hours. -/
example : equivalentHalfMinutes 1200 1380 = 2 * 270 := by decide

theorem equivalent_ge_actual (s f : Nat) : 2 * (f - s) ≤ equivalentHalfMinutes s f := by
  simp only [equivalentHalfMinutes]; omega

/-! ## Art. 74.º — Remunerações -/

/-- Source: DL 448/1979 [corpo] art. 74 n.º 5 (vigor 2009-09-01). Part-time pay: the full-time salary of the category times
the contracted percentage (exact, 10⁻⁵ cent). -/
def partTimePay (fullTimeSalary : Cents) (pct : Rate) : Int := scaled fullTimeSalary pct

/-- Source: DL 448/1979 [corpo] art. 74 n.º 7 (vigor 2009-09-01). Monitors: 40 % of the full-time salary of an
assistente estagiário (exact, 10⁻⁵ cent). -/
def monitorGratification (assistenteEstagiarioSalary : Cents) : Int := scaled assistenteEstagiarioSalary 40000

/-! ## Arts. 74.º-A to 74.º-C — Avaliação -/

/-- Source: DL 448/1979 [corpo] art. 74-A n.º 2 (vigor 2010-05-14). An evaluation regulation complies when evaluation is at
least every three years (i), the scale has at least four positions (j), and the other principles hold (input). -/
def evaluationRegulationOk (periodYears scalePositions : Nat) (otherPrinciples : Bool) : Bool :=
  periodYears ≤ 3 && 4 ≤ scalePositions && otherPrinciples

/-- Source: DL 448/1979 [corpo] art. 74-B n.º 1 (vigor 2009-09-01). Positive evaluation is a necessary condition for the
indefinite contract of auxiliares and for renewing fixed-term contracts of non-career teachers. -/
def art74BAllows (positiveEvaluation otherConditions : Bool) : Bool := positiveEvaluation && otherConditions

/-- Art. 25 n.º 1 keeps the contract absent a cessation decision; art. 74-B n.º 1 a) denies it on a negative evaluation. -/
theorem auxiliar_readings_differ :
    art25Kept false 10 0 = true ∧ art74BAllows false true = false := by decide

/-- Source: DL 448/1979 [corpo] art. 74-C n.º 4 (vigor 2009-09-01). Mandatory change of remuneratory position when the top
mention was obtained in each of the last six consecutive years (`mentions` newest first, `true` = top mention). -/
def mandatoryPositionChange (mentions : List Bool) : Bool :=
  mentions.length ≥ 6 && (mentions.take 6).all id

/-- Source: DL 448/1979 [corpo] art. 74-C n.º 2 (vigor 2009-09-01). Yearly spend on position changes within the cap fixed
by despacho as a percentage of the teaching payroll (exact). -/
def positionChangeSpendOk (spend payroll : Cents) (capPct : Rate) : Bool :=
  decide (spend * 100000 ≤ scaled payroll capPct)

/-- Finding that depends on the reading: when the despacho cap is below the cost of the changes made
mandatory by n.º 4, the two numbers cannot both be complied with. If the despacho has to count those
changes when it fixes the cap, there is no defect. -/
theorem art74C_mandatory_vs_cap :
    mandatoryPositionChange [true, true, true, true, true, true] = true ∧
    positionChangeSpendOk 100000 10000000 0 = false := by decide

/-! ## Art. 77.º — Licença sabática -/

/-- Source: DL 448/1979 [corpo] art. 77 n.º 1 (vigor 2009-09-01). Source: DL 448/1979 [corpo] art. 77 n.º 2 (vigor
2009-09-01). Source: DL 448/1979 [corpo] art. 77 n.º 3 (vigor 2009-09-01). Sabbatical months available, given months of
effective service since the last leave (excluding sabbatical time): a year after a sexénio, or (not cumulatively) six
months after a triénio; `partialLeave` selects the partial form. -/
def sabbaticalMonths (serviceMonthsExclSabbatical : Nat) (partialLeave : Bool) : Nat :=
  if partialLeave then (if 36 ≤ serviceMonthsExclSabbatical then 6 else 0)
  else (if 72 ≤ serviceMonthsExclSabbatical then 12 else 0)

/-- Over a sexénio two partial leaves give the same time as one full leave. -/
theorem two_partials_eq_full : 2 * sabbaticalMonths 36 true = sabbaticalMonths 72 false := by decide

/-- Source: DL 448/1979 [corpo] art. 77 n.º 4 (vigor 2009-09-01). The results are presented within two years of the end of
the leave; otherwise the pay received during the leave must be refunded. Returns `true` when refund is owed. -/
def sabbaticalRefundOwed (leaveEnd : Date) (presented : Option Date) : Bool :=
  match presented with
  | none => true
  | some d => decide (({ leaveEnd with y := leaveEnd.y + 2 } : Date) < d)

/-! ## Art. 77.º-A — Dispensa especial -/

/-- Source: DL 448/1979 [corpo] art. 77-A (vigor 2009-09-01). Duration of special dispensation is between 6 and 12 months
(and counts as effective service). -/
def specialDispensationDurationOk (months : Nat) : Bool := 6 ≤ months && months ≤ 12

/-- Source: DL 448/1979 [corpo] art. 77-A (vigor 2009-09-01). Reading A: direction functions give the right regardless of
duration; the three-year minimum applies only to the functions of art. 73 n.º 1. -/
def directionLiteralWide (direction : Bool) (art73Functions : Bool) (continuousMonths : Nat) : Bool :=
  direction || (art73Functions && 36 ≤ continuousMonths)

/-- Source: DL 448/1979 [corpo] art. 77-A (vigor 2009-09-01). Reading B: the three-year minimum applies to both. -/
def directionNeedsThreeYears (direction : Bool) (art73Functions : Bool) (continuousMonths : Nat) : Bool :=
  (direction || art73Functions) && 36 ≤ continuousMonths

/-- The readings differ exactly for direction functions shorter than three years. -/
theorem art77A_readings_differ (m : Nat) (h : m < 36) :
    directionLiteralWide true false m = true ∧ directionNeedsThreeYears true false m = false := by
  simp [directionLiteralWide, directionNeedsThreeYears]; omega

end Law.Acts.DL_448_1979.P013
