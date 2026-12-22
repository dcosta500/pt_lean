import Law.Common

/-!
# Portaria 236-A/2024 (State personal guarantee for first-home loans to young people), batch 007

## Articles formalized
* decreto art. 1 n.º 1 (eligible institution kinds),
* decreto art. 3 (cumulative eligibility a) to j); regime scope n.º 2 / exclusions n.º 4; all
  acquirers must be borrowers n.º 13; transaction value = min(price, accepted appraisal) n.º 11;
  15 % cap adjusted proportionally n.º 12; eligibility necessary but not sufficient n.º 10; survival
  on transfer n.º 14 and on lender cession n.º 16),
* decreto art. 4 (income test against the upper limit of the 8.º escalão: single, joint, separate
  taxation, borrowers dispensed from filing with the 1/14 monthly cap, mixed case n.º 7, joint
  filing with a non-borrower n.º 8),
* decreto art. 5 (30-day adhesion window, contract after adhesion and guarantee signature, deadline
  2026-12-31, extendable),
* decreto art. 7 (guarantee only on contracts after entry into force / Protocol / Garantia; 15 % of
  initial capital at all times; caducity on sale; no fee; triggers; pari passu sharing of
  recoveries; restructurings keep the guarantee unless they increase the State's liability),
* decreto art. 9 (10-year duration, earlier extinction on full performance),
* anexo2 art. 3 (triggers, cumulative ceiling left blank in the minuta as a parameter, payment
  within 30 days),
* anexo2 art. 6 (duration: first of 10 years or extinction of all obligations; triggered amounts
  survive).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`, 1 % = 1000). Percent comparisons are
  cross-multiplied (e.g. `g * 100000 ≤ 15000 * T`) so no rounding is introduced.
* Values not in the batch text are parameters: the upper limit of the 8.º escalão of CIRS art. 68
  (two values, one at the date of the credit request, art. 4 n.º 1, one at the date of the
  guarantee, art. 4 n.º 6), the quociente familiar (CIRS is not in the DB as amended), the
  Portaria's entry-into-force date, the cumulative ceiling of anexo2 art. 3 n.º 2 (blank "..." in
  the minuta), and the deadline of art. 5 n.º 4 (default 2026-12-31, extendable under n.º 5).
* Art. 3 n.º 1 a) "entre 18 e 35 anos" is read inclusively (completed years 18..35).
* Art. 3 n.º 12 "percentagem ... ajustada para um valor proporcionalmente inferior": reading A
  (adopted) scales the 15 % by financed / transaction value, applied to the transaction value, i.e.
  a cap of 15 % of the financed amount; reading B applies the reduced percentage to the financed
  amount. Reading A coincides with art. 7 n.º 2 when the initial capital is the financed amount
  (`capA_eq_art7`); reading B is strictly tighter whenever less than 100 % is financed
  (`readings_differ`).
* Art. 4 n.º 5 + n.º 6: the 1/14 cap is applied to the couple's monthly total after the quociente
  familiar. The 1/14 cap is tested as `14 * monthly ≤ limit` (exact).
* Art. 9 "10 anos a contar da celebração": in force on dates strictly before the same day/month ten
  years later. For a 29 February contract the end key is a non-existent 29 February, so the last day
  in force is 28 February.
* Art. 5 n.º 1 / anexo2 art. 3 n.º 3 "30 dias" are counted as calendar days with `Date.addDays`.

## Findings
None.

## Notes (not findings)
* Art. 4 n.º 1 tests filers against the brackets in force at the date of the credit request, n.º 6
  tests borrowers dispensed from filing against the table in force at the date of the guarantee. If
  the table changes in between, the same annual income can pass for one group and fail for the other
  (`two_reference_dates`). Uneven, not contradictory.
* Art. 3 n.º 1 f) caps the transaction value, which n.º 11 defines as min(price, accepted
  appraisal): a purchase price above 450 000 € can qualify when the appraisal is at most 450 000 €
  (`price_above_cap_can_qualify`).
* Art. 3 n.º 16 lets DGTF consent save the guarantee on a lender-initiated cession; n.º 14 (transfer
  at the borrower's initiative) has no such alternative (`transfer_vs_cession`).
* decreto art. 9 and anexo2 art. 6 give the same duration (`duration_agree`); decreto art. 7 n.º 8
  and anexo2 art. 3 n.º 1 give the same triggers.

## Left out
Art. 1 n.os 2-3 (approval of the minuta and its adaptation to sociedades financeiras) and n.º 4 (the
guarantee is given through the DGTF), art. 3 n.os 3, 5-9 (cumulation with Lei 64/2014, where the
credit is contracted, documentation and its reference date, duty to state reasons, liability for
false statements) and n.º 15 (information that the original lender gives on a transfer), art. 5
n.º 2, art. 7 n.os 5, 6, 10 (mortgage and other collateral, no decidable condition beyond what is
modelled).
-/

namespace Law.Acts.Portaria_236_A_2024.P007
open Law

/-! ## Institutions (art. 1, art. 3 n.º 1) -/

inductive InstKind
  | creditInstitutionPT
  | creditInstitutionBranch   -- branch in Portugal of a foreign credit institution
  | financialCompanyPT
  | financialInstitutionBranch -- branch in Portugal of a foreign financial institution
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 236-A/2024 [decreto] art. 1 n.º 1 (vigor 2025-04-16). Kinds of institution
whose credit operations can be guaranteed; art. 3 n.º 1 adds that they must be legally authorised to
grant housing credit. -/
def eligibleInstitution (k : InstKind) (authorisedForHousingCredit : Bool) : Bool :=
  k != .other && authorisedForHousingCredit

/-! ## Borrowers and operation (art. 3) -/

structure Borrower where
  age : Nat
  fiscalDomicilePT : Bool
  ownsUrbanDwelling : Bool
  usedGuaranteeBefore : Bool    -- under DL 44/2024
  taxAndSocialSecurityRegular : Bool
  deriving Repr

inductive Purpose
  | acquisition | construction | works | leasing
  deriving DecidableEq, Repr

inductive CreditKind
  | dl74A2017                         -- contract covered by DL 74-A/2017
  | employer (belowMarket : Bool) (offeredToPublic : Bool)
  deriving DecidableEq, Repr

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 1 a) (vigor 2025-04-16). Borrower conditions
a), b), d), e), j) (age 18..35 inclusive, fiscal domicile in Portugal, no urban dwelling owned,
never used the guarantee, tax and social-security situation regular). -/
def borrowerOK (b : Borrower) : Bool :=
  18 ≤ b.age && b.age ≤ 35 && b.fiscalDomicilePT && !b.ownsUrbanDwelling &&
  !b.usedGuaranteeBefore && b.taxAndSocialSecurityRegular

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 11 (vigor 2025-04-16). Transaction value:
minimum of the price and the appraisal (DL 74-A/2017 art. 18), provided the appraisal is accepted by
the lender (else `none`). -/
def transactionValue (price appraisal : Cents) (appraisalAccepted : Bool) : Option Cents :=
  if appraisalAccepted then some (min price appraisal) else none

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 1 f) (vigor 2025-04-16). Ceiling on the
transaction value, 450 000 €. -/
def maxTransactionValue : Cents := 45000000

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 1 h) (vigor 2025-04-16). Guarantee ceiling,
15 % of the transaction value. -/
def guaranteeRate : Rate := 15000

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 1 i) (vigor 2025-04-16). Financing must be the
whole transaction value or at least 85 % of it. -/
def financingOK (financed T : Cents) : Bool :=
  financed ≤ T && 85000 * T ≤ financed * 100000

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 12 (vigor 2025-04-16). Reading A (adopted):
15 % scaled by financed / T, applied to T, i.e. guarantee ≤ 15 % of the financed amount (and ≤ 15 %
of T by n.º 1 h)). -/
def guaranteeCapOK_A (g financed T : Cents) : Bool :=
  g * 100000 ≤ guaranteeRate * T && g * 100000 ≤ guaranteeRate * financed

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 12 (vigor 2025-04-16). Reading B: the reduced
percentage (15 % × financed / T) is applied to the financed amount. -/
def guaranteeCapOK_B (g financed T : Cents) : Bool :=
  g * 100000 ≤ guaranteeRate * T && g * 100000 * T ≤ guaranteeRate * financed * financed

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 2 (vigor 2025-04-16). Contracts in the regime:
DL 74-A/2017 contracts, and employer loans without interest or below market TAEG not offered to the
general public; n.º 4 excludes construction, works and leasing. -/
def inRegime (k : CreditKind) (p : Purpose) : Bool :=
  p == .acquisition &&
    match k with
    | .dl74A2017 => true
    | .employer belowMarket offeredToPublic => belowMarket && !offeredToPublic

/-! ## Income test (art. 4) -/

/-- How the income of the borrowers (or of a couple of borrowers) is established. -/
inductive IncomeCase
  /-- n.º 2: unmarried borrower, own liquidation. -/
  | individual (r : Cents)
  /-- n.º 3 a), and n.º 8 (joint filing with a non-borrower): total of the joint liquidation. -/
  | joint (total : Cents)
  /-- n.º 3 b): married, separate taxation, both liquidations. -/
  | separate (r1 r2 : Cents)
  /-- n.º 4: dispensed from filing (CIRS art. 58); `qualifies` = SS-declared work income or a listed
  benefit. -/
  | dispensed (monthly : Cents) (qualifies : Bool)
  /-- n.º 5: married couple, both dispensed. -/
  | bothDispensed (m1 m2 : Cents) (q1 q2 : Bool)
  /-- n.º 7: separate taxation, only one dispensed. -/
  | oneDispensed (monthly : Cents) (qualifies : Bool) (rOther : Cents)
  deriving Repr

/-- Source: Portaria 236-A/2024 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Income test of art. 3
n.º 1 c) against the upper limit of the 8.º escalão: `limReq` at the date of the credit request
(n.º 1), `limGrant` at the date of the guarantee (n.º 6, 1/14 monthly cap for n.os 4-5); `qf` is the
quociente familiar (n.os 3, 5, 7). -/
def incomeOK (qf : Int) (limReq limGrant : Cents) : IncomeCase → Bool
  | .individual r => r ≤ limReq
  | .joint total => total ≤ qf * limReq
  | .separate r1 r2 => r1 + r2 ≤ qf * limReq
  | .dispensed m q => q && 14 * m ≤ limGrant
  | .bothDispensed m1 m2 q1 q2 => q1 && q2 && 14 * (m1 + m2) ≤ qf * limGrant
  | .oneDispensed m q rOther => q && 14 * m + rOther ≤ qf * limReq

/-! ## Eligibility (art. 3 n.º 1, n.º 10, n.º 13) -/

structure Operation where
  institution : InstKind
  authorisedForHousingCredit : Bool
  kind : CreditKind
  purpose : Purpose
  borrowers : List Borrower
  allAcquirersAreBorrowers : Bool
  incomes : List IncomeCase
  firstHomeAcquisition : Bool
  price : Cents
  appraisal : Cents
  appraisalAccepted : Bool
  financed : Cents
  guarantee : Cents
  deriving Repr

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 1 (vigor 2025-04-16). Cumulative
requirements a) to j), with n.º 2 / n.º 4 (scope), n.º 11 (transaction value), n.º 12 (cap, reading
A) and n.º 13 (every acquirer is a borrower meeting n.º 1). -/
def eligible (qf : Int) (limReq limGrant : Cents) (o : Operation) : Bool :=
  match transactionValue o.price o.appraisal o.appraisalAccepted with
  | none => false
  | some T =>
    eligibleInstitution o.institution o.authorisedForHousingCredit &&
    inRegime o.kind o.purpose &&
    !o.borrowers.isEmpty && o.borrowers.all borrowerOK && o.allAcquirersAreBorrowers &&
    o.incomes.all (incomeOK qf limReq limGrant) &&
    T ≤ maxTransactionValue && o.firstHomeAcquisition &&
    financingOK o.financed T && guaranteeCapOK_A o.guarantee o.financed T

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 10 (vigor 2025-04-16). Eligibility does not
bind the lender: the guaranteed credit is granted only if the institution also approves it on its
own risk analysis. -/
def granted (qf : Int) (limReq limGrant : Cents) (o : Operation) (lenderApproves : Bool) : Bool :=
  eligible qf limReq limGrant o && lenderApproves

/-! ## Transfer and cession (art. 3 n.os 14, 16) -/

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 14 (vigor 2025-04-16). On early repayment to
transfer the credit, the guarantee survives iff the receiving institution adhered to the Protocol
and has room under it. -/
def survivesTransfer (adhered hasRoom : Bool) : Bool := adhered && hasRoom

/-- Source: Portaria 236-A/2024 [decreto] art. 3 n.º 16 (vigor 2025-04-16). On a lender-initiated
cession, the guarantee survives iff the cessionary adhered and has room, or DGTF consents. -/
def survivesCession (adhered hasRoom dgtfConsents : Bool) : Bool :=
  (adhered && hasRoom) || dgtfConsents

/-! ## Dates (art. 5, art. 7 n.º 1) -/

/-- Source: Portaria 236-A/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Deadline for formalising
the guaranteed contracts, 2026-12-31 (extendable under n.º 5, hence a parameter at the use
sites). -/
def contractDeadline : Date := ⟨2026, 12, 31⟩

/-- Source: Portaria 236-A/2024 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Institutions may adhere
to the Protocol within 30 days from the Portaria's entry into force (`eiv`, a parameter). -/
def adhesionInTime (eiv adhesion : Date) : Bool :=
  decide (eiv ≤ adhesion) && decide (adhesion ≤ eiv.addDays 30)

/-- Source: Portaria 236-A/2024 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The credit contract must
be concluded after adhesion and after signature of the Garantia, and by the (possibly extended)
deadline of n.os 4-5. -/
def contractDateOK (adhesion garantiaSigned contract deadline : Date) : Bool :=
  decide (adhesion < contract) && decide (garantiaSigned < contract) && decide (contract ≤ deadline)

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The guarantee covers the
capital of a contract concluded after entry into force and after the Protocol and the Garantia
(art. 5). -/
def covered (eiv adhesion garantiaSigned contract deadline : Date) : Bool :=
  decide (eiv < contract) && contractDateOK adhesion garantiaSigned contract deadline

/-! ## Incidence and execution (art. 7, anexo2 art. 3) -/

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). At every moment the
guaranteed amount is at most 15 % of the capital initially contracted. -/
def art7CapOK (guaranteed initialCapital : Cents) : Bool :=
  guaranteed * 100000 ≤ guaranteeRate * initialCapital

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The State guarantee bears
no guarantee fee. -/
def guaranteeFee : Cents := 0

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). On sale of the dwelling
the guarantee lapses only when the institution issues the mortgage release or expressly consents to
the transfer. -/
def lapsesOnSale (releaseIssued institutionConsents : Bool) : Bool :=
  releaseIssued || institutionConsents

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Write-offs, dações and
restructurings (PARI / PERSI or at the borrower's initiative) keep the guarantee unless they
increase the State's liability. -/
def survivesRestructuring (liabilityBefore liabilityAfter : Cents) : Bool :=
  liabilityAfter ≤ liabilityBefore

/-- Source: Portaria 236-A/2024 [decreto] art. 9 (vigor 1900-01-01). The guarantee is in force for
10 years from the conclusion of the credit contract, ending earlier when all borrower obligations
have been performed. -/
def inForce (contract t : Date) (allObligationsPerformed : Bool) : Bool :=
  decide (contract ≤ t) && decide (t < (⟨contract.y + 10, contract.m, contract.d⟩ : Date)) &&
    !allObligationsPerformed

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 8 (vigor 1900-01-01). The institution may call
the guarantee, while in force (art. 9), on default of one or more instalments due, on resolution, or
on loss of the benefit of the term; the State waives the benefit of the term and of prior
execution. -/
def mayCall (contract t : Date) (performed : Bool) (overdueInstalments : Nat)
    (resolution lossOfTerm : Bool) :
    Bool :=
  inForce contract t performed && (1 ≤ overdueInstalments || resolution || lossOfTerm)

/-- Source: Portaria 236-A/2024 [decreto] art. 7 n.º 9 (vigor 1900-01-01). After the State has paid
a called guarantee, the institution shares any recovery pari passu: the State's share is the
guaranteed percentage of it (exact, in units of 10⁻⁵ cent). -/
def stateShareOfRecovery (called statePaid : Bool) (guaranteedPct : Rate)
    (recovered : Cents) : Int :=
  if called && statePaid then scaled recovered guaranteedPct else 0

/-- Source: Portaria 236-A/2024 [anexo2] art. 3 n.º 1 (vigor 1900-01-01). Same triggers as decreto
art. 7 n.º 8, subject to the duration of anexo2 art. 6; n.º 2: cumulative calls may not exceed the
portfolio ceiling `maxTotal` (left blank in the minuta). -/
def callAdmissible (alreadyCalled request maxTotal : Cents) (triggerOK : Bool) : Bool :=
  triggerOK && alreadyCalled + request ≤ maxTotal

/-- Source: Portaria 236-A/2024 [anexo2] art. 3 n.º 3 (vigor 1900-01-01). Payment of a call is due
within 30 days of its communication. -/
def paymentInTime (communication payment : Date) : Bool :=
  decide (payment ≤ communication.addDays 30)

/-- Source: Portaria 236-A/2024 [anexo2] art. 6 (vigor 1900-01-01). The guarantor's commitments last
until the first of: 10 years from signature of each credit contract, or extinction of all borrower
obligations; amounts already called survive. -/
def commitmentInForce (contract t : Date) (allObligationsExtinct : Bool) : Bool :=
  decide (contract ≤ t) && !(decide ((⟨contract.y + 10, contract.m, contract.d⟩ : Date) ≤ t)) &&
    !allObligationsExtinct

/-! ## Theorems -/

/-- Reading A of art. 3 n.º 12 coincides with art. 7 n.º 2 when the initial capital is the financed
amount (which is at most the transaction value by n.º 1 i)). -/
theorem capA_eq_art7 (g financed T : Cents) (h : financed ≤ T) :
    guaranteeCapOK_A g financed T = art7CapOK g financed := by
  unfold guaranteeCapOK_A art7CapOK guaranteeRate
  unfold Cents at *
  by_cases h2 : g * 100000 ≤ 15000 * financed
  · have : g * 100000 ≤ 15000 * T := by omega
    simp [h2, this]
  · simp [h2]

/-- Reading B is never looser than reading A, for positive transaction values with financing ≤ T. -/
theorem capB_implies_capA (g financed T : Cents) (hT : 0 < T) (h0 : 0 ≤ financed)
    (h : financed ≤ T) :
    guaranteeCapOK_B g financed T = true → guaranteeCapOK_A g financed T = true := by
  unfold guaranteeCapOK_B guaranteeCapOK_A guaranteeRate
  unfold Cents at *
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩
  refine ⟨h1, ?_⟩
  have hm : 15000 * financed * financed ≤ 15000 * financed * T :=
    Int.mul_le_mul_of_nonneg_left h (by omega)
  have : g * 100000 * T ≤ 15000 * financed * T := Int.le_trans h2 hm
  have key : g * 100000 * T ≤ (15000 * financed) * T := this
  exact Int.le_of_mul_le_mul_right key hT

/-- The two readings of art. 3 n.º 12 differ: at 90 % financing of 200 000 €, a 27 000 € guarantee
(15 % of 180 000 €) is admitted by reading A and refused by reading B (cap 24 300 €). -/
theorem readings_differ :
    guaranteeCapOK_A 2700000 18000000 20000000 = true ∧
    guaranteeCapOK_B 2700000 18000000 20000000 = false := by decide

/-- Art. 3 n.º 1 f) with n.º 11: a price above 450 000 € qualifies if the accepted appraisal is ≤
450 000 €. -/
theorem price_above_cap_can_qualify :
    ∃ price appraisal T, maxTransactionValue < price ∧
      transactionValue price appraisal true = some T ∧ T ≤ maxTransactionValue :=
  ⟨50000000, 45000000, 45000000, by decide, by decide, by decide⟩

/-- Art. 4 n.os 1 and 6: with the same table, a dispensed borrower with monthly income `m` is
treated exactly as a filer with annual income `14 m`. -/
theorem dispensed_matches_individual (qf lim m : Int) :
    incomeOK qf lim lim (.dispensed m true) = incomeOK qf lim lim (.individual (14 * m)) := by
  simp [incomeOK]

/-- Art. 4 n.os 1 vs 6: if the table at the date of the guarantee is lower than at the date of the
request, the same annual income passes for a filer and fails for a dispensed borrower. -/
theorem two_reference_dates (qf : Int) :
    ∃ limReq limGrant m, limGrant < limReq ∧
      incomeOK qf limReq limGrant (.individual (14 * m)) = true ∧
      incomeOK qf limReq limGrant (.dispensed m true) = false :=
  ⟨1400, 1386, 100, by decide, by simp [incomeOK], by simp [incomeOK]⟩

/-- Art. 4 n.º 4: a dispensed borrower with neither SS-declared income nor a listed benefit never
passes. -/
theorem dispensed_needs_qualifying_income (qf limReq limGrant m : Int) :
    incomeOK qf limReq limGrant (.dispensed m false) = false := by simp [incomeOK]

/-- Art. 3 n.º 14 vs n.º 16: DGTF consent saves a lender-initiated cession but has no role in a
transfer at the borrower's initiative. -/
theorem transfer_vs_cession :
    survivesCession false false true = true ∧ survivesTransfer false false = false := by decide

/-- Art. 3 n.º 1 a): the age window is exactly 18..35. -/
theorem age_window (b : Borrower) (h : borrowerOK b = true) : 18 ≤ b.age ∧ b.age ≤ 35 := by
  unfold borrowerOK at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Decreto art. 9 and anexo2 art. 6 define the same period of force. -/
theorem duration_agree (c t : Date) (p : Bool) : inForce c t p = commitmentInForce c t p := by
  unfold inForce commitmentInForce
  by_cases h : (⟨c.y + 10, c.m, c.d⟩ : Date) ≤ t
  · have : ¬ t < (⟨c.y + 10, c.m, c.d⟩ : Date) := by
      intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)
    simp [h, this]
  · have : t < (⟨c.y + 10, c.m, c.d⟩ : Date) := Nat.lt_of_not_le h
    simp [h, this]

/-- Art. 9: a contract of 2028-02-29 is still covered on 2038-02-28 and no longer on 2038-03-01. -/
theorem leap_day_contract :
    inForce ⟨2028, 2, 29⟩ ⟨2038, 2, 28⟩ false = true ∧
    inForce ⟨2028, 2, 29⟩ ⟨2038, 3, 1⟩ false = false := by decide

/-- Art. 7 n.º 8: no call is possible after the guarantee has expired, whatever the default. -/
theorem no_call_after_expiry (c t : Date) (n : Nat) (r l : Bool)
    (h : (⟨c.y + 10, c.m, c.d⟩ : Date) ≤ t) : mayCall c t false n r l = false := by
  unfold mayCall inForce
  have : ¬ t < (⟨c.y + 10, c.m, c.d⟩ : Date) := by
    intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)
  simp [this]

/-- Art. 5 n.º 4: a contract concluded on 2027-01-01 is out of time unless the deadline was extended
(n.º 5). -/
theorem late_contract_needs_extension (a g : Date) :
    contractDateOK a g ⟨2027, 1, 1⟩ contractDeadline = false := by
  unfold contractDateOK contractDeadline
  have : ¬ ((⟨2027, 1, 1⟩ : Date) ≤ ⟨2026, 12, 31⟩) := by decide
  simp [this]

end Law.Acts.Portaria_236_A_2024.P007
