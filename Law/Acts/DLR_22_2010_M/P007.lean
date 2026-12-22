import Law.Common

/-!
# DLR 22/2010/M — Madeira fire-brigade personnel (quadros, situations, reserve, honour, training), batch 007

## Articles formalized ([corpo])
9 (quadros of the association-held brigades; composition of reserve n.º 6 and honour n.º 7),
10 (max 5 in command, type 4/3/2/1 by headcount, officers ≤ 20 %, only command + active count),
11 (activity / inactivity, one-year limits, command members excluded from n.º 3 a), inactivity time not counted),
15 (reserve grounds, return to active: vacancy, aptitude, 90 days, at most 5 returns; 10-year limit; no external
operational activity; reserve time not counted), 16 (entry into the honour quadro, medal requirement, opinions,
honorary promotion, no operational activity), 25 (training right; plan due 31 October for the next year),
29 (infantes 6–13, cadetes 14–16, no operational activity), 30 (internal rules adapted within 120 days of entry
into force), 32 (regulations within 180 days of publication).

## Modelling choices and readings
* Judgment conditions ("zelo, dedicação, disponibilidade e abnegação", "condições físicas e técnicas", vacancy,
  "caráter excecional", favourable opinions) are `Bool` inputs.
* Durations "um ano" are counted in days against a parameter `oneYear` (365 or 366, the year concerned).
* Art. 10 n.º 3: the overlapping "até" bands are read as consecutive bands (≤ 60 → 4, 61–90 → 3, 91–120 → 2,
  > 120 → 1). N.º 4: "dotação efectiva dos elementos de carreira de bombeiro" read as the head-count of the
  bombeiro career (officers not in the denominator); the comparison is kept exact (`100·officers ≤ 20·bombeiros`).
* Art. 15 n.º 3 "decorridos 90 dias": at least 90 days. N.º 6 "limite ... de 10 anos, findo o qual": excluded once
  10 completed years are reached. Art. 16 n.º 3: reserve members use the n.º 2 (active) conditions.
* Art. 30 / 32: dates computed with the CC rule that the triggering day is not counted. Entry into force (art. 34,
  outside the batch) defined locally. Both deadlines are long spent (2010-12-19 and 2011-02-16); kept since they
  are rules with a trigger. `adaptation_due_before_regulation`: brigades had to adapt their internal rules
  before the act's own regulations were due (note, not a finding).

## Findings
* Art. 9 n.º 7 against art. 16: depends on the reading. Art. 9 n.º 7 says that the honour quadro
  «é constituído pelos elementos com 40 ou mais anos de idade» who served «durante 15 ou mais
  anos, sem qualquer punição disciplinar nos últimos três anos». Art. 16 has no disciplinary
  condition and asks for «mais de 15 anos» from active members (n.º 2 a)) and, from command
  members, for «mais de 15 anos» of command functions, or «mais de 20 anos» of service with at
  least 10 in command (n.º 1 a) and b)). If art. 9 n.º 7 also sets who may belong to the quadro,
  the two articles disagree: on an active member with exactly 15 years
  (`honra_art9_not_art16_exactly15`, `honra_art9_not_art16_ativo_fifteen_years`), on a command
  member short of art. 16 n.º 1 (`honra_art9_not_art16_comando`) and on a member punished in the
  last three years (`honra_art16_not_art9_punished`). If art. 9 n.º 7 only describes the quadro
  and art. 16 alone governs the entry («Podem ingressar no quadro de honra», on request and with a
  favourable opinion, n.º 5), there is no conflict.

## Notes (not findings)
* Art. 9 n.º 6 and art. 15 n.º 1 give different reserve lists: 9 n.º 6 counts missed service "nos últimos 12
  meses", 15 n.º 1 d) "durante o ano anterior"; 9 n.º 6 puts everyone at the age limit in reserve, 15 n.º 1 a)
  only those not qualifying for honour (`reserva_lists_differ_age_limit`).
* Art. 11 n.º 4: a command member absent ≤ 1 year for a reason outside n.º 2 is neither active nor inactive, and
  art. 15 n.º 1 b) (> 1 year) does not reach him (`comando_short_absence_unclassified`). For active members the
  one-year line of art. 11 n.º 3 a) and art. 15 n.º 1 b) meets exactly (`ativo_absence_exactly_one`).

## Left out
* Art. 9 n.º 1, art. 10 n.º 1, art. 25 n.os 2, 4 and 5, art. 29 n.os 1, 2 and 5: competence or
  referral clauses.
* Art. 11 n.º 6: the annual list has no date.
* Art. 15 n.os 8 and 9, art. 16 n.os 7 and 8 (uniform, insurance, agreed tasks), beyond the bans
  on operational activity.
-/

namespace Law.Acts.DLR_22_2010_M.P007

open Law

/-- Quadros of an association-held volunteer or mixed brigade (art. 9 n.º 2; c) revoked). -/
inductive Quadro | comando | ativo | reserva | honra
  deriving DecidableEq, Repr

/-! ## Art. 9 — composition of the reserve and honour quadros -/

/-- Source: DLR 22/2010/M [corpo] art. 9 n.º 6 (vigor 2016-03-12). Reserve: age limit reached, or request on
professional/personal grounds approved by the commander, or operational service missed in the last 12 months. -/
def art9_reserva (ageLimitReached requested approvedByCommander missedServiceLast12Months : Bool) : Bool :=
  ageLimitReached || (requested && approvedByCommander) || missedServiceLast12Months

/-- Facts relevant to the honour quadro. -/
structure HonraFacts where
  origin : Quadro
  age : Nat
  /-- years of effective service in the command or active quadros (art. 9 n.º 7; art. 16 n.º 2 a)) -/
  serviceYears : Nat
  /-- years of command functions (art. 16 n.º 1 a)/b)) -/
  comandoYears : Nat
  zeal : Bool
  punishedLast3Years : Bool
  incapacityInService : Bool
  /-- incapacity from illness/accident in the exercise of command functions (art. 16 n.º 1 c)) -/
  incapacityInComando : Bool
  relevantServices : Bool
  /-- medal of merit or LBP distinction (art. 16 n.º 4) -/
  hasMedal : Bool
  deriving Repr

/-- Source: DLR 22/2010/M [corpo] art. 9 n.º 7 (vigor 2016-03-12). Honour quadro composition: ≥ 40 years old,
≥ 15 years of zealous service in command/active, no disciplinary punishment in the last 3 years; or incapacity
from service; or relevant services. -/
def art9_honra (h : HonraFacts) : Bool :=
  (h.origin == .comando || h.origin == .ativo) &&
    ((h.age ≥ 40 && h.zeal && h.serviceYears ≥ 15 && !h.punishedLast3Years)
      || h.incapacityInService || h.relevantServices)

/-! ## Art. 10 — staffing -/

/-- Source: DLR 22/2010/M [corpo] art. 10 n.º 2 (vigor 2016-03-12). The command structure has at most 5 members. -/
def art10_comandoOk (comando : Nat) : Bool := comando ≤ 5

/-- Source: DLR 22/2010/M [corpo] art. 10 n.º 3 e n.º 5 (vigor 2016-03-12). Brigade type by head-count of the
command and active quadros only (reserve, honour, infantes and cadetes do not count). -/
def art10_type (comando ativo : Nat) : Nat :=
  let n := comando + ativo
  if n ≤ 60 then 4 else if n ≤ 90 then 3 else if n ≤ 120 then 2 else 1

/-- Source: DLR 22/2010/M [corpo] art. 10 n.º 4 (vigor 2016-03-12). Officers in the active quadro ≤ 20 % of the
effective head-count of the bombeiro career. -/
def art10_officersOk (officers bombeiros : Nat) : Bool := officers * 100 ≤ 20 * bombeiros

/-- A larger brigade never gets a higher type number. -/
theorem art10_type_antitone (c a c' a' : Nat) (h : c + a ≤ c' + a') :
    art10_type c' a' ≤ art10_type c a := by
  unfold art10_type; simp only
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- With fewer than 5 bombeiros no officer is allowed at all. -/
theorem art10_no_officer_below_5 (b : Nat) (hb : b < 5) : art10_officersOk 1 b = false := by
  unfold art10_officersOk; simp; omega

/-! ## Art. 11 — activity and inactivity -/

inductive Situation | atividade | inatividade | reserva
  deriving DecidableEq, Repr

/-- Reason a member is not performing scheduled duty. -/
inductive Absence
  | none            -- performing according to the duty rosters
  | leave           -- authorised holidays, sick/accident/maternity/paternity leave (n.º 2 a))
  | pregnancy       -- pregnancy, birth, post-partum (n.º 2 b))
  | publicMission   -- relevant public-service mission (n.º 2 c))
  | other           -- any other reason (n.º 3 a))
  | suspension      -- suspension penalty (n.º 3 b))
  deriving DecidableEq, Repr

/-- Source: DLR 22/2010/M [corpo] art. 11 n.º 1 a n.º 4 (vigor 2016-03-12). Situation of a command or active
member; `none` = the article gives no classification. `days` = length of the absence. -/
def art11_situation (q : Quadro) (a : Absence) (female : Bool) (days oneYear : Nat) : Option Situation :=
  if q == .comando || q == .ativo then
    match a with
    | .none | .leave => some .atividade
    | .pregnancy => if female && days ≤ oneYear then some .atividade else none
    | .publicMission => if days ≤ oneYear then some .atividade else none
    | .other => if q == .comando then none else if days ≤ oneYear then some .inatividade else none
    | .suspension => some .inatividade
  else none

/-- Source: DLR 22/2010/M [corpo] art. 11 n.º 5 e art. 15 n.º 11 (vigor 2016-03-12). Only time in activity counts
as service time. -/
def countsAsServiceTime : Situation → Bool
  | .atividade => true
  | .inatividade | .reserva => false

/-! ## Art. 15 — reserve quadro -/

inductive ReserveGround | ageLimit | impeded | health | missedService
  deriving DecidableEq, Repr

/-- Source: DLR 22/2010/M [corpo] art. 15 n.º 1 (vigor 2016-03-12). Grounds for entering the reserve. -/
def art15_ground (q : Quadro) (ageLimitReached meetsHonra : Bool) (impededDays oneYear : Nat)
    (healthIncapacity missedServicePrevYear : Bool) : Option ReserveGround :=
  if ageLimitReached && !meetsHonra then some .ageLimit
  else if impededDays > oneYear then some .impeded
  else if healthIncapacity then some .health
  else if q == .ativo && missedServicePrevYear then some .missedService
  else none

structure ReturnRequest where
  ground : ReserveGround
  daysSinceTransition : Nat
  vacancy : Bool
  /-- physical and technical conditions, verified by the commander (n.º 2, n.º 4) -/
  apt : Bool
  previousReturns : Nat
  deriving Repr

/-- Source: DLR 22/2010/M [corpo] art. 15 n.º 2 a n.º 5 (vigor 2016-03-12). Return to the active quadro: vacancy
and aptitude; after missed service only once 90 days have passed; never more than 5 returns in a career. -/
def art15_returnAllowed (r : ReturnRequest) : Bool :=
  r.vacancy && r.apt && (r.ground != .missedService || r.daysSinceTransition ≥ 90) && r.previousReturns < 5

/-- Source: DLR 22/2010/M [corpo] art. 15 n.º 6 e n.º 7 (vigor 2016-03-12). Grounds b) and d): after 10 years in
reserve the member is excluded and loses the bond, unless he moves to the honour quadro. -/
def art15_excluded (g : ReserveGround) (yearsInReserve : Nat) (movesToHonra : Bool) : Bool :=
  (g == .impeded || g == .missedService) && yearsInReserve ≥ 10 && !movesToHonra

/-- The sixth return is always refused, whatever else holds. -/
theorem art15_no_sixth_return (r : ReturnRequest) (h : r.previousReturns ≥ 5) :
    art15_returnAllowed r = false := by
  unfold art15_returnAllowed; simp; intros; omega

/-- Age-limit and health reserves are never ended by the 10-year limit. -/
theorem art15_age_health_never_excluded (g : ReserveGround) (y : Nat) (b : Bool)
    (hg : g = .ageLimit ∨ g = .health) : art15_excluded g y b = false := by
  rcases hg with rfl | rfl <;> rfl

/-! ## Art. 16 — honour quadro -/

/-- Source: DLR 22/2010/M [corpo] art. 16 n.º 1 a n.º 4 (vigor 2016-03-12). Eligibility for the honour quadro:
command members (n.º 1), active members (n.º 2) and reserve members meeting the n.º 2 conditions (n.º 3);
exceptional services require a medal or LBP distinction (n.º 4). -/
def art16_eligible (h : HonraFacts) : Bool :=
  match h.origin with
  | .comando =>
      (h.age ≥ 40 && h.comandoYears > 15)
      || (h.age ≥ 40 && h.zeal && h.serviceYears > 20 && h.comandoYears ≥ 10)
      || h.incapacityInComando
      || (h.relevantServices && h.hasMedal)
  | .ativo | .reserva =>
      (h.age ≥ 40 && h.zeal && h.serviceYears > 15)
      || h.incapacityInService
      || (h.relevantServices && h.hasMedal)
  | .honra => false

/-- Source: DLR 22/2010/M [corpo] art. 16 n.º 5 (vigor 2016-03-12). Entry on request to the SRPC, with favourable
opinion of the holding entity (commander) or of the commander and the holding entity (other members). -/
def art16_admitted (h : HonraFacts) (requested isComandante opinionEntity opinionComandante : Bool) : Bool :=
  requested && art16_eligible h && (if isComandante then opinionEntity else opinionComandante && opinionEntity)

/-- Source: DLR 22/2010/M [corpo] art. 16 n.º 6 (vigor 2016-03-12). Honorary promotion to the next category, only
for members coming from the active quadro, on request and with the favourable opinions of n.º 5. -/
def art16_honoraryPromotion (origin : Quadro) (requested opinionComandante opinionEntity : Bool) : Bool :=
  origin == .ativo && requested && opinionComandante && opinionEntity

/-- Status of a person attached to a brigade. -/
inductive Member | inQuadro (q : Quadro) | infante | cadete

/-- Source: DLR 22/2010/M [corpo] art. 16 n.º 9, art. 15 n.º 10 e art. 29 n.º 6 (vigor 2016-03-12). Operational
activity: barred for honour members, infantes and cadetes; reserve members only barred outside the quartel. -/
def operationalAllowed : Member → (external : Bool) → Bool
  | .inQuadro .honra, _ => false
  | .inQuadro .reserva, ext => !ext
  | .inQuadro _, _ => true
  | .infante, _ => false
  | .cadete, _ => false

/-- Source: DLR 22/2010/M [corpo] art. 16 n.º 10 (vigor 2016-03-12). Honour members coming from the active quadro
cannot ask to return to it (appointment to the command structure remains possible). -/
def art16_mayRequestReturnToAtivo (origin : Quadro) : Bool := origin != .ativo

/-! ### Finding (depends on the reading): art. 9 n.º 7 vs art. 16 -/

/-- Exactly 15 years of service: inside the art. 9 n.º 7 composition, outside the art. 16 n.º 2 a) entry rule. -/
theorem honra_art9_not_art16_exactly15 :
    let h : HonraFacts := ⟨.ativo, 40, 15, 0, true, false, false, false, false, false⟩
    art9_honra h = true ∧ art16_eligible h = false := by decide

/-- A command member with 16 years of service, 5 in command: art. 9 n.º 7 yes, art. 16 n.º 1 no. -/
theorem honra_art9_not_art16_comando :
    let h : HonraFacts := ⟨.comando, 45, 16, 5, true, false, false, false, false, false⟩
    art9_honra h = true ∧ art16_eligible h = false := by decide

/-- Disciplinary punishment in the last 3 years bars art. 9 n.º 7 but not art. 16 n.º 2 a). -/
theorem honra_art16_not_art9_punished :
    let h : HonraFacts := ⟨.ativo, 50, 25, 0, true, true, false, false, false, false⟩
    art9_honra h = false ∧ art16_eligible h = true := by decide

/-- Every active member of 40 or more with exactly 15 years, zeal and no punishment meets art. 9
n.º 7 but not art. 16 n.º 2 a). A conflict only if art. 9 n.º 7 also sets who may belong to the
quadro. -/
theorem honra_art9_not_art16_ativo_fifteen_years (age : Nat) (ha : age ≥ 40) (c : Nat) (m : Bool) :
    art9_honra ⟨.ativo, age, 15, c, true, false, false, false, false, m⟩ = true ∧
    art16_eligible ⟨.ativo, age, 15, c, true, false, false, false, false, m⟩ = false := by
  simp [art9_honra, art16_eligible]; omega

/-! ### Notes -/

/-- Art. 9 n.º 6 vs art. 15 n.º 1 a): a member at the age limit who qualifies for honour. -/
theorem reserva_lists_differ_age_limit :
    art9_reserva true false false false = true ∧
    art15_ground .ativo true true 0 365 false false = none := by decide

/-- Active member absent for another reason: exactly one of inactivity (art. 11 n.º 3 a)) and reserve
(art. 15 n.º 1 b)) applies, for every length of absence. -/
theorem ativo_absence_exactly_one (days oneYear : Nat) (f : Bool) :
    (art11_situation .ativo .other f days oneYear = some .inatividade) ≠
    (art15_ground .ativo false false days oneYear false false = some .impeded) := by
  by_cases h : days ≤ oneYear
  · simp [art11_situation, art15_ground, h]
  · simp [art11_situation, art15_ground, h]

/-- Command member absent ≤ 1 year for another reason: no situation under art. 11, no reserve under art. 15 b). -/
theorem comando_short_absence_unclassified (days oneYear : Nat) (f : Bool) (h : days ≤ oneYear) :
    art11_situation .comando .other f days oneYear = none ∧
    art15_ground .comando false false days oneYear false false = none := by
  simp [art11_situation, art15_ground]; omega

/-! ## Art. 25 — training -/

/-- Source: DLR 22/2010/M [corpo] art. 25 n.º 1 (vigor 2016-03-12). Right to training: command and active members
in the activity situation. -/
def art25_trainingRight (q : Quadro) (s : Situation) : Bool :=
  (q == .comando || q == .ativo) && s == .atividade

/-- Source: DLR 22/2010/M [corpo] art. 25 n.º 3 (vigor 2016-03-12). The training-needs plan for year `y` is due by
31 October of year `y - 1`. -/
def art25_planDeadline (y : Nat) : Date := ⟨y - 1, 10, 31⟩

/-- Source: DLR 22/2010/M [corpo] art. 25 n.º 3 (vigor 2016-03-12). Whether a plan for year `y` sent on `d` is on time. -/
def art25_planOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ art25_planDeadline y)

/-- Inactive members (art. 11 n.º 3) have no training right. -/
theorem art25_inactive_no_training (q : Quadro) : art25_trainingRight q .inatividade = false := by
  cases q <;> rfl

/-! ## Art. 29 — infantes and cadetes -/

/-- Source: DLR 22/2010/M [corpo] art. 29 n.º 3 (vigor 2016-03-12). Recruitment age for infantes: 6 to 13. -/
def art29_infanteAge (a : Nat) : Bool := 6 ≤ a && a ≤ 13

/-- Source: DLR 22/2010/M [corpo] art. 29 n.º 4 (vigor 2016-03-12). Recruitment age for cadetes: 14 to 16. -/
def art29_cadeteAge (a : Nat) : Bool := 14 ≤ a && a ≤ 16

/-- The two age bands do not overlap and leave no gap between 6 and 16. -/
theorem art29_bands_partition (a : Nat) (h1 : 6 ≤ a) (h2 : a ≤ 16) :
    (art29_infanteAge a || art29_cadeteAge a) = true ∧ (art29_infanteAge a && art29_cadeteAge a) = false := by
  simp [art29_infanteAge, art29_cadeteAge]; omega

/-! ## Art. 30, 32 — transitional deadlines -/

/-- Source: DLR 22/2010/M [corpo] art. 32 (vigor 1900-01-01). Publication date of the act (DR I série
2010-08-20, from the DB header), the trigger of the art. 32 period. -/
def publication : Date := ⟨2010, 8, 20⟩

/-- Source: DLR 22/2010/M [corpo] art. 34 (vigor 1900-01-01). Entry into force on the 1st day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DLR 22/2010/M [corpo] art. 30 (vigor 1900-01-01). Brigades adapt their internal rules within 120 days
counted from entry into force. -/
def art30_deadline : Date := entryIntoForce.addDays 120

/-- Source: DLR 22/2010/M [corpo] art. 32 (vigor 1900-01-01). The regulations provided for in the act are approved
within 180 days after publication. -/
def art32_deadline : Date := publication.addDays 180

theorem art30_deadline_eq : art30_deadline = ⟨2010, 12, 19⟩ := by decide +kernel
theorem art32_deadline_eq : art32_deadline = ⟨2011, 2, 16⟩ := by decide +kernel

/-- Internal rules had to be adapted (art. 30) about two months before the act's regulations were due (art. 32). -/
theorem adaptation_due_before_regulation : art30_deadline < art32_deadline := by decide +kernel

end Law.Acts.DLR_22_2010_M.P007
