import Law.Prazos.Auxiliares

/-!
# Lei 53/2014 (regime jurídico da recuperação financeira municipal, Fundo de Apoio Municipal), arts. 8-55

## Articles formalized
* Organs of the FAM: art. 8 (direção executiva: composition, mandates, casting vote, signatures, substitution,
  CReSAP evaluation term, members indicated by each side), art. 10 (comissão de acompanhamento: seats, the 10 % seat
  threshold, proportional votes, joint State vote, State loans counted for votes), art. 11 (competences, simple and
  three-quarter majorities, casting vote), art. 12 (fiscal único: eligibility, 3-year mandate renewable once, holdover).
* Capital: art. 17 n.ºs 1, 2, 4 (initial 650 M€, 50/50 split, DGAL communication term), art. 19
  (seven-year paying-in in two annual instalments from 2015, State bridge loans at the Republic's
  cost + 0,15 %, priority use of paid capital, the 2018-2021 reductions and the adjusted capital),
  art. 21 (conditions and floor of a capital reduction, pro-rata redemption, set-off of debts),
  art. 22 (revenue and expense heads, AT delivery term).
* Procedure: arts. 24, 25 (mandatory and optional access terms), art. 28 (decision, notification and
  reformulation terms), art. 29 (quarterly reporting, certified quarters, report and May deadlines),
  art. 31 (prior opinion on the budget), art. 33 (when the PAM may be revised), art. 35 (mandatory
  tax measures, two-year phasing of the IMI rate, allocation of unplanned disposal revenue), art. 38
  (creditor answer and negotiation terms), art. 40 (exclusion of creditors under 5 000 €), arts. 46,
  47 (loan use and amortisation limits, disbursements due and on time), arts. 49, 50
  (non-compliance, grave illegalities, retentions, monthly coima, late interest), art. 52
  (suspension regime for municipalities already in recovery), art. 54 (installation terms), art. 55
  (transitional urgent support, and the exclusion of art. 52 for those who received it).

## Modelling choices and readings
* Lei 53/2014 has no rule on counting. It says «dias úteis» only in art. 28 n.º 3 and art. 55 n.º 6
  (`fimDiasUteis`). The terms for acts of the procedure (art. 8 n.º 6, arts. 24, 25, art. 28
  n.ºs 1, 4, 5, art. 31 n.º 2, art. 49 n.º 1, art. 52 n.ºs 1, 2, 5) are also counted in working
  days, as periods of an administrative procedure of at most six months (CPA art. 87 c), f)). The
  other reading is consecutive days, because those articles do not say «úteis».
* The other terms in days (art. 17 n.º 4, art. 22 n.º 3, art. 29 n.º 5, art. 38 n.ºs 3-4, art. 47
  n.ºs 1, 3, art. 54 n.ºs 1-3) are consecutive days, and they and the fixed dates (art. 29 n.º 6,
  art. 52 n.º 3, art. 55 n.ºs 1, 10) pass from a Sunday or holiday to the next working day (CC
  arts. 279 e), 296). The other reading for the terms in days is working days (CPA art. 87).
* «15 dias» (art. 29 n.º 5, art. 47 n.ºs 1, 3, art. 54 n.ºs 1-2) are fifteen days. The other reading
  is two weeks, 14 days (CC art. 279 d)).
* Minimum notices (art. 31 n.º 3, art. 54 n.º 2), the limits on the loan (art. 46) and the two years
  of art. 33 n.º 2 do not pass. Terms in months and years use `addMonths`.
* The calendar is the national one (`Law.Prazos.calendario`). Regional and municipal holidays and
  tolerância de ponto are not in it.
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
* Art. 17 n.º 1 gives the initial capital, 650 M€ (`capitalInicial`). Art. 19 n.º 5 reduces the
  instalments of 2018-2021 and says the capital is «ajustado em conformidade». The reductions are
  applied to the 2017 annual amount, taken as input, and 2015 and 2016 are read as equal to it: 4,5
  annual amounts of 7 are paid (`total_paid_4_5_of_7`), with equal instalments about 417,86 M€
  (`capitalAjustado`), still half State and half municipalities. So the «capital social do FAM» of
  art. 10 n.º 1 d) is read as the adjusted one (the input of `ownSeat`); the other reading keeps the
  650 M€. The split of each annual amount between June and December is not stated: not modelled.
* Art. 21 n.º 3 "deduzido dos montantes em dívida": the redemption paid is the share minus the debt, never negative.
* Art. 35 n.º 2 "aumento superior a 50 % da taxa em vigor": the new rate exceeds 150 % of the current rate.
* Art. 35 n.º 3 «Salvo o disposto no artigo seguinte»: read as lifting the duty as to the rates
  where art. 36 applies. The other reading keeps the rates mandatory, and art. 36 only adds
  financial restructuring when they are not enough.
* Art. 40: the 5 000 € threshold is compared with the sum of all credits of the same creditor
  (n.º 3); the direção executiva may set another threshold (n.º 2); a creditor that asks to
  negotiate is never excluded (n.º 4).
* Art. 46 n.ºs 1, 3 and art. 25 n.º 3 do not say from when the term runs. The three and the two
  years are counted from the contract (the other reading: from the first disbursement), and the 90
  days from the choice (the other: from the end of the 30 days to choose).
* Art. 47 n.º 3: the 15 days are a term to pay, and the disbursement stays due after them. When the
  targets are missed, they are read to run from the favourable assessment of n.º 5.
* Art. 55: the request window closed on 30 November 2014, a Sunday, so on 1 December; the article
  is still formalized because its later effects (12 months, 10 half-yearly instalments) are rules.
* Art. 55 n.ºs 2, 4: the cap is the balance of the «período relevante», up to eight months. The
  other reading adds only the months whose expense is above the revenue.
* Art. 55 n.º 10 does not say when the first instalment falls: read as six months after the 12-month
  mark (`dgtfInstalmentDue`), the last at 72 months. The other reading puts the first at the
  12-month mark and the last at 66.
* Art. 28 n.º 5 gives no consequence for a second refusal; the text is silent and it is not modelled.

## Findings
None.

## Left out
Art. 8 n.º 5, art. 10 n.ºs 6-7, art. 11 n.ºs 1, 2 a)-e) (competences without a decidable condition,
beyond identifying which need the qualified majority), art. 12 n.º 1, art. 17 n.º 3 formula (data
gap), art. 22 n.º 2 (expense heads, kept only as a list), art. 24 n.º 3, art. 25 n.º 2, art. 29
n.ºs 3-4, 7-9, art. 31 n.º 1 (content of the opinion), art. 33 n.º 1, art. 35 n.º 1 d)-n)
(qualitative measures), art. 38 n.ºs 1-2, 5, art. 46 n.ºs 4-5, art. 49 n.ºs 2, 4, art. 50 n.ºs 3,
5-8 (retentions under Lei 73/2013, not read here), art. 52 n.º 6, art. 54 n.º 4, art. 55 n.ºs 5,
7-9, 11.
-/

namespace Law.Acts.Lei_53_2014.P007

open Law
open Law.Prazos (addMonths calendario passaFim fimDoPrazo fimDiasUteis roll ccOpen ccEnd
  ccEnd_mono roll_ge cpaEnd cpa_weekend_floor)

/-! ## Helpers -/

/-- The act is not before `inicio` and not after the last day `fim`. -/
def inTerm (inicio fim ato : Date) : Bool := decide (inicio ≤ ato ∧ ato ≤ fim)

/-- Day number of the last of 15 consecutive days after `inicio`, passed from a Sunday or holiday.
They are read as 15 days, and not as two weeks (CC art. 279 d)). -/
def diaFimQuinzeDias (inicio : Date) : Nat := roll (ccOpen calendario) (inicio.toDays + 15)

/-- `diaFimQuinzeDias` as a date. -/
def fimQuinzeDias (inicio : Date) : Date := Date.ofDays (diaFimQuinzeDias inicio)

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

/-- Source: Lei 53/2014 [corpo] art. 8 n.º 6 (vigor 2020-04-01). The CReSAP evaluation is due within
15 working days of receipt of the proposal. -/
def cresapOnTime (receipt evaluation : Date) : Bool :=
  inTerm receipt (fimDiasUteis receipt 15) evaluation

/-- From Monday, 2 March 2026, the fifteen working days end on 23 March. -/
example : [23, 24].map (fun d => cresapOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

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

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Initial capital of the FAM:
650 000 000 €, before the adjustment of art. 19 n.º 5 (`capitalAjustado`). -/
def capitalInicial : Cents := 65000000000

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The State contributes 50 % of the
initial capital and the municipalities together 50 %. -/
def stateShare : Cents := capitalInicial * 50 / 100
/-- Source: Lei 53/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Municipal half of the initial
capital. -/
def municipalShare : Cents := capitalInicial - stateShare

theorem shares_equal : stateShare = municipalShare ∧ stateShare = 32500000000 := by decide

/-- Source: Lei 53/2014 [corpo] art. 17 n.º 4 (vigor 1900-01-01). DGAL communicates each
contribution by the 30th day after the law enters into force (date given as parameter). -/
def contributionCommunicatedOnTime (entryIntoForce comm : Date) : Bool :=
  inTerm entryIntoForce (fimDoPrazo entryIntoForce 30) comm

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
  simp [annualDue, scaled, instalmentReduction]

/-- Source: Lei 53/2014 [corpo] art. 19 n.º 5 (vigor 2018-01-01). The adjusted capital: the sum of
the annual amounts of 2015-2021, in units of 10⁻⁵ cent, with 2015 and 2016 equal to the 2017
amount `base`. -/
def capitalAjustado (base : Cents) : Int :=
  ((List.range 7).map (fun i => annualDue base (2015 + i))).sum

/-- Over 2015-2021 only 4,5 of the 7 annual instalments are paid. -/
theorem total_paid_4_5_of_7 (base : Cents) : capitalAjustado base = base * 450000 := by
  rw [capitalAjustado, show List.range 7 = [0, 1, 2, 3, 4, 5, 6] from rfl]
  simp [annualDue, scaled, instalmentReduction]
  omega

/-- With equal instalments that make up the 650 M€, a holder with 42 M€ paid up has its own seat
only on the adjusted capital. -/
example : capitalAjustado (capitalInicial / 7) / 100000 = 41785714282 ∧
    ownSeat 4200000000 (capitalAjustado (capitalInicial / 7) / 100000) = true ∧
    ownSeat 4200000000 capitalInicial = false := by
  decide +kernel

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
  | contributions | investmentIncome | loanInterest | lateInterestAndFines | taxOnDistributions
  | stateBudget | other
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 22 n.ºs 1 e), 3 (vigor 2015-07-17). The AT delivers the income
tax collected on the distributed results that pay the units (art. 18 n.º 5) within 60 days of
collection; other heads have no term in this article. -/
def revenueDeliveredOnTime : Revenue → Date → Date → Bool
  | .taxOnDistributions, collected, delivered =>
    inTerm collected (fimDoPrazo collected 60) delivered
  | _, _, _ => true

/-- Sixty days after 7 January 2026 is Sunday, 8 March. -/
example : [9, 10].map (fun d =>
    revenueDeliveredOnTime .taxOnDistributions ⟨2026, 1, 7⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 24, 25: access -/

/-- Source: Lei 53/2014 [corpo] art. 24 n.ºs 1-2 (vigor 1900-01-01). A municipality in the situation
of art. 61 n.º 2 of Lei 73/2013 must ask for access within 90 working days; otherwise the FAM
notifies it, and it has 60 working days from the notification to present a PAM. Returns the last
day to present the proposal. -/
def mandatoryAccessDeadline (verified : Date) (requested : Option Date) (notified : Date) :
    Option Date :=
  match requested with
  | some r => if r ≤ fimDiasUteis verified 90 then none else some (fimDiasUteis notified 60)
  | none => some (fimDiasUteis notified 60)

/-- From 2 March 2026 the 60 working days end on 27 May, and the 90 on 10 July. -/
example : mandatoryAccessDeadline ⟨2025, 10, 1⟩ none ⟨2026, 3, 2⟩ = some ⟨2026, 5, 27⟩ ∧
    mandatoryAccessDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 7, 10⟩) ⟨2026, 9, 1⟩ = none ∧
    (mandatoryAccessDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 7, 11⟩) ⟨2026, 9, 1⟩).isSome = true := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The FAM notifies only after the 90
working days expire without a request. -/
def famMustNotify (verified today : Date) (requested : Bool) : Bool :=
  !requested && decide (fimDiasUteis verified 90 < today)

example : [10, 11].map (fun d => famMustNotify ⟨2026, 3, 2⟩ ⟨2026, 7, d⟩ false) =
    [false, true] := by
  decide +kernel

/-- Option of art. 25 n.º 1. -/
inductive OptionalChoice where
  | fam
  | saneamento
  deriving DecidableEq, Repr

/-- Source: Lei 53/2014 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Answer to the FAM's notification
within 30 working days. -/
def choiceOnTime (notified answered : Date) : Bool :=
  inTerm notified (fimDiasUteis notified 30) answered

/-- Source: Lei 53/2014 [corpo] art. 25 n.ºs 3-5 (vigor 1900-01-01). After choosing, the
municipality has 90 working days to present the PAM (FAM) or to prove the saneamento loan
(saneamento). If the proof is not delivered, the FAM must notify it to present a PAM. -/
def optionalNextStep (c : OptionalChoice) (chosen : Date) (proofDelivered : Option Date) :
    String × Date :=
  let fim := fimDiasUteis chosen 90
  match c with
  | .fam => ("present PAM by", fim)
  | .saneamento =>
    match proofDelivered with
    | some p =>
      if p ≤ fim then ("saneamento proven", p) else ("FAM notifies for PAM", fim.addDays 1)
    | none => ("FAM notifies for PAM", fim.addDays 1)

example : [14, 15].map (fun d => choiceOnTime ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] ∧
    optionalNextStep .fam ⟨2026, 3, 2⟩ none = ("present PAM by", ⟨2026, 7, 10⟩) := by
  decide +kernel

/-! ## Art. 28: approval and refusal -/

/-- Source: Lei 53/2014 [corpo] art. 28 n.ºs 1-2, 5 (vigor 1900-01-01). Last day for the decision on
a PAM proposal, a request for suspension or a reformulated proposal: 45 working days, plus the
`suspendedDays` working days in which the term was suspended to remedy or clarify the PAM. -/
def decisionDeadline (presented : Date) (suspendedDays : Nat) : Date :=
  fimDiasUteis presented (45 + suspendedDays)

/-- Source: Lei 53/2014 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Notification within five working
days of the decision; a refusal must be expressly reasoned. -/
def notificationOk (decision notified : Date) (refused reasoned : Bool) : Bool :=
  inTerm decision (fimDiasUteis decision 5) notified && (!refused || reasoned)

/-- Source: Lei 53/2014 [corpo] art. 28 n.º 4 (vigor 1900-01-01). After a refusal, the reformulated
proposal (with the PRD, approved by the assembleia municipal) is sent within 45 working days of the
notification. -/
def reformulationOnTime (notified sent : Date) (assemblyApproved : Bool) : Bool :=
  assemblyApproved && inTerm notified (fimDiasUteis notified 45) sent

/-- From 2 March 2026 the 45 working days end on 6 May, and the five on 9 March. -/
example : decisionDeadline ⟨2026, 3, 2⟩ 0 = ⟨2026, 5, 6⟩ ∧
    [6, 7].map (fun d => reformulationOnTime ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩ true) = [true, false] ∧
    [9, 10].map (fun d => notificationOk ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ false false) =
      [true, false] := by
  decide +kernel

/-! ## Art. 29: reporting -/

/-- Source: Lei 53/2014 [corpo] art. 29 n.ºs 1-2 (vigor 1900-01-01). Quarterly information; that of the 2nd and 4th
quarters must carry the external auditor's certification. -/
def certificationRequired (quarter : Nat) : Bool := quarter == 2 || quarter == 4

/-- Source: Lei 53/2014 [corpo] art. 29 n.º 5 (vigor 1900-01-01). The management report goes to the
FAM within 15 days of its approval. -/
def reportSentOnTime (approved sent : Date) : Bool := inTerm approved (fimQuinzeDias approved) sent

/-- Fifteen days after 21 March 2026 is Easter Sunday, 5 April. -/
example : [6, 7].map (fun d => reportSentOnTime ⟨2026, 3, 21⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Under suspension, information on
year `y` is due by the end of May of year `y + 1`. -/
def suspensionInfoOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ passaFim ⟨y + 1, 5, 31⟩)

/-- 31 May 2026 is a Sunday. -/
example : suspensionInfoOnTime 2025 ⟨2026, 6, 1⟩ = true ∧
    suspensionInfoOnTime 2025 ⟨2026, 6, 2⟩ = false := by
  decide +kernel

/-! ## Art. 31: prior opinion on the budget -/

/-- Source: Lei 53/2014 [corpo] art. 31 n.ºs 2-4 (vigor 1900-01-01). The budget can go to the
assembleia municipal only with the FAM opinion (its term: `opinionOnTime`), made available to the
members at least seven days before the session. -/
def budgetMayBeVoted (opinion : Option Date) (madeAvailable session : Date) : Bool :=
  match opinion with
  | none => false
  | some o => decide (o.toDays ≤ madeAvailable.toDays ∧ madeAvailable.toDays + 7 ≤ session.toDays)

/-- Source: Lei 53/2014 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Opinion within 30 working days of
presentation. -/
def opinionOnTime (presented issued : Date) : Bool :=
  inTerm presented (fimDiasUteis presented 30) issued

example : [14, 15].map (fun d => opinionOnTime ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- If the FAM uses its whole term, the session cannot be earlier than 47 days after the budget was
presented. -/
theorem session_after_47_days (p o a s : Date)
    (hlate : o.toDays = cpaEnd calendario false p.toDays 30)
    (h : budgetMayBeVoted (some o) a s = true) : p.toDays + 47 ≤ s.toDays := by
  have hfloor := cpa_weekend_floor calendario p.toDays 30 (by decide)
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

/-- Source: Lei 53/2014 [corpo] art. 35 n.ºs 1 a)-c), 2-3 (vigor 1900-01-01). Rates the PAM must
set in its year `k` (0-based): IRS participation and derrama at the maximum; IMI at the maximum or,
when phasing is allowed and chosen, reaching it in two years, from at least the current rate. The
exception of art. 36 is read as lifting the duty (see the header). -/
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

/-- Source: Lei 53/2014 [corpo] art. 38 n.ºs 3-4 (vigor 1900-01-01). From the publication on the
municipal website, creditors have 20 days to answer. -/
def creditorAnswerOnTime (published answered : Date) : Bool :=
  decide (published.toDays ≤ answered.toDays ∧
    answered.toDays ≤ ccEnd calendario published.toDays 20)

/-- Source: Lei 53/2014 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Negotiation within 60 days of
publication. -/
def inNegotiation (published today : Date) : Bool :=
  decide (published.toDays ≤ today.toDays ∧ today.toDays ≤ ccEnd calendario published.toDays 60)

theorem answer_within_negotiation (p a : Date) (h : creditorAnswerOnTime p a = true) :
    inNegotiation p a = true := by
  have hm := ccEnd_mono calendario p.toDays (show 20 ≤ 60 by decide)
  simp only [creditorAnswerOnTime, inNegotiation, decide_eq_true_eq] at *
  exact ⟨h.1, Nat.le_trans h.2 hm⟩

/-- Twenty days after 16 March 2026 is Easter Sunday, 5 April. -/
example : [6, 7].map (fun d => creditorAnswerOnTime ⟨2026, 3, 16⟩ ⟨2026, 4, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 40: small creditors -/

/-- Source: Lei 53/2014 [corpo] art. 40 n.ºs 1-4 (vigor 1900-01-01). A creditor is excluded from the negotiation when
the sum of its credits is below 5 000 € (or the threshold set by the direção executiva at the municipality's request),
unless it asks to negotiate. -/
def excludedCreditor (credits : List Cents) (customThreshold : Option Cents) (askedToNegotiate : Bool) : Bool :=
  !askedToNegotiate && decide (credits.sum < customThreshold.getD 500000)

theorem asking_prevents_exclusion (cs : List Cents) (t : Option Cents) : excludedCreditor cs t true = false := by
  simp [excludedCreditor]

/-! ## Arts. 46, 47: loans and disbursements -/

/-- Source: Lei 53/2014 [corpo] art. 46 n.ºs 1-2 (vigor 2023-01-01). Last date of use of the loan:
three years from the contract (a reading: the text does not say from when), or up to seven years for
payments from the court actions of art. 23 n.º 10 once the facts are proven (e.g. final
judgment). -/
def useDeadline (contract : Date) (courtActionPayment factsProven : Bool) : Date :=
  if courtActionPayment && factsProven then addMonths contract 84 else addMonths contract 36

/-- Source: Lei 53/2014 [corpo] art. 46 n.º 3 (vigor 2023-01-01). Amortisation must start within two
years, read as counted from the contract. -/
def amortisationStartOk (contract start : Date) : Bool := decide (start ≤ addMonths contract 24)

/-- Source: Lei 53/2014 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Initial disbursement within 15
days of the notification of the Tribunal de Contas visa. -/
def initialDisbursementOnTime (visaNotified paid : Date) : Bool :=
  inTerm visaNotified (fimQuinzeDias visaNotified) paid

/-- Source: Lei 53/2014 [corpo] art. 47 n.ºs 2-5 (vigor 1900-01-01). A later disbursement is due
from the approval, when the quarterly targets are met (or, if missed, the corrective measures are
favourably assessed). It stays due after the 15 days to pay it. -/
def laterDisbursementDue (targetsMet correctiveApproved : Bool) (approved today : Date) : Bool :=
  (targetsMet || correctiveApproved) && decide (approved ≤ today)

/-- Source: Lei 53/2014 [corpo] art. 47 n.º 3 (vigor 1900-01-01). A later disbursement is made
within 15 days of the approval. -/
def laterDisbursementOnTime (approved paid : Date) : Bool :=
  inTerm approved (fimQuinzeDias approved) paid

/-- On the day after the end, 7 April 2026, the disbursement is late and still due. -/
example : laterDisbursementOnTime ⟨2026, 3, 21⟩ ⟨2026, 4, 6⟩ = true ∧
    laterDisbursementOnTime ⟨2026, 3, 21⟩ ⟨2026, 4, 7⟩ = false ∧
    laterDisbursementDue true false ⟨2026, 3, 21⟩ ⟨2026, 4, 7⟩ = true ∧
    initialDisbursementOnTime ⟨2026, 3, 21⟩ ⟨2026, 4, 6⟩ = true := by
  decide +kernel

/-! ## Arts. 49, 50: non-compliance and sanctions -/

/-- Source: Lei 53/2014 [corpo] art. 49 n.º 1 (vigor 1900-01-01). The declaration of non-compliance,
after hearing the municipality and the comissão, is notified within five working days. -/
def declarationOk (heardMunicipality heardCommittee reasoned : Bool) (declared notified : Date) :
    Bool :=
  heardMunicipality && heardCommittee && reasoned &&
    inTerm declared (fimDiasUteis declared 5) notified

example : [9, 10].map (fun d => declarationOk true true true ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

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

/-- Source: Lei 53/2014 [corpo] art. 50 n.º 4 (vigor 1900-01-01). Late interest at the legal annual
rate from the date of default to payment, zero for a payment before the default; returned as
`amount × rate × days` (divide by 365 × 100000 for cents). -/
def lateInterestX365 (amount : Cents) (legalRate : Rate) (default paid : Date) : Int :=
  amount * legalRate * ((paid.toDays - default.toDays : Nat) : Int)

example : lateInterestX365 100000 4000 ⟨2026, 3, 10⟩ ⟨2026, 3, 2⟩ = 0 := by decide +kernel

theorem retention_capped (r a : Cents) (ha : 0 ≤ a) : capitalRetention r a ≤ a := by
  unfold capitalRetention; unfold Cents at *; omega

/-! ## Art. 52: suspension for municipalities already in recovery -/

/-- Source: Lei 53/2014 [corpo] art. 52 n.º 1 (vigor 2015-07-17). The suspension request is due
within 30 working days of the situation of art. 61 n.º 2 of Lei 73/2013, by an eligible
municipality (prior plan or PAEL).
Source: Lei 53/2014 [corpo] art. 55 n.º 12 (vigor 1900-01-01). Not for one that received the urgent
support. -/
def suspensionRequestOk (eligible beneficiarioApoioUrgencia : Bool) (verified requested : Date) :
    Bool :=
  eligible && !beneficiarioApoioUrgencia &&
    inTerm verified (fimDiasUteis verified 30) requested

example : [14, 15].map (fun d => suspensionRequestOk true false ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
      [true, false] ∧
    suspensionRequestOk true true ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = false := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 52 n.º 2 (vigor 2015-07-17). FAM decision within 45 working
days. -/
def suspensionDecisionDeadline (requested : Date) : Date := fimDiasUteis requested 45

/-- Source: Lei 53/2014 [corpo] art. 52 n.º 4 (vigor 2015-07-17). The FAM may end the suspension on
repeated non-compliance with the earlier plan or growth of municipal debt. -/
def mayEndSuspension (repeatedNonCompliance debtIncrease : Bool) : Bool := repeatedNonCompliance || debtIncrease
/-- Source: Lei 53/2014 [corpo] art. 52 n.º 5 (vigor 2015-07-17). PAM due 90 working days after
refusal or cessation. -/
def pamAfterSuspensionDeadline (refusedOrEnded : Date) : Date := fimDiasUteis refusedOrEnded 90

example : suspensionDecisionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 5, 6⟩ ∧
    pamAfterSuspensionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 7, 10⟩ := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 52 n.º 3 (vigor 2015-07-17). Yearly information on the prior
plans by the end of May of the following year. -/
def priorPlanInfoOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ passaFim ⟨y + 1, 5, 31⟩)

example : priorPlanInfoOnTime 2025 ⟨2026, 6, 1⟩ = true := by decide +kernel

/-! ## Art. 54: installation -/

/-- Source: Lei 53/2014 [corpo] art. 54 n.ºs 1-2 (vigor 1900-01-01). After the 15 days to indicate
the representatives, the first meeting is convened with at least seven days' notice. -/
def firstMeetingOk (entry convened meeting : Date) : Bool :=
  decide (diaFimQuinzeDias entry < convened.toDays ∧ convened.toDays + 7 ≤ meeting.toDays)
/-- Source: Lei 53/2014 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Representatives indicated within
15 days. -/
def representativesOnTime (entry indicated : Date) : Bool :=
  inTerm entry (fimQuinzeDias entry) indicated
/-- Source: Lei 53/2014 [corpo] art. 54 n.º 3 (vigor 1900-01-01). State endows the FAM within 45
days. -/
def endowmentOnTime (entry endowed : Date) : Bool := inTerm entry (fimDoPrazo entry 45) endowed

theorem first_meeting_not_before_day_23 (e c m : Date) (h : firstMeetingOk e c m = true) :
    e.toDays + 23 ≤ m.toDays := by
  have hf : e.toDays + 15 ≤ diaFimQuinzeDias e := roll_ge _ _
  simp only [firstMeetingOk, decide_eq_true_eq] at h
  generalize diaFimQuinzeDias e = F at *
  generalize e.toDays = E at *
  generalize c.toDays = C at *
  generalize m.toDays = M at *
  omega

example : representativesOnTime ⟨2026, 3, 21⟩ ⟨2026, 4, 6⟩ = true ∧
    firstMeetingOk ⟨2026, 3, 21⟩ ⟨2026, 4, 6⟩ ⟨2026, 4, 13⟩ = false ∧
    firstMeetingOk ⟨2026, 3, 21⟩ ⟨2026, 4, 7⟩ ⟨2026, 4, 14⟩ = true := by
  decide +kernel

/-! ## Art. 55: transitional urgent support -/

/-- Source: Lei 53/2014 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Request window: a municipality in
rupture (art. 61 n.º 2 of Lei 73/2013) unable to pay on time may apply up to 30 November 2014. -/
def urgentSupportEligible (inRupture unableToPay : Bool) (requested : Date) : Bool :=
  inRupture && unableToPay && decide (requested ≤ passaFim ⟨2014, 11, 30⟩)

/-- 30 November 2014 was a Sunday, and 1 December was not a holiday that year. -/
example : urgentSupportEligible true true ⟨2014, 12, 1⟩ = true ∧
    urgentSupportEligible true true ⟨2014, 12, 2⟩ = false := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 55 n.ºs 2-4 (vigor 1900-01-01). Support cap: the expenses on
salaries, essential services and debt service not covered by the expected revenue over at most eight
months, as the balance of the whole period. Pairs of expense and revenue by month. -/
def urgentSupportCap (monthly : List (Cents × Cents)) : Int :=
  max 0 (((monthly.take 8).map (fun (e, r) => e - r)).sum)

/-- 100 € short in one month and 100 € over in the next leave nothing to cover. -/
example : urgentSupportCap [(10000, 0), (0, 10000)] = 0 := by decide

/-- Source: Lei 53/2014 [corpo] art. 55 n.º 6 (vigor 1900-01-01). DGAL verifies within 10 working
days. -/
def dgalVerificationOnTime (received verified : Date) : Bool :=
  inTerm received (fimDiasUteis received 10) verified

example : [16, 17].map (fun d => dgalVerificationOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 53/2014 [corpo] art. 55 n.º 10 (vigor 1900-01-01). If no PAM is approved within 12
months of the grant, the municipality repays the DGTF in 10 half-yearly instalments; returns the due
date of instalment `i` (1-based) counted from the end of the 12 months. The transfer of the credit
to the FAM (n.º 9) is not modelled. -/
def dgtfInstalmentDue (granted : Date) (pamApprovedWithin12Months : Bool) (i : Nat) : Option Date :=
  if pamApprovedWithin12Months || i = 0 || i > 10 then none
  else some (passaFim (addMonths granted (12 + 6 * i)))

/-- The last instalment falls 72 months (six years) after the grant, or on the next working day. -/
theorem last_instalment (g : Date) :
    dgtfInstalmentDue g false 10 = some (passaFim (addMonths g 72)) := by
  simp [dgtfInstalmentDue]

/-- Granted on 1 December 2014, the last instalment passes the holiday of 1 December 2020. -/
example : dgtfInstalmentDue ⟨2014, 12, 1⟩ false 10 = some ⟨2020, 12, 2⟩ := by decide +kernel

end Law.Acts.Lei_53_2014.P007
