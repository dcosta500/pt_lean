import Law.Common

/-!
# DL 452/1999 [anexo] (Estatuto da Câmara / Ordem dos Técnicos Oficiais de Contas), arts. 57-97 (batch 014)

## Articles formalized
* 57 (duties towards the Order): 30-day notice of a change of professional domicile; the duty to pay quotas binds
  only natural persons (n.º 2), other charges bind every member.
* 62 (limitation of the disciplinary procedure): three years from the fact, or three months from knowledge without
  opening the procedure; a longer criminal limitation period replaces the three years (n.º 2).
* 63, 64, 65 (penalties): the four penalties, suspension up to three years, the fine cap of 10 × the highest national
  minimum wage at the date of the infraction, the accessory inhibition (up to five years, only with suspension), the
  communication of suspension/expulsion and the cumulative restitution.
* 66 (which penalty applies): light faults, negligence, unpaid quotas/charges (> 180 days and not paid in the notified
  time: at most a fine), the eleven suspension grounds, the four expulsion grounds.
* 70 (special aggravating circumstances), with the definitions of reincidence (n.º 3) and accumulation (n.º 4).
* 71 (limitation of penalties): 6 months / 3 years / 5 years from the decision becoming final.
* 72 (fines): 30 days from notification; coercive collection otherwise.
* 76 (preventive suspension): grounds, the 90-day cap, the deduction from a suspension penalty.
* 77, 78 (defence and written pleadings): 20 days each; at most 5 witnesses per fact and 20 in total.
* 79 (judgment): suspension over two years needs two thirds of all members of the conselho disciplinar; who may appeal.
* 84 (review): grounds, absolute majority of the members of the deciding organ, not barred by a pending appeal.
* 88 (draft articles of a company): 30 days, extendable by equal periods.
* 92 (inscription of companies): 60 days from constitution, otherwise the company is deemed dissolved.
* 94, 95 (death of a partner, loss of TOC status, temporary impossibility / suspension): admissible outcomes for the
  share; 30-day notice; the five-year threshold.
* 97 (civil liability insurance of limited-liability companies): minimum EUR 150 000; unlimited liability of the
  partners for the debts arising during the period of non-compliance.

## Modelling choices and readings
* Periods of years and months are counted in whole months (ℕ) from their trigger; periods in days in days (ℕ). How
  days are counted (calendar or business days) is left to the caller.
* Judgment facts ("faltas leves", "negligência ou desinteresse", "graves prejuízos", "sem justificação", the facts
  justifying review) are `Bool` inputs.
* 66 n.º 3 «pena não superior a multa» is read as: advertência or multa.
* 79 n.º 2 only names suspension over two years. Every other decision of the conselho disciplinar falls under the
  general rule of art. 24.º n.º 2 (read in the DB: «As deliberações da Ordem são tomadas por maioria»), which is
  read as a majority of the votes cast (`ordinaryMajority`).
* 70: the moments are `Date`s. «antes de decorrido um ano sobre o dia em que tiver findado o cumprimento» is read as
  strictly before the same calendar day of the next year (`oneYearAfter`; 29 February maps to an invalid 29-02, which
  still orders correctly between 28-02 and 01-03).

## Findings
None.

## Notes (not findings)
* Withdrawn as a finding: 79.º n.º 2 requires «dois terços dos votos de todos os membros do conselho
  disciplinar» for a suspension over two years and does not mention expulsion. Lei 139/2015 replaced
  the statute: by its art. 3 n.º 1 it has now «a redação constante do anexo I à presente lei», and
  art. 6 republished the act. The new art. 105 n.º 2 requires two thirds for «As sanções de
  suspensão superiores a dois anos e a sanção de expulsão». The database still prints the old anexo
  as in force. `expulsion_easier_than_long_suspension` stays as a property of the old text.
* 70: a new infraction committed after the earlier one was punished but before the earlier suspension started to run
  (art. 83.º n.º 2, read in the DB, defers the start when the inscription is already suspended or cancelled) is neither
  accumulation, nor «durante o cumprimento», nor reincidence (`aggravation_gap`).
* 76 n.º 2 only deducts the preventive suspension from a *suspension* penalty; a TOC preventively suspended and then
  given a warning or a fine gets no credit. A policy choice, recorded here.
* 95: a suspension penalty is at most three years (63.º n.º 1 c)), so the over-five-years branch of 95.º n.º 2 can only
  be reached by other suspensions of the inscription or by impossibility (`penalty_suspension_never_over_five`).
* 77 n.º 5: from the fifth fact on, the 20-witness total binds before the per-fact cap (`witness_total_binds`).
* The DB vigor dates mix 1900-01-01 and 2009-10-31 (the 2009 consolidation); both are cited as shown.

## Left out
The open-textured duties of 57.º n.º 1 a), b), e), f), the registry in a «livro próprio» (64.º n.º 1), the content of the
defence (77.º n.ºs 2-4), the priority of judgment (76.º n.º 3) and the fact that the fines revert to the Order (72.º n.º 1).
-/

namespace Law.Acts.DL_452_1999.P014

open Law

/-! ## Article 57 -/

/-- Source: DL 452/1999 [anexo] art. 57 n.º 1 d) (vigor 2009-10-31). A change of professional domicile must be
communicated within 30 days; `daysAfterChange` is the day of the communication. -/
def domicileNoticeOnTime (daysAfterChange : Nat) : Prop := daysAfterChange ≤ 30

instance (d : Nat) : Decidable (domicileNoticeOnTime d) := inferInstanceAs (Decidable (_ ≤ _))

/-- Kinds of payment owed to the Order under 57.º n.º 1 c). -/
inductive Payment | quota | otherCharge
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 57 n.º 1 c), n.º 2 (vigor 2009-10-31). Who owes which payment: quotas only
natural persons; other charges every member. -/
def owes (naturalPerson : Bool) : Payment → Bool
  | .quota => naturalPerson
  | .otherCharge => true

/-! ## Article 62 -/

/-- Source: DL 452/1999 [anexo] art. 62 n.ºs 1-2 (vigor 1900-01-01). Limitation period (months from the fact) of the
right to open disciplinary proceedings: 36 months, replaced by the criminal limitation period when the fact is also a
crime whose period exceeds three years. -/
def procLimitMonths (criminalPeriodMonths : Option Nat) : Nat :=
  match criminalPeriodMonths with
  | some c => if c > 36 then c else 36
  | none => 36

/-- Source: DL 452/1999 [anexo] art. 62 n.ºs 1-2 (vigor 1900-01-01). The right to open proceedings is time-barred at
month `opened` (months counted from the fact; `knownAt` is when the competent entity learnt of it) if the general
period has run, or if the entity let three months pass after knowledge without opening. -/
def procTimeBarred (criminalPeriodMonths : Option Nat) (knownAt : Option Nat) (opened : Nat) : Prop :=
  opened > procLimitMonths criminalPeriodMonths ∨
  (match knownAt with
   | some k => opened > k + 3
   | none => False)

/-- The criminal period never shortens the three-year period. -/
theorem procLimit_ge_three_years (c : Option Nat) : procLimitMonths c ≥ 36 := by
  cases c with
  | none => simp [procLimitMonths]
  | some c => simp only [procLimitMonths]; split <;> omega

/-! ## Articles 63-65 -/

/-- Disciplinary penalties of 63.º n.º 1; suspension carries its length in months. -/
inductive Penalty
  | advertencia
  | multa (amount : Cents)
  | suspensao (months : Nat)
  | expulsao
  deriving DecidableEq, Repr

/-- Severity order used to read «não superior a multa». -/
def Penalty.rank : Penalty → Nat
  | .advertencia => 0
  | .multa _ => 1
  | .suspensao _ => 2
  | .expulsao => 3

/-- Source: DL 452/1999 [anexo] art. 63 n.º 1 (vigor 2009-10-31) and art. 64 n.º 2 (vigor 2009-10-31). A penalty is
well formed: suspension up to three years (36 months); a fine of a certain positive amount not above 10 × the highest
national minimum wage in force at the date of the infraction (`smn`, a parameter). -/
def Penalty.valid (smn : Cents) : Penalty → Prop
  | .advertencia => True
  | .multa a => 0 < a ∧ a ≤ 10 * smn
  | .suspensao m => 0 < m ∧ m ≤ 36
  | .expulsao => True

/-- Source: DL 452/1999 [anexo] art. 65 (vigor 2009-10-31). Accessory inhibition from office in the organs of the
Order: only attached to a suspension, up to five years (60 months). -/
def inhibitionOk (p : Penalty) (inhibitionMonths : Nat) : Prop :=
  inhibitionMonths = 0 ∨ ((∃ m, p = .suspensao m) ∧ inhibitionMonths ≤ 60)

/-- Source: DL 452/1999 [anexo] art. 63 n.º 2 (vigor 2009-10-31). Suspension and expulsion are communicated by the
conselho directivo to the DGI and to the entities served by the TOC. -/
def mustCommunicate (p : Penalty) : Bool := p.rank ≥ 2

/-- Source: DL 452/1999 [anexo] art. 63 n.º 3 (vigor 2009-10-31). Restitution of sums, documents or fees may be
imposed together with any penalty: the only constraint is that a penalty is imposed. -/
def restitutionAllowed (_p : Penalty) : Bool := true

/-! ## Article 66 -/

/-- Grounds for suspension, 66.º n.º 4 a)-l). -/
inductive SuspGround | a | b | c | d | e | f | g | h | i | j | l
  deriving DecidableEq, Repr

/-- Grounds for expulsion, 66.º n.º 5 a)-d). -/
inductive ExpGround
  /-- 4 d) or e) with serious damage to the entities served. -/
  | aggravatedSecret (ground : SuspGround) (seriousDamage : Bool)
  /-- intentional concealment, destruction or falsification of documents. -/
  | intentionalFalsification
  /-- false information that misled the inscription decision. -/
  | falseInscriptionInfo
  /-- judicial conviction to prison of `years` (in months) for an intentional professional crime. -/
  | prisonConviction (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 66 n.º 5 (vigor 2009-10-31). An expulsion ground is made out: a) only for the
grounds d) and e) of n.º 4 with serious damage; d) only for prison over five years (60 months). -/
def ExpGround.holds : ExpGround → Prop
  | .aggravatedSecret sg dmg => (sg = .d ∨ sg = .e) ∧ dmg = true
  | .intentionalFalsification => True
  | .falseInscriptionInfo => True
  | .prisonConviction m => m > 60

/-- The case before the conselho disciplinar, as classified by 66.º. -/
inductive Case
  /-- n.º 1: light fault in the exercise of the profession. -/
  | lightFault
  /-- n.º 2: negligence, or not effectively exercising an elected office in the Order. -/
  | negligenceOrIdleOffice
  /-- n.º 3: unpaid quotas/charges of 57.º c). -/
  | unpaid (payment : Payment) (naturalPerson : Bool) (daysOverdue : Nat) (paidInNotifiedTime : Bool)
      (notifiedByRegisteredLetter : Bool)
  /-- n.º 4: negligence or disinterest in one of the listed situations. -/
  | suspension (ground : SuspGround) (negligenceOrDisinterest : Bool)
  /-- n.º 5. -/
  | expulsion (ground : ExpGround)

/-- Source: DL 452/1999 [anexo] art. 66 n.º 3 (vigor 2009-10-31) with art. 57 n.º 2 (vigor 2009-10-31). Non-payment
is punishable when the payment was owed by that member, more than 180 days overdue, and not paid in the time given by
an express notification by registered letter with acknowledgement of receipt. -/
def unpaidPunishable (p : Payment) (naturalPerson : Bool) (daysOverdue : Nat) (paid notified : Bool) : Prop :=
  owes naturalPerson p = true ∧ daysOverdue > 180 ∧ notified = true ∧ paid = false

/-- Source: DL 452/1999 [anexo] art. 66 n.ºs 1-5 (vigor 2009-10-31). Whether penalty `pen` is the one 66.º assigns
to the case (n.º 3: «pena não superior a multa»). -/
def applicable : Case → Penalty → Prop
  | .lightFault, p => p = .advertencia
  | .negligenceOrIdleOffice, p => ∃ a, p = .multa a
  | .unpaid pay np d paid notif, p => unpaidPunishable pay np d paid notif ∧ p.rank ≤ 1
  | .suspension _ nd, p => nd = true ∧ ∃ m, p = .suspensao m
  | .expulsion eg, p => eg.holds ∧ p = .expulsao

/-- A company (not a natural person) can never be punished for unpaid quotas, only for unpaid other charges. -/
theorem company_never_punished_for_quotas (d : Nat) (paid notif : Bool) (p : Penalty) :
    ¬ applicable (.unpaid .quota false d paid notif) p := by
  simp [applicable, unpaidPunishable, owes]

/-- Unpaid charges never lead to suspension or expulsion, however long overdue. -/
theorem unpaid_at_most_fine (pay : Payment) (np : Bool) (d : Nat) (paid notif : Bool) (p : Penalty)
    (h : applicable (.unpaid pay np d paid notif) p) : p.rank ≤ 1 := h.2

/-! ## Article 70 -/

/-- One calendar year after `t` (same day and month). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Timeline of the previous infraction: committed, punished (decision), serving start and end of the penalty. -/
structure Previous where
  committed : Date
  punished : Date
  servingStart : Date
  servingEnd : Date

/-- Source: DL 452/1999 [anexo] art. 70 n.º 4 (vigor 2009-10-31). Accumulation: same occasion, or the new infraction
is committed before the previous one was punished. -/
def accumulation (prev : Previous) (t : Date) : Prop := t = prev.committed ∨ t < prev.punished

/-- Source: DL 452/1999 [anexo] art. 70 n.º 1 d) (vigor 2009-10-31). Infraction committed while serving a
disciplinary penalty. -/
def duringPenalty (prev : Previous) (t : Date) : Prop := prev.servingStart ≤ t ∧ t < prev.servingEnd

/-- Source: DL 452/1999 [anexo] art. 70 n.º 3 (vigor 2009-10-31). Reincidence: committed less than one year after
the day the previous penalty ended. -/
def reincidence (prev : Previous) (t : Date) : Prop :=
  prev.servingEnd ≤ t ∧ t < oneYearAfter prev.servingEnd

/-- Reincidence and accumulation exclude each other once the penalty is served after punishment. -/
theorem reincidence_not_accumulation (prev : Previous) (t : Date)
    (h1 : prev.committed < prev.punished) (h2 : prev.punished ≤ prev.servingEnd)
    (hr : reincidence prev t) : ¬ accumulation prev t := by
  intro ha
  have hr1 : prev.servingEnd.key ≤ t.key := hr.1
  have hp : prev.punished.key ≤ prev.servingEnd.key := h2
  have hc : prev.committed.key < prev.punished.key := h1
  rcases ha with h | h
  · subst h; omega
  · have : t.key < prev.punished.key := h; omega

/-- Note (not a finding): a new infraction between the decision and the deferred start of the earlier suspension
(art. 83.º n.º 2) is neither accumulation, nor during the penalty, nor reincidence. -/
theorem aggravation_gap :
    let prev : Previous := ⟨⟨2005, 1, 10⟩, ⟨2006, 1, 10⟩, ⟨2006, 6, 1⟩, ⟨2007, 6, 1⟩⟩
    let t : Date := ⟨2006, 3, 1⟩
    ¬ accumulation prev t ∧ ¬ duringPenalty prev t ∧ ¬ reincidence prev t := by
  refine ⟨?_, ?_, ?_⟩
  · rintro (h | h)
    · cases h
    · exact absurd (show (2006 * 10000 + 3 * 100 + 1 : Nat) < 2006 * 10000 + 1 * 100 + 10 from h) (by decide)
  · rintro ⟨h, _⟩
    exact absurd (show (2006 * 10000 + 6 * 100 + 1 : Nat) ≤ 2006 * 10000 + 3 * 100 + 1 from h) (by decide)
  · rintro ⟨h, _⟩
    exact absurd (show (2007 * 10000 + 6 * 100 + 1 : Nat) ≤ 2006 * 10000 + 3 * 100 + 1 from h) (by decide)

/-! ## Article 71 -/

/-- Source: DL 452/1999 [anexo] art. 71 (vigor 1900-01-01). Limitation period of a penalty, in months from the date
the decision becomes final. -/
def penaltyLimitMonths : Penalty → Nat
  | .advertencia => 6
  | .multa _ => 6
  | .suspensao _ => 36
  | .expulsao => 60

/-- The limitation period never decreases with the severity of the penalty. -/
theorem penaltyLimit_monotone (p q : Penalty) (h : p.rank ≤ q.rank) :
    penaltyLimitMonths p ≤ penaltyLimitMonths q := by
  cases p <;> cases q <;> simp [Penalty.rank, penaltyLimitMonths] at * <;> omega

/-! ## Article 72 -/

/-- Status of a fine `days` after notification of the decision. -/
inductive FineStatus | withinTime | coerciveCollection
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 72 n.ºs 2-3 (vigor 2009-10-31). Fines are paid within 30 days of notification;
if not paid voluntarily, coercive collection in the common courts, the decision being the enforcement title. -/
def fineStatus (paid : Bool) (days : Nat) : Option FineStatus :=
  if paid then none else if days ≤ 30 then some .withinTime else some .coerciveCollection

/-! ## Article 76 -/

/-- Source: DL 452/1999 [anexo] art. 76 n.º 1 (vigor 2009-10-31). Preventive suspension may be ordered only after the
accusation and on one of the grounds: risk of new infractions or of disturbing the inquiry; or indictment for a crime
committed in the profession or punishable with prison over 3 years (36 months) or a fine over 700 days. -/
def preventiveAllowed (accused riskOrDisturbance indictedProfessional : Bool) (indictedPrisonMonths fineDays : Nat) :
    Prop :=
  accused = true ∧
  (riskOrDisturbance = true ∨ indictedProfessional = true ∨ indictedPrisonMonths > 36 ∨ fineDays > 700)

/-- Source: DL 452/1999 [anexo] art. 76 n.º 2 (vigor 2009-10-31). Preventive suspension may not exceed 90 days. -/
def preventiveLengthOk (days : Nat) : Prop := days ≤ 90

/-- Source: DL 452/1999 [anexo] art. 76 n.º 2 (vigor 2009-10-31). Days of suspension left to serve after deducting the
preventive suspension; only a suspension penalty is reduced. -/
def suspensionLeftDays (penaltyDays preventiveDays : Nat) : Nat := penaltyDays - preventiveDays

/-- Source: DL 452/1999 [anexo] art. 76 n.º 4 (vigor 2009-10-31). Preventive suspension is communicated by the
conselho directivo to the DGI and to the entity served. -/
def preventiveCommunicated : Bool := true

/-- With a lawful preventive suspension, at least the penalty minus 90 days is still served. -/
theorem suspension_left_ge (pen prev : Nat) (h : preventiveLengthOk prev) :
    suspensionLeftDays pen prev ≥ pen - 90 := by
  unfold suspensionLeftDays preventiveLengthOk at *; omega

/-! ## Articles 77-78 -/

/-- Source: DL 452/1999 [anexo] art. 77 n.º 1 (vigor 1900-01-01). The defence is filed within 20 days. -/
def defenceOnTime (days : Nat) : Prop := days ≤ 20

/-- Source: DL 452/1999 [anexo] art. 77 n.º 5 (vigor 1900-01-01). At most 5 witnesses per fact and 20 in total;
`perFact` lists the witnesses offered for each fact. -/
def witnessesOk (perFact : List Nat) : Prop :=
  (∀ w ∈ perFact, w ≤ 5) ∧ perFact.foldr (· + ·) 0 ≤ 20

/-- From five facts on, offering the per-fact maximum for every fact breaks the total cap. -/
theorem witness_total_binds : ¬ witnessesOk [5, 5, 5, 5, 5] ∧ witnessesOk [5, 5, 5, 5] := by
  unfold witnessesOk; decide

/-- Source: DL 452/1999 [anexo] art. 78 (vigor 1900-01-01). After the diligences, the interested party and the accused
are notified to plead in writing within 20 days. -/
def pleadingOnTime (days : Nat) : Prop := days ≤ 20

/-! ## Article 79 -/

/-- Source: DL 452/1999 [anexo] art. 24 n.º 2 (vigor 2009-10-31). General rule «As deliberações da Ordem são
tomadas por maioria», read as a majority of the votes cast. -/
def ordinaryMajority (fav votes : Nat) : Prop := 2 * fav > votes

/-- Source: DL 452/1999 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Votes needed for the conselho disciplinar to apply
penalty `p`: suspension over two years (24 months) needs two thirds of all members; otherwise the general majority. -/
def decisionCarries (members votes fav : Nat) (p : Penalty) : Prop :=
  match p with
  | .suspensao m => if m > 24 then 3 * fav ≥ 2 * members else ordinaryMajority fav votes
  | _ => ordinaryMajority fav votes

/-- Not a finding: Lei 139/2015 replaced 79.º, and the new art. 105 n.º 2 requires two thirds for
expulsion too. In the old text, on a 7-member council voting 4-3, expulsion carries but a 25-month
suspension does not. -/
theorem expulsion_easier_than_long_suspension :
    decisionCarries 7 7 4 .expulsao ∧ ¬ decisionCarries 7 7 4 (.suspensao 25) := by
  simp [decisionCarries, ordinaryMajority]

/-- Whoever may appeal from a decision of the conselho disciplinar. -/
inductive Appellant | arguido | dgi | participante | other
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 79 n.º 3 (vigor 1900-01-01). Besides the accused, the DGI and the entity that
reported the infraction may appeal. -/
def mayAppeal : Appellant → Bool
  | .other => false
  | _ => true

/-! ## Article 84 -/

/-- Source: DL 452/1999 [anexo] art. 84 n.ºs 1-3 (vigor 1900-01-01). Review of a final disciplinary decision: requested
by the interested party, on new facts or evidence capable of changing it that the accused could not use, or on another
final decision declaring decisive evidence false; granted by an absolute majority of the members of the deciding organ.
A pending appeal is no bar (it is not an input). -/
def reviewGranted (requestedByInterested final newFactsUnusable falseEvidenceDeclared : Bool)
    (members fav : Nat) : Prop :=
  requestedByInterested = true ∧ final = true ∧ (newFactsUnusable = true ∨ falseEvidenceDeclared = true) ∧
  2 * fav > members

/-! ## Articles 88, 92 -/

/-- Source: DL 452/1999 [anexo] art. 88 (vigor 1900-01-01). The conselho directivo pronounces on the draft articles
within 30 days, extendable by equal periods: deadline after `extensions` extensions. -/
def pactDeadlineDays (extensions : Nat) : Nat := 30 * (extensions + 1)

/-- Source: DL 452/1999 [anexo] art. 92 n.ºs 1, 3 (vigor 1900-01-01). A company of TOC is deemed dissolved if it did not
request inscription within 60 days of its constitution (`requestDay` = days after constitution, `none` = never). -/
def deemedDissolved (requestDay : Option Nat) (daysSinceConstitution : Nat) : Prop :=
  match requestDay with
  | some d => d > 60
  | none => daysSinceConstitution > 60

/-! ## Articles 94-95 -/

/-- What happens to the share of a partner. -/
inductive ShareOutcome
  | liquidateForHeirs
  | transferTo (isTOC : Bool) (isHeir : Bool) (isPartner : Bool)
  | amortize
  | acquireByCompany
  | keep
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 94 n.º 1 (vigor 1900-01-01). On a partner's death (absent a contrary clause):
liquidate the share for the heirs, or, with consent of the general assembly, transfer it to an heir or third party who
is a TOC. -/
def deathOutcomeOk (gaConsent : Bool) : ShareOutcome → Prop
  | .liquidateForHeirs => True
  | .transferTo toc _ _ => gaConsent = true ∧ toc = true
  | _ => False

/-- Source: DL 452/1999 [anexo] art. 94 n.º 2 (vigor 1900-01-01). On loss of TOC status: amortize, acquire, or consent
to transfer to another partner or third party who is a TOC. -/
def lossOutcomeOk : ShareOutcome → Prop
  | .amortize => True
  | .acquireByCompany => True
  | .transferTo toc _ _ => toc = true
  | _ => False

/-- Source: DL 452/1999 [anexo] art. 94 n.º 3 (vigor 1900-01-01). The changes are notified to the conselho directivo
within 30 days. -/
def shareChangeNoticeOnTime (days : Nat) : Prop := days ≤ 30

/-- Source: DL 452/1999 [anexo] art. 95 n.ºs 1-2 (vigor 1900-01-01). Temporary impossibility or suspension of the
inscription (months): up to five years the partner keeps his rights; beyond, 94.º n.º 2 applies. -/
def suspendedPartnerOutcomeOk (months : Nat) (o : ShareOutcome) : Prop :=
  if months ≤ 60 then o = .keep else lossOutcomeOk o

/-- A disciplinary suspension (at most 36 months) never triggers the forced exit of 95.º n.º 2. -/
theorem penalty_suspension_never_over_five (smn : Cents) (m : Nat) (h : (Penalty.suspensao m).valid smn) :
    suspendedPartnerOutcomeOk m .keep := by
  simp only [Penalty.valid] at h
  simp [suspendedPartnerOutcomeOk]; omega

/-! ## Article 97 -/

/-- Source: DL 452/1999 [anexo] art. 97 n.ºs 1-2 (vigor 1900-01-01). A limited-liability company of TOC must hold
civil liability insurance with an insured capital of at least EUR 150 000. -/
def insuranceOk (limitedLiability : Bool) (insured : Option Cents) : Prop :=
  limitedLiability = false ∨ ∃ c, insured = some c ∧ c ≥ 15000000

/-- Source: DL 452/1999 [anexo] art. 97 n.º 3 (vigor 1900-01-01). The partners answer without limit for a social debt
generated while the company was in breach of the insurance duty. -/
def partnersUnlimitedlyLiable (limitedLiability : Bool) (insuredWhenDebtArose : Option Cents) : Prop :=
  ¬ insuranceOk limitedLiability insuredWhenDebtArose

/-- Under-insurance (below EUR 150 000) counts as non-compliance, not only the absence of insurance. -/
theorem underinsured_unlimited : partnersUnlimitedlyLiable true (some 14999999) := by
  simp [partnersUnlimitedlyLiable, insuranceOk]

end Law.Acts.DL_452_1999.P014
