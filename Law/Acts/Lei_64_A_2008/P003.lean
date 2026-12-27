import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 64-A/2008: prescrição de depósitos judiciais (art. 172) e redução dos prazos de pagamento (art. 173)

## Articles formalized (source: `Lei 64-A/2008`, ctx `[decreto]`)
* art. 172 n.º 1-2: five-year prescription of the right to the return of sums deposited in judicial proceedings; the
  prescribed sums are lost in favour of the IGFIJ, I. P.
* art. 173 n.º 2-4: reinforcement of the provisional appropriation (ceiling 100 million euros), and the 2009 loans of
  the autonomous regions and municipalities for paying suppliers (conditions and ceilings).

## Modelling choices and readings
* Art. 172 n.º 1: "cinco anos, a contar da data em que o titular for, ou tenha sido, notificado"
  is read, as in CC art. 279, with the notification day excluded; the period ends on the same day
  and month five years later (or the last day of the month when that day does not exist, 29
  February). The right is extinguished once the period has run, i.e. on every day strictly after the
  last day. A special law to the contrary ("lei especial") is a
  `Bool` input. If the holder was never notified, the period never starts (`none`).
  An end on a Sunday or holiday passes to the next working day (CC arts. 279 e) and 296,
  `passaFim`): the holder exercises the right by an act. The other reading: a prescription is a
  duration, and its end does not pass.
* Art. 172 n.º 1, holders notified before 1 January 2009 (entry into force, art. 174): "ou tenha
  sido" is read to the letter, so the five years run from the notification, and a right notified
  in 2003 is prescribed on the first day of the law. In the other reading
  (`prescriptionLastDay297`), CC art. 297 n.º 1 applies: the new and shorter period only runs from
  the entry into force, unless less time was left under the old law.
* Art. 172 n.º 2: the sum is lost to the IGFIJ exactly when n.º 1 prescribed it.
* Art. 173 n.º 1 (budget-change authorisation to the Government), n.º 5 (the general loan limit of Lei 2/2007 art. 39
  n.º 2 does not prevent the loan) and n.º 6 (municipalities remain bound by Lei 2/2007 art. 37 n.º 2) are not
  separate computations: n.º 1 is a standing authorisation without amount, n.º 5-6 only refer to another act. n.º 5
  is encoded as the fact that the general limit is not consulted in `loanAllowed`; n.º 6 is left out.
* Art. 173 n.º 2: "até ao montante de 100 milhões de euros" is read as a ceiling on the reinforcement, and the
  authorisation is only for purposes that cannot be met through the n.º 1 mechanism (`needsExtra`, a `Bool`).
* Art. 173 n.º 3-4: "durante o ano de 2009" is the calendar year 2009 for the date of signing. "Não resulte um aumento
  do endividamento líquido" is `netDebtAfter ≤ netDebtBefore`. The ceiling of n.º 4 is the amount of the debt
  recorded at the end of the first semester of 2008 and communicated in the third quarter of 2008 (amount given as
  input, `registeredDebt`); the text does not require the loan to be
  limited to the debt actually being paid, so that is not modelled.

## Findings
None.

## Left out
Art. 173 n.º 1, 5 (as a standalone rule) and 6, see above.
-/

namespace Law.Acts.Lei_64_A_2008.P003

open Law
open Law.Prazos (addMonths passaFim)

/-- Source: Lei 64-A/2008 [decreto] art. 174 (vigor 1900-01-01). The Lei enters into force on
1 January 2009. -/
def entryIntoForce : Date := ⟨2009, 1, 1⟩

/-- Last day of the five years from the notification, that day excluded, passed from a Sunday or
holiday.

Source: Lei 64-A/2008 [decreto] art. 172 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def prescriptionLastDay (notified : Date) : Date := passaFim (addMonths notified 60)

/-- The other reading, for a notification before the entry into force: the five years run from the
entry into force, unless the period of the old law ends earlier (`oldLawEnd`). The earlier of the
two ends is then passed from a Sunday or holiday.
Source: DL 47344/1966 [anexo] art. 297 n.º 1 (vigor 1900-01-01). -/
def prescriptionLastDay297 (notified oldLawEnd : Date) : Date :=
  if entryIntoForce ≤ notified then prescriptionLastDay notified
  else passaFim (if oldLawEnd < addMonths entryIntoForce 60 then oldLawEnd
    else addMonths entryIntoForce 60)

/-- Notified on 10 March 2003, with an old period of 20 years: to the letter the five years were
over before the law existed; under CC art. 297 they end on 1 January 2014, a holiday, so the last
day is 2 January. -/
theorem prescription_readings_differ :
    prescriptionLastDay ⟨2003, 3, 10⟩ = ⟨2008, 3, 10⟩ ∧
    prescriptionLastDay297 ⟨2003, 3, 10⟩ ⟨2023, 3, 10⟩ = ⟨2014, 1, 2⟩ := by decide +kernel

/-- Source: Lei 64-A/2008 [decreto] art. 172 n.º 1 (vigor 1900-01-01). Right to the return of sums
deposited in judicial proceedings prescribes five years after the holder was notified of the right
to request it, unless a special law provides otherwise. Nothing prescribes by this article before
the entry into force. -/
def depositPrescribed (notified : Option Date) (today : Date) (specialLawOtherwise : Bool) : Bool :=
  match notified with
  | none => false
  | some n => !specialLawOtherwise && decide (entryIntoForce ≤ today) &&
      decide (prescriptionLastDay n < today)

/-- Notified on 9 March 2020: the five years end on Sunday, 9 March 2025, and the right is still
alive on Monday. -/
example : [10, 11].map (fun d => depositPrescribed (some ⟨2020, 3, 9⟩) ⟨2025, 3, d⟩ false) =
    [false, true] := by
  decide +kernel

/-- Source: Lei 64-A/2008 [decreto] art. 172 n.º 2 (vigor 1900-01-01). Sums prescribed under n.º 1 are considered
lost in favour of the IGFIJ, I. P. -/
def lostToIGFIJ (notified : Option Date) (today : Date) (specialLawOtherwise : Bool) : Bool :=
  depositPrescribed notified today specialLawOtherwise

/-- With the law in force, the right is still alive on the last day of the period and dies the day
after. -/
theorem prescribed_only_after_last_day (n today : Date) (h : entryIntoForce ≤ today) :
    depositPrescribed (some n) today false = true ↔ prescriptionLastDay n < today := by
  simp [depositPrescribed, h]

/-- A special law excluding the rule prevents the loss to the IGFIJ in all cases. -/
theorem special_law_prevents_loss (n : Option Date) (today : Date) :
    lostToIGFIJ n today true = false := by
  cases n <;> simp [lostToIGFIJ, depositPrescribed]

/-- Without notification the period never starts, so nothing is ever lost. -/
theorem no_notification_no_loss (today : Date) (s : Bool) :
    lostToIGFIJ none today s = false := rfl

/-- Source: Lei 64-A/2008 [decreto] art. 173 n.º 2 (vigor 1900-01-01). Reinforcement of the provisional appropriation
is authorised up to 100 million euros (10 000 000 000 cents), only for payment-term objectives that cannot be met
through the n.º 1 mechanism. -/
def provisionalReinforcementAllowed (needsExtra : Bool) (amount : Cents) : Bool :=
  needsExtra && decide (0 ≤ amount) && decide (amount ≤ 10000000000)

/-- Which entity is borrowing under art. 173 n.º 3-4. -/
inductive Borrower where
  | autonomousRegion
  | municipality
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 173 n.º 4 (vigor 1900-01-01). Ceiling of the medium and long-term loan: the
debt for goods, services and capital goods of a region, respectively the debt to suppliers of a municipality, recorded
at the end of the first semester of 2008 (the amount, as communicated, is the input). -/
def loanCeiling (_b : Borrower) (registeredDebt : Cents) : Cents := registeredDebt

/-- Source: Lei 64-A/2008 [decreto] art. 173 n.º 3 (vigor 1900-01-01). During 2009 regions and
municipalities may take medium and long-term loans to pay debts to suppliers (`paysSuppliers`),
under a contract with the State, if they do not raise net debt; n.º 4: within the ceiling; n.º 5:
the general limit of Lei 2/2007 art. 39 n.º 2 is not consulted. -/
def loanAllowed (b : Borrower) (signing : Date)
    (mediumLongTerm paysSuppliers stateContract : Bool)
    (netDebtBefore netDebtAfter : Cents) (registeredDebt amount : Cents) : Bool :=
  decide (signing.y = 2009) && mediumLongTerm && paysSuppliers && stateContract &&
  decide (netDebtAfter ≤ netDebtBefore) && decide (amount ≤ loanCeiling b registeredDebt)

/-- A loan for anything else, such as public works, is not allowed by this article. -/
theorem no_loan_for_other_purposes (b : Borrower) (d : Date) (m s : Bool) (n1 n2 r a : Cents) :
    loanAllowed b d m false s n1 n2 r a = false := by
  simp [loanAllowed]

/-- No loan is allowed outside 2009. -/
theorem no_loan_outside_2009 (b : Borrower) (d : Date) (h : d.y ≠ 2009) (m p s : Bool)
    (n1 n2 r a : Cents) :
    loanAllowed b d m p s n1 n2 r a = false := by
  simp [loanAllowed, h]

/-- A loan that raises net debt is never allowed. -/
theorem no_loan_raising_net_debt (b : Borrower) (d : Date) (m p s : Bool)
    (n1 n2 r a : Cents) (h : n1 < n2) :
    loanAllowed b d m p s n1 n2 r a = false := by
  have : ¬ n2 ≤ n1 := Int.not_le.mpr h
  simp [loanAllowed, this]

end Law.Acts.Lei_64_A_2008.P003
