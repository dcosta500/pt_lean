import Law.Common
import Law.Majorias.Votes
import Law.Profissoes.Ordens
import Law.Prazos.Counting

/-!
# DL 183/1998 (Estatuto da Ordem dos Biólogos), batch 007: membership, elections, assemblies,
# referendum, discipline

## Articles formalized (all `[anexo]`, vigor 1900-01-01)
* art. 7 (membros efectivos: licenciatura with ≥ half biological content covering several levels;
  training + experience ≥ 6 years; ≥ 1 year as biologist; equivalence route; EU route depends only on
  the Directive 89/48/CEE requirements),
* art. 17 g) (communication of changes within 30 working days; a)–f) are judgment duties),
* art. 20 (eligibility for organs; bastonário ≥ 10 years of practice), art. 21 (three-year mandates),
* art. 25 (one voting section per delegação regional; sections open ≥ 6 hours),
* art. 26 (right to vote; postal ballot received ≥ 72 hours before the start),
* art. 27 (renúncia / suspension of mandate for força maior; suspension ≤ 6 months),
* art. 31 (congress every three years; extraordinary congress convened by the conselho directivo),
* art. 36 (extraordinary assembleia geral: who may request it, 10 % of members),
* art. 37 (convocation ≥ 30 days before, two daily newspapers, content; postal ballots sent with it),
* art. 38 (proxy votes, ≤ 5 proxies per present member, absolute majority of valid votes),
* art. 49 (conselho regional of 7; accounts sent to the conselho directivo within 15 days),
* art. 52 (referendum: proposals by ≥ 3 % of efectivos cannot be amended), art. 53 (binding if
  turnout > half; dissolution needs 2/3 of those on the rolls),
* art. 60 (prescription 3 years; organ holders from cessation; longer criminal term; persistence),
* art. 61 (penalty scale and the conditions for each suspension), art. 66 (defence: 20 days,
  ≤ 5 witnesses per fact, ≤ 20 in all), art. 67 (allegations: 20 days), art. 68 (2/3 of all members of
  the conselho profissional e deontológico for suspension of 2–10 years; appeal to the conselho
  nacional), art. 73 (revision: grounds, absolute majority of the members of the deciding organ).
* Out-of-batch facts read in this session: art. 3 n.º 2 (seven delegações regionais), art. 6 (member
  categories), arts. 15, 16, 18 (the deontological duties referred to by art. 61), art. 62 (choice of
  penalty "em função da culpa do arguido").

## Modelling choices and readings
* Times: art. 26/37 in hours (hour indices); art. 60 in months (month indices, reusing
  `Ordens.procTerm`); arts. 49, 66, 67 in day numbers. The statute does not say whether "dias" in
  arts. 49, 66, 67 are calendar or working days: they are read as calendar days. Art. 17 g) says
  "dias úteis": counted with `Prazos.addC` over a calendar parameter `Cal` (holidays are data).
* Art. 7 n.º 3 "depende apenas": an EU national is admitted on the Directive requirements alone
  (`directiveOk`); n.ºs 1–2 are the route for everyone else. Official recognition, equivalence,
  "vários dos níveis de organização da matéria viva" and the Directive check are `Bool` inputs.
* Art. 20 n.º 1 "punição … mais grave que a advertência": the worst penalty ever imposed, with no
  time limit (the article sets none). Art. 26 "pleno exercício dos seus direitos" is a `Bool` input.
* Art. 27 "por um período nunca superior a seis meses" qualifies the suspension only, not the renúncia.
* Art. 38 "votos validamente expressos": favourable + against (blank/null votes not counted).
* Art. 53: n.º 1 counts "membros efectivos inscritos nos cadernos", n.º 2 "membros inscritos nos
  cadernos eleitorais"; the two bases are separate inputs. The approval rule for referendums other
  than dissolution is not stated in art. 53 and is left as a parameter.
* Art. 60 n.º 2 is read as applying to infractions committed while the person holds the office; while
  still in office the period has not started. Art. 61 "violação … dos deveres deontológicos consignados
  nos artigos 15.º, 16.º e 18.º" is a `Bool` (`deontological`); dolo/negligence and "consequências
  graves" are inputs. The majority for penalties other than 2–10 years' suspension is not stated in
  art. 68 and is a parameter.

## FINDINGS
None.

## Notes (not findings)
* The DB marks decreto arts. 2–4 as revoked by Lei 159/2015 (vigor 2015-10-18), while every article
  of the anexo is shown in force with vigor 1900-01-01; the anexo is formalized as shown.
* Withdrawn as a finding: art. 61 n.ºs 2–4 allow the suspension up to 6 months only for «violação
  negligente» without grave consequences, and the longer ones only where «resultem consequências
  graves», so an intentional breach without grave consequences was punished less than a negligent
  one. Lei 159/2015 replaced the whole statute: by its art. 2 it «passa a ter a redação constante do
  anexo i à presente lei», and art. 5 republished the act. The new art. 79 has another scale, and
  its n.º 4 reserves the suspension up to six months for «negligência grave ou de acentuado
  desinteresse pelo cumprimento dos deveres profissionais». The database still prints the 1998 anexo
  as in force. `dolo_without_grave_capped_at_censura` and
  `negligence_without_grave_allows_suspension` stay as properties of the 1998 text.
* `non_deontological_max_censura`: a breach of the duties to the Order (art. 17, e.g. unpaid quotas)
  can only lead to advertência or censura — consistent with the text, recorded as a consequence.
* Art. 26 n.º 2 (vote "pessoalmente ou por correspondência") vs art. 38 n.º 1 (proxy vote in the
  assembleia geral): read as art. 26 governing elections and art. 38 the other deliberations; no rule
  changes. An eligible member (art. 20) who is not "no pleno exercício dos seus direitos" may be
  elected but may not vote (art. 26) — `eligible_not_voter`.
* "míninio" in art. 36 n.º 2 is a typo in the DB text for "mínimo".

## Left out
Arts. 17 a)–f), 49 n.º 2 a)–d), f)–j) and 52 n.ºs 1–2 are competences or judgment duties without a
decidable condition; the content of the Directive 89/48/CEE requirements.
-/

namespace Law.Acts.DL_183_1998.P007

open Law.Majorias.Votes (absEff twoThirdsEff)

/-! ## Art. 7 — membros efectivos -/

/-- A candidate for admission as membro efectivo. Durations in months. -/
structure Candidate where
  practisesInPortugal : Bool
  /-- licenciatura (or higher) in the biological sciences, officially recognised in Portugal -/
  licenciatura : Bool
  bioMonths : Nat
  trainingMonths : Nat
  coversSeveralLevels : Bool
  experienceMonths : Nat
  biologistExperienceMonths : Nat
  /-- n.º 2: qualifications considered equivalent by Portuguese law or international convention -/
  equivalentByLaw : Bool
  euNational : Bool
  /-- n.º 3: requirements of Directive 89/48/CEE and its transposing act verified by the Ordem -/
  directiveOk : Bool

/-- Source: DL 183/1998 [anexo] art. 7 n.º 1 a) (vigor 1900-01-01). Licenciatura with biological content
not below half of the training time, covering several levels of organisation of living matter. -/
def reqA (c : Candidate) : Bool :=
  c.licenciatura && decide (2 * c.bioMonths ≥ c.trainingMonths) && c.coversSeveralLevels

/-- Source: DL 183/1998 [anexo] art. 7 n.º 1 b) (vigor 1900-01-01). Training plus experience ≥ 6 years. -/
def reqB (c : Candidate) : Bool := decide (c.trainingMonths + c.experienceMonths ≥ 72)

/-- Source: DL 183/1998 [anexo] art. 7 n.º 1 c) (vigor 1900-01-01). At least one year as biologist. -/
def reqC (c : Candidate) : Bool := decide (c.biologistExperienceMonths ≥ 12)

/-- Source: DL 183/1998 [anexo] art. 7 n.ºs 1, 2, 3 (vigor 1900-01-01). Admission as membro efectivo:
EU nationals only on the Directive requirements; others on n.º 1 (cumulative, practising in Portugal)
or on legal equivalence (n.º 2). -/
def admissibleEfetivo (c : Candidate) : Bool :=
  if c.euNational then c.directiveOk
  else (c.practisesInPortugal && reqA c && reqB c && reqC c) || c.equivalentByLaw

/-- Experience needed by b) and c) together, for a given training length, when all experience is as
biologist: `max 12 (72 − training)` months. -/
theorem experience_needed (c : Candidate) (h : c.biologistExperienceMonths = c.experienceMonths) :
    (reqB c && reqC c) = true ↔ c.experienceMonths ≥ max 12 (72 - c.trainingMonths) := by
  simp [reqB, reqC, h]; omega

/-- Even a six-year (or longer) degree does not dispense with the year of practice as biologist. -/
theorem long_degree_still_needs_practice (c : Candidate) (h : c.biologistExperienceMonths < 12) :
    reqC c = false := by
  simp [reqC]; omega

/-! ## Art. 17 g) — communication of changes -/

/-- Source: DL 183/1998 [anexo] art. 17 g) (vigor 1900-01-01). Last day to communicate a change of
domicile or other relevant professional change: 30 working days after the change (`C` = calendar). -/
def changeDeadline (C : Law.Prazos.Cal) (change : Nat) : Nat := Law.Prazos.addC C.biz change 30

def changeOnTime (C : Law.Prazos.Cal) (change comm : Nat) : Prop := comm ≤ changeDeadline C change

/-- Whatever the holiday calendar, the 30 working days give at least 40 calendar days. -/
theorem change_deadline_ge_40 (C : Law.Prazos.Cal) (s : Nat) : s + 40 ≤ changeDeadline C s := by
  have h1 := (Law.Prazos.bizW_bounds s 30 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) s 30
  unfold changeDeadline; omega

/-! ## Art. 61 — penalties (used by arts. 20 and 68) -/

/-- Source: DL 183/1998 [anexo] art. 61 n.º 1 (vigor 1900-01-01). The five disciplinary penalties. -/
inductive Penalty
  | advertencia | censura | suspUpTo6m | susp6mTo2y | susp2yTo10y
  deriving DecidableEq, Repr

def Penalty.rank : Penalty → Nat
  | .advertencia => 0 | .censura => 1 | .suspUpTo6m => 2 | .susp6mTo2y => 3 | .susp2yTo10y => 4

/-- Source: DL 183/1998 [anexo] art. 61 n.º 1 c)–e) (vigor 1900-01-01). Bounds of each suspension in
months (lower, upper); `none` for advertência and censura. -/
def Penalty.months : Penalty → Option (Nat × Nat)
  | .advertencia => none | .censura => none
  | .suspUpTo6m => some (0, 6) | .susp6mTo2y => some (6, 24) | .susp2yTo10y => some (24, 120)

inductive Fault | dolo | negligence
  deriving DecidableEq, Repr

structure Infraction where
  /-- violation of the deontological duties of arts. 15, 16 or 18 -/
  deontological : Bool
  fault : Fault
  /-- grave consequences for quality of life, environment or safety -/
  grave : Bool

/-- Source: DL 183/1998 [anexo] art. 61 n.ºs 2, 3, 4 (vigor 1900-01-01). Which penalty may be applied
to an infraction: c) negligent deontological violation without grave consequences; d) deontological
violation (dolo or negligence) with grave consequences; e) intentional one with grave consequences. -/
def applicable : Penalty → Infraction → Bool
  | .advertencia, _ => true
  | .censura, _ => true
  | .suspUpTo6m, i => i.deontological && i.fault == .negligence && !i.grave
  | .susp6mTo2y, i => i.deontological && i.grave
  | .susp2yTo10y, i => i.deontological && i.fault == .dolo && i.grave

/-- Not a finding: art. 61 was replaced by Lei 159/2015 (art. 2; new art. 79). In the 1998 text, an
intentional deontological violation without grave consequences is capped at censura. -/
theorem dolo_without_grave_capped_at_censura (p : Penalty) :
    applicable p ⟨true, .dolo, false⟩ = true → p.rank ≤ Penalty.censura.rank := by
  cases p <;> decide

/-- Not a finding, for the same reason. In the 1998 text, the same violation by negligence may be
punished with up to 6 months' suspension. -/
theorem negligence_without_grave_allows_suspension :
    applicable .suspUpTo6m ⟨true, .negligence, false⟩ = true ∧
    applicable .suspUpTo6m ⟨true, .dolo, false⟩ = false := by decide

/-- Breaches outside arts. 15, 16, 18 (e.g. the duties to the Order in art. 17) only lead to
advertência or censura. -/
theorem non_deontological_max_censura (p : Penalty) (f : Fault) (g : Bool) :
    applicable p ⟨false, f, g⟩ = true → p.rank ≤ Penalty.censura.rank := by
  cases p <;> cases f <;> cases g <;> decide

/-- With grave consequences, dolo opens both d) and e), negligence only d). -/
theorem grave_dolo_two_options :
    applicable .susp6mTo2y ⟨true, .dolo, true⟩ = true ∧ applicable .susp2yTo10y ⟨true, .dolo, true⟩ = true ∧
    applicable .susp2yTo10y ⟨true, .negligence, true⟩ = false := by decide

/-! ## Arts. 20, 26 — eligibility and right to vote -/

/-- Source: DL 183/1998 [anexo] art. 6 (vigor 1900-01-01). Member categories. -/
inductive Category | efetivo | graduado | estudante | honorario
  deriving DecidableEq, Repr

structure Member where
  cat : Category
  wasEfetivo : Bool
  wasGraduado : Bool
  inscricaoEmVigor : Bool
  /-- most serious disciplinary penalty ever imposed -/
  worstPenalty : Option Penalty
  plenoExercicio : Bool
  yearsPractice : Nat

def penaltyOk : Option Penalty → Bool
  | none => true
  | some p => decide (p.rank ≤ Penalty.advertencia.rank)

/-- Source: DL 183/1998 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Eligible for organs: efectivo, or
honorário who was efectivo; inscription in force; no penalty more serious than advertência. -/
def eligible (m : Member) : Bool :=
  (m.cat == .efetivo || (m.cat == .honorario && m.wasEfetivo)) && m.inscricaoEmVigor &&
    penaltyOk m.worstPenalty

/-- Source: DL 183/1998 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Bastonário: also ≥ 10 years of practice. -/
def eligibleBastonario (m : Member) : Bool := eligible m && decide (m.yearsPractice ≥ 10)

/-- Source: DL 183/1998 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Right to vote: efectivos, graduados,
honorários who were efectivos or graduados; inscription in force; full exercise of rights. -/
def mayVote (m : Member) : Bool :=
  (m.cat == .efetivo || m.cat == .graduado || (m.cat == .honorario && (m.wasEfetivo || m.wasGraduado)))
    && m.inscricaoEmVigor && m.plenoExercicio

theorem graduado_votes_never_elected (m : Member) (h : m.cat = .graduado) : eligible m = false := by
  simp [eligible, h]

theorem censured_never_eligible (m : Member) (h : m.worstPenalty = some .censura) :
    eligible m = false := by
  simp [eligible, h, penaltyOk, Penalty.rank]

/-- Eligibility does not require full exercise of rights; voting does. -/
theorem eligible_not_voter :
    ∃ m : Member, eligible m = true ∧ mayVote m = false :=
  ⟨⟨.efetivo, false, false, true, none, false, 20⟩, by decide⟩

theorem eligible_full_rights_votes (m : Member) (h : eligible m = true) (hp : m.plenoExercicio = true) :
    mayVote m = true := by
  cases hc : m.cat <;> simp_all [eligible, mayVote]

/-! ## Arts. 21, 27, 31 — mandates, renúncia, congress -/

/-- Source: DL 183/1998 [anexo] art. 21 (vigor 1900-01-01). Mandates of three years (36 months). -/
def mandateMonths : Nat := 36

def mandateEnd (start : Date) : Date := Law.Prazos.addMonths start mandateMonths

inductive MandateRequest
  | renuncia
  | suspension (months : Nat)

/-- Source: DL 183/1998 [anexo] art. 27 (vigor 1900-01-01). A request to the conselho nacional may be
accepted only for duly grounded força maior; suspension never longer than six months. -/
def requestAdmissible (forcaMaior : Bool) : MandateRequest → Bool
  | .renuncia => forcaMaior
  | .suspension k => forcaMaior && decide (0 < k ∧ k ≤ 6)

inductive Organ
  | conselhoDirectivo | conselhoNacional | conselhoFiscal | mesaAG | conselhoProfDeont
  deriving DecidableEq, Repr

/-- Source: DL 183/1998 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Ordinary congress every three years. -/
def nextOrdinaryCongressYear (last : Nat) : Nat := last + 3

/-- Source: DL 183/1998 [anexo] art. 31 n.º 1 (vigor 1900-01-01). An extraordinary congress is convened
by the conselho directivo (own initiative or on request of the conselho nacional). -/
def extraordinaryCongressValid (convener : Organ) (requestedBy : Option Organ) : Bool :=
  convener == .conselhoDirectivo &&
    (match requestedBy with | none => true | some o => o == .conselhoNacional)

/-! ## Arts. 25, 26 n.º 3, 37 — electoral assembly, postal vote, convocation -/

/-- Source: DL 183/1998 [anexo] art. 3 n.º 2 (vigor 1900-01-01). The seven delegações regionais. -/
def delegacoes : List String :=
  ["Norte", "Centro", "Lisboa e Vale do Tejo", "Alentejo", "Algarve", "Madeira", "Açores"]

/-- Source: DL 183/1998 [anexo] art. 25 n.ºs 1, 2 (vigor 1900-01-01). One voting section per delegação
regional; the convocation fixes opening hours of at least six hours (in minutes). -/
def votingSections : Nat := delegacoes.length

def openingOk (minutes : Nat) : Bool := decide (minutes ≥ 6 * 60)

theorem seven_sections : votingSections = 7 := rfl

structure PostalBallot where
  blankInnerEnvelope : Bool
  letterNameSignature : Bool
  idCopy : Bool
  /-- hour at which the mesa receives it -/
  receivedAt : Nat

/-- Source: DL 183/1998 [anexo] art. 26 n.ºs 2, 3 (vigor 1900-01-01). Postal ballot: blank inner
envelope, signed letter and ID copy, received ≥ 72 hours before the start of the assembly. -/
def postalValid (b : PostalBallot) (startHour : Nat) : Bool :=
  b.blankInnerEnvelope && b.letterNameSignature && b.idCopy && decide (b.receivedAt + 72 ≤ startHour)

structure Convocation where
  newspapers : Nat
  publishedAt : Nat   -- hour
  hasAgenda : Bool
  statesKind : Bool   -- ordinária / extraordinária
  placeDateHour : Bool
  /-- electoral assembly: postal ballots sent with it to all members, and section hours fixed -/
  ballotsSent : Bool
  sectionHoursFixed : Bool

/-- Source: DL 183/1998 [anexo] art. 37 n.ºs 1, 2, 3 (vigor 1900-01-01). Convocation by the president
of the mesa in two daily newspapers ≥ 30 days before the meeting, with agenda, kind, place, date, hour;
for elections, ballots sent with it and section hours fixed. -/
def convocationOk (c : Convocation) (meetingHour : Nat) (electoral : Bool) : Bool :=
  decide (c.newspapers ≥ 2) && decide (c.publishedAt + 30 * 24 ≤ meetingHour) && c.hasAgenda &&
    c.statesKind && c.placeDateHour && (!electoral || (c.ballotsSent && c.sectionHoursFixed))

/-- Ballots go out with the convocation, so a member has at least 27 days (648 h) to return a postal
vote, transit included. -/
theorem postal_window (c : Convocation) (s : Nat) (h : convocationOk c s true = true) :
    c.publishedAt + 648 ≤ s - 72 := by
  simp [convocationOk] at h; omega

/-! ## Art. 36 — extraordinary assembleia geral -/

inductive Requester
  | mesa | organ (o : Organ) | members (n : Nat)

/-- Source: DL 183/1998 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Convened by the mesa on its own
initiative or at the request of the conselho directivo, nacional or fiscal, or of ≥ 10 % of biologists
with inscription in force and in full rights (`base`). -/
def extraordinaryAGValid (r : Requester) (base : Nat) : Bool :=
  match r with
  | .mesa => true
  | .organ o => o == .conselhoDirectivo || o == .conselhoNacional || o == .conselhoFiscal
  | .members n => decide (10 * n ≥ base)

/-! ## Art. 38 — proxies and majority -/

/-- Source: DL 183/1998 [anexo] art. 38 n.ºs 1, 3 (vigor 1900-01-01). Each present member may represent
at most five absent members (each proxy in favour of a member with inscription in force). -/
def proxiesOk (proxies : List Nat) : Bool := proxies.all (· ≤ 5)

/-- Source: DL 183/1998 [anexo] art. 38 n.º 4 (vigor 1900-01-01). Absolute majority of valid votes. -/
def agApproved (fav against : Nat) : Bool := decide (2 * fav > fav + against)

/-- `k` present members holding five proxies each outvote `m` present members without proxies iff
`6k > m`: one-seventh of the room can carry a deliberation. -/
theorem proxy_bloc (k m : Nat) : agApproved (6 * k) m = true ↔ 6 * k > m := by
  simp [agApproved]; omega

/-! ## Art. 49 — conselho regional -/

/-- Source: DL 183/1998 [anexo] art. 49 n.º 1 (vigor 1900-01-01). President, two vice-presidents,
treasurer, secretary, two vogais. -/
def conselhoRegionalSize : Nat := 1 + 2 + 1 + 1 + 2

/-- Source: DL 183/1998 [anexo] art. 49 n.º 2 e) (vigor 1900-01-01). Accounts, budget and plans sent to
the conselho directivo within 15 days of approval by the assembleia regional. -/
def regionalReportDeadline (approval : Nat) : Nat := approval + 15

/-! ## Arts. 52, 53 — internal referendum -/

/-- Source: DL 183/1998 [anexo] art. 52 n.º 4 (vigor 1900-01-01). Proposals subscribed by ≥ 3 % of the
membros efectivos in full rights cannot be amended. -/
def unalterable (subscribers efetivos : Nat) : Bool := decide (100 * subscribers ≥ 3 * efetivos)

/-- Source: DL 183/1998 [anexo] art. 52 n.º 3 (vigor 1900-01-01). An amendment proposal: in writing, to
the conselho directivo, during the debate period, by identified members, and not against n.º 4. -/
def amendmentAdmissible (written duringDebate identified : Bool) (subscribers efetivos : Nat) : Bool :=
  written && duringDebate && identified && !unalterable subscribers efetivos

/-- Source: DL 183/1998 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Binding iff voters > half of the
membros efectivos on the rolls. -/
def binding (voters efetivosRolls : Nat) : Bool := decide (2 * voters > efetivosRolls)

/-- Source: DL 183/1998 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Dissolution: votes in favour of two
thirds of the members on the rolls. -/
def dissolutionApproved (yes rolls : Nat) : Bool := decide (3 * yes ≥ 2 * rolls)

/-- When the rolls contain only efectivos, a dissolution approval is always binding. -/
theorem dissolution_implies_binding (yes voters rolls : Nat) (hv : yes ≤ voters) (hr : 0 < rolls)
    (h : dissolutionApproved yes rolls = true) : binding voters rolls = true := by
  simp [dissolutionApproved, binding] at *; omega

/-! ## Art. 60 — prescription -/

inductive HolderStatus
  | notHolder
  | inOffice
  | ceased (month : Nat)

/-- Source: DL 183/1998 [anexo] art. 60 n.ºs 1, 2, 3 (vigor 1900-01-01). Months: 3 years from the
infraction, or from the cessation of functions for organ holders; the criminal term if longer
(`Ordens.procTerm`). `none` while the holder is still in office. -/
def prescriptionMonth (infraction : Nat) (s : HolderStatus) (crimeMonths : Nat) : Option Nat :=
  let term := Law.Profissoes.Ordens.procTerm 36 crimeMonths
  match s with
  | .notHolder => some (infraction + term)
  | .inOffice => none
  | .ceased c => some (max c infraction + term)

def prescribed (infraction : Nat) (s : HolderStatus) (crimeMonths now : Nat) : Bool :=
  match prescriptionMonth infraction s crimeMonths with
  | none => false
  | some e => decide (e ≤ now)

/-- The organ-holder rule never shortens the period. -/
theorem holder_never_earlier (i c k now : Nat) :
    prescribed i (.ceased c) k now = true → prescribed i .notHolder k now = true := by
  simp [prescribed, prescriptionMonth, Law.Profissoes.Ordens.procTerm]; omega

theorem in_office_never_prescribes (i k now : Nat) : prescribed i .inOffice k now = false := rfl

inductive Inscription | active | suspended | resigned
  deriving DecidableEq

/-- Source: DL 183/1998 [anexo] art. 60 n.º 4 (vigor 1900-01-01). Disciplinary liability persists during
suspension and after resignation for facts practised before it. -/
def liable (st : Inscription) (factBeforeResignation : Bool) : Bool :=
  match st with
  | .active => true
  | .suspended => true
  | .resigned => factBeforeResignation

/-! ## Arts. 66, 67 — defence and allegations -/

/-- Source: DL 183/1998 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Defence within 20 days of notification. -/
def defenceDeadline (notified : Nat) : Nat := notified + 20

/-- Source: DL 183/1998 [anexo] art. 66 n.º 5 (vigor 1900-01-01). At most 5 witnesses per fact and 20 in
all (`perFact` lists the witnesses offered for each fact). -/
def witnessesOk (perFact : List Nat) : Bool :=
  perFact.all (· ≤ 5) && decide (Law.Profissoes.Ordens.sumL perFact ≤ 20)

theorem sum_le_five_len (l : List Nat) (h : l.all (· ≤ 5) = true) :
    Law.Profissoes.Ordens.sumL l ≤ 5 * l.length := by
  induction l with
  | nil => simp [Law.Profissoes.Ordens.sumL]
  | cons x xs ih =>
    simp [List.all_cons] at h
    have := ih (by simpa using h.2)
    simp [Law.Profissoes.Ordens.sumL]; omega

/-- Witnesses never exceed `min (5 · facts) 20`; from five facts on, the global cap is what binds. -/
theorem witnesses_bound (l : List Nat) (h : witnessesOk l = true) :
    Law.Profissoes.Ordens.sumL l ≤ min (5 * l.length) 20 := by
  simp [witnessesOk] at h
  have := sum_le_five_len l (by simpa using h.1)
  omega

theorem global_cap_binds : witnessesOk [5, 5, 5, 5, 5] = false ∧ witnessesOk [5, 5, 5, 5] = true := by
  decide

/-- Source: DL 183/1998 [anexo] art. 67 (vigor 1900-01-01). Written allegations within 20 days of
notification, for both the interessado and the arguido. -/
def allegationsDeadline (notified : Nat) : Nat := notified + 20

/-! ## Arts. 68, 73 — judgment and revision -/

/-- Source: DL 183/1998 [anexo] art. 68 n.ºs 2, 3 (vigor 1900-01-01). Suspension of 2–10 years needs two
thirds of the votes of all members of the conselho profissional e deontológico; other penalties follow
`ordinaryOk` (rule not stated here). Appeal lies to the conselho nacional. -/
def decisionOk (p : Penalty) (fav members : Nat) (ordinaryOk : Bool) : Prop :=
  if p = .susp2yTo10y then twoThirdsEff members fav else ordinaryOk = true

def appealOrgan : Organ := .conselhoNacional

/-- Source: DL 183/1998 [anexo] art. 73 n.ºs 1, 2 (vigor 1900-01-01). Revision of a final decision, on
request of the interessado, on new facts or evidence able to change it, or when another final decision
held decisive evidence false; granted by absolute majority of the members of the deciding organ. -/
def revisionGranted (requestedByInteressado final newFactsOrEvidence evidenceDeclaredFalse : Bool)
    (fav members : Nat) : Prop :=
  requestedByInteressado = true ∧ final = true ∧ (newFactsOrEvidence = true ∨ evidenceDeclaredFalse = true) ∧
    absEff members fav

/-- The 2/3 rule for the heaviest penalty is stricter than the revision majority: any decision that can
impose it could also grant revision of it. -/
theorem heavy_penalty_majority_ge_revision (fav members : Nat) (hm : 0 < members) :
    twoThirdsEff members fav → absEff members fav := by
  unfold twoThirdsEff absEff; omega

end Law.Acts.DL_183_1998.P007
