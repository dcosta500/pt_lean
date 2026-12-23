import Law.Common

/-!
# Portaria 374/2019 — SSGNR housing-with-rehabilitation programme (Regulamento, anexo), batch 007

Regulation of the GNR Social Services (SSGNR) programme under which vacant SSGNR dwellings are let to
beneficiaries who carry out the rehabilitation works themselves, financed by an SSGNR loan (or own capital) that
is repaid as a monthly deduction from the rent.

## Articles formalized ([anexo])
3 (dependent: minor, or < 26 with net monthly income ≤ IAS; disabled: incapacity ≥ 60 %),
7 (≤ 10 ranked preferences in one contest and district; 10-day document window, exclusion, dispensation),
8 (originals still due on request; 10 working days to report changes; false declarations exclude),
9 (ranking by score, then the six successive tie-breakers),
10 (10 working days for prior hearing, 15 working days for the decision, substitution by the next in list),
11 (promissory lease, resolutive condition only on imputable non-execution, conversion to definitive,
    ≤ 15 years, no renewal, real rent on breach),
12 (loan: personal-loan rate − 1 point, ceiling 24 900 €, draws within the contracted loan, normal rate on breach),
13 (initial rent band [max(150 €, amortisation), IAS]; non-titular ≥ IAS/2; grace period; deduction after
    validation; rounding up to the euro; payment by day 21 or the previous working day; advance-rent guarantee;
    late interest),
14 (transmission on death), 15 (transmission on divorce / judicial separation; rent becomes the real rent),
16 (tenant duties: works needing authorisation, 30 working days to report household changes),
18 (grounds for resolution, exclusions for non-titular tenants, 90 days to vacate, indemnity = real rent + interest).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); IAS, the personal-loan rate, the legal interest rate and
  the monthly amortisation (computed under the SSGNR loan regulation, art. 3 h)) are parameters.
* "Renda real" / "valor real da renda, sem a dedução" is the rent published under art. 4 n.º 2, i.e. the initial
  rent of art. 13 n.º 2; the deduction equals the monthly amortisation (art. 3 h)).
* Working-day counts and the working-day calendar are inputs (no holiday calendar in the text).
  Art. 7 n.º 3 "10 dias" is taken as a count of days supplied by the caller (the text does not say calendar/working).
* Art. 9 f) "Antiguidade": longer seniority ranks first (reading). c) lower per-capita income ranks first;
  a), d), e) a larger count ranks first; b) single-parent households rank first.
* Art. 13 n.º 4: months are numbered from the contract start; months `1..graceMonths` are the grace period.
  n.º 5: the reduced rent applies from the month after validation of the invoices.
* Art. 13 n.º 6 rounding up to the euro is applied to the monthly amount payable.
* Art. 15 n.º 2 "enquanto subsistir o mesmo estado civil" for an ex-spouse read as "has not remarried"; it is a
  Bool input in both arts. 14 and 15.
* Art. 18 h) "período superior a mais de um ano" and k) "superior a um mês" are compared on calendar months
  (`shiftMonths`, no day clamping — the key comparison still orders correctly).
* `resolutionGround` takes art. 18 n.º 1 f) to the letter (see the finding).
* Judgment calls (imputability, "violação reiterada e grave", force majeure, authorisations) are Bool inputs.

## Findings
* Art. 18 n.º 1 f) (depends on the reading): «Que após o prazo de seis meses e, daí, até ao final
  da vigência do contrato, o imóvel apresente as características decorrentes ao cumprimento das
  especificações técnicas previstas no n.º 1 do artigo anterior». To the letter, the ground for
  resolution is that the dwelling *does* show the characteristics that result from complying with
  the technical specifications (art. 17 n.º 1, anexo iv): it would reach a tenant who has done the
  works correctly and not one who has not (`ground_f_literal_hits_compliant_tenant`). In the other
  reading a «não» is missing («não apresente»), and the defect disappears: the ground reaches only
  the tenant who has not complied. N.º 4 supports this reading, because the notice of resolution
  must state «a obrigação incumprida», and a tenant who complied has none, so that tenant cannot be
  evicted under f). After six months the two readings are exact opposites
  (`ground_f_readings_differ`). The wording of art. 18 in the DB is the one given by Portaria
  29/2024, which is not in the DB as an act: whether the «não» is missing there too remains to be
  checked.

## Notes (not findings)
* Art. 13 n.º 2: the floor is max(150 €, monthly amortisation) and the ceiling is the IAS. If the SSGNR loan
  rules ever yielded a monthly amortisation above the IAS no initial rent would be admissible
  (`initial_rent_band_nonempty_iff`). Whether that is reachable depends on the loan regulation (rate, term), which
  is not in the DB; with the 24 900 € ceiling over long terms it is not — so noted only.
  Because the floor includes the amortisation, the reduced rent is never negative (`reduced_rent_nonneg`).
* Art. 18 n.º 1 e) and g) are word-for-word the same ground (e) also lacks "a" before "três meses"): redundancy.
* Art. 11 n.º 1 "condição resolutiva de realização das obras" reads as if completion resolved the contract;
  n.º 2 fixes it (non-execution imputable to the tenant). n.º 3 "o contrato previsto no número anterior" means
  the promissory contract of n.º 1. Drafting slips, no change of rule.
* Art. 8 n.º 3 (10 working days, applicants) and art. 16 h) (30 working days, tenants) set different windows for
  reporting household changes; they apply at different stages (candidacy vs. lease), so no conflict.
* Art. 14 requires the transferee to be a titular beneficiary; art. 15 does not (only "além do disposto no número
  anterior"). Different regimes, noted.
* Art. 18 c) (15 years) repeats art. 11 n.º 6.

## Left out
Art. 3 a), d)–h) definitions that only point to DL 70/2010, anexo ii, or the SSGNR loan regulation (the
amortisation is a parameter); art. 7 n.º 1, 6 and art. 8 n.º 1 (procedure); art. 10 n.º 1, 2, 6 (publication and
notification duties); art. 11 n.º 4, 5, 7, 10 (form and content of the contract); art. 13 n.º 1, 7, 9, 10
(update coefficient and payment methods); art. 16 other duties (judgment); art. 18 n.º 3, 4 (competence, content
of the notice).
-/

namespace Law.Acts.Portaria_374_2019.P007

open Law

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 374/2019 [anexo] art. 3 b) (vigor 1900-01-01). Dependent: a household member who is a minor,
or is under 26 and has net monthly income not above the IAS. -/
def isDependent (age : Nat) (netMonthlyIncome ias : Cents) : Bool :=
  age < 18 || (age < 26 && decide (netMonthlyIncome ≤ ias))

/-- Source: Portaria 374/2019 [anexo] art. 3 c) (vigor 1900-01-01). Disabled person: certified incapacity
≥ 60 % (rate in milli-percent). -/
def isDisabled (incapacity : Rate) : Bool := decide (incapacity ≥ 60000)

/-- At 26 nobody is a dependent, whatever the income. -/
theorem not_dependent_from_26 (age : Nat) (inc ias : Cents) (h : 26 ≤ age) :
    isDependent age inc ias = false := by
  unfold isDependent
  have h1 : ¬ age < 18 := by omega
  have h2 : ¬ age < 26 := by omega
  simp [h1, h2]

/-! ## Art. 7 / 8 — application -/

/-- Source: Portaria 374/2019 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Preference list: at most 10 dwellings,
all of the same contest and district, each listed once (ordered by preference). -/
def validPreferences (dwellings : List (Nat × Nat × Nat)) (contest district : Nat) : Bool :=
  dwellings.length ≤ 10 && dwellings.all (fun d => d.1 == contest && d.2.1 == district)
    && (dwellings.map (·.2.2)).eraseDups.length == dwellings.length

/-- Source: Portaria 374/2019 [anexo] art. 7 n.º 3-5 (vigor 1900-01-01). Documents of anexo iii: due on paper
within 10 days of the SSGNR notification; dispensed when already in the individual file and still valid; and
(art. 8 n.º 2) never dispensed when originals are requested for verification. -/
structure DocState where
  alreadyInFileAndValid : Bool
  originalsRequested    : Bool
  deliveredAfterDays    : Option Nat   -- days after notification; `none` = never delivered

/-- Source: Portaria 374/2019 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Dispensation of art. 7 n.º 5 does not
cover a request to see the originals. -/
def docsDispensed (s : DocState) : Bool := s.alreadyInFileAndValid && !s.originalsRequested

/-- Source: Portaria 374/2019 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Exclusion for not delivering the
documents within 10 days (unless dispensed). -/
def excludedForDocs (s : DocState) : Bool :=
  !docsDispensed s &&
    match s.deliveredAfterDays with
    | some d => decide (d > 10)
    | none   => true

/-- Source: Portaria 374/2019 [anexo] art. 8 n.º 3 (vigor 1900-01-01). A supervening change of residence, household
composition or place of service must be reported within 10 working days; `true` = reported late (the article
attaches no specific sanction). -/
def changeReportLate (workingDaysToReport : Nat) : Bool := decide (workingDaysToReport > 10)

/-- Source: Portaria 374/2019 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Exclusion of the candidacy (false
declarations, or missing documents under art. 7 n.º 4). -/
def candidacyExcluded (falseDeclarations : Bool) (docs : DocState) : Bool :=
  falseDeclarations || excludedForDocs docs

/-! ## Art. 9 — ranking -/

/-- Candidate data used by the classification matrix and the tie-breakers. -/
structure Candidate where
  score           : Nat
  disabledCount   : Nat
  singleParent    : Bool
  perCapitaIncome : Cents
  minorsCount     : Nat
  over65Count     : Nat
  seniorityDays   : Nat

/-- Source: Portaria 374/2019 [anexo] art. 9 n.º 2-3 (vigor 1900-01-01). `ranksBefore a b`: a is placed strictly
ahead of b — score descending, then a) more disabled members, b) single-parent household, c) lower per-capita
income, d) more minors, e) more members aged ≥ 65, f) longer seniority as titular beneficiary. -/
def ranksBefore (a b : Candidate) : Bool :=
  if a.score ≠ b.score then a.score > b.score else
  if a.disabledCount ≠ b.disabledCount then a.disabledCount > b.disabledCount else
  if a.singleParent ≠ b.singleParent then a.singleParent else
  if a.perCapitaIncome ≠ b.perCapitaIncome then decide (a.perCapitaIncome < b.perCapitaIncome) else
  if a.minorsCount ≠ b.minorsCount then a.minorsCount > b.minorsCount else
  if a.over65Count ≠ b.over65Count then a.over65Count > b.over65Count else
  a.seniorityDays > b.seniorityDays

/-- The ordering is strict: no candidate ranks before itself. -/
theorem ranksBefore_irrefl (a : Candidate) : ranksBefore a a = false := by
  simp [ranksBefore]

/-- A tie survives all six criteria only when every criterion is equal: if neither ranks before the other,
the candidates agree on score and all tie-breakers. -/
theorem tie_only_if_all_equal (a b : Candidate)
    (h1 : ranksBefore a b = false) (h2 : ranksBefore b a = false) :
    a.score = b.score ∧ a.disabledCount = b.disabledCount ∧ a.singleParent = b.singleParent ∧
    a.perCapitaIncome = b.perCapitaIncome ∧ a.minorsCount = b.minorsCount ∧
    a.over65Count = b.over65Count ∧ a.seniorityDays = b.seniorityDays := by
  unfold ranksBefore at h1 h2
  repeat' (first | split at h1 | split at h2)
  all_goals
    simp only [decide_eq_false_iff_not, ne_eq, Classical.not_not] at *
    unfold Cents at *
    first
      | omega
      | exact ⟨by assumption, by assumption, by assumption, by assumption, by assumption, by assumption, by omega⟩
      | (cases ha : a.singleParent <;> cases hb : b.singleParent <;> simp_all)
      | simp_all

/-! ## Art. 10 — lists -/

/-- Source: Portaria 374/2019 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Prior hearing (CPA art. 121.º) is in time
if filed within 10 working days of posting the provisional list. -/
def hearingInTime (workingDaysSincePosting : Nat) : Bool := decide (workingDaysSincePosting ≤ 10)

/-- Source: Portaria 374/2019 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Complaints are decided by the
Vice-President within 15 working days after the end of the hearing period, i.e. by working day 10 + 15 = 25 after
posting. -/
def complaintDecisionDeadline (hearingPeriodEnd : Nat) : Nat := hearingPeriodEnd + 15

/-- Source: Portaria 374/2019 [anexo] art. 10 n.º 5 (vigor 1900-01-01). On exclusion or withdrawal the candidate
is replaced by the next in the list: the `k` dwellings go to the first `k` candidates of the ranked list who are
neither excluded nor withdrawn. -/
def allocated {α : Type} (ranked : List α) (out : α → Bool) (k : Nat) : List α :=
  (ranked.filter (fun c => !out c)).take k

/-! ## Art. 11 — contract -/

/-- Source: Portaria 374/2019 [anexo] art. 11 n.º 1-2 (vigor 2024-01-31). The resolutive condition of the
promissory lease operates only when the works of art. 17 n.º 1 are not carried out for a cause imputable to the
tenant. -/
def resolutiveConditionOperates (worksDone causeImputableToTenant : Bool) : Bool :=
  !worksDone && causeImputableToTenant

/-- Source: Portaria 374/2019 [anexo] art. 11 n.º 3 (vigor 2024-01-31). The promissory contract becomes
definitive only after presentation, validation and checking of the itemised invoices of the works. -/
def becomesDefinitive (invoicesPresented validated checked : Bool) : Bool :=
  invoicesPresented && validated && checked

/-- Source: Portaria 374/2019 [anexo] art. 11 n.º 6, 8 (vigor 2024-01-31). Lease: fixed term of at most 15 years
(180 months) from signature, not renewable, and the applicant must meet all access conditions at signature. -/
def validLeaseTerms (termMonths : Nat) (renewable meetsAccessAtSignature : Bool) : Bool :=
  decide (termMonths ≤ 180) && !renewable && meetsAccessAtSignature

/-! ## Art. 12 — financing -/

/-- Source: Portaria 374/2019 [anexo] art. 12 n.º 2 (vigor 2024-01-31). Ceiling of the financing: 24 900,00 €. -/
def financingCeiling : Cents := 2490000

/-- Source: Portaria 374/2019 [anexo] art. 12 n.º 1-2 (vigor 2024-01-31). Admissible loan amount: finances the
total cost of the rehabilitation operation, up to 24 900 €. -/
def validLoanAmount (amount totalCost : Cents) : Bool :=
  decide (0 < amount) && decide (amount ≤ totalCost) && decide (amount ≤ financingCeiling)

/-- Source: Portaria 374/2019 [anexo] art. 12 n.º 1, 4 (vigor 2024-01-31). Loan rate: the personal-loan rate
less a 1-point bonus (1 % = 1000 milli-percent); on breach of the lease obligations the normal personal-loan rate
applies at once to the outstanding capital until full repayment. -/
def loanRate (personalLoanRate : Rate) (breach : Bool) : Rate :=
  if breach then personalLoanRate else personalLoanRate - 1000

/-- Source: Portaria 374/2019 [anexo] art. 12 n.º 3 (vigor 2024-01-31). A draw against an itemised invoice is
released only within the contracted loan. -/
def drawAllowed (alreadyDrawn invoice contracted : Cents) : Bool :=
  decide (0 ≤ invoice) && decide (alreadyDrawn + invoice ≤ contracted)

/-- Breach costs exactly the 1-point bonus. -/
theorem breach_rate_gap (r : Rate) : loanRate r true - loanRate r false = 1000 := by
  simp only [loanRate, if_true]
  simp only [Bool.false_eq_true, if_false]
  unfold Rate at *
  omega

/-! ## Art. 13 — rent -/

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 2 (vigor 2024-01-31). Minimum initial rent for a titular
beneficiary: 150,00 €, or the monthly amortisation of the rehabilitation capital if higher. -/
def initialRentFloor (monthlyAmortisation : Cents) : Cents := max 15000 monthlyAmortisation

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 2 (vigor 2024-01-31). The published initial rent of a titular
beneficiary must lie between the floor and the IAS. -/
def validInitialRent (ias monthlyAmortisation rent : Cents) : Prop :=
  initialRentFloor monthlyAmortisation ≤ rent ∧ rent ≤ ias

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 3 (vigor 2024-01-31). A tenant who is not a titular
beneficiary pays a negotiated rent of at least half the IAS. -/
def validNonTitularRent (ias rent : Cents) : Prop := ias ≤ 2 * rent

/-- The art. 13 n.º 2 band is non-empty exactly when max(150 €, amortisation) ≤ IAS. -/
theorem initial_rent_band_nonempty_iff (ias am : Cents) :
    (∃ r, validInitialRent ias am r) ↔ initialRentFloor am ≤ ias := by
  constructor
  · intro ⟨r, h1, h2⟩; exact Int.le_trans h1 h2
  · intro h; exact ⟨ias, h, Int.le_refl _⟩

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 6 (vigor 2024-01-31). Rounding up to the next whole euro. -/
def ceilEuro (c : Cents) : Cents := ((c + 99) / 100) * 100

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 4-5 (vigor 2024-01-31); art. 11 n.º 9. Rent payable in month `m`
(months numbered from 1 at contract start): nothing during the grace period (as long as the contractual period
for the works); the initial rent from the month after; from the month after validation of the invoices, the
initial rent less the deduction — unless the contract has been breached, in which case the real rent without
deduction applies (art. 11 n.º 9). Rounded up to the euro (n.º 6). -/
def rentPayable (initialRent deduction : Cents) (graceMonths : Nat) (validatedInMonth : Option Nat)
    (breach : Bool) (m : Nat) : Cents :=
  if m ≤ graceMonths then 0 else
  match validatedInMonth with
  | some v => if v < m && !breach then ceilEuro (initialRent - deduction) else ceilEuro initialRent
  | none   => ceilEuro initialRent

/-- Because the floor of art. 13 n.º 2 includes the monthly amortisation (= the deduction, art. 3 h)), the
reduced rent of n.º 5 is never negative. -/
theorem reduced_rent_nonneg (ias am rent : Cents) (h : validInitialRent ias am rent) :
    0 ≤ rent - am := by
  have h1 := h.1
  unfold initialRentFloor at h1
  have : am ≤ max 15000 am := Int.le_max_right _ _
  unfold Cents at *
  omega

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 8 (vigor 2024-01-31). Due date of the salary deduction: day 21
of the month, or the previous working day when the 21st is not a working day. `isWorking` is the calendar
(input). Falls back to day 1 if no working day exists in 1..21. -/
def rentDueDate (isWorking : Date → Bool) (y m : Nat) : Date :=
  let rec go : Nat → Date
    | 0     => ⟨y, m, 1⟩
    | d + 1 => if isWorking ⟨y, m, d + 1⟩ then ⟨y, m, d + 1⟩ else go d
  go 21

/-- The due date never falls after the 21st. -/
theorem rentDueDate_le_21 (w : Date → Bool) (y m : Nat) : (rentDueDate w y m).d ≤ 21 := by
  unfold rentDueDate
  suffices h : ∀ n, n ≤ 21 → (rentDueDate.go w y m n).d ≤ 21 from h 21 (Nat.le_refl _)
  intro n
  induction n with
  | zero => intro _; simp [rentDueDate.go]
  | succ k ih =>
    intro hk
    simp only [rentDueDate.go]
    split
    · simp; omega
    · exact ih (by omega)

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 13 (vigor 2024-01-31). Payment after the n.º 8 date bears late
interest at the legal rate (simple daily interest: amount × rate × days / 365, in 10⁻⁵ cents units). -/
def lateInterestScaled (rent : Cents) (legalRate : Rate) (daysLate : Nat) : Int :=
  scaled rent legalRate * daysLate / 365

/-- Source: Portaria 374/2019 [anexo] art. 13 n.º 11-12 (vigor 2024-01-31). Advance rent held as guarantee (one
monthly initial rent, if required at signature): it replaces the last rent due if there is no default; with a
default it is applied to the amount owed. Returns (last rent still payable, guarantee used against arrears). -/
def settleGuarantee (advancePaid : Bool) (initialRent lastRent arrears : Cents) : Cents × Cents :=
  if !advancePaid then (lastRent, 0)
  else if arrears = 0 then (0, 0)
  else (lastRent, min initialRent arrears)

/-! ## Art. 14 / 15 — transmission -/

/-- Source: Portaria 374/2019 [anexo] art. 14 n.º 1-3 (vigor 1900-01-01). Transmission on the tenant's death:
the transferee is a titular beneficiary, the contract is still in force, the civil status persists, there are
minor children in the transferee's guardianship, and interest is expressed within 30 days of the death. -/
def deathTransmission (transfereeTitular inForce sameCivilStatus minorChildren hasGuardianship : Bool)
    (death notice : Date) : Bool :=
  transfereeTitular && inForce && sameCivilStatus && minorChildren && hasGuardianship &&
    decide (notice ≤ death.addDays 30)

/-- Source: Portaria 374/2019 [anexo] art. 15 n.º 2-4 (vigor 1900-01-01). Transmission to the ex-spouse by court
decision in divorce / judicial separation: contract in force, civil status persists, minor children in the
ex-spouse's guardianship, no own or rented home (n.º 3: right lost at once), interest expressed within 30 days of
the decision becoming final. -/
def divorceTransmission (courtTransfer inForce sameCivilStatus minorChildren hasGuardianship
    ownsOrRentsHome : Bool) (finalDecision notice : Date) : Bool :=
  courtTransfer && inForce && sameCivilStatus && minorChildren && hasGuardianship && !ownsOrRentsHome &&
    decide (notice ≤ finalDecision.addDays 30)

/-- Source: Portaria 374/2019 [anexo] art. 15 n.º 1 (vigor 1900-01-01). After a divorce transmission the rent
from the month after the decision becomes final is the real rent, without the deduction. `monthsAfterFinal` = 0
is the month of the decision. -/
def rentAfterDivorce (realRent reducedRent : Cents) (monthsAfterFinal : Nat) : Cents :=
  if monthsAfterFinal ≥ 1 then realRent else reducedRent

/-! ## Art. 16 — duties -/

/-- Source: Portaria 374/2019 [anexo] art. 16 f) (vigor 1900-01-01). Works need prior SSGNR authorisation when
they exceed mere repair or conservation and change the conditions of use or the purpose of the dwelling. -/
def worksPermitted (exceedsRepair modifiesUseOrPurpose authorised : Bool) : Bool :=
  !(exceedsRepair && modifiesUseOrPurpose) || authorised

/-- Source: Portaria 374/2019 [anexo] art. 16 h) (vigor 1900-01-01). The titular beneficiary must report any
change in household composition, with proof, within 30 working days. -/
def householdChangeReportedInTime (workingDays : Nat) : Bool := decide (workingDays ≤ 30)

/-- Arts. 8 n.º 3 and 16 h) give different windows for reporting a household change (10 vs 30 working days);
they apply to applicants and tenants respectively. -/
theorem household_windows_differ :
    changeReportLate 20 = true ∧ householdChangeReportedInTime 20 = true := by decide

/-! ## Art. 18 — resolution -/

/-- Shift a date by `k` calendar months (no day clamping; used only for ordering by `Date.key`). -/
def shiftMonths (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  ⟨t.y + tot / 12, tot % 12 + 1, t.d⟩

/-- Facts relevant to the grounds of art. 18 n.º 1. -/
structure ResolutionFacts where
  accessConditionsLost   : Bool        -- a) art. 5 conditions no longer met
  voluntaryMajority      : Bool        -- b)
  termExpired            : Bool        -- c)
  seriousRepeatedBreach  : Bool        -- d) rules of art. 16 c)
  monthsInArrears        : Nat         -- e) / g)
  arrearsCuredInMonth    : Bool        -- e) / g)
  monthsSinceStart       : Nat         -- f)
  meetsTechnicalSpecs    : Bool        -- f)
  lastUse                : Date        -- h)
  today                  : Date
  nonUseExcused          : Bool        -- h) force majeure, illness, military/professional duties
  infoNotGiven           : Bool        -- i)
  workingDaysSinceNotice : Nat         -- i)
  forbiddenWorks         : Bool        -- j)
  outsiderSince          : Option Date -- k)
  outsiderAuthorised     : Bool        -- k)
  assignment             : Bool        -- l)

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 1 e) / g) (vigor 2024-01-31). Arrears of 3 months or more, unless
cured within one month. -/
def groundArrears (f : ResolutionFacts) : Bool := decide (f.monthsInArrears ≥ 3) && !f.arrearsCuredInMonth

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 1 f) (vigor 2024-01-31). Literal reading: after six months the
dwelling *presents* the characteristics resulting from compliance with the technical specifications. -/
def groundF_literal (f : ResolutionFacts) : Bool := decide (f.monthsSinceStart ≥ 6) && f.meetsTechnicalSpecs

/-- The other reading of art. 18 n.º 1 f), in which a «não» is missing («não apresente»). -/
def groundF_intended (f : ResolutionFacts) : Bool := decide (f.monthsSinceStart ≥ 6) && !f.meetsTechnicalSpecs

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 1 h) (vigor 2024-01-31). Non-use for more than one year, unless
excused. -/
def groundNonUse (f : ResolutionFacts) : Bool :=
  decide ((shiftMonths f.lastUse 12).key < f.today.key) && !f.nonUseExcused

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 1 k) (vigor 2024-01-31). An outsider stays more than one month
without authorisation. -/
def groundOutsider (f : ResolutionFacts) : Bool :=
  match f.outsiderSince with
  | some s => decide ((shiftMonths s 1).key < f.today.key) && !f.outsiderAuthorised
  | none   => false

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 1-2 (vigor 2024-01-31). A ground for resolution exists
(literal f)). For a tenant who is not a titular beneficiary, a), b), h) and k) are not grounds (n.º 2). -/
def resolutionGround (titular : Bool) (f : ResolutionFacts) : Bool :=
  (titular && (f.accessConditionsLost || f.voluntaryMajority || groundNonUse f || groundOutsider f)) ||
  f.termExpired || f.seriousRepeatedBreach || groundArrears f || groundF_literal f ||
  (f.infoNotGiven && decide (f.workingDaysSinceNotice > 30)) || f.forbiddenWorks || f.assignment

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 5 (vigor 2024-01-31). Vacating and handing over become
enforceable 90 days after receipt of the notice. -/
def vacateEnforceableFrom (receipt : Date) : Date := receipt.addDays 90

/-- Source: Portaria 374/2019 [anexo] art. 18 n.º 6 (vigor 2024-01-31). Indemnity for occupation without title
from resolution to handover: the real rent (without deduction) per month, plus late interest at the legal rate
(`interest` supplied). -/
def occupationIndemnity (realRent : Cents) (months : Nat) (interest : Cents) : Cents :=
  realRent * months + interest

/-- A model tenant: no default of any kind, works done to specification, eight months into the lease. -/
def compliantTenant : ResolutionFacts :=
  { accessConditionsLost := false, voluntaryMajority := false, termExpired := false,
    seriousRepeatedBreach := false, monthsInArrears := 0, arrearsCuredInMonth := false,
    monthsSinceStart := 8, meetsTechnicalSpecs := true, lastUse := ⟨2025, 12, 1⟩, today := ⟨2026, 1, 1⟩,
    nonUseExcused := false, infoNotGiven := false, workingDaysSinceNotice := 0, forbiddenWorks := false,
    outsiderSince := none, outsiderAuthorised := false, assignment := false }

/-- Finding, taking art. 18 n.º 1 f) to the letter: it gives a ground to resolve the lease of a
tenant who has fully complied, for a titular beneficiary or not. With «não apresente» it does not.
-/
theorem ground_f_literal_hits_compliant_tenant (titular : Bool) :
    resolutionGround titular compliantTenant = true := by
  cases titular <;> decide

/-- The two readings of f) are exact opposites once six months have passed: they never agree there. -/
theorem ground_f_readings_differ (f : ResolutionFacts) (h : f.monthsSinceStart ≥ 6) :
    groundF_literal f ≠ groundF_intended f := by
  unfold groundF_literal groundF_intended
  have : decide (f.monthsSinceStart ≥ 6) = true := decide_eq_true h
  rw [this]; cases f.meetsTechnicalSpecs <;> decide

/-- n.º 2: for a non-titular tenant, losing the access conditions or unexcused non-use is never by itself a
ground (all other facts clean). -/
def nonTitularLapsed : ResolutionFacts :=
  { compliantTenant with
    meetsTechnicalSpecs := false
    accessConditionsLost := true
    lastUse := ⟨2020, 1, 1⟩ }

theorem nonTitular_ignores_a_h :
    resolutionGround false nonTitularLapsed = false ∧ resolutionGround true nonTitularLapsed = true := by
  decide

end Law.Acts.Portaria_374_2019.P007
