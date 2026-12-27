import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 294/1994 (multimunicipal urban-waste treatment systems, bases of the concession), part 7

## Articles formalized (all in the anexo)
Base IV (maximum term of 50 years including extensions), Base X (inventory sending dates, five-yearly technical
report, auditor rotation), Base XIV (tariffs take effect from the start of the exercise; 1- to 3-year horizon),
Base XV (acts needing authorization or approval of the concedente; 250 000 € threshold; budget auditor at most five
exercises), Base XVI n.º 4 (tacit authorization or approval after 60 days), Base XVII n.º 3 (annual accounts by the end
of the first semester of the following year), Base XVIII (regulations: 60-day opinion of the municipalities, 30-day
tacit approval), Base XX (monthly invoices, 60-day payment term, two-year prescription), Base XXII (suspension of
reception after more than 90 days of mora; 60-day notice; ministerial opposition and guarantee), Base XXIII (caução of
20 % of the share capital, due at the latest five years before the end, released one year after the end),
Base XXVIII (project approval by the regulator unless at most 500 000 € and not split; 60-day tacit approval),
Base XXX (contractual fines 1 000 000$00 to 50 000 000$00, CPI update, recovery from the caução after 30 days),
Base XXXVII (rescue after half of the term with at least one year notice; indemnity, revaluation, set-off).

## Modelling choices and readings
* Periods counted in days are `Nat` offsets from the triggering event (request, submission, invoice, notification).
  "No prazo de N dias" is read as: the decision may still be taken on day N; the tacit effect arises from day N + 1.
* Years of the concession (Base IV, X, XXIII, XXXVII) are counted in whole months or years from the signing of the
  contract; the decree gives no counting rule, so this granularity is a modelling choice.
* Base XX n.º 3: the two-year prescription runs from the issue date of the invoice; `addMonths`
  takes 29 February to 28 February in a non-leap target year (modelling choice). The end passes
  from a Sunday or holiday (Código Civil arts. 279 e) and 296, `passaFim`), because the debt is
  claimed by an act. The other reading: a prescription is a duration, and its end does not pass.
* Base XXII: mora starts the day after the 60-day payment term of Base XX n.º 2. Whether the 60-day notice to the
  Minister may be given before the 90 days of mora have run is not settled by the text ("A decisão de suspender"); both
  readings are encoded (`suspensionAllowedEarlyNotice`, `suspensionAllowedLateNotice`) and the earliest suspension
  days are compared (`suspension_earliest_early`, `suspension_earliest_late`).
* Base XXXVII n.º 1: "decorrido que seja pelo menos metade do prazo contratual" may refer to the date of the notice or to
  the date the concedente takes over (one year later, n.º 2). Both readings are encoded; they differ exactly for notices
  given in the twelve months before the half-way point (`rescue_readings_differ`).
* Fines of Base XXX are kept in escudos (`Nat`) as printed; the CPI update of n.º 4 is an input ratio `num/den`.
* Rates are in milli-percent (`Law.Rate`): 20 % = 20000.
* Judgment facts (gravity of the breach, "motivos de interesse público", whether a project is a split one, whether the
  Minister opposes) are `Bool` inputs.

## Notes (not findings)
* Base XV n.os 3 and 4 have identical text in the DB (auditor may not certify budgets for more than five exercises);
  a duplicate that changes nothing.
* Base XXII n.º 1 speaks of suspending "a recepção" of waste, n.º 2 of suspending "o fornecimento"; the same act is meant.
* Base XVIII n.º 2 (30 days) is a "prazo diferente estabelecido nas presentes bases" in the sense of Base XVI n.º 4, so
  the general 60-day rule does not apply to the regulations (`regulation_tacit_by_day_91`).
* Base XXX n.º 5 lets unpaid fines be drawn "da caução prestada pela concessionária". The only caução in this batch is
  that of Base XXIII, due "até cinco anos antes do termo"; earlier in the concession that caução need not exist yet.
  The rule is permissive ("poderão") and other cauções may exist outside this batch, so this is not a finding.
* Bases XVII, XVIII, XXII, XXX and XXXVII refer to the "Ministro do Ambiente e Recursos Naturais" (older text, vigor
  1900-01-01 in the DB); Base XVI n.º 1 (vigor 2010) assigns the powers to the member of the Government responsible for the
  environment. No rule changes.

## Findings
None.

## Left out
Base X n.os 1, 2, 5 (contents of the inventory and report: no computable condition beyond the listed elements),
Base XIV n.os 1 and 3 (tariff trajectory in the contract; regulation by despacho), Base XVII n.os 1 and 2 (powers of
inspection), Base XX n.os 1 and 4 (weighing procedure; agreed procedures), Base XXIII n.º 1 (adequate operational level:
judgment), Base XXVIII n.º 3 parecer of the câmara municipal (non-binding), Base XXX n.os 2 and 3 (competence; written
notice), Base XXXVII n.º 3 amount of the indemnity (fixed by an independent third party: an input).
-/

namespace Law.Acts.DL_294_1994.P007

open Law
open Law.Prazos (addMonths passaFim)

/-! ## Base IV — term -/

/-- Source: DL 294/1994 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). Maximum duration of the concession, in years, extensions included. -/
def maxTermYears : Nat := 50

/-- Source: DL 294/1994 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). Initial term plus all extensions may not exceed 50 years from signing. -/
def termOk (initialYears : Nat) (extensions : List Nat) : Bool :=
  initialYears + extensions.foldl (· + ·) 0 ≤ maxTermYears

/-- Once the initial term is 50 years no extension of positive length is possible. -/
theorem no_extension_after_full_term (e : Nat) (h : 0 < e) : termOk 50 [e] = false := by
  simp [termOk, maxTermYears, List.foldl]; omega

/-! ## Base X — inventory and technical report -/

/-- Source: DL 294/1994 [anexo] art. Base X n.º 3 (vigor 2010-01-01). Years (counted from the signing) in which the inventory must be sent to concedente and regulator: 3 years after signing, the year the initial investment is completed, 3 years before the end. -/
def inventoryYears (termYears initialInvestmentDoneYear : Nat) : List Nat :=
  [3, initialInvestmentDoneYear, termYears - 3]

/-- Source: DL 294/1994 [anexo] art. Base X n.º 4 (vigor 2010-01-01). The technical report is five-yearly: due in concession years 5, 10, 15, ... -/
def technicalReportDue (concessionYear : Nat) : Bool :=
  0 < concessionYear && concessionYear % 5 == 0

/-- Source: DL 294/1994 [anexo] art. Base X n.º 6 (vigor 2010-01-01). The successive documents of n.os 3 and 4 (listed by certifying auditor) are validly certified iff no auditor certifies more than two consecutive documents. -/
def auditorRotationOk : List Nat → Bool
  | a :: b :: c :: rest => !(a == b && b == c) && auditorRotationOk (b :: c :: rest)
  | _ => true

/-- An auditor may certify two documents in a row but not a third. -/
theorem auditor_two_ok_three_not (a : Nat) :
    auditorRotationOk [a, a] = true ∧ auditorRotationOk [a, a, a] = false := by
  simp [auditorRotationOk]

/-! ## Base XIV — tariffs -/

/-- Source: DL 294/1994 [anexo] art. Base XIV n.º 2 (vigor 2010-01-01). A tariff takes effect on the first day of the economic exercise it concerns, whatever its approval date (`approval` is deliberately unused). -/
def tariffEffectiveFrom (exerciseStart _approval : Date) : Date := exerciseStart

/-- Source: DL 294/1994 [anexo] art. Base XIV n.º 2 (vigor 2010-01-01). A tariff fixed by the concedente (regulator heard) covers at least one and at most three years. -/
def tariffHorizonOk (years : Nat) (regulatorHeard : Bool) : Bool :=
  regulatorHeard && 1 ≤ years && years ≤ 3

/-- A late approval does not move the start of the tariff: retroactive effect to the start of the exercise. -/
theorem tariff_retroactive (s a₁ a₂ : Date) : tariffEffectiveFrom s a₁ = tariffEffectiveFrom s a₂ := rfl

/-! ## Base XV — powers of the concedente -/

/-- Acts of the concessionária listed in Base XV n.º 1. -/
inductive ConcessionAct where
  | supplyContract                       -- a) i) conclusion or modification of supply contracts with users
  | assetTransfer (netBookValue : Cents)  -- a) ii) transfer of own assets
  | unplannedInvestment                  -- a) iv) investment not foreseen in the contract
  | tariffs                              -- b) i)
  | budgets                              -- b) ii) operating, investment and financial budgets
  | other
  deriving Repr

/-- Source: DL 294/1994 [anexo] art. Base XV n.º 1 a) ii) (vigor 2010-01-01). Net book value above which an asset transfer needs authorization: 250 000 €. -/
def assetTransferThreshold : Cents := 25000000

/-- Source: DL 294/1994 [anexo] art. Base XV n.º 1 a) (vigor 2010-01-01). Acts needing prior authorization of the concedente. -/
def needsAuthorization : ConcessionAct → Bool
  | .supplyContract => true
  | .assetTransfer v => decide (v > assetTransferThreshold)
  | .unplannedInvestment => true
  | _ => false

/-- Source: DL 294/1994 [anexo] art. Base XV n.º 1 b) (vigor 2010-01-01). Acts needing approval of the concedente (budgets only when certified by an auditor accepted by the concedente). -/
def needsApproval : ConcessionAct → Bool
  | .tariffs => true
  | .budgets => true
  | _ => false

/-- Source: DL 294/1994 [anexo] art. Base XV n.º 1 b) ii) e n.º 3 (vigor 2010-01-01). Budgets are submittable only if certified by an auditor accepted by the concedente who has certified them for at most five economic exercises (this one included). -/
def budgetCertificationOk (auditorAccepted : Bool) (exercisesBySameAuditor : Nat) : Bool :=
  auditorAccepted && exercisesBySameAuditor ≤ 5

/-! ## Base XVI n.º 4 — tacit authorization / approval -/

/-- Source: DL 294/1994 [anexo] art. Base XVI n.º 4 (vigor 2010-01-01). General deadline for the concedente to decide on a request: 60 days. -/
def generalDecisionDays : Nat := 60

/-- Source: DL 294/1994 [anexo] art. Base XVI n.º 4 (vigor 2010-01-01). A request is deemed authorized/approved when no decision was given within the deadline (60 days, or a different one fixed in the bases). -/
def tacitlyGranted (special : Option Nat) (decided : Bool) (daysSinceRequest : Nat) : Bool :=
  !decided && daysSinceRequest > special.getD generalDecisionDays

/-! ## Base XVII n.º 3 — annual accounts -/

/-- Source: DL 294/1994 [anexo] art. Base XVII n.º 3 (vigor 1900-01-01). Last day to send the certified accounting documents of exercise `y`: end of the first semester of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: DL 294/1994 [anexo] art. Base XVII n.º 3 (vigor 1900-01-01). Compliance: sent on time and certified by an auditor accepted by the concedente. -/
def accountsCompliant (y : Nat) (sent : Date) (certifiedByAcceptedAuditor : Bool) : Bool :=
  decide (sent ≤ accountsDeadline y) && certifiedByAcceptedAuditor

/-! ## Base XVIII — regulations -/

/-- Source: DL 294/1994 [anexo] art. Base XVIII n.º 1 (vigor 1900-01-01). Days the user municipalities have to give their opinion. -/
def municipalOpinionDays : Nat := 60

/-- Source: DL 294/1994 [anexo] art. Base XVIII n.º 2 (vigor 1900-01-01). Days for the Minister to refuse expressly; otherwise approval is deemed given. -/
def regulationApprovalDays : Nat := 30

/-- Source: DL 294/1994 [anexo] art. Base XVIII n.os 1 e 2 (vigor 1900-01-01). Day (from submission to the municipalities) on which the ministerial approval phase starts: when the last opinion arrives, or at the end of the 60 days. -/
def approvalPhaseStart (opinionDay : Option Nat) : Nat :=
  match opinionDay with
  | some d => min d municipalOpinionDays
  | none => municipalOpinionDays

/-- Source: DL 294/1994 [anexo] art. Base XVIII n.os 2 e 3 (vigor 1900-01-01). A regulation (or a later modification) is approved at day `t` if expressly approved, or not expressly refused within the 30 days of the approval phase. -/
def regulationApproved (opinionDay : Option Nat) (expresslyApproved expresslyRefused : Bool) (t : Nat) : Bool :=
  expresslyApproved || (!expresslyRefused && t > approvalPhaseStart opinionDay + regulationApprovalDays)

/-- Without an express refusal a regulation is approved at the latest on day 91 after submission, whatever the
municipalities do. -/
theorem regulation_tacit_by_day_91 (o : Option Nat) (a : Bool) (t : Nat) (h : t ≥ 91) :
    regulationApproved o a false t = true := by
  cases o <;> simp [regulationApproved, approvalPhaseStart, municipalOpinionDays, regulationApprovalDays] <;> omega

/-! ## Base XX — invoicing, payment, prescription -/

/-- Source: DL 294/1994 [anexo] art. Base XX n.º 2 (vigor 2010-01-01). Payment term of each (monthly) invoice, in days from issue. -/
def paymentTermDays : Nat := 60

/-- Source: DL 294/1994 [anexo] art. Base XX n.º 2 (vigor 2010-01-01). Due date of an invoice. -/
def paymentDue (issue : Date) : Date := issue.addDays paymentTermDays

/-- Days of mora `k` days after issue (0 while the 60-day term runs). -/
def moraDays (daysSinceIssue : Nat) : Nat := daysSinceIssue - paymentTermDays

/-- Source: DL 294/1994 [anexo] art. Base XX n.º 3 (vigor 2010-01-01). User debts prescribe two
years after the issue of the invoice; the end is passed from a Sunday or holiday. -/
def prescribed (issue today : Date) : Bool := decide (passaFim (addMonths issue 24) < today)

/-- Invoice of 9 March 2023: the two years end on Sunday, 9 March 2025. -/
example : prescribed ⟨2023, 3, 9⟩ ⟨2025, 3, 10⟩ = false ∧
    prescribed ⟨2023, 3, 9⟩ ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-! ## Base XXII — suspension of reception -/

/-- Source: DL 294/1994 [anexo] art. Base XXII n.º 1 (vigor 1900-01-01). Mora must last more than 90 days. -/
def suspensionMoraDays : Nat := 90

/-- Source: DL 294/1994 [anexo] art. Base XXII n.º 2 (vigor 1900-01-01). Minimum notice to the Minister before the suspension is executed. -/
def suspensionNoticeDays : Nat := 60

/-- Source: DL 294/1994 [anexo] art. Base XXII n.os 1 e 2 (vigor 1900-01-01). Reading 1: the notice may be sent at any time; at day `t` after invoice issue the reception may be suspended iff unpaid, mora > 90 days, notice sent at least 60 days before, and no ministerial opposition. -/
def suspensionAllowedEarlyNotice (paid opposed : Bool) (noticeDay t : Nat) : Bool :=
  !paid && !opposed && moraDays t > suspensionMoraDays && noticeDay + suspensionNoticeDays ≤ t

/-- Source: DL 294/1994 [anexo] art. Base XXII n.os 1 e 2 (vigor 1900-01-01). Reading 2: the decision (and so its notice) can only be taken once mora exceeds 90 days. -/
def suspensionAllowedLateNotice (paid opposed : Bool) (noticeDay t : Nat) : Bool :=
  suspensionAllowedEarlyNotice paid opposed noticeDay t && moraDays noticeDay > suspensionMoraDays

/-- Source: DL 294/1994 [anexo] art. Base XXII n.º 3 (vigor 1900-01-01). If the Minister opposes, the concedente guarantees payment for the waste delivered by the defaulting user until regularisation. -/
def concedenteGuaranteesPayment (opposed regularised : Bool) : Bool := opposed && !regularised

/-- Reading 1: earliest suspension is day 151 after issue (60 + 91), and it is reachable. -/
theorem suspension_earliest_early :
    (∀ p o n t, suspensionAllowedEarlyNotice p o n t = true → t ≥ 151) ∧
    suspensionAllowedEarlyNotice false false 91 151 = true := by
  refine ⟨?_, by decide⟩
  intro p o n t h
  simp [suspensionAllowedEarlyNotice, moraDays, paymentTermDays, suspensionMoraDays] at h
  omega

/-- Reading 2: earliest suspension is day 211 after issue (60 + 91 + 60), and it is reachable. -/
theorem suspension_earliest_late :
    (∀ p o n t, suspensionAllowedLateNotice p o n t = true → t ≥ 211) ∧
    suspensionAllowedLateNotice false false 151 211 = true := by
  refine ⟨?_, by decide⟩
  intro p o n t h
  simp [suspensionAllowedLateNotice, suspensionAllowedEarlyNotice, moraDays, paymentTermDays,
    suspensionMoraDays, suspensionNoticeDays] at h
  omega

/-! ## Base XXIII — caução -/

/-- Source: DL 294/1994 [anexo] art. Base XXIII n.º 2 (vigor 2010-01-01). Caução rate: 20 % of the share capital (milli-percent). -/
def cautionRate : Rate := 20000

/-- Source: DL 294/1994 [anexo] art. Base XXIII n.º 2 (vigor 2010-01-01). Amount of the caução, in cents (truncated). -/
def cautionAmount (shareCapital : Cents) : Cents := scaled shareCapital cautionRate / 100000

/-- Source: DL 294/1994 [anexo] art. Base XXIII n.º 2 (vigor 2010-01-01). Latest concession year (from signing) by which the caução must be given: five years before the end. -/
def cautionDueYear (termYears : Nat) : Nat := termYears - 5

/-- Source: DL 294/1994 [anexo] art. Base XXIII n.º 4 (vigor 2010-01-01). The caução may be released only after one year from the end of the concession (`monthsAfterEnd` ≥ 12). -/
def cautionReleasable (monthsAfterEnd : Nat) : Bool := 12 ≤ monthsAfterEnd

/-- The caução is exactly a fifth of the share capital whenever the capital is a multiple of 5 cents. -/
theorem caution_fifth (k : Int) : cautionAmount (5 * k) = k := by
  unfold cautionAmount scaled cautionRate
  have : 5 * k * 20000 = k * 100000 := by omega
  rw [this, Int.mul_ediv_cancel _ (by decide)]

/-! ## Base XXVIII — construction projects -/

/-- Source: DL 294/1994 [anexo] art. Base XXVIII n.º 2 (vigor 2010-01-01). Budget up to which a project is exempt from regulator approval: 500 000 €. -/
def projectExemptionCeiling : Cents := 50000000

/-- Source: DL 294/1994 [anexo] art. Base XXVIII n.os 1 e 2 (vigor 2010-01-01). A project (or alteration) needs regulator approval unless its budget is at most 500 000 € and it does not result from splitting a project. -/
def needsRegulatorApproval (budget : Cents) (fromSplitting : Bool) : Bool :=
  !(decide (budget ≤ projectExemptionCeiling) && !fromSplitting)

/-- Source: DL 294/1994 [anexo] art. Base XXVIII n.º 3 (vigor 2010-01-01). Regulator approval is deemed granted if not expressly refused within 60 days (unless a special procedure fixes another deadline). -/
def projectApproved (special : Option Nat) (expresslyApproved expresslyRefused : Bool) (daysSinceSubmission : Nat) : Bool :=
  expresslyApproved || (!expresslyRefused && daysSinceSubmission > special.getD 60)

/-- Splitting never escapes the approval requirement. -/
theorem split_projects_need_approval (b : Cents) : needsRegulatorApproval b true = true := by
  simp [needsRegulatorApproval]

/-! ## Base XXX — contractual fines -/

/-- Source: DL 294/1994 [anexo] art. Base XXX n.º 1 (vigor 1900-01-01). Minimum fine, in escudos, before CPI update. -/
def fineMinEsc : Nat := 1000000

/-- Source: DL 294/1994 [anexo] art. Base XXX n.º 1 (vigor 1900-01-01). Maximum fine, in escudos, before CPI update. -/
def fineMaxEsc : Nat := 50000000

/-- Source: DL 294/1994 [anexo] art. Base XXX n.os 1 e 4 (vigor 1900-01-01). Fine frame after applying the cumulative CPI factor `num/den` (truncated). -/
def fineFrame (num den : Nat) : Nat × Nat := (fineMinEsc * num / den, fineMaxEsc * num / den)

/-- Source: DL 294/1994 [anexo] art. Base XXX n.os 1 e 4 (vigor 1900-01-01). A fine is lawful iff within the updated frame. -/
def fineLawful (num den amount : Nat) : Bool :=
  (fineFrame num den).1 ≤ amount && amount ≤ (fineFrame num den).2

/-- Source: DL 294/1994 [anexo] art. Base XXX n.º 5 (vigor 1900-01-01). An unpaid fine may be drawn from the caução once more than 30 days have passed since notification. -/
def fineFromCaution (paid : Bool) (daysSinceNotification : Nat) : Bool :=
  !paid && daysSinceNotification > 30

/-- The updated frame is never inverted, whatever the CPI factor. -/
theorem fineFrame_ordered (num den : Nat) : (fineFrame num den).1 ≤ (fineFrame num den).2 := by
  unfold fineFrame fineMinEsc fineMaxEsc
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (by decide))

/-! ## Base XXXVII — rescue -/

/-- Source: DL 294/1994 [anexo] art. Base XXXVII n.os 1 e 2 (vigor 1900-01-01). Notice period before the concedente takes possession: 12 months. -/
def rescueNoticeMonths : Nat := 12

/-- Source: DL 294/1994 [anexo] art. Base XXXVII n.º 1 (vigor 1900-01-01). Reading A: half of the contractual term (in months) must have elapsed when the notice (registered letter with acknowledgement) is given. -/
def rescueOkAtNotice (publicInterest registeredLetter : Bool) (termMonths noticeMonth : Nat) : Bool :=
  publicInterest && registeredLetter && termMonths ≤ 2 * noticeMonth

/-- Source: DL 294/1994 [anexo] art. Base XXXVII n.os 1 e 2 (vigor 1900-01-01). Reading B: half of the term must have elapsed at takeover, one year after the notice. -/
def rescueOkAtTakeover (publicInterest registeredLetter : Bool) (termMonths noticeMonth : Nat) : Bool :=
  publicInterest && registeredLetter && termMonths ≤ 2 * (noticeMonth + rescueNoticeMonths)

/-- The readings differ exactly for notices in the 12 months before the half-way point. -/
theorem rescue_readings_differ (term n : Nat) :
    (rescueOkAtNotice true true term n ≠ rescueOkAtTakeover true true term n) ↔
      (2 * n < term ∧ term ≤ 2 * (n + 12)) := by
  simp [rescueOkAtNotice, rescueOkAtTakeover, rescueNoticeMonths]
  omega

/-- Source: DL 294/1994 [anexo] art. Base XXXVII n.º 4 (vigor 1900-01-01). Net book value of tangible fixed assets, net of tax amortizations and of non-repayable contributions and subsidies, revalued by the legal monetary-correction coefficient (`coef` in milli-percent, 100000 = 1). -/
def revaluedNetBookValue (gross amortizations subsidies : Cents) (coef : Rate) : Cents :=
  scaled (gross - amortizations - subsidies) coef / 100000

/-- Source: DL 294/1994 [anexo] art. Base XXXVII n.º 5 (vigor 1900-01-01). The rescue indemnity (fixed by the independent third party, n.º 3) is set off against debts to the concedente for contractual fines and damages; returns (indemnity still payable, debt still owed). -/
def rescueSetOff (indemnity debts : Cents) : Cents × Cents :=
  (indemnity - min indemnity debts, debts - min indemnity debts)

/-- After set-off at most one side keeps a positive balance. -/
theorem setOff_one_side (i d : Cents) :
    (rescueSetOff i d).1 = 0 ∨ (rescueSetOff i d).2 = 0 := by
  unfold Cents at *
  simp only [rescueSetOff]
  omega

end Law.Acts.DL_294_1994.P007
