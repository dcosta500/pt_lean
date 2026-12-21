import Law.Common

/-!
# Lei 14/1979 (Lei Eleitoral da Assembleia da República), arts. 8 – 51 (selected)

## Articles formalized
* 8 (candidates' leave in the 30 days before the election), 10 (candidates' immunities).
* 20 (election day: same day everywhere, Sunday or national holiday; abroad two-day in-person voting and hours),
  41 (assemblies meet at 8 h; abroad per art. 20).
* 22-A (coalition names/symbols: TC section next day, 24 h appeal, plenary 48 h).
* 23, 26, 27, 28, 30, 32, 34, 35, 36: the candidacy timeline (presentation until day 41 before, verification,
  correction, rejection, reclamation, appeal to the TC, publication), with legitimacy and the "whole list rejected"
  sanctions.
* 37 (substitution of candidates: grounds and the 15-day limit), 39 (withdrawal of lists and candidates).
* 40 (assemblies per freguesia, splitting, 35th-day decision, appeal by the junta or ≥ 10 electors),
  40-B (early mobile voting desks: ≥ 1 per municipality, dispensation, splitting at 500), 43 (editais by day 15).
* 44 (composition of the mesa, eligibility, duty, justifying causes, 3-day invocation),
  47 (designation timeline of mesa members), 48 (constitution of the mesa, nullity, the 1-hour rules, leave),
  50-A (list delegates' immunity and leave), 51 (copies of the registers by 2 days before).

## Modelling choices and readings
* Time is counted in whole days before the election day (`k`, the election day is `0`, "o 41.º dia anterior" is
  `41`). A "prazo de dois dias" running from day `k` ends on day `k - 2`; 24 h = 1 day, 48 h = 2 days. Hours of a
  day are `Nat` from 0 to 23.
* Art. 39 n.º 1: "quarenta e oito horas antes do dia das eleições" is counted in hours before 0 h of election day.
* Judgment facts ("sensivelmente superior", "motivo de força maior ou justa causa", "impossibilidade física ou
  psíquica", "reconhecida idoneidade") are `Bool` inputs.
* Art. 10 n.º 1 uses "pena de prisão maior", a category of the pre-1982 Penal Code; its lower bound is not in the
  text and is a parameter (`prisaoMaiorMin`, in years). Art. 50-A n.º 1 uses "superior a três anos".
* Art. 34 n.º 4: the time for the autos to reach the TC is not fixed by the law and is a parameter (`transit`).
* Art. 20 n.º 3: the closing hour in national territory, expressed in local time abroad, is a parameter.

## Findings
* `abroad_mesa_day_before_not_on_leave`: depends on the reading. Abroad, the mesa conducts in-person
  voting on the day before the election (arts. 20 n.ºs 2 – 3, 41 n.º 2). Art. 48 n.º 5 gives the
  leave «no dia das eleições e no dia seguinte», and n.º 6 gives «idêntico direito» abroad to the
  members of the mesa who work in «entidades ou serviços oficiais nacionais».
  - "Idêntico direito" is leave on the same two days: the first voting day abroad is not covered.
    Same for list delegates via art. 50-A n.º 2, which refers to art. 48 n.º 5.
  - The right follows the voting, which abroad lasts «os dois dias de votação» (art. 20 n.º 3): the
    leave also covers the day before. No defect. No theorem encodes this reading.

## Other theorems
* `candidacy_timeline_worst_case`: on the worst-case path the final lists are published on day `24 - transit`, so
  before the 15-day substitution limit of art. 37 iff `transit ≤ 9`.
* `mesa_designation_chain_fits`: the art. 47 n.º 2 – 5 chain (proposals on day 22, sorteio, edital, reclamation,
  decision) ends on day 16, before the alvará of n.º 6 (day 12).
* `immunity_frames_differ`: candidates' and delegates' immunities differ unless "prisão maior" starts at 4 years.
* `mobile_desks_needed_le`: the art. 40-B n.º 3 split into `⌈n / 500⌉` desks has room for all electors.

## Left out
Purely organisational parts: who receives copies (30 n.º 6, 31, 36 n.º 1 – 2 addressees), delegation of competence
(23 n.º 3), the single acórdão per circle (35 n.º 2), content of editais (43 n.º 2, 48 n.º 2), dematerialized
registers abroad (51 n.º 5). Art. 23 n.º 4 is revoked.
-/

namespace Law.Acts.Lei_14_1979.P025

open Law

/-! ## Art. 8 and 10: candidates -/

/-- Source: Lei 14/1979 [decreto] art. 8 (vigor 1900-01-01). A candidate is entitled to leave from public or
private functions on day `k` before the election iff `1 ≤ k ≤ 30` ("nos trinta dias anteriores"); the time counts as
effective service, with pay. -/
def candidateOnLeave (isCandidate : Bool) (k : Nat) : Bool :=
  isCandidate && 1 ≤ k && k ≤ 30

/-- Source: Lei 14/1979 [decreto] art. 8 (vigor 1900-01-01). Whether a day of leave counts as effective service with
pay: always, when the leave applies. -/
def leaveCountsAsService (isCandidate : Bool) (k : Nat) : Bool := candidateOnLeave isCandidate k

/-- Source: Lei 14/1979 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A candidate may be held in preventive detention
only in flagrante delicto for a crime punishable with "prisão maior" (maximum penalty `maxYears` at least
`prisaoMaiorMin`). -/
def candidatePreventiveDetentionAllowed (prisaoMaiorMin : Nat) (flagrante : Bool) (maxYears : Nat) : Bool :=
  flagrante && decide (prisaoMaiorMin ≤ maxYears)

/-- Source: Lei 14/1979 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Criminal proceedings against a candidate
indicted ("despacho de pronúncia ou equivalente") may continue only after the proclamation of the results. -/
def candidateProceedingMayContinue (indicted resultsProclaimed : Bool) : Bool :=
  !indicted || resultsProclaimed

/-! ## Art. 20 and 41: election day and hours -/

/-- Source: Lei 14/1979 [decreto] art. 20 n.º 1 (vigor 2018-08-18). The election day is valid iff it is the same in
every circle and falls on a Sunday (`Date.weekday = 6`) or a national holiday (`holiday`, a parameter). -/
def electionDayValid (holiday : Date → Bool) (days : List Date) (d : Date) : Bool :=
  days.all (· == d) && (d.weekday == 6 || holiday d)

/-- Day of in-person voting abroad. -/
inductive AbroadDay | dayBefore | electionDay
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 20 n.º 2 e 3 (vigor 2018-08-18). In-person voting abroad is open at local
hour `h`: on the day before from 8 h to 19 h, on election day from 8 h until the national closing hour expressed in
local time (`nationalCloseLocal`). -/
def abroadPollOpen (nationalCloseLocal : Nat) : AbroadDay → Nat → Bool
  | .dayBefore, h => 8 ≤ h && h < 19
  | .electionDay, h => 8 ≤ h && h < nationalCloseLocal

/-- Source: Lei 14/1979 [decreto] art. 20 n.º 2 (vigor 2018-08-18). Days (before the election) on which in-person
voting takes place: abroad days 1 and 0, in national territory day 0 only. -/
def votingDay (abroad : Bool) (k : Nat) : Bool := k == 0 || (abroad && k == 1)

/-- Source: Lei 14/1979 [decreto] art. 41 (vigor 2018-08-18). Hour at which the voting assemblies meet in national
territory on election day: 8 h; abroad, per art. 20 n.º 2 – 3, also 8 h (local) on both voting days. -/
def assemblyMeetingHour : Nat := 8

/-- Source: Lei 14/1979 [decreto] art. 41 n.º 1 e 2 (vigor 2018-08-18). The assembly meets on day `k` iff it is a
voting day (art. 20 n.º 2 for abroad). -/
def assemblyMeets (abroad : Bool) (k : Nat) : Bool := votingDay abroad k

/-! ## Art. 22-A: coalition names and symbols (`c` = day on which the coalition was presented for annotation) -/

/-- Source: Lei 14/1979 [decreto] art. 22-A n.º 1 (vigor 1985-07-21). The TC, in section, decides on the day after
the presentation: day `c - 1`. -/
def coalitionSectionDecision (c : Nat) : Nat := c - 1

/-- Source: Lei 14/1979 [decreto] art. 22-A n.º 3 (vigor 1985-07-21). Appeal to the plenary within 24 hours of the
edital (posted immediately on the decision day, n.º 2). -/
def coalitionAppealDeadline (c : Nat) : Nat := coalitionSectionDecision c - 1

/-- Source: Lei 14/1979 [decreto] art. 22-A n.º 4 (vigor 1985-07-21). The plenary decides within 48 hours. -/
def coalitionPlenaryDeadline (c : Nat) : Nat := coalitionAppealDeadline c - 2

/-- Source: Lei 14/1979 [decreto] art. 22-A n.º 3 (vigor 1985-07-21). Who may appeal: the mandatários of any list of
any coalition or party in any circle. -/
def coalitionAppealStanding (isListMandatario : Bool) : Bool := isListMandatario

/-! ## Arts. 23 – 36: candidacies (days before the election) -/

/-- Source: Lei 14/1979 [decreto] art. 23 n.º 1 e 2 (vigor 2015-08-15). Last day for presenting candidacies: the 41st
day before the election. -/
def presentationDeadline : Nat := 41

/-- Source: Lei 14/1979 [decreto] art. 23 n.º 1 e 2 (vigor 2015-08-15). A presentation on day `k` is admissible iff
made by the competent party organ and on or before day 41. -/
def presentationTimely (byPartyOrgan : Bool) (k : Nat) : Bool := byPartyOrgan && decide (presentationDeadline ≤ k)

/-- Source: Lei 14/1979 [decreto] art. 26 n.º 2 (vigor 1999-06-27). The judge verifies regularity, documents and
eligibility in the two days after the end of the presentation period. -/
def verificationDeadline : Nat := presentationDeadline - 2

/-- Source: Lei 14/1979 [decreto] art. 27 (vigor 1999-06-27). A procedural irregularity notified on day `n` must be
cured within two days. -/
def irregularityCureDeadline (n : Nat) : Nat := n - 2

/-- Outcome for a list after the art. 28 checks. -/
inductive ListOutcome | admitted | wholeListRejected
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 28 n.º 1 a 3 (vigor 1999-06-27). Ineligible candidates are rejected; the
whole list is rejected if, within two days of notification, ineligible candidates are not replaced or an incomplete
list is not completed. -/
def listAfterCorrection (hasIneligible replacedInTime incomplete completedInTime : Bool) : ListOutcome :=
  if (hasIneligible && !replacedInTime) || (incomplete && !completedInTime) then .wholeListRejected
  else .admitted

/-- Source: Lei 14/1979 [decreto] art. 28 n.º 2 a 4 (vigor 1999-06-27). Day by which the judge makes the
rectifications: 48 hours after the two-day periods running from notification on day `n`. -/
def rectificationDeadline (n : Nat) : Nat := n - 2 - 2

/-- Source: Lei 14/1979 [decreto] art. 30 n.º 1 (vigor 2011-12-01). Standing to reclaim: candidates, their
mandatários and the parties competing in the circle; deadline two days after the art. 29 publication (day `p`). -/
def reclamationTimely (isCandidate isMandatario isCompetingParty : Bool) (p k : Nat) : Bool :=
  (isCandidate || isMandatario || isCompetingParty) && decide (p - 2 ≤ k) && decide (k ≤ p)

/-- Source: Lei 14/1979 [decreto] art. 30 n.º 2 a 4 (vigor 2011-12-01). Day by which the judge decides a reclamation
filed by day `r`: 24 h for the answer (from the mandatário of the challenged list, or of the other lists when the
challenge is against non-admission) plus 24 h for the decision. -/
def reclamationDecisionDeadline (r : Nat) : Nat := r - 1 - 1

/-- Source: Lei 14/1979 [decreto] art. 32 n.º 1 e 2 (vigor 1999-06-27). Appeal to the TC from final decisions on
candidacies: within two days of the posting of the lists under art. 30 n.º 5 (day `a`). -/
def appealTimely (a k : Nat) : Bool := decide (a - 2 ≤ k) && decide (k ≤ a)

/-- Source: Lei 14/1979 [decreto] art. 34 n.º 2 e 3 (vigor 1985-07-21). The answer to an appeal filed on day `f` is
due within 24 hours; then the autos go up to the TC (n.º 4). -/
def appealAnswerDeadline (f : Nat) : Nat := f - 1

/-- Source: Lei 14/1979 [decreto] art. 34 n.º 2 e 3 (vigor 1985-07-21). Who is notified to answer: against admission,
the mandatário of that list (for him, the candidates or the parties); against non-admission, whoever challenged the
admission under art. 30, if anyone. -/
def appealAnswerNotified (againstAdmission challengerExists : Bool) : Bool :=
  againstAdmission || challengerExists

/-- Source: Lei 14/1979 [decreto] art. 35 n.º 1 (vigor 1985-07-21). The TC plenary decides definitively within 48 h
of receiving the autos (day `r`), and communicates the decision to the judge the same day. -/
def tcDecisionDeadline (r : Nat) : Nat := r - 2

/-- Source: Lei 14/1979 [decreto] art. 36 n.º 1 e 2 (vigor 2018-08-18). The definitively admitted lists are posted
immediately and published by editais (and online) within two days of the decision on day `d`. -/
def finalPublicationDeadline (d : Nat) : Nat := d - 2

/-- Source: Lei 14/1979 [decreto] art. 36 n.º 3 (vigor 2018-08-18). The lists are published again at the voting
assemblies on the election days. -/
def republishedAtAssembly (abroad : Bool) (k : Nat) : Bool := votingDay abroad k

/-- Source: Lei 14/1979 [decreto] art. 26 n.º 2 (vigor 1999-06-27); art. 28 n.º 2 a 4 (vigor 1999-06-27);
art. 30 n.º 1 a 5 (vigor 2011-12-01); art. 32 n.º 2 (vigor 1999-06-27); art. 34 n.º 2 a 4 (vigor 1985-07-21);
art. 35 n.º 1 (vigor 1985-07-21); art. 36 n.º 1 (vigor 2018-08-18). Worst-case day of the final publication of the
lists, `transit` being the (unregulated) days for the autos to reach the TC. -/
def worstCaseFinalPublication (transit : Nat) : Nat :=
  let verified := verificationDeadline                    -- 39
  let rectified := rectificationDeadline verified          -- 35 (art. 29 publication)
  let reclaimed := rectified - 2                           -- art. 30 n.º 1
  let posted := reclamationDecisionDeadline reclaimed      -- art. 30 n.º 5
  let appealed := posted - 2                               -- art. 32 n.º 2
  let answered := appealAnswerDeadline appealed            -- art. 34
  let received := answered - transit                       -- art. 34 n.º 4
  finalPublicationDeadline (tcDecisionDeadline received)   -- arts. 35, 36

/-! ## Arts. 37, 39: substitution and withdrawal -/

/-- Grounds for substituting a candidate (art. 37 n.º 1). -/
inductive SubstGround | ineligibilityAppeal | deathOrIncapacity | withdrawal | other
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 37 n.º 1 e 2 (vigor 1900-01-01). Substitution is allowed iff on one of the
grounds a) – c) and at least 15 days before the election ("até quinze dias antes"); it is optional. For
`deathOrIncapacity` the illness must cause physical or mental impossibility (`impossibility`). -/
def substitutionAllowed (g : SubstGround) (impossibility : Bool) (k : Nat) : Bool :=
  decide (15 ≤ k) &&
    match g with
    | .ineligibilityAppeal => true
    | .deathOrIncapacity => impossibility
    | .withdrawal => true
    | .other => false

/-- Source: Lei 14/1979 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Position of the `i`-th substitute (0-based) in a
list of `eff` effective and `sup` substitute candidates: after the last suplente. -/
def substitutePosition (eff sup i : Nat) : Nat := eff + sup + i + 1

/-- Source: Lei 14/1979 [decreto] art. 39 n.º 1 (vigor 2018-08-18). Withdrawal of a list `h` hours before 0 h of
election day is lawful iff `h ≥ 48`. -/
def listWithdrawalLawful (h : Nat) : Bool := decide (48 ≤ h)

/-- Source: Lei 14/1979 [decreto] art. 39 n.º 2 e 3 (vigor 2018-08-18). Effect of a candidate's withdrawal: lawful if
by a signed declaration with notarised signature, and the list stays valid. Returns (lawful, list still valid). -/
def candidateWithdrawal (notarisedDeclaration : Bool) : Bool × Bool := (notarisedDeclaration, true)

/-! ## Arts. 40, 40-B, 43: voting assemblies -/

/-- Source: Lei 14/1979 [decreto] art. 40 n.º 1 e 2 (vigor 2020-11-12). Number of voting assemblies per freguesia is
1; it is split into sections when its electors are "sensivelmente superior a 1000" (`substantiallyAbove1000`). -/
def assemblyMustSplit (substantiallyAbove1000 : Bool) : Bool := substantiallyAbove1000

/-- Source: Lei 14/1979 [decreto] art. 40 n.º 3 (vigor 2020-11-12). Last day for the mayor's decision on splits. -/
def splitDecisionDeadline : Nat := 35

/-- Source: Lei 14/1979 [decreto] art. 40 n.º 4 (vigor 2020-11-12). An appeal on day `k` from the split decision of
day `d` is admissible iff within two days and brought by a junta de freguesia or by at least 10 electors. -/
def splitAppealAdmissible (byJunta : Bool) (electors d k : Nat) : Bool :=
  (byJunta || decide (10 ≤ electors)) && decide (d - 2 ≤ k) && decide (k ≤ d)

/-- Source: Lei 14/1979 [decreto] art. 40-B n.º 1 e 2 (vigor 2020-11-12). A municipality has at least one early
mobile voting desk, which the mayor may dispense if nobody registered for it. -/
def mobileDeskMayBeDispensed (registered : Nat) : Bool := registered == 0

/-- Source: Lei 14/1979 [decreto] art. 40-B n.º 3 (vigor 2020-11-12). Number of desks after the split: when the
registered electors are "sensivelmente superior a 500" the mayor may split so that none exceeds 500 (the minimum is
`⌈n / 500⌉`); otherwise one desk. -/
def mobileDesksNeeded (substantiallyAbove500 : Bool) (n : Nat) : Nat :=
  if substantiallyAbove500 then (n + 499) / 500 else 1

/-- Source: Lei 14/1979 [decreto] art. 40-B n.º 3 (vigor 2020-11-12). The split is decided within 24 hours of the
communication of art. 79.º-C n.º 5 (hour `c`). -/
def mobileSplitTimely (c h : Nat) : Bool := decide (c ≤ h) && decide (h ≤ c + 24)

/-- Source: Lei 14/1979 [decreto] art. 43 n.º 1 e 3 (vigor 2018-08-18). Editais on day, hour and place of the
assemblies are due by the 15th day before the election (abroad, by the president of the comissão recenseadora). -/
def assemblyEditalTimely (k : Nat) : Bool := decide (15 ≤ k)

/-! ## Art. 44, 47, 48: the mesa -/

/-- Source: Lei 14/1979 [decreto] art. 44 n.º 1 e 2 (vigor 1900-01-01). Members of a mesa: president, substitute and
three vogais (one secretary, two scrutineers). -/
def mesaSize : Nat := 1 + 1 + 3

/-- Source: Lei 14/1979 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Eligible to be a member iff the elector can read
and write Portuguese and belongs to that assembly (unless named under art. 47 n.º 3). -/
def mesaEligible (readsWritesPortuguese belongsToAssembly namedUnder47_3 : Bool) : Bool :=
  readsWritesPortuguese && (belongsToAssembly || namedUnder47_3)

/-- Justifying causes of impediment (art. 44 n.º 5). -/
structure Impediment where
  age : Nat
  illnessCertified : Bool
  movedMunicipalityCertified : Bool
  abroadProven : Bool
  urgentWorkCertified : Bool

/-- Source: Lei 14/1979 [decreto] art. 44 n.º 5 (vigor 1900-01-01). A justifying cause exists: age over 65, certified
illness, certified change of municipality, proven absence abroad, or certified urgent professional activity. -/
def justifyingCause (i : Impediment) : Bool :=
  decide (65 < i.age) || i.illnessCertified || i.movedMunicipalityCertified || i.abroadProven ||
    i.urgentWorkCertified

/-- Source: Lei 14/1979 [decreto] art. 44 n.º 4 a 6 (vigor 1900-01-01). Serving is compulsory unless force majeure or
just cause; a justifying cause must be invoked before the mayor by 3 days before the election whenever the elector
can (`couldInvokeInTime`). Returns whether the elector is excused. -/
def mesaExcused (forceMajeure : Bool) (i : Impediment) (couldInvokeInTime : Bool) (invokedOnDay : Nat) : Bool :=
  forceMajeure || (justifyingCause i && (!couldInvokeInTime || decide (3 ≤ invokedOnDay)))

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 1 (vigor 2020-11-12). Delegates choose the mesa members by the 24th
day before the election. -/
def mesaChoiceDeadline : Nat := 24

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 2 (vigor 2020-11-12). Failing agreement, written proposals (two citizens
per vacancy) are made on the 23rd or 22nd day. -/
def proposalDayValid (k : Nat) : Bool := k == 23 || k == 22

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 2 (vigor 2020-11-12). Number of citizens proposed by each delegate. -/
def proposalsPerDelegate (vacancies : Nat) : Nat := 2 * vacancies

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 2 a 5 (vigor 2020-11-12). Latest day of each step from proposals on
day `p`: sorteio within 24 h, edital within 48 h, reclamation in the next two days, decision in 24 h. -/
def mesaChainEnd (p : Nat) : Nat := p - 1 - 2 - 2 - 1

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 6 (vigor 2020-11-12). Alvará of appointment by the 12th day. -/
def alvaraDeadline : Nat := 12

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 7 (vigor 2020-11-12). A designated member justifying impossibility by
3 days before the election is replaced immediately (under n.º 2). -/
def memberReplaced (justifiedImpossibility : Bool) (k : Nat) : Bool := justifiedImpossibility && decide (3 ≤ k)

/-- Source: Lei 14/1979 [decreto] art. 47 n.º 2 (vigor 2020-11-12). Who fills a vacancy: sorteio among the proposals,
or the mayor when no citizen was proposed. -/
def vacancyFilledBySorteio (anyProposed : Bool) : Bool := anyProposed

/-- Source: Lei 14/1979 [decreto] art. 48 n.º 1 (vigor 2018-08-18). The mesa's acts and the election are null if it
is constituted before the assembly's set hour or elsewhere. -/
def mesaConstitutionNull (setHour hour : Nat) (rightPlace : Bool) : Bool :=
  decide (hour < setHour) || !rightPlace

/-- Source: Lei 14/1979 [decreto] art. 48 n.º 3 (vigor 2018-08-18). Members must be present one hour before the start
of operations. -/
def memberArrivalHour (start : Nat) : Nat := start - 1

/-- Source: Lei 14/1979 [decreto] art. 48 n.º 4 (vigor 2018-08-18). The junta president may appoint substitutes, with
the unanimous agreement of the delegates present, when at hour `h` (from `h = setHour + 1`) the mesa cannot be
constituted for lack of indispensable members. -/
def juntaMayAppointSubstitutes (setHour h : Nat) (cannotConstitute unanimousDelegates : Bool) : Bool :=
  decide (setHour + 1 ≤ h) && cannotConstitute && unanimousDelegates

/-- Source: Lei 14/1979 [decreto] art. 48 n.º 5 e 6 (vigor 2018-08-18). Mesa members are excused from work, with
pay, on the election day and the day after (`k = 0` and the day after it, encoded as `afterElection = true`); abroad
only those working for national official entities. -/
def mesaMemberOnLeave (abroad worksForNationalOfficialEntity : Bool) (k : Nat) (afterElection : Bool) : Bool :=
  (!abroad || worksForNationalOfficialEntity) && ((k == 0 && !afterElection) || (k == 1 && afterElection))

/-- Source: Lei 14/1979 [decreto] art. 50-A n.º 1 (vigor 1900-01-01). A list delegate may be detained during the
assembly only for a crime punishable with more than three years and in flagrante delicto. -/
def delegateDetentionAllowed (assemblyFunctioning flagrante : Bool) (maxYears : Nat) : Bool :=
  !assemblyFunctioning || (flagrante && decide (3 < maxYears))

/-- Source: Lei 14/1979 [decreto] art. 50-A n.º 2 (vigor 1900-01-01). List delegates enjoy the leave of art. 48
n.º 5. -/
def delegateOnLeave (abroad worksForNationalOfficialEntity : Bool) (k : Nat) (afterElection : Bool) : Bool :=
  mesaMemberOnLeave abroad worksForNationalOfficialEntity k afterElection

/-! ## Art. 51: registers -/

/-- Source: Lei 14/1979 [decreto] art. 51 n.º 1 a 3 (vigor 2020-11-12). On request, the comissão de recenseamento
provides two certified copies of the registers (only the section's pages if split), obtained at the latest two days
before the election. -/
def registerCopiesTimely (requested : Bool) (k : Nat) : Bool := requested && decide (2 ≤ k)

/-- Source: Lei 14/1979 [decreto] art. 51 n.º 1 (vigor 2020-11-12). Number of copies. -/
def registerCopies : Nat := 2

/-! ## Theorems -/

/-- Finding that depends on the reading: abroad, the mesa runs in-person voting on the day before
the election. If «idêntico direito» (art. 48 n.º 6) is leave on the two days of n.º 5, that day is
not a leave day (nor for delegates under art. 50-A n.º 2). If the right follows the two voting days
abroad, there is no defect. -/
theorem abroad_mesa_day_before_not_on_leave (off : Bool) :
    votingDay true 1 = true ∧ assemblyMeets true 1 = true ∧
    mesaMemberOnLeave true off 1 false = false ∧ delegateOnLeave true off 1 false = false := by
  cases off <;> decide

/-- In national territory the leave covers exactly the single voting day and the day after. -/
theorem national_leave_covers_voting (k : Nat) (h : votingDay false k = true) :
    mesaMemberOnLeave false false k false = true := by
  simp [votingDay] at h; subst h; rfl

/-- Worst-case candidacy timeline: final publication on day `24 - transit`. -/
theorem candidacy_timeline_worst_case (transit : Nat) :
    worstCaseFinalPublication transit = 24 - transit := by
  simp [worstCaseFinalPublication, verificationDeadline, rectificationDeadline, presentationDeadline,
    reclamationDecisionDeadline, appealAnswerDeadline, tcDecisionDeadline, finalPublicationDeadline]
  omega

/-- The final lists are published no later than the substitution limit of art. 37 iff transit ≤ 9 days. -/
theorem final_lists_before_substitution_limit (transit : Nat) :
    15 ≤ worstCaseFinalPublication transit ↔ transit ≤ 9 := by
  rw [candidacy_timeline_worst_case]; omega

/-- The art. 47 designation chain ends on day 16 at the latest (from proposals on day 22), before the alvará. -/
theorem mesa_designation_chain_fits (p : Nat) (h : proposalDayValid p = true) :
    alvaraDeadline < mesaChainEnd p ∧ mesaChainEnd p ≤ 17 := by
  simp [proposalDayValid] at h
  rcases h with rfl | rfl <;> decide

/-- The proposals day of art. 47 n.º 2 comes after the agreement deadline of n.º 1. -/
theorem proposals_after_choice (p : Nat) (h : proposalDayValid p = true) : p < mesaChoiceDeadline := by
  simp [proposalDayValid] at h; simp [mesaChoiceDeadline]; omega

/-- With penalties in whole years, the candidates' immunity (art. 10 n.º 1, "prisão maior" from `m` years) and the
delegates' immunity (art. 50-A n.º 1, "superior a três anos") differ on some penalty unless `m = 4`. -/
theorem immunity_frames_differ (m : Nat) (hm : m ≠ 4) :
    ∃ y, candidatePreventiveDetentionAllowed m true y ≠ delegateDetentionAllowed true true y := by
  by_cases h : m < 4
  · refine ⟨m, ?_⟩
    simp [candidatePreventiveDetentionAllowed, delegateDetentionAllowed]; omega
  · refine ⟨4, ?_⟩
    simp [candidatePreventiveDetentionAllowed, delegateDetentionAllowed]; omega

/-- The 40-B split into `⌈n/500⌉` desks has room for all `n` electors at ≤ 500 per desk. -/
theorem mobile_desks_needed_le (n : Nat) : n ≤ 500 * mobileDesksNeeded true n := by
  simp [mobileDesksNeeded]; omega

/-- Substitution on day 14 or later is never allowed, whatever the ground. -/
theorem no_substitution_after_day_15 (g : SubstGround) (i : Bool) (k : Nat) (hk : k < 15) :
    substitutionAllowed g i k = false := by
  simp [substitutionAllowed]; intro h; omega

/-- A coalition presented on the last day for candidacies (day 41, art. 22 n.º 1) has the TC plenary decision by
day 37, i.e. two days after the end of the art. 26 n.º 2 verification period (day 39). -/
theorem coalition_plenary_by_37 : coalitionPlenaryDeadline presentationDeadline = 37 := by decide

end Law.Acts.Lei_14_1979.P025
