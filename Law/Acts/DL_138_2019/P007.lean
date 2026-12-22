import Law.Common
import Law.Armas.Lei5_2006

/-!
# DL 138/2019 (regime das carreiras especiais da Polícia Judiciária) — batch 007

## Articles formalized (all 22; nothing is triaged)
13, 28, 44, 46, 48, 49, 50, 56, 59, 65, 70, 72, 73, 76, 77, 82, 86, 91, 94, 96, 99, 104.

Outside the batch, read from the DB and defined locally: art. 106 (entry into force on 2020-01-01),
used as the start of the periods of arts. 76 n.º 2, 94 n.º 1, 96 n.º 5 and 104 n.º 1. The weapon
classes are `Law.Armas.WClass` (Lei 5/2006 art. 3; its n.os 3 to 7 are classes B, B1, C, D and E, as
art. 13 n.º 3 says).

## Modelling choices and readings
* Periods in "dias" are calendar days (`Date.addDays`), the period ending on the day `start + n`.
  Working days (art. 56 n.º 6) are an input count. Years and months of service are input counts.
* art. 13 n.º 4: "a cada cinco anos" is read as: the right lasts while the last medical certificate
  was presented less than 60 months ago. n.º 1/3 require "em efetividade de serviço e habilitados".
* art. 44 n.º 2 a): "ter até 30 anos de idade" is read as completed years ≤ 30 at the opening of the
  procedure (likewise 35 under n.º 3). Judgment items (robustez física, perfil psicológico...) are
  Bool inputs.
* art. 46: general careers follow the LTFP (not encoded: `experimentalMonths` returns `none`). A
  reduction by despacho is clamped to [minimum, default]. "Sanção de multa ou de pena mais grave" is
  a Bool input, the disciplinary scale being in another diploma.
* arts. 48–50: "avaliação ... com o mínimo de Relevante" uses the four mentions of art. 76 n.º 3.
  Ranking: higher classification first, ties by greater seniority.
* art. 56 n.º 5: a request entered after 31 July still exists (it lapses only under n.º 4), so it
  counts for the next year's ordinary movement (`art56_late_request_next_year`).
* art. 59 n.º 2 / art. 73: islands of the same autonomous region are one `Region`; art. 73 n.º 1
  "mais de 100 km" is read as governing both the continent case and the between-islands case.
* art. 70 n.º 3: the points for the other two careers come from SIADAP (Lei 66-B/2007), not restated
  here: they are an input. "do Lei n.º 66-B/2007" is a gender slip (note, no effect).
* art. 72 n.º 1: the pay is the first position of the next category (an input amount, annex III not
  encoded). The text gives no guarantee if that is below the worker's current pay; whether that can
  happen depends on annex III, which is not checked here.
* art. 94 n.º 2 sets no deadline and no academic requirement for "especialista adjunto"; n.º 3 says
  "ao abrigo do disposto no número anterior" where n.os 1 and 2 are meant. Harmless: art. 97 n.º 1
  (read in the DB) keeps all four careers as subsisting careers anyway.
* art. 99 n.º 2: "70 % dos módulos de progressão" is read as: the time served from 2009 to 2019
  counts at 70 % (floored to whole months), once only. n.º 1 quotas are read as separate caps of
  25 % and 5 % of the evaluated workers, compared exactly (no rounding rule in the text).

## Findings
* `art46_art91_justified_withdrawal`: depends on the reading. Art. 46 n.º 7 makes only the
  «desistência injustificada durante o período experimental» pay for the training. Art. 91 makes a
  worker of the special careers of the PJ «que se desvincule, nos primeiros cinco anos após a
  nomeação» restore «a totalidade dos montantes despendidos pela PJ na sua formação». The
  experimental period (at most 12 months) always falls inside the five years. If art. 91 also
  covers it, a justified withdrawal is free under art. 46 n.º 7, read a contrario, and fully
  chargeable under art. 91. If art. 46 n.º 7 is the special rule of the experimental period and
  art. 91 governs only the time after it, there is no conflict; art. 46 n.º 3 supports this, since
  it ties to the five years those who «concluam com sucesso o período experimental». Note also
  that art. 46 n.º 3 counts the five years from the «aceitação da nomeação» and art. 91 from the
  «nomeação».

## Left out
art. 13 n.º 5–6 (director's competences, reference to DL 457/99), art. 65 n.os 4–9 (pay and
allowances by despacho, tax exemption by reference to the EBF, accreditation as attaché), art. 76
n.º 1 and art. 77 n.º 1 (principles), art. 86 n.º 1 (judgment-based referral, an input), art. 48
n.º 1 (procedure by portaria).
-/

namespace Law.Acts.DL_138_2019.P007

open Law
open Law.Armas (WClass)

/-- Source: DL 138/2019 [decreto] art. 106 (vigor 1900-01-01). "entra em vigor em 1 de janeiro de
2020". -/
def entryIntoForce : Date := ⟨2020, 1, 1⟩

/-! ## Common: careers, mentions -/

/-- The PJ careers: the three special careers and the general careers. -/
inductive Career | investigacao | especialista | seguranca | geral
  deriving DecidableEq, Repr

def Career.special : Career → Bool
  | .geral => false
  | _ => true

/-- Source: DL 138/2019 [decreto] art. 76 n.º 3 (vigor 1900-01-01). The final mention is one of
«Excelente», «Relevante», «Adequado», «Inadequado»; `rank` orders them. -/
inductive Mention | inadequado | adequado | relevante | excelente
  deriving DecidableEq, Repr

def Mention.rank : Mention → Nat
  | .inadequado => 0 | .adequado => 1 | .relevante => 2 | .excelente => 3

def Mention.atLeastRelevante (m : Mention) : Bool := m.rank ≥ 2

/-! ## Art. 13 — weapons -/

inductive Staff | policeAuthority | investigator | forensicSpecialist | security | other
  deriving DecidableEq, Repr

/-- The persons listed in art. 13 n.º 1. -/
def Staff.n1 : Staff → Bool
  | .other => false
  | _ => true

/-- Source: DL 138/2019 [decreto] art. 13 n.º 1-2 (vigor 1900-01-01). Use of PJ-issued weapons:
n.º 1 persons in service and qualified, without licence; other staff in service only after
qualification and a reasoned despacho of the director nacional. -/
def mayUsePJWeapons (s : Staff) (inService qualified despacho : Bool) : Bool :=
  inService && qualified && (s.n1 || despacho)

def activeClasses : List WClass := [.B, .B1, .C, .D, .E]
def retiredClasses : List WClass := [.B, .B1]

/-- Source: DL 138/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Own weapons of classes B, B1, C,
D, E without a licence (the professional card counts as licence); `manifest` is still due for
weapons they own. -/
def activeCarry (s : Staff) (inService qualified : Bool) (c : WClass) : Bool :=
  s.n1 && inService && qualified && decide (c ∈ activeClasses)

/-- Source: DL 138/2019 [decreto] art. 13 n.º 4 (vigor 1900-01-01). After disponibilidade,
aposentação or reforma not caused by a disciplinary sanction: classes B and B1 only, with a medical
certificate (fitness and psychic faculties) presented to the director nacional da PSP every five
years. -/
def retiredCarry (s : Staff) (bySanction : Bool) (certFitAndPsychic : Bool) (monthsSinceCert : Nat)
    (c : WClass) : Bool :=
  s.n1 && !bySanction && certFitAndPsychic && monthsSinceCert < 60 && decide (c ∈ retiredClasses)

/-- The retired right is a strict subset of the active one: never C, D or E, and nothing for "other"
staff. -/
theorem art13_retired_subset (s : Staff) (b f : Bool) (m : Nat) (c : WClass) :
    retiredCarry s b f m c = true → activeCarry s true true c = true := by
  cases s <;> cases c <;> simp [retiredCarry, activeCarry, Staff.n1, retiredClasses, activeClasses]

theorem art13_retired_no_C (s : Staff) (b f : Bool) (m : Nat) :
    retiredCarry s b f m .C = false ∧ retiredCarry s b f m .D = false ∧
    retiredCarry s b f m .E = false := by
  simp [retiredCarry, retiredClasses]

/-! ## Art. 28 — residence -/

/-- Source: DL 138/2019 [decreto] art. 28 n.º 2-3 (vigor 1900-01-01). Residence within 50 km of the
place of work, or farther if authorized by the director nacional, when circumstances justify it,
availability is unaffected and the place is served by regular public transport; the professional
register must be kept up to date. -/
def residenceOk (distKm : Nat)
    (registerUpdated authorized justified availabilityUnaffected publicTransport : Bool) :
    Bool :=
  registerUpdated &&
  (distKm ≤ 50 || (authorized && justified && availabilityUnaffected && publicTransport))

/-! ## Art. 44 — recruitment requirements -/

structure Candidate where
  career : Career
  nationality : Bool        -- a) (or dispensed)
  qualifications : Bool     -- b)
  noCriminalRecord : Bool   -- c)
  fitness : Bool            -- d) robustez física e perfil psicológico
  notBarred : Bool          -- e)
  vaccinations : Bool       -- f)
  age : Nat                 -- completed years at the opening of the procedure
  permanentPublicBond : Bool -- n.º 3
  objector : Bool           -- n.º 2 b)

/-- Source: DL 138/2019 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Age limit: 30, or 35 for workers
already with a permanent public employment bond. -/
def ageLimit (c : Candidate) : Nat := if c.permanentPublicBond then 35 else 30

/-- Source: DL 138/2019 [decreto] art. 44 n.º 1-3 (vigor 1900-01-01). General requirements for every
PJ career; for investigação criminal and segurança also the age limit and not being a conscientious
objector. -/
def recruitable (c : Candidate) : Bool :=
  c.nationality && c.qualifications && c.noCriminalRecord && c.fitness && c.notBarred &&
  c.vaccinations &&
  (if c.career = .investigacao || c.career = .seguranca
    then c.age ≤ ageLimit c && !c.objector else true)

/-- Source: DL 138/2019 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Appointment in a special career
also needs a light-vehicle driving licence and approval in the IPJCC course. -/
def appointable (c : Candidate) (drivingLicence course : Bool) : Bool :=
  recruitable c && (!c.career.special || (drivingLicence && course))

/-- The age limit does not apply to especialista de polícia científica (n.º 2 covers only two
careers). -/
theorem art44_no_age_limit_especialista (c : Candidate) (h : c.career = .especialista) :
    recruitable c = (c.nationality && c.qualifications && c.noCriminalRecord && c.fitness &&
      c.notBarred && c.vaccinations) := by
  simp [recruitable, h]

/-! ## Art. 46 — experimental period -/

/-- Source: DL 138/2019 [decreto] art. 46 n.º 4-5 (vigor 1900-01-01). Duration in months: 12
(investigação criminal) or 9 (other special careers), reducible by despacho down to 9 and 6; general
careers follow the LTFP (`none`). -/
def experimentalMonths (c : Career) (reducedTo : Option Nat) : Option Nat :=
  let dflt := if c = .investigacao then 12 else 9
  let lo := if c = .investigacao then 9 else 6
  if c = .geral then none
  else match reducedTo with
    | none => some dflt
    | some m => some (max lo (min m dflt))

theorem art46_bounds (c : Career) (r : Option Nat) (m : Nat) (h : experimentalMonths c r = some m) :
    6 ≤ m ∧ m ≤ 12 := by
  unfold experimentalMonths at h
  cases c <;> cases r <;> simp at h <;> omega

/-- Source: DL 138/2019 [decreto] art. 46 n.º 2, 6 (vigor 1900-01-01). Success needs a positive
evaluation under the director's regulation and no disciplinary sanction of multa or worse. -/
def experimentalSuccess (evaluationPositive multaOrWorse : Bool) : Bool :=
  evaluationPositive && !multaOrWorse

/-- Source: DL 138/2019 [decreto] art. 46 n.º 3 (vigor 1900-01-01). After success, commitment to
stay five years (60 months) from acceptance of the appointment; `true` if leaving now breaches
it. -/
def breachesStay (success : Bool) (monthsSinceAcceptance : Nat) : Bool :=
  success && monthsSinceAcceptance < 60

/-- Source: DL 138/2019 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Training costs owed on
unjustified withdrawal during the experimental period. -/
def owes46 (withdrewDuringPeriod justified : Bool) (cost : Cents) : Cents :=
  if withdrewDuringPeriod && !justified then cost else 0

/-! ## Arts. 48–50 — promotions -/

structure PromoCandidate where
  yearsInCategory : Nat
  mention : Mention
  courseApproved : Bool
  classification : Nat
  seniorityDays : Nat

/-- Source: DL 138/2019 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Coordenador superior:
coordenadores with at least five years in the category and at least «Relevante». -/
def elig48 (p : PromoCandidate) : Bool := p.yearsInCategory ≥ 5 && p.mention.atLeastRelevante

/-- Source: DL 138/2019 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Jury of at least three members
including a professor (auxiliar, associado or catedrático) of law, forensic sciences or criminal
investigation. -/
def jury48Ok (members : Nat) (hasProfessorInArea : Bool) : Bool := members ≥ 3 && hasProfessorInArea

/-- Source: DL 138/2019 [decreto] art. 49 (vigor 1900-01-01). Coordenador: inspetores-chefes with at
least four years, at least «Relevante» and approval in the IPJCC course. -/
def elig49 (p : PromoCandidate) : Bool :=
  p.yearsInCategory ≥ 4 && p.mention.atLeastRelevante && p.courseApproved

/-- Source: DL 138/2019 [decreto] art. 50 (vigor 1900-01-01). Inspetor-chefe: inspetores with at
least seven years, at least «Relevante» and approval in the IPJCC course. -/
def elig50 (p : PromoCandidate) : Bool :=
  p.yearsInCategory ≥ 7 && p.mention.atLeastRelevante && p.courseApproved

/-- Source: DL 138/2019 [decreto] art. 49 (vigor 1900-01-01). Order of promotion (also art. 50): by
classification, ties by seniority. -/
def ranksBefore (a b : PromoCandidate) : Bool :=
  a.classification > b.classification ||
  (a.classification == b.classification && a.seniorityDays > b.seniorityDays)

theorem ranksBefore_asymm (a b : PromoCandidate) :
    ¬ (ranksBefore a b = true ∧ ranksBefore b a = true) := by
  simp [ranksBefore]; omega

/-- From inspetor, the minimum time in categories before coordenador superior is 7 + 4 + 5 = 16
years. -/
theorem promotion_min_years (p q r : PromoCandidate) (h50 : elig50 p = true) (h49 : elig49 q = true)
    (h48 : elig48 r = true) : p.yearsInCategory + q.yearsInCategory + r.yearsInCategory ≥ 16 := by
  simp [elig50, elig49, elig48] at h50 h49 h48; omega

/-! ## Art. 56 — placement by movement -/

/-- Source: DL 138/2019 [decreto] art. 56 n.º 2, 5 (vigor 1900-01-01). The ordinary movement of year
`y` (held in September) considers requests entered by 31 July of `y`. -/
def countsForOrdinary (y : Nat) (filed : Date) : Prop := filed.key ≤ (Date.mk y 7 31).key

instance (y : Nat) (f : Date) : Decidable (countsForOrdinary y f) := by
  unfold countsForOrdinary; infer_instance

/-- A request entered in August or later misses that year's movement but counts for the next one. -/
theorem art56_late_request_next_year (f : Date) (hm : 8 ≤ f.m) (hd : f.d ≤ 31) (hm2 : f.m ≤ 12) :
    ¬ countsForOrdinary f.y f ∧ countsForOrdinary (f.y + 1) f := by
  simp only [countsForOrdinary, Date.key]; constructor <;> omega

/-- Source: DL 138/2019 [decreto] art. 56 n.º 3 (vigor 1900-01-01). Extraordinary movements only for
a first placement after the experimental period or for preponderant HR reasons, announced at least
30 days before. -/
def extraordinaryOk (firstPlacementAfterExperimental preponderantReasons : Bool)
    (announced movement : Date) :
    Bool :=
  (firstPlacementAfterExperimental || preponderantReasons) &&
  decide (announced.addDays 30 ≤ movement)

/-- Source: DL 138/2019 [decreto] art. 56 n.º 4 (vigor 1900-01-01). A request lapses with a later
request or once the movement is effected. -/
def requestLive (laterRequest movementEffected : Bool) : Bool := !laterRequest && !movementEffected

/-- Source: DL 138/2019 [decreto] art. 56 n.º 6 (vigor 1900-01-01). Withdrawal allowed up to the 5th
working day before the end of the period: `workingDaysBefore` is how many working days remain to
that end. -/
def withdrawalOk (workingDaysBefore : Nat) : Bool := workingDaysBefore ≥ 5

/-! ## Art. 59 — internal service commission -/

/-- Islands of the same autonomous region are the same region. -/
inductive Region | continente | acores | madeira
  deriving DecidableEq, Repr

/-- Source: DL 138/2019 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Three years within the continent
or the same autonomous region, two years otherwise. -/
def commissionYears (src dst : Region) : Nat := if src = dst then 3 else 2

/-- Source: DL 138/2019 [decreto] art. 59 n.º 3-4 (vigor 1900-01-01). The commission ends at its
term, by decision of the director nacional (imperative service reasons or weighty grounds of the
worker), or on appointment to a new category or function. -/
def commissionEnds (yearsElapsed : Nat) (src dst : Region)
    (directorDecision groundsShown newCategory : Bool) :
    Bool :=
  yearsElapsed ≥ commissionYears src dst || (directorDecision && groundsShown) || newCategory

/-! ## Art. 65 — liaison officers -/

/-- Source: DL 138/2019 [decreto] art. 65 n.º 1-3 (vigor 1900-01-01). Chosen from investigação
criminal; commission of three years renewable once; a new commission only after five years. -/
def liaisonAppointmentOk (c : Career) (yearsSincePreviousEnded : Option Nat) : Bool :=
  c = .investigacao && (match yearsSincePreviousEnded with | none => true | some y => y ≥ 5)

/-- Source: DL 138/2019 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Total years for a number of
renewals; only zero or one renewal is allowed. -/
def liaisonYears (renewals : Nat) : Option Nat :=
  if renewals ≤ 1 then some (3 * (renewals + 1)) else none

theorem liaison_max_six (r y : Nat) (h : liaisonYears r = some y) : y ≤ 6 := by
  unfold liaisonYears at h; split at h <;> simp at h; omega

/-! ## Art. 70 — change of pay position -/

/-- Source: DL 138/2019 [decreto] art. 70 n.º 2 (vigor 1900-01-01). Points per mention (investigação
criminal). -/
def points70 : Mention → Int
  | .excelente => 6 | .relevante => 4 | .adequado => 2 | .inadequado => -2

def icPoints (ms : List Mention) : Int := (ms.map points70).foldl (· + ·) 0

/-- Source: DL 138/2019 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Mandatory change for
investigação criminal: at least 12 points in the current position (art. 75 of Lei 66-B/2007 not
applicable). -/
def icMandatoryChange (ms : List Mention) : Bool := icPoints ms ≥ 12

/-- Source: DL 138/2019 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Especialista de polícia
científica and segurança: at least 10 points, scored under SIADAP (input). -/
def otherMandatoryChange (siadapPoints : Int) : Bool := siadapPoints ≥ 10

/-- Source: DL 138/2019 [decreto] art. 70 n.º 4 (vigor 1900-01-01). The change takes effect on 1
January of its year, unless it results from entry, promotion or transition to the new careers (then
on its own date). -/
def changeEffect (actual : Date) (fromEntryPromotionTransition : Bool) : Date :=
  if fromEntryPromotionTransition then actual else ⟨actual.y, 1, 1⟩

theorem art70_two_excelente : icMandatoryChange [.excelente, .excelente] = true := by decide +kernel
theorem art70_three_relevante : icMandatoryChange [.relevante, .relevante, .relevante] = true := by
  decide +kernel
/-- With only «Adequado», six evaluations are needed (and five are not enough). -/
theorem art70_adequado_only :
    icMandatoryChange (List.replicate 5 .adequado) = false ∧
    icMandatoryChange (List.replicate 6 .adequado) = true := by decide +kernel
/-- One «Inadequado» cancels an «Adequado»: three Relevantes plus one Inadequado fall short. -/
theorem art70_inadequado_costs :
    icMandatoryChange [.relevante, .relevante, .relevante, .inadequado] = false := by decide +kernel

/-! ## Art. 72 — acting in a higher category -/

inductive Rank | inspetor | inspetorChefe | coordenador | coordenadorSuperior
  deriving DecidableEq, Repr

/-- Source: DL 138/2019 [decreto] art. 72 n.º 1 (vigor 1900-01-01). An inspetor-chefe coordinating a
section, or an inspetor heading a brigade (art. 18 n.º 10 DL 137/2019), is paid the first position
of the next category. -/
def actingPay (r : Rank) (actingAsHead : Bool) (current firstPosNext : Cents) : Cents :=
  if actingAsHead && (r = .inspetor || r = .inspetorChefe) then firstPosNext else current

/-- Source: DL 138/2019 [decreto] art. 72 n.º 3 (vigor 1900-01-01). No new designation for the same
functions within one year, unless by promotion to coordenador or inspetor-chefe. -/
def redesignationOk (monthsSinceEnd : Nat) (viaPromotion : Bool) : Bool :=
  monthsSinceEnd ≥ 12 || viaPromotion

/-! ## Art. 73 — mobility compensation -/

structure Place where
  region : Region
  island : Nat := 0

structure Move where
  src : Place
  dst : Place
  commissionMonths : Nat
  employerInitiative : Bool
  distanceKm : Nat
  distFromResidenceKm : Nat
  residenceChanged : Bool

def Move.base (m : Move) : Bool := m.commissionMonths > 12 && m.employerInitiative

/-- Within the continent, or between (different) islands of the same autonomous region. -/
def Move.sameRegionScope (m : Move) : Bool :=
  m.src.region = m.dst.region && (m.src.region = .continente || m.src.island ≠ m.dst.island)

/-- Source: DL 138/2019 [decreto] art. 73 n.º 1-2 (vigor 1900-01-01). Same-region case: more than
100 km, or more than 50 km from the residence with an effective change of residence. -/
def Move.n12 (m : Move) : Bool :=
  m.base && m.sameRegionScope && (m.distanceKm > 100 || (m.distFromResidenceKm > 50 && m.residenceChanged))

/-- Source: DL 138/2019 [decreto] art. 73 n.º 3 (vigor 1900-01-01). Continent ↔ autonomous regions
or between regions. -/
def Move.n3 (m : Move) : Bool := m.base && m.src.region ≠ m.dst.region

/-- Source: DL 138/2019 [decreto] art. 73 n.º 1 a), 3 a) (vigor 1900-01-01). Installation
compensation: 10 × IAS across regions, 6 × IAS in the same-region case. -/
def installComp (m : Move) (ias : Cents) : Cents :=
  if m.n3 then 10 * ias else if m.n12 then 6 * ias else 0

/-- Source: DL 138/2019 [decreto] art. 73 n.º 1 b), 3 a) (vigor 1900-01-01). Family transport is
paid in every case; baggage (in dm³) only across regions, up to 4 m³. -/
def familyTransport (m : Move) : Bool := m.n3 || m.n12
def baggageCovered (m : Move) (dm3 : Nat) : Bool := m.n3 && dm3 ≤ 4000

/-- Source: DL 138/2019 [decreto] art. 73 n.º 5 (vigor 1900-01-01). Repayment if the placement ends
early on the worker's initiative. -/
def repay73 (paid : Cents) (endedEarlyOwnInitiative : Bool) : Cents :=
  if endedEarlyOwnInitiative then paid else 0

/-- Source: DL 138/2019 [decreto] art. 73 n.º 6 (vigor 1900-01-01). Fixation subsidy, base 350 € a
month, updated yearly by inflation (`inflation` in milli-percent), for continent-origin workers
serving in the regions. -/
def fixationBase : Cents := 35000
def fixationUpdate (prev : Cents) (inflation : Rate) : Cents := prev + prev * inflation / 100000
def fixationSubsidy (origin serving : Region) (current : Cents) : Cents :=
  if origin = .continente && serving ≠ .continente then current else 0

/-- Any move within one region (continent, or islands of the same autonomous region) gets at most 6
× IAS. -/
theorem art73_islands (m : Move) (ias : Cents) (hias : 0 ≤ ias) (h : m.src.region = m.dst.region) :
    installComp m ias ≤ 6 * ias := by
  unfold installComp Move.n3
  simp only [h, ne_eq, not_true_eq_false, decide_false, Bool.and_false, Bool.false_eq_true,
    if_false]
  split
  · exact Int.le_refl _
  · show (0 : Int) ≤ 6 * ias
    have : (0 : Int) ≤ ias := hias
    omega

/-- art. 73 n.º 1 asks for a commission "superior a um ano"; every commission under art. 59 n.º 2
lasts 2 or 3 years. -/
theorem art73_vs_art59 (a b : Region) : commissionYears a b * 12 > 12 := by
  unfold commissionYears; split <;> decide

/-! ## Arts. 76–77 — performance evaluation -/

/-- Source: DL 138/2019 [decreto] art. 76 n.º 2 (vigor 1900-01-01). The adapted system is approved
by portaria within 90 days of entry into force. -/
def portaria76Deadline : Date := entryIntoForce.addDays 90

theorem portaria76_deadline : portaria76Deadline = ⟨2020, 3, 31⟩ := by decide +kernel

/-- Source: DL 138/2019 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Extra holiday days earned by
evaluation: at most three working days. -/
def extraHolidayDays (granted : Nat) : Nat := min granted 3

/-! ## Art. 82 — disponibilidade -/

structure Art82 where
  age : Nat
  serviceYears : Nat
  inDirectorCommission : Bool
  requested : Bool
  despacho : Bool
  renounces : Bool

/-- Source: DL 138/2019 [decreto] art. 82 n.º 1-2 (vigor 1900-01-01). Investigação criminal workers
not in a leadership commission pass to disponibilidade automatically at 60 (unless they expressly
renounce, choosing retirement or staying active), or on request and despacho with 55 years of age
and 36 of service. -/
def toDisponibilidade (w : Art82) : Bool :=
  !w.inDirectorCommission &&
  ((w.age ≥ 60 && !w.renounces) || (w.age ≥ 55 && w.serviceYears ≥ 36 && w.requested && w.despacho))

/-- Before 60, both 55 years of age and 36 of service are needed. -/
theorem art82_early_needs_both (w : Art82) (h : w.age < 60) (hp : toDisponibilidade w = true) :
    w.age ≥ 55 ∧ w.serviceYears ≥ 36 := by
  simp [toDisponibilidade] at hp; omega

/-! ## Art. 86 — retirement for incapacity -/

/-- Source: DL 138/2019 [decreto] art. 86 n.º 2-3 (vigor 1900-01-01). After notification of the ADSE
board's opinion the worker has 30 days to request retirement or reply; failing a request, the worker
goes to the CGA board. -/
def requestDeadline86 (notified : Date) : Date := notified.addDays 30

def goesToCGA (notified today : Date) (requestedRetirement : Bool) : Bool :=
  !requestedRetirement && decide (requestDeadline86 notified < today)

/-- Source: DL 138/2019 [decreto] art. 86 n.º 4-5 (vigor 1900-01-01). Suspension pending decision
(by despacho on the director's proposal, when the incapacity justifies it) leaves pay unchanged. -/
def payDuringSuspension (normal : Cents) (_suspended : Bool) : Cents := normal

/-! ## Art. 91 — duty to stay -/

/-- Source: DL 138/2019 [decreto] art. 91 (vigor 1900-01-01). Leaving in the first five years (60
months) after appointment: full restitution of training costs. -/
def restore91 (monthsSinceAppointment : Nat) (leaves : Bool) (cost : Cents) : Cents :=
  if leaves && monthsSinceAppointment < 60 then cost else 0

/-- **Finding (depends on the reading).** A justified withdrawal at any point of the experimental
period owes nothing under art. 46 n.º 7 and the whole training cost under art. 91, if art. 91
covers that period. If art. 46 n.º 7 is the special rule, only the first holds. -/
theorem art46_art91_justified_withdrawal (c : Career) (r : Option Nat) (len t : Nat)
    (hlen : experimentalMonths c r = some len) (ht : t ≤ len) (cost : Cents) :
    owes46 true true cost = 0 ∧ restore91 t true cost = cost := by
  have := art46_bounds c r len hlen
  refine ⟨by simp [owes46], ?_⟩
  simp [restore91]; omega

/-! ## Art. 94 — transition to especialista de polícia científica -/

inductive OldCareer | superior | especialista | adjunto | auxiliar
  deriving DecidableEq, Repr

/-- Source: DL 138/2019 [decreto] art. 94 n.º 1-2 (vigor 1900-01-01). n.º 1: holders of the academic
requirement of art. 44 n.º 1 b) with one year in the functions of annex I quadro 2, declaring their
wish within 10 days of entry into force; n.º 2: especialistas adjuntos with one year in those
functions and criminalistics training. -/
def transits94 (c : OldCareer) (academic : Bool) (yearsInFunctions : Nat) (declaredOn : Option Date)
    (criminalisticsTraining : Bool) : Bool :=
  let timely := match declaredOn with
    | some d => decide (d ≤ entryIntoForce.addDays 10)
    | none => false
  (academic && yearsInFunctions ≥ 1 && timely) ||
  (c = .adjunto && yearsInFunctions ≥ 1 && criminalisticsTraining)

theorem art94_deadline : entryIntoForce.addDays 10 = ⟨2020, 1, 11⟩ := by decide +kernel

/-- An adjunto without the academic requirement and without a declaration can still transit under
n.º 2. -/
theorem art94_adjunto_route : transits94 .adjunto false 1 none true = true := by decide +kernel

/-! ## Art. 96 — repositioning -/

/-- Index of the first position with exactly the given amount. -/
def findPos : List Cents → Cents → Option Nat
  | [], _ => none
  | x :: xs, b => if x = b then some 0 else (findPos xs b).map (· + 1)

inductive Position | existing (i : Nat) | created (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 138/2019 [decreto] art. 96 n.º 1-2 (vigor 1900-01-01). Repositioning at the position
of identical amount in the annex III table, or at an automatically created position of identical
amount. -/
def reposition (table : List Cents) (base : Cents) : Position :=
  match findPos table base with
  | some i => .existing i
  | none => .created base

def Position.amount (table : List Cents) : Position → Cents
  | .existing i => table.getD i 0
  | .created a => a

theorem findPos_spec (t : List Cents) (b : Cents) (i : Nat)
    (h : findPos t b = some i) : t.getD i 0 = b := by
  induction t generalizing i with
  | nil => simp [findPos] at h
  | cons x xs ih =>
    unfold findPos at h
    split at h
    · simp at h; subst h; simp_all
    · cases hf : findPos xs b with
      | none => simp [hf] at h
      | some j => simp [hf] at h; subst h; simpa using ih j hf

/-- Repositioning never changes the base pay. -/
theorem reposition_keeps_pay (t : List Cents) (b : Cents) : (reposition t b).amount t = b := by
  unfold reposition
  split
  · rename_i i h; exact findPos_spec t b i h
  · rfl

/-- Source: DL 138/2019 [decreto] art. 96 n.º 3-6 (vigor 1900-01-01). Lists within 30 days of entry
into force; effects from entry into force, or from the suspension date for workers on unpaid
leave. -/
def lists96Deadline : Date := entryIntoForce.addDays 30
def transitionEffect (suspendedOn : Option Date) : Date := suspendedOn.getD entryIntoForce

theorem lists96_deadline : lists96Deadline = ⟨2020, 1, 31⟩ := by decide +kernel

/-! ## Art. 99 — transitional evaluation and progression -/

/-- Source: DL 138/2019 [decreto] art. 99 n.º 1 (vigor 1900-01-01). Transitional differentiation
quotas: «Relevante» at most 25 % and «Excelente» at most 5 % of the evaluated workers (rates in
milli-percent). -/
def quotaRelevante : Rate := 25000
def quotaExcelente : Rate := 5000
def quotasOk (evaluated relevantes excelentes : Nat) : Bool :=
  (relevantes : Int) * 100000 ≤ quotaRelevante * evaluated &&
  (excelentes : Int) * 100000 ≤ quotaExcelente * evaluated

/-- Source: DL 138/2019 [decreto] art. 99 n.º 2 (vigor 1900-01-01). Progression time 2009–2019
counted at 70 %, once: nothing once the mandatory repositioning has taken place. -/
def creditedMonths (servedMonths2009to2019 : Nat) (alreadyRepositioned : Bool) : Nat :=
  if alreadyRepositioned then 0 else servedMonths2009to2019 * 70 / 100

/-! ## Art. 104 — complementary regulation -/

/-- Source: DL 138/2019 [decreto] art. 104 n.º 1-2 (vigor 1900-01-01). Complementary legislation
within 180 days of entry into force; meanwhile the current regulation applies if it does not
contradict the decree-law. -/
def regulation104Deadline : Date := entryIntoForce.addDays 180
def oldRegulationApplies (newApproved contradicts : Bool) : Bool := !newApproved && !contradicts

theorem regulation104_deadline : regulation104Deadline = ⟨2020, 6, 29⟩ := by decide +kernel

end Law.Acts.DL_138_2019.P007
