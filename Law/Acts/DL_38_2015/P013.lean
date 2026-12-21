import Law.Common

/-!
# DL 38/2015 (maritime spatial planning, LBOGEM development): plans and private-use titles

## Articles formalized
* Plano de situação: 12 (who prepares, who is consulted and when, approval always by RCM), 13 (20-day pareceres on
  the environmental-assessment scope, else disregarded), 14 (comissão consultiva: 30-day final parecer, one extension
  by an equal period), 16 (concertation meeting within 20 days after a reasoned disagreement), 17 (public discussion:
  at least 5 days' notice, at least 30 days, mandatory reasoned answer on grounds a)-c)), 39 (revision: 5-year
  waiting period for revision under n.º 1 a) with two exceptions), 40 (suspension by RCM, at most one year), 41
  (suspension of planos de afetação procedures, ending after 90 days).
* Plano de afetação: 22 (despacho, 15-day prior consultation, regional role via 12 n.os 2-6), 24 (20-day consultation,
  concertation meeting within 10 days of the last timely parecer), 28 (relocation, renunciation and indemnities,
  agreement period of at least 30 days), 31 (three-way analysis of a contrato para ordenamento proposal, 15- and
  20-day periods), 32 (public disclosure of at least 15 days with 5 days' notice; other interest forces a public
  plan), 33 (10-day analysis, 20-day weighing).
* Private-use titles: 50 (plano de afetação needed for uses not foreseen; research dispensation; 10-day issue), 51
  (competent entity by maritime zone), 52/54/55/57 (concession / licence / authorisation: trigger, maximum duration,
  fee), 59 (5-day liminary appraisal, 10-day correction, presumption of correct instruction), 60 (20-day consultation
  with suspension, tacit concordance, when pareceres bind), 61 (30-day decision, tacit favourable decision, public
  consultation, grant / competition / preference), 63 (suspension of title procedures, ending after 90 days).

## Modelling choices and readings
* Days are abstract day numbers (`Nat`) and `deadline start k = start + k` is a plain offset: the articles do not say
  how days are counted, and that rule is left out. Years and months are counted as whole numbers.
* Maritime zones (12, 51): `Zone` lists the zones the text names (territorial sea, EEZ, shelf up to 200 nm, shelf
  beyond 200 nm) plus a flag "adjacent to an archipelago".
* 14 n.º 8: the extension is "por igual período", so at most one extension of 30 days (`finalParecerDeadline_le`).
* 16 n.º 1: "nos 20 dias subsequentes" is counted from the day the disagreement is recorded (a parameter).
* 28 n.º 5: "na parte ainda não amortizada, em função da duração prevista e não concretizada do título" is read as
  straight-line pro rata of the unexpired duration, rounded down to the cent (the text gives no rounding).
* 39 n.º 2: "cinco anos após a entrada em vigor" is compared on `Date.key` with the same day and month five years
  later; revision under n.º 1 b) (after a suspension) has no waiting period.
* 41 / 63: the suspension runs from the start of public discussion until the new rules enter into force, but ends
  at the latest 90 days after that start (inclusive reading of "no prazo de 90 dias").
* 52/54: uses are described by `uninterrupted`, `months` and `intermittent` (periods within a calendar year). For
  uninterrupted uses concession and licence partition exactly at 12 months (`concession_xor_licence`).
* 61: the outcome after public consultation gives priority to n.º 3 (upheld objections) over n.º 5 (competition).
* Judgment facts ("devidamente instruída", "preponderantes", "circunstâncias excecionais", ...) are `Bool` inputs.

## Findings
* 61 n.ºs 4 and 5: depends on the reading. The grant of n.º 4 needs that «não for recebido outro
  pedido com o mesmo objeto ou finalidade»; the competition of n.º 5 opens for «um idêntico pedido
  de atribuição de título».
  - «ou» is disjunctive: a request that shares the object but not the purpose (or the reverse)
    blocks the grant and opens no competition, and no other number decides the case (`art61_gap`).
  - «ou» stands for «e», as in n.º 1 a), which calls for requests «com o mesmo objeto e finalidade»:
    only an identical request blocks the grant. No defect (`art61_no_gap_if_conjunctive`).
  The two readings agree whenever the first one gives an answer (`art61_readings_agree`).

## Notes (not findings)
* 17 n.º 1 opens with "Findos os procedimentos referidos no número anterior", but it is n.º 1; it means art. 16. And
  17 n.º 3 refers to "os documentos referidos no número anterior", which are listed in n.º 1, not n.º 2. Harmless.
* 28 n.º 7 speaks of "custos ou da indemnização prevista nos n.os 5 e 6" while the costs are in n.º 3 (n.º 9 cites
  n.os 3, 5 e 6). Harmless.
* 32 n.º 2 says "usos ... conflituantes" and n.º 3 "usos ... concorrentes"; read as synonyms here.
* A scientific-research use lasting 12 months or more uninterrupted meets both art. 52 n.º 1 (concession) and art. 57
  n.º 1 (authorisation) (`research_meets_both`); art. 57 is read as the special rule.
* 31 n.º 1: a proposal that is neither well-founded, nor for a public plan, nor manifestly unlawful has no branch
  (`Art31Outcome.noRule`); the improvement procedure is presumably the general one. Left open.

## Left out
* The contents of despachos (12 n.º 1, 22 n.º 1, 31 n.º 2), the material contents of the final
  parecer (14 n.º 6), the composition of the comissão consultiva (14 n.º 2), and the references to
  DL 232/2007, which are not read here.
-/

namespace Law.Acts.DL_38_2015.P013

/-- A deadline of `k` days counted from day `start` (plain offset; counting rule not stated). -/
def deadline (start k : Nat) : Nat := start + k

/-! ## Maritime zones and competence (arts. 12, 51) -/

inductive ZoneKind where
  | territorialSea   -- between the baselines and the outer limit of the territorial sea
  | eez              -- zona económica exclusiva
  | shelfTo200       -- plataforma continental até às 200 milhas
  | shelfBeyond200   -- plataforma continental para além das 200 milhas
  deriving DecidableEq, Repr

structure Zone where
  kind : ZoneKind
  adjacentToArchipelago : Bool
  deriving DecidableEq, Repr

/-- Zones listed in 12 n.º 2 and 51 n.º 1 (all but the shelf beyond 200 nm). -/
def Zone.within200 (z : Zone) : Bool := z.kind != .shelfBeyond200

/-- When the regional governments are heard on a plano de situação. -/
inductive RegionalHearing where
  | beforeDespacho   -- 12 n.º 2
  | beforeApproval   -- 12 n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). For zones up to 200 nm the regional governments
are consulted before the despacho; for the shelf beyond 200 nm (n.º 5) they are heard before approval. -/
def regionalHearing (z : Zone) : RegionalHearing :=
  if z.within200 then .beforeDespacho else .beforeApproval

/-- Source: DL 38/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The regional governments may prepare a plano de
situação only for zones up to 200 nm adjacent to their archipelago (the despacho then follows their proposal,
n.º 4). -/
def regionMayPrepare (z : Zone) : Bool := z.within200 && z.adjacentToArchipelago

inductive Approver where
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 12 n.º 6 (vigor 1900-01-01). The plano de situação is always approved by the
Government by RCM, whatever the zone and even if prepared by a Region. -/
def approver (_z : Zone) (_preparedByRegion : Bool) : Approver := .councilOfMinisters

/-- Source: DL 38/2015 [decreto] art. 22 n.º 5 (vigor 2023-04-11). Arts. 12 n.os 2-6 apply to planos de afetação:
the same regional role, by zone. -/
def afetacaoRegionMayPrepare (z : Zone) : Bool := regionMayPrepare z

inductive TitleAuthority where
  | dgrm
  | regionalServices
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Titles are decided by DGRM, or by the regional
services for zones up to 200 nm adjacent to the archipelagos. -/
def titleAuthority (z : Zone) : TitleAuthority :=
  if z.within200 && z.adjacentToArchipelago then .regionalServices else .dgrm

/-- Source: DL 38/2015 [decreto] art. 60 n.º 3 (vigor 1900-01-01). When the regional services decide, they also
consult DGRM. -/
def mustConsultDGRM (z : Zone) : Bool := titleAuthority z == .regionalServices

/-- The Regions are heard on every plano de situação, whatever the zone; only the moment differs. -/
theorem regions_always_heard (z : Zone) :
    regionalHearing z = .beforeDespacho ∨ regionalHearing z = .beforeApproval := by
  unfold regionalHearing; split <;> simp

/-- Beyond 200 nm only DGRM grants titles and no Region may prepare the plan. -/
theorem beyond200_national (b : Bool) :
    titleAuthority ⟨.shelfBeyond200, b⟩ = .dgrm ∧ regionMayPrepare ⟨.shelfBeyond200, b⟩ = false := by
  cases b <;> decide

/-- The authority deciding titles is regional exactly where a Region may prepare the plan. -/
theorem titleAuthority_matches_plan (z : Zone) :
    (titleAuthority z = .regionalServices) ↔ regionMayPrepare z = true := by
  unfold titleAuthority regionMayPrepare; split <;> simp_all

/-! ## Plano de situação procedure (arts. 13, 14, 16, 17) -/

/-- Source: DL 38/2015 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A parecer requested under n.º 1 is considered only
if issued within 20 days of the request. -/
def art13ParecerConsidered (requested issued : Nat) : Bool := issued ≤ deadline requested 20

/-- Source: DL 38/2015 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Final parecer of the comissão consultiva within 30
days of submission of the draft; n.º 8 allows one extension by an equal period, by reasoned parecer on grounds of
complexity (a judgment input). -/
def finalParecerDeadline (submitted : Nat) (extended : Bool) : Nat :=
  deadline submitted (if extended then 60 else 30)

theorem finalParecerDeadline_le (s : Nat) (e : Bool) : finalParecerDeadline s e ≤ s + 60 := by
  unfold finalParecerDeadline deadline; split <;> omega

/-- Source: DL 38/2015 [decreto] art. 14 n.º 9 (vigor 1900-01-01). No remuneration for taking part in the comissão
consultiva. -/
def commissionRemuneration : Nat := 0

/-- Source: DL 38/2015 [decreto] art. 16 n.º 1 (vigor 1900-01-01). If an entity disagreed expressly and with reasons,
the responsible entity must hold a concertation meeting within the following 20 days; `none` = no meeting due. -/
def concertationDeadline (reasonedDisagreement : Bool) (disagreementDay : Nat) : Option Nat :=
  if reasonedDisagreement then some (deadline disagreementDay 20) else none

/-- Source: DL 38/2015 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The public discussion is announced at least 5 days
in advance and lasts at least 30 days. -/
def publicDiscussionValid (announced start finish : Nat) : Bool :=
  announced + 5 ≤ start && start + 30 ≤ finish

/-- Grounds invoked in public discussion (17 n.º 4). -/
structure Observation where
  incompatibleWithPlans : Bool   -- a)
  unlawful : Bool                -- b)
  harmsSubjectiveRights : Bool   -- c)

/-- Source: DL 38/2015 [decreto] art. 17 n.º 4 (vigor 1900-01-01). A reasoned answer, communicated in writing
(n.º 5), is owed to whoever invokes any of grounds a)-c); other observations are only weighed. -/
def reasonedAnswerOwed (o : Observation) : Bool :=
  o.incompatibleWithPlans || o.unlawful || o.harmsSubjectiveRights

/-- Source: DL 38/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The environmental report is published with the
discussion documents whenever the plan is subject to environmental assessment. -/
def environmentalReportPublished (subjectToAssessment : Bool) : Bool := subjectToAssessment

/-- The earliest possible end of a public discussion is 35 days after its announcement. -/
theorem publicDiscussion_min (a s f : Nat) (h : publicDiscussionValid a s f = true) : a + 35 ≤ f := by
  simp [publicDiscussionValid] at h; omega

/-! ## Revision and suspension (arts. 39, 40, 41, 63) -/

inductive RevisionGround where
  | evolution     -- 39 n.º 1 a)
  | suspension    -- 39 n.º 1 b)
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Revision on ground a) only five years after the
plan's entry into force, unless environmental conditions changed or Community norms must be complied with; ground b)
has no waiting period. -/
def revisionAllowed (g : RevisionGround) (entry today : Date) (envChange euNorms : Bool) : Bool :=
  match g with
  | .suspension => true
  | .evolution => envChange || euNorms || decide ((⟨entry.y + 5, entry.m, entry.d⟩ : Date) ≤ today)

theorem revision_blocked_early (entry today : Date) (h : today.y < entry.y + 5)
    (hm : today.m ≤ 12) (hd : today.d ≤ 31) :
    revisionAllowed .evolution entry today false false = false := by
  simp only [revisionAllowed, Bool.false_or, decide_eq_false_iff_not]
  show ¬ ((entry.y + 5) * 10000 + entry.m * 100 + entry.d ≤ today.y * 10000 + today.m * 100 + today.d)
  omega

/-- Source: DL 38/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Total or partial suspension of the plano de
situação: exceptional circumstances affecting maritime planning and endangering relevant public interests, decided by
RCM (n.º 2), for at most one year (n.º 3; term in months). -/
def planSuspensionValid (exceptional publicInterestAtRisk byRCM : Bool) (termMonths : Nat) : Bool :=
  exceptional && publicInterestAtRisk && byRCM && termMonths ≤ 12

/-- Last day (exclusive) of a suspension that starts at the opening of public discussion `start` and ends when the new
rules enter into force, or at the latest 90 days after `start`. -/
def suspensionEnd (start entryIntoForce : Nat) : Nat :=
  if entryIntoForce ≤ start + 90 then entryIntoForce else start + 90

/-- Source: DL 38/2015 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Procedures for planos de afetação may be suspended
from the start of public discussion of the change/revision of the plano de situação until it enters into force; by
n.º 3 the suspension ends if that does not happen within 90 days. -/
def afetacaoSuspended (start entryIntoForce day : Nat) : Bool :=
  start ≤ day && day < suspensionEnd start entryIntoForce

/-- Source: DL 38/2015 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Prior-information and title procedures may be
suspended from the start of public discussion until the new instruments enter into force; by n.º 4 the suspension
ends after 90 days. Afterwards they are decided under the rules then in force (n.os 3, 4). -/
def titleProcedureSuspended (start entryIntoForce day : Nat) : Bool :=
  start ≤ day && day < suspensionEnd start entryIntoForce

/-- Neither kind of procedural suspension lasts more than 90 days. -/
theorem suspension_le_90 (s e d : Nat) (h : titleProcedureSuspended s e d = true) : d < s + 90 := by
  simp [titleProcedureSuspended, suspensionEnd] at h; split at h <;> omega

/-! ## Plano de afetação (arts. 22, 24, 28, 31, 32, 33) -/

/-- Source: DL 38/2015 [decreto] art. 22 n.º 4 (vigor 2023-04-11). The ministries, municipalities and Regions consulted
before the despacho answer within 15 days on constraints to the proposed allocation. -/
def art22ConsultationDeadline (consulted : Nat) : Nat := deadline consulted 15

/-- Source: DL 38/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Entities consulted on an incompatibility with
territorial programmes/plans answer within 20 days. -/
def art24ParecerDeadline (consulted : Nat) : Nat := deadline consulted 20

/-- Source: DL 38/2015 [decreto] art. 24 n.º 4 (vigor 1900-01-01). With divergent pareceres a concertation meeting is
held within 10 days of the last parecer received within the 20-day period; `lastTimely` is that day. -/
def art24MeetingDeadline (divergent : Bool) (lastTimely : Nat) : Option Nat :=
  if divergent then some (deadline lastTimely 10) else none

/-- The meeting is at the latest 30 days after the consultation. -/
theorem art24_meeting_le (c l m : Nat) (hl : l ≤ art24ParecerDeadline c)
    (hm : art24MeetingDeadline true l = some m) : m ≤ c + 30 := by
  simp only [art24MeetingDeadline, art24ParecerDeadline, deadline, if_true, Option.some.injEq] at hl hm
  omega

/-- Source: DL 38/2015 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Preference for a new use may imply relocating an
existing one only when the new use cannot take place elsewhere. -/
def relocationPermitted (newUsePossibleElsewhere : Bool) : Bool := !newUsePossibleElsewhere

/-- Unamortised part of an investment, straight-line over the title's planned duration (reading of 28 n.º 5). -/
def unamortised (investment : Cents) (duration elapsed : Nat) : Cents :=
  if duration = 0 then 0 else investment * ((duration - elapsed : Nat) : Int) / (duration : Int)

/-- How the existing holder ends up (28 n.os 2-6). -/
inductive RelocationCase where
  | relocated     -- n.º 2/3: moved to an equivalent area; all costs paid by the newcomer
  | renounced     -- n.os 4/5: holder renounces the title
  | impossible    -- n.º 6: no area with identical natural characteristics
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Amount owed by the newcomer: relocation costs and
foreseeable context costs (n.º 3); on renunciation the unamortised fixed/semi-fixed investments (n.º 5); if
relocation is impossible, that plus lost profits (n.º 6). -/
def newcomerOwes (c : RelocationCase) (relocationCosts contextCosts investment lostProfits : Cents)
    (duration elapsed : Nat) : Cents :=
  match c with
  | .relocated => relocationCosts + contextCosts
  | .renounced => unamortised investment duration elapsed
  | .impossible => unamortised investment duration elapsed + lostProfits

theorem impossible_ge_renounced (rc cc inv lp : Cents) (d e : Nat) (hlp : 0 ≤ lp) :
    newcomerOwes .renounced rc cc inv lp d e ≤ newcomerOwes .impossible rc cc inv lp d e := by
  unfold Cents at *; simp only [newcomerOwes]; omega

/-- At the end of the title nothing is left to indemnify on renunciation. -/
theorem unamortised_at_term (inv : Cents) (d : Nat) : unamortised inv d d = 0 := by
  simp [unamortised]

/-- Source: DL 38/2015 [decreto] art. 28 n.º 8 (vigor 1900-01-01). The period set for the agreement on the amount
(n.º 7) cannot be shorter than 30 days from the preference decision; failing agreement the planning entity decides
(n.º 9). -/
def agreementPeriodValid (days : Nat) : Bool := 30 ≤ days

inductive Art31Outcome where
  | consult            -- a): consult ministries, municipalities, Regions (15 days)
  | refuseForPublic    -- b): refuse within 20 days; may order a public plan
  | refuseLiminarily   -- c): manifestly unlawful, refuse within 20 days
  | noRule
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Analysis of a contrato para ordenamento proposal by
the sea minister (judgment inputs). -/
def art31Outcome (wellFounded shouldBePublic manifestlyUnlawful : Bool) : Art31Outcome :=
  if manifestlyUnlawful then .refuseLiminarily
  else if shouldBePublic then .refuseForPublic
  else if wellFounded then .consult
  else .noRule

/-- Source: DL 38/2015 [decreto] art. 31 n.º 1 a) (vigor 1900-01-01). Consulted entities answer within 15 days;
refusals under b) and c) are due within 20 days of receipt. -/
def art31Deadline (o : Art31Outcome) (day : Nat) : Option Nat :=
  match o with
  | .consult => some (deadline day 15)
  | .refuseForPublic | .refuseLiminarily => some (deadline day 20)
  | .noRule => none

/-- Source: DL 38/2015 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Public disclosure of the proposal and despacho
for at least 15 days, announced at least 5 days in advance. -/
def art32DisclosureValid (announced start finish : Nat) : Bool :=
  announced + 5 ≤ start && start + 15 ≤ finish

inductive Art32Outcome where
  | publicPlan     -- n.º 2: elaborated by a public entity under arts. 22-29
  | contract       -- n.º 3
  | noContract     -- obstacles to contracting
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Interest from others in the same or a conflicting
use forces a public plan; otherwise, absent obstacles, the contract is concluded (n.º 3). -/
def art32Outcome (otherInterest obstacles : Bool) : Art32Outcome :=
  if otherInterest then .publicPlan else if obstacles then .noContract else .contract

/-- Source: DL 38/2015 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The public entity analyses the private draft plan
within 10 days of submission; after public discussion it weighs and publishes the results within 20 days
(n.º 4). -/
def art33Deadlines (submitted discussionEnd : Nat) : Nat × Nat :=
  (deadline submitted 10, deadline discussionEnd 20)

/-! ## Private-use titles (arts. 50, 52, 54, 55, 57) -/

/-- Source: DL 38/2015 [decreto] art. 50 n.º 1 (vigor 1900-01-01). A title for a use not foreseen as potential in the
plano de situação needs a prior plano de afetação, unless it is scientific research dispensed by joint despacho of
the sea and environment ministers (n.º 2). -/
def needsPlanoAfetacao (foreseenInSituacao research dispensed : Bool) : Bool :=
  !foreseenInSituacao && !(research && dispensed)

/-- Source: DL 38/2015 [decreto] art. 50 n.º 4 (vigor 1900-01-01). For a privately prepared plano de afetação the
title is issued through the balcão único within 10 days of the plan's publication. -/
def privatePlanTitleDeadline (published : Nat) : Nat := deadline published 10

/-- A private use of maritime space. -/
structure Use where
  uninterrupted : Bool
  months : Nat
  intermittent : Bool         -- developed only in discontinuous periods of a calendar year
  researchOrPilot : Bool      -- art. 57 n.º 1
  geologicalOrEnergy : Bool   -- art. 52 n.º 4

/-- Source: DL 38/2015 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Prolonged use (uninterrupted, 12 months or more)
requires a concession (n.º 1). -/
def needsConcession (u : Use) : Bool := u.uninterrupted && 12 ≤ u.months

/-- Source: DL 38/2015 [decreto] art. 54 n.º 2 (vigor 1900-01-01). Temporary use (under 12 months) or intermittent /
seasonal use requires a licence (n.º 1). -/
def needsLicence (u : Use) : Bool := decide (u.months < 12) || u.intermittent

/-- Source: DL 38/2015 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Scientific research and pilot projects require an
authorisation. -/
def needsAuthorisation (u : Use) : Bool := u.researchOrPilot

inductive Title where
  | concession
  | licence
  | authorisation
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Maximum durations in years: concession 50,
licence 25 (art. 55 n.º 2), authorisation 10 (art. 57 n.º 2). -/
def maxYears : Title → Nat
  | .concession => 50
  | .licence => 25
  | .authorisation => 10

/-- Source: DL 38/2015 [decreto] art. 52 n.º 4 (vigor 1900-01-01). The TUPEM fee is due for concessions except for
geological and energy resources, for licences (art. 55 n.º 3), never for authorisations (art. 57 n.º 4). -/
def feeDue (t : Title) (geologicalOrEnergy : Bool) : Bool :=
  match t with
  | .concession => !geologicalOrEnergy
  | .licence => true
  | .authorisation => false

/-- Source: DL 38/2015 [decreto] art. 55 n.º 1 (vigor 1900-01-01). A licence entitles the holder to the activities only
within the purposes, periods and limits of the title. -/
def licenceCovers (withinPurpose withinPeriod withinLimits : Bool) : Bool :=
  withinPurpose && withinPeriod && withinLimits

/-- Source: DL 38/2015 [decreto] art. 57 n.º 2 (vigor 1900-01-01). Title durations within the maximum. -/
def durationValid (t : Title) (years : Nat) : Bool := years ≤ maxYears t

/-- For uninterrupted, non-intermittent uses, exactly one of concession and licence applies. -/
theorem concession_xor_licence (u : Use) (hu : u.uninterrupted = true) (hi : u.intermittent = false) :
    needsConcession u = !needsLicence u := by
  simp only [needsConcession, needsLicence, hu, hi, Bool.true_and, Bool.or_false]
  by_cases h : u.months < 12
  · simp [h]
  · simp [h]; omega

/-- A long uninterrupted research use meets both art. 52 n.º 1 and art. 57 n.º 1 (resolved as lex specialis). -/
theorem research_meets_both :
    ∃ u : Use, needsConcession u = true ∧ needsAuthorisation u = true ∧ needsLicence u = false :=
  ⟨⟨true, 36, false, true, false⟩, rfl, rfl, rfl⟩

theorem fee_only_authorisation_always_free (g : Bool) :
    feeDue .authorisation g = false ∧ feeDue .licence g = true := ⟨rfl, rfl⟩

/-! ## Title procedure (arts. 59, 60, 61) -/

inductive LiminaryAct where
  | improve      -- n.º 1 a)
  | reject       -- n.º 1 b)
  | none_        -- nothing within 5 days
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Liminary appraisal within 5 days of automatic
validation by the balcão único. -/
def liminaryDeadline (validated : Nat) : Nat := deadline validated 5

/-- State after the liminary phase. -/
inductive LiminaryResult where
  | extinguished
  | correctlyInstructed
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 59 n.º 2 (vigor 1900-01-01). After an improvement invitation (single
notification) the applicant has 10 days to correct, else the request is rejected; with no act within the 5 days the
request is presumed correctly instructed (n.º 4). `actDay` is the day of the act; a late act counts as none. -/
def liminaryResult (validated : Nat) (act : LiminaryAct) (actDay : Nat) (correctedDay : Option Nat) :
    LiminaryResult :=
  if actDay ≤ liminaryDeadline validated then
    match act with
    | .reject => .extinguished
    | .none_ => .correctlyInstructed
    | .improve =>
      match correctedDay with
      | some c => if c ≤ deadline actDay 10 then .correctlyInstructed else .extinguished
      | none => .extinguished
  else .correctlyInstructed

/-- Source: DL 38/2015 [decreto] art. 60 n.º 6 (vigor 1900-01-01). Consulted entities answer within 20 days of the
process being made available; the period is suspended from a request for missing elements (n.º 5, once only) until
they are received. -/
def consultationDeadline (available : Nat) (suspension : Option (Nat × Nat)) : Nat :=
  match suspension with
  | none => deadline available 20
  | some (req, recv) => deadline available 20 + (recv - req)

/-- Source: DL 38/2015 [decreto] art. 60 n.º 5 (vigor 1900-01-01). The applicant invited to supply missing elements has
at most 10 days. -/
def supplyDeadline (invited : Nat) : Nat := deadline invited 10

/-- Source: DL 38/2015 [decreto] art. 60 n.º 9 (vigor 1900-01-01). A parecer binds only if the law makes it binding,
it rests on legal or regulatory constraints, and it arrives in time; a late or missing answer counts as concordance
(n.º 8). -/
def parecerBinding (bindingByLaw foundedOnLaw : Bool) (received : Option Nat) (dl : Nat) : Bool :=
  match received with
  | some r => bindingByLaw && foundedOnLaw && decide (r ≤ dl)
  | none => false

/-- Source: DL 38/2015 [decreto] art. 60 n.º 8 (vigor 1900-01-01). Tacit concordance when no answer arrives in time. -/
def tacitConcordance (received : Option Nat) (dl : Nat) : Bool :=
  match received with
  | some r => dl < r
  | none => true

theorem late_parecer_never_binds (b f : Bool) (r dl : Nat) (h : dl < r) :
    parecerBinding b f (some r) dl = false := by
  simp [parecerBinding]; intros; omega

/-- Phase-one decision after consultations (61 n.os 1-2). -/
inductive Art61Decision where
  | favourable    -- n.º 1 a): open public consultation (≥ 15 days, 5 days' notice)
  | refused       -- n.º 1 b)
  | pending       -- no decision in time but a binding negative parecer exists: n.º 2 does not apply
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Within 30 days after the consultation period the
entity decides: refuse if the request violates a planning instrument or the law (i), has a binding negative parecer
(ii), or a non-binding negative parecer is judged preponderant (iii); otherwise favourable. Silence for 30 days
without binding negative pareceres is a favourable decision (n.º 2). -/
def art61Decision (decidedInTime violates bindingNegative preponderant : Bool) : Art61Decision :=
  if decidedInTime then
    if violates || bindingNegative || preponderant then .refused else .favourable
  else if bindingNegative then .pending else .favourable

/-- Source: DL 38/2015 [decreto] art. 61 n.º 1 a) (vigor 1900-01-01). The public consultation lasts at least 15 days
and is announced at least 5 days in advance. -/
def art61ConsultationValid (announced start finish : Nat) : Bool :=
  announced + 5 ≤ start && start + 15 ≤ finish

/-- Tacit approval can cover a request that violates a planning instrument (standard effect of n.º 2). -/
theorem tacit_covers_violation : art61Decision false true false true = .favourable := rfl

/-- Another request received during the public consultation. -/
structure OtherRequest where
  sameObject : Bool
  samePurpose : Bool

inductive Art61Final where
  | refused       -- n.º 3
  | granted       -- n.º 4
  | competition   -- n.º 5 (CCP procedure; then 10-day preference, n.º 6)
  deriving DecidableEq, Repr

/-- Source: DL 38/2015 [decreto] art. 61 n.º 4 (vigor 1900-01-01). Outcome after the public consultation, read
literally: upheld objections → refusal (n.º 3); no other request "com o mesmo objeto ou finalidade" and no upheld
objections → grant (n.º 4); "um idêntico pedido" → competition (n.º 5); otherwise no rule (`none`). -/
def art61Final (objectionsUpheld : Bool) (others : List OtherRequest) : Option Art61Final :=
  if objectionsUpheld then some .refused
  else if others.all (fun r => !(r.sameObject || r.samePurpose)) then some .granted
  else if others.any (fun r => r.sameObject && r.samePurpose) then some .competition
  else none

/-- Same, reading "ou" in n.º 4 as "e" (only identical requests block the grant). -/
def art61FinalConj (objectionsUpheld : Bool) (others : List OtherRequest) : Art61Final :=
  if objectionsUpheld then .refused
  else if others.any (fun r => r.sameObject && r.samePurpose) then .competition
  else .granted

/-- Finding that depends on the reading: if «ou» in n.º 4 is disjunctive, a request with the same
object but a different purpose blocks the grant and opens no competition (n.º 5). If it stands for
«e», there is no defect (`art61_no_gap_if_conjunctive`). -/
theorem art61_gap : art61Final false [⟨true, false⟩] = none := rfl

/-- Under the second reading, the same request does not block the grant. -/
theorem art61_no_gap_if_conjunctive : art61FinalConj false [⟨true, false⟩] = .granted := rfl

/-- The two readings agree whenever the literal one gives an answer. -/
theorem art61_readings_agree (o : Bool) (rs : List OtherRequest) (r : Art61Final)
    (h : art61Final o rs = some r) : art61FinalConj o rs = r := by
  unfold art61Final at h; unfold art61FinalConj
  cases o
  · simp only [Bool.false_eq_true, if_false] at h ⊢
    cases ha : rs.all (fun r => !(r.sameObject || r.samePurpose)) <;>
      cases hc : rs.any (fun r => r.sameObject && r.samePurpose) <;>
      simp only [ha, hc, Bool.false_eq_true, if_true, if_false, Option.some.injEq,
        reduceCtorEq] at h ⊢ <;> try exact h
    rw [List.all_eq_true] at ha
    rw [List.any_eq_true] at hc
    obtain ⟨x, hx, hx2⟩ := hc
    have := ha x hx
    simp_all
  · simp at h ⊢; exact h

/-- Source: DL 38/2015 [decreto] art. 61 n.º 6 (vigor 1900-01-01). The original applicant may exercise a right of
preference within 10 days of notification of the winning proposal. -/
def preferenceDeadline (notified : Nat) : Nat := deadline notified 10

end Law.Acts.DL_38_2015.P013
