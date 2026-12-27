import Law.Common
import Law.Prazos.Counting

/-!
# DL 173/1998 — Estatuto da Câmara dos Despachantes Oficiais (CDO), batch 013

## Articles formalized
Decreto art. 2; anexo arts. 6, 7, 8, 10, 12, 15, 16, 17, 19, 23, 24, 39-D, 42, 43,
46, 47, 55, 58, 59, 61, 63, 67, 68.

## Modelling choices and readings
* Day counts are `Nat` (days); time spans in years are compared on calendar dates by shifting the year
  (`plusYears`), so "dentro do prazo de cinco anos" / "nos dois anos anteriores" are inclusive at the end.
* Art. 7: «mais de cinco anos de profissão» is five years and one day: the input has the whole
  months and the days beyond them, and the caller adds up the periods.
* Art. 8 n.º 2: «em dívida há mais de seis meses» is counted from the day since which the
  contribution is owed: only after the corresponding day six months later (`addMonths`).
* Judgment facts ("motivo justificado", "negligência grave", "afecte gravemente a dignidade") are `Bool` inputs.
* Art. 68 n.º 1 c): the multa frame is in escudos as printed (10000$00 – 200000$00); no euro conversion is
  applied because none is in the article text.
* Art. 12 n.º 1 «metade e mais um»: encoded literally as `2·present ≥ N + 2`; the alternative "absolute
  majority" reading (`2·present > N`) is also given and `half_plus_one_readings_differ` shows they diverge for
  odd N.
* Art. 68 n.º 4 «é aplicável quando» is read as the (only) ground for the 2–10 year suspension, parallel to
  n.ºs 2–3.

## Findings
None.

## Notes (not findings)
* The DB prints DL 173/98 as it stood in 2007, but Lei 112/2015 replaced the whole statute: by its
  art. 2 it «passa a designar-se Estatuto da Ordem dos Despachantes Oficiais com a redação
  constante do anexo I à presente lei», republished in anexo II. This module formalizes the text
  of the batch, which is the old one.
* Art. 39-D c) against art. 61 n.º 2 (`selos_deadlines_disjoint`) was listed as a finding and is
  withdrawn, because Lei 112/2015 replaced both. In the old text the director executivo notifies
  the payment of selo de garantia differences «em prazo não superior a oito dias», while the sums
  owed to the CDO, selos included (art. 61 n.º 1 b)), are paid in periods that «não poderão ser
  inferiores a 15 dias»; art. 61 n.º 2 also gives the notification to the tesoureiro, by
  registered letter. In the new statute (Lei 112/2015, anexo II, art. 64 n.º 2) the sums are paid
  «nos prazos concedidos para o efeito» and, only «na falta de pagamento voluntário», the
  tesoureiro notifies the member to pay «no prazo de 15 dias»; that is the only period it fixes,
  and the director executivo no longer has that task (art. 52).
* Art. 68: boundaries overlap (6 months fits d) and e); 2 years fits e) and f)): `six_month_suspension_two_frames`.
* Art. 67 n.º 3 compares only durations; read as a replacement it could shorten the n.º 2 period of a
  titular de órgão; read as an extension (the evident purpose) it cannot. `art67_readings_differ` shows the
  case; the module uses the extension reading `prescriptionEnd`.
* Art. 8 n.º 2 (6-month debt tolerance) adds nothing if a suspended inscription (art. 61 n.º 3, after an unpaid
  deadline) means not being «no pleno exercício dos seus direitos» (n.º 1): `art8_n2_idle_if_suspension_bars`.
* Art. 61 n.º 1 g) cites «alínea d) do artigo 23.º» (now: naming commissions for exceptional work; the
  appointment power is alínea f)) and «alínea h) do artigo 35.º» (art. 35 is revoked in the DB). Wrong
  cross-references after renumbering; the duty itself is unaffected.
* Art. 19 n.º 2 excepts «extinção de secções» (art. 47), though none of art. 14 d), e), f), g), h), j) names it.
* Art. 23 heading line is duplicated in the DB text («Ao conselho directivo compete:» twice) — DB artefact.

## Left out
Pure competence lists (art. 23 n.º 1, art. 39-D a), b), d), f)–l), art. 59 except d) and h),
art. 6 n.º 3, art. 46 n.ºs 1–3, art. 47 n.º 4, art. 58 n.ºs 2–3).
-/

namespace Law.Acts.DL_173_1998.P013
open Law

/-- Same calendar day `k` years later (29 Feb maps to the invalid 29 Feb, which still orders correctly). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Decreto art. 2 — transitional provisions -/

/-- Source: DL 173/1998 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Deadline (months from entry into force) for the outgoing direcção's transitional tasks. -/
def transitionalMonths : Nat := 6

/-- The four tasks of art. 2 n.º 1 a)–d). -/
structure TransitionalTasks where
  electionsPrepared : Bool
  functioningActs : Bool
  posseGiven : Bool
  accountsRendered : Bool

/-- Source: DL 173/1998 [decreto] art. 2 n.º 1 a)-d) (vigor 1900-01-01). Duty met iff all four tasks done within six months of entry into force. -/
def transitionalDutyMet (t : TransitionalTasks) (monthsElapsedAtCompletion : Nat) : Bool :=
  t.electionsPrepared && t.functioningActs && t.posseGiven && t.accountsRendered &&
    decide (monthsElapsedAtCompletion ≤ transitionalMonths)

/-- Source: DL 173/1998 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Holders of a customs alvará under prior law have a right to register in the CDO. -/
def priorAlvaraRightToRegister (holdsCustomsAlvaraUnderPriorLaw : Bool) : Bool :=
  holdsCustomsAlvaraUnderPriorLaw

/-! ## Arts. 6, 7, 63 — elections, mandates, eligibility -/

/-- Source: DL 173/1998 [anexo] art. 6 n.º 2 (vigor 2007-06-12). Mandate of the members of CDO organs, in years. -/
def mandateYears : Nat := 3

/-- Source: DL 173/1998 [anexo] art. 6 n.º 1 (vigor 2007-06-12). Who elects: the CDO president and every organ member are chosen by the assembleia geral (`true`), never co-opted or appointed. -/
def validlyElected (chosenByGeneralAssembly : Bool) : Bool := chosenByGeneralAssembly

/-- Year in which a mandate started in `startYear` ends (art. 6 n.º 2). -/
def mandateEndYear (startYear : Nat) : Nat := startYear + mandateYears

/-- Source: DL 173/1998 [anexo] art. 15 n.º 3 (vigor 2007-06-12). Electoral AG held at the December meeting every three years. -/
def isElectoralDecember (year lastElectionYear : Nat) : Bool :=
  decide (lastElectionYear ≤ year) && (year - lastElectionYear) % 3 == 0

/-- The cadence of art. 15 n.º 3 coincides with the mandate of art. 6 n.º 2. -/
theorem electoral_cycle_matches_mandate (y : Nat) :
    isElectoralDecember (y + mandateYears) y = true := by
  simp [isElectoralDecember, mandateYears]

/-- Disciplinary penalties, art. 68 n.º 1 a)–f), in increasing severity. -/
inductive Penalty
  | advertencia | censura | multa | suspAte6m | susp6mA2a | susp2aA10a
  deriving DecidableEq, Repr

/-- Severity rank (art. 68 n.º 1 order). -/
def Penalty.rank : Penalty → Nat
  | .advertencia => 0 | .censura => 1 | .multa => 2
  | .suspAte6m => 3 | .susp6mA2a => 4 | .susp2aA10a => 5

/-- Source: DL 173/1998 [anexo] art. 7 (vigor 2007-06-12). Only officials with more than five years
of profession may be elected president of the CDO or of any organ (`daysInProfession`: days beyond
the whole months). -/
def presidentSeniorityOk (monthsInProfession daysInProfession : Nat) : Bool :=
  decide (60 < monthsInProfession) ||
    (monthsInProfession == 60 && decide (0 < daysInProfession))

/-- Five years to the day are not enough; five years and twenty days are. -/
example : presidentSeniorityOk 60 0 = false ∧ presidentSeniorityOk 60 20 = true := by
  decide +kernel

/-- A past disciplinary penalty with its date. -/
structure PastPenalty where
  pen : Penalty
  date : Date

/-- Source: DL 173/1998 [anexo] art. 63 a)-b) (vigor 1900-01-01). Ineligible if not in full rights or penalised with multa or worse in the two years before the election. -/
def ineligible (fullRights : Bool) (history : List PastPenalty) (election : Date) : Bool :=
  !fullRights ||
    history.any (fun p => decide (Penalty.multa.rank ≤ p.pen.rank) && decide (p.date ≤ election) &&
      decide (election ≤ plusYears p.date 2))

/-- Combined eligibility for an organ seat (art. 63) and, for presidencies, art. 7. -/
def eligibleFor (president : Bool) (monthsInProfession daysInProfession : Nat) (fullRights : Bool)
    (history : List PastPenalty) (election : Date) : Bool :=
  !ineligible fullRights history election &&
    (!president || presidentSeniorityOk monthsInProfession daysInProfession)

/-- A censure (below multa) never bars election. -/
theorem censure_never_bars (d e : Date) :
    ineligible true [⟨.censura, d⟩] e = false := by
  simp [ineligible, Penalty.rank]

/-! ## Arts. 8, 10, 12 — general assembly: seats, convocation, quorum -/

/-- Source: DL 173/1998 [anexo] art. 8 n.ºs 1-2 (vigor 1900-01-01). Seat in the AG on `today`: full
rights and no contribution owed for more than six months (`arrearsSince`: since when). -/
def agSeat (fullRights : Bool) (arrearsSince : Option Date) (today : Date) : Bool :=
  fullRights && !arrearsSince.any fun since => decide (Law.Prazos.addMonths since 6 < today)

/-- Owed since 2 March 2026: six months end on 2 September, and twenty days later the seat is
lost. -/
example : agSeat true (some ⟨2026, 3, 2⟩) ⟨2026, 9, 2⟩ = true ∧
    agSeat true (some ⟨2026, 3, 2⟩) ⟨2026, 9, 22⟩ = false := by
  decide +kernel

/-- If any arrears suspends the inscription and suspension removes full rights (art. 61 n.º 3 read with
art. 8 n.º 1), the seat rule collapses to "full rights and no arrears at all": the six-month tolerance of
art. 8 n.º 2 is never used. -/
theorem art8_n2_idle_if_suspension_bars (fullRights : Bool) (arrearsSince : Option Date)
    (today : Date) (bar : arrearsSince.isSome = true → fullRights = false) :
    agSeat fullRights arrearsSince today = (fullRights && arrearsSince.isNone) := by
  cases arrearsSince with
  | none => simp [agSeat]
  | some since => simp [agSeat, bar rfl]

/-- A convocation of the AG. -/
structure Convocation where
  daysNotice : Nat
  electoral : Bool
  nationalDailies : Nat
  hasLisbonDaily : Bool
  hasPortoDaily : Bool
  circularToAll : Bool
  statesDayHourPlace : Bool

/-- Source: DL 173/1998 [anexo] art. 10 n.ºs 1-2 (vigor 1900-01-01). Valid AG convocation: ≥10 days' notice (≥60 if electoral), ≥2 national dailies incl. one of Lisbon and one of Porto, circular to all. -/
def convocationValid (c : Convocation) : Bool :=
  decide (c.daysNotice ≥ (if c.electoral then 60 else 10)) &&
    decide (c.nationalDailies ≥ 2) && c.hasLisbonDaily && c.hasPortoDaily &&
    c.circularToAll && c.statesDayHourPlace

/-- Source: DL 173/1998 [anexo] art. 12 n.º 1 (vigor 1900-01-01). «metade e mais um» read literally: present ≥ N/2 + 1. -/
def firstCallQuorumLiteral (members present : Nat) : Bool := decide (2 * present ≥ members + 2)

/-- Alternative reading of art. 12 n.º 1 as an absolute majority. -/
def firstCallQuorumMajority (members present : Nat) : Bool := decide (2 * present > members)

/-- The two readings of «metade e mais um» differ exactly when N is odd (e.g. 4 of 7). -/
theorem half_plus_one_readings_differ :
    firstCallQuorumMajority 7 4 = true ∧ firstCallQuorumLiteral 7 4 = false := by decide

theorem half_plus_one_readings_agree_even (k p : Nat) :
    firstCallQuorumLiteral (2 * k) p = firstCallQuorumMajority (2 * k) p := by
  simp only [firstCallQuorumLiteral, firstCallQuorumMajority]
  by_cases h : 2 * p ≥ 2 * k + 2 <;> by_cases h' : 2 * p > 2 * k <;> simp [h, h'] <;> omega

/-- Source: DL 173/1998 [anexo] art. 12 n.ºs 1-3 (vigor 1900-01-01). AG constituted: at the set hour with the first-call quorum; one hour later with anyone present, except an AG requested under art. 16 n.º 1 c), which needs 2/3 of the subscribers. -/
def agConstituted (members present : Nat) (minutesAfterSetHour : Nat)
    (requestedByMembers : Bool) (subscribers presentSubscribers : Nat) : Bool :=
  firstCallQuorumLiteral members present ||
    (decide (minutesAfterSetHour ≥ 60) &&
      (if requestedByMembers then decide (3 * presentSubscribers ≥ 2 * subscribers) else true))

/-- Source: DL 173/1998 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Each official may represent at most three members, by proxy. -/
def proxiesOk (represented : Nat) (proxiesShown : Nat) : Bool :=
  decide (represented ≤ 3) && decide (proxiesShown ≥ represented)

/-! ## Arts. 15, 16, 17, 19 — meetings, extraordinary meetings, motions, majorities -/

/-- Source: DL 173/1998 [anexo] art. 15 n.ºs 1-3 (vigor 2007-06-12). Business of the ordinary AG by month: March = prior-year accounts; December = next-year budget (and, triennially, elections). -/
inductive OrdinaryItem | accountsPriorYear | budgetNextYear | elections
  deriving DecidableEq, Repr

def ordinaryMeetingMonth : OrdinaryItem → Nat
  | .accountsPriorYear => 3 | .budgetNextYear => 12 | .elections => 12

/-- Who requests an extraordinary AG (art. 16 n.º 1). -/
inductive ExtraRequester
  | agPresident
  | substitute
  | otherOrgan (favour members : Nat)
  | members (subscribers totalInFullRights : Nat)

/-- Source: DL 173/1998 [anexo] art. 16 n.ºs 1-2 (vigor 2007-06-12). Extraordinary AG validly requested: by the AG president or substitute, by an organ deciding by simple majority, or by ≥10% of officials in full rights; the request is written with agenda and place. -/
def extraordinaryRequestValid (r : ExtraRequester) (written hasAgenda hasPlace : Bool) : Bool :=
  let fromOther := match r with
    | .agPresident | .substitute => true
    | .otherOrgan f n => decide (2 * f > n)
    | .members s t => decide (10 * s ≥ t)
  match r with
  | .agPresident | .substitute => true
  | _ => fromOther && written && hasAgenda && hasPlace

/-- Source: DL 173/1998 [anexo] art. 17 n.º 1 (vigor 2007-06-12). A motion of praise or censure is admitted (and must be voted) iff subscribed by ≥30 officials present. -/
def motionAdmitted (subscribersPresent : Nat) : Bool := decide (subscribersPresent ≥ 30)

/-- Source: DL 173/1998 [anexo] art. 17 n.º 2 (vigor 2007-06-12). Dismissal on approval of a second censure in the same mandate, voted in a different assembly. Input: ids of the assemblies that approved a censure in this mandate. -/
def dismissedByCensure (approvingAssemblies : List Nat) : Bool :=
  decide (approvingAssemblies.eraseDups.length ≥ 2)

/-- Two censures approved in the same assembly do not dismiss. -/
theorem same_assembly_censures_do_not_dismiss (a : Nat) :
    dismissedByCensure [a, a] = false := by
  simp [dismissedByCensure, List.eraseDups_cons, List.filter]

/-- Matters of art. 14 that art. 19 n.º 2 subjects to a qualified majority. -/
inductive AgMatter
  | statuteAmendment   -- 14 d)
  | internalRegulations -- 14 e)
  | feesAndQuotas      -- 14 f)
  | sealValue          -- 14 g)
  | substitutionRules  -- 14 h)
  | deontologicalCode  -- 14 j)
  | other
  deriving DecidableEq, Repr

def AgMatter.qualified : AgMatter → Bool
  | .other => false
  | _ => true

/-- Source: DL 173/1998 [anexo] art. 19 n.ºs 1-2 (vigor 2007-06-12). AG decisions: plurality of votes of members present and represented; for art. 14 d)-h), j) matters, 2/3 of the valid votes of members present (proxies excluded). -/
def agApproved (m : AgMatter) (favourAll againstAll favourPresent validVotesPresent : Nat) : Bool :=
  if m.qualified then decide (3 * favourPresent ≥ 2 * validVotesPresent)
  else decide (favourAll > againstAll)

/-- Proxy votes can carry an ordinary matter but are irrelevant for a qualified one. -/
theorem proxies_irrelevant_for_qualified (m : AgMatter) (h : m.qualified = true)
    (fa aa fa' aa' fp vp : Nat) :
    agApproved m fa aa fp vp = agApproved m fa' aa' fp vp := by
  simp [agApproved, h]

/-! ## Arts. 23, 24 — conselho directivo -/

/-- Source: DL 173/1998 [anexo] art. 23 n.º 2 (vigor 2007-06-12). Articles of a sociedade de despachantes (n.º 1 ab)) are deemed approved 30 days after submission unless decided earlier. -/
def pactApproved (expressDecision : Option Bool) (daysSinceSubmission : Nat) : Bool :=
  match expressDecision with
  | some b => b
  | none => decide (daysSinceSubmission ≥ 30)

/-- Source: DL 173/1998 [anexo] art. 24 n.ºs 1-3 (vigor 2007-06-12). Conselho directivo: convened by the CDO president or two members; quorum = president (or substitute) plus a simple majority of members; decides by simple majority of members present. -/
def cdMeetingConvened (byPresident : Bool) (requestingMembers : Nat) : Bool :=
  byPresident || decide (requestingMembers ≥ 2)

def cdQuorum (presidentOrSubstitutePresent : Bool) (members present : Nat) : Bool :=
  presidentOrSubstitutePresent && decide (2 * present > members)

def cdDecides (present favour : Nat) : Bool := decide (2 * favour > present)

/-! ## Arts. 39-D, 61 — debts to the CDO -/

/-- Source: DL 173/1998 [anexo] art. 39-D c) (vigor 2007-06-12). Payment deadline for selo de garantia differences notified by the director executivo: at most eight days. -/
def selosDifferenceDeadlineOk (days : Nat) : Bool := decide (days ≤ 8)

/-- Source: DL 173/1998 [anexo] art. 39-D e) (vigor 2007-06-12). After the payment deadline lapses unpaid, the debtor is reported to the conselho deontológico e fiscalizador. -/
def reportToCDF (daysSinceNotice deadline : Nat) (paid : Bool) : Bool :=
  !paid && decide (daysSinceNotice > deadline)

/-- Source: DL 173/1998 [anexo] art. 61 n.º 2 (vigor 2001-03-03). Deadlines for any sum owed to the CDO (quotas, vinhetas, taxas, multas, services) may not be under 15 days. -/
def cdoPaymentDeadlineOk (days : Nat) : Bool := decide (days ≥ 15)

/-- Source: DL 173/1998 [anexo] art. 61 n.º 3 (vigor 2001-03-03). Inscription suspended while voluntary payment is missing after the deadline. -/
def inscriptionSuspended (daysSinceNotice deadline : Nat) (paid : Bool) : Bool :=
  !paid && decide (daysSinceNotice > deadline)

/-- Source: DL 173/1998 [anexo] art. 61 n.º 1 d), e), l) (vigor 2001-03-03). 30-day reporting duties (deposit of company articles, amendments, change of professional domicile). -/
def reportingDutyMet (daysTaken : Nat) : Bool := decide (daysTaken ≤ 30)

/-- In the text of the batch, no payment period for selo differences satisfies both art. 39-D c)
(≤ 8 days) and art. 61 n.º 2 (≥ 15 days). Lei 112/2015 replaced both articles: see the notes. -/
theorem selos_deadlines_disjoint (d : Nat) :
    ¬ (selosDifferenceDeadlineOk d = true ∧ cdoPaymentDeadlineOk d = true) := by
  simp [selosDifferenceDeadlineOk, cdoPaymentDeadlineOk]; omega

/-! ## Arts. 42, 43 — lists and caretaker functions -/

/-- An electoral list. -/
structure ElectoralList where
  daysBeforeElection : Nat
  national : Bool
  subscribers : List Nat
  candidates : List Nat
  coversAllOrgans : Bool
  substitutesPerOrgan : List (Bool × Bool) -- (one from Lisbon section, one from Porto section)

/-- Source: DL 173/1998 [anexo] art. 42 n.ºs 1, 3-5 (vigor 2007-06-12). List admitted: filed ≥30 days before; ≥30 subscribers (national) or ≥10 (regional); all organs; two substitutes per organ (Lisbon + Porto); no subscriber is a candidate. -/
def listAdmitted (l : ElectoralList) : Bool :=
  decide (l.daysBeforeElection ≥ 30) &&
    decide (l.subscribers.length ≥ (if l.national then 30 else 10)) &&
    l.coversAllOrgans && l.substitutesPerOrgan.all (fun p => p.1 && p.2) &&
    l.subscribers.all (fun s => !l.candidates.contains s)

/-- Source: DL 173/1998 [anexo] art. 43 (vigor 2007-06-12). Outgoing holders stay in caretaker functions until posse, which must occur within 30 days of the results. -/
def possePromptly (daysAfterResults : Nat) : Bool := decide (daysAfterResults ≤ 30)

def inCaretakerFunctions (mandateEnded posseOfSuccessors : Bool) : Bool :=
  mandateEnded && !posseOfSuccessors

/-- With electoral convocation ≥60 days before (art. 10 n.º 2), the list window after convocation is ≥30 days. -/
theorem list_window_after_convocation (conv election : Nat) (h : conv + 60 ≤ election) :
    conv + 30 ≤ election - 30 := by omega

/-! ## Arts. 46, 47 — internal referendum -/

/-- Source: DL 173/1998 [anexo] art. 46 n.º 4 (vigor 1900-01-01). Proposals subscribed by ≥20% of members in full rights cannot be amended. -/
def referendumProposalLocked (subscribers membersInFullRights : Nat) : Bool :=
  decide (5 * subscribers ≥ membersInFullRights)

/-- Kind of referendum question (art. 47). -/
inductive RefKind | ordinary | dissolution | sectionExtinction
  deriving DecidableEq, Repr

/-- Source: DL 173/1998 [anexo] art. 47 n.º 1 (vigor 2007-06-12). Binding only if voters exceed half of the registered members. -/
def referendumBinding (voters registered : Nat) : Bool := decide (2 * voters > registered)

/-- Source: DL 173/1998 [anexo] art. 47 n.ºs 2-3 (vigor 2007-06-12). Approval: dissolution needs 2/3 of all registered; section extinction also 2/3 of that section's members; otherwise a binding majority. -/
def referendumApproved (k : RefKind) (favour against voters registered sectionFavour sectionMembers : Nat) :
    Bool :=
  match k with
  | .ordinary => referendumBinding voters registered && decide (favour > against)
  | .dissolution => decide (3 * favour ≥ 2 * registered)
  | .sectionExtinction =>
      referendumBinding voters registered && decide (favour > against) &&
        decide (3 * sectionFavour ≥ 2 * sectionMembers)

/-- A dissolution approval by 2/3 of the registered members already meets the turnout rule of n.º 1. -/
theorem dissolution_approval_implies_binding (favour voters registered : Nat)
    (hv : favour ≤ voters) (hpos : registered > 0)
    (h : referendumApproved .dissolution favour 0 voters registered 0 0 = true) :
    referendumBinding voters registered = true := by
  simp [referendumApproved, referendumBinding] at *; omega

/-! ## Arts. 55, 58, 59 — budget and members' information rights -/

/-- Source: DL 173/1998 [anexo] art. 55 n.º 1 (vigor 2007-06-12). Budget project for year Y+1 prepared by 15 November of year Y. -/
def budgetProjectTimely (budgetYear : Nat) (prepared : Date) : Bool :=
  decide (prepared ≤ (⟨budgetYear - 1, 11, 15⟩ : Date))

/-- Source: DL 173/1998 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Budget proposal and accounts sent to all officials ≥10 days before the AG. -/
def documentsSentTimely (daysBeforeAG : Nat) : Bool := decide (daysBeforeAG ≥ 10)

/-- Source: DL 173/1998 [anexo] art. 59 d) (vigor 1900-01-01). Right to examine budget and accounts in the eight days before the AG. -/
def examinationWindow (daysBeforeAG : Nat) : Bool := decide (1 ≤ daysBeforeAG ∧ daysBeforeAG ≤ 8)

/-- Source: DL 173/1998 [anexo] art. 59 h) (vigor 1900-01-01). Quota exemption for incapacity, retirement, or voluntary temporary suspension. -/
def quotaExempt (incapacity retired voluntaryTemporarySuspension : Bool) : Bool :=
  incapacity || retired || voluntaryTemporarySuspension

/-- Documents sent on time (art. 58) are in members' hands throughout the art. 59 d) window. -/
theorem documents_precede_examination (sent day : Nat) (hs : documentsSentTimely sent = true)
    (hd : examinationWindow day = true) : day < sent := by
  simp [documentsSentTimely, examinationWindow] at *; omega

/-! ## Arts. 67, 68 — disciplinary limitation and penalties -/

/-- Facts for disciplinary limitation. -/
structure DiscCase where
  infraction : Date
  organHolder : Bool
  cessation : Date
  criminalYears : Option Nat  -- limitation of the criminal procedure, if also a crime

/-- Source: DL 173/1998 [anexo] art. 67 n.ºs 1-3 (vigor 1900-01-01). End of disciplinary limitation: 3 years from the infraction, or from cessation for organ holders; extended to the criminal period when longer (extension reading). -/
def prescriptionEnd (c : DiscCase) : Date :=
  let base := if c.organHolder then plusYears c.cessation 3 else plusYears c.infraction 3
  match c.criminalYears with
  | some k => if k > 3 then
      (let crim := plusYears c.infraction k
       if base ≤ crim then crim else base)
    else base
  | none => base

/-- Replacement reading of art. 67 n.º 3: the criminal period simply replaces the disciplinary one. -/
def prescriptionEndReplacement (c : DiscCase) : Date :=
  match c.criminalYears with
  | some k => if k > 3 then plusYears c.infraction k
      else if c.organHolder then plusYears c.cessation 3 else plusYears c.infraction 3
  | none => if c.organHolder then plusYears c.cessation 3 else plusYears c.infraction 3

/-- The two readings diverge for an organ holder whose cessation comes long after the infraction. -/
theorem art67_readings_differ :
    let c : DiscCase := ⟨⟨2010, 1, 1⟩, true, ⟨2020, 1, 1⟩, some 5⟩
    prescriptionEnd c = ⟨2023, 1, 1⟩ ∧ prescriptionEndReplacement c = ⟨2015, 1, 1⟩ := by
  decide

/-- Source: DL 173/1998 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Liability survives suspension and resignation for prior facts. -/
def liabilityPersists (factBeforeExit : Bool) (_suspendedOrResigned : Bool) : Bool := factBeforeExit

/-- A proposed sanction with its grounds. -/
structure Sanction where
  pen : Penalty
  multaEscudos : Nat      -- relevant for `multa`
  suspensionMonths : Nat  -- relevant for suspensions
  grossNegligenceOrDisinterest : Bool
  gravelyAffectsDignity : Bool
  crimeOverTwoYearsPrison : Bool
  unanimous : Bool

/-- Source: DL 173/1998 [anexo] art. 68 n.ºs 1-4, 7 (vigor 2001-03-03). Lawful sanction: multa 10000$00–200000$00; suspension ≤6 m (gross negligence/disinterest), 6 m–2 y (grave harm to dignity), 2–10 y (crime > 2 y prison); suspensions only by unanimity. -/
def sanctionLawful (s : Sanction) : Bool :=
  match s.pen with
  | .advertencia | .censura => true
  | .multa => decide (10000 ≤ s.multaEscudos ∧ s.multaEscudos ≤ 200000)
  | .suspAte6m => decide (1 ≤ s.suspensionMonths ∧ s.suspensionMonths ≤ 6) &&
      s.grossNegligenceOrDisinterest && s.unanimous
  | .susp6mA2a => decide (6 ≤ s.suspensionMonths ∧ s.suspensionMonths ≤ 24) &&
      s.gravelyAffectsDignity && s.unanimous
  | .susp2aA10a => decide (24 ≤ s.suspensionMonths ∧ s.suspensionMonths ≤ 120) &&
      s.crimeOverTwoYearsPrison && s.unanimous

/-- Source: DL 173/1998 [anexo] art. 68 n.º 8 (vigor 2001-03-03). Suspensions must be communicated to the DGAIEC and published in the CDO bulletin. -/
def mustCommunicateAndPublish (p : Penalty) : Bool := decide (3 ≤ p.rank)

/-- Source: DL 173/1998 [anexo] art. 68 n.º 6 (vigor 2001-03-03). Recidivism: same-type infraction within five years of the previous one. -/
def recidivist (sameType : Bool) (previous current : Date) : Bool :=
  sameType && decide (previous ≤ current) && decide (current ≤ plusYears previous 5)

/-- Source: DL 173/1998 [anexo] art. 68 n.º 5 (vigor 2001-03-03). Accumulation: several types of infraction, or the same one several times. -/
def accumulation (distinctTypes occurrences : Nat) : Bool :=
  decide (distinctTypes ≥ 2) || decide (occurrences ≥ 2)

/-- Overlapping frames: a six-month suspension fits both d) and e), each with its own ground. -/
theorem six_month_suspension_two_frames :
    sanctionLawful ⟨.suspAte6m, 0, 6, true, false, false, true⟩ = true ∧
    sanctionLawful ⟨.susp6mA2a, 0, 6, false, true, false, true⟩ = true := by decide

/-- Without unanimity no suspension is ever lawful (n.º 7). -/
theorem suspension_needs_unanimity (s : Sanction) (h : 3 ≤ s.pen.rank) (hu : s.unanimous = false) :
    sanctionLawful s = false := by
  cases s with
  | mk pen m k g d c u =>
    subst hu
    cases pen <;> simp_all [sanctionLawful, Penalty.rank]

end Law.Acts.DL_173_1998.P013
