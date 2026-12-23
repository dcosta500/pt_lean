import Law.Common
import Law.Prazos.Counting

/-!
# Lei da Água (Lei 58/2005), batch 002: authorisations, licences, concessions, ending and transfer of use titles,
# water information, sanctions frame and transitional deadlines

## Articles formalized (source: `Lei 58/2005 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 66 (n.ºs 1, 2), 67 (n.ºs 2, 3, 4), 68 (n.ºs 3-6, 8), 69 (n.ºs 1-7), 72 (n.ºs 1-9), 85 (n.º 2 and 4),
87 (n.º 6), 97 (n.ºs 3-5), 99, 102 (n.ºs 1-3).

## Modelling choices and readings
* Periods in months use `Law.Prazos.addMonths` (same day of the month, or the last day). The two
  months of art. 66 n.º 1 and the six of art. 72 n.º 9 are not «mais de seis meses» (CPA art. 87
  d)), so to the letter weekends and holidays would suspend them; the CPA does not say how in a
  period of months, and `addMonths` gives the earliest end.
* Periods in days: the articles only say «dias». The 20 days of art. 72 n.º 6 are for an
  administrative decision, so CPA art. 87 c) applies (`Law.Prazos.cpaEnd`): Saturdays, Sundays and
  holidays do not count. The 30 days of art. 68 n.º 5, for requests in an administrative procedure,
  count the same way. The 10 days of art. 72 n.º 1 are a notice before a private act, with no
  procedure running: they are read as consecutive (CC arts. 279 and 296), and
  `privateTransferOkWorkingDays` is the other reading.
* Periods counted from an event are checked at both ends: a decision dated before the request, a
  lapse declared before the transfer or a copy sent before the publication does not count (arts. 66
  n.º 1, 72 n.ºs 6 and 9, 87 n.º 6).
* Art. 66 n.º 1: "no prazo de dois meses" is read as: a decision communicated on or before the day
  two months after the request blocks tacit approval; tacit approval exists from the day after. A
  refusal ground ("pressupostos que impusesse o indeferimento") is a `Bool` input.
* Art. 67 n.º 2: "prazo máximo de 10 anos" is the end date not later than the issue date plus 120 months.
* Art. 68 n.º 5: the 30-day period "contados a partir da afixação dos editais e da publicação" is a
  parameter (the number of working days the call actually stayed open, counted from the later of the
  two acts); direct choice needs at least 30 days and no other request in that period.
* Art. 68 n.º 6: the 75 years run between dates, from the start of the concession to the end of its
  term. The text does not say from when they count, so the start is an input. DL 226-A/2007
  [decreto] art. 25 n.º 3 (vigor 2010-07-03) says it when there are infrastructures to build or
  research for groundwater abstraction: «considerando-se, para os efeitos do disposto no número
  anterior, a data de início de exploração como data de início do prazo de concessão». The number
  before, n.º 2, sets the maximum of 75 years.
* Art. 69 n.º 2 b): "salvo se a administração optar pela reversão" is read as qualifying both limbs (removal and
  demolition). Art. 69 n.º 1: the title is extinct from the day after its end date.
* Art. 69 n.º 4 c)/d): the period of non-use (one year) and of non-payment (six months) is measured from a start date
  given as input; the ground exists once the full period has elapsed.
* Art. 69 n.º 7: "método das quotas constantes" gives the non-amortised part as investment × (planned - elapsed) / planned;
  the text does not say how to round, so integer division (rounding down, in the debtor's favour) is used and the bound
  theorems hold for it.
* Art. 72 n.º 1: "desde que se mantenham os requisitos" is read as a condition of the title being
  transferable by mere communication; a transfer without timely communication, or without the
  requirements, violates n.º 1 (n.º 8). Art. 72 n.º 8 sanctions only violations of n.ºs 1, 2 and 5.
  It annuls the act of «transmissão ou oneração», but n.ºs 1, 2 and 5 only speak of the transfer:
  read as asking the same communication or authorisation of the act that encumbers the title.
* Art. 72 n.º 6: a decision counts from the day it is notified. Until then the request is pending,
  or tacitly approved if the 20 days are over, even if the requirements of n.º 3 are not met
  (`tacit_grant_ignores_requirements`). To the letter the decision must be notified within the 20
  days. CPA art. 130 n.º 2, of the same date, looks at the dispatch of the notice, «até ao primeiro
  dia útil seguinte ao termo do prazo da decisão»: `authorizationOutcomeCpa130` is that reading. It
  may also reach art. 66 n.º 1, where the text asks that the decision be communicated within the
  period, and only the letter is modelled. The suspension of CPA art. 130 n.º 3 is not modelled.
* Art. 85 n.º 2: "até três anos antes do início do período" is `addMonths publication 12k ≤ start`.
* Art. 97: coimas are in cents; n.º 4 ("sempre que possível") and n.º 5 ("sempre") are encoded as stated.
* Arts. 99 and 102: the act came into force on 2005-12-30 (`entryIntoForce`), the day after its
  publication on 2005-12-29 (art. 107). "Até" a year (2006, 2009, 2010, 2012, 2015) is read as up to
  and including 31 December of that year. The art. 99 items apply only to matters "ainda por
  executar": today every deadline has passed (`art99_all_passed_after_2015`).
* Art. 99 a), b) and d) refer to alíneas of art. 9 n.º 6, revoked on 2012-06-23. The deadlines are
  kept as the text has them.

## Findings
* `art69_6_cites_number_without_cases`: art. 69 n.º 6 allows a revocation «fora dos casos previstos
  no número anterior», but n.º 5 has no cases of revocation: it deals with the end of the use after
  one. The evident reading is n.º 4 («Constituem causas de revogação»), used in
  `revocableOutsideN4`.
* `art99_c_cites_approval`: art. 99 c) sets the deadline of «a revisão do Plano Nacional da Água
  prevista no n.º 4 do artigo 28.º», but n.º 4 is on the approval of the plan («é aprovado por
  decreto-lei»). The evident reading is n.º 5, which has the review and the same deadline, «até
  final de 2010».

## Notes (not findings)
* Art. 97 n.º 5 requires a coima strictly above the unpaid fee, and n.º 3 caps it at 2 500 000
  euros; the two cannot both hold when the estimated fee is at least the cap
  (`coima_n5_n3_conflict`). That is a corner of the text: art. 97 n.º 4 and n.º 5 are not otherwise
  reconciled and no realistic fee reaches the cap.

## Left out
Art. 66 n.º 3, 67 n.ºs 1 and 5, 68 n.ºs 1, 2, 7, 9, 72 n.º 10 (rights conferred, delegation to regulation, content left to
the contract or to other acts); art. 85 n.ºs 1 and 3 (scope and duty to give access on request); art. 87 n.ºs 1-5
(competence and system content); art. 97 n.ºs 1, 2, 6; art. 102 n.º 3 list of articles to be regulated (reference only).
-/

namespace Law.Acts.Lei_58_2005.P002

open Law
open Law.Prazos (Cal cpaEnd addC next addMonths)

/-! ## Art. 66 — authorisations -/

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Last day on which a decision may be communicated:
two months after the request. -/
def authDeadline (request : Date) : Date := addMonths request 2

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 1 (vigor 1900-01-01). The authorisation is deemed
granted at `now` when no decision on the request was communicated within two months (`decision`: the
date one was communicated, if any) and no ground imposing refusal exists. -/
def tacitlyAuthorized (request : Date) (decision : Option Date) (refusalGround : Bool) (now : Date) : Bool :=
  decide (authDeadline request < now) &&
  (match decision with
   | none => true
   | some d => !(decide (request ≤ d) && decide (d ≤ authDeadline request))) &&
  !refusalGround

/-- Source: Lei 58/2005 [corpo] art. 66 n.º 2 (vigor 1900-01-01). A water-resources fee is due once the title has been
obtained and is being exercised. -/
def authorizationFeeDue (titleObtained exercised : Bool) : Bool := titleObtained && exercised

theorem tacit_no_refusal_ground (r : Date) (d : Option Date) (n : Date) :
    tacitlyAuthorized r d true n = false := by
  simp [tacitlyAuthorized]

theorem tacit_blocked_by_timely_decision (r d n : Date) (g : Bool) (h0 : r ≤ d)
    (h : d ≤ authDeadline r) : tacitlyAuthorized r (some d) g n = false := by
  simp [tacitlyAuthorized, h0, h]

/-- A decision of 2020 does not decide a request of 2024. -/
theorem earlier_decision_does_not_block :
    tacitlyAuthorized ⟨2024, 1, 10⟩ (some ⟨2020, 5, 4⟩) false ⟨2024, 3, 11⟩ = true := by decide

theorem tacit_persists (r : Date) (d : Option Date) (g : Bool) (n n' : Date) (h : n ≤ n')
    (ht : tacitlyAuthorized r d g n = true) : tacitlyAuthorized r d g n' = true := by
  simp only [tacitlyAuthorized, Bool.and_eq_true, decide_eq_true_eq] at ht ⊢
  exact ⟨⟨Nat.lt_of_lt_of_le ht.1.1 h, ht.1.2⟩, ht.2⟩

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

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 5 (vigor 1900-01-01). The administration may choose the
applicant directly when the call stayed open for at least 30 days (`openDays`, without Saturdays,
Sundays and holidays, CPA art. 87 c)) and no other request for the same purpose was received in it.
-/
def directChoiceAllowed (openDays : Nat) (otherRequestReceived : Bool) : Bool :=
  decide (30 ≤ openDays) && !otherRequestReceived

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 5 (vigor 1900-01-01). If another interested party files an identical request
during the period, the administration opens a competitive procedure among the interested parties (the first applicant
having preference when conditions are equal). -/
def mustOpenCompetition (otherRequestReceived : Bool) : Bool := otherRequestReceived

/-- Source: Lei 58/2005 [corpo] art. 68 n.º 6 (vigor 1900-01-01). The concession contract states all
rights and duties of the parties and its term (`none`: not stated), «que não é superior a 75 anos»
from the start of the concession. -/
def concessionContractOk (statesRightsAndDuties : Bool) (start : Date)
    (term : Option Date) : Bool :=
  statesRightsAndDuties &&
  (match term with
   | none => false
   | some t => decide (t ≤ addMonths start (75 * 12)))

/-- 75 years to the day are allowed; 75 years and six months are not. -/
theorem concession_term_boundary :
    concessionContractOk true ⟨2024, 1, 1⟩ (some ⟨2099, 1, 1⟩) = true ∧
    concessionContractOk true ⟨2024, 1, 1⟩ (some ⟨2099, 7, 1⟩) = false := by decide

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

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 4 c) (vigor 1900-01-01). Use did not begin within six
months of issue, or there has been no use for a year. On day `now`, a start of use after it has not
happened yet. -/
def notUsedGround (f : RevocationFacts) (now : Date) : Bool :=
  (match f.useStarted.filter fun s => decide (s ≤ now) with
   | none => decide (addMonths f.issue 6 < now)
   | some s => decide (addMonths f.issue 6 < s)) ||
  (match f.unusedSince with
   | none => false
   | some u => decide (addMonths u 12 ≤ now))

/-- Title of 1 January 2024 and use from 1 December: no ground on 1 February, before the six months
have passed; there is one on 2 July, and also after the late start. -/
example :
    let facts : RevocationFacts :=
      ⟨false, false, ⟨2024, 1, 1⟩, some ⟨2024, 12, 1⟩, none, none, false, false, false⟩
    notUsedGround facts ⟨2024, 2, 1⟩ = false ∧ notUsedGround facts ⟨2024, 7, 1⟩ = false ∧
    notUsedGround facts ⟨2024, 7, 2⟩ = true ∧ notUsedGround facts ⟨2024, 12, 2⟩ = true := by
  decide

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

/-- Whether number `n` of art. 69 lists cases of revocation: only n.º 4 does. -/
def art69ListsRevocationCases (n : Nat) : Bool := n = 4

/-- FINDING: art. 69 n.º 6 cites the cases «previstos no número anterior», and n.º 5 has none. They
are in n.º 4. -/
theorem art69_6_cites_number_without_cases :
    art69ListsRevocationCases 5 = false ∧ art69ListsRevocationCases 4 = true := by decide

/-- Source: Lei 58/2005 [corpo] art. 69 n.º 6 (vigor 1900-01-01). Outside the n.º 4 cases (the text
says «no número anterior») a title may be revoked for greater protection of water resources or
changed circumstances, when revision is not possible. -/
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

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 1 (vigor 2023-02-11). A title for private resources is
transferable by mere prior communication to the issuing authority at least 10 days before the
transfer, provided the requirements for its grant are maintained. Consecutive days. -/
def privateTransferOk (communicated : Option Date) (transferDate : Date)
    (requirementsKept : Bool) : Bool :=
  requirementsKept &&
  (match communicated with
   | none => false
   | some c => decide (c.toDays + 10 ≤ transferDate.toDays))

/-- The other reading of the 10 days of art. 72 n.º 1: without Saturdays, Sundays and holidays (CPA
art. 87 c)). -/
def privateTransferOkWorkingDays (C : Cal) (communicated : Option Date) (transferDate : Date)
    (requirementsKept : Bool) : Bool :=
  requirementsKept &&
  (match communicated with
   | none => false
   | some c => decide (addC C.biz c.toDays 10 ≤ transferDate.toDays))

/-- A communication in time under the working-day reading is in time under the other. -/
theorem working_days_notice_is_enough (C : Cal) (c : Option Date) (t : Date) (r : Bool)
    (h : privateTransferOkWorkingDays C c t r = true) : privateTransferOk c t r = true := by
  cases c with
  | none => simp [privateTransferOkWorkingDays] at h
  | some c =>
    simp only [privateTransferOkWorkingDays, privateTransferOk, Bool.and_eq_true,
      decide_eq_true_eq] at h ⊢
    exact ⟨h.1, Nat.le_trans (Law.Prazos.addC_ge C.biz c.toDays 10) h.2⟩

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 3 (vigor 2023-02-11). The authorisation is granted if it is shown that the
requirements for the grant of the title are maintained. -/
def authorizationGrantable (requirementsDemonstrated : Bool) : Bool := requirementsDemonstrated

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 4 (vigor 2023-02-11). The request must come with the identification of
transferor and transferee and the transferee's demonstration that it meets the conditions and requirements for the title. -/
def requestComplete (identifiesParties transfereeShowsRequirements : Bool) : Bool :=
  identifiesParties && transfereeShowsRequirements

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 6 (vigor 2023-02-11), DL 4/2015 [anexo] art. 87 c). Last
day (a day number) of the 20 days for the decision, «contados desde a data da apresentação do
pedido». -/
def authorizationEnd (C : Cal) (request : Date) : Nat := cpaEnd C false request.toDays 20

/-- Outcome at `now` of a request that may be decided (date, grant or refusal) until the day `last`:
`none` means still pending. A decision counts once its date has come. -/
def outcomeWithLastDay (last : Nat) (request : Date) (decision : Option (Date × Bool))
    (now : Date) : Option Bool :=
  let tacit := if last < now.toDays then some true else none
  match decision with
  | some (d, grant) =>
    if request.toDays ≤ d.toDays ∧ d.toDays ≤ last ∧ d.toDays ≤ now.toDays then some grant
    else tacit
  | none => tacit

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 6 (vigor 2023-02-11). Outcome of a request at `now`: the
decision notified within the 20 days, from its date; or tacit approval, «caso a decisão não seja
notificada aos requerentes findo esse prazo». -/
def authorizationOutcome (C : Cal) (request : Date) (decision : Option (Date × Bool))
    (now : Date) : Option Bool :=
  outcomeWithLastDay (authorizationEnd C request) request decision now

/-- Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11). The same with the general rule on
tacit approval: the notice (the date in `dispatched`) must be sent «até ao primeiro dia útil
seguinte ao termo do prazo da decisão». -/
def authorizationOutcomeCpa130 (C : Cal) (request : Date) (dispatched : Option (Date × Bool))
    (now : Date) : Option Bool :=
  outcomeWithLastDay (next C.biz (authorizationEnd C request)) request dispatched now

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 2, 3, 5 e 6 (vigor 2023-02-11). A transfer of a
public-domain title (or of controlling shares) complies when it was authorised, expressly or
tacitly, by the date of the transfer. -/
def publicTransferAuthorized (C : Cal) (request : Date) (decision : Option (Date × Bool))
    (transferDate : Date) : Bool :=
  authorizationOutcome C request decision transferDate == some true

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 8 (vigor 2023-02-11). The «ato de transmissão ou
oneração do título» is null when n.º 1, 2 or 5 is violated: no timely communication of the act
(private title), or no authorisation (public-domain title or controlling shares). -/
def transferNull (k : TransferKind) (privateOk publicOk : Bool) : Bool :=
  match k with
  | .privateResources => !privateOk
  | .publicDomain => !publicOk
  | .controllingShares => !publicOk

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 9 (vigor 2023-02-11). A natural person's title passes to
heirs and legatees; the authority may declare it lapsed «no prazo de seis meses após a transmissão»
if the conditions for the title no longer exist or the new holder does not give guarantees of
compliance. -/
def lapseDeclarationAllowed (transfer declaration : Date) (conditionsSubsist guaranteesGiven : Bool) : Bool :=
  decide (transfer ≤ declaration) && decide (declaration ≤ addMonths transfer 6) &&
    (!conditionsSubsist || !guaranteesGiven)

/-- Source: Lei 58/2005 [corpo] art. 72 n.º 7 (vigor 2023-02-11). Upon authorisation the decision is entered on the
title, which is sent to the new holder. -/
def mustEnterOnTitle (outcome : Option Bool) : Bool := outcome == some true

theorem tacit_grant_ignores_requirements (C : Cal) (request now : Date)
    (h : authorizationEnd C request < now.toDays) :
    authorizationOutcome C request none now = some true := by
  simp [authorizationOutcome, outcomeWithLastDay, h]

theorem late_refusal_is_ineffective (C : Cal) (request d : Date)
    (h : authorizationEnd C request < d.toDays) :
    authorizationOutcome C request (some (d, false)) d = some true := by
  have : ¬ d.toDays ≤ authorizationEnd C request := by omega
  simp [authorizationOutcome, outcomeWithLastDay, h, this]

theorem timely_refusal_stands (C : Cal) (request d now : Date) (h0 : request.toDays ≤ d.toDays)
    (h : d.toDays ≤ authorizationEnd C request) (hn : d.toDays ≤ now.toDays) :
    authorizationOutcome C request (some (d, false)) now = some false := by
  simp [authorizationOutcome, outcomeWithLastDay, h0, h, hn]

/-- Before the decision is notified, and within the 20 days, nothing authorises the transfer,
whatever the decision will be. -/
theorem no_transfer_before_decision (C : Cal) (request d t : Date) (grant : Bool)
    (hd : t.toDays < d.toDays) (ht : t.toDays ≤ authorizationEnd C request) :
    publicTransferAuthorized C request (some (d, grant)) t = false := by
  have h1 : ¬ d.toDays ≤ t.toDays := by omega
  have h2 : ¬ authorizationEnd C request < t.toDays := by omega
  simp [publicTransferAuthorized, authorizationOutcome, outcomeWithLastDay, h1, h2]

/-- A request of 1 March 2024: the 20 days end on 1 April (29 March is Good Friday), and an
authorisation of 2020 does not decide it. -/
theorem tacit_approval_example :
    authorizationOutcome Law.Prazos.pt ⟨2024, 3, 1⟩ none ⟨2024, 4, 1⟩ = none ∧
    authorizationOutcome Law.Prazos.pt ⟨2024, 3, 1⟩ none ⟨2024, 4, 2⟩ = some true ∧
    authorizationOutcome Law.Prazos.pt ⟨2024, 3, 1⟩ (some (⟨2020, 5, 4⟩, true)) ⟨2024, 3, 5⟩ =
      none := by decide +kernel

/-- The two rules on the notice differ: a refusal of the first working day after the 20 days is late
to the letter of art. 72 n.º 6, and in time under CPA art. 130 n.º 2. -/
theorem notice_readings_differ :
    authorizationOutcome Law.Prazos.pt ⟨2024, 3, 1⟩ (some (⟨2024, 4, 2⟩, false)) ⟨2024, 4, 3⟩ =
      some true ∧
    authorizationOutcomeCpa130 Law.Prazos.pt ⟨2024, 3, 1⟩ (some (⟨2024, 4, 2⟩, false))
      ⟨2024, 4, 3⟩ = some false := by decide +kernel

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

/-- Source: Lei 58/2005 [corpo] art. 87 n.º 6 (vigor 2012-06-23). Copies of the basin plans, their
updates, the interim reports, the analyses and monitoring programmes must be sent to the Commission
and any interested Member State «num prazo de três meses a contar da sua publicação». -/
def sentToCommissionOnTime (publication sent : Date) : Bool :=
  decide (publication ≤ sent) && decide (sent ≤ addMonths publication 3)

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

/-- Source: Lei 58/2005 [corpo] art. 107 (vigor 1900-01-01). «No dia seguinte ao da sua publicação»,
of 2005-12-29. -/
def entryIntoForce : Date := ⟨2005, 12, 30⟩

/-- Source: Lei 58/2005 [corpo] art. 99 a) a h) (vigor 1900-01-01). Last day for each matter: six
months after the entry into force (a, b), end of 2010 (c), 2006 (d), 2009 (e), 2010 (f), 2012 (g),
2015 (h). -/
def art99Deadline : Art99Item → Date
  | .drinkingWaterAndProtectedZones => addMonths entryIntoForce 6
  | .regionAnalysisAndEconomics => addMonths entryIntoForce 6
  | .revisePlanoNacional => ⟨2010, 12, 31⟩
  | .monitoringProgrammes => ⟨2006, 12, 31⟩
  | .basinPlans => ⟨2009, 12, 31⟩
  | .pricingPolicies => ⟨2010, 12, 31⟩
  | .measuresAndCombinedApproach => ⟨2012, 12, 31⟩
  | .environmentalObjectives => ⟨2015, 12, 31⟩

/-- Subjects of art. 28 n.ºs 4 and 5. -/
inductive Art28Subject
  | approval
  | review
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 28 n.º 4 e 5 (vigor 2012-06-23). N.º 4: the plan «é aprovado
por decreto-lei»; n.º 5: it «deve ser revisto periodicamente», first «até final de 2010». -/
def art28Subject : Nat → Option Art28Subject
  | 4 => some .approval
  | 5 => some .review
  | _ => none

/-- FINDING: art. 99 c) cites n.º 4 of art. 28 for the review of the Plano Nacional da Água, and n.º
4 is on its approval. The review is in n.º 5. -/
theorem art99_c_cites_approval :
    art28Subject 4 = some .approval ∧ art28Subject 5 = some .review := by decide

/-- Source: Lei 58/2005 [corpo] art. 99 (vigor 1900-01-01). A matter is overdue when it is still
unexecuted and its deadline has passed. -/
def art99Overdue (item : Art99Item) (executed : Bool) (now : Date) : Bool :=
  !executed && decide (art99Deadline item < now)

theorem art99_monitoring_before_plans :
    art99Deadline .monitoringProgrammes < art99Deadline .basinPlans := by decide

theorem art99_plans_before_measures :
    art99Deadline .basinPlans < art99Deadline .measuresAndCombinedApproach ∧
    art99Deadline .measuresAndCombinedApproach < art99Deadline .environmentalObjectives := by
  decide

theorem art99_executed_never_overdue (i : Art99Item) (n : Date) :
    art99Overdue i true n = false := by
  simp [art99Overdue]

/-- After 2015 no deadline of art. 99 is still running: what is unexecuted is overdue. -/
theorem art99_all_passed_after_2015 (i : Art99Item) (n : Date) (h : ⟨2015, 12, 31⟩ < n) :
    art99Overdue i false n = true := by
  have hi : art99Deadline i ≤ ⟨2015, 12, 31⟩ := by
    cases i <;> decide
  simp only [art99Overdue, Bool.not_false, Bool.true_and, decide_eq_true_eq]
  exact Nat.lt_of_le_of_lt hi h

/-! ## Art. 102 — complementary rules -/

inductive Art102Duty
  | complementaryNormsForDirectiveAnnexes   -- n.º 1
  | complementaryDecreesLaw                 -- n.º 2
  | regulationOfListedMatters               -- n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 102 n.º 1, 2 e 3 (vigor 1900-01-01). The Government's deadline, counted from the
entry into force of the act: one month (n.º 1), three months (n.º 2), one year (n.º 3). -/
def art102Deadline : Art102Duty → Date
  | .complementaryNormsForDirectiveAnnexes => addMonths entryIntoForce 1
  | .complementaryDecreesLaw => addMonths entryIntoForce 3
  | .regulationOfListedMatters => addMonths entryIntoForce 12

/-- Source: Lei 58/2005 [corpo] art. 102 n.º 1, 2 e 3 (vigor 1900-01-01). The Government is in default when the deadline has
passed without approval. -/
def art102InDefault (d : Art102Duty) (approved : Bool) (now : Date) : Bool :=
  !approved && decide (art102Deadline d < now)

theorem art102_approved_not_default (d : Art102Duty) (n : Date) :
    art102InDefault d true n = false := by
  simp [art102InDefault]

end Law.Acts.Lei_58_2005.P002
