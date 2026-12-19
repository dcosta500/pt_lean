import Law.Common

/-!
# DLR 18/2020/M (Madeira budget 2021), Capítulo XII, arts. 90, 93, 94, 100, 103

Formalized:
* art. 90 — arrears on regional leases/concessions: the public entity party to the contract must start
  extrajudicial or judicial recovery when non-payment exceeds 90 days and no voluntary settlement was concluded
  (n.º 2); quarterly reporting to the patrimony department (n.º 3).
* art. 93 — exceptional use of treasury balances (including earmarked ones), conditioned on public interest and on
  no delay to third parties; earmarked sums must be replaced by the end of the 2021 economic year.
* art. 94 n.º 4 — failure to submit financial statements to S3CP (n.º 3) freezes 10 % of the appropriations or
  retains 10 % of the transfers, in the month(s) after the failure.
* art. 100 — revenue collected in 2021 and deposited by 31-01-2022 may be referred to 31-12-2021.
* art. 103 — DLR 30/2013/M: exceptional regime extended to 31-12-2021 (n.º 1); the waiting period of
  art. 3 n.os 1, 4, 5 becomes two years (n.º 2), only for requests from 01-01-2021 (n.º 3).

Readings / modelling choices:
* art. 90 n.º 2 "prazo superior a 90 dias" is strict: exactly 90 days of arrears does not trigger the duty.
* art. 93: "interesse público" and "não resulte qualquer atraso" are judgment inputs (`Bool`). Only the use of
  earmarked balances ("neste caso") carries the repayment duty.
* art. 94 n.º 4: which of the two measures applies ("consoante a situação aplicável") is an input; the 10 % base
  is the monthly appropriation or transfer, rounded down to the cent.
* art. 103: the waiting period is modelled in years; the original value (one year) is read from DLR 30/2013/M
  art. 3 n.os 1, 4, 5 and the original contract cut-off (31-12-2016) from its art. 2 n.º 4. Art. 103 n.º 1 refers
  to "n.º 4 do artigo 2.º", which is indeed that cut-off, so it is read as moving it to 31-12-2021.

Triaged: art. 91 (superseded — a 2021 programme).

Notes (not findings):
* art. 103 n.º 2 changes only the "prazo"; DLR 30/2013/M art. 3 n.º 5 also allows release "com a periodicidade
  anual", which the amendment leaves untouched.
* art. 103 n.º 3 ties the new period to the request date, not to the contract or reception date
  (`request_date_cliff`).
* arts. 93, 94 n.os 2-3 and 100 are by their own text limited to the 2021 economic year.

Findings: none.
-/

namespace Law.Acts.DLR_18_2020_M.P014

open Law

/-! ## Art. 90 — arrears on leases and concessions -/

/-- Source: DLR 18/2020/M [decreto] art. 90 n.º 2 (vigor 1900-01-01). The public party must start extrajudicial or
judicial recovery when arrears exceed 90 days and no voluntary settlement agreement was concluded. -/
def mustStartRecovery (daysOverdue : Nat) (voluntaryAgreement : Bool) : Bool :=
  decide (daysOverdue > 90) && !voluntaryAgreement

/-- Source: DLR 18/2020/M [decreto] art. 90 n.º 3 (vigor 1900-01-01). Reports to the patrimony department are
quarterly: four per year. -/
def reportsPerYear : Nat := 12 / 3

theorem recovery_strict_at_90 : mustStartRecovery 90 false = false ∧ mustStartRecovery 91 false = true := by
  decide

/-- A voluntary settlement always suspends the duty to sue, however old the debt. -/
theorem agreement_blocks_recovery (d : Nat) : mustStartRecovery d true = false := by
  simp [mustStartRecovery]

theorem recovery_monotone (d e : Nat) (a : Bool) (h : d ≤ e) :
    mustStartRecovery d a = true → mustStartRecovery e a = true := by
  simp only [mustStartRecovery, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩; exact ⟨by omega, h2⟩

/-! ## Art. 93 — treasury balances -/

/-- Source: DLR 18/2020/M [decreto] art. 93 (vigor 1900-01-01). Deadline for replacing earmarked balances used:
end of the 2021 economic year. -/
def earmarkedRepaymentDeadline : Date := ⟨2021, 12, 31⟩

/-- Source: DLR 18/2020/M [decreto] art. 93 (vigor 1900-01-01). The Regional Government may use treasury balances
only exceptionally, for public interest, and if no delay in delivering funds to third parties results. -/
def mayUseBalances (publicInterest noDelayToThirdParties : Bool) : Bool :=
  publicInterest && noDelayToThirdParties

/-- Source: DLR 18/2020/M [decreto] art. 93 (vigor 1900-01-01). Use is lawful when allowed and, for earmarked
balances, the amount is replaced by 31-12-2021 (`repaidOn = none`: not replaced). -/
def balanceUseLawful (publicInterest noDelay earmarked : Bool) (repaidOn : Option Date) : Bool :=
  mayUseBalances publicInterest noDelay &&
    (!earmarked || match repaidOn with
      | some t => decide (t ≤ earmarkedRepaymentDeadline)
      | none => false)

theorem earmarked_unrepaid_unlawful (p n : Bool) : balanceUseLawful p n true none = false := by
  cases p <;> cases n <;> rfl

theorem earmarked_repaid_jan2022_unlawful :
    balanceUseLawful true true true (some ⟨2022, 1, 1⟩) = false := by decide

/-! ## Art. 94 n.º 4 — S3CP reporting sanction -/

/-- How the entity is funded from the regional budget ("consoante a situação aplicável"). -/
inductive Funding | ownAppropriations | transfers
  deriving DecidableEq, Repr

/-- Source: DLR 18/2020/M [decreto] art. 94 n.º 4 (vigor 1900-01-01). Sanction rate: 10 % (milli-percent). -/
def sanctionRate : Rate := 10000

/-- Source: DLR 18/2020/M [decreto] art. 94 n.º 3 e n.º 4 (vigor 1900-01-01). Amount frozen (appropriations) or
retained (transfers) in each month following failure to submit the financial statements to S3CP; zero when
compliant. Rounded down to the cent. -/
def sanctionAmount (submitted : Bool) (_f : Funding) (monthlyBase : Cents) : Cents :=
  if submitted then 0 else scaled monthlyBase sanctionRate / 100000

theorem sanction_le_tenth (f : Funding) (b : Cents) (hb : 0 ≤ b) :
    0 ≤ sanctionAmount false f b ∧ sanctionAmount false f b * 10 ≤ b := by
  simp only [sanctionAmount, scaled, sanctionRate, Cents] at *
  constructor <;> omega

theorem no_sanction_if_submitted (f : Funding) (b : Cents) : sanctionAmount true f b = 0 := rfl

/-! ## Art. 100 — collections -/

/-- Source: DLR 18/2020/M [decreto] art. 100 (vigor 1900-01-01). Last deposit date for 2021 collections to be
referred to 31-12-2021. -/
def depositCutoff : Date := ⟨2022, 1, 31⟩

/-- Source: DLR 18/2020/M [decreto] art. 100 (vigor 1900-01-01). Revenue collected in 2021 and deposited by
31-01-2022 may exceptionally be referred to 31-12-2021. -/
def mayReferTo2021 (collectionYear : Nat) (deposit : Date) : Bool :=
  collectionYear == 2021 && decide (deposit ≤ depositCutoff)

theorem feb_deposit_not_referred : mayReferTo2021 2021 ⟨2022, 2, 1⟩ = false := by decide

theorem collections_2022_never_referred (d : Date) : mayReferTo2021 2022 d = false := by
  simp [mayReferTo2021]

/-! ## Art. 103 — DLR 30/2013/M (release of guarantees) -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original cut-off: contracts concluded until
31-12-2016. -/
def originalContractCutoff : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 18/2020/M [decreto] art. 103 n.º 1 (vigor 1900-01-01). Exceptional regime extended to contracts
concluded until 31-12-2021. -/
def extendedContractCutoff : Date := ⟨2021, 12, 31⟩

/-- Source: DLR 18/2020/M [decreto] art. 103 n.º 1 (vigor 1900-01-01). Whether a contract falls in the extended
exceptional regime by its conclusion date. -/
def inExceptionalRegime (concluded : Date) : Bool := decide (concluded ≤ extendedContractCutoff)

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1 (vigor 2013-12-10). Original waiting period before release: one
year (same in n.os 4 and 5). -/
def originalWaitYears : Nat := 1

/-- Source: DLR 18/2020/M [decreto] art. 103 n.º 2 e n.º 3 (vigor 1900-01-01). Waiting period (years) under
DLR 30/2013/M art. 3 n.os 1, 4, 5: two years for requests made from 01-01-2021, otherwise the original one year. -/
def waitYears (request : Date) : Nat :=
  if (⟨2021, 1, 1⟩ : Date) ≤ request then 2 else originalWaitYears

/-- The extension covers contracts concluded in 2017–2021 that the original regime excluded. -/
theorem extension_gap : inExceptionalRegime ⟨2018, 6, 1⟩ = true ∧
    decide ((⟨2018, 6, 1⟩ : Date) ≤ originalContractCutoff) = false := by decide

/-- The amendment lengthens, never shortens, the wait: the regime becomes less favourable to contractors. -/
theorem wait_never_shorter (r : Date) : originalWaitYears ≤ waitYears r := by
  unfold waitYears originalWaitYears; split <;> omega

/-- Cliff on the request date: a request on 31-12-2020 waits one year, one a day later two. -/
theorem request_date_cliff :
    waitYears ⟨2020, 12, 31⟩ = 1 ∧ waitYears ⟨2021, 1, 1⟩ = 2 := by decide

end Law.Acts.DLR_18_2020_M.P014
