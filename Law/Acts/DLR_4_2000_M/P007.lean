import Law.Common
import Law.Prazos.Counting

/-!
# DLR 4/2000/M (Madeira): school administration and management regime, selected articles

## Articles formalized
* 7 (conselho da comunidade educativa, composition): cap of 20, docentes at most 50 %, parents and non-teaching
  staff at least 10 % each, students at least 10 % and at least two, one representative per special modality,
  pre-school / 1.º ciclo representatives in mixed schools.
* 8 n.º 1 a) and n.º 3: president elected among the docente members; two-hour weekly lective reduction.
* 9 and 24: ordinary meeting period (quarter / month) and the triggers of an extraordinary meeting (one third of
  the members in office, etc.).
* 12, 25, 30: four-year mandates, substitution on loss of quality, filling of vacancies, cessation of the CCE
  mandate after two consecutive or three interpolated absences.
* 17: eligibility of candidates to president/director (quadro de nomeação definitiva, five years, qualification
  per n.º 4/7), vice-president and adjuntos (quadro da escola, three years), and the caps on parents/students in
  the electoral assembly.
* 18: first round (absolute majority of votes in the urns, turnout of at least 60 %), runoff between the two most
  voted lists within five working days, provisional commission of three docentes for one year.
* 19: homologation and posse within 30 days of the election; suspensive appeal within five working days.
* 20: four-year mandate of the executive; the three cessation grounds (disciplinary sanction; request with
  45 days' notice; unanimous CCE deliberation at the end of the school year); substitution rules.
* 22: conselho pedagógico of at most 20 members with the mandatory intermediate structures.
* 39, 41: eligibility of the coordenador de departamento and the delegado de disciplina (no delegate when the
  discipline has fewer than three teachers), four-year mandates.
* 58: ineligibility for 2 / 3 / 5 years after a multa / suspensão / inactividade, lifted by rehabilitation;
  students: two years.
* 60: regimento within the first 30 days of the mandate.
* 61: comissão executiva instaladora of three or five members (by number of students, via art. 14), at most two
  school years, member requisites, full lective dispensation.

## Modelling choices and readings
* Percentages are compared exactly in integers (`100 * x ≥ 10 * total`), no rounding.
* Day periods (19, 60) take the counting calendar as a parameter `c` (`fun _ => true` for calendar days); the
  statute does not say whether "30 dias" are calendar or working days. "Cinco dias úteis" (18 n.º 3, 19 n.º 2) use
  a working-day calendar parameter. Dates are day numbers (`Date.toDays`).
* 18 n.º 2: "votos entrados nas urnas" includes blank and null ballots; the majority is over them.
* 18 n.º 2: a list voted by a majority of the whole electorate fails when turnout is under 60 %
  (`electorate_majority_not_enough`); n.º 3 then sends it to the runoff.
* 18 n.º 3: a tie in the runoff is not resolved by the text (`runoff_tie_unresolved`); n.º 4 ("não seja possível
  realizar as operações conducentes à eleição") may cover it, so this is a note, not a finding.
* 14 (outside the batch, read from the DB): "com 1000 alunos ou com 800 alunos e ensino secundário" is read as
  "at least"; art. 14 n.º 3 leaves the larger executive to the school's option, while 61 n.º 1 ties the size of the
  installing commission to the number of students; we follow 61.
* 58 n.º 1: the end of the lockout is the anniversary of the end of the sanction (`Date` with the year shifted).
  Penalties heavier than inactividade are not given a period by the text and are not modelled.
* Judgment facts (motivos justificados, manifesta desadequação, competência pedagógica, "o justifique") are `Bool`.

## Notes (not findings)
* 7: with the cap of 20, the 10 % student floor is implied by the minimum of two (`students_floor_redundant`),
  consistent with n.º 5 a) naming "os dois representantes". No floor on docentes is set (a valid composition with
  none exists, `no_docente_floor`), although 8 n.º 1 a) needs a docente member to elect the president; art. 10
  makes docente representatives elected, so in practice there are some.
* 12 n.º 2 refers to substitution for absences "nos termos do n.º 4", which only covers elected members.
* 19: posse is given with the homologation within 30 days, yet the appeal against the homologation is suspensive;
  if posse waits for the appeal window, a late homologation pushes it past day 30 (`posse_after_appeal_late`).
* 39 n.º 2 / 41 n.º 4 apply the art. 20 n.º 2 grounds "mediante requerimento", although ground a) is a dispatch.
* 61 n.º 4 dispenses all members of the commission from lective work, while n.º 6 speaks of "os restantes
  membros" with a reduction per mapa I; who they are is unclear. Mapas I and II (amounts) are not in the DB text.

## Findings
None.

## Left out
Competences listed in 8 n.º 1 b)-n) and n.º 2 (organisational); the qualifications list of 17 n.º 7 is a `Bool`
input; the reduction and supplement tables (mapas I and II) of 61 n.º 5-6.
-/

namespace Law.Acts.DLR_4_2000_M.P007

open Law

/-! ## Article 7: conselho da comunidade educativa -/

/-- Composition of a conselho da comunidade educativa (counts of members). -/
structure CCEComposition where
  total : Nat
  docentes : Nat
  parents : Nat
  naoDocentes : Nat
  students : Nat
  /-- number of special modalities of school education running in the school -/
  modalities : Nat
  /-- representatives designated by the special-modality structures -/
  modalityReps : Nat
  /-- pre-school or 1.º ciclo runs together with other cycles of ensino básico -/
  mixedPre1Ciclo : Bool
  /-- the docente representatives include educadores de infância and 1.º ciclo teachers -/
  hasPre1CicloReps : Bool
  deriving Repr

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). At most 20 members. -/
def cceCapOk (k : CCEComposition) : Bool := k.total ≤ 20

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 2 (vigor 1900-01-01). Docentes at most 50 %; pre-school/1.º ciclo
representatives where those levels run with other cycles. -/
def cceDocentesOk (k : CCEComposition) : Bool :=
  100 * k.docentes ≤ 50 * k.total && (!k.mixedPre1Ciclo || k.hasPre1CicloReps)

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 3 (vigor 1900-01-01). One representative per special modality. -/
def cceModalitiesOk (k : CCEComposition) : Bool := k.modalityReps == k.modalities

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 4 (vigor 1900-01-01). Parents and non-teaching staff each at least
10 % of the members. -/
def cceParentsStaffOk (k : CCEComposition) : Bool :=
  100 * k.parents ≥ 10 * k.total && 100 * k.naoDocentes ≥ 10 * k.total

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 5 (vigor 1900-01-01). Students at least 10 % and at least two. -/
def cceStudentsOk (k : CCEComposition) : Bool :=
  100 * k.students ≥ 10 * k.total && k.students ≥ 2

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 5 a) b) (vigor 1900-01-01). Who designates the student
representatives: the students' association if fully working, else election in the conselho de delegados. -/
inductive StudentDesignation | associacao | conselhoDelegados
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 7 n.º 5 a) b) (vigor 1900-01-01). -/
def studentDesignation (associationFullyWorking : Bool) : StudentDesignation :=
  if associationFullyWorking then .associacao else .conselhoDelegados

/-- Source: DLR 4/2000/M [decreto] art. 7 (vigor 1900-01-01). All composition rules together; the members
(the parts listed) must fit into the total. -/
def cceValid (k : CCEComposition) : Bool :=
  cceCapOk k && cceDocentesOk k && cceModalitiesOk k && cceParentsStaffOk k && cceStudentsOk k &&
  k.docentes + k.parents + k.naoDocentes + k.students + k.modalityReps ≤ k.total

/-- Under the cap of 20, the 10 % student floor adds nothing to the minimum of two. -/
theorem students_floor_redundant (k : CCEComposition) (h : k.total ≤ 20) :
    cceStudentsOk k = decide (k.students ≥ 2) := by
  unfold cceStudentsOk
  by_cases hs : k.students ≥ 2
  · have : 100 * k.students ≥ 10 * k.total := by omega
    simp [hs, this]
  · simp [hs]

/-- In a valid council the docentes are at most 10. -/
theorem docentes_le_10 (k : CCEComposition) (h : cceValid k = true) : k.docentes ≤ 10 := by
  simp [cceValid, cceCapOk, cceDocentesOk] at h
  omega

/-- Article 7 sets no floor for docentes: a valid council with none exists. -/
theorem no_docente_floor :
    cceValid ⟨10, 0, 2, 2, 2, 0, 0, false, false⟩ = true := by decide

/-! ## Article 8: president of the CCE -/

/-- Source: DLR 4/2000/M [decreto] art. 8 n.º 1 a) (vigor 1900-01-01). The president is elected from the docente
members of the council. -/
def ccePresidentEligible (isMember isDocente : Bool) : Bool := isMember && isDocente

/-- Source: DLR 4/2000/M [decreto] art. 8 n.º 3 (vigor 1900-01-01). Weekly lective hours of a teacher, reduced by
two when president of the CCE. -/
def lectiveHoursCCE (base : Nat) (isPresident : Bool) : Nat :=
  if isPresident then base - 2 else base

/-- Article 8 n.º 1 a) cannot be met in a council without docentes. -/
theorem no_president_without_docentes (isMember : Bool) :
    ccePresidentEligible isMember false = false := by cases isMember <;> rfl

/-! ## Articles 9 and 24: meetings -/

inductive Council | cce | pedagogico
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 9 (vigor 1900-01-01). CCE: one ordinary meeting per quarter (3 months).
Source: DLR 4/2000/M [decreto] art. 24 (vigor 1900-01-01). Conselho pedagógico: one per month. -/
def ordinaryPeriodMonths : Council → Nat
  | .cce => 3
  | .pedagogico => 1

/-- Ordinary meetings required over a span of whole months. -/
def ordinaryMeetingsRequired (c : Council) (months : Nat) : Nat := months / ordinaryPeriodMonths c

/-- Who asks for an extraordinary meeting. -/
inductive Trigger
  | presidentInitiative
  /-- request of `requesters` members out of `inOffice` members in office -/
  | membersRequest (requesters inOffice : Nat)
  | executiveRequest
  /-- request for an opinion by the CCE or the conselho executivo, and whether it "o justifique" -/
  | opinionRequest (justifies : Bool)
  deriving Repr

/-- Source: DLR 4/2000/M [decreto] art. 9 (vigor 1900-01-01). CCE: president's initiative, one third of the
members in office, or request of the conselho executivo.
Source: DLR 4/2000/M [decreto] art. 24 (vigor 1900-01-01). Conselho pedagógico: president's initiative, one third
of the members in office, or an opinion request of the CCE or the executive that justifies it. -/
def extraordinaryDue : Council → Trigger → Bool
  | _, .presidentInitiative => true
  | _, .membersRequest r n => 3 * r ≥ n && r ≤ n && 0 < r
  | .cce, .executiveRequest => true
  | .pedagogico, .executiveRequest => false
  | .pedagogico, .opinionRequest j => j
  | .cce, .opinionRequest _ => false

/-- One third is enough: in a council of 20 in office, 7 members can force a meeting, 6 cannot. -/
theorem third_of_20 :
    extraordinaryDue .cce (.membersRequest 7 20) = true ∧
    extraordinaryDue .cce (.membersRequest 6 20) = false := by decide

/-! ## Articles 12, 25, 30, 20, 39, 41: mandates -/

inductive Organ | cce | executivo | pedagogico | administrativo | coordenadorDepartamento | delegadoDisciplina
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 12 n.º 1 (vigor 1900-01-01). CCE: four years.
Source: DLR 4/2000/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Executive / director and adjuntos: four years.
Source: DLR 4/2000/M [decreto] art. 25 n.º 1 (vigor 1900-01-01). Conselho pedagógico: four years.
Source: DLR 4/2000/M [decreto] art. 30 n.º 1 (vigor 1900-01-01). Conselho administrativo: four years.
Source: DLR 4/2000/M [decreto] art. 39 n.º 2 (vigor 1900-01-01). Coordenador de departamento: four years.
Source: DLR 4/2000/M [decreto] art. 41 n.º 4 (vigor 1900-01-01). Delegado de disciplina: four years. -/
def mandateYears : Organ → Nat
  | _ => 4

/-- Natural end of a mandate started on `start`. -/
def mandateEnd (o : Organ) (start : Date) : Date := { start with y := start.y + mandateYears o }

/-- Number of absences in an attendance record (`true` = absent). -/
def absences (r : List Bool) : Nat := r.countP id

/-- Whether the record has two consecutive absences. -/
def twoConsecutive : List Bool → Bool
  | a :: b :: t => (a && b) || twoConsecutive (b :: t)
  | _ => false

/-- Source: DLR 4/2000/M [decreto] art. 12 n.º 4 (vigor 1900-01-01). An elected CCE member's mandate ceases after
absences at two consecutive or three interpolated meetings (any three absences: if two are consecutive the first
limb already applies). Designated members are not covered. -/
def cceMandateCeasesByAbsence (elected : Bool) (record : List Bool) : Bool :=
  elected && (twoConsecutive record || absences record ≥ 3)

/-- Source: DLR 4/2000/M [decreto] art. 12 n.º 2 (vigor 1900-01-01). Substitution of a CCE member: absences under
n.º 4 or loss of the quality that grounded the election or designation.
Source: DLR 4/2000/M [decreto] art. 25 n.º 2 (vigor 1900-01-01). Conselho pedagógico: loss of quality.
Source: DLR 4/2000/M [decreto] art. 30 n.º 2 (vigor 1900-01-01). Conselho administrativo: loss of quality. -/
def substituted (o : Organ) (elected lostQuality : Bool) (record : List Bool) : Bool :=
  lostQuality || (o == .cce && cceMandateCeasesByAbsence elected record)

/-- How a vacancy is filled. -/
inductive Filling
  | nextSubstituteOnList
  | firstNonElectedCandidate
  | designationByEntity
  | indicationByStructure
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 12 n.º 3 (vigor 1900-01-01). CCE: elected members by the next substitute
on the list; members of art. 10 n.os 2-4 by designation of the competent entities.
Source: DLR 4/2000/M [decreto] art. 25 n.º 3 (vigor 1900-01-01). Conselho pedagógico: elected members by the first
non-elected candidate; designated members by indication of the structure. -/
def vacancyFilling (o : Organ) (elected : Bool) : Filling :=
  match o, elected with
  | .cce, true => .nextSubstituteOnList
  | .cce, false => .designationByEntity
  | .pedagogico, true => .firstNonElectedCandidate
  | .pedagogico, false => .indicationByStructure
  | _, _ => .none

/-- A designated CCE member never loses the mandate for absences, however many. -/
theorem designated_never_ceases (r : List Bool) : cceMandateCeasesByAbsence false r = false := rfl

/-- Three interpolated absences end the mandate; two interpolated ones do not. -/
theorem absences_examples :
    cceMandateCeasesByAbsence true [true, false, true, false, true] = true ∧
    cceMandateCeasesByAbsence true [true, false, true, false, false] = false ∧
    cceMandateCeasesByAbsence true [false, true, true] = true := by decide

/-! ## Article 17: recruitment of the executive -/

/-- Kind of link of a docente to the school. -/
inductive Vinculo | quadroNomeacaoDefinitiva | quadroOutro | foraDoQuadro
  deriving DecidableEq, Repr

structure Candidate where
  docente : Bool
  vinculo : Vinculo
  yearsService : Nat
  /-- habilitação específica, ECD art. 56 n.º 1 b) c) (17 n.º 4 a)) -/
  specificQualification : Bool
  /-- one complete mandate in a cargo listed in 17 n.º 7 (17 n.º 4 b)) -/
  fullMandateListed : Bool
  deriving Repr

/-- In the school's quadro (definitive appointment or otherwise). -/
def inQuadro (c : Candidate) : Bool := c.vinculo != .foraDoQuadro

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 4 (vigor 1900-01-01). Qualified for administration and management:
specific qualification, or one complete mandate in a cargo of n.º 7. -/
def qualifiedForManagement (c : Candidate) : Bool := c.specificQualification || c.fullMandateListed

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 3 (vigor 1900-01-01). Candidates to president or director: docentes
of the school's quadro de nomeação definitiva, at least five years of service, qualified under n.º 4. -/
def presidentEligible (c : Candidate) : Bool :=
  c.docente && c.vinculo == .quadroNomeacaoDefinitiva && c.yearsService ≥ 5 && qualifiedForManagement c

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 5 (vigor 1900-01-01). Candidates to vice-president: docentes of the
school's quadro with at least three years of service (qualification is only a preference). -/
def viceEligible (c : Candidate) : Bool := c.docente && inQuadro c && c.yearsService ≥ 3

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 6 (vigor 1900-01-01). Adjuntos: appointed by the CCE on the
director's proposal, with the n.º 5 requisites. -/
def adjuntoAppointable (c : Candidate) (proposedByDirector appointedByCCE : Bool) : Bool :=
  proposedByDirector && appointedByCCE && viceEligible c

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 2 a) (vigor 1900-01-01). Ensino básico: parents in the electoral
assembly not more than the number of classes. -/
def basicParentsOk (parents classes : Nat) : Bool := parents ≤ classes

/-- Source: DLR 4/2000/M [decreto] art. 17 n.º 2 b) (vigor 1900-01-01). Ensino secundário: right of one student per
class and two parents per year of schooling. -/
def secondaryEntitlement (classes years : Nat) : Nat × Nat := (classes, 2 * years)

/-- Every candidate eligible for president is eligible for vice-president. -/
theorem president_implies_vice (c : Candidate) (h : presidentEligible c = true) : viceEligible c = true := by
  cases c with
  | mk d v y s f =>
    cases v <;> cases d <;> simp_all [presidentEligible, viceEligible, inQuadro] <;> omega

/-! ## Article 18: election -/

/-- Source: DLR 4/2000/M [decreto] art. 18 n.º 2 (vigor 1900-01-01). A list wins in the first round with an
absolute majority of the votes in the urns (`cast`, blanks and nulls included), provided `cast` is at least 60 % of
the electorate. -/
def firstRoundWins (electorate cast votesForList : Nat) : Bool :=
  2 * votesForList > cast && 100 * cast ≥ 60 * electorate

/-- Source: DLR 4/2000/M [decreto] art. 18 n.º 3 (vigor 1900-01-01). Runoff between the two most voted lists:
the one with more votes wins (`some true` = first list); a tie is not resolved by the text. -/
def runoffWinner (a b : Nat) : Option Bool :=
  if a > b then some true else if b > a then some false else none

/-- Source: DLR 4/2000/M [decreto] art. 18 n.º 3 (vigor 1900-01-01). Last day for the runoff: five working days
after the first round (`work` = working-day calendar). -/
def runoffDeadline (work : Nat → Bool) (firstRound : Nat) : Nat := Law.Prazos.addC work firstRound 5

/-- Source: DLR 4/2000/M [decreto] art. 18 n.º 4 (vigor 1900-01-01). When the election cannot be held: provisional
commission of three professionalised docentes appointed by the Secretário Regional for one year
(members, years). -/
def provisionalCommission (electionImpossible : Bool) : Option (Nat × Nat) :=
  if electionImpossible then some (3, 1) else none

/-- The turnout floor is a cliff: a unanimous vote with turnout just under 60 % does not elect. -/
theorem turnout_cliff :
    firstRoundWins 100 60 60 = true ∧ firstRoundWins 100 59 59 = false := by decide

/-- Even a list voted by an absolute majority of the whole electorate is not elected in the first round when
turnout is under 60 % (51 of 100 electors, 55 ballots): the matter goes to the runoff. -/
theorem electorate_majority_not_enough : firstRoundWins 100 55 51 = false := by decide

/-- A tie in the runoff leaves no elected list. -/
theorem runoff_tie_unresolved (a : Nat) : runoffWinner a a = none := by simp [runoffWinner]

/-! ## Article 19: homologation and appeal -/

/-- Source: DLR 4/2000/M [decreto] art. 19 n.º 1 (vigor 1900-01-01). Homologation, appointment and posse within the
30 days following the election (`c` = counting calendar). -/
def posseDeadline (c : Nat → Bool) (election : Nat) : Nat := Law.Prazos.addC c election 30

/-- Source: DLR 4/2000/M [decreto] art. 19 n.º 1 (vigor 1900-01-01). Posse on time. -/
def posseOnTime (c : Nat → Bool) (election posse : Nat) : Bool := posse ≤ posseDeadline c election

/-- Source: DLR 4/2000/M [decreto] art. 19 n.º 2 (vigor 1900-01-01). Hierarchical appeal (legality only,
suspensive) to the Secretário Regional within at most five working days from `start`. -/
def appealDeadline (work : Nat → Bool) (start : Nat) : Nat := Law.Prazos.addC work start 5

/-- Source: DLR 4/2000/M [decreto] art. 19 n.º 2 (vigor 1900-01-01). The appeal is admissible if filed on time;
being suspensive, it stops the effects of the homologation. -/
def appealSuspends (work : Nat → Bool) (start filed : Nat) : Bool := filed ≤ appealDeadline work start

/-- With calendar days for n.º 1, if posse waits until the five-working-day appeal window closes, a homologation on
day 26 or later after the election puts posse past the 30-day limit. -/
theorem posse_after_appeal_late (work : Nat → Bool) (election hom : Nat) (h : election + 26 ≤ hom) :
    posseOnTime (fun _ => true) election (appealDeadline work hom) = false := by
  have h1 := Law.Prazos.addC_ge work hom 5
  have h2 := Law.Prazos.addC_all election 30
  simp [posseOnTime, posseDeadline, appealDeadline, h2]
  omega

/-! ## Article 20: cessation and substitution in the executive -/

inductive Cessation
  /-- dispatch after a disciplinary process concluding for a sanction -/
  | disciplinary (sanctionApplied : Bool)
  /-- request with `noticeDays` notice, justified, with CCE opinion -/
  | request (noticeDays : Nat) (justified cceOpinion : Bool)
  /-- CCE deliberation: at the end of the school year, `votesFor` of `inOffice`, manifest inadequacy proven -/
  | cceDeliberation (endOfSchoolYear : Bool) (votesFor inOffice : Nat) (manifestInadequacy : Bool)
  deriving Repr

/-- Source: DLR 4/2000/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). The three grounds of early cessation. -/
def cessationValid : Cessation → Bool
  | .disciplinary s => s
  | .request n j o => n ≥ 45 && j && o
  | .cceDeliberation e v n m => e && v == n && 0 < n && m

/-- Source: DLR 4/2000/M [decreto] art. 20 n.º 4 (vigor 1900-01-01). A vice-president or adjunto who leaves is
replaced by a docente meeting 17 n.º 5, co-opted by the other members. -/
def viceSubstituteOk (c : Candidate) (coopted : Bool) : Bool := coopted && viceEligible c

/-- Source: DLR 4/2000/M [decreto] art. 20 n.º 5 (vigor 1900-01-01). The substitute (n.º 3 and 4) gets the
lective reduction and the supplement of the substituted member (hours, cents). -/
def substituteBenefits (substitutedReduction : Nat) (substitutedSupplement : Cents) : Nat × Cents :=
  (substitutedReduction, substitutedSupplement)

/-- One dissenting member in office blocks the CCE deliberation of n.º 2 c). -/
theorem one_dissent_blocks (n : Nat) (m : Bool) :
    cessationValid (.cceDeliberation true (n - 1) n m) = false := by
  cases n <;> simp [cessationValid]

/-! ## Article 22: conselho pedagógico -/

structure CPComposition where
  total : Nat
  coordDepartamento : Bool
  orientadorPedagogico : Bool
  coordCiclo : Bool
  coordRecorrente : Bool
  /-- whether the school has the structure concerned -/
  hasRecorrente : Bool
  deriving Repr

/-- Source: DLR 4/2000/M [decreto] art. 22 n.º 1 and n.º 2 (vigor 1900-01-01). At most 20 members; the
pedagogical intermediate structures listed are represented (ensino recorrente only where it exists). -/
def cpValid (k : CPComposition) : Bool :=
  k.total ≤ 20 && k.coordDepartamento && k.orientadorPedagogico && k.coordCiclo &&
  (!k.hasRecorrente || k.coordRecorrente)

/-- Source: DLR 4/2000/M [decreto] art. 22 n.º 3 (vigor 1900-01-01). The president of the executive (or director)
and the president of the CCE are members without vote. -/
inductive CPSeat | executivePresident | ccePresident | other
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 22 n.º 3 (vigor 1900-01-01). Voting right in the conselho pedagógico. -/
def cpVotes : CPSeat → Bool
  | .other => true
  | _ => false

/-! ## Articles 39 and 41: intermediate structures -/

/-- Source: DLR 4/2000/M [decreto] art. 41 n.º 5 (vigor 1900-01-01). No delegado de disciplina when the discipline
has fewer than three teachers. -/
def delegateExists (teachersInDiscipline : Nat) : Bool := teachersInDiscipline ≥ 3

/-- Source: DLR 4/2000/M [decreto] art. 41 n.º 2 (vigor 1900-01-01). The delegado is a professionalised docente
elected by the teachers of the discipline. -/
def delegateEligible (teachersInDiscipline : Nat) (professionalised teachesDiscipline : Bool) : Bool :=
  delegateExists teachersInDiscipline && professionalised && teachesDiscipline

/-- Source: DLR 4/2000/M [decreto] art. 39 n.º 1 (vigor 1900-01-01). The coordenador de departamento is a
professionalised teacher elected from the delegados de disciplina or, where 41 n.º 5 applies, from the teachers
of the discipline; pedagogical and scientific competence is a judgment input. -/
def coordinatorEligible (teachersInDiscipline : Nat) (professionalised isDelegate teachesDiscipline
    competent : Bool) : Bool :=
  professionalised && competent &&
  (if delegateExists teachersInDiscipline then isDelegate else teachesDiscipline)

/-- Source: DLR 4/2000/M [decreto] art. 39 n.º 2 (vigor 1900-01-01). Early cessation of the coordenador on the
art. 20 n.º 2 grounds, on request to the executive or director.
Source: DLR 4/2000/M [decreto] art. 41 n.º 4 (vigor 1900-01-01). Same for the delegado de disciplina. -/
def intermediateCessation (g : Cessation) (requestToExecutive : Bool) : Bool :=
  requestToExecutive && cessationValid g

/-- With fewer than three teachers there is no delegate, and the coordinator comes from the teachers of the
discipline: being a "delegate" is then irrelevant. -/
theorem small_discipline_fallback (n : Nat) (h : n < 3) (p d d' t c : Bool) :
    coordinatorEligible n p d t c = coordinatorEligible n p d' t c := by
  have : delegateExists n = false := by simp [delegateExists]; omega
  simp [coordinatorEligible, this]

/-! ## Article 58: ineligibilities -/

inductive Penalty | repreensao | multa | suspensao | inactividade
  deriving DecidableEq, Repr

/-- Source: DLR 4/2000/M [decreto] art. 58 n.º 1 (vigor 1900-01-01). Years of ineligibility after the end of the
sanction: none for repreensão escrita, 2 for multa, 3 for suspensão, 5 for inactividade. -/
def lockoutYears : Penalty → Nat
  | .repreensao => 0
  | .multa => 2
  | .suspensao => 3
  | .inactividade => 5

/-- Source: DLR 4/2000/M [decreto] art. 58 n.º 1 and n.º 2 (vigor 1900-01-01). Staff may be elected, designated or
recruited on `t` unless within the lockout after `sanctionEnd`; rehabilitated staff are not affected. -/
def staffEligible (p : Penalty) (sanctionEnd t : Date) (rehabilitated : Bool) : Bool :=
  rehabilitated || p == .repreensao || decide ({ sanctionEnd with y := sanctionEnd.y + lockoutYears p } ≤ t)

/-- Source: DLR 4/2000/M [decreto] art. 58 n.º 3 (vigor 1900-01-01). Students with a sanction equal to or above
those of the executive's exclusive competence: two years after the end of the sanction. -/
def studentEligible (severeSanction : Bool) (sanctionEnd t : Date) : Bool :=
  !severeSanction || decide ({ sanctionEnd with y := sanctionEnd.y + 2 } ≤ t)

/-- Penalty severity order. -/
def Penalty.rank : Penalty → Nat
  | .repreensao => 0 | .multa => 1 | .suspensao => 2 | .inactividade => 3

/-- The lockout grows strictly with the severity of the penalty. -/
theorem lockout_strict_mono (p q : Penalty) (h : p.rank < q.rank) : lockoutYears p < lockoutYears q := by
  cases p <;> cases q <;> simp_all [Penalty.rank, lockoutYears]

/-! ## Article 60: regimento -/

/-- Source: DLR 4/2000/M [decreto] art. 60 n.º 2 (vigor 1900-01-01). The regimento is drawn up or revised within the
first 30 days of the mandate (`c` = counting calendar). -/
def regimentoOnTime (c : Nat → Bool) (mandateStart done : Nat) : Bool :=
  mandateStart ≤ done && done ≤ Law.Prazos.addC c mandateStart 30

/-! ## Article 61: comissão executiva instaladora -/

/-- Source: DLR 4/2000/M [decreto] art. 14 n.º 3 (vigor 1900-01-01). Larger executive in schools with 1000 students,
or 800 students and ensino secundário (read as "at least"). -/
def largeSchool (students : Nat) (secondary : Bool) : Bool :=
  students ≥ 1000 || (secondary && students ≥ 800)

/-- Source: DLR 4/2000/M [decreto] art. 61 n.º 1 (vigor 1900-01-01). Three or five members according to the number
of students, under art. 14. -/
def commissionSize (students : Nat) (secondary : Bool) : Nat :=
  if largeSchool students secondary then 5 else 3

/-- Source: DLR 4/2000/M [decreto] art. 61 n.º 3 (vigor 1900-01-01). At most two school years in office; the same
period for the bodies it constitutes (n.º 7 b)). -/
def commissionInOffice (schoolYearsElapsed : Nat) : Bool := schoolYearsElapsed < 2

/-- Source: DLR 4/2000/M [decreto] art. 61 n.º 2 (vigor 1900-01-01). Members meet 17 n.º 3-6: the president those of
the president (n.º 3-4), the others those of vice-president/adjunto (n.º 5-6). -/
def commissionMemberOk (c : Candidate) (isPresident : Bool) : Bool :=
  if isPresident then presidentEligible c else viceEligible c

/-- Source: DLR 4/2000/M [decreto] art. 61 n.º 4 (vigor 1900-01-01). Members are fully dispensed from lective work;
they may opt to teach one class, with no extra pay (classes taught, extra pay). -/
def commissionTeaching (optsToTeach : Bool) : Nat × Cents :=
  (if optsToTeach then 1 else 0, 0)

/-- Source: DLR 4/2000/M [decreto] art. 61 n.º 7 a) (vigor 1900-01-01). First regulamento interno by the end of the
2.º período of the first school year (end date is a parameter). -/
def firstRegulamentoOnTime (endSecondPeriodFirstYear done : Date) : Bool := decide (done ≤ endSecondPeriodFirstYear)

/-- The size cliff: 999 students without secondary gives three members, 1000 gives five; with secondary the
step is at 800. -/
theorem commission_size_cliffs :
    commissionSize 999 false = 3 ∧ commissionSize 1000 false = 5 ∧
    commissionSize 799 true = 3 ∧ commissionSize 800 true = 5 := by decide

end Law.Acts.DLR_4_2000_M.P007
