import Law.Common
import Law.Prazos.Counting

/-!
# Lei 124/2015, Anexo II (Estatuto da Ordem dos Médicos Dentistas): organs, discipline, revenue (batch 016)

## Articles formalized
* 58 (conselho diretivo, functioning): monthly meeting duty, quorum of five including the president or the
  vice-president, simple majority of those present with the casting vote of the president (or the vice-president).
* 59 (conselho diretivo, competence): n.º 1 k) 60-day deadline to decide applications for registration; n.º 1 s)
  approving organ of the regulation on collection of and exemption from quotas; n.º 2 delegation to one member.
* 63 (report and accounts): sending the draft to the conselho fiscal only on a request grounded on lack of time;
  the auditor's notice at least 15 working days before the conselho geral meeting.
* 64 (conselho fiscal): two meetings a year, the auditor without vote, substitutes only for voting members, the
  president replaced by the member with the lowest cédula number, quorum of all voting members, simple majority.
* 66 (conselho deontológico e de disciplina, composition): president and 10 vogais, at least one third outsiders.
* 68 (same, functioning): convocation, quorum of seven, majority with casting vote, substitute president.
* 69-A (conselho de supervisão): 2 + 2 + 1 voting members, co-optation by absolute majority, president chosen among
  non-members, the provedor without vote.
* 76 (limitation of disciplinary proceedings): 5 years, longer criminal period, 3-year cap after institution,
  1 year after knowledge, start by kind of infraction, suspension and interruption.
* 83 (sanctions): the five sanctions, the fine frame (3 to 60 annual quotas, tripled for legal persons), suspension
  up to 5 years, the conditions of each sanction, voluntary payment of quotas, removal from office.
* 84 (grading): attenuating and aggravating circumstances, recidivism (3 years), accumulation, one sanction.
* 87 (suspended sanctions): only below expulsion, 1 to 5 years, ends on a new final conviction.
* 88 (suspension over 2 years and expulsion): public hearing and two thirds of the members of the organ; cédula.
* 89 n.º 2 (effects of suspension and expulsion), together with 83 n.º 8.
* 90 (start of effects): the day after notification, or 15 days after the notice; deferred start of a suspension.
* 91 (fines): 15 days to pay, suspension of registration on default, lifted only on payment.
* 93 (limitation of execution): 2, 4 and 5 years by sanction.
* 98 (preventive suspension): hearing, two thirds of the CDD, only for d)/e) infractions, at most 3 months,
  deducted from a suspension sanction.
* 103 (rehabilitation after expulsion): more than 15 years after the final decision and good conduct.
* 111 (revenue): the list of revenues, the conselho geral's simple majority on the CD's proposal, and the organ that
  approves the collection regulation (n.º 3).
* 119 (appeals, report): 8-day administrative appeal, annual report by 31 March.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a doze meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Judgment facts (culpa leve/grave, "afete gravemente a dignidade", "boa conduta", "escassez de prazo") are `Bool`
  inputs. Periods measured in months for year-scale periods and in days for day-scale periods; how days are counted
  (calendar or working days) is not stated in these articles, so the counted number of days is an input.
* 58: the size of the conselho diretivo (12 voting members) is taken from art. 57 n.º 1 and 3, defined locally.
  `cd_quorum_below_half` and `cd_three_votes_suffice`: five of twelve form a quorum and three votes can decide.
* 64: the size of the conselho fiscal is not in this batch; it is a parameter.
* 66 n.º 2: "um terço" can be read over the 11 members or over the 10 vogais; `cdd_third_readings_agree`
  shows both mean at least four outsiders.
* 69-A n.º 2 c): "maioria absoluta" of the four other voting members (three votes); `cooptation_needs_both_groups`.
* 76: limitation is reached when the counted time is at least the period. n.º 2 is read as extending n.º 1 only
  (reading A); reading B, where it also overrides the 3-year cap of n.º 3, is `prescribedN3B`; they differ
  (`n2_readings_differ`). The suspension of n.º 6 is applied to every clock (it speaks of the "prazo de prescrição do
  procedimento disciplinar" in general).
* 83 n.º 6: "Nos casos previstos no número anterior" read narrowly (only suspension for unpaid quotas, reading A) or
  literally (every n.º 5 case, reading B); `n6_readings_differ` gives the case.
* 88 n.º 2 and 98 n.º 1: "dois terços dos membros" is over all members of the organ; for the CDD (11 members, art. 66)
  that is 8 votes, more than the 7-member quorum of art. 68 (`cdd_quorum_cannot_reach_two_thirds`).
* 93: a suspended sanction (art. 87, up to 5 years) whose suspension ends after the execution period has run would be
  unenforceable (`suspended_censure_may_lapse`); art. 82 sends omissions to the LTFP, so this is a note, not a finding.

## Notes (not findings)
* 63 n.º 1 cites "n.º 1 do artigo 59.º" for the CD's approval of accounts; 59 n.º 1 c) only says the CD presents them.
* 83 n.º 8 applies art. 103 (rehabilitation) "com as devidas adaptações" to interdictions; harmless.
* 76 n.º 8 lets the notification of the accusation interrupt the n.º 1 period, which no longer runs after institution.

## Findings
* `quota_regulation_approver_conflict`: depends on the reading. By art. 111 n.º 3 (original text)
  the collection of and exemption from quotas «são definidos por regulamento aprovado pelo conselho
  diretivo». By art. 59 n.º 1 s) (vigor 2024-03-01) the conselho diretivo drafts that regulation
  «para aprovação do conselho geral»; art. 50 n.º 3 f) says the same of its regulations.
  - both rules are on the same regulation and stand side by side: each names a different organ;
  - one of them prevails. Art. 59 n.º 1 s) is the later text, and Lei 2/2013 gives the «aprovação de
    regulamentos, de quotas e de taxas» to the representative assembly (art. 15 n.º 2 a)) and
    prevails over the statutes (art. 52 n.º 1); or the reservation in s), «cuja definição não seja
    da competência exclusiva de outro órgão da OMD», tells the two apart. No defect.

## Left out
The list of CD competences in 59 n.º 1 other than k) and s) (pure attribution of powers), 63 n.º 3 and 5
(information and presentation duties), 66 n.º 1, 3, 4 and 69-A n.º 1, 3, 4 (independence, electoral method), 89 n.º 1
and 3 (which organ executes), 103 n.º 2 and 111 n.º 4 (consequences and justification of revenue), 119 n.º 1, 3, 7.
-/

namespace Law.Acts.Lei_124_2015.P016

open Law

/-! ## Conselho diretivo (arts. 57, 58, 59) -/

/-- Source: Lei 124/2015 [anexo2] art. 57 n.º 1 (vigor 1900-01-01). The conselho diretivo has a president, six vogais
and five regional representatives, all with vote (n.º 3): 12 voting members. -/
def cdVotingMembers : Nat := 1 + 6 + 5

/-- Source: Lei 124/2015 [anexo2] art. 58 n.º 2 (vigor 1900-01-01). Meeting duty: at least one meeting a month. -/
def cdMonthlyDutyMet (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Source: Lei 124/2015 [anexo2] art. 58 n.º 3 (vigor 1900-01-01). Quorum: at least five members present, including
the president or the vice-president. -/
def cdQuorum (present : Nat) (presidentPresent vicePresent : Bool) : Bool :=
  5 ≤ present && (presidentPresent || vicePresent)

/-- Outcome of a vote. -/
inductive Outcome | approved | rejected | tie | invalid
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 58 n.º 3 e 4 (vigor 1900-01-01). Simple majority of those present; on a tie,
the president's vote decides or, in his absence, the vice-president's (`casterFor` is how that person voted).
`otherRule` covers "na falta de disposição em contrário": when another majority applies, this rule is not used. -/
def cdOutcome (present favor contra : Nat) (presidentPresent vicePresent casterFor otherRule : Bool) : Outcome :=
  if otherRule then .invalid
  else if !cdQuorum present presidentPresent vicePresent then .invalid
  else if favor > contra then .approved
  else if favor < contra then .rejected
  else if presidentPresent || vicePresent then (if casterFor then .approved else .rejected)
  else .tie

/-- A quorate ordinary deliberation of the conselho diretivo never ends in a tie. -/
theorem cd_never_tie (p f c : Nat) (pp vp cf : Bool) : cdOutcome p f c pp vp cf false ≠ .tie := by
  unfold cdOutcome cdQuorum
  repeat' split
  all_goals simp_all

/-- The quorum is less than half of the 12 voting members. -/
theorem cd_quorum_below_half : cdQuorum 5 true false = true ∧ 2 * 5 < cdVotingMembers := by decide

/-- Three favourable votes (against two) carry an ordinary deliberation of the 12-member board. -/
theorem cd_three_votes_suffice : cdOutcome 5 3 2 true false false false = .approved := by decide

/-- Source: Lei 124/2015 [anexo2] art. 59 n.º 1 k) (vigor 2024-03-01). The CD must decide applications for
registration and admission within 60 days of the request (`countedDays` counted from the request). -/
def registrationDecisionTimely (countedDays : Nat) : Bool := countedDays ≤ 60

/-- Organs of the OMD that appear in this batch. -/
inductive Organ | conselhoGeral | conselhoDiretivo | conselhoFiscal | cdd | supervisao | bastonario
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 59 n.º 1 s) (vigor 2024-03-01). The regulation on collection of and exemption
from quotas and fees is drafted by the CD for approval by the conselho geral: approving organ. -/
def quotaRegulationApprover59 : Organ := .conselhoGeral

/-- Source: Lei 124/2015 [anexo2] art. 59 n.º 2 (vigor 2024-03-01). The CD may entrust one of its members with a
competence of n.º 1 unless its nature is incompatible with individual exercise. -/
def cdMayDelegate (incompatibleWithIndividualExercise : Bool) : Bool := !incompatibleWithIndividualExercise

/-! ## Report and accounts (art. 63) -/

/-- Source: Lei 124/2015 [anexo2] art. 63 n.º 2 (vigor 1900-01-01). The CD may send the draft decision on the
accounts to the conselho fiscal only on a request grounded on the shortness of time. -/
def mayEarlySendDraft (requestGroundedOnShortTime : Bool) : Bool := requestGroundedOnShortTime

/-- Source: Lei 124/2015 [anexo2] art. 63 n.º 4 (vigor 1900-01-01). The statutory auditor informs the CD of the
direction of the legal certification at least 15 working days before the conselho geral meeting, and only after the
CD's proposal is approved. -/
def auditorNoticeTimely (proposalApproved : Bool) (workingDaysBeforeMeeting : Nat) : Bool :=
  proposalApproved && 15 ≤ workingDaysBeforeMeeting

/-! ## Conselho fiscal (art. 64) -/

/-- Source: Lei 124/2015 [anexo2] art. 64 n.º 2 (vigor 2024-03-01). At least two meetings each year. -/
def cfYearlyDutyMet (meetingsInYear : Nat) : Bool := 2 ≤ meetingsInYear

/-- A member of the conselho fiscal. -/
structure CfMember where
  isAuditor : Bool
  isSubstitute : Bool
  cedula : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 64 n.º 3 e 4 (vigor 2024-03-01). The auditor never votes; a substitute votes
only when replacing an impeded voting member. -/
def cfVotes (m : CfMember) (replacingImpeded : Bool) : Bool :=
  !m.isAuditor && (!m.isSubstitute || replacingImpeded)

/-- Source: Lei 124/2015 [anexo2] art. 64 n.º 4 (vigor 2024-03-01). The president is replaced by the vogal with the
lowest professional cédula number (none if there is no vogal). -/
def cfSubstitutePresident : List Nat → Option Nat
  | [] => none
  | c :: cs => some ((cs.foldl min c))

/-- Source: Lei 124/2015 [anexo2] art. 64 n.º 5 e 6 (vigor 2024-03-01). Valid deliberation: every voting member
present, and more votes for than against. -/
def cfApproves (votingMembers present favor contra : Nat) : Bool :=
  present == votingMembers && favor > contra

/-! ## Conselho deontológico e de disciplina (arts. 66, 68) -/

/-- Source: Lei 124/2015 [anexo2] art. 66 n.º 2 (vigor 2024-03-01). A president and 10 vogais. -/
def cddMembers : Nat := 1 + 10

/-- Source: Lei 124/2015 [anexo2] art. 66 n.º 2 (vigor 2024-03-01). Reading A: at least one third of the 11 members
are outsiders (not OMD members). -/
def cddOutsidersOkA (outsiders : Nat) : Bool := 3 * outsiders ≥ cddMembers && outsiders ≤ cddMembers

/-- Source: Lei 124/2015 [anexo2] art. 66 n.º 2 (vigor 2024-03-01). Reading B: one third of the 10 vogais. -/
def cddOutsidersOkB (outsiders : Nat) : Bool := 3 * outsiders ≥ 10 && outsiders ≤ cddMembers

/-- Both readings of "um terço" require exactly at least four outsiders. -/
theorem cdd_third_readings_agree (o : Nat) :
    cddOutsidersOkA o = cddOutsidersOkB o ∧ (cddOutsidersOkA o = true ↔ 4 ≤ o ∧ o ≤ 11) := by
  constructor
  · cases h : cddOutsidersOkA o <;> cases h' : cddOutsidersOkB o <;>
      simp_all [cddOutsidersOkA, cddOutsidersOkB, cddMembers] <;> omega
  · simp [cddOutsidersOkA, cddMembers]; omega

/-- Source: Lei 124/2015 [anexo2] art. 68 n.º 1 (vigor 2024-03-01). Convened by the president or by two vogais
together. -/
def cddValidlyConvened (byPresident : Bool) (vogaisConvening : Nat) : Bool :=
  byPresident || 2 ≤ vogaisConvening

/-- Source: Lei 124/2015 [anexo2] art. 68 n.º 2 e 3 (vigor 2024-03-01). At least seven members present; majority,
with the casting vote of the president (or of his substitute under n.º 4, the member with the lowest cédula). -/
def cddOutcome (present favor contra : Nat) (casterFor : Bool) : Outcome :=
  if present < 7 then .invalid
  else if favor > contra then .approved
  else if favor < contra then .rejected
  else if casterFor then .approved else .rejected

/-! ## Conselho de supervisão (art. 69-A) -/

/-- Source: Lei 124/2015 [anexo2] art. 69-A n.º 2 (vigor 1900-01-01). Five voting members: two OMD members, two from
higher education (not registered), one co-opted outsider. -/
def supVoting : Nat := 2 + 2 + 1

/-- Source: Lei 124/2015 [anexo2] art. 69-A n.º 2 c) (vigor 1900-01-01). The fifth member is co-opted by an absolute
majority of the other four voting members (`fromMembers` + `fromAcademia` votes in favour). -/
def cooptationPasses (fromMembers fromAcademia : Nat) : Bool :=
  fromMembers ≤ 2 && fromAcademia ≤ 2 && 2 * (fromMembers + fromAcademia) > 4

/-- Neither the two dentists nor the two academics can co-opt the fifth member on their own. -/
theorem cooptation_needs_both_groups (m a : Nat) (h : cooptationPasses m a = true) : 1 ≤ m ∧ 1 ≤ a := by
  unfold cooptationPasses at h; simp at h; omega

/-- Source: Lei 124/2015 [anexo2] art. 69-A n.º 5 e 6 (vigor 1900-01-01). The president is chosen among the members
not registered in the Order; the provedor sits ex officio without vote. -/
def supPresidentEligible (registeredInOMD isProvedor : Bool) : Bool := !registeredInOMD && !isProvedor

/-! ## Limitation of disciplinary proceedings (art. 76). Time in months. -/

/-- Kind of infraction (art. 76 n.º 4). -/
inductive InfractionKind | instantaneous | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 1 e 4 (vigor 2024-03-01). Start of the period: the act (instantaneous),
the last act (continued), the end of consummation (permanent). -/
def limitationStart (k : InfractionKind) (act lastAct cessation : Nat) : Nat :=
  match k with
  | .instantaneous => act
  | .continued => lastAct
  | .permanent => cessation

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 6, 7 e 9 (vigor 2024-03-01). Counted time of a running period: from the
last start or interruption, less the time suspended by a judicial question. -/
def counted (now restart suspended : Nat) : Nat := now - restart - suspended

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 1 e 2 (vigor 2024-03-01). The right to institute proceedings lapses
after 60 months, or after the longer limitation period of a coinciding crime. -/
def n1Period (criminalPeriod : Option Nat) : Nat :=
  match criminalPeriod with
  | some p => max 60 p
  | none => 60

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 1, 2, 8 e 9 (vigor 2024-03-01). The right to institute has lapsed
(`restart` is the start, or the last interruption). -/
def rightLapsed (criminalPeriod : Option Nat) (now restart suspended : Nat) : Bool :=
  n1Period criminalPeriod ≤ counted now restart suspended

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 5, 8 e 9 (vigor 2024-03-01). Lapse when proceedings are not opened
within 12 months of knowledge (or of the complaint), counted from knowledge or the last interruption. -/
def knowledgeLapsed (now restart suspended : Nat) : Bool := 12 ≤ counted now restart suspended

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 3 e 6 (vigor 2024-03-01). Reading A: proceedings lapse 36 months after
institution if the final decision has not been notified; not interrupted (n.º 8 names only n.º 1 and 5). -/
def prescribedN3A (notifiedFinal : Bool) (now instituted suspended : Nat) : Bool :=
  !notifiedFinal && 36 ≤ counted now instituted suspended

/-- Source: Lei 124/2015 [anexo2] art. 76 n.º 2 e 3 (vigor 2024-03-01). Reading B: n.º 2 ("apenas prescreve após o
decurso deste prazo") also displaces the 36-month cap when the crime has a longer period. -/
def prescribedN3B (criminalPeriod : Option Nat) (notifiedFinal : Bool) (now instituted suspended : Nat) : Bool :=
  !notifiedFinal && max 36 (match criminalPeriod with | some p => p | none => 0) ≤ counted now instituted suspended

/-- The two readings of n.º 2 differ: with a 10-year criminal period, after 3 years without decision. -/
theorem n2_readings_differ :
    prescribedN3A false 40 4 0 = true ∧ prescribedN3B (some 120) false 40 4 0 = false := by decide

/-- Interruptions cannot keep the proceedings alive past 36 counted months after institution (reading A). -/
theorem three_year_cap_absolute (now inst : Nat) (h : inst + 36 ≤ now) : prescribedN3A false now inst 0 = true := by
  unfold prescribedN3A counted; simp; omega

/-! ## Sanctions (arts. 83, 84, 87, 88, 89, 93) -/

/-- The sanctions of art. 83 n.º 1 (fine in cents, suspension in months). -/
inductive Sanction
  | advertencia | censura | multa (amount : Int) | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Severity order of art. 83 n.º 1. -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .multa _ => 2 | .suspensao _ => 3 | .expulsao => 4

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 1 c) e d) (vigor 2024-03-01). Valid sanction: a fine between 3 and 60
times the annual quota at the date of the decision, both limits tripled for a legal person; suspension up to 60
months. -/
def Sanction.valid (annualQuota : Cents) (legalPerson : Bool) : Sanction → Bool
  | .multa a =>
      let k : Int := if legalPerson then 3 else 1
      decide (k * 3 * annualQuota ≤ a) && decide (a ≤ k * 60 * annualQuota)
  | .suspensao m => 1 ≤ m && m ≤ 60
  | _ => true

/-- Facts relevant to the choice of sanction (art. 83 n.º 2-7). -/
structure Facts where
  culpaLeve : Bool
  culpaGrave : Bool
  prejuizoGraveTerceiroOuOMD : Bool
  noExercicioProfissao : Bool
  merelyAdvertenciaInsufficient : Bool
  afetaGravementeDignidade : Bool
  lesaDireitosRelevantes : Bool
  /-- the quotas are culpably unpaid since this day; `none`, no default -/
  quotasCulposasDesde : Option Date
  hoje : Date
  vidaIntegridadeSaudePublicaHonraPatrimonio : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 5 (vigor 2024-03-01). The unpaid-quotas ground for suspension: culpable
non-payment for more than twelve months. -/
def quotaGround (f : Facts) : Bool :=
  f.quotasCulposasDesde.any fun d => decide (Law.Prazos.addMonths d 12 < f.hoje)

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : [10, 11].map (fun d => quotaGround
    ⟨false, false, false, false, false, false, false, some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩, false⟩) =
      [false, true] := by
  decide

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 2, 3, 4, 5 e 7 (vigor 2024-03-01). Whether a kind of sanction is
applicable on the facts. -/
def applicable (f : Facts) : Sanction → Bool
  | .advertencia => f.culpaLeve && !f.prejuizoGraveTerceiroOuOMD
  | .censura => f.culpaLeve && f.noExercicioProfissao && f.merelyAdvertenciaInsufficient
  | .multa _ => f.culpaGrave
  | .suspensao _ => f.afetaGravementeDignidade || f.lesaDireitosRelevantes || quotaGround f
  | .expulsao => f.vidaIntegridadeSaudePublicaHonraPatrimonio

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 6 (vigor 2024-03-01). Reading A: voluntary payment of the quotas bars
(or extinguishes) suspension only when the unpaid-quotas ground is the only one present. -/
def suspensionBarredA (f : Facts) (paidVoluntarily : Bool) : Bool :=
  paidVoluntarily && quotaGround f && !f.afetaGravementeDignidade && !f.lesaDireitosRelevantes

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 6 (vigor 2024-03-01). Reading B (literal "nos casos previstos no número
anterior"): payment bars suspension in any n.º 5 case where quotas were owed. -/
def suspensionBarredB (f : Facts) (paidVoluntarily : Bool) : Bool :=
  paidVoluntarily && f.quotasCulposasDesde.any fun d => decide (d < f.hoje)

/-- The readings differ for a member who seriously harmed the profession's dignity and also owed quotas. -/
theorem n6_readings_differ :
    ∃ f, suspensionBarredA f true = false ∧ suspensionBarredB f true = true ∧
      applicable f (.suspensao 12) = true :=
  ⟨⟨false, true, true, true, false, true, false, some ⟨2026, 1, 10⟩, ⟨2026, 4, 10⟩, false⟩,
    by decide⟩

/-- Source: Lei 124/2015 [anexo2] art. 83 n.º 9 (vigor 2024-03-01). A sanction more serious than censure removes an
office-holder from office immediately. -/
def removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool := holdsOffice && 1 < s.rank

/-- What a suspension or expulsion means in practice. -/
inductive Effect | none | temporaryBan | definitiveBan
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 89 n.º 2 (vigor 2024-03-01). Suspension: temporary prohibition of any
professional act; expulsion: definitive. Both also oblige the delivery of the cédula (also art. 88 n.º 3). The same
holds as an interdiction for providers in free provision of services and legal persons (art. 83 n.º 8). -/
def effect : Sanction → Effect × Bool
  | .suspensao _ => (.temporaryBan, true)
  | .expulsao => (.definitiveBan, true)
  | _ => (.none, false)

/-- Circumstances of art. 84 n.º 2 and 3. -/
inductive Circumstance
  | confissao | colaboracao | reparacaoEspontanea | cumprimentoMedidasCautelares
  | dolo | premeditacao | conluio | reincidencia | acumulacao | infracaoDuranteSancao | incumprimentoMedidasCautelares
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 84 n.º 2 e 3 (vigor 2024-03-01). Attenuating (true) or aggravating (false). -/
def attenuating : Circumstance → Bool
  | .confissao | .colaboracao | .reparacaoEspontanea | .cumprimentoMedidasCautelares => true
  | _ => false

/-- Source: Lei 124/2015 [anexo2] art. 84 n.º 4 (vigor 2024-03-01). Recidivism: a similar infraction committed before
36 months have passed since the last conviction (times in months). -/
def recidivism (similar : Bool) (lastConviction newInfraction : Nat) : Bool :=
  similar && lastConviction ≤ newInfraction && newInfraction < lastConviction + 36

/-- Source: Lei 124/2015 [anexo2] art. 84 n.º 5 (vigor 2024-03-01). Accumulation: two or more infractions committed
at the same time, or one committed before the punishment of an earlier one. -/
def accumulation (simultaneous : Bool) (earlierPunishedAt : Option Nat) (newInfraction : Nat) : Bool :=
  simultaneous || match earlierPunishedAt with
    | none => true
    | some p => newInfraction < p

/-- Source: Lei 124/2015 [anexo2] art. 84 n.º 6 (vigor 2024-03-01). At most one sanction per infraction, per single
proceeding with accumulated infractions, or per joined proceedings. -/
def sanctionCountOk (sanctionsInUnit : Nat) : Bool := sanctionsInUnit ≤ 1

/-- Source: Lei 124/2015 [anexo2] art. 87 n.º 1 (vigor 1900-01-01). A sanction below expulsion may be suspended for
12 to 60 months. -/
def maySuspendSanction (s : Sanction) (months : Nat) : Bool :=
  s.rank < 4 && 12 ≤ months && months ≤ 60

/-- Source: Lei 124/2015 [anexo2] art. 87 n.º 2 (vigor 1900-01-01). The suspension of the sanction ends when a final
conviction is handed down in new disciplinary proceedings. -/
def sanctionSuspensionEnds (newFinalConviction : Bool) (start months now : Nat) : Bool :=
  newFinalConviction || start + months ≤ now

/-- Source: Lei 124/2015 [anexo2] art. 88 n.º 1 e 2 (vigor 1900-01-01). Heavy sanctions (suspension over 24 months,
expulsion) need a public hearing and two thirds of all members of the competent organ. -/
def heavy : Sanction → Bool
  | .suspensao m => 24 < m
  | .expulsao => true
  | _ => false

/-- Source: Lei 124/2015 [anexo2] art. 88 n.º 1 e 2 (vigor 1900-01-01). Whether a sanction may be imposed by the
organ (`organMembers`) with `favor` votes, given the public hearing. -/
def mayImpose (s : Sanction) (publicHearing : Bool) (organMembers favor : Nat) : Bool :=
  !heavy s || (publicHearing && 3 * favor ≥ 2 * organMembers)

/-- In the CDD, a heavy sanction needs 8 votes, so a meeting with only the minimum quorum (7) cannot impose it. -/
theorem cdd_quorum_cannot_reach_two_thirds (f : Nat) (hf : f ≤ 7) :
    mayImpose .expulsao true cddMembers f = false ∧ mayImpose .expulsao true cddMembers 8 = true := by
  unfold mayImpose heavy cddMembers; simp; omega

/-- Source: Lei 124/2015 [anexo2] art. 93 (vigor 2024-03-01). Limitation of execution, in months from notification of
the sanction: 24 (advertência, censura), 48 (multa), 60 (suspensão, expulsão). -/
def executionPeriod : Sanction → Nat
  | .advertencia | .censura => 24
  | .multa _ => 48
  | .suspensao _ | .expulsao => 60

/-- The execution period never decreases with severity. -/
theorem executionPeriod_monotone (s t : Sanction) (h : s.rank ≤ t.rank) : executionPeriod s ≤ executionPeriod t := by
  cases s <;> cases t <;> simp [Sanction.rank, executionPeriod] at * <;> omega

/-- A censure suspended for 36 months (art. 87) whose suspension ends at month 30 on a new conviction can no longer
be executed: the 24-month period of art. 93 has run. -/
theorem suspended_censure_may_lapse :
    maySuspendSanction .censura 36 = true ∧ sanctionSuspensionEnds true 0 36 30 = true ∧
      executionPeriod .censura ≤ 30 := by decide

/-! ## Start of effects, fines, preventive suspension, rehabilitation (arts. 90, 91, 98, 103) -/

/-- Source: Lei 124/2015 [anexo2] art. 90 n.º 1 (vigor 1900-01-01). Effects start the day after notification, or, if
the defendant cannot be notified, 15 days after publication of the notice (art. 100 n.º 3). -/
def effectsStart (notifiedOn : Option Date) (noticePublished : Date) : Date :=
  match notifiedOn with
  | some d => d.addDays 1
  | none => noticePublished.addDays 15

/-- Source: Lei 124/2015 [anexo2] art. 90 n.º 2 (vigor 1900-01-01). If registration is suspended for non-disciplinary
reasons when the decision becomes final, a suspension sanction starts the day after that suspension is lifted. -/
def suspensionServiceStart (normalStart : Date) (nonDisciplinaryLiftedOn : Option Date) : Date :=
  match nonDisciplinaryLiftedOn with
  | some d => d.addDays 1
  | none => normalStart

example : effectsStart none ⟨2025, 12, 20⟩ = ⟨2026, 1, 4⟩ := by decide

/-- Source: Lei 124/2015 [anexo2] art. 91 n.º 1 e 2 (vigor 2024-03-01). A fine is in default if unpaid after the 15
days from notification of the decision; the competent organ may then suspend registration. -/
def fineDefault (paid : Bool) (countedDaysSinceNotification : Nat) : Bool :=
  !paid && 15 < countedDaysSinceNotification

/-- Source: Lei 124/2015 [anexo2] art. 91 n.º 3 (vigor 2024-03-01). The suspension for an unpaid fine can be lifted
only after payment. -/
def fineSuspensionLiftable (amountDue paid : Cents) : Bool := decide (amountDue ≤ paid)

/-- Source: Lei 124/2015 [anexo2] art. 98 n.º 1 e 2 (vigor 2024-03-01). Preventive suspension: after hearing the
defendant (or his non-appearance once notified), by two thirds of the CDD members, only where there is evidence of an
infraction punishable by suspension or expulsion. -/
def preventiveSuspensionAllowed (heardOrAbsent : Bool) (favor : Nat) (punishableBy : Sanction) : Bool :=
  heardOrAbsent && 3 * favor ≥ 2 * cddMembers && 3 ≤ punishableBy.rank

/-- Source: Lei 124/2015 [anexo2] art. 98 n.º 3 (vigor 2024-03-01). At most three months, always deducted from a
suspension sanction (months still to serve). -/
def remainingSuspension (sanctionMonths preventiveMonths : Nat) : Nat :=
  sanctionMonths - min preventiveMonths 3

/-- Eight votes are the minimum for preventive suspension. -/
theorem preventive_needs_eight (f : Nat) :
    preventiveSuspensionAllowed true f .expulsao = true ↔ 8 ≤ f := by
  unfold preventiveSuspensionAllowed cddMembers; simp [Sanction.rank]; omega

/-- Source: Lei 124/2015 [anexo2] art. 103 n.º 1 (vigor 1900-01-01). Rehabilitation after expulsion: on request,
more than 15 years (180 months) after the decision became final, and proven good conduct. -/
def rehabilitationAllowed (requested goodConduct : Bool) (monthsSinceFinal : Nat) : Bool :=
  requested && goodConduct && 180 < monthsSinceFinal

/-! ## Revenue (art. 111) -/

/-- Revenues of art. 111 n.º 1. -/
inductive Revenue | quotasTaxas | subsidios | doacoes | multas | publicacoes | outrosServicos
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 111 n.º 2 (vigor 1900-01-01). The amounts of quotas, fees and other
regulatory obligations are fixed by the conselho geral by simple majority, on the CD's proposal. -/
def quotaAmountsApproved (cdProposal : Bool) (favor contra : Nat) : Bool := cdProposal && favor > contra

/-- Source: Lei 124/2015 [anexo2] art. 111 n.º 3 (vigor 1900-01-01). The regime of collection and exemptions is
defined by a regulation approved by the conselho diretivo: approving organ. -/
def quotaRegulationApprover111 : Organ := .conselhoDiretivo

/-- Finding that depends on the reading: if both rules stand side by side, art. 111 n.º 3 and art.
59 n.º 1 s) name different organs to approve the regulation on collection of and exemption from
quotas. No defect if one prevails, as the later text or by the reservation in s). -/
theorem quota_regulation_approver_conflict : quotaRegulationApprover111 ≠ quotaRegulationApprover59 := by decide

/-! ## Appeals and report (art. 119) -/

/-- Source: Lei 124/2015 [anexo2] art. 119 n.º 2 (vigor 2024-03-01). The optional administrative appeal (to the
CDD, n.º 1) is lodged within 8 days, by a reasoned written request. -/
def appealTimely (countedDays : Nat) (writtenReasoned : Bool) : Bool := countedDays ≤ 8 && writtenReasoned

/-- Source: Lei 124/2015 [anexo2] art. 119 n.º 5 (vigor 2024-03-01). The annual report to the Assembleia da
República and the Government is due by 31 March of each year. -/
def reportTimely (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ ⟨year, 3, 31⟩)

end Law.Acts.Lei_124_2015.P016
