import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting

/-!
# DL 112/2017 (inland aquatic resources) — batch 014: special licences, non-commercial aquaculture,
# coimas, procedure, transitional rules

## Articles formalized ([decreto])
59 (validity of special fishing licences; revocation of the pesqueira fixa licence without indemnity),
61 (comunicação prévia com prazo for non-commercial aquaculture / captivity: documents, 45-day period,
outcome, one resubmission within 60 days, start of the period after AIA / AIncA / TURH),
62 (duration caps 3 / 5 years / project, lease cap, renewal request ≥ 30 days before the end, 30-day
decision, tacit approval), 63 (extinction of the permission, 30-day cure), 64 (transmission and
alteration only for technical / scientific units, 30-day decision), 67 (the 23 contra-ordenações and their
five coima frames, negligence, attempt), 70 (contents of the auto de notícia, 5-day remittance),
71 (20-day proposal), 72 (10 / 30 / 60 % split of coimas), 73 (allocation to the Fundo Florestal Permanente:
≤ 20 % and ≤ 400 000 €), 74 (seizure, restitution, loss after two months), 77, 78, 79, 82, 83, 84 n.ºs 2, 5, 6,
85 (transitional periods counted from the entry into force).
Triaged: 68 (reference-only).

## Modelling choices and readings
* Money in cents (`Nat`, as in `Law.Coimas`). Deadlines in days are day numbers (`Date.toDays`), periods
  counted in calendar days from the trigger (start day excluded, CC art. 279 b)); the statute does not
  say which counting regime applies. Periods in months / years use `Law.Prazos.addMonths` (CC 279 c)).
* Entry into force: art. 88 "no dia seguinte após a sua publicação"; publication 2017-09-06 (DR header in
  the DB), hence 2017-09-07.
* Art. 59 n.º 1 a): the ZPL / ZPP validity comes from the management plan (input). b) "três anos" from
  issue. c) "ano civil": the licence ends on 31 December of the year of issue.
* Art. 61: opinions are an input (`Opinion`); the 45-day period has elapsed or not (input). The n.º 2/4
  wording "o ICNF, I. P., e nenhuma das entidades competentes" treats ICNF as distinct from the
  "entidades competentes em razão da matéria" of n.º 5. Under that reading an unfavourable opinion of
  ICNF alone neither habilitates (n.º 4) nor extinguishes the procedure (n.º 5): the outcome is not
  stated (`Outcome.unspecified`), and the one-time resubmission of n.º 6 is then unavailable
  (`icnf_only_objection_unspecified`, `icnf_only_no_resubmission`). Noted, not claimed as a finding:
  it depends on ICNF not being one of the "entidades competentes".
* Art. 61 n.º 3: project not required for autoconsumo, didactic or ornamental captivity units; we apply
  the exception by purpose (the text says "unidades de detenção").
* Art. 62: n.ºs 1–2 caps ("até três anos", "até 5 anos") on a requested end date; n.º 4 lease cap;
  n.º 5 "até 30 dias antes do fim": filing day + 30 ≤ end day. `renewal_calendar_no_gap`: with calendar
  days a timely request is always decided (or tacitly granted, n.º 7) by the end of the permission.
  `renewal_cpa_gap`: if the 30-day decision period of n.º 6 is counted under CPA art. 87 (business days),
  a request filed on the last allowed day is tacitly granted ≥ 10 days after the permission lapsed.
  Noted (depends on the counting regime, which the act does not state).
* Art. 63 is ambiguous on whether the 30-day cure applies to every ground or only to breaches of
  conditions; both readings encoded, `ext63_readings_differ` gives exactly the cases where they part
  (alterations made and cured within 30 days).
* Art. 64 n.º 3 sets a 30-day decision period but, unlike art. 62 n.º 7, no tacit consequence (note).
* Art. 67: the five paragraph lists of alíneas are transcribed literally; `partition` checks that each of
  a)–w) is in exactly one of n.ºs 2–6. n.ºs 3 and 4 have one frame for both kinds of person.
  `frames_within_rgco`: every frame (and every halved negligence frame) lies within RGCO art. 17
  (`Law.Coimas.rgcoMinNat` … `rgcoNegMaxLeg`). n.º 8 "especialmente atenuada" uses RGCO art. 18 n.º 3
  (`Law.Coimas.attenAllows`). n.º 9 halves both limits. Attempt and negligence are not combined.
* Art. 70 n.º 6: the five days for the remittance count from the facts; see Findings for the autos
  of n.º 4.
* Art. 72: percentages only; the act does not say how cents are rounded.
* Art. 73: "até à percentagem máxima anual de 20 % e até ao máximo de 400 000 €": both caps apply;
  the euro cap binds iff the yearly revenue exceeds 2 000 000 € (`ffp_euro_cap_binds_iff`).
* Art. 82 n.ºs 1 and 3: licences valid at entry into force remain valid until 2017-12-31 (literal
  reading, whatever their own term). All these transitional periods: `transitional_status_at_snapshot`.

## Findings
* `remit_impossible`: depends on the reading. By art. 70 n.º 6, «O auto de notícia é remetido ao
  ICNF, I. P., pela entidade fiscalizadora, no prazo de cinco dias após a ocorrência do facto
  ilícito».
  - n.º 6 applies to every auto, since it makes no distinction: for one raised under n.º 4
    (knowledge «por denúncia ou constatação própria») more than five days after the facts, no
    remittance date can meet the deadline;
  - n.º 6 applies only to the autos of n.º 1, raised when the agents of the «entidade fiscalizadora»
    see the infraction. N.º 4 speaks of «A autoridade ou agente de autoridade» and applies to its
    autos only «o disposto no n.º 2, com as necessárias adaptações»: the deadline can be met. No
    defect.

## Left out
* Art. 61 n.ºs 8–9, 70 n.ºs 1, 3, 5, 74 n.º 1 a)–d), 84 n.ºs 1, 3, 4: organisational or evidential.
* Art. 68 (sanções acessórias by reference to Lei 7/2008 art. 32): triaged reference-only.
-/

namespace Law.Acts.DL_112_2017.P014

open Law Law.Date

/-- Source: DL 112/2017 [decreto] art. 88 (vigor 1900-01-01). "entra em vigor no dia seguinte após a sua
publicação" (published 2017-09-06), i.e. 2017-09-07. -/
def entryIntoForce : Date := ⟨2017, 9, 7⟩

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-! ## Art. 59 — validity of special fishing licences -/

inductive SpecialLicence | zplZpp | pesqueiraFixa | especieRelevante
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 59 n.º 1 a)–c) (vigor 1900-01-01). Last day of validity: ZPL/ZPP
per the management plan (`pgeEnd`); pesqueira fixa three years; relevant species the calendar year. -/
def licenceEnd (l : SpecialLicence) (issue pgeEnd : Date) : Date :=
  match l with
  | .zplZpp => pgeEnd
  | .pesqueiraFixa => Law.Prazos.addMonths issue 36
  | .especieRelevante => ⟨issue.y, 12, 31⟩

/-- Source: DL 112/2017 [decreto] art. 59 n.º 2 (vigor 1900-01-01). ICNF may revoke before the term only
the pesqueira fixa licence, on an alteration threatening sustainability, with grounds. -/
def mayRevoke (l : SpecialLicence) (threatToStocks reasoned : Bool) (today term : Date) : Bool :=
  l == .pesqueiraFixa && threatToStocks && reasoned && decide (today < term)

/-- Source: DL 112/2017 [decreto] art. 59 n.º 2 (vigor 1900-01-01). "sem que o titular tenha direito a
qualquer indemnização". -/
def revocationIndemnity : Nat := 0

/-- Cliff of "ano civil": a species licence issued on 31 December lasts one day, one issued on
1 January the whole year, at the same price. -/
theorem species_licence_cliff (y : Nat) :
    licenceEnd .especieRelevante ⟨y, 12, 31⟩ ⟨0, 1, 1⟩ = ⟨y, 12, 31⟩ ∧
    licenceEnd .especieRelevante ⟨y, 1, 1⟩ ⟨0, 1, 1⟩ = ⟨y, 12, 31⟩ := ⟨rfl, rfl⟩

/-! ## Art. 61 — comunicação prévia com prazo -/

inductive Purpose | ornamental | didatico | tecnico | cientifico | autoconsumo
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 61 n.ºs 1, 3 (vigor 1900-01-01). Project (memória descritiva and
drawings) required except for autoconsumo, didactic or ornamental purposes. -/
def projectRequired : Purpose → Bool
  | .autoconsumo | .didatico | .ornamental => false
  | .tecnico | .cientifico => true

/-- Source: DL 112/2017 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Communication complete: ICNF model,
animal-health declaration, project where required. -/
def communicationComplete (p : Purpose) (model healthDecl project : Bool) : Bool :=
  model && healthDecl && (!projectRequired p || project)

/-- Source: DL 112/2017 [decreto] art. 61 n.º 2 (vigor 1900-01-01). 45 days. -/
def silencePeriod : Nat := 45

/-- Source: DL 112/2017 [decreto] art. 61 n.ºs 2, 7 (vigor 1900-01-01). Last day of the 45-day period:
from the presentation, or, where AIA / AIncA / TURH is needed, from the day after the DIA, the AIncA decision
or the title (`assessmentDay`). Day numbers. -/
def silenceEnd (presentation : Nat) (assessmentDay : Option Nat) : Nat :=
  match assessmentDay with
  | none => presentation + silencePeriod
  | some d => d + silencePeriod

inductive Opinion | none | favourable | unfavourable
  deriving DecidableEq, Repr

inductive Outcome | pending | awaitingProof | habilitated | extinct | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 61 n.ºs 2, 4, 5 (vigor 1900-01-01). Any unfavourable opinion of a
competent entity extinguishes the procedure (n.º 5); with no unfavourable opinion of ICNF or of any entity
within the period, the interested party may start once it holds proof of submission and payment (n.º 4).
An unfavourable opinion of ICNF alone has no stated consequence. -/
def outcome (elapsed : Bool) (icnf : Opinion) (others : List Opinion) (proof : Bool) : Outcome :=
  if others.any (· == .unfavourable) then .extinct
  else if icnf == .unfavourable then .unspecified
  else if !elapsed then .pending
  else if proof then .habilitated else .awaitingProof

/-- Source: DL 112/2017 [decreto] art. 61 n.º 6 (vigor 1900-01-01). After extinction under n.º 5, one new
communication, within 60 days of the notification of the extinction. -/
def mayResubmit (o : Outcome) (priorResubmissions notification filed : Nat) : Bool :=
  o == .extinct && priorResubmissions == 0 && decide (filed ≤ notification + 60)

theorem icnf_only_objection_unspecified (e p : Bool) (others : List Opinion)
    (h : others.any (· == .unfavourable) = false) :
    outcome e .unfavourable others p = .unspecified := by
  simp [outcome, h]

theorem icnf_only_no_resubmission (e p : Bool) (others : List Opinion)
    (h : others.any (· == .unfavourable) = false) (k n f : Nat) :
    mayResubmit (outcome e .unfavourable others p) k n f = false := by
  simp [mayResubmit, icnf_only_objection_unspecified e p others h]

/-! ## Art. 62 — duration and renewal of the permission -/

/-- Source: DL 112/2017 [decreto] art. 62 n.ºs 1–4 (vigor 2017-09-07). Latest end of the permission:
autoconsumo 3 years, didactic / ornamental 5 years, technical / scientific the project end; never after the
lease end (n.º 4). -/
def permissionMaxEnd (p : Purpose) (start projectEnd : Date) (leaseEnd : Option Date) : Date :=
  let cap := match p with
    | .autoconsumo => Law.Prazos.addMonths start 36
    | .didatico | .ornamental => Law.Prazos.addMonths start 60
    | .tecnico | .cientifico => projectEnd
  match leaseEnd with
  | none => cap
  | some l => dmin cap l

/-- Source: DL 112/2017 [decreto] art. 62 n.º 5 (vigor 2017-09-07). Renewal requested "até 30 dias antes
do fim do prazo da permissão" (day numbers). -/
def renewalTimely (filed endDay : Nat) : Bool := decide (filed + 30 ≤ endDay)

/-- Source: DL 112/2017 [decreto] art. 62 n.ºs 6–7 (vigor 2017-09-07). ICNF decides within 30 days
(counting function `cnt start n` = last day); without a decision by then the renewal is deemed granted. -/
def renewalGranted (cnt : Nat → Nat → Nat) (filed today : Nat) (decision : Option Bool) : Bool :=
  match decision with
  | some d => d
  | none => decide (cnt filed 30 < today)

/-- With calendar days, every timely request is decided or tacitly granted by the permission's last day. -/
theorem renewal_calendar_no_gap (filed endDay : Nat) (h : renewalTimely filed endDay = true) :
    (fun s n => s + n) filed 30 ≤ endDay := by
  simp [renewalTimely] at h; simp; omega

/-- Counted under CPA art. 87 (business days), the decision period of a request filed on the last
allowed day ends at least 10 days after the permission's last day, whatever the holiday calendar. -/
theorem renewal_cpa_gap (C : Law.Prazos.Cal) (filed endDay : Nat) (h : filed + 30 = endDay) :
    endDay + 10 ≤ Law.Prazos.cpaEnd C false filed 30 := by
  have := Law.Prazos.cpa_weekend_floor C filed 30 (by decide)
  omega

/-! ## Art. 63 — extinction of the permission -/

/-- Source: DL 112/2017 [decreto] art. 63 (vigor 1900-01-01). Reading A: the 30-day cure after notice
applies to every ground (alterations and breaches of ICNF conditions). -/
def extinctA (altered breach notified restoredWithin30 : Bool) : Bool :=
  (altered || breach) && notified && !restoredWithin30

/-- Source: DL 112/2017 [decreto] art. 63 (vigor 1900-01-01). Reading B: alterations extinguish at once;
the cure applies only to breaches of conditions. -/
def extinctB (altered breach notified restoredWithin30 : Bool) : Bool :=
  altered || (breach && notified && !restoredWithin30)

theorem ext63_readings_differ (a b n r : Bool) :
    extinctA a b n r ≠ extinctB a b n r ↔ a = true ∧ (n = false ∨ r = true) := by
  cases a <;> cases b <;> cases n <;> cases r <;> decide

/-! ## Art. 64 — transmission and structural / functional alteration -/

/-- Source: DL 112/2017 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Only technical or scientific units. -/
def transferOrAlterationAllowed : Purpose → Bool
  | .tecnico | .cientifico => true
  | _ => false

/-- Source: DL 112/2017 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Applicant informed within 30 days. -/
def art64DecisionDeadline (request : Nat) : Nat := request + 30

/-! ## Art. 67 — contra-ordenações and coimas -/

inductive Al | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w
  deriving DecidableEq, Repr

def allAl : List Al := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q, .r, .s, .t,
  .u, .v, .w]

theorem allAl_complete (x : Al) : x ∈ allAl := by cases x <;> decide

/-- Source: DL 112/2017 [decreto] art. 67 n.º 2 (vigor 1900-01-01). Alíneas e), r), u). -/
def list2 : List Al := [.e, .r, .u]
/-- Source: DL 112/2017 [decreto] art. 67 n.º 3 (vigor 1900-01-01). Alínea v). -/
def list3 : List Al := [.v]
/-- Source: DL 112/2017 [decreto] art. 67 n.º 4 (vigor 1900-01-01). Alíneas a), b), c), d), j), k). -/
def list4 : List Al := [.a, .b, .c, .d, .j, .k]
/-- Source: DL 112/2017 [decreto] art. 67 n.º 5 (vigor 1900-01-01). Alíneas f), g), h), i), q), s), t). -/
def list5 : List Al := [.f, .g, .h, .i, .q, .s, .t]
/-- Source: DL 112/2017 [decreto] art. 67 n.º 6 (vigor 1900-01-01). Alíneas l), m), n), o), p), w). -/
def list6 : List Al := [.l, .m, .n, .o, .p, .w]

/-- Each of the 23 offences of n.º 1 is in exactly one of n.ºs 2–6. -/
theorem partition :
    allAl.all (fun x => ([list2, list3, list4, list5, list6].filter (fun L => x ∈ L)).length == 1) := by
  decide

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 67 n.ºs 2–6 (vigor 1900-01-01). Coima frame in cents:
n.º 2 25–100 € / 50–200 €; n.º 3 100–2 000 €; n.º 4 150–2 000 €; n.º 5 500–3 740 € / 2 500–25 000 €;
n.º 6 2 000–3 740 € / 5 000–44 800 € (singular / coletiva). -/
def frame (x : Al) (p : Person) : Frame :=
  if x ∈ list2 then (if p = .singular then ⟨2500, 10000⟩ else ⟨5000, 20000⟩)
  else if x ∈ list3 then ⟨10000, 200000⟩
  else if x ∈ list4 then ⟨15000, 200000⟩
  else if x ∈ list5 then (if p = .singular then ⟨50000, 374000⟩ else ⟨250000, 2500000⟩)
  else (if p = .singular then ⟨200000, 374000⟩ else ⟨500000, 4480000⟩)

/-- Source: DL 112/2017 [decreto] art. 67 n.º 9 (vigor 1900-01-01). Negligence halves both limits. -/
def negFrame (fr : Frame) : Frame := ⟨fr.lo / 2, fr.hi / 2⟩

/-- Source: DL 112/2017 [decreto] art. 67 n.ºs 2–6, 8, 9 (vigor 1900-01-01). Admissible coima `c` (cents):
within the frame (halved for negligence); an attempt gets the specially attenuated frame (RGCO art. 18
n.º 3, `Law.Coimas.attenAllows`). -/
def admissible (x : Al) (p : Person) (negligent attempt : Bool) (c : Nat) : Prop :=
  let fr := if negligent then negFrame (frame x p) else frame x p
  if attempt then Law.Coimas.attenAllows fr.lo fr.hi c else fr.lo ≤ c ∧ c ≤ fr.hi

/-- All frames, intentional and negligent, lie within the RGCO art. 17 general limits. -/
theorem frames_within_rgco (x : Al) :
    Law.Coimas.rgcoMinNat ≤ (frame x .singular).lo ∧ (frame x .singular).hi ≤ Law.Coimas.rgcoMaxNat ∧
    (frame x .coletiva).hi ≤ Law.Coimas.rgcoMaxLeg ∧
    (negFrame (frame x .singular)).hi ≤ Law.Coimas.rgcoNegMaxNat ∧
    (negFrame (frame x .coletiva)).hi ≤ Law.Coimas.rgcoNegMaxLeg := by
  cases x <;> decide

/-- Legal persons are never fined less than natural persons for the same offence. -/
theorem coletiva_ge_singular (x : Al) :
    (frame x .singular).lo ≤ (frame x .coletiva).lo ∧ (frame x .singular).hi ≤ (frame x .coletiva).hi := by
  cases x <;> decide

/-! ## Art. 70 — auto de notícia -/

/-- Source: DL 112/2017 [decreto] art. 70 n.º 2 a)–i) (vigor 1900-01-01). The nine mandatory mentions. -/
structure AutoContents where
  facts : Bool
  whenWhere : Bool
  agentsAndEvidence : Bool
  licence : Bool
  ruleViolated : Bool
  speciesAndMethod : Bool
  means : Bool
  damages : Bool
  seizures : Bool

/-- Source: DL 112/2017 [decreto] art. 70 n.ºs 2–3 (vigor 1900-01-01). Complete and signed by the agent. -/
def autoValid (a : AutoContents) (signedByAgent : Bool) : Bool :=
  a.facts && a.whenWhere && a.agentsAndEvidence && a.licence && a.ruleViolated && a.speciesAndMethod &&
  a.means && a.damages && a.seizures && signedByAgent

/-- Source: DL 112/2017 [decreto] art. 70 n.º 6 (vigor 1900-01-01). Remitted to ICNF within five
days of the occurrence of the facts (day numbers), and not before it: «no prazo de cinco dias após
a ocorrência do facto ilícito». -/
def remitTimely (occurrence sent : Nat) : Bool :=
  decide (occurrence ≤ sent) && decide (sent ≤ occurrence + 5)

/-- Facts on day 10: sent on that day or on day 15 it is in time, on day 9 or 16 it is not. -/
example : remitTimely 10 10 = true ∧ remitTimely 10 15 = true ∧
    remitTimely 10 9 = false ∧ remitTimely 10 16 = false := by decide

/-- Finding that depends on the reading: if n.º 6 also applies to the autos of n.º 4, one raised
more than five days after the facts can never be remitted in time, since it cannot be sent before it
exists. No defect if n.º 6 applies only to the autos of n.º 1. -/
theorem remit_impossible (occurrence raised : Nat) (h : occurrence + 5 < raised) :
    ∀ sent, raised ≤ sent → remitTimely occurrence sent = false := by
  intro sent hs; simp [remitTimely]; omega

/-! ## Art. 71 -/

/-- Source: DL 112/2017 [decreto] art. 71 (vigor 1900-01-01). Proposal within 20 days of the end of the
instruction. -/
def proposalDeadline (instructionEnd : Nat) : Nat := instructionEnd + 20

/-! ## Art. 72 — destination of coimas -/

inductive Recipient | autuante | icnf | estado
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 72 a)–c) (vigor 1900-01-01). Percent of the coima. -/
def sharePct : Recipient → Nat
  | .autuante => 10
  | .icnf => 30
  | .estado => 60

theorem shares_total : sharePct .autuante + sharePct .icnf + sharePct .estado = 100 := rfl

/-! ## Art. 73 — Fundo Florestal Permanente -/

/-- Source: DL 112/2017 [decreto] art. 73 (vigor 1900-01-01). Yearly allocation `a` (cents) of the revenue
`r` (cents) admissible iff ≤ 20 % of `r` and ≤ 400 000 €. -/
def ffpAllowed (r a : Nat) : Bool := decide (100 * a ≤ 20 * r) && decide (a ≤ 40000000)

/-- The euro cap is the binding one exactly when revenue exceeds 2 000 000 €. -/
theorem ffp_euro_cap_binds_iff (r : Nat) :
    ffpAllowed r 40000001 = false ∧ (ffpAllowed r (r / 5) = true ↔ r < 200000005) := by
  constructor
  · simp [ffpAllowed]
  · simp [ffpAllowed]; omega

/-! ## Art. 74 — seized objects -/

/-- Source: DL 112/2017 [decreto] art. 74 n.ºs 2–3 (vigor 1900-01-01). Restitution: objects not to be
declared lost once no longer needed as evidence; otherwise once the decision is final and they were not
declared lost. -/
def mustRestore (canBeDeclaredLost neededAsEvidence decisionFinal declaredLost : Bool) : Bool :=
  (!canBeDeclaredLost && !neededAsEvidence) || (decisionFinal && !declaredLost)

/-- Source: DL 112/2017 [decreto] art. 74 n.º 4 (vigor 1900-01-01). Lost to the State if not claimed within
two months of the notification ordering their delivery. -/
def lostByAbandonment (notification : Date) (claimed : Option Date) : Date → Bool :=
  fun today =>
    let limit := Law.Prazos.addMonths notification 2
    decide (limit < today) && match claimed with
      | none => true
      | some c => decide (limit < c)

/-! ## Arts. 77–85 — transitional periods -/

/-- Source: DL 112/2017 [decreto] art. 77 (vigor 1900-01-01). Old signs of shelter / spawning / protection
zones kept for at most five years from entry into force. -/
def oldZoneSignsEnd : Date := Law.Prazos.addMonths entryIntoForce 60

/-- Source: DL 112/2017 [decreto] art. 78 n.ºs 1–2 (vigor 1900-01-01). Old private-water signs kept, and the
art. 33 n.º 2 communication due, within 10 years. -/
def privateWatersEnd : Date := Law.Prazos.addMonths entryIntoForce 120

/-- Source: DL 112/2017 [decreto] art. 79 n.ºs 1–2 (vigor 1900-01-01). Reserved fishing zones converted
into ZPL within 10 years, keeping their signs until then. -/
def reservedZonesConversionEnd : Date := Law.Prazos.addMonths entryIntoForce 120

/-- Source: DL 112/2017 [decreto] art. 82 n.ºs 1, 3, 4 (vigor 1900-01-01). Old sport and non-resident
licences valid at entry into force last until 2017-12-31; ZPP special licences until their own term. -/
def oldLicenceEnd (zppSpecial : Bool) (ownTerm : Date) : Date :=
  if zppSpecial then ownTerm else ⟨2017, 12, 31⟩

/-- Source: DL 112/2017 [decreto] art. 83 (vigor 1900-01-01). Commercial aquaculture authorisations in force
kept for 10 years. -/
def commercialAuthEnd : Date := Law.Prazos.addMonths entryIntoForce 120

/-- Source: DL 112/2017 [decreto] art. 84 n.º 2 (vigor 1900-01-01). Art. 12 n.ºs 1–2 apply six months after
entry into force. -/
def art12Applies : Date := Law.Prazos.addMonths entryIntoForce 6

/-- Source: DL 112/2017 [decreto] art. 84 n.º 5 (vigor 1900-01-01). The pesqueira fixa licence becomes
compulsory one year after entry into force. -/
def pesqueiraLicenceCompulsory : Date := Law.Prazos.addMonths entryIntoForce 12

/-- Source: DL 112/2017 [decreto] art. 84 n.º 6 (vigor 1900-01-01). Non-resident foreign anglers may fish
in the old concessions only with a non-resident licence. -/
def mayFishOldConcession (foreignNonResident hasNonResidentLicence : Bool) : Bool :=
  !foreignNonResident || hasNonResidentLicence

/-- Source: DL 112/2017 [decreto] art. 85 n.ºs 1–2 (vigor 1900-01-01). Regulations within 90 / 120 days of
entry into force. -/
def regulationDeadline90 : Date := entryIntoForce.addDays 90
def regulationDeadline120 : Date := entryIntoForce.addDays 120

/-- At the DB snapshot (2026-12-09): art. 77's period and the art. 84–85 deadlines have run out; the 10-year
periods of arts. 78, 79 and 83 end on 2027-09-07. -/
theorem transitional_status_at_snapshot :
    oldZoneSignsEnd = ⟨2022, 9, 7⟩ ∧ oldZoneSignsEnd < snapshot ∧
    privateWatersEnd = ⟨2027, 9, 7⟩ ∧ snapshot < privateWatersEnd ∧
    reservedZonesConversionEnd = ⟨2027, 9, 7⟩ ∧ commercialAuthEnd = ⟨2027, 9, 7⟩ ∧
    art12Applies = ⟨2018, 3, 7⟩ ∧ pesqueiraLicenceCompulsory = ⟨2018, 9, 7⟩ ∧
    regulationDeadline90 = ⟨2017, 12, 6⟩ ∧ regulationDeadline120 = ⟨2018, 1, 5⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

end Law.Acts.DL_112_2017.P014
