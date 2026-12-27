import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 113/2015 (Estatuto da Ordem dos Arquitetos), batch 014 — disciplinary sanctions and process

## Articles formalized
* [anexo] 67 (instauration: identified complainant, unfounded participation, absolute majority of the assembly
  of delegates against the president or a member of the conselho de disciplina nacional),
  70 (the seven sanctions a)–g), their durations and conditions of application, the form for providers under
  free provision of services, destitution from office, destination of fines, duty still owed after omission),
  71 (graduation: attenuating and aggravating circumstances, five-year recidivism, half the alçada of the
  Relação), 72 (accessory sanctions, inelegibility ≤ six years, destination of c) and d)),
  74 (suspension of sanctions for one to three years, cessation), 75 (sanction g): public hearing and two-thirds
  majority), 79 (prescription of sanctions), 80 (cadastro: contents and five-year erasure of b) and c)),
  82 (inquiry vs disciplinary process, conversion, liminar archiving, provisional suspension of the process,
  caution of 3–5 / 6–10 annual fees within 10 working days, outcome), 84 (preventive suspension: hearing,
  two-thirds majority, only for g)-type indications, ≤ three months, discounted), 95 n.º 2 (30-day appeal).

## Modelling choices and readings
* «por um período superior a cinco anos, seguidos ou interpolados» (art. 71 n.º 2 a)) is five years
  and one day: the input has the whole months and the days beyond them, and the caller adds up the
  periods.
* Other durations are whole months; dates use `Law.Date`. "cinco anos" after a date is the same
  calendar day five years later (`plusYears`); "30 dias" is `Date.addDays 30`; "10 dias úteis" is
  `Prazos.addC` over a working-day predicate (a parameter) on `Date.toDays` numbers. The annual fee
  (quota) and the alçada of the Relação are parameters.
* Art. 95 n.º 2: the appeal is an act in court, so the end of the 30 days passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the
  application may be filed during the judicial holidays, so they are not equated to Sundays.
* Every judgment fact (falta leve, culpa grave, gravity, "afetado gravemente a dignidade", grau de culpa elevado,
  manifestly unfounded participation, ...) is a `Bool` input.
* art. 70 n.º 1 e)–g): the bounds overlap at 6 and 24 months ("até ao máximo de seis meses" / "de seis meses";
  "até ao máximo de dois anos" / "de dois"); a duration is accepted for every alínea whose frame contains it
  (`frame_overlaps`). Drafting point, not a finding: the alínea is chosen by the conditions of n.ºs 5–7.
* art. 74 n.º 1 "inferiores à suspensão do exercício da atividade profissional até dois anos": reading A (lower
  than the suspension f) of six months to two years: a)–e)) and reading B (lower than any suspension up to two
  years, i.e. e) and f): a)–d)); `suspension_readings_differ` shows they differ exactly on e). Reading A is the
  default (flag `readingA`).
* art. 67 n.º 3 "maioria absoluta" is read as more than half of a base passed as a parameter (members of the
  assembly or votes cast; the text does not say which).
* art. 82 n.º 7: the measures a)–d) are read as a menu from which the organ picks (at least one); a) is checked
  against its bounds and deadline.
* art. 84 n.º 3 "sempre descontada": the served suspension is the imposed months minus the preventive months,
  floored at zero.

## Findings
* `fines_never_prescribe`: depends on the reading. Art. 79 n.º 1 gives prescription periods to «a)
  De um ano, as de advertência e repreensão registada; b) De três anos, as de suspensão», and none
  to the fines of art. 70 n.º 1 c) and d). By art. 69 «as normas procedimentais previstas na Lei
  Geral do Trabalho em Funções Públicas» apply on a subsidiary basis.
  - the prescription of a sanction is not a matter of procedure: the fines have no period and never
    prescribe;
  - art. 69 covers it, and Lei 35/2014 art. 193 b) gives «Três meses, nos casos de sanção
    disciplinar de multa»: the fines prescribe. No defect.

## Notes (not findings)
* `caution_exceeds_fines`: the caution of art. 82 n.º 7 a) for a provisional suspension, available only for
  infractions punishable with advertência or repreensão (n.º 6), is at least three annual fees — more than the
  heaviest fine of art. 70 n.º 1 d) (two fees). It is a caution returned on compliance (n.º 9), so not a finding.
* art. 80: advertência never enters the cadastro (n.º 1 lists b)–g)); only b) and c) are erased after five years
  (n.º 4), so a fine d) and every suspension stay for good (`cadastro_erasure`). Accessory sanctions enter the
  cadastro and are never erased.
* art. 84: preventive suspension is allowed only on indications of a g)-type infraction (≥ 24 months), so the
  discount (≤ 3 months) never exhausts a g) sanction (`preventive_never_exhausts_g`).
* art. 70 n.º 8 says "as sanções previstas nos n.os 5, 6 e 7" for the sanctions of n.º 1 e)–g) described in those
  numbers; read as e)–g).

## Left out
art. 67 n.º 1 (duty of every organ to forward the facts: organisational), art. 70 n.º 5's list of duties
(arts. 54–58) is a `Bool` input, art. 72 n.º 3 and art. 71 n.º 1 (criteria to weigh, open-textured),
art. 80 n.ºs 2–3 (management and communication of the cadastro), art. 95 n.º 1 (administrative jurisdiction).
-/

namespace Law.Acts.Lei_113_2015.P014

open Law

/-! ## Art. 70 — sanctions -/

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 1 (vigor 1900-01-01). The seven disciplinary sanctions a)–g), in
increasing order of gravity. -/
inductive Sanction
  | advertencia | repreensao | multaSimples | multaDupla | suspCurta | suspMedia | suspLonga
  deriving DecidableEq, Repr

namespace Sanction

def rank : Sanction → Nat
  | advertencia => 0 | repreensao => 1 | multaSimples => 2 | multaDupla => 3
  | suspCurta => 4 | suspMedia => 5 | suspLonga => 6

def all : List Sanction :=
  [advertencia, repreensao, multaSimples, multaDupla, suspCurta, suspMedia, suspLonga]

def isSuspension (s : Sanction) : Bool := decide (4 ≤ s.rank)
def isFine (s : Sanction) : Bool := s == multaSimples || s == multaDupla

end Sanction

open Sanction

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 1 c)–d) (vigor 1900-01-01). Amount of the fine: one or two annual
fees. -/
def fineAmount (quota : Cents) : Sanction → Option Cents
  | .multaSimples => some quota
  | .multaDupla => some (2 * quota)
  | _ => none

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 1 e)–g) (vigor 1900-01-01). Duration frames of the suspensions, in
months: up to 6; 6 to 24; 24 to 120. Non-suspensions take no duration. -/
def durationOk : Sanction → Nat → Bool
  | .suspCurta, m => decide (1 ≤ m) && decide (m ≤ 6)
  | .suspMedia, m => decide (6 ≤ m) && decide (m ≤ 24)
  | .suspLonga, m => decide (24 ≤ m) && decide (m ≤ 120)
  | _, m => m == 0

/-- The frames of e)/f) share 6 months and those of f)/g) share 24 months. -/
theorem frame_overlaps :
    (durationOk .suspCurta 6 && durationOk .suspMedia 6) = true ∧
    (durationOk .suspMedia 24 && durationOk .suspLonga 24) = true := by decide

/-- Facts deciding which sanction may apply; all are judgments of the disciplinary organ. -/
structure Facts where
  faltaLeve : Bool              -- light fault in the exercise of the profession
  culpaExcedeAdvertencia : Bool -- the culpa does not allow mere advertência (n.º 3)
  negligencia : Bool
  gravidadeMaior : Bool         -- picks d) rather than c) (n.º 4)
  culpaGrave : Bool
  desinteresseDeveres : Bool    -- marked disregard of the duties of arts. 54, 55, 56 n.º 2 c)–d), 57, 58 a), c), d)
  infracaoGrave : Bool
  afetouDignidade : Bool        -- gravely affected the dignity and prestige of the architect
  crimePrisaoMais2Anos : Bool   -- also a crime punishable with more than two years of prison
  reincidenciaF : Bool          -- recidivism of an f)-type infraction
  deriving Repr

/-- Source: Lei 113/2015 [anexo] art. 70 n.ºs 2–7 (vigor 1900-01-01). Conditions under which each sanction is
applicable. -/
def applicable (f : Facts) : Sanction → Bool
  | .advertencia => f.faltaLeve && !f.culpaExcedeAdvertencia
  | .repreensao => f.faltaLeve && f.culpaExcedeAdvertencia
  | .multaSimples => f.negligencia && !f.gravidadeMaior
  | .multaDupla => f.negligencia && f.gravidadeMaior
  | .suspCurta => f.culpaGrave || f.desinteresseDeveres
  | .suspMedia => f.infracaoGrave && f.afetouDignidade
  | .suspLonga => f.crimePrisaoMais2Anos || f.reincidenciaF

/-- Light faults never lead to both advertência and repreensão, nor negligence to both fines. -/
theorem light_and_fine_exclusive (f : Facts) :
    !(applicable f .advertencia && applicable f .repreensao) = true ∧
    !(applicable f .multaSimples && applicable f .multaDupla) = true := by
  cases f; rename_i a b c d e g h i j k; cases b <;> cases d <;> simp [applicable]

inductive Form | asImposed | interdicaoTemporaria | interdicaoDefinitiva
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 8 (vigor 1900-01-01). For providers under free provision of services,
the suspensions e)–g) take the form of a temporary or definitive interdiction of the activity in Portugal
("consoante os casos": the choice is an input). -/
def formFor (freeProvision definitive : Bool) (s : Sanction) : Form :=
  if freeProvision && s.isSuspension then
    if definitive then .interdicaoDefinitiva else .interdicaoTemporaria
  else .asImposed

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 9 (vigor 1900-01-01). A sanction heavier than repreensão registada
removes the member from any office in the organs of the Order, immediately and without a deliberation of the
assembly of delegates. -/
def destitutedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool :=
  holdsOffice && decide (repreensao.rank < s.rank)

inductive Destination | reserveFund | other
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 10 (vigor 1900-01-01). The proceeds of fines go to the reserve fund of
art. 38. -/
def fineDestination (s : Sanction) : Option Destination :=
  if s.isFine then some .reserveFund else none

/-- Source: Lei 113/2015 [anexo] art. 70 n.º 11 (vigor 1900-01-01). For an infraction by omission, serving the
sanction does not discharge the duty if it can still be performed. -/
def dutyStillOwed (byOmission stillPossible : Bool) : Bool := byOmission && stillPossible

/-! ## Art. 71 — graduation -/

/-- Same calendar day `k` years later (used for the five-year periods). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: Lei 113/2015 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Attenuating circumstances: more
than five years of effective practice, consecutive or not, without any sanction; spontaneous
confession; cooperation; reparation of the damage. Returns how many apply.

`daysPracticeNoSanction`: days beyond the whole months. -/
def attenuating (monthsPracticeNoSanction daysPracticeNoSanction : Nat)
    (confession cooperation reparation : Bool) : Nat :=
  [decide (60 < monthsPracticeNoSanction) ||
     (monthsPracticeNoSanction == 60 && decide (0 < daysPracticeNoSanction)),
   confession, cooperation, reparation].countP id

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuating 60 20 false false false = 1 ∧ attenuating 60 0 false false false = 0 := by
  decide

/-- Source: Lei 113/2015 [anexo] art. 71 n.º 3 c) (vigor 1900-01-01). Recidivism: a new infraction committed before
five years have passed after the day the earlier condemnation became definitive. -/
def recidivism (priorDefinitive : Option Date) (newInfraction : Date) : Bool :=
  match priorDefinitive with
  | some d => decide (d < newInfraction) && decide (newInfraction < plusYears d 5)
  | none => false

/-- Source: Lei 113/2015 [anexo] art. 71 n.º 3 d) (vigor 1900-01-01). Accumulation: two or more infractions at the
same moment, or a new one before the earlier is punished. -/
def accumulation (sameMoment beforeEarlierPunished : Bool) : Bool := sameMoment || beforeEarlierPunished

/-- Source: Lei 113/2015 [anexo] art. 71 n.º 3 f) (vigor 1900-01-01). Damage of considerable value: more than half
the alçada of the courts of appeal (a parameter). -/
def considerableDamage (alcadaRelacao damage : Cents) : Bool := decide (alcadaRelacao < 2 * damage)

/-- Source: Lei 113/2015 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Aggravating circumstances a)–f). -/
def aggravating (premeditation collusion : Bool) (priorDefinitive : Option Date) (newInfraction : Date)
    (sameMoment beforeEarlierPunished duringSanction : Bool) (alcadaRelacao damage : Cents) : Nat :=
  [premeditation, collusion, recidivism priorDefinitive newInfraction,
   accumulation sameMoment beforeEarlierPunished, duringSanction,
   considerableDamage alcadaRelacao damage].countP id

/-! ## Art. 72 — accessory sanctions -/

/-- Source: Lei 113/2015 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Accessory sanctions a)–e). -/
inductive Accessory
  | formacao | restituicao | perdaHonorarios | perdaBeneficio | inelegibilidade (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 72 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions only go with a main
sanction, may be cumulated, and inelegibility lasts at most six years (72 months). -/
def accessoriesOk (main : Option Sanction) (acc : List Accessory) : Bool :=
  (acc.isEmpty || main.isSome) &&
  acc.all (fun a => match a with | .inelegibilidade m => decide (m ≤ 72) | _ => true)

/-- Source: Lei 113/2015 [anexo] art. 72 n.º 4 (vigor 1900-01-01). What results from the losses c) and d) goes to the
reserve fund. -/
def accessoryDestination : Accessory → Option Destination
  | .perdaHonorarios | .perdaBeneficio => some .reserveFund
  | _ => none

/-! ## Art. 74 — suspension of the sanction -/

/-- Source: Lei 113/2015 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Sanctions "inferiores à suspensão ... até dois
anos" may be suspended for one to three years (12–36 months), on the organ's assessment. Reading A: lower than f);
reading B: lower than any suspension. -/
def suspendible (readingA : Bool) (s : Sanction) : Bool :=
  if readingA then decide (s.rank < suspMedia.rank) else decide (s.rank < suspCurta.rank)

def sanctionSuspensionOk (readingA warranted : Bool) (s : Sanction) (months : Nat) : Bool :=
  warranted && suspendible readingA s && decide (12 ≤ months) && decide (months ≤ 36)

theorem suspension_readings_differ (s : Sanction) :
    suspendible true s ≠ suspendible false s ↔ s = .suspCurta := by
  cases s <;> decide

/-- Source: Lei 113/2015 [anexo] art. 74 n.º 2 (vigor 1900-01-01). The suspension of the sanction ends when a final
condemnation is given in a new disciplinary process (months on one timeline). -/
def sanctionSuspended (start months now : Nat) (newCondemnation : Option Nat) : Bool :=
  decide (start ≤ now) && decide (now < start + months) &&
  (match newCondemnation with | some c => decide (now < c) | none => true)

/-! ## Art. 75 — sanction g) -/

/-- Source: Lei 113/2015 [anexo] art. 75 n.ºs 1–2 (vigor 1900-01-01). Sanction g) requires a public hearing and a
deliberation by two thirds of the members of the competent disciplinary organ. -/
def gSanctionValid (publicHearing : Bool) (members yes : Nat) : Bool :=
  publicHearing && decide (2 * members ≤ 3 * yes)

/-! ## Art. 79 — prescription of sanctions -/

/-- Source: Lei 113/2015 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Prescription terms in months: one year for a)
and b), three years for the suspensions; none is given for the fines. -/
def sanctionPrescriptionMonths : Sanction → Option Nat
  | .advertencia | .repreensao => some 12
  | .suspCurta | .suspMedia | .suspLonga => some 36
  | .multaSimples | .multaDupla => none

/-- Source: Lei 113/2015 [anexo] art. 79 n.º 2 (vigor 1900-01-01). The term runs from the day after the decision
becomes definitive (`definitive` as a month number on one timeline). -/
def sanctionPrescribed (s : Sanction) (definitive now : Nat) : Bool :=
  match sanctionPrescriptionMonths s with
  | some k => decide (definitive + k < now)
  | none => false

/-- Finding that depends on the reading: exactly the two fines have no prescription period in art.
79, so under this statute alone they never prescribe. No defect if art. 69 brings in the three
months of Lei 35/2014 art. 193 b). -/
theorem fines_never_prescribe (s : Sanction) :
    (∀ d n, sanctionPrescribed s d n = false) ↔ s.isFine = true := by
  constructor
  · intro h
    cases s <;> simp [isFine] <;>
      first
        | exact absurd (h 0 13) (by decide)
        | exact absurd (h 0 37) (by decide)
  · intro h d n
    cases s <;> simp [isFine] at h <;> simp [sanctionPrescribed, sanctionPrescriptionMonths]

/-! ## Art. 80 — cadastro -/

/-- Source: Lei 113/2015 [anexo] art. 80 n.ºs 1 and 4 (vigor 1900-01-01). Sanctions b)–g) and accessory sanctions
are registered; b) and c) are erased five years after being served. -/
def inCadastro (s : Sanction) (served : Option Date) (today : Date) : Bool :=
  s != .advertencia &&
  !(match served with
    | some d => (s == .repreensao || s == .multaSimples) && decide (plusYears d 5 ≤ today)
    | none => false)

def accessoryInCadastro (_ : Accessory) : Bool := true

/-- Which sanctions can ever leave the cadastro: only b) and c); a) never enters. -/
theorem cadastro_erasure (s : Sanction) :
    (inCadastro s (some ⟨2020, 1, 1⟩) ⟨2030, 1, 1⟩ = true) ↔
      (s = .multaDupla ∨ s.isSuspension = true) := by
  cases s <;> decide

/-! ## Art. 67 — instauration -/

/-- Source: Lei 113/2015 [anexo] art. 67 n.º 1 (vigor 1900-01-01). A complaint is forwarded only if lodged by a duly
identified person (or ex officio) and describing facts that may be a disciplinary infraction. -/
def forwarded (exOfficio complainantIdentified factsMayBeInfraction : Bool) : Bool :=
  (exOfficio || complainantIdentified) && factsMayBeInfraction

/-- Source: Lei 113/2015 [anexo] art. 67 n.º 2 (vigor 1900-01-01). When the participation is found unfounded, the
member is informed and given the certificates he needs. -/
def memberInformedAndCertified (unfounded : Bool) : Bool := unfounded

/-- Source: Lei 113/2015 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Against the president or a sitting member of the
conselho de disciplina nacional, only the assembly of delegates may instaurate, by absolute majority of `base`. -/
def instaurationOk (protectedTarget byAssemblyOfDelegates : Bool) (base yes : Nat) (byCompetentOrgan : Bool) : Bool :=
  if protectedTarget then byAssemblyOfDelegates && decide (base < 2 * yes) else byCompetentOrgan

/-! ## Art. 82 — forms of process and provisional suspension -/

inductive ProcForm | inquerito | disciplinar | arquivamentoLiminar
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 82 n.ºs 1–5 (vigor 1900-01-01). Manifestly unviable or unfounded
participations are archived (with the effects of art. 67 n.º 2); concrete facts against an identified member give a
disciplinary process; otherwise an inquiry, converted as soon as infractor and facts are established. -/
def procForm (manifestlyUnfounded infractorIdentified factsConcrete : Bool) : ProcForm :=
  if manifestlyUnfounded then .arquivamentoLiminar
  else if infractorIdentified && factsConcrete then .disciplinar
  else .inquerito

/-- Source: Lei 113/2015 [anexo] art. 82 n.º 6 (vigor 1900-01-01). Provisional suspension of the process: enough
proof of an infraction punishable in the abstract with a) or b), no earlier provisional suspension for the same type
of infraction, and no high degree of culpa. -/
def provisionalSuspensionAllowed (punishableWith : Sanction) (sufficientProof priorPSPSameType highCulpa : Bool) :
    Bool :=
  sufficientProof && decide (punishableWith.rank ≤ repreensao.rank) && !priorPSPSameType && !highCulpa

/-- Source: Lei 113/2015 [anexo] art. 82 n.º 7 a) (vigor 1900-01-01). Caution between 3 and 5 annual fees (6 and 10
for legal persons), paid within 10 working days of the order (day numbers, `util` a parameter). -/
def cautionOk (legalPerson : Bool) (quota amount : Cents) (util : Nat → Bool) (ordered paid : Nat) : Bool :=
  let (lo, hi) := if legalPerson then ((6 : Int), (10 : Int)) else (3, 5)
  decide (lo * quota ≤ amount) && decide (amount ≤ hi * quota) && decide (paid ≤ Prazos.addC util ordered 10)

/-- Source: Lei 113/2015 [anexo] art. 82 n.º 7 (vigor 1900-01-01). The measures a)–d); the organ imposes at least
one. -/
structure Measures where
  caution : Bool
  restructuring : Bool
  training : Bool
  writtenRetraction : Bool
  betweenMembers : Bool   -- d) only where professional relations between members are at stake

def measuresOk (m : Measures) : Bool :=
  (m.caution || m.restructuring || m.training || m.writtenRetraction) && (!m.writtenRetraction || m.betweenMembers)

inductive PSPOutcome | archivedWithRefund | processContinues
  deriving DecidableEq, Repr

/-- Source: Lei 113/2015 [anexo] art. 82 n.ºs 8–9 (vigor 1900-01-01). Compliance archives the process and the
caution is returned; non-compliance resumes the disciplinary process. -/
def pspOutcome (complied : Bool) : PSPOutcome := if complied then .archivedWithRefund else .processContinues

/-- Note: the smallest caution (3 fees) exceeds the heaviest fine (2 fees) for a positive fee, though it is
refunded on compliance. -/
theorem caution_exceeds_fines (quota amount : Cents) (util : Nat → Bool) (o p : Nat) (hq : 0 < quota)
    (h : cautionOk false quota amount util o p = true) (s : Sanction) (f : Cents)
    (hf : fineAmount quota s = some f) : f < amount := by
  simp [cautionOk] at h
  unfold Cents at *
  cases s <;> simp [fineAmount] at hf <;> subst hf <;> omega

/-! ## Art. 84 — preventive suspension -/

/-- Source: Lei 113/2015 [anexo] art. 84 n.ºs 1–3 (vigor 1900-01-01). After hearing the accused (or his
non-appearance when notified), by two thirds of the members in office of the competent organ, only on indications of
an infraction punishable with g), for at most three months. -/
def preventiveSuspensionOk (heardOrAbsentAfterNotice : Bool) (membersInOffice yes : Nat)
    (indicatedSanction : Sanction) (months : Nat) : Bool :=
  heardOrAbsentAfterNotice && decide (2 * membersInOffice ≤ 3 * yes) &&
  indicatedSanction == .suspLonga && decide (months ≤ 3)

/-- Source: Lei 113/2015 [anexo] art. 84 n.º 3 (vigor 1900-01-01). The preventive suspension is always discounted
from the suspension imposed. -/
def servedSuspension (imposedMonths preventiveMonths : Nat) : Nat := imposedMonths - preventiveMonths

/-- A valid g) sanction (≥ 24 months) always outlasts a valid preventive suspension (≤ 3 months). -/
theorem preventive_never_exhausts_g (h1 : Bool) (mo y imposed prev : Nat)
    (hp : preventiveSuspensionOk h1 mo y .suspLonga prev = true) (hg : durationOk .suspLonga imposed = true) :
    21 ≤ servedSuspension imposed prev := by
  simp [preventiveSuspensionOk, durationOk] at hp hg
  simp [servedSuspension]; omega

/-! ## Art. 95 — judicial control -/

/-- Source: Lei 113/2015 [anexo] art. 95 n.º 2 (vigor 1900-01-01). Disciplinary sanctions and coimas of the Order
may be appealed to the administrative courts within 30 days of notification of the decision. -/
def appealInTime (notified lodged : Date) : Bool :=
  Prazos.ateFimEmJuizo (notified.addDays 30) lodged

/-- The 30 days end on 6 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (appealInTime ⟨2025, 7, 7⟩) = [true, false] := by
  decide +kernel

end Law.Acts.Lei_113_2015.P014
