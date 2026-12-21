import Law.Common
import Law.Eleicoes.Hondt
import Law.Idades.Ages

/-!
# Decreto-Lei n.º 248-B/2008 (Regime jurídico das federações desportivas) — batch 007

## Articles formalized
Context `corpo`: 8 (publication of activity: 15-day deadline, three-year windows, data
protection), 15 (utilidade pública desportiva: four-year term tied to the Olympic cycle, late grants end with the
cycle, one entity per modality), 16 (15-day publicity deadline), 17 (mandatory consultations, 30-day opinion
deadline), 19 (relevante interesse desportivo nacional), 21 (suspension grounds, effects, one-year limit,
renewal), 22 (causes of cessation, notification 60 days before expiry), 24 (renewal year, tacit renewal after 90
days), 27 (liga profissional: end of delegation, 33,3 % sex threshold), 32 (mandatory organs, 33,3 % threshold),
33 (lists, odd organs, Hondt, 10 % signature cap), 34 (20 % review request, 30-day deadline, next-season effect),
35 (30 to 120 delegates, one vote, one entity), 36 (representation shares and rounding), 38 (others at most
3 %), 43 and 44 (law-degree composition, 45/75-day decision deadlines), 48 (eligibility, five-year bars),
50 (four-year mandates, three-mandate limit, transitional extra mandate, cooling-off, renunciation bar),
51 (loss of mandate, conflict-of-interest relatives), 53 (disciplinary regime: process required for suspension
over one month, no indefinite penalties, appeal), 64 (six-month adaptation deadline).
Triaged: none (empty triage file).

## Modelling choices and readings
* Day periods are calendar days with `Date.addDays` (the statute does not say working days). "Seis meses",
  "um ano", "cinco anos", "quatro anos" are calendar months/years (`addMonths`, clamped to the month's last day).
* Percentages are milli-percent (`Law.Rate`, 1 % = 1000). "Não pode ser inferior a 33,3 %" is read as
  `1000·c ≥ 333·n` for each sex (exact, no rounding).
* Art. 36 n.º 7 rounding is applied to each category separately, half-up ("consoante atingir ou não as cinco
  décimas"), against the whole assembly.
* Art. 19: the Olympic/Paralympic criterion is read as sufficient on its own; a) and b) are alternatives
  ("um dos seguintes requisitos"). "Adequada distribuição geográfica" is a `Bool` input.
* Art. 21 n.º 4 "eventualmente renovável por idêntico período": both readings (one renewal / repeated renewals) are
  encoded; `suspension_singleRenewal_bound` and `suspension_repeated_unbounded` show how they differ. Not a finding:
  the text does not decide it and n.º 5 speaks of "o despacho de renovação" in the singular.
* Judgment calls (gravity of illegalities, "motivo atendível", persistence after notice, complexity of the cause,
  "relevante interesse") are `Bool` inputs. Discretionary powers ("pode") are modelled as permissions, never as
  outcomes.
* Art. 50 n.º 2: mandates are counted per organ; the transitional clause lets a holder who at entry into force had
  completed or was serving at least the third consecutive mandate serve one more beyond that count.

## Findings
* Art. 36 n.º 7: depends on the reading. Each share is «arredondado para a unidade imediatamente
  superior ou inferior consoante atingir ou não as cinco décimas, sem prejuízo do disposto no n.º 1
  do artigo anterior».
  - Each share is rounded on its own, for any assembly from 30 to 120 delegates: the rounded quotas
    often do not add up to the assembly. For 30 delegates they are 11+11+5+2+2 = 31
    (`rounding_overshoots_at_minimum`; with professional competitions,
    `professional_rounding_overshoots`), for 32 they are 31 (`rounding_undershoots`), and 48 of the
    91 sizes fail (`rounding_mismatch_common`). The text has no rule for the difference.
  - The statutes fix the number of delegates (art. 35 n.º 1, «nos termos estabelecidos nos
    estatutos», which n.º 7 keeps), and can choose one for which the quotas add up, as they do for
    the other 43 sizes. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 36 n.º 5 says the remaining 30 % are distributed "nos termos do número anterior" (n.º 4, the redistribution
  rule) although the split itself is in n.º 3; n.º 4 refers back to n.º 3, so the rule is recoverable. It also says
  clubs get "não ... superior a 70 %" and then "os restantes 30 %", which presupposes exactly 70 %.
* Arts. 27 n.º 6 / 32 n.º 3: a single-member organ can never meet a 33,3 % threshold for each sex
  (`singleMember_never_complies`). Whether the Presidente (art. 32 n.º 1 b)) is an "órgão de administração" is not
  stated here, so this is recorded only as a note. The sanction regime (art. 6 of Lei 62/2017) is not modelled.
* Art. 50 n.º 2 counts mandates "num mesmo órgão", so moving between organs restarts the count (design choice).

## Left out
* The substantive content of the documents to publish (art. 8 a)-h)) beyond their list, the content
  of the portaria of art. 16 n.º 1, the internal competences of the assembleia geral
  (art. 34 n.º 1).
-/

namespace Law.Acts.DL_248_B_2008.P007

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (29 February clamped to 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `k` days before `t` (saturating). -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Art. 8 — publication of activity -/

/-- Items of art. 8 n.º 1 a)–h). -/
inductive PubItem
  | statutes | disciplinaryDecisions | budgetsAccounts | plansReports
  | governingBodies | contacts | sportsCompanies | otherData
  deriving DecidableEq, Repr

/-- Source: DL 248-B/2008 [corpo] art. 8 n.º 1 (vigor 2017-09-02). Deadline to publish on the federation's website
data that became relevant/updated on `t`: 15 days. -/
def publicationDeadline (t : Date) : Date := t.addDays 15

/-- Source: DL 248-B/2008 [corpo] art. 8 n.º 1 (vigor 2017-09-02). Publication is timely iff on or before the
15-day deadline. -/
def publicationTimely (changed published : Date) : Bool := decide (published ≤ publicationDeadline changed)

/-- Source: DL 248-B/2008 [corpo] art. 8 n.º 1 c), d) (vigor 2017-09-02). Budgets, accounts, plans and reports
must cover the last three years: the years `cur-3 … cur-1`. -/
def threeYearWindow (cur y : Nat) : Bool := decide (cur - 3 ≤ y ∧ y < cur)

/-- Source: DL 248-B/2008 [corpo] art. 8 n.º 2 (vigor 2017-09-02). Items whose publication must observe the
personal data protection regime: b), g) and h). -/
def dataProtectionApplies : PubItem → Bool
  | .disciplinaryDecisions | .sportsCompanies | .otherData => true
  | _ => false

/-! ## Arts. 15, 16, 17, 19 — granting the status -/

/-- Source: DL 248-B/2008 [corpo] art. 15 n.º 1 e n.º 2 (vigor 2014-06-28). Year in which a status granted on a
request in `requestYear`, within the Olympic cycle starting in `cycleStart`, ends: always the end of that cycle
(four years after its start), so late requests get a shorter term. -/
def statusEndYear (cycleStart _requestYear : Nat) : Nat := cycleStart + 4

/-- Source: DL 248-B/2008 [corpo] art. 15 n.º 1 e n.º 2 (vigor 2014-06-28). Term in years of the status. -/
def statusTermYears (cycleStart requestYear : Nat) : Nat := statusEndYear cycleStart requestYear - requestYear

/-- Source: DL 248-B/2008 [corpo] art. 15 n.º 1 (vigor 2014-06-28). Eligibility for the status: one entity per
modality (no other holder), already holding simple public utility, pursuing the art. 2 objectives, with relevant
national sporting interest (art. 19) and meeting the other requirements. -/
def eligibleUPD (otherHolderForModality simpleUtility pursuesArt2 relevantInterest otherReqs : Bool) : Bool :=
  !otherHolderForModality && simpleUtility && pursuesArt2 && relevantInterest && otherReqs

theorem late_grant_shorter (s r : Nat) (h : s < r) (h4 : r < s + 4) : statusTermYears s r < 4 := by
  unfold statusTermYears statusEndYear; omega

theorem unicity (a b c d : Bool) : eligibleUPD true a b c d = false := by
  simp [eligibleUPD]

/-- Source: DL 248-B/2008 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The minister publicises the request (DR notice
and IDP website) within 15 days of its receipt. -/
def requestPublicityDeadline (received : Date) : Date := received.addDays 15

/-- Consulted entities (art. 17). -/
inductive Consulted | COP | CDP | CPP
  deriving DecidableEq, Repr

/-- Source: DL 248-B/2008 [corpo] art. 17 n.º 1 (vigor 2014-06-28). Entities that must be heard: COP and CDP, and
also the Comité Paralímpico when the federation is responsible for disability sport. -/
def mustHear (disabilityFederation : Bool) : Consulted → Bool
  | .COP | .CDP => true
  | .CPP => disabilityFederation

/-- Source: DL 248-B/2008 [corpo] art. 17 n.º 2 (vigor 2014-06-28). Opinion due within 30 days of receipt of the
request for an opinion. -/
def opinionDeadline (received : Date) : Date := received.addDays 30

/-- Source: DL 248-B/2008 [corpo] art. 19 (vigor 2014-06-28). Relevant national sporting interest: Olympic or
Paralympic modality of an international federation, or a) at least 500 registered practitioners with adequate
geographic distribution, or b) activity projecting Portugal internationally. -/
def relevantNationalInterest (olympicOrParalympic : Bool) (practitioners : Nat) (adequateDistribution
    projectsInternationally : Bool) : Bool :=
  olympicOrParalympic || (decide (500 ≤ practitioners) && adequateDistribution) || projectsInternationally

theorem interest_threshold (n : Nat) :
    relevantNationalInterest false n true false = decide (500 ≤ n) := by
  simp [relevantNationalInterest]

/-! ## Art. 21 — suspension -/

/-- Grounds of art. 21 n.º 1 a)–e) as inputs. -/
structure SuspensionGrounds where
  seriousIllegalities : Bool       -- a) graves ilegalidades no exercício de poderes públicos
  repeatedPublicityBreach : Bool   -- a) violação reiterada das regras de publicitação
  internalRulesBreach : Bool       -- a) regras de organização e funcionamento
  antiDopingOrIntegrity : Bool     -- b)
  taxOrSocialSecurity : Bool       -- c)
  contractProgramBreach : Bool     -- d)
  otherLegalCase : Bool            -- e)

/-- Source: DL 248-B/2008 [corpo] art. 21 n.º 1 (vigor 2017-09-02). The minister MAY suspend (reasoned
despacho) iff one of the grounds a)–e) holds. -/
def maySuspend (g : SuspensionGrounds) : Bool :=
  g.seriousIllegalities || g.repeatedPublicityBreach || g.internalRulesBreach || g.antiDopingOrIntegrity ||
    g.taxOrSocialSecurity || g.contractProgramBreach || g.otherLegalCase

/-- Source: DL 248-B/2008 [corpo] art. 21 n.º 4 (vigor 2017-09-02). Suspension fixed for at most one year (12
months); each renewal "por idêntico período" again at most 12 months. `renewals` is the number of renewals;
`singleRenewal` selects the reading that allows only one. -/
def suspensionLawful (singleRenewal : Bool) (months : List Nat) : Bool :=
  months.all (· ≤ 12) && (!singleRenewal || decide (months.length ≤ 2))

/-- Source: DL 248-B/2008 [corpo] art. 21 n.º 4 (vigor 2017-09-02). The federation may request lifting when the
grounds have disappeared; lifting is a power of the minister. -/
def mayRequestLifting (groundsDisappeared : Bool) : Bool := groundsDisappeared

/-- Source: DL 248-B/2008 [corpo] art. 21 n.º 2 c), g) (vigor 2017-09-02). While a suspension with effect c) runs,
no new contrato-programa may be signed; with g), competition results carry no sporting effect. -/
def newContractAllowed (suspended effectC : Bool) : Bool := !(suspended && effectC)

def sumL (l : List Nat) : Nat := l.foldr (· + ·) 0

theorem suspension_singleRenewal_bound (l : List Nat) (h : suspensionLawful true l = true) : sumL l ≤ 24 := by
  simp [suspensionLawful] at h
  obtain ⟨hall, hlen⟩ := h
  match l, hall, hlen with
  | [], _, _ => simp [sumL]
  | [a], hall, _ => simp [sumL] at *; omega
  | [a, b], hall, _ => simp [sumL] at *; omega
  | _ :: _ :: _ :: _, _, hlen => simp at hlen

theorem suspension_repeated_unbounded (k : Nat) :
    suspensionLawful false (List.replicate (k + 1) 12) = true ∧ sumL (List.replicate (k + 1) 12) = 12 * (k + 1) := by
  constructor
  · simp [suspensionLawful]
  · induction k with
    | zero => simp [sumL]
    | succ n ih => simp only [List.replicate_succ, sumL, List.foldr] at *; omega

/-! ## Arts. 22 and 24 — cessation and renewal -/

/-- Source: DL 248-B/2008 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The status ends with extinction of the
federation, cancellation, or expiry of the term without renewal. -/
def statusCeases (extinct cancelled termExpired renewed : Bool) : Bool :=
  extinct || cancelled || (termExpired && !renewed)

/-- Source: DL 248-B/2008 [corpo] art. 22 n.º 2 (vigor 1900-01-01). If 60 days before expiry no renewal request
has been filed, the minister must notify the federation to file it. -/
def mustNotifyForRenewal (expiry today : Date) (requestFiled : Bool) : Bool :=
  decide (subDays expiry 60 ≤ today) && !requestFiled

/-- Source: DL 248-B/2008 [corpo] art. 24 n.º 1 (vigor 2014-06-28). Renewal must be requested during the year of
the Summer Olympic Games. -/
def renewalRequestInTime (summerGamesYear request : Date) : Bool := request.y == summerGamesYear.y

/-- Source: DL 248-B/2008 [corpo] art. 24 n.º 3 (vigor 2014-06-28). With no decision 90 days after the request,
the status is tacitly renewed for another four years: returns the date of tacit renewal. -/
def tacitRenewalDate (request : Date) : Date := request.addDays 90

/-- Source: DL 248-B/2008 [corpo] art. 24 n.º 3 (vigor 2014-06-28). Tacitly renewed on `today`. -/
def tacitlyRenewed (request today : Date) (decided : Bool) : Bool :=
  !decided && decide (tacitRenewalDate request ≤ today)

/-- Source: DL 248-B/2008 [corpo] art. 24 n.º 3 (vigor 2014-06-28). Term of a renewal, in years. -/
def renewalTermYears : Nat := 4

/-! ## Arts. 27 and 32 — organs and sex balance -/

/-- Source: DL 248-B/2008 [corpo] art. 27 n.º 6 (vigor 2024-02-16); art. 32 n.º 3 (vigor 2024-02-16). Each sex is at
least 33,3 % of the members designated to an administration or supervisory organ. -/
def sexBalanced (women men : Nat) : Bool :=
  decide (333 * (women + men) ≤ 1000 * women) && decide (333 * (women + men) ≤ 1000 * men)

theorem singleMember_never_complies (w m : Nat) (h : w + m = 1) : sexBalanced w m = false := by
  simp [sexBalanced]; omega

theorem threeMembers_need_both (w m : Nat) (h : w + m = 3) : sexBalanced w m = true ↔ (1 ≤ w ∧ 1 ≤ m) := by
  simp [sexBalanced]; omega

/-- Source: DL 248-B/2008 [corpo] art. 27 n.º 2 (vigor 2024-02-16). The federation must report to the minister when
the league persists, after express notice, in breaching an obligation that may lead to suspension under art. 21. -/
def federationMustReport (notified persists obligationUnderArt21 : Bool) : Bool :=
  notified && persists && obligationUnderArt21

/-- Source: DL 248-B/2008 [corpo] art. 27 n.º 2 e n.º 3 (vigor 2024-02-16). The minister MAY end the delegation
(after reporting and hearing the CND); the end may be lifted, again after hearing the CND, when the grounds
disappear. -/
def mayEndDelegation (reported cndHeard : Bool) : Bool := reported && cndHeard
def mayLiftEndOfDelegation (cndHeard groundsDisappeared : Bool) : Bool := cndHeard && groundsDisappeared

/-- Organs of art. 32 n.º 1. -/
inductive Organ | assembly | president | board | fiscal | discipline | justice | refereeing
  deriving DecidableEq, Repr

def Organ.all : List Organ := [.assembly, .president, .board, .fiscal, .discipline, .justice, .refereeing]

/-- Source: DL 248-B/2008 [corpo] art. 32 n.º 1 e n.º 2 (vigor 2024-02-16). The structure contains at least the
seven organs (whatever their name, n.º 2). -/
def hasMandatoryOrgans (has : Organ → Bool) : Bool := Organ.all.all has

/-! ## Art. 33 — elections -/

/-- Source: DL 248-B/2008 [corpo] art. 33 n.º 3 (vigor 2014-06-28). Organs d)–g) (fiscal, discipline, justice,
refereeing) are elected on their own lists and have an odd number of members. -/
def oddRequired : Organ → Bool
  | .fiscal | .discipline | .justice | .refereeing => true
  | _ => false

def compositionOk (o : Organ) (members : Nat) : Bool := !oddRequired o || members % 2 == 1

/-- Source: DL 248-B/2008 [corpo] art. 33 n.º 2 (vigor 2014-06-28). A presidential candidacy is admitted only with
candidacies to the organs of art. 32. -/
def presidentialCandidacyAdmitted (withOrganLists : Bool) : Bool := withOrganLists

/-- Source: DL 248-B/2008 [corpo] art. 33 n.º 4 (vigor 2014-06-28). Discipline and justice councils: seats by
proportional representation, Hondt highest average (reusing `Law.Eleicoes.Hondt`). -/
def councilSeats (votes : List Nat) (seats : Nat) : List Nat := Law.Eleicoes.Hondt.seatsL votes seats

/-- Source: DL 248-B/2008 [corpo] art. 33 n.º 5 (vigor 2014-06-28). Statutes may not require list signatures from
more than 10 % of the delegates. -/
def signatureRequirementLawful (required delegates : Nat) : Bool := decide (10 * required ≤ delegates)

/-- With two lists, an odd council never splits evenly. -/
theorem odd_council_two_lists_no_tie (v : Nat → Nat) (M : Nat) (hodd : M % 2 = 1) :
    Law.Eleicoes.Hondt.hondt v 2 M 0 ≠ Law.Eleicoes.Hondt.hondt v 2 M 1 := by
  have h := Law.Eleicoes.Hondt.hondt_sum v (n := 2) (by decide) M
  simp [Law.Eleicoes.Hondt.sumTo] at h
  omega

/-! ## Arts. 34, 35, 36, 38 — general assembly -/

/-- Source: DL 248-B/2008 [corpo] art. 34 n.º 2 e n.º 3 (vigor 2014-06-28). A request to review a regulation needs
at least 20 % of the delegates, filed within 30 days of the publication (art. 8) of its approval, and cannot
target the regulations ratified under n.º 1 e). -/
def reviewRequestAdmissible (signers delegates : Nat) (published filed : Date) (ratifiedRegulation : Bool) : Bool :=
  decide (delegates ≤ 5 * signers) && decide (filed ≤ published.addDays 30) && !ratifiedRegulation

/-- Source: DL 248-B/2008 [corpo] art. 34 n.º 4 (vigor 2014-06-28). Amendments take effect from the start of the
next season, unless imposed by law, court or administration: returns the season index in which they apply. -/
def amendmentEffectiveSeason (approvalSeason : Nat) (imposed : Bool) : Nat :=
  if imposed then approvalSeason else approvalSeason + 1

/-- Source: DL 248-B/2008 [corpo] art. 35 (vigor 1900-01-01). Between 30 and 120 delegates, each representing a
single entity, one vote each. -/
def assemblySizeOk (n : Nat) : Bool := decide (30 ≤ n ∧ n ≤ 120)

def delegateValid (entitiesRepresented : Nat) : Bool := entitiesRepresented == 1

def votesOf (delegatesPresent : Nat) : Nat := delegatesPresent

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 7 (vigor 2014-06-28). Delegates for a share `r` (milli-percent) of an
assembly of `n`: rounded half-up. -/
def roundedDelegates (r n : Nat) : Nat := (r * n + 50000) / 100000

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 1 e n.º 3 (vigor 2014-06-28). Collective modality, no professional
competition: national clubs 35 %, regional clubs 35 %, practitioners 15 %, referees 7,5 %, coaches 7,5 %. -/
def collectiveShares : List Nat := [35000, 35000, 15000, 7500, 7500]

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 2 (vigor 2014-06-28). With professional competitions the national
35 % is split into 25 % professional clubs and 10 % other national clubs. -/
def professionalShares : List Nat := [25000, 10000, 35000, 15000, 7500, 7500]

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 3 e n.º 4 (vigor 2014-06-28). Agents' 30 % (practitioners,
referees, coaches) with the share of missing referees and/or coaches redistributed proportionally. -/
def agentShares (hasReferees hasCoaches : Bool) : Nat × Nat × Nat :=
  match hasReferees, hasCoaches with
  | true, true => (15000, 7500, 7500)
  | false, true => (20000, 0, 10000)
  | true, false => (20000, 10000, 0)
  | false, false => (30000, 0, 0)

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 5 (vigor 2014-06-28). Individual modality: clubs/associations at most
70 %, the same number of delegates for each entity. -/
def individualClubsOk (clubDelegates : List Nat) (n : Nat) : Bool :=
  decide (100 * sumL clubDelegates ≤ 70 * n) &&
    (match clubDelegates with | [] => true | d :: ds => ds.all (· == d))

/-- Source: DL 248-B/2008 [corpo] art. 36 n.º 1 (vigor 2014-06-28). Collective modality: clubs and sports companies
at least 70 % of the delegates. -/
def collectiveClubsOk (clubDelegates n : Nat) : Bool := decide (70 * n ≤ 100 * clubDelegates)

def totalRounded (shares : List Nat) (n : Nat) : Nat := sumL (shares.map (roundedDelegates · n))

theorem collective_shares_sum : sumL collectiveShares = 100000 := by decide
theorem professional_shares_sum : sumL professionalShares = 100000 := by decide
theorem agentShares_sum (a b : Bool) :
    (agentShares a b).1 + (agentShares a b).2.1 + (agentShares a b).2.2 = 30000 := by
  cases a <;> cases b <;> decide

/-- Finding that depends on the reading: if each share is rounded on its own for any size, the
quotas of the legal minimum of 30 delegates need 31. There is no defect if the statutes have to
choose a size for which they add up. -/
theorem rounding_overshoots_at_minimum :
    assemblySizeOk 30 = true ∧ totalRounded collectiveShares 30 = 31 := by decide

/-- The same finding, under the same reading: with 32 delegates the quotas fill only 31 seats. -/
theorem rounding_undershoots : assemblySizeOk 32 = true ∧ totalRounded collectiveShares 32 = 31 := by decide

/-- The same finding, under the same reading, with professional competitions. -/
theorem professional_rounding_overshoots : totalRounded professionalShares 30 = 31 := by decide

/-- The same finding, under the same reading: of the 91 legal sizes, 48 give another total. The
statutes can choose one of the other 43. -/
theorem rounding_mismatch_common :
    ((List.range 91).map (· + 30)).countP (fun n => totalRounded collectiveShares n != n) = 48 := by decide

/-- Source: DL 248-B/2008 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Delegates of other agents conferred by the
statutes: at most 3 % of the assembly. -/
def otherAgentsOk (others n : Nat) : Bool := decide (100 * others ≤ 3 * n)

/-! ## Arts. 43 and 44 — discipline and justice councils -/

/-- Source: DL 248-B/2008 [corpo] art. 43 n.º 3 (vigor 2014-06-28); art. 44 n.º 4 (vigor 2014-06-28). With
professional competitions every member holds a law degree; otherwise a majority, including the president. -/
def lawDegreeOk (professional : Bool) (members lawGraduates : Nat) (presidentGraduate : Bool) : Bool :=
  if professional then lawGraduates == members
  else decide (members < 2 * lawGraduates) && presidentGraduate

/-- Source: DL 248-B/2008 [corpo] art. 43 n.º 4 (vigor 2014-06-28); art. 44 n.º 5 (vigor 2014-06-28). Decision due
45 days after the case is registered, or 75 days in reasoned complex cases. -/
def councilDecisionDeadline (registered : Date) (complex : Bool) : Date :=
  registered.addDays (if complex then 75 else 45)

/-- Source: DL 248-B/2008 [corpo] art. 43 n.º 2 (vigor 2014-06-28). With professional competitions the discipline
council must have specialised sections. -/
def disciplineSectionsRequired (professional : Bool) : Bool := professional

/-- Source: DL 248-B/2008 [corpo] art. 44 n.º 2 (vigor 2014-06-28). The justice council cannot be given
consultative competence. -/
def justiceCompetenceLawful (consultative : Bool) : Bool := !consultative

/-! ## Arts. 48, 50, 51 — holders of office -/

/-- Source: DL 248-B/2008 [corpo] art. 48 (vigor 1900-01-01). Eligibility: adult (not a minor, CC art. 122),
no incapacity, not a debtor of the federation, and not within five years after serving a sentence for violence,
doping, corruption, racism or xenophobia, or for crimes as federation officer or against its property — unless a
court applied a different sanction. `sentenceServed` is `none` if never punished. -/
def eligible (age : Law.Idades.Ages.Age) (incapacity debtor : Bool) (sentenceServed : Option Date)
    (courtOtherwise : Bool) (election : Date) : Prop :=
  ¬ Law.Idades.Ages.minor age ∧ incapacity = false ∧ debtor = false ∧
    (courtOtherwise = true ∨ ∀ s, sentenceServed = some s → addYears s 5 < election)

/-- Source: DL 248-B/2008 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Mandate of four years. -/
def mandateYears : Nat := 4

/-- Source: DL 248-B/2008 [corpo] art. 50 n.º 2 (vigor 1900-01-01). May be elected to another consecutive mandate
in the same organ after `served` consecutive ones; `atEntry` = consecutive mandates completed or in course at entry
into force (transitional extra mandate when at least 3). -/
def mayServeAnother (served : Nat) (atEntry : Nat) : Bool :=
  if 3 ≤ atEntry then decide (served < atEntry + 1) else decide (served < 3)

/-- Source: DL 248-B/2008 [corpo] art. 50 n.º 3 (vigor 1900-01-01). After the last permitted consecutive mandate,
barred from the organ for the four years following its end. -/
def coolingOffBars (lastMandateEnd election : Date) : Bool := decide (election < addYears lastMandateEnd 4)

/-- Source: DL 248-B/2008 [corpo] art. 50 n.º 4 (vigor 1900-01-01). After renunciation: barred from the same organ in
the immediate election and in those held in the following four years. -/
def renunciationBars (renounced election : Date) (isImmediateElection : Bool) : Bool :=
  isImmediateElection || decide (election < addYears renounced 4)

theorem transitional_exceeds_three : mayServeAnother 3 3 = true ∧ mayServeAnother 3 0 = false := by decide

/-- Source: DL 248-B/2008 [corpo] art. 51 n.º 2 (vigor 1900-01-01). Relatives whose interest in a contract makes
the officer lose the mandate: spouse, any degree in the direct line (blood or affinity), up to the 2nd degree
collateral, or anyone living in common economy. -/
inductive Relation
  | self | spouse | direct (degree : Nat) | collateral (degree : Nat) | commonEconomy | other

def conflictRelation : Relation → Bool
  | .self | .spouse | .direct _ | .commonEconomy => true
  | .collateral d => decide (d ≤ 2)
  | .other => false

/-- Source: DL 248-B/2008 [corpo] art. 51 n.º 1 a n.º 3 (vigor 1900-01-01). Loss of mandate: supervening
ineligibility or incompatibility, or intervening in a contract (in office or because of it) in which a listed
person has an interest; such a contract is void. -/
def losesMandate (becameIneligible incompatibility intervenedInContract : Bool) (interested : Relation) : Bool :=
  becameIneligible || incompatibility || (intervenedInContract && conflictRelation interested)

def contractVoid (intervenedInContract : Bool) (interested : Relation) : Bool :=
  intervenedInContract && conflictRelation interested

theorem cousins_no_conflict : conflictRelation (.collateral 4) = false ∧ conflictRelation (.collateral 2) = true :=
  by decide

/-! ## Art. 53 — disciplinary regime -/

/-- Sanctions considered by art. 53. -/
inductive Sanction
  | suspension (days : Nat) | indefinite | expulsion | other (serious : Bool)

/-- Source: DL 248-B/2008 [corpo] art. 53 c) (vigor 2024-02-16). Irradiation and indefinite penalties are excluded. -/
def sanctionAdmissible : Sanction → Bool
  | .indefinite | .expulsion => false
  | _ => true

/-- Source: DL 248-B/2008 [corpo] art. 53 e) (vigor 2024-02-16). A disciplinary process (with hearing, f)) is
required for the most serious infractions and whenever the suspension exceeds one month (read as 30 days, a
modelling choice). -/
def processRequired : Sanction → Bool
  | .suspension d => decide (30 < d)
  | .other serious => serious
  | _ => true

/-- Source: DL 248-B/2008 [corpo] art. 53 g) (vigor 2024-02-16). Appeal to the justice council is guaranteed for
decisions on technical/disciplinary rules of the competition itself, with or without process. -/
def appealGuaranteed (competitionRuleMatter : Bool) : Bool := competitionRuleMatter

/-! ## Art. 64 — transitional adaptation -/

/-- Source: DL 248-B/2008 [corpo] art. 64 (vigor 1900-01-01). Existing federations adapt their statutes within six
months of the publication of the despacho of art. 26 n.º 3. -/
def adaptationDeadline (despachoPublished : Date) : Date := addMonths despachoPublished 6

example : adaptationDeadline ⟨2009, 8, 31⟩ = ⟨2010, 2, 28⟩ := by decide

end Law.Acts.DL_248_B_2008.P007
