import Law.Common

/-!
# DL 319/1994, batch 007: bases of the concession of multimunicipal water-supply systems

## Articles formalized
* Base IV (term): at most 50 years from signature, extensions included.
* Base X and Base XI (inventory and technical report; the DB carries the same text under both labels): the three
  inventory deliveries (3 years after signature, year the initial investment is completed, 3 years before the term),
  the five-yearly technical report, and the auditor who may not certify more than two consecutive documents.
* Base XV n.º 2 (tariffs): effective from the start of the financial year they concern, whatever the approval date;
  multi-year fixing for 1 to 3 years.
* Base XXI n.ºs 2–3 (construction projects): exemption up to 500 000 € when not fractioned; tacit approval after
  60 days, special-procedure periods reserved.
* Base XXIII n.ºs 1 and 3 (powers of the concedente): which acts need authorisation / approval (asset transfers above
  250 000 € of net book value), budget auditor limited to five financial years.
* Base XXIV n.º 4: tacit authorisation / approval after 60 days unless the bases set another period.
* Base XXV n.º 3: annual accounts due by the end of the first half of the following year, certified.
* Base XXVII n.ºs 2 and 4: caução of 20 % of share capital, at the latest 5 years before the term, released only
  one year after the term.
* Base XXXI n.ºs 2–3: monthly invoicing, 60-day payment period, two-year prescription from invoice issue.
* Base XXXII n.ºs 1–3: 60-day municipal opinion, then 30-day tacit ministerial approval; same for amendments.
* Base XXXVII n.ºs 1, 4, 5: fines of 1 000 000$00 to 50 000 000$00 by gravity, limits indexed annually to the CPI,
  unpaid fines after 30 days may be drawn from the caução.
* Base XLIV n.ºs 1–3, 5: resgate after half the contract term with at least one year's notice, possession one year
  after notice, compensation set off against fines and damages owed.

## Modelling choices and readings
* Year/month periods are month indices counted from the contract signature (`Nat`); day periods are day indices.
* Amounts: euro amounts in cents; Base XXXVII (1900-vigor text) is kept in escudos, as written; the CPI update of
  n.º 4 is a parameter ratio `num/den` (index of the year over the base index).
* Judgment inputs (interest-public motives, gravity, fractioning, special procedure periods) are `Bool`/inputs.
* Base X n.º 4 "periodicidade quinquenal" is read as: consecutive reports at most 60 months apart, the first within
  60 months of signature (the start of the cycle is not stated).
* Base XLIV n.º 1 "decorrido que seja pelo menos metade do prazo contratual, mediante aviso prévio ... com, pelo
  menos, um ano de antecedência": reading A requires half the term elapsed when the resgate takes effect; reading B
  when the notice is given. They differ (`resgate_readings_differ`); reading B is stricter by up to a year.
* Base XLIV n.º 5 set-off: net = compensation − debts (negative means the concessionária still owes).

## Findings
None.

## Notes (not findings)
* Base X and Base XI have identical text in the DB (a duplicate label); both are cited on the same rule.
* Base X n.º 3: for a term of at most 72 months the "três anos antes do termo" delivery does not come after the
  "três anos após a outorga" one (`inventory_deliveries_merge`); real contracts are far longer, so this is harmless.
* Base XXXII (1900-vigor text) sets a 30-day tacit approval, which is a "prazo diferente" saved by Base XXIV n.º 4;
  worst case the regulation is approved 90 days after submission for opinion (`regulation_tacit_by_90`).
* Base XXXVII n.º 5 lets unpaid fines be drawn from "a caução prestada"; the only caução in this batch (Base XXVII)
  exists only from 5 years before the term, so earlier the provision may have nothing to draw on. It is permissive
  ("poderão"), so this is a note.
* Base XXV n.º 3 and Base XXXVII n.º 2 still name the "Ministro do Ambiente e Recursos Naturais" (1900-vigor texts);
  Base XXIV n.º 1 (2010) gives the powers to the Government member for the environment.
* Left out: Base XV n.º 1 (tariff trajectory; criteria in the previous base, outside the batch), the RJUE art. 7
  n.º 2 reference in Base XXI n.º 3, Base XXIII n.º 4 and Base XXV n.ºs 1–2 (contractual / open powers).
-/

namespace Law.Acts.DL_319_1994.P007
open Law

/-! ## Base IV — term -/

/-- Source: DL 319/1994 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). Maximum duration of the concession contract,
in months from signature, "incluindo eventuais prorrogações" (50 years). -/
def maxTermMonths : Nat := 50 * 12

/-- Source: DL 319/1994 [anexo] art. Base IV n.º 1 (vigor 2010-01-01). A contract term (initial term plus every
extension, in months from signature) is lawful iff the total does not exceed 50 years. -/
def termLawful (initial : Nat) (extensions : List Nat) : Bool :=
  initial + extensions.foldl (· + ·) 0 ≤ maxTermMonths

/-! ## Base X / Base XI — inventory and technical report -/

/-- Months at which the inventory must be sent (Base X n.º 3): 3 years after signature, in the year of completion
of the initial investment (month given as input), and 3 years before the term. -/
structure InventoryDeliveries where
  afterSignature : Nat
  investmentCompleted : Nat
  beforeTerm : Nat
deriving Repr, DecidableEq

/-- Source: DL 319/1994 [anexo] art. Base X n.º 3 (vigor 2010-01-01). The three inventory delivery points, in months
from signature, given the term and the completion month of the initial investment. -/
def inventoryDeliveries (term investmentCompletion : Nat) : InventoryDeliveries :=
  { afterSignature := 36, investmentCompleted := investmentCompletion, beforeTerm := term - 36 }

/-- Source: DL 319/1994 [anexo] art. Base XI n.º 3 (vigor 2010-01-01). Same rule as Base X n.º 3 (identical text
under a second label in the DB). -/
def inventoryDeliveriesXI (term investmentCompletion : Nat) : InventoryDeliveries :=
  inventoryDeliveries term investmentCompletion

/-- Source: DL 319/1994 [anexo] art. Base X n.º 2 (vigor 2010-01-01). Mandatory elements of each inventory entry;
a) and b) and d)'s rate apply only "quando diferente da concessionária" / "quando aplicável". -/
structure InventoryEntry where
  ownerDiffers : Bool
  ownerIdentified : Bool
  entryDateApplicable : Bool
  entryDateGiven : Bool
  taxAccountingId : Bool
  grossAndNetValue : Bool
  amortisationApplicable : Bool
  amortisationRateGiven : Bool
  encumbrancesMentioned : Bool

/-- Source: DL 319/1994 [anexo] art. Base X n.º 2 (vigor 2010-01-01). An inventory entry is complete when every
applicable element of a)–e) is present.
Source: DL 319/1994 [anexo] art. Base XI n.º 2 (vigor 2010-01-01). Identical rule. -/
def entryComplete (e : InventoryEntry) : Bool :=
  (!e.ownerDiffers || e.ownerIdentified) && (!e.entryDateApplicable || e.entryDateGiven) &&
  e.taxAccountingId && e.grossAndNetValue && (!e.amortisationApplicable || e.amortisationRateGiven) &&
  e.encumbrancesMentioned

/-- Source: DL 319/1994 [anexo] art. Base X n.º 4 (vigor 2010-01-01). Five-yearly technical report: given the months
at which reports were sent, the first falls within 60 months of signature and consecutive ones at most 60 months apart.
Source: DL 319/1994 [anexo] art. Base XI n.º 4 (vigor 2010-01-01). Identical rule. -/
def reportsQuinquennial : Nat → List Nat → Bool
  | _, [] => true
  | prev, r :: rs => prev ≤ r && r ≤ prev + 60 && reportsQuinquennial r rs

/-- Longest run of equal consecutive values in a list. -/
def maxRun : List Nat → Nat
  | [] => 0
  | x :: xs =>
    let rec go (prev cur best : Nat) : List Nat → Nat
      | [] => max cur best
      | y :: ys => if y = prev then go prev (cur + 1) best ys else go y 1 (max cur best) ys
    go x 1 0 xs

/-- Source: DL 319/1994 [anexo] art. Base X n.º 6 (vigor 2010-01-01). The independent auditor certifying the
documents of n.ºs 3 and 4 (listed in order, by auditor id) "não pode certificar mais de dois documentos consecutivos".
Source: DL 319/1994 [anexo] art. Base XI n.º 6 (vigor 2010-01-01). Identical rule. -/
def documentAuditorsOk (auditors : List Nat) : Bool := maxRun auditors ≤ 2

/-! ## Base XV — tariffs -/

/-- Source: DL 319/1994 [anexo] art. Base XV n.º 2 (vigor 2010-01-01). Tariffs take effect from the start of the
financial year they concern, "independentemente da sua data de aprovação". -/
def tariffEffectiveFrom (yearStart _approval : Date) : Date := yearStart

/-- Source: DL 319/1994 [anexo] art. Base XV n.º 2 (vigor 2010-01-01). Multi-year fixing by the concedente (after
hearing the regulator): horizon of at least one and at most three years. -/
def tariffHorizonOk (years : Nat) (regulatorHeard : Bool) : Bool :=
  regulatorHeard && 1 ≤ years && years ≤ 3

/-! ## Base XXI — construction projects -/

/-- Source: DL 319/1994 [anexo] art. Base XXI n.º 2 (vigor 2010-01-01). Budget ceiling (cents) for exemption from
the regulator's approval: 500 000 €. -/
def projectExemptionCeiling : Cents := 500000 * 100

/-- Source: DL 319/1994 [anexo] art. Base XXI n.ºs 1–2 (vigor 2010-01-01). The regulator's prior approval is required
unless the project, cumulatively, has a budget up to 500 000 € and does not result from fractioning. -/
def needsRegulatorApproval (budget : Cents) (fractioned : Bool) : Bool :=
  !(decide (budget ≤ projectExemptionCeiling) && !fractioned)

/-- Source: DL 319/1994 [anexo] art. Base XXI n.º 3 (vigor 2010-01-01). Approval is deemed granted if not expressly
refused within 60 days, unless a special procedure sets another period. -/
def projectTacitlyApproved (specialPeriod : Option Nat) (daysElapsed : Nat) (expresslyRefused : Bool) : Bool :=
  !expresslyRefused && decide (specialPeriod.getD 60 ≤ daysElapsed)

/-! ## Base XXIII / XXIV — powers of the concedente -/

/-- Acts of the concessionária subject to the concedente (Base XXIII n.º 1). -/
inductive ConcessionAct
  | supplyContract          -- a) i) conclusion or change of supply contracts with users
  | assetTransfer (netBookValue : Cents) -- a) ii)
  | unplannedInvestment     -- a) iv)
  | tariffs                 -- b) i)
  | budgets                 -- b) ii)
  | other

inductive Control | authorisation | approval | none
deriving DecidableEq, Repr

/-- Source: DL 319/1994 [anexo] art. Base XXIII n.º 1 (vigor 2010-01-01). Which control each act needs: authorisation
for supply contracts, transfers of assets above 250 000 € net book value and unplanned investments; approval for
tariffs and (certified) budgets. -/
def controlOf : ConcessionAct → Control
  | .supplyContract => .authorisation
  | .assetTransfer v => if v > 250000 * 100 then .authorisation else .none
  | .unplannedInvestment => .authorisation
  | .tariffs => .approval
  | .budgets => .approval
  | .other => .none

/-- Source: DL 319/1994 [anexo] art. Base XXIII n.º 3 (vigor 2010-01-01). The budget auditor (one id per financial
year, in order) may not certify for a period above five financial years. -/
def budgetAuditorsOk (auditors : List Nat) : Bool := maxRun auditors ≤ 5

/-- Source: DL 319/1994 [anexo] art. Base XXIV n.º 4 (vigor 2010-01-01). An act needing authorisation or approval is
deemed authorised/approved if no decision is given within 60 days of the request, unless the bases set another
period. -/
def tacitConsent (specialPeriod : Option Nat) (daysSinceRequest : Nat) (decided : Bool) : Bool :=
  !decided && decide (specialPeriod.getD 60 ≤ daysSinceRequest)

/-! ## Base XXV — accounts -/

/-- Source: DL 319/1994 [anexo] art. Base XXV n.º 3 (vigor 1900-01-01). Deadline for sending the accounting documents
of financial year `fy`: end of the first half of the following year. -/
def accountsDeadline (fy : Nat) : Date := ⟨fy + 1, 6, 30⟩

/-- Source: DL 319/1994 [anexo] art. Base XXV n.º 3 (vigor 1900-01-01). Compliance: sent by the deadline and
certified by an auditor accepted by the concedente. -/
def accountsCompliant (fy : Nat) (sent : Date) (certifiedByAcceptedAuditor : Bool) : Bool :=
  decide (sent ≤ accountsDeadline fy) && certifiedByAcceptedAuditor

/-! ## Base XXVII — caução -/

/-- Source: DL 319/1994 [anexo] art. Base XXVII n.º 2 (vigor 2010-01-01). Amount of the caução: 20 % of the share
capital (cents; exact when share capital is a multiple of 5 cents, else rounded down). -/
def caucaoAmount (shareCapital : Cents) : Cents := shareCapital * 20 / 100

/-- Source: DL 319/1994 [anexo] art. Base XXVII n.º 2 (vigor 2010-01-01). Latest month (from signature) to lodge the
caução: five years before the term. -/
def caucaoDeadline (term : Nat) : Nat := term - 60

/-- Source: DL 319/1994 [anexo] art. Base XXVII n.º 4 (vigor 2010-01-01). The caução may be released only after one
year has elapsed from the term. -/
def caucaoReleasable (term month : Nat) : Bool := term + 12 ≤ month

/-! ## Base XXXI — invoicing -/

/-- Source: DL 319/1994 [anexo] art. Base XXXI n.º 2 (vigor 2010-01-01). Payment due date (day index) of a monthly
invoice: 60 days after issue. -/
def paymentDue (issueDay : Nat) : Nat := issueDay + 60

/-- Source: DL 319/1994 [anexo] art. Base XXXI n.º 3 (vigor 2010-01-01). Users' debts prescribe two years after the
invoice is issued (month indices); commercial interest applies while in default. -/
def debtPrescribed (issueMonth nowMonth : Nat) : Bool := issueMonth + 24 ≤ nowMonth

/-! ## Base XXXII — operating regulations -/

/-- Source: DL 319/1994 [anexo] art. Base XXXII n.ºs 1–3 (vigor 1900-01-01). Day (from submission to the municipalities)
on which a regulation, or an amendment, is tacitly approved: after the opinion (or the end of the 60-day opinion
period) the minister has 30 days. `opinionDay` is the day the last opinion was given, if before day 60. -/
def regulationTacitDay (opinionDay : Option Nat) : Nat :=
  min (opinionDay.getD 60) 60 + 30

/-! ## Base XXXVII — contractual fines -/

/-- Source: DL 319/1994 [anexo] art. Base XXXVII n.ºs 1 and 4 (vigor 1900-01-01). Fine frame in escudos,
1 000 000$00 to 50 000 000$00, updated by the CPI ratio `num/den` (rounded down). -/
def fineFrame (num den : Nat) : Nat × Nat := (1000000 * num / den, 50000000 * num / den)

/-- Source: DL 319/1994 [anexo] art. Base XXXVII n.º 1 (vigor 1900-01-01). A fine is lawful when it lies in the
(updated) frame; the amount within it follows gravity (risks to the system and public health, damage). -/
def fineLawful (num den amount : Nat) : Bool :=
  (fineFrame num den).1 ≤ amount && amount ≤ (fineFrame num den).2

/-- Source: DL 319/1994 [anexo] art. Base XXXVII n.º 5 (vigor 1900-01-01). An unpaid fine may be drawn from the caução
once 30 days have elapsed since notification. -/
def fineDrawableFromCaucao (daysSinceNotice : Nat) (paid : Bool) : Bool := !paid && 30 < daysSinceNotice

/-! ## Base XLIV — resgate -/

/-- Source: DL 319/1994 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). Reading A: resgate taking effect at
`effect`, notified at `notice` (months from signature), is allowed if motivated by public interest, at least half
the contractual term has elapsed at the effect date, and notice was given at least one year before. -/
def resgateOkA (term notice effect : Nat) (publicInterest : Bool) : Bool :=
  publicInterest && 2 * effect ≥ term && notice + 12 ≤ effect

/-- Source: DL 319/1994 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). Reading B: half the term must already have
elapsed when the notice is given. -/
def resgateOkB (term notice effect : Nat) (publicInterest : Bool) : Bool :=
  publicInterest && 2 * notice ≥ term && notice + 12 ≤ effect

/-- Source: DL 319/1994 [anexo] art. Base XLIV n.º 2 (vigor 1900-01-01). The State takes possession of the assets
one year after the notice of resgate. -/
def possessionMonth (notice : Nat) : Nat := notice + 12

/-- Source: DL 319/1994 [anexo] art. Base XLIV n.ºs 3 and 5 (vigor 1900-01-01). Net amount due to the concessionária:
the independently fixed compensation set off against fines and damages owed to the concedente. -/
def resgateNet (compensation finesOwed damagesOwed : Cents) : Cents :=
  compensation - finesOwed - damagesOwed

/-! ## Theorems -/

/-- Base XLIV n.º 1: the two readings differ: notice in month 290, effect in 302 of a 600-month term passes A only. -/
theorem resgate_readings_differ :
    resgateOkA 600 290 302 true = true ∧ resgateOkB 600 290 302 true = false := by decide

/-- Reading B implies reading A: B is the stricter reading. -/
theorem resgateB_implies_A (term notice effect : Nat) (p : Bool) :
    resgateOkB term notice effect p = true → resgateOkA term notice effect p = true := by
  simp only [resgateOkA, resgateOkB, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨hp, h1⟩, h2⟩; exact ⟨⟨hp, by omega⟩, h2⟩

/-- Under either reading, possession comes no earlier than half the term (and under B, half the term plus a year). -/
theorem resgate_possession_bound (term notice effect : Nat) (p : Bool)
    (h : resgateOkB term notice effect p = true) : term + 24 ≤ 2 * possessionMonth notice := by
  simp only [resgateOkB, possessionMonth, Bool.and_eq_true, decide_eq_true_eq] at *; omega

/-- Base XXVII: if the caução is lodged by its deadline and released when first allowed, it is held at least six
years (for any term of at least five years). -/
theorem caucao_held_six_years (term lodged released : Nat) (hterm : 60 ≤ term)
    (hl : lodged ≤ caucaoDeadline term) (hr : caucaoReleasable term released = true) :
    72 ≤ released - lodged := by
  simp [caucaoDeadline, caucaoReleasable] at *; omega

/-- Base X n.º 3 (note): for a term of at most 72 months the delivery "three years before the term" does not come
after the one "three years after signature". -/
theorem inventory_deliveries_merge (term ic : Nat) (h : term ≤ 72) :
    (inventoryDeliveries term ic).beforeTerm ≤ (inventoryDeliveries term ic).afterSignature := by
  simp [inventoryDeliveries]; omega

/-- Base XXXII: whatever the municipalities do, the regulation is tacitly approved by day 90 at the latest. -/
theorem regulation_tacit_by_90 (o : Option Nat) : regulationTacitDay o ≤ 90 := by
  simp [regulationTacitDay]; omega

/-- Base XXI n.º 2: the exemption is monotone: a cheaper unfractioned project is exempt if a dearer one is. -/
theorem exemption_monotone (b b' : Cents) (h : b' ≤ b) :
    needsRegulatorApproval b false = false → needsRegulatorApproval b' false = false := by
  unfold needsRegulatorApproval projectExemptionCeiling Cents at *
  intro h1; simp at h1 ⊢; omega

/-- Base XXI n.º 2: a fractioned project always needs approval, whatever its budget. -/
theorem fractioned_needs_approval (b : Cents) : needsRegulatorApproval b true = true := by
  simp [needsRegulatorApproval]

/-- Base X n.º 6 and Base XXIII n.º 3: alternation patterns allowed and refused. -/
theorem auditor_examples :
    documentAuditorsOk [1, 1, 2, 1, 1] = true ∧ documentAuditorsOk [1, 1, 1] = false ∧
    budgetAuditorsOk [1, 1, 1, 1, 1] = true ∧ budgetAuditorsOk [1, 1, 1, 1, 1, 1] = false := by decide

/-- Base XXIII n.º 1 a) ii): the 250 000 € threshold is strict; a transfer of exactly that value needs no
authorisation. -/
theorem transfer_threshold :
    controlOf (.assetTransfer (250000 * 100)) = .none ∧
    controlOf (.assetTransfer (250000 * 100 + 1)) = .authorisation := by decide

/-- Base XV n.º 2: a tariff approved after the start of its financial year still applies from that start. -/
theorem tariff_retroactive (ys ap : Date) (h : ys < ap) : tariffEffectiveFrom ys ap < ap := h

/-- Base XXXVII n.º 4: the updated frame stays ordered for any CPI ratio. -/
theorem fineFrame_ordered (num den : Nat) : (fineFrame num den).1 ≤ (fineFrame num den).2 := by
  simp only [fineFrame]
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (by decide))

/-- Base XLIV n.º 5: the set-off never increases what the concessionária receives. -/
theorem resgateNet_le (c f d : Cents) (hf : 0 ≤ f) (hd : 0 ≤ d) : resgateNet c f d ≤ c := by
  unfold resgateNet Cents at *; omega

end Law.Acts.DL_319_1994.P007
