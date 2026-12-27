import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 162/1996, anexo (bases of the multimunicipal effluent-system concessions), batch 007

## Articles formalized (all from the anexo)
* Base IV n.º 1 — maximum concession term of 50 years, extensions included.
* Base XI n.os 3, 4, 6 — inventory dispatch years, quinquennial technical report, independent auditor
  that may not certify more than two consecutive documents.
* Base XV n.º 2 — tariffs take effect from the start of the financial year, horizon 1 to 3 years.
* Base XXI n.os 2, 3 — regulator approval of construction projects (exemption up to € 500 000 when not
  fractioned), tacit approval after 60 days.
* Base XXIII n.º 1 a) ii) and n.º 3 — authorisation for transfer/encumbrance of assets over € 250 000,
  budget auditor limited to five financial years.
* Base XXIV n.º 4 — tacit authorisation/approval by the grantor after 60 days, unless the bases set another period.
* Base XXV n.º 3 — annual accounting documents due by the end of the first half of the following year.
* Base XXVII n.os 2, 4 — exploitation guarantee of 20 % of share capital, posted at the latest five years
  before the term, released only one year after the term.
* Base XXIX n.os 1, 3 — monthly invoicing, 60-day payment term, two-year prescription from invoice issue.
* Base XXX n.os 1, 2 — 60 days for the municipal opinion, then tacit ministerial approval after 30 days.
* Base XXXV n.os 1, 4, 5 — contractual fine frame 1 000 000$00 to 50 000 000$00, CPI update, recovery
  from the guarantee after 30 days.
* Base XLII n.os 1, 2, 5 — redemption (resgate) after half the term with one year's notice; indemnity
  set off against debts to the grantor.

## Modelling choices and readings
* Concession time is counted in whole months from the signing of the contract (Base IV, XXVII, XLII);
  "um ano" = 12 months, "50 anos" = 600 months. Day-precise periods (60, 30 days) are counted in days
  with `Date.addDays`.
* Payments (Base XXIX n.º 1, Base XXXV n.º 5): the end of the 60 and of the 30 days passes from a
  Sunday or holiday to the next working day (Código Civil, arts. 279 e) and 296, `fimDoPrazo`).
* Base XXIX n.º 3: the two years are added with `Law.Prazos.addMonths`, and an end on a Sunday or
  holiday passes to the next working day (Código Civil, arts. 279 e) and 296, `passaFim`). Other
  readings: a prescription is a duration and its end does not pass; or, for a debt claimed in court,
  it passes also from the judicial holidays.
* Judgment inputs (gravity of the breach, public interest, project fractioning) are `Bool` inputs.
* Money in cents; the fine frame of Base XXXV is kept in escudos as written (the DB text was never
  converted to euros; the CPI update of n.º 4 is a parameter ratio).
* "Exercício económico" start is a parameter (the text does not say it is the calendar year).

## Notes (not findings)
* Base XI n.º 3: for a concession shorter than six years the dispatch "três anos antes do termo" falls
  before the one "três anos após a outorga" (`inventory_order_reverses_short_term`); harmless, as nothing
  sets a minimum term but real concessions are long.
* Base XI n.º 6 forbids only three consecutive certifications by the same auditor, so two auditors may
  alternate indefinitely (`alternating_auditors_ok`).
* Base XXXV n.º 5 recovers unpaid fines from "a caução prestada pela concessionária"; the only guarantee
  left in the current text (Base XXVII n.º 2) need only be posted by five years before the term, so before
  then the recovery path may have nothing to draw on. The rule is permissive ("poderão"), so no finding.
* Base XXIV n.º 4 yields to the 30-day period of Base XXX n.º 2 ("salvo prazo diferente").

## Findings
None.

## Left out
Inventory contents (Base XI n.º 2, 5), Base XXV n.os 1, 2, 4, Base XLII n.os 3, 4 (valuation left
to an independent third party), Base XXIII n.º 1 other items (no threshold), n.º 4.
-/

namespace Law.Acts.DL_162_1996.P007
open Law
open Law.Prazos (passaFim fimDoPrazo)

/-! ## Base IV — term -/

/-- Source: DL 162/1996 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). Maximum concession term, in months
from signing, "incluindo eventuais prorrogações" (50 years). -/
def maxTermMonths : Nat := 50 * 12

/-- Source: DL 162/1996 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). A term (initial plus all extensions,
in months from signing) is lawful iff it does not exceed 50 years. -/
def termLawful (initialMonths : Nat) (extensions : List Nat) : Bool :=
  initialMonths + extensions.foldl (· + ·) 0 ≤ maxTermMonths

/-- An initial term of 50 years leaves no room for any non-zero extension. -/
theorem full_term_no_extension (e : Nat) (h : 0 < e) : termLawful maxTermMonths [e] = false := by
  simp [termLawful, maxTermMonths]; omega

/-! ## Base XI — inventory, technical report, auditor rotation -/

/-- Source: DL 162/1996 [anexo] art. Base XI n.º 3 (vigor 1900-01-01). Years (counted from the award of the
contract) in which the inventory must be sent: three years after award, the year the initial investment is
concluded, and three years before the term (`termYears`). -/
def inventoryDispatchYears (termYears investmentDoneYear : Nat) : List Nat :=
  [3, investmentDoneYear, termYears - 3]

/-- For a term under six years the "three years before the term" dispatch comes before the
"three years after award" one. -/
theorem inventory_order_reverses_short_term (t i : Nat) (h : t < 6) :
    (inventoryDispatchYears t i)[2]! < (inventoryDispatchYears t i)[0]! := by
  simp [inventoryDispatchYears]; omega

/-- Source: DL 162/1996 [anexo] art. Base XI n.º 4 (vigor 1900-01-01). The technical report is quinquennial:
due in year `y` of the concession iff `y` is a positive multiple of five. -/
def technicalReportDue (y : Nat) : Bool := y > 0 && y % 5 == 0

/-- Source: DL 162/1996 [anexo] art. Base XI n.º 6 (vigor 1900-01-01). Given the auditors (by id) that
certified the successive documents of n.os 3 and 4, no auditor may certify more than two consecutive ones. -/
def auditorRotationOk : List Nat → Bool
  | a :: b :: c :: rest => !(a == b && b == c) && auditorRotationOk (b :: c :: rest)
  | _ => true

/-- Two auditors alternating, starting with `a`. -/
def alternate (a b : Nat) : Nat → List Nat
  | 0 => []
  | n + 1 => a :: alternate b a n

/-- Two distinct auditors may alternate for any number of documents. -/
theorem alternating_auditors_ok : ∀ (n a b : Nat), a ≠ b → auditorRotationOk (alternate a b n) = true
  | 0, _, _, _ => rfl
  | 1, _, _, _ => rfl
  | 2, _, _, _ => rfl
  | n + 3, a, b, h => by
    have ih := alternating_auditors_ok (n + 2) b a (Ne.symm h)
    have hab : (a == b) = false := by simp [h]
    simp only [alternate] at ih ⊢
    simp only [auditorRotationOk, hab, Bool.false_and, Bool.not_false, Bool.true_and]
    exact ih

/-- Three consecutive certifications by one auditor are never allowed. -/
theorem three_in_a_row_forbidden (a : Nat) (rest : List Nat) :
    auditorRotationOk (a :: a :: a :: rest) = false := by
  simp [auditorRotationOk]

/-! ## Base XV — tariffs -/

/-- Source: DL 162/1996 [anexo] art. Base XV n.º 2 (vigor 2010-01-01). The tariff horizon fixed by the
grantor must be between one and three years. -/
def tariffHorizonOk (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-- Source: DL 162/1996 [anexo] art. Base XV n.º 2 (vigor 2010-01-01). A tariff takes effect at the start
of the financial year it concerns, "independentemente da sua data de aprovação". -/
def tariffEffectiveFrom (financialYearStart _approval : Date) : Date := financialYearStart

/-- A tariff approved after the year started still applies from the start of the year (retroactive effect). -/
theorem tariff_retroactive (s a : Date) (_h : s < a) : tariffEffectiveFrom s a = s := rfl

/-! ## Base XXI — construction projects -/

/-- Source: DL 162/1996 [anexo] art. Base XXI n.º 2 (vigor 2010-01-01). Budget ceiling (cents) under which a
non-fractioned project is exempt from regulator approval ("até (euro) 500 000"). -/
def projectExemptionCeiling : Cents := 500000 * 100

/-- Source: DL 162/1996 [anexo] art. Base XXI n.os 1-2 (vigor 2010-01-01). Regulator approval is required
unless the project, cumulatively, is budgeted at most € 500 000 and does not result from fractioning. -/
def regulatorApprovalRequired (budget : Cents) (fromFractioning : Bool) : Bool :=
  !(decide (budget ≤ projectExemptionCeiling) && !fromFractioning)

/-- Source: DL 162/1996 [anexo] art. Base XXI n.º 3 (vigor 2010-01-01). Approval is deemed granted unless
expressly refused within 60 days, save a different period in a special procedure. `refusalDay` is the day
(counted from submission) of an express refusal, if any. -/
def projectDeemedApproved (specialPeriod : Option Nat) (refusalDay : Option Nat) : Bool :=
  let p := specialPeriod.getD 60
  match refusalDay with
  | some d => decide (d > p)
  | none => true

/-- A fractioned project always needs approval, however small its budget. -/
theorem fractioned_always_needs_approval (b : Cents) : regulatorApprovalRequired b true = true := by
  simp [regulatorApprovalRequired]

/-! ## Base XXIII — grantor's powers -/

/-- Source: DL 162/1996 [anexo] art. Base XXIII n.º 1 a) ii) (vigor 2010-01-01). Transfer or encumbrance of
a concessionaire-owned asset needs grantor authorisation iff its net book value exceeds € 250 000. -/
def assetTransferNeedsAuthorisation (netBookValue : Cents) : Bool :=
  decide (netBookValue > 250000 * 100)

/-- Source: DL 162/1996 [anexo] art. Base XXIII n.º 3 (vigor 2010-01-01). The budget auditor may not certify
the concessionaire's budgets for more than five financial years. -/
def budgetAuditorOk (financialYearsCertified : Nat) : Bool := financialYearsCertified ≤ 5

/-! ## Base XXIV — tacit approval by the grantor -/

/-- Source: DL 162/1996 [anexo] art. Base XXIV n.º 4 (vigor 2010-01-01). Period after which an act needing
grantor authorisation/approval is deemed authorised: 60 days from the request, unless the bases set another. -/
def grantorTacitPeriod (otherPeriodInBases : Option Nat) : Nat := otherPeriodInBases.getD 60

/-- Source: DL 162/1996 [anexo] art. Base XXIV n.º 4 (vigor 2010-01-01). Date on which the act is deemed
authorised or approved if no decision has been given. -/
def grantorTacitDate (request : Date) (otherPeriodInBases : Option Nat) : Date :=
  request.addDays (grantorTacitPeriod otherPeriodInBases)

/-- Source: DL 162/1996 [anexo] art. Base XXIV n.º 4 (vigor 2010-01-01). Deemed authorised iff no decision
was given within the period (`decisionDay` counted from the request). -/
def grantorDeemedAuthorised (otherPeriodInBases decisionDay : Option Nat) : Bool :=
  match decisionDay with
  | some d => decide (d > grantorTacitPeriod otherPeriodInBases)
  | none => true

/-! ## Base XXV — annual accounts -/

/-- Source: DL 162/1996 [anexo] art. Base XXV n.º 3 (vigor 1900-01-01). Accounting documents for financial
year `y` must reach the Minister by the end of the first half of year `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-! ## Base XXVII — exploitation guarantee -/

/-- Source: DL 162/1996 [anexo] art. Base XXVII n.º 2 (vigor 2010-01-01). Guarantee amount: 20 % of the
concessionaire's share capital (result in units of 10⁻⁵ cent). -/
def guaranteeAmount (shareCapital : Cents) : Int := scaled shareCapital 20000

/-- Source: DL 162/1996 [anexo] art. Base XXVII n.º 2 (vigor 2010-01-01). Latest month (from signing) to
post the guarantee: five years before the term. -/
def guaranteePostingDeadline (termMonths : Nat) : Nat := termMonths - 5 * 12

/-- Source: DL 162/1996 [anexo] art. Base XXVII n.º 4 (vigor 2010-01-01). The guarantee may be released only
once one year has elapsed after the term. -/
def guaranteeReleasable (termMonths nowMonths : Nat) : Bool := termMonths + 12 ≤ nowMonths

/-- The guarantee is held for at least six years when posted at the deadline (term ≥ 5 years). -/
theorem guarantee_held_six_years (t now : Nat) (h5 : 60 ≤ t) (h : guaranteeReleasable t now = true) :
    now - guaranteePostingDeadline t ≥ 72 := by
  simp [guaranteeReleasable, guaranteePostingDeadline] at *; omega

/-! ## Base XXIX — invoicing -/

/-- Source: DL 162/1996 [anexo] art. Base XXIX n.º 1 (vigor 2010-01-01). Payment deadline: 60 days from the
(monthly) invoice, the end passed from a Sunday or holiday. -/
def paymentDeadline (invoice : Date) : Date := fimDoPrazo invoice 60

/-- Source: DL 162/1996 [anexo] art. Base XXIX n.º 1 (vigor 2010-01-01). The user is in arrears (and owes
commercial interest, n.º 3) once the payment deadline has passed unpaid. -/
def inArrears (invoice today : Date) (paid : Bool) : Bool :=
  !paid && decide (paymentDeadline invoice < today)

/-- The 60 days from 7 January 2026 end on Sunday, 8 March: on Monday the 9th nobody is in arrears.
-/
example : [9, 10].map (fun d => inArrears ⟨2026, 1, 7⟩ ⟨2026, 3, d⟩ false) = [false, true] := by
  decide +kernel

/-- Source: DL 162/1996 [anexo] art. Base XXIX n.º 3 (vigor 2010-01-01). Debts prescribe two years after the
invoice is issued; this is the last day, passed from a Sunday or holiday. -/
def prescriptionDate (invoice : Date) : Date := passaFim (Law.Prazos.addMonths invoice 24)

/-- Invoice of 8 March 2024: 8 March 2026 is a Sunday, and the last day is Monday the 9th. -/
example : prescriptionDate ⟨2024, 3, 8⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-! ## Base XXX — operating regulations -/

/-- Source: DL 162/1996 [anexo] art. Base XXX n.os 1-2 (vigor 1900-01-01). Day (from submission to the
municipalities) on which the regulation is tacitly approved: the municipal opinion is due within 60 days
(`opinionDay` if given earlier), then the Minister has 30 days to refuse expressly. -/
def regulationTacitApprovalDay (opinionDay : Option Nat) : Nat :=
  (match opinionDay with
   | some d => min d 60
   | none => 60) + 30

/-- Whatever the municipalities do, tacit approval is reached by day 90. -/
theorem regulation_approved_by_day_90 (o : Option Nat) : regulationTacitApprovalDay o ≤ 90 := by
  cases o <;> simp [regulationTacitApprovalDay] <;> omega

/-! ## Base XXXV — contractual fines -/

/-- Source: DL 162/1996 [anexo] art. Base XXXV n.os 1, 4 (vigor 1900-01-01). Fine frame in escudos
(1 000 000$00 to 50 000 000$00), updated by the CPI ratio `cpiNow / cpiBase`. -/
def fineBounds (cpiBase cpiNow : Nat) : Nat × Nat :=
  (1000000 * cpiNow / cpiBase, 50000000 * cpiNow / cpiBase)

/-- Source: DL 162/1996 [anexo] art. Base XXXV n.os 1, 4 (vigor 1900-01-01). A fine is within the (updated)
frame. -/
def fineWithinFrame (cpiBase cpiNow fine : Nat) : Bool :=
  (fineBounds cpiBase cpiNow).1 ≤ fine && fine ≤ (fineBounds cpiBase cpiNow).2

/-- Source: DL 162/1996 [anexo] art. Base XXXV n.º 5 (vigor 1900-01-01). An unpaid fine may be drawn from the
guarantee once the 30 days to pay it have passed, their end passed from a Sunday or holiday. -/
def fineRecoverableFromGuarantee (notification today : Date) (paid : Bool) : Bool :=
  !paid && decide (fimDoPrazo notification 30 < today)

/-- Notified on 6 February 2026, the 30 days end on Sunday, 8 March: Monday the 9th is in time. -/
example : [9, 10].map (fun d => fineRecoverableFromGuarantee ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩ false) =
    [false, true] := by
  decide +kernel

/-- The CPI update never inverts the frame. -/
theorem fine_frame_ordered (b n : Nat) : (fineBounds b n).1 ≤ (fineBounds b n).2 := by
  simp only [fineBounds]
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (by decide))

/-! ## Base XLII — redemption -/

/-- Source: DL 162/1996 [anexo] art. Base XLII n.º 1 (vigor 1900-01-01). Redemption notice is lawful at month
`noticeMonth` (from signing) iff public interest justifies it and at least half the term has elapsed. -/
def redemptionNoticeLawful (publicInterest : Bool) (termMonths noticeMonth : Nat) : Bool :=
  publicInterest && decide (termMonths ≤ 2 * noticeMonth)

/-- Source: DL 162/1996 [anexo] art. Base XLII n.os 1-2 (vigor 1900-01-01). The grantor takes possession of
the assets only after one year (12 months) from the notice. -/
def redemptionPossessionMonth (noticeMonth : Nat) : Nat := noticeMonth + 12

/-- Source: DL 162/1996 [anexo] art. Base XLII n.º 5 (vigor 1900-01-01). The redemption indemnity is set off
against debts to the grantor for contractual fines and damages; a negative result is a residual debt. -/
def redemptionNetCredit (indemnity fineDebts damageDebts : Cents) : Cents :=
  indemnity - fineDebts - damageDebts

/-- Possession by redemption comes no earlier than half the term plus one year. -/
theorem earliest_redemption_possession (pi : Bool) (t n : Nat)
    (h : redemptionNoticeLawful pi t n = true) : t ≤ 2 * (redemptionPossessionMonth n - 12) := by
  simp [redemptionNoticeLawful, redemptionPossessionMonth] at *; omega

end Law.Acts.DL_162_1996.P007
