import Law.Common
import Law.CRP.TribunalConstitucional

/-!
# Lei Orgânica 2/2005 (Entidade das Contas e Financiamentos Políticos), batch 007: composition, designation,
# status, competences, duty to file accounts, audits, reports, decisions, appeals and coimas

## Articles formalized
5 (composition and term), 6 (election by the Tribunal Constitucional), 8 (status: pay, residence allowance,
accumulation), 9 n.º 3 (deadline for the indicative price list), 18 (filing of party and campaign accounts,
subsidiary liability, content), 30 (party-accounts audit report and hearing), 33 (hearing before a coima decision,
party accounts), 37 (local accounts in autárquicas, 10 % cap on common and central expenses, suspension), 38
(campaign-accounts audit periods), 41 (campaign-accounts hearing), 43 (one-year decision period), 44 (hearing before
a coima decision, campaign accounts), 46 (competence for sanctions, appeal to the TC), 47 (coima frames).

## Modelling choices and readings
* Days are day numbers (`Day := Nat`, e.g. `Law.Date.toDays`), counted as calendar days; a period of N days that
  starts on day `t` is respected by an act on or before `t + N`. The statute's own rules on counting (suspension in
  holidays etc.) are not in these articles and are not encoded. "Seis meses" (art. 30 n.º 4) and "um ano"
  (art. 43 n.º 2) are calendar periods on `Law.Date`: same day N months/years later; a start on a day that does
  not exist in the target month is clamped to the last day of that month (modelling choice, not read from the DB).
* Art. 5 n.º 3: a member may be designated if he has served fewer than two terms ("renovável uma vez"). He stays in
  office until the successor takes office; no limit on that holdover is stated, so actual service can exceed
  8 years (`holdover_unbounded`); a note, not a finding.
* Art. 6 n.º 1: "maioria de oito votos" is read as at least 8 votes of the 13 judges of the TC (CRP art. 222 n.º 1,
  imported from `Law.CRP.TribunalConstitucional`), irrespective of how many are present.
* Art. 8 n.º 1: the two reference salaries (inspector-geral / subinspector-geral de Finanças) and the inspection
  supplement are parameters. n.º 11: the 50 % for accumulation is applied to the whole n.º 1 remuneration
  (salary + supplement). n.º 7: a member coming from a magistracy or public administration may opt for the pay of
  the post of origin; how that option combines with the 50 % of n.º 11 is not stated: the option is modelled as
  replacing the n.º 1 remuneration (and so the halving).
* Art. 8 n.º 2: "pode ser concedida" is discretionary: only eligibility is encoded (president, at designation no
  permanent residence in the seat locality nor within 150 km, "150 km" read as inclusive).
* Art. 9 n.º 3: "até ao dia da publicação do decreto" includes that day.
* Art. 18 n.º 2: 90 days for autárquicas, 60 otherwise, from the full payment of the public subsidy. The trigger
  does not occur for a candidacy that receives no subsidy; the same wording is in Lei 19/2003 art. 27 n.º 1, read
  from the DB. Not claimed as a finding (other provisions of Lei 19/2003 not read here may address it).
* Art. 18 n.º 3: "consoante os casos" is read as: presidential candidacy → the candidate; party or coalition list →
  the party or coalition and the first candidate of the list; citizens' group → the first proponent.
* Art. 33 n.º 3 / 44 n.º 3: "Findo o prazo" is read as: the decision is taken after the 30-day period ends.
* Art. 37 n.º 3 + art. 43 n.º 2: the one-year period is extended by the number of days during which it was suspended
  awaiting the local account.
* Art. 38: the 35 days of n.º 2 are counted from the start of the audit.
* Art. 46 n.º 5: "pode revogar ou sustentar a sua decisão, caso em que remete os autos" is read as: the records go to
  the TC when the decision is sustained (drafting note; it does not change any computed rule here).
* Art. 47: the SMN is a parameter (cents). The frames overlap: a party can be fined less than an individual for the
  same infraction (`frames_overlap`); not a finding.

## Findings
None.

## Left out
Art. 8 n.ºs 3–6, 8–10, 12 (career protection, secondment, disciplinary competence), art. 9 n.ºs 1–2 (list of
competences, market consultations), art. 18 n.º 1 second part (communication of the responsible person), art. 30
n.ºs 1–3, art. 41 n.º 1, art. 43 n.ºs 1 and 3, art. 46 n.º 3 beyond the requirements encoded: content of reports and
notifications, with no decidable condition.
-/

namespace Law.Acts.LO_2_2005.P007

open Law

/-- A day number (e.g. `Law.Date.toDays`). -/
abbrev Day := Nat

/-- Same day `k` months later, clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Composition and designation (arts. 5 and 6) -/

/-- A member of the Entidade. -/
structure Member where
  isPresident : Bool
  /-- Is a revisor oficial de contas. -/
  isROC : Bool
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 5 n.º 1 (vigor 1900-01-01). One president and two vogais. -/
def presidentCount : Nat := 1
def vogalCount : Nat := 2

/-- Source: LO 2/2005 [corpo] art. 5 n.ºs 1–2 (vigor 1900-01-01). Valid composition: one president, two vogais,
at least one ROC. -/
def validComposition (ms : List Member) : Bool :=
  (ms.filter (·.isPresident)).length == presidentCount &&
  (ms.filter (fun m => !m.isPresident)).length == vogalCount &&
  ms.any (·.isROC)

/-- Source: LO 2/2005 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Term of four years. -/
def termYears : Nat := 4
/-- Source: LO 2/2005 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Renewable once: at most two terms. -/
def maxTerms : Nat := 2

/-- Source: LO 2/2005 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A person may be (re)designated iff he has served
fewer than two terms. -/
def mayBeDesignated (termsServed : Nat) : Bool := termsServed < maxTerms

/-- Source: LO 2/2005 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A member is in office from designation until the
successor takes office (none yet: `none`), not at the end of the four years. -/
def inOffice (start : Day) (successorTakesOffice : Option Day) (t : Day) : Bool :=
  start ≤ t && match successorTakesOffice with
    | none => true
    | some s => t < s

theorem filter_split (ms : List Member) :
    (ms.filter (·.isPresident)).length + (ms.filter (fun m => !m.isPresident)).length = ms.length := by
  induction ms with
  | nil => rfl
  | cons a t ih => cases h : a.isPresident <;> simp [h] <;> omega

theorem composition_size (ms : List Member) (h : validComposition ms = true) : ms.length = 3 := by
  unfold validComposition presidentCount vogalCount at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  have := filter_split ms
  omega

/-- By designation alone a member serves at most 8 years. -/
theorem max_designated_years : termYears * maxTerms = 8 := rfl

/-- No ceiling on the holdover: while no successor takes office the member stays in office at any later day. -/
theorem holdover_unbounded (start t : Day) (h : start ≤ t) : inOffice start none t = true := by
  simp [inOffice, h]

/-- Source: LO 2/2005 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Elected in a list by the TC plenary with at least
8 votes. -/
def electionVotes : Nat := 8

/-- Source: LO 2/2005 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The list is elected iff it gets at least 8 votes. -/
def listElected (votesFor : Nat) : Bool := electionVotes ≤ votesFor

/-- 8 of the 13 judges is more than an absolute majority (7) and less than two thirds (9). -/
theorem eight_between_majorities :
    2 * electionVotes > Law.CRP.TribunalConstitucional.judges ∧ 2 * 7 > Law.CRP.TribunalConstitucional.judges ∧
    3 * electionVotes < 2 * Law.CRP.TribunalConstitucional.judges ∧
    3 * 9 ≥ 2 * Law.CRP.TribunalConstitucional.judges := by decide

/-- A plenary that only meets the quorum (7 present) cannot elect: at least 8 judges must be present. -/
theorem quorum_insufficient (present votes : Nat) (hv : votes ≤ present) (h : listElected votes = true) :
    Law.CRP.TribunalConstitucional.quorum Law.CRP.TribunalConstitucional.judges present ∧ present ≥ 8 := by
  simp [listElected, electionVotes] at h
  unfold Law.CRP.TribunalConstitucional.quorum Law.CRP.TribunalConstitucional.judges; omega

/-! ## Status (art. 8) -/

/-- Pay parameters of art. 8 n.º 1 (all in cents per month). -/
structure PayParams where
  inspectorGeral : Cents
  subinspectorGeral : Cents
  /-- Suplemento de função inspectiva for the president. -/
  supplementPresident : Cents
  /-- Suplemento de função inspectiva for the vogais. -/
  supplementVogal : Cents

/-- Source: LO 2/2005 [corpo] art. 8 n.º 1 (vigor 2019-01-01). President: pay of inspector-geral de Finanças; vogal:
subinspector-geral; plus the inspection supplement in both cases. -/
def baseRemuneration (p : PayParams) (isPresident : Bool) : Cents :=
  if isPresident then p.inspectorGeral + p.supplementPresident
  else p.subinspectorGeral + p.supplementVogal

/-- Source: LO 2/2005 [corpo] art. 8 n.º 11 (vigor 2019-01-01). Accumulation: 50 % of the remuneration
(exact half, in units of half a cent: the result is `2 ×` cents). -/
def remunerationTwice (p : PayParams) (isPresident exclusive : Bool) : Int :=
  if exclusive then 2 * baseRemuneration p isPresident else baseRemuneration p isPresident

/-- Origin of a member, for the option of art. 8 n.º 7. -/
inductive Origin where
  | magistrate        -- magistrado judicial ou do Ministério Público
  | publicAdmin       -- funcionário ou agente da administração central, regional, local ou de institutos públicos
  | companyWorker     -- trabalhador de empresa pública ou privada (n.º 9)
  | other
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 8 n.º 7 (vigor 2019-01-01). Magistrates and public servants may opt for the pay
of the post of origin. -/
def mayOptForOriginPay : Origin → Bool
  | .magistrate | .publicAdmin => true
  | _ => false

/-- Source: LO 2/2005 [corpo] art. 8 n.ºs 1, 7, 11 (vigor 2019-01-01). Monthly pay, doubled (half-cent units). -/
def payTwice (p : PayParams) (isPresident exclusive : Bool) (o : Origin) (optsOrigin : Bool)
    (originPay : Cents) : Int :=
  if optsOrigin && mayOptForOriginPay o then 2 * originPay
  else remunerationTwice p isPresident exclusive

theorem accumulation_half (p : PayParams) (pres : Bool) :
    remunerationTwice p pres false * 2 = remunerationTwice p pres true := by
  simp [remunerationTwice]; omega

/-- Source: LO 2/2005 [corpo] art. 8 n.º 2 (vigor 2019-01-01). Radius (km) around the seat. -/
def residenceRadiusKm : Nat := 150

/-- Source: LO 2/2005 [corpo] art. 8 n.º 2 (vigor 2019-01-01). Eligibility for State housing or a residence
allowance: only the president, without permanent residence (at designation) in the seat locality or within 150 km. -/
def housingEligible (isPresident residesInSeatLocality : Bool) (distanceKm : Nat) : Bool :=
  isPresident && !residesInSeatLocality && residenceRadiusKm < distanceKm

theorem vogal_never_housing (r : Bool) (d : Nat) : housingEligible false r d = false := rfl

/-! ## Price list (art. 9 n.º 3) -/

/-- Source: LO 2/2005 [corpo] art. 9 n.º 3 (vigor 2018-04-20). The indicative price list is disclosed in time (on or
before the day the decree setting the election is published) and without data identifying the source. -/
def priceListCompliant (disclosed decreePublished : Day) (identifiesSource : Bool) : Bool :=
  disclosed ≤ decreePublished && !identifiesSource

/-! ## Filing of accounts (art. 18) -/

/-- Kind of election. -/
inductive Election where
  | autarquicas
  | other
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 18 n.º 2 (vigor 2018-04-20). Days to file the campaign accounts after the full
payment of the public subsidy: 90 for autárquicas, 60 otherwise. -/
def campaignFilingDays : Election → Nat
  | .autarquicas => 90
  | .other => 60

/-- Source: LO 2/2005 [corpo] art. 18 n.º 2 (vigor 2018-04-20). Campaign accounts filed in time (`none`: subsidy not
yet fully paid, so the period has not started and any filing is early, hence in time). -/
def campaignFiledInTime (e : Election) (subsidyFullyPaid : Option Day) (filed : Day) : Bool :=
  match subsidyFullyPaid with
  | none => true
  | some p => filed ≤ p + campaignFilingDays e

/-- Source: Lei 19/2003 [corpo] art. 27 n.º 1 (vigor 2018-04-20). Same periods (90 / 60 days after full payment of the
subsidy) for each candidacy to file its campaign accounts. -/
def lei19FilingDays : Election → Nat
  | .autarquicas => 90
  | .other => 60

/-- The two acts set the same filing periods. -/
theorem filing_periods_agree (e : Election) : campaignFilingDays e = lei19FilingDays e := by
  cases e <;> rfl

/-- Kind of candidacy, for art. 18 n.º 3. -/
inductive Candidacy where
  | presidential
  | partyOrCoalition
  | citizensGroup
  deriving DecidableEq, Repr

/-- Persons subsidiarily liable with the financial agent. -/
inductive Liable where
  | candidate
  | partyOrCoalition
  | firstCandidate
  | firstProponent
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 18 n.º 3 (vigor 2018-04-20). Who is subsidiarily liable with the financial agent. -/
def subsidiarilyLiable : Candidacy → List Liable
  | .presidential => [.candidate]
  | .partyOrCoalition => [.partyOrCoalition, .firstCandidate]
  | .citizensGroup => [.firstProponent]

/-- Source: LO 2/2005 [corpo] art. 18 n.º 4 (vigor 2018-04-20). The accounts must show expenses, amount and source of
the financing received. -/
def accountsContentComplete (showsExpenses showsAmount showsSource : Bool) : Bool :=
  showsExpenses && showsAmount && showsSource

/-- Source: LO 2/2005 [corpo] art. 18 n.º 1 (vigor 2018-04-20). Parties file accounts every year, in written and
electronic form. -/
def partyAccountsFiled (year : Nat) (filedYears : List Nat) (written electronic : Bool) : Bool :=
  filedYears.contains year && written && electronic

/-! ## Party accounts: report, hearing, decision (arts. 30 and 33) -/

/-- Source: LO 2/2005 [corpo] art. 30 n.º 4 (vigor 1900-01-01). The report is due at most six months after receipt
of the accounts. -/
def reportDeadline (received : Date) : Date := addMonths received 6

/-- Source: LO 2/2005 [corpo] art. 30 n.º 5 (vigor 1900-01-01). Parties may reply to the report within 30 days. -/
def partyReportReplyDays : Nat := 30

/-- Source: LO 2/2005 [corpo] art. 30 n.º 5 (vigor 1900-01-01). A party's reply to the report is in time. -/
def partyReportReplyInTime (notified reply : Day) : Bool := reply ≤ notified + partyReportReplyDays

/-- Source: LO 2/2005 [corpo] art. 33 n.ºs 2–3 (vigor 2018-04-20). Hearing of 30 days on the intended coima decision
(party accounts). -/
def partyCoimaHearingDays : Nat := 30

/-- Source: LO 2/2005 [corpo] art. 33 n.º 2 (vigor 2018-04-20). Reply to the notice of intended decision in time. -/
def partyCoimaReplyInTime (notified reply : Day) : Bool := reply ≤ notified + partyCoimaHearingDays

/-- Source: LO 2/2005 [corpo] art. 33 n.ºs 1, 3 (vigor 2018-04-20). The decision on sanctions may only be taken after
the party was notified and the 30-day period has ended. -/
def partyCoimaDecisionAllowed (notified : Option Day) (decision : Day) : Bool :=
  match notified with
  | none => false
  | some n => n + partyCoimaHearingDays < decision

/-! ## Campaign accounts (arts. 37, 38, 41, 43, 44) -/

/-- Source: Lei 19/2003 [corpo] art. 27 n.º 5 (vigor 2018-04-20). Period (max. 90 days) given to file the local
account when the Entidade asks for it in autárquicas. -/
def localAccountDays : Nat := 90

/-- Source: LO 2/2005 [corpo] art. 37 n.º 1 (vigor 2018-04-20). The local account (asked only in autárquicas, when
the Entidade deems it necessary) is filed in time: within the 90 days of Lei 19/2003 art. 27 n.º 5. -/
def localAccountInTime (e : Election) (deemedNecessary : Bool) (notified filed : Day) : Bool :=
  e == .autarquicas && deemedNecessary && filed ≤ notified + localAccountDays

/-- Source: LO 2/2005 [corpo] art. 37 n.º 2 (vigor 2018-04-20). Cap on common and central expenses: 10 %. -/
def commonExpensesRate : Rate := 10000

/-- Source: LO 2/2005 [corpo] art. 37 n.º 2 (vigor 2018-04-20). For a party in more than one autarquia, the account
of common and central expenses is at most 10 % of the global limit for all its autárquicas candidacies (exact
comparison in units of 10⁻⁵ cent). Not applicable (true) for a party in a single autarquia. -/
def commonExpensesWithinCap (autarquias : Nat) (commonExpenses globalLimit : Cents) : Bool :=
  if autarquias > 1 then decide (commonExpenses * 100000 ≤ scaled globalLimit commonExpensesRate) else true

theorem cap_iff (n : Nat) (c g : Cents) (hn : n > 1) :
    commonExpensesWithinCap n c g = true ↔ 10 * c ≤ g := by
  unfold commonExpensesWithinCap scaled commonExpensesRate
  rw [if_pos hn]; simp only [decide_eq_true_eq]; unfold Cents Rate at *; omega

/-- Source: LO 2/2005 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Audit starts within 5 days of receipt. -/
def auditStartDays : Nat := 5
/-- Source: LO 2/2005 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Audit concluded within 35 days (from its start). -/
def auditDurationDays : Nat := 35

/-- Source: LO 2/2005 [corpo] art. 38 n.ºs 1–2 (vigor 1900-01-01). Audit periods respected. -/
def auditInTime (received start finish : Day) : Bool :=
  received ≤ start && start ≤ received + auditStartDays && finish ≤ start + auditDurationDays

theorem audit_done_by_40 (r s f : Day) (h : auditInTime r s f = true) : f ≤ r + 40 := by
  simp only [auditInTime, auditStartDays, auditDurationDays, Bool.and_eq_true, decide_eq_true_eq] at h; unfold Day at *; omega

/-- Source: LO 2/2005 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Candidacies may reply to the audit report within
10 days. -/
def campaignReportReplyDays : Nat := 10

/-- Source: LO 2/2005 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Reply in time. -/
def campaignReportReplyInTime (notified reply : Day) : Bool := reply ≤ notified + campaignReportReplyDays

/-- Campaign candidacies get a third of the reply period given to parties on their annual-accounts report. -/
theorem campaign_reply_shorter : 3 * campaignReportReplyDays = partyReportReplyDays := rfl

/-- Source: LO 2/2005 [corpo] art. 43 n.º 2 (vigor 2018-04-20). Decision at most one year after the end of the
filing period of the campaign accounts. -/
def campaignDecisionDeadline (endOfFiling : Date) : Date := addMonths endOfFiling 12

/-- Source: LO 2/2005 [corpo] art. 37 n.º 3 (vigor 2018-04-20). The art. 43 period is suspended until the local
account is received: the deadline (day number) moves by the suspended days. -/
def campaignDecisionDeadlineDay (endOfFiling : Date) (suspendedDays : Nat) : Day :=
  (campaignDecisionDeadline endOfFiling).toDays + suspendedDays

/-- Source: LO 2/2005 [corpo] art. 43 n.º 2 (vigor 2018-04-20). Decision in time. -/
def campaignDecisionInTime (endOfFiling : Date) (suspendedDays : Nat) (decision : Day) : Bool :=
  decision ≤ campaignDecisionDeadlineDay endOfFiling suspendedDays

theorem suspension_only_extends (e : Date) (s d : Nat) (h : campaignDecisionInTime e 0 d = true) :
    campaignDecisionInTime e s d = true := by
  simp only [campaignDecisionInTime, campaignDecisionDeadlineDay, decide_eq_true_eq] at *; unfold Day at *; omega

example : campaignDecisionDeadline ⟨2026, 2, 28⟩ = ⟨2027, 2, 28⟩ := by decide
example : campaignDecisionDeadline ⟨2024, 2, 29⟩ = ⟨2025, 2, 28⟩ := by decide

/-- Source: LO 2/2005 [corpo] art. 44 n.ºs 2–3 (vigor 2018-04-20). Hearing of 30 days on the intended coima decision
(campaign accounts). -/
def campaignCoimaHearingDays : Nat := 30

/-- Source: LO 2/2005 [corpo] art. 44 n.º 2 (vigor 2018-04-20). Reply in time. -/
def campaignCoimaReplyInTime (notified reply : Day) : Bool := reply ≤ notified + campaignCoimaHearingDays

/-- Source: LO 2/2005 [corpo] art. 44 n.ºs 1, 3 (vigor 2018-04-20). Decision on sanctions only after notice and the
end of the 30-day period. -/
def campaignCoimaDecisionAllowed (notified : Option Day) (decision : Day) : Bool :=
  match notified with
  | none => false
  | some n => n + campaignCoimaHearingDays < decision

/-! ## Sanctions and appeals (arts. 46 and 47) -/

/-- Source of a sanction. -/
inductive SanctionSource where
  | thisLaw
  | lei19_2003
  | otherLaw
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 46 n.º 1 (vigor 2018-04-20). The Entidade may apply the sanctions of this law
and of Lei 19/2003, except criminal ones. -/
def entidadeCompetent (src : SanctionSource) (criminal : Bool) : Bool :=
  !criminal && (src == .thisLaw || src == .lei19_2003)

/-- Source: LO 2/2005 [corpo] art. 46 n.º 4 (vigor 2018-04-20). Appeal period: 30 days from notification. -/
def appealDays : Nat := 30

/-- Source: LO 2/2005 [corpo] art. 46 n.ºs 3–4 (vigor 2018-04-20). Appeal admissible: within 30 days of notification;
in party-accounts matters, by request to the president of the Entidade with its grounds. -/
def appealAdmissible (partyAccounts : Bool) (notified lodged : Day) (toPresident withGrounds : Bool) : Bool :=
  lodged ≤ notified + appealDays && (!partyAccounts || (toPresident && withGrounds))

/-- Source: LO 2/2005 [corpo] art. 46 n.º 2 (vigor 2018-04-20). The appeal to the TC suspends the decision: the
decision is enforceable only if no admissible appeal is pending. -/
def decisionEnforceable (appealPending : Bool) : Bool := !appealPending

/-- Offender category of art. 47. -/
inductive Offender where
  | individual   -- mandatário financeiro, candidato presidencial, primeiro candidato, primeiro proponente
  | party
  deriving DecidableEq, Repr

/-- Source: LO 2/2005 [corpo] art. 47 n.ºs 1–2 (vigor 2018-04-20). Coima frame in multiples of the SMN:
individuals 2–32, parties 6–96. -/
def frameSMN : Offender → Nat × Nat
  | .individual => (2, 32)
  | .party => (6, 96)

/-- Source: LO 2/2005 [corpo] art. 47 n.ºs 1–2 (vigor 2018-04-20). A coima (cents) lies in the frame, given the
monthly SMN (cents). -/
def coimaInFrame (o : Offender) (smn : Cents) (coima : Cents) : Bool :=
  decide ((frameSMN o).1 * smn ≤ coima) && decide (coima ≤ (frameSMN o).2 * smn)

/-- Source: LO 2/2005 [corpo] art. 47 n.º 3 (vigor 2018-04-20). Who pays a coima applied to an individual: the party
may subrogate itself in the payment. -/
def payer (o : Offender) (partySubrogates : Bool) : Offender :=
  match o with
  | .individual => if partySubrogates then .party else .individual
  | .party => .party

/-- The party frame is exactly three times the individual frame. -/
theorem party_frame_triple :
    (frameSMN .party).1 = 3 * (frameSMN .individual).1 ∧
    (frameSMN .party).2 = 3 * (frameSMN .individual).2 := by decide

/-- The frames overlap: with a positive SMN, any coima between 6 and 32 SMN fits both. -/
theorem frames_overlap (smn c : Cents) (h1 : 6 * smn ≤ c) (h2 : c ≤ 32 * smn) (hs : 0 < smn) :
    coimaInFrame .individual smn c = true ∧ coimaInFrame .party smn c = true := by
  simp only [coimaInFrame, frameSMN, Bool.and_eq_true, decide_eq_true_eq]; unfold Cents at *; omega

end Law.Acts.LO_2_2005.P007
