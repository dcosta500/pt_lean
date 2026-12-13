import Law.Common
import Law.Prazos.Counting

/-!
# Lei da Água (Lei 58/2005), batch 002: authorisations, licences, concessions, ending and transfer of use titles,
# water information, sanctions frame and transitional deadlines

## Articles formalized (source: `Lei 58/2005 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 66 (n.ºs 1, 2), 67 (n.ºs 2, 3, 4), 68 (n.ºs 3-6, 8), 69 (n.ºs 1-7), 72 (n.ºs 1-9), 85 (n.º 2 and 4),
87 (n.º 6), 97 (n.ºs 3-5), 99, 102 (n.ºs 1-3).

## Modelling choices and readings
* Periods in months use `Law.Prazos.addMonths` (same day of the month, or the last day); periods in days are plain
  calendar days (`Date.addDays`): the text says only "dias" (art. 68 n.º 5, art. 72 n.º 1 and 6).
* Art. 66 n.º 1: "no prazo de dois meses" is read as: a decision communicated on or before the day two months after the
  request blocks tacit approval; tacit approval exists from the day after. A refusal ground ("pressupostos que impusesse
  o indeferimento") is a `Bool` input.
* Art. 67 n.º 2: "prazo máximo de 10 anos" is the end date not later than the issue date plus 120 months.
* Art. 68 n.º 5: the 30-day period "contados a partir da afixação dos editais e da publicação" is a parameter (the number
  of days the call actually stayed open, counted from the later of the two acts); direct choice needs at least 30 days and
  no other request in that period.
* Art. 69 n.º 2 b): "salvo se a administração optar pela reversão" is read as qualifying both limbs (removal and
  demolition). Art. 69 n.º 1: the title is extinct from the day after its end date.
* Art. 69 n.º 4 c)/d): the period of non-use (one year) and of non-payment (six months) is measured from a start date
  given as input; the ground exists once the full period has elapsed.
* Art. 69 n.º 7: "método das quotas constantes" gives the non-amortised part as investment × (planned - elapsed) / planned;
  the text does not say how to round, so integer division (rounding down, in the debtor's favour) is used and the bound
  theorems hold for it.
* Art. 72 n.º 1: "desde que se mantenham os requisitos" is read as a condition of the title being transferable by mere
  communication; a transfer without timely communication, or without the requirements, violates n.º 1 (n.º 8).
  Art. 72 n.º 6: an authorisation decision that is notified within 20 days decides; otherwise tacit approval arises even if
  the requirements of n.º 3 are not met (`tacit_grant_ignores_requirements`). Art. 72 n.º 8 sanctions only violations of
  n.ºs 1, 2 and 5.
* Art. 85 n.º 2: "até três anos antes do início do período" is `addMonths publication 12k ≤ start`.
* Art. 97: coimas are in cents; n.º 4 ("sempre que possível") and n.º 5 ("sempre") are encoded as stated.
* Art. 99 and 102: the entry-into-force date of the act is not in these articles' text and is a parameter. "Até 2009" is
  read as up to and including 31 December 2009. The art. 99 items apply only to matters "ainda por executar".

## Findings
None. (Art. 97 n.º 5 requires a coima strictly above the unpaid fee, and n.º 3 caps it at 2 500 000 euros; the two
cannot both hold when the estimated fee is at least the cap, `coima_n5_n3_conflict`. That is a corner of the text, not
a finding: art. 97 n.º 4 and n.º 5 are not otherwise reconciled and no realistic fee reaches the cap.)

## Left out
Art. 66 n.º 3, 67 n.ºs 1 and 5, 68 n.ºs 1, 2, 7, 9, 72 n.º 10 (rights conferred, delegation to regulation, content left to
the contract or to other acts); art. 85 n.ºs 1 and 3 (scope and duty to give access on request); art. 87 n.ºs 1-5
(competence and system content); art. 97 n.ºs 1, 2, 6; art. 102 n.º 3 list of articles to be regulated (reference only).
-/

namespace Law.Acts.Lei_58_2005.P002

open Law
open Law.Prazos (addMonths)

theorem Date.le_def (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem Date.lt_def (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## Art. 66 — authorisations -/

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Last day on which a decision may be communicated:
two months after the request. -/
def authDeadline (request : Date) : Date := addMonths request 2

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 1 (vigor 1900-01-01). The authorisation is deemed granted at `now` when no
decision was communicated within two months (`decision` is the date a decision was communicated, if any) and no ground
imposing refusal exists. -/
def tacitlyAuthorized (request : Date) (decision : Option Date) (refusalGround : Bool) (now : Date) : Bool :=
  decide (authDeadline request < now) &&
  (match decision with
   | none => true
   | some d => decide (authDeadline request < d)) &&
  !refusalGround

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 2 (vigor 1900-01-01). A water-resources fee is due once the title has been
obtained and is being exercised. -/
def authorizationFeeDue (titleObtained exercised : Bool) : Bool := titleObtained && exercised

theorem tacit_no_refusal_ground (r : Date) (d : Option Date) (n : Date) :
    tacitlyAuthorized r d true n = false := by
  simp [tacitlyAuthorized]

theorem tacit_blocked_by_timely_decision (r d n : Date) (g : Bool) (h : d ≤ authDeadline r) :
    tacitlyAuthorized r (some d) g n = false := by
  have h' : ¬ authDeadline r < d := by
    rw [Date.lt_def]; rw [Date.le_def] at h; omega
  simp [tacitlyAuthorized, h']

theorem tacit_persists (r : Date) (d : Option Date) (g : Bool) (n n' : Date) (h : n ≤ n')
    (ht : tacitlyAuthorized r d g n = true) : tacitlyAuthorized r d g n' = true := by
  rw [Date.le_def] at h
  cases d <;> cases g <;> simp [tacitlyAuthorized, Date.lt_def] at ht ⊢ <;> omega

/-! ## Art. 67 — licences -/

/-- Source: Lei 58/2005 [corpo] art. 67 n.º 2 (vigor 1900-01-01). A licence is granted for at most 10 years. -/
def licenceTermOk (issue «end» : Date) : Bool := decide («end» ≤ addMonths issue 120)

/-- Source: Lei 58/2005 [corpo] art. 67 n.º 3 (vigor 1900-01-01). The granting authority may revise a licence, for a
time or definitively, in any of the four cases a) to d) (changed circumstances; environmental objectives; planning
instruments; drought, disaster or force majeure). -/
def licenceRevisable (changedCircumstances objectivesNeedChange planAdequacy forceMajeure : Bool) : Bool :=
  changedCircumstances || objectivesNeedChange || planAdequacy || forceMajeure

/-- Source: Lei 58/2005 [corpo] art. 67 n.º 4 (vigor 1900-01-01). Once the licence is obtained and exercised, a
water-resources fee (a) and an adequate deposit (b) are owed; returns (fee due, deposit due). -/
def licenceCharges (obtained exercised : Bool) : Bool × Bool :=
  (obtained && exercised, obtained && exercised)

theorem licence_max_ten_years (i e : Date) (h : licenceTermOk i e = true) :
    e ≤ addMonths i 120 := by
  simpa [licenceTermOk] using h

/-! ## Art. 68 — concessions -/

/-- Ways of choosing the concessionaire, art. 68 n.º 3. -/
inductive ChoiceRoute
  | decretoLei
  | concursoPublico
  | pedidoDoInteressado
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 3 e n.º 4 (vigor 1900-01-01). Choice by decreto-lei is allowed only when it
falls on public enterprises that are to run multi-purpose undertakings (art. 75) or equivalent ones (art. 13 n.º 2);
the other two routes are open. -/
def routeAllowed (r : ChoiceRoute) (publicEnterprise multipurposeOrEquivalent : Bool) : Bool :=
  match r with
  | .decretoLei => publicEnterprise && multipurposeOrEquivalent
  | .concursoPublico => true
  | .pedidoDoInteressado => true

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 5 (vigor 1900-01-01). The administration may choose the applicant directly
when the call stayed open for at least 30 days and no other request for the same purpose was received in it. -/
def directChoiceAllowed (openDays : Nat) (otherRequestReceived : Bool) : Bool :=
  decide (30 ≤ openDays) && !otherRequestReceived

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 5 (vigor 1900-01-01). If another interested party files an identical request
during the period, the administration opens a competitive procedure among the interested parties (the first applicant
having preference when conditions are equal). -/
def mustOpenCompetition (otherRequestReceived : Bool) : Bool := otherRequestReceived

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 6 (vigor 1900-01-01). The concession contract states all rights and duties
of the parties and its term, which is not more than 75 years. -/
def concessionContractOk (statesRightsAndDuties statesTerm : Bool) (termYears : Nat) : Bool :=
  statesRightsAndDuties && statesTerm && decide (termYears ≤ 75)

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 8 (vigor 1900-01-01). In return for use of the public water domain a
water-resources fee is due and, where public assets and equipment are assigned to the concessionaire's use, a rent as
well; returns (fee due, rent due). -/
def concessionCharges (publicAssetsAssigned : Bool) : Bool × Bool := (true, publicAssetsAssigned)

theorem direct_choice_excludes_competition (d : Nat) (o : Bool) :
    directChoiceAllowed d o = true → mustOpenCompetition o = false := by
  cases o <;> simp [directChoiceAllowed, mustOpenCompetition]

theorem decree_needs_public_enterprise (pe m : Bool) :
    routeAllowed .decretoLei pe m = true → pe = true ∧ m = true := by
  cases pe <;> cases m <;> simp [routeAllowed]

/-! ## Art. 69 — ending of use titles -/

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 1 (vigor 1900-01-01). The title is extinguished on the end of the period set
in it (read: from the day after the end date). Other grounds are left to the norms of art. 56. -/
def extinctByTerm (endDate now : Date) : Bool := decide (endDate < now)

inductive TitleKind
  | concession
  | licence
  deriving DecidableEq, Repr

inductive Installation
  | worksInConcessionScope
  | removable
  | fixed
  deriving DecidableEq, Repr

inductive Fate
  | revertsToStateFree
  | removed
  | demolished
  | unregulated
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 2 (vigor 1900-01-01). At the end of the term: concession works and
installations within the concession revert free of charge to the State; licence installations are removed (removable) or
demolished (fixed), unless the administration opts for free reversion. -/
def fateAtTerm (k : TitleKind) (i : Installation) (adminOptsReversion : Bool) : Fate :=
  match k, i with
  | .concession, .worksInConcessionScope => .revertsToStateFree
  | .concession, _ => .unregulated
  | .licence, .removable => if adminOptsReversion then .revertsToStateFree else .removed
  | .licence, .fixed => if adminOptsReversion then .revertsToStateFree else .demolished
  | .licence, .worksInConcessionScope => .unregulated

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 3 (vigor 1900-01-01). When there is removal or demolition the licence holder
must restore, at its own cost, the situation before the works. -/
def holderMustRestore (f : Fate) : Bool := decide (f = .removed) || decide (f = .demolished)

/-- Facts relevant to the revocation grounds of art. 69 n.º 4. -/
structure RevocationFacts where
  /-- a) requirements or essential elements not met -/
  generalRequirementsBreached : Bool
  /-- b) specific conditions of the title not observed -/
  specificConditionsBreached : Bool
  issue : Date
  /-- date use began, if it has -/
  useStarted : Option Date
  /-- start of the current period without use, if any -/
  unusedSince : Option Date
  /-- date from which fees have gone unpaid, if any -/
  unpaidSince : Option Date
  /-- e) invasion of unlicensed public domain -/
  invadedPublicDomain : Bool
  /-- f) required deposit not made -/
  depositMissing : Bool
  /-- g) natural causes endangering people, property or environment if use continues -/
  naturalCausesRisk : Bool

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 4 c) (vigor 1900-01-01). Use did not begin within six months of issue, or
there has been no use for a year. -/
def notUsedGround (f : RevocationFacts) (now : Date) : Bool :=
  (match f.useStarted with
   | none => decide (addMonths f.issue 6 < now)
   | some s => decide (addMonths f.issue 6 < s)) ||
  (match f.unusedSince with
   | none => false
   | some u => decide (addMonths u 12 ≤ now))

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 4 d) (vigor 1900-01-01). The fees were not paid for six months. -/
def nonPaymentGround (f : RevocationFacts) (now : Date) : Bool :=
  match f.unpaidSince with
  | none => false
  | some u => decide (addMonths u 6 ≤ now)

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 4 a) a g) (vigor 1900-01-01). A use title may be revoked on any of the seven
listed grounds. -/
def revocable (f : RevocationFacts) (now : Date) : Bool :=
  f.generalRequirementsBreached || f.specificConditionsBreached || notUsedGround f now ||
  nonPaymentGround f now || f.invadedPublicDomain || f.depositMissing || f.naturalCausesRisk

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 5 (vigor 1900-01-01). Once the title is revoked and the decision
communicated, use must stop at once (otherwise sanctions for unlawful use apply). -/
def mustCeaseImmediately (revoked communicated : Bool) : Bool := revoked && communicated

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 5 (vigor 1900-01-01). Serious harm to the public interest is presumed from
the former holder continuing or resuming use after a revoked title has been communicated. -/
def presumedGraveDamage (revoked communicated formerHolderUses : Bool) : Bool :=
  revoked && communicated && formerHolderUses

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 6 (vigor 1900-01-01). Outside the n.º 4 cases a title may be revoked for
greater protection of water resources or changed circumstances, when revision is not possible. -/
def revocableOutsideN4 (greaterProtection changedCircumstances revisionPossible : Bool) : Bool :=
  (greaterProtection || changedCircumstances) && !revisionPossible

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 7 (vigor 1900-01-01). Compensation after a n.º 6 revocation for fixed
installations built on a (stated or implied) minimum duration: the part of the investment not yet amortised under
straight-line amortisation over the planned duration (`planned` and `elapsed` in the same unit; rounds down). -/
def compensation (investment : Int) (planned elapsed : Nat) : Int :=
  if planned = 0 then 0 else investment * ((planned : Int) - (min elapsed planned : Nat)) / (planned : Int)

theorem compensation_le_investment (inv : Int) (p e : Nat) (h : 0 ≤ inv) :
    compensation inv p e ≤ inv := by
  unfold compensation
  split
  · exact h
  · rename_i hp
    have hp' : (0 : Int) < p := by omega
    apply Int.ediv_le_of_le_mul hp'
    have : (0 : Int) ≤ (min e p : Nat) := by omega
    have h2 : ((p : Int) - (min e p : Nat)) ≤ p := by omega
    calc inv * ((p : Int) - (min e p : Nat)) ≤ inv * p := Int.mul_le_mul_of_nonneg_left h2 h
      _ = inv * p := rfl

theorem compensation_nil_when_fully_elapsed (inv : Int) (p e : Nat) (h : p ≤ e) :
    compensation inv p e = 0 := by
  unfold compensation
  split
  · rfl
  · have : min e p = p := Nat.min_eq_right h
    simp [this]

theorem compensation_full_at_start (inv : Int) (p : Nat) (hp : 0 < p) :
    compensation inv p 0 = inv := by
  unfold compensation
  have : ¬ p = 0 := by omega
  simp [this, Int.mul_ediv_cancel _ (show (p : Int) ≠ 0 by omega)]

theorem compensation_antitone (inv : Int) (p e e' : Nat) (hi : 0 ≤ inv) (h : e ≤ e') :
    compensation inv p e' ≤ compensation inv p e := by
  unfold compensation
  split
  · exact Int.le_refl _
  · rename_i hp
    have hp' : (0 : Int) < p := by omega
    apply Int.ediv_le_ediv hp'
    have h1 : (min e p : Nat) ≤ (min e' p : Nat) := by omega
    have h2 : ((p : Int) - (min e' p : Nat)) ≤ ((p : Int) - (min e p : Nat)) := by omega
    exact Int.mul_le_mul_of_nonneg_left h2 hi

/-! ## Art. 72 — transfer of use titles -/

/-- Kinds of transfer in art. 72. -/
inductive TransferKind
  /-- n.º 1: title for private water resources -/
  | privateResources
  /-- n.º 2: title for public-domain water resources -/
  | publicDomain
  /-- n.º 5: shares securing control of the company holding the title (n.ºs 2, 3, 4 apply) -/
  | controllingShares
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 1 (vigor 2023-02-11). A title for private resources is transferable by mere
prior communication to the issuing authority at least 10 days before the transfer, provided the requirements for its
grant are maintained. -/
def privateTransferOk (communicated : Option Date) (transferDate : Date) (requirementsKept : Bool) : Bool :=
  requirementsKept &&
  (match communicated with
   | none => false
   | some c => decide (c.addDays 10 ≤ transferDate))

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 3 (vigor 2023-02-11). The authorisation is granted if it is shown that the
requirements for the grant of the title are maintained. -/
def authorizationGrantable (requirementsDemonstrated : Bool) : Bool := requirementsDemonstrated

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 4 (vigor 2023-02-11). The request must come with the identification of
transferor and transferee and the transferee's demonstration that it meets the conditions and requirements for the title. -/
def requestComplete (identifiesParties transfereeShowsRequirements : Bool) : Bool :=
  identifiesParties && transfereeShowsRequirements

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 6 (vigor 2023-02-11). Outcome of an authorisation request at `now`: if a
decision (date notified, grant or refusal) is notified within 20 days of the request it governs; if none is notified by
the end of the 20 days, tacit approval arises. `none` means still pending. -/
def authorizationOutcome (request : Date) (decision : Option (Date × Bool)) (now : Date) : Option Bool :=
  match decision with
  | some (d, grant) => if d ≤ request.addDays 20 then some grant else some true
  | none => if request.addDays 20 < now then some true else none

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 2, 3, 5 e 6 (vigor 2023-02-11). A transfer of a public-domain title (or of
controlling shares) complies when it was authorised, expressly or tacitly, by the date of the transfer. -/
def publicTransferAuthorized (request : Date) (decision : Option (Date × Bool)) (transferDate : Date) : Bool :=
  authorizationOutcome request decision transferDate == some true

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 8 (vigor 2023-02-11). The act of transfer is null when n.º 1, 2 or 5 is
violated: no timely communication (private title), or no authorisation (public-domain title or controlling shares). -/
def transferNull (k : TransferKind) (privateOk publicOk : Bool) : Bool :=
  match k with
  | .privateResources => !privateOk
  | .publicDomain => !publicOk
  | .controllingShares => !publicOk

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 9 (vigor 2023-02-11). A natural person's title passes to heirs and legatees;
the authority may declare it lapsed within six months of the transfer if the conditions for the title no longer exist or
the new holder does not give guarantees of compliance. -/
def lapseDeclarationAllowed (transfer declaration : Date) (conditionsSubsist guaranteesGiven : Bool) : Bool :=
  decide (declaration ≤ addMonths transfer 6) && (!conditionsSubsist || !guaranteesGiven)

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 7 (vigor 2023-02-11). Upon authorisation the decision is entered on the
title, which is sent to the new holder. -/
def mustEnterOnTitle (outcome : Option Bool) : Bool := outcome == some true

theorem tacit_grant_ignores_requirements (request : Date) (now : Date) (h : request.addDays 20 < now) :
    authorizationOutcome request none now = some true := by
  simp [authorizationOutcome, h]

theorem late_refusal_is_ineffective (request d : Date) (h : request.addDays 20 < d) :
    authorizationOutcome request (some (d, false)) d = some true := by
  have : ¬ d ≤ request.addDays 20 := by
    rw [Date.le_def]; rw [Date.lt_def] at h; omega
  simp [authorizationOutcome, this]

theorem timely_refusal_stands (request d : Date) (h : d ≤ request.addDays 20) :
    authorizationOutcome request (some (d, false)) d = some false := by
  simp [authorizationOutcome, h]

theorem private_needs_notice (t : Date) (r : Bool) :
    privateTransferOk none t r = false := by
  cases r <;> simp [privateTransferOk]

/-! ## Art. 85 — information for river-basin plans -/

inductive PlanInformation
  | calendarAndProgramme
  | significantIssues
  | draftPlan
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 85 n.º 2 a), b), c) (vigor 1900-01-01). Years before the start of the plan period by
which the information must be published: 3 (calendar and work programme), 2 (summary of significant issues), 1 (draft
plan). -/
def yearsBefore : PlanInformation → Nat
  | .calendarAndProgramme => 3
  | .significantIssues => 2
  | .draftPlan => 1

/-- Source: Lei 58/2005 [corpo] art. 85 n.º 2 a), b), c) (vigor 1900-01-01). The item was published on time when the
publication date plus the required years is not after the start of the plan period. -/
def publishedOnTime (item : PlanInformation) (publication planStart : Date) : Bool :=
  decide (addMonths publication (12 * yearsBefore item) ≤ planStart)

/-- Source: Lei 58/2005 [corpo] art. 85 n.º 4 (vigor 1900-01-01). The public has at least six months from the
publication of the information to send comments and opinions: the comment period may not close earlier. -/
def commentPeriodOk (publication commentsClose : Date) : Bool :=
  decide (addMonths publication 6 ≤ commentsClose)

theorem publication_lead_decreasing :
    yearsBefore .calendarAndProgramme > yearsBefore .significantIssues ∧
    yearsBefore .significantIssues > yearsBefore .draftPlan := by decide

/-! ## Art. 87 — transmission to the European Commission -/

/-- Source: Lei 58/2005 [corpo] art. 87 n.º 6 (vigor 2012-06-23). Copies of the basin plans, their updates, the interim
reports, the analyses and monitoring programmes must be sent to the Commission and any interested Member State within
three months of their publication. -/
def sentToCommissionOnTime (publication sent : Date) : Bool :=
  decide (sent ≤ addMonths publication 3)

/-! ## Art. 97 — coimas -/

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 3 (vigor 2012-06-23). Minimum coima, 250 euros in cents. -/
def coimaMin : Cents := 25000

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 3 (vigor 2012-06-23). Maximum coima, 2 500 000 euros in cents. -/
def coimaMax : Cents := 250000000

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 3 (vigor 2012-06-23). The coima lies between 250 and 2 500 000 euros. -/
def coimaInFrame (amount : Cents) : Bool := decide (coimaMin ≤ amount) && decide (amount ≤ coimaMax)

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 4 (vigor 2012-06-23). The coima must, whenever possible, exceed the economic
benefit the agent drew from the infringement. -/
def exceedsBenefit (amount benefit : Cents) (possible : Bool) : Bool :=
  !possible || decide (benefit < amount)

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 5 (vigor 2012-06-23). For a user without a valid title the coima must
always exceed the fee not paid, computed on the ARH's estimate of the value of the public assets used. -/
def exceedsUnpaidFee (amount estimatedFee : Cents) : Bool := decide (estimatedFee < amount)

/-- Source: Lei 58/2005 [corpo] art. 97 n.º 3, 4 e 5 (vigor 2012-06-23). All the conditions on the coima of a user
without a valid title. -/
def coimaValidNoTitle (amount benefit estimatedFee : Cents) (benefitPossible : Bool) : Bool :=
  coimaInFrame amount && exceedsBenefit amount benefit benefitPossible && exceedsUnpaidFee amount estimatedFee

theorem coima_n5_n3_conflict (amount benefit fee : Cents) (p : Bool) (h : coimaMax ≤ fee) :
    coimaValidNoTitle amount benefit fee p = false := by
  unfold coimaMax at h
  unfold coimaValidNoTitle coimaInFrame exceedsUnpaidFee coimaMax
  by_cases h1 : amount ≤ 250000000
  · have h2 : (250000000 : Int) ≤ fee := h
    have h3 : (amount : Int) ≤ 250000000 := h1
    have : ¬ fee < amount := Int.not_lt.mpr (Int.le_trans h3 h2)
    simp [this]
  · simp [h1]

theorem coima_frame_nonempty : ∃ a, coimaInFrame a = true := ⟨coimaMin, by decide⟩

/-! ## Art. 99 — transitional deadlines -/

inductive Art99Item
  | drinkingWaterAndProtectedZones   -- a)
  | regionAnalysisAndEconomics       -- b)
  | revisePlanoNacional              -- c)
  | monitoringProgrammes             -- d)
  | basinPlans                       -- e)
  | pricingPolicies                  -- f)
  | measuresAndCombinedApproach      -- g)
  | environmentalObjectives          -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 99 a) a h) (vigor 1900-01-01). Last day for each matter, given the date the act came
into force: six months after it (a, b), end of 2010 (c), 2006 (d), 2009 (e), 2010 (f), 2012 (g), 2015 (h). -/
def art99Deadline (entry : Date) : Art99Item → Date
  | .drinkingWaterAndProtectedZones => addMonths entry 6
  | .regionAnalysisAndEconomics => addMonths entry 6
  | .revisePlanoNacional => ⟨2010, 12, 31⟩
  | .monitoringProgrammes => ⟨2006, 12, 31⟩
  | .basinPlans => ⟨2009, 12, 31⟩
  | .pricingPolicies => ⟨2010, 12, 31⟩
  | .measuresAndCombinedApproach => ⟨2012, 12, 31⟩
  | .environmentalObjectives => ⟨2015, 12, 31⟩

/-- Source: Lei 58/2005 [corpo] art. 99 (vigor 1900-01-01). A matter is overdue when it is still unexecuted and its
deadline has passed. -/
def art99Overdue (entry : Date) (item : Art99Item) (executed : Bool) (now : Date) : Bool :=
  !executed && decide (art99Deadline entry item < now)

theorem art99_monitoring_before_plans (e : Date) :
    art99Deadline e .monitoringProgrammes < art99Deadline e .basinPlans := by
  simp [art99Deadline, Date.lt_def, Date.key]

theorem art99_plans_before_measures (e : Date) :
    art99Deadline e .basinPlans < art99Deadline e .measuresAndCombinedApproach ∧
    art99Deadline e .measuresAndCombinedApproach < art99Deadline e .environmentalObjectives := by
  simp [art99Deadline, Date.lt_def, Date.key]

theorem art99_executed_never_overdue (e : Date) (i : Art99Item) (n : Date) :
    art99Overdue e i true n = false := by
  simp [art99Overdue]

/-! ## Art. 102 — complementary rules -/

inductive Art102Duty
  | complementaryNormsForDirectiveAnnexes   -- n.º 1
  | complementaryDecreesLaw                 -- n.º 2
  | regulationOfListedMatters               -- n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 102 n.º 1, 2 e 3 (vigor 1900-01-01). The Government's deadline, counted from the
entry into force of the act: one month (n.º 1), three months (n.º 2), one year (n.º 3). -/
def art102Deadline (entry : Date) : Art102Duty → Date
  | .complementaryNormsForDirectiveAnnexes => addMonths entry 1
  | .complementaryDecreesLaw => addMonths entry 3
  | .regulationOfListedMatters => addMonths entry 12

/-- Source: Lei 58/2005 [corpo] art. 102 n.º 1, 2 e 3 (vigor 1900-01-01). The Government is in default when the deadline has
passed without approval. -/
def art102InDefault (entry : Date) (d : Art102Duty) (approved : Bool) (now : Date) : Bool :=
  !approved && decide (art102Deadline entry d < now)

theorem art102_approved_not_default (e : Date) (d : Art102Duty) (n : Date) :
    art102InDefault e d true n = false := by
  simp [art102InDefault]

end Law.Acts.Lei_58_2005.P002
