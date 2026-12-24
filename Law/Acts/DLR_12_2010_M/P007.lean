import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Estatuto do Gestor Público da Região Autónoma da Madeira (DLR 12/2010/M), batch 007

## Articles formalized
10 (length and renewals of mandates), 12 (management contract: mandatory, content, three-month deadline, nullity of
the appointment, no specific indemnity, dismissal on negative evaluation), 16 (incompatibilities and impediments),
21 (cessation by mere convenience and its indemnity), 23 (remuneration: cap, representation allowance, non-executive
caps, options for the salary of origin / three-year average), 24-A (payment cards, representation expenses,
communications, service cars and fuel), 30 (application: new designations, one-year deadline for incompatibilities,
pension time, complementary benefits, no indemnity), 33 (entry into force).

## Modelling choices and readings
* Money in cents (`Cents`); fractions of a salary are compared by cross-multiplication, so caps are exact.
* Values set by other instruments are parameters: the monthly salary of the President of the Regional Government
  (art. 23 n.º 1), the updated average remuneration of the last three years (art. 23 n.º 10), the global
  communications value for 1st-grade senior directors (art. 24-A n.º 4), the caps fixed under art. 24-A n.º 3.
* Judgment calls and authorisations are `Bool` inputs ("especial fundamentação", "tenha interesse", whether the
  company is a market company in competition, authorisations of the Government members).
* Art. 21 n.º 2: "12 meses seguidos" counted in whole months; the indemnity is the base salary for the whole months
  left in the mandate, capped at 12. N.º 3: reduced, per month, to the positive part of the difference between the
  manager's salary and the salary of origin / new salary. N.º 4 extends this to dissolution by mere convenience.
* Art. 33: 60 days counted from publication (2010-08-05) as nominal days, giving 2010-10-04. Art. 30 n.º 2: the
  one-year deadline is read as running from the entry into force (the text gives no other start) -> 2011-10-04.
* Art. 12 n.º 4: three months from the designation (month arithmetic, day clamped to month end).
* Arts. 12 n.º 4 and 30 n.º 2: the end of the period on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e)), `passaFim`. The holidays are the national ones: those of
  Madeira (1 July and 26 December) are left out, and an end on one of them would pass too.
* Art. 30 n.º 3: the service time counts only for the managers who met the requirements of the plan
  by the entry into force. Whether they did is an input.
* Art. 24-A n.º 5 caps fuel at a quarter of the representation allowance. Non-executives get no allowance
  (art. 23 n.º 6), nor do managers who opted under art. 23 n.º 10 above the President's salary (n.º 12); literally their
  fuel cap is 0 (`fuelCap_nonExecutive_zero`, `fuelCap_option10_above_zero`). Noted, not a finding: consistent and
  plausibly intended. The same structure exists in DL 71/2007 art. 28 n.os 2, 10.

## Comparison with DL 71/2007 (national statute; articles read from the DB in this session)
* Art. 10 reproduces DL 71/2007 art. 15 verbatim in substance, including the wording
  «número de mandatos» of n.º 3.
* Art. 21 n.º 3 reduces the indemnity only when the new post is in the public sector "da Região Autónoma da Madeira";
  DL 71/2007 art. 26 n.º 4 covers any public administrative or business sector. `regional_reduction_narrower` shows a
  manager who takes a national public post keeps the full regional indemnity while the national rule would reduce it.
  Recorded as a note (the narrowing follows the regional scope of the decree), not as a finding.

## Notes
* Art. 21 n.º 4 points to "n.º 4 do artigo 28.º" of DLR 13/2010/M; the DB marks that article as revoked. The rule of
  art. 21 n.º 4 (n.os 2-3 also apply to dissolution by mere convenience) is still encoded; whether that dissolution
  power survives elsewhere is outside this batch.
* Art. 23 n.º 10 says "membro do Governo responsável pela área das finanças" without "Regional" (drafting slip,
  harmless): the authorisation is an input.
* Art. 16 n.º 6 and n.º 8 refer to Lei 64/93 for the rest of the regime; only the written communication to the
  Inspeção Regional de Finanças before taking office is encoded. Art. 23 n.º 3 and art. 24-A n.os 3-4, 7 (who fixes
  the caps, by reference to orientations) are organisational and only the resulting caps are inputs.

## Findings
* `art10_readings_differ` (depends on the reading): in the absence of a legal or statutory rule,
  art. 10 n.º 3 applies «o número de mandatos previstos no número anterior», but n.º 2 only fixes a
  number of renewals, «até ao limite máximo de três». If the three of n.º 2 is taken as a number of
  mandates, as n.º 3 says, the default ceiling is 3 consecutive mandates (9 years at the normal
  term; `defaultMaxMandatesLiteral`), one fewer than n.º 2 lets the law or the statutes allow. If
  n.º 3 takes it as the number of renewals that n.º 2 does fix, the default ceiling is 4 mandates
  (12 years; `defaultMaxMandatesRenewals`), the same as that of n.º 2, and the defect disappears.

## Left out
Art. 21 n.º 1 (who ends the mandate, at any time) and the revoked numbers (arts. 12 n.º 2, 16 n.º 7
and 23 n.os 7, 9 and 11), besides what the notes say of arts. 16, 23 and 24-A.
-/

namespace Law.Acts.DLR_12_2010_M.P007

open Law
open Law.Prazos (addMonths passaFim)

/-! ## Art. 33 — entry into force -/

/-- Publication date of DLR 12/2010/M (Diário da República n.º 151/2010, Série I de 2010-08-05). -/
def publication : Date := ⟨2010, 8, 5⟩

/-- Source: DLR 12/2010/M [corpo] art. 33 (vigor 1900-01-01). The decree enters into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_eq : entryIntoForce = ⟨2010, 10, 4⟩ := by decide +kernel

/-! ## Art. 10 — mandates -/

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 1 (vigor 2014-02-01). Normal length of a mandate in years ("em regra"). -/
def normalMandateYears : Nat := 3

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 2 (vigor 2014-02-01). Ceiling on consecutive renewals in the same
public company. -/
def maxRenewalsCeiling : Nat := 3

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 2 (vigor 2014-02-01). A number of renewals fixed by law or statutes is
admissible only up to three. -/
def renewalsFixedValid (n : Nat) : Bool := n ≤ maxRenewalsCeiling

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 3 (vigor 2014-02-01). Default, reading n.º 2 as three renewals:
1 + 3 consecutive mandates. -/
def defaultMaxMandatesRenewals : Nat := 1 + maxRenewalsCeiling

/-- Source: DLR 12/2010/M [corpo] art. 10 n.º 3 (vigor 2014-02-01). Default, literal reading "número de mandatos":
three consecutive mandates. -/
def defaultMaxMandatesLiteral : Nat := maxRenewalsCeiling

/-- Source: DLR 12/2010/M [corpo] art. 10 n.os 2-3 (vigor 2014-02-01). Maximum consecutive mandates given the number
of renewals fixed by law or statutes (`none`: no such rule, n.º 3, renewals reading). -/
def maxConsecutiveMandates (fixed : Option Nat) : Nat :=
  match fixed with
  | some n => 1 + min n maxRenewalsCeiling
  | none => defaultMaxMandatesRenewals

/-- Finding (depends on the reading): art. 10 n.º 3 gives 3 mandates (9 years at the normal term) if
the three of n.º 2 is taken as a number of mandates, and 4 (12 years) if it is taken as the number
of renewals that n.º 2 fixes. Only the first departs from the ceiling of n.º 2. -/
theorem art10_readings_differ :
    defaultMaxMandatesRenewals = 4 ∧ defaultMaxMandatesLiteral = 3 ∧
    defaultMaxMandatesRenewals * normalMandateYears = 12 ∧
    defaultMaxMandatesLiteral * normalMandateYears = 9 := by decide

/-- Under the renewals reading, the default equals the most permissive statutory choice. -/
theorem default_is_ceiling (f : Option Nat) : maxConsecutiveMandates f ≤ maxConsecutiveMandates none := by
  cases f <;> simp [maxConsecutiveMandates, defaultMaxMandatesRenewals, maxRenewalsCeiling] <;> omega

/-! ## Art. 12 — management contract -/

/-- Source: DLR 12/2010/M [corpo] art. 12 n.º 4 (vigor 2014-02-01). Deadline in months from the designation. -/
def contractDeadlineMonths : Nat := 3

/-- Source: DLR 12/2010/M [corpo] art. 12 n.º 4 (vigor 2014-02-01). Last day to sign the management
contract, or the next working day. -/
def contractDeadline (designation : Date) : Date :=
  passaFim (addMonths designation contractDeadlineMonths)

/-- Designated on Monday, 15 December 2025: the three months end on Sunday, 15 March 2026, and the
contract may still be signed on the 16th. -/
example : contractDeadline ⟨2025, 12, 15⟩ = ⟨2026, 3, 16⟩ := by decide +kernel

/-- Contents of a management contract (art. 12 n.os 3, 5, 6). -/
structure ManagementContract where
  /-- n.º 3 a): objective, quantified, annually measurable targets implementing the orientations. -/
  measurableTargets : Bool
  /-- n.º 3 b): efficiency parameters. -/
  efficiencyParams : Bool
  /-- n.º 3 d): the elements of art. 24 n.º 2. -/
  art24Elements : Bool
  /-- n.º 5: a specific indemnity or compensation regime for cessation, or a clause contrary to art. 21. -/
  specificCessationRegime : Bool
  /-- n.º 6: express provision for dismissal on negative performance evaluation. -/
  dismissalOnNegativeEvaluation : Bool
  /-- Parties (n.º 4): the manager, the shareholder function holders and the Region (finance + sector members). -/
  rightParties : Bool

/-- Source: DLR 12/2010/M [corpo] art. 12 n.os 3-6 (vigor 2014-02-01). The contract has the mandatory content, the
right parties, and no forbidden cessation clause. -/
def contractConforms (c : ManagementContract) : Bool :=
  c.measurableTargets && c.efficiencyParams && c.art24Elements && !c.specificCessationRegime &&
    c.dismissalOnNegativeEvaluation && c.rightParties

/-- Source: DLR 12/2010/M [corpo] art. 12 n.os 1, 4 (vigor 2014-02-01). The appointment act is null when, on `today`,
the contract (mandatory under n.º 1) was not signed within three months of the designation. `signed`: signature date. -/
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

/-- A designation on 30 November must be followed by a contract by 28 February (non-leap year). -/
example : contractDeadline ⟨2025, 11, 30⟩ = ⟨2026, 2, 28⟩ := by decide +kernel

/-! ## Art. 16 — incompatibilities and impediments -/

/-- Role of the person (art. 16). -/
inductive Role where
  | executive
  | nonExecutive
  | generalMeetingBoard
  deriving DecidableEq

/-- Source: DLR 12/2010/M [corpo] art. 16 n.os 1-2, 9 (vigor 2014-02-01). Whether another activity is incompatible.
`directorInAdmin`: management post in State / Region direct or indirect administration or an independent regulator;
`byInherence`: exercised by inherence; `sameCompany`, `competitorPrivate`: other activity in the same company or in a
competing private company of the same sector. -/
def incompatible (r : Role) (directorInAdmin byInherence sameCompany competitorPrivate : Bool) : Bool :=
  match r with
  | .executive => directorInAdmin && !byInherence
  | .nonExecutive => (directorInAdmin && !byInherence) || sameCompany || competitorPrivate
  | .generalMeetingBoard => competitorPrivate

/-- Source: DLR 12/2010/M [corpo] art. 16 n.º 3 (vigor 2014-02-01). Lawfulness of designating a manager to the
management or supervisory body of another company of the regional public business sector: allowed only for unpaid
functions in the mother / dominated company (a), or exceptionally, specially justified and authorised by the finance
and sector members of the Regional Government (b). -/
def otherSpeDesignationLawful (unpaidInGroup specialJustification authorised : Bool) : Bool :=
  unpaidInGroup || (specialJustification && authorised)

/-- Source: DLR 12/2010/M [corpo] art. 16 n.º 4 (vigor 2014-02-01). A labour or service contract concluded during the
mandate with a company of n.os 2-3, to take effect after cessation, is null. -/
def postMandateContractNull (concludedDuringMandate effectiveAfterCessation withCoveredCompany : Bool) : Bool :=
  concludedDuringMandate && effectiveAfterCessation && withCoveredCompany

/-- Relationship of the interested person to the manager (art. 16 n.º 5). -/
inductive Relation where
  | self
  | represented
  | spouse
  | straightLine (degree : Nat)
  | collateral (degree : Nat)
  | commonHousehold
  | other

/-- Source: DLR 12/2010/M [corpo] art. 16 n.º 5 (vigor 2014-02-01). Relations triggering the impediment: self,
representation / business management, spouse, relatives or in-laws in the straight line, up to the 2nd degree in the
collateral line, common household. -/
def relationCovered : Relation → Bool
  | .self | .represented | .spouse | .commonHousehold => true
  | .straightLine _ => true
  | .collateral d => decide (d ≤ 2)
  | .other => false

/-- Source: DLR 12/2010/M [corpo] art. 16 n.º 5 (vigor 2014-02-01). The manager must declare himself impeded. -/
def mustDeclareImpediment (interested : Bool) (rel : Relation) : Bool := interested && relationCovered rel

/-- Source: DLR 12/2010/M [corpo] art. 16 n.º 8 (vigor 2014-02-01). Before taking office the manager communicates in
writing to the Inspeção Regional de Finanças all holdings and patrimonial interests. -/
def mayTakeOffice (communicatedToIRF : Bool) : Bool := communicatedToIRF

theorem cousin_not_covered : relationCovered (.collateral 4) = false := by decide

/-- Executives are not barred from competing private companies by n.º 2 (it reaches non-executives only), whereas
members of the general meeting board are (n.º 9). -/
theorem competitor_only_nonexec_and_board :
    incompatible .executive false false false true = false ∧
    incompatible .nonExecutive false false false true = true ∧
    incompatible .generalMeetingBoard false false false true = true := by decide

/-! ## Art. 21 — cessation by mere convenience -/

/-- Source: DLR 12/2010/M [corpo] art. 21 n.º 2 (vigor 2014-02-01). Minimum consecutive months of service. -/
def minMonthsServed : Nat := 12

/-- Source: DLR 12/2010/M [corpo] art. 21 n.º 2 (vigor 2014-02-01). Cap on indemnity months. -/
def maxIndemnityMonths : Nat := 12

/-- Source: DLR 12/2010/M [corpo] art. 21 n.os 2, 4 (vigor 2014-02-01). Months of base salary due on cessation (or
dissolution) by mere convenience. -/
def indemnityMonths (monthsServed monthsLeft : Nat) : Nat :=
  if minMonthsServed ≤ monthsServed then min monthsLeft maxIndemnityMonths else 0

/-- Where the manager goes within the indemnity period (art. 21 n.º 3). -/
inductive Afterwards where
  /-- No public post. -/
  | none
  /-- Post in the public administrative or business sector of the Region, or return to the post of origin
  (commission of service / assignment), with salary `v`. -/
  | regionalOrOrigin (v : Cents)
  /-- Post in another public sector (e.g. national) that is not the post of origin, with salary `v`. -/
  | otherPublic (v : Cents)

/-- Source: DLR 12/2010/M [corpo] art. 21 n.os 2-4 (vigor 2014-02-01). Indemnity, reduced under n.º 3 to the monthly
difference between the manager's salary and the salary of origin / new salary. -/
def indemnity (base : Cents) (monthsServed monthsLeft : Nat) : Afterwards → Cents
  | .none | .otherPublic _ => (indemnityMonths monthsServed monthsLeft : Int) * base
  | .regionalOrOrigin v => (indemnityMonths monthsServed monthsLeft : Int) * max 0 (base - v)

/-- Source: DL 71/2007 [corpo] art. 26 n.os 3-4 (vigor 2012-01-19). National rule, for comparison: the reduction
applies to any post in the public administrative or business sector (not only the Region's). -/
def nationalIndemnity (base : Cents) (monthsServed monthsLeft : Nat) : Afterwards → Cents
  | .none => (indemnityMonths monthsServed monthsLeft : Int) * base
  | .regionalOrOrigin v | .otherPublic v => (indemnityMonths monthsServed monthsLeft : Int) * max 0 (base - v)

/-- Cliff: 11 months of service give nothing, 12 give up to 12 months of salary. -/
theorem indemnity_cliff (base : Cents) (left : Nat) (h : 12 ≤ left) :
    indemnity base 11 left .none = 0 ∧ indemnity base 12 left .none = 12 * base := by
  simp [indemnity, indemnityMonths, minMonthsServed, maxIndemnityMonths, Nat.min_eq_right h]

/-- A manager dismissed after a year with a year left, who takes a non-regional public post at the same salary, keeps
the full regional indemnity, whereas the national rule would reduce it to zero. -/
theorem regional_reduction_narrower (base : Cents) :
    indemnity base 12 12 (.otherPublic base) = 12 * base ∧
    nationalIndemnity base 12 12 (.otherPublic base) = 0 := by
  simp [indemnity, nationalIndemnity, indemnityMonths, minMonthsServed, maxIndemnityMonths]

/-! ## Art. 23 — remuneration -/

/-- Source: DLR 12/2010/M [corpo] art. 23 n.º 2 (vigor 2021-07-01). Representation allowance: 40 % of the salary. -/
def allowanceRate : Rate := 40000

/-- Source: DLR 12/2010/M [corpo] art. 23 n.º 2 (vigor 2021-07-01). Allowance payments per year. -/
def allowancePaymentsPerYear : Nat := 12

/-- How the monthly salary is set (art. 23 n.os 1, 8, 10). -/
inductive SalaryBasis where
  /-- n.º 1: salary as public manager. -/
  | manager
  /-- n.º 8: option for the salary of origin, authorised in the designation / election act. -/
  | origin (authorisedInDesignation : Bool)
  /-- n.º 10: option for the updated average of the last three years (art. 11 case, market company in competition,
  finance authorisation, reasoned dispatch published in the JORAM). -/
  | average (art11Case marketCompanyInCompetition financeAuthorisation publishedDispatch : Bool)

/-- Source: DLR 12/2010/M [corpo] art. 23 n.os 1, 8, 10 (vigor 2021-07-01). Lawfulness of an executive's monthly
salary `v`. `pres`: monthly salary of the President of the Regional Government; `avg3`: CPI-updated average of the
last three years. -/
def salaryLawful (pres avg3 v : Cents) : SalaryBasis → Bool
  | .manager => decide (v ≤ pres)
  | .origin auth => auth && decide (v ≤ pres)
  | .average a b c d => a && b && c && d && decide (v ≤ avg3)

/-- Source: DLR 12/2010/M [corpo] art. 23 n.os 2, 6, 12 (vigor 2021-07-01). Monthly representation allowance, exact,
in units of 10⁻⁵ cent: 40 % of the salary; none for non-executives (n.º 6); none under the n.º 10 option when the
salary exceeds the President's (n.º 12). -/
def allowance (pres v : Cents) (nonExecutive : Bool) (basis : SalaryBasis) : Int :=
  if nonExecutive then 0 else
  match basis with
  | .average .. => if v > pres then 0 else scaled v allowanceRate
  | _ => scaled v allowanceRate

/-- Source: DLR 12/2010/M [corpo] art. 23 n.os 4-5 (vigor 2021-07-01). A non-executive's fixed pay `fixed` and global
pay `total` (fixed + complement) against the executives' fixed pay `e`: fixed ≤ e/4; a complement only with effective
participation in monitoring committees, and then total ≤ e/3. -/
def nonExecPayLawful (committee : Bool) (e fixed total : Cents) : Bool :=
  decide (fixed * 4 ≤ e) && decide (fixed ≤ total) &&
    (if committee then decide (total * 3 ≤ e) else decide (total = fixed))

/-- Under the n.º 10 option, crossing the President's salary by one cent loses the whole allowance. -/
theorem allowance_cliff (pres : Cents) (a b c d : Bool) :
    allowance pres pres false (.average a b c d) = pres * 40000 ∧
    allowance pres (pres + 1) false (.average a b c d) = 0 := by
  simp only [allowance, scaled, allowanceRate, Bool.false_eq_true, if_false]
  unfold Cents at *
  constructor
  · rw [if_neg (by omega)]
  · rw [if_pos (by omega)]

/-- A non-executive at the n.º 4 ceiling can still receive a committee complement of e/12: the
total e/4 + e/12 = e/3 is lawful (e = 12 k). -/
theorem committee_headroom (k : Int) (hk : 0 ≤ k) :
    nonExecPayLawful true (12 * k) (3 * k) (4 * k) = true := by
  simp only [nonExecPayLawful, if_true, Bool.and_eq_true, decide_eq_true_eq]
  unfold Cents at *
  omega

/-! ## Art. 24-A — cards, expenses, communications, cars -/

/-- Source: DLR 12/2010/M [corpo] art. 24-A n.os 1-2 (vigor 2014-02-01). Payment cards for company expenses and
reimbursement of personal representation expenses are both forbidden. -/
def expenseLawful (usesPaymentCard reimbursesPersonalRepresentation : Bool) : Bool :=
  !usesPaymentCard && !reimbursesPersonalRepresentation

/-- Source: DLR 12/2010/M [corpo] art. 24-A n.º 4 (vigor 2014-02-01). The communications cap fixed under n.º 3 may not
exceed the global value fixed for 1st-grade senior directors of the Public Administration. -/
def commsCapLawful (dir1Global cap : Cents) : Bool := decide (cap ≤ dir1Global)

/-- Source: DLR 12/2010/M [corpo] art. 24-A n.º 3 (vigor 2014-02-01). Expenses within the cap fixed. -/
def withinCap (cap spent : Cents) : Bool := decide (spent ≤ cap)

/-- Source: DLR 12/2010/M [corpo] art. 24-A n.º 5 (vigor 2014-02-01). Monthly fuel cap for service cars: a quarter of
the monthly representation allowance (units of 10⁻⁵ cent, rounded down). -/
def fuelCap (allowanceAmount : Int) : Int := allowanceAmount / 4

/-- Source: DLR 12/2010/M [corpo] art. 24-A n.º 6 (vigor 2014-02-01). No purchase option on the service car. -/
def carPurchaseOptionAllowed : Bool := false

/-- For an executive with the normal allowance, the fuel cap is 10 % of the salary. -/
theorem fuelCap_manager (pres v : Cents) : fuelCap (allowance pres v false .manager) = v * 10000 := by
  simp only [fuelCap, allowance, scaled, allowanceRate, Bool.false_eq_true, if_false]
  omega

/-- Non-executives have no allowance, hence a zero fuel cap. -/
theorem fuelCap_nonExecutive_zero (pres v : Cents) (b : SalaryBasis) : fuelCap (allowance pres v true b) = 0 := by
  simp [fuelCap, allowance]

/-- Under the n.º 10 option above the President's salary, the fuel cap is zero. -/
theorem fuelCap_option10_above_zero (pres v : Cents) (a b c d : Bool) (h : pres < v) :
    fuelCap (allowance pres v false (.average a b c d)) = 0 := by
  simp [fuelCap, allowance, h]

/-! ## Art. 30 — application -/

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 1 (vigor 1900-01-01). The decree applies to designations made after its
entry into force (save n.os 2-5). -/
def appliesToDesignation (designation : Date) : Bool := decide (entryIntoForce ≤ designation)

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 2 (vigor 1900-01-01). Deadline to end an incompatibility or cumulation. -/
def incompatibilityDeadline : Date := passaFim (addMonths entryIntoForce 12)

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 2 (vigor 1900-01-01). The mandate must cease if the incompatibility
persists after the one-year deadline. -/
def mustCeaseMandate (incompatibilityPersists : Bool) (today : Date) : Bool :=
  incompatibilityPersists && decide (incompatibilityDeadline < today)

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 5 (vigor 1900-01-01). Cessation under n.º 2 gives no indemnity. -/
def indemnityOnArt30Cessation : Cents := 0

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 3 (vigor 1900-01-01). Service days counted for a suppressed
complementary pension plan: only effective service up to entry into force, and only for who met the
requirements of the plan by then (`metRequirements`). -/
def countablePensionDays (metRequirements : Bool) (start today : Date) : Nat :=
  if metRequirements then min today.toDays entryIntoForce.toDays - start.toDays else 0

/-- Without the requirements, no time counts. -/
example : countablePensionDays true ⟨2009, 10, 4⟩ ⟨2012, 1, 1⟩ = 365 ∧
    countablePensionDays false ⟨2009, 10, 4⟩ ⟨2012, 1, 1⟩ = 0 := by decide +kernel

/-- Source: DLR 12/2010/M [corpo] art. 30 n.º 4 (vigor 1900-01-01). Complementary benefits are payable only after
cessation as manager, once the general retirement requirements are met and retirement takes place. -/
def complementaryBenefitPayable (ceased generalRequirements retired : Bool) : Bool :=
  ceased && generalRequirements && retired

theorem incompatibilityDeadline_eq : incompatibilityDeadline = ⟨2011, 10, 4⟩ := by decide +kernel

/-- Service after entry into force adds nothing to the countable pension time. -/
theorem countablePensionDays_frozen (start t : Date) (h : entryIntoForce.toDays ≤ t.toDays) :
    countablePensionDays true start t = entryIntoForce.toDays - start.toDays := by
  simp [countablePensionDays, Nat.min_eq_right h]

end Law.Acts.DLR_12_2010_M.P007
