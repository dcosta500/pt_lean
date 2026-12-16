import Law.Common

/-!
# DLR n.º 26/2022/M (Orçamento da Região Autónoma da Madeira para 2023), batch 014

Published in the Diário da República n.º 250/2022, Série I, of 2022-12-29 (header of every article in the DB).

## Articles formalized
* 92: use of consigned bank and treasury balances (public interest, no delay to third parties, repaid by the end
  of the 2023 economic year).
* 93: SNC-AP obligation (n.º 1), certified accounting systems in 2023 (n.º 2), S3CP submission in 2023 (n.º 3) and the
  10 % freeze of appropriations or retention of transfers on failure (n.º 4).
* 102: 2023 collections deposited by 2024-01-31 may be counted as of 2023-12-31.
* 105: caution regime of DLR 30/2013/M art. 2 n.º 4 extended to 2023-12-31 (n.º 1); release period of art. 3 n.º 1,
  4, 5 becomes two years (n.º 2) for requests from 2023-01-01 (n.º 3); compared with the DLR 30/2013/M text read
  from the DB (art. 2 n.º 4: contracts until 2016-12-31; art. 3 n.º 1, 4, 5: "prazo de um ano").

## Modelling choices and readings
* Judgment facts ("motivos de interesse público", conformity of the systems, deadlines of UNILEO Norma Técnica
  n.º 1/2017) are `Bool` inputs. Money in cents, rates in milli-percent; the 10 % is kept exact (10⁻⁵ cent).
* 92: "ano económico de 2023" is read as ending 2023-12-31; a use never repaid is not allowed.
* 93 n.º 4: "consoante a situação aplicável" is read as: freeze of own appropriations, or retention of transfers from
  the regional budget, never both (`s3cp_sanction_one_channel`). The base (monthly appropriations/transfers of the
  months after the failure) is an input.
* 102: "cobranças efetuadas em 2023" is read as the collection year being 2023; deposits on or before 2024-01-31.
* 105: years added to a date keep month and day. The DB text of DLR 30/2013/M is its 2013 version, where the regime
  ended on 2016-12-31; extending it "até 31 de dezembro de 2023" presupposes intermediate extensions not visible in
  that text (noted, DB artefact, not a finding). n.º 3 counts by the request date: a contractor whose one-year period
  ended in 2022 but who files on or after 2023-01-01 must wait two years (`late_requester_must_wait`), as the text
  says; noted.

## Findings
None.

## Left out
93 n.º 1-2 beyond the obligation flags (no decidable threshold). Nothing triaged.
-/

namespace Law.Acts.DLR_26_2022_M.P014

open Law

/-! ## Article 92 — treasury balances -/

/-- Source: DLR 26/2022/M [decreto] art. 92 (vigor 1900-01-01). End of the 2023 economic year, the repayment
deadline. -/
def repaymentDeadline : Date := ⟨2023, 12, 31⟩

/-- Source: DLR 26/2022/M [decreto] art. 92 (vigor 1900-01-01). Consigned bank/treasury balances may be used
exceptionally, for reasons of public interest, without delaying funds owed to third parties, if the amount used is
repaid by the end of 2023. -/
def consignedBalanceUseOk (publicInterest noDelayToThirdParties : Bool) (repaid : Option Date) : Bool :=
  publicInterest && noDelayToThirdParties &&
  match repaid with
  | some d => decide (d ≤ repaymentDeadline)
  | none => false

/-- A use repaid on 2024-01-01 fails, whatever the public interest. -/
theorem late_repayment_fails (p n : Bool) : consignedBalanceUseOk p n (some ⟨2024, 1, 1⟩) = false := by
  cases p <;> cases n <;> decide

/-! ## Article 93 — SNC-AP and S3CP -/

structure AccountingEntity where
  /-- Service of the regional public administration in national accounts (reclassified public companies
  included). -/
  inRegionalAPNationalAccounts : Bool
  usesSncAp : Bool
  /-- n.º 2: certified accounting systems meeting the S3CP integration needs. -/
  certifiedSystems : Bool
  /-- n.º 3: financial statements submitted in the S3CP in the terms and deadlines of UNILEO NT 1/2017. -/
  s3cpSubmittedOnTime : Bool
  deriving Repr

/-- Source: DLR 26/2022/M [decreto] art. 93 n.º 1 e 2 (vigor 1900-01-01). In-scope entities must use SNC-AP and,
in 2023, certified accounting systems. -/
def accountingCompliant (e : AccountingEntity) : Bool :=
  !e.inRegionalAPNationalAccounts || (e.usesSncAp && e.certifiedSystems)

inductive FundingSituation | ownAppropriations | transfersFromBudget
  deriving DecidableEq, Repr

/-- (frozen, retained), in 10⁻⁵ cent. -/
structure Sanction where
  frozenScaled : Int
  retainedScaled : Int
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 93 n.º 3 e 4 (vigor 1900-01-01). Failure of an in-scope entity to submit
in the S3CP freezes 10 % of its appropriations or retains 10 % of the transfers from the regional budget, according
to its situation, in the month(s) after the failure. -/
def s3cpSanction (e : AccountingEntity) (situation : FundingSituation) (base : Cents) : Sanction :=
  if e.inRegionalAPNationalAccounts && !e.s3cpSubmittedOnTime then
    match situation with
    | .ownAppropriations => ⟨scaled base 10000, 0⟩
    | .transfersFromBudget => ⟨0, scaled base 10000⟩
  else ⟨0, 0⟩

/-- The sanction runs through one channel only and never exceeds 10 % of the base. -/
theorem s3cp_sanction_one_channel (e : AccountingEntity) (s : FundingSituation) (base : Cents) (h : 0 ≤ base) :
    let r := s3cpSanction e s base
    (r.frozenScaled = 0 ∨ r.retainedScaled = 0) ∧ r.frozenScaled + r.retainedScaled ≤ scaled base 10000 := by
  unfold s3cpSanction scaled
  unfold Cents at *
  split <;> (try cases s) <;> simp <;> omega

/-! ## Article 102 — collections -/

/-- Source: DLR 26/2022/M [decreto] art. 102 (vigor 1900-01-01). Revenue from 2023 collections deposited by
2024-01-31 may exceptionally be counted as of 2023-12-31. -/
def mayCountAs2023 (collected deposited : Date) : Bool :=
  collected.y == 2023 && decide (deposited ≤ (⟨2024, 1, 31⟩ : Date))

/-! ## Article 105 — caution regime of DLR 30/2013/M -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original regime: contracts concluded by
2016-12-31. -/
def cautionRegimeEnd2013 : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 26/2022/M [decreto] art. 105 n.º 1 (vigor 1900-01-01). Regime extended to 2023-12-31. -/
def cautionRegimeEnd2023 : Date := ⟨2023, 12, 31⟩

/-- Source: DLR 26/2022/M [decreto] art. 105 n.º 1 (vigor 1900-01-01). Contracts concluded by 2023-12-31 are
covered. -/
def cautionContractCovered (concluded : Date) : Bool := decide (concluded ≤ cautionRegimeEnd2023)

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1, 4 e 5 (vigor 2013-12-10). Release after one year. -/
def releasePeriod2013 : Nat := 1

/-- Source: DLR 26/2022/M [decreto] art. 105 n.º 3 (vigor 1900-01-01). The new period applies to requests from
2023-01-01. -/
def newPeriodFrom : Date := ⟨2023, 1, 1⟩

/-- Source: DLR 26/2022/M [decreto] art. 105 n.º 2 e 3 (vigor 1900-01-01). Two years for requests filed from
2023-01-01, one year before. -/
def releasePeriodYears (request : Date) : Nat :=
  if newPeriodFrom ≤ request then 2 else releasePeriod2013

/-- Source: DLR 26/2022/M [decreto] art. 105 n.º 2 (vigor 1900-01-01). A release request is timely if the period,
counted from provisional reception (or start of service), has elapsed. -/
def releaseTimely (start request : Date) : Bool :=
  decide ((⟨start.y + releasePeriodYears request, start.m, start.d⟩ : Date) ≤ request)

/-- Reception on 2021-06-01: a request on 2022-12-31 is timely, the same request on 2023-01-01 is not. -/
theorem late_requester_must_wait :
    releaseTimely ⟨2021, 6, 1⟩ ⟨2022, 12, 31⟩ = true ∧ releaseTimely ⟨2021, 6, 1⟩ ⟨2023, 1, 1⟩ = false := by
  decide +kernel

/-- Contracts concluded in 2017-2023 are covered only thanks to the extension. -/
theorem extension_widens_scope :
    (⟨2016, 12, 31⟩ : Date) = cautionRegimeEnd2013 ∧
    cautionContractCovered ⟨2023, 6, 1⟩ = true ∧ ¬ ((⟨2023, 6, 1⟩ : Date) ≤ cautionRegimeEnd2013) := by
  decide +kernel

end Law.Acts.DLR_26_2022_M.P014
