import Law.Common
import Law.Prazos.Counting

/-!
# Lei 145/2015 (Estatuto da Ordem dos Advogados), batch 013

## Articles formalized
* Lei 145/2015 [decreto] art. 3 (transitional rules: which stages and disciplinary processes follow the new
  Statute, counting of past stage time, 31 December 2017 incompatibility deadline, mandate limits, 180-day
  adaptation of regulations, survival of old regulations) and art. 5 (entry into force 30 days after publication).
* [anexo] 6 (15-day default appeal period), 17 (loss of office, three quarters), 31 (congress every five years,
  four months' notice, organising commission within two months), 32 (extraordinary congress), 36 (convocation of
  general assemblies, 30 / 20 days, only n.º 1 essential), 40 (bastonário: 31 March report, voting rights, casting
  vote), 42 (composition of the conselho superior), 44 (competence of the conselho superior: disciplinary forum,
  ratification of suspension over two years and expulsion), 46 aa) (honorary title, 20 years), 47 (monthly meeting,
  request by absolute majority), 54 d) and p) (November report, 48-hour escusa), 60 (local assemblies, 10 lawyers),
  77 (reclamação: five days plus five), 84 (30 days to answer, suspension), 91 d) and g) (30-day duties),
  93 (authorisation to speak publicly: three working days, tacit approval, urgency), 118 (suspension of the
  prescription, cap 18 months), 122 (six-month extinction of the right of complaint, per holder), 128 (liability of
  disciplinary office-holders, two thirds of all members of the conselho superior), 132 a) (mitigating
  circumstance: more than five years without sanction), 138 (suspension of execution, one to five years,
  revocation), 142 (publicity of sanctions).

## Modelling choices and readings
* Dates use `Law.Date`; periods "dias" are counted with `Date.addDays` (start day excluded, no transfer of the end),
  months with `Law.Prazos.addMonths` (CC 279 c)). Stage time, congress intervals and suspensions are whole months.
* art. 132 a) «por um período superior a cinco anos» is five years and one day, so that input has
  the whole months and the days beyond them. The text does not say whether interrupted periods add
  up: the input is the period the caller counts.
* art. 5: "30 dias após a sua publicação" read as the 30th day after 2015-09-09 = 2015-10-09 (`entry_into_force_date`).
  art. 3 n.º 1 "após a respetiva data de entrada em vigor" is read strictly (a stage starting on 2015-10-09 itself
  stays under the old regime); n.º 5 "eleições anteriores" is read strictly as well, so an election held on the entry
  date is subject to the limits.
* art. 3 n.º 2 + art. 195 n.º 2 (18 months, read from the DB): `stage_already_expired` shows that a trainee
  inscribed 18 or more months before the entry into force had already exhausted the maximum duration on day one.
  The Statute does not say what follows from exceeding the maximum (195 n.º 8 allows a six-month extension), so this
  is a note, not a finding.
* art. 17 n.º 3 and n.º 4, art. 128 n.º 4: "três quartos dos votos dos respetivos membros" and "dois terços de todos
  os membros" are read over all members of the organ, not over the votes cast.
* art. 32 n.º 1: "depende: a) ...; b) ..." has no "ou"; `extraordinaryCongress` has a `cumulative` flag;
  `congress_readings_differ`. The disjunctive reading (either route) is the default in the comments.
* art. 60 n.º 2: whether the 10-lawyer threshold of n.º 1 also binds a region-seat municipality ("nos termos do
  número anterior") is a flag.
* art. 77 n.º 3: the five days for the grounds are read as running from the reclamação.
* art. 93: days are working-day indices. A reply communicated after the third working day comes after the tacit
  approval and is read as not undoing it. Whether the bastonário's silence on appeal (n.º 5, "no mesmo prazo") is also
  a tacit approval is not said: flag `tacitOnAppeal`; `appeal_silence_reading`.
* art. 118: the base term is a parameter; `prescriptionBase` (5 years) is taken from art. 117 n.º 1.
* art. 138 n.º 2 and 44 n.º 1 l) use the list and order of sanctions of art. 130 n.º 1 (read from the DB).
* Judgment facts (motivo justificado, distinção, jurista eminente, manifesta urgência) are `Bool` inputs.

## Findings
* `cf_member_in_instruction_not_in_judging_rules`, `former_cf_member_cs_judged`: art. 44 n.º 4 c)
  has the sections of the conselho superior «Instruir os processos em que sejam arguidos» the
  current members of the conselho fiscal, among others, but no rule of art. 44 on judging includes
  its current vogais. Of the conselho fiscal, n.º 1 c) (plenary) names only «o presidente do
  conselho fiscal, antigos presidentes do conselho fiscal», and n.º 4 d) (sections) only «os antigos
  membros». Who judges the current vogais is not claimed: art. 58 a) gives the conselhos de
  deontologia what is not given to the conselho superior, but n.º 4 c) also allows the reading that
  the conselho superior, which instructs, judges as well.

## Notes (not findings)
* `former_cf_president_overlap`: a former president of the conselho fiscal (a member of it, art. 48) is both in
  44 n.º 1 c) (plenary) and in n.º 4 d) ("antigos membros ... do conselho fiscal", sections, first instance); the
  specific mention in n.º 1 c) plausibly prevails.
* art. 122: the six-month extinction of the right of complaint does not stop any organ of the Order from
  participating the same facts (n.º 1), within the prescription of art. 117.
* `lay_members_block_128`, `advocates_cannot_alone_128`: with 22 members (art. 42), the two-thirds rule of 128 n.º 4
  needs 15 votes; the 13 lawyer members cannot reach it alone and the 9 lay members can block it.
* art. 138 n.º 1 lets the execution of an advertência be suspended, although an advertência has nothing to execute.

## Left out
Pure competence lists of arts. 40, 44, 46, 54 (except the decidable items above), the delegation rules (40 n.ºs 2–4,
46 n.º 2, 54 n.ºs 2–5), the content of the edital (142 n.º 2), art. 91 a)–c), e), f), h), i) and art. 3 n.º 3.
-/

namespace Law.Acts.Lei_145_2015.P013

open Law

/-! ## Decreto art. 5 and art. 3 — entry into force and transitional rules -/

/-- Source: Lei 145/2015 [decreto] art. 5 (vigor 1900-01-01). Publication (DR n.º 176/2015, 2015-09-09); the law
enters into force 30 days after publication. -/
def publication : Date := ⟨2015, 9, 9⟩

/-- Source: Lei 145/2015 [decreto] art. 5 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entry_into_force_date : entryIntoForce = ⟨2015, 10, 9⟩ := by
  unfold entryIntoForce publication; decide

inductive Regime | old | new
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The amendments apply to stages that start, and
to disciplinary processes instaurated, after the entry into force. -/
def regimeFor (start : Date) : Regime := if entryIntoForce < start then .new else .old

theorem start_on_entry_day_old : regimeFor ⟨2015, 10, 9⟩ = .old ∧ regimeFor ⟨2015, 10, 10⟩ = .new := by decide

/-- Source: Lei 145/2015 [anexo] art. 195 n.º 2 (vigor 1900-01-01). Maximum stage duration, 18 months counted from
inscription to the aggregation exam. -/
def stageMaxMonths : Nat := 18

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). For trainees inscribed at the entry into force,
art. 195 n.º 2 applies counting all stage time since inscription; months remaining before the maximum at month
`now` (months on one timeline, `entry` = entry into force). New-regime trainees count from inscription too. -/
def stageMonthsLeft (inscription now : Nat) : Nat := stageMaxMonths - (now - inscription)

theorem stage_already_expired (inscription entry : Nat) (h : inscription + 18 ≤ entry) :
    stageMonthsLeft inscription entry = 0 := by
  unfold stageMonthsLeft stageMaxMonths; omega

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Lawyers also registered as agentes de execução
with a new incompatibility must end it by 31 December 2017. -/
def incompatibilityDeadline : Date := ⟨2017, 12, 31⟩

def incompatibilityCured (affected : Bool) (endedOn : Option Date) : Bool :=
  !affected || match endedOn with
    | some d => decide (d ≤ incompatibilityDeadline)
    | none => false

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The mandate-renewal limits of art. 10 do not
apply to mandates resulting from elections before the entry into force of the Statute. -/
def mandateLimitsApply (election : Date) : Bool := !decide (election < entryIntoForce)

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Deadline for the general assembly to adapt the
regulations: 180 days from the entry into force. -/
def adaptationDeadline : Date := entryIntoForce.addDays 180

theorem adaptation_deadline_date : adaptationDeadline = ⟨2016, 4, 6⟩ := by
  rw [adaptationDeadline, entry_into_force_date]; decide

/-- Source: Lei 145/2015 [decreto] art. 3 n.º 7 (vigor 1900-01-01). A provision of a regulation approved under the
2005 Statute still applies until replaced, unless it is contrary to the new Statute. -/
def oldRegulationApplies (replaced contraryToNewStatute : Bool) : Bool := !replaced && !contraryToNewStatute

/-! ## Art. 6 — appeals -/

/-- Source: Lei 145/2015 [anexo] art. 6 n.º 2 (vigor 2024-04-01). Appeal period: 15 days unless the law sets
another one (`special`). -/
def appealDays (special : Option Nat) : Nat := special.getD 15

def appealInTime (special : Option Nat) (notified filed : Date) : Bool :=
  decide (filed ≤ notified.addDays (appealDays special))

/-! ## Art. 17 — loss of office -/

/-- Source: Lei 145/2015 [anexo] art. 17 n.ºs 2–4 (vigor 2024-04-01). Loss of office: unjustified lack of assiduity
or diligence, or obstruction of the organ, decided by three quarters of the votes of the members of the organ (for a
delegado: of the regional council that designated him). -/
def lossOfOffice (justifiedReason lacksAssiduity obstructs : Bool) (votesFor members : Nat) : Bool :=
  !justifiedReason && (lacksAssiduity || obstructs) && decide (4 * votesFor ≥ 3 * members)

/-! ## Art. 42 — composition of the conselho superior -/

/-- Source: Lei 145/2015 [anexo] art. 42 n.º 1 (vigor 2024-04-01). President, three vice-presidents, 18 vogais. -/
def csPresident : Nat := 1
def csVicePresidents : Nat := 3
def csVogais : Nat := 18
def csMembers : Nat := csPresident + csVicePresidents + csVogais

/-- Source: Lei 145/2015 [anexo] art. 42 n.ºs 2–4 (vigor 2024-04-01). 13 lawyers (5 Lisboa, 4 Porto, 4 other
regions), 9 non-lawyers; president and vice-presidents are always lawyers. -/
def csLawyers : Nat := 5 + 4 + 4
def csLay : Nat := 9

theorem cs_composition_consistent :
    csMembers = 22 ∧ csLawyers + csLay = csMembers ∧
    csPresident + csVicePresidents ≤ csLawyers ∧ csLawyers - (csPresident + csVicePresidents) = 9 := by decide

/-- Art. 17 n.º 3 in the conselho superior: 17 of 22 votes, so 6 members can block. -/
theorem cs_loss_of_office_threshold (v : Nat) : lossOfOffice false true false v csMembers = true ↔ 17 ≤ v := by
  simp [lossOfOffice, csMembers, csPresident, csVicePresidents, csVogais]; omega

/-! ## Arts. 31–32 — congress -/

/-- Source: Lei 145/2015 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Ordinary congress every five years. -/
def nextOrdinaryCongress (lastYear : Nat) : Nat := lastYear + 5

/-- Source: Lei 145/2015 [anexo] art. 31 n.ºs 2–3 (vigor 1900-01-01). Convocation at least four months before the
congress; the organising commission is constituted in the two months following the convocation (months). -/
def congressScheduleOk (convocation commission congress : Nat) : Prop :=
  convocation + 4 ≤ congress ∧ convocation ≤ commission ∧ commission ≤ convocation + 2

theorem commission_two_months_before (a b c : Nat) (h : congressScheduleOk a b c) : b + 2 ≤ c := by
  unfold congressScheduleOk at h; omega

/-- Source: Lei 145/2015 [anexo] art. 32 n.º 1 a)–b) (vigor 2024-04-01). Extraordinary congress: (a) deliberation of
the conselho geral on proposal of the bastonário, after hearing the conselho superior and the conselho de supervisão,
by two thirds of the votes cast by members in office; (b) request of one tenth of the lawyers with inscription in
force. `cumulative` = both required (literal "depende: a) ...; b) ..."), otherwise either suffices. -/
def extraordinaryCongress (cumulative proposal heard : Bool) (votesFor votesCast requesters inscribed : Nat) : Bool :=
  let a := proposal && heard && decide (0 < votesCast ∧ 3 * votesFor ≥ 2 * votesCast)
  let b := decide (10 * requesters ≥ inscribed)
  if cumulative then a && b else a || b

theorem congress_readings_differ :
    extraordinaryCongress false false false 0 0 1000 10000 = true ∧
    extraordinaryCongress true false false 0 0 1000 10000 = false := by decide

/-! ## Art. 36 — convocation of general assemblies -/

structure AGConvocation where
  agendaInNotice : Bool
  onPortal : Bool
  noticeDays : Nat       -- days between publication and the meeting at the seat
  budgetNoticeDays : Option Nat  -- n.º 2 communication, when the meeting is a budget/accounts one
  elections : Bool
  electronicOnly : Bool
  ballotsSent : Bool

/-- Source: Lei 145/2015 [anexo] art. 36 n.ºs 1 e 4 (vigor 1900-01-01). Only the n.º 1 formalities (portal notice
with the agenda, at least 30 days ahead) are essential for the validity of the deliberations. -/
def agDeliberationsValid (c : AGConvocation) : Bool :=
  c.agendaInNotice && c.onPortal && decide (30 ≤ c.noticeDays)

/-- Source: Lei 145/2015 [anexo] art. 36 n.ºs 2–3 (vigor 1900-01-01). Non-essential duties: budget documents
announced at least 20 days ahead; ballots sent with the notice unless voting is electronic only. -/
def agConvocationRegular (c : AGConvocation) : Bool :=
  agDeliberationsValid c &&
  (match c.budgetNoticeDays with | some d => decide (20 ≤ d) | none => true) &&
  (!c.elections || c.electronicOnly || c.ballotsSent)

theorem missing_ballots_do_not_invalidate :
    ∃ c, agDeliberationsValid c = true ∧ agConvocationRegular c = false :=
  ⟨⟨true, true, 30, none, true, false, false⟩, by decide⟩

/-! ## Art. 40 — bastonário -/

inductive Organ | congresso | assembleiaGeral | conselhoGeral | conjuntaCGCS | conselhoSuperior
  | conselhoSupervisao | conselhoFiscal | conselhoRegional | conselhoDeontologia | delegacao
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 40 n.º 1 l) (vigor 2024-04-01). The bastonário may attend every collegial
organ but votes only in the congress, the general assembly, the conselho geral and its joint meetings with the
conselho superior. -/
def bastonarioVotes : Organ → Bool
  | .congresso | .assembleiaGeral | .conselhoGeral | .conjuntaCGCS => true
  | _ => false

/-- Source: Lei 145/2015 [anexo] art. 40 n.º 1 b) (vigor 2024-04-01). Annual report to the Assembleia da República and
the Government by 31 March. -/
def reportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

inductive Outcome | approved | rejected
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 40 n.º 1 m) (vigor 2024-04-01); art. 42 n.º 1 (vigor 2024-04-01) (president of
the conselho superior). Casting vote of the presiding officer on a tie. -/
def voteWithCasting (favor contra : Nat) (chairFor : Bool) : Outcome :=
  if favor > contra then .approved else if favor < contra then .rejected
  else if chairFor then .approved else .rejected

/-! ## Art. 44 — disciplinary forum and ratification -/

/-- Source: Lei 145/2015 [anexo] art. 130 n.º 1 (vigor 1900-01-01). Disciplinary sanctions, in increasing order:
advertência, censura, multa up to the alçada of the comarca, multa above it, suspensão up to 10 years (months),
expulsão. -/
inductive Sanction | advertencia | censura | multaComarca | multaRelacao | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .multaComarca => 2 | .multaRelacao => 3
  | .suspensao _ => 4 | .expulsao => 5

/-- Source: Lei 145/2015 [anexo] art. 44 n.º 1 l) (vigor 2024-04-01). The plenary conselho superior ratifies
suspension of more than two years and expulsion. -/
def needsRatification : Sanction → Bool
  | .suspensao m => decide (24 < m)
  | .expulsao => true
  | _ => false

inductive Body | bastonario | conselhoSuperior | conselhoGeral | conselhoFiscal | supervisao
  | conselhoRegional | deontologia
  deriving DecidableEq, Repr

/-- A defendant lawyer: the body he sits or sat in, whether currently, and whether as its president. -/
structure Defendant where
  body : Body
  current : Bool
  president : Bool

/-- Source: Lei 145/2015 [anexo] art. 44 n.º 1 c) (vigor 2024-04-01). Judged by the plenary conselho superior:
bastonário and former bastonários, president and former presidents of the conselho fiscal, current members of the
conselho superior, conselho geral and (lawyer) members of the conselho de supervisão. -/
def plenaryJudges (d : Defendant) : Bool :=
  match d.body with
  | .bastonario => true
  | .conselhoFiscal => d.president
  | .conselhoSuperior | .conselhoGeral | .supervisao => d.current
  | _ => false

/-- Source: Lei 145/2015 [anexo] art. 44 n.º 4 c) (vigor 2024-04-01). Instructed by the sections: bastonário, former
bastonários and current members of the conselho superior, conselho geral, conselho fiscal and conselho de
supervisão. -/
def sectionInstructs (d : Defendant) : Bool :=
  match d.body with
  | .bastonario => true
  | .conselhoSuperior | .conselhoGeral | .conselhoFiscal | .supervisao => d.current
  | _ => false

/-- Source: Lei 145/2015 [anexo] art. 44 n.º 4 d) (vigor 2024-04-01). Instructed and judged in first instance by the
sections: former members of the conselho superior, conselho geral, conselho fiscal and conselho de supervisão, and
former or current members of the regional councils and conselhos de deontologia. -/
def sectionJudges (d : Defendant) : Bool :=
  match d.body with
  | .conselhoSuperior | .conselhoGeral | .conselhoFiscal | .supervisao => !d.current
  | .conselhoRegional | .deontologia => true
  | .bastonario => false

/-- Finding: art. 44 includes a current vogal of the conselho fiscal in the instruction by the
sections (n.º 4 c)), but in none of its rules on judging (n.os 1 c) and 4 d)). Who judges is not
claimed. -/
theorem cf_member_in_instruction_not_in_judging_rules :
    let d : Defendant := ⟨.conselhoFiscal, true, false⟩
    sectionInstructs d = true ∧ plenaryJudges d = false ∧ sectionJudges d = false := by decide

/-- The former vogais of the conselho fiscal, unlike the current ones, are in a rule on judging: the
one of the sections (art. 44 n.º 4 d)). -/
theorem former_cf_member_cs_judged : sectionJudges ⟨.conselhoFiscal, false, false⟩ = true := by decide

/-- Every other defendant instructed under n.º 4 c) is judged by the plenary. -/
theorem instructed_judged_except_cf (d : Defendant) (h : sectionInstructs d = true) :
    plenaryJudges d = true ∨ (d.body = .conselhoFiscal ∧ d.president = false) := by
  rcases d with ⟨b, c, p⟩; cases b <;> cases c <;> cases p <;> simp_all [sectionInstructs, plenaryJudges]

/-- Note: a former president of the conselho fiscal falls under both n.º 1 c) and n.º 4 d). -/
theorem former_cf_president_overlap :
    plenaryJudges ⟨.conselhoFiscal, false, true⟩ = true ∧ sectionJudges ⟨.conselhoFiscal, false, true⟩ = true := by
  decide

/-! ## Art. 46 aa), art. 47 — conselho geral -/

/-- Source: Lei 145/2015 [anexo] art. 46 n.º 1 aa) (vigor 2024-04-01). Honorary title: left the profession after at
least 20 years of distinguished practice and an eminent jurist. -/
def honoraryEligible (leftPractice distinguished eminent : Bool) (yearsPractice : Nat) : Bool :=
  leftPractice && distinguished && eminent && decide (20 ≤ yearsPractice)

/-- Source: Lei 145/2015 [anexo] art. 47 (vigor 1900-01-01). The bastonário convenes the conselho geral on his own
initiative or at the written request of the absolute majority of its members; at least once a month. -/
def cgMustConvene (requesters members : Nat) (writtenRequest : Bool) : Bool :=
  writtenRequest && decide (2 * requesters > members)

def cgMonthlyOk (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-! ## Art. 54 — conselho regional -/

/-- Source: Lei 145/2015 [anexo] art. 54 n.º 1 p) (vigor 1900-01-01). The appointed lawyer must ask to be excused
within 48 hours of the notification of the appointment or of the supervening fact. -/
def escusaInTime (hoursSinceTrigger : Nat) : Bool := decide (hoursSinceTrigger ≤ 48)

/-- Source: Lei 145/2015 [anexo] art. 54 n.º 1 d) (vigor 1900-01-01). Annual reports to the conselho geral in
November. -/
def regionalReportMonthOk (month : Nat) : Bool := month == 11

/-! ## Art. 60 — local assemblies -/

/-- Source: Lei 145/2015 [anexo] art. 60 n.ºs 1–2 (vigor 1900-01-01). A local assembly functions in a municipality
that is not a region seat with at least 10 inscribed lawyers; in a region seat, if the regional assembly so
deliberates (`thresholdInSeat`: whether the 10-lawyer minimum also applies there). -/
def localAssembly (regionSeat regionalDecision thresholdInSeat : Bool) (lawyers : Nat) : Bool :=
  if regionSeat then regionalDecision && (!thresholdInSeat || decide (10 ≤ lawyers))
  else decide (10 ≤ lawyers)

/-! ## Art. 77 — reclamação during searches -/

/-- Source: Lei 145/2015 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Grounds within five days (from the reclamação);
the judge forwards them to the president of the Relação within an equal period (from receipt). -/
def reclamacaoTimely (groundsDay forwardedDay : Nat) : Prop :=
  groundsDay ≤ 5 ∧ groundsDay ≤ forwardedDay ∧ forwardedDay ≤ groundsDay + 5

theorem reclamacao_reaches_relacao (g f : Nat) (h : reclamacaoTimely g f) : f ≤ 10 := by
  unfold reclamacaoTimely at h; omega

/-! ## Art. 84 — verification of incompatibilities -/

/-- Source: Lei 145/2015 [anexo] art. 84 n.ºs 1–2 (vigor 1900-01-01). The conselho geral may suspend the inscription
if the lawyer (not a third party) does not provide the requested information within 30 days of receipt. -/
def mayDeliberateSuspension (askedToLawyer provided : Bool) (daysSinceReceipt : Nat) : Bool :=
  askedToLawyer && !provided && decide (30 < daysSinceReceipt)

/-! ## Art. 91 — duties towards the Order -/

/-- Source: Lei 145/2015 [anexo] art. 91 d) (vigor 1900-01-01). On a supervening incompatibility: stop practising
immediately (day 0) and request suspension of the inscription within 30 days. -/
def supervenientIncompatibilityOk (stoppedOnDay requestedOnDay : Nat) : Bool :=
  stoppedOnDay == 0 && decide (requestedOnDay ≤ 30)

/-- Source: Lei 145/2015 [anexo] art. 91 g) (vigor 1900-01-01). Change of office communicated within 30 days. -/
def officeChangeOk (days : Nat) : Bool := decide (days ≤ 30)

/-! ## Art. 93 — public statements on pending matters -/

inductive Reply | approve | refuse
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 93 n.º 4 (vigor 1900-01-01). The request is decided within three working days;
without a reply communicated in that period it is tacitly approved. `reply` = working day of communication and
content. -/
def presidentAuthorizes : Option (Nat × Reply) → Bool
  | some (d, r) => if d ≤ 3 then r == .approve else true
  | none => true

/-- Source: Lei 145/2015 [anexo] art. 93 n.º 5 (vigor 1900-01-01). Against a refusal, appeal to the bastonário, who
decides in the same period; whether his silence counts as approval is the flag `tacitOnAppeal`. -/
def authorizedAfterAppeal (tacitOnAppeal : Bool) (first : Option (Nat × Reply))
    (appeal : Option (Nat × Reply)) : Bool :=
  presidentAuthorizes first ||
  match appeal with
  | some (d, r) => if d ≤ 3 then r == .approve else tacitOnAppeal
  | none => tacitOnAppeal

theorem appeal_silence_reading :
    authorizedAfterAppeal true (some (1, .refuse)) none = true ∧
    authorizedAfterAppeal false (some (1, .refuse)) none = false ∧
    presidentAuthorizes none = true := by decide

/-- Source: Lei 145/2015 [anexo] art. 93 n.º 6 (vigor 1900-01-01). In manifest urgency the lawyer may answer without
authorisation, informing the president within five working days. -/
def urgentStatementOk (manifestUrgency restrained : Bool) (informedOnWorkingDay : Nat) : Bool :=
  manifestUrgency && restrained && decide (informedOnWorkingDay ≤ 5)

/-! ## Arts. 118, 122 — prescription and complaint -/

/-- Source: Lei 145/2015 [anexo] art. 117 n.º 1 (vigor 1900-01-01). Normal prescription term: five years (months). -/
def prescriptionBase : Nat := 60

/-- Source: Lei 145/2015 [anexo] art. 118 n.ºs 1–3 (vigor 1900-01-01). Suspension while the process awaits a
criminal accusation/pronúncia (a) or is pending after notification of the accusation (b), capped at 18 months; the
term runs again when the cause ends. Months of suspension per period. -/
def suspensionCounted (periods : List Nat) : Nat := min periods.sum 18

def prescriptionMonth (base : Nat) (periods : List Nat) : Nat := base + suspensionCounted periods

theorem prescription_bound (periods : List Nat) :
    prescriptionMonth prescriptionBase periods ≤ 78 := by
  unfold prescriptionMonth suspensionCounted prescriptionBase; omega

theorem suspension_cap_binds : prescriptionMonth prescriptionBase [12, 12] = 78 := by decide

/-- Source: Lei 145/2015 [anexo] art. 122 n.ºs 3–4 (vigor 2024-04-01). The right of complaint is extinguished six
months after the holder learnt of the facts, counted separately for each holder. -/
def complaintInTime (knowledge filing : Date) : Bool := decide (filing ≤ Law.Prazos.addMonths knowledge 6)

def holdersInTime (holders : List (Date × Date)) : List Bool := holders.map (fun h => complaintInTime h.1 h.2)

theorem complaint_example :
    complaintInTime ⟨2024, 8, 31⟩ ⟨2025, 2, 28⟩ = true ∧ complaintInTime ⟨2024, 8, 31⟩ ⟨2025, 3, 1⟩ = false := by
  decide

/-! ## Art. 128 — liability of disciplinary office-holders -/

/-- Source: Lei 145/2015 [anexo] art. 128 n.º 4 (vigor 1900-01-01). Instituting proceedings against, or sanctioning,
holders of the jurisdictional organs needs two thirds of all members of the conselho superior. -/
def jurisdictionalDiscipline (votesFor : Nat) : Bool := decide (3 * votesFor ≥ 2 * csMembers)

theorem advocates_cannot_alone_128 : jurisdictionalDiscipline csLawyers = false ∧
    jurisdictionalDiscipline 15 = true ∧ jurisdictionalDiscipline 14 = false := by decide

theorem lay_members_block_128 : jurisdictionalDiscipline (csMembers - csLay) = false := by decide

inductive CivilRoute | none | crimeRules | regressOnly
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 128 n.ºs 1–3 (vigor 1900-01-01). Outside crimes, civil liability only by the
Order's action of regress, on dolo or culpa grave. -/
def civilLiability (crime doloOrCulpaGrave : Bool) : CivilRoute :=
  if crime then .crimeRules else if doloOrCulpaGrave then .regressOnly else .none

/-! ## Art. 132 — mitigating circumstances -/

/-- Source: Lei 145/2015 [anexo] art. 132 a)–d) (vigor 1900-01-01). Listed mitigating circumstances (non-exhaustive:
`others` counts unlisted ones): more than five years of effective practice without any sanction, confession,
cooperation, spontaneous reparation.

`daysPractice`: days beyond the whole months. -/
def mitigatingCount (monthsPractice daysPractice priorSanctions : Nat)
    (confession cooperation reparation : Bool) (others : Nat) : Nat :=
  (if (60 < monthsPractice ∨ (monthsPractice = 60 ∧ 0 < daysPractice)) ∧ priorSanctions = 0
   then 1 else 0) +
  (if confession then 1 else 0) +
  (if cooperation then 1 else 0) + (if reparation then 1 else 0) + others

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : mitigatingCount 60 20 0 false false false 0 = 1 ∧
    mitigatingCount 60 0 0 false false false 0 = 0 := by decide

/-! ## Art. 138 — suspension of execution -/

/-- Source: Lei 145/2015 [anexo] art. 138 n.º 1 (vigor 2024-04-01). Execution of advertência, censura, multa and
suspensão may be suspended for one to five years (not expulsão). -/
def executionSuspensionOk (s : Sanction) (years : Nat) : Bool :=
  s != .expulsao && decide (1 ≤ years ∧ years ≤ 5)

/-- Source: Lei 145/2015 [anexo] art. 138 n.º 2 (vigor 2024-04-01). Revoked when, during the period, a final decision
imposes a new sanction above censura for an infraction committed after the original condemnation. -/
def suspensionRevoked (newSanction : Sanction) (finalDuringPeriod infractionAfter : Bool) : Bool :=
  finalDuringPeriod && infractionAfter && decide (newSanction.rank > Sanction.censura.rank)

theorem censura_never_revokes (a b : Bool) : suspensionRevoked .censura a b = false := by
  cases a <;> cases b <;> decide

theorem any_multa_revokes : suspensionRevoked .multaComarca true true = true := by decide

/-! ## Art. 142 — publicity -/

/-- Source: Lei 145/2015 [anexo] art. 142 n.ºs 1 e 3 (vigor 1900-01-01). Expulsion and effective suspension are
always published (edital also sent to courts etc. and three consecutive days in a national daily); other sanctions
only if the deliberation so determines. `executionSuspended` = suspended under art. 138. -/
def published (s : Sanction) (executionSuspended deliberationOrders : Bool) : Bool :=
  match s with
  | .expulsao => true
  | .suspensao _ => !executionSuspended || deliberationOrders
  | _ => deliberationOrders

def newspaperDays (s : Sanction) (executionSuspended : Bool) : Nat :=
  match s with
  | .expulsao => 3
  | .suspensao _ => if executionSuspended then 1 else 3
  | _ => 1

theorem suspended_suspension_not_published (m : Nat) : published (.suspensao m) true false = false := rfl

end Law.Acts.Lei_145_2015.P013
