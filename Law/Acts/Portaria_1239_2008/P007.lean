import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1239/2008 (regulamento do concurso público para uma licença de televisão TDT), batch 007

## Articles formalized
* 1 (objecto): the licensed service is national, generalist, free-to-air and broadcasts 24 hours a day.
* 3 (concorrentes): eligibility, companies to be constituted (licence only after registration proof), minimum
  capital of 5 000 000 € fully paid within 30 days of notification (else caducidade), nominative shares in an SA,
  frozen ownership between application and licence.
* 4: consultation of the caderno de encargos on business days 9h–16h, until the public act.
* 5 (caução provisória): 750 000 € by the application, form (bank guarantee or seguro-caução), the three release
  cases, ERC authorisation in 5 business days, forfeiture when the definitive caução is not posted.
* 6 (esclarecimentos): request until 15 business days before the end, answer within 10 business days of receipt,
  book closed on the public-act day, postal risk on the sender.
* 7: applications on business days 9h–16h; the period ends 40 business days after entry into force.
* 8 (instrução): the documents required, with the exemptions of n.ºs 2, 4, 7 and 8.
* 10 (acto público): first business day after the end of the period, at most three representatives, at most 15
  business days to cure omissions.
* 11 (admissão e exclusão): 20 / 10 / 3 business-day deadlines, exclusion grounds, conditioned proposals.
* 12: binding ANACOM opinion within 10 business days of the request.
* 13 (apreciação): the weighted criteria table, maximum to entrants outside criterion d), the 5 % attribution
  rule for licences, the two-step tie-break and the 50 % exclusion threshold.
* 15 (decisão final): 30 and 8 business-day deadlines; obligations notified to the winner.
* 18 (caução definitiva): reinforcement to 2 000 000 € in 10 business days, release and forfeiture.
* 19 (emissão): issue within 25 business days of compliance; reassignment to the next ranked competitor.
* 20: five-year authorisation of capital changes; refusal when the ordering would change.
* 22: content of the licence; 15-year term renewable for equal periods.
* 23: start of broadcasts within 12 months of the attribution, save non-imputable cause.

## Modelling choices and readings
* All periods in days are counted on a business-day index (`Nat`, one unit per dia útil). Art. 24 of this
  Portaria (read from the DB, not in the batch) sends the counting to "artigo 72.º do CPA"; that is how the
  "30 dias" of art. 3 n.º 3 is read here too. Periods in months use `Law.Prazos.addMonths` on `Date`.
* Hours are minutes after midnight; "entre as 9 e as 16 horas" is the closed interval [540, 960].
* 13: each (sub)criterion is scored 0..1000 (per mille of its maximum). Within each criterion the stated
  percentages are shares of that criterion: a4 i)–ii) (15 % + 5 %) and b2 i)–iii) (30 % + 10 % + 10 %) are read
  as shares of criteria a) and b) directly, the only reading under which each criterion sums to 100 %
  (`criterion_weights_sum`). Criterion e) has no sub-criteria. Total maximum is 10⁷ (`maxTotal`).
* 13 n.º 8 / 11 n.º 7: "inferior a 50 %" is strict; exactly 50 % is not excluded.
* 13 n.º 4 b): whether a company dominates / is dominated by a ≥ 5 % holder, and c) the group relations, are
  inputs (the CVM test of n.º 5 is outside this batch).
* 20 n.º 2: "alteração da sua classificação final, relevante para efeitos de ordenação" is read as a change in
  the outcome of the pairwise comparison (`beats`) against any other competitor. The five-year period has no
  stated start; it is a `Date` input.
* Judgment inputs: "motivo justificado" (5 n.º 5, 19 n.º 3), "causa não imputável" (18 n.º 3, 23 n.º 1),
  "motivo comprovado" (8 n.º 7), ERC possession of the information (8 n.º 8).

## Findings
* 23 n.º 1 vs 18 n.º 5 (`start_window_breach_without_forfeiture`; depends on the reading): the 12
  months for starting broadcasts run from the «data da atribuição deste título habilitador» in art.
  23, but from the «data da emissão da licença» in art. 18 n.º 5 (n.º 3 also counts from the issue).
  Attribution (art. 15 n.º 2) precedes issue (art. 19 n.º 1). If the two articles mean the same
  period, they give it two starts, and a licensee that starts in the window between the two ends
  breaches art. 23 n.º 1 yet keeps the caução. If art. 18 only governs the caução and art. 23 the
  duty to start, they are two periods and the defect disappears. Lei 27/2007 art. 20 counts the 12
  months from the «data da decisão final de atribuição do correspondente título habilitador», like
  art. 23, and does not say when the caução is lost.

## Notes (not findings)
* 13: when total, criterion a) and criterion c) are all equal the regulation gives no further tie-break
  (`residual_tie_possible`); left to the ERC.
* 13 n.º 3: an entrant without prior licences gets the full 5 % of criterion d), never less than an incumbent
  (`entrant_d_ge_incumbent`); a policy choice.
* 3 n.º 3 threatens "caducidade" of a licence that, under art. 19 n.º 1, is issued only after the capital is paid;
  and art. 19 n.º 3 reassigns the licence only on breach of art. 18 n.º 1, not of art. 3 n.º 3. The CPA / Lei
  27/2007 may fill this; not reported.
* 19 n.º 3: the next-ranked competitor may already have withdrawn its caução under art. 5 n.º 3 c), so the
  "reforço" of art. 18 n.º 1 has nothing to reinforce; the text is silent.

## Left out
Purely organisational parts: delivery of documents / representatives' credentials (10 n.º 3 a)–d), f)), content
of the notifications and publication (11 n.º 4, 15 n.º 3), the CPA hearing (11 n.º 2, 15 n.º 1, 19 n.º 2),
form of documents (8 n.ºs 5, 6, 9, 10), the list of licence contents (22 n.º 1, encoded only as a structure
check), the ANACOM agreement fallback (23 n.º 2).
-/

namespace Law.Acts.Portaria_1239_2008.P007

open Law

/-- A business-day index: one unit per dia útil. -/
abbrev BDay := Nat

/-! ## Article 1 — object -/

/-- Source: Portaria 1239/2008 [decreto] art. 1 (vigor 1900-01-01). The licensed service must be national,
generalist, free-to-air ("acesso não condicionado livre") and broadcast 24 hours a day on DTT. -/
def serviceMatchesObject (national generalist freeToAir dtt : Bool) (dailyHours : Nat) : Bool :=
  national && generalist && freeToAir && dtt && dailyHours == 24

/-! ## Article 3 — competitors -/

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Eligible: a commercial company
(constituted or to be constituted) with television as main object, outside the restrictions of art. 12 of
Lei 27/2007 (input) and meeting the regulation's requirements. -/
def eligible (commercialCompany mainObjectTV outsideArt12Restrictions meetsRequirements : Bool) : Bool :=
  commercialCompany && mainObjectTV && outsideArt12Restrictions && meetsRequirements

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 2 (vigor 1900-01-01). A company to be constituted may
compete only with a provisional identification card. -/
def toBeConstitutedMayCompete (hasProvisionalCard : Bool) : Bool := hasProvisionalCard

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 2 (vigor 1900-01-01). For a company to be constituted the
licence is issued only after proof of registration or delivery to the ERC of the permanent-certificate code. -/
def registrationCondition (constituted registrationProof accessCode : Bool) : Bool :=
  constituted || registrationProof || accessCode

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Minimum capital: 5 000 000 €. -/
def minCapital : Cents := 500000000

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The licence lapses unless at least
the minimum capital is fully paid within 30 days (business-day index, art. 24) after the notification of the
attribution decision. -/
def capitalConditionMet (paidUp : Cents) (notification paidOn : BDay) : Bool :=
  decide (minCapital ≤ paidUp) && decide (paidOn ≤ notification + 30)

def licenceLapsesForCapital (paidUp : Cents) (notification paidOn : BDay) : Bool :=
  !capitalConditionMet paidUp notification paidOn

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 4 (vigor 1900-01-01). In a sociedade anónima the shares must
be nominative. -/
def sharesCompliant (isSA allNominative : Bool) : Bool := !isSA || allNominative

/-- Source: Portaria 1239/2008 [decreto] art. 3 n.º 5 (vigor 1900-01-01). No change of ownership or percentages
of the capital between the application date and the issue of the licence (dates on the business-day index). -/
def ownershipChangeForbidden (application licenceIssue changeOn : BDay) : Bool :=
  decide (application ≤ changeOn) && decide (changeOn ≤ licenceIssue)

/-! ## Articles 4 and 7 — opening hours and application period -/

/-- Source: Portaria 1239/2008 [decreto] art. 4 (vigor 1900-01-01). The caderno de encargos can be consulted at
the ERC on business days between 9 and 16 hours, until the day and hour of the public act. Times in minutes. -/
def consultationOpen (isBusinessDay : Bool) (minute : Nat) (now publicAct : Nat) : Bool :=
  isBusinessDay && decide (540 ≤ minute) && decide (minute ≤ 960) && decide (now ≤ publicAct)

/-- Source: Portaria 1239/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Applications delivered at the ERC
on business days, 9h–16h. -/
def deliveryWindow (isBusinessDay : Bool) (minute : Nat) : Bool :=
  isBusinessDay && decide (540 ≤ minute) && decide (minute ≤ 960)

/-- Source: Portaria 1239/2008 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The application period ends 40
business days after the entry into force of the regulation. -/
def applicationEnd (entryIntoForce : BDay) : BDay := entryIntoForce + 40

/-- Source: Portaria 1239/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Formal requirements of the request. -/
def requestFormValid (written dated signed portuguese toERCPresident identifiesCompetitor citesRegulation : Bool) :
    Bool :=
  written && dated && signed && portuguese && toERCPresident && identifiesCompetitor && citesRegulation

/-- Source: Portaria 1239/2008 [decreto] art. 7 n.º 3 (vigor 1900-01-01). An application is in time when delivered
in the window on or before the last day. -/
def applicationTimely (entryIntoForce delivered : BDay) (isBusinessDay : Bool) (minute : Nat) : Bool :=
  decide (delivered ≤ applicationEnd entryIntoForce) && deliveryWindow isBusinessDay minute

/-! ## Article 5 — provisional caução -/

/-- Source: Portaria 1239/2008 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Provisional caução: 750 000 €. -/
def provisionalCaucao : Cents := 75000000

inductive CaucaoForm | bankGuarantee | suretyInsurance | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1239/2008 [decreto] art. 5 n.ºs 1-2 (vigor 1900-01-01). The caução is valid when of at least
750 000 €, by bank guarantee or seguro-caução to the order of the ERC, documented, and posted by the time of the
application. -/
def provisionalCaucaoValid (amount : Cents) (form : CaucaoForm) (documented : Bool) (postedOn applied : BDay) :
    Bool :=
  decide (provisionalCaucao ≤ amount) && (form != .other) && documented && decide (postedOn ≤ applied)

/-- Situation of a competitor relevant to the release of the provisional caução. -/
structure ProvisionalStatus where
  applied : Bool
  admitted : Bool
  applicationPeriodOver : Bool
  excluded : Bool
  finalNotified : Bool      -- art. 15 n.º 3 notification made
  licenceAttributed : Bool  -- to this competitor
  deriving DecidableEq, Repr

/-- Source: Portaria 1239/2008 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Release cases: (a) no application or
not admitted, after the end of the delivery period; (b) exclusion, at once; (c) licence not attributed to it,
after the art. 15 n.º 3 notification. -/
def provisionalReleasable (s : ProvisionalStatus) : Bool :=
  ((!s.applied || !s.admitted) && s.applicationPeriodOver) || s.excluded ||
  (!s.licenceAttributed && s.finalNotified)

/-- Source: Portaria 1239/2008 [decreto] art. 5 n.º 4 (vigor 1900-01-01). ERC authorises the withdrawal within 5
business days of the request. -/
def provisionalReleaseDeadline (request : BDay) : BDay := request + 5

/-- Source: Portaria 1239/2008 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The provisional caução is forfeited to
the State when the winner does not post the definitive caução within the art. 18 n.º 1 period, save a
justified motive accepted by the ERC. -/
def provisionalForfeited (definitivePostedInTime justifiedMotiveAccepted : Bool) : Bool :=
  !definitivePostedInTime && !justifiedMotiveAccepted

/-! ## Article 6 — requests for clarification -/

/-- Source: Portaria 1239/2008 [decreto] art. 6 n.ºs 1 and 6 (vigor 1900-01-01). A request is in time when it is
received by the ERC (postal delays are the sender's risk) during the delivery period and at least 15 business
days before its end. -/
def clarificationTimely (periodStart received periodEnd : BDay) : Bool :=
  decide (periodStart ≤ received) && decide (received + 15 ≤ periodEnd)

/-- Source: Portaria 1239/2008 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The answer is sent by registered letter
within 10 business days of receipt. -/
def clarificationAnswerDeadline (received : BDay) : BDay := received + 10

/-- Source: Portaria 1239/2008 [decreto] art. 6 n.º 5 (vigor 1900-01-01). The consultation book is available
until (excluding) the public-act day. -/
def bookAvailable (day publicAct : BDay) : Bool := decide (day < publicAct)

/-- Any timely request is answered at least 5 business days before the delivery period ends. -/
theorem answer_before_period_end (s r e : BDay) (h : clarificationTimely s r e = true) :
    clarificationAnswerDeadline r + 5 ≤ e := by
  simp only [clarificationTimely, clarificationAnswerDeadline, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  unfold BDay at *; omega

/-! ## Article 8 — documents -/

inductive Doc | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  | protocol | draftStatutes | provisionalCard
  deriving DecidableEq, Repr

/-- Source: Portaria 1239/2008 [decreto] art. 8 n.ºs 1, 2, 4 and 8 (vigor 1900-01-01). Whether a document must be
delivered: all of n.º 1 a)–m) (n) is optional), except that a company to be constituted is dispensed from a), b),
c), f), g) but must present the protocol, draft statutes and provisional card (n.º 2); a company constituted in
the 90 days before delivery is dispensed from f), g) (n.º 4); and the ERC may dispense any n.º 1 document it
already holds (n.º 8). -/
def docRequired (toBeConstituted : Bool) (daysSinceConstitution : Nat) (ercDispensed : Doc → Bool) :
    Doc → Bool
  | .n => false
  | .protocol => toBeConstituted
  | .draftStatutes => toBeConstituted
  | .provisionalCard => toBeConstituted
  | doc =>
    let n2 := toBeConstituted && (doc == .a || doc == .b || doc == .c || doc == .f || doc == .g)
    let n4 := !toBeConstituted && daysSinceConstitution ≤ 90 && (doc == .f || doc == .g)
    !(n2 || n4 || ercDispensed doc)

/-- Source: Portaria 1239/2008 [decreto] art. 8 n.º 7 (vigor 1900-01-01). The regulators' declarations of l) may
be replaced, for a proven reason, by an equivalent means, ultimately by an own declaration on honour. -/
def lSatisfied (regulatorDeclaration provenImpossibility equivalentMeansOrOwnDeclaration : Bool) : Bool :=
  regulatorDeclaration || (provenImpossibility && equivalentMeansOrOwnDeclaration)

/-- A company to be constituted never has to deliver the social-security/tax proof f). -/
theorem toBeConstituted_no_f (d : Nat) (x : Doc → Bool) : docRequired true d x .f = false := by
  simp [docRequired]

/-! ## Article 10 — public act -/

/-- Source: Portaria 1239/2008 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The public act is held at 10h on the
first business day after the end of the art. 7 n.º 3 period. -/
def publicActDay (entryIntoForce : BDay) : BDay := applicationEnd entryIntoForce + 1
def publicActMinute : Nat := 600

/-- Source: Portaria 1239/2008 [decreto] art. 10 n.º 2 (vigor 1900-01-01). At most three accredited
representatives per competitor. -/
def representativesAdmissible (n : Nat) (accredited : Bool) : Bool := accredited && n ≤ 3

/-- Source: Portaria 1239/2008 [decreto] art. 10 n.º 3 e) (vigor 1900-01-01). The period to cure omissions is at
most 15 business days. -/
def curePeriodLawful (days : Nat) : Bool := days ≤ 15

/-! ## Article 11 — admission and exclusion -/

/-- Source: Portaria 1239/2008 [decreto] art. 11 n.ºs 1-2 (vigor 1900-01-01). The reasoned proposal (and its
notification for the hearing) within 20 business days from the public act or, if a cure period was granted,
from its end. -/
def admissionProposalDeadline (publicAct : BDay) (cureEnd : Option BDay) : BDay :=
  cureEnd.getD publicAct + 20

/-- Source: Portaria 1239/2008 [decreto] art. 11 n.ºs 3-4 (vigor 1900-01-01). Deliberation within 10 business
days after the hearing, notified within 3 business days. -/
def admissionDeliberationDeadline (hearingEnd : BDay) : BDay := hearingEnd + 10
def admissionNotificationDeadline (deliberation : BDay) : BDay := deliberation + 3

/-- With a lawful cure period, the proposal is due at most 35 business days after the public act. -/
theorem proposal_within_35 (p d : BDay) (h : curePeriodLawful d = true) :
    admissionProposalDeadline p (some (p + d)) ≤ p + 35 := by
  simp [curePeriodLawful, admissionProposalDeadline] at h ⊢; omega

/-- Facts relevant to exclusion. -/
structure ExclusionFacts where
  violatesArt3 : Bool
  breachesArts7_8_9_14 : Bool
  breachesConditions : Bool
  conditionedProposal : Bool
  anacomFavourable : Bool
  deriving DecidableEq, Repr

/-! ## Article 12 — ANACOM opinion -/

/-- Source: Portaria 1239/2008 [decreto] art. 12 (vigor 1900-01-01). The binding ANACOM opinion on the technical
conditions is due within 10 business days of the ERC request. -/
def anacomDeadline (request : BDay) : BDay := request + 10

/-! ## Article 13 — evaluation -/

/-- Scores of a candidacy per (sub)criterion, each in 0..1000 (per mille of its maximum). -/
structure Scores where
  a1 : Nat
  a2 : Nat
  a3 : Nat
  a4i : Nat
  a4ii : Nat
  a5 : Nat
  b1 : Nat
  b2i : Nat
  b2ii : Nat
  b2iii : Nat
  b3 : Nat
  c1 : Nat
  c2 : Nat
  c3 : Nat
  d1 : Nat
  d2 : Nat
  e : Nat
  deriving DecidableEq, Repr

def Scores.valid (s : Scores) : Prop :=
  s.a1 ≤ 1000 ∧ s.a2 ≤ 1000 ∧ s.a3 ≤ 1000 ∧ s.a4i ≤ 1000 ∧ s.a4ii ≤ 1000 ∧ s.a5 ≤ 1000 ∧
  s.b1 ≤ 1000 ∧ s.b2i ≤ 1000 ∧ s.b2ii ≤ 1000 ∧ s.b2iii ≤ 1000 ∧ s.b3 ≤ 1000 ∧
  s.c1 ≤ 1000 ∧ s.c2 ≤ 1000 ∧ s.c3 ≤ 1000 ∧ s.d1 ≤ 1000 ∧ s.d2 ≤ 1000 ∧ s.e ≤ 1000

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Sub-criterion weights (percent of the
criterion): a) a1 45, a2 10, a3 15, a4 i) 15, a4 ii) 5, a5 10; b) b1 25, b2 i) 30, ii) 10, iii) 10, b3 25;
c) c1 30, c2 40, c3 30; d) d1 50, d2 50; e) no sub-criteria. -/
def weightsA : List Nat := [45, 10, 15, 15, 5, 10]
def weightsB : List Nat := [25, 30, 10, 10, 25]
def weightsC : List Nat := [30, 40, 30]
def weightsD : List Nat := [50, 50]
/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Criterion weights: a) 50, b) 30,
c) 10, d) 5, e) 5. -/
def weightsCrit : List Nat := [50, 30, 10, 5, 5]

/-- Each level of the table sums to 100 %, under the reading that a4 and b2 items are shares of the criterion. -/
theorem criterion_weights_sum :
    weightsA.sum = 100 ∧ weightsB.sum = 100 ∧ weightsC.sum = 100 ∧ weightsD.sum = 100 ∧
    weightsCrit.sum = 100 := by decide

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Criterion scores (max 100 000). -/
def critA (s : Scores) : Nat := 45*s.a1 + 10*s.a2 + 15*s.a3 + 15*s.a4i + 5*s.a4ii + 10*s.a5
def critB (s : Scores) : Nat := 25*s.b1 + 30*s.b2i + 10*s.b2ii + 10*s.b2iii + 25*s.b3
def critC (s : Scores) : Nat := 30*s.c1 + 40*s.c2 + 30*s.c3
def critD (s : Scores) : Nat := 50*s.d1 + 50*s.d2
def critE (s : Scores) : Nat := 100*s.e

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A competitor outside criterion d)
(no prior licensed television activity) gets the maximum of d). -/
def effective (priorActivity : Bool) (s : Scores) : Scores :=
  if priorActivity then s else { s with d1 := 1000, d2 := 1000 }

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Global score (max 10⁷). -/
def total (s : Scores) : Nat :=
  50*critA s + 30*critB s + 10*critC s + 5*critD s + 5*critE s

def maxTotal : Nat := 10000000

theorem total_le_max (s : Scores) (h : s.valid) : total s ≤ maxTotal := by
  unfold Scores.valid at h
  simp only [total, critA, critB, critC, critD, critE, maxTotal]; omega

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 8 (vigor 1900-01-01) and art. 11 n.º 7. A global score below
50 % excludes the candidacy from the final classification. -/
def belowThreshold (s : Scores) : Bool := decide (2 * total s < maxTotal)

/-- Source: Portaria 1239/2008 [decreto] art. 11 n.ºs 5-7 (vigor 1900-01-01). Exclusion: art. 3 violated; arts.
7, 8, 9, 14 not complied with; conditions breached; conditioned proposal; no favourable ANACOM opinion (art. 12);
global score below 50 %. -/
def excluded (f : ExclusionFacts) (s : Scores) : Bool :=
  f.violatesArt3 || f.breachesArts7_8_9_14 || f.breachesConditions || f.conditionedProposal ||
  !f.anacomFavourable || belowThreshold s

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.ºs 6-7 (vigor 1900-01-01). `x` prevails over `y`: higher
total; on a tie, higher criterion a); then higher criterion c). -/
def beats (x y : Scores) : Bool :=
  decide (total x > total y) ||
  (decide (total x = total y) &&
    (decide (critA x > critA y) || (decide (critA x = critA y) && decide (critC x > critC y))))

theorem beats_irrefl (x : Scores) : beats x x = false := by simp [beats]

theorem beats_asymm (x y : Scores) (h : beats x y = true) : beats y x = false := by
  simp [beats] at h ⊢; omega

/-- Two different profiles can tie on total, a) and c): the regulation then has no further rule. -/
theorem residual_tie_possible : ∃ x y : Scores, x ≠ y ∧ beats x y = false ∧ beats y x = false :=
  ⟨⟨0,0,0,0,0,0, 1000,0,0,0,0, 0,0,0, 0,0,0⟩, ⟨0,0,0,0,0,0, 0,0,0,0,1000, 0,0,0, 0,0,0⟩,
    by simp, by simp [beats, total, critA, critB, critC, critD, critE],
    by simp [beats, total, critA, critB, critC, critD, critE]⟩

/-- An entrant's criterion d) is never below that of an incumbent (art. 13 n.º 3). -/
theorem entrant_d_ge_incumbent (s t : Scores) (h : t.valid) :
    critD (effective true t) ≤ critD (effective false s) := by
  rcases h with ⟨_, _, _, _, _, _, _, _, _, _, _, _, _, _, h1, h2, _⟩
  show 50 * t.d1 + 50 * t.d2 ≤ 50 * 1000 + 50 * 1000
  omega

/-- Exactly 50 % is not excluded on the score ground. -/
theorem half_not_below (s : Scores) (h : 2 * total s = maxTotal) : belowThreshold s = false := by
  simp [belowThreshold]; omega

/-- A company whose licences are attributed to the competitor for a1) and d) (art. 13 n.º 4). -/
structure Related where
  directCapital : Rate   -- milli-percent held directly in the competitor
  directVotes : Rate
  linkedToFivePctHolder : Bool  -- dominates or is dominated by a ≥ 5 % direct holder (b)
  groupLinked : Bool            -- c): dominated by the competitor, dominating it, or sister company
  deriving DecidableEq, Repr

/-- Source: Portaria 1239/2008 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Licences of a company count for
sub-criterion a1) and criterion d) when it holds directly ≥ 5 % of the capital or votes (a), is linked by
domination to such a holder (b), or is in the competitor's group (c). -/
def licencesAttributed (r : Related) : Bool :=
  decide (5000 ≤ r.directCapital) || decide (5000 ≤ r.directVotes) || r.linkedToFivePctHolder || r.groupLinked

/-! ## Article 15 — final decision -/

/-- Source: Portaria 1239/2008 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Final report within 30 business days of
the art. 11 n.º 3 deliberation. -/
def finalReportDeadline (admissionDeliberation : BDay) : BDay := admissionDeliberation + 30

/-- Source: Portaria 1239/2008 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Final list within 8 business days
after the hearing; the licence goes to the best-ranked competitor. -/
def finalDeliberationDeadline (hearingEnd : BDay) : BDay := hearingEnd + 8

/-- Source: Portaria 1239/2008 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Obligations expressly mentioned in the
winner's notification: art. 3 n.º 2 document (only for a company to be constituted), full capital (3 n.º 3) and
reinforcement of the caução (art. 18). -/
def notifiedObligations (toBeConstituted : Bool) : List String :=
  (if toBeConstituted then ["art3n2 document"] else []) ++ ["art3n3 capital", "art18 caucao reinforcement"]

/-! ## Article 18 — definitive caução -/

/-- Source: Portaria 1239/2008 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Reinforcement to 2 000 000 € within
10 business days of the art. 15 n.º 4 notification. -/
def definitiveCaucao : Cents := 200000000
def reinforcementDeadline (notification : BDay) : BDay := notification + 10

def reinforcedInTime (amount : Cents) (notification postedOn : BDay) : Bool :=
  decide (definitiveCaucao ≤ amount) && decide (postedOn ≤ reinforcementDeadline notification)

/-- The reinforcement adds 1 250 000 € to the provisional caução. -/
theorem reinforcement_increment : definitiveCaucao - provisionalCaucao = 125000000 := by decide

/-- Source: Portaria 1239/2008 [decreto] art. 18 n.ºs 2-3 (vigor 1900-01-01). Release: after broadcasts start; or
when 12 months after the issue they have not started for a cause not imputable to the holder. -/
def definitiveReleasable (issue today : Date) (started notImputable : Bool) : Bool :=
  started || (notImputable && decide (Law.Prazos.addMonths issue 12 ≤ today))

/-- Source: Portaria 1239/2008 [decreto] art. 18 n.º 4 (vigor 1900-01-01). ERC authorises within 5 business
days of the request. -/
def definitiveReleaseDeadline (request : BDay) : BDay := request + 5

/-- Source: Portaria 1239/2008 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Save n.º 3, the caução is forfeited if
broadcasts do not start within 12 months of the issue of the licence. -/
def definitiveForfeited (issue startOrToday : Date) (started notImputable : Bool) : Bool :=
  !notImputable && (!started || decide (Law.Prazos.addMonths issue 12 < startOrToday))

/-! ## Article 19 — issue of the licence -/

/-- Source: Portaria 1239/2008 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The ERC issues the licence within 25
business days after compliance with art. 3 n.ºs 2-3 and art. 18 n.º 1 (the last of those days). -/
def issueDeadline (registrationDone capitalPaid caucaoReinforced : BDay) : BDay :=
  max registrationDone (max capitalPaid caucaoReinforced) + 25

/-- Source: Portaria 1239/2008 [decreto] art. 19 n.ºs 3-4 (vigor 1900-01-01). The licence passes to the next
ranked competitor (revoking the earlier attribution) when the winner, without justified motive, does not
reinforce the caução. -/
def reassignToNext (reinforced justifiedMotive : Bool) : Bool := !reinforced && !justifiedMotive

/-! ## Article 20 — capital changes -/

/-- Source: Portaria 1239/2008 [decreto] art. 20 n.º 1 (vigor 1900-01-01). For five years capital changes (and
changes to the art. 13 n.ºs 4-5 premises) need ERC authorisation. -/
def authorisationNeeded (periodStart changeDate : Date) : Bool :=
  decide (periodStart ≤ changeDate) && decide (changeDate < Law.Prazos.addMonths periodStart 60)

/-- The holder's scores re-evaluated on a1) and d) after the change. -/
def reEvaluate (s : Scores) (a1 d1 d2 : Nat) : Scores := { s with a1 := a1, d1 := d1, d2 := d2 }

/-- Source: Portaria 1239/2008 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Refused when, with the change, the
re-evaluation on a1) and d) would change the ordering against some other competitor. -/
def orderingChanges (old new : Scores) (others : List Scores) : Bool :=
  others.any fun o => beats old o != beats new o || beats o old != beats o new

def authorisationRefused (old : Scores) (a1 d1 d2 : Nat) (others : List Scores) : Bool :=
  orderingChanges old (reEvaluate old a1 d1 d2) others

/-- A change that leaves a1) and d) as they were is never refused under n.º 2. -/
theorem unchanged_not_refused (s : Scores) (others : List Scores) :
    authorisationRefused s s.a1 s.d1 s.d2 others = false := by
  simp [authorisationRefused, reEvaluate, orderingChanges]

/-! ## Article 22 — licence -/

/-- Source: Portaria 1239/2008 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Mandatory content items a)–g). -/
structure LicenceContent where
  identification : Bool
  termAndConditions : Bool
  coverageObligations : Bool
  contestObligations : Bool
  nonTransferable : Bool
  art20Prohibition : Bool
  art21Obligations : Bool

def LicenceContent.complete (c : LicenceContent) : Bool :=
  c.identification && c.termAndConditions && c.coverageObligations && c.contestObligations &&
  c.nonTransferable && c.art20Prohibition && c.art21Obligations

/-- Source: Portaria 1239/2008 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The licence lasts 15 years, renewable
for equal periods: end of the term after `renewals` renewals. -/
def licenceTermMonths : Nat := 180
def licenceEnd (issue : Date) (renewals : Nat) : Date :=
  Law.Prazos.addMonths issue (licenceTermMonths * (renewals + 1))

/-! ## Article 23 — start of broadcasts -/

/-- Source: Portaria 1239/2008 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Broadcasts must start within 12
months of the attribution of the licence, save delay from a cause not imputable to the holder. -/
def startBreach (attribution startDate : Date) (notImputable : Bool) : Bool :=
  !notImputable && decide (Law.Prazos.addMonths attribution 12 < startDate)

/-- Finding (depends on the reading): attribution (art. 15 n.º 2) on 2009-03-02, issue (art. 19 n.º
1) on 2009-05-04, start on 2010-04-01: art. 23 n.º 1 is breached, yet the caução of art. 18 n.º 5 is
not forfeited. It is a defect if both articles mean the same period, and not if art. 18 only governs
the caução. -/
theorem start_window_breach_without_forfeiture :
    startBreach ⟨2009, 3, 2⟩ ⟨2010, 4, 1⟩ false = true ∧
    definitiveForfeited ⟨2009, 5, 4⟩ ⟨2010, 4, 1⟩ true false = false := by
  decide

end Law.Acts.Portaria_1239_2008.P007
