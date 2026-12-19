import Law.Common
import Law.Prazos.Counting

/-!
# Lei 53/2014 (regime jurídico da recuperação financeira municipal, Fundo de Apoio Municipal), arts. 8-55

## Articles formalized
* Organs of the FAM: art. 8 (direção executiva: composition, mandates, casting vote, signatures, substitution,
  CReSAP evaluation term, members indicated by each side), art. 10 (comissão de acompanhamento: seats, the 10 % seat
  threshold, proportional votes, joint State vote, State loans counted for votes), art. 11 (competences, simple and
  three-quarter majorities, casting vote), art. 12 (fiscal único: eligibility, 3-year mandate renewable once, holdover).
* Capital: art. 17 n.ºs 1, 2, 4 (650 M€, 50/50 split, DGAL communication term), art. 19 (seven-year paying-in in two
  annual instalments from 2015, State bridge loans at the Republic's cost + 0,15 %, priority use of paid capital, the
  2018-2021 reductions), art. 21 (conditions and floor of a capital reduction, pro-rata redemption, set-off of debts),
  art. 22 (revenue and expense heads, AT delivery term).
* Procedure: arts. 24, 25 (mandatory and optional access terms), art. 28 (decision, notification and reformulation
  terms), art. 29 (quarterly reporting, certified quarters, report and May deadlines), art. 31 (prior opinion on the
  budget), art. 33 (when the PAM may be revised), art. 35 (mandatory tax measures, two-year phasing of the IMI rate,
  allocation of unplanned disposal revenue), art. 38 (creditor answer and negotiation terms), art. 40 (exclusion of
  creditors under 5 000 €), arts. 46, 47 (loan use and amortisation limits, disbursements), arts. 49, 50 (declaration of
  non-compliance, grave illegalities, retentions, monthly coima, late interest), art. 52 (suspension regime for
  municipalities already in recovery), art. 54 (installation terms), art. 55 (transitional urgent support).

## Modelling choices and readings
* Lei 53/2014 says nothing about how its "dias" are counted. Terms in days are read as continuous on day numbers
  (`Date.toDays`): start day excluded, a term of `n` days from `s` ends at `s + n` inclusive. The only "dias úteis"
  terms (art. 28 n.º 3, art. 55 n.º 6) use `Law.Prazos.addC` over a calendar `Cal` (weekdays minus holidays). Terms in
  months and years use `Law.Prazos.addMonths`.
* Money in cents, rates in milli-percent (`Law.Common`). Values outside the text (the Republic's borrowing cost, the
  legal interest rate, the maximum IRS / derrama / IMI rates of Lei 73/2013 and the CIMI, the total municipal debt) are
  parameters.
* Art. 10 n.º 1 d) measures the seat threshold on units *realizadas*, while n.º 2 gives votes in proportion to units
  *subscritas*; both are modelled as given. Art. 10 n.º 5 adds "os montantes a que se refere o n.º 3 do artigo 19.º"
  (the State loans, which n.º 3 refers to as "os empréstimos referidos no número anterior") to the voting weight; since
  those loans are granted by the State, they are added to the State's votes. Read as such, the State has an absolute
  majority whenever any loan is outstanding (`state_majority_iff_loans`) and passes a capital increase alone exactly when
  the loans reach the capital (`state_alone_qualified_iff`). This follows from the text; not a finding.
* Art. 11 n.º 3 "maioria dos votos dos seus membros" is read as more than half of all votes of the members (not only
  of those present); "empate" is exactly half; n.º 4 "maioria de três quartos" is at least three quarters.
* Art. 8 n.º 7 "integra um membro indicado" is read as exactly one member indicated by each side; the third member is
  designated by the comissão without such an indication. Art. 8 n.º 6: the CReSAP evaluation is required but not
  binding; the text does not say what happens if the CReSAP misses its 15 days.
* Art. 17 n.º 3: the per-municipality formula is "(ver documento original)" in the DB, so the individual contribution
  is a parameter; n.ºs 1, 2, 4 carry real rules and are formalized.
* Art. 19 n.º 5: reductions are applied to the 2017 annual instalment, taken as input. Over 2015-2021 only 4,5 annual
  instalments of 7 are paid (`total_paid_4_5_of_7`); the text itself says the capital is "ajustado em conformidade", so
  this is not a finding. The split of each annual amount between June and December is not stated: not modelled.
* Art. 21 n.º 3 "deduzido dos montantes em dívida": the redemption paid is the share minus the debt, never negative.
* Art. 35 n.º 2 "aumento superior a 50 % da taxa em vigor": the new rate exceeds 150 % of the current rate.
* Art. 40: the 5 000 € threshold is compared with the sum of all credits of the same creditor (n.º 3); the direção
  executiva may set another threshold (n.º 2); a creditor that asks to negotiate is never excluded (n.º 4).
* Art. 55: the request window closed on 30 November 2014; the article is still formalized (support cap, purposes,
  DGAL term, repayment trigger) because its later effects (12 months, 10 half-yearly instalments) are rules. The text
  does not say when the first instalment falls; it is read as six months after the 12-month mark (`dgtfInstalmentDue`).
* Art. 28 n.º 5 gives no consequence for a second refusal; the text is silent and it is not modelled.

## Findings
None.

## Left out
Art. 11 n.ºs 1, 2 a)-e) (competences without a decidable condition, beyond identifying which need the qualified
majority), art. 12 n.º 1, art. 17 n.º 3 formula (data gap), art. 22 n.º 2 (expense heads, kept only as a list),
art. 24 n.º 3, art. 29 n.ºs 3, 7-9, art. 31 n.º 1 (content of the opinion), art. 35 n.º 1 d)-n) (qualitative measures),
art. 38 n.ºs 1-2, 5, art. 46 n.º 4, art. 49 n.ºs 2, 4, art. 50 n.ºs 5-8 (retentions under Lei 73/2013, not read here),
art. 54 n.º 4, art. 55 n.ºs 5, 7-9, 11.
-/

namespace Law.Acts.Lei_53_2014.P007

open Law
open Law.Prazos (Cal addC addMonths)

/-! ## Helpers -/

/-- Day `t` lies within the term of `n` days that starts after day `s` (last day `s + n`). -/
def inTerm (s t n : Nat) : Bool := decide (s ≤ t ∧ t ≤ s + n)

/-- Last day of a term of `n` days starting after date `s`. -/
def termEnd (s : Date) (n : Nat) : Nat := s.toDays + n

/-! ## Art. 8: direção executiva -/

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 1 (vigor 2020-04-01). Board of one president and two vogais. -/
def boardComposed (presidents vogais : Nat) : Bool := presidents == 1 && vogais == 2

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 1 (vigor 2020-04-01). Mandate of five years. -/
def boardMandateYears : Nat := 5

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 1 (vigor 2020-04-01). "renovável uma única vez": the `k`-th consecutive
mandate of the same person is allowed only for `k ∈ {1, 2}`. -/
def boardMandateAllowed (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 2)

/-- Members of the direção executiva. -/
inductive Member where
  | president
  | vogal (i : Fin 2)
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 2 (vigor 2020-04-01). Board vote: more yes than no, or a tie broken by
the president's casting vote. -/
def boardPasses (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentYes)

/-- Source: Lei 53/2014 [corpo] art. 8 n.ºs 3-4 (vigor 2020-04-01). The board is bound by the signature of the
(acting) president and of one vogal. When the president is absent or impeded, the vogal he designated acts as
president, so the signature of the other vogal is needed too. -/
def boardBound (presidentImpeded : Bool) (designated : Fin 2) (signers : List Member) : Bool :=
  if presidentImpeded then
    signers.contains (.vogal designated) && signers.any (fun m => m != .president && m != .vogal designated)
  else
    signers.contains .president && signers.any (fun m => m != .president)

/-- With the president impeded, both vogais must sign. -/
theorem impeded_needs_both_vogais (d : Fin 2) (signers : List Member)
    (h : boardBound true d signers = true) :
    signers.contains (.vogal 0) = true ∧ signers.contains (.vogal 1) = true := by
  simp only [boardBound, if_true, Bool.and_eq_true, List.any_eq_true] at h
  obtain ⟨h1, m, hm, hne⟩ := h
  simp only [bne_iff_ne, ne_eq] at hne
  have hmo : m = .vogal (if d = 0 then 1 else 0) := by
    match m, d, hne with
    | .president, _, ⟨h, _⟩ => exact absurd rfl h
    | .vogal ⟨0, _⟩, ⟨0, _⟩, ⟨_, h⟩ => exact absurd rfl h
    | .vogal ⟨0, _⟩, ⟨1, _⟩, _ => rfl
    | .vogal ⟨1, _⟩, ⟨0, _⟩, _ => rfl
    | .vogal ⟨1, _⟩, ⟨1, _⟩, ⟨_, h⟩ => exact absurd rfl h
  subst hmo
  have hc : signers.contains (.vogal (if d = 0 then 1 else 0)) = true := by
    simpa [List.contains_iff_mem] using hm
  match d with
  | ⟨0, _⟩ => exact ⟨h1, by simpa using hc⟩
  | ⟨1, _⟩ => exact ⟨by simpa using hc, h1⟩

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 6 (vigor 2020-04-01). The CReSAP evaluation is due within 15 days of
receipt of the proposal. -/
def cresapOnTime (receipt evaluation : Date) : Bool := inTerm receipt.toDays evaluation.toDays 15

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 6 (vigor 2020-04-01). Designation must be preceded by the evaluation,
which is not binding: its result does not matter. -/
def designationMayProceed (evaluated : Bool) (_favourable : Bool) : Bool := evaluated

theorem evaluation_not_binding (e : Bool) : designationMayProceed e true = designationMayProceed e false := rfl

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 7 (vigor 2020-04-01). One member indicated by the Government
representatives and one by the municipal representatives (the third by neither). -/
def indicationsOk (byGovernment byMunicipalities : Nat) : Bool := byGovernment == 1 && byMunicipalities == 1

/-! ## Art. 10: comissão de acompanhamento -/

/-- Source: Lei 53/2014 [corpo] art. 10 n.º 1 d) (vigor 1900-01-01). A municipality or voluntary group of
municipalities gets its own seat when its paid-up units are at least 10 % of the FAM capital. -/
def ownSeat (paidUp capital : Cents) : Bool := decide (paidUp * 100 ≥ capital * 10)

/-- Source: Lei 53/2014 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Municipalities without their own seat are
represented by the ANMP. -/
def representedByANMP (paidUp capital : Cents) : Bool := !ownSeat paidUp capital

/-- Source: Lei 53/2014 [corpo] art. 10 n.ºs 2, 4, 5 (vigor 1900-01-01). Voting weight of a holder: its subscribed
units; for the State (whose vote the two Government representatives cast jointly), plus the outstanding loans of
art. 19 n.ºs 2-3. -/
def votingWeight (subscribed : Cents) (isState : Bool) (stateLoans : Cents) : Int :=
  subscribed + if isState then stateLoans else 0

private theorem sum_lb (cap : Int) : ∀ l : List Int, (∀ x ∈ l, x * 100 ≥ cap * 10) →
    (l.length : Int) * cap ≤ 10 * l.sum
  | [], _ => by simp
  | x :: xs, h => by
    have hx := h x (by simp)
    have ih := sum_lb cap xs (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, List.sum_cons]
    push_cast
    rw [Int.add_mul]
    omega

/-- Since the municipalities together hold half the capital (art. 17 n.º 2), at most five municipalities or groups
can have their own seat under art. 10 n.º 1 d). -/
theorem at_most_five_own_seats (cap : Int) (hcap : 0 < cap) (l : List Int)
    (hseat : ∀ x ∈ l, x * 100 ≥ cap * 10) (hhalf : 2 * l.sum ≤ cap) : l.length ≤ 5 := by
  have h := sum_lb cap l hseat
  apply Classical.byContradiction
  intro hn
  have h6 : (6 : Int) ≤ l.length := by omega
  have : 6 * cap ≤ (l.length : Int) * cap := Int.mul_le_mul_of_nonneg_right h6 (by omega)
  omega

/-! ## Art. 11: deliberations of the comissão de acompanhamento -/

/-- Competences of art. 11 n.º 2. -/
inductive Competence where
  | designateBoard | designateAuditor | internalRules | investmentPolicy | budgetAndAccounts | capitalIncrease
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 11 n.ºs 2 f), 4 (vigor 1900-01-01). Only the approval of capital increases
needs the three-quarter majority. -/
def needsQualified : Competence → Bool
  | .capitalIncrease => true
  | _ => false

/-- Source: Lei 53/2014 [corpo] art. 11 n.ºs 3-4 (vigor 1900-01-01). Outcome of a vote with `yes` votes out of the
`total` votes of all members: qualified deliberations need three quarters; others more than half, a tie (exactly
half) being broken by the chair's casting vote. -/
def committeePasses (c : Competence) (yes total : Int) (chairYes : Bool) : Bool :=
  if needsQualified c then decide (4 * yes ≥ 3 * total)
  else decide (2 * yes > total) || (decide (2 * yes = total) && chairYes)

/-- With capital `C` split 50/50 (art. 17 n.º 2) and outstanding State loans `L ≥ 0`, the State's votes exceed half
of all votes exactly when some loan is outstanding. -/
theorem state_majority_iff_loans (C L : Int) (hL : 0 ≤ L) :
    2 * votingWeight C true L > 2 * C + L ↔ 0 < L := by
  simp [votingWeight]; omega

/-- The State passes a capital increase alone (art. 11 n.º 4) exactly when its loans reach the capital `2C`. -/
theorem state_alone_qualified_iff (C L : Int) :
    4 * votingWeight C true L ≥ 3 * (2 * C + L) ↔ L ≥ 2 * C := by
  simp [votingWeight]; omega

/-- The municipalities together (half of the capital) can never pass a capital increase on their own. -/
theorem municipalities_cannot_increase_alone (C L : Int) (hC : 0 < C) (hL : 0 ≤ L) (b : Bool) :
    committeePasses .capitalIncrease C (2 * C + L) b = false := by
  simp [committeePasses, needsQualified]; omega

/-! ## Art. 12: fiscal único -/

/-- Source: Lei 53/2014 [corpo] art. 12 n.ºs 2-3 (vigor 1900-01-01). The fiscal único is a ROC or SROC on the list
of the Ordem and the CNSA; its `k`-th consecutive 3-year mandate is allowed only for `k ∈ {1, 2}`. -/
def auditorMandateAllowed (registeredROC : Bool) (k : Nat) : Bool := registeredROC && decide (1 ≤ k ∧ k ≤ 2)

/-- Source: Lei 53/2014 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Mandate of three years. -/
def auditorMandateYears : Nat := 3

/-- Source: Lei 53/2014 [corpo] art. 12 n.º 4 (vigor 1900-01-01). After the mandate ends the fiscal único stays in
office until actually replaced. -/
def auditorInOffice (mandateEnd today : Nat) (replaced : Bool) : Bool := decide (today ≤ mandateEnd) || !replaced

/-! ## Art. 17: capital -/

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Capital of the FAM: 650 000 000 €. -/
def capital : Cents := 65000000000

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The State subscribes 50 %, the municipalities
together 50 %. -/
def stateShare : Cents := capital * 50 / 100
/-- Source: Lei 53/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Municipal half of the capital. -/
def municipalShare : Cents := capital - stateShare

theorem shares_equal : stateShare = municipalShare ∧ stateShare = 32500000000 := by decide

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 4 (vigor 1900-01-01). DGAL communicates each contribution by the 30th day
after the law enters into force (date given as parameter). -/
def contributionCommunicatedOnTime (entryIntoForce comm : Date) : Bool :=
  inTerm entryIntoForce.toDays comm.toDays 30

/-! ## Art. 19: paying in the capital -/

/-- Source: Lei 53/2014 [corpo] art. 19 n.º 5 (vigor 2018-01-01). Reduction of the annual instalment relative to
2017: 25 % in 2018, 50 % in 2019, 75 % in 2020, 100 % in 2021. -/
def instalmentReduction (y : Nat) : Rate :=
  if y = 2018 then 25000 else if y = 2019 then 50000 else if y = 2020 then 75000
  else if y = 2021 then 100000 else 0

/-- Source: Lei 53/2014 [corpo] art. 19 n.ºs 1, 5 (vigor 2018-01-01). Annual amount due in year `y` (two
instalments, June and December, 2015 to 2021), in units of 10⁻⁵ cent, given the 2017 annual instalment `base`. -/
def annualDue (base : Cents) (y : Nat) : Int :=
  if 2015 ≤ y ∧ y ≤ 2021 then scaled base (100000 - instalmentReduction y) else 0

/-- Source: Lei 53/2014 [corpo] art. 19 n.º 1 (vigor 2018-01-01). Instalments fall in June and December. -/
def instalmentMonth (m : Nat) : Bool := m == 6 || m == 12

theorem nothing_due_2021 (base : Cents) : annualDue base 2021 = 0 := by
  simp (config := {decide := true}) [annualDue, scaled, instalmentReduction]

/-- Over 2015-2021 only 4,5 of the 7 annual instalments are paid. -/
theorem total_paid_4_5_of_7 (base : Cents) :
    ((List.range 7).map (fun i => annualDue base (2015 + i))).sum = base * 450000 := by
  simp only [annualDue, scaled, instalmentReduction, List.range, List.range.loop, List.map, List.sum_cons,
    List.sum_nil]
  simp only [show (2015 : Nat) + 6 = 2021 from rfl, show (2015 : Nat) + 5 = 2020 from rfl,
    show (2015 : Nat) + 4 = 2019 from rfl, show (2015 : Nat) + 3 = 2018 from rfl, show (2015 : Nat) + 2 = 2017 from rfl,
    show (2015 : Nat) + 1 = 2016 from rfl, show (2015 : Nat) + 0 = 2015 from rfl]
  simp (config := {decide := true}) only [if_true, if_false]
  omega

/-- Source: Lei 53/2014 [corpo] art. 19 n.º 3 (vigor 2018-01-01). Rate of the State bridge loans: the Republic's
borrowing cost for an equivalent term plus a spread of 0,15 %. -/
def bridgeLoanRate (republicCost : Rate) : Rate := republicCost + 150

/-- Source: Lei 53/2014 [corpo] art. 19 n.º 4 (vigor 2018-01-01). Paid-in capital goes first to repay the State
loans (principal and interest); returns `(to State, left for the FAM)`. -/
def allocatePaidCapital (paid owedToState : Cents) : Cents × Cents :=
  let s := max 0 (min paid owedToState)
  (s, paid - s)

/-! ## Art. 21: capital reduction -/

/-- Source: Lei 53/2014 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Floor of the capital, in units of 10⁻⁵ cent: the
larger of 5 % of total municipal debt and 20 % of the debt above the limits of art. 52 of Lei 73/2013. -/
def capitalFloor (municipalDebt excessDebt : Cents) : Int :=
  max (scaled municipalDebt 5000) (scaled excessDebt 20000)

/-- Source: Lei 53/2014 [corpo] art. 21 n.ºs 1, 4 (vigor 1900-01-01). A reduction may be proposed only if the State
loans are fully repaid, there is a treasury surplus not needed for assistance, and the capital after the reduction is
not below the floor. -/
def reductionAllowed (loansRepaid surplus : Bool) (capitalAfter municipalDebt excessDebt : Cents) : Bool :=
  loansRepaid && surplus && decide (capitalAfter * 100000 ≥ capitalFloor municipalDebt excessDebt)

/-- Source: Lei 53/2014 [corpo] art. 21 n.ºs 2-3 (vigor 1900-01-01). Redemption received by a participant: its share
`total × paid/allPaid` (rounded down), minus its debts to the FAM, never negative. -/
def redemptionPaid (total paid allPaid debt : Cents) : Int :=
  let share := if allPaid = 0 then 0 else total * paid / allPaid
  share - min share (max 0 debt)

theorem floor_covers_both (d e : Cents) :
    scaled d 5000 ≤ capitalFloor d e ∧ scaled e 20000 ≤ capitalFloor d e := by
  unfold capitalFloor; omega

/-! ## Art. 22: revenue and expenses -/

/-- Revenue heads of art. 22 n.º 1. -/
inductive Revenue where
  | contributions | investmentIncome | loanInterest | lateInterestAndFines | taxOnBoardPay | stateBudget | other
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 22 n.ºs 1 e), 3 (vigor 2015-07-17). The AT delivers the income tax collected on
the board's pay within 60 days of collection; other heads have no term in this article. -/
def revenueDeliveredOnTime : Revenue → Date → Date → Bool
  | .taxOnBoardPay, collected, delivered => inTerm collected.toDays delivered.toDays 60
  | _, _, _ => true

/-! ## Arts. 24, 25: access -/

/-- Source: Lei 53/2014 [corpo] art. 24 n.ºs 1-2 (vigor 1900-01-01). A municipality in the situation of art. 61
n.º 2 of Lei 73/2013 must ask for access within 90 days; otherwise the FAM notifies it, and it has 60 days from the
notification to present a PAM. Returns the last day to present the proposal. -/
def mandatoryAccessDeadline (verified : Date) (requested : Option Date) (notified : Date) : Option Nat :=
  match requested with
  | some r => if r.toDays ≤ termEnd verified 90 then none else some (termEnd notified 60)
  | none => some (termEnd notified 60)

/-- Source: Lei 53/2014 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The FAM notifies only after the 90 days expire
without a request. -/
def famMustNotify (verified today : Date) (requested : Bool) : Bool :=
  !requested && decide (today.toDays > termEnd verified 90)

/-- Option of art. 25 n.º 1. -/
inductive OptionalChoice where
  | fam
  | saneamento
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Answer to the FAM's notification within 30 days. -/
def choiceOnTime (notified answered : Date) : Bool := inTerm notified.toDays answered.toDays 30

/-- Source: Lei 53/2014 [corpo] art. 25 n.ºs 3-5 (vigor 1900-01-01). After choosing, the municipality has 90 days
to present the PAM (FAM) or to prove the saneamento loan (saneamento). If the proof is not delivered, the FAM must
notify it to present a PAM. -/
def optionalNextStep (c : OptionalChoice) (chosen : Date) (proofDelivered : Option Date) : String × Nat :=
  match c with
  | .fam => ("present PAM by", termEnd chosen 90)
  | .saneamento =>
    match proofDelivered with
    | some p => if p.toDays ≤ termEnd chosen 90 then ("saneamento proven", p.toDays)
                else ("FAM notifies for PAM", termEnd chosen 90 + 1)
    | none => ("FAM notifies for PAM", termEnd chosen 90 + 1)

/-! ## Art. 28: approval and refusal -/

/-- Source: Lei 53/2014 [corpo] art. 28 n.ºs 1-2, 5 (vigor 1900-01-01). Last day for the decision on a PAM proposal,
a request for suspension or a reformulated proposal: 45 days, plus the days the term was suspended to remedy or
clarify the PAM. -/
def decisionDeadline (presented : Date) (suspendedDays : Nat) : Nat := termEnd presented (45 + suspendedDays)

/-- Source: Lei 53/2014 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Notification within five working days of the
decision (calendar `C`); a refusal must be expressly reasoned. -/
def notificationOk (C : Cal) (decision notified : Nat) (refused reasoned : Bool) : Bool :=
  decide (decision ≤ notified ∧ notified ≤ addC C.biz decision 5) && (!refused || reasoned)

/-- Source: Lei 53/2014 [corpo] art. 28 n.º 4 (vigor 1900-01-01). After a refusal, the reformulated proposal (with
the PRD, approved by the assembleia municipal) is sent within 45 days of the notification. -/
def reformulationOnTime (notified sent : Date) (assemblyApproved : Bool) : Bool :=
  assemblyApproved && inTerm notified.toDays sent.toDays 45

/-! ## Art. 29: reporting -/

/-- Source: Lei 53/2014 [corpo] art. 29 n.ºs 1-2 (vigor 1900-01-01). Quarterly information; that of the 2nd and 4th
quarters must carry the external auditor's certification. -/
def certificationRequired (quarter : Nat) : Bool := quarter == 2 || quarter == 4

/-- Source: Lei 53/2014 [corpo] art. 29 n.º 5 (vigor 1900-01-01). The management report goes to the FAM within 15
days of its approval. -/
def reportSentOnTime (approved sent : Date) : Bool := inTerm approved.toDays sent.toDays 15

/-- Source: Lei 53/2014 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Under suspension, information on year `y` is due by
the end of May of year `y + 1`. -/
def suspensionInfoOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y + 1, 5, 31⟩)

/-! ## Art. 31: prior opinion on the budget -/

/-- Source: Lei 53/2014 [corpo] art. 31 n.ºs 2-4 (vigor 1900-01-01). The budget can go to the assembleia municipal
only with the FAM opinion, which is issued within 30 days of presentation (`issuedOnTime` checks this) and made
available to the members at least seven days before the session. -/
def budgetMayBeVoted (opinion : Option Date) (madeAvailable session : Date) : Bool :=
  match opinion with
  | none => false
  | some o => decide (o.toDays ≤ madeAvailable.toDays ∧ madeAvailable.toDays + 7 ≤ session.toDays)

/-- Source: Lei 53/2014 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Opinion within 30 days of presentation. -/
def opinionOnTime (presented issued : Date) : Bool := inTerm presented.toDays issued.toDays 30

/-- If the FAM uses its whole term, the session cannot be earlier than 37 days after the budget was presented. -/
theorem session_after_37_days (p o a s : Date) (hlate : o.toDays = p.toDays + 30)
    (h : budgetMayBeVoted (some o) a s = true) : p.toDays + 37 ≤ s.toDays := by
  simp only [budgetMayBeVoted, decide_eq_true_eq] at h
  generalize p.toDays = P at *
  generalize o.toDays = O at *
  generalize a.toDays = A at *
  generalize s.toDays = S at *
  omega

/-! ## Art. 33: revision of the PAM -/

/-- Source: Lei 53/2014 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Revision only two years after the PAM was
concluded or, exceptionally, after relevant positive or negative deviations, or after failure of quarterly targets
(art. 47 n.º 4). -/
def revisionAllowed (concluded today : Date) (relevantDeviation quarterlyTargetsMissed : Bool) : Bool :=
  decide (addMonths concluded 24 ≤ today) || relevantDeviation || quarterlyTargetsMissed

/-! ## Art. 35: budget measures -/

/-- Source: Lei 53/2014 [corpo] art. 35 n.º 2 (vigor 1900-01-01). The move to the maximum IMI rate may be phased over
two years when it means an increase above 50 % of the rate in force when the PAM is presented. -/
def imiPhasingAllowed (current maximum : Rate) : Bool := decide (2 * (maximum - current) > current)

/-- Source: Lei 53/2014 [corpo] art. 35 n.ºs 1 a)-c), 2-3 (vigor 1900-01-01). Rates the PAM must set in its year
`k` (0-based): IRS participation and derrama at the maximum; IMI at the maximum, or, when phasing is allowed and
chosen, at most two years to reach it (the intermediate rate is the municipality's choice, at least the current one).
The measures are mandatory unless the exception of art. 36 applies. -/
def imiRateCompliant (current maximum chosen : Rate) (k : Nat) (phase art36Exception : Bool) : Bool :=
  art36Exception ||
  (if phase && imiPhasingAllowed current maximum && k == 0 then decide (current ≤ chosen ∧ chosen ≤ maximum)
   else chosen == maximum)

/-- Phasing is possible only when the current rate is below two thirds of the maximum. -/
theorem phasing_iff_below_two_thirds (c m : Rate) : imiPhasingAllowed c m = true ↔ 3 * c < 2 * m := by
  simp only [imiPhasingAllowed, decide_eq_true_eq]; unfold Rate at *; omega

/-- Source: Lei 53/2014 [corpo] art. 35 n.º 4 (vigor 1900-01-01). Revenue from disposals and restructurings of
n.º 1 g)-h) not foreseen in the PAM goes entirely to extraordinary debt reduction; returns the amount for it. -/
def extraordinaryDebtReduction (revenue : Cents) (foreseenInPAM : Bool) : Cents :=
  if foreseenInPAM then 0 else revenue

/-! ## Art. 38: negotiation with creditors -/

/-- Source: Lei 53/2014 [corpo] art. 38 n.ºs 3-4 (vigor 1900-01-01). From the publication on the municipal website,
creditors have 20 days to answer and the negotiation runs for 60 days. -/
def creditorAnswerOnTime (published answered : Date) : Bool := inTerm published.toDays answered.toDays 20
/-- Source: Lei 53/2014 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Negotiation within 60 days of publication. -/
def inNegotiation (published today : Date) : Bool := inTerm published.toDays today.toDays 60

theorem answer_within_negotiation (p a : Date) (h : creditorAnswerOnTime p a = true) :
    inNegotiation p a = true := by
  simp [creditorAnswerOnTime, inNegotiation, inTerm] at *; omega

/-! ## Art. 40: small creditors -/

/-- Source: Lei 53/2014 [corpo] art. 40 n.ºs 1-4 (vigor 1900-01-01). A creditor is excluded from the negotiation when
the sum of its credits is below 5 000 € (or the threshold set by the direção executiva at the municipality's request),
unless it asks to negotiate. -/
def excludedCreditor (credits : List Cents) (customThreshold : Option Cents) (askedToNegotiate : Bool) : Bool :=
  !askedToNegotiate && decide (credits.sum < customThreshold.getD 500000)

theorem asking_prevents_exclusion (cs : List Cents) (t : Option Cents) : excludedCreditor cs t true = false := by
  simp [excludedCreditor]

/-! ## Arts. 46, 47: loans and disbursements -/

/-- Source: Lei 53/2014 [corpo] art. 46 n.ºs 1-2 (vigor 2023-01-01). Last date of use of the loan: three years from
the contract, or up to seven years for payments from the court actions of art. 23 n.º 10 once the facts are proven
(e.g. final judgment). -/
def useDeadline (contract : Date) (courtActionPayment factsProven : Bool) : Date :=
  if courtActionPayment && factsProven then addMonths contract 84 else addMonths contract 36

/-- Source: Lei 53/2014 [corpo] art. 46 n.º 3 (vigor 2023-01-01). Amortisation must start within two years. -/
def amortisationStartOk (contract start : Date) : Bool := decide (start ≤ addMonths contract 24)

/-- Source: Lei 53/2014 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Initial disbursement within 15 days of the
notification of the Tribunal de Contas visa. -/
def initialDisbursementOnTime (visaNotified paid : Date) : Bool := inTerm visaNotified.toDays paid.toDays 15

/-- Source: Lei 53/2014 [corpo] art. 47 n.ºs 2-5 (vigor 1900-01-01). A later disbursement is due when the quarterly
targets are met (or, if missed, the corrective measures are favourably assessed), within 15 days of the approval. -/
def laterDisbursementDue (targetsMet correctiveApproved : Bool) (approved today : Date) : Bool :=
  (targetsMet || correctiveApproved) && inTerm approved.toDays today.toDays 15

/-! ## Arts. 49, 50: non-compliance and sanctions -/

/-- Source: Lei 53/2014 [corpo] art. 49 n.º 1 (vigor 1900-01-01). The declaration of non-compliance, after hearing
the municipality and the comissão, is notified within five days. -/
def declarationOk (heardMunicipality heardCommittee reasoned : Bool) (declared notified : Date) : Bool :=
  heardMunicipality && heardCommittee && reasoned && inTerm declared.toDays notified.toDays 5

/-- Source: Lei 53/2014 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Grave illegalities (for art. 9 i) of Lei 27/96):
failure to request access, late PAM or suspension request, declared non-compliance of the PAM. -/
def graveIllegality (noAccessRequest latePAMorSuspension declaredNonCompliance : Bool) : Bool :=
  noAccessRequest || latePAMorSuspension || declaredNonCompliance

/-- Source: Lei 53/2014 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Retentions for unpaid capital instalments are
capped by the instalments in arrears. -/
def capitalRetention (requested arrears : Cents) : Cents := max 0 (min requested arrears)

/-- Source: Lei 53/2014 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Monthly coima for a missing PAM or suspension
request: 1 % of the twelfth of current transfers, for every month until regularised (units of 10⁻⁵ cent). -/
def monthlyCoima (twelfthOfCurrentTransfers : Cents) : Int := scaled twelfthOfCurrentTransfers 1000

/-- Source: Lei 53/2014 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Accumulated coima after `months` months. -/
def accumulatedCoima (twelfth : Cents) (months : Nat) : Int := months * monthlyCoima twelfth

/-- Source: Lei 53/2014 [corpo] art. 50 n.º 4 (vigor 1900-01-01). Late interest at the legal annual rate from the
date of default to payment, returned as `amount × rate × days` (divide by 365 × 100000 for cents). -/
def lateInterestX365 (amount : Cents) (legalRate : Rate) (default paid : Date) : Int :=
  amount * legalRate * ((paid.toDays : Int) - default.toDays)

theorem retention_capped (r a : Cents) (ha : 0 ≤ a) : capitalRetention r a ≤ a := by
  unfold capitalRetention; unfold Cents at *; omega

/-! ## Art. 52: suspension for municipalities already in recovery -/

/-- Source: Lei 53/2014 [corpo] art. 52 n.ºs 1-2 (vigor 2015-07-17). The suspension request is due within 30 days of
the situation of art. 61 n.º 2 of Lei 73/2013, by an eligible municipality (prior plan or PAEL); the FAM decides
within 45 days. -/
def suspensionRequestOk (eligible : Bool) (verified requested : Date) : Bool :=
  eligible && inTerm verified.toDays requested.toDays 30
/-- Source: Lei 53/2014 [corpo] art. 52 n.º 2 (vigor 2015-07-17). FAM decision within 45 days. -/
def suspensionDecisionDeadline (requested : Date) : Nat := termEnd requested 45

/-- Source: Lei 53/2014 [corpo] art. 52 n.ºs 4-5 (vigor 2015-07-17). The FAM may end the suspension on repeated
non-compliance or growth of municipal debt; after refusal or cessation the PAM is due within 90 days. -/
def mayEndSuspension (repeatedNonCompliance debtIncrease : Bool) : Bool := repeatedNonCompliance || debtIncrease
/-- Source: Lei 53/2014 [corpo] art. 52 n.º 5 (vigor 2015-07-17). PAM due 90 days after refusal or cessation. -/
def pamAfterSuspensionDeadline (refusedOrEnded : Date) : Nat := termEnd refusedOrEnded 90

/-- Source: Lei 53/2014 [corpo] art. 52 n.º 3 (vigor 2015-07-17). Yearly information on the prior plans by the end
of May of the following year. -/
def priorPlanInfoOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y + 1, 5, 31⟩)

/-! ## Art. 54: installation -/

/-- Source: Lei 53/2014 [corpo] art. 54 n.ºs 1-3 (vigor 1900-01-01). Representatives indicated within 15 days of entry
into force; after that term the first meeting is convened with at least seven days' notice; the State endows the FAM
within 45 days. -/
def firstMeetingOk (entry convened meeting : Date) : Bool :=
  decide (convened.toDays > termEnd entry 15 ∧ convened.toDays + 7 ≤ meeting.toDays)
/-- Source: Lei 53/2014 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Representatives indicated within 15 days. -/
def representativesOnTime (entry indicated : Date) : Bool := inTerm entry.toDays indicated.toDays 15
/-- Source: Lei 53/2014 [corpo] art. 54 n.º 3 (vigor 1900-01-01). State endows the FAM within 45 days. -/
def endowmentOnTime (entry endowed : Date) : Bool := inTerm entry.toDays endowed.toDays 45

theorem first_meeting_not_before_day_23 (e c m : Date) (h : firstMeetingOk e c m = true) :
    e.toDays + 23 ≤ m.toDays := by
  simp only [firstMeetingOk, termEnd, decide_eq_true_eq] at h
  generalize e.toDays = E at *
  generalize c.toDays = C at *
  generalize m.toDays = M at *
  omega

/-! ## Art. 55: transitional urgent support -/

/-- Source: Lei 53/2014 [corpo] art. 55 n.ºs 1, 12 (vigor 1900-01-01). Request window: a municipality in rupture
(art. 61 n.º 2 of Lei 73/2013) unable to pay on time may apply up to 30 November 2014. -/
def urgentSupportEligible (inRupture unableToPay : Bool) (requested : Date) : Bool :=
  inRupture && unableToPay && decide (requested ≤ ⟨2014, 11, 30⟩)

/-- Source: Lei 53/2014 [corpo] art. 55 n.ºs 2-4 (vigor 1900-01-01). Support cap: sum over at most eight months of
the expenses on salaries, essential services and debt service not covered by the expected revenue. -/
def urgentSupportCap (monthlyGap : List (Cents × Cents)) : Int :=
  ((monthlyGap.take 8).map (fun (e, r) => max 0 (e - r))).sum

/-- Source: Lei 53/2014 [corpo] art. 55 n.º 6 (vigor 1900-01-01). DGAL verifies within 10 working days. -/
def dgalVerificationOnTime (C : Cal) (received verified : Nat) : Bool :=
  decide (received ≤ verified ∧ verified ≤ addC C.biz received 10)

/-- Source: Lei 53/2014 [corpo] art. 55 n.ºs 9-10 (vigor 1900-01-01). If no PAM is approved within 12 months of the
grant, the municipality repays the DGTF in 10 half-yearly instalments; returns the due date of instalment `i`
(1-based) counted from the end of the 12 months. If assistance under chapter IV is granted, the credit passes to the
FAM and no repayment to the DGTF is due. -/
def dgtfInstalmentDue (granted : Date) (pamApprovedWithin12Months : Bool) (i : Nat) : Option Date :=
  if pamApprovedWithin12Months || i = 0 || i > 10 then none
  else some (addMonths granted (12 + 6 * i))

/-- The last instalment falls 72 months (six years) after the grant. -/
theorem last_instalment (g : Date) : dgtfInstalmentDue g false 10 = some (addMonths g 72) := by
  simp [dgtfInstalmentDue]

end Law.Acts.Lei_53_2014.P007
