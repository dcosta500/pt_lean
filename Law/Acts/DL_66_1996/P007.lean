import Law.Common

/-!
# DL 66/96 (Regime jurídico dos emolumentos do Tribunal de Contas), anexo, arts. 5-19 (batch 007)

## Articles formalized
* 5: emoluments in prior review (fiscalização prévia): 2,5 % of the monthly gross pay excluding supplements
  (min. 3 % VR) for personnel acts; 1 ‰ of the value (min. 6 % VR) for other acts and contracts; base of
  periodic contracts (total value if the term is under one year, else annual value); minimum fee when the
  decision is unfavourable or late.
* 7: payment within 30 days of the start of execution for fees transferred under art. 6 n.º 2; no payment under
  the reviewed act until the fees are paid (save special law); joint liability of the authorising officials.
* 9: accounts verification: 1 % (general) or 0,2 % (local authorities) of own revenue, profits for military
  factories and companies, exclusions from own revenue, bounds 5-50 VR, minimum when there is no own revenue,
  several gerências in one exercise.
* 10: audits and other concomitant/successive control: fee fixed by the Tribunal between 5 and 50 VR, minimum
  without own revenue, reduction when audit firms are used at the entity's expense.
* 12: services without financial autonomy pay by 31 March of the year after the decision.
* 13: exemptions (extinct bodies, local authorities with own revenue ≤ 1500 VR, CGE and regional accounts).
* 14: fines / financial responsibility: 15 % of the sanction or reposição, capped at 1 VR, borne by the offender.
* 16: appeals: 20 % VR on liminar rejection, 40 % VR on judgment, paid by the appellant.
* 18: other processes: 40 % VR, payer named in the decision.
* 19: certificates: 3 % VR, paid when requested.

## Modelling choices and readings
* Money in integer cents (`Cents`); the VR (art. 2 n.º 3: index 100 of the general public-service pay scale) is
  a parameter `vr`. Percentages are `Rate` in milli-percent, so fees are in `scaled` units (10⁻⁵ cent) and
  "k vezes o VR" is `scaled vr (k * 100000)`. The rounding of art. 2 n.º 4 (to the next 100 escudos) is outside
  the batch and not modelled: all amounts are exact.
* 5 n.º 2 "vigência ... inferior a um ano" is a `Bool` input (`termUnderOneYear`).
* 9 n.º 3 gives the base (profits) but not the rate for military factories and companies; read as the 1 % of
  n.º 1 (they are not local authorities). A loss is read as a zero base, so the minimum of n.º 5 applies.
* 9 n.º 6 and 10 n.º 2 (no own revenue → minimum) coincide with the bounds of 9 n.º 5 / 10 n.º 1 applied to a
  zero base (`accountsFee_noRevenue_eq_zeroBase`): note, not a finding.
* 10 n.º 1: the amount chosen by the Tribunal "em função do âmbito, duração e meios" is an input, kept within
  the bounds. 10 n.º 3: the reduction is a judgment input; whether the reduced fee may fall below 5 VR is not
  settled by the text (modelled as a reduction down to 0 at most).
* 13 b) "receitas próprias da gerência" is read with the exclusions of 9 n.º 4.
* 13 b) and 9 n.º 2 together: a local authority with own revenue just above 1500 VR jumps from exemption to the
  5 VR minimum, and pays the flat minimum up to 2500 VR (`localAuthority_cliff`, `localAuthority_flat_band`).
  A policy cliff, recorded as a note.
* 12 is compared with the general deadline of art. 3 (defined locally, read in the DB): for a notification in the
  year of the decision, art. 12 always gives the later date (`art12_later_than_art3`).

## Findings
* 9 n.º 7: «a soma dos emolumentos liquidados em cada um dos processos deve respeitar os limites fixados no
  n.º 3». The limits (5 VR / 50 VR) are in n.º 5; n.º 3 only fixes the base (profits) for factories and
  companies and sets no limits: the reference does not match the paragraph that holds the limits.
  The theorems `multiGerencia_literal_exceeds_cap` and `multiGerencia_literal_exceeds_floor` only
  compare a model where each gerência is bounded on its own with one where the limits of n.º 5 apply
  to the sum; the difference arises only on the reading in which the aggregate rule does not apply,
  and is not offered as a result about the law.

## Left out
* Collection procedures and payment mechanics (art. 4), who the passive subject is beyond what arts. 7, 14, 16,
  18 state (arts. 6, 11 are outside the batch except the transfer condition of 6 n.º 2 used by art. 7).
-/

namespace Law.Acts.DL_66_1996.P007
open Law

/-- Keep `x` between `lo` and `hi`. -/
def clamp (lo hi x : Int) : Int := max lo (min hi x)

/-- `k` times the VR, in scaled units (1 VR = 100 % = 100000 milli-percent). -/
def timesVR (vr : Cents) (k : Int) : Int := scaled vr (k * 100000)

/-! ## Art. 5 — prior review -/

inductive ActKind
  | personnel  -- 5 n.º 1 a)
  | other      -- 5 n.º 1 b)
  deriving DecidableEq, Repr

/-- Source: DL 66/1996 [anexo] art. 5 n.º 1 (vigor 1996-06-29). Minimum fee by nature: 3 % VR (personnel), 6 % VR (other). -/
def prevMinFee (vr : Cents) : ActKind → Int
  | .personnel => scaled vr 3000
  | .other => scaled vr 6000

/-- Monthly pay of a personnel act: gross amount and the supplements it includes. -/
structure Pay where
  grossMonthly : Cents
  supplements : Cents

/-- Source: DL 66/1996 [anexo] art. 5 n.º 1 a) (vigor 1996-06-29). Personnel acts: 2,5 % of monthly gross pay excluding supplements, min. 3 % VR. -/
def personnelFee (vr : Cents) (p : Pay) : Int :=
  max (scaled (p.grossMonthly - p.supplements) 2500) (prevMinFee vr .personnel)

/-- Source: DL 66/1996 [anexo] art. 5 n.º 1 b) (vigor 1996-06-29). Other acts/contracts: 1 ‰ of the value (certain or estimated), min. 6 % VR. -/
def otherFee (vr : Cents) (value : Cents) : Int :=
  max (scaled value 100) (prevMinFee vr .other)

/-- A contract of periodic execution (avença, locação, ...). -/
structure PeriodicContract where
  termUnderOneYear : Bool
  totalValue : Cents   -- value over the whole term
  annualValue : Cents

/-- Source: DL 66/1996 [anexo] art. 5 n.º 2 (vigor 1996-06-29). Base of periodic contracts: total value if the term is under a year, else annual value. -/
def periodicBase (c : PeriodicContract) : Cents :=
  if c.termUnderOneYear then c.totalValue else c.annualValue

/-- Source: DL 66/1996 [anexo] art. 5 n.º 3 (vigor 1996-06-29). Unfavourable or late decision: only the minimum of n.º 1 for the act's nature. -/
def prevFee (vr : Cents) (k : ActKind) (normal : Int) (unfavourable late : Bool) : Int :=
  if unfavourable || late then prevMinFee vr k else normal

/-- An unfavourable or late decision never costs more than a favourable timely one (the normal fee is at least the minimum). -/
theorem prevFee_other_le_normal (vr value : Cents) (u l : Bool) :
    prevFee vr .other (otherFee vr value) u l ≤ otherFee vr value := by
  unfold prevFee otherFee
  split <;> omega

theorem prevFee_personnel_le_normal (vr : Cents) (p : Pay) (u l : Bool) :
    prevFee vr .personnel (personnelFee vr p) u l ≤ personnelFee vr p := by
  unfold prevFee personnelFee
  split <;> omega

/-- For a uniform monthly value, the base of a periodic contract never exceeds one year of payments:
    terms of a year or more are charged only on the annual value. -/
theorem periodicBase_uniform_le_year (m : Cents) (months : Nat) (hm : 0 ≤ m) :
    periodicBase ⟨decide (months < 12), m * months, m * 12⟩ ≤ m * 12 := by
  unfold periodicBase
  by_cases h : months < 12
  · simp only [h, decide_true, if_true]
    have : (months : Int) ≤ 12 := by omega
    exact Int.mul_le_mul_of_nonneg_left this hm
  · simp [h]

/-! ## Art. 7 — payment deadline and responsibility -/

/-- Source: DL 66/1996 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The fee of 5 n.º 1 b) passes to the contractor when the decision is favourable and the act yields payments to it. -/
def transfersToContractor (k : ActKind) (favourable paymentsToContractor : Bool) : Bool :=
  k == .other && favourable && paymentsToContractor

/-- Source: DL 66/1996 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Fees transferred under 6 n.º 2: due by day `start + 30` (start of execution of the contract). -/
def transferredFeeDeadline (startExecution : Nat) : Nat := startExecution + 30

/-- Source: DL 66/1996 [anexo] art. 7 n.º 1 (vigor 1900-01-01). A payment of a transferred fee on day `d` is timely. -/
def transferredFeeTimely (startExecution d : Nat) : Bool := d ≤ transferredFeeDeadline startExecution

/-- Source: DL 66/1996 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Payments under a reviewed act are allowed only when the fees are paid, save special legal provision. -/
def paymentAllowed (specialLegalCase feesPaid : Bool) : Bool := specialLegalCase || feesPaid

/-- Source: DL 66/1996 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Officials who authorised a forbidden payment are jointly liable for the missing fees. -/
def officialJointlyLiable (authorisedPayment specialLegalCase feesPaid : Bool) : Bool :=
  authorisedPayment && !paymentAllowed specialLegalCase feesPaid

/-! ## Art. 9 — accounts -/

/-- Revenue of the gerência and the items 9 n.º 4 excludes from own revenue. -/
structure Revenue where
  gross : Cents
  collectionCosts : Cents
  transfers : Cents       -- current and capital transfers
  loans : Cents           -- produto de empréstimos
  reimbursements : Cents  -- reembolsos e reposições

/-- Source: DL 66/1996 [anexo] art. 9 n.º 4 (vigor 1999-09-02). Own revenue excludes collection costs, transfers, loans and reimbursements. -/
def ownRevenue (r : Revenue) : Cents :=
  r.gross - r.collectionCosts - r.transfers - r.loans - r.reimbursements

inductive AccountEntity
  | general            -- 9 n.º 1
  | localAuthority     -- 9 n.º 2
  | factoryOrCompany   -- 9 n.º 3: estabelecimentos fabris militares e empresas
  deriving DecidableEq, Repr

/-- Source: DL 66/1996 [anexo] art. 9 n.º 1-3 (vigor 1999-09-02). Uncapped amount: 1 % / 0,2 % of own revenue, or 1 % of profits (losses = 0). -/
def accountsRaw (k : AccountEntity) (own profit : Cents) : Int :=
  match k with
  | .general => scaled own 1000
  | .localAuthority => scaled own 200
  | .factoryOrCompany => scaled (max profit 0) 1000

/-- Source: DL 66/1996 [anexo] art. 9 n.º 5 (vigor 1999-09-02). Bounds of accounts fees: minimum 5 VR, maximum 50 VR. -/
def accountsBounded (vr : Cents) (x : Int) : Int := clamp (timesVR vr 5) (timesVR vr 50) x

/-- Source: DL 66/1996 [anexo] art. 9 n.º 6 (vigor 1999-09-02). Accounts fee of one gerência; entities without own revenue pay the minimum. -/
def accountsFee (vr : Cents) (k : AccountEntity) (own profit : Cents) (hasOwnRevenue : Bool) : Int :=
  if hasOwnRevenue then accountsBounded vr (accountsRaw k own profit) else timesVR vr 5

theorem accountsFee_bounds (vr own profit : Cents) (k : AccountEntity) (h : Bool) (hv : 0 ≤ vr) :
    timesVR vr 5 ≤ accountsFee vr k own profit h ∧ accountsFee vr k own profit h ≤ timesVR vr 50 := by
  simp only [Cents] at *
  unfold accountsFee accountsBounded clamp timesVR scaled
  split <;> omega

/-- 9 n.º 6 adds nothing to n.º 5: a zero base already gives the minimum. -/
theorem accountsFee_noRevenue_eq_zeroBase (vr : Cents) (k : AccountEntity) :
    accountsFee vr k 0 0 false = accountsFee vr k 0 0 true := by
  cases k <;> simp [accountsFee, accountsBounded, accountsRaw, clamp, timesVR, scaled] <;> omega

/-- A loss-making company pays exactly the 5 VR minimum. -/
theorem company_loss_pays_min (vr own profit : Cents) (hv : 0 ≤ vr) (hp : profit ≤ 0) :
    accountsFee vr .factoryOrCompany own profit true = timesVR vr 5 := by
  simp only [Cents] at *
  simp only [accountsFee, accountsBounded, accountsRaw, clamp, timesVR, scaled, if_true]
  rw [Int.max_eq_right hp]; omega

/-- Source: DL 66/1996 [anexo] art. 9 n.º 7 (vigor 1999-09-02). Several gerências in one exercise, intended reading: the sum respects the 5-50 VR limits (adjusted in the last process). -/
def multiGerenciaIntended (vr : Cents) (raws : List Int) : Int :=
  accountsBounded vr raws.sum

/-- Source: DL 66/1996 [anexo] art. 9 n.º 7 (vigor 1999-09-02). Literal reading: «limites fixados no n.º 3» (n.º 3 fixes none), so each gerência is bounded on its own. -/
def multiGerenciaLiteral (vr : Cents) (raws : List Int) : Int :=
  (raws.map (accountsBounded vr)).sum

/-- Source: DL 66/1996 [anexo] art. 9 n.º 7 (vigor 1999-09-02). Adjustment made in the process closed last: intended total minus what was already liquidated. -/
def lastProcessFee (vr : Cents) (earlierRaws : List Int) (lastRaw : Int) : Int :=
  multiGerenciaIntended vr (earlierRaws ++ [lastRaw]) - (earlierRaws.map (accountsBounded vr)).sum

/-- Read literally (each gerência bounded on its own, as n.º 3 sets no limits), two large gerências
in one exercise cost 100 VR against the 50 VR cap of n.º 5; this holds only on that reading. -/
theorem multiGerencia_literal_exceeds_cap (vr a b : Int) (hv : 0 < vr)
    (ha : timesVR vr 50 ≤ a) (hb : timesVR vr 50 ≤ b) :
    multiGerenciaLiteral vr [a, b] = timesVR vr 100 ∧
    multiGerenciaIntended vr [a, b] = timesVR vr 50 := by
  simp only [multiGerenciaLiteral, multiGerenciaIntended, accountsBounded, clamp, timesVR, scaled,
    List.map, List.sum_cons, List.sum_nil] at *
  constructor <;> omega

/-- Read literally, two small gerências in one exercise cost 10 VR against 5 VR in the other model;
10 VR is within the 5-50 VR limits of n.º 5, so this shows a difference between the models, not a
defect. -/
theorem multiGerencia_literal_exceeds_floor (vr : Int) (hv : 0 < vr) :
    multiGerenciaLiteral vr [0, 0] = timesVR vr 10 ∧
    multiGerenciaIntended vr [0, 0] = timesVR vr 5 := by
  simp only [multiGerenciaLiteral, multiGerenciaIntended, accountsBounded, clamp, timesVR, scaled,
    List.map, List.sum_cons, List.sum_nil]
  constructor <;> omega

/-- Under the intended reading the adjusted last fee makes the total respect the limits. -/
theorem lastProcessFee_total (vr : Cents) (earlier : List Int) (last : Int) :
    (earlier.map (accountsBounded vr)).sum + lastProcessFee vr earlier last
      = multiGerenciaIntended vr (earlier ++ [last]) := by
  unfold lastProcessFee; omega

/-! ## Art. 10 — audits and other control actions -/

/-- Source: DL 66/1996 [anexo] art. 10 n.º 1-2 (vigor 1999-09-02). Fee fixed by the Tribunal within 5-50 VR; minimum when the entity has no own revenue. -/
def auditFee (vr : Cents) (courtAmount : Int) (hasOwnRevenue : Bool) : Int :=
  if hasOwnRevenue then clamp (timesVR vr 5) (timesVR vr 50) courtAmount else timesVR vr 5

/-- Source: DL 66/1996 [anexo] art. 10 n.º 3 (vigor 1999-09-02). Audit firms used at the entity's expense: fee reduced (judgment amount, not below 0). -/
def auditFeeFinal (vr : Cents) (courtAmount : Int) (hasOwnRevenue : Bool)
    (auditFirmUsed costsBorneByEntity : Bool) (reduction : Int) : Int :=
  let f := auditFee vr courtAmount hasOwnRevenue
  if auditFirmUsed && costsBorneByEntity then f - clamp 0 f reduction else f

theorem auditFeeFinal_le (vr : Cents) (c : Int) (h a e : Bool) (r : Int) (hv : 0 ≤ vr) :
    0 ≤ auditFeeFinal vr c h a e r ∧ auditFeeFinal vr c h a e r ≤ timesVR vr 50 := by
  simp only [Cents] at *
  simp only [auditFeeFinal, auditFee, clamp, timesVR, scaled]
  split <;> split <;> omega

/-! ## Art. 12 — deadline for services without financial autonomy -/

/-- Source: DL 66/1996 [anexo] art. 12 (vigor 1900-01-01). Services without financial autonomy pay by 31 March of the year after the decision. -/
def noAutonomyDeadline (decision : Date) : Date := ⟨decision.y + 1, 3, 31⟩

/-- Source: DL 66/1996 [anexo] art. 3 (vigor 1900-01-01). General deadline: last day of the month after notification. -/
def generalDeadline (notification : Date) : Date :=
  if notification.m = 12 then ⟨notification.y + 1, 1, 31⟩
  else ⟨notification.y, notification.m + 1, Date.daysInMonth notification.y (notification.m + 1)⟩

/-- Source: DL 66/1996 [anexo] art. 12 (vigor 1900-01-01). Deadline applicable to a fee in a chapter III process. -/
def accountsPaymentDeadline (noFinancialAutonomy : Bool) (decision notification : Date) : Date :=
  if noFinancialAutonomy then noAutonomyDeadline decision else generalDeadline notification

/-- For a notification in the year of the decision, art. 12 always gives a later date than art. 3. -/
theorem art12_later_than_art3 (decision notification : Date)
    (hy : notification.y = decision.y) (hm : notification.m ≤ 12) :
    generalDeadline notification < noAutonomyDeadline decision := by
  unfold generalDeadline noAutonomyDeadline
  show Date.key _ < Date.key _
  have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  split
  · simp only [Date.key]; omega
  · have := hd notification.y (notification.m + 1)
    simp only [Date.key]; omega

/-! ## Art. 13 — exemptions -/

structure AccountsCase where
  extinctBalanceDelivered : Bool   -- a)
  localAuthority : Bool            -- b)
  ownRevenue : Cents               -- b), own revenue of the gerência
  generalStateAccount : Bool       -- c) parecer sobre a CGE
  regionalAccounts : Bool          -- d)

/-- Source: DL 66/1996 [anexo] art. 13 (vigor 1900-01-01). Exempt processes: a)-d), b) local authorities with own revenue ≤ 1500 VR. -/
def exempt (vr : Cents) (c : AccountsCase) : Bool :=
  c.extinctBalanceDelivered || (c.localAuthority && decide (c.ownRevenue ≤ 1500 * vr)) ||
    c.generalStateAccount || c.regionalAccounts

/-- Source: DL 66/1996 [anexo] art. 13 b) (vigor 1900-01-01). Accounts fee of a local authority with own revenue: exemption up to 1500 VR, else art. 9 n.º 2 and 5. -/
def localAuthorityFee (vr own : Cents) : Int :=
  if own ≤ 1500 * vr then 0 else accountsFee vr .localAuthority own 0 true

/-- Cliff: one cent above 1500 VR of own revenue, the fee jumps from 0 to 5 VR. -/
theorem localAuthority_cliff (vr : Int) (hv : 0 < vr) :
    localAuthorityFee vr (1500 * vr) = 0 ∧ localAuthorityFee vr (1500 * vr + 1) = timesVR vr 5 := by
  simp only [Cents] at *
  simp only [localAuthorityFee, accountsFee, accountsBounded, accountsRaw, clamp, timesVR, scaled, if_true]
  constructor
  · simp
  · have hc : ¬ (1500 * vr + 1 ≤ 1500 * vr) := by omega
    rw [if_neg hc]; simp only [Int.max_def, Int.min_def]; split <;> split <;> omega

/-- Between 1500 and 2500 VR of own revenue a local authority pays the flat 5 VR minimum. -/
theorem localAuthority_flat_band (vr own : Int) (hv : 0 ≤ vr)
    (h1 : 1500 * vr < own) (h2 : own ≤ 2500 * vr) :
    localAuthorityFee vr own = timesVR vr 5 := by
  simp only [localAuthorityFee, accountsFee, accountsBounded, accountsRaw, clamp, timesVR, scaled, if_true]
  have hc : ¬ (own ≤ 1500 * vr) := by omega
  rw [if_neg hc]; simp only [Int.max_def, Int.min_def]; split <;> split <;> omega

/-! ## Art. 14 — fines and financial responsibility -/

/-- Source: DL 66/1996 [anexo] art. 14 n.º 1-2 (vigor 1900-01-01). 15 % of the sanction or reposição, capped at 1 VR; borne by the offender. -/
def sanctionFee (vr sanction : Cents) : Int := min (scaled sanction 15000) (timesVR vr 1)

theorem sanctionFee_le_vr (vr s : Cents) : sanctionFee vr s ≤ timesVR vr 1 := by
  unfold sanctionFee; omega

/-- The cap binds exactly from a sanction of 100/15 VR upward. -/
theorem sanctionFee_cap_binds (vr s : Cents) (h : 100 * vr ≤ 15 * s) :
    sanctionFee vr s = timesVR vr 1 := by
  simp only [Cents] at *
  unfold sanctionFee timesVR scaled; omega

/-! ## Arts. 16, 18, 19 — appeals, other processes, certificates -/

inductive AppealOutcome
  | liminarRejection
  | judgment
  deriving DecidableEq, Repr

/-- Source: DL 66/1996 [anexo] art. 16 n.º 1-2 (vigor 1900-01-01). Appeals: 20 % VR on liminar rejection, 40 % VR on judgment; paid by the appellant. -/
def appealFee (vr : Cents) : AppealOutcome → Int
  | .liminarRejection => scaled vr 20000
  | .judgment => scaled vr 40000

/-- Source: DL 66/1996 [anexo] art. 18 (vigor 1900-01-01). Decisions in any other process: 40 % VR, payer named in the decision. -/
def otherProcessFee (vr : Cents) : Int := scaled vr 40000

/-- Source: DL 66/1996 [anexo] art. 19 (vigor 1900-01-01). Certificates: 3 % VR, payable on request. -/
def certificateFee (vr : Cents) : Int := scaled vr 3000

/-- Source: DL 66/1996 [anexo] art. 19 (vigor 1900-01-01). The certificate fee is due at the moment of the request. -/
def certificateFeeDueAt (requestDay : Nat) : Nat := requestDay

end Law.Acts.DL_66_1996.P007
