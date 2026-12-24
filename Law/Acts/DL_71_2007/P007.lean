import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Estatuto do Gestor Público (DL 71/2007), batch 007

## Articles formalized
15 (length and renewals of mandates), 18 (management contract: content, three-month deadline, nullity of the
appointment), 22 (incompatibilities, designation of non-executive managers to other public companies, impediment in
deliberations, declaration of interests), 26 (free dismissal and its indemnity, with the reduction of n.º 4),
28 (salary cap, representation allowance, option for the salary of origin), 29 (caps on non-executive pay),
32 (credit cards, representation expenses, cap on communications), 33 (service cars, fuel and tolls),
39 (immediate application, pension time, one-year deadline for incompatibilities), 41 (revision of statutes),
43 (entry into force).

## Modelling choices and readings
* Money in cents (`Cents`); fractions of a salary are compared by cross-multiplication, so all caps are exact.
* Values that the law leaves to other instruments are parameters: the Prime Minister's monthly salary (art. 28 n.º 1),
  the amounts for telephones of 1st-grade senior directors (art. 32 n.º 4), the updated average remuneration of the last
  three years (art. 28 n.º 9), the value of service cars (art. 33 n.os 1-2).
* Judgment calls are `Bool` inputs: "especialmente fundamentada" (art. 22 n.º 4), "tenha interesse" (art. 22 n.º 7),
  authorisations, whether the case falls under arts. 16/17 and the company is a market company in competition.
* Art. 26 n.º 3: "12 meses seguidos" counted in whole months of service; the indemnity is the base salary for the
  whole months left in the mandate, capped at 12. Art. 26 n.º 4: the reduced indemnity is, per month, the positive part
  of the difference between the manager's salary and the salary of origin / new salary.
* Art. 43: 60 days counted from publication (2007-03-27) as nominal days, giving 2007-05-26; art. 37 enters into force
  on 2007-03-28. Art. 41 n.º 1: six months after that date (month arithmetic, day clamped). Art. 39 n.º 4: the
  one-year deadline is read as running from the entry into force (the text gives no other start).
* Arts. 18 n.º 2, 39 n.º 4 and 41 n.º 1: the end of the period on a Sunday or holiday passes to the
  next working day (Código Civil, art. 279 e)), `passaFim`.
* Art. 39 n.º 2: the service time counts only for the managers who met the requirements of the plan
  by the entry into force. Whether they did is an input.
* Art. 15 n.º 3: "o número de mandatos previsto no número anterior", but n.º 2 states a number of
  renewals (at most three), not of mandates. Both readings are encoded
  (`defaultMaxMandatesRenewals`, `defaultMaxMandatesLiteral`); see Findings.
* Art. 33 n.º 3 caps fuel and tolls at a quarter of the representation allowance. Non-executive directors get no
  allowance (art. 29 n.º 5), nor do managers who opted under art. 28 n.º 9 above the PM cap (n.º 10); literally their
  cap is 0 (`fuelCap_nonExecutive_zero`). Noted, not a finding: it may well be intended (no car-cost reimbursement
  without an allowance), and the text is consistent.

## Notes
* Art. 22 n.º 9: the declaration to the IGF before taking office is encoded.
* Art. 18 n.os 1, 4 and 5: the content of the contract is recorded as a checklist.
* Art. 39 n.º 2 (pension time counted only until entry into force) and n.º 3 (benefits only after cessation and
  retirement) are encoded as functions of inputs.

## Findings
* Art. 15 n.º 3: depends on the reading. Without a rule in the law or the statutes, «é aplicável o
  número de mandatos previsto no número anterior». But n.º 2 gives no number of mandates: it sets
  «até ao limite máximo de três, o número de renovações consecutivas dos mandatos». The two readings
  give different ceilings (`art15_readings_differ`). The text republished by DL 8/2012 is the same.
  - The three of n.º 2 counts as mandates: the ceiling is 3 mandates, 9 years at the normal term.
    n.º 3 then points to a number that n.º 2 does not give.
  - n.º 3 refers to the limit of n.º 2 as it stands there, in renewals: 3 renewals, so 4 mandates,
    12 years at the normal term. No defect.

## Left out
* Art. 18 n.º 1 c) («Outros objectivos específicos», with no condition) and n.º 3 (revoked).
* The regime of Lei 64/93 to which art. 22 n.os 8 and 9 refer.
* Art. 28 n.os 3-7 (criteria, CRESAP, remuneration committee): organisational.
-/

namespace Law.Acts.DL_71_2007.P007

open Law
open Law.Prazos (addMonths passaFim)

/-! ## Art. 43 — entry into force -/

/-- Publication date of DL 71/2007 (Diário da República n.º 61/2007, Série I de 2007-03-27). -/
def publication : Date := ⟨2007, 3, 27⟩

/-- Source: DL 71/2007 [corpo] art. 43 (vigor 1900-01-01). The decree enters into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: DL 71/2007 [corpo] art. 43 (vigor 1900-01-01). Art. 37 enters into force on the day after publication. -/
def entryIntoForceArt37 : Date := publication.addDays 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2007, 5, 26⟩ := by decide +kernel
theorem entryIntoForceArt37_eq : entryIntoForceArt37 = ⟨2007, 3, 28⟩ := by decide +kernel

/-! ## Art. 15 — mandates -/

/-- Source: DL 71/2007 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Normal length of a mandate, in years ("em regra"). -/
def normalMandateYears : Nat := 3

/-- Source: DL 71/2007 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Statutory ceiling on consecutive renewals. -/
def maxRenewalsCeiling : Nat := 3

/-- Source: DL 71/2007 [corpo] art. 15 n.º 2 (vigor 1900-01-01). A number of consecutive renewals fixed by law or
statutes is admissible only up to three. -/
def renewalsFixedValid (n : Nat) : Bool := n ≤ maxRenewalsCeiling

/-- Source: DL 71/2007 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Default (no legal or statutory rule), reading "the
number of n.º 2" as three renewals: maximum consecutive mandates = 1 + 3. -/
def defaultMaxMandatesRenewals : Nat := 1 + maxRenewalsCeiling

/-- Source: DL 71/2007 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Default, literal reading "número de mandatos": three
consecutive mandates. -/
def defaultMaxMandatesLiteral : Nat := maxRenewalsCeiling

/-- Source: DL 71/2007 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Maximum consecutive mandates in the same company
given the number of renewals fixed (`none` = no legal or statutory rule, n.º 3, renewals reading). -/
def maxConsecutiveMandates (fixed : Option Nat) : Nat :=
  match fixed with
  | some n => 1 + min n maxRenewalsCeiling
  | none => defaultMaxMandatesRenewals

/-- Finding that depends on the reading: if art. 15 n.º 3 counts mandates, the default ceiling is 9
consecutive years at the normal term, by a number that n.º 2 does not give. If it takes the limit of
n.º 2 in renewals, the ceiling is 12 years and there is no defect. -/
theorem art15_readings_differ :
    defaultMaxMandatesRenewals = 4 ∧ defaultMaxMandatesLiteral = 3 ∧
    defaultMaxMandatesRenewals * normalMandateYears = 12 ∧
    defaultMaxMandatesLiteral * normalMandateYears = 9 := by decide

/-- Under the renewals reading, the default equals the most permissive statutory choice. -/
theorem default_is_ceiling (f : Option Nat) : maxConsecutiveMandates f ≤ maxConsecutiveMandates none := by
  cases f <;> simp [maxConsecutiveMandates, defaultMaxMandatesRenewals, maxRenewalsCeiling] <;> omega

/-! ## Art. 18 — management contract -/

/-- Source: DL 71/2007 [corpo] art. 18 n.º 2 (vigor 2012-01-19). Deadline in months from designation. -/
def contractDeadlineMonths : Nat := 3

/-- Source: DL 71/2007 [corpo] art. 18 n.º 2 (vigor 2012-01-19). Last day to sign the management
contract, or the next working day. -/
def contractDeadline (designation : Date) : Date :=
  passaFim (addMonths designation contractDeadlineMonths)

/-- Designated on Monday, 15 December 2025: the three months end on Sunday, 15 March 2026, and the
contract may still be signed on the 16th. -/
example : contractDeadline ⟨2025, 12, 15⟩ = ⟨2026, 3, 16⟩ := by decide +kernel

/-- Contents and parties of a management contract (art. 18 n.os 1, 2, 4, 5). -/
structure ManagementContract where
  /-- n.º 1 a): objective, quantified, annually measurable targets. -/
  measurableTargets : Bool
  /-- n.º 1 b): efficiency parameters. -/
  efficiencyParams : Bool
  /-- n.º 1 d): elements of art. 30 n.º 1. -/
  art30Elements : Bool
  /-- n.º 4: a specific indemnity or compensation for cessation of functions. -/
  specificSeveranceRegime : Bool
  /-- n.º 4: a clause contrary to art. 26. -/
  contraryToArt26 : Bool
  /-- n.º 5: express dismissal on negative performance evaluation. -/
  dismissalOnNegativeEvaluation : Bool
  /-- n.º 2: signed by the manager, the holders of the shareholder function and the member of the
  Government for the sector. -/
  rightParties : Bool

/-- Source: DL 71/2007 [corpo] art. 18 n.os 1, 2, 4, 5 (vigor 2012-01-19). The contract has the
mandatory content and the right parties, and none of the forbidden clauses. -/
def contractContentLawful (c : ManagementContract) : Bool :=
  c.measurableTargets && c.efficiencyParams && c.art30Elements &&
  !c.specificSeveranceRegime && !c.contraryToArt26 && c.dismissalOnNegativeEvaluation &&
  c.rightParties

/-- Source: DL 71/2007 [corpo] art. 18 n.º 2 (vigor 2012-01-19). The appointment is null when the contract was not
signed within three months of designation (`signed = none`: not signed; `today` is the date of assessment). -/
def appointmentNull (designation today : Date) (signed : Option Date) : Bool :=
  decide (contractDeadline designation < today) &&
    match signed with
    | some s => decide (contractDeadline designation < s)
    | none => true

/-- A contract dated 1 April 2026, out of time, does not make the appointment null on 1 March: the
period is still running. On the 17th it is null. -/
example : appointmentNull ⟨2025, 12, 15⟩ ⟨2026, 3, 1⟩ (some ⟨2026, 4, 1⟩) = false ∧
    appointmentNull ⟨2025, 12, 15⟩ ⟨2026, 3, 17⟩ (some ⟨2026, 4, 1⟩) = true ∧
    appointmentNull ⟨2025, 12, 15⟩ ⟨2026, 3, 17⟩ (some ⟨2026, 3, 16⟩) = false := by
  decide +kernel

/-- Signing on the last day keeps the appointment valid. -/
theorem sign_on_deadline_ok (d t : Date) :
    appointmentNull d t (some (contractDeadline d)) = false := by
  have h : ¬ contractDeadline d < contractDeadline d := Nat.lt_irrefl _
  simp [appointmentNull, h]

example : contractDeadline ⟨2023, 11, 30⟩ = ⟨2024, 2, 29⟩ := by decide +kernel

/-! ## Art. 22 — incompatibilities and impediments -/

/-- Role of the person in the public company (art. 22 n.os 1-3). -/
inductive Role where
  | executive
  | nonExecutive
  /-- member of the board of the general meeting, who is not a manager -/
  | generalMeetingBoard
  deriving DecidableEq

/-- Functions held elsewhere by that person. -/
structure OtherRole where
  /-- n.º 1: management post in the direct/indirect State administration or an independent regulator. -/
  stateManagementPost : Bool
  /-- n.º 1: held by inherence ("regime de inerência"). -/
  byInherence : Bool
  /-- n.º 2: any other activity in the same company. -/
  sameCompany : Bool
  /-- n.º 3: activity in a competing private company in the same sector. -/
  competingPrivate : Bool

/-- Source: DL 71/2007 [corpo] art. 22 n.os 1-3 (vigor 2012-01-19). The other role is incompatible
with the office. The members of the boards of general meetings appear only in n.º 3. -/
def incompatible (role : Role) (r : OtherRole) : Bool :=
  match role with
  | .executive => r.stateManagementPost && !r.byInherence
  | .nonExecutive =>
    (r.stateManagementPost && !r.byInherence) || r.sameCompany || r.competingPrivate
  | .generalMeetingBoard => r.competingPrivate

/-- Designation of an SEE non-executive manager to another public-sector company (art. 22 n.os 4-5). -/
structure CrossDesignation where
  /-- n.º 5: the target is a company of art. 20 n.º 4 (parent or dominated company). -/
  art20n4Company : Bool
  /-- n.º 4: specially grounded on need or convenience. -/
  speciallyGrounded : Bool
  /-- n.º 4: designation in the regional or local business sector. -/
  regionalOrLocal : Bool
  /-- n.º 4: authorisation of the Finance member and of the sector member of the current company. -/
  ministerialAuthorisation : Bool

/-- Source: DL 71/2007 [corpo] art. 22 n.os 4-5 (vigor 2012-01-19). Lawfulness of the designation. -/
def crossDesignationLawful (c : CrossDesignation) : Bool :=
  c.art20n4Company || (c.speciallyGrounded && (!c.regionalOrLocal || c.ministerialAuthorisation))

/-- Source: DL 71/2007 [corpo] art. 22 n.º 6 (vigor 2012-01-19). During the mandate, no labour or service contract to
apply after cessation may be signed with the companies of n.os 2-4. -/
def postMandateContractForbidden (duringMandate effectiveAfterCessation withN2to4Company : Bool) : Bool :=
  duringMandate && effectiveAfterCessation && withN2to4Company

/-- Relation between the manager and the person with an interest in a deliberation (art. 22 n.º 7). -/
inductive Relation where
  | self
  | representedOrManagedBusiness
  | spouse
  /-- kinship or affinity in the direct line, any degree -/
  | directLine (degree : Nat)
  /-- kinship or affinity in the collateral line -/
  | collateral (degree : Nat)
  | commonHousehold
  | other

/-- Source: DL 71/2007 [corpo] art. 22 n.º 7 (vigor 2012-01-19). The relation triggers the impediment. -/
def relationCovered : Relation → Bool
  | .self | .representedOrManagedBusiness | .spouse | .commonHousehold => true
  | .directLine _ => true
  | .collateral g => g ≤ 2
  | .other => false

/-- Source: DL 71/2007 [corpo] art. 22 n.º 7 (vigor 2012-01-19). The manager must declare himself impeded. -/
def mustDeclareImpeded (hasInterest : Bool) (r : Relation) : Bool := hasInterest && relationCovered r

/-- Source: DL 71/2007 [corpo] art. 22 n.º 9 (vigor 2012-01-19). Before taking office the manager must have declared
in writing to the IGF all holdings and patrimonial interests. -/
def mayTakeOffice (declaredToIGF : Bool) : Bool := declaredToIGF

theorem cousin_not_covered : relationCovered (.collateral 4) = false := by decide

/-! ## Art. 26 — free dismissal and indemnity -/

/-- Source: DL 71/2007 [corpo] art. 26 n.º 3 (vigor 2012-01-19). Minimum consecutive months of service. -/
def minMonthsServed : Nat := 12

/-- Source: DL 71/2007 [corpo] art. 26 n.º 3 (vigor 2012-01-19). Cap on indemnity months. -/
def maxIndemnityMonths : Nat := 12

/-- Source: DL 71/2007 [corpo] art. 26 n.º 3 (vigor 2012-01-19). Months of base salary due on free dismissal. -/
def indemnityMonths (monthsServed monthsLeft : Nat) : Nat :=
  if minMonthsServed ≤ monthsServed then min monthsLeft maxIndemnityMonths else 0

/-- Source: DL 71/2007 [corpo] art. 26 n.os 3-4 (vigor 2012-01-19). Indemnity for free dismissal. `otherSalary`:
`some v` if within the indemnity period the manager returns to / accepts a post in the public administrative or
business sector (or returns to the post of origin), `v` being the salary of origin or the new salary; the indemnity is
then reduced to the difference. -/
def indemnity (base : Cents) (monthsServed monthsLeft : Nat) (otherSalary : Option Cents) : Cents :=
  let k : Int := indemnityMonths monthsServed monthsLeft
  match otherSalary with
  | none => k * base
  | some v => k * max 0 (base - v)

/-- Cliff: 11 months of service give nothing, 12 give up to 12 months of salary. -/
theorem indemnity_cliff (base : Cents) (left : Nat) (h : 12 ≤ left) :
    indemnity base 11 left none = 0 ∧ indemnity base 12 left none = 12 * base := by
  simp [indemnity, indemnityMonths, minMonthsServed, maxIndemnityMonths, Nat.min_eq_right h]

/-- The indemnity never exceeds 12 monthly base salaries (salaries non-negative). -/
theorem indemnity_le (base : Cents) (hb : 0 ≤ base) (s l : Nat) (o : Option Cents)
    (ho : ∀ v, o = some v → 0 ≤ v) :
    indemnity base s l o ≤ 12 * base := by
  have hk : (indemnityMonths s l : Int) ≤ 12 := by
    unfold indemnityMonths minMonthsServed maxIndemnityMonths; split <;> omega
  have hk0 : (0 : Int) ≤ indemnityMonths s l := by omega
  cases o with
  | none => simp only [indemnity]; exact Int.mul_le_mul_of_nonneg_right hk hb
  | some v =>
    simp only [indemnity]
    have hv := ho v rfl
    unfold Cents at *
    have h1 : max 0 (base - v) ≤ base := Int.max_le.mpr ⟨hb, by omega⟩
    calc (indemnityMonths s l : Int) * max 0 (base - v)
        ≤ (indemnityMonths s l : Int) * base := Int.mul_le_mul_of_nonneg_left h1 hk0
      _ ≤ 12 * base := Int.mul_le_mul_of_nonneg_right hk hb

/-! ## Art. 28 — remuneration -/

/-- Source: DL 71/2007 [corpo] art. 28 n.º 2 (vigor 2022-07-20). Representation allowance rate: 40 % (milli-percent). -/
def allowanceRate : Rate := 40000

/-- Source: DL 71/2007 [corpo] art. 28 n.º 2 (vigor 2022-07-20). Number of allowance payments per year. -/
def allowancePaymentsPerYear : Nat := 12

/-- How the monthly salary is set (art. 28 n.os 1, 8, 9). -/
inductive SalaryBasis where
  /-- n.º 1: salary as public manager. -/
  | manager
  /-- n.º 8: option for the salary of origin, authorised in the designation act. -/
  | origin (authorisedInDesignation : Bool)
  /-- n.º 9: option for the updated average of the last three years. -/
  | average (art16or17 marketCompanyInCompetition financeAuthorisation publishedDispatch : Bool)

/-- Source: DL 71/2007 [corpo] art. 28 n.os 1, 8, 9 (vigor 2022-07-20). Lawfulness of a monthly salary `v`.
`pm`: monthly salary of the Prime Minister; `avg3`: average of the last three years updated by the CPI. -/
def salaryLawful (pm avg3 v : Cents) : SalaryBasis → Bool
  | .manager => decide (v ≤ pm)
  | .origin auth => auth && decide (v ≤ pm)
  | .average a b c d => a && b && c && d && decide (v ≤ avg3)

/-- Source: DL 71/2007 [corpo] art. 28 n.os 2, 10 (vigor 2022-07-20). Monthly representation allowance, exact, in
units of 10⁻⁵ cent (40 % of the salary); zero under the n.º 9 option when the salary exceeds the PM's. -/
def allowance (pm v : Cents) (basis : SalaryBasis) : Int :=
  match basis with
  | .average .. => if v > pm then 0 else scaled v allowanceRate
  | _ => scaled v allowanceRate

/-- Under the n.º 9 option, crossing the PM cap by one cent loses the whole allowance. -/
theorem allowance_cliff (pm : Cents) (a b c d : Bool) :
    allowance pm pm (.average a b c d) = pm * 40000 ∧
    allowance pm (pm + 1) (.average a b c d) = 0 := by
  simp only [allowance, scaled, allowanceRate]
  unfold Cents at *
  constructor
  · rw [if_neg (by omega)]
  · rw [if_pos (by omega)]

/-! ## Art. 29 — non-executive directors -/

/-- Source: DL 71/2007 [corpo] art. 29 n.os 1-4 (vigor 2021-03-23). Cap on a non-executive's pay as a fraction
`num/den` of the executives' fixed pay. `financial`: financial company (RGICSF art. 6); `committee`: effective
participation in monitoring committees (cap on global pay); `nonExecChair`: non-executive chair of the board. -/
def nonExecCapFraction (financial committee nonExecChair : Bool) : Nat × Nat :=
  if financial && nonExecChair then (3, 4)
  else if financial then (if committee then (3, 4) else (1, 2))
  else (if committee then (1, 3) else (1, 4))

/-- Source: DL 71/2007 [corpo] art. 29 n.os 1-4 (vigor 2021-03-23). The non-executive pay `p` respects the cap
relative to the executives' fixed pay `e`. -/
def nonExecPayLawful (financial committee nonExecChair : Bool) (e p : Cents) : Bool :=
  let f := nonExecCapFraction financial committee nonExecChair
  decide (p * f.2 ≤ e * f.1)

/-- Source: DL 71/2007 [corpo] art. 29 n.º 5 (vigor 2021-03-23). Non-executives receive no representation allowance. -/
def nonExecAllowance : Int := 0

/-- The cap never exceeds three quarters of the executives' fixed pay, and is never below a quarter. -/
theorem nonExecCap_bounds (f c n : Bool) :
    let r := nonExecCapFraction f c n
    r.1 * 4 ≤ 3 * r.2 ∧ r.2 ≤ 4 * r.1 := by
  cases f <;> cases c <;> cases n <;> decide

/-! ## Art. 32 — cards, representation expenses, communications -/

/-- Source: DL 71/2007 [corpo] art. 32 n.os 1-2 (vigor 2012-01-19). Payment cards for company expenses and
reimbursement of personal representation expenses are both forbidden. -/
def expenseLawful (usesPaymentCard reimbursesPersonalRepresentation : Bool) : Bool :=
  !usesPaymentCard && !reimbursesPersonalRepresentation

/-- Source: DL 71/2007 [corpo] art. 32 n.º 4 (vigor 2012-01-19). The communications cap fixed under n.º 3 may not
exceed the sum of the home and mobile telephone values for 1st-grade senior directors. -/
def commsCapLawful (homePhoneDir1 mobileDir1 cap : Cents) : Bool := decide (cap ≤ homePhoneDir1 + mobileDir1)

/-- Source: DL 71/2007 [corpo] art. 32 n.º 3 (vigor 2012-01-19). Communication expenses within the cap fixed. -/
def commsWithinCap (cap spent : Cents) : Bool := decide (spent ≤ cap)

/-! ## Art. 33 — service cars -/

/-- Source: DL 71/2007 [corpo] art. 33 n.º 3 (vigor 2012-01-19). Monthly fuel and tolls cap: a quarter of the monthly
representation allowance (same units as `allowance`, 10⁻⁵ cent; division exact up to rounding down). -/
def fuelCap (allowanceAmount : Int) : Int := allowanceAmount / 4

/-- Source: DL 71/2007 [corpo] art. 33 n.º 4 (vigor 2012-01-19). No purchase option on the service car. -/
def carPurchaseOptionAllowed : Bool := false

/-- For a manager with the normal allowance, the fuel cap is 10 % of the salary. -/
theorem fuelCap_manager (pm v : Cents) : fuelCap (allowance pm v .manager) = v * 10000 := by
  simp only [fuelCap, allowance, scaled, allowanceRate]
  omega

/-- Non-executives have no allowance, hence a zero fuel cap. -/
theorem fuelCap_nonExecutive_zero : fuelCap nonExecAllowance = 0 := by decide

/-! ## Art. 39 — immediate application -/

/-- Source: DL 71/2007 [corpo] art. 39 n.º 1 (vigor 1900-01-01). The decree applies to mandates in progress. -/
def appliesToMandate (mandateEnd : Date) : Bool := decide (entryIntoForce ≤ mandateEnd)

/-- Source: DL 71/2007 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Service time counted for a
suppressed complementary pension plan: only the effective service up to entry into force (days), and
only for who met the requirements of the plan by then (`metRequirements`). -/
def countablePensionDays (metRequirements : Bool) (start today : Date) : Nat :=
  if metRequirements then min today.toDays entryIntoForce.toDays - start.toDays else 0

/-- In office since 1 January 2006: 510 days until the entry into force, or none without the
requirements. -/
example : countablePensionDays true ⟨2006, 1, 1⟩ ⟨2010, 1, 1⟩ = 510 ∧
    countablePensionDays false ⟨2006, 1, 1⟩ ⟨2010, 1, 1⟩ = 0 := by decide +kernel

/-- Source: DL 71/2007 [corpo] art. 39 n.º 3 (vigor 1900-01-01). Complementary benefits are payable only after
cessation as manager and once the general retirement requirements are met and retirement takes place. -/
def complementaryBenefitPayable (ceased generalRequirements retired : Bool) : Bool :=
  ceased && generalRequirements && retired

/-- Source: DL 71/2007 [corpo] art. 39 n.º 4 (vigor 1900-01-01). Deadline to end an incompatibility or cumulation. -/
def incompatibilityDeadline : Date := passaFim (addMonths entryIntoForce 12)

/-- Source: DL 71/2007 [corpo] art. 39 n.os 4-5 (vigor 1900-01-01). Must the mandate cease on `today`, and the
indemnity due if it does (none, n.º 5). -/
def mustCeaseMandate (incompatibilityPersists : Bool) (today : Date) : Bool :=
  incompatibilityPersists && decide (incompatibilityDeadline < today)

/-- Source: DL 71/2007 [corpo] art. 39 n.º 5 (vigor 1900-01-01). Cessation under n.º 4 gives no indemnity. -/
def indemnityOnArt39Cessation : Cents := 0

theorem incompatibilityDeadline_eq : incompatibilityDeadline = ⟨2008, 5, 26⟩ := by decide +kernel

/-! ## Art. 41 — statutes -/

/-- Source: DL 71/2007 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Deadline to revise contrary statutes. -/
def statutesDeadline : Date := passaFim (addMonths entryIntoForce 6)

/-- Source: DL 71/2007 [corpo] art. 41 n.º 2 (vigor 1900-01-01). The decree prevails over an unrevised contrary
statute after the deadline, save special sectoral legislation. -/
def decreePrevails (statuteRevised specialSectoralLaw : Bool) (today : Date) : Bool :=
  !statuteRevised && !specialSectoralLaw && decide (statutesDeadline < today)

theorem statutesDeadline_eq : statutesDeadline = ⟨2007, 11, 26⟩ := by decide +kernel

end Law.Acts.DL_71_2007.P007
