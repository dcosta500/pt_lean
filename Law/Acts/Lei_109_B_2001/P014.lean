import Law.Common

/-!
# Lei 109-B/2001 (Orçamento do Estado para 2002), treasury unity, carry-over and public borrowing

## Articles formalized
* 62: treasury unity (OE transfers to autonomous funds/services may be moved only from an account opened at the
  Direcção-Geral do Tesouro and held by the body itself, n.º 1) and the 31-03-2002 deadline for the financial plan
  (n.º 2).
* 65: use of the 2002 balances of chapter 60 (four economic rubrics) for payments realizable in Q1 2003, conditioned on
  the obligation being constituted by 31-12-2002 with a known or estimable amount (n.º 1); special account closed by
  31-03-2003 (n.º 2).
* 68: net direct borrowing increase cap of 8 629 980 000 €.
* 69: additional net borrowing for arts. 59/60 operations, cap 1 444 000 000 €, on top of art. 68.
* 70: gross issuance cap = limits of arts. 68 + 69 + amortizations of the year + other debt-reducing operations
  (n.º 1), excluding FRDP amortizations funded by privatization receipts (n.º 2); maximum term 30 years (n.º 3).
* 71: unhedged foreign-currency exposure ≤ 10 % of total direct State debt, at every moment.
* 72: floating debt outstanding ≤ 4 000 000 000 € at every moment.
* 75: net borrowing increase of each Autonomous Region ≤ 29 928 000 €.
* 76: leasing instalments of public-investment contracts ≤ 37 953 532 €.

## Modelling choices and readings
* Money in cents. Caps are inclusive ("até ao montante máximo", "não exceda", "não poderá ultrapassar").
* 70 n.º 1 b): the valuation of each amortization (contractual value at maturity, market acquisition cost when
  anticipated) is done by the caller; the inputs are already valued amounts. "líquido de mais e de menos-valias" is
  likewise an input (the net issuance product).
* 70 n.º 2 is modelled by splitting amortizations into FRDP-from-privatizations and others; only the latter count.
* 71: the ratio is compared exactly by cross-multiplication (`100 * exposure ≤ 10 * total`).
* 75: the text gives one figure per region ("29928000 para a Região Autónoma da Madeira e 29928000 para a Região
  Autónoma dos Açores"), so the cap is per region; `regions_equal_caps` records that both figures coincide.
* 62 n.º 2 and 65 n.º 2: "até" a date is read as on or before that date.
* 65 n.º 1: "1.º trimestre de 2003" = 2003-01-01 … 2003-03-31; "conhecida ou estimável" is a judgment input.
* The DB text of arts. 68 and 72 has stray dots (". 8629980000 euros", "euros..") — DB artefacts, no effect.
* Arts. 68-76 are authorizations for the 2002 budget year; they are formalized as rules (not triaged), since the
  text does not itself name the year other than through the budget it executes.

## Findings
None.

## Left out
The content of arts. 59, 60 and 74 (cited by 69 and 72) and of RCM 45/2000 and Lei 46/98 (cited by 62 and 76),
which are outside this batch and are not needed for the caps.
-/

namespace Law.Acts.Lei_109_B_2001.P014

open Law

/-! ## Article 62 — treasury unity -/

/-- An account from which an OE transfer would be moved. -/
structure Account where
  openedAtDGT : Bool        -- aberta junto da Direcção-Geral do Tesouro
  heldByTheBody : Bool      -- titulada pelo respectivo organismo
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 62 n.º 1 (vigor 1900-01-01). OE transfers to autonomous funds and services may be moved only from a DGT account held by the body. -/
def transferMovementAllowed (a : Account) : Bool :=
  a.openedAtDGT && a.heldByTheBody

/-- Source: Lei 109-B/2001 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Deadline for the financial plan sent to the DGT. -/
def financialPlanDeadline : Date := ⟨2002, 3, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 62 n.º 2 (vigor 1900-01-01). The plan is on time iff sent on or before 31-03-2002. -/
def financialPlanOnTime (sent : Date) : Bool := decide (sent ≤ financialPlanDeadline)

/-! ## Article 65 — balances of chapter 60 -/

inductive Rubric where
  | transferenciasCorrentes | subsidios | activosFinanceiros | outrasDespesasCorrentes | other
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 1 (vigor 1900-01-01). The four economic rubrics whose balances may be carried over. -/
def eligibleRubric : Rubric → Bool
  | .other => false
  | _ => true

/-- Inputs for a carry-over under art. 65 n.º 1. -/
structure CarryOver where
  rubric : Rubric
  inChapter60MinFinancas : Bool   -- inscrita no OE 2002, capítulo 60 do Ministério das Finanças
  paymentDate : Date              -- date the payment is realizable
  obligationConstituted : Date    -- date the State's obligation was constituted
  amountKnownOrEstimable : Bool   -- judgment: quantia conhecida ou estimável at 31-12-2002
  deriving Repr

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 1 (vigor 1900-01-01). First day of the 1.º trimestre de 2003. -/
def q1Start2003 : Date := ⟨2003, 1, 1⟩

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Last day of the 1.º trimestre de 2003. -/
def q1End2003 : Date := ⟨2003, 3, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Latest date for constituting the obligation. -/
def obligationDeadline : Date := ⟨2002, 12, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Latest date for closing the special account. -/
def accountClosingDeadline : Date := ⟨2003, 3, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Balance may be used: eligible rubric of chapter 60, payment in Q1 2003, obligation by 31-12-2002, amount known or estimable. -/
def carryOverAllowed (c : CarryOver) : Bool :=
  eligibleRubric c.rubric && c.inChapter60MinFinancas
  && decide (q1Start2003 ≤ c.paymentDate) && decide (c.paymentDate ≤ q1End2003)
  && decide (c.obligationConstituted ≤ obligationDeadline)
  && c.amountKnownOrEstimable

/-- Source: Lei 109-B/2001 [decreto] art. 65 n.º 2 (vigor 1900-01-01). The special account must be closed on or before 31-03-2003. -/
def specialAccountClosedInTime (closed : Date) : Bool := decide (closed ≤ accountClosingDeadline)

/-- An obligation constituted on 1 January 2003 never qualifies, whatever else holds. -/
theorem carryOver_requires_2002_obligation (c : CarryOver)
    (h : c.obligationConstituted = ⟨2003, 1, 1⟩) : carryOverAllowed c = false := by
  simp [carryOverAllowed, h]
  intro _ _ _ _ hle
  exact absurd hle (by decide)

/-- Every payment allowed under n.º 1 falls on or before the n.º 2 closing deadline; since both end on 31-03-2003,
a payment made on that last day leaves the account to be closed the same day. -/
theorem allowedPayment_within_closingDeadline (c : CarryOver) (h : carryOverAllowed c = true) :
    specialAccountClosedInTime c.paymentDate = true := by
  simp only [carryOverAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  have hp : c.paymentDate.key ≤ q1End2003.key := h.1.1.2
  have e1 : q1End2003.key = 20030331 := by simp [q1End2003, Date.key]
  have e2 : accountClosingDeadline.key = 20030331 := by simp [accountClosingDeadline, Date.key]
  unfold specialAccountClosedInTime
  simp only [decide_eq_true_eq]
  show c.paymentDate.key ≤ accountClosingDeadline.key
  omega

/-! ## Articles 68-70 — State borrowing -/

/-- Source: Lei 109-B/2001 [decreto] art. 68 (vigor 1900-01-01). Cap on the increase of net global direct debt: 8 629 980 000 €. -/
def netBorrowingCap68 : Cents := 862998000000

/-- Source: Lei 109-B/2001 [decreto] art. 69 (vigor 1900-01-01). Additional cap for arts. 59/60 operations, beyond art. 68: 1 444 000 000 €. -/
def netBorrowingCap69 : Cents := 144400000000

/-- Source: Lei 109-B/2001 [decreto] art. 68 (vigor 1900-01-01). General net borrowing increase within the art. 68 cap. -/
def generalBorrowingOk (increase : Cents) : Bool := decide (increase ≤ netBorrowingCap68)

/-- Source: Lei 109-B/2001 [decreto] art. 69 (vigor 1900-01-01). Net increase for arts. 59/60 operations within the art. 69 cap, counted on top of art. 68. -/
def liabilitiesBorrowingOk (increase : Cents) : Bool := decide (increase ≤ netBorrowingCap69)

/-- Total authorized net increase of direct debt (arts. 68 + 69): 10 073 980 000 €. -/
theorem total_net_cap : netBorrowingCap68 + netBorrowingCap69 = 1007398000000 := rfl

/-- Inputs to the art. 70 gross cap. Amounts already valued per n.º 1 b) and c). -/
structure GrossInputs where
  amortFRDPPrivatizations : Cents  -- n.º 2: excluded
  amortOther : Cents               -- n.º 1 b): other amortizations of the year
  otherReductions : Cents          -- n.º 1 c)
  deriving Repr

/-- Source: Lei 109-B/2001 [decreto] art. 70 n.º 1 a)-c) (vigor 1900-01-01). Gross issuance cap = arts. 68+69 limits + amortizations + other debt reductions.
Source: Lei 109-B/2001 [decreto] art. 70 n.º 2 (vigor 1900-01-01). FRDP amortizations funded by privatization receipts are not counted. -/
def grossCap (g : GrossInputs) : Cents :=
  (netBorrowingCap68 + netBorrowingCap69) + g.amortOther + g.otherReductions

/-- Source: Lei 109-B/2001 [decreto] art. 70 n.º 1 (vigor 1900-01-01). The net issuance product may not exceed the gross cap. -/
def issuanceOk (g : GrossInputs) (netProduct : Cents) : Bool := decide (netProduct ≤ grossCap g)

/-- Source: Lei 109-B/2001 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Maximum term of loans issued under n.º 1: 30 years. -/
def maxTermYears : Nat := 30

/-- Source: Lei 109-B/2001 [decreto] art. 70 n.º 3 (vigor 1900-01-01). A loan term (in months) is allowed iff ≤ 30 years. -/
def termOk (months : Nat) : Bool := decide (months ≤ maxTermYears * 12)

/-- FRDP privatization-funded amortizations never raise the gross cap (n.º 2). -/
theorem frdp_irrelevant (g : GrossInputs) (x : Cents) :
    grossCap { g with amortFRDPPrivatizations := x } = grossCap g := rfl

/-- The gross cap is monotone in the counted amortizations and reductions. -/
theorem grossCap_mono (g h : GrossInputs) (h1 : g.amortOther ≤ h.amortOther)
    (h2 : g.otherReductions ≤ h.otherReductions) : grossCap g ≤ grossCap h := by
  unfold grossCap
  simp only [Cents] at *
  omega

/-- With no amortizations or reductions in the year, gross issuance is limited to the net caps of arts. 68 + 69. -/
theorem grossCap_floor (g : GrossInputs) (h1 : g.amortOther = 0) (h2 : g.otherReductions = 0) :
    grossCap g = 1007398000000 := by
  simp [grossCap, h1, h2, netBorrowingCap68, netBorrowingCap69]

/-! ## Article 71 — foreign-currency exposure -/

/-- Source: Lei 109-B/2001 [decreto] art. 71 n.º 1 (vigor 1900-01-01). Unhedged non-euro exposure (n.º 2 definition, input) ≤ 10 % of total direct State debt. -/
def fxExposureOk (unhedgedExposure totalDirectDebt : Cents) : Bool :=
  decide (100 * unhedgedExposure ≤ 10 * totalDirectDebt)

/-- Exactly 10 % is still allowed; one cent more is not (for a debt that is a multiple of 10 cents). -/
theorem fx_boundary (d : Cents) :
    fxExposureOk d (10 * d) = true ∧ fxExposureOk (d + 1) (10 * d) = false := by
  unfold fxExposureOk
  simp only [Cents] at *
  constructor
  · exact decide_eq_true (by omega)
  · exact decide_eq_false (by omega)

/-! ## Article 72 — floating debt -/

/-- Source: Lei 109-B/2001 [decreto] art. 72 (vigor 1900-01-01). Outstanding floating debt at any moment ≤ 4 000 000 000 €. -/
def floatingDebtCap : Cents := 400000000000

/-- Source: Lei 109-B/2001 [decreto] art. 72 (vigor 1900-01-01). The accumulated live floating-debt issues comply at that moment. -/
def floatingDebtOk (outstanding : Cents) : Bool := decide (outstanding ≤ floatingDebtCap)

/-! ## Article 75 — Autonomous Regions -/

inductive Region where
  | madeira | acores
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 75 (vigor 1900-01-01). Cap on each region's net borrowing increase, all forms of debt. -/
def regionCap : Region → Cents
  | .madeira => 2992800000
  | .acores => 2992800000

/-- Source: Lei 109-B/2001 [decreto] art. 75 (vigor 1900-01-01). A region's loans comply iff its net debt increase ≤ its cap. -/
def regionBorrowingOk (r : Region) (netIncrease : Cents) : Bool := decide (netIncrease ≤ regionCap r)

/-- Both regions receive the same cap. -/
theorem regions_equal_caps : regionCap .madeira = regionCap .acores := rfl

/-! ## Article 76 — leasing instalments -/

/-- Source: Lei 109-B/2001 [decreto] art. 76 (vigor 1900-01-01). Cap on instalments of public-investment leasing contracts: 37 953 532 €. -/
def leasingCap : Cents := 3795353200

/-- Source: Lei 109-B/2001 [decreto] art. 76 (vigor 1900-01-01). Instalments paid comply iff ≤ the cap. -/
def leasingOk (instalments : Cents) : Bool := decide (instalments ≤ leasingCap)

end Law.Acts.Lei_109_B_2001.P014
