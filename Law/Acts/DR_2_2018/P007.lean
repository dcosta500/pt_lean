import Law.Common

/-!
# DR 2/2018 (rede nacional de apoio às vítimas de violência doméstica), batch 007

## Articles formalized (`[corpo]`)
* arts. 12 n.º 2, 13 n.º 3, 14 n.º 3, 15 n.º 2, 16 n.º 4 (vigor 1900-01-01): the 180-day deadline for drafting the
  models (ficha única, needs assessment, safety plan, referral report, individual intervention plan).
  Also art. 13 n.º 2 (the risk model is the police one plus an actuarial assessment), art. 14 n.º 2 (police must know
  every safety plan and its changes), art. 16 n.º 2 (implementation needs the victim's express consent).
* art. 22 (vigor 1900-01-01): attendance structures open on the five working days, not on holidays, 7 hours a day.
* art. 26 (vigor 1900-01-01): referring entities (n.º 2), admission requirements (n.ºs 1, 3), contents of the
  situation assessment (n.º 5), emergency admission for at most 72 hours before the assessment (n.º 6).
* art. 28 (vigor 2020-08-17): emergency shelter stay of at most 15 days, extendable once by an equal period with a
  reasoned opinion (n.ºs 1-2); 3 months extendable by at most two equal periods for victims of increased
  vulnerability (n.º 3); immediate causes of termination (n.º 4).
* arts. 32 n.º 2 and 43 n.º 2: capacity ceilings of 15 and 30 users (victims and children).
* art. 33: at least one técnico/a, at least three ajudantes de ação direta for a capacity of 15, one on night duty.
* art. 34: 24-hour contactability of the responsável técnico/a (or a designated técnico/a), competences, and the
  three-phase internal procedure before termination under art. 28 n.º 4 b).
* arts. 35 and 48: 24/7 operation; internal rules posted, made known at admission (art. 35: or upon emotional
  stabilisation), acceptance signed, changes communicated.
* art. 37: referring entities, admission requirements, 72-hour emergency admission before the referral report.
* art. 39: shelter stay of at most six months, extendable once by an equal period; termination causes.
* art. 54: 12-month adaptation period for structures already operating, unless a portaria sets other periods.

## Modelling choices and readings
* Entry into force: art. 57 ("no dia seguinte ao da sua publicação"); publication date 2018-01-24 is the date in
  the DB header of the act (Diário da República n.º 17/2018, Série I de 2018-01-24). Entry = 2018-01-25.
* The five 180-day drafting deadlines state no starting point; we read them as counted from entry into force
  (continuous days), giving 2018-07-24 (`modelDeadline_eq`). Unstated trigger: noted, not a finding.
* Art. 54 "12 meses contados a partir da data da sua entrada em vigor" is computed as the corresponding day twelve
  months later (2019-01-25), by `addMonths` (clamping to the last day of the month if needed). A portaria may set a
  different period (`Option` override).
* Durations: art. 28 n.ºs 1-2 are in days, n.º 3 and art. 39 in months; kept in their own units. "não devendo ser
  superior a" is read as a maximum. Extensions are counted in whole periods ("no máximo, por igual período" = one
  extra period; "no máximo, por dois períodos de tempo iguais" = up to two).
* Judgment inputs ("inequivocamente", "parecer fundamentado", "vulnerabilidade acrescida", "situação de emergência",
  "sempre que se justifique") are `Bool` inputs.
* Art. 33 n.º 3 "para uma capacidade de 15 vítimas, ... no mínimo de três ajudantes": read as a flat minimum of
  three (art. 32 n.º 2 caps capacity at 15, so 15 is the maximum case). The night ajudante of n.º 4 is one of them.
* Art. 22: the weekly opening is at least 35 hours (7 × 5) in a week without holidays (`weekly_hours_full`).

## Notes (not findings)
* Art. 37 n.º 2 omits the órgãos de polícia criminal from the shelter referring entities (art. 26 n.º 2 g) lists
  them for emergency shelters), yet art. 37 n.º 4 allows a 72-hour emergency stay "nomeadamente por indicação das
  forças de segurança". `police_refer_emergency_not_shelter` shows the asymmetry; after 72 hours a regular referral
  by an n.º 2 entity (e.g. an emergency shelter) is still possible, so no rule is lost.
* With the n.º 3 regime, the emergency shelter stay ("transitório e de curta duração") may reach 9 months, which
  exceeds the ordinary 6-month shelter term of art. 39 n.º 1 (`vulnerable_emergency_exceeds_shelter_term`) but not
  the 12-month shelter maximum. It is an express exception, so noted only.
* Art. 34 n.º 2 c) gives the responsável técnico/a the extension opinion; for n.º 3 extensions art. 28 n.º 3 also
  requires a prior opinion of the CIG body on the técnico/a's request: both are required inputs.

## Findings
None.

## Left out
* Definitional n.º 1 of arts. 12-16; "preferencialmente" rules (arts. 32 n.º 4, 43 n.º 4); facilities and furniture
  (arts. 32, 43 n.ºs 1, 3, 5-7); qualifications in arts. 33 n.º 2, 34 n.º 1 (degree, preferred fields) are kept as a
  single `Bool` where they are conditions.
-/

namespace Law.Acts.DR_2_2018.P007
open Law

/-! ## Dates -/

/-- Publication date of the act (DB header, Série I de 2018-01-24); entry into force the next day by
DR 2/2018 [corpo] art. 57. -/
def publication : Date := ⟨2018, 1, 24⟩

/-- Entry into force: "no dia seguinte ao da sua publicação" (art. 57). -/
def entryIntoForce : Date := publication.addDays 1

/-- Calendar-month addition, corresponding day, clamped to the month's last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Arts. 12-16 — the models -/

/-- The five documents whose model must be drafted within 180 days. -/
inductive Model
  | fichaUnica          -- art. 12 n.º 2
  | necessidadesSociais -- art. 13 n.º 3
  | planoSeguranca      -- art. 14 n.º 3
  | relatorioEncaminhamento -- art. 15 n.º 2
  | planoIndividual     -- art. 16 n.º 4
  deriving DecidableEq, Repr

/-- Source: DR 2/2018 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Ficha única model: "elaborado no prazo de 180 dias". -/
def prazoFichaUnica : Nat := 180
/-- Source: DR 2/2018 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Social-needs assessment model within 180 days. -/
def prazoNecessidades : Nat := 180
/-- Source: DR 2/2018 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Safety-plan model within 180 days. -/
def prazoPlanoSeguranca : Nat := 180
/-- Source: DR 2/2018 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Referral-report model within 180 days. -/
def prazoRelatorio : Nat := 180
/-- Source: DR 2/2018 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Individual intervention plan model within 180 days. -/
def prazoPlanoIndividual : Nat := 180

/-- Drafting period of each model, in days. -/
def modelPeriod : Model → Nat
  | .fichaUnica => prazoFichaUnica
  | .necessidadesSociais => prazoNecessidades
  | .planoSeguranca => prazoPlanoSeguranca
  | .relatorioEncaminhamento => prazoRelatorio
  | .planoIndividual => prazoPlanoIndividual

/-- Deadline of a model, counted (reading) from entry into force in continuous days. -/
def modelDeadline (m : Model) : Date := entryIntoForce.addDays (modelPeriod m)

/-- Drafting on `d` is timely iff `d` is not after the deadline. -/
def modelTimely (m : Model) (d : Date) : Bool := decide (d ≤ modelDeadline m)

theorem modelDeadline_eq (m : Model) : modelDeadline m = ⟨2018, 7, 24⟩ := by
  cases m <;> decide +kernel

/-- Source: DR 2/2018 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The risk model used by the network is the police
model (risk factors at signalling) complemented by an actuarial assessment: both components are required. -/
def riskModelConforms (usesPoliceModel actuarialDone : Bool) : Bool := usesPoliceModel && actuarialDone

/-- A safety plan as known to the police. -/
structure SafetyPlan where
  appliedInArea : Bool
  policeKnowsPlan : Bool
  altered : Bool
  policeKnowsAlterations : Bool

/-- Source: DR 2/2018 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The territorially competent police must know every
safety plan applied in its area and any alteration to it. -/
def safetyPlanDutyMet (p : SafetyPlan) : Bool :=
  !p.appliedInArea || (p.policeKnowsPlan && (!p.altered || p.policeKnowsAlterations))

/-- Source: DR 2/2018 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The individual intervention plan may be implemented
only if the victim took part in drafting it and gave express consent. -/
def planImplementable (victimParticipated expressConsent : Bool) : Bool :=
  victimParticipated && expressConsent

/-! ## Art. 22 — attendance structures -/

/-- Source: DR 2/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Attendance structures open all year on the five
working days, except holidays, 7 hours a day. `weekday`: 0 = Monday … 6 = Sunday. Returns the minimum hours due. -/
def attendanceHoursDue (weekday : Nat) (holiday : Bool) : Nat :=
  if weekday < 5 && !holiday then 7 else 0

/-- Opening on a day complies if it covers at least the hours due. -/
def attendanceDayOk (weekday : Nat) (holiday : Bool) (hoursOpen : Nat) : Bool :=
  decide (attendanceHoursDue weekday holiday ≤ hoursOpen)

theorem weekly_hours_full :
    (List.range 7).foldl (fun acc w => acc + attendanceHoursDue w false) 0 = 35 := by decide

/-- Source: DR 2/2018 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Emergency shelters operate every day, 24 hours. -/
def emergencyHoursDue (_weekday : Nat) (_holiday : Bool) : Nat := 24

/-- Source: DR 2/2018 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Shelters (casas de abrigo) operate every day,
24 hours. -/
def shelterHoursDue (_weekday : Nat) (_holiday : Bool) : Nat := 24

/-! ## Arts. 26 and 37 — admission -/

inductive Entity
  | cig                 -- organismo da área da cidadania e igualdade de género
  | estruturaAtendimento
  | respostaEmergencia
  | casaAbrigo
  | segurancaSocial
  | acaoSocialMunicipal
  | policia             -- órgãos de polícia criminal / forças de segurança
  | other
  deriving DecidableEq, Repr

/-- Source: DR 2/2018 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Referring entities for emergency shelters, a)-g).
(A shelter or emergency response can refer to another one: c), d).) -/
def refersToEmergency : Entity → Bool
  | .other => false
  | _ => true

/-- Source: DR 2/2018 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Referring entities for casas de abrigo, a)-f):
the police are not listed. -/
def refersToShelter : Entity → Bool
  | .policia | .other => false
  | _ => true

theorem police_refer_emergency_not_shelter :
    refersToEmergency .policia = true ∧ refersToShelter .policia = false := by decide

theorem shelter_referrers_subset (e : Entity) :
    refersToShelter e = true → refersToEmergency e = true := by cases e <;> decide

/-- Source: DR 2/2018 [corpo] art. 26 n.º 5 (vigor 1900-01-01). The situation assessment must contain a)-e). -/
structure Assessment where
  historial : Bool
  juridicoSocialPsicologico : Bool
  sociodemografia : Bool
  saude : Bool
  contactos : Bool

def Assessment.complete (a : Assessment) : Bool :=
  a.historial && a.juridicoSocialPsicologico && a.sociodemografia && a.saude && a.contactos

/-- Facts of an emergency-shelter admission. -/
structure EmergencyRequest where
  referrer : Entity
  writtenRequest : Bool            -- n.º 3 b), n.º 4 (por escrito)
  report : Option Assessment       -- n.º 3 c): relatório with the n.º 5 assessment
  immediateIsBestUnequivocal : Bool -- n.º 1 "inequivocamente"
  victimExpressAcceptance : Bool   -- n.º 3 d)

/-- Source: DR 2/2018 [corpo] art. 26 n.ºs 1, 3 (vigor 1900-01-01). Regular admission to an emergency shelter:
referral by an n.º 2 entity, written request, report with a complete assessment, express acceptance, and an
assessment showing unequivocally that immediate shelter is the best response. -/
def emergencyAdmissible (r : EmergencyRequest) : Bool :=
  refersToEmergency r.referrer && r.writtenRequest &&
  (match r.report with | some a => a.complete | none => false) &&
  r.immediateIsBestUnequivocal && r.victimExpressAcceptance

/-- Source: DR 2/2018 [corpo] art. 26 n.º 6 (vigor 1900-01-01). In an emergency, admission before the assessment is
allowed for at most 72 hours. -/
def emergencyPreAssessmentMaxHours : Nat := 72

/-- Whether the victim may be in the emergency shelter `hours` after admission: either the regular requirements
are met, or it is an emergency, the referrer is an n.º 2 entity ("nomeadamente" read as such), a shelter with
emergency vacancies concurs, and no more than 72 hours have elapsed. -/
def emergencyStayLawful (r : EmergencyRequest) (emergency vacancyConcertation : Bool) (hours : Nat) : Bool :=
  emergencyAdmissible r ||
  (emergency && refersToEmergency r.referrer && vacancyConcertation &&
    decide (hours ≤ emergencyPreAssessmentMaxHours))

theorem emergency_pre_assessment_cliff (r : EmergencyRequest) (h : emergencyAdmissible r = false) :
    emergencyStayLawful r true true 72 = refersToEmergency r.referrer ∧
    emergencyStayLawful r true true 73 = false := by
  simp [emergencyStayLawful, h, emergencyPreAssessmentMaxHours]

/-- Facts of a shelter admission. -/
structure ShelterRequest where
  referrer : Entity
  report : Bool                    -- n.º 3 b)
  victimAcceptsShelter : Bool      -- n.º 3 c)
  victimAcceptsRulesExpressly : Bool

/-- Source: DR 2/2018 [corpo] art. 37 n.ºs 1, 3 (vigor 1900-01-01). Regular admission to a casa de abrigo. -/
def shelterAdmissible (r : ShelterRequest) : Bool :=
  refersToShelter r.referrer && r.report && r.victimAcceptsShelter && r.victimAcceptsRulesExpressly

/-- Source: DR 2/2018 [corpo] art. 37 n.º 4 (vigor 1900-01-01). Emergency stay before the report, for at most
72 hours, only when immediate integration in an emergency shelter is impossible; the indication may come from the
security forces or other referring entities. -/
def shelterStayLawful (r : ShelterRequest) (emergency emergencyShelterAvailable : Bool) (hours : Nat) : Bool :=
  shelterAdmissible r ||
  (emergency && !emergencyShelterAvailable && decide (hours ≤ 72))

/-- With an emergency shelter available, the art. 37 n.º 4 route is closed. -/
theorem shelter_emergency_needs_no_emergency_place (r : ShelterRequest) (h : shelterAdmissible r = false)
    (hours : Nat) : shelterStayLawful r true true hours = false := by
  simp [shelterStayLawful, h]

/-! ## Arts. 28 and 39 — duration and termination -/

/-- Source: DR 2/2018 [corpo] art. 28 n.ºs 1-2 (vigor 2020-08-17). Ordinary emergency-shelter stay: at most 15 days,
extendable once by an equal period on a reasoned opinion with the victim's assessment. Maximum in days. -/
def emergencyMaxDays (extendedWithOpinion : Bool) : Nat :=
  15 + (if extendedWithOpinion then 15 else 0)

/-- Source: DR 2/2018 [corpo] art. 28 n.º 3 (vigor 2020-08-17). Victims of increased vulnerability: 3 months,
extendable by at most two equal periods, each requiring the CIG body's prior opinion on a reasoned request of the
responsável técnico/a. `ext` = extensions granted (capped at 2). Maximum in months. -/
def vulnerableMaxMonths (ext : Nat) (cigOpinion request : Bool) : Nat :=
  3 * (1 + if cigOpinion && request then min ext 2 else 0)

/-- Source: DR 2/2018 [corpo] art. 39 n.ºs 1-2 (vigor 1900-01-01). Shelter stay: at most six months, extendable once
by an equal period on a reasoned opinion of the technical team. Maximum in months. -/
def shelterMaxMonths (extendedWithOpinion : Bool) : Nat :=
  6 + (if extendedWithOpinion then 6 else 0)

theorem vulnerable_cap (ext : Nat) (a b : Bool) : vulnerableMaxMonths ext a b ≤ 9 := by
  unfold vulnerableMaxMonths; split <;> omega

theorem vulnerable_emergency_exceeds_shelter_term :
    vulnerableMaxMonths 2 true true > shelterMaxMonths false ∧
    vulnerableMaxMonths 2 true true < shelterMaxMonths true := by decide

/-- Source: DR 2/2018 [corpo] art. 28 n.º 4 (vigor 2020-08-17). Immediate causes of termination of the
emergency-shelter stay: a) express wish, b) breach of the internal rules, c) end of the period or extension,
d) effective conditions for referral to a shelter or other adequate response. -/
def emergencyTerminates (expressWish ruleBreach periodEnded referralReady : Bool) : Bool :=
  expressWish || ruleBreach || periodEnded || referralReady

/-- Source: DR 2/2018 [corpo] art. 39 n.º 3 (vigor 1900-01-01). Immediate causes of termination of the shelter
stay: a) end of the period or extension, b) express wish, c) breach of the internal rules. -/
def shelterTerminates (periodEnded expressWish ruleBreach : Bool) : Bool :=
  periodEnded || expressWish || ruleBreach

/-- Source: DR 2/2018 [corpo] art. 34 n.º 3 (vigor 2020-08-17). Termination for breach of the internal rules
(art. 28 n.º 4 b)) requires an internal procedure by the responsável técnico/a: evidence recorded, hearing of the
person concerned, reasoned final decision, in that order. Phases are given as ordered step numbers. -/
def breachTerminationValid (byResponsavel : Bool) (evidence hearing decision : Option Nat)
    (decisionReasoned : Bool) : Bool :=
  match evidence, hearing, decision with
  | some e, some h, some d => byResponsavel && decisionReasoned && decide (e < h) && decide (h < d)
  | _, _, _ => false

/-- Termination for rule breach is effective only through the art. 34 n.º 3 procedure. -/
def emergencyTerminationEffective (expressWish periodEnded referralReady : Bool)
    (breach : Bool) (procedureValid : Bool) : Bool :=
  emergencyTerminates expressWish (breach && procedureValid) periodEnded referralReady

theorem no_hearing_no_breach_termination (e d : Option Nat) (b : Bool) :
    breachTerminationValid true e none d b = false := by
  cases e <;> cases d <;> rfl

/-! ## Arts. 32, 33, 34, 43 — capacity and staff -/

/-- Source: DR 2/2018 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Emergency-shelter capacity: at most 15 users,
victims and children included. -/
def emergencyCapacityOk (victims children : Nat) : Bool := decide (victims + children ≤ 15)

/-- Source: DR 2/2018 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Shelter capacity: at most 30 users, victims and
children included. -/
def shelterCapacityOk (victims children : Nat) : Bool := decide (victims + children ≤ 30)

/-- Source: DR 2/2018 [corpo] art. 33 n.ºs 1, 3, 4 (vigor 1900-01-01). Emergency-shelter staff: at least one
técnico/a with the n.º 2 qualifications, at least three ajudantes de ação direta (capacity 15, the maximum), one of
them on night duty for 24-hour cover. -/
def emergencyStaffOk (tecnicosQualified ajudantes nightAjudantes : Nat) : Bool :=
  decide (1 ≤ tecnicosQualified) && decide (3 ≤ ajudantes) && decide (1 ≤ nightAjudantes) &&
  decide (nightAjudantes ≤ ajudantes)

/-- Source: DR 2/2018 [corpo] art. 34 n.º 1 (vigor 2020-08-17). The responsável técnico/a (degree required) is
contactable 24 hours a day or, when impossible, a técnico/a designated for the purpose is. -/
def responsavelCoverOk (hasDegree contactable24h substituteDesignated : Bool) : Bool :=
  hasDegree && (contactable24h || substituteDesignated)

/-- In a compliant shelter at full capacity there is at least one ajudante per 5 users. -/
theorem staff_ratio (v c t a n : Nat) (hc : emergencyCapacityOk v c = true)
    (hs : emergencyStaffOk t a n = true) : v + c ≤ 5 * a := by
  simp [emergencyCapacityOk, emergencyStaffOk] at hc hs
  omega

/-! ## Arts. 35, 48 — internal rules -/

/-- Source: DR 2/2018 [corpo] art. 35 n.ºs 2-3 (vigor 1900-01-01). Emergency shelter internal rules: posted, made
known at admission or upon emotional stabilisation, acceptance signed, changes communicated. -/
def emergencyRulesOk (posted knownAtAdmission knownAtStabilisation acceptanceSigned
    changesCommunicated : Bool) : Bool :=
  posted && (knownAtAdmission || knownAtStabilisation) && acceptanceSigned && changesCommunicated

/-- Source: DR 2/2018 [corpo] art. 48 n.ºs 2-3 (vigor 1900-01-01). Shelter internal rules: posted, made known at
admission (no stabilisation alternative), acceptance signed, changes communicated. -/
def shelterRulesOk (posted knownAtAdmission acceptanceSigned changesCommunicated : Bool) : Bool :=
  posted && knownAtAdmission && acceptanceSigned && changesCommunicated

theorem shelter_rules_stricter (p a s c : Bool) :
    shelterRulesOk p a s c = true → emergencyRulesOk p a false s c = true := by
  cases p <;> cases a <;> cases s <;> cases c <;> decide

/-! ## Art. 54 — adaptation -/

/-- Source: DR 2/2018 [corpo] art. 54 (vigor 1900-01-01). Structures operating at entry into force must adapt
within 12 months from entry into force, unless a portaria sets a different period (in months). -/
def adaptationDeadline (portariaMonths : Option Nat) : Date :=
  addMonths entryIntoForce (portariaMonths.getD 12)

def adaptedInTime (portariaMonths : Option Nat) (d : Date) : Bool :=
  decide (d ≤ adaptationDeadline portariaMonths)

theorem adaptation_default : adaptationDeadline none = ⟨2019, 1, 25⟩ := by decide +kernel

end Law.Acts.DR_2_2018.P007
