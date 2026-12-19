import Law.Common

/-!
# Lei 166/1999 (Lei Tutelar Educativa, anexo), batch 028

## Articles formalized
* [anexo] 205: several disciplinary measures on one interned minor: simultaneous execution when concretely
  compatible (n.º 1), otherwise sequential by decreasing gravity and then duration (n.º 2), gravity being the
  ascending enumeration order of art. 194 (n.º 4), and the n.º 3 caps on what sequential execution may produce
  (quarto disciplinar ≤ 3 consecutive days; suspension of convívio ≤ 7 consecutive days, ≤ 3 if not partial;
  continued execution of art. 194 f) / g) ≤ 1,5 × their maximum).
* [anexo] 215: the closed list of who may access the register of medidas tutelares educativas, with the age limits
  of b) and c) and the purpose conditions of d)–f).
* [anexo] 217: issuing entity and form of request (requisição for public entities, requerimento for private ones),
  content (full transcription of the live register) and the 10-day maximum for sending the certificate when no
  court / reinserção platform can issue it.
* [anexo] 218: consultation (absent an IT application) for the titular and, until 18, parents / legal
  representative, by request to the diretor-geral da Administração da Justiça.
* [anexo] 219: right to correction, completion and suppression (written request to the controller; titular, and
  parents / representative until 18); "incorrect" = not conforming to the court's communication.
* [anexo] 220: cancellation 2 years after cessation / extinction of the measure, and in any case on the 21st birthday.

## Modelling choices and readings
* Art. 205: compatibility ("concretamente compatíveis") is a `Bool` input. The n.º 2 order is lexicographic:
  gravity first, duration as tie-break (duration only compares measures of equal gravity). The n.º 3 caps are
  checked on the longest consecutive runs a sequential plan produces; they do not bind a simultaneous execution
  nor a single measure (they limit what "o disposto no número anterior" may determine).
* Art. 205 n.º 3 c): "uma vez e meia o seu limite máximo" is read per alínea (a run of f) measures against 1 month,
  a run of g) measures against 2 months). Durations are in days; the length of a month is a parameter `monthLen`.
* Art. 217 n.º 5: the text does not say when the 10 days start; we count from the request (`requestDay`).
* Art. 220: dates are `Law.Date`; "decorridos dois anos" and "completar 21 anos" are the same day/month two (resp.
  21) years later (29 February is not adjusted). Cancellation happens at the earlier of the two dates.
* Art. 215 b), 218, 219 n.º 1 use the same "até o menor completar 18 anos" limit, modelled as `age < 18`.

## Theorems
* `seqPrecedes_total`: the n.º 2 / n.º 4 order decides every pair of measures.
* `convivio_partial_cap_eq_single_max`: the 7-day cap on sequential partial suspension of convívio equals the
  single-measure maximum of art. 194 h) (one week), so sequencing never stretches it beyond one maximal measure.
* `aggregate_total_cap_below_single_measure`: a single art. 197 f) suspension of convívio may last 7 days even when it
  cannot be partial, but sequential execution of several total suspensions stops at 3 consecutive days.
* `two_maximal_f_exceed_cap`: two maximal art. 194 f) measures cannot be executed back to back.
* `representation_partition`: for every age exactly one of 215 b) (parents) and 215 c) (third party) can be the
  representative route, given their factual conditions.
* `third_party_window`: combined with art. 220 n.º 2, 215 c) is usable only between 18 and 21.

## Notes (not findings)
* Art. 205 n.º 3 a) caps "permanência do menor em quarto disciplinar", but art. 194 (read in this session) lists no
  such measure; the cap is dead but harmless. It is kept as a field of the run record.
* Art. 205 n.º 3 b) for total suspension (3 days) is lower than the single maximum of art. 197 f) (one week,
  "sempre que possível parcial"); this is a policy choice on accumulation, not a contradiction.
* Art. 218 does not list the defensor (who has access under 215 a)); he can use the certificate route of art. 216 a).
* Art. 219 n.º 1 cites Lei 67/98 art. 11 n.º 1 d); not read here, not formalized.

## Left out
* Art. 217 n.º 1, 4 (issuing entity, automatic terminals) are organisational; they are recorded as constants only.
-/

namespace Law.Acts.Lei_166_1999.P028

open Law

/-! ## Art. 205 — several disciplinary measures -/

/-- Source: Lei 166/1999 [anexo] art. 194 n.º 1 (vigor 1900-01-01). The disciplinary measures a)–h). -/
inductive Measure
  | reprehension      -- a) repreensão
  | suspendPocket     -- b) suspensão do uso de dinheiro de bolso (≤ 2 meses)
  | noPocket          -- c) não atribuição de dinheiro de bolso (≤ 2 meses)
  | suspendSavings    -- d) suspensão do uso do pecúlio (≤ 1 mês)
  | someActivities    -- e) suspensão de algumas actividades recreativas (≤ 1 mês)
  | allActivities     -- f) suspensão de todas as actividades recreativas (≤ 1 mês)
  | loseLeave         -- g) perda de autorizações de saída (≤ 2 meses)
  | suspendConvivio   -- h) suspensão do convívio com os companheiros (≤ 1 semana)
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 4 (vigor 1900-01-01). Gravity = ascending enumeration order in
art. 194 (a) = 1 … h) = 8). -/
def gravity : Measure → Nat
  | .reprehension => 1 | .suspendPocket => 2 | .noPocket => 3 | .suspendSavings => 4
  | .someActivities => 5 | .allActivities => 6 | .loseLeave => 7 | .suspendConvivio => 8

/-- Source: Lei 166/1999 [anexo] art. 194 n.º 1 f) g) h) (vigor 1900-01-01). Maximum of f) (1 month), g) (2 months)
and h) (one week), in days, a month being `monthLen` days. -/
def maxAllActivities (monthLen : Nat) : Nat := monthLen
def maxLoseLeave (monthLen : Nat) : Nat := 2 * monthLen
def maxConvivioDays : Nat := 7

/-- An applied measure with its duration in days. -/
structure Applied where
  m : Measure
  days : Nat
  deriving DecidableEq, Repr

inductive Mode | simultaneous | sequential
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 1 (vigor 1900-01-01). Simultaneous when concretely compatible,
otherwise sequential (n.º 2). -/
def executionMode (compatible : Bool) : Mode :=
  if compatible then .simultaneous else .sequential

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 2 (vigor 1900-01-01). In sequential execution `x` goes before `y`
when it is graver, or equally grave and not shorter (decreasing gravity, then duration). -/
def seqPrecedes (x y : Applied) : Bool :=
  gravity x.m > gravity y.m || (gravity x.m == gravity y.m && x.days ≥ y.days)

theorem seqPrecedes_total (x y : Applied) : seqPrecedes x y = true ∨ seqPrecedes y x = true := by
  unfold seqPrecedes
  by_cases h : gravity x.m = gravity y.m
  · by_cases hd : x.days ≥ y.days
    · left; simp [h, hd]
    · right; simp [h]; omega
  · rcases Nat.lt_or_gt_of_ne h with h' | h'
    · right; simp [h']
    · left; simp [h']

/-- The longest consecutive runs a sequential plan produces. -/
structure Runs where
  quartoDays : Nat          -- quarto disciplinar
  convivioDays : Nat        -- suspension of convívio
  convivioPartial : Bool    -- whether that suspension is partial
  allActivitiesDays : Nat   -- continued art. 194 f)
  loseLeaveDays : Nat       -- continued art. 194 g)
  deriving Repr

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 3 b) (vigor 1900-01-01). Cap on consecutive suspension of convívio:
7 days if partial, 3 days otherwise. -/
def convivioCap (isPartial : Bool) : Nat := if isPartial then 7 else 3

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 3 (vigor 1900-01-01). The caps on what sequential execution may
determine: a) quarto ≤ 3 days, b) convívio cap, c) continued f) / g) ≤ 1,5 × maximum (`2·d ≤ 3·max`). -/
def capsOk (monthLen : Nat) (r : Runs) : Prop :=
  r.quartoDays ≤ 3 ∧
  r.convivioDays ≤ convivioCap r.convivioPartial ∧
  2 * r.allActivitiesDays ≤ 3 * maxAllActivities monthLen ∧
  2 * r.loseLeaveDays ≤ 3 * maxLoseLeave monthLen

instance (monthLen : Nat) (r : Runs) : Decidable (capsOk monthLen r) := by
  unfold capsOk; exact inferInstance

/-- Source: Lei 166/1999 [anexo] art. 205 n.º 1 (vigor 1900-01-01). An execution plan is lawful when simultaneous
(compatible) or, if sequential, within the n.º 3 caps. -/
def planLawful (compatible : Bool) (monthLen : Nat) (r : Runs) : Prop :=
  executionMode compatible = .simultaneous ∨ capsOk monthLen r

theorem convivio_partial_cap_eq_single_max : convivioCap true = maxConvivioDays := rfl

/-- Source: Lei 166/1999 [anexo] art. 197 f) (vigor 1900-01-01). Single measure for a muito grave infraction:
suspension of convívio, partial whenever possible, ≤ one week. -/
def art197fOk (days : Nat) : Prop := days ≤ 7

theorem aggregate_total_cap_below_single_measure :
    art197fOk 7 ∧ ∀ (m : Nat) (r : Runs), r.convivioPartial = false → capsOk m r → r.convivioDays ≤ 3 := by
  refine ⟨by unfold art197fOk; omega, ?_⟩
  intro m r hp h
  have := h.2.1
  simp [convivioCap, hp] at this
  exact this

theorem two_maximal_f_exceed_cap (monthLen : Nat) (hm : 0 < monthLen) (r : Runs)
    (h : r.allActivitiesDays = 2 * maxAllActivities monthLen) : ¬ capsOk monthLen r := by
  intro hc
  have := hc.2.2.1
  unfold maxAllActivities at *
  omega

/-! ## Art. 215 — who may access the register -/

inductive Requester
  | titular | defensor | parent | legalRep | thirdParty | magistrate | reinsercao | authorizedEntity
  deriving DecidableEq, Repr

/-- Factual conditions of art. 215 left to proof or judgment. -/
structure AccessFacts where
  titularAbsentOrUnable : Bool   -- c) comprovada ausência ou impossibilidade
  inNameAndInterest : Bool       -- c) em nome e no interesse do titular
  forTutelaryProceedings : Bool  -- d) instrução de processo tutelar educativo
  requestedByDirectors : Bool    -- e) solicitação dos órgãos dirigentes
  forIndividualDossier : Bool    -- e) instrução do dossier individual
  authorizedByMinister : Bool    -- f) autorização do Ministro da Justiça
  researchOrStatistics : Bool    -- f) investigação científica ou estatística

/-- Source: Lei 166/1999 [anexo] art. 215 (vigor 1900-01-01). Closed list of who may access the register;
`age` is the titular's age in completed years. -/
def mayAccess (r : Requester) (age : Nat) (f : AccessFacts) : Bool :=
  match r with
  | .titular | .defensor => true
  | .parent | .legalRep => decide (age < 18)
  | .thirdParty => decide (age ≥ 18) && f.titularAbsentOrUnable && f.inNameAndInterest
  | .magistrate => f.forTutelaryProceedings
  | .reinsercao => f.requestedByDirectors && f.forIndividualDossier
  | .authorizedEntity => f.authorizedByMinister && f.researchOrStatistics

theorem representation_partition (age : Nat) (f : AccessFacts)
    (hc : f.titularAbsentOrUnable = true ∧ f.inNameAndInterest = true) :
    (mayAccess .parent age f = true) ≠ (mayAccess .thirdParty age f = true) := by
  simp [mayAccess, hc.1, hc.2]
  omega

/-! ## Art. 217 — certificate -/

inductive Applicant | publicEntity | privateParty
  deriving DecidableEq, Repr

inductive RequestForm | requisicao | requerimento
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 217 n.º 2 (vigor 2015-02-14). Requisição for public entities, requerimento
for private ones; the certificate is sufficient proof of the measure applied (n.º 2) and transcribes the whole live
register (n.º 3); issued by the DGAJ (n.º 1). -/
def requestForm : Applicant → RequestForm
  | .publicEntity => .requisicao
  | .privateParty => .requerimento

/-- Source: Lei 166/1999 [anexo] art. 217 n.º 5 (vigor 2015-02-14). Without a platform able to issue it at the
court or reinserção service, the certificate for a tutelary proceeding or individual dossier must be sent within
at most 10 days (counted here from the request). With a platform, n.º 5 sets no limit. -/
def sendingTimely (platformAvailable : Bool) (requestDay sendDay : Date) : Prop :=
  platformAvailable = true ∨ sendDay ≤ requestDay.addDays 10

/-! ## Art. 218 — consultation -/

/-- Source: Lei 166/1999 [anexo] art. 218 (vigor 2015-02-14). Without an IT application, consultation of the full
register is for the titular and, until 18, parents or legal representative, on request to the diretor-geral da
Administração da Justiça. Returns `none` when an IT application exists (the article does not apply). -/
def consultaAllowed (itApplication : Bool) (r : Requester) (age : Nat) (addressedToDG : Bool) : Option Bool :=
  if itApplication then none
  else some (addressedToDG &&
    match r with
    | .titular => true
    | .parent | .legalRep => decide (age < 18)
    | _ => false)

/-! ## Art. 219 — correction -/

/-- Source: Lei 166/1999 [anexo] art. 219 n.º 1 (vigor 1900-01-01). Right to update, correct, complete or suppress:
titular, or parents / legal representative until 18, by written request to the controller. -/
def correctionRight (r : Requester) (age : Nat) (writtenToController : Bool) : Bool :=
  writtenToController &&
    match r with
    | .titular => true
    | .parent | .legalRep => decide (age < 18)
    | _ => false

/-- Source: Lei 166/1999 [anexo] art. 219 n.º 2 (vigor 1900-01-01). Data are incorrect or unduly registered when
they do not conform to the court's communication. -/
def incorrectData {α : Type} [DecidableEq α] (registered communicated : α) : Bool :=
  registered != communicated

/-! ## Art. 220 — cancellation -/

/-- Same day and month `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: Lei 166/1999 [anexo] art. 220 n.º 1 n.º 2 (vigor 1900-01-01). Cancellation date: two years after
cessation / extinction of the measure, or the titular's 21st birthday, whichever comes first. -/
def cancellationDate (cessation birth : Date) : Date :=
  let a := addYears cessation 2
  let b := addYears birth 21
  if a ≤ b then a else b

/-- Source: Lei 166/1999 [anexo] art. 220 n.º 1 n.º 2 (vigor 1900-01-01). The information is still in the register. -/
def stillRegistered (cessation birth today : Date) : Prop :=
  today < cancellationDate cessation birth

theorem cancellation_by_21 (cessation birth : Date) :
    cancellationDate cessation birth ≤ addYears birth 21 := by
  unfold cancellationDate
  dsimp only
  split
  · assumption
  · show (addYears birth 21).key ≤ (addYears birth 21).key; exact Nat.le_refl _

theorem cancellation_within_two_years (cessation birth : Date) :
    cancellationDate cessation birth ≤ addYears cessation 2 := by
  unfold cancellationDate
  dsimp only
  split
  · show (addYears cessation 2).key ≤ (addYears cessation 2).key; exact Nat.le_refl _
  · rename_i h
    show (addYears birth 21).key ≤ (addYears cessation 2).key
    have : ¬ (addYears cessation 2).key ≤ (addYears birth 21).key := h
    omega

/-- Source: Lei 166/1999 [anexo] art. 220 n.º 2 (vigor 1900-01-01). Age-level view: nothing is in the register
from the 21st birthday on. -/
def registeredAtAge (age : Nat) : Prop := age < 21

theorem third_party_window (age : Nat) (f : AccessFacts)
    (h : mayAccess .thirdParty age f = true) (hr : registeredAtAge age) : 18 ≤ age ∧ age < 21 := by
  simp [mayAccess] at h
  unfold registeredAtAge at hr
  omega

end Law.Acts.Lei_166_1999.P028
