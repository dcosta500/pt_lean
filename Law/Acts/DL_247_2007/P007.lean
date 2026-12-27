import Law.Common
import Law.Prazos.Counting

/-!
# DL 247/2007 (regime jurídico dos corpos de bombeiros): personnel quadros, situations, training, schools

## Articles formalized
* 9: the four quadros of association-held voluntary/mixed corps (n.º 2), membership of the quadro de reserva
  (n.º 5) and of the quadro de honra (n.º 6).
* 10: maximum of five in the quadro de comando (n.º 2), corps typology by headcount (n.º 3, 5), officers at most
  25 % of the career bombeiros (n.º 4).
* 11: situação de atividade / inatividade (n.º 1-4) and non-counting of inactive time (n.º 5).
* 14: grounds for the quadro de reserva (n.º 1), return to the quadro ativo (n.º 2-5), 10-year limit and
  exclusion (n.º 6-7), ban on operational activity (n.º 10), non-counting of reserve time (n.º 11).
* 15: admission to the quadro de honra from comando, ativo and reserva (n.º 1-4), opinions required (n.º 5),
  honorary promotion (n.º 6), ban on operational activity (n.º 9), no return to ativo (n.º 10).
* 21: right to training (n.º 1), the four modalities and their addressees (n.º 2), 31 October plan deadline
  (n.º 3), condition for compensation (n.º 4).
* 25: 90-day deadline to adapt internal regulations (entry-into-force date is a parameter).
* 28: 180-day deadline for the regulations, counted from publication (2007-06-27, from the DB header).
* 29: recruitment ages of the schools of infantes (6-13) and cadetes (14-16), ban on operational activity,
  insurance under the reserve policy.

## Modelling choices and readings
* Judgment facts ("zelo, dedicação, disponibilidade e abnegação", "caráter relevante/excecional", fitness under
  14 n.º 2, approval by the commander) are `Bool` inputs. Ages and the «ou mais», «pelo menos» and
  «findo» service times are whole years.
* 15 n.º 1 a), b) and n.º 2 a): «mais de 15 anos» and «mais de 20 anos» are summed time, strict to
  the day (`maisDeAnos`): the input has the whole years and the days left over, and the caller adds
  up the periods that count.
* The absences of art. 11 n.os 2 b), c) and 3 a) and of art. 14 n.º 1 b) are read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): «não superior a um ano» holds up to the day the year ends,
  «superior a um ano» from the day after. No last day moves from a Sunday or holiday.
* 10 n.º 3: the brackets overlap ("até 90" also covers 50); each corps gets the narrowest bracket. A corps with
  0 counted elements is Tipo 4.
* 10 n.º 4: "não pode ser superior a 25 %" read exactly: `100 * officers ≤ 25 * bombeiros`.
* 11 n.º 2 a): authorised leave has no one-year cap in this article ("nos termos da lei").
* 11: absences over one year (pregnancy, mission, other) and an "other reason" absence of a comando member
  (n.º 4 disapplies n.º 3 a)) fall in neither situation (`situation = none`). For quadro-ativo members the first
  case is exactly 14 n.º 1 b) (`unclassified_ativo_goes_to_reserve`). For comando members with an absence of
  up to one year for another reason the act gives no situation (`comando_short_absence_unclassified`); read as
  the intended consequence of n.º 4 (such absence is not admitted for comando), so noted, not a finding.
* 14 n.º 3: "decorridos 90 dias" read as at least 90 days since the transition. n.º 5: "mais que cinco vezes"
  read as fewer than 5 earlier authorised returns.
* 14 n.º 6: "findo" the 10 years read as at least 10 full years in the reserve.
* 15 n.º 3: reserve members use the n.º 2 conditions; their service years exclude reserve time (14 n.º 11).
* 15 n.º 1 a) for comando members does not mention zeal; none is required in `eligibleHonra15`.
* 9 n.º 5 says "nos últimos 12 meses" while 14 n.º 1 d) says "durante o ano anterior" (rolling 12 months vs.
  previous calendar year is not settled by the text); both windows are separate inputs. 9 n.º 5 also lists
  a voluntary request approved by the commander, absent from 14 n.º 1; 14 n.º 1 b), c) are absent from 9 n.º 5.
  These are presented as differing descriptions; noted, not claimed as findings.
* 25 and 28 are spent transitional deadlines; they are formalized as deadlines anyway.

## Findings
* `honra_exactly_fifteen_years`, `honra_mixed_career_comando`, `honra_punished_admitted`: depends on
  the reading. Art. 9 n.º 6 says that the quadro de honra «é constituído pelos elementos com 40 ou
  mais anos de idade» who served «durante 15 ou mais anos, sem qualquer punição disciplinar nos
  últimos três anos, nos quadros de comando ou ativo». Art. 15 admits whoever served «durante mais
  de 15 anos» (n.º 2 a), ativo; n.º 1 a), functions of comando) or «durante mais de 20 anos, com
  pelo menos 10 anos de funções no quadro de comando» (n.º 1 b)), and does not mention punishment.
  Both are in the wording of DL 248/2012, which is not in the database as an act.
  - art. 9 n.º 6 states who qualifies: the two articles give different answers for exactly 15 years
    of service, for a career split between ativo and comando, and for a punishment in the last three
    years;
  - art. 9 n.º 6 only describes the quadro, and art. 15 alone fixes the conditions of admission. No
    defect.

## Left out
9 n.º 1 and 10 n.º 1 (remissions to other diplomas), 9 n.º 3-4 (descriptive definitions), 11 n.º 6 (annual
report), 14 n.º 8-9 and 15 n.º 7-8 (missions the commander may agree, uniforms), 21 n.º 1 second part (courses).
-/

namespace Law.Acts.DL_247_2007.P007

open Law

/-! ## Common vocabulary -/

inductive Quadro | comando | ativo | reserva | honra
  deriving DecidableEq, Repr

inductive CorpoKind | profissional | misto | voluntario | privativo
  deriving DecidableEq, Repr

inductive Holder | municipio | associacao | outro
  deriving DecidableEq, Repr

/-! ## Article 9 -/

/-- Source: DL 247/2007 [corpo] art. 9 n.º 2 (vigor 2012-11-26). The four quadros (comando, ativo, reserva,
honra) apply to voluntary or mixed corps held by associações humanitárias. -/
def hasFourQuadros (k : CorpoKind) (h : Holder) : Bool :=
  (k == .voluntario || k == .misto) && h == .associacao

structure Reserve9 where
  reachedAgeLimit : Bool
  cannotStayActive : Bool       -- "por motivos profissionais ou pessoais"
  requested : Bool
  commanderApproved : Bool
  missedServiceLast12Months : Bool  -- art. 17 operational service not done in the last 12 months

/-- Source: DL 247/2007 [corpo] art. 9 n.º 5 (vigor 2012-11-26). Membership of the quadro de reserva: age limit,
approved request, or art. 17 service not done in the last 12 months. -/
def inReserve9 (f : Reserve9) : Bool :=
  f.reachedAgeLimit || (f.cannotStayActive && f.requested && f.commanderApproved) || f.missedServiceLast12Months

structure Honra9 where
  age : Nat
  yearsComandoOrAtivo : Nat
  zeal : Bool                   -- zelo, dedicação, disponibilidade e abnegação
  punishedLast3Years : Bool
  incapacityInService : Bool
  relevantServices : Bool

/-- Source: DL 247/2007 [corpo] art. 9 n.º 6 (vigor 2012-11-26). Quadro de honra: 40+ years, 15 or more years in
comando/ativo with zeal, no punishment in the last 3 years; or incapacity in service; or relevant services. -/
def inHonra9 (f : Honra9) : Bool :=
  (40 ≤ f.age && f.zeal && 15 ≤ f.yearsComandoOrAtivo && !f.punishedLast3Years)
    || f.incapacityInService || f.relevantServices

/-! ## Article 10 -/

/-- Source: DL 247/2007 [corpo] art. 10 n.º 2 (vigor 2013-02-01). Quadro de comando of association-held corps:
at most five. -/
def comandoWithinCap (n : Nat) : Bool := n ≤ 5

/-- Source: DL 247/2007 [corpo] art. 10 n.º 3 (vigor 2013-02-01). Corps typology from the headcount of the
comando and ativo quadros (n.º 5: other elements do not count); narrowest bracket. -/
def tipo (comando ativo : Nat) : Nat :=
  let n := comando + ativo
  if n ≤ 60 then 4 else if n ≤ 90 then 3 else if n ≤ 120 then 2 else 1

/-- Source: DL 247/2007 [corpo] art. 10 n.º 5 (vigor 2013-02-01). Reserve, honra and others are ignored. -/
def tipoOf (comando ativo _reserva _honra _others : Nat) : Nat := tipo comando ativo

/-- Source: DL 247/2007 [corpo] art. 10 n.º 4 (vigor 2013-02-01). Officers in the quadro ativo at most 25 % of
the career bombeiros. -/
def officersWithinCap (officers bombeiros : Nat) : Bool := 100 * officers ≤ 25 * bombeiros

/-- A larger corps never gets a higher type number. -/
theorem tipo_antitone (c a c' a' : Nat) (h : c + a ≤ c' + a') : tipo c' a' ≤ tipo c a := by
  unfold tipo; simp only
  by_cases h1 : c' + a' ≤ 60 <;> by_cases h2 : c' + a' ≤ 90 <;> by_cases h3 : c' + a' ≤ 120 <;>
    by_cases h4 : c + a ≤ 60 <;> by_cases h5 : c + a ≤ 90 <;> by_cases h6 : c + a ≤ 120 <;>
    simp only [h1, h2, h3, h4, h5, h6, if_true, if_false] <;> omega

theorem tipo_ignores_others (c a r h o r' h' o' : Nat) :
    tipoOf c a r h o = tipoOf c a r' h' o' := rfl

/-- With 3 career bombeiros there can be no officer; 4 allow one. -/
theorem officers_small (o : Nat) : officersWithinCap o 3 = true ↔ o = 0 := by
  simp [officersWithinCap]; omega

/-! ## Article 11 -/

inductive Absence
  | none            -- on duty per the service schedule
  | authorizedLeave -- férias, doença, acidente em serviço, parentalidade
  | pregnancy
  | publicMission
  | other
  | suspended
  deriving DecidableEq, Repr

inductive Situation | atividade | inatividade
  deriving DecidableEq, Repr

/-- Source: DL 247/2007 [corpo] art. 11 n.º 1-4 (vigor 2012-11-26). Situation of a comando/ativo member given
the absence, its first day and the day it ended or today; `none` where no paragraph applies. -/
def situation (q : Quadro) (a : Absence) (since today : Date) : Option Situation :=
  let upToAYear := decide (today ≤ Law.Prazos.addMonths since 12)
  if q ≠ .comando ∧ q ≠ .ativo then none else
  match a with
  | .none => some .atividade
  | .authorizedLeave => some .atividade
  | .pregnancy => if upToAYear then some .atividade else none
  | .publicMission => if upToAYear then some .atividade else none
  | .other => if q = .comando then none else if upToAYear then some .inatividade else none
  | .suspended => some .inatividade

/-- Source: DL 247/2007 [corpo] art. 11 n.º 5 (vigor 2012-11-26). Only time in activity counts as service
time (with 14 n.º 11, reserve time does not count either). -/
def countsAsService (q : Quadro) (a : Absence) (since today : Date) : Bool :=
  situation q a since today == some .atividade

/-- A public mission since 10 January 2025 is activity up to 10 January 2026. -/
example : [10, 11].map (fun d =>
    countsAsService .ativo .publicMission ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩) = [true, false] := by
  decide

/-! ## Article 14 -/

structure Reserve14 where
  reachedAgeLimit : Bool
  meetsHonra : Bool
  impededSince : Option Date      -- n.º 1 b); `none`: not impeded
  today : Date                    -- the day the impediment ended, or the current day
  healthIncapacity : Bool
  quadro : Quadro
  missedServicePrevYear : Bool

/-- Source: DL 247/2007 [corpo] art. 14 n.º 1 (vigor 2013-02-01). Grounds for the quadro de reserva. -/
def entersReserve14 (f : Reserve14) : Bool :=
  (f.reachedAgeLimit && !f.meetsHonra) ||
    f.impededSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) ||
    f.healthIncapacity
    || (f.quadro == .ativo && f.missedServicePrevYear)

inductive ReserveGround | ageLimit | impeded | health | missedService
  deriving DecidableEq, Repr

structure ReturnRequest where
  ground : ReserveGround
  vacancy : Bool
  fitVerifiedByCommander : Bool   -- n.º 2 and 4
  daysSinceTransition : Nat
  priorReturns : Nat

/-- Source: DL 247/2007 [corpo] art. 14 n.º 2-5 (vigor 2013-02-01). Return to the quadro ativo: vacancy, fitness
verified by the commander, 90 days after transition in case d), at most five returns in a career. -/
def mayReturn (r : ReturnRequest) : Bool :=
  r.vacancy && r.fitVerifiedByCommander && r.priorReturns < 5
    && (r.ground != .missedService || 90 ≤ r.daysSinceTransition)

/-- Source: DL 247/2007 [corpo] art. 14 n.º 6-7 (vigor 2013-02-01). Grounds b) and d): after 10 years in the
reserve the bombeiro is excluded and loses the link, unless he moves to the quadro de honra. -/
def excluded (g : ReserveGround) (yearsInReserve : Nat) (toHonra : Bool) : Bool :=
  (g == .impeded || g == .missedService) && 10 ≤ yearsInReserve && !toHonra

/-- Grounds a) and c) carry no time limit in the reserve. -/
theorem no_limit_age_health (y : Nat) (t : Bool) :
    excluded .ageLimit y t = false ∧ excluded .health y t = false := by
  simp [excluded]

/-- The sixth return is never allowed, whatever the other conditions. -/
theorem sixth_return_barred (r : ReturnRequest) (h : 5 ≤ r.priorReturns) : mayReturn r = false := by
  simp [mayReturn]; intro _ _ h'; omega

/-- Absences that art. 11 leaves unclassified for a quadro-ativo member are exactly long ones, and these
are reserve ground 14 n.º 1 b). -/
theorem unclassified_ativo_goes_to_reserve (a : Absence) (since : Date) (f : Reserve14)
    (h : situation .ativo a since f.today = none) (hm : f.impededSince = some since) :
    Law.Prazos.addMonths since 12 < f.today ∧ entersReserve14 f = true := by
  have : Law.Prazos.addMonths since 12 < f.today := by
    cases a
    all_goals simp [situation] at h
    all_goals exact Nat.lt_of_not_le h
  refine ⟨this, ?_⟩
  simp [entersReserve14, hm, this]

/-- A comando member absent up to a year for another reason is in no situation of art. 11. -/
theorem comando_short_absence_unclassified (since today : Date) :
    situation .comando .other since today = none := by
  simp [situation]

/-! ## Article 15 -/

/-- Summed time of more than `limit` years. `years` are all the whole years in the sum, and
`days` what is left over, less than a year. -/
def maisDeAnos (limit years days : Nat) : Bool :=
  decide (limit < years) || (years == limit && decide (0 < days))

structure Honra15 where
  origin : Quadro
  age : Nat
  comandoYears : Nat
  comandoDays : Nat           -- days left over beyond `comandoYears`
  serviceYears : Nat          -- effective service counted (11 n.º 5, 14 n.º 11)
  serviceDays : Nat           -- days left over beyond `serviceYears`
  zeal : Bool
  incapacityInService : Bool  -- for comando: in comando functions
  exceptionalServices : Bool  -- "classificados, justificadamente, como de caráter excecional"
  hasMedal : Bool             -- n.º 4: blue medal or LBP distinction

/-- Source: DL 247/2007 [corpo] art. 15 n.º 1-4 (vigor 2013-02-01). Eligibility for the quadro de honra by
origin quadro; exceptional services need the n.º 4 medal or distinction. -/
def eligibleHonra15 (f : Honra15) : Bool :=
  match f.origin with
  | .comando =>
      (40 ≤ f.age && maisDeAnos 15 f.comandoYears f.comandoDays)
        || (40 ≤ f.age && f.zeal && maisDeAnos 20 f.serviceYears f.serviceDays
          && 10 ≤ f.comandoYears)
        || f.incapacityInService || (f.exceptionalServices && f.hasMedal)
  | .ativo | .reserva =>
      (40 ≤ f.age && f.zeal && maisDeAnos 15 f.serviceYears f.serviceDays)
        || f.incapacityInService || (f.exceptionalServices && f.hasMedal)
  | .honra => false

/-- Source: DL 247/2007 [corpo] art. 15 n.º 5 (vigor 2013-02-01). Admission on request to the ANPC, with the
favourable opinion of the holder (commander) or of the commander and the holder (others). -/
def admittedHonra (f : Honra15) (isCommander requested holderOk commanderOk : Bool) : Bool :=
  eligibleHonra15 f && requested && holderOk && (isCommander || commanderOk)

/-- Source: DL 247/2007 [corpo] art. 15 n.º 6 (vigor 2013-02-01). Honorary promotion to the next category only
for members coming from the quadro ativo, on request and with the same opinions. -/
def honoraryPromotion (origin : Quadro) (requested opinionsOk : Bool) : Bool :=
  origin == .ativo && requested && opinionsOk

/-- Source: DL 247/2007 [corpo] art. 15 n.º 10 (vigor 2013-02-01). Honra members cannot return to the quadro
ativo (they may be appointed to the command structure). -/
def honraMayReturnToAtivo : Bool := false

/-- Fifteen years and twenty days are more than fifteen years (n.º 1 a), n.º 2 a)), and twenty
years and twenty days more than twenty (n.º 1 b)). -/
example : eligibleHonra15 ⟨.ativo, 45, 0, 0, 15, 20, true, false, false, false⟩ = true ∧
    eligibleHonra15 ⟨.comando, 45, 15, 20, 15, 20, false, false, false, false⟩ = true ∧
    eligibleHonra15 ⟨.comando, 45, 10, 0, 20, 20, true, false, false, false⟩ = true ∧
    eligibleHonra15 ⟨.comando, 45, 10, 0, 20, 0, true, false, false, false⟩ = false := by decide

/-! ### Finding: art. 9 n.º 6 against art. 15 -/

/-- Finding that depends on the reading: if 9 n.º 6 states who qualifies, with exactly 15 years one
is in the quadro de honra by 9 n.º 6 and not admissible by 15 n.º 2 a). No defect if only art. 15
fixes the conditions. -/
theorem honra_exactly_fifteen_years (a : Nat) (ha : 40 ≤ a) :
    inHonra9 ⟨a, 15, true, false, false, false⟩ = true ∧
    eligibleHonra15 ⟨.ativo, a, 0, 0, 15, 0, true, false, false, false⟩ = false := by
  simp [inHonra9, eligibleHonra15, maisDeAnos]
  omega

/-- On the same reading, a commander with 5 years of comando and 12 in the quadro ativo (17 years):
9 n.º 6 includes the commander, 15 n.º 1 a)-b) do not. -/
theorem honra_mixed_career_comando :
    inHonra9 ⟨45, 17, true, false, false, false⟩ = true ∧
    eligibleHonra15 ⟨.comando, 45, 5, 0, 17, 0, true, false, false, false⟩ = false := by
  decide

/-- On the same reading, punished in the last three years with 20 years of service: admissible by 15
n.º 2 a), outside 9 n.º 6. -/
theorem honra_punished_admitted :
    inHonra9 ⟨45, 20, true, true, false, false⟩ = false ∧
    eligibleHonra15 ⟨.ativo, 45, 0, 0, 20, 0, true, false, false, false⟩ = true := by
  decide

/-! ## Operational activity and insurance (14 n.º 10, 15 n.º 9, 29 n.º 6-7) -/

inductive Member | inQuadro (q : Quadro) | infante | cadete
  deriving DecidableEq, Repr

/-- Source: DL 247/2007 [corpo] art. 14 n.º 10 (vigor 2013-02-01). No operational activity in the reserve.
Source: DL 247/2007 [corpo] art. 15 n.º 9 (vigor 2013-02-01). Nor in the quadro de honra.
Source: DL 247/2007 [corpo] art. 29 n.º 6 (vigor 2013-02-01). Nor for infantes and cadetes. -/
def mayDoOperational : Member → Bool
  | .inQuadro .comando => true
  | .inQuadro .ativo => true
  | _ => false

/-- Source: DL 247/2007 [corpo] art. 29 n.º 7 (vigor 2013-02-01). Infantes and cadetes are covered by the
reserve's insurance policy. -/
def underReservePolicy : Member → Bool
  | .inQuadro .reserva => true
  | .infante => true
  | .cadete => true
  | _ => false

/-- Everyone under the reserve policy is barred from operational activity. -/
theorem reservePolicy_nonoperational (m : Member) (h : underReservePolicy m = true) :
    mayDoOperational m = false := by
  cases m with
  | inQuadro q => cases q <;> simp_all [underReservePolicy, mayDoOperational]
  | _ => rfl

/-! ## Article 21 -/

/-- Source: DL 247/2007 [corpo] art. 21 n.º 1 (vigor 2013-02-01). Right to training: comando and ativo members
in the situação de atividade. -/
def rightToTraining (q : Quadro) (s : Option Situation) : Bool :=
  (q == .comando || q == .ativo) && s == some .atividade

inductive Modality | initialBombeiro | initialOficialEspecialista | access | comandoTraining
  deriving DecidableEq, Repr

inductive Trainee | cadete | estagiario | careerOficial | careerBombeiro | comandoAppointee
  deriving DecidableEq, Repr

/-- Source: DL 247/2007 [corpo] art. 21 n.º 2 (vigor 2013-02-01). Addressees of each training modality. -/
def addressedTo : Modality → Trainee → Bool
  | .initialBombeiro, .cadete => true
  | .initialBombeiro, .estagiario => true
  | .initialOficialEspecialista, .estagiario => true
  | .access, .careerOficial => true
  | .access, .careerBombeiro => true
  | .comandoTraining, .comandoAppointee => true
  | _, _ => false

/-- Source: DL 247/2007 [corpo] art. 21 n.º 3 (vigor 2013-02-01). The training-needs plan for year `y` is due by
31 October of year `y - 1`. -/
def planDeadline (y : Nat) : Date := ⟨y - 1, 10, 31⟩

def planOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ planDeadline y)

/-- Source: DL 247/2007 [corpo] art. 21 n.º 4 (vigor 2013-02-01). Compensation may be paid only for actions in
the ANPC activity plan and for absences authorised by the employer (amounts set by the ANPC). -/
def compensationPossible (inAnpcPlan absenceAuthorized : Bool) : Bool := inAnpcPlan && absenceAuthorized

/-! ## Articles 25 and 28 -/

/-- Source: DL 247/2007 [corpo] art. 25 (vigor 1900-01-01). Internal regulations adapted within 90 days of the
entry into force (a parameter). -/
def regulationsAdaptDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Publication of DL 247/2007 (DR n.º 122/2007, Série I, 2007-06-27, from the DB header). -/
def publication : Date := ⟨2007, 6, 27⟩

/-- Source: DL 247/2007 [corpo] art. 28 (vigor 1900-01-01). Regulations approved within 180 days after
publication. -/
def regulationDeadline : Date := publication.addDays 180

theorem regulationDeadline_date : regulationDeadline = ⟨2007, 12, 24⟩ := by decide +kernel

/-! ## Article 29 -/

/-- Source: DL 247/2007 [corpo] art. 29 n.º 3-4 (vigor 2013-02-01). Recruitment ages: infantes 6-13,
cadetes 14-16. -/
def schoolFor (age : Nat) : Option Member :=
  if 6 ≤ age ∧ age ≤ 13 then some .infante
  else if 14 ≤ age ∧ age ≤ 16 then some .cadete else none

/-- The two age ranges cover 6-16 without gap or overlap. -/
theorem schools_partition (a : Nat) :
    (schoolFor a).isSome = true ↔ 6 ≤ a ∧ a ≤ 16 := by
  unfold schoolFor; split <;> (try split) <;> simp <;> omega

end Law.Acts.DL_247_2007.P007
