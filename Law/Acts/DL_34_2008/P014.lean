import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 34/2008, Anexo III (Regulamento das Custas Processuais), batch 014

## Articles formalized
* Anexo III art. 32 (pagamento voluntário): when electronic payment is mandatory (pessoa colectiva or more than
  10 UC), when an electronic payment counts as made, when the court must pay by bank transfer, the requests to pay
  from a deposit at the court (n.os 4-5) or from a prisoner's account (n.º 6, excluding the fundo de apoio à
  reinserção social) and the judge's ex officio allocation of the prisoner's funds (n.º 7).
* Anexo III art. 33 (pagamento em prestações): the 3 UC eligibility floor, the two regimes (up to 6 instalments of at
  least 0,5 UC up to 12 UC / 20 UC; up to 12 instalments of at least 1 UC above), the request within the voluntary
  payment period, the 10-day deadline for the first instalment, monthly due dates and acceleration on default.
* Anexo III art. 37 (prescrição): five-year prescription from the notification, the special-law exception, and the
  moratory interest on returned deposits from the deposit date to the notification.

## Modelling choices and readings
* UC, the voluntary payment period, the "taxa legal mínima" and the day-count basis of interest are parameters: none
  is stated in these articles.
* Money in cents. "0,5 UC" is handled as `2 * x ≥ uc` so no rounding of odd-cent UC values is needed.
* Art. 33 n.º 1: "não inferiores a" is read as applying to every instalment. A plan is abstracted to its count `k`
  and its smallest instalment; a plan of `k` instalments each at least `m` with total `v` exists iff `k * m ≤ v`
  (spread the excess onto any instalment), so feasibility is `k * min ≤ value`.
* Art. 33 n.º 1 a)/b): "não ultrapassar" 12 UC / 20 UC is `value ≤ 12 * uc` (resp. 20); regime b) is the strict
  complement ("quando sejam ultrapassados").
* `art33_max_plan_feasible`: at every eligible value the longest plan the regime allows is attainable with the
  minimum instalment (6 × 0,5 UC = 3 UC is exactly the eligibility floor; 12 × 1 UC = 12 UC ≤ any value of regime b).
  So the floor and the minimum instalments are coherent; no value is eligible yet unable to use its regime.
* `art33_colectiva_fewer_instalments`: between 12 UC and 20 UC a pessoa colectiva may have only 6 instalments while a
  pessoa singular may have 12 — a deliberate difference of the text, recorded, not a finding.
* Art. 33 n.º 3, first instalment: the 10 days follow the CPC (`fimProcessual`), art. 138:
  continuous days, suspended in the judicial holidays unless the process is urgent (`urgente`, an
  input), and an end on a day the courts are closed moves to the next working day. The three days
  with a fine of CPC art. 139 n.º 5 do not apply to payments (RCP art. 40). The calendar is
  `Law.Prazos.calendario`; regional and municipal holidays and tolerância de ponto (art. 138
  n.º 3) are not in it.
* Art. 33 n.º 3, later instalments: «no dia correspondente» is read with CC arts. 279 c) and 296, so
  a month without that day ends on its last day, and the date then moves to a working day (CPC
  art. 138 n.º 2). Each is counted from the first payment, not from the previous date, so the 31st
  comes back. These are dates and not periods in days: they are not suspended in the judicial
  holidays; the other reading suspends them.
* Art. 32 n.º 2: "valor igual ou superior ao valor em dívida" is `transferred ≥ due`, with the proof in the process
  as a Bool input.
* Art. 32 n.º 3: for a pessoa colectiva the procedure is mandatory; we read this as: the court pays a pessoa
  colectiva by transfer in every case (and so it must indicate its NIB), others by transfer only when they indicate it.
* Art. 32 n.º 5: an insufficient deposit still allows the request if the shortfall is paid in the same period.
* Art. 32 n.º 6: the usable amount is the prison account balance minus the fundo de apoio à reinserção social, never
  below zero. Art. 32 n.º 7's trigger: period elapsed, no payment, and (for a prisoner) no n.º 6 request.
* Art. 37 n.º 1: the five years are counted as months (`addMonths`; 29 February clamps to 28). The
  end of the right to the refund passes from a Sunday or holiday (CC arts. 279 e) and 296,
  `passaFim`), because the right is claimed by an act (`refundLastDay`); the other reading: a
  prescription is a duration, and its end does not pass. The end of the custas credit does not
  pass, the court fee being a tax (`custasLastDay`); the other reading: the text calls it a
  «crédito», and its end passes like that of the refund.
* Art. 37 n.º 1 counts the period, for both the "crédito por custas" and the right to a refund,
  "a contar da data em que o titular foi notificado do direito a requerer a respectiva
  devolução"; that trigger fits only the refund right. We take the start date as an input for
  both and record the oddity as a note (the start of prescription of the custas credit is not
  otherwise given in this article; it may be a drafting compression, not shown to change any rule).
* Art. 37 n.º 3: simple interest on the deposited amount at the given rate (milli-percent per year) for the days from
  deposit to notification, over a parameter `dayBasis`; kept exact as numerator and denominator (no rounding rule).

## Findings
None.

## Left out
Art. 32 n.º 8 (forms of payment by portaria). Art. 37 n.º 2 (revoked). Art. 33 n.º 4's "destino do valor já pago"
(rules in the following articles, outside this batch).
-/

namespace Law.Acts.DL_34_2008.P014

open Law
open Law.Prazos (addMonths calendario fimProcessual roll passaFim)

/-! ## Art. 32 — Pagamento voluntário -/

inductive Person where
  | singular
  | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 1 (vigor 2012-03-29). Electronic payment is mandatory for a pessoa
colectiva or, in any case, for amounts above 10 UC (otherwise only preferred). -/
def electronicMandatory (uc : Cents) (p : Person) (amount : Cents) : Bool :=
  p == .colectiva || decide (amount > 10 * uc)

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 2 (vigor 2012-03-29). An electronic payment counts as made once proof is
filed in the process of a transfer of at least the amount due. -/
def electronicPaymentMade (proofFiled : Bool) (transferred due : Cents) : Bool :=
  proofFiled && decide (transferred ≥ due)

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 3 (vigor 2012-03-29). The court pays or refunds by bank transfer when the
recipient indicated its NIB; for a pessoa colectiva the transfer is mandatory. -/
def courtPaysByTransfer (p : Person) (nibIndicated : Bool) : Bool :=
  nibIndicated || p == .colectiva

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 4 (vigor 2012-03-29). Request, within the voluntary payment period, to
draw the amount owed from a deposit at the order of a court. Also encodes n.º 5: if the deposit is short, the
request stands only if the shortfall is paid in the same period. -/
def depositRequestAdmissible (requestDate periodEnd : Date) (deposit due : Cents)
    (shortfallPaidInPeriod : Bool) : Bool :=
  decide (requestDate ≤ periodEnd) && (decide (deposit ≥ due) || shortfallPaidInPeriod)

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 6 (vigor 2012-03-29). Amount of a prisoner's account usable for custas:
the balance excluding the fundo de apoio à reinserção social. -/
def prisonAccountUsable (balance reinsertionFund : Cents) : Cents :=
  max 0 (balance - reinsertionFund)

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 6 (vigor 2012-03-29). A prisoner's request to pay from the prison account
is timely only within the voluntary payment period. -/
def prisonRequestTimely (requestDate periodEnd : Date) : Bool :=
  decide (requestDate ≤ periodEnd)

/-- Source: DL 34/2008 [anexo3] art. 32 n.º 7 (vigor 2012-03-29). After the payment period ends without payment and
without a timely n.º 6 request by a prisoner, the judge obtains information from the prison services and orders the
allocation of the prisoner's funds to the custas. -/
def judgeOrdersPrisonAllocation (isPrisoner periodElapsed paid timelyN6Request : Bool) : Bool :=
  isPrisoner && periodElapsed && !paid && !timelyN6Request

theorem art32_electronic_monotone (uc : Cents) (p : Person) (a b : Cents) (h : a ≤ b)
    (ha : electronicMandatory uc p a = true) : electronicMandatory uc p b = true := by
  unfold electronicMandatory at *
  unfold Cents at *
  cases p <;> simp_all <;> omega

theorem art32_usable_le_balance (balance fund : Cents) (hb : 0 ≤ balance) (hf : 0 ≤ fund) :
    prisonAccountUsable balance fund ≤ balance := by
  unfold prisonAccountUsable; unfold Cents at *; omega

/-! ## Art. 33 — Pagamento em prestações -/

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 1 (vigor 2020-04-01). Instalments may be requested (with reasons) only
when the amount is at least 3 UC. -/
def instalmentsEligible (uc value : Cents) (reasoned : Bool) : Bool :=
  reasoned && decide (value ≥ 3 * uc)

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 1 a) (vigor 2020-04-01). Ceiling of regime a): 12 UC for a pessoa
singular, 20 UC for a pessoa colectiva. -/
def regimeACeiling (uc : Cents) : Person → Cents
  | .singular => 12 * uc
  | .colectiva => 20 * uc

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 1 a) (vigor 2020-04-01). Regime a) applies when the total does not
exceed the ceiling. -/
def regimeA (uc : Cents) (p : Person) (value : Cents) : Bool :=
  decide (value ≤ regimeACeiling uc p)

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 1 b) (vigor 2020-04-01). Maximum number of monthly instalments: 6 in
regime a), 12 above the ceiling. -/
def maxInstalments (uc : Cents) (p : Person) (value : Cents) : Nat :=
  if regimeA uc p value then 6 else 12

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 1 b) (vigor 2020-04-01). Smallest instalment meets the minimum:
0,5 UC in regime a) (`2 * m ≥ uc`), 1 UC in regime b). -/
def minInstalmentOk (uc : Cents) (p : Person) (value m : Cents) : Bool :=
  if regimeA uc p value then decide (2 * m ≥ uc) else decide (m ≥ uc)

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 2 (vigor 2020-04-01). A plan of `k` monthly instalments, smallest `m`,
for `value`, is valid when the request is eligible, sent within the voluntary period, `1 ≤ k ≤` the maximum, every
instalment meets the minimum, and `k` instalments of at least `m` can sum to the value. -/
def planValid (uc : Cents) (p : Person) (value : Cents) (reasoned : Bool) (requestDate periodEnd : Date)
    (k : Nat) (m : Cents) : Bool :=
  instalmentsEligible uc value reasoned && decide (requestDate ≤ periodEnd) &&
    decide (1 ≤ k) && decide (k ≤ maxInstalments uc p value) &&
    minInstalmentOk uc p value m && decide ((k : Int) * m ≤ value)

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 3 (vigor 2020-04-01). The first instalment is due within
10 days of the notification of the order granting the request. -/
def firstInstalmentDeadline (urgente : Bool) (notification : Date) : Date :=
  fimProcessual urgente notification 10

/-- Notified on 10 July 2026: the last day is 7 September, and 20 July in an urgent process. -/
example : firstInstalmentDeadline false ⟨2026, 7, 10⟩ = ⟨2026, 9, 7⟩ ∧
    firstInstalmentDeadline true ⟨2026, 7, 10⟩ = ⟨2026, 7, 20⟩ := by
  decide +kernel

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 3 (vigor 2020-04-01). Day of instalment `i` (0 = the
first payment itself): the corresponding day `i` months after the first payment, passed to a working
day.

Source: DL 47344/1966 [anexo] arts. 279 c) e 296 (vigor 1900-01-01). A month without that day ends
on its last day.

Source: Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). An end on a day the courts are closed
moves to the next working day. -/
def instalmentDueDate (firstPayment : Date) (i : Nat) : Date :=
  if i = 0 then firstPayment
  else Date.ofDays (roll calendario.opn (addMonths firstPayment i).toDays)

/-- First payment on 31 January 2026: 28 February is a Saturday, so the second instalment is due on
2 March; the third is due on 31 March. -/
example : [0, 1, 2].map (instalmentDueDate ⟨2026, 1, 31⟩) =
    [⟨2026, 1, 31⟩, ⟨2026, 3, 2⟩, ⟨2026, 3, 31⟩] := by
  decide +kernel

/-- Source: DL 34/2008 [anexo3] art. 33 n.º 4 (vigor 2020-04-01). Failure to pay one instalment makes all the
following ones due: the instalments due at once after a default on instalment `j` of `k`. -/
def acceleratedInstalments (k j : Nat) : Nat := k - (j + 1)

/-- At every eligible value, the longest plan the regime allows is attainable with exactly the minimum instalment. -/
theorem art33_max_plan_feasible (uc value : Cents) (p : Person)
    (helig : instalmentsEligible uc value true = true) :
    if regimeA uc p value then 2 * value ≥ 6 * uc else value ≥ 12 * uc := by
  unfold instalmentsEligible at helig
  unfold regimeA regimeACeiling
  unfold Cents at *
  cases p <;> simp_all <;> split <;> omega

/-- Between 12 UC and 20 UC a pessoa singular may pay in 12 instalments, a pessoa colectiva only in 6. -/
theorem art33_colectiva_fewer_instalments (uc value : Cents)
    (h1 : 12 * uc < value) (h2 : value ≤ 20 * uc) :
    maxInstalments uc .singular value = 12 ∧ maxInstalments uc .colectiva value = 6 := by
  unfold maxInstalments regimeA regimeACeiling
  unfold Cents at *
  constructor
  · have : ¬ value ≤ 12 * uc := by omega
    simp [this]
  · simp [h2]

/-- Crossing 12 UC (pessoa singular) doubles both the maximum count and the minimum instalment. -/
theorem art33_cliff_singular (uc : Cents) (huc : 0 < uc) :
    maxInstalments uc .singular (12 * uc) = 6 ∧ maxInstalments uc .singular (12 * uc + 1) = 12 ∧
    minInstalmentOk uc .singular (12 * uc) ((uc + 1) / 2) = true ∧
    minInstalmentOk uc .singular (12 * uc + 1) ((uc + 1) / 2) = (decide (uc ≤ 1)) := by
  unfold maxInstalments minInstalmentOk regimeA regimeACeiling
  unfold Cents at *
  have h : ¬ (12 * uc + 1 ≤ 12 * uc) := by omega
  refine ⟨by simp, by simp [h], ?_, ?_⟩
  · simp; omega
  · simp only [h, decide_false, Bool.false_eq_true, if_false]
    by_cases h1 : uc ≤ 1
    · have : (uc + 1) / 2 ≥ uc := by omega
      simp [h1, this]
    · have : ¬ (uc + 1) / 2 ≥ uc := by omega
      simp [h1, this]

/-! ## Art. 37 — Prescrição -/

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 1 (vigor 2019-04-27). Prescription period in years, unless a special law
provides otherwise. -/
def prescriptionYears (specialLawYears : Option Nat) : Nat := specialLawYears.getD 5

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 1 (vigor 2019-04-27). Last day of the custas credit:
five years (or the special-law period) after the notification of the right to request the refund.
The end does not pass from a Sunday or holiday. -/
def custasLastDay (notification : Date) (specialLawYears : Option Nat) : Date :=
  addMonths notification (12 * prescriptionYears specialLawYears)

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 1 (vigor 2019-04-27). Last day of the right to the
refund of deposits: the same period, with the end passed from a Sunday or holiday. -/
def refundLastDay (notification : Date) (specialLawYears : Option Nat) : Date :=
  passaFim (custasLastDay notification specialLawYears)

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 1 (vigor 2019-04-27). Whether the custas credit is
prescribed on `today`.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def custasPrescribed (notification today : Date) (specialLawYears : Option Nat) : Bool :=
  decide (custasLastDay notification specialLawYears < today)

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 1 (vigor 2019-04-27). Whether the right to the refund
of deposits is prescribed on `today`. -/
def refundPrescribed (notification today : Date) (specialLawYears : Option Nat) : Bool :=
  decide (refundLastDay notification specialLawYears < today)

/-- Notified on 9 March 2020: the five years end on Sunday, 9 March 2025. The refund can still be
claimed on Monday, the 10th; the custas credit is already prescribed. -/
example :
    custasPrescribed ⟨2020, 3, 9⟩ ⟨2025, 3, 10⟩ none = true ∧
    refundPrescribed ⟨2020, 3, 9⟩ ⟨2025, 3, 10⟩ none = false ∧
    refundPrescribed ⟨2020, 3, 9⟩ ⟨2025, 3, 11⟩ none = true := by
  decide +kernel

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 3 (vigor 2019-04-27). Moratory interest on a returned deposit at the
minimum legal rate (`rate` milli-percent per year, a parameter) from the deposit date to the notification: exact
numerator, to be divided by `interestDenominator dayBasis` (in cents). -/
def refundInterestNumerator (deposit : Cents) (rate : Rate) (depositDate notification : Date) : Int :=
  scaled deposit rate * ((notification.toDays : Int) - depositDate.toDays)

def interestDenominator (dayBasis : Nat) : Int := 100000 * dayBasis

/-- Source: DL 34/2008 [anexo3] art. 37 n.º 3 (vigor 2019-04-27). Amount returned: the deposit plus the moratory
interest, both scaled by the interest denominator. -/
def refundScaled (deposit : Cents) (rate : Rate) (depositDate notification : Date) (dayBasis : Nat) : Int :=
  deposit * interestDenominator dayBasis + refundInterestNumerator deposit rate depositDate notification

/-- Interest never lowers the refund when the rate is non-negative and notification follows the deposit. -/
theorem art37_refund_ge_deposit (deposit : Cents) (rate : Rate) (d n : Date) (b : Nat)
    (hd : 0 ≤ deposit) (hr : 0 ≤ rate) (hle : d.toDays ≤ n.toDays) :
    deposit * interestDenominator b ≤ refundScaled deposit rate d n b := by
  unfold refundScaled refundInterestNumerator scaled
  unfold Cents Rate at *
  have h1 : 0 ≤ deposit * rate := Int.mul_nonneg hd hr
  have h2 : (0 : Int) ≤ (n.toDays : Int) - d.toDays := by omega
  have := Int.mul_nonneg h1 h2
  omega

example : custasLastDay ⟨2024, 2, 29⟩ none = ⟨2029, 2, 28⟩ := by decide

end Law.Acts.DL_34_2008.P014
